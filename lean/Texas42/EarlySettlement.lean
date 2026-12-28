/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.ThresholdReversal
import Texas42.HandGauge

/-!
# Texas 42 — early settlement is a scoped quotient (PA-B14)

Math §12.9 (**QUO-07**, **QUO-08**). Once the declaring side has banked its
threshold, or the defenders have banked too much for it, the result of the
contract is fixed. `Contract.fixed` reads that off the banked points.

* `settlement_of_fixed`: every legal way to finish the hand gives that make
  bit, receiving side and stake, hence the same marks and match end
  (`marks_of_fixed`).
* `stoppedVal_eq`, `isGreatest_stoppedVal`: a hand that stops there has the
  same value for every policy, belief and field, and the same best value, when
  the utility is a function of the settlement. A match continuation that reads
  only the new marks and the next shaker is such a utility.
* `early_settlement_not_full_play`: it is not the same game. At a legal
  `P(41)` endpoint the set is fixed, yet the final points and the public line
  are open, and the two leads differ in expected points.

The conditions are complete as far as points go: when neither holds, the
points still out can be split either way (`fixed_eq_none_iff`). The hands may
decide the contract earlier.
-/

namespace Texas42

namespace Contract

/-- PA-B14 (**QUO-07**, Math §12.9): the settlement that the banked points
already fix, if any. The second test is `P_F > 42 - n` without subtraction. -/
def fixed (K : Contract) (score : Team → ℕ) : Option (Bool × Team × ℕ) :=
  if K.threshold ≤ score K.bidder.team then
    some (true, K.bidder.team, K.stake)
  else if 42 < score K.bidder.team.other + K.threshold then
    some (false, K.bidder.team.other, K.stake)
  else none

/-- PA-B14: a mark contract is set as soon as the defenders have a point. -/
theorem fixed_mark {K : Contract} (hk : K.kind = .mark) {score : Team → ℕ}
    (short : score K.bidder.team < 42) :
    K.fixed score = some (false, K.bidder.team.other, K.stake)
      ↔ 0 < score K.bidder.team.other := by
  have h : K.threshold = 42 := by simp [threshold, hk]
  unfold fixed
  rw [h, if_neg (by omega)]
  split_ifs with h'
  · simp; omega
  · simp; omega

/-- PA-B14: nothing is fixed exactly when the points still out allow both
results. -/
theorem fixed_eq_none_iff (K : Contract) {score : Team → ℕ}
    (bank : score K.bidder.team + score K.bidder.team.other ≤ 42) :
    K.fixed score = none ↔
      (∃ p q, score K.bidder.team ≤ p ∧ score K.bidder.team.other ≤ q
        ∧ p + q = 42 ∧ K.Makes p)
      ∧ ∃ p q, score K.bidder.team ≤ p ∧ score K.bidder.team.other ≤ q
        ∧ p + q = 42 ∧ ¬ K.Makes p := by
  unfold fixed Makes
  constructor
  · intro h
    split_ifs at h with made set
    exact ⟨⟨42 - score K.bidder.team.other, _, by omega, le_rfl, by omega, by omega⟩,
      ⟨_, 42 - score K.bidder.team, le_rfl, by omega, by omega, made⟩⟩
  · rintro ⟨⟨p, q, _, _, _, make⟩, p', q', _, _, _, set⟩
    rw [if_neg (by omega), if_neg (by omega)]

end Contract

namespace PlayState

theorem replayFrom_contract (X : PlayState) (ds : List Domino) :
    (X.replayFrom ds).contract = X.contract := by
  induction ds generalizing X with
  | nil => rfl
  | cons d ds ih => rw [replayFrom_cons, ih, step_contract]

/-- Banked points are never lost. -/
theorem score_le_replayFrom (X : PlayState) (ds : List Domino) (t : Team) :
    X.score t ≤ (X.replayFrom ds).score t := by
  induction ds generalizing X with
  | nil => exact le_rfl
  | cons d ds ih =>
      refine le_trans ?_ (ih (X.step d))
      by_cases h : X.trick.length = 3
      · rw [step_score_complete X d h]
        dsimp only
        split_ifs <;> omega
      · rw [step_score_incomplete X d h]

/-- PA-B14 (**QUO-07**, Math §12.9): a settlement fixed by the banked points
is the settlement of every legal completion. Trick boundaries, where Math
§12.9 states it, are not needed: points are banked only there. -/
theorem settlement_of_fixed {X : PlayState} (hX : X.Inv)
    {r : Bool × Team × ℕ} (h : X.contract.fixed X.score = some r)
    {ds : List Domino} (legal : X.LegalFrom ds)
    (done : (X.replayFrom ds).Terminal) :
    (X.replayFrom ds).settlement = some r := by
  have total := (terminal_scores (inv_replayFrom hX legal) done).2
  have decl := X.score_le_replayFrom ds X.contract.bidder.team
  have def' := X.score_le_replayFrom ds X.contract.bidder.team.other
  have both : (X.replayFrom ds).score X.contract.bidder.team
      + (X.replayFrom ds).score X.contract.bidder.team.other = 42 := by
    rw [← total]
    generalize X.contract.bidder.team = t
    fin_cases t
    · rfl
    · exact add_comm _ _
  unfold settlement
  rw [if_pos (show _ ∧ _ from done)]
  simp only [replayFrom_contract, Contract.award]
  unfold Contract.fixed at h
  split_ifs at h with made set
  · have : X.contract.Makes
        ((X.replayFrom ds).score X.contract.bidder.team) := made.trans decl
    simpa [this] using h
  · have : ¬ X.contract.Makes
        ((X.replayFrom ds).score X.contract.bidder.team) := by
      unfold Contract.Makes
      omega
    simpa [this] using h

end PlayState

/-- PA-B14 (R-MATCH-01): the marks after a settlement. -/
def addMarks (marks : Team → ℕ) (r : Bool × Team × ℕ) : Team → ℕ :=
  fun t => if t = r.2.1 then marks t + r.2.2 else marks t

/-- PA-B14 (R-MATCH-02): some side has reached the target. -/
def MatchOver (target : ℕ) (marks : Team → ℕ) : Prop :=
  ∃ t, target ≤ marks t

/-- PA-B14 (**QUO-07**, Math §12.9): the four quantities the quotient keeps,
in every legal completion: the make bit, the award, the new marks, and whether
the match ends. -/
theorem PlayState.marks_of_fixed {X : PlayState} (hX : X.Inv)
    {r : Bool × Team × ℕ} (h : X.contract.fixed X.score = some r)
    {ds : List Domino} (legal : X.LegalFrom ds)
    (done : (X.replayFrom ds).Terminal) (marks : Team → ℕ) (target : ℕ) :
    ∃ r', (X.replayFrom ds).settlement = some r' ∧ r'.1 = r.1 ∧ r'.2 = r.2
      ∧ addMarks marks r' = addMarks marks r
      ∧ (MatchOver target (addMarks marks r')
        ↔ MatchOver target (addMarks marks r)) :=
  ⟨r, settlement_of_fixed hX h legal done, rfl, rfl, rfl, Iff.rfl⟩

/-! ## Values of the hand that stops early -/

section Values

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

/-- PA-B14: a utility that is a function `g` of the settlement. -/
def settleUtil (K : Contract) (g : Bool × Team × ℕ → ℚ) (x : Deal × Z)
    (ds : List Domino) : ℚ :=
  (((PlayState.init x.1 K).replayFrom ds).settlement).elim 0 g

/-- PA-B14: the hand that ends, and pays, as soon as the banked points fix the
settlement. The test reads the public record only. -/
def stoppedVal (v : ViewerCtx) (F : PlayField K Z) (g : Bool × Team × ℕ → ℚ)
    (ρ : List Domino → Domino) : ℕ → List Domino → Deal × Z → ℚ
  | 0, ds, x => settleUtil K g x ds
  | n + 1, ds, x =>
      match K.fixed (PubState.replay K ds).score with
      | some r => g r
      | none => ∑ y, ((handProc v F (settleUtil K g)).kernel ds (ρ ds) x).mass y
          * stoppedVal v F g ρ n (ds ++ [y.1]) y.2

/-- A constant utility is earned whatever happens. -/
private theorem latentVal_const (v : ViewerCtx) (F : PlayField K Z) (c : ℚ)
    (ρ : List Domino → Domino) (n : ℕ) (ds : List Domino) (x : Deal × Z) :
    (handProc v F fun _ _ => c).latentVal ρ n ds x = c := by
  induction n generalizing ds x with
  | zero => rfl
  | succ n ih =>
      refine (Finset.sum_congr rfl fun y _ => congrArg _
        ((congrArg (0 + ·) (ih (ds ++ [y.1]) y.2)).trans (zero_add c))).trans ?_
      rw [← Finset.sum_mul, FinPMF.total, one_mul]

/-- PA-B14: from a record where the settlement is fixed, every policy earns
that settlement in full play. -/
theorem latentVal_of_fixed (v : ViewerCtx) (F : PlayField K Z)
    (g : Bool × Team × ℕ → ℚ) {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices K v)) {ω : Deal} {z : Z}
    {n : ℕ} {ds : List Domino} (hω : v.Compatible K ds ω)
    (hn : ds.length + n = 28) {r : Bool × Team × ℕ}
    (h : K.fixed (PubState.replay K ds).score = some r) :
    (handProc v F (settleUtil K g)).latentVal ρ n ds (ω, z) = g r := by
  rw [handProc_latentVal_congr v F hρ (U' := fun _ _ => g r) n ds hω hn,
    latentVal_const]
  rintro _ ⟨rest, rfl⟩ legal done
  have legal' := (PlayState.legalFrom_append _ _ _).mp legal
  rw [PlayState.replayFrom_append] at done
  have inv := PlayState.inv_replayFrom (PlayState.inv_init ω K) legal'.1
  have fix : ((PlayState.init ω K).replayFrom ds).contract.fixed
      ((PlayState.init ω K).replayFrom ds).score = some r := by
    rw [PlayState.replayFrom_contract, ← (Coheres.replay ω K hω.2).score]
    exact h
  simp only [settleUtil, PlayState.replayFrom_append,
    PlayState.settlement_of_fixed inv fix legal'.2 done, Option.elim]

/-- PA-B14 (**QUO-07/08**, Math §12.9): stopping early changes no value. It
holds for every policy, field state and compatible deal, for any utility of
the settlement. -/
theorem stoppedVal_eq (v : ViewerCtx) (F : PlayField K Z)
    (g : Bool × Team × ℕ → ℚ) {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices K v)) {ω : Deal} {z : Z}
    (n : ℕ) (ds : List Domino) (hω : v.Compatible K ds ω)
    (hn : ds.length + n = 28) :
    stoppedVal v F g ρ n ds (ω, z)
      = (handProc v F (settleUtil K g)).latentVal ρ n ds (ω, z) := by
  induction n generalizing ds with
  | zero => rfl
  | succ n ih =>
      rw [stoppedVal]
      split
      · next r h => exact (latentVal_of_fixed v F g hρ hω hn h).symm
      · refine Finset.sum_congr rfl fun y _ => ?_
        change _ = ((handProc v F (settleUtil K g)).kernel ds (ρ ds) (ω, z)).mass y
          * (0 + (handProc v F (settleUtil K g)).latentVal ρ n (ds ++ [y.1]) y.2)
        rw [zero_add]
        rcases (((handProc v F (settleUtil K g)).kernel ds (ρ ds)
          (ω, z)).nonneg y).eq_or_lt with zero | pos
        · rw [← zero, zero_mul, zero_mul]
        obtain ⟨d, x⟩ := y
        obtain ⟨rfl, next⟩ := handProc_next v F _ hρ hω (by omega) pos
        rw [ih (ds ++ [d]) next (by simp; omega)]

variable {v : ViewerCtx} {ds : List Domino} {β : FinPMF (Deal × Z)}

private theorem exp_congr {f f' : Deal × Z → ℚ}
    (h : ∀ x, 0 < β.mass x → f x = f' x) : β.exp f = β.exp f' := by
  refine Finset.sum_congr rfl fun x _ => ?_
  rcases (β.nonneg x).eq_or_lt with zero | pos
  · rw [← zero, zero_mul, zero_mul]
  · rw [h x pos]

/-- PA-B14 (**QUO-07/08**, Math §12.9): the hand that stops early has the best
value of the full hand, under any belief on compatible deals. -/
theorem isGreatest_stoppedVal (F : PlayField K Z) (g : Bool × Team × ℕ → ℚ)
    (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1) :
    IsGreatest ((fun ρ => β.exp (stoppedVal v F g ρ (28 - ds.length) ds))
        '' BeliefProc.Policies (handChoices K v))
      (handVal v F (settleUtil K g) ds β) := by
  have best := (handProc v F (settleUtil K g)).isGreatest_bestVal
    (handChoices_nonempty K v) (28 - ds.length) ds β
  rwa [Set.image_congr fun ρ hρ => (exp_congr fun x pos =>
    stoppedVal_eq v F g hρ _ ds (supp x pos) (by omega)).symm] at best

/-- PA-B14: at a fixed record the value is the settlement's, for any belief on
compatible deals and any field. -/
theorem handVal_of_fixed (F : PlayField K Z) (g : Bool × Team × ℕ → ℚ)
    (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1) {r : Bool × Team × ℕ}
    (h : K.fixed (PubState.replay K ds).score = some r) :
    handVal v F (settleUtil K g) ds β = g r := by
  obtain ⟨ρ, hρ, eq⟩ := ((handProc v F (settleUtil K g)).isGreatest_bestVal
    (handChoices_nonempty K v) (28 - ds.length) ds β).1
  refine eq.symm.trans ((exp_congr (f' := fun _ => g r) fun x pos =>
    latentVal_of_fixed v F g hρ (supp x pos) (by omega) h).trans ?_)
  unfold FinPMF.exp
  rw [← Finset.sum_mul, β.total, one_mul]

/-- PA-B14 (**QUO-08**, Math §12.9): match value. The reset assumption is in
the type of `W`: play after this hand is worth a function of the new marks and
the next shaker, not of omitted plays or final points. -/
theorem match_value_of_fixed (F : PlayField K Z) (marks : Team → ℕ)
    (shaker : Seat) (W : (Team → ℕ) → Seat → ℚ) (short : ds.length ≤ 28)
    (supp : ∀ x, 0 < β.mass x → v.Compatible K ds x.1) {r : Bool × Team × ℕ}
    (h : K.fixed (PubState.replay K ds).score = some r) :
    handVal v F (settleUtil K fun r => W (addMarks marks r) shaker.next) ds β
      = W (addMarks marks r) shaker.next :=
  handVal_of_fixed F _ short supp h

end Values

/-! ## What is not kept -/

namespace Witness

/-- The world in which seat 0 keeps `5-5, 6-5` and seat 1 keeps `3-2, 4-4`. -/
def openDeal : Deal where
  hands := dealHands ({D 5 5, D 6 5}, {D 3 2, D 4 4})
  card_hands := by decide +kernel
  disjoint := by decide +kernel

/-- One end of the hand, after the lead `4-1`. -/
def endA : List Domino :=
  [D 4 1, D 5 5, D 4 4, D 5 3, D 3 2, D 6 2, D 3 1, D 6 5]

/-- Another, after the lead `3-1`. -/
def endB : List Domino :=
  [D 3 1, D 5 5, D 3 2, D 5 3, D 6 2, D 4 1, D 6 5, D 4 4]

/-- After five tricks the defenders have two points, and `P(41)` is set. -/
theorem fixed_at_41 :
    (bidP 41).fixed (PubState.replay (bidP 41) playList).score
      = some (false, 0, 1) := by
  decide +kernel

/-- PA-B14 (**QUO-07**, Math §12.9): early settlement is not full-play
equality. The auction and the five tricks are legal and `P(41)` is set. Two
legal ends of the hand have that one settlement, but different public lines
and different final points: the bidders take 40 or 18. -/
theorem early_settlement_not_full_play :
    AuctionState.LegalAuction cfg ⟨3, histC 41⟩
      ∧ v.Compatible (bidP 41) playList openDeal
      ∧ endA ≠ endB
      ∧ ∀ e, e = endA ∨ e = endB →
        (PlayState.init openDeal (bidP 41)).LegalFrom (playList ++ e)
        ∧ ((PlayState.init openDeal (bidP 41)).replayFrom
            (playList ++ e)).Terminal
        ∧ ((PlayState.init openDeal (bidP 41)).replayFrom
            (playList ++ e)).settlement = some (false, 0, 1)
        ∧ ((PlayState.init openDeal (bidP 41)).replayFrom
            (playList ++ e)).score 1 = if e = endA then 40 else 18 := by
  have legal : ∀ e, e = endA ∨ e = endB →
      (PlayState.init openDeal (bidP 41)).LegalFrom (playList ++ e) := by
    rintro e (rfl | rfl) <;> decide +kernel
  refine ⟨(histC_legal (by norm_num) (by norm_num)).1,
    ⟨by decide +kernel, ((PlayState.legalFrom_append _ _ _).mp
      (legal endA (Or.inl rfl))).1⟩, by decide, fun e he => ⟨legal e he, ?_⟩⟩
  rcases he with rfl | rfl
  · exact ⟨⟨by decide +kernel, by decide +kernel⟩, by decide +kernel,
      by decide +kernel⟩
  · exact ⟨⟨by decide +kernel, by decide +kernel⟩, by decide +kernel,
      by decide +kernel⟩

/-- PA-B14: so a utility that reads points does not pass to the quotient. The
set is fixed at `P(41)`, and `4-1` still has more expected points than the
other legal lead, `664/25` against `1897/75`. -/
theorem points_survive_settlement :
    (bidP 41).fixed (PubState.replay (bidP 41) playList).score
        = some (false, 0, 1)
      ∧ BestLead 41 (fun d => μC.exp fun i => (points (bidP 41) i d : ℚ))
        (D 4 1) :=
  ⟨fixed_at_41, points_best 41⟩

end Witness

end Texas42
