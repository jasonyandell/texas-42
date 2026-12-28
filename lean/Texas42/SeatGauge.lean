/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.HandGauge
import Texas42.Information
import Texas42.ReachableSupport

/-!
# Texas 42 — turning the table (PA-F02, PA-F03, PA-F04)

PA-F02 (Math §12.5): `turn r` moves every seat `r` places. It acts on the
auction, the deal, the contract, the play state, the public record, the
viewer, the policies, the belief and the utility. The rules commute with it,
so the four turns are a `C₄` symmetry of Straight 42, and the values of the
contracted hand do not change. An odd turn exchanges the two team labels, so
the utility has to be turned with the rest (`margin_turn_odd`).

PA-F03 (Math §12.6): once there is a bidder `b`, the turn by `-b` seats it at
zero. This picks one table out of each class of four, and nothing is lost.
Before there is a bidder it is undefined.

PA-F04 (Math §12.7): the reflection `s ↦ -s` fails at the first reply, in
every deal. The mirrored table waits for the wrong seat, and no reply that is
legal at the real table is legal there. A seat map keeps the clockwise order
only if it is a turn.
-/

namespace Texas42

/-! ## The turn of each object -/

/-- PA-F02: a turn commutes with the clockwise successor. -/
theorem Seat.next_turn (s r : Seat) : (s + r).next = s.next + r :=
  add_right_comm s r 1

/-- PA-F02: a turn by `r` moves the team labels by `r mod 2`. -/
theorem Seat.team_turn : ∀ s r : Seat, (s + r).team = s.team + r.team := by
  decide

/-- PA-F02: odd turns exchange the two teams, even turns fix them. -/
theorem Seat.team_turn_eq : ∀ s r : Seat,
    (s + r).team = if r.team = 1 then s.team.other else s.team := by decide

/-- PA-F02: opposite seats stay opposite. -/
theorem Seat.partner_turn (s r : Seat) : (s + r) + 2 = (s + 2) + r :=
  add_right_comm s r 2

/-- PA-F02: the auction with its shaker moved. The bids are listed in acting
order, so every bidder moves along. -/
def AuctionState.turn (a : AuctionState) (r : Seat) : AuctionState :=
  ⟨a.shaker + r, a.bids⟩

/-- PA-F02: the contract with its bidder moved. -/
def Contract.turn (K : Contract) (r : Seat) : Contract :=
  { K with bidder := K.bidder + r }

/-- PA-F02: the play state with hands, leader, trick actors, bidder and team
scores all moved. -/
def PlayState.turn (X : PlayState) (r : Seat) : PlayState where
  hands s := X.hands (s - r)
  leader := X.leader + r
  trick := X.trick.map fun p => (p.1 + r, p.2)
  score t := X.score (t - r.team)
  contract := X.contract.turn r

/-- PA-F02: the public record with every seat-indexed field moved. -/
def PubState.turn (P : PubState) (r : Seat) : PubState where
  contract := P.contract.turn r
  leader := P.leader + r
  trick := P.trick.map fun p => (p.1 + r, p.2)
  played s := P.played (s - r)
  voids s := P.voids (s - r)
  score t := P.score (t - r.team)

/-- PA-F02: the viewer in its new seat, with the same hand. -/
def ViewerCtx.turn (v : ViewerCtx) (r : Seat) : ViewerCtx :=
  ⟨v.viewer + r, v.hand0⟩

/-- PA-F02: the perfect-recall record of a deal, moved. -/
def DealLocalInfo.turn (I : DealLocalInfo) (r : Seat) : DealLocalInfo :=
  { I with viewer := I.viewer + r, auction := I.auction.turn r }

/-! ### The turns compose as `ℤ/4` -/

section Compose

variable (r k : Seat)

theorem AuctionState.turn_turn (a : AuctionState) :
    (a.turn r).turn k = a.turn (r + k) := by
  simp only [turn, add_assoc]

@[simp] theorem AuctionState.turn_zero (a : AuctionState) : a.turn 0 = a := by
  simp only [turn, add_zero]

theorem Contract.turn_turn (K : Contract) :
    (K.turn r).turn k = K.turn (r + k) := by
  simp only [turn, add_assoc]

@[simp] theorem Contract.turn_zero (K : Contract) : K.turn 0 = K := by
  simp only [turn, add_zero]

theorem Deal.turn_turn (ω : Deal) : (ω.turn r).turn k = ω.turn (r + k) :=
  Deal.ext (funext fun s => congrArg ω.hands (by abel))

@[simp] theorem Deal.turn_zero (ω : Deal) : ω.turn 0 = ω :=
  Deal.ext (funext fun s => congrArg ω.hands (sub_zero s))

theorem PlayState.turn_turn (X : PlayState) :
    (X.turn r).turn k = X.turn (r + k) := by
  have hs : ∀ s : Seat, s - k - r = s - (r + k) := fun s => by abel
  have ht : ∀ t : Team, t - k.team - r.team = t - (r + k).team := fun t => by
    rw [Seat.team_turn]; abel
  simp only [turn, Contract.turn_turn, hs, ht, add_assoc, List.map_map,
    Function.comp_def]

@[simp] theorem PlayState.turn_zero (X : PlayState) : X.turn 0 = X := by
  have ht : ∀ t : Team, t - Seat.team 0 = t := by decide
  simp only [turn, Contract.turn_zero, ht, add_zero, sub_zero, Prod.mk.eta,
    List.map_id']

theorem PubState.turn_turn (P : PubState) :
    (P.turn r).turn k = P.turn (r + k) := by
  have hs : ∀ s : Seat, s - k - r = s - (r + k) := fun s => by abel
  have ht : ∀ t : Team, t - k.team - r.team = t - (r + k).team := fun t => by
    rw [Seat.team_turn]; abel
  simp only [turn, Contract.turn_turn, hs, ht, add_assoc, List.map_map,
    Function.comp_def]

@[simp] theorem PubState.turn_zero (P : PubState) : P.turn 0 = P := by
  have ht : ∀ t : Team, t - Seat.team 0 = t := by decide
  simp only [turn, Contract.turn_zero, ht, add_zero, sub_zero, Prod.mk.eta,
    List.map_id']

theorem ViewerCtx.turn_turn (v : ViewerCtx) :
    (v.turn r).turn k = v.turn (r + k) := by
  simp only [turn, add_assoc]

@[simp] theorem ViewerCtx.turn_zero (v : ViewerCtx) : v.turn 0 = v := by
  simp only [turn, add_zero]

theorem DealLocalInfo.turn_turn (I : DealLocalInfo) :
    (I.turn r).turn k = I.turn (r + k) := by
  simp only [turn, AuctionState.turn_turn, add_assoc]

@[simp] theorem DealLocalInfo.turn_zero (I : DealLocalInfo) : I.turn 0 = I := by
  simp only [turn, AuctionState.turn_zero, add_zero]

/-- PA-F02: only the zero turn fixes a contract, so the four are different. -/
theorem Contract.turn_eq_self_iff (K : Contract) : K.turn r = K ↔ r = 0 :=
  ⟨fun h => by simpa [turn] using congrArg bidder h, fun h => by simp [h]⟩

end Compose

/-- PA-F02: a turn permutes the deals. -/
def Deal.turnEquiv (r : Seat) : Deal ≃ Deal where
  toFun ω := ω.turn r
  invFun ω := ω.turn (-r)
  left_inv ω := by simp [Deal.turn_turn]
  right_inv ω := by simp [Deal.turn_turn]

/-! ## The auction commutes with a turn -/

namespace AuctionState

theorem actor_turn (a : AuctionState) (r : Seat) :
    (a.turn r).actor = a.actor + r := by
  simp only [actor, turn]
  abel

theorem step_turn (a : AuctionState) (r : Seat) (b : Bid) :
    (a.turn r).step b = (a.step b).turn r := rfl

theorem legalBid_turn (cfg : AuctionConfig) (a : AuctionState) (r : Seat)
    (b : Bid) : (a.turn r).legalBid cfg b ↔ a.legalBid cfg b := by
  cases b <;> rfl

theorem LegalAuction.turn {cfg : AuctionConfig} {a : AuctionState}
    (h : LegalAuction cfg a) (r : Seat) : LegalAuction cfg (a.turn r) := by
  induction h with
  | init s => exact .init _
  | step _ hb ih => exact .step ih ((legalBid_turn cfg _ r _).mpr hb)

/-- PA-F02: a turn of the table keeps exactly the legal auctions. -/
theorem legalAuction_turn_iff {cfg : AuctionConfig} {a : AuctionState}
    {r : Seat} : LegalAuction cfg (a.turn r) ↔ LegalAuction cfg a :=
  ⟨fun h => by simpa [turn_turn] using h.turn (-r), fun h => h.turn r⟩

private def resultStep (acc : Seat × Option (Seat × Bid)) (b : Bid) :
    Seat × Option (Seat × Bid) :=
  (acc.1 + 1, match b with | .pass => acc.2 | b => some (acc.1, b))

private theorem result_eq (a : AuctionState) :
    a.result = (a.bids.foldl resultStep (a.shaker + 1, none)).2 := rfl

/-- PA-F02: the same bid wins, from the moved seat. -/
theorem result_turn (a : AuctionState) (r : Seat) :
    (a.turn r).result = a.result.map fun w => (w.1 + r, w.2) := by
  have key : ∀ (l : List Bid) (s : Seat) (o : Option (Seat × Bid)),
      l.foldl resultStep (s + r, o.map fun w => (w.1 + r, w.2))
        = ((l.foldl resultStep (s, o)).1 + r,
            (l.foldl resultStep (s, o)).2.map fun w => (w.1 + r, w.2)) := by
    intro l
    induction l with
    | nil => exact fun _ _ => rfl
    | cons b l ih =>
        intro s o
        rw [List.foldl_cons, List.foldl_cons]
        refine Eq.trans (congrArg (l.foldl resultStep) ?_) (ih _ _)
        cases b <;> simp [resultStep, add_right_comm]
  rw [result_eq, result_eq]
  have h := congrArg Prod.snd (key a.bids (a.shaker + 1) none)
  rwa [add_right_comm] at h

/-- There is no high bidder exactly when nobody has bid. -/
theorem result_eq_none_iff (a : AuctionState) :
    a.result = none ↔ ∀ b ∈ a.bids, b = .pass := by
  have key : ∀ (l : List Bid) (s : Seat) (o : Option (Seat × Bid)),
      (l.foldl resultStep (s, o)).2 = none
        ↔ o = none ∧ ∀ b ∈ l, b = .pass := by
    intro l
    induction l with
    | nil => simp
    | cons b l ih =>
        intro s o
        rw [List.foldl_cons]
        cases b <;> simp [resultStep, ih]
  rw [result_eq, key]
  simp

end AuctionState

theorem Contract.ofBid_turn (b : Seat) (w : Bid) (δ : Declaration) (r : Seat) :
    Contract.ofBid (b + r) w δ = (Contract.ofBid b w δ).map (·.turn r) := by
  cases w <;> rfl

/-- PA-F02: the award goes to the moved team, for the same stake. -/
theorem Contract.award_turn (K : Contract) (r : Seat) (p : ℕ) :
    (K.turn r).award p = ((K.award p).1 + r.team, (K.award p).2) := by
  have other : ∀ t u : Team, (t + u).other = t.other + u := by decide
  change (if K.Makes p then (K.bidder + r).team
    else (K.bidder + r).team.other, K.stake) = _
  rw [Seat.team_turn, other]
  unfold award
  split_ifs <;> rfl

/-! ## The play commutes with a turn -/

namespace PlayState

private theorem playTurn (X : PlayState) (r : Seat) :
    PlayTurn r X (X.turn r) :=
  ⟨rfl, rfl, rfl, fun s => by simp [turn]⟩

theorem actor_turn (X : PlayState) (r : Seat) :
    (X.turn r).actor = X.actor + r := PlayTurn.actor (X.playTurn r)

/-- PA-F02: the same tiles are legal. -/
theorem legalSet_turn (X : PlayState) (r : Seat) :
    (X.turn r).legalSet = X.legalSet := PlayTurn.legalSet (X.playTurn r)

theorem trickPoints_turn (r : Seat) (l : List (Seat × Domino)) :
    trickPoints (l.map fun p => (p.1 + r, p.2)) = trickPoints l := by
  simp only [trickPoints, List.map_map, Function.comp_def]

private theorem score_turn (δ : Declaration) (score : Team → ℕ) (r : Seat)
    {l : List (Seat × Domino)} (hl : l ≠ []) :
    (fun t => if t = (trickWinner δ (l.map fun p => (p.1 + r, p.2))).team
        then score (t - r.team) + trickPoints (l.map fun p => (p.1 + r, p.2))
        else score (t - r.team))
      = fun t => if t - r.team = (trickWinner δ l).team
        then score (t - r.team) + trickPoints l else score (t - r.team) := by
  funext t
  have win : trickWinner δ (l.map fun p => (p.1 + r, p.2))
      = trickWinner δ l + r := trickWinner_turn δ r hl
  simp only [win, trickPoints_turn, Seat.team_turn, sub_eq_iff_eq_add]

/-- PA-F02: one atomic play commutes with a turn, scores included. -/
theorem step_turn (X : PlayState) (r : Seat) (d : Domino) :
    (X.turn r).step d = (X.step d).turn r := by
  have h := PlayTurn.step (X.playTurn r) d
  have hands : ((X.turn r).step d).hands = ((X.step d).turn r).hands :=
    funext fun s => by simpa [turn] using h.hands (s - r)
  have contract : ((X.turn r).step d).contract
      = ((X.step d).turn r).contract := by
    simp only [turn, step_contract]
  have score : ((X.turn r).step d).score = ((X.step d).turn r).score := by
    have len : (X.turn r).trick.length = X.trick.length := List.length_map _
    by_cases h3 : X.trick.length = 3
    · have snoc : (X.turn r).trick ++ [((X.turn r).actor, d)]
          = (X.trick ++ [(X.actor, d)]).map fun p => (p.1 + r, p.2) := by
        rw [actor_turn]; simp [turn]
      rw [step_score_complete _ d (len.trans h3), snoc]
      change _ = fun t => (X.step d).score (t - r.team)
      rw [step_score_complete _ d h3]
      exact score_turn X.declaration X.score r (by simp)
    · rw [step_score_incomplete _ d (len ▸ h3)]
      change _ = fun t => (X.step d).score (t - r.team)
      rw [step_score_incomplete _ d h3]
      rfl
  have leader := h.leader
  have trick := h.trick
  generalize (X.turn r).step d = Y at *
  cases Y
  simp only at hands contract score leader trick
  subst hands contract score leader trick
  rfl

theorem init_turn (ω : Deal) (K : Contract) (r : Seat) :
    init (ω.turn r) (K.turn r) = (init ω K).turn r := rfl

theorem replayFrom_turn (X : PlayState) (r : Seat) (ds : List Domino) :
    (X.turn r).replayFrom ds = (X.replayFrom ds).turn r := by
  induction ds generalizing X with
  | nil => rfl
  | cons d ds ih => rw [replayFrom_cons, replayFrom_cons, step_turn, ih]

/-- PA-F02: the same lines of tiles are legal. -/
theorem legalFrom_turn (X : PlayState) (r : Seat) (ds : List Domino) :
    (X.turn r).LegalFrom ds ↔ X.LegalFrom ds := by
  induction ds generalizing X with
  | nil => rfl
  | cons d ds ih => simp only [LegalFrom, legalSet_turn, step_turn, ih]

theorem gamma_turn (X : PlayState) (r : Seat) : (X.turn r).gamma = X.gamma :=
  Equiv.sum_comp (Equiv.subRight r) fun s => (X.hands s).card

theorem terminal_turn (X : PlayState) (r : Seat) :
    (X.turn r).Terminal ↔ X.Terminal := by
  simp only [Terminal, gamma_turn]
  simp [turn]

/-- PA-F02: the hand settles the same way, for the moved team. -/
theorem settlement_turn (X : PlayState) (r : Seat) :
    (X.turn r).settlement
      = X.settlement.map fun x => (x.1, x.2.1 + r.team, x.2.2) := by
  have points : (X.turn r).score (X.turn r).contract.bidder.team
      = X.score X.contract.bidder.team := by
    simp [turn, Contract.turn, Seat.team_turn]
  have iff : ((X.turn r).gamma = 0 ∧ (X.turn r).trick = [])
      ↔ (X.gamma = 0 ∧ X.trick = []) := X.terminal_turn r
  unfold settlement
  simp only [iff, points]
  split_ifs
  · exact congrArg some (Prod.ext rfl (X.contract.award_turn r _))
  · rfl

end PlayState

/-! ## The records and supports commute with a turn -/

namespace PubState

private theorem pubTurn (P : PubState) (r : Seat) : PubTurn r P (P.turn r) :=
  ⟨rfl, rfl, rfl, fun s => by simp [turn], fun s => by simp [turn]⟩

theorem actor_turn (P : PubState) (r : Seat) :
    (P.turn r).actor = P.actor + r := PubTurn.actor (P.pubTurn r)

/-- PA-F02: the public transition commutes with a turn. -/
theorem step_turn (P : PubState) (r : Seat) (d : Domino) :
    (P.turn r).step d = (P.step d).turn r := by
  have h := PubTurn.step (P.pubTurn r) d
  have played : ((P.turn r).step d).played = ((P.step d).turn r).played :=
    funext fun s => by simpa [turn] using h.played (s - r)
  have voids : ((P.turn r).step d).voids = ((P.step d).turn r).voids :=
    funext fun s => by simpa [turn] using h.voids (s - r)
  have contract : ((P.turn r).step d).contract
      = ((P.step d).turn r).contract := rfl
  have score : ((P.turn r).step d).score = ((P.step d).turn r).score := by
    have len : (P.turn r).trick.length = P.trick.length := List.length_map _
    have snoc : (P.turn r).trick ++ [((P.turn r).actor, d)]
        = (P.trick ++ [(P.actor, d)]).map fun p => (p.1 + r, p.2) := by
      rw [actor_turn]; simp [turn]
    change _ = fun t => (P.step d).score (t - r.team)
    by_cases h3 : P.trick.length = 3
    · have e : (P.step d).score = _ := if_pos h3
      refine (if_pos (len.trans h3)).trans ?_
      rw [e, snoc]
      exact PlayState.score_turn P.declaration P.score r (by simp)
    · have e : (P.step d).score = _ := if_neg h3
      refine (if_neg (len ▸ h3)).trans ?_
      rw [e]
      rfl
  have leader := h.leader
  have trick := h.trick
  generalize (P.turn r).step d = Q at *
  cases Q
  simp only at played voids contract score leader trick
  subst played voids contract score leader trick
  rfl

theorem replay_turn (K : Contract) (r : Seat) (ds : List Domino) :
    replay (K.turn r) ds = (replay K ds).turn r := by
  have key : ∀ (P : PubState),
      ds.foldl step (P.turn r) = (ds.foldl step P).turn r := by
    induction ds with
    | nil => exact fun _ => rfl
    | cons d ds ih => intro P; rw [List.foldl_cons, List.foldl_cons, step_turn, ih]
  exact key (init K)

end PubState

namespace ViewerCtx

theorem hand_turn (v : ViewerCtx) (P : PubState) (r : Seat) :
    (v.turn r).hand (P.turn r) = v.hand P := by
  simp [hand, turn, PubState.turn]

/-- PA-F02: a viewer reads the same legal tiles off its own record. -/
theorem legalSet_turn (v : ViewerCtx) (P : PubState) (r : Seat) :
    (v.turn r).legalSet (P.turn r) = v.legalSet P := by
  unfold legalSet
  rw [hand_turn]
  exact PlayState.legalSet_turn
    (PlayState.mk (fun _ => v.hand P) P.leader P.trick P.score P.contract) r

private theorem biUnion_turn (f : Seat → Finset Domino) (r : Seat) :
    (Finset.univ.biUnion fun s => f (s - r)) = Finset.univ.biUnion f := by
  ext x
  simp only [Finset.mem_biUnion, Finset.mem_univ, true_and]
  exact (Equiv.subRight r).exists_congr_left.trans (by simp)

theorem pool_turn (v : ViewerCtx) (P : PubState) (r : Seat) :
    (v.turn r).pool (P.turn r) = v.pool P := by
  unfold pool
  rw [hand_turn]
  exact congrArg (fun U => Finset.univ \ (v.hand P ∪ U))
    (biUnion_turn P.played r)

/-- PA-F02: the cells move with their seats. -/
theorem allowed_turn (v : ViewerCtx) (P : PubState) (r s : Seat) :
    (v.turn r).allowed (P.turn r) s = v.allowed P (s - r) := by
  unfold allowed
  rw [pool_turn]
  rfl

/-- PA-F02: the possible hidden worlds move with their seats. -/
theorem isWorld_turn (v : ViewerCtx) (P : PubState) (r : Seat)
    (A : Seat → Finset Domino) :
    (v.turn r).IsWorld (P.turn r) (fun s => A (s - r)) ↔ v.IsWorld P A := by
  unfold IsWorld
  rw [pool_turn, biUnion_turn]
  refine and_congr (by simp [turn]) (and_congr ?_ (and_congr ?_ Iff.rfl))
  · constructor
    · intro h s hs
      have := h (s + r) fun e => hs (add_right_cancel e)
      rw [allowed_turn, add_sub_cancel_right] at this
      simpa [capacity, PubState.turn] using this
    · intro h s hs
      rw [allowed_turn]
      exact h (s - r) fun e => hs (sub_eq_iff_eq_add.mp e)
  · constructor
    · intro h s t hst
      simpa using h (s + r) (t + r) fun e => hst (add_right_cancel e)
    · exact fun h s t hst => h _ _ fun e => hst (sub_left_injective e)

/-- PA-F02: the compatible deals of the moved record are the moved ones. -/
theorem compatible_turn (v : ViewerCtx) (K : Contract) (ds : List Domino)
    (ω : Deal) (r : Seat) :
    (v.turn r).Compatible (K.turn r) ds (ω.turn r) ↔ v.Compatible K ds ω := by
  unfold Compatible
  rw [PlayState.init_turn, PlayState.legalFrom_turn]
  simp [turn, Deal.turn]

end ViewerCtx

/-- PA-F02: the mechanical projection of a record commutes with a turn. -/
theorem DealLocalInfo.mech_turn (I : DealLocalInfo) (r : Seat) :
    (I.turn r).mech = I.mech.map fun x => (x.1.turn r, x.2.turn r) := by
  unfold mech
  change (((I.auction.turn r).result.bind _).map _) = _
  rw [AuctionState.result_turn]
  rcases I.auction.result with - | ⟨b, w⟩
  · rfl
  · simp only [Option.map_some, Option.bind_some, Contract.ofBid_turn,
      Option.map_map]
    refine congrArg (fun f => Option.map f _) (funext fun K => ?_)
    simp only [Function.comp_apply, turn, PubState.replay_turn]
    rfl

/-! ## Beliefs commute with a turn -/

/-- A law carried along an equivalence of outcomes. -/
def FinPMF.relabel {α β : Type} [Fintype α] [DecidableEq α] [Fintype β]
    [DecidableEq β] (p : FinPMF α) (e : α ≃ β) : FinPMF β where
  mass b := p.mass (e.symm b)
  nonneg _ := p.nonneg _
  total := (Equiv.sum_comp e.symm p.mass).trans p.total

theorem FinPMF.exp_relabel {α β : Type} [Fintype α] [DecidableEq α]
    [Fintype β] [DecidableEq β] (p : FinPMF α) (e : α ≃ β) (f : β → ℚ) :
    (p.relabel e).exp f = p.exp (f ∘ e) := by
  refine (Equiv.sum_comp e _).symm.trans (Finset.sum_congr rfl fun a _ => ?_)
  simp [relabel]

/-- PA-F02: a profile of policies in the moved seats. Each policy is asked
about the table as its old seat knew it. -/
def turnPolicies (π : Seat → PolicyKernel) (r : Seat) : Seat → PolicyKernel :=
  fun s v P d => π (s - r) (v.turn (-r)) (P.turn (-r)) d

theorem likelihoodFrom_turn (π : Seat → PolicyKernel) (ω : Deal) (r : Seat)
    (X : PlayState) (P : PubState) (ds : List Domino) :
    likelihoodFrom (turnPolicies π r) (ω.turn r) (X.turn r) (P.turn r) ds
      = likelihoodFrom π ω X P ds := by
  induction ds generalizing X P with
  | nil => rfl
  | cons d ds ih =>
      simp only [likelihoodFrom, PlayState.step_turn, PubState.step_turn, ih,
        PlayState.actor_turn, turnPolicies, PubState.turn_turn, ViewerCtx.turn,
        add_sub_cancel_right, add_neg_cancel, add_neg_cancel_right,
        PubState.turn_zero]
      simp only [Deal.turn, add_sub_cancel_right]

theorem bayesWeight_turn (v : ViewerCtx) (π : Seat → PolicyKernel)
    (K : Contract) (ds : List Domino) (ω : Deal) (r : Seat) :
    bayesWeight (v.turn r) (turnPolicies π r) (K.turn r) ds (ω.turn r)
      = bayesWeight v π K ds ω := by
  unfold bayesWeight
  simp only [ViewerCtx.compatible_turn, PlayState.init_turn]
  exact congrArg _ 
    (likelihoodFrom_turn π ω r (PlayState.init ω K) (PubState.init K) ds)

private theorem bayesWeight_turn_symm (v : ViewerCtx)
    (π : Seat → PolicyKernel) (K : Contract) (ds : List Domino) (r : Seat)
    (ω : Deal) :
    bayesWeight (v.turn r) (turnPolicies π r) (K.turn r) ds ω
      = bayesWeight v π K ds ((Deal.turnEquiv r).symm ω) := by
  rw [← bayesWeight_turn v π K ds _ r]
  exact congrArg _ ((Deal.turnEquiv r).apply_symm_apply ω).symm

/-- PA-F02: the moved record has the same probability. -/
theorem evidence_turn (prior : FinPMF Deal) (v : ViewerCtx)
    (π : Seat → PolicyKernel) (K : Contract) (ds : List Domino) (r : Seat) :
    ∑ ω, (prior.relabel (Deal.turnEquiv r)).mass ω
        * bayesWeight (v.turn r) (turnPolicies π r) (K.turn r) ds ω
      = ∑ ω, prior.mass ω * bayesWeight v π K ds ω := by
  simp only [bayesWeight_turn_symm, FinPMF.relabel]
  exact Equiv.sum_comp (Deal.turnEquiv r).symm
    fun ω => prior.mass ω * bayesWeight v π K ds ω

/-- PA-F02: the posterior of the moved table is the moved posterior. -/
theorem posterior_turn (prior : FinPMF Deal) (v : ViewerCtx)
    (π : Seat → PolicyKernel) (hπ : ∀ s v P d, 0 ≤ π s v P d) (K : Contract)
    (ds : List Domino) (r : Seat)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω) :
    posterior (prior.relabel (Deal.turnEquiv r)) (v.turn r) (turnPolicies π r)
        (fun _ _ _ _ => hπ _ _ _ _) (K.turn r) ds
        ((evidence_turn prior v π K ds r).symm ▸ hZ)
      = (posterior prior v π hπ K ds hZ).relabel (Deal.turnEquiv r) := by
  apply FinPMF.ext
  funext ω
  simp only [posterior, FinPMF.condition, evidence_turn]
  simp only [FinPMF.relabel, bayesWeight_turn_symm]

/-! ## Values do not change under a turn -/

section Values

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

/-- PA-F02: the field in the moved seats. The public line names tiles only,
so it is the same line. -/
def PlayField.turn (F : PlayField K Z) (r : Seat) : PlayField (K.turn r) Z where
  law z v ds := F.law z (v.turn (-r)) ds
  legal z v ds d turn some pos := by
    obtain ⟨w, rfl⟩ : ∃ w : ViewerCtx, v = w.turn r :=
      ⟨v.turn (-r), by simp [ViewerCtx.turn_turn]⟩
    rw [PubState.replay_turn, ViewerCtx.legalSet_turn] at some ⊢
    rw [PubState.replay_turn, PubState.actor_turn] at turn
    simp only [ViewerCtx.turn_turn, add_neg_cancel, ViewerCtx.turn_zero] at pos
    exact F.legal z w ds d (add_right_cancel turn) some pos

/-- PA-F02: latent states, with the deal moved and the field state kept. -/
def latentTurn (Z : Type) (r : Seat) : Deal × Z ≃ Deal × Z :=
  (Deal.turnEquiv r).prodCongr (Equiv.refl Z)

/-- PA-F02: the utility read at the moved deal. -/
def turnUtil (U : Deal × Z → List Domino → ℚ) (r : Seat) :
    Deal × Z → List Domino → ℚ := fun x => U ((latentTurn Z r).symm x)

theorem handChoices_turn (K : Contract) (v : ViewerCtx) (r : Seat) :
    handChoices (K.turn r) (v.turn r) = handChoices K v := by
  funext ds
  have turn : (PubState.replay K ds).actor + r = (v.turn r).viewer
      ↔ (PubState.replay K ds).actor = v.viewer := add_left_inj r
  simp only [handChoices, PubState.replay_turn, ViewerCtx.legalSet_turn,
    PubState.actor_turn, turn]

private theorem sum_map_pair (p : FinPMF Domino) (x : Deal × Z)
    (f : Domino × (Deal × Z) → ℚ) :
    ∑ y, (p.map fun d => (d, x)).mass y * f y = ∑ d, p.mass d * f (d, x) := by
  simp only [FinPMF.map, Finset.sum_filter, Finset.sum_mul]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun d _ => by simp [ite_mul]

/-- PA-F02: a policy names tiles by public lines of tiles, so the same policy
can be played from the moved seat, and it earns the same in the moved deal. -/
theorem handProc_latentVal_turn (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (r : Seat) (σ : List Domino → Domino)
    (n : ℕ) (ds : List Domino) (x : Deal × Z) :
    (handProc (v.turn r) (F.turn r) (turnUtil U r)).latentVal σ n ds
        (latentTurn Z r x) = (handProc v F U).latentVal σ n ds x := by
  induction n generalizing ds with
  | zero =>
      exact congrArg (fun y => U y ds) ((latentTurn Z r).symm_apply_apply x)
  | succ n ih =>
      have law : (if (PubState.replay (K.turn r) ds).actor = (v.turn r).viewer
            then FinPMF.pure (σ ds)
            else (F.turn r).law (latentTurn Z r x).2
              ⟨(PubState.replay (K.turn r) ds).actor, (latentTurn Z r x).1.hands
                (PubState.replay (K.turn r) ds).actor⟩ ds)
          = if (PubState.replay K ds).actor = v.viewer then FinPMF.pure (σ ds)
            else F.law x.2 ⟨(PubState.replay K ds).actor,
              x.1.hands (PubState.replay K ds).actor⟩ ds := by
        rw [PubState.replay_turn, PubState.actor_turn]
        simp only [ViewerCtx.turn, add_left_inj]
        split_ifs
        · rfl
        · change F.law x.2 ⟨(PubState.replay K ds).actor + r + -r,
            x.1.hands ((PubState.replay K ds).actor + r - r)⟩ ds = _
          rw [add_neg_cancel_right, add_sub_cancel_right]
      refine (sum_map_pair _ _ _).trans (Eq.trans ?_ (sum_map_pair _ _ _).symm)
      rw [law]
      refine Finset.sum_congr rfl fun d _ => congrArg _ ?_
      exact congrArg (0 + ·) (ih (ds ++ [d]))

private theorem exp_latentVal_turn (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (r : Seat) (σ : List Domino → Domino)
    (n : ℕ) (ds : List Domino) (β : FinPMF (Deal × Z)) :
    (β.relabel (latentTurn Z r)).exp
        ((handProc (v.turn r) (F.turn r) (turnUtil U r)).latentVal σ n ds)
      = β.exp ((handProc v F U).latentVal σ n ds) := by
  rw [FinPMF.exp_relabel]
  exact congrArg β.exp (funext (handProc_latentVal_turn v F U r σ n ds))

/-- PA-F02 (Math §12.5): with everything turned, utility included, the value
of the viewer's position does not change. -/
theorem handVal_turn (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (r : Seat) :
    handVal (v.turn r) (F.turn r) (turnUtil U r) ds
      (β.relabel (latentTurn Z r)) = handVal v F U ds β := by
  have best := (handProc v F U).isGreatest_bestVal (handChoices_nonempty K v)
    (28 - ds.length) ds β
  have best' := (handProc (v.turn r) (F.turn r)
    (turnUtil U r)).isGreatest_bestVal (handChoices_nonempty (K.turn r)
      (v.turn r)) (28 - ds.length) ds (β.relabel (latentTurn Z r))
  have same : (fun σ => (β.relabel (latentTurn Z r)).exp ((handProc (v.turn r)
        (F.turn r) (turnUtil U r)).latentVal σ (28 - ds.length) ds))
          '' BeliefProc.Policies (handChoices (K.turn r) (v.turn r))
      = (fun σ => β.exp ((handProc v F U).latentVal σ (28 - ds.length) ds))
          '' BeliefProc.Policies (handChoices K v) := by
    simp only [exp_latentVal_turn, handChoices_turn]
  rw [same] at best'
  exact best'.unique best

/-- PA-F02: every tile keeps its action value. -/
theorem handQ_turn (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) (r : Seat) (d : Domino) :
    handQ (v.turn r) (F.turn r) (turnUtil U r) ds
      (β.relabel (latentTurn Z r)) d = handQ v F U ds β d := by
  have best := (handProc v F U).isGreatest_bestVal
    (BeliefProc.pin_nonempty (handChoices_nonempty K v) ds d)
    (28 - ds.length) ds β
  have best' := (handProc (v.turn r) (F.turn r)
    (turnUtil U r)).isGreatest_bestVal (BeliefProc.pin_nonempty
      (handChoices_nonempty (K.turn r) (v.turn r)) ds d)
    (28 - ds.length) ds (β.relabel (latentTurn Z r))
  have same : (fun σ => (β.relabel (latentTurn Z r)).exp ((handProc (v.turn r)
        (F.turn r) (turnUtil U r)).latentVal σ (28 - ds.length) ds))
          '' BeliefProc.Policies (BeliefProc.pin
            (handChoices (K.turn r) (v.turn r)) ds d)
      = (fun σ => β.exp ((handProc v F U).latentVal σ (28 - ds.length) ds))
          '' BeliefProc.Policies (BeliefProc.pin (handChoices K v) ds d) := by
    simp only [exp_latentVal_turn, handChoices_turn]
  rw [same] at best'
  exact best'.unique best

/-- The points of the fixed team `t` at the end of a line. -/
def teamPoints (K : Contract) (t : Team) (x : Deal × Z) (ds : List Domino) : ℚ :=
  ((PlayState.init x.1 K).replayFrom ds).score t

omit [Fintype Z] [DecidableEq Z] in
/-- PA-F02: turning "points of team `t`" gives "points of team `t + r`". -/
theorem turnUtil_teamPoints (K : Contract) (t : Team) (r : Seat) :
    turnUtil (Z := Z) (teamPoints K t) r
      = teamPoints (K.turn r) (t + r.team) := by
  funext x ds
  obtain ⟨y, rfl⟩ := (latentTurn Z r).surjective x
  simp only [turnUtil, Equiv.symm_apply_apply, teamPoints]
  change _ = (((PlayState.init (y.1.turn r) (K.turn r)).replayFrom ds).score
    (t + r.team) : ℚ)
  rw [PlayState.init_turn, PlayState.replayFrom_turn]
  simp [PlayState.turn]

/-- Team 0's points less team 1's: a utility with fixed team labels. -/
def margin (K : Contract) (x : Deal × Z) (ds : List Domino) : ℚ :=
  teamPoints K 0 x ds - teamPoints K 1 x ds

omit [Fintype Z] [DecidableEq Z] in
/-- PA-F02: turned by an odd number of seats, the margin changes sign. Turn
the seats and keep the utility, and each side plays for the other. -/
theorem margin_turn_odd (K : Contract) {r : Seat} (odd : r.team = 1) :
    turnUtil (Z := Z) (margin K) r = fun x ds => -margin (K.turn r) x ds := by
  funext x ds
  have h := fun t => congrFun (congrFun (turnUtil_teamPoints (Z := Z) K t r) x) ds
  have h0 := h 0
  have h1 := h 1
  rw [odd] at h0 h1
  change teamPoints K 0 _ ds - teamPoints K 1 _ ds = -(_ - _)
  change teamPoints K 0 _ ds = teamPoints (K.turn r) 1 x ds at h0
  change teamPoints K 1 _ ds = teamPoints (K.turn r) 0 x ds at h1
  rw [h0, h1]
  ring

omit [Fintype Z] [DecidableEq Z] in
/-- PA-F02: an even turn keeps the margin. -/
theorem margin_turn_even (K : Contract) {r : Seat} (even : r.team = 0) :
    turnUtil (Z := Z) (margin K) r = margin (K.turn r) := by
  funext x ds
  have h := fun t => congrFun (congrFun (turnUtil_teamPoints (Z := Z) K t r) x) ds
  simp only [even, add_zero] at h
  exact congrArg₂ (· - ·) (h 0) (h 1)

end Values

/-! ## PA-F03 — the bidder at seat zero -/

/-- PA-F03: the bidder of a finished auction. There is none while bids are
still to come, or after four passes. -/
def AuctionState.bidder (a : AuctionState) : Option Seat :=
  if a.Complete then a.result.map Prod.fst else none

theorem AuctionState.bidder_turn (a : AuctionState) (r : Seat) :
    (a.turn r).bidder = a.bidder.map (· + r) := by
  unfold bidder
  rw [result_turn]
  change (if a.Complete then _ else _) = _
  split_ifs
  · simp only [Option.map_map, Function.comp_def]
  · rfl

/-- PA-F03: no bidder exactly when the auction is unfinished or was passed
out. -/
theorem AuctionState.bidder_eq_none_iff (a : AuctionState) :
    a.bidder = none ↔ ¬ a.Complete ∨ ∀ b ∈ a.bids, b = .pass := by
  unfold bidder
  split_ifs with h <;> simp [h, result_eq_none_iff]

namespace DealLocalInfo

/-- PA-F03 (Math §12.6): the record turned by `-b` for the bidder `b`, which
then sits at zero. Undefined where there is no bidder. -/
def anchor (I : DealLocalInfo) : Option DealLocalInfo :=
  I.auction.bidder.map fun b => I.turn (-b)

/-- PA-F03: anchoring is undefined before a bidder exists. -/
theorem anchor_eq_none_iff (I : DealLocalInfo) :
    I.anchor = none
      ↔ ¬ I.auction.Complete ∨ ∀ b ∈ I.auction.bids, b = .pass := by
  rw [anchor, Option.map_eq_none_iff, AuctionState.bidder_eq_none_iff]

/-- PA-F03: what the anchored record says. The bidder is zero; the shaker and
the viewer keep their distance from it; hand, bids, declaration and plays are
untouched. Turning back by `b` restores the record. -/
theorem anchor_spec {I : DealLocalInfo} {b : Seat}
    (hb : I.auction.bidder = some b) :
    ∃ J, I.anchor = some J ∧ J.auction.bidder = some 0
      ∧ J.auction.shaker = I.auction.shaker - b ∧ J.viewer = I.viewer - b
      ∧ J.hand0 = I.hand0 ∧ J.auction.bids = I.auction.bids
      ∧ J.declaration = I.declaration ∧ J.plays = I.plays ∧ J.turn b = I := by
  refine ⟨I.turn (-b), by simp [anchor, hb], ?_, (sub_eq_add_neg _ _).symm,
    (sub_eq_add_neg _ _).symm, rfl, rfl, rfl, rfl, by simp [turn_turn]⟩
  change (I.auction.turn (-b)).bidder = _
  simp [AuctionState.bidder_turn, hb]

/-- PA-F03: the seat labels are a gauge. All four turned records have the
same anchored record. -/
theorem anchor_turn (I : DealLocalInfo) (r : Seat) :
    (I.turn r).anchor = I.anchor := by
  unfold anchor
  change (I.auction.turn r).bidder.map _ = _
  rw [AuctionState.bidder_turn, Option.map_map]
  refine congrArg (fun f => Option.map f _) (funext fun b => ?_)
  simp [turn_turn]

/-- PA-F03: the gauge is exact. Two records with a bidder have the same
anchored record exactly when one is a turn of the other. -/
theorem anchor_eq_iff {I J : DealLocalInfo} (hI : I.anchor ≠ none) :
    I.anchor = J.anchor ↔ ∃ r, J = I.turn r := by
  constructor
  · intro h
    obtain ⟨M, hM⟩ := Option.ne_none_iff_exists'.mp hI
    have back : ∀ {L : DealLocalInfo}, L.anchor = some M →
        ∃ b, L = M.turn b := by
      intro L hL
      obtain ⟨b, -, rfl⟩ := Option.map_eq_some_iff.mp hL
      exact ⟨b, by simp [turn_turn]⟩
    obtain ⟨b, rfl⟩ := back hM
    obtain ⟨c, rfl⟩ := back (h ▸ hM)
    exact ⟨-b + c, by simp [turn_turn]⟩
  · rintro ⟨r, rfl⟩
    exact (I.anchor_turn r).symm

end DealLocalInfo

/-- PA-F03: only one turn seats the bidder at zero. -/
theorem Contract.turn_bidder_eq_zero_iff (K : Contract) (r : Seat) :
    (K.turn r).bidder = 0 ↔ r = -K.bidder := by
  rw [eq_neg_iff_add_eq_zero, add_comm]
  rfl

namespace PlayState

/-- PA-F03: the play state with the bidder at seat zero. A play state has a
contract, so it always has a bidder. -/
def anchor (X : PlayState) : PlayState := X.turn (-X.contract.bidder)

theorem anchor_bidder (X : PlayState) : X.anchor.contract.bidder = 0 :=
  add_neg_cancel X.contract.bidder

theorem anchor_turn (X : PlayState) (r : Seat) :
    (X.turn r).anchor = X.anchor := by
  unfold anchor
  rw [turn_turn]
  exact congrArg X.turn (by simp [turn, Contract.turn])

/-- PA-F03: two states have the same anchored state exactly when one is a
turn of the other. -/
theorem anchor_eq_iff {X Y : PlayState} :
    X.anchor = Y.anchor ↔ ∃ r, Y = X.turn r := by
  constructor
  · intro h
    refine ⟨-X.contract.bidder + Y.contract.bidder, ?_⟩
    rw [← turn_turn]
    change Y = X.anchor.turn _
    rw [h, anchor, turn_turn, neg_add_cancel, turn_zero]
  · rintro ⟨r, rfl⟩
    exact (X.anchor_turn r).symm

/-- PA-F03: play can be carried out on the anchored state. -/
theorem anchor_step (X : PlayState) (d : Domino) :
    (X.step d).anchor = X.anchor.step d := by
  unfold anchor
  rw [step_turn, step_contract]

/-- PA-F03: the anchored state has the same legal lines, and the hand settles
the same way for the declarers. -/
theorem anchor_play (X : PlayState) (ds : List Domino) :
    (X.anchor.LegalFrom ds ↔ X.LegalFrom ds)
      ∧ X.anchor.replayFrom ds = (X.replayFrom ds).anchor := by
  refine ⟨X.legalFrom_turn _ ds, ?_⟩
  induction ds generalizing X with
  | nil => rfl
  | cons d ds ih => rw [replayFrom_cons, replayFrom_cons, ← anchor_step, ih]

/-- PA-F03: after anchoring, the declaring team is team 0. -/
theorem anchor_score (X : PlayState) :
    X.anchor.score 0 = X.score X.contract.bidder.team
      ∧ X.anchor.score 1 = X.score X.contract.bidder.team.other := by
  have h : ∀ b : Seat, 0 - (-b).team = b.team
      ∧ 1 - (-b).team = b.team.other := by decide
  exact ⟨congrArg X.score (h _).1, congrArg X.score (h _).2⟩

end PlayState

section AnchorValues

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

/-- PA-F03 (Math §12.6): value and action values may be computed with the
bidder at seat zero, when viewer, field, utility and belief move too. -/
theorem anchor_values (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) :
    (K.turn (-K.bidder)).bidder = 0
      ∧ handVal (v.turn (-K.bidder)) (F.turn (-K.bidder))
          (turnUtil U (-K.bidder)) ds (β.relabel (latentTurn Z (-K.bidder)))
        = handVal v F U ds β
      ∧ ∀ d, handQ (v.turn (-K.bidder)) (F.turn (-K.bidder))
          (turnUtil U (-K.bidder)) ds (β.relabel (latentTurn Z (-K.bidder))) d
        = handQ v F U ds β d :=
  ⟨(K.turn_bidder_eq_zero_iff _).mpr rfl, handVal_turn v F U ds β _,
    handQ_turn v F U ds β _⟩

end AnchorValues

/-! ## PA-F04 — reflection is not a symmetry -/

/-- PA-F04 (Math §12.7): the reflection reverses the clockwise order. -/
theorem Seat.reflect_next : ∀ s : Seat,
    -s.next = -s - 1 ∧ -s.next ≠ (-s).next := by decide

/-- PA-F04: the seat maps that keep the clockwise order are the four turns.
No reflection is among them. -/
theorem Seat.commutes_next_iff (f : Seat → Seat) :
    (∀ s, f s.next = (f s).next) ↔ ∃ r, ∀ s, f s = s + r := by
  constructor
  · intro h
    have h0 := h 0
    have h1 := h 1
    have h2 := h 2
    change f 1 = f 0 + 1 at h0
    change f 2 = f 1 + 1 at h1
    change f 3 = f 2 + 1 at h2
    refine ⟨f 0, fun s => ?_⟩
    fin_cases s
    · exact (zero_add _).symm
    · exact h0.trans (add_comm _ _)
    · change f 2 = 2 + f 0
      rw [h1, h0, add_assoc, add_comm]
      rfl
    · change f 3 = 3 + f 0
      rw [h2, h1, h0, add_assoc, add_assoc, add_comm]
      rfl
  · rintro ⟨r, h⟩ s
    rw [h, h, Seat.next_turn]

/-- PA-F04: the play state seen in a mirror, every seat `s` moved to `-s`.
The teams stay, since `s` and `-s` have the same parity. -/
def PlayState.reflect (X : PlayState) : PlayState where
  hands s := X.hands (-s)
  leader := -X.leader
  trick := X.trick.map fun p => (-p.1, p.2)
  score := X.score
  contract := { X.contract with bidder := -X.contract.bidder }

theorem Seat.team_reflect : ∀ s : Seat, (-s).team = s.team := by decide

/-- The lead itself is mirrored correctly. The next play is where the two
tables part. -/
theorem PlayState.reflect_step_lead (X : PlayState) (lead : X.trick = [])
    (d : Domino) : (X.step d).reflect = X.reflect.step d := by
  have actor : X.actor = X.leader := by
    simp [PlayState.actor, lead, Seat.after]
  have actor' : X.reflect.actor = -X.leader := by
    simp [PlayState.actor, reflect, lead, Seat.after]
  have hands : (X.step d).reflect.hands = X.reflect.handsAfter d := by
    funext s
    change (X.step d).hands (-s) = _
    rw [step_hands]
    unfold handsAfter
    rw [actor, actor']
    change _ = Function.update (fun s => X.hands (-s)) (-X.leader)
      ((X.hands (- -X.leader)).erase d) s
    rw [neg_neg]
    by_cases h : s = -X.leader
    · subst h; simp
    · rw [Function.update_of_ne h,
        Function.update_of_ne fun e => h (by rw [← e, neg_neg])]
  have h : X.trick.length ≠ 3 := by simp [lead]
  have h' : X.reflect.trick.length ≠ 3 := by simp [reflect, lead]
  unfold step at hands ⊢
  rw [if_neg h] at hands ⊢
  rw [if_neg h']
  simp only [reflect] at hands
  simp only [reflect, hands, actor, lead]
  simp [PlayState.actor, Seat.after]

/-- PA-F04 (Math §12.7, constructed counterexample): lead any tile in any
deal. The seat to reply is the leader's clockwise successor; the mirrored
table also waits for the leader's clockwise successor, which is the mirror
image of the seat on the other side. There is a legal reply, no legal reply
is legal at the mirrored table, and playing one does not commute with the
mirror. -/
theorem reflection_fails (ω : Deal) (K : Contract) {d : Domino}
    (hd : d ∈ (PlayState.init ω K).legalSet) :
    let X := (PlayState.init ω K).step d
    X.actor = K.bidder + 1 ∧ X.reflect.actor = -K.bidder + 1
      ∧ X.reflect.actor ≠ -X.actor
      ∧ X.legalSet.Nonempty
      ∧ ∀ e ∈ X.legalSet, e ∉ X.reflect.legalSet
        ∧ X.reflect.step e ≠ (X.step e).reflect := by
  intro X
  have trick : X.trick = [((PlayState.init ω K).actor, d)] :=
    PlayState.step_trick_incomplete _ d (by simp [PlayState.init])
  have leader : X.leader = K.bidder :=
    PlayState.step_leader_incomplete _ d (by simp [PlayState.init])
  have actor : X.actor = K.bidder + 1 := by
    simp [PlayState.actor, trick, leader, Seat.after]
  have actor' : X.reflect.actor = -K.bidder + 1 := by
    simp [PlayState.actor, PlayState.reflect, trick, leader, Seat.after]
  have apart : ∀ b : Seat, -b + 1 ≠ -(b + 1) := by decide
  have apart' : ∀ b : Seat, b + 1 ≠ -(-b + 1) := by decide
  have some : X.legalSet.Nonempty :=
    PlayState.legalSet_nonempty_of_lt (ω := ω) (K := K) (ds := [d])
      ⟨hd, trivial⟩ (by simp)
  have inv : X.Inv := PlayState.inv_step (PlayState.inv_init ω K) hd
  refine ⟨actor, actor', by rw [actor, actor']; exact apart _, some,
    fun e he => ⟨fun he' => ?_, fun same => ?_⟩⟩
  · have h := X.legalSet_subset he
    have h' : e ∈ X.hands (-X.reflect.actor) := X.reflect.legalSet_subset he'
    rw [actor] at h
    rw [actor'] at h'
    exact Finset.disjoint_left.mp (inv.disj _ _ (apart' _)) h h'
  · have h := congrArg PlayState.trick same
    have mirror : (X.step e).reflect.trick
        = (X.step e).trick.map fun p => (-p.1, p.2) := rfl
    rw [PlayState.step_trick_incomplete _ e (by simp [PlayState.reflect, trick]),
      mirror, PlayState.step_trick_incomplete _ e (by simp [trick])] at h
    simp only [List.map_append, PlayState.reflect, List.map_cons,
      List.map_nil] at h
    have h2 := List.append_cancel_left h
    simp only [List.cons.injEq, Prod.mk.injEq, and_true] at h2
    change X.reflect.actor = -X.actor at h2
    rw [actor, actor'] at h2
    exact apart _ h2

/-- PA-F04: the seats of Math §12.7. Seat 0 leads and seat 1 is next. The
mirror sends seat 1 to seat 3, but the mirrored table waits for seat 1. -/
theorem reflection_witness : ∃ (ω : Deal) (K : Contract) (d : Domino),
    (PlayState.init ω K).LegalFrom [d]
      ∧ (PlayState.init ω K).actor = 0
      ∧ ((PlayState.init ω K).step d).actor = 1
      ∧ -((PlayState.init ω K).step d).actor = 3
      ∧ ((PlayState.init ω K).step d).reflect.actor = 1 := by
  let ω := DoublesLead.deal 0
  let K : Contract := ⟨0, .point, 30, .notrump⟩
  obtain ⟨d, hd⟩ := PlayState.legalSet_nonempty_of_lt (ω := ω) (K := K)
    (ds := []) trivial (by simp)
  obtain ⟨actor, mirror, -⟩ := reflection_fails ω K hd
  exact ⟨ω, K, d, ⟨hd, trivial⟩, rfl, actor, by rw [actor]; rfl,
    mirror.trans (by decide : -(0 : Seat) + 1 = 1)⟩

end Texas42
