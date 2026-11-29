import Mathlib

/-!
# Chebyshev_Psi_Core.lean -- finite core of the second Chebyshev function

This module formalises the **finite, kernel-checked** part of the second
Chebyshev function.  Everything below is derived from Mathlib definitions;
no external formula is copied and no trust token is used.

## Definitions (first principles)

* `L N` is the least common multiple of the integers `1, ..., N`,
  `L N = Finset.lcm (Finset.Icc 1 N) id`.  For `N = 0` the interval is empty
  and the lcm of an empty finset is `1`.
* `psi N = Real.log (L N : ℝ)`.

## Proved here (FORMAL_FINITE_THEOREM)

* `chebyshev_lcm_pos`, `chebyshev_lcm_ge_one`
* `chebyshev_psi_nonneg`
* `chebyshev_psi_mono`
* `chebyshev_lcm_step`, `chebyshev_psi_step_eq`
* `chebyshev_psi_step_six`, `chebyshev_psi_step_ten` (composite instances)
* `chebyshev_lcm_six`, `chebyshev_lcm_ten`, `chebyshev_psi_exact_small`

## Explicit epistemic boundary -- NOT proved here

* `OPEN`: Prime Number Theorem, `psi N ~ N` as `N -> ∞`.  Requires an
  analytical limit bridge (asymptotic density / zero-free region) that is not
  formalised in this finite core.
* `OPEN`: Von Koch's Riemann-Hypothesis equivalence,
  `|psi N - N| = O(sqrt(N) * log(N)^2)`.  Requires the analytic estimate and
  the RH-to-error-term implication; neither is asserted here.
* `INTERPRETIVE`: the choice of `Real.log` normalisation and of the discrete
  core domain `Finset.Icc 1 N` are modelling conventions, not theorems.

Only the standard axioms `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace ChebyshevPsi

noncomputable section

/-- `L N` : least common multiple of all integers in `1 .. N`. -/
def L (N : ℕ) : ℕ := Finset.lcm (Finset.Icc 1 N) id

/-- Second Chebyshev function, normalised as the real log of `L N`. -/
def psi (N : ℕ) : ℝ := Real.log (L N : ℝ)

/-- The lcm of `1 .. N` is never zero. -/
theorem chebyshev_lcm_pos (N : ℕ) : 0 < L N := by
  unfold L
  apply Nat.pos_of_ne_zero
  intro hzero
  rw [Finset.lcm_eq_zero_iff] at hzero
  obtain ⟨x, hx, hx0⟩ := hzero
  simp at hx hx0
  omega

/-- The lcm of `1 .. N` is at least one. -/
theorem chebyshev_lcm_ge_one (N : ℕ) : 1 ≤ L N := by
  exact Nat.succ_le_of_lt (chebyshev_lcm_pos N)

/-- `psi N` is nonnegative for every `N`. -/
theorem chebyshev_psi_nonneg (N : ℕ) : 0 ≤ psi N := by
  unfold psi
  apply Real.log_nonneg
  have h : (1 : ℝ) ≤ (L N : ℝ) := by exact_mod_cast chebyshev_lcm_ge_one N
  exact h

/-- The interval `1 .. M` is contained in `1 .. N` when `M ≤ N`. -/
theorem Icc_subset_of_le {M N : ℕ} (h : M ≤ N) : Finset.Icc 1 M ⊆ Finset.Icc 1 N := by
  intro x hx
  simp only [Finset.mem_Icc] at hx ⊢
  exact ⟨hx.1, le_trans hx.2 h⟩

/-- The lcm over `1 .. M` divides the lcm over `1 .. N` when `M ≤ N`. -/
theorem lcm_dvd_of_le {M N : ℕ} (h : M ≤ N) : L M ∣ L N := by
  unfold L
  apply Finset.lcm_dvd
  intro b hb
  apply Finset.dvd_lcm
  have hb' : b ∈ Finset.Icc 1 N := Icc_subset_of_le h hb
  exact hb'

/-- `psi` is monotone in `N`. -/
theorem chebyshev_psi_mono {M N : ℕ} (h : M ≤ N) : psi M ≤ psi N := by
  unfold psi
  apply Real.log_le_log
  · have hM : (0 : ℝ) < (L M : ℝ) := by exact_mod_cast chebyshev_lcm_pos M
    exact hM
  · have hdvd : L M ∣ L N := lcm_dvd_of_le h
    have hleNat : L M ≤ L N := Nat.le_of_dvd (chebyshev_lcm_pos N) hdvd
    have hleReal : (L M : ℝ) ≤ (L N : ℝ) := by exact_mod_cast hleNat
    exact hleReal

/-- Discrete step: `Icc 1 (N+1) = insert (N+1) (Icc 1 N)`. -/
theorem Icc_succ_eq_insert (N : ℕ) :
    Finset.Icc 1 (N + 1) = insert (N + 1) (Finset.Icc 1 N) := by
  ext x
  simp
  omega

/-- Discrete step for the lcm: `L (N + 1) = Nat.lcm (L N) (N + 1)`. -/
theorem chebyshev_lcm_step (N : ℕ) : L (N + 1) = Nat.lcm (L N) (N + 1) := by
  unfold L
  rw [Icc_succ_eq_insert, Finset.lcm_insert]
  exact Nat.lcm_comm (N + 1) (Finset.lcm (Finset.Icc 1 N) id)

/-- If `N + 1` already divides `L N`, the step adds nothing to `psi`. -/
theorem chebyshev_psi_step_eq (N : ℕ) (hdvd : N + 1 ∣ L N) : psi (N + 1) = psi N := by
  unfold psi
  have hstep : L (N + 1) = L N := by
    rw [chebyshev_lcm_step]
    exact Nat.lcm_eq_left hdvd
  rw [hstep]

/-- Composite step instance: `6 ∣ L 5`, so `psi 6 = psi 5`. -/
theorem chebyshev_psi_step_six : psi 6 = psi 5 := by
  simpa using (chebyshev_psi_step_eq 5 (by unfold L; decide))

/-- Composite step instance: `10 ∣ L 9`, so `psi 10 = psi 9`. -/
theorem chebyshev_psi_step_ten : psi 10 = psi 9 := by
  simpa using (chebyshev_psi_step_eq 9 (by unfold L; decide))

/-- Exact value `L 6 = 60`, by kernel reduction (no `native_decide`). -/
theorem chebyshev_lcm_six : L 6 = 60 := by
  unfold L
  decide

/-- Exact value `L 10 = 2520`, by kernel reduction (no `native_decide`). -/
theorem chebyshev_lcm_ten : L 10 = 2520 := by
  unfold L
  decide

/-- Exact finite values for small `N`: `psi 6 = log 60`, `psi 10 = log 2520`. -/
theorem chebyshev_psi_exact_small :
    psi 6 = Real.log 60 ∧ psi 10 = Real.log 2520 := by
  constructor
  · unfold psi
    rw [chebyshev_lcm_six]
    norm_num
  · unfold psi
    rw [chebyshev_lcm_ten]
    norm_num

#print axioms chebyshev_lcm_pos
#print axioms chebyshev_lcm_ge_one
#print axioms chebyshev_psi_nonneg
#print axioms Icc_subset_of_le
#print axioms lcm_dvd_of_le
#print axioms chebyshev_psi_mono
#print axioms Icc_succ_eq_insert
#print axioms chebyshev_lcm_step
#print axioms chebyshev_psi_step_eq
#print axioms chebyshev_psi_step_six
#print axioms chebyshev_psi_step_ten
#print axioms chebyshev_lcm_six
#print axioms chebyshev_lcm_ten
#print axioms chebyshev_psi_exact_small

end
end ChebyshevPsi
