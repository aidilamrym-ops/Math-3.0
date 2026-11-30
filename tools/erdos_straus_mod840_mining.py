#!/usr/bin/env python3
"""Z3 + SymPy discovery and verification for the modulo-840 Erdős--Straus expansion.

The script has three jobs:

1. For each proposed affine progression ``n = M*k + r`` it fixes the two
   witness polynomials ``x(k)`` and ``y(k)`` and asks Z3 to solve the linear
   coefficient system for ``z(k)`` in the division-free identity

       4*x*y*z = n*(y*z + x*z + x*y).

2. SymPy proves the resulting identity exactly as a polynomial in ``k`` and
   checks that all coefficients are nonnegative with a positive constant term,
   so the witness is positive for every ``k >= 0``.

3. It enumerates the residue classes modulo ``840`` covered by the seven
   proved families together with the earlier 23/24 baseline, and reports the
   exact union.  No count is hard-coded.

The two requested sub-progressions ``120k + 49`` and ``168k + 121`` are also
searched in Mordell's four-parameter Type-A box.  No witness is found there;
the script reports that negative search result rather than inventing a family.
"""

from __future__ import annotations

import argparse
import json
import math
from datetime import datetime, timezone
from fractions import Fraction
from pathlib import Path

import sympy as sp
from z3 import Int, Solver, sat


K = sp.symbols("k", integer=True, nonnegative=True)


def poly_eval(coeffs: list[int], value: int) -> int:
    out = 0
    for coefficient in reversed(coeffs):
        out = out * value + coefficient
    return out


def poly_str(coeffs: list[int], variable: str = "k") -> str:
    terms: list[str] = []
    for power, coefficient in enumerate(coeffs):
        if coefficient == 0:
            continue
        if power == 0:
            terms.append(str(coefficient))
        elif power == 1:
            terms.append(f"{coefficient}*{variable}")
        else:
            terms.append(f"{coefficient}*{variable}^{power}")
    return " + ".join(terms) if terms else "0"


def find_z(M: int, r: int, x_coeffs: list[int], y_coeffs: list[int], z_degree: int) -> list[int] | None:
    """Solve for z coefficients from enough exact samples of the identity."""
    z = [Int(f"z{i}") for i in range(z_degree + 1)]
    solver = Solver()
    sample_count = len(x_coeffs) + len(y_coeffs) + z_degree + 1
    for sample in range(sample_count):
        xv = poly_eval(x_coeffs, sample)
        yv = poly_eval(y_coeffs, sample)
        nv = M * sample + r
        zv = sum(z[i] * sample**i for i in range(z_degree + 1))
        solver.add(4 * xv * yv * zv == nv * (yv * zv + xv * zv + xv * yv))
    solver.add(z[z_degree] > 0)
    for coefficient in z:
        solver.add(coefficient >= 0)
    if solver.check() != sat:
        return None
    model = solver.model()
    return [model.eval(coefficient).as_long() for coefficient in z]


def exact_identity(M: int, r: int, x_coeffs: list[int], y_coeffs: list[int], z_coeffs: list[int]) -> bool:
    x = sum(c * K**i for i, c in enumerate(x_coeffs))
    y = sum(c * K**i for i, c in enumerate(y_coeffs))
    z = sum(c * K**i for i, c in enumerate(z_coeffs))
    n = M * K + r
    difference = sp.expand(4 * x * y * z - n * (y * z + x * z + x * y))
    return sp.Poly(difference, K).is_zero


def positive_coeffs(coeffs: list[int]) -> bool:
    return all(c >= 0 for c in coeffs) and coeffs[0] > 0


FAMILIES = [
    # label, M, r, x (constant, k), y (constant, k), z degree
    ("120k+25", 120, 25, [10, 48], [25, 120], 1),
    ("120k+73", 120, 73, [20, 32], [292, 480], 2),
    ("120k+97", 120, 97, [26, 32], [388, 480], 2),
    ("168k+49", 168, 49, [14, 48], [196, 672], 1),
    ("168k+73", 168, 73, [21, 48], [146, 336], 2),
    ("168k+97", 168, 97, [28, 48], [194, 336], 2),
    ("168k+145", 168, 145, [42, 48], [290, 336], 2),
]


def search_type_a(M: int, r: int, limit: int = 300) -> list[tuple[int, int, int]]:
    """Search the four-parameter identity  a*N + b + c = 4*a*b*c*d.

    With a, b, d constant and c linear in k this gives
    D = 4*a*b*d - 1 dividing both a*M and a*r + b.
    """
    hits: list[tuple[int, int, int]] = []
    for a in range(1, limit + 1):
        for b in range(1, limit + 1):
            for d in range(1, limit + 1):
                D = 4 * a * b * d - 1
                if a * M % D or (a * r + b) % D:
                    continue
                c1 = a * M // D
                c0 = (a * r + b) // D
                if c1 > 0 and c0 > 0:
                    hits.append((a, b, d))
    return hits


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=None)
    args = parser.parse_args()

    records: list[dict] = []
    covered: set[int] = set()
    for label, M, r, x_coeffs, y_coeffs, z_degree in FAMILIES:
        z_coeffs = find_z(M, r, x_coeffs, y_coeffs, z_degree)
        if z_coeffs is None:
            raise SystemExit(f"no polynomial witness found for {label}")
        exact = exact_identity(M, r, x_coeffs, y_coeffs, z_coeffs)
        positive = (
            positive_coeffs(x_coeffs)
            and positive_coeffs(y_coeffs)
            and positive_coeffs(z_coeffs)
        )
        residues = sorted({
            (M * k + r) % 840 for k in range(840 // math.gcd(M, 840))
        })
        covered.update(residues)
        record = {
            "label": label,
            "n": f"{M}*k + {r}",
            "x": poly_str(x_coeffs),
            "y": poly_str(y_coeffs),
            "z": poly_str(z_coeffs),
            "exact_polynomial_identity": exact,
            "positive_for_k_ge_0": positive,
            "mod840_residues": residues,
        }
        records.append(record)
        print(f"[{label}] x = {record['x']}")
        print(f"          y = {record['y']}")
        print(f"          z = {record['z']}")
        print(f"          exact identity: {exact}; positive: {positive}")
        print(f"          residues mod 840: {residues}")

    baseline = {r for r in range(840) if r % 24 != 1}
    union = baseline | covered
    remaining = sorted(set(range(840)) - union)
    fraction = Fraction(len(union), 840)

    print(f"\nbaseline residues mod 840: {len(baseline)}")
    print(f"new residues mod 840:      {len(covered)}")
    print(f"union:                    {len(union)}/840 = {float(fraction) * 100:.4f}%")
    print(f"exact fraction:            {fraction.numerator}/{fraction.denominator}")
    print(f"remaining:                {remaining}")

    obstructed = []
    for label, M, r in (("120k+49", 120, 49), ("168k+121", 168, 121)):
        hits = search_type_a(M, r)
        obstructed.append({
            "label": label,
            "type_a_witnesses_in_box": len(hits),
            "search_box": "1 <= a,b,d <= 300",
            "interpretation": (
                "No Type-A four-parameter polynomial family found in this box. "
                "This is a negative search result, not an impossibility proof."
            ),
        })
        print(f"[{label}] Type-A witnesses in search box: {len(hits)} (negative search, not a proof)")

    payload = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "Z3 linear coefficient solve + SymPy exact polynomial verification",
        "families": records,
        "coverage": {
            "baseline_residues_mod840": len(baseline),
            "new_residues_mod840": len(covered),
            "covered_residues_mod840": len(union),
            "total_residues_mod840": 840,
            "exact_fraction": f"{fraction.numerator}/{fraction.denominator}",
            "percent": round(float(fraction) * 100, 4),
            "remaining_residues_mod840": remaining,
        },
        "obstructed_subprogressions": obstructed,
        "note": (
            "The seven proved families plus the 23/24 baseline cover 834 of 840 "
            "classes. The six remaining classes are 1, 121, 169, 289, 361, 529 "
            "modulo 840; they and the full Erdős--Straus conjecture remain OPEN."
        ),
    }
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        print(f"\nreceipt: {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
