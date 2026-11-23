# Claim audit — RH/GRH claim note and Masullo manuscript (2026-11-23)

Fail-closed, local-only audit of two documents:

| Input | Pages | Bytes | SHA-256 |
|---|---:|---:|---|
| `remark.pdf` | 4 | 245,114 | `3fc97784b71ddd44ff8aa0a177e99622a1c61b13cfa843a0989ee4a7a0cfeb8d` |
| `the-music-of-the-primes.pdf` | 940 | 6,756,996 | `e039d3f6cf0a4b14f03c7edb85097752dd65c0a2fe543c76fe992be234f97bf5` |

No network access was performed. Text was extracted in memory with PyMuPDF.

## Verdict

**`UNVERIFIED`.** RH and GRH remain **OPEN**. The audit does not certify either
claim, and it does not treat a finite certificate as a continuum proof.

## Claims and classification

| ID | Claim | Source | Classification |
|---|---|---|---|
| C1 | The Riemann Hypothesis has been proved. | `remark.pdf` p.1 | `OPEN` |
| C2 | The Generalized Riemann Hypothesis follows by the same method. | `remark.pdf` p.1 | `OPEN` |
| C3 | The manuscript proves the main theorems on the location of Hecke L-function zeros. | manuscript ch.13 | `OPEN` |

### C1/C2 — proof object is external

`remark.pdf` p.1 states a proof and adds that the arguments were “formalized
without assumptions”. The only proof object offered is the external archive

```
https://alpo.ge/lean.tar.gz.part01 … .part14
```

No part is present in this workspace. Without those sources there is nothing to
run `lake env lean` on, nothing to inspect with `#print axioms`, and nothing for
the anti-circularity gate to scan. A URL is not a certificate.

### C3 — the manuscript's main theorem is a placeholder

Chapter 13 is titled “Main Theorems on the location of the zeros” (p.522). The
actual page reads:

> `Theorem 13.3.1.2 (Divisor of L(s, χ)).`

and stops. Its footnotes are:

> `2Insert statement.`
> `3State and prove the Main Theorems, also explaining how to deduce them …`

`Theorem ??` occurs three times (pp.522, 528, 533). Sections 13.1 and 13.2 have
headings but no body. The book ends at the bibliography. The document therefore
does not contain the statement or proof it is cited for.

Machine-readable receipts: `claims.json`, `placeholder_scan.json`.

## What is formally checked

`lean/spec_v4/ClaimAuditBoundary.lean` — scope marker
`FORMAL_FINITE_THEOREM`. It proves only finite/rational boundary facts:

1. `zero_mem_Icc_iff` — exact rational membership in a closed interval.
2. `strict_pos_lower_excludes_zero` / `strict_neg_upper_excludes_zero` — a
   window strictly away from zero cannot contain zero.
3. `finite_audit_not_global` — enlarging a finite audited set by one point with
   `re z ≠ 1/2` increases its cardinality by one and breaks the critical-line
   property. This is the formal gap between a finite window check and RH.

Compile:

```powershell
cd lean
lake env lean spec_v4\ClaimAuditBoundary.lean
```

Observed axiom footprint:

```
zero_mem_Icc_iff:                  [propext, Classical.choice, Quot.sound]
strict_pos_lower_excludes_zero:    [propext, Classical.choice, Quot.sound]
strict_neg_upper_excludes_zero:    [propext, Classical.choice, Quot.sound]
finite_audit_not_global:           [propext, Classical.choice, Quot.sound]
```

No `sorry`, `admit`, `axiom`, `native_decide`, or other trust token.

## Reproduce the text audit

```powershell
python reports\claim_audit_masullo_2026-11-23\audit_claims.py --pdf-dir D:\Downloads
```

The script pins both SHA-256 digests, refuses to run on a mismatch, and exits
non-zero if the claim note or the unfinished-theorem markers are absent. Exit 0
means the audit completed; it does not mean the claims are true.

## Negative controls

`negative_control.py` runs the real audit against two deliberately broken
inputs and records the exit codes it actually observed:

```powershell
python reports\claim_audit_masullo_2026-11-23\negative_control.py --pdf-dir D:\Downloads
```

Observed receipt (`negative_controls.json`):

| Control | Expected | Observed | OK |
|---|---:|---:|---|
| `missing_input` (empty directory) | 2 | 2 | yes |
| `tampered_digest` (one byte appended) | 2 | 2 | yes |

Both controls fail closed. If the pristine `remark.pdf` is unavailable the
control script itself exits 2 instead of reporting success.

## Scope boundary

Math 3.0 verifies finite-lattice objects. It cannot turn a finite window check
into a proof of a statement quantified over all zeros. The repository already
records this boundary in
`lean/spec_v4/bridges/GuinandWeilSpectralBridge.lean:24`:

> This module … does **not** claim a proof of the Riemann Hypothesis; RH
> remains OPEN.

Any future upgrade of C1/C2 requires the 14-part Lean archive to be placed
locally and checked with `lake env lean`, `#print axioms`, and the
anti-circularity gate. Until then the classification stays `OPEN`.
