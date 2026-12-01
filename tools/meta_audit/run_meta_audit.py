#!/usr/bin/env python3
"""Meta-audit: prove that the repository's gates can reject their own failure modes.

Why this exists
---------------
`SOVEREIGNTY.md` S4 requires every gate to have a negative fixture, and S9
requires the gate suite itself to be audited. A gate that only ever returns
PASS is not a gate. This driver invokes the real gate commands as subprocesses
against known-good and known-bad fixtures, records the command, exit code,
expected vs. actual output, fixture SHA-256, and a timestamp, and fails closed
if any negative fixture survives or any positive fixture is rejected.

Contract
--------
* Inputs: a gate, a fixture tree, an expected exit code, and expected output.
* Negative case: the gate must reject the fixture with the expected verdict.
* Positive case: the gate must accept the fixture.
* Canary: the comparator is re-run with a deliberately wrong expectation and
  must report a mismatch. If the canary survives, the meta-audit is defective.
* Receipt: ``reports/meta_audit.json`` (machine) and ``reports/meta_audit.md``.
* Verdict: PASS only if every case matches and the canary detects its mismatch.

Exit codes
----------
0  every case matched and the canary detected its injected mismatch
1  at least one gate case failed
2  the engine canary survived (the meta-audit's own comparison is defective)

Fixtures are stored as inert templates (``.lean.txt``, ``.py.txt``, ``.md``),
materialized under ``staging/meta_audit/runs/<id>/`` and deleted after the run.
No trust-token fixture is ever stored as a ``.lean`` file in the pinned tree.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import shutil
import subprocess
import sys
import time
import uuid
from collections.abc import Callable
from dataclasses import dataclass, field, replace
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
FIXTURES = HERE / "fixtures"
RUNS = ROOT / "staging" / "meta_audit" / "runs"
RECEIPT_JSON = ROOT / "reports" / "meta_audit.json"
RECEIPT_MD = ROOT / "reports" / "meta_audit.md"

PY = sys.executable
STRICT_GATE = ROOT / "tools" / "omega_audit" / "gate_strict.py"
SUBST_GATE = ROOT / "tools" / "omega_audit" / "substantiveness_gate.py"
THEOREM_AUDIT = ROOT / "tools" / "readme_theorem_audit.py"
LEAN_AUDIT = ROOT / "tools" / "readme_lean_audit.py"
MANIFEST_VERIFY = ROOT / "tools" / "omega_audit" / "manifest_verify.py"
REPOKEEPER = ROOT / "mcp" / "t2n" / "core" / "repokeeper.py"
HARDCODE_AUDIT = ROOT / "tools" / "audit_hardcoded_nodes.py"

GATES = [
    STRICT_GATE,
    SUBST_GATE,
    THEOREM_AUDIT,
    LEAN_AUDIT,
    MANIFEST_VERIFY,
    REPOKEEPER,
    HARDCODE_AUDIT,
]

# Every gate in the inventory now has an isolated-fixture interface. An entry
# here is a gate that the meta-audit could not exercise, not a waiver.
NOT_COVERED = []

KNOWN_BOUNDARIES = [
    {
        "gate": "tools/omega_audit/substantiveness_gate.py",
        "boundary": (
            "Raises ValueError (exit 1) when --surface is outside the repository root, "
            "because it calls Path.relative_to(ROOT). This is fail-closed, not a "
            "soundness hole; the meta-audit therefore materializes fixtures under "
            "staging/."
        ),
    },
    {
        "gate": "tools/readme_theorem_audit.py",
        "boundary": (
            "Drops a citation when the text after it, up to the next clause boundary, "
            "contains a negative marker such as `does not exist`. A false negative "
            "sentence is therefore invisible to the audit by design. The "
            "theorem_audit.suppresses_negative_context case pins this behavior."
        ),
    },
    {
        "gate": "tools/readme_lean_audit.py",
        "boundary": (
            "Derives ROOT from its own location and writes reports/ there. The "
            "meta-audit runs a byte-identical copy rooted at the fixture tree and "
            "records the source and copy SHA-256; the copy is the real gate, not a "
            "reimplementation."
        ),
    },
    {
        "gate": "tools/readme_lean_audit.py",
        "boundary": (
            "On Windows, subprocess.run(['lake', ...]) resolves lake.exe through "
            "CreateProcess and does not execute a lake.bat shim placed earlier on "
            "PATH. A negative fixture must fail at the Lean level (a cited file that "
            "does not compile), not by shimming the toolchain."
        ),
    },
    {
        "gate": "tools/omega_audit/substantiveness_gate.py (--mutate)",
        "boundary": (
            "compile_mutant returns False on any exception, including a 600 s "
            "TimeoutExpired, so a timed-out mutant is recorded as KILLED. The 12/12 "
            "run completed without a timeout, but the code path does not distinguish "
            "a compile error from a timeout. This is a mutation-evidence boundary, "
            "not a soundness claim."
        ),
    },
    {
        "gate": "mcp/t2n/core/repokeeper.py --verify; manifest_verify.py",
        "boundary": (
            "The positive mini-repository ledgers are written by repokeeper.py "
            "--reseal, so they prove that the sealer and the verifier agree; they do "
            "not prove that the digest algorithm matches an external specification. "
            "The negative cases mutate the tree after sealing, so rejection does not "
            "depend on the sealer being correct."
        ),
    },
    {
        "gate": "mcp/t2n/core/repokeeper.py",
        "boundary": (
            "The seal-line predicate recognises explicit anchors only: the "
            "`Definitive Verified Ledger Signature` marker, lines beginning with "
            "`Manifest:` or `Manifest seal`, and `Manifest ... locked` lines. A "
            "prose sentence that deliberately begins with one of those anchors and "
            "carries an unrelated digest would still be rewritten. The Amendment A2 "
            "regression case pins the ordinary verb-`seals` prose form, not that "
            "adversarial phrasing."
        ),
    },
]

METHOD_NOTES = [
    "Every case invokes the real gate as a subprocess with sys.executable; the "
    "driver never imports the gate's decision logic.",
    "Fixtures are stored as inert templates (`.lean.txt`, `.py.txt`, `.md`) under "
    "`tools/meta_audit/fixtures/`, materialized under staging/meta_audit/runs/<id>/ "
    "and deleted after the run. No trust-token fixture is ever stored as a .lean "
    "file in the pinned tree.",
    "The mini repositories are sealed by the real `repokeeper.py --reseal --root`; "
    "the receipt hashes the tree after any post-seal mutation, so it pins the state "
    "the gate actually saw.",
    "The engine canary re-runs the comparator with an inverted exit code and an "
    "injected impossible token; it must report both mismatches.",
    "The reseal-preservation case records the pre-seal tree and asserts the "
    "post-seal README: the prose witness digest is preserved, the placeholder "
    "seal is replaced, and the new seal equals the manifest digest computed from "
    "the sealed bytes.",
]


@dataclass
class Fixture:
    source: Path
    materialized: Path
    sha256: str
    role: str = "fixture"


@dataclass
class Case:
    case_id: str
    gate: str
    argv: list[str]
    cwd: Path
    expected_exit: int
    expect: tuple[str, ...] = ()
    expect_regex: tuple[str, ...] = ()
    absent: tuple[str, ...] = ()
    fixtures: list[Fixture] = field(default_factory=list)
    note: str = ""
    kind: str = "control"
    post_check: Callable[[], list[str]] | None = field(default=None, repr=False)


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def canonical_digest(path: Path) -> str:
    """SHA-256 with CRLF collapsed to LF (the sealer's documented convention)."""
    hasher = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            hasher.update(block.replace(b"\r\n", b"\n"))
    return hasher.hexdigest()


def rel(path: Path) -> str:
    try:
        return str(path.resolve().relative_to(ROOT)).replace("\\", "/")
    except ValueError:
        return str(path).replace("\\", "/")


def materialize(source: Path, dest: Path, role: str = "fixture") -> Fixture:
    if not source.is_file():
        raise FileNotFoundError(f"missing fixture template: {source}")
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, dest)
    source_digest = sha256_file(source)
    dest_digest = sha256_file(dest)
    if source_digest != dest_digest:
        raise RuntimeError(f"materialization corrupted {source} -> {dest}")
    return Fixture(source=source, materialized=dest, sha256=dest_digest, role=role)


MINI_REPO_FILES = (
    ("mini_repo/README.MD", "README.MD"),
    ("mini_repo/pkg/mod.py.txt", "pkg/mod.py"),
    ("mini_repo/data/input.txt", "data/input.txt"),
    ("mini_repo/lean/Probe.lean.txt", "lean/Probe.lean"),
    ("mini_repo/notes.md", "notes.md"),
)
MINI_REPO_ROWS = 4


def hash_tree(root: Path, role: str = "mini_repo") -> list[Fixture]:
    """Hash every file in a materialized tree, after setup and any mutation."""
    return [
        Fixture(source=path, materialized=path, sha256=sha256_file(path), role=role)
        for path in sorted(path for path in root.rglob("*") if path.is_file())
    ]


def seed_mini_repo(run_dir: Path, name: str) -> Path:
    """Materialize the mini repository and seal it with the real sealer.

    The ledger comes from `repokeeper.py --reseal --root`, not from the driver,
    so the gates are tested against the production sealing path.
    """
    root = run_dir / name
    for source_rel, dest_rel in MINI_REPO_FILES:
        materialize(FIXTURES / source_rel, root / dest_rel)
    proc = subprocess.run(
        [PY, str(REPOKEEPER), "--reseal", "--root", str(root)],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=120,
    )
    if proc.returncode != 0:
        raise RuntimeError(
            f"mini-repo seal failed for {root}:\n{proc.stdout}{proc.stderr}"
        )
    manifest = json.loads((root / "manifest.json").read_text(encoding="utf-8"))
    if len(manifest) != MINI_REPO_ROWS:
        raise RuntimeError(
            f"mini-repo row count drifted: {len(manifest)} != {MINI_REPO_ROWS}"
        )
    return root


def tail(text: str, limit: int = 1600) -> str:
    text = (text or "").strip()
    return text if len(text) <= limit else "..." + text[-limit:]


def build_cases(run_dir: Path) -> list[Case]:
    cases: list[Case] = []

    # --- gate_strict.py: trust-token scanner -------------------------------
    strict_dir = run_dir / "strict"
    clean = materialize(FIXTURES / "strict_clean.lean.txt", strict_dir / "Clean.lean")
    cases.append(
        Case(
            case_id="strict.accepts_clean",
            gate="tools/omega_audit/gate_strict.py",
            argv=[PY, str(STRICT_GATE), "check", str(clean.materialized)],
            cwd=ROOT,
            expected_exit=0,
            expect=("verdict: PASS",),
            fixtures=[clean],
            note="A clean Lean file must be accepted.",
        )
    )
    for name, fixture_name, token in (
        ("rejects_plain_sorry", "strict_sorry.lean.txt", "sorry"),
        ("rejects_sorryax", "strict_sorryax.lean.txt", "sorryAx"),
        ("rejects_private_axiom", "strict_private_axiom.lean.txt", "axiom"),
    ):
        fx = materialize(FIXTURES / fixture_name, strict_dir / f"{name}.lean")
        cases.append(
            Case(
                case_id=f"strict.{name}",
                gate="tools/omega_audit/gate_strict.py",
                argv=[PY, str(STRICT_GATE), "check", str(fx.materialized)],
                cwd=ROOT,
                expected_exit=1,
                expect=("verdict: FAIL", token),
                fixtures=[fx],
                note=f"The strict gate must reject the `{token}` trust token.",
            )
        )

    # --- substantiveness_gate.py: vacuous declarations ---------------------
    subst_dir = run_dir / "substantiveness"
    vac = materialize(
        FIXTURES / "subst_vacuous.lean.txt", subst_dir / "vacuous" / "Vacuous.lean"
    )
    cases.append(
        Case(
            case_id="substantiveness.rejects_vacuous_true",
            gate="tools/omega_audit/substantiveness_gate.py",
            argv=[
                PY,
                str(SUBST_GATE),
                "--surface",
                str(vac.materialized.parent),
                "--out-dir",
                str(subst_dir / "out_vacuous"),
                "--no-waivers",
                "--no-report",
            ],
            cwd=ROOT,
            expected_exit=1,
            expect=("verdict=FAIL",),
            expect_regex=(r"HIGH=[1-9]\d*",),
            fixtures=[vac],
            note="A theorem concluding `True` is a HIGH finding and must fail.",
        )
    )
    good = materialize(
        FIXTURES / "subst_substantive.lean.txt",
        subst_dir / "substantive" / "Substantive.lean",
    )
    cases.append(
        Case(
            case_id="substantiveness.accepts_substantive",
            gate="tools/omega_audit/substantiveness_gate.py",
            argv=[
                PY,
                str(SUBST_GATE),
                "--surface",
                str(good.materialized.parent),
                "--out-dir",
                str(subst_dir / "out_substantive"),
                "--no-waivers",
                "--no-report",
            ],
            cwd=ROOT,
            expected_exit=0,
            expect=("verdict=PASS",),
            expect_regex=(r"HIGH=0", r"MEDIUM=0"),
            fixtures=[good],
            note="Two non-trivial theorems must be accepted.",
        )
    )
    const = materialize(
        FIXTURES / "subst_constant.lean.txt", subst_dir / "constant" / "Constant.lean"
    )
    cases.append(
        Case(
            case_id="substantiveness.strict_rejects_constant_def",
            gate="tools/omega_audit/substantiveness_gate.py",
            argv=[
                PY,
                str(SUBST_GATE),
                "--surface",
                str(const.materialized.parent),
                "--out-dir",
                str(subst_dir / "out_constant"),
                "--no-waivers",
                "--no-report",
                "--strict",
            ],
            cwd=ROOT,
            expected_exit=1,
            expect=("verdict=FAIL",),
            expect_regex=(r"MEDIUM=[1-9]\d*",),
            fixtures=[const],
            note="A parameter-ignoring definition is MEDIUM; --strict must fail it.",
        )
    )

    # --- readme_theorem_audit.py: cited declaration names ------------------
    thm_dir = run_dir / "theorem_audit"
    surface = materialize(
        FIXTURES / "theorem_present.lean.txt",
        thm_dir / "surface" / "Surface.lean",
    )
    for fixture_name, expected_exit, expect, note in (
        (
            "theorem_readme_present.md",
            0,
            ("resolved=1", "missing=0"),
            "A cited declaration that exists must resolve.",
        ),
        (
            "theorem_readme_missing.md",
            1,
            ("missing=1",),
            "A positive claim about a non-existent declaration must fail.",
        ),
        (
            "theorem_readme_negative.md",
            0,
            ("cited=0", "missing=0"),
            "A negative-context mention is suppressed by design; this pins the boundary.",
        ),
    ):
        readme = materialize(FIXTURES / fixture_name, thm_dir / fixture_name)
        cases.append(
            Case(
                case_id="theorem_audit."
                + fixture_name.replace("theorem_readme_", "").replace(".md", ""),
                gate="tools/readme_theorem_audit.py",
                argv=[
                    PY,
                    str(THEOREM_AUDIT),
                    "--readme",
                    str(readme.materialized),
                    "--surface",
                    str(surface.materialized.parent),
                    "--out-dir",
                    str(thm_dir / f"out_{fixture_name.replace('.md', '')}"),
                ],
                cwd=ROOT,
                expected_exit=expected_exit,
                expect=expect,
                fixtures=[surface, readme],
                note=note,
                kind="boundary" if "negative" in fixture_name else "control",
            )
        )

    # --- readme_lean_audit.py: cited files actually compile ----------------
    lean_dir = run_dir / "readme_lean"
    for case_name, readme_fixture, lean_fixture, lean_name, expected_exit, expect, note in (
        (
            "accepts_compiling_file",
            "lean_readme_good.md",
            "lean_good.lean.txt",
            "Good.lean",
            0,
            ("unresolved_citations=0", "'PASS': 1"),
            "A cited file that type-checks must be accepted.",
        ),
        (
            "rejects_noncompiling_file",
            "lean_readme_bad.md",
            "lean_bad.lean.txt",
            "Bad.lean",
            1,
            ("'FAIL': 1",),
            "A cited file that exists but does not compile must fail.",
        ),
        (
            "rejects_missing_file",
            "lean_readme_missing.md",
            None,
            None,
            1,
            ("unresolved_citations=1",),
            "A cited file that does not exist must fail.",
        ),
    ):
        mini = lean_dir / case_name
        fixtures = [materialize(FIXTURES / readme_fixture, mini / "README.MD")]
        if lean_fixture is not None:
            fixtures.append(
                materialize(
                    FIXTURES / "lean_lakefile.toml", mini / "lean" / "lakefile.toml"
                )
            )
            fixtures.append(
                materialize(FIXTURES / lean_fixture, mini / "lean" / lean_name)
            )
        gate_copy = materialize(
            LEAN_AUDIT, mini / "tools" / "readme_lean_audit.py", role="gate_copy"
        )
        fixtures.append(gate_copy)
        cases.append(
            Case(
                case_id=f"readme_lean.{case_name}",
                gate="tools/readme_lean_audit.py",
                argv=[PY, str(gate_copy.materialized)],
                cwd=mini,
                expected_exit=expected_exit,
                expect=expect,
                fixtures=fixtures,
                note=note,
            )
        )

    # --- manifest_verify.py: ledger digests and completeness ---------------
    ledger_dir = run_dir / "ledger"
    matching = seed_mini_repo(ledger_dir, "matching")
    cases.append(
        Case(
            case_id="manifest_verify.accepts_matching_manifest",
            gate="tools/omega_audit/manifest_verify.py",
            argv=[PY, str(MANIFEST_VERIFY), "--root", str(matching)],
            cwd=ROOT,
            expected_exit=0,
            expect=("VERDICT: PASS", "unpinned=0", "readme_stale=0"),
            fixtures=hash_tree(matching),
            note="A mini ledger sealed by the real sealer must verify cleanly.",
        )
    )

    mutated = seed_mini_repo(ledger_dir, "mutated")
    mutated_file = mutated / "pkg" / "mod.py"
    mutated_file.write_text(
        mutated_file.read_text(encoding="utf-8") + "\n# post-seal mutation\n",
        encoding="utf-8",
    )
    cases.append(
        Case(
            case_id="manifest_verify.rejects_mutated_file",
            gate="tools/omega_audit/manifest_verify.py",
            argv=[PY, str(MANIFEST_VERIFY), "--root", str(mutated)],
            cwd=ROOT,
            expected_exit=1,
            expect=("VERDICT: FAIL", "mismatched=1"),
            fixtures=hash_tree(mutated),
            note="One tracked byte changed after the seal; its digest must not match.",
        )
    )

    # --- repokeeper.py --verify: unpinned files and corrupted digests ------
    clean_repo = seed_mini_repo(ledger_dir, "repokeeper_clean")
    cases.append(
        Case(
            case_id="repokeeper.accepts_clean_repo",
            gate="mcp/t2n/core/repokeeper.py --verify",
            argv=[PY, str(REPOKEEPER), "--verify", "--root", str(clean_repo)],
            cwd=ROOT,
            expected_exit=0,
            expect=("VERDICT: PASS", "unpinned:  0", "readme:    OK"),
            fixtures=hash_tree(clean_repo),
            note="The clean mini repository must pass both the ledger and the README seal.",
        )
    )

    dirty_repo = seed_mini_repo(ledger_dir, "repokeeper_dirty")
    (dirty_repo / "extra.txt").write_text("unpinned payload\n", encoding="utf-8")
    dirty_file = dirty_repo / "data" / "input.txt"
    dirty_file.write_text("corrupted after the seal\n", encoding="utf-8")
    cases.append(
        Case(
            case_id="repokeeper.rejects_unpinned_and_corrupt",
            gate="mcp/t2n/core/repokeeper.py --verify",
            argv=[PY, str(REPOKEEPER), "--verify", "--root", str(dirty_repo)],
            cwd=ROOT,
            expected_exit=1,
            expect=("VERDICT: FAIL", "unpinned:  1", "mismatch:  1"),
            fixtures=hash_tree(dirty_repo),
            note="An unrecorded file and a mutated pinned file must both be reported.",
        )
    )

    # Regression (Amendment A2): a prose sentence that says "seals" and carries
    # a witness SHA-256 must keep that digest; only the explicit ledger-signature
    # anchor may be rewritten.
    witness_digest = (
        "0561f46a70ef94a08c5ea00ff19ec256f4e7f7a99d6a0925b820b334b1015a4f"
    )
    witness_repo = ledger_dir / "repokeeper_witness_digest"
    for source_rel, dest_rel in MINI_REPO_FILES:
        if dest_rel == "README.MD":
            continue
        materialize(FIXTURES / source_rel, witness_repo / dest_rel)
    materialize(
        FIXTURES / "repokeeper_witness_digest.md", witness_repo / "README.MD"
    )

    def witness_digest_post_check() -> list[str]:
        problems: list[str] = []
        readme_text = (witness_repo / "README.MD").read_text(encoding="utf-8")
        manifest_path = witness_repo / "manifest.json"
        if not manifest_path.is_file():
            return ["reseal did not create manifest.json"]
        digest = canonical_digest(manifest_path)
        if witness_digest not in readme_text:
            problems.append("prose witness digest was overwritten by reseal")
        if "0" * 64 in readme_text:
            problems.append("manifest seal placeholder was not updated")
        if digest not in readme_text:
            problems.append("README seal does not match the manifest digest")
        return problems

    cases.append(
        Case(
            case_id="repokeeper.preserves_witness_digest_on_prose_seals",
            gate="mcp/t2n/core/repokeeper.py --reseal",
            argv=[PY, str(REPOKEEPER), "--reseal", "--root", str(witness_repo)],
            cwd=ROOT,
            expected_exit=0,
            expect=("README synced:",),
            fixtures=hash_tree(witness_repo),
            note=(
                "A prose line containing the verb `seals` and a witness SHA-256 "
                "must keep that digest; only the explicit ledger-signature line "
                "may be rewritten to the new manifest digest."
            ),
            post_check=witness_digest_post_check,
        )
    )

    # --- audit_hardcoded_nodes.py: constant returns ------------------------
    hard_dir = run_dir / "hardcoded_nodes"
    bypass_root = hard_dir / "bypass"
    bypass_py = materialize(
        FIXTURES / "hardcode_bypass.py.txt",
        bypass_root / "surfaces" / "bypass.py",
    )
    bypass_probe = materialize(
        FIXTURES / "mini_repo" / "lean" / "Probe.lean.txt",
        bypass_root / "lean" / "Probe.lean",
    )
    cases.append(
        Case(
            case_id="hardcoded_nodes.rejects_constant_return",
            gate="tools/audit_hardcoded_nodes.py",
            argv=[
                PY,
                str(HARDCODE_AUDIT),
                "--root",
                str(bypass_root),
                "--py-target",
                "surfaces/bypass.py",
                "--lean-dir",
                "lean",
            ],
            cwd=ROOT,
            expected_exit=1,
            expect=(
                "[AUDIT ALERT] 2 finding(s)",
                "Constant return: True",
                "Constant return: 0",
            ),
            fixtures=[bypass_py, bypass_probe],
            note=(
                "A bypassed gate return and a hardcoded threshold are both constant "
                "returns; the AST auditor must report both."
            ),
        )
    )

    dynamic_root = hard_dir / "dynamic"
    dynamic_py = materialize(
        FIXTURES / "hardcode_dynamic.py.txt",
        dynamic_root / "surfaces" / "dynamic.py",
    )
    dynamic_probe = materialize(
        FIXTURES / "mini_repo" / "lean" / "Probe.lean.txt",
        dynamic_root / "lean" / "Probe.lean",
    )
    cases.append(
        Case(
            case_id="hardcoded_nodes.accepts_dynamic_surface",
            gate="tools/audit_hardcoded_nodes.py",
            argv=[
                PY,
                str(HARDCODE_AUDIT),
                "--root",
                str(dynamic_root),
                "--py-target",
                "surfaces/dynamic.py",
                "--lean-dir",
                "lean",
            ],
            cwd=ROOT,
            expected_exit=0,
            expect=("[AUDIT SUCCESS]", "python targets: 1", "lean certificates: 1"),
            fixtures=[dynamic_py, dynamic_probe],
            note="Input-derived verdicts and a clean Lean probe must be accepted.",
        )
    )

    return cases


def execute(case: Case, timeout: float) -> tuple[dict, str]:
    started = time.perf_counter()
    timed_out = False
    try:
        proc = subprocess.run(
            case.argv,
            cwd=str(case.cwd),
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            timeout=timeout,
        )
        rc = proc.returncode
        out = proc.stdout or ""
        err = proc.stderr or ""
    except subprocess.TimeoutExpired as exc:
        timed_out = True
        rc = None
        out = exc.stdout if isinstance(exc.stdout, str) else ""
        err = exc.stderr if isinstance(exc.stderr, str) else ""
    duration = time.perf_counter() - started
    combined = out + ("\n" + err if err else "")
    result = {
        "case_id": case.case_id,
        "gate": case.gate,
        "kind": case.kind,
        "note": case.note,
        "command": case.argv,
        "cwd": rel(case.cwd),
        "expected_exit": case.expected_exit,
        "exit": rc,
        "timed_out": timed_out,
        "duration_seconds": round(duration, 3),
        "stdout_sha256": hashlib.sha256(out.encode("utf-8")).hexdigest(),
        "stdout_tail": tail(out),
        "stderr_tail": tail(err),
        "expect": list(case.expect),
        "expect_regex": list(case.expect_regex),
        "fixtures": [
            {
                "source": rel(fx.source),
                "materialized": rel(fx.materialized),
                "sha256": fx.sha256,
                "role": fx.role,
            }
            for fx in case.fixtures
        ],
    }
    return result, combined


def check(result: dict, case: Case, combined: str) -> list[str]:
    problems: list[str] = []
    if result["timed_out"]:
        problems.append("gate timed out")
    if result["exit"] != case.expected_exit:
        problems.append(f"exit {result['exit']} != expected {case.expected_exit}")
    for token in case.expect:
        if token not in combined:
            problems.append(f"missing output token {token!r}")
    for pattern in case.expect_regex:
        if not re.search(pattern, combined):
            problems.append(f"missing output pattern {pattern!r}")
    for token in case.absent:
        if token in combined:
            problems.append(f"unexpected output token {token!r}")
    if case.post_check is not None:
        problems.extend(case.post_check())
    return problems


def git_commit() -> str | None:
    try:
        proc = subprocess.run(
            ["git", "rev-parse", "HEAD"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=15,
        )
        return proc.stdout.strip() if proc.returncode == 0 else None
    except Exception:
        return None


def git_dirty() -> bool | None:
    """True if the working tree differs from HEAD, excluding generated receipts.

    The meta-audit itself writes ``reports/meta_audit.{json,md}``, so those two
    paths are excluded from the check; every other dirty path is reported.
    """
    try:
        proc = subprocess.run(
            ["git", "status", "--porcelain"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            timeout=15,
        )
        if proc.returncode != 0:
            return None
        lines = [
            line
            for line in proc.stdout.splitlines()
            if "reports/meta_audit." not in line
        ]
        return bool(lines)
    except Exception:
        return None


def write_receipt(receipt: dict) -> None:
    RECEIPT_JSON.parent.mkdir(parents=True, exist_ok=True)
    RECEIPT_JSON.write_text(
        json.dumps(receipt, indent=2, ensure_ascii=False) + "\n", encoding="utf-8"
    )

    lines = [
        "# Meta-Audit of the Gate Suite",
        "",
        f"- Generated: {receipt['generated']}",
        f"- Run id: `{receipt['run_id']}`",
        f"- Commit: `{receipt['commit']}`",
        f"- Verdict: **{receipt['verdict']}**",
        f"- Cases: **{receipt['summary']['cases']}** "
        f"(passed **{receipt['summary']['passed']}**, failed **{receipt['summary']['failed']}**)",
        f"- Engine canary: **{receipt['canary']['result']}**",
        "",
        "## Cases",
        "",
        "| Result | Case | Gate | Expected | Actual |",
        "|---|---|---|---|---|",
    ]
    for case in receipt["cases"]:
        lines.append(
            f"| **{case['result']}** | `{case['case_id']}` | `{case['gate']}` | "
            f"{case['expected_exit']} | {case['exit']} |"
        )
    if receipt["summary"]["failed"]:
        lines += ["", "## Failures", ""]
        for case in receipt["cases"]:
            if case["result"] != "PASS":
                lines.append(f"### `{case['case_id']}`")
                lines.append("")
                lines.append(f"- Command: `{' '.join(case['command'])}`")
                lines.append(f"- Problems: {case['problems']}")
                if case["stderr_tail"]:
                    lines += ["", "```text", case["stderr_tail"], "```"]
                lines.append("")

    lines += ["", "## Tested Gates", "", "| Gate | SHA-256 |", "|---|---|"]
    for gate in receipt["gates"]:
        lines.append(f"| `{gate['path']}` | `{gate['sha256']}` |")

    lines += ["", "## Not Covered", ""]
    for item in receipt["not_covered"]:
        lines.append(f"- `{item['gate']}` — {item['reason']}")

    lines += ["", "## Known Boundaries", ""]
    for item in receipt["known_boundaries"]:
        lines.append(f"- `{item['gate']}` — {item['boundary']}")

    lines += ["", "## Method Notes", ""]
    for note in receipt["method_notes"]:
        lines.append(f"- {note}")

    lines += ["", "## Canary", "", f"```json\n{json.dumps(receipt['canary'], indent=2)}\n```", ""]

    RECEIPT_MD.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--timeout", type=float, default=300.0, help="per-case seconds")
    parser.add_argument("--keep", action="store_true", help="keep the materialized fixtures")
    args = parser.parse_args()

    run_id = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ") + "-" + uuid.uuid4().hex[:8]
    run_dir = RUNS / run_id
    run_dir.mkdir(parents=True, exist_ok=True)

    cases = build_cases(run_dir)
    results: list[dict] = []
    canary: dict = {
        "case_id": None,
        "result": "NOT_RUN",
        "note": "No passing case was available to invert.",
    }

    print(f"meta-audit run {run_id}")
    for case in cases:
        result, combined = execute(case, args.timeout)
        problems = check(result, case, combined)
        result["problems"] = problems
        result["result"] = "PASS" if not problems else "FAIL"
        results.append(result)
        print(
            f"  {case.case_id:<48} {result['result']:<4} "
            f"exit={result['exit']} expected={case.expected_exit}"
        )

        # Canary: on the first passing case, re-run the comparator with an
        # inverted exit code and an impossible token. Both must be detected.
        if canary["result"] == "NOT_RUN" and result["result"] == "PASS" and result["exit"] in (0, 1):
            inverted = replace(
                case,
                expected_exit=1 - result["exit"],
                expect=case.expect + ("__meta_audit_canary_token__",),
            )
            detected = check(result, inverted, combined)
            canary = {
                "case_id": case.case_id,
                "actual_exit": result["exit"],
                "inverted_expected_exit": 1 - result["exit"],
                "injected_token": "__meta_audit_canary_token__",
                "detected_problems": detected,
                "result": "PASS" if len(detected) >= 2 else "FAIL",
                "note": (
                    "The comparator must detect both the inverted exit code and the "
                    "injected token. Fewer than two detections means the engine is "
                    "not sensitive to one of its checks."
                ),
            }

    failed = [r for r in results if r["result"] != "PASS"]
    verdict = "PASS" if not failed and canary["result"] == "PASS" else "FAIL"
    exit_code = 0 if verdict == "PASS" else (2 if canary["result"] == "FAIL" else 1)

    receipt = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "run_id": run_id,
        "commit": git_commit(),
        "tree_dirty": git_dirty(),
        "reproduce": "python tools/meta_audit/run_meta_audit.py",
        "python": sys.version.split()[0],
        "platform": sys.platform,
        "driver": "tools/meta_audit/run_meta_audit.py",
        "driver_sha256": sha256_file(Path(__file__).resolve()),
        "contract": (
            "Every case invokes the real gate as a subprocess. A negative fixture "
            "must be rejected; a positive fixture must be accepted. The canary "
            "proves the comparator detects an injected mismatch."
        ),
        "cases": results,
        "canary": canary,
        "gates": [
            {"path": rel(path), "sha256": sha256_file(path)} for path in GATES
        ],
        "not_covered": NOT_COVERED,
        "known_boundaries": KNOWN_BOUNDARIES,
        "method_notes": METHOD_NOTES,
        "summary": {
            "cases": len(results),
            "passed": len(results) - len(failed),
            "failed": len(failed),
            "not_covered": len(NOT_COVERED),
            "gates_covered": sorted({r["gate"] for r in results}),
            "run_dir_retained": bool(args.keep),
        },
        "verdict": verdict,
    }
    write_receipt(receipt)

    print()
    print(f"  canary: {canary['result']} ({canary.get('case_id')})")
    print(f"  not covered: {len(NOT_COVERED)} gate(s)")
    print(f"VERDICT: {verdict}")
    print(f"receipt: {rel(RECEIPT_JSON)}")

    if not args.keep:
        shutil.rmtree(run_dir, ignore_errors=True)
    else:
        print(f"fixtures kept: {rel(run_dir)}")

    return exit_code


if __name__ == "__main__":
    sys.exit(main())
