/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Strategic
import Texas42.CapacityProfiles
import Texas42.Posterior

/-!
# Texas 42 — best responses and coordinate-only values (PA-E08, PA-E09)

PA-E08 (Math §11.4): one seat, a belief, a fixed field for the other
seats and a finite horizon. Some deterministic policy, which picks one
allowed action per information record and never sees the hidden world, is
at least as good as every other, and private randomization cannot beat it.
The general theorem is for any `BeliefProc` with finitely many allowed
actions at each record. `handProc` then builds the contracted hand as a
`BeliefProc`, one public play per step, so the theorem and PA-E07 hold for
Straight 42 itself.

PA-E09 (Math §10.3): a scalar value is a function of a coordinate exactly
when it is constant on the coordinate's fibers. The action-value form needs
a transport of the legal actions, and a two-state example shows that the
scalar form does not imply it.
-/

namespace Texas42

/-- The point mass at `a`. -/
def FinPMF.pure {α : Type} [Fintype α] [DecidableEq α] (a : α) : FinPMF α where
  mass b := if b = a then 1 else 0
  nonneg b := by split_ifs <;> norm_num
  total := by simp

namespace BeliefProc

variable {S A O L : Type} [Fintype O] [DecidableEq O] [Fintype L]
  [DecidableEq L]

/-! ## PA-E08 — a deterministic best response exists -/

/-- PA-E08: the deterministic contingent policies `ℛ_m` (Math §11.4), one
allowed action at every record. The argument is the record alone, so a
policy cannot consult the latent state. -/
def Policies (C : S → Finset A) : Set (S → A) := {σ | ∀ s, σ s ∈ C s}

/-- The records at which a decision can still be made within `n` steps of
`s`, when every action is an allowed one. -/
def records (P : BeliefProc S A O L) (C : S → Finset A) : ℕ → S → Set S
  | 0, _ => ∅
  | n + 1, s => insert s (⋃ a ∈ C s, ⋃ o, records P C n (P.stepS s a o))

theorem finite_records (P : BeliefProc S A O L) (C : S → Finset A) (n : ℕ)
    (s : S) : (P.records C n s).Finite := by
  induction n generalizing s with
  | zero => exact Set.finite_empty
  | succ n ih =>
      exact ((C s).finite_toSet.biUnion fun a _ =>
        Set.finite_iUnion fun o => ih (P.stepS s a o)).insert s

/-- A policy's value depends only on its choices at the reachable records. -/
theorem latentVal_congr (P : BeliefProc S A O L) {C : S → Finset A}
    {σ τ : S → A} (hσ : σ ∈ Policies C) (n : ℕ) (s : S)
    (h : ∀ r ∈ P.records C n s, σ r = τ r) :
    P.latentVal σ n s = P.latentVal τ n s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
      funext l
      have hs : σ s = τ s := h s (Set.mem_insert ..)
      have next : ∀ o, P.latentVal σ n (P.stepS s (σ s) o)
          = P.latentVal τ n (P.stepS s (σ s) o) := fun o =>
        ih _ fun r hr => h r <| Set.mem_insert_of_mem _ <|
          Set.mem_biUnion (hσ s) (Set.mem_iUnion.mpr ⟨o, hr⟩)
      simp only [latentVal, ← hs, next]

/-- PA-E08 (**UTIL-04A**, Math §11.4): a deterministic information-set
best response exists. Only finitely many records are reachable, so the
policies take finitely many values, and the largest is attained. -/
theorem exists_bestResponse (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) :
    ∃ ρ ∈ Policies C, ∀ σ ∈ Policies C,
      P.beliefVal σ n s β ≤ P.beliefVal ρ n s β := by
  classical
  choose σ₀ hσ₀ using hC
  let R := P.records C n s
  haveI : Finite R := P.finite_records C n s
  let extend : (∀ r : R, C r) → S → A := fun f r =>
    if h : r ∈ R then f ⟨r, h⟩ else σ₀ r
  have hfin : ((fun σ => P.beliefVal σ n s β) '' Policies C).Finite := by
    apply (Set.finite_range fun f => P.beliefVal (extend f) n s β).subset
    rintro _ ⟨σ, hσ, rfl⟩
    have same : ∀ r ∈ R, σ r = extend (fun r => ⟨σ r, hσ r⟩) r :=
      fun r hr => by simp only [extend, dif_pos hr]
    exact ⟨fun r => ⟨σ r, hσ r⟩, by
      simp only [beliefVal_eq_exp_latentVal, P.latentVal_congr hσ n s same]⟩
  obtain ⟨_, ⟨ρ, hρ, rfl⟩, hmax⟩ :=
    Set.exists_max_image _ id hfin ⟨_, σ₀, hσ₀, rfl⟩
  exact ⟨ρ, hρ, fun σ hσ => hmax _ ⟨σ, hσ, rfl⟩⟩

/-- PA-E08 (**UTIL-04B**, Math §11.4): private randomization cannot beat a
best deterministic policy. The tape `t` picks a whole policy `τ t`, so the
choices may be correlated across records; it is drawn independently of the
latent state, which is why the joint mass is a product. -/
theorem randomized_le_bestResponse (P : BeliefProc S A O L)
    {C : S → Finset A} {n : ℕ} {s : S} {β : FinPMF L} {ρ : S → A}
    (best : ∀ σ ∈ Policies C, P.beliefVal σ n s β ≤ P.beliefVal ρ n s β)
    {T : Type} [Fintype T] [DecidableEq T] (tape : FinPMF T) (τ : T → S → A)
    (hτ : ∀ t, τ t ∈ Policies C) :
    ∑ x : T × L, tape.mass x.1 * β.mass x.2 * P.latentVal (τ x.1) n s x.2
      ≤ P.beliefVal ρ n s β := by
  calc
    _ = ∑ t, tape.mass t * P.beliefVal (τ t) n s β := by
        simp only [beliefVal_eq_exp_latentVal, FinPMF.exp, Fintype.sum_prod_type,
          Finset.mul_sum, mul_assoc]
    _ ≤ ∑ t, tape.mass t * P.beliefVal ρ n s β :=
        Finset.sum_le_sum fun t _ =>
          mul_le_mul_of_nonneg_left (best _ (hτ t)) (tape.nonneg t)
    _ = P.beliefVal ρ n s β := by rw [← Finset.sum_mul, tape.total, one_mul]

/-- PA-E08: the best-response value at the strategic state `(s, β)`. -/
noncomputable def bestVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) : ℚ :=
  P.beliefVal (P.exists_bestResponse hC n s β).choose n s β

/-- PA-E08: `bestVal` is the maximum over the policies of the expected
ground-truth value. -/
theorem isGreatest_bestVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) :
    IsGreatest ((fun σ => β.exp (P.latentVal σ n s)) '' Policies C)
      (P.bestVal hC n s β) := by
  have h := (P.exists_bestResponse hC n s β).choose_spec
  simp only [← beliefVal_eq_exp_latentVal]
  exact ⟨⟨_, h.1, rfl⟩, by rintro _ ⟨σ, hσ, rfl⟩; exact h.2 σ hσ⟩

end BeliefProc

/-! ## PA-E09 — when a coordinate determines the value -/

/-- PA-E09 (**STR-04**, Math §10.3): a scalar value `V` on information
states is a function on the image of the projection `q` exactly when it is
constant on every fiber of `q`. -/
theorem scalar_factorization_iff {I C R : Type*} (V : I → R) (q : I → C) :
    (∃ v : Set.range q → R, ∀ i, V i = v ⟨q i, i, rfl⟩)
      ↔ ∀ i j, q i = q j → V i = V j := by
  constructor
  · rintro ⟨v, hv⟩ i j h
    rw [hv i, hv j]
    exact congrArg v (Subtype.ext h)
  · intro h
    exact ⟨fun c => V c.2.choose, fun i => h _ _ (Set.mem_range_self i).choose_spec.symm⟩

/-- PA-E09 for a decision problem: on a domain `D` of strategic states
`(s, β)`, the best-response value is a function of a coordinate exactly
when states with equal coordinates have equal best-response values. -/
theorem BeliefProc.bestVal_factorization_iff {S A O L X : Type} [Fintype O]
    [DecidableEq O] [Fintype L] [DecidableEq L] (P : BeliefProc S A O L)
    {C : S → Finset A} (hC : ∀ s, (C s).Nonempty) (n : ℕ)
    (D : Set (S × FinPMF L)) (q : D → X) :
    (∃ v : Set.range q → ℚ, ∀ B : D,
        P.bestVal hC n B.1.1 B.1.2 = v ⟨q B, B, rfl⟩)
      ↔ ∀ B B' : D, q B = q B' →
        P.bestVal hC n B.1.1 B.1.2 = P.bestVal hC n B'.1.1 B'.1.2 :=
  scalar_factorization_iff (fun B : D => P.bestVal hC n B.1.1 B.1.2) q

/-- PA-E09, the action-value form (Math §10.3): `e` names the legal actions
of each information state by actions of its coordinate. Action values are a
function of coordinate and named action exactly when actions with the same
name at states with the same coordinate have equal values. -/
theorem action_factorization_iff {I C R : Type*} {Act : I → Type*}
    {Name : C → Type*} (Q : ∀ i, Act i → R) (q : I → C)
    (e : ∀ i, Act i ≃ Name (q i)) :
    (∃ w : ∀ c : Set.range q, Name c → R,
        ∀ i a, Q i a = w ⟨q i, i, rfl⟩ (e i a))
      ↔ ∀ i j (h : q i = q j) (a : Act i),
        Q i a = Q j ((e j).symm (cast (congrArg Name h) (e i a))) := by
  constructor
  · rintro ⟨w, hw⟩ i j h a
    rw [hw i, hw j, Equiv.apply_symm_apply]
    generalize e i a = x
    have key : ∀ (c : C) (hc : c ∈ Set.range q) (h : q i = c),
        w ⟨q i, i, rfl⟩ x = w ⟨c, hc⟩ (cast (congrArg Name h) x) := by
      rintro _ _ rfl
      rfl
    exact key _ _ h
  · intro h
    exact ⟨fun c x => Q c.2.choose
        ((e _).symm (cast (congrArg Name c.2.choose_spec.symm) x)),
      fun i a => h _ _ (Set.mem_range_self i).choose_spec.symm a⟩

/-- The action values of the two-state example of Math §10.3: state
`true` has `(1, 0)` and state `false` has `(0, 1)`. -/
def matchQ (i a : Bool) : ℚ := if a = i then 1 else 0

/-- PA-E09 (**STR-04A**, Math §10.3): scalar factorization is weaker than
action factorization. Both states have best value 1, so the value factors
through the one-point coordinate; the action values do not, and no action is
optimal at both states. -/
theorem scalar_factorization_not_action :
    (∃ v : Unit → ℚ, ∀ i, IsGreatest (Set.range (matchQ i)) (v ()))
      ∧ (¬ ∃ w : Unit → Bool → ℚ, ∀ i a, matchQ i a = w () a)
      ∧ ¬ ∃ a, ∀ i b, matchQ i b ≤ matchQ i a := by
  refine ⟨⟨fun _ => 1, fun i => ⟨⟨i, by simp [matchQ]⟩, ?_⟩⟩, ?_, ?_⟩
  · rintro _ ⟨a, rfl⟩
    unfold matchQ
    split_ifs <;> norm_num
  · rintro ⟨w, hw⟩
    have h := (hw true true).trans (hw false true).symm
    norm_num [matchQ] at h
  · rintro ⟨a, ha⟩
    have h := ha (!a) (!a)
    cases a <;> norm_num [matchQ] at h

/-! ## PA-E08 for the contracted hand of Straight 42 -/

namespace PlayState

/-- After a legal line of fewer than 28 plays the actor has a legal tile. -/
theorem legalSet_nonempty_of_lt {ω : Deal} {K : Contract} {ds : List Domino}
    (legal : (init ω K).LegalFrom ds) (short : ds.length < 28) :
    ((init ω K).replayFrom ds).legalSet.Nonempty := by
  apply legalSet_nonempty
  by_contra none
  obtain ⟨h, -, level⟩ := exists_level ω K ds legal
  have grade := replay_grade legal
  rw [gamma_init] at grade
  have inv := inv_replayFrom (inv_init ω K) legal
  revert none level grade inv
  generalize (init ω K).replayFrom ds = X
  intro none level grade inv
  have actor := level X.actor
  have waiting : ¬ X.Acted X.actor := by
    have key : ∀ (L : Seat) (n : Fin 4), ¬ (L.after n.val - L).val < n.val := by
      decide
    exact key X.leader ⟨X.trick.length, by have := inv.trick_len; omega⟩
  rw [Finset.not_nonempty_iff_eq_empty.mp none, if_neg waiting,
    Finset.card_empty] at actor
  have empty : X.gamma = 0 := Finset.sum_eq_zero fun s _ => by
    have := level s
    omega
  omega

/-- A legal line of 28 plays ends the hand. -/
theorem terminal_of_length {ω : Deal} {K : Contract} {ds : List Domino}
    (legal : (init ω K).LegalFrom ds) (full : ds.length = 28) :
    ((init ω K).replayFrom ds).Terminal := by
  have grade := replay_grade legal
  rw [gamma_init] at grade
  have inv := inv_replayFrom (inv_init ω K) legal
  obtain ⟨k, hk, -⟩ := inv.progress
  have := inv.trick_len
  exact ⟨by omega, List.length_eq_zero_iff.mp (by omega)⟩

end PlayState

/-- PA-E08: a fixed continuation field (Math §11.4). At field state `z` the
seat to act plays from a law on its legal tiles. The law sees that seat's own
dealt hand and the whole ordered public line, never another hand. `Z` may be
a random tape, so a field whose state evolves is included. -/
structure PlayField (K : Contract) (Z : Type) where
  law : Z → ViewerCtx → List Domino → FinPMF Domino
  legal : ∀ z v ds d, v.viewer = (PubState.replay K ds).actor →
    (v.legalSet (PubState.replay K ds)).Nonempty → 0 < (law z v ds).mass d →
    d ∈ v.legalSet (PubState.replay K ds)

section Hand

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

/-- PA-E08: the contracted hand as a decision process for the viewer `v`.
The record is the ordered public line, `v` itself being fixed; each step is
one public play, by the viewer's own choice at its turn and by the field
otherwise. The latent state is the deal with the field state, and it does not
change. Utility is paid at the end, so no segment has a reward (Math §10.2).
The record grows with every play, so none is met twice. -/
def handProc (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) :
    BeliefProc (List Domino) Domino Domino (Deal × Z) where
  kernel ds a x :=
    (if (PubState.replay K ds).actor = v.viewer then FinPMF.pure a
      else F.law x.2 ⟨(PubState.replay K ds).actor,
        x.1.hands (PubState.replay K ds).actor⟩ ds).map fun d => (d, x)
  reward _ _ _ _ := 0
  stepS ds _ d := ds ++ [d]
  util ds x := U x ds

/-- The viewer's allowed actions at a record: its legal tiles at its own
turn. Elsewhere the choice is never used and is left free. -/
def handChoices (K : Contract) (v : ViewerCtx) (ds : List Domino) :
    Finset Domino :=
  if (PubState.replay K ds).actor = v.viewer
      ∧ (v.legalSet (PubState.replay K ds)).Nonempty then
    v.legalSet (PubState.replay K ds)
  else Finset.univ

theorem handChoices_nonempty (K : Contract) (v : ViewerCtx)
    (ds : List Domino) : (handChoices K v ds).Nonempty := by
  unfold handChoices
  split_ifs with h
  · exact h.2
  · exact ⟨Domino.ofPips 0 0, Finset.mem_univ _⟩

/-- PA-E08: in a compatible deal every possible step of the process is a legal
play, whoever is to move, and the latent state stays. -/
theorem handProc_next (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices K v)) {ω : Deal} {z : Z}
    {ds : List Domino} (hω : v.Compatible K ds ω) (short : ds.length < 28)
    {y : Domino × (Deal × Z)}
    (pos : 0 < ((handProc v F U).kernel ds (ρ ds) (ω, z)).mass y) :
    y.2 = (ω, z) ∧ v.Compatible K (ds ++ [y.1]) ω := by
  obtain ⟨d, hd, rfl⟩ := FinPMF.exists_preimage_of_mem_support_map pos
  have co := Coheres.replay ω K hω.2
  have some := PlayState.legalSet_nonempty_of_lt hω.2 short
  have legal : d ∈ ((PlayState.init ω K).replayFrom ds).legalSet := by
    rw [← co.legalSet, ← co.actor] at some ⊢
    split_ifs at hd with turn
    · have own : (⟨(PubState.replay K ds).actor,
          ω.hands (PubState.replay K ds).actor⟩ : ViewerCtx) = v := by
        rw [turn, hω.1]
      rw [own] at some ⊢
      have choice := hρ ds
      rw [handChoices, if_pos ⟨turn, some⟩] at choice
      have : d = ρ ds := by
        by_contra hne
        simp [FinPMF.pure, hne] at hd
      exact this ▸ choice
    · exact F.legal _ _ _ _ rfl some hd
  exact ⟨rfl, hω.1, (PlayState.legalFrom_append _ _ _).mpr
    ⟨hω.2, legal, trivial⟩⟩

/-- PA-E08: in a compatible deal the process plays the actual game. If two
utilities agree at every legal, completed line that extends the record, then
every policy has the same value under both: no other line is ever paid. -/
theorem handProc_latentVal_congr (v : ViewerCtx) (F : PlayField K Z)
    {U U' : Deal × Z → List Domino → ℚ} {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices K v)) {ω : Deal} {z : Z}
    (n : ℕ) (ds : List Domino) (hω : v.Compatible K ds ω)
    (hn : ds.length + n = 28)
    (agree : ∀ line, ds <+: line → (PlayState.init ω K).LegalFrom line →
      ((PlayState.init ω K).replayFrom line).Terminal →
      U (ω, z) line = U' (ω, z) line) :
    (handProc v F U).latentVal ρ n ds (ω, z)
      = (handProc v F U').latentVal ρ n ds (ω, z) := by
  induction n generalizing ds with
  | zero =>
      exact agree ds (List.prefix_refl ds) hω.2
        (PlayState.terminal_of_length hω.2 (by omega))
  | succ n ih =>
      refine Finset.sum_congr rfl fun y _ => ?_
      change ((handProc v F U).kernel ds (ρ ds) (ω, z)).mass y
          * (0 + (handProc v F U).latentVal ρ n (ds ++ [y.1]) y.2)
        = ((handProc v F U).kernel ds (ρ ds) (ω, z)).mass y
          * (0 + (handProc v F U').latentVal ρ n (ds ++ [y.1]) y.2)
      rcases (((handProc v F U).kernel ds (ρ ds) (ω, z)).nonneg y).eq_or_lt
        with zero | pos
      · rw [← zero, zero_mul, zero_mul]
      obtain ⟨d, x⟩ := y
      obtain ⟨rfl, next⟩ := handProc_next v F U hρ hω (by omega) pos
      rw [ih (ds ++ [d]) next (by simp; omega)
        fun line pre => agree line ((List.prefix_append ds [d]).trans pre)]

/-- PA-E08 (**UTIL-04A**, Math §11.4) for Straight 42: from any public line,
under any belief on deals and field states, against any fixed field and for
any utility of the completed hand, the viewer has a deterministic legal
policy on public lines whose expected utility no other such policy exceeds,
and no private randomization over them does either. The horizon is the number
of plays left, by the grading of PA-B11. -/
theorem exists_hand_bestResponse (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) :
    ∃ ρ ∈ BeliefProc.Policies (handChoices K v),
      (∀ σ ∈ BeliefProc.Policies (handChoices K v),
        β.exp ((handProc v F U).latentVal σ (28 - ds.length) ds)
          ≤ β.exp ((handProc v F U).latentVal ρ (28 - ds.length) ds))
      ∧ ∀ (T : Type) [Fintype T] [DecidableEq T] (tape : FinPMF T)
          (τ : T → List Domino → Domino),
        (∀ t, τ t ∈ BeliefProc.Policies (handChoices K v)) →
        ∑ x : T × (Deal × Z), tape.mass x.1 * β.mass x.2
            * (handProc v F U).latentVal (τ x.1) (28 - ds.length) ds x.2
          ≤ β.exp ((handProc v F U).latentVal ρ (28 - ds.length) ds) := by
  obtain ⟨ρ, hρ, best⟩ := (handProc v F U).exists_bestResponse
    (handChoices_nonempty K v) (28 - ds.length) ds β
  refine ⟨ρ, hρ, ?_, fun T _ _ tape τ hτ => ?_⟩
  · simpa only [BeliefProc.beliefVal_eq_exp_latentVal] using best
  · rw [← BeliefProc.beliefVal_eq_exp_latentVal]
    exact (handProc v F U).randomized_le_bestResponse best tape τ hτ

end Hand

end Texas42
