#!/usr/bin/env python3
"""Targeted mutation receipt for ErdosStraus_MordellPrimes_100k.lean.

Population (stated explicitly, S5):
  * 3 witness-coordinate mutants (x, y, z of three different primes);
  * 3 range-bound mutants (hn100 -> True, hn100 -> 100001, hp_le -> True);
  * 1 control compile of the unmutated certificate.

A mutant is KILLED only when Lean exits non-zero.  A timeout is recorded as
TIMEOUT and fails the run; it is never counted as KILLED (the substantiveness
gate's compile_mutant does not distinguish the two, see meta-audit boundary).

Usage: python tools/mutate_erdos_straus_100k.py
"""

from __future__ import annotations

import argparse
import hashlib
import json
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEAN = ROOT / "lean"
SOURCE = LEAN / "spec_v4" / "certificates" / "ErdosStraus_MordellPrimes_100k.lean"
WITNESS_RECEIPT = ROOT / "reports" / "erdos_straus_mordell_primes_100k.json"
OUT_JSON = ROOT / "reports" / "erdos_straus_mordell_primes_100k_mutations.json"
OUT_MD = ROOT / "reports" / "erdos_straus_mordell_primes_100k_mutations.md"


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def tail(text: str, limit: int = 1200) -> str:
    text = (text or "").strip()
    return text if len(text) <= limit else "..." + text[-limit:]


def equation_holds(p: int, x: int, y: int, z: int) -> bool:
    return 4 * x * y * z == p * (y * z + x * z + x * y)


def witness_mutant(w: dict, coord: str) -> tuple[str, str, str]:
    x, y, z = w["x"], w["y"], w["z"]
    old = f"refine ⟨{x}, {y}, {z},"
    nx, ny, nz = x, y, z
    if coord == "x":
        nx += 1
    elif coord == "y":
        ny += 1
    elif coord == "z":
        nz += 1
    else:
        raise ValueError(coord)
    if equation_holds(w["p"], nx, ny, nz):
        raise SystemExit(f"mutation {w['p']}:{coord} still satisfies the equation")
    new = f"refine ⟨{nx}, {ny}, {nz},"
    return old, new, f"witness {coord} of p={w['p']} incremented by 1"


def build_mutations(receipt: dict) -> list[dict]:
    by_p = {w["p"]: w for w in receipt["witnesses"]}
    mutations: list[dict] = []
    for pid, coord in ((1009, "x"), (2521, "y"), (99961, "z")):
        if pid not in by_p:
            raise SystemExit(f"prime {pid} missing from the witness receipt")
        old, new, note = witness_mutant(by_p[pid], coord)
        mutations.append(
            {
                "id": f"witness_{coord}_{pid}",
                "kind": "witness_coordinate",
                "old": old,
                "new": new,
                "note": note,
            }
        )
    mutations += [
        {
            "id": "range_hn100_true",
            "kind": "range_bound",
            "old": "(hn100 : n ≤ 100000)",
            "new": "(hn100 : True)",
            "note": "replace the final theorem's upper bound with True",
        },
        {
            "id": "range_hn100_100001",
            "kind": "range_bound",
            "old": "(hn100 : n ≤ 100000)",
            "new": "(hn100 : n ≤ 100001)",
            "note": "weaken the final theorem's upper bound by one",
        },
        {
            "id": "range_hp_le_true",
            "kind": "range_bound",
            "old": "theorem erdos_straus_mordell_primes_up_to_100000 (p : ℕ) (hp_le : p ≤ 100000)",
            "new": "theorem erdos_straus_mordell_primes_up_to_100000 (p : ℕ) (hp_le : True)",
            "note": "replace the witness-table upper bound with True",
        },
    ]
    return mutations


def compile_file(path: Path, timeout: float) -> dict:
    started = time.perf_counter()
    try:
        proc = subprocess.run(
            ["lake", "env", "lean", str(path.relative_to(LEAN))],
            cwd=str(LEAN),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
        timed_out = False
        exit_code = proc.returncode
        stdout = proc.stdout or ""
        stderr = proc.stderr or ""
    except subprocess.TimeoutExpired as exc:
        timed_out = True
        exit_code = None
        stdout = exc.stdout if isinstance(exc.stdout, str) else ""
        stderr = exc.stderr if isinstance(exc.stderr, str) else ""
    return {
        "exit": exit_code,
        "timed_out": timed_out,
        "duration_seconds": round(time.perf_counter() - started, 3),
        "stdout_tail": tail(stdout),
        "stderr_tail": tail(stderr),
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--timeout", type=float, default=600.0)
    parser.add_argument("--keep", action="store_true")
    args = parser.parse_args()

    source_text = SOURCE.read_text(encoding="utf-8")
    receipt = json.loads(WITNESS_RECEIPT.read_text(encoding="utf-8"))
    mutations = build_mutations(receipt)

    control = compile_file(SOURCE, args.timeout)
    control["verdict"] = "COMPILES" if control["exit"] == 0 and not control["timed_out"] else "FAIL"

    results: list[dict] = []
    for mutation in mutations:
        if source_text.count(mutation["old"]) != 1:
            raise SystemExit(
                f"{mutation['id']}: expected one occurrence of {mutation['old']!r}, "
                f"found {source_text.count(mutation['old'])}"
            )
        mutated = source_text.replace(mutation["old"], mutation["new"], 1)
        temp = LEAN / "spec_v4" / f"_mut_100k_{mutation['id']}.lean"
        try:
            temp.write_text(mutated, encoding="utf-8")
            compile_result = compile_file(temp, args.timeout)
        finally:
            if not args.keep:
                temp.unlink(missing_ok=True)
        if compile_result["timed_out"]:
            verdict = "TIMEOUT"
        elif compile_result["exit"] == 0:
            verdict = "SURVIVED"
        else:
            verdict = "KILLED"
        results.append(
            {
                **mutation,
                **compile_result,
                "verdict": verdict,
            }
        )
        print(
            f"  {mutation['id']:<28} {verdict:<8} "
            f"exit={compile_result['exit']} {compile_result['duration_seconds']}s"
        )

    killed = sum(1 for r in results if r["verdict"] == "KILLED")
    survived = sum(1 for r in results if r["verdict"] == "SURVIVED")
    timed_out = sum(1 for r in results if r["verdict"] == "TIMEOUT")
    verdict = (
        "PASS"
        if control["verdict"] == "COMPILES"
        and survived == 0
        and timed_out == 0
        and killed == len(results)
        else "FAIL"
    )

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "source": str(SOURCE.relative_to(ROOT)).replace("\\", "/"),
        "source_sha256": sha256(SOURCE),
        "witness_receipt": str(WITNESS_RECEIPT.relative_to(ROOT)).replace("\\", "/"),
        "witness_receipt_sha256": sha256(WITNESS_RECEIPT),
        "population": {
            "targeted_mutants": len(results),
            "witness_coordinate": sum(1 for r in results if r["kind"] == "witness_coordinate"),
            "range_bound": sum(1 for r in results if r["kind"] == "range_bound"),
            "control_compiles": 1,
        },
        "control": control,
        "mutants": results,
        "summary": {
            "total": len(results),
            "killed": killed,
            "survived": survived,
            "timed_out": timed_out,
            "survival_rate": round(survived / len(results), 4) if results else None,
        },
        "verdict": verdict,
    }
    OUT_JSON.write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")

    lines = [
        "# Targeted Mutation Receipt -- ErdosStraus_MordellPrimes_100k",
        "",
        f"- Generated: {report['generated']}",
        f"- Source: `{report['source']}`",
        f"- Source SHA-256: `{report['source_sha256']}`",
        f"- Witness receipt: `{report['witness_receipt']}`",
        f"- Control: **{control['verdict']}** (exit {control['exit']}, {control['duration_seconds']}s)",
        f"- Mutants: **{len(results)}** KILLED: **{killed}** SURVIVED: **{survived}** TIMEOUT: **{timed_out}**",
        f"- Verdict: **{verdict}**",
        "",
        "| Mutant | Kind | Verdict | Exit | Seconds |",
        "|---|---|---|---|---|",
    ]
    for r in results:
        lines.append(
            f"| `{r['id']}` | {r['kind']} | **{r['verdict']}** | {r['exit']} | {r['duration_seconds']} |"
        )
    lines += ["", "## Mutations", ""]
    for r in results:
        lines += [
            f"### `{r['id']}`",
            "",
            f"- Note: {r['note']}",
            f"- Old: `{r['old']}`",
            f"- New: `{r['new']}`",
            f"- Verdict: **{r['verdict']}** (exit {r['exit']}, {r['duration_seconds']}s)",
            "",
        ]
        if r["stderr_tail"]:
            lines += ["```text", r["stderr_tail"], "```", ""]

    OUT_MD.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"control: {control['verdict']} exit={control['exit']}")
    print(f"mutation summary: {report['summary']}")
    print(f"VERDICT: {verdict}")
    print(f"receipt: {OUT_JSON.relative_to(ROOT)}")
    return 0 if verdict == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
