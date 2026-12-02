# Family 171: Hypercube Ramsey - Step 1 Dossier

- ID: 171
- Title: The hypercube Ramsey conjecture.
- Proposed target: `lean/spec_v4/certificates/Hypercube_Ramsey_Bounds.lean`
- Epistemic boundary (proposed): `FORMAL_FINITE_THEOREM`
- Status: **DRAFT - awaiting Owner sign-off (S10) before any `.lean` creation or README mutation**

## 1. Upstream / Atlas Inspection

Atlas entry (`reports/opsi3_step1b_partition.json`, family 171):
- `bucket`: `TRULY_UNFORMALIZED`
- `atlas_formalized`: `false`
- `docs_pages`: `[]`
- `comparators`: `[]`
- `solution_modules`: `[]`
- `registered_in_formalization_yaml`: `[]`
- manuscript dir name: `The-hypercube-Ramsey-number-has-linear-order-September-23-2026`

Rebaseline evidence (`reports/opsi3_step1b_rebaseline.md`):
- Nearest upstream topic: `OAI/Combinatorics/Ramsey/Hypercube.lean` (not present in this workspace).
- Rebaseline reports upstream contains `elementary_cube_bounds : 2^n ≤ R(Q_n) ≤ 2^{2^{n+1}}` and conditional reduction `large_cube_of_not_linear` / contrapositive helpers.
- Rebaseline reports classical two-block lower bound `R(Q_n) ≥ 3·2^{n−1} − 1` not in upstream.

Local workspace inspection (this repo):
- No `Hypercube.lean` file present.
- No `*Hypercube*` files present.
- Existing Ramsey artifacts in repo: `lean/spec_v4/ErdosSzekeresRamsey.lean`, `lean/spec_v4/RamseyLatticeEnclosure.lean`, `lean/spec_v4/smt_bridge/ramsey_clique_bound.lean`, `smt/phase4/ramsey_clique_bound.smt2`, `tools/ramsey_z3_seal.py`.
- `RamseyLatticeEnclosure.lean` defines `FiniteGraph`, `hasClique`, `hasIndependentSet`, and proves `ramsey_R33` / probabilistic invariant; it does **not** define hypercube graphs `Q_n`, hypercube-graph Ramsey numbers, or any `Q_n` monochromatic-copy witness.
- `openai_family_171.json` is an empirical/morphological report only; not a Lean theorem and no overlap with proposed certificate.

## 2. Proposed Scope (S2 - declare before proof)

Target theorem object: **finite, explicit lower-bound witness for the hypercube graph `Q2` (4-cycle)**. This is a small-dimension concrete certificate, not the general hypercube Ramsey conjecture.

Proposed definitions/theorems (exact signatures to be finalized before proof; names may be adjusted for namespace hygiene):

```lean
namespace Math30.Certificates.HypercubeRamsey

/-- Adjacency of the 2-dimensional hypercube graph Q2 (4-cycle) on Fin 4. -/
def Q2_adj : Fin 4 → Fin 4 → Bool

/-- Edge-coloring of complete graph on Fin n by Bool (true=red, false=blue). -/
abbrev Coloring (n : ℕ) := Fin n → Fin n → Bool

/-- A monochromatic copy of Q2 in coloring c: distinct vertices a b d e with
    all four cycle edges the same color. -/
def HasMonoQ2 {n : ℕ} (c : Coloring n) : Prop

/-- Explicit 5-vertex coloring with no monochromatic Q2 copy. -/
def witnessColoringK5 : Coloring 5

/-- The witness coloring contains no monochromatic Q2. -/
theorem witnessColoringK5_no_mono_Q2 : ¬ HasMonoQ2 witnessColoringK5

/-- Finite lower-bound certificate: R(Q2) > 5, witnessed by explicit K5 coloring. -/
theorem R_Q2_lower_witness : ∃ c : Coloring 5, ¬ HasMonoQ2 c
```

Scope classification: `FORMAL_FINITE_THEOREM` (finite explicit graph/coloring witness; all quantifiers over finite `Fin n`).

## 3. Zero-Overlap Statement

- Proposed file is new: `lean/spec_v4/certificates/Hypercube_Ramsey_Bounds.lean`.
- No local `Hypercube*.lean` exists.
- Proposed content does not duplicate `RamseyLatticeEnclosure.lean`'s `ramsey_R33` or probabilistic invariant; it targets hypercube-graph (`Q2`) copy avoidance, not clique/independent-set Ramsey.
- Upstream `OAI/Combinatorics/Ramsey/Hypercube.lean` is **not present in workspace**; per rebaseline it contains elementary cube bounds and conditional reduction, not this explicit finite `Q2` K5 witness. If Owner provides upstream file or indicates overlap, scope will be narrowed/abandoned before coding.

## 4. Explicit OPEN / Not Claimed (S7)

The following remain **OPEN** and are **not** claimed by this dossier/certificate:

- General hypercube Ramsey conjecture: `R(Q_n) = O(2^n)` (Burr–Erdős) — OPEN.
- Linear upper bound claimed in manuscript title `The-hypercube-Ramsey-number-has-linear-order-September-23-2026` — **not formalized here**, not claimed verified.
- Exact value `R(Q2, Q2) = 6` upper bound — OPEN in this proposal (only lower witness `R(Q2) > 5` proposed).
- General lower bound `R(Q_n) ≥ 3·2^{n−1} − 1` — OPEN in this proposal (may be future work; requires careful general proof not part of this finite witness).
- Any `Q3` or higher-dimensional hypercube Ramsey bound — OPEN.
- Any upstream equivalence/derivation from `Hypercube.lean` — not claimed.

## 5. Risk / Gate Plan

- S1: no fabricated upstream file contents; overlap claim based on local inspection + rebaseline text.
- S2: signatures above are pre-proof declaration; will be frozen before proof work.
- S4: no `sorry/admit/axiom/native_decide/implemented_by/extern`; planned proof by finite case analysis (`fin_cases`, `simp`, `decide` only if kernel-acceptable and heartbeat-safe; prefer explicit finite enumeration).
- S5: `lake env lean` must exit 0, 0 warnings; `#print axioms` only `[propext, Classical.choice, Quot.sound]`.
- S6: substantiveness gate + targeted mutations after compile.
- S8: seal pipeline after README sync.
- S10: **PAUSE** - no `.lean` file created, no README mutation, no seal, no commit until Owner sign-off.

## 6. Owner Sign-off Request

Approve/deny proposed scope:
1. Create `lean/spec_v4/certificates/Hypercube_Ramsey_Bounds.lean` as `FORMAL_FINITE_THEOREM` with the finite `Q2` lower-witness scope above?
2. Or redirect to a different bounded slice of Family #171?

## Checksum

86f2bb2eb9a3821c0bcb0b380ef526808d80edd890168e97e89b63814bf5ec21