/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.OpeningSupports
import Texas42.ProseRules

/-!
# Texas 42 — a short test when a hidden seat has led the second trick

OPEN-12 (wiki `reachability`). One trick is complete and only the partner,
or only the right-hand seat, has played to the next: capacities `(6,5,6)`
and `(6,6,5)`. That seat, `w`, leads, so it won the first trick, and all
voids come from the first trick. A support is reachable exactly when it is
the normal form of one void context `q`, denied to the seats of `V`, where
`V` is empty or

* a tile that leads `q` has been seen, and as many tiles of `q` as there are
  hidden seats outside `V` (`Matched`: distinct seen tiles for all plays);
* `w` can have won (`Won`): if `w` is void in `q`, it trumped, so `q` is not
  the trump suit and a trump has been seen; if not, and `q` is not the trump
  suit, the seats of `V` played neither `q` nor a trump, so that many other
  tiles have been seen.

`mem_reachableSupports_iff_secondLead` proves it for every viewer. The first
two conditions do not suffice: `Texas42.UnwonTrick` has a support that is
`Matched` and not reachable, since no seen tile could have won the trick.
-/

namespace Texas42

/-- Distinct seen tiles for the plays of one trick led in `q`: a lead, and a
tile of `q` for each hidden seat outside `V`. -/
structure Matched (U : Finset Domino) (δ : Declaration) (q : Suit)
    (V : Finset (Fin 3)) : Prop where
  /-- Some seen tile leads `q`. -/
  lead : (δ.leadFiber q \ U).Nonempty
  /-- One seen tile of `q` for each hidden seat that followed. -/
  supply : Vᶜ.card ≤ (δ.effSuit q \ U).card

/-- Hidden seat `w` can have won a trick led in `q`, in which just the
hidden seats of `V` did not follow. -/
structure Won (U : Finset Domino) (δ : Declaration) (q : Suit)
    (V : Finset (Fin 3)) (w : Fin 3) : Prop extends Matched U δ q V where
  /-- A winner that did not follow played a trump. -/
  ruffed : w ∈ V → q ≠ .called ∧ (δ.effSuit .called \ U).Nonempty
  /-- A winner that followed was not trumped. -/
  unbeaten : w ∉ V → q ≠ .called →
    V.card ≤ ((Uᶜ \ δ.effSuit q) \ δ.effSuit .called).card

/-- The capacities after one trick and a lead by hidden seat `w`. -/
def leadCap (w i : Fin 3) : ℕ := if i = w then 5 else 6

/-- The test, for a second trick led by hidden seat `w`. It reads only the
support. -/
def SupportNF.SecondLead (N : SupportNF (Fin 3) Domino) (w : Fin 3) : Prop :=
  ∃ δ q V, (V = ∅ ∨ Won N.decode.pool δ q V w)
    ∧ (oneVoid (leadCap w) N.decode.pool δ q V).Feasible
    ∧ (oneVoid (leadCap w) N.decode.pool δ q V).compile = N

/-! ## Trick keys -/

/-- The winner of a trick played a tile with the greatest key. -/
theorem trickWinner_max {δ : Declaration} {T : List (Seat × Domino)}
    {p : Seat × Domino} (hp : T.head? = some p) :
    ∃ d, (PlayState.trickWinner δ T, d) ∈ T
      ∧ ∀ x ∈ T, δ.key (δ.ledSuit p.2) x.2 ≤ δ.key (δ.ledSuit p.2) d := by
  obtain ⟨T', rfl⟩ : ∃ T', T = p :: T' := by
    rcases T with - | ⟨p', T'⟩
    · cases hp
    · exact ⟨T', by rw [Option.some.inj hp]⟩
  obtain ⟨hm, hle⟩ := Prose.foldl_key_max δ (δ.ledSuit p.2) (p :: T') p
  refine ⟨_, ?_, fun x hx => hle x (List.mem_cons_of_mem _ hx)⟩
  rcases List.mem_cons.mp hm with h | h
  · exact (congrArg (· ∈ p :: T') h).mpr List.mem_cons_self
  · exact h

theorem tier_two {δ : Declaration} {q : Suit} {d : Domino}
    (h : δ.effMem d .called) : δ.tier q d = 2 := if_pos h

theorem tier_one {δ : Declaration} {q : Suit} {d : Domino}
    (h : ¬ δ.effMem d .called) (hq : δ.effMem d q) : δ.tier q d = 1 :=
  (if_neg h).trans (if_pos hq)

theorem tier_zero {δ : Declaration} {q : Suit} {d : Domino}
    (h : ¬ δ.effMem d .called) (hq : ¬ δ.effMem d q) : δ.tier q d = 0 :=
  (if_neg h).trans (if_neg hq)

theorem tier_le {δ : Declaration} {q : Suit} {d e : Domino}
    (h : δ.key q d ≤ δ.key q e) : δ.tier q d ≤ δ.tier q e := by
  rcases Prod.Lex.le_iff.mp h with h | h
  · exact h.le
  · exact h.1.le

theorem key_lt {δ : Declaration} {q : Suit} {d e : Domino}
    (h : δ.tier q d < δ.tier q e) : δ.key q d < δ.key q e :=
  Prod.Lex.lt_iff.mpr (Or.inl h)

/-- A tile that counts and has the greatest key of a set beats the rest. -/
theorem exists_top {δ : Declaration} {q : Suit} {S : Finset Domino}
    {c : Domino} (hc : c ∈ S) (h0 : 0 < δ.tier q c) :
    ∃ x ∈ S, δ.tier q c ≤ δ.tier q x
      ∧ ∀ e ∈ S, e ≠ x → δ.key q e < δ.key q x := by
  obtain ⟨x, hx, hmax⟩ := S.exists_max_image (δ.key q) ⟨c, hc⟩
  have h1 := tier_le (hmax c hc)
  exact ⟨x, hx, h1, fun e he hne => lt_of_le_of_ne (hmax e he) fun h =>
    hne (Declaration.eq_of_key_eq (d₁ := x) (by omega) h.symm).symm⟩

theorem not_called : ∀ (δ : Declaration) (q : Suit) (d : Domino),
    q ≠ .called → δ.effMem d q → ¬ δ.effMem d .called := by
  decide +kernel

/-! ## Necessity -/

private theorem leader_eq : ∀ (L m : Seat) (n : Fin 5) (w : Fin 3), w ≠ 0 →
    (hiddenSeat m w - L).val < n.val →
      (∀ i ≠ w, ¬ (hiddenSeat m i - L).val < n.val) → L = hiddenSeat m w := by
  decide

/-- With capacities `leadCap w` one trick `A` is complete, and `w` is the
only hidden seat that has played to the next. -/
theorem LegalView.exists_first_trick {m : Seat} (h : LegalView m) {w : Fin 3}
    (hk : h.cells.cap = leadCap w) :
    ∃ A y, h.state.History [A] ∧ (hiddenSeat m w, y) ∈ h.state.trick
      ∧ ∀ i ≠ w, ∀ x, (hiddenSeat m i, x) ∉ h.state.trick := by
  set P := h.state with hP
  have hcap : ∀ i, leadCap w i = 7 - (P.played (hiddenSeat m i)).card :=
    fun i => hk ▸ h.ctx.hiddenSys_cap P i
  have cw : (P.played (hiddenSeat m w)).card = 2 := by
    have := hcap w
    simp only [leadCap, if_true] at this
    omega
  have c1 : ∀ i ≠ w, (P.played (hiddenSeat m i)).card = 1 := fun i hi => by
    have := hcap i
    simp only [leadCap, if_neg hi] at this
    omega
  obtain ⟨Ts, H⟩ : ∃ Ts, P.History Ts := h.reachable.exists_history
  obtain ⟨d, hd, e, he, hde⟩ := Finset.one_lt_card.mp
    (show 1 < (P.played (hiddenSeat m w)).card by omega)
  obtain ⟨T, hT, hdT⟩ := (H.played _ d).mp hd
  obtain ⟨T', hT', heT'⟩ := (H.played _ e).mp he
  have hTT : T ≠ T' := by
    rintro rfl
    obtain ⟨L, hL⟩ := H.inTurn hT
    exact hde (hL.unique hdT heT')
  obtain ⟨u, huw⟩ : ∃ u : Fin 3, u ≠ w := exists_ne w
  have hsame : ∀ B ∈ Ts, ∀ C ∈ P.trick :: Ts, ∀ i ≠ w, ∀ x,
      (hiddenSeat m i, x) ∈ C → C = B := by
    intro B hB C hC i hi x hx
    obtain ⟨y, hy⟩ := H.exists_mem_full hB (hiddenSeat m i)
    exact H.trick_unique hC (List.mem_cons_of_mem _ hB) hx hy (c1 i hi).le
  have hfull : ∀ B ∈ Ts, ∀ C ∈ Ts, B = C := by
    intro B hB C hC
    obtain ⟨y, hy⟩ := H.exists_mem_full hB (hiddenSeat m u)
    exact hsame C hC B (List.mem_cons_of_mem _ hB) u huw y hy
  obtain ⟨A, hA, y, hy⟩ : ∃ A ∈ Ts, ∃ x, (hiddenSeat m w, x) ∈ P.trick := by
    rcases List.mem_cons.mp hT with rfl | hT
    · exact ⟨T', (List.mem_cons.mp hT').resolve_left (Ne.symm hTT), d, hdT⟩
    · rcases List.mem_cons.mp hT' with rfl | hT'
      · exact ⟨T, hT, e, heT'⟩
      · exact absurd (hfull _ hT _ hT') hTT
  have hPA : P.trick ≠ A := by
    intro hh
    have h4 := (H.full A hA).1
    have := H.len
    rw [← hh] at h4
    omega
  have hTs : Ts = [A] := by
    obtain ⟨x, hx⟩ := H.exists_mem_full hA (hiddenSeat m w)
    have hn := H.nodup
    rcases Ts with - | ⟨B, _ | ⟨C, R⟩⟩
    · cases hA
    · rw [List.mem_singleton.mp hA]
    · obtain rfl : A = B := hfull _ hA _ List.mem_cons_self
      obtain rfl : A = C :=
        hfull _ hA _ (List.mem_cons_of_mem _ List.mem_cons_self)
      simp only [List.flatten_cons, List.map_append] at hn
      have h2 := (List.nodup_append.mp (List.nodup_append.mp hn).2.1).2.2
      exact absurd rfl (h2 x (List.mem_map.mpr ⟨_, hx, rfl⟩) x
        (List.mem_append_left _ (List.mem_map.mpr ⟨_, hx, rfl⟩)))
  exact ⟨A, y, hTs ▸ H, hy, fun i hi x hx =>
    hPA (hsame A hA _ List.mem_cons_self i hi x hx)⟩

/-- If hidden seat `w` has led the second trick, the first trick holds all
that the hidden seats have shown. For the partner and for the right the
capacities say that `w` has led. -/
theorem LegalView.exists_won {m : Seat} (h : LegalView m) {w : Fin 3}
    (hk : h.cells.cap = leadCap w)
    (hw : w ≠ 0 ∨ h.state.leader = hiddenSeat m w) :
    ∃ δ q V, (V = ∅ ∨ Won h.cells.pool δ q V w)
      ∧ h.cells = oneVoid (leadCap w) h.cells.pool δ q V := by
  obtain ⟨A, x2, H, hx2, hcur⟩ := h.exists_first_trick hk
  set P := h.state with hP
  have hout : ∀ s, ∀ d ∈ P.played s, d ∉ h.cells.pool := fun s d hd =>
    h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  have hallow : ∀ i, h.cells.allowed i = h.cells.pool
      \ (P.voids (hiddenSeat m i)).biUnion P.declaration.effSuit :=
    fun i => h.ctx.hiddenSys_allowed P i
  have hA : A ∈ [A] := List.mem_cons_self
  have hAt : A ∈ P.trick :: [A] := List.mem_cons_of_mem _ hA
  have hlead : P.leader = hiddenSeat m w := hw.elim (fun hw =>
    leader_eq P.leader m ⟨P.trick.length, by have := H.len; omega⟩ w hw
      ((H.turn.exists_mem_iff _).mp ⟨_, hx2⟩) fun i hi hlt =>
        ((H.turn.exists_mem_iff _).mpr hlt).elim (hcur i hi)) id
  -- so `w` won `A`
  have hwon : PlayState.trickWinner P.declaration A = hiddenSeat m w :=
    H.won.1.trans hlead
  obtain ⟨p, hp⟩ : ∃ p, A.head? = some p := by
    have h4 := (H.full A hA).1
    rcases hA' : A with - | ⟨p, A''⟩
    · rw [hA'] at h4
      cases h4
    · exact ⟨p, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = P.declaration.ledSuit p.2 := ⟨_, rfl⟩
  have hpA : (p.1, p.2) ∈ A := List.mem_of_mem_head? hp
  have hpq : P.declaration.effMem p.2 q :=
    hq ▸ P.declaration.effMem_ledSuit p.2
  -- every void was shown in `A`
  have hvoid : ∀ i, ∀ r ∈ P.voids (hiddenSeat m i), r = q
      ∧ ∃ d, (hiddenSeat m i, d) ∈ A ∧ ¬ P.declaration.effMem d q := by
    intro i r hr
    obtain ⟨C, hC, p', d, hp', rfl, hd, hne⟩ := (H.voids _ _).mp hr
    obtain rfl : C = A := by
      rcases List.mem_cons.mp hC with rfl | hC
      · by_cases hi : i = w
        · rw [hi] at hd
          exfalso
          have h1 : p'.1 = P.leader := H.turn.head_fst hp'
          have h2 : (p'.1, p'.2) ∈ P.trick := List.mem_of_mem_head? hp'
          rw [h1, hlead] at h2
          rw [H.turn.unique hd h2] at hne
          exact hne (P.declaration.effMem_ledSuit _)
        · exact absurd hd (hcur i hi d)
      · exact List.mem_singleton.mp hC
    obtain rfl : p = p' := Option.some.inj (hp.symm.trans hp')
    exact ⟨hq.symm, d, hd, hq ▸ hne⟩
  let V : Finset (Fin 3) :=
    Finset.univ.filter fun i => q ∈ P.voids (hiddenSeat m i)
  have hV : ∀ i, i ∈ V ↔ q ∈ P.voids (hiddenSeat m i) := fun i => by simp [V]
  -- the tiles played to `A`
  obtain ⟨a, ha⟩ : ∃ a : Fin 3 → Domino, ∀ i, (hiddenSeat m i, a i) ∈ A :=
    ⟨fun i => (H.exists_mem_full hA (hiddenSeat m i)).choose,
      fun i => (H.exists_mem_full hA (hiddenSeat m i)).choose_spec⟩
  have hinj : Function.Injective a := fun i j hij =>
    hiddenSeat_injective m _ _ (H.tile_unique hAt hAt (ha i) (hij ▸ ha j)).1
  have hseen : ∀ i, a i ∉ h.cells.pool := fun i =>
    hout _ _ (H.mem_played hAt (ha i))
  have hfol : ∀ i, P.declaration.effMem (a i) q ↔ i ∉ V := by
    intro i
    rw [hV]
    constructor
    · intro he hv
      obtain ⟨-, d, hd, hne⟩ := hvoid i q hv
      obtain ⟨L, hL⟩ := H.inTurn hAt
      exact hne (hL.unique hd (ha i) ▸ he)
    · intro hv
      rw [hq]
      exact H.follows hAt hp (ha i) (hq ▸ hv)
  have hbeat : ∀ i, P.declaration.key q (a i) ≤ P.declaration.key q (a w)
      ∧ P.declaration.key q p.2 ≤ P.declaration.key q (a w) := by
    intro i
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := P.declaration) hp
    rw [hwon] at hd
    obtain ⟨L, hL⟩ := H.inTurn hAt
    rw [hL.unique hd (ha w), ← hq] at hmax
    exact ⟨hmax _ (ha i), hmax _ hpA⟩
  refine ⟨P.declaration, q, V, Or.inr ⟨⟨⟨p.2, ?_⟩, ?_⟩, fun hwV => ?_,
    fun hwV hqc => ?_⟩, ?_⟩
  · exact Finset.mem_sdiff.mpr ⟨Declaration.mem_leadFiber.mpr hq.symm,
      hout _ _ (H.mem_played hAt hpA)⟩
  · refine Finset.card_le_card_of_injOn a (fun i hi => ?_) hinj.injOn
    exact Finset.mem_coe.mpr (Finset.mem_sdiff.mpr
      ⟨Declaration.mem_effSuit.mpr ((hfol i).mpr
        (Finset.mem_compl.mp (Finset.mem_coe.mp hi))), hseen i⟩)
  · have hwq : ¬ P.declaration.effMem (a w) q := fun h => (hfol w).mp h hwV
    have hcal : P.declaration.effMem (a w) .called := by
      by_contra hc
      have h1 := tier_le (hbeat w).2
      rw [tier_zero hc hwq, hq] at h1
      have := P.declaration.tier_ledSuit_pos p.2
      omega
    exact ⟨fun h => hwq (h ▸ hcal), a w, Finset.mem_sdiff.mpr
      ⟨Declaration.mem_effSuit.mpr hcal, hseen w⟩⟩
  · refine Finset.card_le_card_of_injOn a (fun i hi => ?_) hinj.injOn
    have hi := Finset.mem_coe.mp hi
    have hiq : ¬ P.declaration.effMem (a i) q := fun h => (hfol i).mp h hi
    have hwq := (hfol w).mpr hwV
    refine Finset.mem_coe.mpr (Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr
      ⟨Finset.mem_compl.mpr (hseen i),
        fun h => hiq (Declaration.mem_effSuit.mp h)⟩, fun h => ?_⟩)
    have h1 := tier_le (hbeat i).1
    rw [tier_two (Declaration.mem_effSuit.mp h),
      tier_one (not_called _ _ _ hqc hwq) hwq] at h1
    omega
  · refine CellSys.cellSys_ext rfl (funext fun i => ?_) hk
    rw [hallow]
    simp only [oneVoid]
    split_ifs with hi
    · have : P.voids (hiddenSeat m i) = {q} :=
        Finset.eq_singleton_iff_unique_mem.mpr
          ⟨(hV i).mp hi, fun r hr => (hvoid i r hr).1⟩
      rw [this, Finset.singleton_biUnion]
    · have : P.voids (hiddenSeat m i) = ∅ :=
        Finset.eq_empty_of_forall_notMem fun r hr =>
          hi ((hV i).mpr ((hvoid i r hr).1 ▸ hr))
      rw [this, Finset.biUnion_empty, Finset.sdiff_empty]

/-! ## Sufficiency: a trick and a lead with given tiles -/

theorem turn_of_sub : ∀ L s : Seat, L.after (s - L).val = s := by
  decide

theorem mem_plays {L : Seat} {a : Seat → Domino} {p : Seat × Domino} :
    p ∈ (List.range 4).map (fun j => (L.after j, a (L.after j)))
      ↔ p.2 = a p.1 := by
  rw [List.mem_map]
  constructor
  · rintro ⟨j, -, rfl⟩
    rfl
  · intro hp
    refine ⟨(p.1 - L).val, List.mem_range.mpr (p.1 - L).isLt, ?_⟩
    rw [turn_of_sub, ← hp]

/-- Seat `s` plays `a s` to the first trick, hidden seat `w` wins it and
leads `y`: the support is reachable. -/
private theorem compile_mem_of_lead {w : Fin 3} {U : Finset Domino}
    {δ : Declaration} {q : Suit} {V : Finset (Fin 3)}
    (hC : (oneVoid (leadCap w) U δ q V).Feasible) (ℓ : Seat)
    (a : Seat → Domino) (y : Domino) (ha : ∀ s, a s ∉ U) (hy : y ∉ U)
    (hinj : Function.Injective a) (hay : ∀ s, a s ≠ y)
    (hlead : δ.ledSuit (a ℓ) = q)
    (hfol : ∀ i : Fin 3, δ.effMem (a i.succ) q ↔ i ∉ V)
    (hyq : w ∈ V → ¬ δ.effMem y q)
    (h0 : δ.effMem (a 0) q ∨ ∀ e ∉ U, δ.effMem e q → ∃ i : Fin 3, e = a i.succ
      ∨ e = y)
    (hwin : ∀ s, s ≠ w.succ → δ.key q (a s) < δ.key q (a w.succ)) :
    (oneVoid (leadCap w) U δ q V).compile ∈ reachableSupports 0 := by
  obtain ⟨B, hB⟩ := hC
  let g : Fin 3 → Finset Domino := fun i =>
    if i = w then {y, a i.succ} else {a i.succ}
  have hg : ∀ i d, d ∈ g i ↔ d = a i.succ ∨ (i = w ∧ d = y) := by
    intro i d
    simp only [g]
    split_ifs with h
    · simp [h, or_comm]
    · simp [h]
  have hgk : ∀ i, (g i).card + leadCap w i = 7 := by
    intro i
    simp only [g, leadCap]
    split_ifs with h
    · rw [Finset.card_pair (hay _).symm]
    · rw [Finset.card_singleton]
  have hgd : ∀ i j, i ≠ j → Disjoint (g i) (g j) := by
    refine fun i j hij => Finset.disjoint_left.mpr fun d hd hd' => hij ?_
    rcases (hg i d).mp hd with rfl | ⟨rfl, rfl⟩
    · rcases (hg j _).mp hd' with he | ⟨-, he⟩
      · exact Fin.succ_injective _ (hinj he)
      · exact absurd he (hay _)
    · rcases (hg j _).mp hd' with he | ⟨rfl, -⟩
      · exact absurd he.symm (hay _)
      · rfl
  have hgU : Finset.univ.biUnion g ⊆ Uᶜ := by
    intro d hd
    obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hd
    rcases (hg i d).mp hi with rfl | ⟨-, rfl⟩
    · exact Finset.mem_compl.mpr (ha _)
    · exact Finset.mem_compl.mpr hy
  let H := Uᶜ \ Finset.univ.biUnion g
  have hmemH : ∀ e, e ∈ H ↔ e ∉ U ∧ ∀ i, e ∉ g i := by
    intro e
    simp [H]
  obtain ⟨ω, hω, hωg⟩ := exists_deal_of_played hB hgk hgd hgU
  let K : Contract := ⟨ℓ, .point, 30, δ⟩
  obtain ⟨ds, hds, hpl, hvo, -, h4⟩ := play_one ω K a 4 le_rfl (by
    intro s _
    change a s ∈ _ ∧ (δ.effMem (a s) (δ.ledSuit (a ℓ))
      ∨ ∀ e ∈ _, ¬ δ.effMem e (δ.ledSuit (a ℓ)))
    rw [hlead]
    induction s using Fin.cases with
    | zero =>
        rw [hω]
        refine ⟨(hmemH _).mpr ⟨ha _, fun i hi => ?_⟩,
          h0.imp_right fun h e he heq => ?_⟩
        · rcases (hg i _).mp hi with h | ⟨-, h⟩
          · exact Fin.succ_ne_zero i (hinj h).symm
          · exact hay _ h
        · obtain ⟨heU, heg⟩ := (hmemH e).mp he
          obtain ⟨i, rfl | rfl⟩ := h e heU heq
          · exact heg i ((hg i _).mpr (Or.inl rfl))
          · exact heg w ((hg w _).mpr (Or.inr ⟨rfl, rfl⟩))
    | succ i =>
        rw [hωg]
        refine ⟨Finset.mem_union_left _ ((hg i _).mpr (Or.inl rfl)), ?_⟩
        by_cases hiV : i ∈ V
        · right
          intro e he
          rcases Finset.mem_union.mp he with he | he
          · rcases (hg i e).mp he with rfl | ⟨rfl, rfl⟩
            · exact fun h => (hfol i).mp h hiV
            · exact hyq hiV
          · have := (hB.1 i).1 he
            simp only [oneVoid, if_pos hiV, Finset.mem_sdiff,
              Declaration.mem_effSuit] at this
            exact this.2
        · exact Or.inl ((hfol i).mpr hiV))
  obtain ⟨htr, hld⟩ := h4 rfl
  set P := PubState.replay K ds with hP
  have hC := Coheres.replay ω K hds
  set X := (PlayState.init ω K).replayFrom ds with hX
  have hwin' : P.leader = w.succ := by
    rw [hld]
    have hhd : ((List.range 4).map fun j => (ℓ.after j, a (ℓ.after j))).head?
        = some (ℓ, a ℓ) := by
      have : ℓ.after 0 = ℓ := add_zero ℓ
      simp [List.range_succ_eq_map, this]
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := δ) hhd
    have hd : d = a _ := mem_plays.mp hd
    by_contra hne
    have := hmax (w.succ, a w.succ) (mem_plays.mpr rfl)
    simp only [hlead] at this
    rw [hd] at this
    exact absurd (hwin _ hne) (not_lt.mpr this)
  have hact : P.actor = w.succ := by
    unfold PubState.actor
    rw [hwin', htr]
    exact add_zero _
  have hylegal : y ∈ X.legalSet := by
    rw [X.legalSet_lead (hC.trick.symm.trans htr), hC.hands, ← hC.actor, hact]
    refine Finset.mem_sdiff.mpr ⟨?_, ?_⟩
    · rw [hωg]
      exact Finset.mem_union_left _ ((hg w y).mpr (Or.inr ⟨rfl, rfl⟩))
    · change y ∉ P.played _
      rw [hpl, if_pos (Fin.isLt _), Finset.mem_singleton]
      exact (hay _).symm
  rw [oneVoid_eq_voidCells]
  refine compile_mem_of_record (K := K) (ds := ds ++ [y]) (g := g) hω
    ((PlayState.legalFrom_append _ _ _).mpr ⟨hds, hylegal, trivial⟩) rfl
    (fun i => ?_) (fun i => ?_) (Finset.sdiff_union_of_subset hgU) hgk
  · rw [PubState.replay_snoc, PubState.step_played]
    change Function.update P.played P.actor (insert _ (P.played P.actor)) _ = _
    rw [hact]
    by_cases hi : i = w
    · subst hi
      rw [Function.update_self, hpl, if_pos (Fin.isLt _)]
      exact (if_pos rfl).symm
    · rw [Function.update_of_ne fun h => hi (Fin.succ_injective _ h), hpl,
        if_pos (Fin.isLt _)]
      exact (if_neg hi).symm
  · rw [PubState.replay_snoc, PubState.step_voids]
    change P.voidsAfter _ _ = _
    rw [P.voidsAfter_lead _ (by rw [htr]; rfl), hvo]
    change (if _ ∧ ¬ δ.effMem _ (δ.ledSuit (a ℓ))
      then {δ.ledSuit (a ℓ)} else ∅) = _
    rw [hlead]
    simp only [hfol i, Fin.isLt, true_and, not_not]

/-! ## Sufficiency: choosing the tiles -/

/-- The seats that play `q`: the hidden ones outside `V`, and the viewer if
`b`. -/
private def followers (V : Finset (Fin 3)) (b : Bool) : Finset Seat :=
  Finset.univ.filter fun s => (s = 0 ∧ b = true) ∨ ∃ i, s = i.succ ∧ i ∉ V

private theorem card_followers : ∀ (V : Finset (Fin 3)) (b : Bool) (w : Fin 3),
    (followers V b).card = Vᶜ.card + b.toNat
      ∧ ((followers V b).erase w.succ).card + (if w ∈ V then 0 else 1)
        = Vᶜ.card + b.toNat
      ∧ ((followers V b)ᶜ.erase w.succ).card + (if w ∈ V then 1 else 0)
        + b.toNat = V.card + 1
      ∧ (∀ i : Fin 3, i.succ ∈ followers V b ↔ i ∉ V)
      ∧ ((0 : Seat) ∈ followers V b ↔ b = true) := by
  decide

/-- Four tiles for the first trick, one the lead `t` and one the winner `x`
of seat `w`: the seats of `F` play from `A`, the tiles of the suit led, and
the others from `Z`. -/
theorem exists_first_plays {κ : Type*} [LinearOrder κ] (key : Domino → κ)
    {w : Seat} {F : Finset Seat} {A Z S : Finset Domino} (hAS : A ⊆ S)
    (hZS : Z ⊆ S) (hAZ : Disjoint A Z) {x t : Domino} (hxS : x ∈ S)
    (hxZ : x ∉ Z) (hwF : w ∈ F ↔ x ∈ A) (ht : t ∈ A)
    (hF : (F.erase w).card ≤ (A.erase x).card)
    (hZ : (Fᶜ.erase w).card ≤ Z.card) (hl : t = x ∨ (F.erase w).Nonempty)
    (hbA : ∀ e ∈ A, e ≠ x → key e < key x) (hbZ : ∀ e ∈ Z, key e < key x) :
    ∃ a : Seat → Domino, Function.Injective a ∧ (∀ s, a s ∈ S)
      ∧ (∃ ℓ, a ℓ = t) ∧ a w = x ∧ (∀ s, a s ∈ A ↔ s ∈ F)
      ∧ (∀ s, s ≠ w → s ∉ F → a s ∈ Z)
      ∧ (A.card ≤ F.card → ∀ e ∈ A, ∃ s ∈ F, e = a s)
      ∧ ∀ s, s ≠ w → key (a s) < key (a w) := by
  obtain ⟨f, hfA, hfi⟩ := exists_tiles hF
  obtain ⟨f, hfA, hfi, hft⟩ : ∃ f : Seat → Domino,
      (∀ s ∈ F.erase w, f s ∈ A.erase x)
        ∧ (∀ s ∈ F.erase w, ∀ s' ∈ F.erase w, f s = f s' → s = s')
        ∧ (t = x ∨ ∃ s ∈ F.erase w, f s = t) := by
    by_cases htx : t = x
    · exact ⟨f, hfA, hfi, Or.inl htx⟩
    by_cases hr : ∃ s ∈ F.erase w, f s = t
    · exact ⟨f, hfA, hfi, Or.inr hr⟩
    push Not at hr
    obtain ⟨s0, hs0⟩ := hl.resolve_left htx
    refine ⟨Function.update f s0 t, fun s hs => ?_, fun s hs s' hs' hss => ?_,
      Or.inr ⟨s0, hs0, Function.update_self ..⟩⟩
    · by_cases h : s = s0
      · rw [h, Function.update_self]
        exact Finset.mem_erase.mpr ⟨htx, ht⟩
      · rw [Function.update_of_ne h]
        exact hfA s hs
    · by_cases h : s = s0 <;> by_cases h' : s' = s0
      · exact h.trans h'.symm
      · rw [h, Function.update_self, Function.update_of_ne h'] at hss
        exact absurd hss.symm (hr s' hs')
      · rw [h', Function.update_self, Function.update_of_ne h] at hss
        exact absurd hss (hr s hs)
      · rw [Function.update_of_ne h, Function.update_of_ne h'] at hss
        exact hfi s hs s' hs' hss
  -- the seats that do not follow
  obtain ⟨g, hgZ, hgi⟩ := exists_tiles hZ
  let a : Seat → Domino := fun s =>
    if s = w then x else if s ∈ F then f s else g s
  have aw : a w = x := if_pos rfl
  have a1 : ∀ s, s ≠ w → s ∈ F → a s ∈ A ∧ a s ≠ x ∧ a s = f s := by
    intro s h1 h2
    have h3 : a s = f s := (if_neg h1).trans (if_pos h2)
    have := Finset.mem_erase.mp (hfA s (Finset.mem_erase.mpr ⟨h1, h2⟩))
    exact ⟨h3 ▸ this.2, h3 ▸ this.1, h3⟩
  have a2 : ∀ s, s ≠ w → s ∉ F → a s ∈ Z ∧ a s ≠ x ∧ a s = g s := by
    intro s h1 h2
    have h3 : a s = g s := (if_neg h1).trans (if_neg h2)
    have := hgZ s (Finset.mem_erase.mpr ⟨h1, Finset.mem_compl.mpr h2⟩)
    exact ⟨h3 ▸ this, fun h => hxZ (h ▸ h3 ▸ this), h3⟩
  have haA : ∀ s, a s ∈ A ↔ s ∈ F := by
    intro s
    by_cases h1 : s = w
    · rw [h1, aw, hwF]
    · by_cases h2 : s ∈ F
      · exact iff_of_true (a1 s h1 h2).1 h2
      · exact iff_of_false
          (Finset.disjoint_right.mp hAZ (a2 s h1 h2).1) h2
  have hai : Function.Injective a := by
    intro s s' hss
    have hFF : s ∈ F ↔ s' ∈ F := by rw [← haA, ← haA, hss]
    by_cases h : s = w <;> by_cases h' : s' = w
    · exact h.trans h'.symm
    · rw [h, aw] at hss
      by_cases h2 : s' ∈ F
      · exact absurd hss.symm (a1 s' h' h2).2.1
      · exact absurd hss.symm (a2 s' h' h2).2.1
    · rw [h', aw] at hss
      by_cases h2 : s ∈ F
      · exact absurd hss (a1 s h h2).2.1
      · exact absurd hss (a2 s h h2).2.1
    · by_cases h2 : s ∈ F
      · have h2' := hFF.mp h2
        rw [(a1 s h h2).2.2, (a1 s' h' h2').2.2] at hss
        exact hfi s (Finset.mem_erase.mpr ⟨h, h2⟩) s'
          (Finset.mem_erase.mpr ⟨h', h2'⟩) hss
      · have h2' := fun h => h2 (hFF.mpr h)
        rw [(a2 s h h2).2.2, (a2 s' h' h2').2.2] at hss
        exact hgi s (Finset.mem_erase.mpr ⟨h, Finset.mem_compl.mpr h2⟩) s'
          (Finset.mem_erase.mpr ⟨h', Finset.mem_compl.mpr h2'⟩) hss
  refine ⟨a, hai, fun s => ?_, ?_, aw, haA,
    fun s h1 h2 => (a2 s h1 h2).1, fun hAc e he => ?_, fun s hs => ?_⟩
  · by_cases h : s = w
    · rw [h, aw]
      exact hxS
    · by_cases h2 : s ∈ F
      · exact hAS (a1 s h h2).1
      · exact hZS (a2 s h h2).1
  · rcases hft with rfl | ⟨s, hs, hst⟩
    · exact ⟨_, aw⟩
    · obtain ⟨h1, h2⟩ := Finset.mem_erase.mp hs
      exact ⟨s, (a1 s h1 h2).2.2.trans hst⟩
  · have himg : F.image a = A := by
      refine Finset.eq_of_subset_of_card_le (fun e he => ?_) ?_
      · obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp he
        exact (haA s).mpr hs
      · rwa [Finset.card_image_of_injective _ hai]
    obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp (himg.symm ▸ he)
    exact ⟨s, hs, rfl⟩
  · rw [aw]
    by_cases h2 : s ∈ F
    · exact hbA _ (a1 s hs h2).1 (a1 s hs h2).2.1
    · exact hbZ _ (a2 s hs h2).1

/-- The same when hidden seat `w` wins. The viewer follows when a tile of
`A` is left over. -/
private theorem exists_plays {κ : Type*} [LinearOrder κ] (key : Domino → κ)
    {w : Fin 3} {V : Finset (Fin 3)} {A Z S : Finset Domino} (hAS : A ⊆ S)
    (hZS : Z ⊆ S) (hAZ : Disjoint A Z) {x t : Domino} (hxS : x ∈ S)
    (hxZ : x ∉ Z) (hxA : x ∈ A ↔ w ∉ V) (ht : t ∈ A)
    (hcard : Vᶜ.card ≤ A.card)
    (hZ : V.card + 1 ≤ Z.card + (if w ∈ V then 1 else 0)
      + (decide (Vᶜ.card < A.card)).toNat)
    (hbA : ∀ e ∈ A, e ≠ x → key e < key x) (hbZ : ∀ e ∈ Z, key e < key x) :
    ∃ a : Seat → Domino, Function.Injective a ∧ (∀ s, a s ∈ S)
      ∧ (∃ ℓ, a ℓ = t) ∧ (∀ i : Fin 3, a i.succ ∈ A ↔ i ∉ V)
      ∧ (a 0 ∈ A ∨ ∀ e ∈ A, ∃ i : Fin 3, e = a i.succ)
      ∧ ∀ s, s ≠ w.succ → key (a s) < key (a w.succ) := by
  obtain ⟨b, hb⟩ : ∃ b, b = decide (Vᶜ.card < A.card) := ⟨_, rfl⟩
  rw [← hb] at hZ
  obtain ⟨c1, c2, c3, hmem, hmem0⟩ := card_followers V b w
  have hbt : Vᶜ.card + b.toNat ≤ A.card := by
    cases b
    · simpa using hcard
    · have := of_decide_eq_true hb.symm
      simpa using this
  have hbf : b = false → A.card ≤ Vᶜ.card := fun h =>
    not_lt.mp (of_decide_eq_false (h ▸ hb).symm)
  -- the followers other than the winner
  have hle : ((followers V b).erase w.succ).card ≤ (A.erase x).card := by
    by_cases hw : w ∈ V
    · rw [if_pos hw] at c2
      rw [Finset.erase_eq_of_notMem fun h => hxA.mp h hw]
      omega
    · rw [if_neg hw] at c2
      rw [Finset.card_erase_of_mem (hxA.mpr hw)]
      omega
  have hl : t = x ∨ ((followers V b).erase w.succ).Nonempty := by
    refine or_iff_not_imp_left.mpr fun htx => Finset.card_pos.mp ?_
    have hbf : b.toNat = 1 ∨ A.card ≤ Vᶜ.card := by
      cases b
      · exact Or.inr (hbf rfl)
      · exact Or.inl rfl
    by_cases hw : w ∈ V
    · rw [if_pos hw] at c2
      have : 0 < A.card := Finset.card_pos.mpr ⟨t, ht⟩
      omega
    · rw [if_neg hw] at c2
      have : 1 < A.card :=
        Finset.one_lt_card.mpr ⟨t, ht, x, hxA.mpr hw, htx⟩
      have h1 : 0 < Vᶜ.card :=
        Finset.card_pos.mpr ⟨w, Finset.mem_compl.mpr hw⟩
      omega
  obtain ⟨a, hai, haS, hat, -, haF, -, hall, hwin⟩ := exists_first_plays key hAS
    hZS hAZ hxS hxZ ((hmem w).trans hxA.symm) ht hle (by omega) hl hbA hbZ
  refine ⟨a, hai, haS, hat, fun i => (haF _).trans (hmem i), ?_, hwin⟩
  rw [haF, hmem0]
  refine or_iff_not_imp_left.mpr fun hbb e he => ?_
  have hb0 : b = false := by simpa using hbb
  obtain ⟨s, hs, rfl⟩ := hall (by rw [c1, hb0]; exact hbf hb0) e he
  obtain ⟨i, rfl⟩ := Fin.exists_succ_eq.mpr fun h : s = 0 =>
    hbb (hmem0.mp (h ▸ hs))
  exact ⟨i, rfl⟩

theorem card_effSuit_natural : ∀ (δ : Declaration) (q : Suit),
    q ≠ .called → (δ.effSuit .called).Nonempty → (δ.effSuit q).card ≤ 6 := by
  decide +kernel

/-- Every system that passes the test is reachable. -/
theorem compile_oneVoid_mem_of_won {w : Fin 3} {U : Finset Domino}
    {δ : Declaration} {q : Suit} {V : Finset (Fin 3)}
    (hV : V = ∅ ∨ Won U δ q V w)
    (hC : (oneVoid (leadCap w) U δ q V).Feasible) :
    (oneVoid (leadCap w) U δ q V).compile ∈ reachableSupports 0 := by
  have hS : Uᶜ.card = 11 := by
    have h1 : ∑ i, leadCap w i = U.card := hC.elim fun B hB => by
      rw [show U = Finset.univ.biUnion B from hB.2.2.symm,
        Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij]
      exact Finset.sum_congr rfl fun i _ => (hB.1 i).2.symm
    have h2 : ∀ w, ∑ i, leadCap w i = 17 := by decide
    rw [Finset.card_compl, Domino.card_domino, ← h1, h2]
  -- without voids: the first trick was led in trumps
  wlog hne : V ≠ ∅ ∨ Won U δ q V w generalizing δ q
  · push Not at hne
    obtain ⟨rfl, -⟩ := hne
    obtain ⟨T, hT, hTc⟩ := Finset.exists_subset_card_eq
      (show 10 ≤ Uᶜ.card by omega)
    obtain ⟨δ', hδ⟩ := exists_trumps le_rfl hTc
    have hsys : oneVoid (leadCap w) U δ q ∅
        = oneVoid (leadCap w) U δ' .called ∅ := by
      simp [oneVoid]
    have h3 : 3 ≤ (δ'.effSuit .called \ U).card := hδ.trans
      (Finset.card_le_card fun d hd => by
        obtain ⟨h1, h2⟩ := Finset.mem_inter.mp hd
        exact Finset.mem_sdiff.mpr ⟨h2, Finset.mem_compl.mp (hT h1)⟩)
    have hW : Won U δ' .called ∅ w := by
      refine ⟨⟨?_, by simpa using h3⟩, fun h => absurd h (by simp),
        fun _ h => absurd rfl h⟩
      obtain ⟨d, hd⟩ := Finset.card_pos.mp
        (show 0 < (δ'.effSuit .called \ U).card by omega)
      obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp hd
      exact ⟨d, Finset.mem_sdiff.mpr ⟨Declaration.mem_leadFiber.mpr
        (led_called _ _ (Declaration.mem_effSuit.mp h1)), h2⟩⟩
    rw [hsys] at hC ⊢
    exact this (Or.inr hW) hC (Or.inr hW)
  have hW : Won U δ q V w := by
    rcases hne with h | h
    · exact hV.resolve_left h
    · exact h
  obtain ⟨t, ht⟩ := hW.lead
  obtain ⟨htq, htU⟩ := Finset.mem_sdiff.mp ht
  have htq := Declaration.mem_leadFiber.mp htq
  set A := δ.effSuit q \ U with hA
  have hmA : ∀ d, d ∈ A ↔ δ.effMem d q ∧ d ∉ U := fun d => by
    rw [hA, Finset.mem_sdiff, Declaration.mem_effSuit]
  have htA : t ∈ A := (hmA t).mpr ⟨htq ▸ δ.effMem_ledSuit t, htU⟩
  have hAS : A ⊆ Uᶜ := fun d hd => Finset.mem_compl.mpr ((hmA d).mp hd).2
  have hA7 : A.card ≤ 7 := (Finset.card_le_card Finset.sdiff_subset).trans
    (card_effSuit_le δ q)
  have hSA : (Uᶜ \ A).card + A.card = 11 := by
    rw [Finset.card_sdiff_add_card_eq_card hAS, hS]
  have hA6 : w ∈ V → A.card ≤ 6 := fun hw =>
    (Finset.card_le_card Finset.sdiff_subset).trans
      (card_effSuit_natural δ q (hW.ruffed hw).1
        ((hW.ruffed hw).2.mono Finset.sdiff_subset))
  have hVc : V.card + Vᶜ.card = 3 := by
    simp [V.card_add_card_compl]
  have hAp : 0 < A.card := Finset.card_pos.mpr ⟨t, htA⟩
  have ht1 : 0 < δ.tier q t := htq ▸ δ.tier_ledSuit_pos t
  -- the winning tile `x`, and tiles `Z` that do not beat it
  obtain ⟨x, Z, hxS, hZS, hAZ, hxZ, hxA, hZ, hbA, hbZ⟩ :
      ∃ x Z, x ∈ Uᶜ ∧ Z ⊆ Uᶜ ∧ Disjoint A Z ∧ x ∉ Z ∧ (x ∈ A ↔ w ∉ V)
        ∧ (V.card + 1 ≤ Z.card + (if w ∈ V then 1 else 0)
          + (decide (Vᶜ.card < A.card)).toNat)
        ∧ (∀ e ∈ A, e ≠ x → δ.key q e < δ.key q x)
        ∧ ∀ e ∈ Z, δ.key q e < δ.key q x := by
    by_cases hw : w ∈ V
    · obtain ⟨hqc, c, hc⟩ := hW.ruffed hw
      obtain ⟨hc, hcU⟩ := Finset.mem_sdiff.mp hc
      have hc := Declaration.mem_effSuit.mp hc
      obtain ⟨x, hxS, hx, hmax⟩ := exists_top (δ := δ) (q := q)
        (Finset.mem_compl.mpr hcU) (by rw [tier_two hc]; omega)
      have hxA : x ∉ A := fun h => by
        have h := ((hmA x).mp h).1
        rw [tier_two hc, tier_one (not_called _ _ _ hqc h) h] at hx
        omega
      refine ⟨x, (Uᶜ \ A).erase x, hxS,
        (Finset.erase_subset _ _).trans Finset.sdiff_subset,
        Finset.disjoint_of_subset_right (Finset.erase_subset _ _)
          Finset.disjoint_sdiff, Finset.notMem_erase _ _,
        iff_of_false hxA (not_not.mpr hw), ?_, fun e he => hmax e (hAS he),
        fun e he => ?_⟩
      · rw [Finset.card_erase_of_mem (Finset.mem_sdiff.mpr ⟨hxS, hxA⟩),
          if_pos hw]
        have := hA6 hw
        omega
      · obtain ⟨h1, h2⟩ := Finset.mem_erase.mp he
        exact hmax e (Finset.mem_sdiff.mp h2).1 h1
    by_cases hqc : q = .called
    · subst hqc
      obtain ⟨x, hxS, hx, hmax⟩ := exists_top (δ := δ) (q := .called)
        (hAS htA) ht1
      have hxA : x ∈ A := by
        refine (hmA x).mpr ⟨?_, Finset.mem_compl.mp hxS⟩
        by_contra h
        rw [tier_zero h h] at hx
        omega
      refine ⟨x, Uᶜ \ A, hxS, Finset.sdiff_subset, Finset.disjoint_sdiff,
        fun h => (Finset.mem_sdiff.mp h).2 hxA, iff_of_true hxA hw, ?_,
        fun e he => hmax e (hAS he), fun e he => ?_⟩
      · rw [if_neg hw]
        have : V.card < 3 := by
          have : 0 < Vᶜ.card :=
            Finset.card_pos.mpr ⟨w, Finset.mem_compl.mpr hw⟩
          omega
        omega
      · obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp he
        exact hmax e h1 fun h => h2 (h ▸ hxA)
    · obtain ⟨x, hxA, hx, hmax⟩ := exists_top (δ := δ) (q := q) htA ht1
      have hZsub : (Uᶜ \ δ.effSuit q) \ δ.effSuit .called ⊆ Uᶜ :=
        Finset.sdiff_subset.trans Finset.sdiff_subset
      have hAZ : Disjoint A ((Uᶜ \ δ.effSuit q) \ δ.effSuit .called) :=
        Finset.disjoint_left.mpr fun e he h =>
          (Finset.mem_sdiff.mp (Finset.mem_sdiff.mp h).1).2
            (Finset.mem_sdiff.mp he).1
      refine ⟨x, _, hAS hxA, hZsub, hAZ, Finset.disjoint_left.mp hAZ hxA,
        iff_of_true hxA hw, ?_, hmax, fun e he => ?_⟩
      · rw [if_neg hw]
        have h1 := hW.unbeaten hw hqc
        by_cases hlt : Vᶜ.card < A.card
        · rw [decide_eq_true hlt]
          simpa using h1
        · have h2 : Uᶜ \ δ.effSuit q = Uᶜ \ A := by
            ext d
            simp only [Finset.mem_sdiff, Finset.mem_compl, hmA,
              Declaration.mem_effSuit]
            tauto
          have h3 := Finset.le_card_sdiff (δ.effSuit .called) (Uᶜ \ δ.effSuit q)
          have h4 := card_effSuit_le δ .called
          rw [h2] at h3
          rw [h2]
          omega
      · obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp he
        refine key_lt ?_
        rw [tier_zero (fun h => h2 (Declaration.mem_effSuit.mpr h))
          fun h => (Finset.mem_sdiff.mp h1).2 (Declaration.mem_effSuit.mpr h)]
        omega
  obtain ⟨a, hai, haS, ⟨ℓ, hℓ⟩, hfol, h0, hwin⟩ := exists_plays (δ.key q) hAS
    hZS hAZ hxS hxZ hxA htA hW.supply hZ hbA hbZ
  have ha : ∀ s, a s ∉ U := fun s => Finset.mem_compl.mp (haS s)
  -- the lead to the second trick
  obtain ⟨y, hyU, hyA, hay⟩ : ∃ y, y ∉ U ∧ (w ∈ V → y ∉ A)
      ∧ ∀ s, a s ≠ y := by
    have h4 : (Finset.univ.image a).card ≤ 4 := Finset.card_image_le
    have hfree : ∀ Y : Finset Domino, 5 ≤ Y.card → ∃ y ∈ Y, ∀ s, a s ≠ y := by
      intro Y hY
      obtain ⟨y, hy, hn⟩ := Finset.exists_mem_notMem_of_card_lt_card
        (show (Finset.univ.image a).card < Y.card by omega)
      exact ⟨y, hy, fun s h =>
        hn (Finset.mem_image.mpr ⟨s, Finset.mem_univ s, h⟩)⟩
    by_cases hw : w ∈ V
    · obtain ⟨y, hy, hn⟩ := hfree (Uᶜ \ A) (by have := hA6 hw; omega)
      obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp hy
      exact ⟨y, Finset.mem_compl.mp h1, fun _ => h2, hn⟩
    · obtain ⟨y, hy, hn⟩ := hfree Uᶜ (by omega)
      exact ⟨y, Finset.mem_compl.mp hy, fun h => absurd h hw, hn⟩
  refine compile_mem_of_lead hC ℓ a y ha hyU hai hay (hℓ ▸ htq) (fun i => ?_)
    (fun hw h => hyA hw ((hmA y).mpr ⟨h, hyU⟩)) ?_ hwin
  · rw [← hfol, hmA]
    exact ⟨fun h => ⟨h, ha _⟩, And.left⟩
  · refine h0.imp (fun h => ((hmA _).mp h).1) fun h e he heq => ?_
    obtain ⟨i, hi⟩ := h e ((hmA e).mpr ⟨heq, he⟩)
    exact ⟨i, Or.inl hi⟩

/-- OPEN-12, one trick further: when one trick is complete and only the
partner, or only the right-hand seat, has played to the next, `SecondLead`
decides reachability, for every viewer. -/
theorem mem_reachableSupports_iff_secondLead {m : Seat} {w : Fin 3}
    (hw : w ≠ 0) {N : SupportNF (Fin 3) Domino}
    (hk : N.decode.cap = leadCap w) :
    N ∈ reachableSupports m ↔ N.SecondLead w := by
  constructor
  · rintro ⟨h, rfl⟩
    have hdec : h.code.decode = h.cells.red :=
      CellSys.decode_compile (Fintype.card_fin 3) h.feasible
    have hcap : h.code.decode.cap = h.cells.cap := by rw [hdec]; rfl
    have hpool : h.code.decode.pool = h.cells.pool := by rw [hdec]; rfl
    unfold SupportNF.SecondLead
    rw [hpool]
    obtain ⟨δ, q, V, hV, hcells⟩ := h.exists_won (hcap ▸ hk) (Or.inl hw)
    exact ⟨δ, q, V, hV, hcells ▸ h.feasible,
      congrArg CellSys.compile hcells.symm⟩
  · rintro ⟨δ, q, V, hV, hC, hN⟩
    rw [reachableSupports_eq m 0, ← hN]
    exact compile_oneVoid_mem_of_won hV hC

end Texas42
