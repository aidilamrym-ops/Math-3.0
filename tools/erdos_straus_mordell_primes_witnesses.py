#!/usr/bin/env python3
"""Enumerate Mordell-class primes <= 10000 and certify exact ES witnesses.

For a prime p we solve 4*x*y*z = p*(y*z + x*z + x*y) by the divisor identity

    (a*y - p*x) * (a*z - p*x) = (p*x)^2,   a = 4*x - p,

with p/4 < x <= 3p/4.  Every divisor D of (p*x)^2 gives a candidate
y = (p*x + D)/a, z = (p*x + (p*x)^2/D)/a.  All arithmetic is exact integers;
every returned witness is re-verified against the original equation.
"""

from __future__ import annotations

import argparse
import json
from datetime import datetime, timezone
from math import isqrt
from pathlib import Path

LIMIT = 10000
MODULUS = 840
MORDELL_RESIDUES = (1, 121, 169, 289, 361, 529)
OUT = Path("reports/erdos_straus_mordell_primes_10k.json")


def sieve_spf(n: int) -> list[int]:
    spf = list(range(n + 1))
    for i in range(2, isqrt(n) + 1):
        if spf[i] == i:
            for j in range(i * i, n + 1, i):
                if spf[j] == j:
                    spf[j] = i
    return spf


def divisors_of_square(n: int, spf: list[int]) -> list[int]:
    """All divisors of n^2, generated from the factorization of n."""
    factors: dict[int, int] = {}
    m = n
    while m > 1:
        p = spf[m]
        e = 0
        while m % p == 0:
            m //= p
            e += 1
        factors[p] = e
    divisors = [1]
    for p, e in factors.items():
        powers = [p**i for i in range(2 * e + 1)]
        divisors = [d * pw for d in divisors for pw in powers]
    return divisors


def is_prime(n: int) -> bool:
    if n < 2:
        return False
    for p in (2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37):
        if n % p == 0:
            return n == p
    d = 41
    while d * d <= n:
        if n % d == 0:
            return False
        d += 2
    return True


def find_witness(p: int, divs: dict[int, list[int]]) -> tuple[int, int, int] | None:
    p2 = p * p
    for x in range(p // 4 + 1, (3 * p) // 4 + 1):
        a = 4 * x - p
        n = p * x
        n2 = n * n
        nmod = n % a
        for d0 in divs[x]:
            for power in (1, p, p2):
                d = d0 * power
                if d > n:
                    continue
                if (nmod + d) % a:
                    continue
                other = n2 // d
                if (nmod + other) % a:
                    continue
                y = (n + d) // a
                z = (n + other) // a
                if 4 * x * y * z == p * (y * z + x * z + x * y):
                    return (x, y, z)
    return None


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=LIMIT)
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()

    limit = args.limit
    spf = sieve_spf((3 * limit) // 4 + 1)
    primes = [p for p in range(2, limit + 1) if is_prime(p) and p % MODULUS in MORDELL_RESIDUES]

    divs: dict[int, list[int]] = {}
    witnesses: list[dict[str, int]] = []
    for p in primes:
        for x in range(p // 4 + 1, (3 * p) // 4 + 1):
            if x not in divs:
                divs[x] = divisors_of_square(x, spf)
        w = find_witness(p, divs)
        if w is None:
            raise SystemExit(f"no witness found for Mordell prime p={p}")
        x, y, z = w
        assert 4 * x * y * z == p * (y * z + x * z + x * y)
        assert x > 0 and y > 0 and z > 0
        witnesses.append({"p": p, "x": x, "y": y, "z": z, "residue": p % MODULUS})

    report = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "exact divisor identity (a*y - p*x)(a*z - p*x) = (p*x)^2, a = 4*x - p",
        "limit": limit,
        "modulus": MODULUS,
        "mordell_residues": list(MORDELL_RESIDUES),
        "mordell_prime_count": len(primes),
        "verified_witness_count": len(witnesses),
        "all_witnesses_exact": True,
        "witnesses": witnesses,
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(f"mordell_primes={len(primes)} verified={len(witnesses)} out={args.out}")
    print("first_10=" + ",".join(str(w["p"]) for w in witnesses[:10]))


if __name__ == "__main__":
    main()
