import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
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
  dsimp only [Q2]; infer_instance

def C5 : SimpleGraph (Fin 5) where
  Adj i j := (i.val + 1) % 5 = j.val ∨ (j.val + 1) % 5 = i.val
  symm := ⟨by
    intro i j h
    rcases h with h | h
    · exact Or.inr h
    · exact Or.inl h⟩
  loopless := ⟨by
    intro i h
    fin_cases i <;> simp at h⟩

instance : DecidableRel C5.Adj := fun i j => by
  dsimp only [C5]; infer_instance

def Contains {α β : Type*} (H : SimpleGraph α) (G : SimpleGraph β) : Prop :=
  ∃ f : α → β, Function.Injective f ∧ ∀ a b, H.Adj a b → G.Adj (f a) (f b)

def HasMonoCopy {α β : Type*} (H : SimpleGraph α) (G : SimpleGraph β) : Prop :=
  Contains H G ∨ Contains H Gᶜ

set_option maxRecDepth 100000 in
example : ¬ HasMonoCopy Q2 C5 := by
  unfold HasMonoCopy Contains
  decide

end TestHyper
