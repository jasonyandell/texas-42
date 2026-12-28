/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.NormalForm

/-!
# Texas 42 — nothing in the ambiguity component can be split off or dropped

PA-D08 (Math §7.11, CELL-18/19/20).

* **Strict Hall.** A set of active seats whose possible ambiguous tiles only
  just fill its quotas splits the component in two (`tight_separates`, any
  number of seats). Each part needs two active seats, so with at most three
  there is no such set except none of them and all of them.
* **Essential exclusions.** Delete one stored exclusion `ε(d) = s` and a world
  with `d` at `s` appears. Deleting it keeps the payload well formed, so the
  forced partition of `NormalForm.lean` gives that world.
* **Linear validator.** For a ternary payload the three comparisons
  `r_s + 1 ≤ n - n_s` hold exactly when the payload has a world and every edge
  it states is real.
-/

namespace Texas42

namespace CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

/-- `N(R)`: the ambiguous tiles that some seat of `R` can really hold. -/
def ambNbhd (C : CellSys H α) (R : Finset H) : Finset α :=
  R.biUnion fun s => C.amb.filter fun d => d ∈ C.marginal s

theorem mem_ambNbhd {C : CellSys H α} {R : Finset H} {d : α} :
    d ∈ C.ambNbhd R ↔ d ∈ C.amb ∧ ∃ s ∈ R, s ∈ C.holders d := by
  simp only [ambNbhd, Finset.mem_biUnion, Finset.mem_filter, mem_holders]
  tauto

/-- In a world, the ambiguous tiles held by `R` lie in `N(R)` and number
`r(R)`. -/
theorem world_amb_share_biUnion {C : CellSys H α} {A : H → Finset α}
    (hA : C.IsWorld A) (R : Finset H) :
    R.biUnion (fun s => A s \ C.certain s) ⊆ C.ambNbhd R
      ∧ (R.biUnion fun s => A s \ C.certain s).card
        = ∑ s ∈ R, C.resid s := by
  refine ⟨Finset.biUnion_mono fun s _ => (world_amb_share hA s).1, ?_⟩
  rw [Finset.card_biUnion fun s _ t _ hst =>
    (hA.2.1 s t hst).mono Finset.sdiff_subset Finset.sdiff_subset]
  exact Finset.sum_congr rfl fun s _ => (world_amb_share hA s).2

/-- Ordinary Hall for the ambiguity component. -/
theorem hall_ambNbhd {C : CellSys H α} (hC : C.Feasible) (R : Finset H) :
    ∑ s ∈ R, C.resid s ≤ (C.ambNbhd R).card := by
  obtain ⟨A, hA⟩ := hC
  exact (world_amb_share_biUnion hA R).2 ▸
    Finset.card_le_card (world_amb_share_biUnion hA R).1

/-- A tight set of seats separates: an ambiguous tile that one of its seats
can hold can be held by no seat outside it. Any number of holders. -/
theorem tight_separates {C : CellSys H α} {R : Finset H}
    (htight : (C.ambNbhd R).card = ∑ s ∈ R, C.resid s) {d : α}
    (hd : d ∈ C.ambNbhd R) : C.holders d ⊆ R := by
  intro t ht
  obtain ⟨-, B, hB, hdB⟩ := Finset.mem_filter.mp (mem_holders.mp ht)
  have heq := Finset.eq_of_subset_of_card_le (world_amb_share_biUnion hB R).1
    (by rw [htight, (world_amb_share_biUnion hB R).2])
  obtain ⟨s, hs, hds⟩ := Finset.mem_biUnion.mp (heq ▸ hd)
  by_contra htR
  exact Finset.disjoint_left.mp
    (hB.2.1 s t fun h => htR (h ▸ hs)) (Finset.mem_sdiff.mp hds).1 hdB

/-- An active seat can really hold some ambiguous tile. -/
theorem exists_amb_of_active {C : CellSys H α} (hC : C.Feasible) {s : H}
    (hs : s ∈ C.active) : ∃ d ∈ C.amb, s ∈ C.holders d := by
  have h := strict_singleton_hall hC hs
  obtain ⟨d, hd⟩ := Finset.card_pos.mp (by omega :
    0 < (C.amb.filter fun d => d ∈ C.marginal s).card)
  exact ⟨d, (Finset.mem_filter.mp hd).1,
    mem_holders.mpr (Finset.mem_filter.mp hd).2⟩

/-- PA-D08 (Math §7.11, CELL-18, strict Hall): with at most three active
seats, every nonempty proper set of them has a unit of slack. -/
theorem strict_hall {C : CellSys H α} (hC : C.Feasible)
    (h3 : C.active.card ≤ 3) {R : Finset H} (hne : R.Nonempty)
    (hR : R ⊂ C.active) :
    ∑ s ∈ R, C.resid s + 1 ≤ (C.ambNbhd R).card := by
  by_contra hlt
  have htight : (C.ambNbhd R).card = ∑ s ∈ R, C.resid s := by
    have := hall_ambNbhd hC R
    omega
  -- a seat inside and a seat outside each bring a tile with two holders
  obtain ⟨s, hs⟩ := hne
  obtain ⟨t, ht, htR⟩ := Finset.exists_of_ssubset hR
  obtain ⟨d, hd, hsd⟩ := exists_amb_of_active hC (hR.subset hs)
  obtain ⟨e, he, hte⟩ := exists_amb_of_active hC ht
  have hdR : C.holders d ⊆ R :=
    tight_separates htight (mem_ambNbhd.mpr ⟨hd, s, hs, hsd⟩)
  have heR : C.holders e ⊆ C.active \ R := fun u hu =>
    Finset.mem_sdiff.mpr ⟨holders_subset_active he hu, fun huR =>
      htR (tight_separates htight (mem_ambNbhd.mpr ⟨he, u, huR, hu⟩) hte)⟩
  have h1 := (two_le_card_holders hC hd).trans (Finset.card_le_card hdR)
  have h2 := (two_le_card_holders hC he).trans (Finset.card_le_card heR)
  have h4 := Finset.card_sdiff_add_card_eq_card hR.subset
  omega

/-- All the active seats together are exactly filled. -/
theorem ambNbhd_active_tight {C : CellSys H α} (hC : C.Feasible) :
    (C.ambNbhd C.active).card = ∑ s ∈ C.active, C.resid s := by
  refine le_antisymm ?_ (hall_ambNbhd hC _)
  obtain ⟨A, hA⟩ := hC
  rw [← (world_amb_share_biUnion hA C.active).2]
  refine Finset.card_le_card fun d hd => ?_
  have hamb := (mem_ambNbhd.mp hd).1
  obtain ⟨s, hs⟩ := exists_seat_of_world hA (amb_subset_pool C hamb)
  exact Finset.mem_biUnion.mpr ⟨s,
    holders_subset_active hamb (mem_holders.mpr (mem_marginal_of_world hA hs)),
    Finset.mem_sdiff.mpr ⟨hs,
      Finset.disjoint_left.mp (amb_disjoint_certain C s) hamb⟩⟩

/-- PA-D08 (CELL-18, irreducibility): a set of active seats is Hall-tight
exactly when it is empty or all of them. -/
theorem tight_iff {C : CellSys H α} (hC : C.Feasible)
    (h3 : C.active.card ≤ 3) {R : Finset H} (hR : R ⊆ C.active) :
    (C.ambNbhd R).card = ∑ s ∈ R, C.resid s ↔ R = ∅ ∨ R = C.active := by
  constructor
  · intro h
    by_contra hcon
    rw [not_or] at hcon
    have := strict_hall hC h3 (Finset.nonempty_iff_ne_empty.mpr hcon.1)
      (Finset.ssubset_iff_subset_ne.mpr ⟨hR, hcon.2⟩)
    omega
  · rintro (rfl | rfl)
    · simp [ambNbhd]
    · exact ambNbhd_active_tight hC

/-- Two separate pairs of seats, each pair sharing two tiles. -/
def twoPairs : CellSys (Fin 4) (Fin 4) where
  pool := Finset.univ
  allowed := fun s => if s < 2 then {0, 1} else {2, 3}
  cap := fun _ => 1

/-- The bound of three active seats in `strict_hall` is needed: in `twoPairs`
the four seats are active and the first pair is tight. -/
theorem twoPairs_tight : twoPairs.Feasible ∧ twoPairs.active = Finset.univ
    ∧ (twoPairs.ambNbhd {0, 1}).card = ∑ s ∈ {0, 1}, twoPairs.resid s := by
  have h1 : twoPairs.IsWorld fun s => {s} := by decide
  have h2 : twoPairs.IsWorld ![{1}, {0}, {3}, {2}] := by decide
  have hm : twoPairs.marginal = twoPairs.allowed := by
    funext s
    refine (twoPairs.marginal_subset s).antisymm fun d hd => ?_
    have : d ∈ ({s} : Finset (Fin 4))
        ∨ d ∈ (![{1}, {0}, {3}, {2}] : Fin 4 → Finset (Fin 4)) s := by
      revert s d; decide
    exact this.elim (mem_marginal_of_world h1) (mem_marginal_of_world h2)
  have hK : twoPairs.certain = fun _ => ∅ := by
    funext s
    unfold certain holders
    rw [hm]
    revert s; decide
  have hW : twoPairs.amb = Finset.univ := by
    unfold amb
    rw [hK]
    decide
  have hr : twoPairs.resid = fun _ => 1 := by
    funext s
    unfold resid
    rw [hK]
    rfl
  refine ⟨⟨_, h1⟩, ?_, ?_⟩
  · unfold active
    rw [hr]
    decide
  · unfold ambNbhd
    rw [hr, hW, hm]
    decide

end CellSys

namespace SupportNF

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

/-- PA-D08 (CELL-18) read off the stored payload: the declared ambiguous tiles
of a nonempty proper set of active seats exceed its residual quotas. -/
theorem strict_hall {N : SupportNF H α} (hwf : N.WellFormed) {R : Finset H}
    (hne : R.Nonempty) (hR : R ⊂ N.active) :
    ∑ s ∈ R, N.resid s + 1 ≤ (R.biUnion N.ambAllowed).card := by
  have hc := compile_decode hwf
  have hamb : N.decode.amb = N.amb := congrArg SupportNF.amb hc
  have hres : N.decode.resid = N.resid := congrArg SupportNF.resid hc
  have hact : N.decode.active = N.active := by
    unfold CellSys.active active
    rw [hres]
  have hnb : N.decode.ambNbhd R = R.biUnion N.ambAllowed := by
    unfold CellSys.ambNbhd
    refine Finset.biUnion_congr rfl fun s _ => ?_
    ext d
    rw [Finset.mem_filter, hamb, decode_marginal hwf, Finset.mem_union]
    constructor
    · rintro ⟨hd, hK | h⟩
      · exact (Finset.disjoint_left.mp (hwf.amb_disj s) hd hK).elim
      · exact h
    · exact fun h => ⟨ambAllowed_subset_amb N s h, Or.inr h⟩
  have h3 : N.active.card ≤ 3 := by
    rcases hwf.branch with h | h | h
    · simp [h]
    · omega
    · omega
  have := CellSys.strict_hall (feasible_decode hwf) (hact ▸ h3) hne (hact ▸ hR)
  rwa [hres, hnb] at this

/-- The payload with the exclusion stored at `d` removed, all else fixed. -/
def dropExcl (N : SupportNF H α) (d : α) : SupportNF H α :=
  { N with excl := Function.update N.excl d none }

theorem dropExcl_excl_some {N : SupportNF H α} {d e : α} {s : H}
    (h : (N.dropExcl d).excl e = some s) : N.excl e = some s := by
  by_cases hed : e = d
  · subst hed
    simp [dropExcl] at h
  · simpa [dropExcl, hed] using h

/-- Removing an exclusion only loosens the validator. -/
theorem WellFormed.dropExcl {N : SupportNF H α} (hwf : N.WellFormed) (d : α) :
    (N.dropExcl d).WellFormed where
  certain_disj := hwf.certain_disj
  amb_disj := hwf.amb_disj
  resid_sum := hwf.resid_sum
  excl_mem := fun e s h => hwf.excl_mem e s (dropExcl_excl_some h)
  branch := by
    rcases hwf.branch with h | ⟨h2, hnone⟩ | ⟨h3, hval⟩
    · exact Or.inl h
    · refine Or.inr (Or.inl ⟨h2, fun e => ?_⟩)
      by_contra he
      obtain ⟨s, hs⟩ := Option.ne_none_iff_exists'.mp he
      have := dropExcl_excl_some hs
      rw [hnone e] at this
      cases this
    · refine Or.inr (Or.inr ⟨h3, fun s hs => ?_⟩)
      have hle : (N.amb.filter fun e => (N.dropExcl d).excl e = some s).card
          ≤ (N.amb.filter fun e => N.excl e = some s).card :=
        Finset.card_le_card (Finset.monotone_filter_right _
          fun _ _ h => dropExcl_excl_some h)
      have := hval s hs
      change N.resid s + (N.amb.filter fun e =>
        (N.dropExcl d).excl e = some s).card + 1 ≤ N.amb.card
      omega

/-- PA-D08 (Math §7.11, CELL-19): every stored exclusion is essential. With
`ε(d) = s` removed there is a new world, and it puts `d` at `s`. -/
theorem exists_new_world_of_excl {N : SupportNF H α} (hwf : N.WellFormed)
    {d : α} {s : H} (hex : N.excl d = some s) :
    ∃ A, (N.dropExcl d).decode.IsWorld A ∧ d ∈ A s ∧ ¬ N.decode.IsWorld A := by
  obtain ⟨hd, hs⟩ := hwf.excl_mem d s hex
  obtain ⟨A, hA, hdA⟩ := exists_decode_world_forced (hwf.dropExcl d)
    (d₀ := d) (s₀ := s) hd hs (by simp [SupportNF.dropExcl])
  refine ⟨A, hA, hdA, fun hN => ?_⟩
  rcases Finset.mem_union.mp ((hN.1 s).1 hdA) with h | h
  · exact Finset.disjoint_left.mp (hwf.amb_disj s) hd h
  · exact (mem_ambAllowed.mp h).2.2 hex

/-- PA-D08 (CELL-19), as fibers: removing a stored exclusion strictly enlarges
the decoded set of worlds. -/
theorem fiber_ssubset_dropExcl {N : SupportNF H α} (hwf : N.WellFormed)
    {d : α} {s : H} (hex : N.excl d = some s) :
    {A | N.decode.IsWorld A} ⊂ {A | (N.dropExcl d).decode.IsWorld A} := by
  refine Set.ssubset_iff_of_subset (fun A hA => ?_) |>.mpr ?_
  · refine ⟨fun t => ⟨(hA.1 t).1.trans ?_, (hA.1 t).2⟩, hA.2.1, hA.2.2⟩
    refine Finset.union_subset_union subset_rfl fun e he => ?_
    obtain ⟨ht, hea, hne⟩ := mem_ambAllowed.mp he
    exact mem_ambAllowed.mpr ⟨ht, hea, fun h => hne (dropExcl_excl_some h)⟩
  · obtain ⟨A, hA, -, hN⟩ := exists_new_world_of_excl hwf hex
    exact ⟨A, hA, hN⟩

/-- PA-D08 (Math §7.11, CELL-20, linear ternary validator): take a payload
with three active seats that meets the common conditions. It has a world, and
its stated holder relation is exactly the real one, if and only if
`r_s + 1 ≤ n - n_s` at each active seat. -/
theorem ternary_validator {N : SupportNF H α}
    (hK : ∀ s t : H, s ≠ t → Disjoint (N.certain s) (N.certain t))
    (hW : ∀ s, Disjoint N.amb (N.certain s))
    (hsum : ∑ s, N.resid s = N.amb.card)
    (hmem : ∀ d s, N.excl d = some s → d ∈ N.amb ∧ 0 < N.resid s)
    (h3 : N.active.card = 3) :
    (N.decode.Feasible
        ∧ ∀ s, N.decode.marginal s = N.certain s ∪ N.ambAllowed s)
      ↔ ∀ s ∈ N.active, N.resid s + 1
          ≤ N.amb.card - (N.amb.filter fun d => N.excl d = some s).card := by
  constructor
  · rintro ⟨⟨A, hA⟩, hred⟩ s hs
    have hpos := mem_active.mp hs
    have hsplit : (N.ambAllowed s).card
        = N.amb.card - (N.amb.filter fun d => N.excl d = some s).card := by
      have := Finset.card_filter_add_card_filter_not (s := N.amb)
        (fun d => N.excl d = some s)
      unfold ambAllowed
      rw [if_pos hpos]
      simp only [ne_eq]
      omega
    rw [← hsplit]
    by_contra hlt
    -- otherwise `s` holds all its stated tiles in every world
    have hfull : ∀ B, N.decode.IsWorld B →
        B s = N.certain s ∪ N.ambAllowed s := fun B hB =>
      Finset.eq_of_subset_of_card_le (hB.1 s).1 (by
        rw [(hB.1 s).2, decode_cap]
        exact (Finset.card_union_le _ _).trans (by omega))
    have hne : (N.ambAllowed s).Nonempty := by
      rw [← Finset.card_pos]
      have h1 := (hA.1 s).2
      rw [hfull A hA, decode_cap] at h1
      have := Finset.card_union_le (N.certain s) (N.ambAllowed s)
      omega
    obtain ⟨d, hd⟩ := hne
    -- but one of the two other seats is a stated, so a real, holder of `d`
    obtain ⟨t, hts, ht⟩ : ∃ t, t ≠ s ∧ d ∈ N.ambAllowed t := by
      have hcard : 1 < (N.active.erase s).card := by
        rw [Finset.card_erase_of_mem hs]
        omega
      obtain ⟨a, ha, b, hb, hab⟩ := Finset.one_lt_card.mp hcard
      obtain ⟨has, ha⟩ := Finset.mem_erase.mp ha
      obtain ⟨hbs, hb⟩ := Finset.mem_erase.mp hb
      have hda := (mem_ambAllowed.mp hd).2.1
      by_cases hx : N.excl d = some a
      · exact ⟨b, hbs, mem_ambAllowed.mpr ⟨mem_active.mp hb, hda, fun h =>
          hab (Option.some.inj (hx.symm.trans h))⟩⟩
      · exact ⟨a, has, mem_ambAllowed.mpr ⟨mem_active.mp ha, hda, hx⟩⟩
    have hdt : d ∈ N.decode.marginal t :=
      hred t ▸ Finset.mem_union_right _ ht
    obtain ⟨-, B, hB, hdB⟩ := Finset.mem_filter.mp hdt
    exact Finset.disjoint_left.mp (hB.2.1 t s hts) hdB
      (hfull B hB ▸ Finset.mem_union_right _ hd)
  · intro h
    have hwf : N.WellFormed := ⟨hK, hW, hsum, hmem, Or.inr (Or.inr ⟨h3,
      fun s hs => by have := h s hs; omega⟩)⟩
    exact ⟨feasible_decode hwf, decode_marginal hwf⟩

/-- PA-D08 for all three branches (the validator half of TYPE-03): with three
holders, `WellFormed` accepts exactly the normal forms of feasible systems. -/
theorem wellFormed_iff_exists_compile (hH : Fintype.card H = 3)
    {N : SupportNF H α} :
    N.WellFormed ↔ ∃ C : CellSys H α, C.Feasible ∧ C.compile = N := by
  constructor
  · exact fun hwf => ⟨N.decode, feasible_decode hwf, compile_decode hwf⟩
  · rintro ⟨C, hC, rfl⟩
    exact CellSys.wellFormed_compile hH hC

end SupportNF

end Texas42
