/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Witness
import Texas42.Information
import Texas42.Posterior

/-!
# Texas 42 — two boundaries read off the 90-world witness (PA-E11, PA-F07)

PA-E11 (Math §9.7, **HAND-07**): a domino has no context-free value. At one
public record, with one viewer hand, the lead `4-1` is worth `-22` in one
compatible deal and `22` in another. No function of the tile alone, nor of
the tile with everything the viewer sees in the play, gives both. The same
holds for expected values under the two auction beliefs.

PA-F07 (Math §11.5, **TEAM-01**): partners share a utility, not their hands.
A controller that sees both hands has a strictly finer record, and at the
endpoint of the witness it does strictly better with the same utility, the
same belief and the same play by everybody else. If the belief already fixes
what the extra observation shows, it is worth nothing.
-/

namespace Texas42

namespace Witness

/-- The complete deal of the `i`-th world. -/
def worldDeal (i : Fin 90) : Deal :=
  ⟨dealHands (wAt i), (deal_props i).1, (deal_props i).2⟩

theorem worldDeal_compatible (i : Fin 90) :
    v.Compatible theContract playList (worldDeal i) :=
  ⟨rfl, (replay_check i).1⟩

/-- The viewer is to lead, and its two tiles are its legal actions. -/
theorem endpoint_choice :
    Pend.actor = v.viewer ∧ v.legalSet Pend = {D 4 1, D 3 1} := by
  decide +kernel

/- Opening a hypothesis `d ∈ v.legalSet Pend` or `Q w d = q` would replay the
hand in the elaborator. The kernel evaluations are not affected. -/
attribute [local irreducible] ViewerCtx.legalSet Pend Q

/-! ## PA-E11 — no context-free domino value -/

private theorem exists_index {w : Finset Domino × Finset Domino}
    (hw : w ∈ worldPairs) : ∃ i, wAt i = w := by
  rw [← wAt_image] at hw
  simpa using hw

/-- PA-E11 (**HAND-07**, Math §9.7): one physical action at one public
record and one viewer hand, worth `-22` and `22` in two compatible deals. -/
theorem lead_values_opposite :
    D 4 1 ∈ v.legalSet Pend
      ∧ ∃ i j, v.Compatible theContract playList (worldDeal i)
        ∧ v.Compatible theContract playList (worldDeal j)
        ∧ Q (wAt i) (D 4 1) = -22 ∧ Q (wAt j) (D 4 1) = 22 := by
  obtain ⟨i, hi⟩ := exists_index
    (w := ({D 5 5, D 4 4}, {D 3 2, D 6 5})) (by decide +kernel)
  obtain ⟨j, hj⟩ := exists_index
    (w := ({D 5 5, D 6 5}, {D 3 2, D 4 4})) (by decide +kernel)
  refine ⟨by rw [endpoint_choice.2]; simp, i, j, worldDeal_compatible i,
    worldDeal_compatible j, ?_, ?_⟩
  · rw [hi]; exact anchor_values.2.1
  · rw [hj]; exact anchor_values.2.2.2

/-- PA-E11 (**HAND-07**, Math §9.7): no scalar `val d` is the exact value of
every legal action in every compatible world. -/
theorem no_contextfree_value :
    ¬ ∃ val : Domino → ℤ, ∀ i, ∀ d ∈ v.legalSet Pend, Q (wAt i) d = val d := by
  rintro ⟨val, h⟩
  obtain ⟨legal, i, j, -, -, hi, hj⟩ := lead_values_opposite
  have low := hi.symm.trans (h i (D 4 1) legal)
  have high := hj.symm.trans (h j (D 4 1) legal)
  exact absurd (low.trans high.symm) (by decide)

/-- PA-E11: adding the viewer's hand and the whole public play record (with
its contract) does not help. The value still depends on the hidden world. -/
theorem no_record_value :
    ¬ ∃ val : ViewerCtx → PubState → Domino → ℤ,
      ∀ i, ∀ d ∈ v.legalSet Pend, Q (wAt i) d = val v Pend d :=
  fun ⟨val, h⟩ => no_contextfree_value ⟨val v Pend, h⟩

/-- PA-E11 for beliefs: expected action values are no function of the tile
and the play record either. The two legal auctions of PA-E10 lead to the same
record and give `4-1` the values `10/7` and `-52/5`. -/
theorem no_record_expected_value :
    ¬ ∃ val : ViewerCtx → PubState → Domino → ℚ,
      (∀ d ∈ v.legalSet Pend,
        μA.exp (fun i => (Q (wAt i) d : ℚ)) = val v Pend d)
      ∧ ∀ d ∈ v.legalSet Pend,
        μB.exp (fun i => (Q (wAt i) d : ℚ)) = val v Pend d := by
  rintro ⟨val, hA, hB⟩
  have legal := lead_values_opposite.1
  have underA := expected_differentials.2.1.symm.trans (hA (D 4 1) legal)
  have underB := expected_differentials.2.2.2.symm.trans (hB (D 4 1) legal)
  exact absurd (underA.trans underB.symm) (by norm_num)

end Witness

/-! ## PA-F07 — the partnership information boundary -/

/-- The seat opposite (R-TEAM-01). -/
def Seat.partner (s : Seat) : Seat := s + 2

/-- PA-F07: partners are on one team, so any payoff to a team is shared. -/
theorem Seat.team_partner : ∀ s : Seat, s.partner.team = s.team := by decide

theorem Seat.partner_partner : ∀ s : Seat, s.partner.partner = s := by decide

/-- PA-F07: the perfect-recall record of seat `s` (PA-C01) in the deal `ω`
after an auction, a declaration and a line of play. -/
def Deal.info (ω : Deal) (s : Seat) (a : AuctionState) (δ : Declaration)
    (ds : List Domino) : DealLocalInfo := ⟨s, ω.hands s, a, δ, ds⟩

/-- PA-F07 (Math §11.5): the record of a controller that acts for seat `s`
and sees its partner's hand too. -/
def Deal.mergedInfo (ω : Deal) (s : Seat) (a : AuctionState) (δ : Declaration)
    (ds : List Domino) : DealLocalInfo × Finset Domino :=
  (ω.info s a δ ds, ω.hands s.partner)

/-- PA-F07 (Math §11.5): the controller separates two deals exactly when
the acting seat does or the partner's hand differs. -/
theorem mergedInfo_eq_iff {ω ω' : Deal} {s : Seat} {a : AuctionState}
    {δ : Declaration} {ds : List Domino} :
    ω.mergedInfo s a δ ds = ω'.mergedInfo s a δ ds
      ↔ ω.info s a δ ds = ω'.info s a δ ds
        ∧ ω.info s.partner a δ ds = ω'.info s.partner a δ ds := by
  simp [Deal.mergedInfo, Deal.info]

/-- PA-F07 (**TEAM-01**, Math §11.5): the refinement is strict in every deal
and for every seat. After any auction and declaration, before the first play,
some other deal looks the same to the seat and different to the controller. -/
theorem mergedInfo_strict (ω : Deal) (s : Seat) (a : AuctionState)
    (δ : Declaration) :
    ∃ ω' : Deal, ω'.info s a δ [] = ω.info s a δ []
      ∧ ω'.mergedInfo s a δ [] ≠ ω.mergedInfo s a δ [] := by
  let e : Equiv.Perm Seat := Equiv.swap (s + 1) s.partner
  have fixed : e s = s :=
    Equiv.swap_apply_of_ne_of_ne (by revert s; decide) (by revert s; decide)
  refine ⟨⟨fun t => ω.hands (e t), fun t => ω.card_hands _,
    fun t u h => ω.disjoint _ _ (e.injective.ne h)⟩, ?_, fun h => ?_⟩
  · simp only [Deal.info, fixed]
  · have hands : ω.hands (e s.partner) = ω.hands s.partner :=
      congrArg Prod.snd h
    rw [show e s.partner = s + 1 from Equiv.swap_apply_right _ _] at hands
    have apart := ω.disjoint (s + 1) s.partner
      ((by decide : ∀ t : Seat, t + 1 ≠ t.partner) s)
    rw [hands, disjoint_self, Finset.bot_eq_empty] at apart
    have := ω.card_hands s.partner
    rw [apart] at this
    simp at this

/-- PA-F07, the exception of Math §11.5: when the belief already fixes the
added observation `g`, a choice that uses it is matched by one that does
not. -/
theorem redundant_observation {L A X : Type} [Fintype L] [DecidableEq L]
    (β : FinPMF L) (Q : L → A → ℚ) (g : L → X) (x : X)
    (fixed : ∀ l, 0 < β.mass l → g l = x) (f : X → A) :
    β.exp (fun l => Q l (f (g l))) = β.exp (fun l => Q l (f x)) := by
  refine Finset.sum_congr rfl fun l _ => ?_
  rcases (β.nonneg l).eq_or_lt with zero | pos
  · rw [← zero, zero_mul, zero_mul]
  · simp only [fixed l pos]

namespace Witness

attribute [local irreducible] ViewerCtx.legalSet Pend Q

/-- The record of seat 3 at the endpoint, after the auction of history A. -/
def ownInfo (i : Fin 90) : DealLocalInfo :=
  (worldDeal i).info 3 ⟨3, histA⟩ .notrump playList

/-- The record of a controller that sees the hand of seat 1 as well. -/
def bothInfo (i : Fin 90) : DealLocalInfo × Finset Domino :=
  (worldDeal i).mergedInfo 3 ⟨3, histA⟩ .notrump playList

/-- Seat 3 cannot tell the 90 worlds apart. -/
theorem ownInfo_const (i j : Fin 90) : ownInfo i = ownInfo j := rfl

/-- A rule for the controller: lead `4-1` when the partner was dealt `4-4`,
and `3-1` otherwise. -/
def bothLead (I : DealLocalInfo × Finset Domino) : Domino :=
  if D 4 4 ∈ I.2 then D 4 1 else D 3 1

private theorem bothLead_eq : ∀ i, bothLead (bothInfo i)
    = if D 4 4 ∈ (wAt i).2 then D 4 1 else D 3 1 := by
  decide +kernel

private theorem moment_both :
    (∑ i : Fin 90, weightA (wAt i) * Q (wAt i) (bothLead (bothInfo i)))
      = 1440 := by
  have table : ∀ i, Q (wAt i) (bothLead (bothInfo i))
      = if D 4 4 ∈ (wAt i).2 then qTable41.get (Fin.cast (by decide) i)
        else qTable31.get (Fin.cast (by decide) i) := by
    intro i
    rw [bothLead_eq]
    split_ifs
    · exact Q41_table i
    · exact Q31_table i
  simp only [table]
  decide +kernel

/-- PA-F07: the controller's rule is worth `48/7` points. -/
theorem bothLead_value :
    μA.exp (fun i => (Q (wAt i) (bothLead (bothInfo i)) : ℚ)) = 48 / 7 := by
  rw [show μA.exp (fun i => (Q (wAt i) (bothLead (bothInfo i)) : ℚ))
      = ((∑ i, weightA (wAt i) * Q (wAt i) (bothLead (bothInfo i)) : ℤ) : ℚ)
        / ((∑ i, weightA (wAt i) : ℤ) : ℚ) from
    exp_weight_ratio _ 9 (by norm_num) _ _ _
      (fun i => lA_eq_weight (wAt i)) _,
    moment_both, sum_weightA]
  norm_num

/-- PA-F07 (**TEAM-01**, Math §11.5): shared utility does not merge partner
information, in Straight 42 itself. `Q` is the point differential of seat 3's
team, which is seat 1's team as well. Under the belief of history A every
legal lead rule on seat 3's own record is worth at most `10/7`. A legal rule
that also reads seat 1's hand is worth `48/7`, with the same utility, belief
and lowest-ID play by all seats after the lead. -/
theorem merged_controller_gains :
    Seat.team 1 = Seat.team 3
      ∧ (∀ i, bothLead (bothInfo i) ∈ v.legalSet Pend)
      ∧ ∀ f : DealLocalInfo → Domino,
        (∀ i, f (ownInfo i) ∈ v.legalSet Pend) →
        μA.exp (fun i => (Q (wAt i) (f (ownInfo i)) : ℚ)) ≤ 10 / 7
          ∧ μA.exp (fun i => (Q (wAt i) (f (ownInfo i)) : ℚ))
            < μA.exp (fun i => (Q (wAt i) (bothLead (bothInfo i)) : ℚ)) := by
  refine ⟨by decide, fun i => ?_, fun f legal => ?_⟩
  · rw [endpoint_choice.2, bothLead]
    split_ifs <;> simp
  · rw [bothLead_value]
    obtain ⟨d, hd⟩ : ∃ d, ∀ i, f (ownInfo i) = d :=
      ⟨f (ownInfo 0), fun i => congrArg f (ownInfo_const i 0)⟩
    have lead := legal 0
    rw [hd, endpoint_choice.2, Finset.mem_insert, Finset.mem_singleton] at lead
    simp only [hd]
    rcases lead with rfl | rfl
    · rw [expected_differentials.2.1]; norm_num
    · rw [expected_differentials.1]; norm_num

end Witness

end Texas42
