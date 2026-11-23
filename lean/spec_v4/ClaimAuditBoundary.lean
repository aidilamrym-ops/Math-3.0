import Mathlib

-- [MATH3-SCOPE: FORMAL_FINITE_THEOREM]
/-!
# Claim-audit boundary certificate (RH / GRH claim, 2026-11-23)

This file records the finite boundary of what a claim audit can certify for the
Riemann Hypothesis (RH) and Grand Riemann Hypothesis (GRH) claim circulated in
`remark.pdf` and the Masullo manuscript `the-music-of-the-primes.pdf`.

It does **not** prove RH or GRH. Both remain OPEN. Every declaration below is a
finite/rational statement about intervals or finite sets.

The lemmas formalize two mechanisms used by
`reports/claim_audit_masullo_2026-11-23/`:

1. Exact rational zero-straddle tests: `zero_mem_Icc_iff`,
   `strict_pos_lower_excludes_zero`, `strict_neg_upper_excludes_zero`.
   A window strictly away from zero cannot contain zero.
2. The finite/global gap: `finite_audit_not_global`. A finite critical-line
   audit does not extend to a set containing one off-line point. This is the
   formal reason a finite window certificate is not a global RH proof.
-/

namespace Math3.ClaimAudit

/-- Exact rational membership in a closed interval. -/
theorem zero_mem_Icc_iff (lo hi : ℚ) :
    (0 : ℚ) ∈ Set.Icc lo hi ↔ lo ≤ 0 ∧ 0 ≤ hi := by
  simp [Set.mem_Icc]

/-- A strictly positive lower endpoint excludes zero. -/
theorem strict_pos_lower_excludes_zero {lo hi : ℚ} (h : 0 < lo) :
    (0 : ℚ) ∉ Set.Icc lo hi := by
  intro hmem
  have hle : lo ≤ 0 := ((zero_mem_Icc_iff lo hi).mp hmem).1
  linarith

/-- A strictly negative upper endpoint excludes zero. -/
theorem strict_neg_upper_excludes_zero {lo hi : ℚ} (h : hi < 0) :
    (0 : ℚ) ∉ Set.Icc lo hi := by
  intro hmem
  have hge : 0 ≤ hi := ((zero_mem_Icc_iff lo hi).mp hmem).2
  linarith

/-- A finite critical-line audit is not a global critical-line theorem.

`insert z s` is the audited set enlarged by one unaudited point `z` with
`re z ≠ 1/2`. Its cardinality grows by one, and it is not contained in the
critical line. This is the exact logical gap between a finite window check and
the global statement of RH. -/
theorem finite_audit_not_global {α : Type*} [DecidableEq α]
    (s : Finset α) (re : α → ℚ) (z : α)
    (hz : z ∉ s) (hoff : re z ≠ 1 / 2) :
    (insert z s).card = s.card + 1 ∧
      ¬ (∀ w ∈ (↑(insert z s) : Set α), re w = 1 / 2) := by
  constructor
  · exact Finset.card_insert_of_notMem hz
  · intro h
    exact hoff (h z (by simp))

end Math3.ClaimAudit

#print axioms Math3.ClaimAudit.zero_mem_Icc_iff
#print axioms Math3.ClaimAudit.strict_pos_lower_excludes_zero
#print axioms Math3.ClaimAudit.strict_neg_upper_excludes_zero
#print axioms Math3.ClaimAudit.finite_audit_not_global
