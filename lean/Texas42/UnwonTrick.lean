/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.DoubleBooked
import Texas42.SecondLead

/-!
# Texas 42 — distinct tiles for every trick, and why that is not enough

OPEN-12 (wiki `reachability`). `DistinctTricks` asks for all void contexts at
once what one trick needs: each context has a trick of its own, played in
turn from seen tiles, led in that context, followed by every seat that is not
void, shown by one that is; no tile is played twice; one trick at most is
unfinished; and no seat plays more tiles than it has played.
`LegalView.exists_distinctTricks` proves that every reachable support meets
it, at all 50 capacity profiles.

It is not sufficient. In `Unwon` one trick is complete and the partner has led
to the next, so the partner won the first. The partner holds no six, so did
not follow when sixes were led, and no seen trump could have won. All the
tiles needed are there; the trick has no winner that fits. Which seat won
each trick is the next obstruction.
-/

namespace Texas42

/-- The cells of a void record: hidden seat `i` is void in the contexts of
`M i`. -/
def voidCells (k : Fin 3 → ℕ) (U : Finset Domino) (δ : Declaration)
    (M : Fin 3 → Finset Suit) : CellSys (Fin 3) Domino where
  pool := U
  allowed i := U \ (M i).biUnion δ.effSuit
  cap := k

/-- The tricks `T q`, one for each context `q` in which some hidden seat is
void, can all have been played, but for who wins them and in which order. -/
structure DistinctTricks (m : Seat) (k : Fin 3 → ℕ) (U : Finset Domino)
    (δ : Declaration) (M : Fin 3 → Finset Suit)
    (T : Suit → List (Seat × Domino)) : Prop where
  /-- The trick of `q` is led in `q`. -/
  lead : ∀ q ∈ Finset.univ.biUnion M,
    ∃ p, (T q).head? = some p ∧ δ.ledSuit p.2 = q
  /-- Seats play in turn. -/
  turn : ∀ q ∈ Finset.univ.biUnion M, ∃ L, InTurn L (T q)
  /-- A seat that is void in `q` did not follow. -/
  shown : ∀ q ∈ Finset.univ.biUnion M, ∃ i d, q ∈ M i
    ∧ (hiddenSeat m i, d) ∈ T q ∧ ¬ δ.effMem d q
  /-- A seat that is not void in `q` followed. -/
  follows : ∀ q ∈ Finset.univ.biUnion M, ∀ i, q ∉ M i → ∀ d,
    (hiddenSeat m i, d) ∈ T q → δ.effMem d q
  /-- The tiles played have been seen. -/
  seen : ∀ q ∈ Finset.univ.biUnion M, ∀ p ∈ T q, p.2 ∉ U
  /-- No tile is played twice, in one trick or in two. -/
  once : ∀ q ∈ Finset.univ.biUnion M, ∀ r ∈ Finset.univ.biUnion M,
    ∀ p ∈ T q, ∀ p' ∈ T r, p.2 = p'.2 → p = p' ∧ q = r
  /-- At most one of the tricks is unfinished. -/
  whole : ∀ q ∈ Finset.univ.biUnion M, ∀ r ∈ Finset.univ.biUnion M,
    (T q).length ≠ 4 → (T r).length ≠ 4 → q = r
  /-- Hidden seat `i` has played `7 - k i` tiles. -/
  fit : ∀ i, ((Finset.univ.biUnion M).filter fun q =>
    ∃ d, (hiddenSeat m i, d) ∈ T q).card + k i ≤ 7

/-- Every legal view, at every capacity profile, has distinct tricks behind
its voids. -/
theorem LegalView.exists_distinctTricks {m : Seat} (h : LegalView m) :
    ∃ δ M T, DistinctTricks m h.cells.cap h.cells.pool δ M T
      ∧ h.cells = voidCells h.cells.cap h.cells.pool δ M := by
  set P := h.state with hP
  obtain ⟨Ts, H⟩ : ∃ Ts, P.History Ts := h.reachable.exists_history
  let M : Fin 3 → Finset Suit := fun i => P.voids (hiddenSeat m i)
  have hM : ∀ q ∈ Finset.univ.biUnion M, ∃ T ∈ P.trick :: Ts,
      (∃ p, T.head? = some p ∧ P.declaration.ledSuit p.2 = q)
        ∧ ∃ i d, q ∈ M i ∧ (hiddenSeat m i, d) ∈ T
          ∧ ¬ P.declaration.effMem d q := by
    intro q hq
    obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hq
    obtain ⟨T, hT, p, d, hp, hpq, hd, hne⟩ := (H.voids _ _).mp hi
    exact ⟨T, hT, ⟨p, hp, hpq⟩, i, d, hi, hd, hne⟩
  let T : Suit → List (Seat × Domino) := fun q =>
    if hq : q ∈ Finset.univ.biUnion M then (hM q hq).choose else []
  have hT : ∀ q ∈ Finset.univ.biUnion M, T q ∈ P.trick :: Ts
      ∧ (∃ p, (T q).head? = some p ∧ P.declaration.ledSuit p.2 = q)
        ∧ ∃ i d, q ∈ M i ∧ (hiddenSeat m i, d) ∈ T q
          ∧ ¬ P.declaration.effMem d q := by
    intro q hq
    have : T q = (hM q hq).choose := dif_pos hq
    rw [this]
    exact (hM q hq).choose_spec
  -- different contexts were led in different tricks
  have hTi : ∀ q ∈ Finset.univ.biUnion M, ∀ r ∈ Finset.univ.biUnion M,
      T q = T r → q = r := by
    intro q hq r hr hqr
    obtain ⟨-, ⟨p, hp, rfl⟩, -⟩ := hT q hq
    obtain ⟨-, ⟨p', hp', rfl⟩, -⟩ := hT r hr
    rw [hqr] at hp
    rw [Option.some.inj (hp.symm.trans hp')]
  refine ⟨P.declaration, M, T, ⟨fun q hq => (hT q hq).2.1,
    fun q hq => H.inTurn (hT q hq).1, fun q hq => (hT q hq).2.2, ?_, ?_, ?_,
    ?_, fun i => ?_⟩, ?_⟩
  · intro q hq i hi d hd
    obtain ⟨h1, ⟨p, hp, hpq⟩, -⟩ := hT q hq
    exact hpq ▸ H.follows h1 hp hd (hpq ▸ hi)
  · rintro q hq ⟨s, d⟩ hd
    exact h.ctx.notMem_pool_of_played (Finset.mem_biUnion.mpr
      ⟨s, Finset.mem_univ s, H.mem_played (hT q hq).1 hd⟩)
  · rintro q hq r hr ⟨s, d⟩ hd ⟨s', d'⟩ hd' rfl
    obtain ⟨rfl, h2⟩ := H.tile_unique (hT q hq).1 (hT r hr).1 hd hd'
    exact ⟨rfl, hTi q hq r hr h2⟩
  · intro q hq r hr h1 h2
    have hcur : ∀ q ∈ Finset.univ.biUnion M, (T q).length ≠ 4 →
        T q = P.trick := fun q hq h1 =>
      (List.mem_cons.mp (hT q hq).1).resolve_right fun h => h1 (H.full _ h).1
    exact hTi q hq r hr ((hcur q hq h1).trans (hcur r hr h2).symm)
  · have hcap : h.cells.cap i = 7 - (P.played (hiddenSeat m i)).card :=
      h.ctx.hiddenSys_cap P i
    have h7 : (P.played (hiddenSeat m i)).card ≤ 7 := by
      have : h.cells.cap i ≤ 7 := hcap.le.trans (Nat.sub_le _ _)
      obtain ⟨ω, hω, hds⟩ := h.legal
      have hC := Coheres.replay ω h.contract hds
      exact (Finset.card_le_card (hC.played_sub _)).trans (ω.card_hands _).le
    have hle : ((Finset.univ.biUnion M).filter fun q =>
        ∃ d, (hiddenSeat m i, d) ∈ T q).card
          ≤ (P.played (hiddenSeat m i)).card := by
      have hex : ∀ q : {q // q ∈ (Finset.univ.biUnion M).filter fun q =>
          ∃ d, (hiddenSeat m i, d) ∈ T q},
          ∃ d, (hiddenSeat m i, d) ∈ T q.1 := fun q =>
        (Finset.mem_filter.mp q.2).2
      choose f hf using hex
      have hq := fun q : {q // q ∈ (Finset.univ.biUnion M).filter fun q =>
          ∃ d, (hiddenSeat m i, d) ∈ T q} => (Finset.mem_filter.mp q.2).1
      rw [← Finset.card_attach]
      refine Finset.card_le_card_of_injOn f (fun q _ =>
        H.mem_played (hT _ (hq q)).1 (hf q)) fun q _ r _ hqr => ?_
      exact Subtype.ext (hTi _ (hq q) _ (hq r)
        (H.tile_unique (hT _ (hq q)).1 (hT _ (hq r)).1 (hf q)
          (hqr ▸ hf r)).2)
    omega
  · exact CellSys.cellSys_ext rfl
      (funext fun i => h.ctx.hiddenSys_allowed P i) rfl

namespace Unwon

open Domino DoubleBooked

/-- The eleven seen tiles: two sixes, and nine tiles without a six. -/
def seen : Finset Domino := tiles [(6, 6), (6, 5), (0, 0), (1, 0), (1, 1),
  (2, 0), (2, 1), (2, 2), (3, 0), (3, 1), (3, 2)]

/-- The partner has led to the second trick, and holds no six. -/
def support : CellSys (Fin 3) Domino :=
  voidCells (leadCap 1) seenᶜ .notrump ![∅, {.natural 6}, ∅]

/-- The hidden sixes. -/
private def six : Fin 5 → Domino :=
  ![ofPips 6 0, ofPips 6 1, ofPips 6 2, ofPips 6 3, ofPips 6 4]

/-- Four deals that together use everything the support permits. -/
def deals : Fin 4 → Fin 3 → Finset Domino
  | 0 => ![tiles [(6, 0), (6, 1), (6, 2), (6, 3), (6, 4), (3, 3)],
      tiles [(4, 0), (4, 1), (4, 2), (4, 3), (4, 4)],
      tiles [(5, 0), (5, 1), (5, 2), (5, 3), (5, 4), (5, 5)]]
  | 1 => ![tiles [(5, 0), (4, 0), (4, 1), (4, 2), (4, 3), (4, 4)],
      tiles [(5, 1), (5, 2), (5, 3), (5, 4), (5, 5)],
      tiles [(6, 0), (6, 1), (6, 2), (6, 3), (6, 4), (3, 3)]]
  | 2 => ![tiles [(6, 0), (5, 1), (5, 2), (5, 3), (5, 4), (5, 5)],
      tiles [(3, 3), (5, 0), (4, 0), (4, 1), (4, 2)],
      tiles [(6, 1), (6, 2), (6, 3), (6, 4), (4, 3), (4, 4)]]
  | 3 => ![tiles [(6, 0), (6, 1), (6, 2), (6, 3), (6, 4), (5, 0)],
      tiles [(5, 1), (5, 2), (5, 3), (5, 4), (5, 5)],
      tiles [(3, 3), (4, 0), (4, 1), (4, 2), (4, 3), (4, 4)]]

theorem isWorld_deals : ∀ j, support.IsWorld (deals j) := by
  decide +kernel

theorem covered : ∀ i, ∀ d ∈ support.allowed i, ∃ j, d ∈ deals j i := by
  decide +kernel

theorem feasible : support.Feasible := ⟨_, isWorld_deals 0⟩

/-- Nothing more can be ruled out by counting. -/
theorem red_support : support.red = support := by
  have h : support.marginal = support.allowed := by
    funext i
    refine Finset.Subset.antisymm (CellSys.marginal_subset _ i) fun d hd => ?_
    obtain ⟨j, hj⟩ := covered i d hd
    exact Finset.mem_filter.mpr ⟨hd, _, isWorld_deals j, hj⟩
  unfold CellSys.red
  rw [h]

/-- The first trick: the left leads `6:6`, the partner cannot follow, the
right follows with `6:5`. -/
def trick (m : Seat) : Suit → List (Seat × Domino) := fun _ =>
  [(hiddenSeat m 0, ofPips 6 6), (hiddenSeat m 1, ofPips 0 0),
    (hiddenSeat m 2, ofPips 6 5), (m, ofPips 1 0)]

/-- All void contexts have their distinct tiles. -/
theorem distinctTricks (m : Seat) :
    DistinctTricks m (leadCap 1) seenᶜ .notrump ![∅, {.natural 6}, ∅]
      (trick m) := by
  have hu : ∀ q ∈ Finset.univ.biUnion
      (![∅, {.natural 6}, ∅] : Fin 3 → Finset Suit), q = .natural 6 := by
    decide +kernel
  refine ⟨fun q hq => ⟨_, rfl, ?_⟩, fun q _ => ⟨hiddenSeat m 0, ?_⟩,
    fun q hq => ⟨1, ofPips 0 0, ?_, List.mem_cons_of_mem _ List.mem_cons_self,
      ?_⟩, fun q hq i hi d hd => ?_, fun q _ p hp => ?_,
    fun q hq r hr p hp p' hp' hpp => ⟨?_, (hu q hq).trans (hu r hr).symm⟩,
    fun q hq r hr _ _ => (hu q hq).trans (hu r hr).symm, fun i => ?_⟩
  · rw [hu q hq]
    change Declaration.notrump.ledSuit (ofPips 6 6) = .natural 6
    decide +kernel
  · revert m
    unfold InTurn trick
    decide +kernel
  · rw [hu q hq]
    decide +kernel
  · rw [hu q hq]
    decide +kernel
  · obtain rfl := hu q hq
    have key : ∀ m : Seat, ∀ p ∈ trick m (.natural 6), ∀ i : Fin 3,
        p.1 = hiddenSeat m i → i ≠ 1 →
          Declaration.notrump.effMem p.2 (.natural 6) := by
      decide +kernel
    refine key m _ hd i rfl ?_
    rintro rfl
    exact hi (by decide +kernel)
  · have key : ∀ m : Seat, ∀ p ∈ trick m (.natural 6), p.2 ∉ seenᶜ := by
      decide +kernel
    exact key m p hp
  · have key : ∀ m : Seat, ∀ p ∈ trick m (.natural 6),
        ∀ p' ∈ trick m (.natural 6), p.2 = p'.2 → p = p' := by
      decide +kernel
    exact key m p hp p' hp' hpp
  · refine (Nat.add_le_add_right ((Finset.card_filter_le _ _).trans
      (show _ ≤ 1 by decide +kernel)) _).trans ?_
    revert i
    decide

/-- Five deals that break the support by one tile only: the partner holds a
six. -/
private def cross (j : Fin 5) : Fin 3 → Finset Domino :=
  ![(Finset.univ.erase j).image six ∪ tiles [(4, 0), (4, 1)],
    insert (six j) (tiles [(3, 3), (4, 2), (4, 3), (4, 4)]),
    tiles [(5, 0), (5, 1), (5, 2), (5, 3), (5, 4), (5, 5)]]

private theorem cross_spec : ∀ j : Fin 5,
    (∀ i, (∀ d ∈ cross j i, d ∈ support.allowed i ∨ (i = 1 ∧ d = six j))
        ∧ (cross j i).card = support.cap i)
      ∧ (∀ i i', i ≠ i' → Disjoint (cross j i) (cross j i'))
      ∧ Finset.univ.biUnion (cross j) = support.pool
      ∧ six j ∈ cross j 1 ∧ six j ∉ support.allowed 1
      ∧ six j ∈ support.allowed 0 ∧ six j ∈ support.allowed 2 := by
  decide +kernel

/-- Whatever the declaration, a context that holds the five hidden sixes and
no other hidden tile is the trump suit, or it has too few seen tiles for two
followers, or no trump has been seen. -/
private theorem no_ruff : ∀ (δ : Declaration) (q : Suit),
    (∀ j, δ.effMem (six j) q) →
      (∀ d ∈ support.allowed 1, ¬ δ.effMem d q) →
        q = .called ∨ (δ.effSuit q \ support.pool).card < 2
          ∨ δ.effSuit .called \ support.pool = ∅ := by
  decide +kernel

/-- OPEN-12: the support is the code of no legal view, for any viewer. -/
theorem not_reachable (m : Seat) : support.compile ∉ reachableSupports m := by
  have hdec : support.compile.decode = support :=
    (CellSys.decode_compile (Fintype.card_fin 3) feasible).trans red_support
  rw [mem_reachableSupports_iff_secondLead (w := 1) (by decide)
    (by rw [hdec]; rfl)]
  rintro ⟨δ, q, V, hV, hC, hN⟩
  rw [hdec] at hV hC hN
  set C := oneVoid (leadCap 1) support.pool δ q V with hCdef
  have hfib : ∀ B, C.IsWorld B ↔ support.IsWorld B := by
    refine (CellSys.fiber_eq_iff_totalNF_eq (Fintype.card_fin 3)).mpr ?_
    exact (if_pos hC).trans ((congrArg some hN).trans (if_pos feasible).symm)
  have hsub : ∀ i, ∀ d ∈ support.allowed i, d ∈ C.allowed i := by
    intro i d hd
    obtain ⟨j, hj⟩ := covered i d hd
    exact (((hfib _).mpr (isWorld_deals j)).1 i).1 hj
  have hdeny : ∀ j, six j ∉ C.allowed 1 := by
    intro j hmem
    obtain ⟨hcell, hdisj, hun, hin, hout, -⟩ := cross_spec j
    refine hout ((((hfib (cross j)).mp ⟨fun i => ⟨fun d hd => ?_,
      (hcell i).2⟩, hdisj, hun⟩).1 1).1 hin)
    rcases (hcell i).1 d hd with hd | ⟨rfl, rfl⟩
    · exact hsub i d hd
    · exact hmem
  have hallow : ∀ i, C.allowed i
      = if i ∈ V then support.pool \ δ.effSuit q else support.pool :=
    fun _ => rfl
  have hpool : ∀ i, ∀ d ∈ support.allowed i, d ∈ support.pool :=
    fun i d hd => (Finset.mem_sdiff.mp hd).1
  have h1 : (1 : Fin 3) ∈ V := by
    by_contra h
    refine hdeny 0 ?_
    rw [hallow, if_neg h]
    exact hpool 0 _ (cross_spec 0).2.2.2.2.2.1
  have hq : ∀ j, δ.effMem (six j) q := by
    intro j
    by_contra h
    refine hdeny j ?_
    rw [hallow, if_pos h1]
    exact Finset.mem_sdiff.mpr ⟨hpool 0 _ (cross_spec j).2.2.2.2.2.1,
      fun h' => h (Declaration.mem_effSuit.mp h')⟩
  have hout : ∀ i ∈ V, ∀ d ∈ support.allowed i, ¬ δ.effMem d q := by
    intro i hi d hd h
    have := hsub i d hd
    rw [hallow, if_pos hi] at this
    exact (Finset.mem_sdiff.mp this).2 (Declaration.mem_effSuit.mpr h)
  have hW := hV.resolve_left fun h => by simp [h] at h1
  have hVc : 2 ≤ Vᶜ.card := by
    refine (show 2 ≤ ({0, 2} : Finset (Fin 3)).card by decide).trans
      (Finset.card_le_card fun i hi => Finset.mem_compl.mpr fun hiV => ?_)
    rcases Finset.mem_insert.mp hi with rfl | hi
    · exact hout 0 hiV _ (cross_spec 0).2.2.2.2.2.1 (hq 0)
    · obtain rfl := Finset.mem_singleton.mp hi
      exact hout 2 hiV _ (cross_spec 0).2.2.2.2.2.2 (hq 0)
  obtain ⟨hqc, hr⟩ := hW.ruffed h1
  rcases no_ruff δ q hq (hout 1 h1) with h | h | h
  · exact hqc h
  · exact absurd (hVc.trans hW.supply) (not_le.mpr h)
  · exact hr.ne_empty h

end Unwon

/-- OPEN-12: some well-formed support has distinct seen tiles for all its
void contexts at once, and is reachable for no viewer. -/
theorem exists_distinctTricks_not_reachable :
    ∃ N : SupportNF (Fin 3) Domino, N.WellFormed
      ∧ (∀ m, ∃ k U δ M T, DistinctTricks m k U δ M T
        ∧ (voidCells k U δ M).compile = N)
      ∧ ∀ m, N ∉ reachableSupports m :=
  ⟨Unwon.support.compile,
    CellSys.wellFormed_compile (Fintype.card_fin 3) Unwon.feasible,
    fun m => ⟨_, _, _, _, _, Unwon.distinctTricks m, rfl⟩,
    Unwon.not_reachable⟩

end Texas42
