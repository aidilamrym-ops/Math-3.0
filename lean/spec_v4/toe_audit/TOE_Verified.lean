import Mathlib

/-!
# TOE derivations: the machine-checked core

This file isolates the part of `Theory_of_Everything_Derivations` that can be
proved, and it makes the logical gap in the claimed Riemann Hypothesis argument
explicit.

## What is proved here

* `harmonicEnergy` is nonnegative and vanishes exactly on the critical line
  `sigma = 1/2`.
* For every `E > 0`, `log (1 + E) < E`.
* The corpus "barrier" `E <= log (1 + E) /\ log (1 + E) < E` is contradictory.
* For every off-line point `sigma != 1/2`, the barrier's first inequality is
  **false**.  So the barrier is not a constraint that off-line zeros violate; it
  is an empty condition.  A proof that assumes it proves nothing about zeros.
* The Z3 observation "the barrier is UNSAT" does not, by itself, entail an
  arbitrary proposition such as RH.
* A finite toy Dirac quadratic form has a strictly positive gap whenever its
  parameters are not both zero.  This replaces the corpus theorem that assumed
  its own conclusion.
* The Collatz drift arithmetic in the corpus is corrected: the stated expression
  equals `(1/2) log 3 - (3/2) log 2`, not `(1/2) log 3 - log 2`.
* The Landauer floor `k_B T log 2` is nonnegative for `k_B, T >= 0`.

## What is not proved here

RH, Navier--Stokes regularity, P vs NP, the Yang--Mills mass gap, BSD, the twin
prime conjecture, Andrica's inequality, and the Collatz conjecture are **OPEN**.
No theorem below asserts any of them.
-/

namespace TOE

noncomputable section

open Real

/-- Harmonic energy of a point `sigma`: `(sigma - 1/2)^2`. -/
def harmonicEnergy (sigma : ℝ) : ℝ := (sigma - 1/2) ^ 2

theorem harmonicEnergy_nonneg (sigma : ℝ) : 0 ≤ harmonicEnergy sigma := by
  unfold harmonicEnergy
  positivity

/-- The harmonic energy vanishes exactly on the critical line. -/
theorem harmonicEnergy_eq_zero_iff (sigma : ℝ) :
    harmonicEnergy sigma = 0 ↔ sigma = 1/2 := by
  unfold harmonicEnergy
  constructor
  · intro h
    have h' : sigma - 1/2 = 0 := sq_eq_zero_iff.mp h
    linarith
  · intro h
    subst h
    norm_num

/-- Positive harmonic energy is exactly the off-line condition. -/
theorem harmonicEnergy_pos_iff (sigma : ℝ) :
    0 < harmonicEnergy sigma ↔ sigma ≠ 1/2 := by
  constructor
  · intro h hσ
    have h0 : harmonicEnergy sigma = 0 := (harmonicEnergy_eq_zero_iff sigma).mpr hσ
    linarith
  · intro hσ
    have hnonneg : 0 ≤ harmonicEnergy sigma := harmonicEnergy_nonneg sigma
    have hne : harmonicEnergy sigma ≠ 0 := by
      intro h0
      exact hσ ((harmonicEnergy_eq_zero_iff sigma).mp h0)
    exact lt_of_le_of_ne hnonneg (Ne.symm hne)

/-- The analytic inequality that replaces the corpus axiom `E <= log (1 + E)`. -/
theorem log_one_add_lt_self {E : ℝ} (hE : 0 < E) :
    Real.log (1 + E) < E := by
  have hx : 0 < 1 + E := by linarith
  have hxne : 1 + E ≠ 1 := by linarith
  have h := Real.log_lt_sub_one_of_pos hx hxne
  linarith

/-- The corpus barrier is contradictory for every real `E`. -/
theorem barrier_false (E : ℝ) :
    ¬ (E ≤ Real.log (1 + E) ∧ Real.log (1 + E) < E) := by
  rintro ⟨hle, hlt⟩
  exact (lt_irrefl E) (lt_of_le_of_lt hle hlt)

/-- **The key gap.**  For every off-line point the first barrier inequality is
false.  The corpus needs that inequality to hold off the line; it cannot. -/
theorem barrier_fails_off_line {sigma : ℝ} (hσ : sigma ≠ 1/2) :
    ¬ (harmonicEnergy sigma ≤ Real.log (1 + harmonicEnergy sigma)) := by
  intro hle
  have hpos : 0 < harmonicEnergy sigma := (harmonicEnergy_pos_iff sigma).mpr hσ
  have hlt : Real.log (1 + harmonicEnergy sigma) < harmonicEnergy sigma :=
    log_one_add_lt_self hpos
  exact (not_lt_of_ge hle) hlt

/-- The valid argument schema: a bridge plus an impossible barrier excludes the
off-line set.  The bridge is exactly the premise the corpus never proves. -/
theorem barrier_schema {α : Type*} (OffLine : α → Prop) (energy : α → ℝ)
    (hbridge : ∀ a, OffLine a → energy a ≤ Real.log (1 + energy a))
    (hno : ∀ a, ¬ (energy a ≤ Real.log (1 + energy a))) :
    ∀ a, ¬ OffLine a := by
  intro a h
  exact hno a (hbridge a h)

/-- `UNSAT` of the barrier does not entail an arbitrary target proposition.  The
schema `forall RH B, not B -> RH` is not valid; instantiate `RH = False`. -/
theorem unsat_boundary_not_sufficient :
    ¬ (∀ (RH B : Prop), ¬ B → RH) := by
  intro h
  exact (h False False) (fun hf => hf)

/-- Finite toy Dirac model: the quadratic form `a^2 + b^2` is strictly positive
whenever the pair is nonzero.  This is a real finite spectral-gap statement, not
the tautology `h_gap -> h_gap` in the corpus. -/
theorem dirac_toy_gap_pos {a b : ℝ} (h : a ≠ 0 ∨ b ≠ 0) :
    0 < a ^ 2 + b ^ 2 := by
  rcases h with ha | hb
  · have ha2 : 0 < a ^ 2 := sq_pos_of_ne_zero ha
    nlinarith [sq_nonneg b]
  · have hb2 : 0 < b ^ 2 := sq_pos_of_ne_zero hb
    nlinarith [sq_nonneg a]

/-- Correct value of the Collatz drift expression used in the corpus. -/
theorem collatz_drift_value :
    (1 / 2 : ℝ) * Real.log 3 + (1 / 2) * Real.log (1 / 2) - Real.log 2
      = (1 / 2) * Real.log 3 - (3 / 2) * Real.log 2 := by
  have h : Real.log (1 / 2 : ℝ) = -Real.log 2 := by
    rw [show (1 / 2 : ℝ) = 2⁻¹ by norm_num, Real.log_inv]
  rw [h]
  ring

/-- The corpus prints `log (sqrt 3 / 2)` for the drift.  That value is not the
value of the expression it writes. -/
theorem collatz_drift_not_corpus_value :
    (1 / 2 : ℝ) * Real.log 3 + (1 / 2) * Real.log (1 / 2) - Real.log 2
      ≠ (1 / 2) * Real.log 3 - Real.log 2 := by
  rw [collatz_drift_value]
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  intro h
  nlinarith

/-- Landauer entropy bookkeeping for one erased bit: `S(1) - S(2) = -k_B log 2`. -/
theorem landauer_entropy_change (kB : ℝ) :
    kB * Real.log 1 - kB * Real.log 2 = -kB * Real.log 2 := by
  simp

/-- The Landauer floor is nonnegative. -/
theorem landauer_floor (kB T : ℝ) (hk : 0 ≤ kB) (hT : 0 ≤ T) :
    0 ≤ kB * T * Real.log 2 := by
  have hlog : 0 ≤ Real.log 2 := le_of_lt (Real.log_pos (by norm_num))
  exact mul_nonneg (mul_nonneg hk hT) hlog

end

end TOE

#print axioms TOE.harmonicEnergy_nonneg
#print axioms TOE.harmonicEnergy_eq_zero_iff
#print axioms TOE.harmonicEnergy_pos_iff
#print axioms TOE.log_one_add_lt_self
#print axioms TOE.barrier_false
#print axioms TOE.barrier_fails_off_line
#print axioms TOE.barrier_schema
#print axioms TOE.unsat_boundary_not_sufficient
#print axioms TOE.dirac_toy_gap_pos
#print axioms TOE.collatz_drift_value
#print axioms TOE.collatz_drift_not_corpus_value
#print axioms TOE.landauer_entropy_change
#print axioms TOE.landauer_floor
