/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SecondLead

/-!
# Texas 42 — a short test when only the left has played to the second trick

OPEN-12 (wiki `reachability`), capacities `(5,6,6)`: the first profile whose
current trick can show a second void context. One trick is complete. Either
the left has led to the second, and `SecondLead` for `w = 0` decides, or the
viewer has led a tile `t` and the left has answered `y`. Then the viewer won
the first trick, and the test asks for the two tiles by name (`Answered`):

* `t` and `y` have been seen, and `y` is not of the suit `q` led to the first
  trick if the left had shown out of `q` (the order of the voids);
* the *other* seen tiles suffice for a first trick, led in `q`, that shows
  just the seats of `V` void and that the viewer wins (`ViewerWon`: distinct
  tiles, and a winner);
* a viewer who trumped holds no tile of `q`, so did not lead one.

The left is then void in `q` if it belongs to `V`, and in the suit of `t`
unless `y` follows it. `mem_reachableSupports_iff_secondAnswer` proves the
test exact for every viewer. It tries at most `11 * 10` pairs of tiles for
each declaration, suit and set of seats.
-/

namespace Texas42

/-- The tiles outside `U` allow a first trick led in `q`, in which just the
hidden seats of `V` do not follow, and that the viewer wins: following, or
with a trump. In the second case the hidden seats have played all tiles of
`q`. -/
structure ViewerWon (U : Finset Domino) (δ : Declaration) (q : Suit)
    (V : Finset (Fin 3)) : Prop extends Matched U δ q V where
  /-- Who wins. -/
  won : (Vᶜ.card < (δ.effSuit q \ U).card
      ∧ V.card ≤ ((Uᶜ \ δ.effSuit q) \ δ.effSuit .called).card)
    ∨ (q ≠ .called ∧ (δ.effSuit .called \ U).Nonempty
      ∧ (δ.effSuit q \ U).card ≤ Vᶜ.card)

/-- The viewer won the first trick and led `t`, and the left answered `y`. -/
structure Answered (U : Finset Domino) (δ : Declaration) (q : Suit)
    (V : Finset (Fin 3)) (t y : Domino) : Prop where
  led : t ∉ U
  answer : y ∉ U
  ne : t ≠ y
  /-- The left keeps to a void shown in the first trick. -/
  void : 0 ∈ V → ¬ δ.effMem y q
  /-- The other seen tiles make up the first trick. -/
  first : ViewerWon (insert t (insert y U)) δ q V
  /-- So does the viewer: void in `q`, it leads no tile of `q`. -/
  spare : δ.effMem t q →
    Vᶜ.card < (δ.effSuit q \ insert t (insert y U)).card

/-- What the two tricks have shown: the seats of `V` are void in `q`, and the
left in the suit of `t` if `y` does not follow it. -/
def answerVoids (δ : Declaration) (q : Suit) (V : Finset (Fin 3))
    (t y : Domino) (i : Fin 3) : Finset Suit :=
  (if i ∈ V then {q} else ∅)
    ∪ if i = 0 ∧ ¬ δ.effMem y (δ.ledSuit t) then {δ.ledSuit t} else ∅

/-- The test for capacities `(5,6,6)`. It reads only the support. -/
def SupportNF.SecondAnswer (N : SupportNF (Fin 3) Domino) : Prop :=
  N.SecondLead 0 ∨ ∃ δ q V t y, Answered N.decode.pool δ q V t y
    ∧ (voidCells (leadCap 0) N.decode.pool δ (answerVoids δ q V t y)).Feasible
    ∧ (voidCells (leadCap 0) N.decode.pool δ (answerVoids δ q V t y)).compile
      = N

private theorem mem_answerVoids {δ : Declaration} {q r : Suit}
    {V : Finset (Fin 3)} {t y : Domino} {i : Fin 3} :
    r ∈ answerVoids δ q V t y i
      ↔ (i ∈ V ∧ r = q) ∨ (i = 0 ∧ ¬ δ.effMem y r ∧ r = δ.ledSuit t) := by
  unfold answerVoids
  rw [Finset.mem_union]
  refine or_congr (by split_ifs with h <;> simp [h]) ?_
  split_ifs with h
  · rw [Finset.mem_singleton]
    exact ⟨fun hr => ⟨h.1, hr ▸ h.2, hr⟩, fun hr => hr.2.2⟩
  · simp only [Finset.notMem_empty, false_iff]
    exact fun hr => h ⟨hr.1, hr.2.2 ▸ hr.2.1⟩

/-! ## Necessity -/

private theorem leader_cases : ∀ (L m : Seat) (n : Fin 5),
    (hiddenSeat m 0 - L).val < n.val →
      (∀ i : Fin 3, i ≠ 0 → ¬ (hiddenSeat m i - L).val < n.val) →
        L = hiddenSeat m 0 ∨ L = m := by
  decide

/-- When the viewer has led the second trick and only the left has answered,
the two tricks satisfy `Answered`. -/
theorem LegalView.exists_answered {m : Seat} (h : LegalView m)
    (hk : h.cells.cap = leadCap 0) (hl : h.state.leader = m) :
    ∃ δ q V t y, Answered h.cells.pool δ q V t y
      ∧ h.cells = voidCells (leadCap 0) h.cells.pool δ
        (answerVoids δ q V t y) := by
  obtain ⟨A, y, H, hy, hcur⟩ := h.exists_first_trick hk
  have hsound : ∀ q ∈ h.state.voids m, ∀ e ∈ h.ctx.hand h.state,
      ¬ h.state.declaration.effMem e q := by
    obtain ⟨ω, hω, hds⟩ := h.legal
    have hC := Coheres.replay ω h.contract hds
    intro q hq e he
    have := hC.voids_sound m q hq e (by
      rw [hC.hands, hω]
      exact he)
    rwa [← hC.declaration] at this
  set P := h.state with hP
  have hout : ∀ s, ∀ d ∈ P.played s, d ∉ h.cells.pool := fun s d hd =>
    h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  have hA : A ∈ [A] := List.mem_cons_self
  have hAt : A ∈ P.trick :: [A] := List.mem_cons_of_mem _ hA
  have hTt : P.trick ∈ P.trick :: [A] := List.mem_cons_self
  have hPA : P.trick ≠ A := by
    intro hh
    have h4 := (H.full A hA).1
    have := H.len
    rw [hh, h4] at this
    omega
  -- the lead `t` to the second trick
  obtain ⟨⟨m', t⟩, ht⟩ : ∃ p, P.trick.head? = some p := by
    rcases hh : P.trick.head? with - | p
    · rw [List.head?_eq_none_iff.mp hh] at hy
      cases hy
    · exact ⟨p, rfl⟩
  obtain rfl : m' = m := (H.turn.head_fst ht).trans hl
  have htm : (m', t) ∈ P.trick := List.mem_of_mem_head? ht
  -- the first trick
  obtain ⟨p, hp⟩ : ∃ p, A.head? = some p := by
    have h4 := (H.full A hA).1
    rcases hA' : A with - | ⟨p, A''⟩
    · rw [hA'] at h4
      cases h4
    · exact ⟨p, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = P.declaration.ledSuit p.2 := ⟨_, rfl⟩
  have hpA : (p.1, p.2) ∈ A := List.mem_of_mem_head? hp
  obtain ⟨a, ha⟩ : ∃ a : Seat → Domino, ∀ s, (s, a s) ∈ A :=
    ⟨fun s => (H.exists_mem_full hA s).choose,
      fun s => (H.exists_mem_full hA s).choose_spec⟩
  obtain ⟨L, hL⟩ := H.inTurn hAt
  have ha' : ∀ s d, (s, d) ∈ A → d = a s := fun s d hd => hL.unique hd (ha s)
  have hinj : Function.Injective a := fun s s' hs =>
    (H.tile_unique hAt hAt (ha s) (hs ▸ ha s')).1
  have hat : ∀ s, a s ≠ t := fun s hs =>
    hPA (H.tile_unique hTt hAt htm (hs ▸ ha s)).2
  have hay : ∀ s, a s ≠ y := fun s hs =>
    hPA (H.tile_unique hTt hAt hy (hs ▸ ha s)).2
  have hty : t ≠ y := fun hh => hiddenSeat_ne m' 0
    (H.tile_unique hTt hTt (hh ▸ hy) htm).1
  have hseen : ∀ s, a s ∉ insert t (insert y h.cells.pool) := fun s hs => by
    rcases Finset.mem_insert.mp hs with hs | hs
    · exact hat s hs
    rcases Finset.mem_insert.mp hs with hs | hs
    · exact hay s hs
    · exact hout _ _ (H.mem_played hAt (ha s)) hs
  -- the viewer won it
  have hbeat : ∀ s,
      P.declaration.key q (a s) ≤ P.declaration.key q (a m') := by
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := P.declaration) hp
    rw [H.won.1.trans hl] at hd
    rw [ha' _ _ hd, ← hq] at hmax
    exact fun s => hmax _ (ha s)
  have hlater : ∀ s d, (s, d) ∈ P.trick → ¬ P.declaration.effMem (a s) q →
      ¬ P.declaration.effMem d q := by
    intro s d hd hne
    have := (List.pairwise_cons.mp H.ordered).1 A hA p s (a s) d hp (ha s)
    rw [← hq] at this
    exact this hne hd
  let V : Finset (Fin 3) := Finset.univ.filter fun i =>
    ¬ P.declaration.effMem (a (hiddenSeat m' i)) q
  have hV : ∀ i, i ∈ V ↔ ¬ P.declaration.effMem (a (hiddenSeat m' i)) q :=
    fun i => by simp [V]
  have hinj' : Function.Injective fun i => a (hiddenSeat m' i) :=
    fun i j hij => hiddenSeat_injective m' _ _ (hinj hij)
  have hfol : ∀ i ∈ Vᶜ, a (hiddenSeat m' i)
      ∈ P.declaration.effSuit q \ insert t (insert y h.cells.pool) :=
    fun i hi => Finset.mem_sdiff.mpr ⟨Declaration.mem_effSuit.mpr
      (not_not.mp fun hn => Finset.mem_compl.mp hi ((hV i).mpr hn)), hseen _⟩
  -- a viewer who did not follow holds no tile of `q`, and led none
  have hruff : ¬ P.declaration.effMem (a m') q →
      (P.declaration.effSuit q \ insert t (insert y h.cells.pool)).card
        ≤ Vᶜ.card := by
    intro hne
    have hvo : q ∈ P.voids m' :=
      (H.voids _ _).mpr ⟨A, hAt, p, a m', hp, hq.symm, ha m', hne⟩
    rw [← Finset.card_image_of_injective Vᶜ hinj']
    refine Finset.card_le_card fun d hd => ?_
    obtain ⟨hdq, hd⟩ := Finset.mem_sdiff.mp hd
    have hdq := Declaration.mem_effSuit.mp hdq
    simp only [Finset.mem_insert, not_or] at hd
    obtain ⟨hdt, hdy, hdU⟩ := hd
    have hd' : d ∈ h.ctx.hand P ∨ ∃ s, d ∈ P.played s := by
      by_contra hn
      push Not at hn
      refine hdU (Finset.mem_sdiff.mpr ⟨Finset.mem_univ _, fun hmem => ?_⟩)
      rcases Finset.mem_union.mp hmem with h1 | h1
      · exact hn.1 h1
      · obtain ⟨s, -, hs⟩ := Finset.mem_biUnion.mp h1
        exact hn.2 s hs
    rcases hd' with hd' | ⟨s, hs⟩
    · exact absurd hdq (hsound q hvo d hd')
    obtain ⟨C, hC, hdC⟩ := (H.played s d).mp hs
    rcases List.mem_cons.mp hC with rfl | hC
    · rcases eq_or_hiddenSeat m' s with rfl | ⟨i, rfl⟩
      · exact absurd (H.turn.unique hdC htm) hdt
      · by_cases hi : i = 0
        · subst hi
          exact absurd (H.turn.unique hdC hy) hdy
        · exact absurd hdC (hcur i hi d)
    · obtain rfl := List.mem_singleton.mp hC
      obtain rfl := ha' s d hdC
      rcases eq_or_hiddenSeat m' s with rfl | ⟨i, rfl⟩
      · exact absurd hdq hne
      · exact Finset.mem_image.mpr ⟨i, Finset.mem_compl.mpr fun hi =>
          (hV i).mp hi hdq, rfl⟩
  have hfollow : P.declaration.effMem (a m') q → Vᶜ.card
      < (P.declaration.effSuit q
        \ insert t (insert y h.cells.pool)).card := by
    intro hf
    rw [← Finset.card_image_of_injective Vᶜ hinj']
    refine Finset.card_lt_card ⟨fun d hd => ?_, fun hsub => ?_⟩
    · obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hd
      exact hfol i hi
    · obtain ⟨i, -, hi⟩ := Finset.mem_image.mp (hsub (Finset.mem_sdiff.mpr
        ⟨Declaration.mem_effSuit.mpr hf, hseen m'⟩))
      exact hiddenSeat_ne m' i (hinj hi)
  refine ⟨P.declaration, q, V, t, y, ⟨hout _ _ (H.mem_played hTt htm),
    hout _ _ (H.mem_played hTt hy), hty,
    fun h0 => hlater _ y hy ((hV 0).mp h0), ⟨⟨⟨p.2, ?_⟩, ?_⟩, ?_⟩,
    fun htq => ?_⟩, ?_⟩
  · refine Finset.mem_sdiff.mpr ⟨Declaration.mem_leadFiber.mpr hq.symm, ?_⟩
    rw [ha' _ _ hpA]
    exact hseen _
  · exact Finset.card_le_card_of_injOn _ hfol hinj'.injOn
  · by_cases hf : P.declaration.effMem (a m') q
    · refine Or.inl ⟨hfollow hf, ?_⟩
      refine Finset.card_le_card_of_injOn (fun i => a (hiddenSeat m' i))
        (fun i hi => ?_) hinj'.injOn
      have hiq := (hV i).mp (Finset.mem_coe.mp hi)
      refine Finset.mem_coe.mpr (Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr
        ⟨Finset.mem_compl.mpr (hseen _),
          fun h => hiq (Declaration.mem_effSuit.mp h)⟩, fun h => ?_⟩)
      have hc := Declaration.mem_effSuit.mp h
      have h1 := tier_le (hbeat (hiddenSeat m' i))
      by_cases hqc : q = .called
      · exact hiq (hqc ▸ hc)
      rw [tier_two hc, tier_one (not_called _ _ _ hqc hf) hf] at h1
      omega
    · have hcal : P.declaration.effMem (a m') .called := by
        by_contra hc
        have h1 := tier_le (hbeat p.1)
        rw [tier_zero hc hf, ← ha' _ _ hpA, hq] at h1
        have := P.declaration.tier_ledSuit_pos p.2
        omega
      exact Or.inr ⟨fun h => hf (h ▸ hcal), ⟨a m', Finset.mem_sdiff.mpr
        ⟨Declaration.mem_effSuit.mpr hcal, hseen m'⟩⟩, hruff hf⟩
  · exact hfollow (not_not.mp fun hf => hlater _ t htm hf htq)
  · refine CellSys.cellSys_ext rfl (funext fun i => ?_) hk
    have : P.voids (hiddenSeat m' i)
        = answerVoids P.declaration q V t y i := by
      ext r
      rw [mem_answerVoids, H.voids]
      constructor
      · rintro ⟨C, hC, p', d, hp', rfl, hd, hne⟩
        rcases List.mem_cons.mp hC with rfl | hC
        · obtain rfl : i = 0 := by
            by_contra hi
            exact hcur i hi d hd
          obtain rfl := Option.some.inj (ht.symm.trans hp')
          obtain rfl := H.turn.unique hd hy
          exact Or.inr ⟨rfl, hne, rfl⟩
        · obtain rfl := List.mem_singleton.mp hC
          obtain rfl := Option.some.inj (hp.symm.trans hp')
          obtain rfl := ha' _ _ hd
          exact Or.inl ⟨(hV i).mpr (hq ▸ hne), hq.symm⟩
      · rintro (⟨hi, rfl⟩ | ⟨rfl, hne, rfl⟩)
        · exact ⟨A, hAt, p, _, hp, hq.symm, ha _, (hV i).mp hi⟩
        · exact ⟨_, hTt, _, y, ht, rfl, hy, hne⟩
    exact (h.ctx.hiddenSys_allowed P i).trans (by
      rw [ViewerCtx.allowed]
      exact congrArg (fun M : Finset Suit =>
        h.cells.pool \ M.biUnion P.declaration.effSuit) this)

/-! ## Sufficiency -/

private theorem hiddenSeat_zero : ∀ i : Fin 3, hiddenSeat 0 i = i.succ := by
  decide

/-- Seat `s` plays `a s` to the first trick, the viewer wins it and leads
`t`, and the left answers `y`: the support is reachable. -/
private theorem compile_mem_of_answer {U : Finset Domino} {δ : Declaration}
    {q : Suit} {V : Finset (Fin 3)} {t y : Domino}
    (hC : (voidCells (leadCap 0) U δ (answerVoids δ q V t y)).Feasible)
    (ℓ : Seat) (a : Seat → Domino) (ha : ∀ s, a s ∉ U) (ht : t ∉ U)
    (hy : y ∉ U) (hty : t ≠ y) (hinj : Function.Injective a)
    (hat : ∀ s, a s ≠ t) (hay : ∀ s, a s ≠ y) (hlead : δ.ledSuit (a ℓ) = q)
    (hfol : ∀ i : Fin 3, δ.effMem (a i.succ) q ↔ i ∉ V)
    (hyq : 0 ∈ V → ¬ δ.effMem y q)
    (h0 : δ.effMem (a 0) q ∨ ∀ e ∉ U, δ.effMem e q →
      e = y ∨ ∃ i : Fin 3, e = a i.succ)
    (hwin : ∀ s, s ≠ 0 → δ.key q (a s) < δ.key q (a 0)) :
    (voidCells (leadCap 0) U δ (answerVoids δ q V t y)).compile
      ∈ reachableSupports 0 := by
  obtain ⟨B, hB⟩ := hC
  let g : Fin 3 → Finset Domino := fun i =>
    if i = 0 then {y, a i.succ} else {a i.succ}
  have hg : ∀ i d, d ∈ g i ↔ d = a i.succ ∨ (i = 0 ∧ d = y) := by
    intro i d
    simp only [g]
    split_ifs with h
    · simp [h, or_comm]
    · simp [h]
  have hgk : ∀ i, (g i).card + leadCap 0 i = 7 := by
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
  obtain ⟨ω, hω, hωg⟩ := exists_deal_of_played hB hgk hgd hgU
  have hmem0 : ∀ e, e ∈ ω.hands 0 ↔ e ∉ U ∧ ∀ i, e ∉ g i := by
    intro e
    rw [hω]
    simp [voidCells]
  have hBv : ∀ i, ∀ r ∈ answerVoids δ q V t y i, ∀ e ∈ B i,
      ¬ δ.effMem e r := fun i r hr e he h =>
    (Finset.mem_sdiff.mp ((hB.1 i).1 he)).2 (Finset.mem_biUnion.mpr
      ⟨r, hr, Declaration.mem_effSuit.mpr h⟩)
  let K : Contract := ⟨ℓ, .point, 30, δ⟩
  obtain ⟨ds, hds, hpl, hvo, -, h4⟩ := play_one ω K a 4 le_rfl (by
    intro s _
    change a s ∈ _ ∧ (δ.effMem (a s) (δ.ledSuit (a ℓ))
      ∨ ∀ e ∈ _, ¬ δ.effMem e (δ.ledSuit (a ℓ)))
    rw [hlead]
    induction s using Fin.cases with
    | zero =>
        refine ⟨(hmem0 _).mpr ⟨ha _, fun i hi => ?_⟩,
          h0.imp_right fun h e he heq => ?_⟩
        · rcases (hg i _).mp hi with h | ⟨-, h⟩
          · exact Fin.succ_ne_zero i (hinj h).symm
          · exact hay _ h
        · obtain ⟨heU, heg⟩ := (hmem0 e).mp he
          rcases h e heU heq with rfl | ⟨i, rfl⟩
          · exact heg 0 ((hg 0 _).mpr (Or.inr ⟨rfl, rfl⟩))
          · exact heg i ((hg i _).mpr (Or.inl rfl))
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
          · exact hBv i q (mem_answerVoids.mpr (Or.inl ⟨hiV, rfl⟩)) e he
        · exact Or.inl ((hfol i).mpr hiV))
  obtain ⟨htr, hld⟩ := h4 rfl
  -- the viewer leads `t`
  set P := PubState.replay K ds with hP
  have hC := Coheres.replay ω K hds
  set X := (PlayState.init ω K).replayFrom ds with hX
  have hwin' : P.leader = 0 := by
    rw [hld]
    have hhd : ((List.range 4).map fun j => (ℓ.after j, a (ℓ.after j))).head?
        = some (ℓ, a ℓ) := by
      have : ℓ.after 0 = ℓ := add_zero ℓ
      simp [List.range_succ_eq_map, this]
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := δ) hhd
    have hd : d = a _ := mem_plays.mp hd
    by_contra hne
    have := hmax (0, a 0) (mem_plays.mpr rfl)
    simp only [hlead] at this
    rw [hd] at this
    exact absurd (hwin _ hne) (not_lt.mpr this)
  have hact : P.actor = 0 := by
    unfold PubState.actor
    rw [hwin', htr]
    rfl
  have hpl' : ∀ s, P.played s = {a s} := fun s => by
    rw [hpl, if_pos (Fin.isLt _)]
  have htlegal : t ∈ X.legalSet := by
    rw [X.legalSet_lead (hC.trick.symm.trans htr), hC.hands, ← hC.actor, hact]
    refine Finset.mem_sdiff.mpr ⟨(hmem0 t).mpr ⟨ht, fun i hi => ?_⟩, ?_⟩
    · rcases (hg i t).mp hi with h | ⟨-, h⟩
      · exact hat _ h.symm
      · exact hty h
    · rw [hpl', Finset.mem_singleton]
      exact (hat _).symm
  -- the left answers `y`
  have hds' : (PlayState.init ω K).LegalFrom (ds ++ [t]) :=
    (PlayState.legalFrom_append _ _ _).mpr ⟨hds, htlegal, trivial⟩
  have hQ : PubState.replay K (ds ++ [t]) = P.step t :=
    PubState.replay_snoc ..
  have hC' := Coheres.replay ω K hds'
  rw [hQ] at hC'
  set Q := P.step t with hQd
  set Y := (PlayState.init ω K).replayFrom (ds ++ [t]) with hY
  have hl3 : P.trick.length ≠ 3 := by
    rw [htr]
    decide
  have hQt : Q.trick = [(0, t)] := by
    refine (if_neg hl3).trans ?_
    rw [htr, hact]
    rfl
  have hQa : Q.actor = 1 := by
    unfold PubState.actor
    rw [hQt, show Q.leader = 0 from (if_neg hl3).trans hwin']
    rfl
  have hQpl : ∀ i : Fin 3, Q.played i.succ = {a i.succ} := fun i => by
    rw [hQd, PubState.step_played, hact,
      Function.update_of_ne (Fin.succ_ne_zero i), hpl']
  have hQvo : ∀ i : Fin 3, Q.voids i.succ = if i ∈ V then {q} else ∅ := by
    intro i
    rw [hQd, PubState.step_voids, P.voidsAfter_lead _ (by rw [htr]; rfl), hvo]
    change (if _ ∧ ¬ δ.effMem _ (δ.ledSuit (a ℓ))
      then {δ.ledSuit (a ℓ)} else ∅) = _
    rw [hlead]
    simp only [hfol i, Fin.isLt, true_and, not_not]
  have hQδ : Q.declaration = δ :=
    (P.step_declaration t).trans (PubState.replay_declaration K ds)
  have hYδ : Y.declaration = δ := hC'.declaration.symm.trans hQδ
  have hYh : Y.hands Y.actor = (g 0 ∪ B 0) \ {a (Fin.succ 0)} := by
    rw [hC'.hands, ← hC'.actor, hQa]
    change ω.hands (Fin.succ 0) \ Q.played (Fin.succ 0) = _
    rw [hωg, hQpl]
  have hyh : y ∈ Y.hands Y.actor := by
    rw [hYh]
    exact Finset.mem_sdiff.mpr ⟨Finset.mem_union_left _
      ((hg 0 y).mpr (Or.inr ⟨rfl, rfl⟩)), fun h =>
        hay _ (Finset.mem_singleton.mp h).symm⟩
  have hYt : Y.trick.head? = some (0, t) := by
    rw [← hC'.trick, hQt]
    rfl
  have hylegal : y ∈ Y.legalSet := by
    by_cases hne : (Y.followSet t).Nonempty
    · rw [Y.legalSet_follow hYt hne]
      refine Finset.mem_filter.mpr ⟨hyh, ?_⟩
      by_contra hyt
      obtain ⟨e, he⟩ := hne
      obtain ⟨he, het⟩ := Finset.mem_filter.mp he
      rw [hYδ] at hyt het
      rw [hYh] at he
      obtain ⟨he, hea⟩ := Finset.mem_sdiff.mp he
      rcases Finset.mem_union.mp he with he | he
      · rcases (hg 0 e).mp he with rfl | ⟨-, rfl⟩
        · exact hea (Finset.mem_singleton_self _)
        · exact hyt het
      · exact hBv 0 _ (mem_answerVoids.mpr (Or.inr ⟨rfl, hyt, rfl⟩)) e he het
    · rw [Y.legalSet_slough hYt hne]
      exact hyh
  refine compile_mem_of_record (K := K) (ds := (ds ++ [t]) ++ [y]) (g := g) hω
    ((PlayState.legalFrom_append _ _ _).mpr ⟨hds', hylegal, trivial⟩) rfl
    (fun i => ?_) (fun i => ?_) (Finset.sdiff_union_of_subset hgU) hgk
  · have hne : i ≠ 0 → i.succ ≠ (1 : Seat) := fun hi h =>
      hi (Fin.succ_injective _ (h : i.succ = Fin.succ 0))
    rw [PubState.replay_snoc, hQ, PubState.step_played, hQa]
    by_cases hi : i = 0
    · subst hi
      change Function.update Q.played 1 (insert y (Q.played 1)) 1 = _
      rw [Function.update_self]
      exact (congrArg (insert y) (hQpl 0)).trans (if_pos rfl).symm
    · rw [Function.update_of_ne (hne hi), hQpl]
      exact (if_neg hi).symm
  · have hne : i ≠ 0 → i.succ ≠ (1 : Seat) := fun hi h =>
      hi (Fin.succ_injective _ (h : i.succ = Fin.succ 0))
    have hhd : Q.trick.head? = some (0, t) := by rw [hQt]; rfl
    rw [PubState.replay_snoc, hQ, PubState.step_voids]
    unfold answerVoids
    by_cases hf : δ.effMem y (δ.ledSuit t)
    · rw [Q.voidsAfter_follow _ hhd (by rw [hQδ]; exact hf), hQvo,
        if_neg (c := i = 0 ∧ ¬ δ.effMem y (δ.ledSuit t)) fun h => h.2 hf,
        Finset.union_empty]
    · rw [Q.voidsAfter_slough _ hhd (by rw [hQδ]; exact hf), hQa, hQδ]
      by_cases hi : i = 0
      · subst hi
        change Function.update Q.voids 1 (insert _ (Q.voids 1)) 1 = _
        rw [Function.update_self, if_pos (show (0 : Fin 3) = 0 ∧ _ from ⟨rfl, hf⟩),
          Finset.union_comm]
        exact congrArg (insert (δ.ledSuit t)) (hQvo 0)
      · rw [Function.update_of_ne (hne hi), hQvo,
          if_neg (c := i = 0 ∧ ¬ δ.effMem y (δ.ledSuit t)) fun h => hi h.1, Finset.union_empty]

/-- The seats that follow: the hidden ones outside `V`, and the viewer if
`b`. -/
private def followers (V : Finset (Fin 3)) (b : Bool) : Finset Seat :=
  Finset.univ.filter fun s => (s = 0 ∧ b = true) ∨ ∃ i, s = i.succ ∧ i ∉ V

private theorem card_followers : ∀ (V : Finset (Fin 3)) (b : Bool),
    ((followers V b).erase 0).card = Vᶜ.card
      ∧ ((followers V b)ᶜ.erase 0).card = V.card
      ∧ (followers V b).card = Vᶜ.card + b.toNat
      ∧ (∀ i : Fin 3, i.succ ∈ followers V b ↔ i ∉ V)
      ∧ ((0 : Seat) ∈ followers V b ↔ b = true) := by
  decide

/-- Every system that passes the test is reachable. -/
theorem compile_voidCells_mem_of_answered {U : Finset Domino}
    {δ : Declaration} {q : Suit} {V : Finset (Fin 3)} {t y : Domino}
    (hA : Answered U δ q V t y)
    (hC : (voidCells (leadCap 0) U δ (answerVoids δ q V t y)).Feasible) :
    (voidCells (leadCap 0) U δ (answerVoids δ q V t y)).compile
      ∈ reachableSupports 0 := by
  have hS : Uᶜ.card = 11 := by
    have h1 : ∑ i, leadCap 0 i = U.card := hC.elim fun B hB => by
      rw [show U = Finset.univ.biUnion B from hB.2.2.symm,
        Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij]
      exact Finset.sum_congr rfl fun i _ => (hB.1 i).2.symm
    have h2 : ∑ i, leadCap 0 i = 17 := by decide
    rw [Finset.card_compl, Domino.card_domino, ← h1, h2]
  obtain ⟨W, hW⟩ : ∃ W, W = insert t (insert y U) := ⟨_, rfl⟩
  have hmW : ∀ d, d ∉ W ↔ d ≠ t ∧ d ≠ y ∧ d ∉ U := fun d => by
    simp [hW]
  have hWc : 9 ≤ Wᶜ.card := by
    have h1 : W.card ≤ U.card + 2 := by
      rw [hW]
      exact (Finset.card_insert_le _ _).trans
        (Nat.succ_le_succ (Finset.card_insert_le _ _))
    rw [Finset.card_compl] at hS ⊢
    omega
  have hF := hA.first
  have hsp := hA.spare
  rw [← hW] at hF hsp
  obtain ⟨c, hc⟩ := hF.lead
  obtain ⟨hcq, hcW⟩ := Finset.mem_sdiff.mp hc
  have hcq := Declaration.mem_leadFiber.mp hcq
  have hmA : ∀ d, d ∈ δ.effSuit q \ W ↔ δ.effMem d q ∧ d ∉ W := fun d => by
    rw [Finset.mem_sdiff, Declaration.mem_effSuit]
  have hcA : c ∈ δ.effSuit q \ W :=
    (hmA c).mpr ⟨hcq ▸ δ.effMem_ledSuit c, hcW⟩
  have hAW : δ.effSuit q \ W ⊆ Wᶜ := fun d hd =>
    Finset.mem_compl.mpr ((hmA d).mp hd).2
  have hc1 : 0 < δ.tier q c := hcq ▸ δ.tier_ledSuit_pos c
  -- tiles for the first trick
  obtain ⟨a, hai, haW, ⟨ℓ, hℓ⟩, hfol, h0, hwin⟩ : ∃ a : Seat → Domino,
      Function.Injective a ∧ (∀ s, a s ∈ Wᶜ) ∧ (∃ ℓ, a ℓ = c)
        ∧ (∀ i : Fin 3, δ.effMem (a i.succ) q ↔ i ∉ V)
        ∧ (δ.effMem (a 0) q ∨ ¬ δ.effMem t q
          ∧ ∀ e ∉ W, δ.effMem e q → ∃ i : Fin 3, e = a i.succ)
        ∧ ∀ s, s ≠ 0 → δ.key q (a s) < δ.key q (a 0) := by
    rcases hF.won with ⟨hlt, hZ⟩ | ⟨hqc, ⟨r, hr⟩, hle⟩
    · -- the viewer follows with the best tile, or leads `c` if no hidden seat
      -- follows
      obtain ⟨c1, c2, -, hmem, hmem0⟩ := card_followers V true
      obtain ⟨x, hxA, hx, hmax⟩ := exists_top (δ := δ) (q := q) hcA hc1
      have hxq := ((hmA x).mp hxA).1
      have hbZ : ∀ x, δ.effMem x q →
          ∀ e ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called,
            δ.key q e < δ.key q x := by
        intro x hx e he
        obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp he
        refine key_lt ?_
        rw [tier_zero (fun h => h2 (Declaration.mem_effSuit.mpr h))
          fun h => (Finset.mem_sdiff.mp h1).2 (Declaration.mem_effSuit.mpr h)]
        by_cases hxc : δ.effMem x .called
        · rw [tier_two hxc]
          omega
        · rw [tier_one hxc hx]
          omega
      have hZW : (Wᶜ \ δ.effSuit q) \ δ.effSuit .called ⊆ Wᶜ :=
        Finset.sdiff_subset.trans Finset.sdiff_subset
      have hZq : ∀ e ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called,
          ¬ δ.effMem e q := fun e he h =>
        (Finset.mem_sdiff.mp (Finset.mem_sdiff.mp he).1).2
          (Declaration.mem_effSuit.mpr h)
      obtain ⟨A, x, hAs, hxA, hcA, hcard, hl, hbA⟩ :
          ∃ (A : Finset Domino) (x : Domino), A ⊆ δ.effSuit q \ W ∧ x ∈ A
            ∧ c ∈ A ∧ Vᶜ.card ≤ (A.erase x).card
            ∧ (c = x ∨ 0 < Vᶜ.card)
            ∧ ∀ e ∈ A, e ≠ x → δ.key q e < δ.key q x := by
        by_cases hv : 0 < Vᶜ.card
        · refine ⟨_, x, subset_rfl, hxA, hcA, ?_, Or.inr hv, hmax⟩
          rw [Finset.card_erase_of_mem hxA]
          omega
        · exact ⟨{c}, c, Finset.singleton_subset_iff.mpr hcA,
            Finset.mem_singleton_self c, Finset.mem_singleton_self c,
            (Nat.eq_zero_of_not_pos hv).le.trans (Nat.zero_le _), Or.inl rfl,
            fun e he h => absurd (Finset.mem_singleton.mp he) h⟩
      have hAq : ∀ e ∈ A, δ.effMem e q := fun e he => ((hmA e).mp (hAs he)).1
      obtain ⟨a, hai, haS, haℓ, ha0, haF, haZ, -, hwin⟩ :=
        exists_first_plays (δ.key q) (w := 0) (F := followers V true)
          (hAs.trans hAW) hZW
          (Finset.disjoint_left.mpr fun e he h => hZq e h (hAq e he))
          (hAW (hAs hxA)) (fun h => hZq x h (hAq x hxA))
          (iff_of_true (hmem0.mpr rfl) hxA) hcA (by rw [c1]; exact hcard)
          (by rw [c2]; exact hZ)
          (hl.imp_right fun h => Finset.card_pos.mp (by rw [c1]; exact h))
          hbA (hbZ x (hAq x hxA))
      refine ⟨a, hai, haS, haℓ, fun i => ?_, Or.inl ?_, hwin⟩
      · rw [← hmem i, ← haF]
        refine ⟨fun h => ?_, hAq _⟩
        by_contra hn
        exact hZq _ (haZ _ (Fin.succ_ne_zero i) fun h' => hn ((haF _).mpr h')) h
      · rw [ha0]
        exact hAq x hxA
    · -- the viewer trumps
      obtain ⟨c1, c2, c3, hmem, hmem0⟩ := card_followers V false
      obtain ⟨hrc, hrW⟩ := Finset.mem_sdiff.mp hr
      have hrc := Declaration.mem_effSuit.mp hrc
      obtain ⟨x, hxW, hx, hmax⟩ := exists_top (δ := δ) (q := q)
        (Finset.mem_compl.mpr hrW) (by rw [tier_two hrc]; omega)
      have hxq : ¬ δ.effMem x q := fun h => by
        rw [tier_two hrc, tier_one (not_called _ _ _ hqc h) h] at hx
        omega
      have hxA : x ∉ δ.effSuit q \ W := fun h => hxq ((hmA x).mp h).1
      have hV3 : V.card + Vᶜ.card = 3 := by
        simp [V.card_add_card_compl]
      have hAp : 0 < (δ.effSuit q \ W).card := Finset.card_pos.mpr ⟨c, hcA⟩
      have hsum := Finset.card_sdiff_add_card_eq_card hAW
      obtain ⟨a, hai, haS, haℓ, -, haF, -, hall, hwin⟩ :=
        exists_first_plays (δ.key q) (w := 0) (F := followers V false)
          (Z := (Wᶜ \ (δ.effSuit q \ W)).erase x) hAW
          ((Finset.erase_subset _ _).trans Finset.sdiff_subset)
          (Finset.disjoint_of_subset_right (Finset.erase_subset _ _)
            Finset.disjoint_sdiff) hxW (Finset.notMem_erase _ _)
          (iff_of_false (fun h => by simpa using hmem0.mp h) hxA) hcA
          (by
            rw [c1, Finset.erase_eq_of_notMem hxA]
            exact hF.supply)
          (by
            rw [c2, Finset.card_erase_of_mem
              (Finset.mem_sdiff.mpr ⟨hxW, hxA⟩)]
            omega)
          (Or.inr (Finset.card_pos.mp (by omega)))
          (fun e he => hmax e (hAW he)) (fun e he => by
            obtain ⟨h1, h2⟩ := Finset.mem_erase.mp he
            exact hmax e (Finset.mem_sdiff.mp h2).1 h1)
      refine ⟨a, hai, haS, haℓ, fun i => ?_, Or.inr ⟨fun h =>
        absurd (hsp h) (not_lt.mpr hle), fun e he heq => ?_⟩, hwin⟩
      · rw [← hmem i, ← haF, hmA]
        exact ⟨fun h => ⟨h, Finset.mem_compl.mp (haS _)⟩, And.left⟩
      · obtain ⟨s, hs, rfl⟩ := hall (by rw [c3]; exact hle) e
          ((hmA e).mpr ⟨heq, he⟩)
        obtain ⟨i, rfl⟩ := Fin.exists_succ_eq.mpr fun h : s = 0 => by
          simpa using hmem0.mp (h ▸ hs)
        exact ⟨i, rfl⟩
  have haW' := fun s => (hmW _).mp (Finset.mem_compl.mp (haW s))
  refine compile_mem_of_answer hC ℓ a (fun s => (haW' s).2.2) hA.led hA.answer
    hA.ne hai (fun s => (haW' s).1) (fun s => (haW' s).2.1) (hℓ ▸ hcq) hfol
    hA.void (h0.imp_right fun ⟨htq, h⟩ e he heq => ?_) hwin
  by_cases hey : e = y
  · exact Or.inl hey
  · exact Or.inr (h e ((hmW e).mpr ⟨fun h => htq (h ▸ heq), hey, he⟩) heq)

/-- OPEN-12 at capacities `(5,6,6)`: when one trick is complete and the left
is the only hidden seat that has played to the next, `SecondAnswer` decides
reachability, for every viewer. -/
theorem mem_reachableSupports_iff_secondAnswer {m : Seat}
    {N : SupportNF (Fin 3) Domino} (hk : N.decode.cap = leadCap 0) :
    N ∈ reachableSupports m ↔ N.SecondAnswer := by
  constructor
  · rintro ⟨h, rfl⟩
    have hdec : h.code.decode = h.cells.red :=
      CellSys.decode_compile (Fintype.card_fin 3) h.feasible
    have hcap : h.code.decode.cap = h.cells.cap := by rw [hdec]; rfl
    have hpool : h.code.decode.pool = h.cells.pool := by rw [hdec]; rfl
    have hk := hcap ▸ hk
    unfold SupportNF.SecondAnswer SupportNF.SecondLead
    rw [hpool]
    obtain ⟨A, y, H, hy, hcur⟩ := h.exists_first_trick hk
    rcases leader_cases h.state.leader m
        ⟨h.state.trick.length, by have := H.len; omega⟩
        ((H.turn.exists_mem_iff _).mp ⟨y, hy⟩) (fun i hi hlt =>
          ((H.turn.exists_mem_iff _).mpr hlt).elim (hcur i hi)) with hl | hl
    · obtain ⟨δ, q, V, hV, hcells⟩ := h.exists_won hk (Or.inr hl)
      exact Or.inl ⟨δ, q, V, hV, hcells ▸ h.feasible,
        congrArg CellSys.compile hcells.symm⟩
    · obtain ⟨δ, q, V, t, y, hA, hcells⟩ := h.exists_answered hk hl
      exact Or.inr ⟨δ, q, V, t, y, hA, hcells ▸ h.feasible,
        congrArg CellSys.compile hcells.symm⟩
  · rw [reachableSupports_eq m 0]
    rintro (⟨δ, q, V, hV, hC, hN⟩ | ⟨δ, q, V, t, y, hA, hC, hN⟩)
    · rw [← hN]
      exact compile_oneVoid_mem_of_won hV hC
    · rw [← hN]
      exact compile_voidCells_mem_of_answered hA hC

end Texas42
