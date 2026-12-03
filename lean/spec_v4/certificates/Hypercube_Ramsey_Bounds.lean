import Mathlib.Combinatorics.SimpleGraph.Basic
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

set_option maxRecDepth 4096 in
theorem witnessColoringK5_no_mono_Q2 : ¬ HasMonoCopy Q2 C5 := by
  unfold HasMonoCopy Contains
  decide

theorem contains_Q2_of_cycle {H : SimpleGraph (Fin 6)} [DecidableRel H.Adj]
    (v a b c : Fin 6)
    (hva : v ≠ a) (hvb : v ≠ b) (hvc : v ≠ c)
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c)
    (e1 : H.Adj v a) (e2 : H.Adj a b) (e3 : H.Adj b c) (e4 : H.Adj c v) :
    Contains Q2 H := by
  have hdistinct : v ≠ a ∧ v ≠ b ∧ v ≠ c ∧ a ≠ b ∧ a ≠ c ∧ b ≠ c :=
    ⟨hva, hvb, hvc, hab, hac, hbc⟩
  refine' ⟨![v, a, b, c], ?_, ?_⟩
  · intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all
  · intro i j hij
    fin_cases i <;> fin_cases j <;> simp [Q2] at hij ⊢ <;>
      (try exact e1) <;> (try exact e1.symm) <;>
      (try exact e2) <;> (try exact e2.symm) <;>
      (try exact e3) <;> (try exact e3.symm) <;>
      (try exact e4); (try exact e4.symm)

/-! ## Directed and undirected edge counts on `Fin 6`

We avoid `edgeFinset` and `Sym2` entirely: a directed edge is an ordered pair
`(u, v)` with `H.Adj u v`, and an undirected edge is an ordered pair `(u, v)`
with `u < v` and `H.Adj u v`. -/

/-- Directed edge count: ordered pairs `(u, v)` with `H.Adj u v`. -/
def dirEdges (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] : ℕ :=
  (Finset.univ.filter (fun p : Fin 6 × Fin 6 => H.Adj p.1 p.2)).card

/-- Undirected edge count: ordered pairs `(u, v)` with `u < v` and `H.Adj u v`. -/
def uedges (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] : ℕ :=
  (Finset.univ.filter (fun p : Fin 6 × Fin 6 => H.Adj p.1 p.2 ∧ p.1.val < p.2.val)).card

/-- The open neighbourhood of a vertex. -/
def nb (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] (v : Fin 6) : Finset (Fin 6) :=
  Finset.univ.filter (fun u => H.Adj v u)

/-- The degree of a vertex, as a filtered cardinality. -/
def vdeg (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] (v : Fin 6) : ℕ :=
  (Finset.univ.filter (fun u : Fin 6 => H.Adj v u)).card

lemma mem_nb {H : SimpleGraph (Fin 6)} [DecidableRel H.Adj] {v u : Fin 6} :
    u ∈ nb H v ↔ H.Adj v u := by
  simp [nb]

lemma vdeg_eq_nb_card (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] (v : Fin 6) :
    vdeg H v = (nb H v).card := rfl

/-- The directed edge count is the sum of the vertex degrees. -/
lemma dirEdges_eq_sum_vdeg (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] :
    dirEdges H = ∑ v : Fin 6, vdeg H v := by
  classical
  have h1 : dirEdges H = ∑ p : Fin 6 × Fin 6, (if H.Adj p.1 p.2 then 1 else 0) := by
    unfold dirEdges
    rw [Finset.card_eq_sum_ones, Finset.sum_filter]
  have h2 : (∑ v : Fin 6, vdeg H v) = ∑ p : Fin 6 × Fin 6, (if H.Adj p.1 p.2 then 1 else 0) := by
    have hv : ∀ v : Fin 6, vdeg H v = ∑ u : Fin 6, (if H.Adj v u then 1 else 0) := by
      intro v
      unfold vdeg
      rw [Finset.card_eq_sum_ones, Finset.sum_filter]
    rw [Finset.sum_congr rfl (fun v _ => hv v)]
    rw [← Finset.sum_product', Finset.univ_product_univ]
  rw [h1, h2]

/-- In a red/blue colouring of the complete graph on six vertices, the directed
edge counts of the two colours sum to `30 = 2 * 15`. -/
lemma dirEdges_add_compl (G : SimpleGraph (Fin 6)) [DecidableRel G.Adj] :
    dirEdges G + dirEdges Gᶜ = 30 := by
  classical
  have h1 : dirEdges G + dirEdges Gᶜ
      = ∑ p : Fin 6 × Fin 6,
          ((if G.Adj p.1 p.2 then 1 else 0) + (if Gᶜ.Adj p.1 p.2 then 1 else 0)) := by
    unfold dirEdges
    rw [Finset.card_eq_sum_ones, Finset.sum_filter]
    rw [Finset.card_eq_sum_ones, Finset.sum_filter]
    rw [← Finset.sum_add_distrib]
  have h2 : ∀ p : Fin 6 × Fin 6,
      ((if G.Adj p.1 p.2 then 1 else 0) + (if Gᶜ.Adj p.1 p.2 then 1 else 0))
        = (if p.1 ≠ p.2 then 1 else 0) := by
    intro p
    by_cases hp : p.1 = p.2
    · rw [hp]
      simp
    · by_cases hg : G.Adj p.1 p.2 <;> simp [SimpleGraph.compl_adj, hp, hg]
  have h3 : (∑ p : Fin 6 × Fin 6, (if p.1 ≠ p.2 then 1 else 0)) = 30 := by
    rw [← Finset.card_filter]
    decide
  rw [h1]
  simp only [h2]
  exact h3

/-- Every undirected edge is counted twice by the directed edge count, so
`dirEdges H = 2 * uedges H`. This is the parity fact needed to pass from
`uedges ≥ 8` to `dirEdges ≥ 16`. -/
lemma dirEdges_eq_two_mul_uedges (H : SimpleGraph (Fin 6)) [DecidableRel H.Adj] :
    dirEdges H = 2 * uedges H := by
  classical
  let S : Finset (Fin 6 × Fin 6) := Finset.univ.filter (fun p => H.Adj p.1 p.2)
  let S1 : Finset (Fin 6 × Fin 6) := S.filter (fun p => p.1.val < p.2.val)
  let S2 : Finset (Fin 6 × Fin 6) := S.filter (fun p => p.2.val < p.1.val)
  have hS : dirEdges H = S.card := rfl
  have hunion : S = S1 ∪ S2 := by
    ext p
    simp only [S, S1, S2, Finset.mem_union, Finset.mem_filter, Finset.mem_univ, true_and]
    constructor
    · intro hp
      have hne : p.1 ≠ p.2 := H.ne_of_adj hp
      have hval : p.1.val ≠ p.2.val := fun h => hne (Fin.ext h)
      rcases lt_or_gt_of_ne hval with h | h
      · exact Or.inl ⟨hp, h⟩
      · exact Or.inr ⟨hp, h⟩
    · intro h
      rcases h with ⟨hp, _⟩ | ⟨hp, _⟩ <;> exact hp
  have hdisj : Disjoint S1 S2 := by
    apply Finset.disjoint_left.mpr
    intro p hp hq
    simp only [S1, S2, Finset.mem_filter] at hp hq
    omega
  have hsym : S1.card = S2.card := by
    have himg : S1.image (fun p : Fin 6 × Fin 6 => (p.2, p.1)) = S2 := by
      ext q
      constructor
      · intro hq
        obtain ⟨p, hp, rfl⟩ := Finset.mem_image.mp hq
        simp only [S1, S2, S, Finset.mem_filter, Finset.mem_univ, true_and] at hp ⊢
        exact ⟨(H.adj_comm p.1 p.2).mp hp.1, hp.2⟩
      · intro hq
        simp only [S2, S, Finset.mem_filter, Finset.mem_univ, true_and] at hq
        refine Finset.mem_image.mpr ⟨(q.2, q.1), ?_, by simp⟩
        simp only [S1, S, Finset.mem_filter, Finset.mem_univ, true_and]
        exact ⟨(H.adj_comm q.1 q.2).mp hq.1, hq.2⟩
    rw [← himg, Finset.card_image_of_injective]
    intro p q h
    simp only [Prod.mk.injEq] at h
    exact Prod.ext h.2 h.1
  have hcard : dirEdges H = S1.card + S2.card := by
    rw [hS, hunion, Finset.card_union_of_disjoint hdisj]
  have hS1 : S1.card = uedges H := by
    simp [S1, S, uedges, Finset.filter_filter]
  have hS2 : S2.card = uedges H := by rw [← hsym, hS1]
  rw [hcard, hS2, hS1]
  ring

/-- In a red/blue colouring of `K6`, the undirected edge counts of the two
colours sum to `15`. -/
lemma uedges_add_compl (G : SimpleGraph (Fin 6)) [DecidableRel G.Adj] :
    uedges G + uedges Gᶜ = 15 := by
  classical
  have h1 : uedges G + uedges Gᶜ
      = ∑ p : Fin 6 × Fin 6,
          ((if G.Adj p.1 p.2 ∧ p.1.val < p.2.val then 1 else 0)
            + (if Gᶜ.Adj p.1 p.2 ∧ p.1.val < p.2.val then 1 else 0)) := by
    unfold uedges
    rw [Finset.card_eq_sum_ones, Finset.sum_filter]
    rw [Finset.card_eq_sum_ones, Finset.sum_filter]
    rw [← Finset.sum_add_distrib]
  have h2 : ∀ p : Fin 6 × Fin 6,
      ((if G.Adj p.1 p.2 ∧ p.1.val < p.2.val then 1 else 0)
        + (if Gᶜ.Adj p.1 p.2 ∧ p.1.val < p.2.val then 1 else 0))
        = (if p.1.val < p.2.val then 1 else 0) := by
    intro p
    by_cases hp : p.1.val < p.2.val
    · by_cases hg : G.Adj p.1 p.2
      · simp [hp, hg]
      · have hgc : Gᶜ.Adj p.1 p.2 := by
          rw [SimpleGraph.compl_adj]
          exact ⟨ne_of_lt hp, hg⟩
        simp [hp, hg, hgc]
    · simp [hp]
  have h3 : (∑ p : Fin 6 × Fin 6, (if p.1.val < p.2.val then 1 else 0)) = 15 := by
    rw [← Finset.card_filter]
    decide
  rw [h1]
  simp only [h2]
  exact h3

/-! ## The structural pigeonhole: sixteen directed edges force a `Q2`

Assume `H` on six vertices has no copy of `Q2` and at least sixteen directed
edges. Since `∑ vdeg = dirEdges ≥ 16`, some vertex `v` has degree at least
three. Let `A` be the neighbourhood of `v` and `R` the remaining vertices
(other than `v`). The absence of `Q2` forces:

* `A` to be a matching (two neighbours of a vertex of `A` inside `A` give a
  `Q2` through `v`), and
* every `r ∈ R` to have at most one neighbour in `A` (two such neighbours give
  a `Q2` through `v`).

Double counting the `A`--`R` edges then bounds the degree sum by
`3 * |A| + |R| + |R|^2 ≤ 15` because `|A| + |R| = 5` and `|A| ≥ 3`.
This contradicts `∑ vdeg ≥ 16`. -/

/-- Sixteen directed edges on six vertices force a copy of `Q2`. -/
lemma has_Q2_of_sixteen_directed {H : SimpleGraph (Fin 6)} [DecidableRel H.Adj]
    (h16 : 16 ≤ dirEdges H) : Contains Q2 H := by
  classical
  by_contra hno
  -- A vertex of degree at least three.
  have hex : ∃ v : Fin 6, 3 ≤ vdeg H v := by
    by_contra hall
    push Not at hall
    have hsum : dirEdges H = ∑ v : Fin 6, vdeg H v := dirEdges_eq_sum_vdeg H
    have hle : ∑ v : Fin 6, vdeg H v ≤ 12 := by
      calc
        ∑ v : Fin 6, vdeg H v ≤ ∑ _v : Fin 6, 2 := by
          apply Finset.sum_le_sum
          intro v _
          have hv := hall v
          omega
        _ = 12 := by simp
    omega
  obtain ⟨v, hv⟩ := hex
  -- Neighbourhood `A` of `v`, and the remaining vertices `R`.
  let A : Finset (Fin 6) := Finset.univ.filter (fun x => x ≠ v ∧ H.Adj v x)
  let R : Finset (Fin 6) := Finset.univ.filter (fun x => x ≠ v ∧ ¬ H.Adj v x)
  have hA_mem : ∀ x, x ∈ A ↔ x ≠ v ∧ H.Adj v x := by intro x; simp [A]
  have hR_mem : ∀ x, x ∈ R ↔ x ≠ v ∧ ¬ H.Adj v x := by intro x; simp [R]
  have hA_card : A.card = vdeg H v := by
    have h : A = nb H v := by
      ext x
      constructor
      · intro hx
        exact mem_nb.mpr ((hA_mem x).mp hx).2
      · intro hx
        refine (hA_mem x).mpr ⟨?_, mem_nb.mp hx⟩
        rintro rfl
        exact H.irrefl (mem_nb.mp hx)
    rw [h, vdeg_eq_nb_card]
  have hA3 : 3 ≤ A.card := by omega
  -- Every vertex is `v`, in `A`, or in `R`.
  have hpart : ∀ x : Fin 6, x = v ∨ x ∈ A ∨ x ∈ R := by
    intro x
    by_cases hx : x = v
    · exact Or.inl hx
    · by_cases ha : H.Adj v x
      · exact Or.inr (Or.inl ((hA_mem x).mpr ⟨hx, ha⟩))
      · exact Or.inr (Or.inr ((hR_mem x).mpr ⟨hx, ha⟩))
  -- `A` and `R` partition the five vertices other than `v`.
  have hAR : A.card + R.card = 5 := by
    have hunion : A ∪ R = (Finset.univ : Finset (Fin 6)).erase v := by
      ext x
      simp only [Finset.mem_union, Finset.mem_erase, Finset.mem_univ, and_true]
      constructor
      · intro h
        rcases h with h | h
        · exact (hA_mem x).mp h |>.1
        · exact (hR_mem x).mp h |>.1
      · intro hxv
        rcases hpart x with rfl | hA | hR
        · exact absurd rfl hxv
        · exact Or.inl hA
        · exact Or.inr hR
    have hdisj : Disjoint A R := by
      apply Finset.disjoint_left.mpr
      intro x hx hy
      exact ((hR_mem x).mp hy).2 ((hA_mem x).mp hx).2
    have hc : (A ∪ R).card = A.card + R.card := Finset.card_union_of_disjoint hdisj
    have herase : ((Finset.univ : Finset (Fin 6)).erase v).card = 5 := by
      rw [Finset.card_erase_of_mem (Finset.mem_univ v)]
      simp
    have h5 : (A ∪ R).card = 5 := by rw [hunion, herase]
    omega
  -- Claim 1: `A` is a matching.
  have hA_match : ∀ a ∈ A, (nb H a ∩ A).card ≤ 1 := by
    intro a ha
    by_contra h
    have h1 : 1 < (nb H a ∩ A).card := by omega
    obtain ⟨b, hb, c, hc, hbc⟩ := Finset.one_lt_card.mp h1
    have hbA : b ∈ A := (Finset.mem_inter.mp hb).2
    have hcA : c ∈ A := (Finset.mem_inter.mp hc).2
    have hab : H.Adj a b := mem_nb.mp (Finset.mem_inter.mp hb).1
    have hac : H.Adj a c := mem_nb.mp (Finset.mem_inter.mp hc).1
    have hvb : H.Adj v b := ((hA_mem b).mp hbA).2
    have hvc : H.Adj v c := ((hA_mem c).mp hcA).2
    have hva : H.Adj v a := ((hA_mem a).mp ha).2
    exact hno (contains_Q2_of_cycle v b a c
      hvb.ne hva.ne hvc.ne hab.ne.symm hbc hac.ne
      hvb hab.symm hac hvc.symm)
  -- Claim 2: every `r ∈ R` has at most one neighbour in `A`.
  have hR_A : ∀ r ∈ R, (nb H r ∩ A).card ≤ 1 := by
    intro r hr
    by_contra h
    have h1 : 1 < (nb H r ∩ A).card := by omega
    obtain ⟨a, ha, b, hb, hab⟩ := Finset.one_lt_card.mp h1
    have haA : a ∈ A := (Finset.mem_inter.mp ha).2
    have hbA : b ∈ A := (Finset.mem_inter.mp hb).2
    have hra : H.Adj r a := mem_nb.mp (Finset.mem_inter.mp ha).1
    have hrb : H.Adj r b := mem_nb.mp (Finset.mem_inter.mp hb).1
    have hva : H.Adj v a := ((hA_mem a).mp haA).2
    have hvb : H.Adj v b := ((hA_mem b).mp hbA).2
    have hrv : ¬ H.Adj v r := ((hR_mem r).mp hr).2
    have hvr : v ≠ r := ((hR_mem r).mp hr).1.symm
    exact hno (contains_Q2_of_cycle v a r b
      hva.ne hvr hvb.ne hra.ne.symm hab hrb.ne
      hva hra.symm hrb hvb.symm)
  -- Degree bound on `A`.
  have hA_bound : ∀ a ∈ A, vdeg H a ≤ 2 + (nb H a ∩ R).card := by
    intro a ha
    have hsub : nb H a ⊆ ({v} : Finset (Fin 6)) ∪ (nb H a ∩ A) ∪ (nb H a ∩ R) := by
      intro x hx
      rcases hpart x with hx' | hxA | hxR
      · subst hx'
        simp
      · simp [Finset.mem_inter, hx, hxA]
      · simp [Finset.mem_inter, hx, hxR]
    have hcard := Finset.card_le_card hsub
    have h1 : (({v} : Finset (Fin 6)) ∪ (nb H a ∩ A) ∪ (nb H a ∩ R)).card
        ≤ (({v} : Finset (Fin 6)) ∪ (nb H a ∩ A)).card + (nb H a ∩ R).card :=
      Finset.card_union_le _ _
    have h2 : (({v} : Finset (Fin 6)) ∪ (nb H a ∩ A)).card ≤ 1 + (nb H a ∩ A).card := by
      have h := Finset.card_union_le ({v} : Finset (Fin 6)) (nb H a ∩ A)
      have hsingle : ({v} : Finset (Fin 6)).card = 1 := Finset.card_singleton v
      omega
    have h3 : (nb H a ∩ A).card ≤ 1 := hA_match a ha
    have hvdeg : vdeg H a = (nb H a).card := rfl
    omega
  -- Degree bound on `R`.
  have hR_bound : ∀ r ∈ R, vdeg H r ≤ R.card := by
    intro r hr
    have hrv : ¬ H.Adj v r := ((hR_mem r).mp hr).2
    have hsub : nb H r ⊆ R.erase r ∪ (nb H r ∩ A) := by
      intro x hx
      have hrx : H.Adj r x := mem_nb.mp hx
      have hxv : x ≠ v := by
        intro h
        rw [h] at hrx
        exact hrv hrx.symm
      rcases hpart x with rfl | hxA | hxR
      · exact absurd rfl hxv
      · exact Finset.mem_union.mpr (Or.inr (Finset.mem_inter.mpr ⟨hx, hxA⟩))
      · exact Finset.mem_union.mpr (Or.inl (Finset.mem_erase.mpr ⟨hrx.ne.symm, hxR⟩))
    have hcard := Finset.card_le_card hsub
    have h1 : (R.erase r ∪ (nb H r ∩ A)).card
        ≤ (R.erase r).card + (nb H r ∩ A).card :=
      Finset.card_union_le _ _
    have h2 : (R.erase r).card = R.card - 1 := Finset.card_erase_of_mem hr
    have h3 : (nb H r ∩ A).card ≤ 1 := hR_A r hr
    have h4 : 1 ≤ R.card := by
      have hpos : 0 < R.card := Finset.card_pos.mpr ⟨r, hr⟩
      omega
    have hvdeg : vdeg H r = (nb H r).card := rfl
    omega
  -- Double counting of the `A`--`R` edges.
  have hdouble : ∑ a ∈ A, (nb H a ∩ R).card = ∑ r ∈ R, (nb H r ∩ A).card := by
    have h1 : ∀ a T, (nb H a ∩ T).card = ∑ r ∈ T, (if H.Adj a r then 1 else 0) := by
      intro a T
      rw [← Finset.card_filter]
      congr 1
      ext r
      simp [nb, Finset.mem_filter, Finset.mem_inter, and_comm]
    calc
      ∑ a ∈ A, (nb H a ∩ R).card
          = ∑ a ∈ A, ∑ r ∈ R, (if H.Adj a r then 1 else 0) :=
            Finset.sum_congr rfl (fun a _ => h1 a R)
      _ = ∑ r ∈ R, ∑ a ∈ A, (if H.Adj a r then 1 else 0) := Finset.sum_comm
      _ = ∑ r ∈ R, (nb H r ∩ A).card := by
            apply Finset.sum_congr rfl
            intro r _
            rw [h1 r A]
            apply Finset.sum_congr rfl
            intro a _
            simp only [SimpleGraph.adj_comm]
  have hdouble_le : ∑ a ∈ A, (nb H a ∩ R).card ≤ R.card := by
    rw [hdouble]
    calc
      ∑ r ∈ R, (nb H r ∩ A).card ≤ ∑ r ∈ R, 1 := by
        apply Finset.sum_le_sum
        intro r hr
        exact hR_A r hr
      _ = R.card := by simp
  -- Split the degree sum over `{v}`, `A`, and `R`.
  have hsplit : ∑ x : Fin 6, vdeg H x
      = vdeg H v + ∑ a ∈ A, vdeg H a + ∑ r ∈ R, vdeg H r := by
    have h1 : ∑ x : Fin 6, vdeg H x
        = (∑ x ∈ (Finset.univ : Finset (Fin 6)) with x = v, vdeg H x)
          + ∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v, vdeg H x :=
      (Finset.sum_filter_add_sum_filter_not _ _ _).symm
    have h2 : (∑ x ∈ (Finset.univ : Finset (Fin 6)) with x = v, vdeg H x) = vdeg H v := by
      rw [Finset.sum_filter]
      simp
    have h3 : ∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v, vdeg H x
        = (∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v ∧ H.Adj v x, vdeg H x)
          + ∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v ∧ ¬ H.Adj v x, vdeg H x := by
      have h := (Finset.sum_filter_add_sum_filter_not
        ((Finset.univ : Finset (Fin 6)).filter (fun x => x ≠ v))
        (fun x => H.Adj v x) (fun x => vdeg H x)).symm
      simpa [Finset.filter_filter] using h
    have h4 : (∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v ∧ H.Adj v x, vdeg H x)
        = ∑ a ∈ A, vdeg H a := rfl
    have h5 : (∑ x ∈ (Finset.univ : Finset (Fin 6)) with x ≠ v ∧ ¬ H.Adj v x, vdeg H x)
        = ∑ r ∈ R, vdeg H r := rfl
    rw [h1, h2, h3, h4, h5]
    ring
  -- Assemble the bound.
  have hsum_bound : ∑ x : Fin 6, vdeg H x ≤ 15 := by
    rw [hsplit]
    have hA_sum : ∑ a ∈ A, vdeg H a ≤ ∑ a ∈ A, (2 + (nb H a ∩ R).card) := by
      apply Finset.sum_le_sum
      intro a ha
      exact hA_bound a ha
    have hR_sum : ∑ r ∈ R, vdeg H r ≤ ∑ r ∈ R, R.card := by
      apply Finset.sum_le_sum
      intro r hr
      exact hR_bound r hr
    have hA_eval : ∑ a ∈ A, (2 + (nb H a ∩ R).card)
        = 2 * A.card + ∑ a ∈ A, (nb H a ∩ R).card := by
      rw [Finset.sum_add_distrib]
      congr 1
      simp [Finset.sum_const, Nat.mul_comm]
    have hR_eval : ∑ r ∈ R, R.card = R.card * R.card := by
      simp [Finset.sum_const]
    have hR2 : R.card ≤ 2 := by omega
    have hRR : R.card * R.card ≤ 2 * R.card := Nat.mul_le_mul_right _ hR2
    have hvA : vdeg H v = A.card := by rw [hA_card]
    omega
  have hsum : dirEdges H = ∑ x : Fin 6, vdeg H x := dirEdges_eq_sum_vdeg H
  rw [hsum] at h16
  omega

/-- Eight undirected edges on six vertices force a copy of `Q2`. -/
lemma has_Q2_of_eight_undirected {H : SimpleGraph (Fin 6)} [DecidableRel H.Adj]
    (h : 8 ≤ uedges H) : Contains Q2 H := by
  have h8 : 8 ≤ uedges H := h
  have h2 := dirEdges_eq_two_mul_uedges H
  have h16 : 16 ≤ dirEdges H := by omega
  exact has_Q2_of_sixteen_directed h16

/-- Every two-colouring of the edges of `K6` contains a monochromatic `Q2`. -/
theorem coloringK6_has_mono_Q2 (G : SimpleGraph (Fin 6)) : HasMonoCopy Q2 G := by
  classical
  have h := uedges_add_compl G
  have h8 : 8 ≤ uedges G ∨ 8 ≤ uedges Gᶜ := by omega
  rcases h8 with h8 | h8
  · exact Or.inl (has_Q2_of_eight_undirected h8)
  · exact Or.inr (has_Q2_of_eight_undirected h8)

theorem hypercubeRamsey_two : RamseyNumber Q2 6 :=
  ⟨⟨C5, witnessColoringK5_no_mono_Q2⟩, coloringK6_has_mono_Q2⟩

def Qn (n : ℕ) : SimpleGraph (Fin (2 ^ n)) where
  Adj i j := Nat.xor i.val j.val ∈ (Finset.range n).image (fun k => 2 ^ k)
  symm := ⟨by
    intro i j h
    simpa [Nat.xor_comm] using h⟩
  loopless := ⟨by
    intro i h
    simp only [Finset.mem_image, Finset.mem_range] at h
    obtain ⟨k, hk, hpow⟩ := h
    have hx : Nat.xor i.val i.val = 0 := Nat.xor_self i.val
    rw [hx] at hpow
    have hp : 0 < 2 ^ k := by positivity
    omega⟩

instance (n : ℕ) : DecidableRel (Qn n).Adj := fun i j => by
  dsimp only [Qn]; infer_instance

def twoBlockGraph (n : ℕ) : SimpleGraph (Fin (3 * 2 ^ (n - 1) - 2)) where
  Adj i j := i ≠ j ∧ ((i.val < 2 ^ n ∧ j.val < 2 ^ n) ∨
             (2 ^ n ≤ i.val ∧ 2 ^ n - 1 ≤ j.val) ∨
             (2 ^ n ≤ j.val ∧ 2 ^ n - 1 ≤ i.val))
  symm := ⟨by
    intro i j h
    refine' ⟨h.1.symm, ?_⟩
    rcases h.2 with h2 | h2 | h2
    · exact Or.inl ⟨h2.2, h2.1⟩
    · exact Or.inr (Or.inr ⟨h2.1, h2.2⟩)
    · exact Or.inr (Or.inl ⟨h2.1, h2.2⟩)⟩
  loopless := ⟨by
    intro i h
    exact h.1 rfl⟩

instance (n : ℕ) : DecidableRel (twoBlockGraph n).Adj := fun i j => by
  dsimp only [twoBlockGraph]; infer_instance

theorem twoBlock_card (n : ℕ) (hn : 1 ≤ n) :
    3 * 2 ^ (n - 1) - 2 = (2 ^ n - 1) + (2 ^ (n - 1) - 1) := by
  have h2n : 2 ^ n = 2 * 2 ^ (n - 1) := by
    cases n with
    | zero => exact absurd hn (by omega)
    | succ k => simp [pow_succ, Nat.mul_comm]
  have hm : 0 < 2 ^ (n - 1) := by positivity
  rw [h2n]
  omega

theorem hypercubeRamsey_two_block_lower_bound (n : ℕ) (hn : 2 ≤ n) :
    3 * 2 ^ (n - 1) - 2 ≥ 2 ^ n - 1 := by
  have h2n : 2 ^ n = 2 * 2 ^ (n - 1) := by
    cases n with
    | zero => exact absurd hn (by omega)
    | succ k => simp [pow_succ, Nat.mul_comm]
  have hm : 0 < 2 ^ (n - 1) := by positivity
  rw [h2n]
  omega

#print axioms witnessColoringK5_no_mono_Q2
#print axioms dirEdges_eq_sum_vdeg
#print axioms dirEdges_add_compl
#print axioms dirEdges_eq_two_mul_uedges
#print axioms uedges_add_compl
#print axioms has_Q2_of_sixteen_directed
#print axioms has_Q2_of_eight_undirected
#print axioms coloringK6_has_mono_Q2
#print axioms hypercubeRamsey_two
#print axioms twoBlock_card
#print axioms hypercubeRamsey_two_block_lower_bound

end Math30.Certificates.HypercubeRamsey
