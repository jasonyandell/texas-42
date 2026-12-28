/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Belief

/-! # PA-B05 — Counting labeled deals (Math §4.1)

Fix hands one seat at a time. With n seats left, any seven of the
remaining 7n tiles can go to the next seat. The last hand is forced.
-/

namespace Texas42.Deal
open Finset

private def completions (S : Finset Seat) (f : Seat → Finset Domino) :=
  univ.filter fun d : Deal => ∀ s ∈ S, d.hands s = f s

private def ways : ℕ → ℕ
  | 0 => 1
  | n + 1 => ((n + 1) * 7).choose 7 * ways n

set_option maxRecDepth 4096 in
private theorem count_completions (n : ℕ) (S : Finset Seat) (f : Seat → Finset Domino)
    (size : S.card + n = 4) (seven : ∀ s ∈ S, (f s).card = 7)
    (apart : ∀ s ∈ S, ∀ t ∈ S, s ≠ t → Disjoint (f s) (f t)) :
    (completions S f).card = ways n := by
  induction n generalizing S f with
  | zero =>
    have all : S = univ := eq_univ_of_card S (by simpa using size)
    subst S
    let d : Deal := ⟨f, fun s => seven s (mem_univ _),
      fun s t => apart s (mem_univ _) t (mem_univ _)⟩
    have one : completions univ f = {d} := by
      ext w
      simp only [completions, mem_filter, mem_univ, true_and, mem_singleton]
      exact ⟨fun h => Deal.ext (funext (fun s => h s trivial)), by rintro rfl; exact fun _ _ => rfl⟩
    rw [one, card_singleton, ways]
  | succ n ih =>
    obtain ⟨v, _, hv⟩ := exists_mem_notMem_of_card_lt_card
      (show S.card < (univ : Finset Seat).card by simp; omega)
    let pool := (univ : Finset Domino) \ S.biUnion f
    have poolSize : pool.card = (n + 1) * 7 := by
      unfold pool
      rw [card_sdiff_of_subset (subset_univ _), card_univ, Domino.card_domino,
        card_biUnion (fun s hs t ht => apart s hs t ht), sum_congr rfl seven,
        sum_const, smul_eq_mul]
      omega
    have maps : Set.MapsTo (fun d : Deal => d.hands v) ↑(completions S f)
        ↑(pool.powersetCard 7) := by
      intro d hd
      change d ∈ completions S f at hd
      change d.hands v ∈ pool.powersetCard 7
      unfold completions at hd
      rw [mem_filter] at hd
      have agree := hd.2
      refine mem_powersetCard.mpr ⟨?_, d.card_hands v⟩
      intro x hx
      refine mem_sdiff.mpr ⟨mem_univ _, fun h => ?_⟩
      obtain ⟨s, hs, hx'⟩ := mem_biUnion.mp h
      rw [← agree s hs] at hx'
      exact disjoint_left.mp (d.disjoint v s (by rintro rfl; contradiction)) hx hx'
    rw [card_eq_sum_card_fiberwise maps, ways, ← poolSize, ← card_powersetCard,
      ← smul_eq_mul, ← sum_const]
    apply sum_congr rfl
    intro H hH
    obtain ⟨sub, hc⟩ := mem_powersetCard.mp hH
    let g := Function.update f v H
    have old (s) (hs : s ∈ S) : g s = f s :=
      Function.update_of_ne (by rintro rfl; contradiction) _ _
    have fresh (s) (hs : s ∈ S) : Disjoint H (f s) := by
      exact disjoint_left.mpr fun x hx h => (mem_sdiff.mp (sub hx)).2
        (mem_biUnion.mpr ⟨s, hs, h⟩)
    have newHand : g v = H := Function.update_self ..
    have fiber : {d ∈ completions S f | d.hands v = H} = completions (insert v S) g := by
      ext d
      simp only [completions, mem_filter, mem_univ, true_and, forall_mem_insert, newHand]
      exact ⟨fun ⟨a,b⟩ => ⟨b, fun s hs => (a s hs).trans (old s hs).symm⟩,
        fun ⟨b,a⟩ => ⟨fun s hs => (a s hs).trans (old s hs), b⟩⟩
    rw [fiber]
    apply ih
    · rw [card_insert_of_notMem hv]; omega
    · intro s hs
      rcases mem_insert.mp hs with rfl | h
      · rwa [newHand]
      · rw [old s h, seven s h]
    · intro s hs t ht ne
      rcases mem_insert.mp hs with rfl | h
      · have ht' := (mem_insert.mp ht).resolve_left (Ne.symm ne)
        rw [newHand, old t ht']
        exact fresh t ht'
      rcases mem_insert.mp ht with rfl | k
      · rw [old s h, newHand]
        exact (fresh s h).symm
      rw [old s h, old t k]
      exact apart s h t k ne

theorem card_deal : Fintype.card Deal = 472518347558400 := by
  have h := count_completions 4 ∅ (fun _ => ∅) rfl (by simp) (by simp)
  refine Eq.trans (b := ways 4) ?_ (by decide +kernel)
  unfold completions at h
  simp only [notMem_empty, IsEmpty.forall_iff, implies_true, filter_true, card_univ] at h
  exact h

theorem card_with_hand (v : Seat) (H : Finset Domino) (h : H.card = 7) :
    Fintype.card {d : Deal // d.hands v = H} = 399072960 := by
  rw [Fintype.card_subtype]
  have c := count_completions 3 {v} (fun _ => H) (by simp) (by simp [h]) (by simp)
  refine Eq.trans (b := ways 3) ?_ (by decide +kernel)
  simpa [completions] using c

end Texas42.Deal
