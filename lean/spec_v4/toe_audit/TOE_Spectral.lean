import Mathlib

/-!
# TOE spectral correction: what the stated derivations actually give

`gemini-code-1789995055367.md` defines the noncommutative torus derivations by

    δ₁(U^n V^m) = 2πi n U^n V^m,    δ₂(U^n V^m) = 2πi m U^n V^m

and then asserts the eigenvalue formula

    λ_{n,m} = ±2π √(n² + m²θ²).

This file checks the finite algebra behind that step.  On the monomial
`U^n V^m` the two off-diagonal entries of `D = [[0, δ₁-iδ₂],[δ₁+iδ₂, 0]]` are

    A = 2π(m + in),    B = -2π(m - in) = -conj A,

so the 2×2 block squares to `-|A|²`, and the self-adjoint normalisation has
square `|A|² = 4π²(n² + m²)`.  That value is independent of `θ`.

Consequences proved below:

* the gap is `2π` on every nonzero lattice point;
* the asserted `θ`-dependence does not follow from the stated derivations;
* the two formulas printed in the corpus disagree for every `θ ≠ 0`.

Nothing here is operator theory.  Unboundedness, domains, and the
self-adjointness of a closure are **not** formalised, and no claim about the
full spectral triple is made.  What is refuted is the derivation of the printed
formula from the printed definitions.
-/

namespace TOE

open Complex ComplexConjugate

noncomputable section

/-- Off-diagonal entry `δ₁ - iδ₂` on the monomial `U^n V^m`. -/
def diracA (n m : ℤ) : ℂ := ((2 * Real.pi : ℝ) : ℂ) * ((m : ℝ) + (n : ℝ) * I)

/-- Off-diagonal entry `δ₁ + iδ₂` on the same monomial. -/
def diracB (n m : ℤ) : ℂ := -(((2 * Real.pi : ℝ) : ℂ) * ((m : ℝ) - (n : ℝ) * I))

/-- The lower entry is the negative conjugate of the upper one, which is why the
block is skew-adjoint before the `-i` normalisation. -/
theorem diracB_eq_neg_conj (n m : ℤ) : diracB n m = -conj (diracA n m) := by
  unfold diracA diracB
  simp only [map_mul, map_add, Complex.conj_ofReal, Complex.conj_I]
  ring

/-- The squared modulus of the upper entry. -/
theorem normSq_diracA (n m : ℤ) :
    Complex.normSq (diracA n m) = 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := by
  unfold diracA
  rw [Complex.normSq_mul, Complex.normSq_ofReal, Complex.normSq_add_mul_I]
  ring

/-- The self-adjoint normalisation of the block squares to `|A|²`, and that
value is `4π²(n² + m²)`, with no `θ`. -/
theorem dirac_block_square (n m : ℤ) :
    -(diracA n m * diracB n m)
      = ((4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) : ℝ) : ℂ) := by
  rw [diracB_eq_neg_conj, mul_neg, Complex.mul_conj, normSq_diracA, neg_neg]

/-- The block is strictly positive on every nonzero lattice point. -/
theorem dirac_gap_pos {n m : ℤ} (h : n ≠ 0 ∨ m ≠ 0) :
    0 < 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := by
  have hsq : 0 < (n : ℝ) ^ 2 + (m : ℝ) ^ 2 := by
    rcases h with hn | hm
    · have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn
      nlinarith [sq_pos_of_ne_zero hn', sq_nonneg (m : ℝ)]
    · have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm
      nlinarith [sq_pos_of_ne_zero hm', sq_nonneg (n : ℝ)]
  positivity

/-- The gap is at least `2π`: on the integer lattice `n² + m² ≥ 1`. -/
theorem dirac_gap_ge {n m : ℤ} (h : n ≠ 0 ∨ m ≠ 0) :
    4 * Real.pi ^ 2 ≤ 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := by
  have h1 : (1 : ℝ) ≤ (n : ℝ) ^ 2 + (m : ℝ) ^ 2 := by
    have hZ : (1 : ℤ) ≤ n ^ 2 + m ^ 2 := by
      rcases h with hn | hm
      · have hn1 : (1 : ℤ) ≤ n ^ 2 := by
          nlinarith [Int.one_le_abs hn, sq_abs n]
        nlinarith [sq_nonneg m]
      · have hm1 : (1 : ℤ) ≤ m ^ 2 := by
          nlinarith [Int.one_le_abs hm, sq_abs m]
        nlinarith [sq_nonneg n]
    exact_mod_cast hZ
  nlinarith [Real.pi_pos, h1]

/-- **The printed formula is not the computed one.**  For every nonzero `m` and
every `θ` with `θ² ≠ 1`, the `θ`-dependent value differs from the value the
stated derivations produce.  The two agree only on the axis `m = 0` or when
`θ = ±1`. -/
theorem corpus_theta_dependence_not_derived {n m : ℤ} (hm : m ≠ 0) {θ : ℝ}
    (hθ : θ ^ 2 ≠ 1) :
    4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2)
      ≠ 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2 * θ ^ 2) := by
  intro h
  have hm' : (m : ℝ) ≠ 0 := by exact_mod_cast hm
  have hm2 : (m : ℝ) ^ 2 ≠ 0 := pow_ne_zero 2 hm'
  have hpi : (4 * Real.pi ^ 2 : ℝ) ≠ 0 := by positivity
  have h' : (n : ℝ) ^ 2 + (m : ℝ) ^ 2
      = (n : ℝ) ^ 2 + (m : ℝ) ^ 2 * θ ^ 2 := mul_left_cancel₀ hpi h
  have hm2eq : (m : ℝ) ^ 2 = (m : ℝ) ^ 2 * θ ^ 2 := by linarith
  have hfac : (m : ℝ) ^ 2 * (θ ^ 2 - 1) = 0 := by
    rw [mul_sub, mul_one, ← hm2eq]
    ring
  have hzero : θ ^ 2 - 1 = 0 := by
    rcases mul_eq_zero.mp hfac with h0 | h0
    · exact absurd h0 hm2
    · exact h0
  exact hθ (by linarith)

/-- The corpus prints two different spectra in adjacent lines:
`2π(n + mθ)` and `±2π√(n² + m²θ²)`.  They disagree at `(n, m) = (1, -1)` for
every `θ ≠ 0`. -/
theorem corpus_formulas_disagree {θ : ℝ} (hθ : θ ≠ 0) :
    2 * Real.pi * (1 - θ) ≠ 2 * Real.pi * Real.sqrt (1 + θ ^ 2) := by
  intro h
  have hpi : (0 : ℝ) < 2 * Real.pi := by positivity
  have h1 : 1 - θ = Real.sqrt (1 + θ ^ 2) := by nlinarith
  have hsq : (1 - θ) ^ 2 = 1 + θ ^ 2 := by
    rw [h1, Real.sq_sqrt (by positivity)]
  have hlin : 2 * θ = 0 := by nlinarith [hsq]
  have hzero : θ = 0 := by linarith
  exact hθ hzero

/-- Where the two agree: on the axis `m = 0` the `θ`-dependence is invisible. -/
theorem corpus_formula_agrees_on_axis (n : ℤ) (θ : ℝ) :
    4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (0 : ℝ) ^ 2 * θ ^ 2)
      = 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (0 : ℝ) ^ 2) := by
  ring

/-- Where the two agree: at `θ² = 1`. -/
theorem corpus_formula_agrees_at_unit (n m : ℤ) :
    4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2 * (1 : ℝ) ^ 2)
      = 4 * Real.pi ^ 2 * ((n : ℝ) ^ 2 + (m : ℝ) ^ 2) := by
  norm_num

end

end TOE

#print axioms TOE.diracB_eq_neg_conj
#print axioms TOE.normSq_diracA
#print axioms TOE.dirac_block_square
#print axioms TOE.dirac_gap_pos
#print axioms TOE.dirac_gap_ge
#print axioms TOE.corpus_theta_dependence_not_derived
#print axioms TOE.corpus_formulas_disagree
#print axioms TOE.corpus_formula_agrees_on_axis
#print axioms TOE.corpus_formula_agrees_at_unit
