import spec_v4.certificates.Wall_D2_FoxMinor
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Dimension.Constructions

/-!
# Wall_D2_TwistedCohomology.lean -- the twisted Fox chain complex

Scope: FORMAL_FINITE_THEOREM.
-/

namespace Math30.Certificates.WallD2

open Matrix

/-- The character `ρ` on the five edges `x₁, a₁, x₂, a₂, s`. -/
def rho (ζ : ℂ) : Fin 5 → ℂ := ![-1, ζ, ζ ^ 2, -1, 1]

/-- The twisted augmentation boundary `1 - ρ` on the five edges. -/
def foxBoundary1 (ζ : ℂ) : Matrix (Fin 1) (Fin 5) ℂ :=
  fun _ j => 1 - rho ζ j

/-- The twisted second boundary `Dᵀ : ℂ⁴ → ℂ⁵`. -/
def foxBoundary2 (ζ : ℂ) : Matrix (Fin 5) (Fin 4) ℂ := (foxMatrix ζ)ᵀ

theorem foxBoundary1_ne_zero (ζ : ℂ) : foxBoundary1 ζ ≠ 0 := by
  intro h
  have h00 : foxBoundary1 ζ 0 0 = 0 := by
    have := congrFun (congrFun h 0) 0
    simpa using this
  simp [foxBoundary1, rho] at h00

lemma foxMatrix_mulVec_foxBoundary1 (ζ : ℂ) :
    (foxMatrix ζ).mulVec (fun j => foxBoundary1 ζ 0 j) = 0 := by
  ext i
  fin_cases i <;>
    simp [foxMatrix, foxBoundary1, rho, Matrix.mulVec, dotProduct, Fin.sum_univ_five] <;>
    ring

theorem twisted_chain_complex_exact (ζ : ℂ) :
    foxBoundary1 ζ * foxBoundary2 ζ = 0 := by
  ext i j
  fin_cases i
  have h := congrFun (foxMatrix_mulVec_foxBoundary1 ζ) j
  calc (foxBoundary1 ζ * foxBoundary2 ζ) 0 j
      = ∑ k, foxBoundary1 ζ 0 k * foxMatrix ζ j k := by
          simp [foxBoundary2, Matrix.mul_apply]
    _ = ∑ k, foxMatrix ζ j k * foxBoundary1 ζ 0 k := by
          refine Finset.sum_congr rfl ?_
          intro k _
          ring
    _ = 0 := by simpa [Matrix.mulVec, dotProduct] using h

theorem twisted_h1_vanishes (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    LinearMap.ker (Matrix.vecMulLinear (foxMatrix ζ)) = ⊥ := by
  rw [LinearMap.ker_eq_bot]
  simpa [Matrix.coe_vecMulLinear] using twisted_boundary_injective ζ hζ h1

noncomputable def kernelVector (ζ : ℂ) : Fin 5 → ℂ :=
  ![1, (1 - ζ) / 2, (1 - ζ ^ 2) / 2, 1, 0]

lemma foxMatrix_mulVec_kernelVector (ζ : ℂ) :
    (foxMatrix ζ).mulVec (kernelVector ζ) = 0 := by
  ext i
  fin_cases i <;>
    simp [foxMatrix, kernelVector, Matrix.mulVec, dotProduct, Fin.sum_univ_five] <;>
    ring

def cokernelWitness : Fin 5 → ℂ := ![1, 0, 0, 1, 0]

lemma cokernelWitness_dot_kernelVector (ζ : ℂ) :
    dotProduct cokernelWitness (kernelVector ζ) = 2 := by
  simp [cokernelWitness, kernelVector, dotProduct, Fin.sum_univ_five]
  norm_num

theorem twisted_h2_cokernel_nontrivial (ζ : ℂ) :
    ¬ Function.Surjective (fun v : Fin 4 → ℂ => Matrix.vecMul v (foxMatrix ζ)) := by
  intro hsurj
  obtain ⟨v, hv⟩ := hsurj cokernelWitness
  have hdot := congrArg (fun y => dotProduct y (kernelVector ζ)) hv
  have hleft : dotProduct (Matrix.vecMul v (foxMatrix ζ)) (kernelVector ζ) = 0 := by
    rw [← Matrix.dotProduct_mulVec v (foxMatrix ζ) (kernelVector ζ)]
    rw [foxMatrix_mulVec_kernelVector, dotProduct_zero]
  have hright : dotProduct cokernelWitness (kernelVector ζ) = 2 :=
    cokernelWitness_dot_kernelVector ζ
  rw [hleft, hright] at hdot
  norm_num at hdot

theorem twisted_cokernel_finrank (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    Module.finrank ℂ
      ((Fin 5 → ℂ) ⧸ LinearMap.range (Matrix.vecMulLinear (foxMatrix ζ))) = 1 := by
  have hker : LinearMap.ker (Matrix.vecMulLinear (foxMatrix ζ)) = ⊥ :=
    twisted_h1_vanishes ζ hζ h1
  have hrange : Module.finrank ℂ
      (LinearMap.range (Matrix.vecMulLinear (foxMatrix ζ))) = 4 := by
    have h := LinearMap.finrank_range_add_finrank_ker
      (Matrix.vecMulLinear (foxMatrix ζ))
    rw [hker] at h
    simp at h
    simpa using h
  have hq := Submodule.finrank_quotient_add_finrank
    (LinearMap.range (Matrix.vecMulLinear (foxMatrix ζ)))
  rw [hrange] at hq
  have hV : Module.finrank ℂ (Fin 5 → ℂ) = 5 := by simp
  omega

theorem no_nonzero_fin4_boundary (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1)
    (b : Matrix (Fin 1) (Fin 4) ℂ) (hb : b * foxMatrix ζ = 0) : b = 0 := by
  have hli := foxMatrix_rows_linearIndependent ζ hζ h1
  rw [Fintype.linearIndependent_iff] at hli
  ext i j
  fin_cases i
  have hrow : ∑ k, b 0 k • (foxMatrix ζ).row k = 0 := by
    ext j
    have h := congrFun (congrFun hb 0) j
    simpa [Matrix.mul_apply, Matrix.row, Finset.sum_apply, smul_eq_mul] using h
  have hzero := hli (fun k => b 0 k) hrow
  exact hzero j

#print axioms rho
#print axioms foxBoundary1
#print axioms foxBoundary2
#print axioms foxBoundary1_ne_zero
#print axioms foxMatrix_mulVec_foxBoundary1
#print axioms twisted_chain_complex_exact
#print axioms twisted_h1_vanishes
#print axioms kernelVector
#print axioms foxMatrix_mulVec_kernelVector
#print axioms cokernelWitness
#print axioms cokernelWitness_dot_kernelVector
#print axioms twisted_h2_cokernel_nontrivial
#print axioms twisted_cokernel_finrank
#print axioms no_nonzero_fin4_boundary

end Math30.Certificates.WallD2
