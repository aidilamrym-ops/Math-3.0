import spec_v4.certificates.Wall_D2_FoxMinor
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.LinearAlgebra.Dimension.Constructions

/-!
# Wall_D2_TwistedCohomology.lean -- the twisted Fox chain complex for Wall's D(2) presentation

Atlas family 321, *A counterexample to Wall's finite D(2) problem*
(preprint `A-Counterexample-to-Walls-D2-Problem-October-6-2026`).

## Epistemic Boundary: FORMAL_FINITE_THEOREM

Scope: FORMAL_FINITE_THEOREM -- for a primitive cube root of unity `ζ`
(`ζ ^ 2 + ζ + 1 = 0`, `ζ ≠ 1`) this file extends the finite Fox-minor
certificate of `Wall_D2_FoxMinor.lean` to the twisted Fox chain complex of the
5-generator, 4-relator presentation

`P = ⟨x₁, a₁, x₂, a₂, s | x₁a₁x₁⁻¹ = a₁⁴, x₂a₂x₂⁻¹ = a₂³, x₁ = a₂¹³, sx₂s⁻¹ = a₁⁵⟩`

with character `ρ(x₁) = -1`, `ρ(a₁) = ζ`, `ρ(x₂) = ζ²`, `ρ(a₂) = -1`,
`ρ(s) = 1`.

## Orientation correction

The task specification asks for a *1×4* row vector `b` with
`b * foxMatrix ζ = 0` and `b ≠ 0`. No such vector exists: the imported theorem
`foxMatrix_rows_linearIndependent` says the four rows of `foxMatrix ζ` are
linearly independent, so the left kernel of `foxMatrix ζ` is trivial. This file
records the impossibility as `no_nonzero_fin4_boundary`.

The mathematically correct twisted boundary is the *1×5* Fox cocycle

`foxBoundary1 ζ = (1 - ρ(x₁), 1 - ρ(a₁), 1 - ρ(x₂), 1 - ρ(a₂), 1 - ρ(s))`

`= (2, 1 - ζ, 1 - ζ², 2, 0)`.

It satisfies the Fox identity `Σ_i (∂r/∂x_i)(1 - ρ(x_i)) = 1 - ρ(r) = 0` for
every relator `r`, which is `foxMatrix ζ *ᵥ foxBoundary1 ζ = 0`, equivalently
`foxBoundary1 ζ * (foxMatrix ζ)ᵀ = 0`. The chain complex is therefore

`ℂ⁴ --(foxMatrix ζ)ᵀ--> ℂ⁵ --(foxBoundary1 ζ)--> ℂ¹`

in the column/homology convention, or dually

`ℂ¹ --(foxBoundary1 ζ)ᵀ--> ℂ⁵ --(foxMatrix ζ)--> ℂ⁴`

in the row/cohomology convention. The two orientations carry the same finite
linear-algebra content; the theorem names below follow the task's names.

## Main results

* `foxBoundary1_ne_zero` -- the twisted boundary is nonzero.
* `twisted_chain_complex_exact` -- `foxBoundary1 ζ * (foxMatrix ζ)ᵀ = 0`.
* `twisted_h1_vanishes` -- `ker (v ↦ v ᵥ* foxMatrix ζ) = ⊥`; this is the
  vanishing of the twisted second homology of the presentation 2-complex
  (`H₂(B; L_ρ) = 0`), equivalently the vanishing of the twisted first
  cohomology `H¹`.
* `twisted_h2_cokernel_nontrivial` -- `v ↦ v ᵥ* foxMatrix ζ` is not
  surjective, with the explicit witness `(1, 0, 0, 1, 0)`; the cokernel is
  one-dimensional, and `twisted_cokernel_finrank` records
  `dim(ℂ⁵ / im ∂₂) = 5 - 4 = 1`.

The topological conclusion of Theorem 1.1 (no finite 2-dimensional model), the
perfectness of `K = ⟨⟨x₁², x₂³⟩⟩`, the finite plus construction and the tower
obstruction are **not** formalized here and remain OPEN in this repository.
The task's 2-generator group `G = ⟨x₁, x₂ | x₁² = x₂³⟩` is the model of the
perfect subgroup `K`; the 4×5 matrix imported from `Wall_D2_FoxMinor.lean` is
the Fox matrix of the ambient 5-generator presentation `P`. This file is a
finite algebraic certificate only; it does not prove Wall's D(2) conjecture or
its negation.

Source: preprint equations `eq:fox-matrix`, `eq:nonzero-minor` and
`lem:twisted-vanishing`.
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

/-- The twisted boundary is nonzero: its `(0, 0)` entry is `2`. -/
theorem foxBoundary1_ne_zero (ζ : ℂ) : foxBoundary1 ζ ≠ 0 := by
  intro h
  have h00 : foxBoundary1 ζ 0 0 = 0 := by
    have := congrFun (congrFun h 0) 0
    simpa using this
  simp [foxBoundary1, rho] at h00

/-- The Fox identity `D *ᵥ (1 - ρ) = 0` for the five edges. -/
lemma foxMatrix_mulVec_foxBoundary1 (ζ : ℂ) :
    (foxMatrix ζ).mulVec (fun j => foxBoundary1 ζ 0 j) = 0 := by
  ext i
  fin_cases i <;>
    simp [foxMatrix, foxBoundary1, rho, Matrix.mulVec, dotProduct, Fin.sum_univ_five] <;>
    ring

/-- `∂₁ ∘ ∂₂ = 0`: the twisted boundary row annihilates the transposed Fox
matrix. This is the Fox identity `Σ_i (∂r/∂x_i)(1 - ρ(x_i)) = 1 - ρ(r) = 0`. -/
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

/-- The twisted second boundary `v ↦ v ᵥ* D` has trivial kernel: this is
`H₂(B; L_ρ) = 0` for the presentation 2-complex (equivalently `H¹ = 0` in the
dual cochain convention). -/
theorem twisted_h1_vanishes (ζ : ℂ)
    (hζ : ζ ^ 2 + ζ + 1 = 0) (h1 : ζ ≠ 1) :
    LinearMap.ker (Matrix.vecMulLinear (foxMatrix ζ)) = ⊥ := by
  rw [LinearMap.ker_eq_bot]
  simpa [Matrix.coe_vecMulLinear] using twisted_boundary_injective ζ hζ h1

/-- A nonzero vector in the kernel of `D : ℂ⁴ → ℂ⁵`, used to separate the
cokernel witness from the range. -/
noncomputable def kernelVector (ζ : ℂ) : Fin 5 → ℂ :=
  ![1, (1 - ζ) / 2, (1 - ζ ^ 2) / 2, 1, 0]

lemma foxMatrix_mulVec_kernelVector (ζ : ℂ) :
    (foxMatrix ζ).mulVec (kernelVector ζ) = 0 := by
  ext i
  fin_cases i <;>
    simp [foxMatrix, kernelVector, Matrix.mulVec, dotProduct, Fin.sum_univ_five] <;>
    ring

/-- The explicit cokernel witness `(1, 0, 0, 1, 0)`. -/
def cokernelWitness : Fin 5 → ℂ := ![1, 0, 0, 1, 0]

lemma cokernelWitness_dot_kernelVector (ζ : ℂ) :
    dotProduct cokernelWitness (kernelVector ζ) = 2 := by
  simp [cokernelWitness, kernelVector, dotProduct, Fin.sum_univ_five]
  norm_num

/-- The twisted second boundary is not surjective: `(1, 0, 0, 1, 0)` is outside
its range. -/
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

/-- The cokernel of the twisted second boundary is one-dimensional:
`dim(ℂ⁵ / im ∂₂) = 5 - 4 = 1`. -/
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

/-- The literal 1×4 boundary requested by the task is necessarily zero: the
left kernel of `foxMatrix ζ` is trivial by row independence. This theorem is
the formal reason for the 1×5 orientation used above. -/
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
