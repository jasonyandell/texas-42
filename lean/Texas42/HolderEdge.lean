/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.NormalForm

/-!
# Texas 42 — which holder edges are real

A tile that seat `s` is allowed to hold need not lie at `s` in any world
(PA-C13). It does exactly when the forced successor `C^{d→s}` — take `d`
out of the pool and lower the quota of `s` by one — is feasible (PA-C14),
and feasibility is the Hall condition (PA-C08): the quotas sum to the
pool, and every set of holders is allowed enough tiles. So each marginal
edge is one Hall test (Math §§7.7, 7.9).

The two clauses of Math §7.9 that `Reduction.lean` leaves out are here
too: the reduction is monotone, and it is the only coordinatewise-least
system with its fiber.
-/

namespace Texas42

namespace CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

/-! ## PA-C08: feasibility is the Hall condition -/

/-- The Hall condition (Math §7.7): the quotas sum to the pool, and every
set of holders is allowed at least as many pool tiles as its quotas ask.
Math assumes `P_s ⊆ U`; here the allowed sets are cut to the pool. -/
def Hall (C : CellSys H α) : Prop :=
  ∑ s, C.cap s = C.pool.card
    ∧ ∀ R : Finset H, ∑ s ∈ R, C.cap s
        ≤ (R.biUnion fun s => C.allowed s ∩ C.pool).card

instance (C : CellSys H α) : Decidable C.Hall :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- PA-C08 (Math §7.7): a cell system has a world iff it satisfies the
Hall condition. -/
theorem feasible_iff_hall (C : CellSys H α) : C.Feasible ↔ C.Hall := by
  constructor
  · intro hC
    refine ⟨sum_cap_eq_card_pool hC, fun R => ?_⟩
    obtain ⟨A, hA⟩ := hC
    calc ∑ s ∈ R, C.cap s = ∑ s ∈ R, (A s).card :=
          Finset.sum_congr rfl fun s _ => (hA.1 s).2.symm
      _ = (R.biUnion A).card :=
          (Finset.card_biUnion fun s _ t _ hst => hA.2.1 s t hst).symm
      _ ≤ _ := Finset.card_le_card <| Finset.biUnion_mono fun s _ =>
          Finset.subset_inter (hA.1 s).1 <|
            hA.2.2 ▸ Finset.subset_biUnion_of_mem A (Finset.mem_univ s)
  · rintro ⟨hsum, hhall⟩
    obtain ⟨A, hA, hdisj, hcons⟩ := exists_partition_of_hall C.pool C.cap
      (fun s => C.allowed s ∩ C.pool) (fun _ => Finset.inter_subset_right)
      hsum hhall
    exact ⟨A, fun s => ⟨(hA s).1.trans Finset.inter_subset_left, (hA s).2⟩,
      hdisj, hcons⟩

/-! ## PA-C14: an edge is marginal iff its forced successor is feasible -/

/-- The forced successor `C^{d→s}` (Math §7.8): tile `d` leaves the pool
and every allowed set, and the quota of `s` drops by one. -/
def force (C : CellSys H α) (d : α) (s : H) : CellSys H α where
  pool := C.pool.erase d
  allowed := fun t => (C.allowed t).erase d
  cap := Function.update C.cap s (C.cap s - 1)

/-- Taking `d` away from its holder `s` gives a world of the forced
successor. -/
theorem IsWorld.force {C : CellSys H α} {A : H → Finset α}
    (hA : C.IsWorld A) {d : α} {s : H} (hd : d ∈ A s) :
    (C.force d s).IsWorld fun t => (A t).erase d := by
  refine ⟨fun t => ⟨Finset.erase_subset_erase d (hA.1 t).1, ?_⟩,
    fun t u htu => (hA.2.1 t u htu).mono (Finset.erase_subset _ _)
      (Finset.erase_subset _ _), ?_⟩
  · rcases eq_or_ne t s with rfl | hts
    · simp [CellSys.force, Finset.card_erase_of_mem hd, (hA.1 t).2]
    · have hdt : d ∉ A t := Finset.disjoint_left.mp (hA.2.1 s t hts.symm) hd
      simp [CellSys.force, Finset.erase_eq_of_notMem hdt, hts, (hA.1 t).2]
  · ext x
    simp only [CellSys.force, ← hA.2.2, Finset.mem_biUnion, Finset.mem_erase,
      Finset.mem_univ, true_and, exists_and_left]

/-- Giving `d` back to `s` turns a world of the forced successor into a
world of `C`. -/
theorem IsWorld.unforce {C : CellSys H α} {d : α} {s : H}
    (hpool : d ∈ C.pool) (hall : d ∈ C.allowed s) (hcap : 0 < C.cap s)
    {B : H → Finset α} (hB : (C.force d s).IsWorld B) :
    C.IsWorld (Function.update B s (insert d (B s))) := by
  obtain ⟨hcell, hdisj, hcons⟩ := hB
  have hdB : ∀ t, d ∉ B t := fun t h =>
    Finset.notMem_erase d _ ((hcell t).1 h)
  refine ⟨fun t => ?_, fun t u htu => ?_, ?_⟩
  · rcases eq_or_ne t s with rfl | hts
    · have hc := (hcell t).2
      simp only [CellSys.force, Function.update_self] at hc
      rw [Function.update_self, Finset.card_insert_of_notMem (hdB t), hc]
      exact ⟨Finset.insert_subset hall
        ((hcell t).1.trans (Finset.erase_subset _ _)), by omega⟩
    · have hc := (hcell t).2
      simp only [CellSys.force, Function.update_of_ne hts] at hc
      rw [Function.update_of_ne hts]
      exact ⟨(hcell t).1.trans (Finset.erase_subset _ _), hc⟩
  · rcases eq_or_ne t s with rfl | hts
    · rw [Function.update_self, Function.update_of_ne htu.symm]
      exact Finset.disjoint_insert_left.mpr ⟨hdB u, hdisj t u htu⟩
    · rw [Function.update_of_ne hts]
      rcases eq_or_ne u s with rfl | hus
      · rw [Function.update_self]
        exact Finset.disjoint_insert_right.mpr ⟨hdB t, hdisj t u htu⟩
      · rw [Function.update_of_ne hus]
        exact hdisj t u htu
  · have hins : Finset.univ.biUnion (Function.update B s (insert d (B s)))
        = insert d (Finset.univ.biUnion B) := by
      ext x
      simp only [Finset.mem_biUnion, Finset.mem_univ, true_and,
        Finset.mem_insert]
      constructor
      · rintro ⟨t, ht⟩
        rcases eq_or_ne t s with rfl | hts
        · rw [Function.update_self, Finset.mem_insert] at ht
          exact ht.imp_right fun h => ⟨t, h⟩
        · rw [Function.update_of_ne hts] at ht
          exact Or.inr ⟨t, ht⟩
      · rintro (rfl | ⟨t, ht⟩)
        · exact ⟨s, by simp⟩
        · rcases eq_or_ne t s with rfl | hts
          · exact ⟨t, by simp [ht]⟩
          · exact ⟨t, by rwa [Function.update_of_ne hts]⟩
    rw [hins, hcons]
    exact Finset.insert_erase hpool

/-- PA-C14 (Math §7.9): `d` lies at `s` in some world iff the edge is
allowed, `s` has room, and the forced successor is feasible. -/
theorem mem_marginal_iff_force_feasible {C : CellSys H α} {d : α}
    (hd : d ∈ C.pool) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ C.allowed s ∧ 0 < C.cap s ∧ (C.force d s).Feasible := by
  constructor
  · intro h
    obtain ⟨hall, A, hA, hdA⟩ := Finset.mem_filter.mp h
    exact ⟨hall, (hA.1 s).2 ▸ Finset.card_pos.mpr ⟨d, hdA⟩, _, hA.force hdA⟩
  · rintro ⟨hall, hcap, B, hB⟩
    exact mem_marginal_of_world (hB.unforce hd hall hcap) (d := d) (by simp)

/-- PA-C14 as a Hall test: one Hall condition decides each edge, with no
enumeration of worlds. -/
theorem mem_marginal_iff_force_hall {C : CellSys H α} {d : α}
    (hd : d ∈ C.pool) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ C.allowed s ∧ 0 < C.cap s ∧ (C.force d s).Hall := by
  rw [mem_marginal_iff_force_feasible hd, feasible_iff_hall]

/-! ## The rest of Math §7.9 (PA-C15) -/

/-- Math §7.9 item 6: the reduction is monotone in the allowed sets. -/
theorem marginal_mono {C Q : CellSys H α} (hpool : C.pool = Q.pool)
    (hcap : C.cap = Q.cap) (hle : ∀ s, C.allowed s ⊆ Q.allowed s) (s : H) :
    C.marginal s ⊆ Q.marginal s := by
  intro d hd
  obtain ⟨-, A, hA, hdA⟩ := Finset.mem_filter.mp hd
  exact mem_marginal_of_world
    ⟨fun t => ⟨(hA.1 t).1.trans (hle t), hcap ▸ (hA.1 t).2⟩, hA.2.1,
      hpool ▸ hA.2.2⟩ hdA

/-- Math §7.9 item 3: among the systems with the pool, quotas and fiber of
`C`, the reduction is the only coordinatewise-least one. -/
theorem eq_red_iff_least {C Q : CellSys H α} (hpool : Q.pool = C.pool)
    (hcap : Q.cap = C.cap) :
    Q = C.red ↔ (∀ A, Q.IsWorld A ↔ C.IsWorld A)
      ∧ ∀ R : CellSys H α, (∀ A, R.IsWorld A ↔ C.IsWorld A) →
          ∀ s, Q.allowed s ⊆ R.allowed s := by
  constructor
  · rintro rfl
    exact ⟨C.isWorld_red_iff, fun R hR s =>
      marginal_le_of_fiber_eq (fun A => (hR A).symm) s⟩
  · rintro ⟨hfib, hleast⟩
    exact cellSys_ext hpool
      (funext fun s => (hleast C.red C.isWorld_red_iff s).antisymm
        (marginal_le_of_fiber_eq (fun A => (hfib A).symm) s)) hcap

/-! ## PA-C13: allowed is not marginally possible -/

/-- The witness of Math §7.9: tiles `a = 0`, `b = 1`; seat `0` may hold
either, seat `1` only `a`, one tile each. -/
def edgeWitness : CellSys (Fin 2) (Fin 2) where
  pool := {0, 1}
  allowed := ![{0, 1}, {0}]
  cap := ![1, 1]

/-- PA-C13 (Math §7.9): the witness has exactly one world, and in it seat
`0` does not hold the tile `a` that it is allowed to hold. -/
theorem allowed_not_marginal :
    (∀ A, edgeWitness.IsWorld A ↔ A = ![{1}, {0}])
      ∧ (0 : Fin 2) ∈ edgeWitness.allowed 0
      ∧ (0 : Fin 2) ∉ edgeWitness.marginal 0 := by
  decide +kernel

end CellSys

/-! ## The game's cells -/

namespace ViewerCtx

/-- PA-C14 for the game: a hidden seat `s` can hold the unseen tile `d` in
some world of the state iff `d` is allowed there, `s` still holds tiles,
and the forced successor of the cells passes the Hall test. -/
theorem exists_world_mem_iff (v : ViewerCtx) (P : PubState) {s : Seat}
    (hs : s ≠ v.viewer) (d : Domino) :
    (∃ A, v.IsWorld P A ∧ d ∈ A s)
      ↔ d ∈ v.allowed P s ∧ 0 < capacity P s
          ∧ ((v.cellSys P).force d s).Hall := by
  have hall : (v.cellSys P).allowed s = v.allowed P s := if_neg hs
  have hcap : (v.cellSys P).cap s = capacity P s := if_neg hs
  constructor
  · rintro ⟨A, hA, hdA⟩
    have hA' := (v.isWorld_iff_cellSys P A).mp hA
    have hd : d ∈ (v.cellSys P).pool :=
      (Finset.mem_sdiff.mp ((hA.2.1 s hs).1 hdA)).1
    rw [← hall, ← hcap]
    exact (CellSys.mem_marginal_iff_force_hall hd s).mp
      (CellSys.mem_marginal_of_world hA' hdA)
  · intro h
    have hd : d ∈ (v.cellSys P).pool := (Finset.mem_sdiff.mp h.1).1
    rw [← hall, ← hcap] at h
    obtain ⟨-, A, hA, hdA⟩ := Finset.mem_filter.mp
      ((CellSys.mem_marginal_iff_force_hall hd s).mpr h)
    exact ⟨A, (v.isWorld_iff_cellSys P A).mpr hA, hdA⟩

/-- PA-C08 for the game: the state's fiber is nonempty iff its cells
satisfy the Hall condition. -/
theorem exists_world_iff_hall (v : ViewerCtx) (P : PubState) :
    (∃ A, v.IsWorld P A) ↔ (v.cellSys P).Hall := by
  rw [← CellSys.feasible_iff_hall]
  exact exists_congr (v.isWorld_iff_cellSys P)

end ViewerCtx

end Texas42
