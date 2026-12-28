/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.BestResponse

/-!
# Texas 42 — local hand order is a gauge (PA-F01)

Math §9.6 (**HAND-06**). An encoding `χ` puts the viewer's seven dealt tiles
into seven slots. `slotProc` is the contracted hand played in slot
coordinates: the viewer names a slot, and the tile in it is played. Its value
is the physical value (`slotVal_eq_handVal`), so it does not depend on `χ`,
and its action values move with the slots:
`V(χ') = V(χ)` and `Q_χ'(i) = Q_χ(ρ⁻¹ i)` for `χ' = χ ∘ ρ⁻¹`.

The encoding and the output index are transported together. A rule that
looks at slot numbers does not obey the gauge by itself
(`fixed_slot_not_invariant`).
-/

namespace Texas42

namespace BeliefProc

variable {S A B O L : Type} [Fintype O] [DecidableEq O] [Fintype L]
  [DecidableEq L]

/-- PA-F01: the same decision process with its actions named through `e`. -/
def relabel (P : BeliefProc S A O L) (e : B → A) : BeliefProc S B O L where
  kernel s b := P.kernel s (e b)
  reward s b := P.reward s (e b)
  stepS s b := P.stepS s (e b)
  util := P.util

theorem latentVal_relabel (P : BeliefProc S A O L) (e : B → A) (τ : S → B)
    (n : ℕ) (s : S) :
    (P.relabel e).latentVal τ n s = P.latentVal (e ∘ τ) n s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
      funext l
      simp only [latentVal, ih]
      rfl

/-- Two problems whose policies attain the same values have the same best
value. -/
theorem bestVal_eq {P : BeliefProc S A O L} {P' : BeliefProc S B O L}
    {C : S → Finset A} {C' : S → Finset B} (hC : ∀ s, (C s).Nonempty)
    (hC' : ∀ s, (C' s).Nonempty) {n : ℕ} {s : S} {β : FinPMF L}
    (fwd : ∀ σ ∈ Policies C, ∃ τ ∈ Policies C',
      β.exp (P'.latentVal τ n s) = β.exp (P.latentVal σ n s))
    (back : ∀ τ ∈ Policies C', ∃ σ ∈ Policies C,
      β.exp (P.latentVal σ n s) = β.exp (P'.latentVal τ n s)) :
    P.bestVal hC n s β = P'.bestVal hC' n s β := by
  have same : (fun σ => β.exp (P.latentVal σ n s)) '' Policies C
      = (fun τ => β.exp (P'.latentVal τ n s)) '' Policies C' :=
    Set.Subset.antisymm (by rintro _ ⟨σ, hσ, rfl⟩; exact fwd σ hσ)
      (by rintro _ ⟨τ, hτ, rfl⟩; exact back τ hτ)
  have best := P.isGreatest_bestVal hC n s β
  rw [same] at best
  exact best.unique (P'.isGreatest_bestVal hC' n s β)

section Pin

variable [DecidableEq S]

/-- PA-F01: the choices `C` with action `a` prescribed at the record `s`. -/
def pin (C : S → Finset A) (s : S) (a : A) : S → Finset A :=
  Function.update C s {a}

theorem pin_nonempty {C : S → Finset A} (hC : ∀ s, (C s).Nonempty) (s : S)
    (a : A) (r : S) : (pin C s a r).Nonempty := by
  by_cases h : r = s
  · subst h; simp [pin]
  · simpa [pin, h] using hC r

theorem mem_policies_pin {C : S → Finset A} {s : S} {a : A} {σ : S → A} :
    σ ∈ Policies (pin C s a) ↔ σ s = a ∧ ∀ r, r ≠ s → σ r ∈ C r := by
  constructor
  · intro h
    refine ⟨by simpa [pin] using h s, fun r hr => ?_⟩
    simpa [pin, hr] using h r
  · rintro ⟨h, h'⟩ r
    by_cases hr : r = s
    · subst hr; simpa [pin] using h
    · simpa [pin, hr] using h' r hr

/-- PA-F01: the action value `Q(a)` at `(s, β)`, the best value among the
policies that take `a` at `s`. -/
noncomputable def actionVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) (a : A) : ℚ :=
  P.bestVal (pin_nonempty hC s a) n s β

end Pin

end BeliefProc

open BeliefProc

theorem ViewerCtx.legalSet_subset_hand0 (v : ViewerCtx) (P : PubState) :
    v.legalSet P ⊆ v.hand0 :=
  (PlayState.legalSet_subset _).trans Finset.sdiff_subset

/-- PA-F01 (Math §9.6): an encoding of the viewer's hand, slots to physical
tiles. The slots keep their tiles through the play; a played tile only stops
being legal. -/
abbrev SlotOrder (v : ViewerCtx) := Fin 7 ≃ {d // d ∈ v.hand0}

/-- PA-F01 (Math §9.6): the re-encoding `χ' = χ ∘ ρ⁻¹`. -/
def SlotOrder.reencode {v : ViewerCtx} (χ : SlotOrder v)
    (ρ : Equiv.Perm (Fin 7)) : SlotOrder v := ρ.symm.trans χ

section Slots

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

/-- PA-F01: the contracted hand in slot coordinates. The viewer names a slot
and the tile in that slot is played. -/
def slotProc (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (χ : SlotOrder v) :
    BeliefProc (List Domino) (Fin 7) Domino (Deal × Z) :=
  (handProc v F U).relabel fun i => (χ i).1

/-- The viewer has to choose at this record: its turn, with a legal tile. -/
def Decides (K : Contract) (v : ViewerCtx) (ds : List Domino) : Prop :=
  (PubState.replay K ds).actor = v.viewer
    ∧ (v.legalSet (PubState.replay K ds)).Nonempty

theorem handChoices_of_decides {v : ViewerCtx} {ds : List Domino}
    (h : Decides K v ds) :
    handChoices K v ds = v.legalSet (PubState.replay K ds) := if_pos h

theorem handChoices_of_not_decides {v : ViewerCtx} {ds : List Domino}
    (h : ¬ Decides K v ds) : handChoices K v ds = Finset.univ := if_neg h

/-- PA-F01: the slots that hold a legal tile. Where the viewer has nothing to
choose, every slot is allowed, as in `handChoices`. -/
def slotChoices (K : Contract) (v : ViewerCtx) (χ : SlotOrder v)
    (ds : List Domino) : Finset (Fin 7) :=
  Finset.univ.filter fun i => (χ i).1 ∈ handChoices K v ds

theorem mem_slotChoices {v : ViewerCtx} {χ : SlotOrder v} {ds : List Domino}
    {i : Fin 7} : i ∈ slotChoices K v χ ds ↔ (χ i).1 ∈ handChoices K v ds := by
  simp [slotChoices]

theorem slotChoices_nonempty (K : Contract) (v : ViewerCtx) (χ : SlotOrder v)
    (ds : List Domino) : (slotChoices K v χ ds).Nonempty := by
  by_cases h : Decides K v ds
  · obtain ⟨d, hd⟩ := h.2
    refine ⟨χ.symm ⟨d, v.legalSet_subset_hand0 _ hd⟩, mem_slotChoices.mpr ?_⟩
    rw [Equiv.apply_symm_apply, handChoices_of_decides h]
    exact hd
  · refine ⟨0, mem_slotChoices.mpr ?_⟩
    rw [handChoices_of_not_decides h]
    exact Finset.mem_univ _

/-- PA-F01: re-encoding carries the legal slots along. -/
theorem slotChoices_reencode (v : ViewerCtx) (χ : SlotOrder v)
    (ρ : Equiv.Perm (Fin 7)) (ds : List Domino) :
    slotChoices K v (χ.reencode ρ) ds
      = (slotChoices K v χ ds).map ρ.toEmbedding := by
  ext i
  rw [Finset.mem_map_equiv, mem_slotChoices, mem_slotChoices]
  rfl

/-- PA-F01: the physical value `V` of the viewer's position, a maximum over
policies on tiles. -/
noncomputable def handVal (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) : ℚ :=
  (handProc v F U).bestVal (handChoices_nonempty K v) (28 - ds.length) ds β

/-- PA-F01: the physical action value `Q(d)` of the tile `d`. -/
noncomputable def handQ (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (d : Domino) : ℚ :=
  (handProc v F U).actionVal (handChoices_nonempty K v) (28 - ds.length) ds β d

/-- PA-F01: the value `V(χ)` computed in slot coordinates. -/
noncomputable def slotVal (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (χ : SlotOrder v) : ℚ :=
  (slotProc v F U χ).bestVal (slotChoices_nonempty K v χ) (28 - ds.length) ds β

/-- PA-F01: the action value `Q_χ(i)` of slot `i`. -/
noncomputable def slotQ (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (χ : SlotOrder v) (i : Fin 7) : ℚ :=
  (slotProc v F U χ).actionVal (slotChoices_nonempty K v χ) (28 - ds.length) ds β i

/-! ## The gauge -/

/-- A slot policy, carried along by the re-encoding, plays the same tiles. -/
theorem slotProc_reencode_latentVal (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (χ : SlotOrder v)
    (ρ : Equiv.Perm (Fin 7)) (τ : List Domino → Fin 7) (n : ℕ)
    (ds : List Domino) :
    (slotProc v F U (χ.reencode ρ)).latentVal (ρ ∘ τ) n ds
      = (slotProc v F U χ).latentVal τ n ds := by
  unfold slotProc
  rw [latentVal_relabel, latentVal_relabel]
  congr 1
  funext r
  simp [SlotOrder.reencode]

/-- PA-F01 (**HAND-06**, Math §9.6): `V(χ') = V(χ)`. -/
theorem slotVal_reencode (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (χ : SlotOrder v) (ρ : Equiv.Perm (Fin 7)) :
    slotVal v F U ds β (χ.reencode ρ) = slotVal v F U ds β χ := by
  symm
  refine bestVal_eq _ _ (fun τ hτ => ⟨ρ ∘ τ, fun r => ?_, ?_⟩)
    fun τ hτ => ⟨ρ.symm ∘ τ, fun r => ?_, ?_⟩
  · rw [slotChoices_reencode, Finset.mem_map_equiv]
    simpa using hτ r
  · rw [slotProc_reencode_latentVal]
  · have := hτ r
    rwa [slotChoices_reencode, Finset.mem_map_equiv] at this
  · rw [← slotProc_reencode_latentVal v F U χ ρ, ← Function.comp_assoc]
    simp

/-- PA-F01 (**HAND-06**, Math §9.6): `Q_χ'(i) = Q_χ(ρ⁻¹ i)`. -/
theorem slotQ_reencode (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (χ : SlotOrder v) (ρ : Equiv.Perm (Fin 7))
    (i : Fin 7) :
    slotQ v F U ds β (χ.reencode ρ) i = slotQ v F U ds β χ (ρ.symm i) := by
  symm
  refine bestVal_eq (pin_nonempty (slotChoices_nonempty K v χ) _ _)
    (pin_nonempty (slotChoices_nonempty K v (χ.reencode ρ)) _ _) (fun τ hτ => ⟨ρ ∘ τ, ?_, ?_⟩)
    fun τ hτ => ⟨ρ.symm ∘ τ, ?_, ?_⟩
  · rw [mem_policies_pin] at hτ ⊢
    refine ⟨by simp [hτ.1], fun r hr => ?_⟩
    rw [slotChoices_reencode, Finset.mem_map_equiv]
    simpa using hτ.2 r hr
  · rw [slotProc_reencode_latentVal]
  · rw [mem_policies_pin] at hτ ⊢
    refine ⟨by simp [hτ.1], fun r hr => ?_⟩
    have := hτ.2 r hr
    rwa [slotChoices_reencode, Finset.mem_map_equiv] at this
  · rw [← slotProc_reencode_latentVal v F U χ ρ, ← Function.comp_assoc]
    simp

/-! ## Slot coordinates compute the physical values -/

/-- Two policies that agree wherever the viewer has to choose have the same
value in every compatible deal. -/
theorem handProc_latentVal_policy_congr (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) {σ τ : List Domino → Domino}
    (hσ : σ ∈ Policies (handChoices K v))
    (agree : ∀ ds, Decides K v ds → τ ds = σ ds) {ω : Deal} {z : Z}
    (n : ℕ) (ds : List Domino) (hω : v.Compatible K ds ω)
    (hn : ds.length + n = 28) :
    (handProc v F U).latentVal τ n ds (ω, z)
      = (handProc v F U).latentVal σ n ds (ω, z) := by
  induction n generalizing ds with
  | zero => rfl
  | succ n ih =>
      have co := Coheres.replay ω K hω.2
      have some := PlayState.legalSet_nonempty_of_lt hω.2 (by omega)
      rw [← co.legalSet, ← co.actor] at some
      have own : (PubState.replay K ds).actor = v.viewer →
          (⟨(PubState.replay K ds).actor,
            ω.hands (PubState.replay K ds).actor⟩ : ViewerCtx) = v :=
        fun turn => by rw [turn, hω.1]
      have same : (handProc v F U).kernel ds (τ ds) (ω, z)
          = (handProc v F U).kernel ds (σ ds) (ω, z) := by
        by_cases turn : (PubState.replay K ds).actor = v.viewer
        · rw [agree ds ⟨turn, own turn ▸ some⟩]
        · simp only [handProc, if_neg turn]
      refine Finset.sum_congr rfl fun y _ => ?_
      change ((handProc v F U).kernel ds (τ ds) (ω, z)).mass y
          * (0 + (handProc v F U).latentVal τ n (ds ++ [y.1]) y.2)
        = ((handProc v F U).kernel ds (σ ds) (ω, z)).mass y
          * (0 + (handProc v F U).latentVal σ n (ds ++ [y.1]) y.2)
      rw [same]
      rcases (((handProc v F U).kernel ds (σ ds) (ω, z)).nonneg y).eq_or_lt
        with zero | pos
      · rw [← zero, zero_mul, zero_mul]
      obtain ⟨d, hd, rfl⟩ := FinPMF.exists_preimage_of_mem_support_map pos
      have legal : d ∈ ((PlayState.init ω K).replayFrom ds).legalSet := by
        rw [← co.legalSet, ← co.actor]
        split_ifs at hd with turn
        · rw [own turn] at some ⊢
          have choice := hσ ds
          rw [handChoices, if_pos ⟨turn, some⟩] at choice
          have : d = σ ds := by
            by_contra hne
            simp [FinPMF.pure, hne] at hd
          exact this ▸ choice
        · exact F.legal _ _ _ _ rfl some hd
      rw [ih (ds ++ [d]) ⟨hω.1, (PlayState.legalFrom_append _ _ _).mpr
          ⟨hω.2, legal, trivial⟩⟩ (by simp; omega)]

/-- Every policy on tiles is played by a policy on slots. -/
theorem exists_slot_policy (v : ViewerCtx) (χ : SlotOrder v)
    {σ : List Domino → Domino} (hσ : σ ∈ Policies (handChoices K v)) :
    ∃ τ ∈ Policies (slotChoices K v χ),
      ∀ ds, Decides K v ds → (χ (τ ds)).1 = σ ds := by
  have pick : ∀ ds, ∃ i ∈ slotChoices K v χ ds,
      Decides K v ds → (χ i).1 = σ ds := by
    intro ds
    by_cases h : Decides K v ds
    · have legal := hσ ds
      have held : σ ds ∈ v.hand0 := by
        rw [handChoices_of_decides h] at legal
        exact v.legalSet_subset_hand0 _ legal
      exact ⟨χ.symm ⟨σ ds, held⟩, by rw [mem_slotChoices]; simpa using legal,
        fun _ => by simp⟩
    · exact ⟨_, (slotChoices_nonempty K v χ ds).choose_spec, fun h' => (h h').elim⟩
  choose τ hτ eq using pick
  exact ⟨τ, hτ, eq⟩

variable {v : ViewerCtx} {ds : List Domino} {β : FinPMF (Deal × Z)}

private theorem exp_policy_congr (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1)
    {σ τ : List Domino → Domino} (hσ : σ ∈ Policies (handChoices K v))
    (agree : ∀ ds, Decides K v ds → τ ds = σ ds) :
    β.exp ((handProc v F U).latentVal τ (28 - ds.length) ds)
      = β.exp ((handProc v F U).latentVal σ (28 - ds.length) ds) := by
  refine Finset.sum_congr rfl fun x _ => ?_
  rcases (β.nonneg x).eq_or_lt with zero | pos
  · rw [← zero, zero_mul, zero_mul]
  · rw [handProc_latentVal_policy_congr v F U hσ agree _ ds (supp x pos)
      (by omega)]

/-- PA-F01 (Math §9.6): `V(χ)` is the physical value, for every encoding.
The belief has to live on deals compatible with the record; elsewhere the
recursion does not play the game. -/
theorem slotVal_eq_handVal (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1) (χ : SlotOrder v) :
    slotVal v F U ds β χ = handVal v F U ds β := by
  symm
  refine bestVal_eq _ _ (fun σ hσ => ?_) fun τ hτ =>
    ⟨fun r => (χ (τ r)).1, fun r => mem_slotChoices.mp (hτ r), ?_⟩
  · obtain ⟨τ, hτ, eq⟩ := exists_slot_policy v χ hσ
    refine ⟨τ, hτ, ?_⟩
    rw [slotProc, latentVal_relabel]
    exact exp_policy_congr F U short supp hσ eq
  · rw [slotProc, latentVal_relabel]
    rfl

/-- PA-F01 (Math §9.6): `Q_χ(i)` is the physical action value of the tile in
slot `i`, for every encoding and every legal slot. -/
theorem slotQ_eq_handQ (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1) (χ : SlotOrder v)
    {i : Fin 7} (turn : Decides K v ds)
    (legal : (χ i).1 ∈ v.legalSet (PubState.replay K ds)) :
    slotQ v F U ds β χ i = handQ v F U ds β (χ i).1 := by
  symm
  refine bestVal_eq (pin_nonempty (handChoices_nonempty K v) _ _)
    (pin_nonempty (slotChoices_nonempty K v χ) _ _) (fun σ hσ => ?_) fun τ hτ =>
    ⟨fun r => (χ (τ r)).1, ?_, ?_⟩
  · rw [mem_policies_pin] at hσ
    have hσ' : σ ∈ Policies (handChoices K v) := fun r => by
      by_cases hr : r = ds
      · subst hr
        rw [hσ.1, handChoices_of_decides turn]
        exact legal
      · exact hσ.2 r hr
    obtain ⟨τ, hτ, eq⟩ := exists_slot_policy v χ hσ'
    refine ⟨τ, mem_policies_pin.mpr ⟨?_, fun r _ => hτ r⟩, ?_⟩
    · exact χ.injective (Subtype.ext ((eq ds turn).trans hσ.1))
    · rw [slotProc, latentVal_relabel]
      exact exp_policy_congr F U short supp hσ' eq
  · rw [mem_policies_pin] at hτ ⊢
    exact ⟨by rw [hτ.1], fun r hr => mem_slotChoices.mp (hτ.2 r hr)⟩
  · rw [slotProc, latentVal_relabel]
    rfl

end Slots

/-- PA-F01, the boundary of Math §9.6: a slot-sensitive rule does not obey
the gauge by itself. Whatever the hand and its encoding, the rule "play slot
`i`" plays another tile after some re-encoding. -/
theorem fixed_slot_not_invariant {v : ViewerCtx} (χ : SlotOrder v)
    (i : Fin 7) : ∃ ρ, ((χ.reencode ρ) i).1 ≠ (χ i).1 := by
  refine ⟨Equiv.swap i (i + 1), fun h => ?_⟩
  have := χ.injective (Subtype.ext h)
  rw [Equiv.symm_swap, Equiv.swap_apply_left] at this
  exact (by decide : ∀ j : Fin 7, j + 1 ≠ j) i this

end Texas42
