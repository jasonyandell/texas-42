/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SupportCeiling
import Texas42.TrickHistory

/-!
# Texas 42 — one tile cannot serve two tricks

OPEN-12, the negative half (wiki `reachability`). Every simple necessary
condition looks at one void context at a time: a seen tile that can lead
it, and enough seen tiles for the hidden seats that followed. Together they
are not sufficient. The support here has one completed trick; the left and
the partner have played to the next one. Under no-trump the right-hand seat
is void in sixes and the left-hand seat in fours. Each suit has two seen
tiles, as many as its trick needs, but `6:4` is counted for both: the seen
sixes are `6:6, 6:4` and the seen fours are `6:4, 4:4`. The two tricks need
four tiles and there are three.

`DoubleBooked.not_reachable` proves it for every contract, viewer, hand and
legal play.
-/

namespace Texas42

namespace DoubleBooked

open Domino

/-- The seen sixes and fours. -/
def seen : Finset Domino := {ofPips 6 6, ofPips 6 4, ofPips 4 4}

/-- The 16 unseen tiles: `0:0`, and every other tile with a four, a five or
a six. -/
def pool : Finset Domino :=
  insert (ofPips 0 0) ((incidence 4 ∪ incidence 5 ∪ incidence 6) \ seen)

/-- The left-hand seat holds no four, the right-hand seat no six; they have
played two tiles and one, the partner two. -/
def support : CellSys (Fin 3) Domino where
  pool := pool
  allowed := ![pool \ incidence 4, pool, pool \ incidence 6]
  cap := ![5, 5, 6]

/-- Tiles from a list of pip pairs. -/
def tiles (l : List (Pip × Pip)) : Finset Domino :=
  (l.map fun p => ofPips p.1 p.2).toFinset

/-- Four deals that together use everything the support permits. -/
def deals : Fin 4 → Fin 3 → Finset Domino
  | 0 => ![tiles [(6, 5), (6, 3), (6, 2), (6, 1), (6, 0)],
      tiles [(5, 4), (4, 3), (4, 2), (4, 1), (4, 0)],
      tiles [(5, 5), (5, 3), (5, 2), (5, 1), (5, 0), (0, 0)]]
  | 1 => ![tiles [(5, 5), (5, 3), (5, 2), (5, 1), (5, 0)],
      tiles [(6, 5), (6, 3), (6, 2), (6, 1), (6, 0)],
      tiles [(5, 4), (4, 3), (4, 2), (4, 1), (4, 0), (0, 0)]]
  | 2 => ![tiles [(6, 3), (6, 2), (6, 1), (6, 0), (0, 0)],
      tiles [(6, 5), (5, 5), (5, 3), (5, 2), (5, 1)],
      tiles [(5, 4), (4, 3), (4, 2), (4, 1), (4, 0), (5, 0)]]
  | 3 => ![tiles [(6, 5), (6, 2), (6, 1), (6, 0), (5, 3)],
      tiles [(6, 3), (5, 5), (5, 2), (5, 0), (0, 0)],
      tiles [(5, 4), (4, 3), (4, 2), (4, 1), (4, 0), (5, 1)]]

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

/-! ## Every condition that looks at one context at a time holds -/

/-- The no-trump record: right void in sixes, left void in fours. -/
def profile : OuterProfile :=
  (.notrump, ![5, 5, 6], pool, fun q =>
    if q = .natural 6 then {2} else if q = .natural 4 then {0} else ∅)

/-- The outer conditions hold: capacities, pool size, a seen lead for each
void context, and the schedule. -/
theorem profile_admissible : profile.Admissible := by
  decide +kernel

theorem profile_cells : profile.cells = support := by
  unfold OuterProfile.cells support
  congr 1
  · decide +kernel
  · decide +kernel

/-- The supply condition holds for each void context: two of its tiles are
seen, enough for both other hidden seats. -/
theorem profile_supplied : ∀ q ∈ profile.2.2.2.used,
    2 ≤ (profile.1.effSuit q \ pool).card := by
  decide +kernel

/-- What fails: four plays are needed from the two contexts together, and
only three of their tiles are seen. -/
theorem seen_union : (Declaration.notrump.effSuit (.natural 6)
    ∪ Declaration.notrump.effSuit (.natural 4)) \ pool = seen
      ∧ seen.card = 3 := by
  decide +kernel

/-! ## No legal play produces it -/

/-- Under any declaration, the seen tiles of a context with `6:5` are among
`6:6, 6:4`, or the context has another tile that the right may hold. -/
private theorem sixes_seen : ∀ (δ : Declaration) (q : Suit) (d : Domino),
    δ.effMem (ofPips 6 5) q → δ.effMem d q → d ∉ pool →
      (d = ofPips 6 6 ∨ d = ofPips 6 4)
        ∨ ∃ e ∈ pool \ incidence 6, δ.effMem e q := by
  decide +kernel

private theorem fours_seen : ∀ (δ : Declaration) (q : Suit) (d : Domino),
    δ.effMem (ofPips 5 4) q → δ.effMem d q → d ∉ pool →
      (d = ofPips 6 4 ∨ d = ofPips 4 4)
        ∨ ∃ e ∈ pool \ incidence 4, δ.effMem e q := by
  decide +kernel

/-- Two deals that break the support by one tile only: `6:5` on the right,
`5:4` on the left. -/
private def cross : Fin 2 → Fin 3 → Finset Domino
  | 0 => ![tiles [(6, 3), (6, 2), (6, 1), (6, 0), (0, 0)],
      tiles [(5, 4), (4, 3), (4, 2), (4, 1), (4, 0)],
      tiles [(6, 5), (5, 5), (5, 3), (5, 2), (5, 1), (5, 0)]]
  | 1 => ![tiles [(5, 4), (5, 3), (5, 2), (5, 1), (5, 0)],
      tiles [(6, 5), (6, 3), (6, 2), (6, 1), (6, 0)],
      tiles [(5, 5), (0, 0), (4, 3), (4, 2), (4, 1), (4, 0)]]

private theorem cross_spec : ∀ j : Fin 2,
    (∀ i, (∀ d ∈ cross j i, d ∈ support.allowed i
          ∨ (i = ![2, 0] j ∧ d = ![ofPips 6 5, ofPips 5 4] j))
        ∧ (cross j i).card = support.cap i)
      ∧ (∀ i i', i ≠ i' → Disjoint (cross j i) (cross j i'))
      ∧ Finset.univ.biUnion (cross j) = pool
      ∧ ![ofPips 6 5, ofPips 5 4] j ∈ cross j (![2, 0] j)
      ∧ ![ofPips 6 5, ofPips 5 4] j ∉ support.allowed (![2, 0] j) := by
  decide +kernel

/-- If the left followed, the partner has played and the right has not, the
viewer led. -/
private theorem viewer_led : ∀ (L m : Seat) (n : Fin 5),
    hiddenSeat m 0 ≠ L → (hiddenSeat m 0 - L).val < n.val →
      (hiddenSeat m 1 - L).val < n.val → ¬ (hiddenSeat m 2 - L).val < n.val →
        hiddenSeat m 1 ≠ L := by
  decide

private theorem mem_facts :
    ofPips 6 5 ∈ support.allowed 0 ∧ ofPips 6 5 ∈ support.allowed 1
      ∧ ofPips 5 4 ∈ support.allowed 1 ∧ ofPips 5 4 ∈ support.allowed 2
      ∧ ofPips 6 5 ∈ pool ∧ ofPips 5 4 ∈ pool := by
  decide +kernel

/-- OPEN-12, negative half: the support is the code of no legal view, for
any viewer. -/
theorem not_reachable (m : Seat) : support.compile ∉ reachableSupports m := by
  rintro ⟨h, hcode⟩
  have hfib : ∀ B, h.cells.IsWorld B ↔ support.IsWorld B := by
    refine (CellSys.fiber_eq_iff_totalNF_eq (Fintype.card_fin 3)).mpr ?_
    rw [h.totalNF_eq, hcode]
    exact (if_pos feasible).symm
  obtain ⟨hpool, hcap⟩ := CellSys.pool_cap_eq_of_fiber_eq h.feasible hfib
  have hsub : ∀ i, ∀ d ∈ support.allowed i, d ∈ h.cells.allowed i := by
    intro i d hd
    obtain ⟨j, hj⟩ := covered i d hd
    exact (((hfib _).mpr (isWorld_deals j)).1 i).1 hj
  -- each of the two denied tiles is denied by a recorded void
  have hdeny : ∀ j : Fin 2,
      ![ofPips 6 5, ofPips 5 4] j ∉ h.cells.allowed (![2, 0] j) := by
    intro j hmem
    obtain ⟨hcell, hdisj, hun, hin, hout⟩ := cross_spec j
    refine hout ((((hfib (cross j)).mp ⟨fun i => ⟨fun d hd => ?_, ?_⟩, hdisj,
      hun.trans hpool.symm⟩).1 _).1 hin)
    · rcases (hcell i).1 d hd with hd | ⟨rfl, rfl⟩
      · exact hsub i d hd
      · exact hmem
    · rw [hcap]
      exact (hcell i).2
  set P := h.state with hP
  have hallow : ∀ i d, d ∈ h.cells.allowed i ↔ d ∈ pool
      ∧ ∀ q ∈ P.voids (hiddenSeat m i), ¬ P.declaration.effMem d q := by
    intro i d
    have : h.cells.allowed i = h.ctx.allowed P (hiddenSeat m i) :=
      h.ctx.hiddenSys_allowed P i
    have hp : h.ctx.pool P = pool := hpool
    rw [this, ViewerCtx.allowed, hp, Finset.mem_sdiff, Finset.mem_biUnion]
    simp only [Declaration.mem_effSuit, not_exists, not_and]
  have hvoid : ∀ i q d, q ∈ P.voids (hiddenSeat m i) →
      d ∈ support.allowed i → ¬ P.declaration.effMem d q :=
    fun i q d hq hd => ((hallow i d).mp (hsub i d hd)).2 q hq
  obtain ⟨m0, m1, m1', m2, u6, u5⟩ := mem_facts
  obtain ⟨q, hq, hq6⟩ : ∃ q ∈ P.voids (hiddenSeat m 2),
      P.declaration.effMem (ofPips 6 5) q := by
    by_contra! hno
    exact hdeny 0 ((hallow 2 _).mpr ⟨u6, hno⟩)
  obtain ⟨r, hr, hr5⟩ : ∃ r ∈ P.voids (hiddenSeat m 0),
      P.declaration.effMem (ofPips 5 4) r := by
    by_contra! hno
    exact hdeny 1 ((hallow 0 _).mpr ⟨u5, hno⟩)
  have hqs := fun d hd hdU => (sixes_seen P.declaration q d hq6 hd
    hdU).resolve_right fun ⟨e, he, heq⟩ => hvoid 2 q e hq he heq
  have hrs := fun d hd hdU => (fours_seen P.declaration r d hr5 hd
    hdU).resolve_right fun ⟨e, he, heq⟩ => hvoid 0 r e hr he heq
  have hqr : q ≠ r := fun e => hvoid 2 q _ hq m2 (e ▸ hr5)
  -- the plays behind the record
  have hcard : ∀ i, 7 - (P.played (hiddenSeat m i)).card = support.cap i := by
    intro i
    rw [← hcap]
    exact (h.ctx.hiddenSys_cap P i).symm
  have c0 : 7 - (P.played (hiddenSeat m 0)).card = 5 := hcard 0
  have c1 : 7 - (P.played (hiddenSeat m 1)).card = 5 := hcard 1
  have c2 : 7 - (P.played (hiddenSeat m 2)).card = 6 := hcard 2
  have hout : ∀ s, ∀ d ∈ P.played s, d ∉ pool := fun s d hd => by
    rw [show pool = h.cells.pool from hpool.symm]
    exact h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  obtain ⟨Ts, H⟩ : ∃ Ts, P.History Ts := h.reachable.exists_history
  -- the right-hand seat has played once, to `A`, where `q` was led
  obtain ⟨A, hA, p, x, hp, rfl, hx, -⟩ := (H.voids _ _).mp hq
  have honly : ∀ T ∈ P.trick :: Ts, T ≠ A →
      T = P.trick ∧ ∀ d, (hiddenSeat m 2, d) ∉ T := by
    intro T hT hne
    have hno : ∀ d, (hiddenSeat m 2, d) ∉ T := fun d hd =>
      hne (H.trick_unique hT hA hd hx (by omega))
    refine ⟨(List.mem_cons.mp hT).resolve_right fun hT => ?_, hno⟩
    obtain ⟨d, hd⟩ := H.exists_mem_full hT (hiddenSeat m 2)
    exact hno d hd
  -- the left was found void in `r` in another trick, `C`
  obtain ⟨C, hC, p', y, hp', rfl, hy, hyr⟩ := (H.voids _ _).mp hr
  have hCA : C ≠ A := by
    rintro rfl
    exact hqr (by rw [Option.some.inj (hp.symm.trans hp')])
  obtain ⟨rfl, hC2⟩ := honly C hC hCA
  -- both other hidden seats played to both
  have hboth : ∀ s, 7 - (P.played s).card = 5 →
      (∃ d, (s, d) ∈ A) ∧ ∃ d, (s, d) ∈ P.trick := by
    intro s hs
    obtain ⟨d, hd, e, he, hde⟩ := Finset.one_lt_card.mp
      (show 1 < (P.played s).card by omega)
    obtain ⟨T, hT, hdT⟩ := (H.played s d).mp hd
    obtain ⟨T', hT', heT'⟩ := (H.played s e).mp he
    by_cases h1 : T = A <;> by_cases h2 : T' = A
    · obtain ⟨L, hL⟩ := H.inTurn hA
      exact absurd (hL.unique (h1 ▸ hdT) (h2 ▸ heT')) hde
    · exact ⟨⟨d, h1 ▸ hdT⟩, e, (honly T' hT' h2).1 ▸ heT'⟩
    · exact ⟨⟨e, h2 ▸ heT'⟩, d, (honly T hT h1).1 ▸ hdT⟩
    · exact absurd (H.turn.unique ((honly T hT h1).1 ▸ hdT)
        ((honly T' hT' h2).1 ▸ heT')) hde
  obtain ⟨⟨a0, ha0⟩, -⟩ := hboth _ c0
  obtain ⟨⟨a1, ha1⟩, b1, hb1⟩ := hboth _ c1
  -- in `A` they followed, with `6:6` and `6:4`
  have e0 := H.follows hA hp ha0 fun hv => hvoid 0 _ _ hv m0 hq6
  have e1 := H.follows hA hp ha1 fun hv => hvoid 1 _ _ hv m1 hq6
  have hne : a0 ≠ a1 := by
    rintro rfl
    exact absurd (hiddenSeat_injective m _ _ (H.tile_unique hA hA ha0 ha1).1)
      (by decide)
  have h64 : ∃ s, (s, ofPips 6 4) ∈ A := by
    rcases hqs a0 e0 (hout _ _ (H.mem_played hA ha0)) with rfl | rfl
    · rcases hqs a1 e1 (hout _ _ (H.mem_played hA ha1)) with rfl | rfl
      · exact absurd rfl hne
      · exact ⟨_, ha1⟩
    · exact ⟨_, ha0⟩
  obtain ⟨s, hs⟩ := h64
  have hfree : ∀ t, (t, ofPips 6 4) ∉ P.trick := fun t ht =>
    hCA (H.tile_unique hC hA ht hs).2
  -- in the current trick the viewer led and the partner followed
  have hhead : (p'.1, p'.2) ∈ P.trick := List.mem_of_mem_head? hp'
  have hL : p'.1 = P.leader := H.turn.head_fst hp'
  have hne0 : hiddenSeat m 0 ≠ P.leader := by
    intro he
    rw [H.turn.unique hy (by rw [he, ← hL]; exact hhead)] at hyr
    exact hyr (P.declaration.effMem_ledSuit _)
  have hne1 := viewer_led P.leader m ⟨P.trick.length, by have := H.len; omega⟩
    hne0 ((H.turn.exists_mem_iff _).mp ⟨_, hy⟩)
    ((H.turn.exists_mem_iff _).mp ⟨_, hb1⟩)
    fun hlt => (H.turn.exists_mem_iff _).mpr hlt |>.elim hC2
  have f1 := H.follows hC hp' hb1 fun hv => hvoid 1 _ _ hv m1' hr5
  -- so both played `4:4`
  have g1 := (hrs b1 f1 (hout _ _ (H.mem_played hC hb1))).resolve_left
    fun e => hfree _ (e ▸ hb1)
  have g2 := (hrs p'.2 (P.declaration.effMem_ledSuit _)
    (hout _ _ (H.mem_played hC hhead))).resolve_left
      fun e => hfree _ (e ▸ hhead)
  rw [g2] at hhead
  rw [g1] at hb1
  exact hne1 ((H.tile_unique hC hC hb1 hhead).1.trans hL)

end DoubleBooked

/-- OPEN-12, negative half: some well-formed support meets every necessary
condition that looks at one void context at a time, and is reachable for no
viewer. -/
theorem exists_admissible_not_reachable :
    ∃ N : SupportNF (Fin 3) Domino, N.WellFormed
      ∧ (∃ p : OuterProfile, p.Admissible ∧ p.code = N
        ∧ ∀ q ∈ p.2.2.2.used, 2 ≤ (p.1.effSuit q \ p.2.2.1).card)
      ∧ ∀ m, N ∉ reachableSupports m :=
  ⟨DoubleBooked.support.compile,
    CellSys.wellFormed_compile (Fintype.card_fin 3) DoubleBooked.feasible,
    ⟨DoubleBooked.profile, DoubleBooked.profile_admissible,
      congrArg CellSys.compile DoubleBooked.profile_cells,
      DoubleBooked.profile_supplied⟩,
    DoubleBooked.not_reachable⟩

end Texas42
