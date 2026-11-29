# Claim audit — RH/GRH claim note and Masullo manuscript (2026-11-23)

Fail-closed, local-only audit of two documents:

| Input | Pages | Bytes | SHA-256 |
|---|---:|---:|---|
| `remark.pdf` | 4 | 245,114 | `3fc97784b71ddd44ff8aa0a177e99622a1c61b13cfa843a0989ee4a7a0cfeb8d` |
| `the-music-of-the-primes.pdf` | 940 | 6,756,996 | `e039d3f6cf0a4b14f03c7edb85097752dd65c0a2fe543c76fe992be234f97bf5` |

No network access was used for the text extraction. Text was extracted in memory with PyMuPDF.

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

### C4 — the manuscript itself treats GRH as a conjecture

`remark.pdf` says the method “easily extends much further, resolving the
so-called Generalized Riemann Hypothesis”. The manuscript does not agree.
Page 528 reads:

> `Conjecture 14.1.2.1 (GRH and GSH).` … (1) (GRH - Grand Riemann Hypothesis)
> All the zeros of the L-function L(s, π) are located on 1/2 + iR.

and later, on the same page:

> `Assuming Conjecture 14.1.2.1 and Conjecture 14.1.2.2, we will be proving that
> indeed the bound …`

So the manuscript uses GRH as an assumption, not as a theorem it has proved.
The audit verifies both phrases are present before recording the contradiction
(`claims.json → cross_check`).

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

`lean/spec_v4/ClaimGraphStatus.lean` — also `FORMAL_FINITE_THEOREM`. It
formalizes the rule the dependency audit applies:

1. `join_formal_iff` — the join of two statuses is `formal` iff both are.
2. `fold_formal_iff` — a dependency list folds to `formal` iff every element is.
3. `unresolved_dep_blocks_formal` — one unresolved dependency blocks a `formal`
   verdict.
4. `conditional_dep_blocks_formal` — likewise for a conditional dependency.

Observed axiom footprint: `[propext, Classical.choice, Quot.sound]` (the first
lemma uses `propext` only).

`lean/spec_v4/ClaimGraphFidelity.lean` — also `FORMAL_FINITE_THEOREM`. It
extends the status lattice with the fidelity rule the validator enforces:

1. `effective_join` — effective status is a lattice homomorphism for the claim
   join.
2. `formal_requires_reviewed` — an effective `formal` verdict requires
   `fidelity = reviewed`.
3. `unreviewed_blocks_formal` — `unreviewed` can never be formal.
4. `foldClaim_formal_iff` — a claim list is formal iff every element is formal
   and reviewed.
5. `unreviewed_dep_blocks_formal` — one unreviewed dependency blocks the whole
   list.

Observed axiom footprint: `[propext]` for the pointwise lemmas and
`[propext, Quot.sound]` for the fold lemmas.

## Dependency graph

`graph.json` records 15 nodes: the manuscript chain
(`MS12 → MS131`, `MS12 + MSWEIL → MS132 → MSCH13`), the GRH conjecture, the
external Lean archive and the two claim-note conclusions, plus six compiled
Lean declarations.

`tools/claim_graph.py` recomputes each node's effective status by joining its
declared status with its dependencies. A node declared `formal` must have:

- a declaration that exists in the cited Lean file;
- compile evidence with exit 0;
- an axiom footprint within `[propext, Classical.choice, Quot.sound]`;
- an effective status of `formal` (no open dependency anywhere upstream);
- `fidelity: reviewed` — a recorded comparison of the node's `statement` with the
  declaration's type, made by the auditor and bound to the reviewed bytes by a
  receipt (next section).

The last item exists because compilation and the axiom check do not establish
that a declaration's definitions carry the mathematics their names suggest. A
predicate can be defined as `fun _ _ _ => True` and still typecheck. The
validator cannot verify the comparison itself; it only refuses `formal` when the
comparison is absent or marked `unreviewed`. That limitation is deliberate and
is stated here rather than hidden behind the label.

### Fidelity receipts

`fidelity_receipts.json` binds each `fidelity: reviewed` label to concrete
bytes:

| Field | Meaning |
|---|---|
| `file`, `decl` | the reviewed Lean source and declaration |
| `file_sha256` | SHA-256 of the source with CRLF collapsed to LF |
| `statement_sha256` | SHA-256 of the node's statement string |
| `reviewed_at` | date the comparison was recorded |
| `checklist` | the three comparisons the reviewer asserts |

`tools/claim_graph.py` recomputes both digests and refuses `formal` when the
file, declaration, digest, date, or checklist is missing or differs. That proves
the reviewed bytes are unchanged; it does not prove the review was correct, and
the checklist is an assertion whose presence is checked, not its truth.

Receipts are written only with an explicit flag:

```powershell
python tools\fidelity_receipts.py --re-review
```

Without `--re-review` the generator refuses to bless added or changed bytes, so
an edit cannot silently refresh its own attestation. The script is idempotent
when nothing changed, and `fidelity_receipts.json` is itself sealed in
`manifest.json`, so a rewrite is visible in the ledger and in Git history.

```powershell
python tools\claim_graph.py --compile
```

Current result: 6 formal (all `fidelity: reviewed`), 9 open, 0 errors. The two
claim-note conclusions and every manuscript node are open; only the finite
boundary and lattice lemmas are formal.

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

`claim_graph_negative_control.py` runs the dependency validator against eleven
inputs: the untouched graph (must be accepted) and ten corruptions (each must be
refused with the expected reason, not merely a non-zero exit).

```powershell
python reports\claim_audit_masullo_2026-11-23\claim_graph_negative_control.py
```

Observed receipt (`graph_negative_controls.json`):

| Control | Expected | Observed | Refusal reason |
|---|---|---:|---|
| `baseline` | accept | 0 | — |
| `status_inflation` (formal node gains an open dependency) | refuse | 1 | `status inflation` |
| `missing_evidence` (compiled lemma removed) | refuse | 1 | `no compile evidence` |
| `cycle` (two nodes depend on each other) | refuse | 1 | `cycle detected` |
| `dangling_dependency` (edge to a missing node) | refuse | 1 | `dangling dependency` |
| `forbidden_axiom` (`sorryAx` injected) | refuse | 1 | `forbidden axioms` |
| `unreviewed_fidelity` (formal node marked unreviewed) | refuse | 1 | `fidelity not reviewed` |
| `tampered_receipt_file` (source digest altered) | refuse | 1 | `receipt file digest mismatch` |
| `tampered_receipt_statement` (statement digest altered) | refuse | 1 | `receipt statement digest mismatch` |
| `missing_receipt` (receipt removed) | refuse | 1 | `no fidelity receipt` |
| `receipt_decl_mismatch` (receipt names another declaration) | refuse | 1 | `receipt decl mismatch` |

Each row's reason is the error substring the script asserts, so a control cannot
pass by failing for an unrelated reason.

## Scope boundary

Math 3.0 verifies finite-lattice objects. It cannot turn a finite window check
into a proof of a statement quantified over all zeros. The repository already
records this boundary in
`lean/spec_v4/bridges/GuinandWeilSpectralBridge.lean:24`:

> This module … does **not** claim a proof of the Riemann Hypothesis; RH
> remains OPEN.

Any future upgrade of C1/C2 requires the 14-part Lean archive to be placed
locally and checked with `lake env lean`, `#print axioms`, and the
anti-circularity gate. Until then the classification stays `OPEN`. The graph
validator enforces the same rule mechanically: a formal node that gains an open
dependency is rejected (control `status_inflation`), and a `formal` label
without a digest-bound receipt is rejected.
