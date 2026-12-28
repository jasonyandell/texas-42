/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SupportInterval
import Texas42.TrickHistory

/-!
# Texas 42 — a short test for the first trick

OPEN-12, the positive half (wiki `reachability`). While no hidden seat has
played twice, a support is reachable exactly when it is the normal form of
one void context: a declaration, a suit `q`, and a set `V` of hidden seats
that hold no tile of `q`, where `V` is empty or

* every seat of `V` can have followed a lead (`Supplied.followed`);
* a tile that leads `q` has been seen (`Supplied.lead`);
* two tiles of `q` have been seen, if only one seat is void and another
  hidden seat must have followed (`Supplied.two`).

`mem_reachableSupports_iff_firstTrick` covers the eight capacity profiles
with six or seven tiles in each hidden hand, for every viewer. No deal, no
play and no leader appears in the test: it tries nine declarations, eight
suits and eight sets of seats. From the second trick on the like conditions
are not sufficient (`Texas42.DoubleBooked`).
-/

namespace Texas42

/-- The hidden cells when the seats of `V` are void in `q` and nothing else
is known: capacities `k`, pool `U`. -/
def oneVoid (k : Fin 3 → ℕ) (U : Finset Domino) (δ : Declaration) (q : Suit)
    (V : Finset (Fin 3)) : CellSys (Fin 3) Domino where
  pool := U
  allowed i := if i ∈ V then U \ δ.effSuit q else U
  cap := k

/-- The cells of a void record: hidden seat `i` is void in the contexts of
`M i`. -/
def voidCells (k : Fin 3 → ℕ) (U : Finset Domino) (δ : Declaration)
    (M : Fin 3 → Finset Suit) : CellSys (Fin 3) Domino where
  pool := U
  allowed i := U \ (M i).biUnion δ.effSuit
  cap := k

theorem oneVoid_eq_voidCells (k : Fin 3 → ℕ) (U : Finset Domino)
    (δ : Declaration) (q : Suit) (V : Finset (Fin 3)) :
    oneVoid k U δ q V = voidCells k U δ fun i => if i ∈ V then {q} else ∅ := by
  refine CellSys.cellSys_ext rfl (funext fun i => ?_) rfl
  simp only [oneVoid, voidCells]
  split_ifs
  · rw [Finset.singleton_biUnion]
  · rw [Finset.biUnion_empty, Finset.sdiff_empty]

/-- The first trick can have shown the seats of `V` void in `q`. A capacity
of six marks a seat that has played. -/
structure Supplied (k : Fin 3 → ℕ) (U : Finset Domino) (δ : Declaration)
    (q : Suit) (V : Finset (Fin 3)) : Prop where
  /-- Each void seat has played, and not as the leader. -/
  followed : ∀ i ∈ V, k i = 6 ∧ (i = 0 ∨ k (i - 1) = 6)
  /-- Some seen tile leads `q`. -/
  lead : (δ.leadFiber q \ U).Nonempty
  /-- A lone void seat, when another seat must have followed. -/
  two : V.card = 1 → k 0 = 6 → k 1 = 6 → (k 2 = 6 ∨ V = {0}) →
    2 ≤ (δ.effSuit q \ U).card

/-- The test. It reads only the support: its capacities, its pool, and
whether it is the normal form of one of these systems. -/
def SupportNF.FirstTrick (N : SupportNF (Fin 3) Domino) : Prop :=
  (∀ i, N.decode.cap i ≤ 7) ∧ ∃ δ q V,
    (V = ∅ ∨ Supplied N.decode.cap N.decode.pool δ q V)
      ∧ (oneVoid N.decode.cap N.decode.pool δ q V).Feasible
      ∧ (oneVoid N.decode.cap N.decode.pool δ q V).compile = N

/-! ## Necessity -/

private theorem follower_facts : ∀ (L m : Seat) (n : Fin 5) (i : Fin 3),
    hiddenSeat m i ≠ L → (hiddenSeat m i - L).val < n.val →
      i = 0 ∨ (hiddenSeat m (i - 1) - L).val < n.val := by
  decide

private theorem second_follower : ∀ (L m : Seat) (n : Fin 5)
    (V : Finset (Fin 3)), V.card = 1 → (∀ i ∈ V, hiddenSeat m i ≠ L) →
      (hiddenSeat m 0 - L).val < n.val → (hiddenSeat m 1 - L).val < n.val →
        ((hiddenSeat m 2 - L).val < n.val ∨ V = {0}) →
          ∃ j, j ∉ V ∧ hiddenSeat m j ≠ L
            ∧ (hiddenSeat m j - L).val < n.val := by
  decide

/-- If no hidden seat has played twice, one trick holds all that they have
shown. -/
theorem LegalView.exists_oneVoid {m : Seat} (h : LegalView m)
    (h6 : ∀ i, 6 ≤ h.cells.cap i) :
    ∃ δ q V, (V = ∅ ∨ Supplied h.cells.cap h.cells.pool δ q V)
      ∧ h.cells = oneVoid h.cells.cap h.cells.pool δ q V := by
  set P := h.state with hP
  have hcap : ∀ i, h.cells.cap i = 7 - (P.played (hiddenSeat m i)).card :=
    fun i => h.ctx.hiddenSys_cap P i
  have h1 : ∀ i, (P.played (hiddenSeat m i)).card ≤ 1 := fun i => by
    have := h6 i
    rw [hcap] at this
    omega
  have hout : ∀ s, ∀ d ∈ P.played s, d ∉ h.cells.pool := fun s d hd =>
    h.ctx.notMem_pool_of_played
      (Finset.mem_biUnion.mpr ⟨s, Finset.mem_univ s, hd⟩)
  have hallow : ∀ i, h.cells.allowed i = h.cells.pool
      \ (P.voids (hiddenSeat m i)).biUnion P.declaration.effSuit :=
    fun i => h.ctx.hiddenSys_allowed P i
  obtain ⟨Ts, H⟩ : ∃ Ts, P.History Ts := h.reachable.exists_history
  -- the one trick the hidden seats have played to
  obtain ⟨T, hT, hone⟩ : ∃ T ∈ P.trick :: Ts, ∀ T' ∈ P.trick :: Ts, ∀ i d,
      (hiddenSeat m i, d) ∈ T' → T' = T := by
    rcases hTs : Ts with - | ⟨A, Ts'⟩
    · exact ⟨_, List.mem_cons_self, fun T' hT' _ _ _ =>
        List.mem_singleton.mp hT'⟩
    · have hA : A ∈ Ts := hTs ▸ List.mem_cons_self
      refine ⟨A, List.mem_cons_of_mem _ List.mem_cons_self,
        fun T' hT' i d hd => ?_⟩
      obtain ⟨e, he⟩ := H.exists_mem_full hA (hiddenSeat m i)
      exact H.trick_unique (hTs ▸ hT') (List.mem_cons_of_mem _ hA) hd he
        (h1 i)
  obtain ⟨L, hL⟩ := H.inTurn hT
  have hvoid : ∀ i r, r ∈ P.voids (hiddenSeat m i) → ∃ p d,
      T.head? = some p ∧ P.declaration.ledSuit p.2 = r
        ∧ (hiddenSeat m i, d) ∈ T ∧ ¬ P.declaration.effMem d r := by
    intro i r hr
    obtain ⟨T', hT', p, d, hp, hr, hd, hne⟩ := (H.voids _ _).mp hr
    obtain rfl := hone T' hT' i d hd
    exact ⟨p, d, hp, hr, hd, hne⟩
  have hcells : ∀ q, (∀ i, ∀ r ∈ P.voids (hiddenSeat m i), r = q) →
      h.cells = oneVoid h.cells.cap h.cells.pool P.declaration q
        (Finset.univ.filter fun i => q ∈ P.voids (hiddenSeat m i)) := by
    intro q hq
    refine CellSys.cellSys_ext rfl (funext fun i => ?_) rfl
    rw [hallow]
    simp only [oneVoid, Finset.mem_filter, Finset.mem_univ, true_and]
    split_ifs with hi
    · have : P.voids (hiddenSeat m i) = {q} :=
        Finset.eq_singleton_iff_unique_mem.mpr ⟨hi, hq i⟩
      rw [this, Finset.singleton_biUnion]
    · have : P.voids (hiddenSeat m i) = ∅ :=
        Finset.eq_empty_of_forall_notMem fun r hr => hi (hq i r hr ▸ hr)
      rw [this, Finset.biUnion_empty, Finset.sdiff_empty]
  rcases hhead : T.head? with - | p
  · have hno : ∀ i r, r ∉ P.voids (hiddenSeat m i) := fun i r hr => by
      obtain ⟨p, -, hp, -⟩ := hvoid i r hr
      rw [hhead] at hp
      cases hp
    refine ⟨_, .called, _, Or.inl ?_, hcells _ fun i r hr =>
      absurd hr (hno i r)⟩
    simp [hno]
  obtain ⟨q, hq⟩ : ∃ q, q = P.declaration.ledSuit p.2 := ⟨_, rfl⟩
  have hvq : ∀ i, ∀ r ∈ P.voids (hiddenSeat m i), r = q := by
    intro i r hr
    obtain ⟨p', -, hp', hr', -⟩ := hvoid i r hr
    rw [hhead, Option.some_inj] at hp'
    rw [← hr', ← hp', hq]
  refine ⟨_, q, _, Or.inr ?_, hcells q hvq⟩
  have hpT : (L, p.2) ∈ T := by
    rw [← hL.head_fst hhead]
    exact List.mem_of_mem_head? hhead
  have hpU := hout _ _ (H.mem_played hT hpT)
  have hpq : P.declaration.effMem p.2 q :=
    hq ▸ P.declaration.effMem_ledSuit p.2
  have hacted : ∀ i, h.cells.cap i = 6
      ↔ (hiddenSeat m i - L).val < T.length := by
    intro i
    rw [← hL.exists_mem_iff, hcap]
    constructor
    · intro hc
      obtain ⟨d, hd⟩ := Finset.card_pos.mp
        (show 0 < (P.played (hiddenSeat m i)).card by omega)
      obtain ⟨T', hT', hdT⟩ := (H.played _ d).mp hd
      exact ⟨d, hone T' hT' i d hdT ▸ hdT⟩
    · rintro ⟨d, hd⟩
      have := Finset.card_pos.mpr ⟨d, H.mem_played hT hd⟩
      have := h1 i
      omega
  let n : Fin 5 := ⟨T.length, Nat.lt_succ_of_le hL.1⟩
  have hV : ∀ i, q ∈ P.voids (hiddenSeat m i) →
      hiddenSeat m i ≠ L ∧ (hiddenSeat m i - L).val < T.length := by
    intro i hi
    obtain ⟨-, d, -, -, hd, hne⟩ := hvoid i q hi
    refine ⟨fun he => hne ?_, (hL.exists_mem_iff _).mp ⟨d, hd⟩⟩
    rw [hL.unique hd (he ▸ hpT)]
    exact hpq
  refine ⟨?_, ⟨p.2, ?_⟩, ?_⟩
  · intro i hi
    obtain ⟨hiL, hin⟩ := hV i (Finset.mem_filter.mp hi).2
    exact ⟨(hacted i).mpr hin,
      (follower_facts L m n i hiL hin).imp_right (hacted _).mpr⟩
  · exact Finset.mem_sdiff.mpr ⟨Declaration.mem_leadFiber.mpr hq.symm, hpU⟩
  · intro hc k0 k1 k2
    obtain ⟨j, hjV, hjL, hj⟩ := second_follower L m n _ hc
      (fun i hi => (hV i (Finset.mem_filter.mp hi).2).1)
      ((hacted 0).mp k0) ((hacted 1).mp k1) (k2.imp_left (hacted 2).mp)
    obtain ⟨e, he⟩ := (hL.exists_mem_iff _).mpr hj
    have heq := H.follows hT hhead he fun hv =>
      hjV (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hq ▸ hv⟩)
    rw [← hq] at heq
    have hne : p.2 ≠ e := by
      rintro rfl
      exact hjL (H.tile_unique hT hT he hpT).1
    refine (Finset.card_pair hne).symm.le.trans (Finset.card_le_card fun d hd =>
      Finset.mem_sdiff.mpr ?_)
    rcases Finset.mem_insert.mp hd with rfl | hd
    · exact ⟨Declaration.mem_effSuit.mpr hpq, hpU⟩
    · rw [Finset.mem_singleton.mp hd]
      exact ⟨Declaration.mem_effSuit.mpr heq,
        hout _ _ (H.mem_played hT he)⟩

/-! ## Sufficiency: one trick with given tiles -/

private theorem turn_facts : ∀ (L : Seat) (n : Fin 4) (s : Seat),
    ((s - L).val < n.val + 1 ↔ (s - L).val < n.val ∨ s = L.after n.val)
      ∧ ¬ (L.after n.val - L).val < n.val := by
  decide

/-- One more trick, each seat `s` playing `a s` in its turn, up to `n` plays:
it is legal when each seat follows or holds nothing to follow with, and it
adds just that to the record. After four plays the winner leads. -/
theorem play_trick (ω : Deal) (K : Contract) {ds₀ : List Domino}
    (h₀ : (PlayState.init ω K).LegalFrom ds₀) {P₀ : PubState}
    (hP₀ : PubState.replay K ds₀ = P₀) (ht₀ : P₀.trick = [])
    (a : Seat → Domino) :
    ∀ n ≤ 4,
    (∀ s, (s - P₀.leader).val < n → a s ∈ ω.hands s \ P₀.played s
      ∧ (K.declaration.effMem (a s) (K.declaration.ledSuit (a P₀.leader))
        ∨ ∀ e ∈ ω.hands s \ P₀.played s, ¬ K.declaration.effMem e
          (K.declaration.ledSuit (a P₀.leader)))) →
    ∃ ds, (PlayState.init ω K).LegalFrom ds
      ∧ (∀ s, (PubState.replay K ds).played s = P₀.played s
        ∪ if (s - P₀.leader).val < n then {a s} else ∅)
      ∧ (∀ s, (PubState.replay K ds).voids s = P₀.voids s
        ∪ if (s - P₀.leader).val < n ∧ ¬ K.declaration.effMem (a s)
            (K.declaration.ledSuit (a P₀.leader))
          then {K.declaration.ledSuit (a P₀.leader)} else ∅)
      ∧ (n ≤ 3 → (PubState.replay K ds).leader = P₀.leader
        ∧ (PubState.replay K ds).trick = (List.range n).map fun j =>
          (P₀.leader.after j, a (P₀.leader.after j)))
      ∧ (n = 4 → (PubState.replay K ds).trick = []
        ∧ (PubState.replay K ds).leader = PlayState.trickWinner K.declaration
          ((List.range 4).map fun j =>
            (P₀.leader.after j, a (P₀.leader.after j)))) := by
  intro n
  induction n with
  | zero =>
      exact fun _ _ => ⟨ds₀, h₀, fun s => by simp [hP₀],
        fun s => by simp [hP₀], fun _ => by simp [hP₀, ht₀], by omega⟩
  | succ n ih =>
      intro hn ha
      obtain ⟨ds, hds, hpl, hvo, htr, -⟩ := ih (by omega) fun s hs =>
        ha s (by omega)
      obtain ⟨hlead, htrick⟩ := htr (by omega)
      set L := P₀.leader with hL
      set δ := K.declaration with hδ
      set q := δ.ledSuit (a L) with hq
      set P := PubState.replay K ds with hP
      have hdecl : P.declaration = δ := PubState.replay_declaration K ds
      have hfact := fun s => turn_facts L ⟨n, by omega⟩ s
      have hlen : P.trick.length = n := by rw [htrick]; simp
      have hact : P.actor = L.after n := by
        unfold PubState.actor
        rw [hlead, hlen]
      have hC := Coheres.replay ω K hds
      set X := (PlayState.init ω K).replayFrom ds with hX
      have hXact : X.actor = L.after n := hC.actor ▸ hact
      have hhand : X.hands X.actor
          = ω.hands (L.after n) \ P₀.played (L.after n) := by
        rw [hC.hands, hXact]
        change _ \ P.played _ = _
        rw [hpl, if_neg (hfact 0).2, Finset.union_empty]
      obtain ⟨hmem, hfol⟩ := ha (L.after n) ((hfact _).1.mpr (Or.inr rfl))
      have hXd : X.declaration = δ := hC.declaration.symm.trans hdecl
      have hhead : ∀ x, P.trick.head? = some x → x = (L, a L) := by
        intro x hx
        rw [htrick] at hx
        rcases n with - | n
        · cases hx
        · rw [List.range_succ_eq_map] at hx
          have : L.after 0 = L := add_zero L
          simpa [this] using hx.symm
      have hlegal : a (L.after n) ∈ X.legalSet := by
        rcases hh : X.trick.head? with - | x
        · rw [X.legalSet_lead (List.head?_eq_none_iff.mp hh), hhand]
          exact hmem
        · obtain rfl := hhead x (hC.trick ▸ hh)
          by_cases hne : (X.followSet (a L)).Nonempty
          · rw [X.legalSet_follow hh hne]
            unfold PlayState.followSet at hne ⊢
            rw [hhand, hXd] at hne ⊢
            refine Finset.mem_filter.mpr ⟨hmem, hfol.resolve_right ?_⟩
            obtain ⟨e, he⟩ := hne
            obtain ⟨he, hee⟩ := Finset.mem_filter.mp he
            exact fun h => h e he hee
          · rw [X.legalSet_slough hh hne, hhand]
            exact hmem
      refine ⟨ds ++ [a (L.after n)],
        (PlayState.legalFrom_append _ _ _).mpr ⟨hds, hlegal, trivial⟩,
        ?_, ?_, ?_, ?_⟩
      · intro s
        rw [PubState.replay_snoc, PubState.step_played]
        change Function.update P.played P.actor
          (insert _ (P.played P.actor)) s = _
        rw [hact, hpl (L.after n), if_neg (hfact 0).2, Finset.union_empty]
        rcases eq_or_ne s (L.after n) with rfl | hs
        · rw [Function.update_self, if_pos ((hfact _).1.mpr (Or.inr rfl)),
            Finset.union_comm]
          rfl
        · rw [Function.update_of_ne hs, hpl]
          simp only [(hfact s).1, hs, or_false]
      · intro s
        rw [PubState.replay_snoc, PubState.step_voids]
        change P.voidsAfter _ s = _
        rcases hh : P.trick.head? with - | x
        · rw [P.voidsAfter_lead _ hh, hvo]
          have h0 : n = 0 := by
            rw [← hlen, List.head?_eq_none_iff.mp hh]
            rfl
          subst h0
          have h0 : L.after 0 = L := add_zero L
          rw [if_neg (by simp), if_neg]
          rintro ⟨h1, h2⟩
          rcases (hfact s).1.mp h1 with h1 | rfl
          · simp at h1
          · exact h2 (by
              change δ.effMem (a (L.after 0)) q
              rw [h0]
              exact δ.effMem_ledSuit _)
        · obtain rfl := hhead x hh
          by_cases hf : δ.effMem (a (L.after n)) q
          · rw [P.voidsAfter_follow _ hh (by rw [hdecl]; exact hf), hvo]
            refine congrArg _ (if_congr (and_congr_left fun h2 => ?_) rfl rfl)
            rw [(hfact s).1, or_iff_left]
            rintro rfl
            exact h2 hf
          · rw [P.voidsAfter_slough _ hh (by rw [hdecl]; exact hf), hact]
            rcases eq_or_ne s (L.after n) with rfl | hs
            · rw [Function.update_self, hvo, if_neg fun h => (hfact 0).2 h.1,
                if_pos ⟨(hfact _).1.mpr (Or.inr rfl), hf⟩, hdecl,
                Finset.union_empty, Finset.union_comm]
              rfl
            · rw [Function.update_of_ne hs, hvo]
              simp only [(hfact s).1, hs, or_false]
      · intro h3
        have hl3 : P.trick.length ≠ 3 := by omega
        rw [PubState.replay_snoc]
        refine ⟨(if_neg hl3).trans hlead, (if_neg hl3).trans ?_⟩
        rw [List.range_succ, List.map_append, ← htrick, hact]
        rfl
      · intro h4
        obtain rfl : n = 3 := by omega
        rw [PubState.replay_snoc]
        refine ⟨if_pos hlen, (if_pos hlen).trans ?_⟩
        rw [List.range_succ, List.map_append, ← htrick, hact, hdecl]
        rfl

/-- The first trick, by `play_trick`: the record shows just its plays. -/
theorem play_one (ω : Deal) (K : Contract) (a : Seat → Domino) :
    ∀ n ≤ 4,
    (∀ s, (s - K.bidder).val < n → a s ∈ ω.hands s
      ∧ (K.declaration.effMem (a s) (K.declaration.ledSuit (a K.bidder))
        ∨ ∀ e ∈ ω.hands s, ¬ K.declaration.effMem e
          (K.declaration.ledSuit (a K.bidder)))) →
    ∃ ds, (PlayState.init ω K).LegalFrom ds
      ∧ (∀ s, (PubState.replay K ds).played s
        = if (s - K.bidder).val < n then {a s} else ∅)
      ∧ (∀ s, (PubState.replay K ds).voids s
        = if (s - K.bidder).val < n ∧ ¬ K.declaration.effMem (a s)
            (K.declaration.ledSuit (a K.bidder))
          then {K.declaration.ledSuit (a K.bidder)} else ∅)
      ∧ (n ≤ 3 → (PubState.replay K ds).leader = K.bidder
        ∧ (PubState.replay K ds).trick
          = (List.range n).map fun j => (K.bidder.after j, a (K.bidder.after j)))
      ∧ (n = 4 → (PubState.replay K ds).trick = []
        ∧ (PubState.replay K ds).leader = PlayState.trickWinner K.declaration
          ((List.range 4).map fun j =>
            (K.bidder.after j, a (K.bidder.after j)))) := by
  intro n hn ha
  obtain ⟨ds, h1, h2, h3, h4, h5⟩ := play_trick ω K (ds₀ := []) trivial rfl
    rfl a n hn (by simpa [PubState.init] using ha)
  exact ⟨ds, h1, fun s => (h2 s).trans (Finset.empty_union _),
    fun s => (h3 s).trans (Finset.empty_union _), h4, h5⟩

/-- The pool, when hidden seat `i + 1` has played `g i` and the viewer's own
plays come from `H`. -/
private theorem pool_eq {P : PubState} {H U : Finset Domino}
    {g : Fin 3 → Finset Domino} (hun : H ∪ Finset.univ.biUnion g = Uᶜ)
    (hsub : P.played 0 ⊆ H) (hg : ∀ i : Fin 3, P.played i.succ = g i) :
    ViewerCtx.pool ⟨0, H⟩ P = U := by
  ext d
  have hd := Finset.ext_iff.mp hun d
  have hs := @hsub d
  simp only [ViewerCtx.pool, ViewerCtx.hand, Finset.mem_sdiff,
    Finset.mem_univ, true_and, Finset.mem_union, Finset.mem_biUnion,
    Fin.exists_fin_succ, hg, Finset.mem_compl] at *
  tauto

/-- A legal line of play in which hidden seat `i + 1` has played `g i` and
has shown the voids `M i` makes the system of those voids reachable. -/
theorem compile_mem_of_record {k : Fin 3 → ℕ} {U H : Finset Domino}
    {δ : Declaration} {M : Fin 3 → Finset Suit} {K : Contract}
    {ω : Deal} {ds : List Domino} {g : Fin 3 → Finset Domino}
    (hω : ω.hands 0 = H) (hds : (PlayState.init ω K).LegalFrom ds)
    (hδ : K.declaration = δ)
    (hplg : ∀ i : Fin 3, (PubState.replay K ds).played i.succ = g i)
    (hvoM : ∀ i : Fin 3, (PubState.replay K ds).voids i.succ = M i)
    (hun : H ∪ Finset.univ.biUnion g = Uᶜ)
    (hgc : ∀ i, (g i).card + k i = 7) :
    (voidCells k U δ M).compile ∈ reachableSupports 0 := by
  have hseat : ∀ i : Fin 3, hiddenSeat 0 i = i.succ := by decide
  have hsub : (PubState.replay K ds).played 0 ⊆ H :=
    hω ▸ (Coheres.replay ω K hds).played_sub 0
  have hpool : ViewerCtx.pool ⟨0, H⟩ (PubState.replay K ds) = U :=
    pool_eq hun hsub hplg
  have hdecl : (PubState.replay K ds).declaration = δ :=
    (PubState.replay_declaration K ds).trans hδ
  obtain ⟨h, hst, hctx⟩ : ∃ h : LegalView 0, h.state = PubState.replay K ds
      ∧ h.ctx = ⟨0, H⟩ := ⟨⟨K, H, ds, ω, hω, hds⟩, rfl, rfl⟩
  generalize PubState.replay K ds = P at *
  have hpool' : h.cells.pool = U := by
    rw [← hpool, ← hst, ← hctx]
    rfl
  have hall : ∀ i, h.cells.allowed i = U \ (M i).biUnion δ.effSuit := by
    intro i
    have h1 : h.cells.allowed i = h.ctx.allowed h.state (hiddenSeat 0 i) :=
      h.ctx.hiddenSys_allowed h.state i
    rw [h1, hst, hctx, ViewerCtx.allowed, hpool, hseat, hvoM, hdecl]
  have hcap : ∀ i, h.cells.cap i = k i := by
    intro i
    have h1 : h.cells.cap i = ViewerCtx.capacity h.state (hiddenSeat 0 i) :=
      h.ctx.hiddenSys_cap h.state i
    rw [h1, hst, ViewerCtx.capacity, hseat, hplg]
    have := hgc i
    omega
  exact ⟨h, congrArg CellSys.compile
    (CellSys.cellSys_ext hpool' (funext hall) (funext hcap))⟩

/-- A deal behind a possible world `B`, when hidden seat `i + 1` has played
`g i`: the viewer holds the other seen tiles. -/
theorem exists_deal_of_played {C : CellSys (Fin 3) Domino}
    {B g : Fin 3 → Finset Domino} (hB : C.IsWorld B)
    (hgk : ∀ i, (g i).card + C.cap i = 7)
    (hgd : ∀ i j, i ≠ j → Disjoint (g i) (g j))
    (hgU : Finset.univ.biUnion g ⊆ C.poolᶜ) :
    ∃ ω : Deal, ω.hands 0 = C.poolᶜ \ Finset.univ.biUnion g
      ∧ ∀ i : Fin 3, ω.hands i.succ = g i ∪ B i := by
  have hBU : ∀ i, B i ⊆ C.pool := fun i =>
    (Finset.subset_biUnion_of_mem B (Finset.mem_univ i)).trans hB.2.2.le
  have hgc : ∀ i, (g i).card + (B i).card = 7 := fun i =>
    (hB.1 i).2.symm ▸ hgk i
  refine exists_deal ?_ hgc
    (fun i => Finset.disjoint_of_subset_right
      (Finset.subset_biUnion_of_mem g (Finset.mem_univ i))
      Finset.sdiff_disjoint) hgd (Finset.sdiff_union_of_subset hgU) hB.2.1 hBU
  have h1 : C.pool.card = ∑ i, (B i).card := by
    rw [← Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij]
    exact congrArg Finset.card hB.2.2.symm
  have h2 := Finset.card_biUnion fun i (_ : i ∈ Finset.univ) j
    (_ : j ∈ Finset.univ) hij => hgd i j hij
  have h3 : C.pool.card ≤ 28 :=
    (Finset.card_le_univ _).trans Domino.card_domino.le
  rw [Finset.card_sdiff_of_subset hgU, Finset.card_compl, Domino.card_domino,
    h1, h2]
  rw [h1] at h3
  have := hgc 0
  have := hgc 1
  have := hgc 2
  simp only [Fin.sum_univ_three] at *
  omega

/-- A system with one void context is reachable when tiles for one trick
are at hand: `a` names the play of each seat that has acted. -/
private theorem compile_mem_of_plays {k : Fin 3 → ℕ} {U : Finset Domino}
    {δ : Declaration} {q : Suit} {V : Finset (Fin 3)}
    (hC : (oneVoid k U δ q V).Feasible) (hk : ∀ i, k i = 6 ∨ k i = 7)
    {ℓ : Seat} {n : ℕ} (hn : n ≤ 4)
    (hact : ∀ i : Fin 3, (i.succ - ℓ).val < n ↔ k i = 6)
    (hV : ∀ i ∈ V, k i = 6) (a : Seat → Domino)
    (hU : ∀ i, k i = 6 → a i.succ ∉ U)
    (hinj : ∀ i j, k i = 6 → k j = 6 → a i.succ = a j.succ → i = j)
    (hlead : 0 < n → δ.ledSuit (a ℓ) = q ∧ a ℓ ∉ U)
    (h0 : ℓ = 0 → 0 < n → ∀ i, k i = 6 → a i.succ ≠ a 0)
    (hfol : ∀ i, k i = 6 → (δ.effMem (a i.succ) q ↔ i ∉ V)) :
    (oneVoid k U δ q V).compile ∈ reachableSupports 0 := by
  obtain ⟨B, hB⟩ := hC
  have hBc : ∀ i, (B i).card = k i := fun i => (hB.1 i).2
  let g : Fin 3 → Finset Domino := fun i => if k i = 6 then {a i.succ} else ∅
  have hg : ∀ i d, d ∈ g i ↔ k i = 6 ∧ d = a i.succ := by
    intro i d
    simp only [g]
    split_ifs with h <;> simp [h]
  have hgk : ∀ i, (g i).card + k i = 7 := by
    intro i
    simp only [g]
    rcases hk i with h | h <;> simp [h]
  have hgd : ∀ i j, i ≠ j → Disjoint (g i) (g j) := by
    refine fun i j hij => Finset.disjoint_left.mpr fun d hd hd' => hij ?_
    obtain ⟨hi, rfl⟩ := (hg i d).mp hd
    obtain ⟨hj, he⟩ := (hg j _).mp hd'
    exact hinj i j hi hj he
  have hgU : Finset.univ.biUnion g ⊆ Uᶜ := by
    intro d hd
    obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hd
    obtain ⟨hk6, rfl⟩ := (hg i d).mp hi
    exact Finset.mem_compl.mpr (hU i hk6)
  let H := Uᶜ \ Finset.univ.biUnion g
  obtain ⟨ω, hω, hωg⟩ := exists_deal_of_played hB hgk hgd hgU
  -- the viewer plays anything legal, unless leading
  have hH : 0 < H.card := by
    have := ω.card_hands 0
    rw [hω] at this
    exact this ▸ Nat.succ_pos 6
  obtain ⟨w, hwH, hw⟩ : ∃ w ∈ H,
      δ.effMem w q ∨ ∀ e ∈ H, ¬ δ.effMem e q := by
    by_cases h : ∃ w ∈ H, δ.effMem w q
    · obtain ⟨w, h1, h2⟩ := h
      exact ⟨w, h1, Or.inl h2⟩
    · push Not at h
      obtain ⟨w, hw⟩ := Finset.card_pos.mp hH
      exact ⟨w, hw, Or.inr h⟩
  let b : Seat → Domino := fun s => if s = 0 ∧ ℓ ≠ 0 then w else a s
  have hbs : ∀ i : Fin 3, b i.succ = a i.succ := fun i =>
    if_neg fun h => Fin.succ_ne_zero i h.1
  have hbl : b ℓ = a ℓ := if_neg fun h => h.2 h.1
  let K : Contract := ⟨ℓ, .point, 30, δ⟩
  have hq : 0 < n → δ.ledSuit (b ℓ) = q := fun h => by
    rw [hbl]
    exact (hlead h).1
  obtain ⟨ds, hds, hpl, hvo, -⟩ := play_one ω K b n hn (by
    intro s hs
    have hn0 : 0 < n := by omega
    change b s ∈ _ ∧ (δ.effMem (b s) (δ.ledSuit (b ℓ))
      ∨ ∀ e ∈ _, ¬ δ.effMem e (δ.ledSuit (b ℓ)))
    rw [hq hn0]
    induction s using Fin.cases with
    | zero =>
        rw [hω]
        by_cases hl : ℓ = 0
        · subst hl
          rw [hbl]
          obtain ⟨h1, h2⟩ := hlead hn0
          refine ⟨Finset.mem_sdiff.mpr ⟨Finset.mem_compl.mpr h2, ?_⟩,
            Or.inl (h1 ▸ δ.effMem_ledSuit _)⟩
          intro hd
          obtain ⟨i, -, hi⟩ := Finset.mem_biUnion.mp hd
          obtain ⟨hi, he⟩ := (hg i _).mp hi
          exact h0 rfl hn0 i hi he.symm
        · have : b 0 = w := if_pos ⟨rfl, hl⟩
          rw [this]
          exact ⟨hwH, hw⟩
    | succ i =>
        have hi := (hact i).mp hs
        rw [hbs, hωg]
        refine ⟨Finset.mem_union_left _ ((hg i _).mpr ⟨hi, rfl⟩), ?_⟩
        by_cases hiV : i ∈ V
        · right
          intro e he
          rcases Finset.mem_union.mp he with he | he
          · obtain ⟨-, rfl⟩ := (hg i e).mp he
            exact fun h => (hfol i hi).mp h hiV
          · have := (hB.1 i).1 he
            simp only [oneVoid, if_pos hiV, Finset.mem_sdiff,
              Declaration.mem_effSuit] at this
            exact this.2
        · exact Or.inl ((hfol i hi).mpr hiV))
  have hplg : ∀ i : Fin 3, (PubState.replay K ds).played i.succ = g i := by
    intro i
    rw [hpl, hbs]
    exact if_congr (hact i) rfl rfl
  have hvoV : ∀ i : Fin 3, (PubState.replay K ds).voids i.succ
      = if i ∈ V then {q} else ∅ := by
    intro i
    rw [hvo, hbs]
    change (if (i.succ - ℓ).val < n ∧ ¬ δ.effMem _ (δ.ledSuit (b ℓ))
      then {δ.ledSuit (b ℓ)} else ∅) = _
    by_cases hi : k i = 6
    · have hin := (hact i).mpr hi
      rw [hq (by omega)]
      simp only [hin, true_and, hfol i hi, not_not]
    · rw [if_neg fun h => hi ((hact i).mp h.1), if_neg fun h => hi (hV i h)]
  rw [oneVoid_eq_voidCells]
  exact compile_mem_of_record hω hds rfl hplg hvoV
    (Finset.sdiff_union_of_subset hgU) hgk

/-! ## Sufficiency: choosing the tiles -/

set_option synthInstance.maxSize 2048 in
/-- Who leads: with `c` the seats that have played and `V` the void ones,
some leader leaves at most one hidden seat to follow, and that only where
two tiles are asked for. -/
private theorem exists_leader : ∀ (c : Fin 3 → Bool) (V : Finset (Fin 3)),
    V ≠ ∅ → (∀ i ∈ V, c i ∧ (i = 0 ∨ c (i - 1))) →
      ∃ (ℓ : Seat) (n : Fin 5), 0 < n.val
        ∧ (∀ i : Fin 3, (i.succ - ℓ).val < n.val ↔ c i)
        ∧ (∀ i ∈ V, i.succ ≠ ℓ)
        ∧ ∀ i, c i → i ∉ V → i.succ ≠ ℓ →
          (V.card = 1 ∧ c 0 ∧ c 1 ∧ (c 2 ∨ V = {0}))
            ∧ ∀ j, c j → j ∉ V → j.succ ≠ ℓ → i = j := by
  decide

/-- Without voids a hidden seat can lead whenever one has played. -/
private theorem exists_hidden_leader : ∀ c : Fin 3 → Bool,
    ∃ (ℓ : Seat) (n : Fin 5), ℓ ≠ 0
      ∧ (∀ i : Fin 3, (i.succ - ℓ).val < n.val ↔ c i) := by
  decide

/-- Distinct tiles for the seats of `V`, from a set that is large enough. -/
theorem exists_tiles {ι : Type*} [DecidableEq ι] {V : Finset ι} {S : Finset Domino}
    (h : V.card ≤ S.card) : ∃ x : ι → Domino,
      (∀ i ∈ V, x i ∈ S) ∧ ∀ i ∈ V, ∀ j ∈ V, x i = x j → i = j := by
  obtain ⟨f⟩ := Function.Embedding.nonempty_of_card_le (α := V) (β := S)
    (by simpa using h)
  refine ⟨fun i => if h : i ∈ V then f ⟨i, h⟩ else Domino.ofPips 0 0, ?_, ?_⟩
  · intro i hi
    beta_reduce
    rw [dif_pos hi]
    exact (f ⟨i, hi⟩).2
  · intro i hi j hj hij
    beta_reduce at hij
    rw [dif_pos hi, dif_pos hj] at hij
    exact congrArg Subtype.val (f.injective (Subtype.ext hij))

theorem card_effSuit_le : ∀ (δ : Declaration) (q : Suit),
    (δ.effSuit q).card ≤ 7 := by
  decide +kernel

theorem led_called : ∀ (δ : Declaration) (d : Domino),
    δ.effMem d .called → δ.ledSuit d = .called := by
  decide +kernel

/-- Every system that passes the test is reachable. -/
theorem compile_oneVoid_mem {k : Fin 3 → ℕ} {U : Finset Domino}
    {δ : Declaration} {q : Suit} {V : Finset (Fin 3)}
    (hk : ∀ i, k i = 6 ∨ k i = 7) (hV : V = ∅ ∨ Supplied k U δ q V)
    (hC : (oneVoid k U δ q V).Feasible) :
    (oneVoid k U δ q V).compile ∈ reachableSupports 0 := by
  let c : Fin 3 → Bool := fun i => decide (k i = 6)
  have hc : ∀ i, c i = true ↔ k i = 6 := fun i => decide_eq_true_iff
  let A : Finset (Fin 3) := Finset.univ.filter fun i => k i = 6
  have hA : ∀ i, i ∈ A ↔ k i = 6 := fun i => by simp [A]
  have hT : Uᶜ.card = 7 + A.card := by
    have h1 : ∑ i, k i = U.card := hC.elim fun B hB => by
      rw [show U = Finset.univ.biUnion B from hB.2.2.symm,
        Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij]
      exact Finset.sum_congr rfl fun i _ => (hB.1 i).2.symm
    have h2 : A.card = ∑ i, (7 - k i) := by
      rw [Finset.card_filter]
      exact Finset.sum_congr rfl fun i _ => by
        rcases hk i with h | h <;> simp [h]
    rw [Finset.card_compl, Domino.card_domino, ← h1, h2]
    simp only [Fin.sum_univ_three]
    have := hk 0
    have := hk 1
    have := hk 2
    omega
  by_cases hne : V = ∅
  · -- no voids: everyone plays a trump
    subst hne
    obtain ⟨δ', hδ⟩ := exists_trumps
      (A.card_le_univ.trans (by simp)) hT
    obtain ⟨x, hx, hxi⟩ := exists_tiles hδ
    have hx' : ∀ i, k i = 6 → x i ∉ U ∧ δ'.effMem (x i) .called := by
      intro i hi
      obtain ⟨h1, h2⟩ := Finset.mem_inter.mp (hx i ((hA i).mpr hi))
      exact ⟨Finset.mem_compl.mp h1, Declaration.mem_effSuit.mp h2⟩
    obtain ⟨ℓ, n, hℓ, hact⟩ := exists_hidden_leader c
    have hsys : oneVoid k U δ q ∅ = oneVoid k U δ' .called ∅ := by
      simp [oneVoid]
    rw [hsys] at hC ⊢
    refine compile_mem_of_plays hC hk (Nat.le_of_lt_succ n.isLt)
      (fun i => (hact i).trans (hc i)) (by simp)
      (Fin.cons (Domino.ofPips 0 0) x) (fun i hi => (hx' i hi).1)
      (fun i j hi hj => hxi i ((hA i).mpr hi) j ((hA j).mpr hj)) ?_
      (fun h => absurd h hℓ) (fun i hi => by simpa using (hx' i hi).2)
    intro hn
    obtain ⟨i, rfl⟩ := Fin.exists_succ_eq.mpr hℓ
    have hi := (hc i).mp ((hact i).mp (by simpa using hn))
    exact ⟨led_called _ _ (hx' i hi).2, (hx' i hi).1⟩
  · obtain hS := hV.resolve_left hne
    obtain ⟨ℓ, n, hn, hact, hVℓ, huniq⟩ := exists_leader c V hne fun i hi =>
      ⟨(hc i).mpr (hS.followed i hi).1,
        (hS.followed i hi).2.imp_right (hc _).mpr⟩
    obtain ⟨t, ht⟩ := hS.lead
    obtain ⟨htq, htU⟩ := Finset.mem_sdiff.mp ht
    have htq := Declaration.mem_leadFiber.mp htq
    have hte : δ.effMem t q := htq ▸ δ.effMem_ledSuit t
    -- a second tile of `q`, where one is needed
    obtain ⟨t', ht'⟩ : ∃ t', (∃ i, c i ∧ i ∉ V ∧ i.succ ≠ ℓ) →
        δ.effMem t' q ∧ t' ∉ U ∧ t' ≠ t := by
      by_cases h : ∃ i, c i ∧ i ∉ V ∧ i.succ ≠ ℓ
      · obtain ⟨i, h1, h2, h3⟩ := h
        obtain ⟨⟨hV1, c0, c1, c2⟩, -⟩ := huniq i h1 h2 h3
        have := hS.two hV1 ((hc 0).mp c0) ((hc 1).mp c1)
          (c2.imp_left (hc 2).mp)
        obtain ⟨t', ht', hne'⟩ := Finset.exists_mem_ne
          (show 1 < (δ.effSuit q \ U).card by omega) t
        obtain ⟨h4, h5⟩ := Finset.mem_sdiff.mp ht'
        exact ⟨t', fun _ => ⟨Declaration.mem_effSuit.mp h4, h5, hne'⟩⟩
      · exact ⟨t, fun h' => absurd h' h⟩
    -- tiles outside `q` for the void seats
    have hVA : V.card ≤ (Uᶜ \ δ.effSuit q).card := by
      have h1 := Finset.card_le_card (show V ⊆ A from fun i hi =>
        (hA i).mpr (hS.followed i hi).1)
      have h2 := Finset.le_card_sdiff (δ.effSuit q) Uᶜ
      have h3 := card_effSuit_le δ q
      omega
    obtain ⟨x, hx, hxi⟩ := exists_tiles hVA
    have hx' : ∀ i ∈ V, x i ∉ U ∧ ¬ δ.effMem (x i) q := by
      intro i hi
      obtain ⟨h1, h2⟩ := Finset.mem_sdiff.mp (hx i hi)
      exact ⟨Finset.mem_compl.mp h1, fun h =>
        h2 (Declaration.mem_effSuit.mpr h)⟩
    let y : Fin 3 → Domino := fun i =>
      if i ∈ V then x i else if i.succ = ℓ then t else t'
    have y1 : ∀ i ∈ V, y i = x i := fun i hi => if_pos hi
    have y2 : ∀ i ∉ V, i.succ = ℓ → y i = t := fun i hi h => by
      simp only [y, if_neg hi, if_pos h]
    have y3 : ∀ i ∉ V, i.succ ≠ ℓ → y i = t' := fun i hi h => by
      simp only [y, if_neg hi, if_neg h]
    have hy : ∀ i, k i = 6 → y i ∉ U ∧ (δ.effMem (y i) q ↔ i ∉ V)
        ∧ (i.succ ≠ ℓ → y i ≠ t) := by
      intro i hi
      by_cases hiV : i ∈ V
      · rw [y1 i hiV]
        exact ⟨(hx' i hiV).1, iff_of_false (hx' i hiV).2 (not_not.mpr hiV),
          fun _ h => (hx' i hiV).2 (h ▸ hte)⟩
      · by_cases hl : i.succ = ℓ
        · rw [y2 i hiV hl]
          exact ⟨htU, iff_of_true hte hiV, fun h => absurd hl h⟩
        · rw [y3 i hiV hl]
          obtain ⟨h1, h2, h3⟩ := ht' ⟨i, (hc i).mpr hi, hiV, hl⟩
          exact ⟨h2, iff_of_true h1 hiV, fun _ => h3⟩
    have ha : (Fin.cons t y : Seat → Domino) ℓ = t := by
      induction ℓ using Fin.cases with
      | zero => rfl
      | succ i => exact y2 i (fun h => hVℓ i h rfl) rfl
    refine compile_mem_of_plays hC hk (Nat.le_of_lt_succ n.isLt)
      (fun i => (hact i).trans (hc i)) (fun i hi => (hS.followed i hi).1)
      (Fin.cons t y) (fun i hi => (hy i hi).1) ?_
      (fun _ => by rw [ha]; exact ⟨htq, htU⟩)
      (fun h _ i hi => (hy i hi).2.2 (h ▸ Fin.succ_ne_zero i))
      (fun i hi => (hy i hi).2.1)
    intro i j hi hj hij
    change y i = y j at hij
    have hVV : i ∈ V ↔ j ∈ V := by
      rw [← not_iff_not, ← (hy i hi).2.1, ← (hy j hj).2.1, hij]
    by_cases hiV : i ∈ V
    · have hjV := hVV.mp hiV
      rw [y1 i hiV, y1 j hjV] at hij
      exact hxi i hiV j hjV hij
    · have hjV := fun h => hiV (hVV.mpr h)
      by_cases hil : i.succ = ℓ
      · by_contra hne'
        have hjl : j.succ ≠ ℓ := fun h =>
          hne' (Fin.succ_injective _ (hil.trans h.symm))
        exact (hy j hj).2.2 hjl (hij ▸ y2 i hiV hil)
      · have hjl : j.succ ≠ ℓ := fun h =>
          (hy i hi).2.2 hil (hij.trans (y2 j hjV h))
        exact (huniq i ((hc i).mpr hi) hiV hil).2 j ((hc j).mpr hj) hjV hjl

/-- OPEN-12, positive half: while every hidden seat still holds six tiles or
more, `FirstTrick` decides reachability, for every viewer. -/
theorem mem_reachableSupports_iff_firstTrick {m : Seat}
    {N : SupportNF (Fin 3) Domino} (h6 : ∀ i, 6 ≤ N.decode.cap i) :
    N ∈ reachableSupports m ↔ N.FirstTrick := by
  constructor
  · rintro ⟨h, rfl⟩
    have hdec : h.code.decode = h.cells.red :=
      CellSys.decode_compile (Fintype.card_fin 3) h.feasible
    have hcap : h.code.decode.cap = h.cells.cap := by rw [hdec]; rfl
    have hpool : h.code.decode.pool = h.cells.pool := by
      rw [hdec]; rfl
    unfold SupportNF.FirstTrick
    rw [hcap] at h6 ⊢
    rw [hpool]
    obtain ⟨δ, q, V, hV, hcells⟩ := h.exists_oneVoid h6
    refine ⟨fun i => ?_, δ, q, V, hV, hcells ▸ h.feasible,
      congrArg CellSys.compile hcells.symm⟩
    exact (h.ctx.hiddenSys_cap h.state i).le.trans (Nat.sub_le _ _)
  · rintro ⟨h7, δ, q, V, hV, hC, hN⟩
    rw [reachableSupports_eq m 0, ← hN]
    refine compile_oneVoid_mem (fun i => ?_) hV hC
    have := h6 i
    have := h7 i
    omega

end Texas42
