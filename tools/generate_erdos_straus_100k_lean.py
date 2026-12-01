#!/usr/bin/env python3
"""Generate `ErdosStraus_MordellPrimes_100k.lean` from the witness receipt.

The generator is not a trust anchor: every emitted witness is re-checked by
Lean's `norm_num`, every composite candidate is re-checked by `norm_num`, and
every prime candidate is proved by its explicit witness.  A bug in this script
therefore produces a Lean failure, not a false PASS.

Layout: one lemma per Mordell residue class.  Each lemma carries its own witness
`have`s (40-50) and enumerates q = p / 840 in 0..119.  Splitting the enumeration
keeps the tactic context small enough that `lake env lean` stays well below the
per-file audit timeout.
"""

from __future__ import annotations

import argparse
import json
from math import isqrt
from pathlib import Path

RESIDUES = (1, 121, 169, 289, 361, 529)
MODULUS = 840
LIMIT = 100_000
DEFAULT_RECEIPT = Path("reports/erdos_straus_mordell_primes_100k.json")
DEFAULT_OUT = Path("lean/spec_v4/certificates/ErdosStraus_MordellPrimes_100k.lean")
Q_MAX = LIMIT // MODULUS  # 119


def sieve(n: int) -> list[bool]:
    prime = [True] * (n + 1)
    prime[0] = prime[1] = False
    for p in range(2, isqrt(n) + 1):
        if prime[p]:
            for multiple in range(p * p, n + 1, p):
                prime[multiple] = False
    return prime


def residue_lemma(r: int) -> str:
    return f"erdos_straus_residue_{r}_up_to_100000"


def witness_block(p: int, x: int, y: int, z: int, indent: str = "  ") -> list[str]:
    return [
        f"{indent}have h{p} : IsErdosStrausDecomposable {p} := by",
        f"{indent}  refine ⟨{x}, {y}, {z}, by norm_num, by norm_num, by norm_num, by norm_num⟩",
    ]


def build(receipt: dict) -> tuple[str, dict[str, int]]:
    limit = receipt["limit"]
    if limit != LIMIT:
        raise SystemExit(f"receipt limit {limit} != {LIMIT}")
    witnesses = receipt["witnesses"]
    if len(witnesses) != receipt["mordell_prime_count"]:
        raise SystemExit("witness count does not match mordell_prime_count")

    prime = sieve(limit)
    expected = {
        p for p in range(2, limit + 1) if prime[p] and p % MODULUS in RESIDUES
    }
    actual = {w["p"] for w in witnesses}
    if expected != actual:
        raise SystemExit(
            f"witness set mismatch: missing={sorted(expected - actual)[:10]} "
            f"extra={sorted(actual - expected)[:10]}"
        )
    for w in witnesses:
        p, x, y, z = w["p"], w["x"], w["y"], w["z"]
        if w["residue"] != p % MODULUS:
            raise SystemExit(f"bad residue for p={p}")
        if not (x > 0 and y > 0 and z > 0):
            raise SystemExit(f"non-positive witness for p={p}")
        if 4 * x * y * z != p * (y * z + x * z + x * y):
            raise SystemExit(f"bad witness for p={p}")

    by_residue: dict[int, list[dict]] = {r: [] for r in RESIDUES}
    by_p = {w["p"]: w for w in witnesses}
    for w in witnesses:
        by_residue[w["residue"]].append(w)
    for r in RESIDUES:
        by_residue[r].sort(key=lambda w: w["p"])

    lines: list[str] = []
    lines += [
        "import Mathlib.Tactic",
        "import spec_v4.certificates.ErdosStraus_RecursiveDescent",
        "",
        "/-!",
        "# ErdosStraus_MordellPrimes_100k.lean -- 500x bounded Erdős–Straus range",
        "",
        "Combines the conditional Mordell prime reduction theorem with exact witness",
        f"certificates for every Mordell-class prime p <= {limit:,}.",
        "",
        "## Epistemic Boundary: FORMAL_FINITE_THEOREM",
        f"Scope: FORMAL_FINITE_THEOREM -- `erdos_straus_all_integers_up_to_{limit}` proves",
        f"`∀ n, 2 ≤ n → n ≤ {limit} → IsErdosStrausDecomposable n` unconditionally.",
        "This is a 500x upgrade of the legacy n <= 200 explicit range. Witnesses are",
        f"stored only for the {len(witnesses)} Mordell-class primes <= {limit:,}; every other",
        "integer in the range is handled by the general residue families or",
        "multiplicative scaling. The unbounded conjecture",
        "`∀ n ≥ 2, IsErdosStrausDecomposable n` stays OPEN.",
        "-/",
        "",
        "namespace Math30.Certificates",
        "",
    ]

    counts = {"exact": 0, "norm_num": 0, "out_of_range": 0}
    for r in RESIDUES:
        ws = by_residue[r]
        lines += [
            f"/-- Mordell residue {r} mod 840: every prime p ≤ {limit:,} in this class is",
            "decomposable. The enumeration covers q = p / 840 ∈ [0, 119]; composite",
            "candidates are discharged by `norm_num at hp_prime`.",
            "-/",
            f"theorem {residue_lemma(r)} (p : ℕ) (hp_le : p ≤ {limit})",
            f"    (hp_prime : Nat.Prime p) (hr : p % {MODULUS} = {r}) :",
            "    IsErdosStrausDecomposable p := by",
        ]
        for w in ws:
            lines += witness_block(w["p"], w["x"], w["y"], w["z"])
        lines += [
            "  let q := p / 840",
            f"  have hq_le : q ≤ {Q_MAX} := by",
            f"    have h_p_le : p ≤ {limit} := hp_le",
            "    dsimp [q]",
            "    omega",
            "  have hdecomp : p = 840 * q + p % 840 := by",
            "    dsimp [q]",
            "    rw [Nat.mul_comm]",
            "    exact (by simp [Nat.mul_comm, Nat.div_add_mod])",
            "  rw [hr] at hdecomp",
            "  interval_cases q",
        ]
        for q in range(Q_MAX + 1):
            candidate = MODULUS * q + r
            if candidate > limit:
                lines += [
                    f"  · have hp_eq : p = {candidate} := by omega",
                    "    exfalso",
                    "    omega",
                ]
                counts["out_of_range"] += 1
            elif candidate in by_p:
                lines += [
                    f"  · have hp_eq : p = {candidate} := by omega",
                    "    subst p",
                    f"    exact h{candidate}",
                ]
                counts["exact"] += 1
            else:
                lines += [
                    f"  · have hp_eq : p = {candidate} := by omega",
                    "    subst p",
                    "    norm_num at hp_prime",
                ]
                counts["norm_num"] += 1
        lines += [""]

    lines += [
        "/-- Exact witness table: one decomposition per Mordell-class prime",
        f"    <= {limit:,}. -/",
        f"theorem erdos_straus_mordell_primes_up_to_{limit} (p : ℕ) (hp_le : p ≤ {limit})",
        "    (hp_prime : Nat.Prime p) (h_exc : IsMordellException p) :",
        "    IsErdosStrausDecomposable p := by",
        "  rcases h_exc with hr1 | hr121 | hr169 | hr289 | hr361 | hr529",
    ]
    for r in RESIDUES:
        lines.append(
            f"  · exact {residue_lemma(r)} p hp_le hp_prime hr{r}"
        )
    lines += [
        "",
        f"/-- Full bounded Erdős–Straus theorem: every `2 ≤ n ≤ {limit}` is decomposable. -/",
        f"theorem erdos_straus_all_integers_up_to_{limit} (n : ℕ) (hn2 : 2 ≤ n)",
        f"    (hn100 : n ≤ {limit}) : IsErdosStrausDecomposable n := by",
        "  rcases erdos_straus_mordell_prime_factor n hn2 with h_dec | ⟨p, hp, hpn, h_exc⟩",
        "  · exact h_dec",
        f"  · have hp_le : p ≤ {limit} := le_trans (Nat.le_of_dvd (by omega) hpn) hn100",
        "    exact erdos_straus_of_decomposable_divisor n p hpn hn2",
        f"      (erdos_straus_mordell_primes_up_to_{limit} p hp_le hp h_exc)",
        "",
    ]
    for r in RESIDUES:
        lines.append(f"#print axioms {residue_lemma(r)}")
    lines += [
        f"#print axioms erdos_straus_mordell_primes_up_to_{limit}",
        f"#print axioms erdos_straus_all_integers_up_to_{limit}",
        "",
        "end Math30.Certificates",
        "",
    ]

    if counts["exact"] != len(witnesses):
        raise SystemExit(f"exact branches {counts['exact']} != witnesses {len(witnesses)}")
    total = counts["exact"] + counts["norm_num"] + counts["out_of_range"]
    if total != len(RESIDUES) * (Q_MAX + 1):
        raise SystemExit(f"case count {total} != {len(RESIDUES) * (Q_MAX + 1)}")

    return "\n".join(lines), counts


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--receipt", type=Path, default=DEFAULT_RECEIPT)
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = ap.parse_args()

    receipt = json.loads(args.receipt.read_text(encoding="utf-8"))
    text, counts = build(receipt)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(text, encoding="utf-8")
    print(
        f"wrote {args.out} lines={text.count(chr(10))} "
        f"witnesses={receipt['mordell_prime_count']} "
        f"exact={counts['exact']} norm_num={counts['norm_num']} "
        f"out_of_range={counts['out_of_range']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
