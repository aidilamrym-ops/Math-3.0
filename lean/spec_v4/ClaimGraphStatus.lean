import Mathlib

-- [MATH3-SCOPE: FORMAL_FINITE_THEOREM]
/-!
# Claim-status lattice for dependency audits

This file formalizes the finite rule used by
`reports/claim_audit_masullo_2026-11-23/graph.json` and `tools/claim_graph.py`:
a claim is `formal` only when every dependency is `formal`.  One
`unresolved` dependency infects the whole join.

It does **not** prove the Riemann Hypothesis, the Grand Riemann Hypothesis, or
any analytic statement about L-functions.  It is a three-element lattice and a
fold over a finite list.

Scope: the finite status lattice and the list fold only; no claim about zeros,
L-functions, or any analytic object.

Main results:

1. `join_formal_iff` — the join of two statuses is `formal` iff both are.
2. `fold_formal_iff` — a dependency list folds to `formal` iff every element is.
3. `unresolved_dep_blocks_formal` — a single `unresolved` dependency blocks a
   `formal` verdict.
4. `conditional_dep_blocks_formal` — likewise for a `conditional` dependency.
-/

namespace Math3.ClaimGraph

/-- Verification status of a claim node. -/
inductive Status where
  | formal
  | conditional
  | unresolved
  deriving DecidableEq, Repr

/-- Weakest-link join.  `unresolved` dominates, then `conditional`. -/
def join : Status → Status → Status
  | .unresolved, _ => .unresolved
  | _, .unresolved => .unresolved
  | .conditional, _ => .conditional
  | _, .conditional => .conditional
  | .formal, .formal => .formal

@[simp] theorem join_unresolved_left (s : Status) :
    join .unresolved s = .unresolved := by
  cases s <;> rfl

@[simp] theorem join_unresolved_right (s : Status) :
    join s .unresolved = .unresolved := by
  cases s <;> rfl

theorem join_formal_iff (a b : Status) :
    join a b = .formal ↔ a = .formal ∧ b = .formal := by
  cases a <;> cases b <;> simp [join]

theorem join_comm (a b : Status) : join a b = join b a := by
  cases a <;> cases b <;> rfl

theorem join_assoc (a b c : Status) :
    join (join a b) c = join a (join b c) := by
  cases a <;> cases b <;> cases c <;> rfl

/-- Status computed from a finite dependency list, starting from `formal`. -/
def fold (deps : List Status) : Status := deps.foldr join .formal

@[simp] theorem fold_nil : fold [] = .formal := rfl

theorem fold_cons (s : Status) (deps : List Status) :
    fold (s :: deps) = join s (fold deps) := rfl

/-- A dependency list folds to `formal` exactly when every element is `formal`. -/
theorem fold_formal_iff (deps : List Status) :
    fold deps = .formal ↔ ∀ s ∈ deps, s = .formal := by
  induction deps with
  | nil => simp [fold]
  | cons h t ih =>
      rw [fold_cons, join_formal_iff, ih]
      simp

/-- One `unresolved` dependency blocks a `formal` verdict. -/
theorem unresolved_dep_blocks_formal {deps : List Status} {s : Status}
    (hmem : s ∈ deps) (h : s = .unresolved) : fold deps ≠ .formal := by
  intro hf
  have hs : s = .formal := (fold_formal_iff deps).mp hf s hmem
  rw [h] at hs
  exact Status.noConfusion hs

/-- One `conditional` dependency blocks a `formal` verdict. -/
theorem conditional_dep_blocks_formal {deps : List Status} {s : Status}
    (hmem : s ∈ deps) (h : s = .conditional) : fold deps ≠ .formal := by
  intro hf
  have hs : s = .formal := (fold_formal_iff deps).mp hf s hmem
  rw [h] at hs
  exact Status.noConfusion hs

end Math3.ClaimGraph

#print axioms Math3.ClaimGraph.join_formal_iff
#print axioms Math3.ClaimGraph.fold_formal_iff
#print axioms Math3.ClaimGraph.unresolved_dep_blocks_formal
#print axioms Math3.ClaimGraph.conditional_dep_blocks_formal
