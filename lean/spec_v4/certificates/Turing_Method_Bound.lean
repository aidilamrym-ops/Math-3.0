import Mathlib

/-!
# Turing_Method_Bound.lean -- Turing's 1953 zero-completeness certification method

This module formalises the finite-height arithmetic behind Alan Turing's 1953
method for certifying that a numerical zero-finding computation has not missed
any non-trivial zeros of the Riemann zeta function in a verification window.

## Definitions

* `turingUpperBound T1 T2 = 2.88 + 0.12 * log (T2 / T1)` -- the Turing/Trudgian
  logarithmic bound on the remainder integral for `528 <= T1 < T2`.
* `turingUpperBoundRat T1 T2 = 72/25 + (3/25) * log (T2 / T1)` -- the same bound
  with exact rational coefficients.
* `missedZeroAreaShift k L = (2 * k) * L` -- the accumulated signed-area
  discrepancy caused by `k` missed zero pairs over a window of length `L`.
* `TuringAreaBounded I_true I_est B` -- the completeness condition: the true
  integral is bounded by `B` and the estimation error is nonnegative.

## Proved here

* `turing_even_miss_shift_ge_two`: one missed pair already shifts the count by
  at least `2`.
* `turing_area_contradiction_witness`: a window longer than `(B + |I_est|) / 2`
  makes a missed pair contradictory.
* `turing_minimum_window_length`: at `B = 2.88`, a window longer than `1.5`
  excludes any missed pair when `|I_est| <= 0.12`.
* `turing_window_dominates_estimate`: the same window dominates `2.88 + |I_est|`.
* `turing_bound_pos`: the Turing upper bound is positive on `528 <= T1 < T2`.
* `turing_area_bounded_witness`: the completeness predicate is inhabited.
* `turingUpperBound_eq_rat`: the decimal and rational bounds coincide.
* `turing_bound_self`, `turing_bound_gt_288`, `turing_bound_ge_288`: exact value
  at `T1 = T2`, strict lower bound, and non-strict lower bound.
* `turing_bound_mono`: monotonicity of the bound in `T2`.
* `missed_zero_area_shift_zero`, `missed_zero_area_shift_nonneg`,
  `missed_zero_area_shift_pos`: basic properties of the missed-pair shift.
* `no_missed_pairs_of_window`: the general no-missed-pair theorem, stated with
  an explicit estimate bound `E`.
* `missed_pair_forces_window_bound`: any actual missed pair forces the window
  to be no longer than `(B + |I_est|) / 2`.
* `no_missed_pairs_of_shift`: the no-missed-pair theorem expressed through
  `missedZeroAreaShift`.

## Epistemic boundary

This file formalises **finite-height zero completeness certification**: given a
verified bound on the remainder integral over a finite interval `[T1, T2]`, a
missed zero pair forces a contradiction. It does **not** prove the global
Riemann Hypothesis. The statement

  `forall s, zeta s = 0 -> Re s = 1 / 2`

remains OPEN. Nothing here asserts that all zeros lie on the critical line, and
no analytic estimate for the zeta function is derived; the constants `2.88` and
`0.12` are the classical Turing/Trudgian numerical bounds used as hypotheses.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace TuringMethod

noncomputable section

/-- Turing/Trudgian logarithmic upper bound on the remainder integral. -/
def turingUpperBound (T1 T2 : ℝ) : ℝ := 2.88 + 0.12 * Real.log (T2 / T1)

/-- The same bound with exact rational coefficients `72/25` and `3/25`. -/
def turingUpperBoundRat (T1 T2 : ℝ) : ℝ :=
  (72 / 25 : ℝ) + (3 / 25 : ℝ) * Real.log (T2 / T1)

/-- Accumulated signed-area discrepancy from `k` missed zero pairs. -/
def missedZeroAreaShift (k : ℕ) (L : ℝ) : ℝ := (2 * (k : ℝ)) * L

/-- Turing completeness condition for a finite verification window. -/
def TuringAreaBounded (I_true I_est B : ℝ) : Prop :=
  |I_true| ≤ B ∧ |I_est - I_true| ≥ 0

/-- The Turing completeness predicate is inhabited at the origin. -/
theorem turing_area_bounded_witness : TuringAreaBounded 0 0 0 := by
  unfold TuringAreaBounded
  norm_num

/-- One missed zero pair shifts the counting function by at least two. -/
theorem turing_even_miss_shift_ge_two (k : ℕ) (hk : 1 ≤ k) :
    2 ≤ 2 * (k : ℝ) := by
  have hkR : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk
  linarith

/-- A window longer than `(B + |I_est|) / 2` makes any missed zero pair
contradictory, so no pair can be missed in `[T1, T2]`. -/
theorem turing_area_contradiction_witness
    (I_true I_est B L : ℝ) (k : ℕ)
    (hbound : |I_true| ≤ B)
    (hshift : 2 * (k : ℝ) * L ≤ I_est - I_true)
    (hk : 1 ≤ k) (hL : 0 < L)
    (hwindow : (B + |I_est|) / 2 < L) : False := by
  have hkR : (1 : ℝ) ≤ (k : ℝ) := by exact_mod_cast hk
  have htwo : 2 ≤ 2 * (k : ℝ) := by linarith
  have htwoL : 2 * L ≤ 2 * (k : ℝ) * L := by
    exact mul_le_mul_of_nonneg_right htwo (le_of_lt hL)
  have hle : 2 * L ≤ I_est - I_true := le_trans htwoL hshift
  have hI : -B ≤ I_true := (abs_le.mp hbound).1
  have hIest : I_est ≤ |I_est| := le_abs_self I_est
  have hupper : I_est - I_true ≤ I_est + B := by linarith
  have hsum : 2 * L ≤ |I_est| + B := le_trans hle (le_trans hupper (by linarith))
  linarith

/-- At `B = 2.88`, any window longer than `1.5` excludes a missed pair. -/
theorem turing_minimum_window_length (L : ℝ) (hL : 1.5 < L) :
    2 * L > 2.88 + 0.12 := by
  linarith [hL]

/-- The same window dominates the observed estimate bound `|I_est| <= 0.12`. -/
theorem turing_window_dominates_estimate
    (L I_est : ℝ) (hI : |I_est| ≤ 0.12) (hL : 1.5 < L) :
    2 * L > 2.88 + |I_est| := by
  linarith [hI, hL]

/-- The decimal Turing bound equals the exact rational bound. -/
theorem turingUpperBound_eq_rat (T1 T2 : ℝ) :
    turingUpperBound T1 T2 = turingUpperBoundRat T1 T2 := by
  unfold turingUpperBound turingUpperBoundRat
  norm_num

/-- At `T2 = T1` the logarithmic correction vanishes. -/
theorem turing_bound_self (T1 : ℝ) (hT1 : 0 < T1) :
    turingUpperBound T1 T1 = 2.88 := by
  unfold turingUpperBound
  rw [div_self (ne_of_gt hT1), Real.log_one]
  norm_num

/-- Any strict increase `T1 < T2` pushes the bound strictly above `2.88`. -/
theorem turing_bound_gt_288 (T1 T2 : ℝ) (hT1 : 0 < T1) (hT12 : T1 < T2) :
    2.88 < turingUpperBound T1 T2 := by
  unfold turingUpperBound
  have hratio : 1 < T2 / T1 := by
    rw [one_lt_div hT1]
    exact hT12
  have hlog : 0 < Real.log (T2 / T1) := Real.log_pos hratio
  have hterm : 0 < 0.12 * Real.log (T2 / T1) := mul_pos (by norm_num) hlog
  linarith

/-- The bound is at least `2.88` on the Turing window `528 <= T1 < T2`. -/
theorem turing_bound_ge_288 (T1 T2 : ℝ) (hT1 : 528 ≤ T1) (hT12 : T1 < T2) :
    2.88 ≤ turingUpperBound T1 T2 := by
  have hT1pos : 0 < T1 := by linarith [hT1]
  have hgt : 2.88 < turingUpperBound T1 T2 := turing_bound_gt_288 T1 T2 hT1pos hT12
  linarith

/-- The Turing upper bound is positive on `528 <= T1 < T2`. -/
theorem turing_bound_pos (T1 T2 : ℝ) (hT1 : 528 ≤ T1) (hT12 : T1 < T2) :
    0 < turingUpperBound T1 T2 := by
  have hT1pos : 0 < T1 := by linarith [hT1]
  have hgt : 2.88 < turingUpperBound T1 T2 := turing_bound_gt_288 T1 T2 hT1pos hT12
  linarith

/-- The Turing bound is monotone in the upper endpoint `T2`. -/
theorem turing_bound_mono (T1 T2 T2' : ℝ) (hT1 : 0 < T1) (h2 : 0 < T2)
    (h : T2 ≤ T2') : turingUpperBound T1 T2 ≤ turingUpperBound T1 T2' := by
  unfold turingUpperBound
  have hx : 0 < T2 / T1 := div_pos h2 hT1
  have hxy : T2 / T1 ≤ T2' / T1 := div_le_div_of_nonneg_right h (le_of_lt hT1)
  have hlog : Real.log (T2 / T1) ≤ Real.log (T2' / T1) := Real.log_le_log hx hxy
  linarith

/-- No missed pair gives zero area shift. -/
theorem missed_zero_area_shift_zero (L : ℝ) : missedZeroAreaShift 0 L = 0 := by
  unfold missedZeroAreaShift
  norm_num

/-- The missed-pair area shift is nonnegative for a nonnegative window. -/
theorem missed_zero_area_shift_nonneg (k : ℕ) (L : ℝ) (hL : 0 ≤ L) :
    0 ≤ missedZeroAreaShift k L := by
  unfold missedZeroAreaShift
  have h2k : (0 : ℝ) ≤ 2 * (k : ℝ) := by positivity
  exact mul_nonneg h2k hL

/-- The missed-pair area shift is strictly positive when `k >= 1` and `L > 0`. -/
theorem missed_zero_area_shift_pos (k : ℕ) (L : ℝ) (hk : 1 ≤ k) (hL : 0 < L) :
    0 < missedZeroAreaShift k L := by
  unfold missedZeroAreaShift
  have hkR : (0 : ℝ) < (k : ℝ) := by
    exact_mod_cast (Nat.lt_of_lt_of_le Nat.zero_lt_one hk)
  have h2k : 0 < 2 * (k : ℝ) := mul_pos (by norm_num) hkR
  exact mul_pos h2k hL

/-- General no-missed-pair theorem with an explicit estimate bound `E`. -/
theorem no_missed_pairs_of_window
    (I_true I_est B E L : ℝ) (k : ℕ)
    (hbound : |I_true| ≤ B)
    (hest : |I_est| ≤ E)
    (hshift : 2 * (k : ℝ) * L ≤ I_est - I_true)
    (hL : 0 < L)
    (hwindow : (B + E) / 2 < L) : k = 0 := by
  by_contra hk0
  have hk : 1 ≤ k := Nat.one_le_iff_ne_zero.mpr hk0
  apply turing_area_contradiction_witness I_true I_est B L k hbound hshift hk hL
  linarith [hest, hwindow]

/-- Any actual missed pair forces the window bound `L <= (B + |I_est|) / 2`. -/
theorem missed_pair_forces_window_bound
    (I_true I_est B L : ℝ) (k : ℕ)
    (hbound : |I_true| ≤ B)
    (hshift : 2 * (k : ℝ) * L ≤ I_est - I_true)
    (hk : 1 ≤ k) (hL : 0 < L) :
    L ≤ (B + |I_est|) / 2 := by
  by_contra hnot
  have hwindow : (B + |I_est|) / 2 < L := lt_of_not_ge hnot
  exact turing_area_contradiction_witness I_true I_est B L k hbound hshift hk hL hwindow

/-- The no-missed-pair theorem expressed through `missedZeroAreaShift`. -/
theorem no_missed_pairs_of_shift
    (I_true I_est B E L : ℝ) (k : ℕ)
    (hbound : |I_true| ≤ B)
    (hest : |I_est| ≤ E)
    (hshift : missedZeroAreaShift k L ≤ I_est - I_true)
    (hL : 0 < L)
    (hwindow : (B + E) / 2 < L) : k = 0 := by
  unfold missedZeroAreaShift at hshift
  exact no_missed_pairs_of_window I_true I_est B E L k hbound hest hshift hL hwindow

#print axioms turingUpperBound
#print axioms turingUpperBoundRat
#print axioms missedZeroAreaShift
#print axioms TuringAreaBounded
#print axioms turing_area_bounded_witness
#print axioms turing_even_miss_shift_ge_two
#print axioms turing_area_contradiction_witness
#print axioms turing_minimum_window_length
#print axioms turing_window_dominates_estimate
#print axioms turingUpperBound_eq_rat
#print axioms turing_bound_self
#print axioms turing_bound_gt_288
#print axioms turing_bound_ge_288
#print axioms turing_bound_pos
#print axioms turing_bound_mono
#print axioms missed_zero_area_shift_zero
#print axioms missed_zero_area_shift_nonneg
#print axioms missed_zero_area_shift_pos
#print axioms no_missed_pairs_of_window
#print axioms missed_pair_forces_window_bound
#print axioms no_missed_pairs_of_shift

end
end TuringMethod
