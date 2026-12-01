import Mathlib.Tactic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-!
# Wall_D2_FoxMinor.lean -- the finite Fox-minor certificate for Wall's D(2) problem

Atlas family 321, *A counterexample to Wall's finite D(2) problem*
(preprint `A-Counterexample-to-Walls-D2-Problem-October-6-2026`).

## Epistemic Boundary: FORMAL_FINITE_THEOREM

Scope: FORMAL_FINITE_THEOREM -- for a primitive cube root of unity `ζ`
(`ζ ^ 2 + ζ + 1 = 0`, `ζ ≠ 1`) this file proves four finite algebraic facts
about the presentation

`P = ⟨x₁, a₁, x₂, a₂, s | x₁a₁x₁⁻¹ = a₁⁴, x₂a₂x₂⁻¹ = a₂³, x₁ = a₂¹³, sx₂s⁻¹ = a₁⁵⟩`

and the character `ρ(x₁) = -1`, `ρ(a₁) = ζ`, `ρ(x₂) = ζ²`, `ρ(a₂) = -1`,
`ρ(s) = 1`:

* `foxMinor_det` -- the `(x₁, a₁, x₂, s)` minor of the evaluated Fox matrix
  has determinant `-4 * (1 - ζ ^ 2)`;
* `foxMinor_det_ne_zero` -- that determinant is nonzero;
* `foxMatrix_rows_linearIndependent` -- the four rows of the evaluated Fox
  matrix are linearly independent;
* `twisted_boundary_injective` -- the twisted second boundary
  `Dᵀ : ℂ⁴ → ℂ⁵` of the presentation 2-complex is injective, so
  `H₂(B; L_ρ) = 0` because `B` has no 3-cells.

The topological conclusion of Theorem 1.1 (no finite 2-dimensional model),
the perfectness of `K = ⟨⟨x₁², x₂³⟩⟩`, the finite plus construction and the
tower obstruction are **not** formalized here and remain OPEN in this
repository. This file is a finite algebraic certificate only; it does not
prove Wall's D(2) conjecture or its negation.

Source: preprint equations `eq:fox-matrix`, `eq:nonzero-minor` and
`lem:twisted-vanishing`.
-/

namespace Math30.Certificates.WallD2

open Matrix

/-- Evaluated Fox matrix of the four relators, edges ordered
`x₁, a₁, x₂, a₂, s` (preprint `eq:fox-matrix`). -/
def foxMatrix (ζ : ℂ) : Matrix (Fin 4) (Fin 5) ℂ :=
  !![1 - ζ, -2, 0, 0, 0;
     0, 0, 2, ζ ^ 2 - 1, 0;
     1, 0, 0, -1, 0;
     0, -(1 + ζ), 1, 0, 1 - ζ ^ 2]

/-- The minor's column selection `0, 1, 2, 4`, i.e. the edges
`x₁, a₁, x₂, s`. -/
def minorCol : Fin 4 → Fin 5 := ![0, 1, 2, 4]

/-- The `(x₁, a₁, x₂, s)` minor (columns `0, 1, 2, 4`) of `foxMatrix`
(preprint `eq:nonzero-minor`). -/
def foxMinor (ζ : ℂ) : Matrix (Fin 4) (Fin 4) ℂ :=
  !![1 - ζ, -2, 0, 0;
     0, 0, 2, 0;
     1, 0, 0, 0;
     0, -(1 + ζ), 1, 1 - ζ ^ 2]

/-- The `3 × 3` matrix obtained by expanding `foxMinor` along its third row
`(1, 0, 0, 0)`. -/
def foxMinor3 (ζ : ℂ) : Matrix (Fin 3) (Fin 3) ℂ :=
  !![ -2, 0, 0;
      0, 2, 0;
      -(1 + ζ), 1, 1 - ζ ^ 2]

lemma foxMinor_eq_submatrix (ζ : ℂ) :
    foxMinor ζ = (foxMatrix ζ).submatrix id minorCol := by
  ext i j
  fin_cases i <;> fin_cases j <;> rfl

lemma foxMinor_row (ζ : ℂ) (i : Fin 4) :
    (foxMinor ζ).row i = fun j : Fin 4 => (foxMatrix ζ).row i (minorCol j) := by
  rw [foxMinor_eq_submatrix]
  rfl

@[simp] lemma foxMinor_2_0 (ζ : ℂ) : (foxMinor ζ) 2 0 = 1 := rfl
@[simp] lemma foxMinor_2_1 (ζ : ℂ) : (foxMinor ζ) 2 1 = 0 := rfl
@[simp] lemma foxMinor_2_2 (ζ : ℂ) : (foxMinor ζ) 2 2 = 0 := rfl
@[simp] lemma foxMinor_2_3 (ζ : ℂ) : (foxMinor ζ) 2 3 = 0 := rfl

lemma foxMinor3_det (ζ : ℂ) : (foxMinor3 ζ).det = -4 * (1 - ζ ^ 2) := by
  rw [Matrix.det_fin_three]
  simp only [foxMinor3, neg_add_rev, Fin.isValue, Matrix.of_apply, Matrix.cons_val',
    Matrix.cons_val_zero, Matrix.cons_val_fin_one, Matrix.cons_val_one, Matrix.cons_val,
    neg_mul, mul_zero, mul_one, sub_zero, zero_mul, add_zero, neg_inj]
  ring

lemma foxMinor_submatrix_succ (ζ : ℂ) :
    (foxMinor ζ).submatrix (Fin.succAbove 2) Fin.succ = foxMinor3 ζ := by
  have h20 : (Fin.succAbove 2 0 : Fin 4) = 0 := by decide
  have h21 : (Fin.succAbove 2 1 : Fin 4) = 1 := by decide
  have h22 : (Fin.succAbove 2 2 : Fin 4) = 3 := by decide
  have h00 : (Fin.succ 0 : Fin 4) = 1 := by decide
  have h01 : (Fin.succ 1 : Fin 4) = 2 := by decide
  have h02 : (Fin.succ 2 : Fin 4) = 3 := by decide
  ext i j
  fin_cases i <;> fin_cases j <;> simp [foxMinor, foxMinor3, h20, h21, h22, h00, h01, h02]

theorem foxMinor_det (ζ : ℂ) : (foxMinor ζ).det = -4 * (1 - ζ ^ 2) := by
  rw [Matrix.det_succ_row (i := 2)]
  rw [Fin.sum_univ_four]
  simp only [foxMinor_2_0, foxMinor_2_1, foxMinor_2_2, foxMinor_2_3, mul_zero, mul_one,
    zero_mul, add_zero, Fin.succAbove_zero]
  rw [foxMinor_submatrix_succ]
  rw [foxMinor3_det]
  norm_num

theorem foxMinor_det_ne_zero (ζ : ℂ) (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    (foxMinor ζ).det ≠ 0 := by
  rw [foxMinor_det]
  intro h
  have h4 : (-4 : ℂ) ≠ 0 := by norm_num
  have hz : (1 : ℂ) - ζ ^ 2 = 0 := (mul_eq_zero.mp h).resolve_left h4
  have hsq : ζ ^ 2 = 1 := by linear_combination -hz
  have hfac : (ζ - 1) * (ζ + 1) = 0 := by linear_combination hsq
  rcases mul_eq_zero.mp hfac with hminus | hplus
  · exact h1 (sub_eq_zero.mp hminus)
  · have hneg : ζ = -1 := by linear_combination hplus
    rw [hneg] at hζ
    norm_num at hζ

theorem vecMul_eq_sum_rows {m n : Type*} [Fintype m] (v : m → ℂ)
    (M : Matrix m n ℂ) : Matrix.vecMul v M = ∑ i, v i • M.row i := by
  ext j
  simp [Matrix.vecMul, dotProduct, Matrix.row, Finset.sum_apply, smul_eq_mul]

theorem foxMatrix_rows_linearIndependent (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    LinearIndependent ℂ (fun i : Fin 4 => (foxMatrix ζ).row i) := by
  have hminor : LinearIndependent ℂ (fun i : Fin 4 => (foxMinor ζ).row i) :=
    Matrix.linearIndependent_rows_of_det_ne_zero (foxMinor_det_ne_zero ζ hζ h1)
  rw [Fintype.linearIndependent_iff] at hminor ⊢
  intro g hg
  apply hminor g
  funext j
  have hcomp := congrFun (congrArg (fun v : Fin 5 → ℂ => fun j : Fin 4 => v (minorCol j)) hg) j
  simpa [foxMinor_row, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] using hcomp

theorem twisted_boundary_injective (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    Function.Injective (fun v : Fin 4 → ℂ => Matrix.vecMul v (foxMatrix ζ)) := by
  have hli := foxMatrix_rows_linearIndependent ζ hζ h1
  rw [Fintype.linearIndependent_iff] at hli
  intro u v huv
  have hdiff : Matrix.vecMul (u - v) (foxMatrix ζ) = 0 := by
    ext j
    have h := congrFun huv j
    simp only [Matrix.vecMul, dotProduct, Pi.sub_apply] at h ⊢
    calc ∑ i, (u i - v i) * foxMatrix ζ i j
        = ∑ i, (u i * foxMatrix ζ i j - v i * foxMatrix ζ i j) := by
          refine Finset.sum_congr rfl ?_
          intro i _
          ring
      _ = ∑ i, u i * foxMatrix ζ i j - ∑ i, v i * foxMatrix ζ i j := by
          rw [Finset.sum_sub_distrib]
      _ = 0 := by rw [h, sub_self]
  have hsum : ∑ i, (u i - v i) • (foxMatrix ζ).row i = 0 := by
    rw [← vecMul_eq_sum_rows]
    exact hdiff
  have hzero := hli (fun i => u i - v i) hsum
  funext i
  exact sub_eq_zero.mp (hzero i)

#print axioms foxMatrix
#print axioms minorCol
#print axioms foxMinor
#print axioms foxMinor3
#print axioms foxMinor_eq_submatrix
#print axioms foxMinor_row
#print axioms foxMinor_2_0
#print axioms foxMinor_2_1
#print axioms foxMinor_2_2
#print axioms foxMinor_2_3
#print axioms foxMinor3_det
#print axioms foxMinor_submatrix_succ
#print axioms foxMinor_det
#print axioms foxMinor_det_ne_zero
#print axioms vecMul_eq_sum_rows
#print axioms foxMatrix_rows_linearIndependent
#print axioms twisted_boundary_injective

end Math30.Certificates.WallD2
