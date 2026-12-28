/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.HolderEdge
import Texas42.Witness

/-!
# Exact capacity counting (PA-C11, Math §7.8)

Read the pool in any order. The remaining capacities index the suffix counts:
a tile consumes one unit at exactly one allowed holder. Equal suffix states
can share a table entry. Here we evaluate the recurrence directly.
-/

namespace Texas42.CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α] [DecidableEq α]

/-- Seats with room for this tile. -/
def candidates (C : CellSys H α) (d : α) : Finset H :=
  Finset.univ.filter fun s => d ∈ C.allowed s ∧ 0 < C.cap s

/-- The specification, by exhaustive enumeration. -/
def assignments (C : CellSys H α) : Finset (H → Finset α) :=
  Finset.univ.filter C.IsWorld

/-- PA-C11: the enumerated fiber uses precisely the original world predicate. -/
@[simp] theorem mem_assignments {C : CellSys H α} {A : H → Finset α} :
    A ∈ C.assignments ↔ C.IsWorld A := by simp [assignments]

/-- PA-C11: deleting and restoring the tile are inverse on each branch. -/
private theorem branch_card {C : CellSys H α} {d : α} (hd : d ∈ C.pool)
    {s : H} (hs : s ∈ C.candidates d) :
    (C.assignments.filter fun A => d ∈ A s).card = (C.force d s).assignments.card := by
  obtain ⟨ha, hk⟩ := (Finset.mem_filter.mp hs).2
  refine Finset.card_bij' (fun A _ t => (A t).erase d)
    (fun B _ => Function.update B s (insert d (B s))) ?_ ?_ ?_ ?_
  · intro A h
    obtain ⟨hA, hdA⟩ := Finset.mem_filter.mp h
    exact mem_assignments.mpr ((mem_assignments.mp hA).force hdA)
  · intro B h
    exact Finset.mem_filter.mpr ⟨mem_assignments.mpr
      (IsWorld.unforce hd ha hk (mem_assignments.mp h)), by simp⟩
  · intro A h
    obtain ⟨hA, hdA⟩ := Finset.mem_filter.mp h
    funext t
    by_cases ht : t = s
    · subst t
      simp [hdA]
    · have hn := Finset.disjoint_left.mp ((mem_assignments.mp hA).2.1 s t (Ne.symm ht)) hdA
      simp [ht, Finset.erase_eq_of_notMem hn]
  · intro B h
    funext t
    have hn : d ∉ B t := fun hm =>
      Finset.notMem_erase d _ (((mem_assignments.mp h).1 t).1 hm)
    by_cases ht : t = s
    · subst t
      simp [hn]
    · simp [ht, Finset.erase_eq_of_notMem hn]

/-- PA-C11: partition by the unique owner of any pool tile, even for infeasible systems. -/
theorem card_step {C : CellSys H α} {d : α} (hd : d ∈ C.pool) :
    C.assignments.card = ∑ s ∈ C.candidates d, (C.force d s).assignments.card := by
  trans ∑ s ∈ C.candidates d, (C.assignments.filter fun A => d ∈ A s).card
  swap
  · exact Finset.sum_congr rfl fun _ hs => branch_card hd hs
  simp only [Finset.card_filter]
  rw [Finset.sum_comm]
  trans ∑ _A ∈ C.assignments, (1 : ℕ)
  · simp
  refine Finset.sum_congr rfl fun A h => ?_
  have hw := mem_assignments.mp h
  obtain ⟨s, hs⟩ := exists_seat_of_world hw hd
  have hc : s ∈ C.candidates d := Finset.mem_filter.mpr ⟨Finset.mem_univ _,
    (hw.1 s).1 hs, (hw.1 s).2 ▸ Finset.card_pos.mpr ⟨d, hs⟩⟩
  rw [Finset.sum_eq_single_of_mem s hc, if_pos hs]
  intro t _ ht
  exact if_neg (Finset.disjoint_left.mp (hw.2.1 s t (Ne.symm ht)) hs)

/-- Residual-capacity recurrence. Supply a duplicate-free listing of the pool. -/
def count : List α → CellSys H α → ℕ
  | [], C => if ∀ s, C.cap s = 0 then 1 else 0
  | d :: ds, C => ∑ s ∈ C.candidates d, count ds (C.force d s)

/-- PA-C11: any processing order gives exactly the cardinality of the fiber. -/
theorem count_eq_card (ds : List α) (C : CellSys H α) (hn : ds.Nodup)
    (hp : ds.toFinset = C.pool) : count ds C = C.assignments.card := by
  induction ds generalizing C with
  | nil =>
    have he : C.pool = ∅ := hp.symm
    have hz : C.assignments = ({fun _ => ∅} : Finset (H → Finset α)).filter C.IsWorld := by
      ext A
      simp only [mem_assignments, Finset.mem_filter, Finset.mem_singleton, iff_and_self]
      intro hw
      funext s
      exact Finset.eq_empty_of_forall_notMem fun d hd => by
        have h : d ∈ C.pool := hw.2.2 ▸ Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ _, hd⟩
        simp [he] at h
    rw [hz, Finset.card_filter, Finset.sum_singleton, count]
    have hu : (Finset.univ.biUnion fun _ : H => (∅ : Finset α)) = ∅ := by
      ext
      simp
    simp [IsWorld, he, hu, eq_comm (a := (0 : ℕ))]
  | cons d ds ih =>
    simp only [List.toFinset_cons] at hp
    rw [count, card_step (hp ▸ Finset.mem_insert_self d ds.toFinset : d ∈ C.pool)]
    refine Finset.sum_congr rfl fun s _ => ih _ (List.nodup_cons.mp hn).2 ?_
    simp [force, ← hp, (List.nodup_cons.mp hn).1]

end Texas42.CellSys

namespace Texas42.Witness

/-- PA-C11: process the six tiles of the endpoint pool in display order. -/
def endpointOrder : List Domino := [D 5 5, D 4 4, D 3 2, D 6 5, D 5 3, D 6 2]

/-- PA-C11: the order covers the replayed pool exactly once. -/
theorem endpoint_order :
    endpointOrder.Nodup ∧ endpointOrder.toFinset = (v.cellSys Pend).pool := by
  rw [show (v.cellSys Pend).pool = poolW from endpoint_cells.1]
  decide +kernel

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
-- Kernel reduction replays five tricks and evaluates every capacity branch.
/-- PA-C11: Math §10.4, counted from the actual replayed cells. -/
theorem endpoint_count :
    CellSys.count endpointOrder (v.cellSys Pend) = 90 := by
  decide +kernel

end Texas42.Witness

#print axioms Texas42.CellSys.mem_assignments
#print axioms Texas42.CellSys.branch_card
#print axioms Texas42.CellSys.card_step
#print axioms Texas42.CellSys.count_eq_card
#print axioms Texas42.Witness.endpoint_order
#print axioms Texas42.Witness.endpoint_count
