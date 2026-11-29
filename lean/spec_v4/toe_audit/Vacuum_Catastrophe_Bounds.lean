import Mathlib
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Vacuum_Catastrophe_Bounds.lean -- formal bounds for the vacuum catastrophe

This module formalises the algebraic identities underlying the Planck-cutoff
vacuum energy density and the universe pixel ratio, from first principles.

## Definitions (first principles)

* `planckLength ℏ G c = Real.sqrt (ℏ * G / c ^ 3)`
* `planckFreq ℏ G c = c / planckLength ℏ G c`
* `planckVacuumDensity ℏ G c = ℏ * c / (8 * π ^ 2 * (planckLength ℏ G c) ^ 4)`
* `universePixelRatio ℓP D_obs = D_obs / ℓP`

## Proved here (FORMAL_FINITE_THEOREM)

* `planck_length_pos`
* `planck_freq_eq_sqrt`
* `planck_vacuum_density_dimensions`: $\rho_P = c^7 / (8\pi^2 \hbar G^2)$
* `planck_vacuum_density_pos`
* `universe_pixel_scale_positive`

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace VacuumCatastrophe

noncomputable section

/-- Planck length from $\hbar$, $G$, $c$. -/
def planckLength (ℏ G c : ℝ) : ℝ := Real.sqrt (ℏ * G / c ^ 3)

/-- Planck angular frequency. -/
def planckFreq (ℏ G c : ℝ) : ℝ := c / planckLength ℏ G c

/-- Planck-cutoff zero-point vacuum energy density. -/
def planckVacuumDensity (ℏ G c : ℝ) : ℝ := ℏ * c / (8 * Real.pi ^ 2 * (planckLength ℏ G c) ^ 4)

/-- Universe pixel ratio $D_{\text{obs}} / \ell_P$. -/
def universePixelRatio (ℓP D_obs : ℝ) : ℝ := D_obs / ℓP

/-- Planck length is positive for positive physical constants. -/
theorem planck_length_pos (ℏ G c : ℝ) (hℏ : 0 < ℏ) (hG : 0 < G) (hc : 0 < c) :
    0 < planckLength ℏ G c := by
  have hnum : 0 < ℏ * G := mul_pos hℏ hG
  have hden : 0 < c ^ 3 := pow_pos hc 3
  unfold planckLength
  exact Real.sqrt_pos_of_pos (div_pos hnum hden)

/-- Planck frequency equals $\sqrt{c^5 / (\hbar G)}$. -/
theorem planck_freq_eq_sqrt (ℏ G c : ℝ) (hℏ : 0 < ℏ) (hG : 0 < G) (hc : 0 < c) :
    planckFreq ℏ G c = Real.sqrt (c ^ 5 / (ℏ * G)) := by
  have hℏG : 0 < ℏ * G := mul_pos hℏ hG
  have hc3 : 0 < c ^ 3 := pow_pos hc 3
  have hx : 0 < ℏ * G / c ^ 3 := div_pos hℏG hc3
  have hy : 0 < c ^ 5 / (ℏ * G) := div_pos (pow_pos hc 5) hℏG
  unfold planckFreq planckLength
  have hsq : (c / Real.sqrt (ℏ * G / c ^ 3)) ^ 2 =
      (Real.sqrt (c ^ 5 / (ℏ * G))) ^ 2 := by
    rw [Real.sq_sqrt (le_of_lt hy)]
    rw [div_pow, Real.sq_sqrt (le_of_lt hx)]
    field_simp [hℏ.ne', hG.ne', hc.ne']
  have hL : 0 ≤ c / Real.sqrt (ℏ * G / c ^ 3) := by positivity
  have hR : 0 ≤ Real.sqrt (c ^ 5 / (ℏ * G)) := Real.sqrt_nonneg _
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h | h
  · exact h
  · nlinarith

/-- Planck vacuum density equals $c^7 / (8\pi^2 \hbar G^2)$. -/
theorem planck_vacuum_density_dimensions (ℏ G c : ℝ) (hℏ : 0 < ℏ) (hG : 0 < G) (hc : 0 < c) :
    planckVacuumDensity ℏ G c = c ^ 7 / (8 * Real.pi ^ 2 * ℏ * G ^ 2) := by
  have hℏG : 0 < ℏ * G := mul_pos hℏ hG
  have hc3 : 0 < c ^ 3 := pow_pos hc 3
  have hx : 0 ≤ ℏ * G / c ^ 3 := by positivity
  unfold planckVacuumDensity planckLength
  rw [show (Real.sqrt (ℏ * G / c ^ 3)) ^ 4 = (ℏ * G / c ^ 3) ^ 2 by
    calc
      (Real.sqrt (ℏ * G / c ^ 3)) ^ 4 = ((Real.sqrt (ℏ * G / c ^ 3)) ^ 2) ^ 2 := by ring
      _ = (ℏ * G / c ^ 3) ^ 2 := by rw [Real.sq_sqrt hx]]
  field_simp [hℏ.ne', hG.ne', hc.ne', Real.pi_ne_zero]

/-- Planck vacuum density is positive for positive physical constants. -/
theorem planck_vacuum_density_pos (ℏ G c : ℝ) (hℏ : 0 < ℏ) (hG : 0 < G) (hc : 0 < c) :
    0 < planckVacuumDensity ℏ G c := by
  rw [planck_vacuum_density_dimensions ℏ G c hℏ hG hc]
  positivity

/-- Universe pixel ratio is positive for positive length scales. -/
theorem universe_pixel_scale_positive (ℓP D_obs : ℝ) (hℓP : 0 < ℓP) (hD_obs : 0 < D_obs) :
    0 < universePixelRatio ℓP D_obs := by
  unfold universePixelRatio
  exact div_pos hD_obs hℓP

#print axioms planckLength
#print axioms planckFreq
#print axioms planckVacuumDensity
#print axioms universePixelRatio
#print axioms planck_length_pos
#print axioms planck_freq_eq_sqrt
#print axioms planck_vacuum_density_dimensions
#print axioms planck_vacuum_density_pos
#print axioms universe_pixel_scale_positive

end
end VacuumCatastrophe
