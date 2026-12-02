import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fin.Basic
import Mathlib.Tactic

namespace TestHyper

open SimpleGraph

def Q2 : SimpleGraph (Fin 4) where
  Adj i j := (i.val + 1) % 4 = j.val ∨ (j.val + 1) % 4 = i.val
  symm := ⟨by
    intro i j h
    rcases h with h | h
    · exact Or.inr h
    · exact Or.inl h⟩
  loopless := ⟨by
    intro i h
    fin_cases i <;> simp at h⟩

instance : DecidableRel Q2.Adj := fun i j => by
  dsimp only [Q2]
  infer_instance

example : Decidable (Q2.Adj 0 1) := inferInstance

def Contains {α β : Type*} (H : SimpleGraph α) (G : SimpleGraph β) : Prop :=
  ∃ f : α → β, Function.Injective f ∧ ∀ a b, H.Adj a b → G.Adj (f a) (f b)

example : Decidable (Contains Q2 Q2) := by
  unfold Contains
  infer_instance

end TestHyper
