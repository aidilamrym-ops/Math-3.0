import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fin.Basic
import Mathlib.Tactic

namespace Math30.Certificates.HypercubeRamsey

open SimpleGraph

/-- The 2-dimensional hypercube graph `Q2`, i.e., the 4-cycle. -/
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

/-- A copy of `H` inside `G`: an injective map on vertices preserving edges of `H`. -/
def Contains {α β : Type*} (H : SimpleGraph α) (G : SimpleGraph β) : Prop :=
  ∃ f : α → β, Function.Injective f ∧ ∀ a b, H.Adj a b → G.Adj (f a) (f b)

/-- A monochromatic copy of `H` in a 2-colouring represented by `G` (red) and `Gᶜ` (blue). -/
def HasMonoCopy {α β : Type*} (H : SimpleGraph α) (G : SimpleGraph β) : Prop :=
  Contains H G ∨ Contains H Gᶜ

/-- `RamseyNumber H R` asserts that `R` is the two-colour Ramsey number of `H`. -/
def RamseyNumber {α : Type*} (H : SimpleGraph α) (R : ℕ) : Prop :=
  (∃ G : SimpleGraph (Fin (R - 1)), ¬ HasMonoCopy H G) ∧
  (∀ G : SimpleGraph (Fin R), HasMonoCopy H G)

/-- The 5-cycle graph `C5`. -/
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

set_option maxRecDepth 200000 in
theorem witnessColoringK5_no_mono_Q2 : ¬ HasMonoCopy Q2 C5 := by
  unfold HasMonoCopy Contains
  decide

end Math30.Certificates.HypercubeRamsey
