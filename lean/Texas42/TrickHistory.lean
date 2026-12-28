/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.LeadWitness

/-!
# Texas 42 — the tricks behind a public record

A public record keeps the tiles each seat has played and the contexts each
seat is void in, and forgets the completed tricks. For a record that legal
play produced, those tricks exist (`Reachable.exists_history`): every played
tile and every void is seen in one of them, seats play in turn, and no tile
is played twice. Arguments that a support cannot arise start here.
-/

namespace Texas42

/-! ## The tricks behind a public record -/

/-- The plays of one trick, in turn from its leader. -/
def InTurn (L : Seat) (T : List (Seat × Domino)) : Prop :=
  T.length ≤ 4 ∧ T.map Prod.fst = (List.range T.length).map L.after

private theorem after_nodup : ∀ (L : Seat) (n : Fin 5),
    ((List.range n.val).map L.after).Nodup
      ∧ ∀ s, s ∈ (List.range n.val).map L.after ↔ (s - L).val < n.val := by
  decide

namespace InTurn

variable {L : Seat} {T : List (Seat × Domino)}

/-- A seat plays to a trick exactly when its turn has come. -/
theorem exists_mem_iff (h : InTurn L T) (s : Seat) :
    (∃ d, (s, d) ∈ T) ↔ (s - L).val < T.length := by
  rw [← (after_nodup L ⟨T.length, Nat.lt_succ_of_le h.1⟩).2 s]
  change _ ↔ s ∈ (List.range T.length).map L.after
  rw [← h.2, List.mem_map]
  exact ⟨fun ⟨d, hd⟩ => ⟨_, hd, rfl⟩, fun ⟨⟨_, d⟩, hd, hs⟩ => ⟨d, hs ▸ hd⟩⟩

theorem nodup (h : InTurn L T) : T.Nodup := by
  refine List.Nodup.of_map Prod.fst ?_
  rw [h.2]
  exact (after_nodup L ⟨T.length, Nat.lt_succ_of_le h.1⟩).1

/-- A seat plays at most one tile to a trick. -/
theorem unique (h : InTurn L T) {s : Seat} {d e : Domino}
    (hd : (s, d) ∈ T) (he : (s, e) ∈ T) : d = e := by
  have hn : (T.map Prod.fst).Nodup := by
    rw [h.2]
    exact (after_nodup L ⟨T.length, Nat.lt_succ_of_le h.1⟩).1
  exact congrArg Prod.snd (List.inj_on_of_nodup_map hn hd he rfl)

/-- The first play is the leader's. -/
theorem head_fst (h : InTurn L T) {p : Seat × Domino}
    (hp : T.head? = some p) : p.1 = L := by
  obtain ⟨T', rfl⟩ : ∃ T', T = p :: T' := by
    rcases T with - | ⟨p', T'⟩
    · cases hp
    · exact ⟨T', by rw [Option.some.inj hp]⟩
  have := congrArg List.head? h.2
  simp only [List.map_cons, List.head?_cons, List.length_cons,
    List.range_succ_eq_map, Option.some_inj] at this
  rw [this]
  exact add_zero L

end InTurn

/-- The tricks `Ts`, latest first, were played one after the other, and the
winner of each led the next; the winner of the latest is `L`. -/
def Linked (δ : Declaration) : Seat → List (List (Seat × Domino)) → Prop
  | _, [] => True
  | L, T :: Ts => PlayState.trickWinner δ T = L
      ∧ ∃ L', InTurn L' T ∧ Linked δ L' Ts

namespace PubState

/-- `Ts` are the completed tricks of the record `P`, latest first: every
play and every void of the record is seen in one of them or in the current
trick, no tile is played twice, the winner of a trick leads the next, and a
seat that has shown a void does not play that context later. -/
structure History (P : PubState) (Ts : List (List (Seat × Domino))) :
    Prop where
  full : ∀ T ∈ Ts, T.length = 4 ∧ ∃ L, InTurn L T
  len : P.trick.length ≤ 3
  turn : InTurn P.leader P.trick
  played : ∀ s d, d ∈ P.played s ↔ ∃ T ∈ P.trick :: Ts, (s, d) ∈ T
  nodup : ((P.trick :: Ts).flatten.map Prod.snd).Nodup
  voids : ∀ s q, q ∈ P.voids s ↔ ∃ T ∈ P.trick :: Ts, ∃ p d,
    T.head? = some p ∧ P.declaration.ledSuit p.2 = q ∧ (s, d) ∈ T
      ∧ ¬ P.declaration.effMem d q
  won : Linked P.declaration P.leader Ts
  ordered : (P.trick :: Ts).Pairwise fun T' T => ∀ p s d e,
    T.head? = some p → (s, d) ∈ T →
      ¬ P.declaration.effMem d (P.declaration.ledSuit p.2) →
        (s, e) ∈ T' → ¬ P.declaration.effMem e (P.declaration.ledSuit p.2)

namespace History

variable {P : PubState} {Ts : List (List (Seat × Domino))}

/-- A tile is played once: the same tile is the same play of the same
trick. -/
theorem tile_unique (h : P.History Ts) {T T' : List (Seat × Domino)}
    (hT : T ∈ P.trick :: Ts) (hT' : T' ∈ P.trick :: Ts) {s s' : Seat}
    {d : Domino} (hd : (s, d) ∈ T) (hd' : (s', d) ∈ T') :
    s = s' ∧ T = T' := by
  have hn := h.nodup
  refine ⟨congrArg Prod.fst (List.inj_on_of_nodup_map hn
    (List.mem_flatten.mpr ⟨T, hT, hd⟩) (List.mem_flatten.mpr ⟨T', hT', hd'⟩)
    rfl), ?_⟩
  by_contra hne
  rw [List.map_flatten, List.nodup_flatten, List.pairwise_map] at hn
  haveI : Std.Symm fun T T' : List (Seat × Domino) =>
      List.Disjoint (T.map Prod.snd) (T'.map Prod.snd) :=
    ⟨fun _ _ h => h.symm⟩
  exact hn.2.forall hT hT' hne
    (List.mem_map.mpr ⟨_, hd, rfl⟩) (List.mem_map.mpr ⟨_, hd', rfl⟩)

/-- A play is on the record. -/
theorem mem_played (h : P.History Ts) {T : List (Seat × Domino)}
    (hT : T ∈ P.trick :: Ts) {s : Seat} {d : Domino} (hd : (s, d) ∈ T) :
    d ∈ P.played s :=
  (h.played s d).mpr ⟨T, hT, hd⟩

/-- A seat that has played once played to one trick. -/
theorem trick_unique (h : P.History Ts) {T T' : List (Seat × Domino)}
    (hT : T ∈ P.trick :: Ts) (hT' : T' ∈ P.trick :: Ts) {s : Seat}
    {d e : Domino} (hd : (s, d) ∈ T) (he : (s, e) ∈ T')
    (h1 : (P.played s).card ≤ 1) : T = T' := by
  obtain rfl := Finset.card_le_one.mp h1 d (h.mem_played hT hd) e
    (h.mem_played hT' he)
  exact (h.tile_unique hT hT' hd he).2

theorem inTurn (h : P.History Ts) {T : List (Seat × Domino)}
    (hT : T ∈ P.trick :: Ts) : ∃ L, InTurn L T := by
  rcases List.mem_cons.mp hT with rfl | hT
  · exact ⟨_, h.turn⟩
  · exact (h.full T hT).2

/-- Every seat has played to a completed trick. -/
theorem exists_mem_full (h : P.History Ts) {T : List (Seat × Domino)}
    (hT : T ∈ Ts) (s : Seat) : ∃ d, (s, d) ∈ T := by
  obtain ⟨h4, L, hL⟩ := h.full T hT
  rw [hL.exists_mem_iff, h4]
  exact (s - L).isLt

/-- A seat that is not void in the context led has followed. -/
theorem follows (h : P.History Ts) {T : List (Seat × Domino)}
    (hT : T ∈ P.trick :: Ts) {p : Seat × Domino} (hp : T.head? = some p)
    {s : Seat} {d : Domino} (hd : (s, d) ∈ T)
    (hs : P.declaration.ledSuit p.2 ∉ P.voids s) :
    P.declaration.effMem d (P.declaration.ledSuit p.2) := by
  by_contra hne
  exact hs ((h.voids s _).mpr ⟨T, hT, p, d, hp, rfl, hd, hne⟩)

/-- A seat has played one tile to each completed trick, and one more if its
turn has come in the current one. -/
theorem card_played (H : P.History Ts) (s : Seat) :
    (P.played s).card
      = (if (s - P.leader).val < P.trick.length then 1 else 0)
        + Ts.length := by
  classical
  have hone : ∀ {L : Seat} {T : List (Seat × Domino)}, InTurn L T →
      (T.filter fun x => x.1 = s).length
        = if (s - L).val < T.length then 1 else 0 := by
    intro L T hT
    have hmem := hT.exists_mem_iff s
    have hn : (T.filter fun x => x.1 = s).Nodup :=
      List.Nodup.filter _ hT.nodup
    have hle : (T.filter fun x => x.1 = s).length ≤ 1 := by
      rw [← List.toFinset_card_of_nodup hn, Finset.card_le_one]
      rintro ⟨s1, d⟩ h1 ⟨s2, e⟩ h2
      simp only [List.mem_toFinset, List.mem_filter, decide_eq_true_eq]
        at h1 h2
      obtain ⟨h1, rfl⟩ := h1
      obtain ⟨h2, rfl⟩ := h2
      rw [hT.unique h1 h2]
    split_ifs with h
    · obtain ⟨d, hd⟩ := hmem.mpr h
      have : 0 < (T.filter fun x => x.1 = s).length :=
        List.length_pos_of_mem (List.mem_filter.mpr ⟨hd, by simp⟩)
      omega
    · rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
      rintro ⟨s', d⟩ hd hs
      obtain rfl : s' = s := by simpa using hs
      exact h (hmem.mp ⟨d, hd⟩)
  have hfull : ∀ Rs : List (List (Seat × Domino)), (∀ T ∈ Rs, T ∈ Ts) →
      (Rs.flatten.filter fun x => x.1 = s).length = Rs.length := by
    intro Rs
    induction Rs with
    | nil => exact fun _ => rfl
    | cons T Rs ih =>
        intro h
        obtain ⟨h4, L, hL⟩ := H.full T (h T List.mem_cons_self)
        rw [List.flatten_cons, List.filter_append, List.length_append,
          ih fun T' hT' => h T' (List.mem_cons_of_mem _ hT'), hone hL,
          if_pos (by rw [h4]; exact (s - L).isLt), List.length_cons, add_comm]
  have hset : P.played s = (((P.trick :: Ts).flatten.filter
      fun x => x.1 = s).map Prod.snd).toFinset := by
    ext d
    rw [H.played, List.mem_toFinset, List.mem_map]
    constructor
    · rintro ⟨T, hT, hd⟩
      exact ⟨(s, d), List.mem_filter.mpr
        ⟨List.mem_flatten.mpr ⟨T, hT, hd⟩, by simp⟩, rfl⟩
    · rintro ⟨⟨s', d'⟩, hd, rfl⟩
      obtain ⟨hd', hs⟩ := List.mem_filter.mp hd
      obtain rfl : s' = s := by simpa using hs
      exact List.mem_flatten.mp hd'
  rw [hset, List.toFinset_card_of_nodup
    ((List.filter_sublist.map Prod.snd).nodup H.nodup), List.length_map,
    List.flatten_cons, List.filter_append, List.length_append, hone H.turn,
    hfull Ts fun _ h => h]

end History

theorem History.step {P : PubState} {Ts : List (List (Seat × Domino))}
    (h : P.History Ts) {d : Domino} (hd : d ∉ P.playedTiles)
    (hv : ∀ q ∈ P.voids P.actor, ¬ P.declaration.effMem d q) :
    ∃ Ts', (P.step d).History Ts' := by
  set X := P.trick ++ [(P.actor, d)] with hX
  have hXl : X.length = P.trick.length + 1 := by simp [hX]
  have hturn : InTurn P.leader X := by
    refine ⟨by have := h.len; omega, ?_⟩
    rw [hXl, List.range_succ, hX, List.map_append, List.map_append, h.turn.2]
    rfl
  have hplayed : ∀ s e, e ∈ (P.step d).played s
      ↔ ∃ T ∈ X :: Ts, (s, e) ∈ T := by
    intro s e
    have hold := h.played s e
    simp only [List.exists_mem_cons_iff, hX, List.mem_append,
      List.mem_singleton, Prod.mk.injEq] at hold ⊢
    rw [step_played]
    rcases eq_or_ne s P.actor with rfl | hs
    · rw [Function.update_self, Finset.mem_insert, hold]
      tauto
    · rw [Function.update_of_ne hs, hold]
      tauto
  have hnodup : ((X :: Ts).flatten.map Prod.snd).Nodup := by
    have hp : ((X :: Ts).flatten.map Prod.snd).Perm
        (d :: (P.trick :: Ts).flatten.map Prod.snd) := by
      simp only [hX, List.flatten_cons, List.map_append, List.map_cons,
        List.append_assoc, List.singleton_append]
      exact List.perm_middle
    refine hp.nodup_iff.mpr (List.nodup_cons.mpr ⟨fun hmem => hd ?_, h.nodup⟩)
    obtain ⟨⟨s, e⟩, he, rfl⟩ := List.mem_map.mp hmem
    obtain ⟨T, hT, heT⟩ := List.mem_flatten.mp he
    exact Finset.mem_biUnion.mpr
      ⟨s, Finset.mem_univ _, (h.played s e).mpr ⟨T, hT, heT⟩⟩
  have hvoids : ∀ s q, q ∈ (P.step d).voids s ↔ ∃ T ∈ X :: Ts, ∃ p e,
      T.head? = some p ∧ P.declaration.ledSuit p.2 = q ∧ (s, e) ∈ T
        ∧ ¬ P.declaration.effMem e q := by
    intro s q
    have hold := h.voids s q
    rw [List.exists_mem_cons_iff] at hold ⊢
    rw [step_voids]
    rcases htr : P.trick.head? with - | ⟨s0, d0⟩
    · have ht : P.trick = [] := List.head?_eq_none_iff.mp htr
      rw [P.voidsAfter_lead d htr, hold]
      refine or_congr (iff_of_false ?_ ?_) Iff.rfl
      · rw [ht]
        rintro ⟨p, e, hp, -⟩
        cases hp
      · rw [hX, ht]
        rintro ⟨p, e, hp, rfl, he, hne⟩
        cases hp
        cases List.mem_singleton.mp he
        exact hne (P.declaration.effMem_ledSuit _)
    · have hXh : X.head? = some (s0, d0) := by
        rw [hX, List.head?_append, htr]
        rfl
      rw [htr] at hold
      rw [hXh]
      simp only [Option.some_inj, exists_and_left, exists_eq_left', hX,
        List.mem_append, List.mem_singleton, Prod.mk.injEq] at hold ⊢
      by_cases hf : P.declaration.effMem d (P.declaration.ledSuit d0)
      · rw [P.voidsAfter_follow d htr hf, hold]
        refine or_congr (and_congr_right fun hq => ?_) Iff.rfl
        refine ⟨fun ⟨e, h2, h3⟩ => ⟨e, Or.inl h2, h3⟩, ?_⟩
        rintro ⟨e, h2 | ⟨rfl, rfl⟩, h3⟩
        · exact ⟨e, h2, h3⟩
        · exact absurd (hq ▸ hf) h3
      · rw [P.voidsAfter_slough d htr hf]
        rcases eq_or_ne s P.actor with rfl | hs
        · rw [Function.update_self, Finset.mem_insert, hold]
          constructor
          · rintro (rfl | ⟨h1, e, h2, h3⟩ | hT)
            · exact Or.inl ⟨rfl, d, Or.inr ⟨rfl, rfl⟩, hf⟩
            · exact Or.inl ⟨h1, e, Or.inl h2, h3⟩
            · exact Or.inr hT
          · rintro (⟨h1, e, h2 | ⟨-, rfl⟩, h3⟩ | hT)
            · exact Or.inr (Or.inl ⟨h1, e, h2, h3⟩)
            · exact Or.inl h1.symm
            · exact Or.inr (Or.inr hT)
        · rw [Function.update_of_ne hs, hold]
          simp only [hs, false_and, or_false]
  have hordered : (X :: Ts).Pairwise fun T' T => ∀ p s d e,
      T.head? = some p → (s, d) ∈ T →
        ¬ P.declaration.effMem d (P.declaration.ledSuit p.2) →
          (s, e) ∈ T' →
            ¬ P.declaration.effMem e (P.declaration.ledSuit p.2) := by
    obtain ⟨h1, h2⟩ := List.pairwise_cons.mp h.ordered
    refine List.pairwise_cons.mpr ⟨fun T hT p s a e hp ha hne he => ?_, h2⟩
    rcases List.mem_append.mp he with he | he
    · exact h1 T hT p s a e hp ha hne he
    · cases List.mem_singleton.mp he
      exact hv _ ((h.voids _ _).mpr
        ⟨T, List.mem_cons_of_mem _ hT, p, a, hp, rfl, ha, hne⟩)
  by_cases h3 : P.trick.length = 3
  · have ht : (P.step d).trick = [] := if_pos h3
    refine ⟨X :: Ts, ?_, by simp [ht], ⟨by simp [ht], by simp [ht]⟩, ?_, ?_,
      ?_, ⟨(if_pos h3).symm, _, hturn, h.won⟩, ?_⟩
    · intro T hT
      rcases List.mem_cons.mp hT with rfl | hT
      · exact ⟨by omega, _, hturn⟩
      · exact h.full T hT
    · intro s e
      rw [hplayed, ht, List.exists_mem_cons_iff (a := [])]
      simp
    · rw [ht]
      exact hnodup
    · intro s q
      rw [hvoids, ht, List.exists_mem_cons_iff (a := [])]
      simp [step_declaration]
    · rw [ht]
      exact List.pairwise_cons.mpr
        ⟨fun T _ p s a e _ _ _ he => absurd he List.not_mem_nil, hordered⟩
  · have ht : (P.step d).trick = X := if_neg h3
    have hl : (P.step d).leader = P.leader := if_neg h3
    refine ⟨Ts, h.full, ?_, ?_, ?_, ?_, ?_, hl ▸ h.won, ?_⟩
    · rw [ht]
      have := h.len
      omega
    · rw [ht, hl]
      exact hturn
    · rw [ht]
      exact hplayed
    · rw [ht]
      exact hnodup
    · rw [ht, step_declaration]
      exact hvoids
    · rw [ht]
      exact hordered

end PubState

/-- Every reachable record has a history of tricks. -/
theorem Reachable.exists_history {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) : ∃ Ts, P.History Ts := by
  obtain ⟨ω, ds, -, hds, rfl⟩ := hP
  induction ds using List.reverseRecOn with
  | nil => exact ⟨[], by simp, by simp [PubState.init],
      ⟨by simp [PubState.init], by simp [PubState.init]⟩,
      by simp [PubState.init], by simp [PubState.init],
      by simp [PubState.init], trivial, by simp⟩
  | append_singleton l d ih =>
      obtain ⟨hl, hd, -⟩ := (PlayState.legalFrom_append _ l [d]).mp hds
      obtain ⟨Ts, h⟩ := ih hl
      rw [PubState.replay_snoc]
      have hC := Coheres.replay ω K hl
      have hdh := PlayState.legalSet_subset _ hd
      refine h.step (fun hmem => ?_) fun q hq he =>
        hC.voids_sound _ q (hC.actor ▸ hq) d hdh (hC.declaration ▸ he)
      rw [hC.hands, Finset.mem_sdiff] at hdh
      obtain ⟨s, -, hs⟩ := Finset.mem_biUnion.mp hmem
      obtain rfl := (ω.existsUnique_mem d).unique (hC.played_sub s hs) hdh.1
      exact hdh.2 hs

end Texas42
