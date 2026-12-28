/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.HolderEdge

/-!
# Texas 42 — one assignment and one graph pass give every real holder

PA-D07 (Math §7.10). Fix any world `M` of a cell system. Draw an arc from
each seat to the tiles it holds in `M`, and from each pool tile to the other
seats allowed to hold it. An allowed edge that `M` does not use is real (some
world uses it) exactly when its two ends lie in one strongly connected
component. So the marginal holder sets come from one world and one component
pass, and the choice of world does not matter.

Math §7.10 proves this by splitting the difference of two worlds into cycles.
Here both directions count tiles instead. If a world gives `d` to `s`, the
seats reachable from `s` fill the same quotas in both worlds, from the same
tiles, so `d` is among the tiles they hold in `M`. Conversely, if the forced
successor of `d` at `s` fails the Hall condition, some set of seats without
`s` is allowed only the tiles it holds in `M`, `d` among them; no arc enters
that set from outside, so `s` cannot reach `d`.
-/

namespace Texas42

namespace CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

/-- The arcs of the compiler's graph (Math §7.10): seat to tile when `M`
uses the edge, tile to seat when the edge is allowed but not used. -/
inductive Arc (C : CellSys H α) (M : H → Finset α) : H ⊕ α → H ⊕ α → Prop
  | used {s : H} {d : α} (h : d ∈ M s) : Arc C M (.inl s) (.inr d)
  | unused {s : H} {d : α} (hd : d ∈ C.pool) (hall : d ∈ C.allowed s)
      (h : d ∉ M s) : Arc C M (.inr d) (.inl s)

/-- There is a directed path, possibly empty, in the compiler's graph. -/
def Reaches (C : CellSys H α) (M : H → Finset α) : H ⊕ α → H ⊕ α → Prop :=
  Relation.ReflTransGen (C.Arc M)

/-- Two vertices lie in the same strongly connected component. -/
def SameComponent (C : CellSys H α) (M : H → Finset α) (x y : H ⊕ α) : Prop :=
  C.Reaches M x y ∧ C.Reaches M y x

/-- A tile held in a world is in the pool. -/
theorem IsWorld.mem_pool {C : CellSys H α} {A : H → Finset α}
    (hA : C.IsWorld A) {d : α} {s : H} (hd : d ∈ A s) : d ∈ C.pool :=
  hA.2.2 ▸ Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩

/-- The seats of `R` hold as many tiles as their quotas ask. -/
theorem IsWorld.card_biUnion {C : CellSys H α} {A : H → Finset α}
    (hA : C.IsWorld A) (R : Finset H) :
    (R.biUnion A).card = ∑ s ∈ R, C.cap s :=
  (Finset.card_biUnion fun s _ t _ hst => hA.2.1 s t hst).trans
    (Finset.sum_congr rfl fun s _ => (hA.1 s).2)

/-- A seat reaches a tile only through the tile's holder in `M`. -/
theorem Reaches.exists_holder {C : CellSys H α} {M : H → Finset α} {s : H}
    {d : α} (h : C.Reaches M (.inl s) (.inr d)) :
    ∃ t, d ∈ M t ∧ C.Reaches M (.inl s) (.inl t) := by
  rcases Relation.ReflTransGen.cases_tail h with h | ⟨_, hst, ⟨hd⟩⟩
  · cases h
  · exact ⟨_, hd, hst⟩

/-- A seat that reaches a tile has room for one. -/
theorem Reaches.cap_pos {C : CellSys H α} {M : H → Finset α}
    (hM : C.IsWorld M) {s : H} {d : α}
    (h : C.Reaches M (.inl s) (.inr d)) : 0 < C.cap s := by
  rcases Relation.ReflTransGen.cases_head h with h | ⟨_, ⟨hx⟩, -⟩
  · cases h
  · exact (hM.1 s).2 ▸ Finset.card_pos.mpr ⟨_, hx⟩

/-- Every possible holder survives the pass: if some world gives `d` to `s`,
then `s` reaches `d` in the graph of any world `M`. -/
theorem IsWorld.reaches {C : CellSys H α} {M A : H → Finset α}
    (hM : C.IsWorld M) (hA : C.IsWorld A) {d : α} {s : H} (hd : d ∈ A s) :
    C.Reaches M (.inl s) (.inr d) := by
  classical
  let R : Finset H := Finset.univ.filter fun t => C.Reaches M (.inl s) (.inl t)
  have hR : ∀ {t}, t ∈ R ↔ C.Reaches M (.inl s) (.inl t) := by simp [R]
  have hsub : R.biUnion M ⊆ R.biUnion A := by
    intro x hx
    obtain ⟨t, ht, hxt⟩ := Finset.mem_biUnion.mp hx
    have hpool := hM.mem_pool hxt
    obtain ⟨u, -, hxu⟩ := Finset.mem_biUnion.mp (hA.2.2.symm ▸ hpool)
    refine Finset.mem_biUnion.mpr ⟨u, ?_, hxu⟩
    by_cases hxM : x ∈ M u
    · have : t = u := by
        by_contra htu
        exact Finset.disjoint_left.mp (hM.2.1 t u htu) hxt hxM
      exact this ▸ ht
    · exact hR.mpr (((hR.mp ht).tail (.used hxt)).tail
        (.unused hpool ((hA.1 u).1 hxu) hxM))
  have heq := Finset.eq_of_subset_of_card_le hsub
    (by rw [hM.card_biUnion, hA.card_biUnion])
  obtain ⟨t, ht, hdt⟩ := Finset.mem_biUnion.mp
    (heq ▸ Finset.mem_biUnion.mpr ⟨s, hR.mpr .refl, hd⟩ : d ∈ R.biUnion M)
  exact (hR.mp ht).tail (.used hdt)

/-- Nothing else survives: if `s` is allowed `d` and reaches it, some world
gives `d` to `s`. -/
theorem Reaches.mem_marginal {C : CellSys H α} {M : H → Finset α}
    (hM : C.IsWorld M) {d : α} {s : H} (hall : d ∈ C.allowed s)
    (h : C.Reaches M (.inl s) (.inr d)) : d ∈ C.marginal s := by
  obtain ⟨t, hdt, hst⟩ := h.exists_holder
  have hd : d ∈ C.pool := hM.mem_pool hdt
  have hcap := h.cap_pos hM
  have hH : C.Hall := C.feasible_iff_hall.mp ⟨M, hM⟩
  refine (mem_marginal_iff_force_hall hd s).mpr ⟨hall, hcap, ?_, fun R => ?_⟩
  · have hsum := hH.1
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ s)] at hsum
    have hrest : ∑ u ∈ Finset.univ.erase s, (C.force d s).cap u
        = ∑ u ∈ Finset.univ.erase s, C.cap u :=
      Finset.sum_congr rfl fun u hu =>
        Function.update_of_ne (Finset.ne_of_mem_erase hu) _ _
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ s), hrest]
    simp only [force, Function.update_self, Finset.card_erase_of_mem hd]
    omega
  · -- `N` is the set of pool tiles that the seats of `R` may hold.
    set N := R.biUnion fun u => C.allowed u ∩ C.pool with hN
    have hforce : (R.biUnion fun u => (C.force d s).allowed u
        ∩ (C.force d s).pool) = N.erase d := by
      ext x
      simp only [force, hN, Finset.mem_biUnion, Finset.mem_inter,
        Finset.mem_erase]
      tauto
    rw [hforce]
    have hle : ∑ u ∈ R, C.cap u ≤ N.card := hH.2 R
    have herase : N.card - 1 ≤ (N.erase d).card := Finset.pred_card_le_card_erase
    by_cases hsR : s ∈ R
    · have hrest : ∑ u ∈ R.erase s, (C.force d s).cap u
          = ∑ u ∈ R.erase s, C.cap u :=
        Finset.sum_congr rfl fun u hu =>
          Function.update_of_ne (Finset.ne_of_mem_erase hu) _ _
      rw [← Finset.add_sum_erase _ _ hsR] at hle ⊢
      rw [hrest]
      simp only [force, Function.update_self]
      omega
    · have hsame : ∑ u ∈ R, (C.force d s).cap u = ∑ u ∈ R, C.cap u :=
        Finset.sum_congr rfl fun u hu =>
          Function.update_of_ne (ne_of_mem_of_not_mem hu hsR) _ _
      rw [hsame]
      by_contra hlt
      -- `R` is tight and `d ∈ N`, so `M` deals `R` exactly the tiles of `N`.
      have hdN : d ∈ N := by
        by_contra hdN
        rw [Finset.erase_eq_of_notMem hdN] at hlt
        exact hlt hle
      have hMN : R.biUnion M = N := by
        refine Finset.eq_of_subset_of_card_le
          (Finset.biUnion_mono fun u _ => Finset.subset_inter (hM.1 u).1
            fun x hx => hM.mem_pool hx) ?_
        rw [hM.card_biUnion]
        omega
      -- No arc enters `R` and `N` from outside.
      have hback : ∀ y, C.Reaches M (.inl s) y →
          ¬ Sum.elim (· ∈ R) (· ∈ N) y := by
        intro y hy
        induction hy with
        | refl => exact hsR
        | tail _ harc ih =>
          intro hy
          cases harc with
          | @used u x hx =>
            obtain ⟨w, hw, hxw⟩ := Finset.mem_biUnion.mp
              (hMN.symm ▸ hy : x ∈ R.biUnion M)
            refine ih (?_ : u ∈ R)
            by_cases huw : u = w
            · exact huw ▸ hw
            · exact absurd hxw (Finset.disjoint_left.mp (hM.2.1 u w huw) hx)
          | @unused u x hx hxu _ =>
            exact ih (Finset.mem_biUnion.mpr
              ⟨u, hy, Finset.mem_inter.mpr ⟨hxu, hx⟩⟩ : x ∈ N)
      exact hback _ h hdN

/-- PA-D07 (Math §7.10), reachability form: an allowed edge is real iff the
seat reaches the tile. -/
theorem mem_marginal_iff_reaches {C : CellSys H α} {M : H → Finset α}
    (hM : C.IsWorld M) (d : α) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ C.allowed s ∧ C.Reaches M (.inl s) (.inr d) := by
  constructor
  · intro h
    obtain ⟨hall, A, hA, hdA⟩ := Finset.mem_filter.mp h
    exact ⟨hall, hM.reaches hA hdA⟩
  · rintro ⟨hall, h⟩
    exact h.mem_marginal hM hall

/-- For an allowed edge that `M` does not use, reaching the tile and sharing
a component with it are the same: the edge itself is the way back. -/
theorem reaches_iff_sameComponent {C : CellSys H α} {M : H → Finset α}
    (hM : C.IsWorld M) {d : α} {s : H} (hall : d ∈ C.allowed s)
    (hd : d ∉ M s) :
    C.Reaches M (.inl s) (.inr d)
      ↔ C.SameComponent M (.inr d) (.inl s) := by
  refine ⟨fun h => ⟨?_, h⟩, And.right⟩
  obtain ⟨t, hdt, -⟩ := h.exists_holder
  exact .single (.unused (hM.mem_pool hdt) hall hd)

/-- PA-D07 (Math §7.10): `d` lies at `s` in some world iff `M` puts it there,
or the edge is allowed and its ends share a strongly connected component. -/
theorem mem_marginal_iff_sameComponent {C : CellSys H α} {M : H → Finset α}
    (hM : C.IsWorld M) (d : α) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ M s ∨ d ∈ C.allowed s ∧ C.SameComponent M (.inr d) (.inl s) := by
  rw [mem_marginal_iff_reaches hM]
  constructor
  · rintro ⟨hall, h⟩
    by_cases hd : d ∈ M s
    · exact .inl hd
    · exact .inr ⟨hall, (reaches_iff_sameComponent hM hall hd).mp h⟩
  · rintro (hd | ⟨hall, h⟩)
    · exact ⟨(hM.1 s).1 hd, .single (.used hd)⟩
    · exact ⟨hall, h.2⟩

end CellSys

/-! ## The game's cells -/

namespace ViewerCtx

/-- PA-D07 for the game: given one world `M` of the state, a hidden seat `s`
can hold the unseen tile `d` iff `M` puts it there, or `d` is allowed at `s`
and the two share a strongly connected component of the graph of `M`. -/
theorem exists_world_mem_iff_sameComponent (v : ViewerCtx) (P : PubState)
    {M : Seat → Finset Domino} (hM : v.IsWorld P M) {s : Seat}
    (hs : s ≠ v.viewer) (d : Domino) :
    (∃ A, v.IsWorld P A ∧ d ∈ A s)
      ↔ d ∈ M s ∨ d ∈ v.allowed P s
          ∧ (v.cellSys P).SameComponent M (.inr d) (.inl s) := by
  have hall : (v.cellSys P).allowed s = v.allowed P s := if_neg hs
  rw [← hall, ← CellSys.mem_marginal_iff_sameComponent
    ((v.isWorld_iff_cellSys P M).mp hM) d s]
  constructor
  · rintro ⟨A, hA, hdA⟩
    exact CellSys.mem_marginal_of_world ((v.isWorld_iff_cellSys P A).mp hA) hdA
  · intro h
    obtain ⟨-, A, hA, hdA⟩ := Finset.mem_filter.mp h
    exact ⟨A, (v.isWorld_iff_cellSys P A).mpr hA, hdA⟩

end ViewerCtx

end Texas42
