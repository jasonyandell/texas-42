/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SupportCeiling

/-!
# Texas 42 — a reachable support takes 26 to 46 bits

Math §7.13.6 (claims REACH-12, REACH-13; ledger row PA-D18). The ceiling is
`ncard_reachableSupports_le`. The floor counts supports from the first
trick: when every hidden seat still holds six or seven tiles, every pool of
the right size occurs. The seats that hold six have each played one tile,
and those tiles can be chosen to be trumps together, so the plays are
legal whatever the rest of the deal is. Of `7 + n` tiles, `n ≤ 3` are
always trumps under one declaration (`exists_trumps`).

Capacities and pool can be read off a support code, so distinct pairs are
distinct supports, voids or not. The exact count is not proved here; an
exhaustive computation outside the kernel gives 6,518,424,077,811.
-/

namespace Texas42

/-! ## Short openings for every pool -/

/-- Any set of tiles can be dealt out in three given sizes. -/
private theorem exists_split {U : Finset Domino} {k : Fin 3 → ℕ}
    (h : U.card = k 0 + k 1 + k 2) :
    ∃ B : Fin 3 → Finset Domino, (∀ i, (B i).card = k i)
      ∧ (∀ i j, i ≠ j → Disjoint (B i) (B j))
      ∧ Finset.univ.biUnion B = U := by
  obtain ⟨X, hX, hXc⟩ := Finset.exists_subset_card_eq (show k 0 ≤ U.card by omega)
  have hr : (U \ X).card = k 1 + k 2 := by
    rw [Finset.card_sdiff_of_subset hX]; omega
  obtain ⟨Y, hY, hYc⟩ :=
    Finset.exists_subset_card_eq (show k 1 ≤ (U \ X).card by omega)
  have hZ : ((U \ X) \ Y).card = k 2 := by
    rw [Finset.card_sdiff_of_subset hY]; omega
  have hXY : Disjoint X Y :=
    Finset.disjoint_of_subset_right hY Finset.disjoint_sdiff
  have hXZ : Disjoint X ((U \ X) \ Y) :=
    Finset.disjoint_of_subset_right Finset.sdiff_subset Finset.disjoint_sdiff
  have hYZ : Disjoint Y ((U \ X) \ Y) := Finset.disjoint_sdiff
  refine ⟨![X, Y, (U \ X) \ Y], ?_, ?_, ?_⟩
  · intro i
    fin_cases i
    · exact hXc
    · exact hYc
    · exact hZ
  · intro i j hij
    fin_cases i <;> fin_cases j <;>
      first
      | exact absurd rfl hij
      | exact hXY
      | exact hXZ
      | exact hYZ
      | exact hXY.symm
      | exact hXZ.symm
      | exact hYZ.symm
  · ext d
    have := @hX d
    have := @hY d
    simp only [Finset.mem_biUnion, Finset.mem_univ, true_and, Fin.exists_fin_succ,
      Finset.mem_sdiff] at *
    simp
    tauto

/-- The hidden capacities and the hidden pool of a view. -/
def LegalView.shape {m : Seat} (h : LegalView m) :
    (Fin 3 → ℕ) × Finset Domino := (h.cells.cap, h.cells.pool)

/-- The code of a view shows its capacities and its pool. -/
theorem LegalView.decode_shape {m : Seat} (h : LegalView m) :
    (h.code.decode.cap, h.code.decode.pool) = h.shape := by
  unfold code
  rw [CellSys.decode_compile (Fintype.card_fin 3) h.feasible]
  rfl

/-- The deal in which seat 0 holds `H` and hidden seat `i + 1` holds the
played tiles `g i` and the unseen tiles `B i`. -/
theorem exists_deal {U H : Finset Domino} {g B : Fin 3 → Finset Domino}
    (hH : H.card = 7) (hgB : ∀ i, (g i).card + (B i).card = 7)
    (hdH : ∀ i, Disjoint H (g i)) (hdg : ∀ i j, i ≠ j → Disjoint (g i) (g j))
    (hU : H ∪ Finset.univ.biUnion g = Uᶜ)
    (hdB : ∀ i j, i ≠ j → Disjoint (B i) (B j)) (hBU : ∀ i, B i ⊆ U) :
    ∃ ω : Deal, ω.hands 0 = H ∧ ∀ i : Fin 3, ω.hands i.succ = g i ∪ B i := by
  have hmem : ∀ d, (d ∈ H ∨ ∃ i, d ∈ g i) ↔ d ∉ U := fun d => by
    have := Finset.ext_iff.mp hU d
    simpa using this
  have hgB' : ∀ i j, Disjoint (g i) (B j) := fun i j =>
    Finset.disjoint_left.mpr fun d hd hd' =>
      (hmem d).mp (Or.inr ⟨i, hd⟩) (hBU j hd')
  have hHB : ∀ j, Disjoint H (B j) := fun j =>
    Finset.disjoint_left.mpr fun d hd hd' =>
      (hmem d).mp (Or.inl hd) (hBU j hd')
  exact ⟨{
    hands := Fin.cons H fun i => g i ∪ B i
    card_hands := by
      intro s
      refine Fin.cases hH (fun i => ?_) s
      show (g i ∪ B i).card = 7
      rw [Finset.card_union_of_disjoint (hgB' i i), hgB]
    disjoint := by
      have hc : ∀ i, Disjoint H (g i ∪ B i) := fun i =>
        Finset.disjoint_union_right.mpr ⟨hdH i, hHB i⟩
      intro s t
      refine Fin.cases ?_ (fun i => ?_) s <;>
        refine Fin.cases ?_ (fun j => ?_) t
      · exact fun h => absurd rfl h
      · exact fun _ => hc j
      · exact fun _ => (hc i).symm
      · intro h
        have hij : i ≠ j := fun e => h (e ▸ rfl)
        show Disjoint (g i ∪ B i) (g j ∪ B j)
        rw [Finset.disjoint_union_left, Finset.disjoint_union_right,
          Finset.disjoint_union_right]
        exact ⟨⟨hdg i j hij, hgB' i j⟩, (hgB' j i).symm, hdB i j hij⟩ },
    rfl, fun _ => rfl⟩

/-- The seat-0 viewer holds `H` and the hidden seat `i + 1` has played the
tiles `g i`; if that is a legal opening from every deal that fits, its
shape occurs. -/
private theorem exists_view {U H : Finset Domino} {g : Fin 3 → Finset Domino}
    (hH : H.card = 7) (hg : ∀ i, (g i).card ≤ 7)
    (hdH : ∀ i, Disjoint H (g i)) (hdg : ∀ i j, i ≠ j → Disjoint (g i) (g j))
    (hU : H ∪ Finset.univ.biUnion g = Uᶜ)
    (hplay : ∀ ω : Deal, ω.hands 0 = H → (∀ i : Fin 3, g i ⊆ ω.hands i.succ) →
      ∃ K ds, (PlayState.init ω K).LegalFrom ds
        ∧ ∀ i : Fin 3, (PubState.replay K ds).played i.succ = g i) :
    ∃ h : LegalView 0, h.shape = (fun i => 7 - (g i).card, U) := by
  have hmem : ∀ d, (d ∈ H ∨ ∃ i, d ∈ g i) ↔ d ∉ U := fun d => by
    have := Finset.ext_iff.mp hU d
    simpa using this
  have hcardU : U.card = (7 - (g 0).card) + (7 - (g 1).card)
      + (7 - (g 2).card) := by
    have h1 := congrArg Finset.card hU
    rw [Finset.card_union_of_disjoint
        ((Finset.disjoint_biUnion_right _ _ _).mpr fun i _ => hdH i),
      Finset.card_biUnion fun i _ j _ hij => hdg i j hij,
      Fin.sum_univ_three, Finset.card_compl, Domino.card_domino, hH] at h1
    have := hg 0
    have := hg 1
    have := hg 2
    have : U.card ≤ 28 := (Finset.card_le_univ U).trans Domino.card_domino.le
    omega
  obtain ⟨B, hBc, hBd, hBU⟩ := exists_split (k := fun i => 7 - (g i).card) hcardU
  obtain ⟨ω, hω, hωg⟩ := exists_deal hH (g := g) (B := B)
    (fun i => by rw [hBc]; have := hg i; omega) hdH hdg hU hBd
    fun i => hBU ▸ Finset.subset_biUnion_of_mem B (Finset.mem_univ i)
  obtain ⟨K, ds, hds, hpl⟩ := hplay ω hω fun i =>
    hωg i ▸ Finset.subset_union_left
  have hsub : (PubState.replay K ds).played 0 ⊆ H :=
    hω ▸ (Coheres.replay ω K hds).played_sub 0
  let h : LegalView 0 := ⟨K, H, ds, ω, hω, hds⟩
  have hseat : ∀ i : Fin 3, hiddenSeat 0 i = i.succ := by decide
  refine ⟨h, Prod.ext (funext fun i => ?_) ?_⟩
  · show (h.ctx.hiddenSys h.state).cap i = _
    rw [ViewerCtx.hiddenSys_cap]
    show 7 - ((PubState.replay K ds).played (hiddenSeat 0 i)).card = _
    rw [hseat, hpl]
  · show ViewerCtx.pool ⟨0, H⟩ (PubState.replay K ds) = U
    ext d
    have hd := hmem d
    have hs := @hsub d
    simp only [ViewerCtx.pool, ViewerCtx.hand, Finset.mem_sdiff,
      Finset.mem_univ, true_and, Finset.mem_union, Finset.mem_biUnion,
      Fin.exists_fin_succ, hpl] at *
    tauto

/-- The called suit of a declaration, `σ̂_7`. -/
abbrev trumps (δ : Declaration) : Finset Domino := δ.effSuit .called

theorem effMem_of_trumps : ∀ (δ : Declaration) (d e : Domino),
    δ.effMem d .called → δ.effMem e .called → δ.effMem e (δ.ledSuit d) := by
  decide +kernel

/-- Among `7 + n` tiles, `n ≤ 3` of them are trumps together under some
declaration. For `n = 3` these are three doubles or three tiles sharing a
pip (Math §7.13.6). -/
theorem exists_trumps {T : Finset Domino} {n : ℕ} (hn : n ≤ 3)
    (hT : T.card = 7 + n) : ∃ δ : Declaration, n ≤ (T ∩ trumps δ).card := by
  by_contra! h
  have hw : ∀ d : Domino, ∑ δ : Declaration,
      (if d ∈ trumps δ then 1 else 0) = 2 := by
    decide +kernel
  have h1 : ∑ δ : Declaration, (T ∩ trumps δ).card = 2 * T.card := by
    simp only [Finset.card_eq_sum_ones, ← Finset.filter_mem_eq_inter,
      Finset.sum_filter]
    rw [Finset.sum_comm, Finset.sum_congr rfl fun d _ => hw d, Finset.sum_const,
      Finset.mul_sum, Finset.sum_const]
    simp
  have hnt : T ∩ trumps .notrump = ∅ := by
    have : trumps .notrump = ∅ := by decide +kernel
    rw [this, Finset.inter_empty]
  have h2 : ∑ δ ∈ Finset.univ.erase Declaration.notrump, (T ∩ trumps δ).card
      ≤ 8 * (n - 1) := by
    refine (Finset.sum_le_card_nsmul _ _ (n - 1) fun δ _ =>
      Nat.le_sub_one_of_lt (h δ)).trans ?_
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ,
      card_declaration, smul_eq_mul]
  have h0 := h .notrump
  rw [← Finset.sum_erase_add _ _ (Finset.mem_univ Declaration.notrump), hnt,
    Finset.card_empty] at h1
  omega

/-- A trump may be played on a trump lead. -/
private theorem legal_trump {X : PlayState} {s : Seat} {d e : Domino}
    {l : List (Seat × Domino)} (ht : X.trick = (s, d) :: l)
    (hd : X.declaration.effMem d .called) (he : X.declaration.effMem e .called)
    (hh : e ∈ X.hands X.actor) : e ∈ X.legalSet := by
  have hf : e ∈ X.followSet d :=
    Finset.mem_filter.mpr ⟨hh, effMem_of_trumps _ _ _ hd he⟩
  rw [X.legalSet_follow (s0 := s) (d0 := d) (by rw [ht]; rfl) ⟨e, hf⟩]
  exact hf

/-- The state after the first and second plays of a hand, as far as the
next play needs it. -/
private theorem opening_facts (ω : Deal) (K : Contract) (a b : Domino) :
    (((PlayState.init ω K).step a).trick = [(K.bidder.after 0, a)]
      ∧ ((PlayState.init ω K).step a).actor = K.bidder.after 1
      ∧ ((PlayState.init ω K).step a).hands (K.bidder.after 1)
        = ω.hands (K.bidder.after 1))
    ∧ (((PlayState.init ω K).step a).step b).trick
        = [(K.bidder.after 0, a), (K.bidder.after 1, b)]
      ∧ (((PlayState.init ω K).step a).step b).actor = K.bidder.after 2
      ∧ (((PlayState.init ω K).step a).step b).hands (K.bidder.after 2)
        = ω.hands (K.bidder.after 2) := by
  have hne : ∀ L : Seat, L.after 1 ≠ L.after 0 ∧ L.after 2 ≠ L.after 0
      ∧ L.after 2 ≠ L.after 1 := by decide
  obtain ⟨h1, h2, h3⟩ := hne K.bidder
  have ha0 : (PlayState.init ω K).actor = K.bidder.after 0 := rfl
  have t1 : ((PlayState.init ω K).step a).trick
      = [(K.bidder.after 0, a)] := rfl
  have a1 : ((PlayState.init ω K).step a).actor = K.bidder.after 1 := rfl
  have t2 : (((PlayState.init ω K).step a).step b).trick
      = [(K.bidder.after 0, a), (K.bidder.after 1, b)] := rfl
  have a2 : (((PlayState.init ω K).step a).step b).actor
      = K.bidder.after 2 := rfl
  refine ⟨⟨t1, a1, ?_⟩, t2, a2, ?_⟩
  · rw [PlayState.hands_step_ne _ _ (by rw [ha0]; exact h1)]
    rfl
  · rw [PlayState.hands_step_ne _ _ (by rw [a1]; exact h3),
      PlayState.hands_step_ne _ _ (by rw [ha0]; exact h2)]
    rfl

private theorem legal_second {ω : Deal} {K : Contract} {a e : Domino}
    (ta : K.declaration.effMem a .called) (te : K.declaration.effMem e .called)
    (he : e ∈ ω.hands (K.bidder.after 1)) :
    e ∈ ((PlayState.init ω K).step a).legalSet := by
  obtain ⟨⟨ht, hact, hh⟩, -⟩ := opening_facts ω K a a
  refine legal_trump ht ?_ ?_ (by rw [hact, hh]; exact he) <;>
    rwa [PlayState.step_declaration]

private theorem legal_third {ω : Deal} {K : Contract} {a b e : Domino}
    (ta : K.declaration.effMem a .called) (te : K.declaration.effMem e .called)
    (he : e ∈ ω.hands (K.bidder.after 2)) :
    e ∈ (((PlayState.init ω K).step a).step b).legalSet := by
  obtain ⟨-, ht, hact, hh⟩ := opening_facts ω K a b
  refine legal_trump ht ?_ ?_ (by rw [hact, hh]; exact he) <;>
    rwa [PlayState.step_declaration, PlayState.step_declaration]

private theorem played_three (K : Contract) (a b c : Domino) :
    (PubState.replay K [a, b, c]).played
      = Function.update (Function.update (Function.update (fun _ => ∅)
          (K.bidder.after 0) {a}) (K.bidder.after 1) {b})
          (K.bidder.after 2) {c} := by
  have hne : ∀ L : Seat, L.after 1 ≠ L.after 0 ∧ L.after 2 ≠ L.after 0
      ∧ L.after 2 ≠ L.after 1 := by decide
  obtain ⟨h1, h2, h3⟩ := hne K.bidder
  have a0 : (PubState.init K).actor = K.bidder.after 0 := rfl
  have a1 : ((PubState.init K).step a).actor = K.bidder.after 1 := rfl
  have a2 : (((PubState.init K).step a).step b).actor
      = K.bidder.after 2 := rfl
  have h0 : (PubState.init K).played = fun _ => ∅ := rfl
  change (((PubState.init K).step a).step b |>.step c).played = _
  simp only [PubState.step_played, a0, a1, a2, h0, Function.update_of_ne h1,
    Function.update_of_ne h2, Function.update_of_ne h3, insert_empty_eq]

/-- Hidden seats that have each played at most one tile, all trumps, can
have done so in one legal opening, whatever the rest of the deal. -/
private theorem exists_opening {δ : Declaration} {g : Fin 3 → Finset Domino}
    (hg : ∀ i, (g i).card ≤ 1) (ht : ∀ i, g i ⊆ trumps δ) (ω : Deal)
    (hω : ∀ i : Fin 3, g i ⊆ ω.hands i.succ) :
    ∃ K ds, (PlayState.init ω K).LegalFrom ds
      ∧ ∀ i : Fin 3, (PubState.replay K ds).played i.succ = g i := by
  have hor : ∀ i, g i = ∅ ∨ ∃ a, g i = {a} := fun i =>
    (Nat.le_one_iff_eq_zero_or_eq_one.mp (hg i)).imp Finset.card_eq_zero.mp
      Finset.card_eq_one.mp
  have hmem : ∀ i a, g i = {a} → a ∈ ω.hands i.succ ∧ δ.effMem a .called :=
    fun i a h => by
      have ha : a ∈ g i := h ▸ Finset.mem_singleton_self a
      exact ⟨hω i ha, Declaration.mem_effSuit.mp (ht i ha)⟩
  let K : Seat → Contract := fun L => ⟨L, .point, 30, δ⟩
  have hins : ∀ a : Domino, insert a (∅ : Finset Domino) = {a} :=
    insert_empty_eq
  rcases hor 0 with h0 | ⟨a, h0⟩ <;> rcases hor 1 with h1 | ⟨b, h1⟩ <;>
    rcases hor 2 with h2 | ⟨c, h2⟩
  · refine ⟨K 0, [], trivial, fun i => ?_⟩
    fin_cases i
    exacts [h0.symm, h1.symm, h2.symm]
  · obtain ⟨hc, -⟩ := hmem 2 c h2
    refine ⟨K 3, [c], ⟨hc, trivial⟩, fun i => ?_⟩
    fin_cases i
    exacts [h0.symm, h1.symm, (hins c).trans h2.symm]
  · obtain ⟨hb, -⟩ := hmem 1 b h1
    refine ⟨K 2, [b], ⟨hb, trivial⟩, fun i => ?_⟩
    fin_cases i
    exacts [h0.symm, (hins b).trans h1.symm, h2.symm]
  · obtain ⟨hb, tb⟩ := hmem 1 b h1
    obtain ⟨hc, tc⟩ := hmem 2 c h2
    refine ⟨K 2, [b, c], ⟨hb, ?_, trivial⟩, fun i => ?_⟩
    · exact legal_second (K := K 2) tb tc hc
    · fin_cases i
      exacts [h0.symm, (hins b).trans h1.symm, (hins c).trans h2.symm]
  · obtain ⟨ha, -⟩ := hmem 0 a h0
    refine ⟨K 1, [a], ⟨ha, trivial⟩, fun i => ?_⟩
    fin_cases i
    exacts [(hins a).trans h0.symm, h1.symm, h2.symm]
  · -- the viewer sits between the two, and plays anything legal
    obtain ⟨ha, ta⟩ := hmem 0 a h0
    obtain ⟨hc, tc⟩ := hmem 2 c h2
    obtain ⟨v, hv⟩ := ((PlayState.init ω (K 3)).step c).legalSet_nonempty (by
      obtain ⟨⟨-, hact, hh⟩, -⟩ := opening_facts ω (K 3) c c
      rw [hact, hh, ← Finset.card_pos, ω.card_hands]
      decide)
    refine ⟨K 3, [c, v, a], ⟨hc, hv, ?_, trivial⟩, fun i => ?_⟩
    · exact legal_third (K := K 3) tc ta ha
    · have s0 : (K 3).bidder.after 0 = 3 := rfl
      have s1 : (K 3).bidder.after 1 = 0 := rfl
      have s2 : (K 3).bidder.after 2 = 1 := rfl
      rw [played_three, s0, s1, s2]
      fin_cases i
      exacts [h0.symm, h1.symm, h2.symm]
  · obtain ⟨ha, ta⟩ := hmem 0 a h0
    obtain ⟨hb, tb⟩ := hmem 1 b h1
    refine ⟨K 1, [a, b], ⟨ha, ?_, trivial⟩, fun i => ?_⟩
    · exact legal_second (K := K 1) ta tb hb
    · fin_cases i
      exacts [(hins a).trans h0.symm, (hins b).trans h1.symm, h2.symm]
  · obtain ⟨ha, ta⟩ := hmem 0 a h0
    obtain ⟨hb, tb⟩ := hmem 1 b h1
    obtain ⟨hc, tc⟩ := hmem 2 c h2
    refine ⟨K 1, [a, b, c], ⟨ha, ?_, ?_, trivial⟩, fun i => ?_⟩
    · exact legal_second (K := K 1) ta tb hb
    · exact legal_third (K := K 1) ta tc hc
    · fin_cases i
      exacts [(hins a).trans h0.symm, (hins b).trans h1.symm,
        (hins c).trans h2.symm]

/-- When every hidden seat holds six or seven tiles, every pool of the
right size occurs (Math §7.13.6). -/
theorem exists_view_of_pool {k : Fin 3 → ℕ} (h6 : ∀ i, 6 ≤ k i)
    (h7 : ∀ i, k i ≤ 7) {U : Finset Domino} (hU : U.card = k 0 + k 1 + k 2) :
    ∃ h : LegalView 0, h.shape = (k, U) := by
  have a0 := h6 0
  have a1 := h6 1
  have a2 := h6 2
  have b0 := h7 0
  have b1 := h7 1
  have b2 := h7 2
  obtain ⟨n, hn⟩ : ∃ n, n = (7 - k 0) + (7 - k 1) + (7 - k 2) := ⟨_, rfl⟩
  have hT : Uᶜ.card = 7 + n := by
    rw [Finset.card_compl, Domino.card_domino, hU]
    omega
  obtain ⟨δ, hδ⟩ := exists_trumps (by omega) hT
  obtain ⟨S, hS, hSc⟩ := Finset.exists_subset_card_eq hδ
  obtain ⟨g, hgc, hgd, hgS⟩ :=
    exists_split (k := fun i => 7 - k i) (hSc.trans hn)
  have hgS' : ∀ i, g i ⊆ S := fun i d hd =>
    hgS ▸ Finset.mem_biUnion.mpr ⟨i, Finset.mem_univ _, hd⟩
  have hST : S ⊆ Uᶜ := hS.trans Finset.inter_subset_left
  obtain ⟨h, hh⟩ := exists_view (U := U) (H := Uᶜ \ S) (g := g)
    (by rw [Finset.card_sdiff_of_subset hST, hT, hSc]; omega)
    (fun i => by rw [hgc]; omega)
    (fun i => Finset.disjoint_of_subset_right (hgS' i) Finset.sdiff_disjoint)
    hgd (by rw [hgS, Finset.sdiff_union_of_subset hST])
    (fun ω _ hω => exists_opening (fun i => by
        rw [hgc]
        have := h6 i
        omega)
      (fun i => (hgS' i).trans (hS.trans Finset.inter_subset_right)) ω hω)
  refine ⟨h, hh.trans (Prod.ext (funext fun i => ?_) rfl)⟩
  show 7 - (g i).card = k i
  rw [hgc]
  have := h6 i
  have := h7 i
  omega

/-! ## The floor -/

/-- The profiles with six or seven tiles in every hidden hand, each with
every pool of its size. -/
def openShapes : Finset (Σ _ : Fin 3 → Fin 2, Finset Domino) :=
  Finset.univ.sigma fun c =>
    Finset.univ.powersetCard (18 + (c 0).val + (c 1).val + (c 2).val)

/-- The four families together: `C(28,21) + 3 C(28,20) + 3 C(28,19) +
C(28,18)` (Math §7.13.6). -/
theorem card_openShapes : openShapes.card = 44352165 := by
  unfold openShapes
  rw [Finset.card_sigma]
  simp only [Finset.card_powersetCard, Finset.card_univ, Domino.card_domino]
  decide +kernel

/-- PA-D18 (REACH-12): at least 44,352,165 supports are reachable
(Math §7.13.6). The capacities and the pool alone tell them apart. -/
theorem le_ncard_reachableSupports (m : Seat) :
    44352165 ≤ (reachableSupports m).ncard := by
  rw [← card_openShapes, reachableSupports_eq m 0]
  have hfin := finite_reachableSupports 0
  let shape : SupportNF (Fin 3) Domino → (Fin 3 → ℕ) × Finset Domino :=
    fun N => (N.decode.cap, N.decode.pool)
  let f : (Σ _ : Fin 3 → Fin 2, Finset Domino) → (Fin 3 → ℕ) × Finset Domino :=
    fun a => (fun i => 6 + (a.1 i).val, a.2)
  have hf : Function.Injective f := by
    rintro ⟨c, U⟩ ⟨c', U'⟩ h
    obtain ⟨h1, h2⟩ := Prod.mk.inj h
    have hc : c = c' := funext fun i => Fin.ext (by
      have := congrFun h1 i
      simpa using this)
    cases hc
    cases h2
    rfl
  have hsub : f '' (openShapes : Set _) ⊆ shape '' reachableSupports 0 := by
    rintro _ ⟨⟨c, U⟩, ha, rfl⟩
    have hU : U.card = 18 + (c 0).val + (c 1).val + (c 2).val :=
      (Finset.mem_powersetCard.mp
        (Finset.mem_sigma.mp (Finset.mem_coe.mp ha)).2).2
    obtain ⟨h, hh⟩ := exists_view_of_pool (k := fun i => 6 + (c i).val)
      (U := U) (fun i => Nat.le_add_right _ _)
      (fun i => by have := (c i).isLt; omega) (by rw [hU]; ring)
    exact ⟨h.code, ⟨h, rfl⟩, h.decode_shape.trans hh⟩
  calc openShapes.card = (f '' (openShapes : Set _)).ncard := by
        rw [Set.ncard_image_of_injective _ hf, Set.ncard_coe_finset]
    _ ≤ (shape '' reachableSupports 0).ncard :=
        Set.ncard_le_ncard hsub (hfin.image _)
    _ ≤ (reachableSupports 0).ncard := Set.ncard_image_le hfin

/-! ## The interval -/

/-- PA-D18 (REACH-13): the number of reachable supports lies strictly
between `2 ^ 25` and `2 ^ 46`, for every viewer (Math §7.13.6). -/
theorem reachableSupports_interval (m : Seat) :
    2 ^ 25 < (reachableSupports m).ncard
      ∧ (reachableSupports m).ncard < 2 ^ 46 :=
  ⟨lt_of_lt_of_le (by norm_num) (le_ncard_reachableSupports m),
    (ncard_reachableSupports_le m).trans_lt (by norm_num)⟩

/-- PA-D18 (REACH-13): `26 ≤ ⌈log₂ |𝓡_Str^m|⌉ ≤ 46` (Math §7.13.6). -/
theorem clog_ncard_reachableSupports (m : Seat) :
    26 ≤ Nat.clog 2 (reachableSupports m).ncard
      ∧ Nat.clog 2 (reachableSupports m).ncard ≤ 46 := by
  obtain ⟨h1, h2⟩ := reachableSupports_interval m
  exact ⟨(Nat.lt_clog_iff_pow_lt one_lt_two).mpr h1,
    Nat.clog_le_of_le_pow h2.le⟩

/-- PA-D18 (REACH-13), for codes: a fixed-width code of `b` bits that tells
every two reachable supports apart exists when `b ≥ 46`, and only if
`b ≥ 26` (Math §7.13.6). -/
theorem fixedWidth_code (m : Seat) (b : ℕ) :
    (46 ≤ b → ∃ f : reachableSupports m → (Fin b → Bool),
        Function.Injective f)
      ∧ ((∃ f : reachableSupports m → (Fin b → Bool),
        Function.Injective f) → 26 ≤ b) := by
  obtain ⟨h1, h2⟩ := reachableSupports_interval m
  haveI : Fintype (reachableSupports m) := (finite_reachableSupports m).fintype
  have hR : Fintype.card (reachableSupports m) = (reachableSupports m).ncard :=
    (Nat.card_eq_fintype_card).symm.trans (Nat.card_coe_set_eq _)
  have hB : Fintype.card (Fin b → Bool) = 2 ^ b := by simp
  constructor
  · intro hb
    have hle : Fintype.card (reachableSupports m)
        ≤ Fintype.card (Fin b → Bool) := by
      rw [hR, hB]
      exact h2.le.trans (Nat.pow_le_pow_right two_pos hb)
    obtain ⟨f⟩ := Function.Embedding.nonempty_of_card_le hle
    exact ⟨f, f.injective⟩
  · rintro ⟨f, hf⟩
    have hle := Fintype.card_le_of_injective f hf
    rw [hR, hB] at hle
    exact (Nat.pow_lt_pow_iff_right one_lt_two).mp (h1.trans_le hle)

end Texas42
