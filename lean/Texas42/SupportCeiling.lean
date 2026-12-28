/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.CapacityProfiles
import Texas42.ReachabilityWitness

/-!
# Texas 42 — a 46-bit ceiling on the reachable supports

Math §7.13.6 (claims REACH-06, REACH-11, REACH-11A; ledger row PA-D18, the
upper half). Every reachable support is the normal form of some *necessary
outer profile*: a declaration, the hidden capacities `k`, the hidden pool
`U`, and, for each suit context, the hidden seats recorded void in it. A
profile must satisfy three conditions that every legal prefix satisfies:

* `|U| = k₁ + k₂ + k₃`, and the capacities differ by at most one;
* a used context has a lead tile outside `U` (PA-D14);
* after `j` completed tricks at most `j` contexts are used, or `j + 1` when
  one of them is held only by seats that followed in the current trick
  (`Reachable.exists_outerProfile`, the necessary half of REACH-06).

The profiles are counted exactly, at 64,123,542,674,901. A profile may
decode to an unreachable support and two may decode to the same one, so
this is a ceiling and not the number of reachable supports.

The count is a generating function evaluated at one large number: the
monomials `x^|U| y^|Q|` become powers of `2 ^ 40`, wide enough that no
coefficient spills into the next.
-/

namespace Texas42

/-! ## The schedule: how many contexts can be void -/

namespace PubState

/-- The seats that have played to the current trick after its leader. -/
def followers (P : PubState) : List Seat := P.trick.tail.map Prod.fst

/-- Bookkeeping for the schedule: `C` holds the contexts led in completed
tricks, and any other recorded void belongs to a follower of the current
lead. The seat before a follower has also played to this trick. -/
private structure Schedule (P : PubState) (n : ℕ) (C : Finset Suit) :
    Prop where
  card_le : C.card ≤ n
  voids : ∀ s, ∀ q ∈ P.voids s, q ∈ C ∨
    ∃ p, P.trick.head? = some p ∧ P.declaration.ledSuit p.2 = q
      ∧ s ∈ P.followers
  len : P.trick.length ≤ 3
  seats : P.trick.map Prod.fst
    = (List.range P.trick.length).map P.leader.after

private theorem Schedule.step {P : PubState} {n : ℕ} {C : Finset Suit}
    (h : P.Schedule n C) (d : Domino) :
    ∃ n' C', (P.step d).Schedule n' C'
      ∧ n' = n + (if P.trick.length = 3 then 1 else 0) := by
  -- every void after the play is old, or the actor's at the current lead
  have hv : ∀ s, ∀ q ∈ (P.step d).voids s, q ∈ C ∨
      ∃ p, P.trick.head? = some p ∧ P.declaration.ledSuit p.2 = q
        ∧ (s ∈ P.followers ∨ s = P.actor) := by
    intro s q hq
    rw [step_voids] at hq
    have hold : q ∈ P.voids s → q ∈ C ∨
        ∃ p, P.trick.head? = some p ∧ P.declaration.ledSuit p.2 = q
          ∧ (s ∈ P.followers ∨ s = P.actor) := fun hq =>
      (h.voids s q hq).imp_right
        fun ⟨p, h1, h2, h3⟩ => ⟨p, h1, h2, Or.inl h3⟩
    rcases eq_or_ne s P.actor with rfl | hs
    · rcases htr : P.trick.head? with - | ⟨s0, d0⟩
      · rw [P.voidsAfter_lead d htr] at hq
        simpa only [htr] using hold hq
      · by_cases hf : P.declaration.effMem d (P.declaration.ledSuit d0)
        · rw [P.voidsAfter_follow d htr hf] at hq
          simpa only [htr] using hold hq
        · rw [P.voidsAfter_slough d htr hf, Function.update_self,
            Finset.mem_insert] at hq
          rcases hq with rfl | hq
          · exact Or.inr ⟨_, rfl, rfl, Or.inr rfl⟩
          · simpa only [htr] using hold hq
    · rw [P.voidsAfter_ne d hs] at hq
      exact hold hq
  by_cases h3 : P.trick.length = 3
  · obtain ⟨p, hp⟩ : ∃ p, P.trick.head? = some p := by
      rcases htr : P.trick with - | ⟨p, l⟩
      · simp [htr] at h3
      · exact ⟨p, rfl⟩
    have ht : (P.step d).trick = [] := if_pos h3
    refine ⟨n + 1, insert (P.declaration.ledSuit p.2) C, ⟨?_, ?_, ?_, ?_⟩,
      by rw [if_pos h3]⟩
    · exact (Finset.card_insert_le _ _).trans (Nat.succ_le_succ h.card_le)
    · intro s q hq
      refine Or.inl (Finset.mem_insert.mpr ?_)
      rcases hv s q hq with hC | ⟨p', hp', hq', -⟩
      · exact Or.inr hC
      · rw [hp, Option.some_inj] at hp'
        exact Or.inl (hp' ▸ hq'.symm)
    · simp [ht]
    · simp [ht]
  · have ht : (P.step d).trick = P.trick ++ [(P.actor, d)] := if_neg h3
    have hl : (P.step d).leader = P.leader := if_neg h3
    refine ⟨n, C, ⟨h.card_le, ?_, ?_, ?_⟩, by rw [if_neg h3, add_zero]⟩
    · intro s q hq
      refine (hv s q hq).imp_right ?_
      rintro ⟨p, hp, hq', hs⟩
      obtain ⟨l, hcons⟩ : ∃ l, P.trick = p :: l := by
        rcases htr : P.trick with - | ⟨p', l⟩
        · simp [htr] at hp
        · rw [htr, List.head?_cons, Option.some_inj] at hp
          exact ⟨l, by rw [hp]⟩
      refine ⟨p, by rw [ht, hcons]; rfl, by rw [step_declaration, hq'], ?_⟩
      unfold followers at hs ⊢
      rw [ht, hcons]
      rw [hcons] at hs
      simpa using hs
    · rw [ht, List.length_append, List.length_singleton]
      have := h.len
      omega
    · rw [ht, hl, List.map_append, List.length_append, List.length_singleton,
        List.range_succ, List.map_append, h.seats]
      rfl

private theorem exists_schedule (K : Contract) (ds : List Domino) :
    ∃ n C, (replay K ds).Schedule n C
      ∧ 4 * n + (replay K ds).trick.length = ds.length := by
  induction ds using List.reverseRecOn with
  | nil =>
      exact ⟨0, ∅, ⟨le_rfl, by simp [init], by simp [init], by simp [init]⟩,
        by simp [init]⟩
  | append_singleton l d ih =>
      obtain ⟨n, C, h, hn⟩ := ih
      obtain ⟨n', C', h', hn'⟩ := h.step d
      rw [replay_snoc]
      refine ⟨n', C', h', ?_⟩
      have ht : ((replay K l).step d).trick
        = if (replay K l).trick.length = 3 then []
          else (replay K l).trick ++ [((replay K l).actor, d)] := rfl
      rw [ht, hn', List.length_append, List.length_singleton]
      split_ifs with h3
      · rw [List.length_nil]; omega
      · rw [List.length_append, List.length_singleton]; omega

end PubState

/-! ## Outer profiles -/

/-- Hidden capacities, by offset from the viewer. -/
abbrev Caps := Fin 3 → Fin 8

namespace Caps

/-- The largest hidden capacity. -/
def top (k : Caps) : ℕ := max (k 0).val (max (k 1).val (k 2).val)

/-- The number of hidden tiles. -/
def total (k : Caps) : ℕ := (k 0).val + (k 1).val + (k 2).val

/-- The completed tricks the capacities show. An empty pool needs no voids
at all, so it counts as none. -/
def tricks (k : Caps) : ℕ := if k.total = 0 then 0 else 7 - k.top

/-- The hidden seats that must have followed in the current trick: low
seats, unless they can have led it (Math §7.13.3's `F(B)`). -/
def followed (k : Caps) : Finset (Fin 3) :=
  Finset.univ.filter fun i =>
    (k i).val < k.top ∧ (i = 0 ∨ (k (i - 1)).val < k.top)

/-- The capacities differ by at most one. -/
def Narrow (k : Caps) : Prop := ∀ i j, (k i).val ≤ (k j).val + 1

instance (k : Caps) : Decidable k.Narrow :=
  inferInstanceAs (Decidable (∀ _, _))

end Caps

/-- For each suit context, the hidden seats recorded void in it. -/
abbrev VoidMap := Suit → Finset (Fin 3)

namespace VoidMap

/-- The used contexts. -/
def used (M : VoidMap) : Finset Suit := Finset.univ.filter fun q => M q ≠ ∅

theorem mem_used {M : VoidMap} {q : Suit} : q ∈ M.used ↔ M q ≠ ∅ := by
  simp [used]

/-- The schedule language of Math §7.13.3: at most one context a completed
trick, and one more if only current followers are void in it. -/
def Scheduled (M : VoidMap) (k : Caps) : Prop :=
  M.used.card ≤ k.tricks
    ∨ (M.used.card = k.tricks + 1 ∧ ∃ q ∈ M.used, M q ⊆ k.followed)

instance (M : VoidMap) (k : Caps) : Decidable (M.Scheduled k) :=
  inferInstanceAs (Decidable (_ ∨ _))

end VoidMap

/-- A tagged outer profile `(δ, k, U, M)`. -/
abbrev OuterProfile := Declaration × Caps × Finset Domino × VoidMap

namespace OuterProfile

/-- The cells the profile describes. -/
def cells (p : OuterProfile) : CellSys (Fin 3) Domino where
  pool := p.2.2.1
  allowed i := p.2.2.1 \
    (Finset.univ.filter fun q => i ∈ p.2.2.2 q).biUnion p.1.effSuit
  cap i := (p.2.1 i).val

/-- The necessary conditions (Math §7.13.6). -/
def Admissible (p : OuterProfile) : Prop :=
  p.2.1.Narrow ∧ p.2.2.1.card = p.2.1.total
    ∧ (∀ q ∈ p.2.2.2.used, ¬ p.1.leadFiber q ⊆ p.2.2.1)
    ∧ p.2.2.2.Scheduled p.2.1

instance (p : OuterProfile) : Decidable p.Admissible :=
  inferInstanceAs (Decidable (_ ∧ _))

end OuterProfile

private theorem after_facts : ∀ (L m : Seat) (n : Fin 4) (i : Fin 3),
    ((hiddenSeat m i - L).val < n.val ∧ hiddenSeat m i ≠ L) →
      i = 0 ∨ (hiddenSeat m (i - 1) - L).val < n.val := by
  decide

private theorem after_sub : ∀ (L : Seat) (n : Fin 4),
    (L.after n.val - L).val = n.val := by
  decide

/-- The outer profile of a public record. -/
def outerProfile (m : Seat) (P : PubState) (U : Finset Domino) (k : Caps) :
    OuterProfile :=
  (P.declaration, k, U, fun q => if k.total = 0 then ∅ else
    Finset.univ.filter fun i => q ∈ P.voids (hiddenSeat m i))

/-- Every reachable record has a schedule whose completed tricks are the
ones its capacities show. -/
private theorem Reachable.exists_schedule {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) :
    ∃ n C, P.Schedule n C ∧ ∀ h, (∀ s, ViewerCtx.capacity P s
      + (if (s - P.leader).val < P.trick.length then 1 else 0) = h) →
        n = 7 - h := by
  obtain ⟨ω, ds, -, hds, rfl⟩ := hP
  obtain ⟨n, C, hS, hn⟩ := PubState.exists_schedule K ds
  refine ⟨n, C, hS, fun h hlev => ?_⟩
  have hC := Coheres.replay ω K hds
  have hg := PlayState.replay_grade hds
  rw [PlayState.gamma_init] at hg
  have hsum : ((PlayState.init ω K).replayFrom ds).gamma
      = ∑ s, ViewerCtx.capacity (PubState.replay K ds) s := by
    refine Finset.sum_congr rfl fun s _ => ?_
    rw [hC.hands s, Finset.card_sdiff_of_subset (hC.played_sub s),
      ω.card_hands]
    rfl
  have hact : ∀ (L : Seat) (t : Fin 4),
      ∑ s : Seat, (if (s - L).val < t.val then 1 else 0) = t.val := by
    decide
  have h1 := Finset.sum_congr rfl fun s (_ : s ∈ Finset.univ) => hlev s
  rw [Finset.sum_add_distrib, ← hsum,
    hact (PubState.replay K ds).leader
      ⟨(PubState.replay K ds).trick.length, Nat.lt_succ_of_le hS.len⟩] at h1
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    smul_eq_mul] at h1
  omega

/-- REACH-06 (necessity) and REACH-07: every reachable state has an
admissible outer profile with its cells (Math §7.13.6). -/
theorem Reachable.exists_outerProfile {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) :
    ∃ p : OuterProfile, p.Admissible ∧ p.cells = v.hiddenSys P
      ∧ p.1 = P.declaration := by
  obtain ⟨h, h7, hlev⟩ := hP.exists_capacity_level
  have hnar := hP.capacity_le_succ
  obtain ⟨B, hB⟩ := hP.hiddenSys_feasible
  have hlead := fun s q => hP.exists_lead_outside_pool (s := s) (q := q)
  set k : Caps := fun i => ⟨ViewerCtx.capacity P (hiddenSeat v.viewer i),
    Nat.lt_succ_of_le (Nat.sub_le _ _)⟩ with hk
  have hkv : ∀ i, (k i).val = ViewerCtx.capacity P (hiddenSeat v.viewer i) :=
    fun _ => rfl
  have hcard : (v.pool P).card = k.total := by
    have hpool : Finset.univ.biUnion B = v.pool P := hB.2.2
    rw [← hpool, Finset.card_biUnion fun i _ j _ hij => hB.2.1 i j hij,
      Fin.sum_univ_three]
    simp only [(hB.1 _).2, ViewerCtx.hiddenSys_cap]
    rfl
  refine ⟨outerProfile v.viewer P (v.pool P) k, ⟨fun i j => hnar _ _, hcard,
    ?_, ?_⟩, ?_, rfl⟩
  · intro q hq hsub
    have hne : (if k.total = 0 then ∅ else
        Finset.univ.filter fun i => q ∈ P.voids (hiddenSeat v.viewer i))
          ≠ (∅ : Finset (Fin 3)) := VoidMap.mem_used.mp hq
    split_ifs at hne with h0
    · exact hne rfl
    · obtain ⟨i, hi⟩ := Finset.nonempty_iff_ne_empty.mpr hne
      obtain ⟨d, hd⟩ := hlead _ q (Finset.mem_filter.mp hi).2
      exact (Finset.mem_sdiff.mp hd).2 (hsub (Finset.mem_sdiff.mp hd).1)
  · -- the schedule
    by_cases h0 : k.total = 0
    · left
      have : (outerProfile v.viewer P (v.pool P) k).2.2.2.used = ∅ := by
        simp [outerProfile, VoidMap.used, h0]
      rw [this]
      exact Nat.zero_le _
    -- the number of completed tricks is `7 - h`
    obtain ⟨n, C, hS, hn⟩ := hP.exists_schedule
    have hn7 : n = 7 - h := hn h hlev
    have hused : ∀ q, q ∈ (outerProfile v.viewer P (v.pool P) k).2.2.2.used ↔
        ∃ i, q ∈ P.voids (hiddenSeat v.viewer i) := by
      intro q
      rw [VoidMap.mem_used]
      simp [outerProfile, h0, Finset.filter_eq_empty_iff]
    set M := (outerProfile v.viewer P (v.pool P) k).2.2.2 with hM
    have hMq : ∀ q i, i ∈ M q ↔ q ∈ P.voids (hiddenSeat v.viewer i) := by
      intro q i
      simp [hM, outerProfile, h0]
    have hki : ∀ i, (k i).val + (if (hiddenSeat v.viewer i - P.leader).val
        < P.trick.length then 1 else 0) = h := fun i => hlev _
    have htri : k.tricks = 7 - k.top := if_neg h0
    have htop : k.top ≤ h := by
      have h0 := hki 0
      have h1 := hki 1
      have h2 := hki 2
      unfold Caps.top
      omega
    show M.Scheduled k
    unfold VoidMap.Scheduled
    rw [htri]
    -- the used contexts lie in `C`, plus at most the current lead
    by_cases hsub : M.used ⊆ C
    · left
      have := (Finset.card_le_card hsub).trans hS.card_le
      omega
    obtain ⟨q, hqM, hqC⟩ := Finset.not_subset.mp hsub
    obtain ⟨i, hi⟩ := (hused q).mp hqM
    obtain ⟨p, hp, hpq, -⟩ := (hS.voids _ q hi).resolve_left hqC
    have hins : M.used ⊆ insert q C := by
      intro q' hq'
      obtain ⟨i', hi'⟩ := (hused q').mp hq'
      rcases hS.voids _ q' hi' with h | ⟨p', hp', hpq', -⟩
      · exact Finset.mem_insert_of_mem h
      · rw [hp, Option.some_inj] at hp'
        rw [← hpq', ← hp', hpq]
        exact Finset.mem_insert_self _ _
    have hle : M.used.card ≤ n + 1 :=
      (Finset.card_le_card hins).trans
        ((Finset.card_insert_le _ _).trans (Nat.succ_le_succ hS.card_le))
    by_cases hth : k.top = h
    · rw [hth, ← hn7]
      rcases Nat.lt_or_ge M.used.card (n + 1) with hlt | hge
      · exact Or.inl (Nat.le_of_lt_succ hlt)
      refine Or.inr ⟨le_antisymm hle hge, q, hqM, ?_⟩
      -- a seat void at the current lead is a follower of the current trick
      intro i hiq
      obtain ⟨-, -, -, hfol⟩ :=
        (hS.voids _ q ((hMq q i).mp hiq)).resolve_left hqC
      obtain ⟨t, ht1, htlen, hseat⟩ : ∃ t, 1 ≤ t ∧ t < P.trick.length
          ∧ hiddenSeat v.viewer i = P.leader.after t := by
        unfold PubState.followers at hfol
        rw [List.map_tail, hS.seats] at hfol
        obtain ⟨t, ht, hte⟩ := List.mem_iff_getElem.mp hfol
        rw [List.length_tail, List.length_map, List.length_range] at ht
        refine ⟨t + 1, by omega, by omega, ?_⟩
        rw [← hte]
        simp
      have hlen := hS.len
      have hval : (hiddenSeat v.viewer i - P.leader).val = t := by
        rw [hseat]
        exact after_sub P.leader ⟨t, by omega⟩
      have hneL : hiddenSeat v.viewer i ≠ P.leader := by
        intro he
        rw [he, sub_self] at hval
        simp at hval
        omega
      have hlow : ∀ j, (hiddenSeat v.viewer j - P.leader).val < P.trick.length
          → (k j).val < k.top := by
        intro j hj
        have := hki j
        rw [if_pos hj] at this
        omega
      refine Finset.mem_filter.mpr ⟨Finset.mem_univ _, hlow i (by omega), ?_⟩
      exact (after_facts P.leader v.viewer ⟨P.trick.length, by omega⟩ i
        ⟨by simpa [hval] using htlen, hneL⟩).imp_right (hlow (i - 1))
    · -- all three hidden seats have played, and the trick counts as done
      left
      have := htop.lt_of_ne hth
      have : 0 < k.top := by
        unfold Caps.top
        unfold Caps.total at h0
        omega
      omega
  · unfold outerProfile OuterProfile.cells ViewerCtx.hiddenSys
    have hall : ∀ i, v.pool P \ (Finset.univ.filter fun q => i ∈
        (if k.total = 0 then ∅ else Finset.univ.filter
          fun i => q ∈ P.voids (hiddenSeat v.viewer i))).biUnion
            P.declaration.effSuit
        = v.allowed P (hiddenSeat v.viewer i) := by
      intro i
      unfold ViewerCtx.allowed
      by_cases h0 : k.total = 0
      · rw [h0] at hcard
        rw [Finset.card_eq_zero.mp hcard]
        simp
      · simp only [if_neg h0, Finset.mem_filter, Finset.mem_univ, true_and,
          Finset.filter_mem_eq_inter, Finset.univ_inter]
    unfold CellSys.hidden
    congr 1
    · funext i
      exact (hall i).trans (v.hiddenSys_allowed P i).symm
    · funext i
      exact (v.hiddenSys_cap P i).symm

/-! ## Counting outer profiles -/

/-- Digit extraction: coefficients below the base can be read off a sum of
powers. -/
private theorem digit_sum {X : ℕ} (hX : 0 < X) : ∀ (N : ℕ) (c : ℕ → ℕ),
    (∀ e, c e < X) → ∀ i < N,
      (∑ e ∈ Finset.range N, c e * X ^ e) / X ^ i % X = c i := by
  intro N
  induction N with
  | zero => intro c _ i hi; omega
  | succ N ih =>
      intro c hc i hi
      have hs : ∑ e ∈ Finset.range (N + 1), c e * X ^ e
          = c 0 + X * ∑ e ∈ Finset.range N, c (e + 1) * X ^ e := by
        rw [Finset.sum_range_succ', Finset.mul_sum, add_comm]
        congr 1
        · simp
        · exact Finset.sum_congr rfl fun e _ => by ring
      rw [hs]
      cases i with
      | zero => simp [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (hc 0)]
      | succ i =>
          rw [pow_succ', ← Nat.div_div_eq_div_mul,
            Nat.add_mul_div_left _ _ hX, Nat.div_eq_of_lt (hc 0), zero_add]
          exact ih (fun e => c (e + 1)) (fun e => hc _) i (by omega)

namespace OuterCount

/-- The pools and used contexts allowed together: every used context keeps
a lead tile outside the pool. -/
def pairs (δ : Declaration) : Finset (Finset Domino × Finset Suit) :=
  Finset.univ.filter fun a => ∀ q ∈ a.2, ¬ δ.leadFiber q ⊆ a.1

/-- `B_{n,u}` of Math §7.13.6: `n` hidden tiles and `u` used contexts. -/
def coeff (δ : Declaration) (n u : ℕ) : ℕ :=
  ((pairs δ).filter fun a => a.1.card = n ∧ a.2.card = u).card

/-- The base in which coefficients are packed. -/
def base : ℕ := 2 ^ 40

/-- The generating function at `x = base`, `y = base ^ 32`, as a product
over the lead fibers. -/
def packed (δ : Declaration) : ℕ :=
  ∏ q : Suit, ((1 + base) ^ (δ.leadFiber q).card
    + base ^ 32 * ((1 + base) ^ (δ.leadFiber q).card
      - base ^ (δ.leadFiber q).card))

/-- Choosing a set of tiles is choosing a part of each lead fiber. -/
private theorem sum_prod_leadFiber (δ : Declaration)
    (g : Suit → Finset Domino → ℕ) :
    ∑ U : Finset Domino, ∏ q, g q (U ∩ δ.leadFiber q)
      = ∏ q, ∑ V ∈ (δ.leadFiber q).powerset, g q V := by
  rw [Finset.prod_univ_sum]
  symm
  refine Finset.sum_nbij' (fun x => Finset.univ.biUnion x)
    (fun U q => U ∩ δ.leadFiber q) (fun _ _ => Finset.mem_univ _) ?_ ?_ ?_ ?_
  · intro U _
    exact Fintype.mem_piFinset.mpr fun q =>
      Finset.mem_powerset.mpr Finset.inter_subset_right
  · intro x hx
    funext q
    have hx' := fun q => Finset.mem_powerset.mp (Fintype.mem_piFinset.mp hx q)
    ext d
    simp only [Finset.mem_inter, Finset.mem_biUnion, Finset.mem_univ, true_and,
      Declaration.mem_leadFiber]
    constructor
    · rintro ⟨⟨q', hd⟩, rfl⟩
      have := Declaration.mem_leadFiber.mp (hx' q' hd)
      exact this ▸ hd
    · exact fun hd => ⟨⟨q, hd⟩, Declaration.mem_leadFiber.mp (hx' q hd)⟩
  · intro U _
    ext d
    simp [Declaration.mem_leadFiber]
  · intro x hx
    refine Finset.prod_congr rfl fun q _ => ?_
    congr 1
    have hx' := fun q => Finset.mem_powerset.mp (Fintype.mem_piFinset.mp hx q)
    ext d
    simp only [Finset.mem_inter, Finset.mem_biUnion, Finset.mem_univ, true_and,
      Declaration.mem_leadFiber]
    constructor
    · exact fun hd => ⟨⟨q, hd⟩, Declaration.mem_leadFiber.mp (hx' q hd)⟩
    · rintro ⟨⟨q', hd⟩, rfl⟩
      have := Declaration.mem_leadFiber.mp (hx' q' hd)
      exact this ▸ hd

/-- The generating function of the pairs is the product. -/
theorem sum_pairs (δ : Declaration) :
    ∑ a ∈ pairs δ, base ^ (a.1.card + 32 * a.2.card) = packed δ := by
  have hfiber : ∀ q, ∑ V ∈ (δ.leadFiber q).powerset,
      base ^ V.card * (1 + if δ.leadFiber q ⊆ V then 0 else base ^ 32)
      = (1 + base) ^ (δ.leadFiber q).card
        + base ^ 32 * ((1 + base) ^ (δ.leadFiber q).card
          - base ^ (δ.leadFiber q).card) := by
    intro q
    have hall : ∑ V ∈ (δ.leadFiber q).powerset, base ^ V.card
        = (1 + base) ^ (δ.leadFiber q).card := by
      rw [add_comm 1 base, ← Finset.sum_pow_mul_eq_add_pow]
      simp
    have hnot : ∑ V ∈ (δ.leadFiber q).powerset,
        (if δ.leadFiber q ⊆ V then 0 else base ^ V.card)
        = (1 + base) ^ (δ.leadFiber q).card
          - base ^ (δ.leadFiber q).card := by
      rw [← hall, ← Finset.sum_erase_add _ _ (Finset.mem_powerset_self _),
        ← Finset.sum_erase_add (δ.leadFiber q).powerset (fun V => base ^ V.card)
          (Finset.mem_powerset_self _), if_pos (Finset.Subset.refl _),
        add_zero, Nat.add_sub_cancel]
      refine Finset.sum_congr rfl fun V hV => if_neg fun h => ?_
      obtain ⟨hne, hV⟩ := Finset.mem_erase.mp hV
      exact hne (Finset.Subset.antisymm (Finset.mem_powerset.mp hV) h)
    rw [← hnot, Finset.mul_sum]
    nth_rewrite 1 [← hall]
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun V _ => ?_
    split_ifs <;> ring
  unfold packed
  rw [← Finset.prod_congr rfl fun q _ => hfiber q, ← sum_prod_leadFiber]
  unfold pairs
  rw [Finset.sum_filter, ← Finset.univ_product_univ, Finset.sum_product]
  refine Finset.sum_congr rfl fun U _ => ?_
  have hcard : ∑ q, (U ∩ δ.leadFiber q).card = U.card := by
    rw [Finset.card_eq_sum_card_fiberwise (f := δ.ledSuit) (t := Finset.univ)
      (fun _ _ => Finset.mem_coe.mpr (Finset.mem_univ _))]
    refine Finset.sum_congr rfl fun q _ => congrArg Finset.card ?_
    ext d
    simp [Declaration.mem_leadFiber]
  rw [Finset.prod_mul_distrib, Finset.prod_pow_eq_pow_sum, hcard,
    Finset.prod_one_add, Finset.mul_sum, Finset.powerset_univ]
  refine Finset.sum_congr rfl fun Q _ => ?_
  have hsub : ∀ q, δ.leadFiber q ⊆ U ∩ δ.leadFiber q ↔ δ.leadFiber q ⊆ U :=
    fun q => by simp [Finset.subset_inter_iff]
  simp only [hsub]
  split_ifs with h
  · rw [Finset.prod_congr rfl fun q hq => if_neg (h q hq), Finset.prod_const,
      pow_add, pow_mul]
  · push Not at h
    obtain ⟨q, hq, hs⟩ := h
    have h0 : ∏ q ∈ Q, (if δ.leadFiber q ⊆ U then 0 else base ^ 32) = 0 :=
      Finset.prod_eq_zero hq (if_pos hs)
    rw [h0, mul_zero]

set_option linter.constructorNameAsVariable false in
/-- The coefficients can be read off the packed product. -/
theorem coeff_eq (δ : Declaration) {n u : ℕ} (hn : n < 32) (hu : u < 9) :
    coeff δ n u = packed δ / base ^ (n + 32 * u) % base := by
  let c : ℕ → ℕ := fun e =>
    ((pairs δ).filter fun a => a.1.card + 32 * a.2.card = e).card
  have hU : ∀ U : Finset Domino, U.card ≤ 28 := fun U =>
    (Finset.card_le_univ U).trans Domino.card_domino.le
  have hQ : ∀ Q : Finset Suit, Q.card ≤ 8 := fun Q =>
    (Finset.card_le_univ Q).trans card_suit.le
  have hc : ∀ e, c e < base := by
    intro e
    refine lt_of_le_of_lt (Finset.card_le_univ _) ?_
    rw [Fintype.card_prod, Fintype.card_finset, Fintype.card_finset,
      Domino.card_domino, card_suit]
    norm_num [base]
  have hsum : packed δ = ∑ e ∈ Finset.range 288, c e * base ^ e := by
    rw [← sum_pairs, ← Finset.sum_fiberwise_of_maps_to
      (g := fun a : Finset Domino × Finset Suit => a.1.card + 32 * a.2.card)
      (t := Finset.range 288)]
    · refine Finset.sum_congr rfl fun e _ => Finset.sum_const_nat ?_
      intro a ha
      rw [Finset.mem_filter] at ha
      rw [ha.2]
    · intro a _
      have := hU a.1
      have := hQ a.2
      exact Finset.mem_range.mpr (by omega)
  rw [hsum, digit_sum (by norm_num [base]) 288 c hc _ (by omega)]
  unfold coeff
  refine congrArg Finset.card (Finset.filter_congr fun a _ => ?_)
  have := hU a.1
  omega

/-- The ways to hang nonempty sets of hidden seats on `u` used contexts
within the schedule. -/
def maps (k : Caps) (u : ℕ) : ℕ :=
  if u ≤ k.tricks then 7 ^ u
  else if u = k.tricks + 1 then 7 ^ u - (8 - 2 ^ k.followed.card) ^ u
  else 0

/-- Void maps with a given set of used contexts, and values in a family. -/
private theorem card_voidMaps (Q : Finset Suit) (p : Finset (Fin 3) → Prop)
    [DecidablePred p] :
    (Finset.univ.filter fun M : VoidMap => M.used = Q ∧ ∀ q ∈ Q, p (M q)).card
      = (Finset.univ.filter fun s : Finset (Fin 3) => s ≠ ∅ ∧ p s).card
        ^ Q.card := by
  have h : (Finset.univ.filter fun M : VoidMap =>
      M.used = Q ∧ ∀ q ∈ Q, p (M q))
      = Fintype.piFinset fun q => if q ∈ Q
          then Finset.univ.filter fun s : Finset (Fin 3) => s ≠ ∅ ∧ p s
          else {∅} := by
    ext M
    simp only [Finset.mem_filter, Finset.mem_univ, true_and,
      Fintype.mem_piFinset]
    constructor
    · rintro ⟨rfl, hM⟩ q
      by_cases hq : q ∈ M.used
      · rw [if_pos hq]
        exact Finset.mem_filter.mpr
          ⟨Finset.mem_univ _, VoidMap.mem_used.mp hq, hM q hq⟩
      · rw [if_neg hq, Finset.mem_singleton]
        exact not_not.mp fun h => hq (VoidMap.mem_used.mpr h)
    · intro hM
      have hin : ∀ q ∈ Q, M q ≠ ∅ ∧ p (M q) := fun q hq => by
        have := hM q
        rw [if_pos hq] at this
        exact (Finset.mem_filter.mp this).2
      refine ⟨?_, fun q hq => (hin q hq).2⟩
      ext q
      rw [VoidMap.mem_used]
      refine ⟨fun h => ?_, fun hq => (hin q hq).1⟩
      by_contra hq
      have := hM q
      rw [if_neg hq, Finset.mem_singleton] at this
      exact h this
  rw [h, Fintype.card_piFinset, ← Finset.prod_subset (Finset.subset_univ Q)
    (fun q _ hq => by rw [if_neg hq, Finset.card_singleton]),
    Finset.prod_congr rfl fun q hq => by rw [if_pos hq], Finset.prod_const]

private theorem card_nonempty_sets : ∀ F : Finset (Fin 3),
    (Finset.univ.filter fun s : Finset (Fin 3) => s ≠ ∅ ∧ True).card = 7
      ∧ (Finset.univ.filter fun s : Finset (Fin 3) => s ≠ ∅ ∧ ¬ s ⊆ F).card
        = 8 - 2 ^ F.card := by
  decide +kernel

/-- The number of scheduled void maps on a given set of contexts. -/
theorem card_scheduled (k : Caps) (Q : Finset Suit) :
    (Finset.univ.filter fun M : VoidMap => M.used = Q ∧ M.Scheduled k).card
      = maps k Q.card := by
  have hall := card_voidMaps Q fun _ => True
  have hnone := card_voidMaps Q fun s => ¬ s ⊆ k.followed
  rw [(card_nonempty_sets k.followed).1] at hall
  rw [(card_nonempty_sets k.followed).2] at hnone
  simp only [implies_true, and_true] at hall
  unfold maps
  split_ifs with h1 h2
  · rw [← hall]
    refine congrArg Finset.card (Finset.filter_congr fun M _ => ?_)
    exact and_iff_left_of_imp fun h => Or.inl (h ▸ h1)
  · rw [← hall, ← hnone, ← Finset.card_sdiff_of_subset]
    · refine congrArg Finset.card ?_
      ext M
      simp only [Finset.mem_filter, Finset.mem_univ, true_and,
        Finset.mem_sdiff, not_and, not_forall, not_not]
      constructor
      · rintro ⟨hM, hS⟩
        refine ⟨hM, fun _ => ?_⟩
        rcases hS with hS | ⟨-, q, hq, hs⟩
        · rw [hM] at hS
          omega
        · exact ⟨q, hM ▸ hq, hs⟩
      · rintro ⟨hM, h⟩
        obtain ⟨q, hq, hs⟩ := h hM
        exact ⟨hM, Or.inr ⟨hM ▸ h2, q, hM ▸ hq, hs⟩⟩
    · intro M hM
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hM ⊢
      exact hM.1
  · rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    rintro M - ⟨hM, hS | ⟨hS, -⟩⟩ <;> rw [hM] at hS <;> omega

/-- The outer profiles with a given declaration and given capacities. -/
def block (δ : Declaration) (k : Caps) : Finset (Finset Domino × VoidMap) :=
  Finset.univ.filter fun a => OuterProfile.Admissible (δ, k, a.1, a.2)

theorem mem_block {δ : Declaration} {k : Caps}
    {a : Finset Domino × VoidMap} : a ∈ block δ k ↔
      k.Narrow ∧ a.1.card = k.total
        ∧ (∀ q ∈ VoidMap.used a.2, ¬ δ.leadFiber q ⊆ a.1)
        ∧ VoidMap.Scheduled a.2 k := by
  unfold block
  rw [Finset.mem_filter_univ]
  rfl

theorem mem_pairs {δ : Declaration} {a : Finset Domino × Finset Suit} :
    a ∈ pairs δ ↔ ∀ q ∈ a.2, ¬ δ.leadFiber q ⊆ a.1 := by
  unfold pairs
  rw [Finset.mem_filter_univ]

attribute [irreducible] block pairs

/-- `C(k)` of Math §7.13.6, as a sum over the number of used contexts. -/
theorem card_block (δ : Declaration) {k : Caps} (hk : k.Narrow) :
    (block δ k).card
      = ∑ u ∈ Finset.range 9, coeff δ k.total u * maps k u := by
  have hmaps : ∀ a, a ∈ block δ k →
      (a.1, VoidMap.used a.2) ∈ (pairs δ).filter fun b => b.1.card = k.total :=
    fun a => by
      rw [mem_block, Finset.mem_filter, mem_pairs]
      exact fun h => ⟨h.2.2.1, h.2.1⟩
  rw [Finset.card_eq_sum_card_fiberwise
    (f := fun a : Finset Domino × VoidMap => (a.1, VoidMap.used a.2))
    (s := block δ k) (t := (pairs δ).filter fun b => b.1.card = k.total)
    fun a ha => hmaps a (Finset.mem_coe.mp ha)]
  have hfib : ∀ b ∈ (pairs δ).filter fun b => b.1.card = k.total,
      ((block δ k).filter fun a => (a.1, VoidMap.used a.2) = b).card
        = maps k b.2.card := by
    rintro ⟨U, Q⟩ hb
    rw [Finset.mem_filter, mem_pairs] at hb
    obtain ⟨h3, h2⟩ := hb
    rw [← card_scheduled k Q]
    refine Finset.card_nbij' (fun a => a.2) (fun M => (U, M)) ?_ ?_ ?_ ?_
    · rintro ⟨U', M⟩ ha
      rw [Finset.mem_coe, Finset.mem_filter, mem_block] at ha
      rw [Finset.mem_coe, Finset.mem_filter]
      exact ⟨Finset.mem_univ _, congrArg Prod.snd ha.2, ha.1.2.2.2⟩
    · intro M hM
      rw [Finset.mem_coe, Finset.mem_filter] at hM
      obtain ⟨-, rfl, h4⟩ := hM
      rw [Finset.mem_coe, Finset.mem_filter, mem_block]
      exact ⟨⟨hk, h2, h3, h4⟩, rfl⟩
    · rintro ⟨U', M⟩ ha
      rw [Finset.mem_coe, Finset.mem_filter] at ha
      exact Prod.ext (congrArg Prod.fst ha.2).symm rfl
    · exact fun M _ => rfl
  rw [Finset.sum_congr rfl hfib, ← Finset.sum_fiberwise_of_maps_to
    (g := fun b : Finset Domino × Finset Suit => b.2.card)
    (t := Finset.range 9)]
  · refine Finset.sum_congr rfl fun u _ => ?_
    rw [Finset.sum_const_nat (m := maps k u) fun b hb => by
      rw [Finset.mem_filter] at hb
      rw [hb.2], Finset.filter_filter]
    rfl
  · intro b _
    have : b.2.card ≤ 8 := (Finset.card_le_univ b.2).trans card_suit.le
    exact Finset.mem_range.mpr (by omega)

/-- The product does not depend on the declaration: every declaration has
lead fibers of sizes `1, …, 7`, and an empty one that contributes a
factor 1. -/
private theorem packed_eq : ∀ δ, packed δ = packed .notrump := by
  decide +kernel

/-- The number of outer profiles with capacities `k`, by arithmetic. -/
private def size (G : ℕ) (k : Caps) : ℕ :=
  ((List.range 9).map fun u =>
    G / base ^ (k.total + 32 * u) % base * maps k u).sum

private theorem sum_range_list (f : ℕ → ℕ) (n : ℕ) :
    ∑ u ∈ Finset.range n, f u = ((List.range n).map f).sum := rfl

private theorem card_block_eq_size (δ : Declaration) {k : Caps}
    (hk : k.Narrow) : (block δ k).card = size (packed .notrump) k := by
  have hn : k.total < 32 := by
    unfold Caps.total
    omega
  rw [card_block δ hk, size, ← packed_eq δ, ← sum_range_list]
  exact Finset.sum_congr rfl fun u hu => by
    rw [coeff_eq δ hn (Finset.mem_range.mp hu)]

private theorem sizes :
    (∑ k : Caps, if k.Narrow then size (packed .notrump) k else 0)
        = 7124838074989
      ∧ ∀ k : Caps, k.Narrow → size (packed .notrump) k ≤ 839220930919 := by
  decide +kernel

private theorem block_eq_empty (δ : Declaration) {k : Caps}
    (hk : ¬ k.Narrow) : block δ k = ∅ := by
  rw [Finset.eq_empty_iff_forall_notMem]
  intro a ha
  rw [mem_block] at ha
  exact hk ha.1

/-- With the declaration supplied, the outer profiles number exactly
7,124,838,074,989 (Math §7.13.6). -/
theorem sum_card_block (δ : Declaration) :
    ∑ k, (block δ k).card = 7124838074989 := by
  rw [← sizes.1]
  refine Finset.sum_congr rfl fun k _ => ?_
  split_ifs with hk
  · exact card_block_eq_size δ hk
  · rw [block_eq_empty δ hk, Finset.card_empty]

/-- With the declaration and the capacities supplied, there are at most
839,220,930,919 outer profiles (Math §7.13.6). -/
theorem card_block_le (δ : Declaration) (k : Caps) :
    (block δ k).card ≤ 839220930919 := by
  by_cases hk : k.Narrow
  · exact (card_block_eq_size δ hk).trans_le (sizes.2 k hk)
  · rw [block_eq_empty δ hk, Finset.card_empty]
    exact Nat.zero_le _

end OuterCount

/-- The admissible outer profiles, all declarations together. -/
def outerProfiles : Finset OuterProfile :=
  Finset.univ.filter OuterProfile.Admissible

theorem mem_outerProfiles {p : OuterProfile} :
    p ∈ outerProfiles ↔ p.Admissible := by
  unfold outerProfiles
  rw [Finset.mem_filter_univ]

/-- PA-D18 (REACH-11): there are exactly 64,123,542,674,901
declaration-tagged outer profiles (Math §7.13.6). -/
theorem card_outerProfiles :
    outerProfiles.card = 64123542674901 := by
  have h : outerProfiles.card
      = ∑ δ : Declaration, ∑ k : Caps, (OuterCount.block δ k).card := by
    unfold outerProfiles OuterCount.block
    simp only [Finset.card_filter]
    rw [Fintype.sum_prod_type]
    exact Finset.sum_congr rfl fun δ _ => Fintype.sum_prod_type _
  rw [h, Finset.sum_congr rfl fun δ _ => OuterCount.sum_card_block δ,
    Finset.sum_const, Finset.card_univ, card_declaration, smul_eq_mul]

/-! ## The ceilings -/

attribute [irreducible] outerProfiles

theorem PubState.replay_declaration (K : Contract) (ds : List Domino) :
    (replay K ds).declaration = K.declaration := by
  induction ds using List.reverseRecOn with
  | nil => rfl
  | append_singleton l d ih => rw [replay_snoc, step_declaration, ih]

/-- The normal form a profile describes. -/
def OuterProfile.code (p : OuterProfile) : SupportNF (Fin 3) Domino :=
  p.cells.compile

/-- Every legal view has an admissible outer profile with its support code,
its declaration and its capacities (Math §7.13.6). -/
theorem LegalView.exists_outerProfile {m : Seat} (h : LegalView m) :
    ∃ p : OuterProfile, p.Admissible ∧ p.code = h.code
      ∧ p.1 = h.contract.declaration
      ∧ ∀ i, (p.2.1 i).val = h.cells.cap i := by
  obtain ⟨p, hp, hc, hd⟩ := h.reachable.exists_outerProfile
  exact ⟨p, hp, congrArg CellSys.compile hc,
    hd.trans (PubState.replay_declaration _ _),
    fun i => congrFun (congrArg CellSys.cap hc) i⟩

theorem reachableSupports_subset_outer (m : Seat) :
    reachableSupports m ⊆ OuterProfile.code '' (outerProfiles : Set _) := by
  rintro _ ⟨h, rfl⟩
  obtain ⟨p, hp, hc, -⟩ := h.exists_outerProfile
  exact ⟨p, Finset.mem_coe.mpr (mem_outerProfiles.mpr hp), hc⟩

private theorem ncard_image_finset_le {α β : Type*} {S : Set β} {A : Finset α}
    {f : α → β} (h : S ⊆ f '' A) : S.ncard ≤ A.card :=
  (Set.ncard_le_ncard h ((Finset.finite_toSet A).image f)).trans
    ((Set.ncard_image_le (Finset.finite_toSet A)).trans
      (Set.ncard_coe_finset A).le)

/-- PA-D18 (REACH-11): at most 64,123,542,674,901 supports are reachable
(Math §7.13.6). -/
theorem ncard_reachableSupports_le (m : Seat) :
    (reachableSupports m).ncard ≤ 64123542674901 :=
  (ncard_image_finset_le (reachableSupports_subset_outer m)).trans
    card_outerProfiles.le

/-- PA-D18 (REACH-11A): with the declaration supplied, at most
7,124,838,074,989 supports are reachable, fewer than `2 ^ 43`
(Math §7.13.6). -/
theorem ncard_supports_of_declaration_le (m : Seat) (δ : Declaration) :
    {N | ∃ h : LegalView m, h.contract.declaration = δ
      ∧ h.code = N}.ncard ≤ 7124838074989 := by
  rw [← OuterCount.sum_card_block δ, ← Finset.card_sigma]
  refine ncard_image_finset_le
    (f := fun a : Σ _ : Caps, Finset Domino × VoidMap =>
      OuterProfile.code (δ, a.1, a.2.1, a.2.2)) ?_
  rintro _ ⟨h, rfl, rfl⟩
  obtain ⟨⟨δ', k, U, M⟩, hp, hc, hd, -⟩ := h.exists_outerProfile
  cases hd
  refine ⟨⟨k, U, M⟩, ?_, hc⟩
  rw [Finset.mem_coe, Finset.mem_sigma, OuterCount.mem_block]
  exact ⟨Finset.mem_univ _, hp⟩

/-- PA-D18 (REACH-11A): with the hidden capacities supplied, at most
9 · 839,220,930,919 supports are reachable, fewer than `2 ^ 43`
(Math §7.13.6). -/
theorem ncard_supports_of_capacities_le (m : Seat) (k : Fin 3 → ℕ) :
    {N | ∃ h : LegalView m, h.cells.cap = k ∧ h.code = N}.ncard
      ≤ 9 * 839220930919 := by
  let k' : Caps := fun i => Fin.ofNat 8 (k i)
  have hA : (Finset.univ.sigma fun δ => OuterCount.block δ k').card
      ≤ 9 * 839220930919 := by
    rw [Finset.card_sigma]
    refine (Finset.sum_le_card_nsmul _ _ _ fun δ _ =>
      OuterCount.card_block_le δ k').trans_eq ?_
    rw [Finset.card_univ, card_declaration, smul_eq_mul]
  refine (ncard_image_finset_le
    (f := fun a : Σ _ : Declaration, Finset Domino × VoidMap =>
      OuterProfile.code (a.1, k', a.2.1, a.2.2)) ?_).trans hA
  rintro _ ⟨h, rfl, rfl⟩
  obtain ⟨⟨δ, k₁, U, M⟩, hp, hc, -, hk⟩ := h.exists_outerProfile
  have hk' : k₁ = k' := funext fun i => Fin.ext (by
    show (k₁ i).val = h.cells.cap i % 8
    rw [← hk i, Nat.mod_eq_of_lt (k₁ i).isLt])
  cases hk'
  refine ⟨⟨δ, U, M⟩, ?_, hc⟩
  rw [Finset.mem_coe, Finset.mem_sigma, OuterCount.mem_block]
  exact ⟨Finset.mem_univ _, hp⟩

/-- PA-D18 (REACH-11A): with both supplied, at most 839,220,930,919
supports are reachable, fewer than `2 ^ 40` (Math §7.13.6). -/
theorem ncard_supports_of_declaration_capacities_le (m : Seat)
    (δ : Declaration) (k : Fin 3 → ℕ) :
    {N | ∃ h : LegalView m, h.contract.declaration = δ ∧ h.cells.cap = k
      ∧ h.code = N}.ncard ≤ 839220930919 := by
  let k' : Caps := fun i => Fin.ofNat 8 (k i)
  refine (ncard_image_finset_le (A := OuterCount.block δ k')
    (f := fun a => OuterProfile.code (δ, k', a.1, a.2)) ?_).trans
      (OuterCount.card_block_le δ k')
  rintro _ ⟨h, rfl, rfl, rfl⟩
  obtain ⟨⟨δ', k₁, U, M⟩, hp, hc, hd, hk⟩ := h.exists_outerProfile
  have hk' : k₁ = k' := funext fun i => Fin.ext (by
    show (k₁ i).val = h.cells.cap i % 8
    rw [← hk i, Nat.mod_eq_of_lt (k₁ i).isLt])
  cases hk'
  cases hd
  refine ⟨(U, M), ?_, hc⟩
  rw [Finset.mem_coe, OuterCount.mem_block]
  exact hp

end Texas42
