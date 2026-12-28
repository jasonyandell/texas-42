/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SecondCounts

/-!
# Texas 42 — the whole hand by counting

OPEN-12 (wiki `reachability`) at every capacity profile: which supports can
arise, decided by counting seen tiles, with no tile, deal or play named.

What the tricks have shown is said in suits, seats and strengths: for each
trick who led it, the suit led, who did not follow, and a *level* that the
winner's tile reached and the others did not (`Shown`). The winner is the
leader of the next trick. Each play is a place, and `handFit` is the set of
tiles that could fill it on its own. The level is what makes this possible
after the first trick: to beat three other tiles is a condition on four tiles
together, to reach a level that they do not reach is one on each.

The two families of inequalities of `SecondCounts` then suffice for a hand of
any length (`HandCounts`): enough seen tiles for every set of places, and
room for every seen tile of a suit the viewer has shown void in.

`mem_reachableSupports_iff_handCounts` proves the test exact for every
support and every viewer.
-/

namespace Texas42

/-! ## The test -/

/-- What one trick shows, apart from its tiles. -/
structure Shown where
  leader : Seat
  /-- The suit led. -/
  suit : Suit
  /-- The seats that have played and did not follow. -/
  off : Finset Seat
  /-- The winner's tile is at least this strong; the others are weaker. -/
  level : Lex (ℕ × WithTop ℕ)

/-- The plays of `j` complete tricks and `c` more: seat `s` in trick `t`. -/
def handPlaces (j c : ℕ) (sh : ℕ → Shown) : Finset (ℕ × Seat) :=
  (Finset.range (j + 1) ×ˢ Finset.univ).filter fun p =>
    p.1 < j ∨ (p.2 - (sh j).leader).val < c

/-- The tiles that fit a place. The winner of a complete trick leads the
next. -/
def handFit (δ : Declaration) (j : ℕ) (sh : ℕ → Shown) (p : ℕ × Seat) :
    Finset Domino :=
  Finset.univ.filter fun d =>
    (p.2 = (sh p.1).leader → δ.ledSuit d = (sh p.1).suit)
      ∧ (p.2 ∈ (sh p.1).off ↔ ¬ δ.effMem d (sh p.1).suit)
      ∧ (p.1 < j → if p.2 = (sh (p.1 + 1)).leader
          then (sh p.1).level ≤ δ.key (sh p.1).suit d
          else δ.key (sh p.1).suit d < (sh p.1).level)
      ∧ ∀ u < p.1, p.2 ∈ (sh u).off → ¬ δ.effMem d (sh u).suit

/-- The seen tiles that the viewer cannot hold: those of the suits it has
not followed. -/
def spent (U : Finset Domino) (δ : Declaration) (j : ℕ) (sh : ℕ → Shown) :
    Finset Domino :=
  Finset.univ.filter fun d =>
    d ∉ U ∧ ∃ t ≤ j, 0 ∈ (sh t).off ∧ δ.effMem d (sh t).suit

/-- The hidden voids shown. -/
def handVoids (j : ℕ) (sh : ℕ → Shown) (i : Fin 3) : Finset Suit :=
  (Finset.range (j + 1)).biUnion fun t =>
    if i.succ ∈ (sh t).off then {(sh t).suit} else ∅

/-- After `j` complete tricks and `c` more plays, the seen tiles suffice, by
count, for tricks that show `sh`. No tile is named. -/
structure HandCounts (k : Fin 3 → ℕ) (U : Finset Domino) (δ : Declaration)
    (j c : ℕ) (sh : ℕ → Shown) : Prop where
  short : c ≤ 3
  /-- A hidden seat has played to each trick, if its turn has come. -/
  cap : ∀ i : Fin 3,
    j + (if (i.succ - (sh j).leader).val < c then 1 else 0) + k i = 7
  /-- Only a seat that has played can have failed to follow. -/
  shown : ∀ s ∈ (sh j).off, (s - (sh j).leader).val < c
  /-- Enough seen tiles for every set of places. -/
  supply : ∀ X ⊆ handPlaces j c sh,
    X.card ≤ (X.biUnion fun p => handFit δ j sh p \ U).card
  /-- Room for every tile that the viewer cannot hold. -/
  spare : ∀ X ⊆ handPlaces j c sh,
    (spent U δ j sh \ X.biUnion fun p => handFit δ j sh p \ U).card
      ≤ (handPlaces j c sh \ X).card

/-- The test. It reads only the support. -/
def SupportNF.HandCounts (N : SupportNF (Fin 3) Domino) : Prop :=
  ∃ δ j c sh, Texas42.HandCounts N.decode.cap N.decode.pool δ j c sh
    ∧ (voidCells N.decode.cap N.decode.pool δ (handVoids j sh)).Feasible
    ∧ (voidCells N.decode.cap N.decode.pool δ (handVoids j sh)).compile = N

theorem mem_handPlaces {j c : ℕ} {sh : ℕ → Shown} {t : ℕ} {s : Seat} :
    (t, s) ∈ handPlaces j c sh
      ↔ t < j ∨ (t = j ∧ (s - (sh j).leader).val < c) := by
  simp only [handPlaces, Finset.mem_filter, Finset.mem_product,
    Finset.mem_range, Finset.mem_univ, and_true]
  omega

theorem mem_handFit {δ : Declaration} {j : ℕ} {sh : ℕ → Shown} {t : ℕ}
    {s : Seat} {d : Domino} : d ∈ handFit δ j sh (t, s)
      ↔ (s = (sh t).leader → δ.ledSuit d = (sh t).suit)
      ∧ (s ∈ (sh t).off ↔ ¬ δ.effMem d (sh t).suit)
      ∧ (t < j → if s = (sh (t + 1)).leader
          then (sh t).level ≤ δ.key (sh t).suit d
          else δ.key (sh t).suit d < (sh t).level)
      ∧ ∀ u < t, s ∈ (sh u).off → ¬ δ.effMem d (sh u).suit := by
  rw [handFit, Finset.mem_filter_univ]

theorem mem_spent {U : Finset Domino} {δ : Declaration} {j : ℕ}
    {sh : ℕ → Shown} {d : Domino} : d ∈ spent U δ j sh
      ↔ d ∉ U ∧ ∃ t ≤ j, 0 ∈ (sh t).off ∧ δ.effMem d (sh t).suit := by
  rw [spent, Finset.mem_filter_univ]

theorem mem_handVoids {j : ℕ} {sh : ℕ → Shown} {i : Fin 3} {q : Suit} :
    q ∈ handVoids j sh i
      ↔ ∃ t ≤ j, i.succ ∈ (sh t).off ∧ q = (sh t).suit := by
  simp only [handVoids, Finset.mem_biUnion, Finset.mem_range, Nat.lt_succ_iff]
  refine exists_congr fun t => and_congr_right fun _ => ?_
  split_ifs with h <;> simp [h]

private instance : Nonempty Domino :=
  Fintype.card_pos_iff.mp (by rw [Domino.card_domino]; omega)

/-- The counts hold exactly when there are tiles for all the places. -/
theorem handCounts_iff {k : Fin 3 → ℕ} {U : Finset Domino} {δ : Declaration}
    {j c : ℕ} {sh : ℕ → Shown} : HandCounts k U δ j c sh
      ↔ c ≤ 3
        ∧ (∀ i : Fin 3,
          j + (if (i.succ - (sh j).leader).val < c then 1 else 0) + k i = 7)
        ∧ (∀ s ∈ (sh j).off, (s - (sh j).leader).val < c)
        ∧ ∃ f : ℕ × Seat → Domino, Set.InjOn f (handPlaces j c sh)
          ∧ (∀ p ∈ handPlaces j c sh, f p ∈ handFit δ j sh p \ U)
          ∧ ∀ d ∈ spent U δ j sh, ∃ p ∈ handPlaces j c sh, f p = d := by
  rw [exists_covering_iff]
  exact ⟨fun h => ⟨h.short, h.cap, h.shown, h.supply, h.spare⟩,
    fun ⟨h1, h2, h3, h4, h5⟩ => ⟨h1, h2, h3, h4, h5⟩⟩

/-! ## Necessity -/

/-- The completed tricks and their leaders, numbered from the first. -/
private theorem Linked.exists_leaders {δ : Declaration} :
    ∀ {Ts : List (List (Seat × Domino))} {L : Seat}, Linked δ L Ts →
      ∃ l : ℕ → Seat, l Ts.length = L
        ∧ ∀ (t : ℕ) (T : List (Seat × Domino)), Ts.reverse[t]? = some T →
          InTurn (l t) T ∧ PlayState.trickWinner δ T = l (t + 1)
  | [], L, _ => ⟨fun _ => L, rfl, by simp⟩
  | T :: Ts, L, h => by
      obtain ⟨hw, L', hT, hl⟩ := h
      obtain ⟨l, hlL, hlt⟩ := Linked.exists_leaders hl
      refine ⟨fun t => if t = Ts.length + 1 then L else l t, if_pos rfl,
        fun t T' ht => ?_⟩
      rw [List.reverse_cons] at ht
      have hlen : t < Ts.length + 1 := by
        have := (List.getElem?_eq_some_iff.mp ht).1
        simpa using this
      beta_reduce
      rw [if_neg (by omega)]
      by_cases h' : t = Ts.length
      · subst h'
        rw [List.getElem?_append_right (by simp)] at ht
        obtain rfl : T = T' := by simpa using ht
        rw [if_pos rfl, hlL]
        exact ⟨hT, hw⟩
      · rw [if_neg (by omega)]
        rw [List.getElem?_append_left (by simpa using by omega)] at ht
        exact hlt t T' ht

/-- The tricks behind a record, numbered from the first; number `Ts.length`
is the current one. -/
private theorem PubState.History.exists_tricks {P : PubState}
    {Ts : List (List (Seat × Domino))} (H : P.History Ts) :
    ∃ (T : ℕ → List (Seat × Domino)) (l : ℕ → Seat),
      T Ts.length = P.trick ∧ l Ts.length = P.leader
      ∧ (∀ t ≤ Ts.length, InTurn (l t) (T t) ∧ T t ∈ P.trick :: Ts)
      ∧ (∀ t < Ts.length, (T t).length = 4
        ∧ PlayState.trickWinner P.declaration (T t) = l (t + 1))
      ∧ (∀ A ∈ P.trick :: Ts, ∃ t ≤ Ts.length, T t = A)
      ∧ ∀ u t, u < t → t ≤ Ts.length →
        (∀ p s d e, (T u).head? = some p → (s, d) ∈ T u →
          ¬ P.declaration.effMem d (P.declaration.ledSuit p.2) →
            (s, e) ∈ T t → ¬ P.declaration.effMem e (P.declaration.ledSuit p.2))
        ∧ ∀ s s' d, (s, d) ∈ T u → (s', d) ∉ T t := by
  obtain ⟨l, hl, hlt⟩ := H.won.exists_leaders
  obtain ⟨X, hX⟩ : ∃ X, X = (P.trick :: Ts).reverse := ⟨_, rfl⟩
  have hXl : X.length = Ts.length + 1 := by simp [hX]
  have hlast : X[Ts.length]? = some P.trick := by
    rw [hX, List.reverse_cons, List.getElem?_append_right (by simp)]
    simp
  have hfull : ∀ t < Ts.length, X[t]? = Ts.reverse[t]? := fun t ht => by
    rw [hX, List.reverse_cons, List.getElem?_append_left (by simpa using ht)]
  have hT : ∀ t, ∀ ht : t < X.length, X[t]?.getD [] = X[t] := fun t ht => by
    rw [List.getElem?_eq_getElem ht, Option.getD_some]
  refine ⟨fun t => X[t]?.getD [], l, by simp [hlast], hl, fun t ht => ?_,
    fun t ht => ?_, fun A hA => ?_, fun u t hut ht => ?_⟩
  · have ht' : t < X.length := by omega
    beta_reduce
    refine ⟨?_, ?_⟩
    · rcases Nat.lt_or_eq_of_le ht with h | rfl
      · rw [hT t ht']
        exact (hlt t _ (by rw [← hfull t h, List.getElem?_eq_getElem ht'])).1
      · rw [hlast, hl]
        exact H.turn
    · rw [hT t ht']
      have hm : ∀ A ∈ X, A ∈ P.trick :: Ts := fun A hA =>
        List.mem_reverse.mp (hX ▸ hA)
      exact hm _ (List.getElem_mem ht')
  · have ht' : t < X.length := by omega
    beta_reduce
    rw [hT t ht']
    have h1 : Ts.reverse[t]? = some X[t] := by
      rw [← hfull t ht, List.getElem?_eq_getElem ht']
    exact ⟨(H.full _ (List.mem_reverse.mp (List.mem_of_getElem? h1))).1,
      (hlt t _ h1).2⟩
  · rw [← List.mem_reverse, ← hX] at hA
    obtain ⟨t, ht, rfl⟩ := List.mem_iff_getElem.mp hA
    exact ⟨t, by omega, hT t ht⟩
  · have hu' : u < X.length := by omega
    have ht' : t < X.length := by omega
    beta_reduce
    rw [hT t ht', hT u hu']
    constructor
    · have h1 := List.pairwise_reverse.mpr H.ordered
      rw [← hX] at h1
      exact List.pairwise_iff_getElem.mp h1 u t hu' ht' hut
    · have hn := H.nodup
      rw [List.map_flatten, List.nodup_flatten, List.pairwise_map] at hn
      have h1 := List.pairwise_reverse.mpr hn.2
      rw [← hX] at h1
      intro s s' d hd hd'
      exact List.pairwise_iff_getElem.mp h1 u t hu' ht' hut
        (List.mem_map.mpr ⟨_, hd', rfl⟩) (List.mem_map.mpr ⟨_, hd, rfl⟩)

private theorem hiddenSeat_zero : ∀ i : Fin 3, hiddenSeat 0 i = i.succ := by
  decide

/-- Every view passes the test. -/
theorem LegalView.exists_handCounts (h : LegalView 0) :
    ∃ δ j c sh, HandCounts h.cells.cap h.cells.pool δ j c sh
      ∧ h.cells = voidCells h.cells.cap h.cells.pool δ (handVoids j sh) := by
  classical
  obtain ⟨Ts, H⟩ := h.reachable.exists_history
  have hsound : ∀ q ∈ h.state.voids 0, ∀ e ∈ h.ctx.hand h.state,
      ¬ h.state.declaration.effMem e q := by
    obtain ⟨ω, hω, hds⟩ := h.legal
    have hC := Coheres.replay ω h.contract hds
    intro q hq e he
    have := hC.voids_sound 0 q hq e (by
      rw [hC.hands, hω]
      exact he)
    rwa [← hC.declaration] at this
  have hcap7 : ∀ s, (h.state.played s).card ≤ 7 := by
    obtain ⟨ω, hω, hds⟩ := h.legal
    exact fun s => (Finset.card_le_card
      ((Coheres.replay ω h.contract hds).played_sub s)).trans
        (ω.card_hands _).le
  have hcap : ∀ i : Fin 3, h.cells.cap i = 7 - (h.state.played i.succ).card :=
    fun i => (h.ctx.hiddenSys_cap h.state i).trans
      (congrArg (fun s => 7 - (h.state.played s).card) (hiddenSeat_zero i))
  have hall : ∀ i : Fin 3, h.cells.allowed i = h.cells.pool \
      (h.state.voids i.succ).biUnion h.state.declaration.effSuit := fun i =>
    (h.ctx.hiddenSys_allowed h.state i).trans (by
      rw [ViewerCtx.allowed]
      change h.cells.pool \ (h.state.voids (hiddenSeat 0 i)).biUnion _ = _
      rw [hiddenSeat_zero])
  have hpool : ∀ d, d ∉ h.cells.pool →
      d ∈ h.ctx.hand h.state ∨ ∃ s, d ∈ h.state.played s := by
    intro d hd
    by_contra hn
    push Not at hn
    refine hd (Finset.mem_sdiff.mpr ⟨Finset.mem_univ _, fun hmem => ?_⟩)
    rcases Finset.mem_union.mp hmem with h1 | h1
    · exact hn.1 h1
    · obtain ⟨s, -, hs⟩ := Finset.mem_biUnion.mp h1
      exact hn.2 s hs
  have hout : ∀ s, ∀ d ∈ h.state.played s, d ∉ h.cells.pool := fun s d hd =>
    h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  set P := h.state with hP
  set δ := P.declaration with hδ
  obtain ⟨T, l, hTj, hlj, hturn, hfull, hsurj, hlater⟩ := H.exists_tricks
  set j := Ts.length with hj
  -- the tiles
  obtain ⟨a, ha⟩ : ∃ a : ℕ → Seat → Domino, ∀ t ≤ j, ∀ s,
      (s - l t).val < (T t).length → (s, a t s) ∈ T t := by
    refine ⟨fun t s => if hs : ∃ d, (s, d) ∈ T t then hs.choose
      else Classical.arbitrary _, fun t ht s hs => ?_⟩
    have hs := ((hturn t ht).1.exists_mem_iff s).mpr hs
    beta_reduce
    rw [dif_pos hs]
    exact hs.choose_spec
  have ha' : ∀ t ≤ j, ∀ s d, (s, d) ∈ T t →
      (s - l t).val < (T t).length ∧ d = a t s := fun t ht s d hd => by
    have h1 := ((hturn t ht).1.exists_mem_iff s).mp ⟨d, hd⟩
    exact ⟨h1, (hturn t ht).1.unique hd (ha t ht s h1)⟩
  have hhead : ∀ t ≤ j, ∀ p, (T t).head? = some p →
      p.2 = a t (l t) := fun t ht p hp => by
    have h1 : (p.1, p.2) ∈ T t := List.mem_of_mem_head? hp
    rw [(hturn t ht).1.head_fst hp] at h1
    exact (ha' t ht _ _ h1).2
  have hhd : ∀ t ≤ j, 0 < (T t).length →
      (T t).head? = some (l t, a t (l t)) := fun t ht h0 => by
    rcases hh : T t with - | ⟨p, A⟩
    · rw [hh] at h0
      cases h0
    · have h1 : (T t).head? = some p := by rw [hh]; rfl
      have h2 := hhead t ht p h1
      have h3 := (hturn t ht).1.head_fst h1
      rw [List.head?_cons, ← h2, ← h3]
  let sh : ℕ → Shown := fun t => ⟨l t, δ.ledSuit (a t (l t)),
    Finset.univ.filter fun s => (s - l t).val < (T t).length
      ∧ ¬ δ.effMem (a t s) (δ.ledSuit (a t (l t))),
    δ.key (δ.ledSuit (a t (l t))) (a t (l (t + 1)))⟩
  have hoff : ∀ t s, s ∈ (sh t).off ↔ (s - l t).val < (T t).length
      ∧ ¬ δ.effMem (a t s) (sh t).suit := fun t s => by
    simp only [sh, Finset.mem_filter_univ]
  have hvoid : ∀ s q, q ∈ P.voids s
      ↔ ∃ t ≤ j, s ∈ (sh t).off ∧ q = (sh t).suit := by
    intro s q
    rw [H.voids]
    constructor
    · rintro ⟨A, hA, p, d, hp, rfl, hd, hne⟩
      obtain ⟨t, ht, rfl⟩ := hsurj A hA
      obtain ⟨h1, rfl⟩ := ha' t ht s d hd
      rw [hhead t ht p hp] at hne ⊢
      exact ⟨t, ht, (hoff t s).mpr ⟨h1, hne⟩, rfl⟩
    · rintro ⟨t, ht, hs, rfl⟩
      obtain ⟨h1, h2⟩ := (hoff t s).mp hs
      exact ⟨T t, (hturn t ht).2, _, _, hhd t ht (by omega), rfl,
        ha t ht s h1, h2⟩
  have hpl : ∀ t s, (t, s) ∈ handPlaces j P.trick.length sh
      ↔ t ≤ j ∧ (s - l t).val < (T t).length := by
    intro t s
    rw [mem_handPlaces]
    change t < j ∨ (t = j ∧ (s - l j).val < _) ↔ _
    constructor
    · rintro (h1 | ⟨rfl, h1⟩)
      · exact ⟨h1.le, by rw [(hfull t h1).1]; exact (s - l t).isLt⟩
      · exact ⟨le_rfl, by rwa [hTj]⟩
    · rintro ⟨h1, h2⟩
      rcases Nat.lt_or_eq_of_le h1 with h1 | rfl
      · exact Or.inl h1
      · exact Or.inr ⟨rfl, by rwa [hTj] at h2⟩
  refine ⟨δ, j, P.trick.length, sh, handCounts_iff.mpr ⟨H.len, fun i => ?_,
    fun s hs => ?_, fun p => a p.1 p.2, ?_, ?_, fun d hd => ?_⟩, ?_⟩
  · have h1 := H.card_played i.succ
    have h2 := hcap7 i.succ
    rw [hcap i]
    change j + (if (i.succ - l j).val < _ then 1 else 0) + _ = 7
    rw [hlj]
    omega
  · have := ((hoff j s).mp hs).1
    rwa [hTj] at this
  · rintro ⟨t, s⟩ hp ⟨t', s'⟩ hp' he
    obtain ⟨h1, h2⟩ := (hpl t s).mp (Finset.mem_coe.mp hp)
    obtain ⟨h1', h2'⟩ := (hpl t' s').mp (Finset.mem_coe.mp hp')
    change a t s = a t' s' at he
    have hm := ha t h1 s h2
    have hm' := ha t' h1' s' h2'
    rw [he] at hm
    rcases Nat.lt_trichotomy t t' with h | rfl | h
    · exact absurd hm' ((hlater t t' h h1').2 _ _ _ hm)
    · rw [(H.tile_unique (hturn t h1).2 (hturn t h1).2 hm hm').1]
    · exact absurd hm ((hlater t' t h h1).2 _ _ _ hm')
  · rintro ⟨t, s⟩ hp
    obtain ⟨h1, h2⟩ := (hpl t s).mp hp
    have hm := ha t h1 s h2
    refine Finset.mem_sdiff.mpr ⟨mem_handFit.mpr ⟨fun hs => ?_, ?_,
      fun ht => ?_, fun u hu hs => ?_⟩,
      hout s _ (H.mem_played (hturn t h1).2 hm)⟩
    · change s = l t at hs
      rw [hs]
    · rw [hoff]
      exact and_iff_right h2
    · -- the winner's tile is the strongest
      change if s = l (t + 1) then δ.key _ (a t (l (t + 1))) ≤ _
        else _ < δ.key _ (a t (l (t + 1)))
      split_ifs with hs
      · rw [hs]
      · obtain ⟨h4, hwin⟩ := hfull t ht
        have hhd := hhd t h1 (by omega)
        obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := δ) hhd
        rw [hwin] at hd
        obtain ⟨-, rfl⟩ := ha' t h1 _ _ hd
        refine lt_of_le_of_ne (hmax _ hm) fun he => hs ?_
        have hpos := tier_le (hmax _ (List.mem_of_mem_head? hhd))
        have := δ.tier_ledSuit_pos (a t (l t))
        have he' : a t (l (t + 1)) = a t s :=
          Declaration.eq_of_key_eq (by dsimp only at hpos; omega) he.symm
        exact (H.tile_unique (hturn t h1).2 (hturn t h1).2 hm (he' ▸ hd)).1
    · obtain ⟨h3, h4⟩ := (hoff u s).mp hs
      have hu' : u ≤ j := by omega
      exact (hlater u t hu h1).1 _ s _ _ (hhd u hu' (by omega))
        (ha u hu' s h3) h4 hm
  · obtain ⟨hdU, t, ht, h0, hdq⟩ := mem_spent.mp hd
    rcases hpool d hdU with h1 | ⟨s, hs⟩
    · exact absurd hdq (hsound _ ((hvoid 0 _).mpr ⟨t, ht, h0, rfl⟩) d h1)
    · obtain ⟨A, hA, hdA⟩ := (H.played s d).mp hs
      obtain ⟨t', ht', rfl⟩ := hsurj A hA
      obtain ⟨h1, rfl⟩ := ha' t' ht' s d hdA
      exact ⟨(t', s), (hpl t' s).mpr ⟨ht', h1⟩, rfl⟩
  · refine CellSys.cellSys_ext rfl (funext fun i => ?_) rfl
    rw [hall]
    have : P.voids i.succ = handVoids j sh i := by
      ext q
      rw [hvoid, mem_handVoids]
    rw [this]
    rfl

/-! ## Sufficiency -/

/-- Tiles for all the places make a hand that can be played. -/
theorem HandCounts.compile_mem {k : Fin 3 → ℕ} {U : Finset Domino}
    {δ : Declaration} {j c : ℕ} {sh : ℕ → Shown}
    (hN : HandCounts k U δ j c sh)
    (hC : (voidCells k U δ (handVoids j sh)).Feasible) :
    (voidCells k U δ (handVoids j sh)).compile ∈ reachableSupports 0 := by
  classical
  obtain ⟨hc, hcap, hshown, f, hfi, hf, hfQ⟩ := handCounts_iff.mp hN
  obtain ⟨B, hB⟩ := hC
  have hpl : ∀ t s, (t, s) ∈ handPlaces j c sh → t ≤ j := fun t s h => by
    have := mem_handPlaces.mp h
    omega
  have hfit := fun t s (h : (t, s) ∈ handPlaces j c sh) =>
    mem_handFit.mp (Finset.mem_sdiff.mp (hf _ h)).1
  have hfU := fun t s (h : (t, s) ∈ handPlaces j c sh) =>
    (Finset.mem_sdiff.mp (hf _ h)).2
  -- the tiles each seat plays, before trick `n` and in all
  let pl : ℕ → Seat → Finset Domino := fun n s =>
    (Finset.range n).image fun t => f (t, s)
  let g : Fin 3 → Finset Domino := fun i => pl j i.succ
    ∪ if (i.succ - (sh j).leader).val < c then {f (j, i.succ)} else ∅
  have hg : ∀ i d, d ∈ g i ↔ ∃ t, (t, i.succ) ∈ handPlaces j c sh
      ∧ f (t, i.succ) = d := by
    intro i d
    have hm : ∀ t, (t, i.succ) ∈ handPlaces j c sh
        ↔ t < j ∨ (t = j ∧ (i.succ - (sh j).leader).val < c) := fun t =>
      mem_handPlaces
    simp only [g, pl, Finset.mem_union, Finset.mem_image, Finset.mem_range]
    constructor
    · rintro (⟨t, ht, rfl⟩ | h')
      · exact ⟨t, (hm t).mpr (Or.inl ht), rfl⟩
      · split_ifs at h' with h
        · exact ⟨j, (hm j).mpr (Or.inr ⟨rfl, h⟩),
            (Finset.mem_singleton.mp h').symm⟩
        · exact absurd h' (Finset.notMem_empty _)
    · rintro ⟨t, ht, rfl⟩
      rcases (hm t).mp ht with ht | ⟨rfl, h⟩
      · exact Or.inl ⟨t, ht, rfl⟩
      · rw [if_pos h]
        exact Or.inr (Finset.mem_singleton_self _)
  have hinj : ∀ {t s t' s'}, (t, s) ∈ handPlaces j c sh →
      (t', s') ∈ handPlaces j c sh → f (t, s) = f (t', s') →
        t = t' ∧ s = s' := fun h h' he =>
    Prod.mk.inj (hfi (Finset.mem_coe.mpr h) (Finset.mem_coe.mpr h') he)
  have hfullp : ∀ {t} s, t < j → (t, s) ∈ handPlaces j c sh := fun s ht =>
    mem_handPlaces.mpr (Or.inl ht)
  have hgk : ∀ i, (g i).card + k i = 7 := by
    intro i
    have h1 : (pl j i.succ).card = j := by
      rw [Finset.card_image_of_injOn, Finset.card_range]
      intro t ht t' ht' he
      exact (hinj (hfullp _ (by simpa using ht)) (hfullp _ (by simpa using ht'))
        he).1
    have h2 := hcap i
    simp only [g]
    split_ifs at h2 ⊢ with h
    · rw [Finset.card_union_of_disjoint, h1, Finset.card_singleton, h2]
      rw [Finset.disjoint_singleton_right]
      intro hm
      obtain ⟨t, ht, he⟩ := Finset.mem_image.mp hm
      have ht := Finset.mem_range.mp ht
      have := (hinj (hfullp _ ht) (mem_handPlaces.mpr (Or.inr ⟨rfl, h⟩)) he).1
      omega
    · rw [Finset.union_empty, h1]
      exact h2
  have hgd : ∀ i i', i ≠ i' → Disjoint (g i) (g i') := by
    refine fun i i' hii => Finset.disjoint_left.mpr fun d hd hd' => hii ?_
    obtain ⟨t, ht, rfl⟩ := (hg i d).mp hd
    obtain ⟨t', ht', he⟩ := (hg i' _).mp hd'
    exact Fin.succ_injective _ (hinj ht ht' he.symm).2
  have hgU : Finset.univ.biUnion g ⊆ Uᶜ := by
    intro d hd
    obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hd
    obtain ⟨t, ht, rfl⟩ := (hg i d).mp hi
    exact Finset.mem_compl.mpr (hfU _ _ ht)
  obtain ⟨ω, hω, hωg⟩ := exists_deal_of_played hB hgk hgd hgU
  have hmem0 : ∀ e, e ∈ ω.hands 0 ↔ e ∉ U ∧ ∀ i, e ∉ g i := by
    intro e
    rw [hω]
    simp [voidCells]
  have hhand : ∀ t s, (t, s) ∈ handPlaces j c sh → f (t, s) ∈ ω.hands s := by
    intro t s hp
    induction s using Fin.cases with
    | zero =>
        refine (hmem0 _).mpr ⟨hfU _ _ hp, fun i hi => ?_⟩
        obtain ⟨t', ht', he⟩ := (hg i _).mp hi
        exact Fin.succ_ne_zero i (hinj ht' hp he).2
    | succ i =>
        rw [hωg]
        exact Finset.mem_union_left _ ((hg i _).mpr ⟨t, hp, rfl⟩)
  -- a seat that does not follow plays every tile it has of the suit
  have hvo : ∀ t ≤ j, ∀ s ∈ (sh t).off, ∀ e ∈ ω.hands s,
      δ.effMem e (sh t).suit → ∃ t', (t', s) ∈ handPlaces j c sh
        ∧ f (t', s) = e := by
    intro t ht s hs e he heq
    induction s using Fin.cases with
    | zero =>
        obtain ⟨heU, heg⟩ := (hmem0 e).mp he
        obtain ⟨⟨t', s'⟩, hp, rfl⟩ :=
          hfQ e (mem_spent.mpr ⟨heU, t, ht, hs, heq⟩)
        induction s' using Fin.cases with
        | zero => exact ⟨t', hp, rfl⟩
        | succ i => exact absurd ((hg i _).mpr ⟨t', hp, rfl⟩) (heg i)
    | succ i =>
        rw [hωg] at he
        rcases Finset.mem_union.mp he with he | he
        · exact (hg i e).mp he
        · exact absurd (Finset.mem_biUnion.mpr
            ⟨_, mem_handVoids.mpr ⟨t, ht, hs, rfl⟩,
              Declaration.mem_effSuit.mpr heq⟩)
            (Finset.mem_sdiff.mp ((hB.1 i).1 he)).2
  have hlegal : ∀ t s, (t, s) ∈ handPlaces j c sh →
      f (t, s) ∈ ω.hands s \ pl t s
        ∧ (δ.effMem (f (t, s)) (sh t).suit
          ∨ ∀ e ∈ ω.hands s \ pl t s, ¬ δ.effMem e (sh t).suit) := by
    intro t s hp
    have ht := hpl t s hp
    refine ⟨Finset.mem_sdiff.mpr ⟨hhand t s hp, fun hm => ?_⟩,
      or_iff_not_imp_left.mpr fun hne e he heq => ?_⟩
    · obtain ⟨u, hu, he⟩ := Finset.mem_image.mp hm
      have hu := Finset.mem_range.mp hu
      have := (hinj (hfullp s (by omega)) hp he).1
      omega
    · have hs := (hfit t s hp).2.1.mpr hne
      obtain ⟨he, hen⟩ := Finset.mem_sdiff.mp he
      obtain ⟨t', hp', rfl⟩ := hvo t ht s hs e he heq
      rcases Nat.lt_trichotomy t' t with h | rfl | h
      · exact hen (Finset.mem_image.mpr ⟨t', Finset.mem_range.mpr h, rfl⟩)
      · exact hne heq
      · exact (hfit t' s hp').2.2.2 t h hs heq
  have hled : ∀ t, (t, (sh t).leader) ∈ handPlaces j c sh →
      δ.ledSuit (f (t, (sh t).leader)) = (sh t).suit := fun t hp =>
    (hfit t _ hp).1 rfl
  -- the complete tricks
  let vo : ℕ → Seat → Finset Suit := fun n s => (Finset.range n).biUnion
    fun t => if s ∈ (sh t).off then {(sh t).suit} else ∅
  let K : Contract := ⟨(sh 0).leader, .point, 30, δ⟩
  have hplay : ∀ n ≤ j, ∃ ds, (PlayState.init ω K).LegalFrom ds
      ∧ (PubState.replay K ds).trick = []
      ∧ (PubState.replay K ds).leader = (sh n).leader
      ∧ (∀ s, (PubState.replay K ds).played s = pl n s)
      ∧ ∀ s, (PubState.replay K ds).voids s = vo n s := by
    intro n
    induction n with
    | zero =>
        exact fun _ => ⟨[], trivial, rfl, rfl, fun s => by
          simp [pl, PubState.init], fun s => by simp [vo, PubState.init]⟩
    | succ n ih =>
        intro hn
        obtain ⟨ds, hds, htr, hld, hplayed, hvoids⟩ := ih (by omega)
        have hp : ∀ s, (n, s) ∈ handPlaces j c sh := fun s => hfullp s hn
        have hq := hled n (hp _)
        obtain ⟨es, hes, h1, h2, -, h4⟩ := play_trick ω K hds rfl htr
          (fun s => f (n, s)) 4 le_rfl (by
            intro s _
            rw [hld, hplayed]
            change _ ∧ (δ.effMem _ (δ.ledSuit _) ∨ ∀ e ∈ _,
              ¬ δ.effMem e (δ.ledSuit _))
            rw [hq]
            exact hlegal n s (hp s))
        obtain ⟨h4, h5⟩ := h4 rfl
        refine ⟨es, hes, h4, ?_, fun s => ?_, fun s => ?_⟩
        · rw [h5, hld]
          have hhd : ((List.range 4).map fun i => ((sh n).leader.after i,
              f (n, (sh n).leader.after i))).head?
                = some ((sh n).leader, f (n, (sh n).leader)) := by
            have : (sh n).leader.after 0 = (sh n).leader := add_zero _
            simp [List.range_succ_eq_map, this]
          obtain ⟨d, hd, hmax⟩ := trickWinner_max (δ := δ) hhd
          have hd : d = f (n, _) := mem_plays (a := fun s => f (n, s)).mp hd
          by_contra hne
          have h6 := hmax ((sh (n + 1)).leader, f (n, (sh (n + 1)).leader))
            (mem_plays (a := fun s => f (n, s)).mpr rfl)
          simp only [hq] at h6
          rw [hd] at h6
          have h7 := (hfit n _ (hp (sh (n + 1)).leader)).2.2.1 hn
          rw [if_pos rfl] at h7
          have h8 := (hfit n _ (hp (PlayState.trickWinner δ
            ((List.range 4).map fun i => ((sh n).leader.after i,
              f (n, (sh n).leader.after i)))))).2.2.1 hn
          rw [if_neg hne] at h8
          exact absurd (h7.trans h6) (not_le.mpr h8)
        · rw [h1, hplayed, if_pos (Fin.isLt _)]
          simp only [pl]
          rw [Finset.range_add_one, Finset.image_insert, Finset.insert_eq,
            Finset.union_comm]
        · rw [h2, hvoids, hld]
          change _ ∪ (if _ ∧ ¬ δ.effMem _ (δ.ledSuit (f (n, (sh n).leader)))
            then {δ.ledSuit (f (n, (sh n).leader))} else ∅) = _
          rw [hq]
          simp only [vo]
          rw [Finset.range_add_one, Finset.biUnion_insert, Finset.union_comm]
          refine congrArg (· ∪ _) (if_congr ?_ rfl rfl)
          rw [(hfit n s (hp s)).2.1]
          exact and_iff_right (Fin.isLt _)
  -- the current trick
  obtain ⟨ds, hds, htr, hld, hplayed, hvoids⟩ := hplay j le_rfl
  have hpc : ∀ s, (s - (sh j).leader).val < c →
      (j, s) ∈ handPlaces j c sh := fun s hs =>
    mem_handPlaces.mpr (Or.inr ⟨rfl, hs⟩)
  have hq : ∀ s, (s - (sh j).leader).val < c →
      δ.ledSuit (f (j, (sh j).leader)) = (sh j).suit := fun s hs =>
    hled j (hpc _ (by rw [sub_self]; exact lt_of_le_of_lt (Nat.zero_le _) hs))
  obtain ⟨es, hes, h1, h2, -⟩ := play_trick ω K hds rfl htr
    (fun s => f (j, s)) c (by omega) (by
      intro s hs
      rw [hld] at hs ⊢
      rw [hplayed]
      change _ ∧ (δ.effMem _ (δ.ledSuit _) ∨ ∀ e ∈ _,
        ¬ δ.effMem e (δ.ledSuit _))
      rw [hq s hs]
      exact hlegal j s (hpc s hs))
  refine compile_mem_of_record (K := K) (ds := es) (g := g) hω hes rfl
    (fun i => ?_) (fun i => ?_) (Finset.sdiff_union_of_subset hgU) hgk
  · rw [h1, hplayed, hld]
  · rw [h2, hvoids, hld]
    change _ ∪ (if _ ∧ ¬ δ.effMem _ (δ.ledSuit (f (j, (sh j).leader)))
      then {δ.ledSuit (f (j, (sh j).leader))} else ∅) = _
    simp only [vo, handVoids]
    rw [Finset.range_add_one, Finset.biUnion_insert, Finset.union_comm]
    refine congrArg (· ∪ _) ?_
    by_cases hs : (i.succ - (sh j).leader).val < c
    · rw [hq _ hs]
      refine if_congr ?_ rfl rfl
      rw [(hfit j _ (hpc _ hs)).2.1]
      exact and_iff_right hs
    · rw [if_neg fun h => hs h.1, if_neg fun h => hs (hshown _ h)]

/-! ## The theorem -/

/-- OPEN-12 for the whole hand: `HandCounts` decides which supports legal
play can reach, at every capacity profile and for every viewer. -/
theorem mem_reachableSupports_iff_handCounts {m : Seat}
    {N : SupportNF (Fin 3) Domino} :
    N ∈ reachableSupports m ↔ N.HandCounts := by
  rw [reachableSupports_eq m 0]
  constructor
  · rintro ⟨h, rfl⟩
    have hdec : h.code.decode = h.cells.red :=
      CellSys.decode_compile (Fintype.card_fin 3) h.feasible
    have hcap : h.code.decode.cap = h.cells.cap := by rw [hdec]; rfl
    have hpool : h.code.decode.pool = h.cells.pool := by rw [hdec]; rfl
    obtain ⟨δ, j, c, sh, hN, hcells⟩ := h.exists_handCounts
    unfold SupportNF.HandCounts
    rw [hpool, hcap]
    exact ⟨δ, j, c, sh, hN, hcells ▸ h.feasible,
      congrArg CellSys.compile hcells.symm⟩
  · rintro ⟨δ, j, c, sh, hN, hC, hE⟩
    rw [← hE]
    exact hN.compile_mem hC

end Texas42
