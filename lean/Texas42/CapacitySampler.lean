/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.CapacityCount
import Texas42.Belief

/-!
# Sequential uniform sampling (PA-C12, Math §7.8)

A branch gets one share per completion. For a specified world only one
branch contributes at each step, so the intermediate counts cancel.
-/

namespace Texas42.CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α] [DecidableEq α]
  {C : CellSys H α} {d : α} {ds : List α} {A : H → Finset α}

private theorem count_pos (hn : ds.Nodup) (hp : ds.toFinset = C.pool)
    (hf : C.Feasible) : 0 < (count ds C : ℚ) := by
  obtain ⟨A, hA⟩ := hf
  rw [count_eq_card ds C hn hp]
  exact_mod_cast Finset.card_pos.mpr ⟨A, mem_assignments.mpr hA⟩

/-- A seat outside the candidate set cannot receive the tile, even if
truncated subtraction would give its residual system positive count. -/
def weight (d : α) (ds : List α) (C : CellSys H α) (s : H) : ℚ :=
  if s ∈ C.candidates d then (count ds (C.force d s) : ℚ) / count (d :: ds) C else 0

theorem weight_nonneg (s : H) : 0 ≤ weight d ds C s := by
  unfold weight
  split
  · exact div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _)
  · exact le_rfl

theorem weight_total (hn : (d :: ds).Nodup) (hp : (d :: ds).toFinset = C.pool)
    (hf : C.Feasible) : ∑ s, weight d ds C s = 1 := by
  simp only [weight, ← Finset.sum_filter, Finset.filter_mem_eq_inter,
    Finset.univ_inter, ← Finset.sum_div, ← Nat.cast_sum]
  rw [← show count (d :: ds) C = ∑ s ∈ C.candidates d, count ds (C.force d s) from rfl]
  exact div_self (count_pos hn hp hf).ne'

/-- The holder draw at any feasible prefix. -/
def holder (hn : (d :: ds).Nodup) (hp : (d :: ds).toFinset = C.pool)
    (hf : C.Feasible) : FinPMF H where
  mass := weight d ds C
  nonneg := weight_nonneg
  total := weight_total hn hp hf

/-- Probability of producing A. Reject invalid targets, then follow the
holder of each successive tile, deleting it from the requested hands. -/
def pathMass : List α → CellSys H α → (H → Finset α) → ℚ
  | [], C, A => if C.IsWorld A then 1 else 0
  | d :: ds, C, A => if C.IsWorld A then
      ∑ s ∈ C.candidates d, if d ∈ A s then
        weight d ds C s * pathMass ds (C.force d s) (fun t => (A t).erase d)
      else 0
    else 0

theorem telescope (hn : ds.Nodup) (hp : ds.toFinset = C.pool) (hw : C.IsWorld A) :
    pathMass ds C A = 1 / (count ds C : ℚ) := by
  induction ds generalizing C A with
  | nil =>
    have h := count_pos hn hp ⟨A, hw⟩
    by_cases hz : ∀ s, C.cap s = 0
    · simp [pathMass, hw, count, hz]
    · simp [count, hz] at h
  | cons d ds ih =>
    obtain ⟨hd, ht⟩ := List.nodup_cons.mp hn
    obtain ⟨s, hs⟩ := exists_seat_of_world hw (show d ∈ C.pool by simp [← hp])
    have hc : s ∈ C.candidates d := Finset.mem_filter.mpr ⟨Finset.mem_univ _,
      (hw.1 s).1 hs, by rw [← (hw.1 s).2]; exact Finset.card_pos.mpr ⟨d, hs⟩⟩
    have hr : ds.toFinset = (C.force d s).pool := by simp [force, ← hp, hd]
    have hpos := count_pos ht hr ⟨_, hw.force hs⟩
    rw [pathMass, if_pos hw, Finset.sum_eq_single_of_mem s hc, if_pos hs,
      weight, if_pos hc, ih ht hr (hw.force hs), div_mul_div_comm,
      mul_comm _ (count ds (C.force d s) : ℚ), mul_div_mul_left _ _ hpos.ne']
    intro t _ ht'
    exact if_neg (Finset.disjoint_left.mp (hw.2.1 s t (Ne.symm ht')) hs)

theorem pathMass_eq (hn : ds.Nodup) (hp : ds.toFinset = C.pool) (A : H → Finset α) :
    pathMass ds C A = if C.IsWorld A then 1 / (C.assignments.card : ℚ) else 0 := by
  split
  · rename_i hw
    rw [telescope hn hp hw, count_eq_card ds C hn hp]
  · rename_i hw
    cases ds <;> simp [pathMass, hw]

/-- Sequential sampling as a rational law on all assignments. -/
def sampler (hn : ds.Nodup) (hp : ds.toFinset = C.pool) (hf : C.Feasible) :
    FinPMF (H → Finset α) where
  mass := pathMass ds C
  nonneg A := by
    rw [pathMass_eq hn hp]
    split
    · exact div_nonneg zero_le_one (Nat.cast_nonneg _)
    · exact le_rfl
  total := by
    have h := count_pos hn hp hf
    rw [count_eq_card ds C hn hp] at h
    simp only [pathMass_eq hn hp, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
    change (C.assignments.card : ℚ) * (1 / C.assignments.card) = 1
    rw [mul_one_div, div_self h.ne']

theorem sampler_order {ts : List α} (hn : ds.Nodup) (hp : ds.toFinset = C.pool)
    (ht : ts.Nodup) (hq : ts.toFinset = C.pool) (hf : C.Feasible) :
    sampler hn hp hf = sampler ht hq hf := by
  apply FinPMF.ext
  funext A
  exact (pathMass_eq hn hp A).trans (pathMass_eq ht hq A).symm

end Texas42.CellSys

namespace Texas42.Witness

theorem endpoint_mass {A : Seat → Finset Domino} (hw : (v.cellSys Pend).IsWorld A) :
    CellSys.pathMass endpointOrder (v.cellSys Pend) A = 1 / 90 := by
  rw [CellSys.telescope endpoint_order.1 endpoint_order.2 hw, endpoint_count]
  norm_num

end Texas42.Witness

#print axioms Texas42.CellSys.weight_nonneg
#print axioms Texas42.CellSys.weight_total
#print axioms Texas42.CellSys.telescope
#print axioms Texas42.CellSys.pathMass_eq
#print axioms Texas42.CellSys.sampler
#print axioms Texas42.CellSys.sampler_order
#print axioms Texas42.Witness.endpoint_mass
