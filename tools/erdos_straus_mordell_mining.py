#!/usr/bin/env python3
"""Search for polynomial Erdős–Straus witnesses inside Mordell classes.

Witness shapes searched (n = M*k + r):

  Case Q: x = a*k+b, y = c*k+d, z = e*k^2+f*k+g
      forces 1/a + 1/c = 4/M, so a = s+u, c = s+v with s = M/4, u*v = s^2.

  Case L: x = a*k+b, y = c*k+d, z = e*k+g
      forces 1/a + 1/c + 1/e = 4/M.

For each candidate leading coefficients the constant terms b,d are brute-forced;
g follows from the k^0 coefficient and remaining coefficients are checked with
exact integer arithmetic. No sampling, no floating point.
"""

import argparse
import json
import math
from datetime import datetime, timezone
from pathlib import Path


def divisors(n: int) -> list[int]:
    out = []
    for i in range(1, math.isqrt(n) + 1):
        if n % i == 0:
            out.append(i)
            if i != n // i:
                out.append(n // i)
    return sorted(out)


def verify_q(M, r, a, b, c, d, e, f, g) -> bool:
    """4*x*y*z = n*(y*z+x*z+x*y) for z quadratic, by exact coefficients.

    All coefficient lists are LOW-to-HIGH (constant first).
    """
    P = [b * d, a * d + b * c, a * c]          # x*y, degree 2
    Z = [g, f, e]                              # z, degree 2
    L = [0] * 5
    for i in range(3):
        for j in range(3):
            L[i + j] += 4 * P[i] * Z[j]
    S = [0] * 4
    for poly in (P, [b*g, a*g+b*f, a*f+b*e, a*e], [d*g, c*g+d*f, c*f+d*e, c*e]):
        for i, v in enumerate(poly):
            S[i] += v
    R = [0] * 5
    for i in range(4):
        R[i] += r * S[i]
        R[i + 1] += M * S[i]
    return L == R


def verify_l(M, r, a, b, c, d, e, g) -> bool:
    """Same identity for z linear; coefficient lists LOW-to-HIGH."""
    P = [b * d, a * d + b * c, a * c]
    Z = [g, e]
    L = [0] * 4
    for i in range(3):
        for j in range(2):
            L[i + j] += 4 * P[i] * Z[j]
    S = [0] * 3
    for poly in (P, [b*g, a*g+b*e, a*e], [d*g, c*g+d*e, c*e]):
        for i, v in enumerate(poly):
            S[i] += v
    R = [0] * 4
    for i in range(3):
        R[i] += r * S[i]
        R[i + 1] += M * S[i]
    return L == R


def search_q(M: int, r: int, bmax: int) -> list[dict]:
    assert M % 4 == 0
    s = M // 4
    found = []
    for u in divisors(s * s):
        v = (s * s) // u
        a, c = s + u, s + v
        T = a + c
        Mac = M * a * c
        for b in range(1, bmax + 1):
            for d in range(1, bmax + 1):
                A = 4 * v * b + 4 * u * d - r * T
                B = 4 * b * d - r * (b + d)
                if A <= 0 or B <= 0 or Mac % A or (r * b * d) % B:
                    continue
                e = Mac // A
                g = (r * b * d) // B
                num = M * (a * d + b * c) + r * a * c - B * e
                if num % A:
                    continue
                f = num // A
                if min(e, f, g) <= 0:
                    continue
                if verify_q(M, r, a, b, c, d, e, f, g):
                    found.append({
                        "case": "Q", "a": a, "b": b, "c": c, "d": d,
                        "e": e, "f": f, "g": g,
                    })
                    return found
    return found


def search_l(M: int, r: int, amax: int, bmax: int) -> list[dict]:
    found = []
    triples = []
    for a in range(1, amax + 1):
        for c in range(1, amax + 1):
            den = 4 * a * c - M * (a + c)
            if den <= 0 or (M * a * c) % den:
                continue
            e = (M * a * c) // den
            if e > 0:
                triples.append((a, c, e))
    for a, c, e in triples:
        for b in range(1, bmax + 1):
            for d in range(1, bmax + 1):
                B = 4 * b * d - r * (b + d)
                if B <= 0 or (r * b * d) % B:
                    continue
                g = (r * b * d) // B
                if g <= 0:
                    continue
                if verify_l(M, r, a, b, c, d, e, g):
                    found.append({
                        "case": "L", "a": a, "b": b, "c": c, "d": d,
                        "e": e, "g": g,
                    })
                    return found
    return found


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--m", type=int, default=840)
    ap.add_argument("--residues", type=int, nargs="+", default=[121, 169, 289, 361, 529, 841])
    ap.add_argument("--bmax", type=int, default=300)
    ap.add_argument("--amax", type=int, default=1500)
    ap.add_argument("--output", type=Path)
    args = ap.parse_args()

    results = []
    for r in args.residues:
        q = search_q(args.m, r, args.bmax)
        l = search_l(args.m, r, args.amax, args.bmax)
        entry = {"r": r, "case_q": q, "case_l": l, "found": bool(q or l)}
        results.append(entry)
        print(f"n = {args.m}*k + {r}: Q={bool(q)} L={bool(l)}")
        if q:
            print(f"   Q witness: {q[0]}")
        if l:
            print(f"   L witness: {l[0]}")

    payload = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "exact integer coefficient algebra; SymPy-free full coefficient verification",
        "modulus": args.m,
        "bmax": args.bmax,
        "amax": args.amax,
        "results": results,
        "note": "Negative search in these boxes is not an impossibility proof.",
    }
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
