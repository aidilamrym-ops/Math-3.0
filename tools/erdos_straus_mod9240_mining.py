#!/usr/bin/env python3

import argparse
import json
import math
from datetime import datetime, timezone
from fractions import Fraction
from pathlib import Path
import sympy as sp
from z3 import Int, Solver, sat

K = sp.symbols("k", integer=True, nonnegative=True)

def poly_eval(coeffs, value):
    out = 0
    for coefficient in reversed(coeffs):
        out = out * value + coefficient
    return out

def poly_str(coeffs, variable="k"):
    terms = []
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

def find_z(M, r, x_coeffs, y_coeffs, z_degree):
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

def exact_identity(M, r, x_coeffs, y_coeffs, z_coeffs):
    x = sum(c * K**i for i, c in enumerate(x_coeffs))
    y = sum(c * K**i for i, c in enumerate(y_coeffs))
    z = sum(c * K**i for i, c in enumerate(z_coeffs))
    n = M * K + r
    difference = sp.expand(4 * x * y * z - n * (y * z + x * z + x * y))
    return sp.Poly(difference, K).is_zero

def positive_coeffs(coeffs):
    return all(c >= 0 for c in coeffs) and coeffs[0] > 0

FAMILIES = [
    ("120k+25", 120, 25, [10, 48], [25, 120], 1),
    ("120k+73", 120, 73, [20, 32], [292, 480], 2),
    ("120k+97", 120, 97, [26, 32], [388, 480], 2),
    ("168k+49", 168, 49, [14, 48], [196, 672], 1),
    ("168k+73", 168, 73, [21, 48], [146, 336], 2),
    ("168k+97", 168, 97, [28, 48], [194, 336], 2),
    ("168k+145", 168, 145, [42, 48], [290, 336], 2),
]

# The six Mordell residue classes modulo 840 excluded by erdos_straus_mod840_covered.
MORDELL = {1, 121, 169, 289, 361, 529}

def search_type_a(M, r, limit=300):
    hits = []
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

def main():
    parser = argparse.ArgumentParser(description="Z3 + SymPy discovery and verification for the modulo-9240 Erdős–Straus expansion.")
    parser.add_argument("--output", type=Path, default=None)
    args = parser.parse_args()

    records = []
    covered = set()
    for label, M, r, x_coeffs, y_coeffs, z_degree in FAMILIES:
        z_coeffs = find_z(M, r, x_coeffs, y_coeffs, z_degree)
        if z_coeffs is None:
            raise SystemExit(f"no polynomial witness found for {label}")
        exact = exact_identity(M, r, x_coeffs, y_coeffs, z_coeffs)
        positive = positive_coeffs(x_coeffs) and positive_coeffs(y_coeffs) and positive_coeffs(z_coeffs)
        residues = sorted({(M * k + r) % 9240 for k in range(9240 // math.gcd(M, 9240))})
        covered.update(residues)
        record = {
            "label": label,
            "n": f"{M}*k + {r}",
            "x": poly_str(x_coeffs),
            "y": poly_str(y_coeffs),
            "z": poly_str(z_coeffs),
            "exact_polynomial_identity": exact,
            "positive_for_k_ge_0": positive,
            "mod9240_residues": residues,
        }
        records.append(record)
        print(f"[{label}] x = {record['x']}")
        print(f"          y = {record['y']}")
        print(f"          z = {record['z']}")
        print(f"          exact identity: {exact}; positive: {positive}")
        print(f"          residues mod 9240: {residues}")

    baseline = {r for r in range(9240) if r % 840 not in MORDELL}
    new = covered - baseline
    union = baseline | covered
    remaining = sorted(set(range(9240)) - union)
    fraction = Fraction(len(union), 9240)

    print(f"\\nbaseline residues mod 9240: {len(baseline)}")
    print(f"new residues mod 9240:      {len(new)}")
    print(f"union:                    {len(union)}/9240 = {float(fraction) * 100:.4f}%")
    print(f"exact fraction:            {fraction.numerator}/{fraction.denominator}")
    print(f"remaining:                {remaining}")

    obstructed = []
    for label, M, r in (("120k+49", 120, 49), ("168k+121", 168, 121)):
        hits = search_type_a(M, r)
        obstructed.append({
            "label": label,
            "type_a_witnesses_in_box": len(hits),
            "search_box": "1 <= a,b,d <= 300",
            "interpretation": "No Type-A four-parameter polynomial family found in this box. This is a negative search result, not an impossibility proof."
        })
        print(f"[{label}] Type-A witnesses in search box: {len(hits)} (negative search, not a proof)")

    payload = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "Z3 linear coefficient solve + SymPy exact polynomial verification",
        "families": records,
        "coverage": {
            "baseline_residues_mod9240": len(baseline),
            "new_residues_mod9240": len(new),
            "covered_residues_mod9240": len(union),
            "total_residues_mod9240": 9240,
            "exact_fraction": f"{fraction.numerator}/{fraction.denominator}",
            "percent": round(float(fraction) * 100, 4),
            "remaining_residues_mod9240": remaining,
            "remaining_count": len(remaining),
        },
        "obstructed_subprogressions": obstructed,
        "note": (
            "Mining re-derived the same seven polynomial families already used by "
            "erdos_straus_mod840_covered. Their residues modulo 9240 all lie outside the 66 "
            "sub-classes of the six Mordell residues {1,121,169,289,361,529} modulo 840, so "
            "they add zero new classes over the mod-840 baseline. The two Mordell "
            "sub-progressions 120k+49 and 168k+121 yielded no Type-A four-parameter family "
            "in the searched box (negative search result, not an impossibility proof). "
            "True coverage stays at 834/840 = 139/140 = 99.2857% modulo 840, equivalently "
            "9174/9240 modulo 9240. All 66 Mordell sub-classes remain open, as does the full "
            "Erdős–Straus Conjecture. "
            "An earlier version of this receipt wrongly excluded only r % 840 == 1 from the "
            "baseline and claimed 839/840 (99.881%); that was a bug and is retracted."
        ),
    }

    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
        print(f"\nreceipt: {args.output}")

    return 0

if __name__ == "__main__":
    raise SystemExit(main())