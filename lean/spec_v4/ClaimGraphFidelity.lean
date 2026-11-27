import spec_v4.ClaimGraphStatus

-- [MATH3-SCOPE: FORMAL_FINITE_THEOREM]
/-!
# Claim status with fidelity attestation

This file extends `Math3.ClaimGraph` with the rule enforced by
`tools/claim_graph.py`: a claim may be labelled `formal` only when its status is
`formal` **and** a human has recorded that the Lean declaration's type matches
the claim statement.

It does **not** prove the Riemann Hypothesis, the Grand Riemann Hypothesis, or
any analytic statement about L-functions. It is a finite product lattice and a
list fold.

Scope: the finite status/fidelity lattice and the list fold only; no claim about
zeros, L-functions, or any analytic object.
-/

namespace Math3.ClaimGraph

/-- Fidelity attestation for a formal claim. -/
inductive Fidelity where
  | reviewed
  | unreviewed
  deriving DecidableEq, Repr

/-- A claim carries both a verification status and a fidelity attestation. -/
structure Claim where
  status : Status
  fidelity : Fidelity
  deriving DecidableEq, Repr

/-- Effective status: an unreviewed claim is treated as unresolved. -/
def effective (c : Claim) : Status :=
  match c.fidelity with
  | .reviewed => c.status
  | .unreviewed => .unresolved

/-- Weakest-link join for claims.  Fidelity is `reviewed` only when both are. -/
def joinClaim (a b : Claim) : Claim where
  status := join a.status b.status
  fidelity :=
    if a.fidelity = .reviewed ∧ b.fidelity = .reviewed then .reviewed else .unreviewed

/-- Status of a claim list, folded with `joinClaim`. -/
def foldClaim (deps : List Claim) : Claim :=
  deps.foldr joinClaim ⟨.formal, .reviewed⟩

@[simp] theorem foldClaim_nil : foldClaim [] = ⟨.formal, .reviewed⟩ := rfl

theorem foldClaim_cons (c : Claim) (deps : List Claim) :
    foldClaim (c :: deps) = joinClaim c (foldClaim deps) := rfl

/-- The effective status is a lattice homomorphism for the claim join. -/
theorem effective_join (a b : Claim) :
    effective (joinClaim a b) = join (effective a) (effective b) := by
  cases a with
  | mk sa fa =>
  cases b with
  | mk sb fb =>
  cases fa <;> cases fb <;> cases sa <;> cases sb <;> rfl

/-- A claim is effectively formal exactly when it is formal and reviewed. -/
theorem effective_formal_iff (c : Claim) :
    effective c = .formal ↔ c.status = .formal ∧ c.fidelity = .reviewed := by
  cases c with
  | mk s f =>
  cases f <;> cases s <;> simp [effective]

/-- A formal verdict requires a recorded fidelity review. -/
theorem formal_requires_reviewed {c : Claim} (h : effective c = .formal) :
    c.fidelity = .reviewed :=
  ((effective_formal_iff c).mp h).2

/-- An unreviewed claim can never receive a formal verdict. -/
theorem unreviewed_blocks_formal (c : Claim) (h : c.fidelity = .unreviewed) :
    effective c ≠ .formal := by
  intro hf
  have hr := formal_requires_reviewed hf
  rw [h] at hr
  exact Fidelity.noConfusion hr

/-- The effective status of a claim list is the fold of the effective statuses. -/
theorem effective_fold (deps : List Claim) :
    effective (foldClaim deps) = (deps.map effective).foldr join .formal := by
  induction deps with
  | nil => rfl
  | cons h t ih =>
      rw [foldClaim_cons, effective_join, ih]
      rfl

/-- A claim list is formal exactly when every element is formal and reviewed. -/
theorem foldClaim_formal_iff (deps : List Claim) :
    effective (foldClaim deps) = .formal ↔
      ∀ c ∈ deps, c.status = .formal ∧ c.fidelity = .reviewed := by
  rw [effective_fold]
  induction deps with
  | nil => simp
  | cons h t ih =>
      rw [List.map_cons, List.foldr_cons, join_formal_iff, ih, effective_formal_iff]
      simp

/-- Every dependency of a formal claim list is reviewed. -/
theorem foldClaim_formal_requires_reviewed {deps : List Claim} {c : Claim}
    (hf : effective (foldClaim deps) = .formal) (hmem : c ∈ deps) :
    c.fidelity = .reviewed :=
  ((foldClaim_formal_iff deps).mp hf c hmem).2

/-- One unreviewed dependency blocks the formal verdict of the whole list. -/
theorem unreviewed_dep_blocks_formal {deps : List Claim} {c : Claim}
    (hmem : c ∈ deps) (h : c.fidelity = .unreviewed) :
    effective (foldClaim deps) ≠ .formal := by
  intro hf
  have hr := foldClaim_formal_requires_reviewed hf hmem
  rw [h] at hr
  exact Fidelity.noConfusion hr

end Math3.ClaimGraph

#print axioms Math3.ClaimGraph.effective_join
#print axioms Math3.ClaimGraph.formal_requires_reviewed
#print axioms Math3.ClaimGraph.unreviewed_blocks_formal
#print axioms Math3.ClaimGraph.foldClaim_formal_iff
#print axioms Math3.ClaimGraph.unreviewed_dep_blocks_formal
