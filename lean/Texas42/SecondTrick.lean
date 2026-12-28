/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SecondLead

/-!
# Texas 42 — one short test for the whole second trick

OPEN-12 (wiki `reachability`), whenever some hidden seats have played two
tiles and the others one: seven capacity profiles, `(6,5,6)`, `(6,6,5)`,
`(5,6,6)`, `(5,6,5)`, `(6,5,5)`, `(5,5,6)` and `(5,5,5)`. For the first two
`SecondLead` has a shorter test, which names no tiles.

Seat `w` has won the first trick and led to the second. The test names the
tiles that `w` and the hidden seats of `S` have played to the second trick,
and the seats `F` that followed in the first (`SecondTrick`):

* the named tiles are seen and distinct, and a seat that showed a void in the
  first trick has not played that suit in the second;
* the *other* seen tiles suffice for a first trick, led in `q`, in which just
  the seats of `F` follow and `w` wins.

The viewer is a seat like the others, except that its hand is seen: if it did
not follow, no tile of `q` is left over. A tile it played to the second trick
without leading needs no condition, because it always has a legal play and
its own tiles are all seen.

`mem_reachableSupports_iff_secondTrick` proves the test exact for every
viewer.
-/

namespace Texas42

/-- The capacities when one trick is complete and the hidden seats of `S`
have played to the next. -/
def midCap (S : Finset (Fin 3)) (i : Fin 3) : ℕ := if i ∈ S then 5 else 6

/-- The seats whose tile in the second trick is named: its leader `w` and
the hidden seats of `S`. -/
def namedSeats (S : Finset (Fin 3)) (w : Seat) : Finset Seat :=
  insert w (S.image Fin.succ)

/-- The unseen tiles and the named ones. -/
def besides (U : Finset Domino) (S : Finset (Fin 3)) (w : Seat)
    (b : Seat → Domino) : Finset Domino :=
  U ∪ (namedSeats S w).image b

/-- The seats of `F` followed in a first trick led in `q`, seat `w` won it
and led `b w`, and hidden seat `i ∈ S` has played `b (i + 1)` since. -/
structure SecondTrick (U : Finset Domino) (δ : Declaration) (q : Suit)
    (F : Finset Seat) (S : Finset (Fin 3)) (w : Seat) (b : Seat → Domino) :
    Prop where
  /-- The seats of `S` are those whose turn has come. -/
  turn : ∃ n ≤ 4, 0 < n ∧ ∀ i : Fin 3, i ∈ S ↔ (i.succ - w).val < n
  seen : ∀ s ∈ namedSeats S w, b s ∉ U
  inj : ∀ s ∈ namedSeats S w, ∀ s' ∈ namedSeats S w, b s = b s' → s = s'
  /-- A void shown in the first trick is kept. -/
  kept : ∀ s ∈ namedSeats S w, s ∉ F → ¬ δ.effMem (b s) q
  /-- The other seen tiles make up the first trick: a lead; -/
  lead : (δ.leadFiber q \ besides U S w b).Nonempty
  /-- one tile for each follower; -/
  supply : F.card ≤ (δ.effSuit q \ besides U S w b).card
  /-- all of them played, if the viewer did not follow; -/
  spare : 0 ∉ F → (δ.effSuit q \ besides U S w b).card ≤ F.card
  /-- a winner that followed was not trumped; -/
  unbeaten : w ∈ F → Fᶜ.card
    ≤ (((besides U S w b)ᶜ \ δ.effSuit q) \ δ.effSuit .called).card
  /-- a winner that did not follow played a trump. -/
  ruffed : w ∉ F →
    q ≠ .called ∧ (δ.effSuit .called \ besides U S w b).Nonempty

/-- What the two tricks have shown. -/
def trickVoids (δ : Declaration) (q : Suit) (F : Finset Seat)
    (S : Finset (Fin 3)) (w : Seat) (b : Seat → Domino) (i : Fin 3) :
    Finset Suit :=
  (if i.succ ∈ F then ∅ else {q})
    ∪ if i ∈ S ∧ ¬ δ.effMem (b i.succ) (δ.ledSuit (b w))
      then {δ.ledSuit (b w)} else ∅

/-- The test, when the hidden seats of `S` have played to the second trick.
It reads only the support. -/
def SupportNF.SecondTrick (N : SupportNF (Fin 3) Domino)
    (S : Finset (Fin 3)) : Prop :=
  ∃ δ q F w b, Texas42.SecondTrick N.decode.pool δ q F S w b
    ∧ (voidCells (midCap S) N.decode.pool δ (trickVoids δ q F S w b)).Feasible
    ∧ (voidCells (midCap S) N.decode.pool δ (trickVoids δ q F S w b)).compile
      = N

private theorem mem_trickVoids {δ : Declaration} {q r : Suit}
    {F : Finset Seat} {S : Finset (Fin 3)} {w : Seat} {b : Seat → Domino}
    {i : Fin 3} : r ∈ trickVoids δ q F S w b i
      ↔ (i.succ ∉ F ∧ r = q)
        ∨ (i ∈ S ∧ ¬ δ.effMem (b i.succ) r ∧ r = δ.ledSuit (b w)) := by
  unfold trickVoids
  rw [Finset.mem_union]
  refine or_congr (by split_ifs with h <;> simp [h]) ?_
  split_ifs with h
  · rw [Finset.mem_singleton]
    exact ⟨fun hr => ⟨h.1, hr ▸ h.2, hr⟩, fun hr => hr.2.2⟩
  · simp only [Finset.notMem_empty, false_iff]
    exact fun hr => h ⟨hr.1, hr.2.2 ▸ hr.2.1⟩

private theorem succ_mem_namedSeats {S : Finset (Fin 3)} {w : Seat}
    {i : Fin 3} (hi : i ∈ S) : i.succ ∈ namedSeats S w :=
  Finset.mem_insert_of_mem (Finset.mem_image_of_mem _ hi)

private theorem notMem_besides {U : Finset Domino} {S : Finset (Fin 3)}
    {w : Seat} {b : Seat → Domino} {d : Domino} : d ∉ besides U S w b
      ↔ d ∉ U ∧ ∀ s ∈ namedSeats S w, b s ≠ d := by
  simp [besides]

/-! ## Necessity -/

private theorem hiddenSeat_zero : ∀ i : Fin 3, hiddenSeat 0 i = i.succ := by
  decide

/-- With capacities `midCap S` there are a first trick `A` and a second `B`,
which may be the current one, and no hidden seat has played since. -/
theorem LegalView.exists_two_tricks (h : LegalView 0) {S : Finset (Fin 3)}
    (hS : S.Nonempty) (hk : h.cells.cap = midCap S) :
    ∃ Ts A B LA LB, h.state.History Ts ∧ A ∈ Ts
      ∧ B ∈ h.state.trick :: Ts ∧ A ≠ B ∧ A.length = 4 ∧ InTurn LA A
      ∧ InTurn LB B ∧ PlayState.trickWinner h.state.declaration A = LB
      ∧ (∀ i : Fin 3, i ∈ S ↔ (i.succ - LB).val < B.length)
      ∧ (∀ T ∈ h.state.trick :: Ts, T = A ∨ T = B
        ∨ ∀ (i : Fin 3) d, (i.succ, d) ∉ T)
      ∧ ∀ T ∈ h.state.trick :: Ts, T ≠ A → ∀ p s d e, A.head? = some p →
        (s, d) ∈ A →
          ¬ h.state.declaration.effMem d (h.state.declaration.ledSuit p.2) →
            (s, e) ∈ T →
              ¬ h.state.declaration.effMem e
                (h.state.declaration.ledSuit p.2) := by
  obtain ⟨Ts, H⟩ := h.reachable.exists_history
  have hcap : ∀ i : Fin 3, midCap S i = 7
      - ((if (i.succ - h.state.leader).val < h.state.trick.length
        then 1 else 0) + Ts.length) := fun i => by
    rw [← H.card_played, ← hk, ← hiddenSeat_zero]
    exact h.ctx.hiddenSys_cap h.state i
  obtain ⟨j, hj⟩ := hS
  have hcj := hcap j
  rw [midCap, if_pos hj] at hcj
  have hne : ∀ A, A ∈ Ts → h.state.trick ≠ A := by
    intro A hA hh
    have h4 := (H.full A hA).1
    have := H.len
    rw [hh] at this
    omega
  rcases Ts with - | ⟨A, _ | ⟨A', _ | ⟨C, R⟩⟩⟩
  · simp only [List.length_nil] at hcj
    split_ifs at hcj <;> omega
  · -- the current trick is the second
    obtain ⟨h4, LA, hA⟩ := H.full A List.mem_cons_self
    refine ⟨[A], A, h.state.trick, LA, h.state.leader, H, List.mem_cons_self,
      List.mem_cons_self, (hne A List.mem_cons_self).symm, h4, hA, H.turn,
      H.won.1, fun i => ?_, fun T hT => ?_, fun T hT hTA => ?_⟩
    · have := hcap i
      simp only [midCap, List.length_singleton] at this
      split_ifs at this with h1 h2 h2
      · exact iff_of_true h1 h2
      · omega
      · omega
      · exact iff_of_false h1 h2
    · rcases List.mem_cons.mp hT with rfl | hT
      · exact Or.inr (Or.inl rfl)
      · exact Or.inl (List.mem_singleton.mp hT)
    · rcases List.mem_cons.mp hT with rfl | hT
      · exact (List.pairwise_cons.mp H.ordered).1 A List.mem_cons_self
      · exact absurd (List.mem_singleton.mp hT) hTA
  · -- two tricks are complete, `A` the later
    obtain ⟨h4, LA, hA⟩ := H.full A' (by simp)
    obtain ⟨h4', -⟩ := H.full A (by simp)
    obtain ⟨-, L', hL', hw, -⟩ := H.won
    have hcur : ∀ i : Fin 3,
        ¬ (i.succ - h.state.leader).val < h.state.trick.length := by
      intro i hi
      have := hcap i
      rw [if_pos hi] at this
      simp only [midCap, List.length_cons, List.length_nil] at this
      split_ifs at this <;> omega
    have hord := List.pairwise_cons.mp H.ordered
    refine ⟨[A, A'], A', A, LA, L', H, by simp, by simp, fun hh => ?_, h4,
      hA, hL', hw, fun i => ?_, fun T hT => ?_, fun T hT hTA => ?_⟩
    · obtain ⟨d, hd⟩ := H.exists_mem_full (T := A) (by simp) 0
      have hn := H.nodup
      subst hh
      simp only [List.flatten_cons, List.map_append] at hn
      have h2 := (List.nodup_append.mp (List.nodup_append.mp hn).2.1).2.2
      exact absurd rfl (h2 d (List.mem_map.mpr ⟨_, hd, rfl⟩) d
        (List.mem_append_left _ (List.mem_map.mpr ⟨_, hd, rfl⟩)))
    · refine iff_of_true ?_ (h4' ▸ (i.succ - L').isLt)
      have := hcap i
      rw [if_neg (hcur i)] at this
      simp only [midCap, List.length_cons, List.length_nil] at this
      by_contra hi
      rw [if_neg hi] at this
      omega
    · rcases List.mem_cons.mp hT with rfl | hT
      · exact Or.inr (Or.inr fun i d hd =>
          hcur i ((H.turn.exists_mem_iff _).mp ⟨d, hd⟩))
      · rcases List.mem_cons.mp hT with rfl | hT
        · exact Or.inr (Or.inl rfl)
        · exact Or.inl (List.mem_singleton.mp hT)
    · rcases List.mem_cons.mp hT with rfl | hT
      · exact hord.1 A' (by simp)
      · rcases List.mem_cons.mp hT with rfl | hT
        · exact (List.pairwise_cons.mp hord.2).1 A' (by simp)
        · exact absurd (List.mem_singleton.mp hT) hTA
  · simp only [List.length_cons] at hcj
    split_ifs at hcj <;> omega

/-- When the hidden seats of `S` have played to the second trick, the two
tricks satisfy `SecondTrick`. -/
theorem LegalView.exists_secondTrick (h : LegalView 0) {S : Finset (Fin 3)}
    (hS : S.Nonempty) (hk : h.cells.cap = midCap S) :
    ∃ δ q F w b, SecondTrick h.cells.pool δ q F S w b
      ∧ h.cells = voidCells (midCap S) h.cells.pool δ
        (trickVoids δ q F S w b) := by
  obtain ⟨Ts, A, B, ℓ, w, H, hA, hB, hAB, h4, hLA, hLB, hwon, hSB, hall,
    hord⟩ := h.exists_two_tricks hS hk
  have hsound : ∀ q ∈ h.state.voids 0, ∀ e ∈ h.ctx.hand h.state,
      ¬ h.state.declaration.effMem e q := by
    obtain ⟨ω, hω, hds⟩ := h.legal
    have hC := Coheres.replay ω h.contract hds
    intro q hq e he
    have := hC.voids_sound 0 q hq e (by
      rw [hC.hands, hω]
      exact he)
    rwa [← hC.declaration] at this
  set P := h.state with hP
  have hout : ∀ s, ∀ d ∈ P.played s, d ∉ h.cells.pool := fun s d hd =>
    h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  have hA' : A ∈ P.trick :: Ts := List.mem_cons_of_mem _ hA
  -- the tiles of the first trick
  obtain ⟨p, hp⟩ : ∃ p, A.head? = some p := by
    rcases hh : A with - | ⟨p, A''⟩
    · rw [hh] at h4
      cases h4
    · exact ⟨p, rfl⟩
  obtain ⟨q, hq⟩ : ∃ q, q = P.declaration.ledSuit p.2 := ⟨_, rfl⟩
  have hpA : (p.1, p.2) ∈ A := List.mem_of_mem_head? hp
  obtain ⟨a, ha⟩ : ∃ a : Seat → Domino, ∀ s, (s, a s) ∈ A :=
    ⟨fun s => (H.exists_mem_full hA s).choose,
      fun s => (H.exists_mem_full hA s).choose_spec⟩
  have ha' : ∀ s d, (s, d) ∈ A → d = a s := fun s d hd =>
    hLA.unique hd (ha s)
  have hinj : Function.Injective a := fun s s' hs =>
    (H.tile_unique hA' hA' (ha s) (hs ▸ ha s')).1
  -- the named tiles of the second
  have hB0 : 0 < B.length := by
    obtain ⟨i, hi⟩ := hS
    have := (hSB i).mp hi
    omega
  obtain ⟨b, hb⟩ : ∃ b : Seat → Domino, ∀ s, (s - w).val < B.length →
      (s, b s) ∈ B := by
    classical
    refine ⟨fun s => if hs : ∃ d, (s, d) ∈ B then hs.choose else a s,
      fun s hs => ?_⟩
    have hs := (hLB.exists_mem_iff s).mpr hs
    beta_reduce
    rw [dif_pos hs]
    exact hs.choose_spec
  have hbn : ∀ s ∈ namedSeats S w, (s, b s) ∈ B := by
    intro s hs
    rcases Finset.mem_insert.mp hs with rfl | hs
    · exact hb _ (by rw [sub_self]; exact hB0)
    · obtain ⟨i, hi, rfl⟩ := Finset.mem_image.mp hs
      exact hb _ ((hSB i).mp hi)
  have hbw : (w, b w) ∈ B := hbn w (Finset.mem_insert_self _ _)
  obtain ⟨p', hp'⟩ : ∃ p', B.head? = some p' := by
    rcases hh : B with - | ⟨p', B''⟩
    · rw [hh] at hB0
      cases hB0
    · exact ⟨p', rfl⟩
  have hpb : p'.2 = b w := by
    have h1 : (p'.1, p'.2) ∈ B := List.mem_of_mem_head? hp'
    rw [hLB.head_fst hp'] at h1
    exact hLB.unique h1 hbw
  have haW : ∀ s, a s ∉ besides h.cells.pool S w b := fun s =>
    notMem_besides.mpr ⟨hout _ _ (H.mem_played hA' (ha s)), fun s' hs' hh =>
      hAB (H.tile_unique hA' hB (ha s) (hh ▸ hbn s' hs')).2⟩
  -- `w` won the first trick
  have hbeat : ∀ s,
      P.declaration.key q (a s) ≤ P.declaration.key q (a w) := by
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := P.declaration) hp
    rw [hwon] at hd
    rw [ha' _ _ hd, ← hq] at hmax
    exact fun s => hmax _ (ha s)
  let F : Finset Seat := Finset.univ.filter fun s =>
    P.declaration.effMem (a s) q
  have hF : ∀ s, s ∈ F ↔ P.declaration.effMem (a s) q := fun s => by
    simp [F]
  have hlater : ∀ T ∈ P.trick :: Ts, T ≠ A → ∀ s ∉ F, ∀ e, (s, e) ∈ T →
      ¬ P.declaration.effMem e q := by
    intro T hT hTA s hs e he
    rw [hq]
    exact hord T hT hTA p s (a s) e hp (ha s)
      (hq ▸ fun hn => hs ((hF s).mpr hn)) he
  have hFQ : F.image a
      ⊆ P.declaration.effSuit q \ besides h.cells.pool S w b := by
    intro d hd
    obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp hd
    exact Finset.mem_sdiff.mpr
      ⟨Declaration.mem_effSuit.mpr ((hF s).mp hs), haW s⟩
  refine ⟨P.declaration, q, F, w, b, ⟨⟨B.length, hLB.1, hB0, hSB⟩,
    fun s hs => hout _ _ (H.mem_played hB (hbn s hs)),
    fun s hs s' hs' hss =>
      (H.tile_unique hB hB (hbn s hs) (hss ▸ hbn s' hs')).1,
    fun s hs hsF => hlater B hB hAB.symm s hsF _ (hbn s hs),
    ⟨p.2, Finset.mem_sdiff.mpr
      ⟨Declaration.mem_leadFiber.mpr hq.symm, ?_⟩⟩, ?_, fun h0 => ?_,
    fun hw => ?_, fun hw => ?_⟩, ?_⟩
  · rw [ha' _ _ hpA]
    exact haW _
  · rw [← Finset.card_image_of_injective F hinj]
    exact Finset.card_le_card hFQ
  · -- a viewer void in `q` has no tile of `q` left
    have hvo : q ∈ P.voids 0 := (H.voids _ _).mpr ⟨A, hA', p, a 0, hp,
      hq.symm, ha 0, fun hn => h0 ((hF 0).mpr hn)⟩
    rw [← Finset.card_image_of_injective F hinj]
    refine Finset.card_le_card fun d hd => ?_
    obtain ⟨hdq, hd⟩ := Finset.mem_sdiff.mp hd
    have hdq := Declaration.mem_effSuit.mp hdq
    obtain ⟨hdU, hdb⟩ := notMem_besides.mp hd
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
    obtain ⟨T, hT, hdT⟩ := (H.played s d).mp hs
    by_cases hTA : T = A
    · subst hTA
      obtain rfl := ha' s d hdT
      exact Finset.mem_image_of_mem a ((hF s).mpr hdq)
    · induction s using Fin.cases with
      | zero => exact absurd hdq (hlater T hT hTA 0 h0 d hdT)
      | succ i =>
          rcases hall T hT with hh | rfl | hh
          · exact absurd hh hTA
          · have hi := (hSB i).mpr ((hLB.exists_mem_iff _).mp ⟨d, hdT⟩)
            exact absurd (hLB.unique (hbn _ (succ_mem_namedSeats hi)) hdT)
              (hdb _ (succ_mem_namedSeats hi))
          · exact absurd hdT (hh i d)
  · -- nobody trumped a winner that followed
    refine Finset.card_le_card_of_injOn a (fun s hs => ?_) hinj.injOn
    have hsq : ¬ P.declaration.effMem (a s) q := fun hn =>
      Finset.mem_compl.mp (Finset.mem_coe.mp hs) ((hF s).mpr hn)
    refine Finset.mem_coe.mpr (Finset.mem_sdiff.mpr ⟨Finset.mem_sdiff.mpr
      ⟨Finset.mem_compl.mpr (haW s),
        fun h => hsq (Declaration.mem_effSuit.mp h)⟩, fun h => ?_⟩)
    have hc := Declaration.mem_effSuit.mp h
    have h1 := tier_le (hbeat s)
    by_cases hqc : q = .called
    · exact hsq (hqc ▸ hc)
    have hwq := (hF w).mp hw
    rw [tier_two hc, tier_one (not_called _ _ _ hqc hwq) hwq] at h1
    omega
  · have hwq : ¬ P.declaration.effMem (a w) q := fun hn => hw ((hF w).mpr hn)
    have hcal : P.declaration.effMem (a w) .called := by
      by_contra hc
      have h1 := tier_le (hbeat p.1)
      rw [tier_zero hc hwq, ← ha' _ _ hpA, hq] at h1
      have := P.declaration.tier_ledSuit_pos p.2
      omega
    exact ⟨fun h => hwq (h ▸ hcal), ⟨a w, Finset.mem_sdiff.mpr
      ⟨Declaration.mem_effSuit.mpr hcal, haW w⟩⟩⟩
  · refine CellSys.cellSys_ext rfl (funext fun i => ?_) hk
    have : P.voids i.succ = trickVoids P.declaration q F S w b i := by
      ext r
      rw [mem_trickVoids, H.voids]
      constructor
      · rintro ⟨T, hT, x, d, hx, rfl, hd, hne⟩
        rcases hall T hT with rfl | rfl | hh
        · obtain rfl := Option.some.inj (hp.symm.trans hx)
          obtain rfl := ha' _ _ hd
          exact Or.inl ⟨fun hn => hne (hq ▸ (hF _).mp hn), hq.symm⟩
        · obtain rfl := Option.some.inj (hp'.symm.trans hx)
          have hi := (hSB i).mpr ((hLB.exists_mem_iff _).mp ⟨d, hd⟩)
          obtain rfl := hLB.unique hd (hbn _ (succ_mem_namedSeats hi))
          exact Or.inr ⟨hi, hne, congrArg _ hpb⟩
        · exact absurd hd (hh i d)
      · rintro (⟨hi, rfl⟩ | ⟨hi, hne, rfl⟩)
        · exact ⟨A, hA', p, _, hp, hq.symm, ha _,
            fun hn => hi ((hF _).mpr hn)⟩
        · exact ⟨B, hB, p', _, hp', congrArg _ hpb,
            hbn _ (succ_mem_namedSeats hi), hne⟩
    exact (h.ctx.hiddenSys_allowed P i).trans (by
      rw [ViewerCtx.allowed]
      change h.cells.pool \ (P.voids (hiddenSeat 0 i)).biUnion _ = _
      rw [hiddenSeat_zero, this]
      rfl)

/-! ## Sufficiency: tiles for the first trick -/

/-- The other seen tiles make up a first trick that `w` wins. -/
private theorem exists_first {U : Finset Domino} {δ : Declaration} {q : Suit}
    {F : Finset Seat} {S : Finset (Fin 3)} {w : Seat} {b : Seat → Domino}
    (hT : SecondTrick U δ q F S w b)
    (hWc : 9 ≤ (besides U S w b)ᶜ.card) :
    ∃ a : Seat → Domino, Function.Injective a
      ∧ (∀ s, a s ∉ besides U S w b) ∧ (∃ ℓ, δ.ledSuit (a ℓ) = q)
      ∧ (∀ s, δ.effMem (a s) q ↔ s ∈ F)
      ∧ (0 ∉ F → ∀ e ∉ besides U S w b, δ.effMem e q → ∃ s, e = a s)
      ∧ ∀ s, s ≠ w → δ.key q (a s) < δ.key q (a w) := by
  obtain ⟨-, -, -, -, hlead, hsup, hsp, hunb, hruf⟩ := hT
  generalize besides U S w b = W at *
  obtain ⟨c, hc⟩ := hlead
  obtain ⟨hcq, hcW⟩ := Finset.mem_sdiff.mp hc
  have hcq := Declaration.mem_leadFiber.mp hcq
  have hmA : ∀ d, d ∈ δ.effSuit q \ W ↔ δ.effMem d q ∧ d ∉ W := fun d => by
    rw [Finset.mem_sdiff, Declaration.mem_effSuit]
  have hcA : c ∈ δ.effSuit q \ W :=
    (hmA c).mpr ⟨hcq ▸ δ.effMem_ledSuit c, hcW⟩
  have hAW : δ.effSuit q \ W ⊆ Wᶜ := fun d hd =>
    Finset.mem_compl.mpr ((hmA d).mp hd).2
  have hc1 : 0 < δ.tier q c := hcq ▸ δ.tier_ledSuit_pos c
  have hAp : 0 < (δ.effSuit q \ W).card := Finset.card_pos.mpr ⟨c, hcA⟩
  by_cases hw : w ∈ F
  · -- the winner follows with the best tile, or leads `c` if nobody else
    -- follows
    have hZ := hunb hw
    obtain ⟨x, hxA, -, hmax⟩ := exists_top (δ := δ) (q := q) hcA hc1
    have hZq : ∀ e ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called,
        ¬ δ.effMem e q := fun e he h =>
      (Finset.mem_sdiff.mp (Finset.mem_sdiff.mp he).1).2
        (Declaration.mem_effSuit.mpr h)
    have hbZ : ∀ x, δ.effMem x q →
        ∀ e ∈ (Wᶜ \ δ.effSuit q) \ δ.effSuit .called,
          δ.key q e < δ.key q x := by
      intro x hx e he
      refine key_lt ?_
      rw [tier_zero (fun h => (Finset.mem_sdiff.mp he).2
        (Declaration.mem_effSuit.mpr h)) (hZq e he)]
      by_cases hxc : δ.effMem x .called
      · rw [tier_two hxc]
        omega
      · rw [tier_one hxc hx]
        omega
    obtain ⟨A, x, hAs, hxA, hcA', hcard, hl, hbA, hAF⟩ :
        ∃ (A : Finset Domino) (x : Domino), A ⊆ δ.effSuit q \ W ∧ x ∈ A
          ∧ c ∈ A ∧ (F.erase w).card ≤ (A.erase x).card
          ∧ (c = x ∨ (F.erase w).Nonempty)
          ∧ (∀ e ∈ A, e ≠ x → δ.key q e < δ.key q x)
          ∧ (0 ∉ F → A = δ.effSuit q \ W) := by
      by_cases hv : (F.erase w).Nonempty
      · refine ⟨_, x, subset_rfl, hxA, hcA, ?_, Or.inr hv, hmax, fun _ => rfl⟩
        rw [Finset.card_erase_of_mem hxA, Finset.card_erase_of_mem hw]
        omega
      · have hv := Finset.not_nonempty_iff_eq_empty.mp hv
        have hF1 : F.card = 1 := by
          have := Finset.card_erase_of_mem hw
          rw [hv, Finset.card_empty] at this
          have := Finset.card_pos.mpr ⟨w, hw⟩
          omega
        exact ⟨{c}, c, Finset.singleton_subset_iff.mpr hcA,
          Finset.mem_singleton_self c, Finset.mem_singleton_self c,
          by rw [hv]; exact Nat.zero_le _, Or.inl rfl,
          fun e he h => absurd (Finset.mem_singleton.mp he) h,
          fun h0 => Finset.eq_of_subset_of_card_le
            (Finset.singleton_subset_iff.mpr hcA)
            (by rw [Finset.card_singleton, ← hF1]; exact hsp h0)⟩
    have hAq : ∀ e ∈ A, δ.effMem e q := fun e he => ((hmA e).mp (hAs he)).1
    obtain ⟨a, hai, haS, ⟨ℓ, haℓ⟩, -, haF, haZ, hall, hwin⟩ :=
      exists_first_plays (δ.key q) (w := w) (F := F) (hAs.trans hAW)
        (Finset.sdiff_subset.trans Finset.sdiff_subset)
        (Finset.disjoint_left.mpr fun e he h => hZq e h (hAq e he))
        (hAW (hAs hxA)) (fun h => hZq x h (hAq x hxA))
        (iff_of_true hw hxA) hcA' hcard
        ((Finset.card_le_card (Finset.erase_subset _ _)).trans hZ) hl hbA
        (hbZ x (hAq x hxA))
    refine ⟨a, hai, fun s => Finset.mem_compl.mp (haS s), ⟨ℓ, haℓ ▸ hcq⟩,
      fun s => ⟨fun h => ?_, fun h => hAq _ ((haF s).mpr h)⟩,
      fun h0 e he heq => ?_, hwin⟩
    · by_contra hn
      exact hZq _ (haZ s (fun h' => hn (h' ▸ hw)) hn) h
    · obtain ⟨s, -, hs⟩ := hall (by rw [hAF h0]; exact hsp h0) e
        (by rw [hAF h0]; exact (hmA e).mpr ⟨heq, he⟩)
      exact ⟨s, hs⟩
  · -- the winner trumps
    obtain ⟨hqc, r, hr⟩ := hruf hw
    obtain ⟨hrc, hrW⟩ := Finset.mem_sdiff.mp hr
    have hA6 : (δ.effSuit q \ W).card ≤ 6 :=
      (Finset.card_le_card Finset.sdiff_subset).trans
        (card_effSuit_natural δ q hqc ⟨r, hrc⟩)
    have hrc := Declaration.mem_effSuit.mp hrc
    obtain ⟨x, hxW, hx, hmax⟩ := exists_top (δ := δ) (q := q)
      (Finset.mem_compl.mpr hrW) (by rw [tier_two hrc]; omega)
    have hxq : ¬ δ.effMem x q := fun h => by
      rw [tier_two hrc, tier_one (not_called _ _ _ hqc h) h] at hx
      omega
    have hxA : x ∉ δ.effSuit q \ W := fun h => hxq ((hmA x).mp h).1
    have hFp : 0 < F.card := by
      by_cases h0 : 0 ∈ F
      · exact Finset.card_pos.mpr ⟨0, h0⟩
      · exact hAp.trans_le (hsp h0)
    have hF4 : Fᶜ.card = 4 - F.card := Finset.card_compl F
    have hsum := Finset.card_sdiff_add_card_eq_card hAW
    have hsp' : 0 ∉ F → (δ.effSuit q \ W).card ≤ 3 := fun h0 =>
      (hsp h0).trans (Nat.le_of_lt_succ ((Finset.card_lt_univ_of_notMem h0)))
    obtain ⟨a, hai, haS, ⟨ℓ, haℓ⟩, -, haF, -, hall, hwin⟩ :=
      exists_first_plays (δ.key q) (w := w) (F := F)
        (Z := (Wᶜ \ (δ.effSuit q \ W)).erase x) hAW
        ((Finset.erase_subset _ _).trans Finset.sdiff_subset)
        (Finset.disjoint_of_subset_right (Finset.erase_subset _ _)
          Finset.disjoint_sdiff) hxW (Finset.notMem_erase _ _)
        (iff_of_false hw hxA) hcA
        (by
          rw [Finset.erase_eq_of_notMem hxA, Finset.erase_eq_of_notMem hw]
          exact hsup)
        (by
          rw [Finset.card_erase_of_mem (Finset.mem_compl.mpr hw),
            Finset.card_erase_of_mem (Finset.mem_sdiff.mpr ⟨hxW, hxA⟩)]
          omega)
        (Or.inr (by
          rw [Finset.erase_eq_of_notMem hw]
          exact Finset.card_pos.mp hFp))
        (fun e he => hmax e (hAW he)) (fun e he => by
          obtain ⟨h1, h2⟩ := Finset.mem_erase.mp he
          exact hmax e (Finset.mem_sdiff.mp h2).1 h1)
    refine ⟨a, hai, fun s => Finset.mem_compl.mp (haS s), ⟨ℓ, haℓ ▸ hcq⟩,
      fun s => ?_, fun h0 e he heq => ?_, hwin⟩
    · rw [← haF, hmA]
      exact ⟨fun h => ⟨h, Finset.mem_compl.mp (haS _)⟩, And.left⟩
    · obtain ⟨s, -, hs⟩ := hall (hsp h0) e ((hmA e).mpr ⟨heq, he⟩)
      exact ⟨s, hs⟩

/-! ## Sufficiency: the two tricks -/

/-- Seat `s` plays `a s` to the first trick, `w` wins it and leads `b w`,
and the hidden seats of `S` play `b`: the support is reachable. -/
private theorem compile_mem_of_two {U : Finset Domino} {δ : Declaration}
    {q : Suit} {F : Finset Seat} {S : Finset (Fin 3)} {w : Seat}
    {b : Seat → Domino} (hT : SecondTrick U δ q F S w b)
    (hC : (voidCells (midCap S) U δ (trickVoids δ q F S w b)).Feasible)
    {ℓ : Seat} {a : Seat → Domino} (hinj : Function.Injective a)
    (haW : ∀ s, a s ∉ besides U S w b) (hlead : δ.ledSuit (a ℓ) = q)
    (hfol : ∀ s, δ.effMem (a s) q ↔ s ∈ F)
    (h0 : 0 ∉ F → ∀ e ∉ besides U S w b, δ.effMem e q → ∃ s, e = a s)
    (hwin : ∀ s, s ≠ w → δ.key q (a s) < δ.key q (a w)) :
    (voidCells (midCap S) U δ (trickVoids δ q F S w b)).compile
      ∈ reachableSupports 0 := by
  obtain ⟨B, hB⟩ := hC
  obtain ⟨⟨n, hn4, hn0, hturn⟩, hseen, hbinj, hkept, -, -, -, -, -⟩ := hT
  have ha : ∀ s, a s ∉ U := fun s => (notMem_besides.mp (haW s)).1
  have hab : ∀ s, ∀ s' ∈ namedSeats S w, b s' ≠ a s := fun s =>
    (notMem_besides.mp (haW s)).2
  have hwn : w ∈ namedSeats S w := Finset.mem_insert_self _ _
  let g : Fin 3 → Finset Domino := fun i =>
    {a i.succ} ∪ if i ∈ S then {b i.succ} else ∅
  have hg : ∀ i d, d ∈ g i ↔ d = a i.succ ∨ (i ∈ S ∧ d = b i.succ) := by
    intro i d
    simp only [g, Finset.mem_union, Finset.mem_singleton]
    split_ifs with h <;> simp [h]
  have hgk : ∀ i, (g i).card + midCap S i = 7 := by
    intro i
    simp only [g, midCap]
    split_ifs with h
    · rw [← Finset.insert_eq, Finset.card_pair
        (hab _ _ (succ_mem_namedSeats h)).symm]
    · rw [Finset.union_empty, Finset.card_singleton]
  have hgd : ∀ i j, i ≠ j → Disjoint (g i) (g j) := by
    refine fun i j hij => Finset.disjoint_left.mpr fun d hd hd' => hij ?_
    rcases (hg i d).mp hd with rfl | ⟨hi, rfl⟩
    · rcases (hg j _).mp hd' with he | ⟨hj, he⟩
      · exact Fin.succ_injective _ (hinj he)
      · exact absurd he.symm (hab _ _ (succ_mem_namedSeats hj))
    · rcases (hg j _).mp hd' with he | ⟨hj, he⟩
      · exact absurd he (hab _ _ (succ_mem_namedSeats hi))
      · exact Fin.succ_injective _ (hbinj _ (succ_mem_namedSeats hi) _
          (succ_mem_namedSeats hj) he)
  have hgU : Finset.univ.biUnion g ⊆ Uᶜ := by
    intro d hd
    obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hd
    rcases (hg i d).mp hi with rfl | ⟨hS, rfl⟩
    · exact Finset.mem_compl.mpr (ha _)
    · exact Finset.mem_compl.mpr (hseen _ (succ_mem_namedSeats hS))
  obtain ⟨ω, hω, hωg⟩ := exists_deal_of_played hB hgk hgd hgU
  have hmem0 : ∀ e, e ∈ ω.hands 0 ↔ e ∉ U ∧ ∀ i, e ∉ g i := by
    intro e
    rw [hω]
    simp [voidCells]
  have hBv : ∀ i, ∀ r ∈ trickVoids δ q F S w b i, ∀ e ∈ B i,
      ¬ δ.effMem e r := fun i r hr e he h =>
    (Finset.mem_sdiff.mp ((hB.1 i).1 he)).2 (Finset.mem_biUnion.mpr
      ⟨r, hr, Declaration.mem_effSuit.mpr h⟩)
  -- the first trick
  let K : Contract := ⟨ℓ, .point, 30, δ⟩
  obtain ⟨ds, hds, hpl, hvo, -, h4⟩ := play_one ω K a 4 le_rfl (by
    intro s _
    change a s ∈ _ ∧ (δ.effMem (a s) (δ.ledSuit (a ℓ))
      ∨ ∀ e ∈ _, ¬ δ.effMem e (δ.ledSuit (a ℓ)))
    rw [hlead, hfol]
    induction s using Fin.cases with
    | zero =>
        refine ⟨(hmem0 _).mpr ⟨ha _, fun i hi => ?_⟩,
          or_iff_not_imp_left.mpr fun hF e he heq => ?_⟩
        · rcases (hg i _).mp hi with h | ⟨hS, h⟩
          · exact Fin.succ_ne_zero i (hinj h).symm
          · exact hab _ _ (succ_mem_namedSeats hS) h.symm
        · obtain ⟨heU, heg⟩ := (hmem0 e).mp he
          by_cases heW : e ∈ besides U S w b
          · obtain ⟨s, hs, rfl⟩ := Finset.mem_image.mp
              ((Finset.mem_union.mp heW).resolve_left heU)
            induction s using Fin.cases with
            | zero => exact hkept 0 hs hF heq
            | succ i =>
                rcases Finset.mem_insert.mp hs with hs' | hs'
                · refine heg i ((hg i _).mpr (Or.inr ⟨?_, rfl⟩))
                  rw [hturn, hs', sub_self]
                  exact hn0
                · obtain ⟨j, hj, hji⟩ := Finset.mem_image.mp hs'
                  obtain rfl := Fin.succ_injective _ hji
                  exact heg j ((hg j _).mpr (Or.inr ⟨hj, rfl⟩))
          · obtain ⟨s, rfl⟩ := h0 hF e heW heq
            induction s using Fin.cases with
            | zero => exact hF ((hfol 0).mp heq)
            | succ i => exact heg i ((hg i _).mpr (Or.inl rfl))
    | succ i =>
        rw [hωg]
        refine ⟨Finset.mem_union_left _ ((hg i _).mpr (Or.inl rfl)),
          or_iff_not_imp_left.mpr fun hF e he => ?_⟩
        rcases Finset.mem_union.mp he with he | he
        · rcases (hg i e).mp he with rfl | ⟨hi, rfl⟩
          · exact fun h => hF ((hfol _).mp h)
          · exact hkept _ (succ_mem_namedSeats hi) hF
        · exact hBv i q (mem_trickVoids.mpr (Or.inl ⟨hF, rfl⟩)) e he)
  obtain ⟨htr, hld⟩ := h4 rfl
  obtain ⟨P, hP⟩ : ∃ P, PubState.replay K ds = P := ⟨_, rfl⟩
  rw [hP] at hpl hvo htr hld
  have hPw : P.leader = w := by
    rw [hld]
    have hhd : ((List.range 4).map fun j => (ℓ.after j, a (ℓ.after j))).head?
        = some (ℓ, a ℓ) := by
      have : ℓ.after 0 = ℓ := add_zero ℓ
      simp [List.range_succ_eq_map, this]
    obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := δ) hhd
    have hd : d = a _ := mem_plays.mp hd
    by_contra hne
    have := hmax (w, a w) (mem_plays.mpr rfl)
    simp only [hlead] at this
    rw [hd] at this
    exact absurd (hwin _ hne) (not_lt.mpr this)
  have hpl' : ∀ s, P.played s = {a s} := fun s => by
    rw [hpl, if_pos (Fin.isLt _)]
  -- a legal play for the viewer
  obtain ⟨y, hy, hyr⟩ : ∃ y ∈ ω.hands 0 \ {a 0},
      δ.effMem y (δ.ledSuit (b w)) ∨ ∀ e ∈ ω.hands 0 \ {a 0},
        ¬ δ.effMem e (δ.ledSuit (b w)) := by
    by_cases hh : ∃ y ∈ ω.hands 0 \ {a 0}, δ.effMem y (δ.ledSuit (b w))
    · obtain ⟨y, hy, hyr⟩ := hh
      exact ⟨y, hy, Or.inl hyr⟩
    · push Not at hh
      obtain ⟨y, hy⟩ : (ω.hands 0 \ {a 0}).Nonempty := by
        refine Finset.card_pos.mp ?_
        have h1 := Finset.le_card_sdiff {a 0} (ω.hands 0)
        rw [ω.card_hands, Finset.card_singleton] at h1
        omega
      exact ⟨y, hy, Or.inr hh⟩
  obtain ⟨b', hb'⟩ : ∃ b' : Seat → Domino,
      b' = fun s => if s = 0 ∧ w ≠ 0 then y else b s := ⟨_, rfl⟩
  have hbs : ∀ i : Fin 3, b' i.succ = b i.succ := fun i => by
    rw [hb']
    exact if_neg fun h => Fin.succ_ne_zero i h.1
  have hbw : b' w = b w := by
    rw [hb']
    exact if_neg fun h => h.2 h.1
  obtain ⟨es, hes, hpl2, hvo2, -⟩ := play_trick ω K hds hP htr b' n hn4 (by
    intro s hs
    rw [hPw] at hs ⊢
    change b' s ∈ _ ∧ (δ.effMem (b' s) (δ.ledSuit (b' w))
      ∨ ∀ e ∈ _, ¬ δ.effMem e (δ.ledSuit (b' w)))
    rw [hbw, hpl']
    induction s using Fin.cases with
    | zero =>
        by_cases hw : w = 0
        · subst hw
          rw [hbw]
          refine ⟨Finset.mem_sdiff.mpr ⟨(hmem0 _).mpr ⟨hseen _ hwn,
            fun i hi => ?_⟩, fun h => hab _ _ hwn (Finset.mem_singleton.mp h)⟩,
            Or.inl (δ.effMem_ledSuit _)⟩
          rcases (hg i _).mp hi with h | ⟨hS, h⟩
          · exact hab _ _ hwn h
          · exact Fin.succ_ne_zero i
              (hbinj _ hwn _ (succ_mem_namedSeats hS) h).symm
        · have : b' 0 = y := by
            rw [hb']
            exact if_pos ⟨rfl, hw⟩
          rw [this]
          exact ⟨hy, hyr⟩
    | succ i =>
        have hi := (hturn i).mpr hs
        rw [hbs, hωg]
        refine ⟨Finset.mem_sdiff.mpr ⟨Finset.mem_union_left _
          ((hg i _).mpr (Or.inr ⟨hi, rfl⟩)), fun h =>
            hab _ _ (succ_mem_namedSeats hi) (Finset.mem_singleton.mp h)⟩,
          or_iff_not_imp_left.mpr fun hne e he => ?_⟩
        obtain ⟨he, hea⟩ := Finset.mem_sdiff.mp he
        rcases Finset.mem_union.mp he with he | he
        · rcases (hg i e).mp he with rfl | ⟨-, rfl⟩
          · exact absurd (Finset.mem_singleton_self _) hea
          · exact hne
        · exact hBv i _ (mem_trickVoids.mpr (Or.inr ⟨hi, hne, rfl⟩)) e he)
  refine compile_mem_of_record (K := K) (ds := es) (g := g) hω hes rfl
    (fun i => ?_) (fun i => ?_) (Finset.sdiff_union_of_subset hgU) hgk
  · rw [hpl2, hpl', hbs, hPw]
    exact congrArg _ (if_congr (hturn i).symm rfl rfl)
  · rw [hvo2, hvo, hbs, hPw, hbw]
    change (if _ ∧ ¬ δ.effMem _ (δ.ledSuit (a ℓ))
      then {δ.ledSuit (a ℓ)} else ∅) ∪ _ = _
    rw [hlead]
    refine congrArg₂ _ ?_ (if_congr (and_congr_left' (hturn i).symm) rfl rfl)
    simp only [hfol, Fin.isLt, true_and, ite_not]

/-- Every system that passes the test is reachable. -/
theorem compile_voidCells_mem_of_secondTrick {U : Finset Domino}
    {δ : Declaration} {q : Suit} {F : Finset Seat} {S : Finset (Fin 3)}
    {w : Seat} {b : Seat → Domino} (hT : SecondTrick U δ q F S w b)
    (hC : (voidCells (midCap S) U δ (trickVoids δ q F S w b)).Feasible) :
    (voidCells (midCap S) U δ (trickVoids δ q F S w b)).compile
      ∈ reachableSupports 0 := by
  have hU : U.card + S.card = 18 := by
    have h1 : ∑ i, midCap S i = U.card := hC.elim fun B hB => by
      rw [show U = Finset.univ.biUnion B from hB.2.2.symm,
        Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij]
      exact Finset.sum_congr rfl fun i _ => (hB.1 i).2.symm
    have h2 : ∀ S : Finset (Fin 3), ∑ i, midCap S i + S.card = 18 := by
      decide
    rw [← h1, h2]
  have hWc : 9 ≤ (besides U S w b)ᶜ.card := by
    have h1 : ((namedSeats S w).image b).card ≤ S.card + 1 :=
      Finset.card_image_le.trans ((Finset.card_insert_le _ _).trans
        (Nat.succ_le_succ Finset.card_image_le))
    have h2 := Finset.card_union_le U ((namedSeats S w).image b)
    rw [Finset.card_compl, Domino.card_domino]
    unfold besides
    omega
  obtain ⟨a, hinj, haW, ⟨ℓ, hℓ⟩, hfol, h0, hwin⟩ := exists_first hT hWc
  exact compile_mem_of_two hT hC hinj haW hℓ hfol h0 hwin

/-- OPEN-12 through the second trick: when each hidden seat has played one
tile, or two if it belongs to `S`, `SecondTrick` decides reachability, for
every viewer. -/
theorem mem_reachableSupports_iff_secondTrick {m : Seat}
    {S : Finset (Fin 3)} (hS : S.Nonempty) {N : SupportNF (Fin 3) Domino}
    (hk : N.decode.cap = midCap S) :
    N ∈ reachableSupports m ↔ N.SecondTrick S := by
  rw [reachableSupports_eq m 0]
  constructor
  · rintro ⟨h, rfl⟩
    have hdec : h.code.decode = h.cells.red :=
      CellSys.decode_compile (Fintype.card_fin 3) h.feasible
    have hcap : h.code.decode.cap = h.cells.cap := by rw [hdec]; rfl
    have hpool : h.code.decode.pool = h.cells.pool := by rw [hdec]; rfl
    obtain ⟨δ, q, F, w, b, hT, hcells⟩ :=
      h.exists_secondTrick hS (hcap ▸ hk)
    unfold SupportNF.SecondTrick
    rw [hpool]
    exact ⟨δ, q, F, w, b, hT, hcells ▸ h.feasible,
      congrArg CellSys.compile hcells.symm⟩
  · rintro ⟨δ, q, F, w, b, hT, hC, hN⟩
    rw [← hN]
    exact compile_voidCells_mem_of_secondTrick hT hC

end Texas42
