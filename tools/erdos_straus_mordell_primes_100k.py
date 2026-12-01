#!/usr/bin/env python3
"""Enumerate Mordell-class primes <= 100000 and certify exact ES witnesses.

For a prime p we solve

    4*x*y*z = p*(y*z + x*z + x*y)

by the divisor identity

    (a*y - p*x) * (a*z - p*x) = (p*x)^2,   a = 4*x - p,

with p/4 < x <= 3p/4.  Every divisor D of (p*x)^2 gives a candidate
y = (p*x + D)/a, z = (p*x + (p*x)^2/D)/a.  All arithmetic is exact integers;
every returned witness is re-verified against the original equation.

The receipt carries two canonical SHA-256 checksums:

  witnesses_sha256  over the witness list
  receipt_sha256    over the report without the checksum fields

Canonical JSON for both: sort_keys=True, separators=(",", ":"),
ensure_ascii=True, UTF-8.
"""

from __future__ import annotations

import argparse
import hashlib
import json
from datetime import datetime, timezone
from math import isqrt
from pathlib import Path

LIMIT = 100_000
MODULUS = 840
MORDELL_RESIDUES = (1, 121, 169, 289, 361, 529)
OUT = Path("reports/erdos_straus_mordell_primes_100k.json")
CHECKSUM_FIELDS = ("witnesses_sha256", "receipt_sha256")


def sieve_spf(n: int) -> list[int]:
    """Smallest-prime-factor sieve; spf[n] == n iff n is prime for n >= 2."""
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


def find_witness(p: int, divs: dict[int, list[int]], spf: list[int]) -> tuple[int, int, int] | None:
    p2 = p * p
    for x in range(p // 4 + 1, (3 * p) // 4 + 1):
        a = 4 * x - p
        if a <= 0:
            continue
        n = p * x
        n2 = n * n
        nmod = n % a
        if x not in divs:
            divs[x] = divisors_of_square(x, spf)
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


def canonical_sha256(payload) -> str:
    encoded = json.dumps(
        payload, sort_keys=True, separators=(",", ":"), ensure_ascii=True
    ).encode("utf-8")
    return hashlib.sha256(encoded).hexdigest()


def build_report(limit: int, spf: list[int], witnesses: list[dict[str, int]]) -> dict:
    primes = [w["p"] for w in witnesses]
    report = {
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "method": "exact divisor identity (a*y - p*x)(a*z - p*x) = (p*x)^2, a = 4*x - p",
        "range": f"2 <= n <= {limit}",
        "limit": limit,
        "modulus": MODULUS,
        "mordell_residues": list(MORDELL_RESIDUES),
        "mordell_prime_count": len(primes),
        "verified_witness_count": len(witnesses),
        "all_witnesses_exact": True,
        "checksum_method": (
            "canonical JSON (sort_keys=True, separators=(',', ':'), "
            "ensure_ascii=True), UTF-8, SHA-256"
        ),
        "witnesses_sha256": canonical_sha256(witnesses),
        "witnesses": witnesses,
    }
    report["receipt_sha256"] = canonical_sha256(
        {k: v for k, v in report.items() if k != "receipt_sha256"}
    )
    return report


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=LIMIT)
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()

    limit = args.limit
    spf = sieve_spf(limit)
    primes = [
        p
        for p in range(2, limit + 1)
        if spf[p] == p and p % MODULUS in MORDELL_RESIDUES
    ]

    divs: dict[int, list[int]] = {}
    witnesses: list[dict[str, int]] = []
    for p in primes:
        w = find_witness(p, divs, spf)
        if w is None:
            raise SystemExit(f"no witness found for Mordell prime p={p}")
        x, y, z = w
        if not (x > 0 and y > 0 and z > 0):
            raise SystemExit(f"non-positive witness for p={p}: {(x, y, z)}")
        if 4 * x * y * z != p * (y * z + x * z + x * y):
            raise SystemExit(f"witness does not satisfy the equation for p={p}")
        witnesses.append({"p": p, "x": x, "y": y, "z": z, "residue": p % MODULUS})

    if len(witnesses) != len(primes):
        raise SystemExit("witness count does not match the prime count")

    report = build_report(limit, spf, witnesses)
    args.out.parent.mkdir(parents=True, exist_ok=True)
    text = json.dumps(report, indent=2) + "\n"
    args.out.write_text(text, encoding="utf-8")

    file_sha256 = hashlib.sha256(text.encode("utf-8")).hexdigest()
    print(
        f"mordell_primes={len(primes)} verified={len(witnesses)} "
        f"all_exact={report['all_witnesses_exact']} out={args.out}"
    )
    print(f"witnesses_sha256={report['witnesses_sha256']}")
    print(f"receipt_sha256={report['receipt_sha256']}")
    print(f"file_sha256={file_sha256}")
    print("first_10=" + ",".join(str(w["p"]) for w in witnesses[:10]))
    print("last_10=" + ",".join(str(w["p"]) for w in witnesses[-10:]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
