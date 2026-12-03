import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.Algebra.Polynomial.SpecificDegree
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic

/-!
# Family #142 — Deterministic polynomial factorization over prime fields (degree-two binomial fragment)

Scope: FORMAL_GENERAL_THEOREM + FORMAL_FINITE_THEOREM (dual formal scope).

* `FORMAL_GENERAL_THEOREM`
  - `X_sq_add_one_irreducible_iff`: for every prime `p`, the polynomial
    `X ^ 2 + 1` is irreducible over `ZMod p` exactly when `p % 4 = 3`.
  - `X_sq_add_one_reducible_iff`: equivalently, `X ^ 2 + 1` is reducible over
    `ZMod p` exactly when `p % 4 ≠ 3`.
  The proof combines the quadratic-residue criterion for `-1` in `ZMod p`
  (`ZMod.exists_sq_eq_neg_one_iff`) with the degree-two/three root criterion
  for polynomial irreducibility.  It yields a deterministic decision procedure
  for this infinite binomial family: inspect `p % 4`.

* `FORMAL_FINITE_THEOREM` (explicit witnesses)
  - `X ^ 2 + 1` is irreducible over `ZMod p` for `p = 3, 7, 11, 19`;
  - `X ^ 2 + 1` is reducible over `ZMod p` for `p = 5, 13`;
  - explicit factorizations over `ZMod 5` and `ZMod 13`:
    `X ^ 2 + 1 = (X - 2) * (X + 2)` and
    `X ^ 2 + 1 = (X - 5) * (X + 5)`.

The general deterministic polynomial-factorization algorithm over arbitrary
prime fields, and the asymptotic/algorithmic complexity claim of the family,
are **OPEN** and are not claimed here.  Only the degree-two binomial
irreducibility criterion and the listed finite factorizations are
machine-checked.
-/

open Polynomial

namespace Math30.Certificates.DeterministicFactorization

/-- For every prime `p`, `X ^ 2 + 1` is irreducible over `ZMod p` exactly when
`p % 4 = 3`. -/
theorem X_sq_add_one_irreducible_iff (p : ℕ) [Fact p.Prime] :
    Irreducible (X ^ 2 + 1 : (ZMod p)[X]) ↔ p % 4 = 3 := by
  have hdeg : (X ^ 2 + 1 : (ZMod p)[X]).natDegree = 2 := by
    simpa using (natDegree_X_pow_add_C (n := 2) (r := (1 : ZMod p)))
  have hne : (X ^ 2 + 1 : (ZMod p)[X]) ≠ 0 := by
    intro h0
    rw [h0] at hdeg
    norm_num at hdeg
  have hcrit : Irreducible (X ^ 2 + 1 : (ZMod p)[X]) ↔
      (X ^ 2 + 1 : (ZMod p)[X]).roots = 0 :=
    irreducible_iff_roots_eq_zero_of_degree_le_three (by rw [hdeg])
      (by rw [hdeg]; norm_num)
  rw [hcrit]
  constructor
  · intro hroots
    by_contra hp
    obtain ⟨y, hy⟩ := (ZMod.exists_sq_eq_neg_one_iff (p := p)).mpr hp
    have hy' : y ^ 2 = -1 := by rw [pow_two]; exact hy.symm
    have hroot : (X ^ 2 + 1 : (ZMod p)[X]).IsRoot y := by
      simp [IsRoot, eval_add, eval_pow, eval_X, eval_one, hy']
    have hmem : y ∈ (X ^ 2 + 1 : (ZMod p)[X]).roots := by
      rwa [mem_roots hne]
    rw [hroots] at hmem
    simp at hmem
  · intro hp
    apply Multiset.eq_zero_of_forall_notMem
    intro y hy
    rw [mem_roots hne] at hy
    have h0 : y ^ 2 + 1 = 0 := by
      simpa [IsRoot, eval_add, eval_pow, eval_X, eval_one] using hy
    have hy' : y ^ 2 = -1 := by linear_combination h0
    have hsq : IsSquare (-1 : ZMod p) := ⟨y, by rw [← pow_two]; exact hy'.symm⟩
    exact (ZMod.exists_sq_eq_neg_one_iff (p := p)).mp hsq hp

#print axioms X_sq_add_one_irreducible_iff

/-- Equivalently, `X ^ 2 + 1` is reducible over `ZMod p` exactly when
`p % 4 ≠ 3`. -/
theorem X_sq_add_one_reducible_iff (p : ℕ) [Fact p.Prime] :
    ¬ Irreducible (X ^ 2 + 1 : (ZMod p)[X]) ↔ p % 4 ≠ 3 := by
  rw [X_sq_add_one_irreducible_iff]

#print axioms X_sq_add_one_reducible_iff

/-- `X ^ 2 + 1` is irreducible over `ZMod 3`. -/
theorem irreducible_mod_three : Irreducible (X ^ 2 + 1 : (ZMod 3)[X]) := by
  refine (@X_sq_add_one_irreducible_iff 3 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms irreducible_mod_three

/-- `X ^ 2 + 1` is irreducible over `ZMod 7`. -/
theorem irreducible_mod_seven : Irreducible (X ^ 2 + 1 : (ZMod 7)[X]) := by
  refine (@X_sq_add_one_irreducible_iff 7 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms irreducible_mod_seven

/-- `X ^ 2 + 1` is irreducible over `ZMod 11`. -/
theorem irreducible_mod_eleven : Irreducible (X ^ 2 + 1 : (ZMod 11)[X]) := by
  refine (@X_sq_add_one_irreducible_iff 11 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms irreducible_mod_eleven

/-- `X ^ 2 + 1` is irreducible over `ZMod 19`. -/
theorem irreducible_mod_nineteen : Irreducible (X ^ 2 + 1 : (ZMod 19)[X]) := by
  refine (@X_sq_add_one_irreducible_iff 19 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms irreducible_mod_nineteen

/-- `X ^ 2 + 1` is reducible over `ZMod 5`. -/
theorem reducible_mod_five : ¬ Irreducible (X ^ 2 + 1 : (ZMod 5)[X]) := by
  refine (@X_sq_add_one_reducible_iff 5 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms reducible_mod_five

/-- `X ^ 2 + 1` is reducible over `ZMod 13`. -/
theorem reducible_mod_thirteen : ¬ Irreducible (X ^ 2 + 1 : (ZMod 13)[X]) := by
  refine (@X_sq_add_one_reducible_iff 13 ⟨by norm_num⟩).mpr ?_
  norm_num

#print axioms reducible_mod_thirteen

/-- Explicit factorization over `ZMod 5`: `X ^ 2 + 1 = (X - 2) * (X + 2)`. -/
theorem factor_mod_five :
    (X ^ 2 + 1 : (ZMod 5)[X]) = (X - C 2) * (X + C 2) := by
  have h2 : (2 : ZMod 5) ^ 2 = -1 := by decide
  calc
    (X ^ 2 + 1 : (ZMod 5)[X]) = X ^ 2 - C ((2 : ZMod 5) ^ 2) := by
      rw [h2]
      simp
    _ = (X - C 2) * (X + C 2) := by
      rw [Polynomial.C_pow]
      ring

#print axioms factor_mod_five

/-- Explicit factorization over `ZMod 13`: `X ^ 2 + 1 = (X - 5) * (X + 5)`. -/
theorem factor_mod_thirteen :
    (X ^ 2 + 1 : (ZMod 13)[X]) = (X - C 5) * (X + C 5) := by
  have h5 : (5 : ZMod 13) ^ 2 = -1 := by decide
  calc
    (X ^ 2 + 1 : (ZMod 13)[X]) = X ^ 2 - C ((5 : ZMod 13) ^ 2) := by
      rw [h5]
      simp
    _ = (X - C 5) * (X + C 5) := by
      rw [Polynomial.C_pow]
      ring

#print axioms factor_mod_thirteen

end Math30.Certificates.DeterministicFactorization
