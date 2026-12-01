# Opsi 3 · Step 1 — Pre-Proof Candidate Dossier

**Status:** `AWAITING_OWNER_SIGN_OFF` (S10)
**Date:** 2026-12-01
**HEAD:** `4363569c69c4e64b36e6feb71e87f1c682ec3285`
**Working tree:** clean at start (`4363569`); only this report is new
**Lean files created:** none
**README.MD modified:** none

---

## 0. Bottom line

1. The Atlas snapshot (`reports/openai_math_verification_atlas.json`, generated
   **2026-11-06**, SHA-256
   `830030ed12a196f67029da03b66d5f98933a1d0774321d9373d93438594e5b6f`)
   lists **234 unformalized families**. That list is now **stale**.
2. I checked seven of the strongest candidates against the current upstream
   `lean/` tree. **Every endpoint file I fetched is textually free of
   `sorry` / `admit` / `axiom`.** For two of them (`#187` Snaky, `#189`
   Cycle–clique) I also read the principal dependency files and found those
   placeholder-free. The Atlas
   flag is driven by `formalization.yaml` (208 registered main results); the
   upstream tree now contains solution modules for 419 comparator challenges,
   many unregistered.
3. Therefore the question "which family is highest-value **and** unformalized"
   has no honest answer from the 2026-11-06 label alone. I am not going to
   present a family as unformalized when I have read its upstream proof.
4. **Conditional candidate #1: Family #189, Cycle–clique Ramsey numbers**, scoped
   to the paper's exact finite base case `k = 3` (the values
   `R(C_4,K_3) = 7` and `R(C_4,K_4) = 10`) plus the two general reduction
   lemmas that feed it. This is the cleanest Mathlib-native finite theorem in
   the candidate set, and it is a faithful slice of a 2026 resolution of a 1978
   conjecture. It is **not** a novelty claim: upstream contains an unregistered,
   textually complete development. The local work would be an independent
   kernel-checked reconstruction, not a first formalization.
5. **Recommended Owner decision:** either (A) accept the Atlas label as the
   selection criterion and sign off on the #189 base-case plan below, or
   (B) authorise a one-checkpoint re-baseline of the 234 families against the
   current `lean/` tree before any proof work. My recommendation is (B), with
   #189 held as the fallback under (A).

No Lean file and no README row has been created or modified.

---

## 1. What was screened

Source list: the 234 `unformalized` families in
`exports/OPENAI_MATH_VERIFICATION_ATLAS.md` and its JSON source
(`reports/openai_math_verification_atlas.json`, 373 families, 722 stems,
208 registered main results, 419 comparator configs).

Screening filters, applied in order:

1. **Non-vacuity.** The family must have a mathematical statement that is not a
   restatement of a definition, and the local target must be a theorem rather
   than a data-format check.
2. **First-principles Mathlib feasibility.** No new analysis library, no
   measure theory, no algebraic geometry, no floating point. Preference for
   `SimpleGraph`, `Finset`, `Nat`/`Int`/`Rat` arithmetic and finite case
   analysis.
3. **Faithfulness.** The local target must be a statement actually used in the
   paper's proof of its main theorem, with the paper's own hypotheses. A toy
   instance that no longer implies anything in the paper is rejected.
4. **Upstream status check.** For each shortlisted family I fetched the
   comparator config, the declared `solution_module`, and the endpoint file
   from `https://github.com/hamzabellouch/math` (`main`), and scanned the
   endpoint and its principal dependencies for `sorry`, `admit`, and `axiom`.

The upstream scan is a **textual screen, not a build**. Upstream pins Lean
`v4.34.1`; this repository pins `v4.33.1`. I did not compile upstream code, and
I do not claim its proofs are correct. I only claim the files exist and contain
no placeholder tokens in the parts I read.

---

## 2. Blocking finding: the Atlas `unformalized` flag is stale

| Family | Atlas flag (2026-11-06) | Upstream endpoint found (current `main`) | Textual placeholders |
|---|---|---|---|
| **#187** Snaky in 21 Maker moves | `formalized: false` | `OAI/GameTheory/SnakyTwentyOne/Main.lean` → `OAI.SnakyPrototype.snaky_winning_strategy_21_with_legal_states`, `empty_board_wins_21` | 0 in `Main`, `Certificate/Summary`, `Semantics/{Game,Geometry,Policy,Replies}`, `Certificate/Operations`, `Model` |
| **#189** Cycle–clique Ramsey numbers | `formalized: false` | `OAI/Combinatorics/Ramsey/CycleClique/Main.lean` → `OAI.CycleClique.cycle_clique_ramsey_unconditional`, `cycle_clique_main_unconditional`, `exceptional` | 0 in `Main`, `MainTheorem`, `RamseyNumbers`, `Minimality`, `Exceptional`, `LowerBound`, `StructuralReduction`, `FiniteRange`, `Construction/GraphCopies` |
| **#161** Sidorenko counterexample | `formalized: false` | `OAI/Combinatorics/Sidorenko/RandomHost.lean` → `OAI.SidorenkoCounterexample.main` via `main_proved` | 0 in endpoint |
| **#266** Exactly three MUBs in dimension six | `formalized: false` | `OAI/Analysis/MutuallyUnbiased/Main.lean` → `OAI.MUB6.fourier_and_family_bound` | 0 in endpoint |
| **#191** Heilbronn triangle power improvement | `formalized: false` | `OAI/Geometry/HeilbronnTriangle/Main.lean` → `OAI.Problem355.almost_n_minus_two_refuted` | 0 in endpoint |
| **#192** Square-root degree violations | `formalized: false` | `OAI/Combinatorics/BooleanFunctions/Main.lean` → `OAI.SquareRootDegree.main` | 0 in endpoint |
| **#108** Cubic permanent–determinant bound | `formalized: false` | `OAI/Algebra/Determinantal/Main.lean` → `OAI.PermanentBorder.permanent_cubic_lower_bounds` | 0 in endpoint |

Supporting metadata:

- Atlas `main_result_audit`: 208 declarations, 208 found, `placeholder_tokens: 0`.
- Atlas `comparator_audit`: 419 comparator configs, 419 solution modules exist,
  227 configs unreferenced by the 208 registered main results.
- Atlas `catalogue_alignment.history_formalized_topline`: 300/719 manuscripts
  (42%) per upstream `history.md`, versus 139/373 families (37.27%) in the
  Atlas.

Consequence: the Atlas is a **registry snapshot**, not a current work queue.
Any family selected from the 234 must carry a "current upstream status"
column, and a family with a live upstream endpoint may only be selected as an
**independent reconstruction** target, with that word in the claim.

---

## 3. Ranking (top three)

| Rank | Family | Headline result | Localizable fragment | Scope of fragment | Feasibility | Upstream status |
|---|---|---|---|---|---|---|
| **1** | **#189** Cycle–clique Ramsey numbers | `R(C_m,K_n) = (m-1)(n-1)+1` for `m >= n >= 3`, except `(3,3)` where `R = 6`; resolves Erdős–Faudree–Rousseau–Schelp 1978 | Paper Proposition 4.1 for `k = 3` (`m = 4`), giving exact `R(C_4,K_3) = 7`, `R(C_4,K_4) = 10`, plus Lemmas 2.1–2.2 and the Ramsey `R(3,b)` bound | `FORMAL_FINITE_THEOREM` (exact values); supporting `FORMAL_GENERAL_THEOREM` lemmas | **Medium-high** — finite graph case analysis, Mathlib `SimpleGraph` only; the `k = 3` case is ~4 pages of paper argument | Complete but **unregistered** upstream development (textually placeholder-free) |
| **2** | **#266** Exactly three MUBs in dimension six | `N(6) = 3`; no four pairwise MUBs in `C^6` (computer-assisted) | Exact `6 x 6` Fourier-moment layer: Tao matrix is Hadamard, its entrywise square is Hadamard, order-two character sums vanish, cubic orbit identity | `FORMAL_FINITE_THEOREM` (exact matrix/character identities) | **Medium-low** — complex roots of unity and `Complex.exp`; the cover/exclusion is out of reach | Complete but **unregistered** upstream development |
| **3** | **#161** Sidorenko counterexample | There is a bipartite `H` (35 vertices, 66 edges) and a finite host `G` with `t(H,G) < p(G)^66`; disproves Sidorenko's conjecture | Explicit pattern data: 22 triples on 13 points, incidence graph `H` is simple/bipartite with 35 vertices and 66 edges; every point pair in at most two faces, exactly 33 pairs in two faces | `FORMAL_FINITE_THEOREM` (pattern certificate) | **High** for the fragment; **low** value (data certification, not the inequality) | Complete but **unregistered** upstream development |

Why this order:

- **#189** is the only candidate whose localizable fragment is a genuine
  theorem with a self-contained human proof, no analysis, and a direct path to
  exact numerical values that can be stated and checked independently.
- **#266** has the highest headline value, but the fragment that fits this
  pipeline is an algebraic identity layer, not the theorem. The cover and
  exclusion argument is the actual content, and it is not reachable here.
- **#161** has an explicit finite object, but the paper proves existence of the
  host `G` through an asymptotic kernel argument; the explicit `H` alone does
  not certify the counterexample. The fragment is honest but thin.

**Dropped: #187 Snaky.** The 21-move certificate is 728 cards (6 base + 722
nonbase), 4,089 references, 898 inline combinations and 37,042 local reply
classes; the final envelope is 251 cells. Upstream now has a complete-looking
development, and reproducing it locally is a port, not a finite certificate.
It fails the size and independence criteria. Detail in §7.

---

## 4. Candidate #1 — Family #189, Cycle–clique Ramsey numbers

### 4.1 Exact Atlas record

| Field | Value |
|---|---|
| Atlas family index | `189` |
| Title | `Cycle–clique Ramsey numbers.` |
| Stem | `Cycle-clique-Ramsey-numbers` |
| Manuscript directory | `Cycle-clique-Ramsey-numbers-September-25-2026` |
| Atlas `formalized` | `false` (snapshot 2026-11-06) |
| `formalization_dirs` | `[]` |
| `candidate_matches` | `1` |
| Comparator config | `ComparatorChallenges/CycleCliqueRamsey.json` |
| Challenge theorem | `OAI.CycleClique.thm_main` |
| Declared solution module | `OAI.Combinatorics.Ramsey.CycleClique.Main` |
| Paper verification data | `verification/code/{verify.py,original_checker.py,independent_checker.py}`, `verification/data/certificates.jsonl` (4,253,650 bytes), `summary.json` |
| Finite reduction in paper | 3,099 parameter-pattern instances across 42 admissible `(k,t)` pairs, `k in [5,17]` |

Paper statement (verbatim, `build/sections/01-introduction.tex`,
Theorem `thm:main`):

> For all integers `m >= n >= 3` with `(m,n) != (3,3)`,
> `R(C_m,K_n) = (m-1)(n-1)+1`.
> For the excluded pair, `R(C_3,K_3) = 6`.

The proof structure is: minimal counterexample and independent-set expansion
(Section 2), large clique (Section 3), direct cases `k = 3,4` (Section 4),
path systems and terminal contradiction for `k >= 5` (Sections 5–8), then the
3,099 finite patterns (Section 9).

### 4.2 Exact local scope (declared before proof)

```text
CLAIM:      For every graph G on 7 vertices, G contains a 4-cycle or an
            independent set of size 3; and for every graph G on 10 vertices,
            G contains a 4-cycle or an independent set of size 4.

SCOPE:      FORMAL_FINITE_THEOREM
RANGE:      |V(G)| = 7 and |V(G)| = 10; cycle length exactly 4;
            independence thresholds 3 and 4.
COMMAND:    (post-signoff) lake env lean spec_v4/certificates/CycleClique_Ramsey_Base.lean
EXIT:       pending
RECEIPT:    (post-signoff) reports/cycle_clique_ramsey_base.json
AXIOMS:     expected [propext, Classical.choice, Quot.sound]
POPULATION: all simple graphs on Fin 7 and Fin 10; no sampling, no enumeration
            shortcut assumed in the statement.
BOUNDARY:   The general formula for all m >= n >= 3 is NOT claimed locally.
            The k = 4 base case, the k >= 5 path-system argument, and the
            3,099-pattern computation are outside the signed scope. The
            upstream unregistered development is not imported and is not
            treated as evidence.
```

Supporting general lemmas (used by the proof, declared as lemmas, not as the
headline claim):

```text
CLAIM:      (Lemma 2.1) If G has no cycle of length k+1 and no independent set
            of size b+1, then |V(G)| <= k*b.
SCOPE:      FORMAL_GENERAL_THEOREM (hypotheses explicit)
BOUNDARY:   Conditional on the two graph hypotheses; not a Ramsey statement by
            itself.

CLAIM:      (Lemma 2.2) In a least failing counterexample with parameters
            k, a, every nonempty independent set I satisfies
            |N_G[I]| >= k|I| + 1.
SCOPE:      FORMAL_GENERAL_THEOREM (hypotheses explicit)
BOUNDARY:   The minimality hypothesis is part of the statement; the lemma does
            not assert expansion for arbitrary graphs.
```

### 4.3 Proposed file

`lean/spec_v4/certificates/CycleClique_Ramsey_Base.lean`

Namespace: `Math30.Certificates.CycleClique`
Imports: `Mathlib.Combinatorics.SimpleGraph.CycleGraph`,
`Mathlib.Combinatorics.SimpleGraph.Clique`,
`Mathlib.Combinatorics.SimpleGraph.Copy`, `Mathlib.Data.Finset.Card`,
`Mathlib.Data.Fintype.Card`, `Mathlib.Data.Nat.Lattice`,
`Mathlib.Tactic`.

No new dependencies; local Mathlib is `v4.33.1`.

### 4.4 Exact theorem signatures (Lean 4, Mathlib v4.33.1 idioms)

```lean
import Mathlib.Combinatorics.SimpleGraph.CycleGraph
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Copy
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Lattice
import Mathlib.Tactic

namespace Math30.Certificates.CycleClique

open scoped SimpleGraph
open SimpleGraph

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- `s` is independent: no two distinct members of `s` are adjacent. -/
def IsIndepFinset (G : SimpleGraph V) (s : Finset V) : Prop :=
  ∀ x ∈ s, ∀ y ∈ s, x ≠ y → ¬ G.Adj x y

/-- Closed neighbourhood of a finite vertex set. -/
def closedNbhd (G : SimpleGraph V) [DecidableRel G.Adj] (I : Finset V) : Finset V :=
  I ∪ I.biUnion (fun v => G.neighborFinset v)

/-- The cycle–clique Ramsey property at order `N`. -/
def RamseyProperty (m n N : ℕ) : Prop :=
  ∀ G : SimpleGraph (Fin N),
    cycleGraph m ⊑ G ∨
      ∃ s : Finset (Fin N), s.card = n ∧ IsIndepFinset G s

/-- `N` is the least order with the cycle–clique Ramsey property. -/
def IsRamseyNumber (m n N : ℕ) : Prop :=
  RamseyProperty m n N ∧ ∀ M, M < N → ¬ RamseyProperty m n M

/-- Least order, as an `sInf`. -/
noncomputable def cycleCliqueRamsey (m n : ℕ) : ℕ :=
  sInf {N : ℕ | RamseyProperty m n N}

/-- A failed upper bound at independence parameter `b`: a graph on at least
`k*b+1` vertices with no `C_{k+1}` and no independent `(b+1)`-set. -/
def HasCounterexample (k b : ℕ) : Prop :=
  ∃ N : ℕ, k * b + 1 ≤ N ∧
    ∃ H : SimpleGraph (Fin N),
      ¬ cycleGraph (k + 1) ⊑ H ∧
      (∀ s : Finset (Fin N), s.card = b + 1 → ¬ IsIndepFinset H s)

/-- Paper Lemma 2.1 (`red:smaller`), in the minimality form the paper uses:
if no smaller parameter `b < a` admits a counterexample, then a graph with
`α ≤ b` and no `C_{k+1}` has at most `k*b` vertices. The `b <= 1` cases are
direct; the `b >= 2` case is the minimality step. -/
theorem card_le_mul_of_no_counterexample
    {k a b : ℕ} (hb : b < a)
    (hmin : ∀ b' < a, ¬ HasCounterexample k b')
    (G : SimpleGraph V)
    (hC : ¬ cycleGraph (k + 1) ⊑ G)
    (hα : ∀ s : Finset V, s.card = b + 1 → ¬ IsIndepFinset G s) :
    Fintype.card V ≤ k * b

/-- Paper Lemma 2.2 (`red:expansion`), with minimality as an explicit hypothesis. -/
theorem card_closedNbhd_ge_of_minimal
    {k a : ℕ} (ha : 2 ≤ a) (hak : a ≤ k)
    (G : SimpleGraph (Fin (k * a + 1))) [DecidableRel G.Adj]
    (hC : ¬ cycleGraph (k + 1) ⊑ G)
    (hα : ∀ s : Finset (Fin (k * a + 1)), s.card = a + 1 → ¬ IsIndepFinset G s)
    (hmin : ∀ b < a, ¬ HasCounterexample k b)
    (I : Finset (Fin (k * a + 1)))
    (hI : IsIndepFinset G I) (hne : I.Nonempty) :
    k * I.card + 1 ≤ (closedNbhd G I).card

/-- Paper Proposition 4.1 for `k = 3` (the `m = 4` case, `a = 2, 3`). -/
theorem base_case_k3
    (a : ℕ) (ha2 : 2 ≤ a) (ha3 : a ≤ 3)
    (G : SimpleGraph (Fin (3 * a + 1))) [DecidableRel G.Adj]
    (hC : ¬ cycleGraph 4 ⊑ G)
    (hα : ∀ s : Finset (Fin (3 * a + 1)), s.card = a + 1 → ¬ IsIndepFinset G s)
    (hexp : ∀ I : Finset (Fin (3 * a + 1)), IsIndepFinset G I → I.Nonempty →
      3 * I.card + 1 ≤ (closedNbhd G I).card) :
    False

/-- Lower bound from `n-1` disjoint red cliques of order `m-1`. -/
theorem ramsey_lower_bound {m n N : ℕ} (hm : 2 ≤ m) (hn : 2 ≤ n)
    (h : RamseyProperty m n N) : (m - 1) * (n - 1) + 1 ≤ N

/-- Exact value: `R(C_4, K_3) = 7`. -/
theorem cycleCliqueRamsey_four_three : cycleCliqueRamsey 4 3 = 7

/-- Exact value: `R(C_4, K_4) = 10`. -/
theorem cycleCliqueRamsey_four_four : cycleCliqueRamsey 4 4 = 10

end Math30.Certificates.CycleClique
```

Note on `hexp`: the paper's Proposition 4.1 takes expansion as a hypothesis.
`base_case_k3` does the same, and the corollaries discharge `hexp` with
`card_closedNbhd_ge_of_minimal` through the least-failing-`a` construction.
This keeps the case analysis independent of the minimality argument and makes
both halves separately testable.

### 4.5 Proof plan

1. **Definitions and basic API.** `IsIndepFinset`, `closedNbhd`,
   `RamseyProperty`, `IsRamseyNumber`, `cycleCliqueRamsey`. Prove the elementary
   bridges: an independent set of size `n` is a clique of size `n` in the
   complement; `cycleGraph m ⊑ G` iff there is a closed walk that is a cycle of
   length `m` (Mathlib: `cycleGraph_isContained_iff`, for `2 < m`).
2. **Lower bound.** For the two concrete values the witness graphs are:
   the disjoint union of two triangles on `Fin 6` (no `C_4`, `α = 2`), and
   the disjoint union of three triangles on `Fin 9` (no `C_4`, `α = 3`).
   `RamseyProperty` is monotone in `N`, so failure at order 6 (resp. 9)
   rules out every smaller order. The general statement
   `(m-1)(n-1)+1 ≤ N` follows from `n-1` disjoint cliques of order `m-1`:
   no component has `m` vertices, so no `C_m`; the complement is complete
   `(n-1)`-partite, so no independent `n`.
3. **Lemma 2.1.** Split on `b`. `b = 0`: `hα` at `s.card = 1` forces `V`
   empty. `b = 1`: the graph is complete, and a complete graph on `k+1`
   vertices contains `C_{k+1}` (explicit cyclic order), so `|V| ≤ k`.
   `b >= 2`: if `|V| >= k*b+1`, take an induced subgraph on exactly `k*b+1`
   vertices and relabel it onto `Fin (k*b+1)` along `Finset.equivFin`; the
   copy still has no `C_{k+1}` and `α ≤ b`, so it is a
   `HasCounterexample k b`, contradicting `hmin`.
4. **Lemma 2.2.** Count `V \ N[I]`: it has no `C_{k+1}`, and any independent set
   there adjoins to `I`, so its independence number is at most `a - |I|`.
   Apply Lemma 2.1 and subtract from `|V| = k*a+1`.
5. **Triangle lemma.** Prove `R(3,b) <= b*(b+1)/2` from `R(3,2) = 3` and the
   recurrence `R(3,b) <= b + R(3,b-1)` (vertex split into neighbours and
   non-neighbours). For `a <= 3`, `(a+1)(a+2)/2 <= 3a+1`, so the
   minimal counterexample contains a triangle. A `K_4` is excluded because it
   contains `C_4`.
6. **Proposition 4.1, `k = 3`.** Port the paper's case analysis verbatim:
   triangle `Q = {q1,q2,q3}`, sets `U_i = N(q_i) ∩ (V \ Q)`, pairwise disjoint
   and anticomplete; choosing one vertex from each `U_i` forces `a = 3`
   (so the `a = 2` instance is already contradictory); each `U_i` a clique
   of size 1 or 2; the residual
   set `W`; each `w in W` sees at most one vertex in each `U_i` and therefore
   misses at most one `U_i`; two singleton cases `(1,1,2)` and `(1,1,1)` give
   the final `C_4` in each case. Every cycle is exhibited as an explicit
   embedding of `cycleGraph 4` (four distinct vertices, four edges).
7. **Corollaries.** Combine step 2 (lower bound) with step 6 (upper bound) and
   `Nat.sInf` lemmas to obtain the two equalities.

### 4.6 Gates and negative controls after sign-off

| Gate | Command | Pass condition |
|---|---|---|
| Kernel | `lake env lean spec_v4/certificates/CycleClique_Ramsey_Base.lean` | exit 0, 0 warnings |
| Axioms | `#print axioms cycleCliqueRamsey_four_three` etc. | exactly `[propext, Classical.choice, Quot.sound]` |
| Trust tokens | `python tools/omega_audit/gate_strict.py` on the new file | 0 hits for `sorry`, `admit`, `axiom`, `native_decide`, `trivial` |
| Substantiveness | `python tools/omega_audit/substantiveness_gate.py` with targeted mutants | all mutants killed |
| Surface | `python tools/readme_lean_audit.py`, `python tools/readme_theorem_audit.py` | 0 missing |
| Seal | `python tools/seal_pipeline.py` then `--check` | atomic seal, manifest consistent |

Targeted mutants (must be killed):

1. Drop `ha3 : a ≤ 3` → theorem must fail (the case analysis does not cover
   `a = 4`; a mutant proof that ignores it must not compile).
2. Weaken `hC` from "no `C_4`" to "no `C_3`" → the `U_i` disjointness step must
   fail.
3. Weaken `hexp` from `3 * |I| + 1` to `3 * |I|` → the `W`-counting step must
   fail.
4. Replace the exact card `10` by `9` in the `(4,4)` corollary → statement
   must be unprovable.

Negative fixtures (must be rejected by the audit, not by Lean):

- A file containing a comment-only `theorem ... := by sorry` must be rejected.
- A file with `axiom cycleCliqueRamsey_four_three : ...` must be rejected.

### 4.7 Epistemic boundary (explicit)

- The local claim is **two exact finite values** and two conditional general
  lemmas. It is not the 2026 theorem.
- `R(C_m,K_n) = (m-1)(n-1)+1` for all `m >= n >= 3` remains **OPEN locally**
  after this checkpoint, even though it is proved in the paper and in the
  unregistered upstream development.
- The `k = 4` base case (`R(C_5,K_3) = 9`, `R(C_5,K_4) = 13`,
  `R(C_5,K_5) = 17`) is a **stretch goal**, not part of the signed scope.
- The `k >= 5` path-system argument and the 3,099-pattern computation are not
  touched.
- No novelty claim is made. The upstream development is cited only as prior
  art, not as evidence.

### 4.8 Risks

| Risk | Likelihood | Mitigation |
|---|---|---|
| Mathlib `IsCycle` / embedding API friction in the case analysis | Medium | Use `cycleGraph_isContained_iff` and build embeddings from explicit `Fin 4` maps; prove the four adjacency facts by `decide` on `Fin 4` (tiny) |
| The Ramsey `R(3,b)` induction is longer than expected | Medium | Prove only the needed instances `b <= 4` by explicit vertex-split arguments, then generalise if cheap |
| The `k = 4` case is much larger than `k = 3` | High | Keep it out of scope; do not promise it in the signed claim |
| Upstream statement mismatch | Low | The comparator statement is `OAI.CycleClique.thm_main`; our statement is a strict special case with its own definitions |

---

## 5. Runner-up #2 — Family #266, Exactly three MUBs in dimension six

**Atlas record:** index `266`, title `Exactly three mutually unbiased bases in
dimension six.`, two manuscript directories
(`The-maximum-number-of-mutually-unbiased-bases-in-dimension-six-September-24-2026`,
`Exact-Fourier-certificates-for-complex-Hadamard-matrices-of-order-six-September-24-2026`),
`formalized: false`, `candidate_matches: 8`. Comparator
`ComparatorChallenges/MUBSix.json`, theorem
`OAI.MUB6.fourier_and_family_bound`, declared solution
`OAI.Analysis.MutuallyUnbiased.Main`.

**Headline (paper):** under the arithmetic and compiler conditions of the
paper's appendix, there are no four pairwise mutually unbiased orthonormal
bases in `C^6`; hence `N(6) = 3`.

**Proposed local fragment (not signed):** the exact `6 x 6` algebra used by the
cubic obstruction:

```lean
def IsHadamard (H : Matrix (Fin 6) (Fin 6) ℂ) : Prop :=
  (∀ i j, Complex.normSq (H i j) = 1) ∧
  H.conjTranspose * H = (6 : ℂ) • (1 : Matrix (Fin 6) (Fin 6) ℂ)

theorem tao_isHadamard : IsHadamard tao
theorem tao_square_isHadamard : IsHadamard (fun i j => tao i j ^ 2)
theorem tao_order_two_characters :
  ∀ d : Fin 6 → ℤ, (∑ i, d i = 0) → (∑ i, |d i| = 2) → g tao d = 0
```

**Boundary:** `N(6) = 3` is not claimed. The cover of arbitrary second bases,
the `U(2)` completion argument, the phase-bin search and the exclusion of two
further bases are all outside the fragment. The fragment is an exact identity
layer, not the theorem.

**Why not #1:** the fragment does not imply the headline, and the algebraic
number work (`ω = exp(2πi/3)`, cube-root cancellation) is materially harder to
mechanise cleanly than the graph case analysis.

---

## 6. Runner-up #3 — Family #161, Sidorenko counterexample

**Atlas record:** index `161`, title `Counterexamples to Sidorenko's conjecture
and the forcing conjecture.`, manuscript directory
`A-counterexample-to-Sidorenkos-conjecture-September-23-2026`,
`formalized: false`, `candidate_matches: 13`. Comparator
`ComparatorChallenges/SidorenkoCounterexample.json`, theorem
`OAI.SidorenkoCounterexample.main`, declared solution
`OAI.Combinatorics.Sidorenko.RandomHost`.

**Headline (paper):** let `H` be the incidence graph of the 22 triples on 13
points in the paper's Table 1 (35 vertices, 66 edges). There is a finite simple
graph `G` with at least one edge such that `t(H,G) < p(G)^66`.

**Proposed local fragment (not signed):** certify the explicit pattern data:

```lean
def faces : Fin 22 → Finset (Fin 13) := ![ ... ]  -- the paper's table
abbrev PatternVertex := Fin 13 ⊕ Fin 22
def incidence : PatternVertex → PatternVertex → Prop
def H : SimpleGraph PatternVertex

theorem H_simple_bipartite : H.IsBipartite
theorem H_vertex_count : Fintype.card PatternVertex = 35
theorem H_edge_count : H.edgeSet.ncard = 66
theorem pair_occurrence_le_two :
  ∀ p q : Fin 13, p ≠ q → (Finset.univ.filter (fun f => p ∈ faces f ∧ q ∈ faces f)).card ≤ 2

/-- Exactly 33 unordered point-pairs occur together in two faces (66 ordered
    pairs). Schematic: the `Sym2` encoding is fixed at implementation time. -/
theorem two_face_pair_count : ...
```

**Boundary:** the host graph `G` and the inequality `t(H,G) < p(G)^66` are not
formalized. The paper proves existence of `G` through a finite-kernel
construction with parameters fixed before `q → ∞`; the explicit table alone is
not the counterexample. The fragment is a data certificate, not the theorem.

**Why not #1:** the tightest faithful fragment is bookkeeping. It cannot be
presented as progress on Sidorenko's conjecture.

---

## 7. Why #187 Snaky was dropped

The previous checkpoint identified #187 as the leading candidate. That
assessment is now withdrawn, for three reasons:

1. **Upstream status.** `OAI/GameTheory/SnakyTwentyOne/Main.lean` contains
   `snaky_winning_strategy_21_with_legal_states` and `snaky_winning_strategy_21`,
   with `empty_board_wins_21` derived from `Certificate21.row_works_727`. I
   scanned `Main.lean`, `Certificate/Summary.lean`, `Certificate/Operations.lean`,
   `Model.lean`, `Semantics/{Game,Geometry,Policy,Replies}.lean`: no `sorry`,
   `admit` or `axiom`. The development is not registered in
   `formalization.yaml`, which is why the Atlas still says `unformalized`.
2. **Scale.** The certificate is 728 cards (6 base + 722 nonbase), 4,089
   references, 898 inline combinations (1,620 combination nodes), 37,042 local
   reply classes, final envelope 251 cells. A sovereign local reconstruction
   would be a multi-checkpoint port of generated data, not a finite certificate
   in the Erdős–Straus style.
3. **Boundary confusion.** The paper's own Lean supplement
   (`OAI.SnakyCertificate.certificate_correct`) covers the 35-move
   reconstruction clauses only; the 21-move game theorem lives in a different
   upstream namespace. Mixing the two would make the dossier's boundary
   ambiguous.

The correct disposition is: record #187 as **already formalized upstream,
unregistered**, and do not spend a checkpoint re-deriving it.

---

## 8. Decision requested (S10)

**D1 — definition of "unformalized".**

- **(A) Atlas-label interpretation.** Accept the 2026-11-06 label as the
  selection criterion. Then candidate #1 is Family #189 with the scope in §4.
  The claim will say "Atlas-unformalized as of 2026-11-06; upstream
  unregistered development exists; this is an independent reconstruction."
- **(B) Current-tree interpretation (recommended).** "Unformalized" means no
  complete upstream endpoint. Then the 234-list must be re-baselined before a
  family is chosen. The re-baseline is mechanical: map each stem to the current
  `lean/` tree, resolve the comparator `solution_module`, and record
  `exists / no sorry / no axiom`. Estimated one checkpoint, no Lean proofs.

**D2 — scope of #189 (if A).**

- Sign off on the `k = 3` base case only (`R(C_4,K_3) = 7`,
  `R(C_4,K_4) = 10`), with Lemmas 2.1–2.2 as supporting declarations.
- `k = 4` is a separate future checkpoint and is not authorised by this
  sign-off.

**D3 — file and registry.**

- Authorise creation of
  `lean/spec_v4/certificates/CycleClique_Ramsey_Base.lean`.
- Authorise the corresponding README theorem-registry row **after** the kernel
  and gate results exist, not before.

If the Owner chooses (B), no Lean file is created at this checkpoint and the
next deliverable is the re-baseline report.

---

## 9. What was not done

- No `.lean` file was created.
- No `README.MD` row was added or modified.
- No `manifest.json` was touched.
- No seal was recomputed.
- No upstream code was imported, vendored or built.
- No claim of `PASS`, `VERIFIED` or `PROVEN` is made in this dossier. The
  upstream status is a textual screen, not a kernel result.

---

## 10. Reproduction commands

```powershell
# Atlas record and drift evidence
python -c "import json; d=json.load(open('reports/openai_math_verification_atlas.json',encoding='utf-8')); f=[x for x in d['families'] if x['index']==189][0]; print(f['title'], f['formalized'], f['candidate_matches'])"

# Upstream endpoint files (textual screen)
# https://raw.githubusercontent.com/hamzabellouch/math/main/lean/OAI/Combinatorics/Ramsey/CycleClique/Main.lean
# https://raw.githubusercontent.com/hamzabellouch/math/main/lean/OAI/GameTheory/SnakyTwentyOne/Main.lean
# https://raw.githubusercontent.com/hamzabellouch/math/main/lean/OAI/Combinatorics/Sidorenko/RandomHost.lean
# https://raw.githubusercontent.com/hamzabellouch/math/main/lean/OAI/Analysis/MutuallyUnbiased/Main.lean

# Local state at authoring time
git rev-parse HEAD
git status --porcelain
```
