import Mathlib.Computability.Halting

/-!
# Permanent_Barrier.lean -- machine-checked permanent impossibility certificates

Most open problems can, in principle, be settled by a sufficiently clever future
argument. This module certifies a different kind of statement: barriers that are
already **proved** and therefore cannot be removed by future mathematics. They are
theorems about *all* algorithms, not conjectures awaiting a proof.

The central objects are the standard partial recursive codes of Mathlib:

* `HaltsAt c n` -- program `c` halts on input `n`.
* `TotalCode c` -- program `c` halts on every input.

## Proved here

* `halting_enumeraable`: the halting set is recursively enumerable -- a halting
  computation is witnessed by a finite run.
* `halting_not_computable`: no algorithm decides halting at a fixed input.
* `nonhalting_not_enumeraable`: the complement of the halting set is not even
  recursively enumerable. Even an algorithm allowed to run forever cannot list
  all non-terminating programs.
* `totality_not_computable`: totality is undecidable (Rice's theorem).
* `rice_barrier`: every nontrivial semantic property of programs is undecidable.
* `constant_zero_undecidable`: the concrete property "this program computes the
  constant-zero function" is undecidable.
* `no_complete_halting_certifier`, `no_universal_halting_certifier`: no
  computable predicate agrees with halting everywhere.
* `exists_misclassified_instance`: every computable halting certifier has an
  explicit counterexample program on which it is wrong.
* `no_computable_halting_oracle`: no Boolean-valued algorithm decides halting.
* `no_uniform_halting_decider`: no Boolean-valued algorithm decides whether an
  arbitrary program halts on every input.

## Epistemic boundary

These are `FORMAL_GENERAL_THEOREM`s about partial recursive functions. They do
**not** assert that the Riemann Hypothesis, or any other open conjecture, is
independent or undecidable. In particular, nothing here says that a specific
finite-height zero-completeness certificate is unreachable; it says that no
uniform computable gate can decide the halting/totality question for all
programs. The barrier is absolute only relative to the standard computability
model: a hypothetical hypercomputational device lies outside the theorem.

Only `[propext, Classical.choice, Quot.sound]` occur.
-/

namespace PermanentBarrier

open Nat.Partrec (Code)
open Nat.Partrec.Code

/-- `HaltsAt c n` says that the partial recursive program `c` halts on input `n`. -/
def HaltsAt (c : Code) (n : ℕ) : Prop := (eval c n).Dom

/-- `TotalCode c` says that the program `c` halts on every input. -/
def TotalCode (c : Code) : Prop := ∀ n, HaltsAt c n

/-- The halting set is recursively enumerable: halting is witnessed by a finite run. -/
theorem halting_enumeraable (n : ℕ) : REPred (fun c : Code => HaltsAt c n) := by
  simpa [HaltsAt] using ComputablePred.halting_problem_re n

/-- The halting set is not computable: no algorithm decides, for every program,
whether it halts on input `n`. -/
theorem halting_not_computable (n : ℕ) :
    ¬ ComputablePred (fun c : Code => HaltsAt c n) := by
  simpa [HaltsAt] using ComputablePred.halting_problem n

/-- The complement of the halting set is not even recursively enumerable: no
algorithm can enumerate all non-terminating programs, even with unbounded time. -/
theorem nonhalting_not_enumeraable (n : ℕ) :
    ¬ REPred (fun c : Code => ¬ HaltsAt c n) := by
  simpa [HaltsAt] using ComputablePred.halting_problem_not_re n

/-- Totality is not computable (Rice's theorem): no algorithm decides whether a
program halts on every input. -/
theorem totality_not_computable : ¬ ComputablePred TotalCode := by
  intro h
  have hC : (fun _ : ℕ => Part.some 0) ∈ {f : ℕ →. ℕ | ∀ n, (f n).Dom} := by
    intro n
    trivial
  have hnone : (fun _ : ℕ => Part.none) ∈ {f : ℕ →. ℕ | ∀ n, (f n).Dom} :=
    ComputablePred.rice {f : ℕ →. ℕ | ∀ n, (f n).Dom} h
      Nat.Partrec.zero Nat.Partrec.none hC
  exact hnone 0

/-- Rice's theorem, barrier form: every nontrivial semantic property of programs
is undecidable. -/
theorem rice_barrier (C : Set Code)
    (H : ∀ cf cg, eval cf = eval cg → (cf ∈ C ↔ cg ∈ C))
    (hne : C ≠ ∅) (hproper : C ≠ Set.univ) :
    ¬ ComputablePred (fun c : Code => c ∈ C) := by
  intro h
  rcases (ComputablePred.rice₂ C H).mp h with hC | hC
  · exact hne hC
  · exact hproper hC

/-- The set of codes computing the constant-zero function. -/
def ConstantZeroCodes : Set Code := {c | ∀ n, eval c n = Part.some 0}

/-- "This program computes the constant-zero function" is a nontrivial semantic
property, hence undecidable. -/
theorem constant_zero_undecidable :
    ¬ ComputablePred (fun c : Code => c ∈ ConstantZeroCodes) := by
  have hclosed : ∀ cf cg, eval cf = eval cg →
      (cf ∈ ConstantZeroCodes ↔ cg ∈ ConstantZeroCodes) := by
    intro cf cg h
    constructor <;> intro hc n
    · rw [← h]
      exact hc n
    · rw [h]
      exact hc n
  have hnonempty : ConstantZeroCodes ≠ ∅ := by
    intro h
    have hmem : (Nat.Partrec.Code.const 0 : Code) ∈ ConstantZeroCodes := by
      intro n
      simp
    simp [h] at hmem
  have hproper : ConstantZeroCodes ≠ Set.univ := by
    intro h
    have hnot : (Nat.Partrec.Code.const 1 : Code) ∉ ConstantZeroCodes := by
      intro hc
      have h1 : (1 : ℕ) = 0 := by
        simpa using hc 0
      exact Nat.one_ne_zero h1
    have hmem : (Nat.Partrec.Code.const 1 : Code) ∈ ConstantZeroCodes := by
      rw [h]
      exact Set.mem_univ _
    exact hnot hmem
  exact rice_barrier ConstantZeroCodes hclosed hnonempty hproper

/-- No computable predicate can agree with the halting predicate everywhere. -/
theorem no_complete_halting_certifier (n : ℕ) (cert : Code → Prop)
    (hcert : ComputablePred cert) (hspec : ∀ c, cert c ↔ HaltsAt c n) : False :=
  halting_not_computable n (hcert.of_eq hspec)

/-- Every computable certifier of halting has a concrete counterexample: a
program on which its verdict disagrees with the truth. -/
theorem exists_misclassified_instance (n : ℕ) (cert : Code → Prop)
    (hcert : ComputablePred cert) :
    ∃ c : Code, ¬ (cert c ↔ HaltsAt c n) := by
  by_contra h
  simp only [not_exists, not_not] at h
  exact no_complete_halting_certifier n cert hcert h

/-- There is no universal computable certifier for halting at input `n`. -/
theorem no_universal_halting_certifier (n : ℕ) :
    ¬ ∃ cert : Code → Prop,
      ComputablePred cert ∧ ∀ c, cert c ↔ HaltsAt c n := by
  rintro ⟨cert, hcert, hspec⟩
  exact no_complete_halting_certifier n cert hcert hspec

/-- No computable Boolean oracle decides halting at a fixed input. -/
theorem no_computable_halting_oracle (n : ℕ) :
    ¬ ∃ oracle : Code → Bool,
      Computable oracle ∧ ∀ c, oracle c = true ↔ HaltsAt c n := by
  rintro ⟨oracle, horacle, hspec⟩
  apply halting_not_computable n
  rw [ComputablePred.computable_iff]
  refine ⟨oracle, horacle, ?_⟩
  funext c
  exact propext (hspec c).symm

/-- No computable Boolean decider settles whether a program halts on every input:
the uniform verification problem is permanently out of reach. -/
theorem no_uniform_halting_decider :
    ¬ ∃ decide : Code → Bool,
      Computable decide ∧ ∀ c, decide c = true ↔ TotalCode c := by
  rintro ⟨decide, hdecide, hspec⟩
  apply totality_not_computable
  rw [ComputablePred.computable_iff]
  refine ⟨decide, hdecide, ?_⟩
  funext c
  exact propext (hspec c).symm

#print axioms halting_enumeraable
#print axioms halting_not_computable
#print axioms nonhalting_not_enumeraable
#print axioms totality_not_computable
#print axioms rice_barrier
#print axioms constant_zero_undecidable
#print axioms no_complete_halting_certifier
#print axioms exists_misclassified_instance
#print axioms no_universal_halting_certifier
#print axioms no_computable_halting_oracle
#print axioms no_uniform_halting_decider

end PermanentBarrier
