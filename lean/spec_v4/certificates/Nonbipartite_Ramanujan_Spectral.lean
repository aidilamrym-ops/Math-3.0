import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic

/-!
# Family #103 — Deterministic non-bipartite Ramanujan graphs

Scope: FORMAL_GENERAL_THEOREM + FORMAL_FINITE_THEOREM (dual formal scope).

* `FORMAL_GENERAL_THEOREM`
  - `odd_cycle_implies_nonbipartite`: any graph containing an odd cycle admits no proper
    two-colouring, for an arbitrary vertex type `V`.
  - `nonbipartite_ramanujan_excludes_neg_degree`: for every integer matrix `A` and degree
    `d ≥ 3`, the two-sided Ramanujan eigenvalue bound excludes the negative trivial
    eigenvalue `-d`.

* `FORMAL_FINITE_THEOREM`
  - `k4_nonbipartite_ramanujan`: the complete graph `K₄` (`d = 3`) is non-bipartite and its
    integer adjacency matrix satisfies the two-sided Ramanujan bound.
  - `k5_nonbipartite_ramanujan`: the complete graph `K₅` (`d = 4`) is non-bipartite and its
    integer adjacency matrix satisfies the two-sided Ramanujan bound.

The asymptotic Lubotzky–Phillips–Sarnak / Margulis existence theorem (Ramanujan graphs in
every fixed degree) is **not** claimed here; it is OPEN and outside this certificate.  Only
the finite spectral witnesses and the general odd-cycle / spectral-exclusion lemmas are
machine-checked.
-/

namespace Math30.Certificates.NonbipartiteRamanujan

/-- A graph is non-bipartite when it admits no proper two-colouring. -/
def IsNonBipartite {V : Type*} (G : SimpleGraph V) : Prop :=
  ¬ ∃ c : V → Bool, ∀ u v, G.Adj u v → c u ≠ c v

#print axioms IsNonBipartite

/-- In `Bool`, two values that both differ from a common value are equal. -/
lemma bool_eq_of_ne_of_ne {a b z : Bool} (hab : a ≠ b) (haz : a ≠ z) : b = z := by
  cases a with
  | false =>
    cases b with
    | false => exact absurd rfl hab
    | true =>
      cases z with
      | false => exact absurd rfl haz
      | true => rfl
  | true =>
    cases b with
    | true => exact absurd rfl hab
    | false =>
      cases z with
      | true => exact absurd rfl haz
      | false => rfl

#print axioms bool_eq_of_ne_of_ne

/-- A graph containing an odd cycle of length `2 * k + 1` is non-bipartite.

The cycle is given by `f : Fin (2 * k + 1) → V`; `hstep` supplies the edges
`f i — f (i+1)` and `hclose` supplies the closing edge `f (2k) — f 0`. -/
theorem odd_cycle_implies_nonbipartite
    {V : Type*} {G : SimpleGraph V} {k : ℕ}
    (f : Fin (2 * k + 1) → V)
    (hstep : ∀ i : Fin (2 * k), G.Adj (f i.castSucc) (f i.succ))
    (hclose : G.Adj (f (Fin.last (2 * k))) (f 0)) :
    IsNonBipartite G := by
  rintro ⟨c, hc⟩
  have key : ∀ i : Fin (2 * k + 1), c (f i) = c (f 0) ↔ i.val % 2 = 0 := by
    intro i
    refine Fin.induction (motive := fun i : Fin (2 * k + 1) =>
      c (f i) = c (f 0) ↔ i.val % 2 = 0) ?_ ?_ i
    · simp
    · intro j ij
      have hne : c (f j.castSucc) ≠ c (f j.succ) := hc _ _ (hstep j)
      have hb : (c (f j.succ) = c (f 0)) ↔ ¬ (c (f j.castSucc) = c (f 0)) := by
        constructor
        · intro hbz haz
          exact hne (haz.trans hbz.symm)
        · intro haz
          exact bool_eq_of_ne_of_ne hne haz
      rw [hb, ij]
      have hpar : j.succ.val % 2 = 0 ↔ j.val % 2 = 1 := by
        rw [Fin.val_succ]
        have h2 : j.val % 2 = 0 ∨ j.val % 2 = 1 := Nat.mod_two_eq_zero_or_one j.val
        rcases h2 with h | h
        · rw [Nat.add_mod, h]; norm_num
        · rw [Nat.add_mod, h]; norm_num
      rw [hpar, Fin.val_castSucc]
      have h2 : j.val % 2 = 0 ∨ j.val % 2 = 1 := Nat.mod_two_eq_zero_or_one j.val
      rcases h2 with h | h <;> omega
  have hlast := key (Fin.last (2 * k))
  have hval : (Fin.last (2 * k)).val % 2 = 0 := by
    rw [Fin.val_last]
    omega
  have hEq : c (f (Fin.last (2 * k))) = c (f 0) := hlast.mpr hval
  exact (hc _ _ hclose) hEq

#print axioms odd_cycle_implies_nonbipartite

/-- `lam` is an eigenvalue of the integer matrix `A` when some nonzero integer vector `v`
satisfies `A v = lam • v`. -/
def IsEigenvalue {V : Type*} [Fintype V] [DecidableEq V]
    (A : Matrix V V ℤ) (lam : ℤ) : Prop :=
  ∃ v : V → ℤ, v ≠ 0 ∧ A.mulVec v = lam • v

#print axioms IsEigenvalue

/-- Two-sided Ramanujan condition over `ℤ`: every eigenvalue `lam` other than the trivial
degree `d` satisfies `lam ^ 2 ≤ 4 * (d - 1)`. -/
def IsTwoSidedRamanujan {V : Type*} [Fintype V] [DecidableEq V]
    (A : Matrix V V ℤ) (d : ℤ) : Prop :=
  ∀ lam : ℤ, IsEigenvalue A lam → lam ≠ d → lam ^ 2 ≤ 4 * (d - 1)

#print axioms IsTwoSidedRamanujan

/-- For `d ≥ 3` the Ramanujan bound excludes the negative trivial eigenvalue `-d`.
Since `-d ≠ d` and `(-d)^2 = d^2`, the bound would force `d^2 ≤ 4(d-1)`, which is false
for every `d ≥ 3` because `(d - 2)^2 > 0`. -/
theorem nonbipartite_ramanujan_excludes_neg_degree
    {V : Type*} [Fintype V] [DecidableEq V]
    (A : Matrix V V ℤ) (d : ℤ)
    (hRam : IsTwoSidedRamanujan A d) (hd : 3 ≤ d) :
    ¬ IsEigenvalue A (-d) := by
  intro h
  have hne : (-d : ℤ) ≠ d := by omega
  have hb := hRam (-d) h hne
  have hd2 : (0 : ℤ) < d - 2 := by linarith [hd]
  have hpos : (0 : ℤ) < (d - 2) ^ 2 := sq_pos_of_pos hd2
  nlinarith

#print axioms nonbipartite_ramanujan_excludes_neg_degree

/-- The `0/1` adjacency matrix of the complete graph on `Fin n`. -/
def complMat (n : ℕ) : Matrix (Fin n) (Fin n) ℤ :=
  Matrix.of fun i j => if i = j then (0 : ℤ) else 1

#print axioms complMat

/-- The complete-graph adjacency matrix sends `v` to `(∑ v) - v i`. -/
theorem complMat_mulVec {n : ℕ} (v : Fin n → ℤ) (i : Fin n) :
    (complMat n).mulVec v i = (∑ j : Fin n, v j) - v i := by
  have h₁ : (∑ j : Fin n, (if i = j then (0 : ℤ) else 1) * v j)
      = (Finset.univ.erase i).sum v := by
    rw [← Finset.add_sum_erase (Finset.univ : Finset (Fin n))
      (fun j => (if i = j then (0 : ℤ) else 1) * v j) (Finset.mem_univ i)]
    have hzero : (if i = i then (0 : ℤ) else 1) * v i = 0 := by simp
    rw [hzero, zero_add]
    refine Finset.sum_congr rfl ?_
    intro j hj
    have hji : j ≠ i := (Finset.mem_erase.mp hj).1
    have hij : i ≠ j := fun h => hji h.symm
    simp [hij]
  calc
    (complMat n).mulVec v i
        = ∑ j : Fin n, (if i = j then (0 : ℤ) else 1) * v j := by
          simp [complMat, Matrix.mulVec, Matrix.of_apply, dotProduct]
    _ = (Finset.univ.erase i).sum v := h₁
    _ = (∑ j : Fin n, v j) - v i := Finset.sum_erase_eq_sub (Finset.mem_univ i)

#print axioms complMat_mulVec

/-! ## The `K₄` witness (`d = 3`) -/

/-- Integer adjacency matrix of `K₄`. -/
def A4 : Matrix (Fin 4) (Fin 4) ℤ := complMat 4

#print axioms A4

/-- Row-sum formula for the `K₄` adjacency matrix. -/
theorem A4_mulVec (v : Fin 4 → ℤ) (i : Fin 4) :
    (A4.mulVec v) i = (∑ j : Fin 4, v j) - v i := by
  simpa [A4] using complMat_mulVec (n := 4) v i

#print axioms A4_mulVec

/-- The all-ones vector is a `3`-eigenvector of `K₄`, so `3` is an eigenvalue. -/
theorem A4_eigenvalue_three : IsEigenvalue A4 3 := by
  refine ⟨fun _ => 1, ?_, ?_⟩
  · intro h
    have h0 := congrFun h 0
    norm_num at h0
  · funext i
    rw [A4_mulVec]
    simp

#print axioms A4_eigenvalue_three

/-- `K₄` is two-sided Ramanujan with degree `d = 3`.

Any integer eigenvector with eigenvalue `lam` satisfies the four coordinate equations
`S - v i = lam * v i`, where `S = v 0 + v 1 + v 2 + v 3`.  Summing them gives
`3 * S = lam * S`.  If `S ≠ 0` then `lam = 3`; if `S = 0` then `(lam + 1) * v i = 0` for all
`i`, so nonvanishing of `v` forces `lam = -1`, and `(-1)^2 = 1 ≤ 8`. -/
theorem K4_two_sided_ramanujan : IsTwoSidedRamanujan A4 3 := by
  intro lam hlam hne
  rcases hlam with ⟨v, hvne, hv⟩
  have hcoord : ∀ i : Fin 4, (∑ j : Fin 4, v j) - v i = lam * v i := by
    intro i
    have h := congrFun hv i
    simp only [Pi.smul_apply, smul_eq_mul] at h
    rw [A4_mulVec] at h
    exact h
  have hsum : 3 * (∑ j : Fin 4, v j) = lam * (∑ j : Fin 4, v j) := by
    have h := Finset.sum_congr rfl
      (fun i (_ : i ∈ (Finset.univ : Finset (Fin 4))) => hcoord i)
    have hR : (∑ i : Fin 4, lam * v i) = lam * (∑ j : Fin 4, v j) := by
      rw [Finset.mul_sum]
    rw [Finset.sum_sub_distrib, hR] at h
    have hS' : (∑ i : Fin 4, (∑ j : Fin 4, v j)) = 4 * (∑ j : Fin 4, v j) := by
      simp [Finset.sum_const, Finset.card_univ, Fintype.card_fin]
    rw [hS'] at h
    linarith
  by_cases hS0 : (∑ j : Fin 4, v j) = 0
  ·
    have hcoord' : ∀ i : Fin 4, (lam + 1) * v i = 0 := by
      intro i
      have hi := hcoord i
      rw [hS0] at hi
      nlinarith
    have hex : ∃ i, v i ≠ 0 := by
      by_contra h
      push Not at h
      exact hvne (funext h)
    obtain ⟨i, hi⟩ := hex
    have hlam : lam = -1 := by
      rcases mul_eq_zero.mp (hcoord' i) with h | h
      · linarith
      · exact absurd h hi
    rw [hlam]
    norm_num
  · have h' : (3 - lam) * (∑ j : Fin 4, v j) = 0 := by nlinarith
    rcases mul_eq_zero.mp h' with h | h
    · have hlam : lam = 3 := by linarith
      exact absurd hlam hne
    · exact absurd h hS0

#print axioms K4_two_sided_ramanujan

/-- `K₄` contains the triangle `0 — 1 — 2 — 0`, hence is non-bipartite. -/
theorem K4_nonbipartite : IsNonBipartite (SimpleGraph.completeGraph (Fin 4)) := by
  let f : Fin 3 → Fin 4 := fun i => ⟨i.val, by omega⟩
  have hstep : ∀ i : Fin 2, (SimpleGraph.completeGraph (Fin 4)).Adj (f i.castSucc) (f i.succ) := by
    intro i
    fin_cases i <;> simp [f]
  have hclose : (SimpleGraph.completeGraph (Fin 4)).Adj (f (Fin.last 2)) (f 0) := by
    simp [f]
  exact odd_cycle_implies_nonbipartite (k := 1) f hstep hclose

#print axioms K4_nonbipartite

/-- Combined `K₄` witness: non-bipartite **and** two-sided Ramanujan with `d = 3`. -/
theorem k4_nonbipartite_ramanujan :
    IsNonBipartite (SimpleGraph.completeGraph (Fin 4)) ∧ IsTwoSidedRamanujan A4 3 :=
  ⟨K4_nonbipartite, K4_two_sided_ramanujan⟩

#print axioms k4_nonbipartite_ramanujan

/-! ## The `K₅` witness (`d = 4`) -/

/-- Integer adjacency matrix of `K₅`. -/
def A5 : Matrix (Fin 5) (Fin 5) ℤ := complMat 5

#print axioms A5

/-- Row-sum formula for the `K₅` adjacency matrix. -/
theorem A5_mulVec (v : Fin 5 → ℤ) (i : Fin 5) :
    (A5.mulVec v) i = (∑ j : Fin 5, v j) - v i := by
  simpa [A5] using complMat_mulVec (n := 5) v i

#print axioms A5_mulVec

/-- The all-ones vector is a `4`-eigenvector of `K₅`, so `4` is an eigenvalue. -/
theorem A5_eigenvalue_four : IsEigenvalue A5 4 := by
  refine ⟨fun _ => 1, ?_, ?_⟩
  · intro h
    have h0 := congrFun h 0
    norm_num at h0
  · funext i
    rw [A5_mulVec]
    simp

#print axioms A5_eigenvalue_four

/-- `K₅` is two-sided Ramanujan with degree `d = 4`.

Summing the five coordinate equations gives `4 * S = lam * S`.  If `S ≠ 0` then `lam = 4`;
if `S = 0` then nonvanishing of `v` forces `lam = -1`, and `(-1)^2 = 1 ≤ 12`. -/
theorem K5_two_sided_ramanujan : IsTwoSidedRamanujan A5 4 := by
  intro lam hlam hne
  rcases hlam with ⟨v, hvne, hv⟩
  have hcoord : ∀ i : Fin 5, (∑ j : Fin 5, v j) - v i = lam * v i := by
    intro i
    have h := congrFun hv i
    simp only [Pi.smul_apply, smul_eq_mul] at h
    rw [A5_mulVec] at h
    exact h
  have hsum : 4 * (∑ j : Fin 5, v j) = lam * (∑ j : Fin 5, v j) := by
    have h := Finset.sum_congr rfl
      (fun i (_ : i ∈ (Finset.univ : Finset (Fin 5))) => hcoord i)
    have hR : (∑ i : Fin 5, lam * v i) = lam * (∑ j : Fin 5, v j) := by
      rw [Finset.mul_sum]
    rw [Finset.sum_sub_distrib, hR] at h
    have hS' : (∑ i : Fin 5, (∑ j : Fin 5, v j)) = 5 * (∑ j : Fin 5, v j) := by
      simp [Finset.sum_const, Finset.card_univ, Fintype.card_fin]
    rw [hS'] at h
    linarith
  by_cases hS0 : (∑ j : Fin 5, v j) = 0
  ·
    have hcoord' : ∀ i : Fin 5, (lam + 1) * v i = 0 := by
      intro i
      have hi := hcoord i
      rw [hS0] at hi
      nlinarith
    have hex : ∃ i, v i ≠ 0 := by
      by_contra h
      push Not at h
      exact hvne (funext h)
    obtain ⟨i, hi⟩ := hex
    have hlam : lam = -1 := by
      rcases mul_eq_zero.mp (hcoord' i) with h | h
      · linarith
      · exact absurd h hi
    rw [hlam]
    norm_num
  · have h' : (4 - lam) * (∑ j : Fin 5, v j) = 0 := by nlinarith
    rcases mul_eq_zero.mp h' with h | h
    · have hlam : lam = 4 := by linarith
      exact absurd hlam hne
    · exact absurd h hS0

#print axioms K5_two_sided_ramanujan

/-- `K₅` contains the triangle `0 — 1 — 2 — 0`, hence is non-bipartite. -/
theorem K5_nonbipartite : IsNonBipartite (SimpleGraph.completeGraph (Fin 5)) := by
  let f : Fin 3 → Fin 5 := fun i => ⟨i.val, by omega⟩
  have hstep : ∀ i : Fin 2, (SimpleGraph.completeGraph (Fin 5)).Adj (f i.castSucc) (f i.succ) := by
    intro i
    fin_cases i <;> simp [f]
  have hclose : (SimpleGraph.completeGraph (Fin 5)).Adj (f (Fin.last 2)) (f 0) := by
    simp [f]
  exact odd_cycle_implies_nonbipartite (k := 1) f hstep hclose

#print axioms K5_nonbipartite

/-- Combined `K₅` witness: non-bipartite **and** two-sided Ramanujan with `d = 4`. -/
theorem k5_nonbipartite_ramanujan :
    IsNonBipartite (SimpleGraph.completeGraph (Fin 5)) ∧ IsTwoSidedRamanujan A5 4 :=
  ⟨K5_nonbipartite, K5_two_sided_ramanujan⟩

#print axioms k5_nonbipartite_ramanujan

end Math30.Certificates.NonbipartiteRamanujan
