#!/usr/bin/env python3
"""Z3-assisted discovery of polynomial Erdős--Straus witnesses.

For a target arithmetic progression ``n = M*k + r`` we search for

    x(k) = a0 + a1*k,  y(k) = b0 + b1*k + b2*k^2,  z(k) = c0 + c1*k + c2*k^2

such that the division-free identity

    4*x*y*z = n*(y*z + x*z + x*y)

holds as a polynomial identity in ``k`` and all three polynomials are positive
for ``k >= 0``.  The unknowns ``c_i`` enter linearly, so Z3 solves the sampled
coefficient equations with linear integer arithmetic.  SymPy then proves the
identity exactly and checks nonnegative coefficients.

The script is deliberately small and deterministic.  It does not search the
whole coefficient lattice; it verifies candidate numerator shapes suggested by
the standard unit-fraction splitting heuristic, and it reports the residue
classes that the resulting families cover modulo 24.
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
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


def find_z(
    M: int,
    r: int,
    x_coeffs: list[int],
    y_coeffs: list[int],
    z_degree: int,
) -> list[int] | None:
    """Solve for z coefficients from sampled values of the difference."""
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


def nonnegative_coeffs(coeffs: list[int]) -> bool:
    return all(c >= 0 for c in coeffs)


FAMILIES = [
    # label, M, r, x coefficients (constant, k), y coefficients, z degree
    ("12k+5", 12, 5, [2, 4], [5, 12], 2),
    ("12k+9", 12, 9, [6, 8], [6, 8], 1),
    ("24k+13", 24, 13, [4, 6], [26, 87, 72], 2),
    ("24k+17", 24, 17, [6, 8], [17, 24], 2),
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=None)
    args = parser.parse_args()

    records = []
    covered: set[int] = set()
    for label, M, r, x_coeffs, y_coeffs, z_degree in FAMILIES:
        z_coeffs = find_z(M, r, x_coeffs, y_coeffs, z_degree)
        if z_coeffs is None:
            raise SystemExit(f"no polynomial witness found for {label}")
        exact = exact_identity(M, r, x_coeffs, y_coeffs, z_coeffs)
        positive = (
            nonnegative_coeffs(x_coeffs)
            and nonnegative_coeffs(y_coeffs)
            and nonnegative_coeffs(z_coeffs)
            and x_coeffs[0] > 0
            and y_coeffs[0] > 0
            and z_coeffs[0] > 0
        )
        residues = sorted({r % 24, (r + M) % 24}) if M == 12 else [r % 24]
        covered.update(residues)
        record = {
            "label": label,
            "n": f"{M}*k + {r}",
            "x": poly_str(x_coeffs),
            "y": poly_str(y_coeffs),
            "z": poly_str(z_coeffs),
            "exact_polynomial_identity": exact,
            "positive_for_k_ge_0": positive,
            "mod24_residues": residues,
        }
        records.append(record)
        print(f"[{label}] x = {record['x']}")
        print(f"          y = {record['y']}")
        print(f"          z = {record['z']}")
        print(f"          exact identity: {exact}; positive: {positive}; residues mod 24: {residues}")

    baseline = {r for r in range(24) if r % 4 in (0, 2, 3)}
    union = baseline | covered
    print(f"\nbaseline residues mod 24: {sorted(baseline)}")
    print(f"new residues mod 24:      {sorted(covered)}")
    print(f"union:                    {len(union)}/24 = {100.0 * len(union) / 24:.2f}%")
    print(f"remaining:                {sorted(set(range(24)) - union)}")

    payload = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "Z3 linear coefficient solve + SymPy exact polynomial verification",
        "families": records,
        "baseline_residues_mod24": sorted(baseline),
        "new_residues_mod24": sorted(covered),
        "covered_residues_mod24": sorted(union),
        "coverage": {
            "covered": len(union),
            "total": 24,
            "percent": round(100.0 * len(union) / 24, 2),
            "remaining": sorted(set(range(24)) - union),
        },
        "note": "24k+17 is a sub-progression of 12k+5; it does not add a new residue class.",
    }
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        print(f"\nreceipt: {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
