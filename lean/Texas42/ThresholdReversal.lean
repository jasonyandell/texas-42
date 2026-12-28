/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Boundaries

/-!
# Texas 42 — the threshold reversal (PA-E12)

PA-E12 (Math §11.3, **UTIL-03**): expected points and the chance to make the
contract can order two choices oppositely. Math §11.3 shows it for two score
lotteries and says that it does not claim both are actions at one legal
information state. Here both are proved.

* `lottery_reversal`: the two lotteries of Math §11.3, at threshold 31.
* `Witness.threshold_reversal`: at the five-trick endpoint of the 90-world
  witness, after a legal auction, one belief and one field make `4-1` the lead
  with more expected points and `3-1` the lead that makes `P(32)` more often.
  Had the bid been `P(35)`, `4-1` would make it more often. Only the threshold
  differs.

The auction likelihood `lC` and the lowest-ID play after the lead are fixed
models, as in Math §10.4. They are not claims about how people play.
-/

namespace Texas42

/-! ## Expected points and expected differential agree (Math §11.3) -/

/-- **UTIL-02** (Math §11.3): expected points and the expected signed
differential `2P - 42` give the same order, under any two beliefs. -/
theorem FinPMF.exp_differential_lt_iff {α β : Type} [Fintype α]
    [DecidableEq α] [Fintype β] [DecidableEq β] (p : FinPMF α) (q : FinPMF β)
    (f : α → ℚ) (g : β → ℚ) :
    p.exp (fun a => 2 * f a - 42) < q.exp (fun b => 2 * g b - 42)
      ↔ p.exp f < q.exp g := by
  have affine : ∀ {γ : Type} [Fintype γ] [DecidableEq γ] (r : FinPMF γ)
      (h : γ → ℚ), r.exp (fun c => 2 * h c - 42) = 2 * r.exp h - 42 := by
    intro γ _ _ r h
    have total := r.total
    simp only [FinPMF.exp, mul_sub, Finset.sum_sub_distrib,
      ← Finset.sum_mul, total, Finset.mul_sum]
    congr 1
    · exact Finset.sum_congr rfl fun c _ => by ring
    · ring
  rw [affine, affine]
  constructor <;> intro h <;> linarith

/-! ## The two lotteries of Math §11.3 -/

/-- The utility `U_make` of Math §11.1. -/
def Contract.makeUtil (K : Contract) (points : ℕ) : ℚ :=
  if K.Makes points then 1 else 0

/-- Lottery `A` of Math §11.3: 30 declaring points for sure. -/
def lotteryA : FinPMF (Fin 43) where
  mass p := if p = 30 then 1 else 0
  nonneg p := by split_ifs <;> norm_num
  total := by simp

/-- Lottery `B` of Math §11.3: 42 points with probability `0.7`, else 0. -/
def lotteryB : FinPMF (Fin 43) where
  mass p := (if p = 42 then 7 / 10 else 0) + (if p = 0 then 3 / 10 else 0)
  nonneg p := by split_ifs <;> norm_num
  total := by
    rw [Finset.sum_add_distrib]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, if_true]
    norm_num

theorem lotteryA_exp (f : Fin 43 → ℚ) : lotteryA.exp f = f 30 := by
  simp [FinPMF.exp, lotteryA]

theorem lotteryB_exp (f : Fin 43 → ℚ) :
    lotteryB.exp f = 7 / 10 * f 42 + 3 / 10 * f 0 := by
  simp only [FinPMF.exp, lotteryB, add_mul, ite_mul, zero_mul,
    Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true]

/-- PA-E12 (**UTIL-03**, Math §11.3): under a contract with threshold 31,
lottery `A` has more expected points, `30 > 29.4`, and lottery `B` makes the
contract more often, `0 < 0.7`. -/
theorem lottery_reversal (K : Contract) (h : K.threshold = 31) :
    lotteryA.exp (fun p => (p.val : ℚ)) = 30
      ∧ lotteryB.exp (fun p => (p.val : ℚ)) = 147 / 5
      ∧ lotteryA.exp (fun p => K.makeUtil p.val) = 0
      ∧ lotteryB.exp (fun p => K.makeUtil p.val) = 7 / 10 := by
  simp only [lotteryA_exp, lotteryB_exp, Contract.makeUtil, Contract.Makes, h]
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
    norm_num [show ((30 : Fin 43) : ℕ) = 30 from rfl,
      show ((42 : Fin 43) : ℕ) = 42 from rfl]

/-! ## The amount of a bid does not affect the play -/

/-- The same state under a contract for another amount. -/
def PlayState.withAmount (X : PlayState) (n : ℕ) : PlayState :=
  { X with contract := { X.contract with amount := n } }

theorem PlayState.legalSet_withAmount (X : PlayState) (n : ℕ) :
    (X.withAmount n).legalSet = X.legalSet := rfl

theorem PlayState.step_withAmount (X : PlayState) (n : ℕ) (d : Domino) :
    (X.withAmount n).step d = (X.step d).withAmount n := by
  by_cases h : X.trick.length = 3
  · have h' : (X.withAmount n).trick.length = 3 := h
    rw [PlayState.step, PlayState.step, if_pos h, if_pos h']; rfl
  · have h' : ¬ (X.withAmount n).trick.length = 3 := h
    rw [PlayState.step, PlayState.step, if_neg h, if_neg h']; rfl

theorem PlayState.legalFrom_withAmount (n : ℕ) :
    ∀ (ds : List Domino) (X : PlayState),
      (X.withAmount n).LegalFrom ds ↔ X.LegalFrom ds
  | [], _ => Iff.rfl
  | d :: ds, X => by
      simp only [PlayState.LegalFrom, step_withAmount, legalSet_withAmount,
        legalFrom_withAmount n ds]

theorem PlayState.replayFrom_withAmount (n : ℕ) :
    ∀ (ds : List Domino) (X : PlayState),
      (X.withAmount n).replayFrom ds = (X.replayFrom ds).withAmount n
  | [], _ => rfl
  | d :: ds, X => by
      rw [replayFrom_cons, replayFrom_cons, step_withAmount,
        replayFrom_withAmount n ds]

namespace Witness

theorem rollout_withAmount (n : ℕ) : ∀ (k : ℕ) (X : PlayState),
    rollout k (X.withAmount n) = (rollout k X).withAmount n
  | 0, _ => rfl
  | k + 1, X => by
      have lowest : lowestLegal (X.withAmount n) = lowestLegal X := by
        simp only [lowestLegal, PlayState.legalSet_withAmount]
        rfl
      rw [rollout, rollout, lowest, PlayState.step_withAmount,
        rollout_withAmount n k]

/- The kernel replays hands; the elaborator should not try. -/
attribute [local irreducible] playList rollout

/-! ## One legal auction, with the last bid free -/

/-- Seat 3 declares no-trump after winning with `P(n)`. -/
def bidP (n : ℕ) : Contract := ⟨3, .point, n, .notrump⟩

/-- History `C`: `0:P(30), 1:P(31), 2:pass, 3:P(n)`. -/
def histC (n : ℕ) : List Bid := [.point 30, .point 31, .pass, .point n]

/-- For `n` from 32 to 41 the auction is legal, and seat 3 wins it. -/
theorem histC_legal {n : ℕ} (low : 32 ≤ n) (high : n ≤ 41) :
    AuctionState.LegalAuction cfg ⟨3, histC n⟩
      ∧ (⟨3, histC n⟩ : AuctionState).result = some (3, .point n) := by
  constructor
  · refine .step (.step (.step (.step (.init 3) (by decide)) (by decide))
      (by decide)) ?_
    interval_cases n <;> decide
  · interval_cases n <;> decide

/-- The chance that a hidden seat bids: `2/3` holding `4-4`, else `1/3`. -/
def bidChance (hand : Finset Domino) : ℚ := if D 4 4 ∈ hand then 2 / 3 else 1 / 3

/-- The likelihood of history `C`: seats 0 and 1 both bid. Seat 2 passes in
every world, and seat 3 knows its own reasons. -/
def lC (w : Finset Domino × Finset Domino) : ℚ := bidChance w.1 * bidChance w.2

/-- `9 * lC` as an integer. -/
def weightC (w : Finset Domino × Finset Domino) : ℤ :=
  if D 4 4 ∈ w.1 then 2 else if D 4 4 ∈ w.2 then 2 else 1

private theorem apart44 :
    ∀ i, ¬ (D 4 4 ∈ (wAt i).1 ∧ D 4 4 ∈ (wAt i).2) := by decide +kernel

theorem lC_eq_weight (i : Fin 90) : lC (wAt i) = (weightC (wAt i) : ℚ) / 9 := by
  have apart := apart44 i
  unfold lC bidChance weightC
  split_ifs <;> first | (exfalso; tauto) | norm_num

theorem lC_pos (w : Finset Domino × Finset Domino) : 0 < lC w := by
  unfold lC bidChance
  split_ifs <;> norm_num

theorem ZC_pos : 0 < ∑ i : Fin 90, uniformW.mass i * lC (wAt i) :=
  Finset.sum_pos (fun i _ => mul_pos (by norm_num [uniformW]) (lC_pos (wAt i)))
    Finset.univ_nonempty

/-- Seat 3's belief after history `C`, by Bayes conditioning (PA-E02). The
amount of its own last bid is not in it. -/
def μC : FinPMF (Fin 90) :=
  uniformW.condition (fun i => lC (wAt i)) (fun i => (lC_pos (wAt i)).le) ZC_pos

/-! ## The endpoint for every amount -/

/-- The five tricks are a legal play of every world, whatever the amount. -/
theorem worldDeal_compatible_bidP (n : ℕ) (i : Fin 90) :
    v.Compatible (bidP n) playList (worldDeal i) :=
  ⟨rfl, (PlayState.legalFrom_withAmount n playList
    (PlayState.init (worldDeal i) theContract)).mpr
      (worldDeal_compatible i).2⟩

/-- The public record is the same but for the contract. -/
theorem replay_bidP (n : ℕ) :
    PubState.replay (bidP n) playList = { Pend with contract := bidP n } := by
  have same : ∀ (ds : List Domino) (P : PubState),
      P.contract = theContract →
      ds.foldl PubState.step { P with contract := bidP n }
        = { ds.foldl PubState.step P with contract := bidP n } := by
    intro ds
    induction ds with
    | nil => intro P _; rfl
    | cons d ds ih =>
        intro P hP
        have one : PubState.step { P with contract := bidP n } d
            = { P.step d with contract := bidP n } := by
          obtain ⟨K, _, _, _, _, _⟩ := P
          subst hP
          rfl
        rw [List.foldl_cons, List.foldl_cons, one]
        exact ih (P.step d) hP
  exact same playList (PubState.init theContract) rfl

/-- The viewer's side of a public record does not see the amount. -/
private theorem view_bidP (n : ℕ) (P : PubState) (h : P.contract = theContract) :
    ({ P with contract := bidP n } : PubState).actor = P.actor
      ∧ v.legalSet { P with contract := bidP n } = v.legalSet P
      ∧ ∀ A, v.IsWorld { P with contract := bidP n } A ↔ v.IsWorld P A := by
  obtain ⟨K, _, _, _, _, _⟩ := P
  subst h
  exact ⟨rfl, rfl, fun _ => Iff.rfl⟩

private theorem Pend_contract : Pend.contract = theContract := by
  decide +kernel

/-- Whatever the amount, seat 3 is to lead and may lead `4-1` or `3-1`. -/
theorem endpoint_choice_bidP (n : ℕ) :
    (PubState.replay (bidP n) playList).actor = v.viewer
      ∧ v.legalSet (PubState.replay (bidP n) playList) = {D 4 1, D 3 1} := by
  have view := view_bidP n Pend Pend_contract
  rw [replay_bidP, view.1, view.2.1]
  exact endpoint_choice

/-- Whatever the amount, the worlds are the same 90 (`isWorld_iff`). -/
theorem isWorld_bidP (n : ℕ) (A : Seat → Finset Domino) :
    v.IsWorld (PubState.replay (bidP n) playList) A ↔ v.IsWorld Pend A := by
  rw [replay_bidP]
  exact (view_bidP n Pend Pend_contract).2.2 A

/-- The bidding team's final points in world `i`: the deal is played through
the five tricks, seat 3 leads `d`, and everybody then plays its lowest-ID legal
tile. -/
def points (K : Contract) (i : Fin 90) (d : Domino) : ℕ :=
  (rollout 7 (((PlayState.init (worldDeal i) K).replayFrom playList).step
    d)).score K.bidder.team

/-- The amount of the bid does not change the points. -/
theorem points_bidP (n : ℕ) (i : Fin 90) (d : Domino) :
    points (bidP n) i d = points theContract i d := by
  have general : ∀ (X : PlayState) (ds : List Domino),
      (rollout 7 (((X.withAmount n).replayFrom ds).step d)).score
        = (rollout 7 ((X.replayFrom ds).step d)).score := by
    intro X ds
    rw [PlayState.replayFrom_withAmount, PlayState.step_withAmount,
      rollout_withAmount]
    rfl
  have start : PlayState.init (worldDeal i) (bidP n)
      = (PlayState.init (worldDeal i) theContract).withAmount n := rfl
  unfold points
  rw [start, general]
  rfl

/-- The five tricks lead to the endpoint of `Witness.lean`. -/
theorem replayFrom_playList (i : Fin 90) :
    (PlayState.init (worldDeal i) theContract).replayFrom playList
      = endpoint (wAt i) := by
  have code := (replay_check i).2
  have keep : ∀ (ds : List Domino) (X : PlayState),
      (X.replayFrom ds).contract = X.contract := by
    intro ds
    induction ds with
    | nil => intro X; rfl
    | cons d ds ih =>
        intro X
        rw [PlayState.replayFrom_cons, ih, PlayState.step_contract]
  have contract := keep playList (start (wAt i))
  change (start (wAt i)).replayFrom playList = _
  generalize (start (wAt i)).replayFrom playList = X at code contract
  obtain ⟨h, l, t, sc, K⟩ := X
  simp only [encodeState, Prod.mk.injEq] at code
  obtain ⟨h0, h1, h2, h3, rfl, rfl, s0, s1⟩ := code
  have hands : h = hiddenHands (wAt i) := by
    funext s
    fin_cases s
    exacts [h0, h1, h2, h3]
  have score : sc = fun t => if t = (0 : Team) then 2 else 18 := by
    funext t
    fin_cases t
    exacts [s0, s1]
  have same : K = theContract := contract
  rw [hands, score, same]
  rfl

/-- All 42 points are out after the last trick. -/
private theorem total31 : ∀ i : Fin 90,
    (rollout 7 ((endpoint (wAt i)).step (D 3 1))).score 1
      + (rollout 7 ((endpoint (wAt i)).step (D 3 1))).score 0 = 42 := by
  decide +kernel

private theorem total41 : ∀ i : Fin 90,
    (rollout 7 ((endpoint (wAt i)).step (D 4 1))).score 1
      + (rollout 7 ((endpoint (wAt i)).step (D 4 1))).score 0 = 42 := by
  decide +kernel

private theorem points_eq (i : Fin 90) (d : Domino)
    (total : (rollout 7 ((endpoint (wAt i)).step d)).score 1
      + (rollout 7 ((endpoint (wAt i)).step d)).score 0 = 42) :
    (points theContract i d : ℤ) = 29 + Q (wAt i) d / 2 := by
  have same : points theContract i d
      = (rollout 7 ((endpoint (wAt i)).step d)).score 1 := by
    unfold points
    rw [replayFrom_playList]
    rfl
  rw [same]
  unfold Q
  dsimp only
  omega

private theorem points31 (i : Fin 90) : (points theContract i (D 3 1) : ℤ)
    = 29 + qTable31.get (Fin.cast (by decide) i) / 2 := by
  rw [points_eq i _ (total31 i), Q31_table]

private theorem points41 (i : Fin 90) : (points theContract i (D 4 1) : ℤ)
    = 29 + qTable41.get (Fin.cast (by decide) i) / 2 := by
  rw [points_eq i _ (total41 i), Q41_table]

/-! ## Exact expectations under the belief of history `C` -/

attribute [local irreducible] ViewerCtx.legalSet Pend points

private theorem exp_C (f : Fin 90 → ℤ) :
    μC.exp (fun i => (f i : ℚ))
      = ((∑ i, weightC (wAt i) * f i : ℤ) : ℚ) / 150 := by
  have total : (∑ i : Fin 90, weightC (wAt i)) = 150 := by decide +kernel
  have ratio := exp_weight_ratio (fun i => weightC (wAt i)) 9 (by norm_num)
    (fun i => lC (wAt i)) (fun i => (lC_pos (wAt i)).le) ZC_pos lC_eq_weight f
  rw [total] at ratio
  exact ratio

/-- The expected points of a lead do not depend on the amount: `664/25` for
`4-1` and `1897/75` for `3-1`. -/
theorem expected_points (n : ℕ) :
    μC.exp (fun i => (points (bidP n) i (D 4 1) : ℚ)) = 664 / 25
      ∧ μC.exp (fun i => (points (bidP n) i (D 3 1) : ℚ)) = 1897 / 75 := by
  have moment41 : (∑ i : Fin 90, weightC (wAt i)
      * (points theContract i (D 4 1) : ℤ)) = 3984 := by
    simp only [points41]
    decide +kernel
  have moment31 : (∑ i : Fin 90, weightC (wAt i)
      * (points theContract i (D 3 1) : ℤ)) = 3794 := by
    simp only [points31]
    decide +kernel
  have h41 := exp_C fun i => (points theContract i (D 4 1) : ℤ)
  have h31 := exp_C fun i => (points theContract i (D 3 1) : ℤ)
  rw [moment41] at h41
  rw [moment31] at h31
  simp only [points_bidP, Int.cast_natCast] at h41 h31 ⊢
  rw [h41, h31]
  norm_num

/-- The chance that seat 3's team makes `P(n)` after the lead `d`. -/
def makeChance (n : ℕ) (d : Domino) : ℚ :=
  μC.exp fun i => (bidP n).makeUtil (points (bidP n) i d)

private theorem makeChance_eq (n : ℕ) (d : Domino) :
    makeChance n d = ((∑ i : Fin 90, weightC (wAt i)
      * (if (n : ℤ) ≤ (points theContract i d : ℤ) then 1 else 0) : ℤ) : ℚ)
        / 150 := by
  rw [← exp_C]
  unfold makeChance
  congr 1
  funext i
  have threshold : (bidP n).threshold = n := rfl
  simp only [Contract.makeUtil, Contract.Makes, threshold, points_bidP,
    Nat.cast_le]
  split_ifs <;> norm_num

/-- The lead `4-1` makes every amount from 30 to 39 with chance `8/25`. -/
theorem makeChance_41 {n : ℕ} (low : 30 ≤ n) (high : n ≤ 39) :
    makeChance n (D 4 1) = 8 / 25 := by
  have moment : ∀ k : Fin 10, (∑ i : Fin 90, weightC (wAt i)
      * (if ((30 + k.val : ℕ) : ℤ)
          ≤ 29 + qTable41.get (Fin.cast (by decide) i) / 2
        then 1 else 0)) = 48 := by decide +kernel
  have h := moment ⟨n - 30, by omega⟩
  rw [show 30 + (n - 30) = n by omega] at h
  rw [makeChance_eq]
  simp only [points41]
  rw [h]
  norm_num

/-- The lead `3-1` makes every amount from 30 to 34 with chance `1/3`. -/
theorem makeChance_31_low {n : ℕ} (low : 30 ≤ n) (high : n ≤ 34) :
    makeChance n (D 3 1) = 1 / 3 := by
  have moment : ∀ k : Fin 5, (∑ i : Fin 90, weightC (wAt i)
      * (if ((30 + k.val : ℕ) : ℤ)
          ≤ 29 + qTable31.get (Fin.cast (by decide) i) / 2
        then 1 else 0)) = 50 := by decide +kernel
  have h := moment ⟨n - 30, by omega⟩
  rw [show 30 + (n - 30) = n by omega] at h
  rw [makeChance_eq]
  simp only [points31]
  rw [h]
  norm_num

/-- The lead `3-1` makes every amount from 35 to 40 with chance `1/5`. -/
theorem makeChance_31_high {n : ℕ} (low : 35 ≤ n) (high : n ≤ 40) :
    makeChance n (D 3 1) = 1 / 5 := by
  have moment : ∀ k : Fin 6, (∑ i : Fin 90, weightC (wAt i)
      * (if ((35 + k.val : ℕ) : ℤ)
          ≤ 29 + qTable31.get (Fin.cast (by decide) i) / 2
        then 1 else 0)) = 30 := by decide +kernel
  have h := moment ⟨n - 35, by omega⟩
  rw [show 35 + (n - 35) = n by omega] at h
  rw [makeChance_eq]
  simp only [points31]
  rw [h]
  norm_num

/-! ## The reversal -/

/-- `d` is strictly better than every other legal lead at the endpoint. -/
def BestLead (n : ℕ) (value : Domino → ℚ) (d : Domino) : Prop :=
  d ∈ v.legalSet (PubState.replay (bidP n) playList)
    ∧ ∀ e ∈ v.legalSet (PubState.replay (bidP n) playList),
      e ≠ d → value e < value d

private theorem bestLead_41 {n : ℕ} {value : Domino → ℚ}
    (h : value (D 3 1) < value (D 4 1)) : BestLead n value (D 4 1) := by
  unfold BestLead
  rw [(endpoint_choice_bidP n).2]
  refine ⟨by simp, fun e he ne => ?_⟩
  rw [Finset.mem_insert, Finset.mem_singleton] at he
  rcases he with rfl | rfl
  · exact absurd rfl ne
  · exact h

private theorem bestLead_31 {n : ℕ} {value : Domino → ℚ}
    (h : value (D 4 1) < value (D 3 1)) : BestLead n value (D 3 1) := by
  unfold BestLead
  rw [(endpoint_choice_bidP n).2]
  refine ⟨by simp, fun e he ne => ?_⟩
  rw [Finset.mem_insert, Finset.mem_singleton] at he
  rcases he with rfl | rfl
  · exact h
  · exact absurd rfl ne

/-- Expected points prefer `4-1`, whatever the amount. -/
theorem points_best (n : ℕ) :
    BestLead n (fun d => μC.exp fun i => (points (bidP n) i d : ℚ)) (D 4 1) := by
  refine bestLead_41 ?_
  rw [(expected_points n).1, (expected_points n).2]
  norm_num

/-- To make `P(32)`, `P(33)` or `P(34)`, lead `3-1`. -/
theorem make_best_low {n : ℕ} (low : 32 ≤ n) (high : n ≤ 34) :
    BestLead n (makeChance n) (D 3 1) := by
  refine bestLead_31 ?_
  rw [makeChance_41 (by omega) (by omega), makeChance_31_low (by omega) high]
  norm_num

/-- To make `P(35)` to `P(39)`, lead `4-1`. -/
theorem make_best_high {n : ℕ} (low : 35 ≤ n) (high : n ≤ 39) :
    BestLead n (makeChance n) (D 4 1) := by
  refine bestLead_41 ?_
  rw [makeChance_41 (by omega) high, makeChance_31_high low (by omega)]
  norm_num

/-- **PA-E12** (**UTIL-03**, Math §11.3), at a legal information state of
Straight 42. The auctions `P(30), P(31), pass, P(32)` and
`P(30), P(31), pass, P(35)` are legal, and so are the five tricks after them,
in every world. Seat 3 has the same two leads, the same 90 worlds, the same
belief `μC` and the same lowest-ID field.

* At `P(32)`, `4-1` has more expected points and `3-1` makes more often.
* At `P(35)`, `4-1` makes more often. -/
theorem threshold_reversal :
    (∀ n, n = 32 ∨ n = 35 →
      AuctionState.LegalAuction cfg ⟨3, histC n⟩
        ∧ (⟨3, histC n⟩ : AuctionState).result = some (3, .point n)
        ∧ (∀ i, v.Compatible (bidP n) playList (worldDeal i))
        ∧ (PubState.replay (bidP n) playList).actor = v.viewer
        ∧ ∀ A, v.IsWorld (PubState.replay (bidP n) playList) A
          ↔ v.IsWorld Pend A)
      ∧ BestLead 32 (fun d => μC.exp fun i => (points (bidP 32) i d : ℚ)) (D 4 1)
      ∧ BestLead 32 (makeChance 32) (D 3 1)
      ∧ BestLead 35 (makeChance 35) (D 4 1) := by
  refine ⟨fun n hn => ?_, points_best 32,
    make_best_low (by norm_num) (by norm_num),
    make_best_high (by norm_num) (by norm_num)⟩
  have legal := histC_legal (n := n) (by omega) (by omega)
  exact ⟨legal.1, legal.2, worldDeal_compatible_bidP n,
    (endpoint_choice_bidP n).1, isWorld_bidP n⟩

end Witness

end Texas42
