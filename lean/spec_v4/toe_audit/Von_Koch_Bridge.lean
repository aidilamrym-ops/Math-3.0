import Mathlib

/-!
# Von_Koch_Bridge.lean -- conditional analytical bridge

## Scope

This module formalises the **conditional** bridge from the von Koch bound to
sublinear growth of the second Chebyshev error.  It deliberately redeclares
`L` and `psi` with the same bodies as `Chebyshev_Psi_Core.lean`: the core source
lives outside the fixed Lean load path used by `verify.py`, so a direct module
import is not available under this pipeline.

## Definitions (first principles)

* `chebyshevError N = |psi N - N|`.
* `VonKochBoundHolds` is the hypothesis that some `C > 0` satisfies
  `chebyshevError N ≤ C * sqrt N * (log N)^2` for every `N ≥ 2`.

## Proved here (FORMAL_GENERAL_THEOREM / FORMAL_FINITE_THEOREM)

* `chebyshevError_nonneg`
* `log_sq_div_sqrt_tendsto_zero`
* `vonKoch_implies_sublinear_growth`:
  `VonKochBoundHolds → chebyshevError N / N → 0`
* `vonKoch_finite_sample_check`: `chebyshevError 6 < 10`

## Explicit epistemic boundary -- NOT proved here

* `OPEN`: `VonKochBoundHolds` itself.  It is a hypothesis, not a theorem.
* `OPEN`: the Prime Number Theorem `psi N ~ N` without assuming the bound.
* `OPEN`: the implication "RH implies `VonKochBoundHolds`".  This module proves
  only the forward analytic consequence of the bound, assuming the bound.

Only `[propext, Classical.choice, Quot.sound]` are used.
-/

namespace VonKoch

noncomputable section

/-- Least common multiple of `1 .. N`, identical to `ChebyshevPsi.L`. -/
def L (N : ℕ) : ℕ := Finset.lcm (Finset.Icc 1 N) id

/-- Second Chebyshev function, identical to `ChebyshevPsi.psi`. -/
def psi (N : ℕ) : ℝ := Real.log (L N : ℝ)

/-- Absolute error `|psi N - N|`. -/
def chebyshevError (N : ℕ) : ℝ := |psi N - (N : ℝ)|

/-- The von Koch bound as a hypothesis; deliberately not asserted. -/
def VonKochBoundHolds : Prop :=
  ∃ C : ℝ, 0 < C ∧ ∀ N : ℕ, 2 ≤ N →
    chebyshevError N ≤ C * Real.sqrt (N : ℝ) * (Real.log (N : ℝ)) ^ 2

/-- The error term is nonnegative for every `N`. -/
theorem chebyshevError_nonneg (N : ℕ) : 0 ≤ chebyshevError N := by
  unfold chebyshevError
  exact abs_nonneg _

/-- `(log N)^2 / sqrt N` tends to zero over `ℕ`. -/
theorem log_sq_div_sqrt_tendsto_zero :
    Filter.Tendsto (fun N : ℕ => (Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ))
      Filter.atTop (nhds 0) := by
  have hreal : Filter.Tendsto (fun x : ℝ => (Real.log x) ^ 2 / Real.sqrt x)
      Filter.atTop (nhds 0) := by
    have h := (isLittleO_log_rpow_rpow_atTop (s := (1 / 2 : ℝ)) 2 (by norm_num)).tendsto_div_nhds_zero
    apply h.congr'
    filter_upwards [Filter.eventually_ge_atTop (0 : ℝ)] with x hx
    simp [Real.sqrt_eq_rpow]
  exact hreal.comp
    (tendsto_natCast_atTop_atTop :
      Filter.Tendsto (fun N : ℕ => (N : ℝ)) Filter.atTop Filter.atTop)

/-- The von Koch bound forces `chebyshevError N / N → 0`. -/
theorem vonKoch_implies_sublinear_growth (hVK : VonKochBoundHolds) :
    Filter.Tendsto (fun N : ℕ => chebyshevError N / (N : ℝ)) Filter.atTop (nhds 0) := by
  rcases hVK with ⟨C, _hCpos, hC⟩
  have hpoint : ∀ N : ℕ, 2 ≤ N →
      chebyshevError N / (N : ℝ) ≤ C * ((Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ)) := by
    intro N hN
    have hNposNat : 0 < N := by omega
    have hxpos : (0 : ℝ) < (N : ℝ) := by exact_mod_cast hNposNat
    have hs : 0 < Real.sqrt (N : ℝ) := Real.sqrt_pos.2 hxpos
    have hdiv := div_le_div_of_nonneg_right (hC N hN) (le_of_lt hxpos)
    calc
      chebyshevError N / (N : ℝ) ≤
          (C * Real.sqrt (N : ℝ) * (Real.log (N : ℝ)) ^ 2) / (N : ℝ) := hdiv
      _ = C * ((Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ)) := by
        field_simp [ne_of_gt hs, ne_of_gt hxpos]
        rw [Real.sq_sqrt (le_of_lt hxpos)]
        ring
  have hupper : Filter.Tendsto
      (fun N : ℕ => C * ((Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ)))
      Filter.atTop (nhds 0) := by
    simpa using ((tendsto_const_nhds.mul log_sq_div_sqrt_tendsto_zero) :
      Filter.Tendsto
        (fun N : ℕ => C * ((Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ)))
        Filter.atTop (nhds (C * 0)))
  let g : ℕ → ℝ := fun N =>
    if 2 ≤ N then C * ((Real.log (N : ℝ)) ^ 2 / Real.sqrt (N : ℝ))
    else chebyshevError N / (N : ℝ)
  have hg_tendsto : Filter.Tendsto g Filter.atTop (nhds 0) := by
    apply hupper.congr'
    filter_upwards [Filter.eventually_ge_atTop 2] with N hN
    simp [g, hN]
  refine squeeze_zero (fun N => ?_) (fun N => ?_) hg_tendsto
  · exact div_nonneg (chebyshevError_nonneg N) (by positivity)
  · by_cases hN : 2 ≤ N
    · simpa [g, hN] using hpoint N hN
    · simp [g, hN]

/-- Finite sample check: `chebyshevError 6 < 10`, with no global hypothesis. -/
theorem vonKoch_finite_sample_check : chebyshevError 6 < 10 := by
  unfold chebyshevError psi L
  have hL : Finset.lcm (Finset.Icc 1 6) id = 60 := by decide
  rw [hL]
  change |Real.log (60 : ℝ) - 6| < 10
  rw [abs_lt]
  constructor
  · have hlog_nonneg : 0 ≤ Real.log (60 : ℝ) := Real.log_nonneg (by norm_num)
    linarith
  · have hlog6 : Real.log (6 : ℝ) < 5 := by
      have h := Real.log_lt_sub_one_of_pos
        (by norm_num : (0 : ℝ) < 6) (by norm_num : (6 : ℝ) ≠ 1)
      norm_num at h ⊢
      exact h
    have hlog10 : Real.log (10 : ℝ) < 9 := by
      have h := Real.log_lt_sub_one_of_pos
        (by norm_num : (0 : ℝ) < 10) (by norm_num : (10 : ℝ) ≠ 1)
      norm_num at h ⊢
      exact h
    have hmul : Real.log (60 : ℝ) = Real.log (6 : ℝ) + Real.log (10 : ℝ) := by
      rw [show (60 : ℝ) = 6 * 10 by norm_num,
        Real.log_mul (by norm_num) (by norm_num)]
    rw [hmul]
    linarith

#print axioms L
#print axioms psi
#print axioms chebyshevError
#print axioms VonKochBoundHolds
#print axioms chebyshevError_nonneg
#print axioms log_sq_div_sqrt_tendsto_zero
#print axioms vonKoch_implies_sublinear_growth
#print axioms vonKoch_finite_sample_check

end
end VonKoch
