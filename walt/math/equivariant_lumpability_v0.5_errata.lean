import Texas42.Play

/-!
# Merging positions when the hands are hidden

Companion to `equivariant_lumpability_v0.5_errata.md`. Two things, both checked by the Lean kernel.

* **The repair.** If merged states look the same to the player, label for label, then every plan the
  player can follow has the same expected payoff from each of them (`expect_eq`), and a belief may be
  pushed through the merge (`expect_belief_eq`).
* **The counterexample.** Two deals that become each other when threes and fours are renamed (`mirror`),
  so a merge up to renaming calls them one position. The merged player takes both tricks
  (`merged_takes_both`). A real player leads the same tile in both deals, and averages one trick
  whichever tile that is (`every_lead_averages_one`).

The tier is its parent's, exploratory: a kernel-checked statement about these definitions.
It sits beside the errata, not under `lean/Texas42/`, because the freeze-56 source manifest closes that tree.
`walt/ci/check.sh` compiles it on every run. By hand, against an already built library, writing nothing:

    cd lean
    export LEAN_PATH=$PWD/.lake/build/lib/lean
    for p in .lake/packages/*; do LEAN_PATH=$LEAN_PATH:$PWD/$p/.lake/build/lib/lean; done
    lean ../walt/math/equivariant_lumpability_v0.5_errata.lean
-/

namespace Texas42.HiddenMerge

open Finset

/-! ## The repair -/

/-- What a player can follow: a play, then a way to carry on for each thing seen next. It is written in
labels the player can read, and nothing in it depends on the hidden state. -/
inductive Plan (A O : Type) : ℕ → Type
  | done : Plan A O 0
  | play {n : ℕ} (a : A) (next : O → Plan A O n) : Plan A O (n + 1)

section Repair

variable {X Y A O R : Type} [Fintype X] [Fintype O] [Fintype R] [DecidableEq Y]

/-- Expected payoff of a plan from the hidden state `x`. `K x a r o x'` is the chance that playing `a` at
`x` scores `r`, shows `o` and leads to `x'`. The payoff `u` may read the whole record of scores and sights,
and the final merged state. -/
def expect (K : X → A → R → O → X → ℚ) (d : X → Y) :
    {n : ℕ} → Plan A O n → (List (R × O) → Y → ℚ) → X → ℚ
  | _, .done, u, x => u [] (d x)
  | _, .play a next, u, x =>
      ∑ r, ∑ o, ∑ x', K x a r o x' * expect K d (next o) (fun h z => u ((r, o) :: h) z) x'

/-- Condition (ECL) of the parent with every label left alone: merged states give the same chance to the
same score, the same sight and the same merged successor. -/
def LumpsByLabel (K : X → A → R → O → X → ℚ) (d : X → Y) : Prop :=
  ∀ x y, d x = d y → ∀ a r o z,
    ∑ x' with d x' = z, K x a r o x' = ∑ x' with d x' = z, K y a r o x'

/-- Two weightings with the same total on every merged class have the same sum against anything that is
constant on the classes. -/
theorem sum_eq_of_class_totals (d : X → Y) (p q g : X → ℚ)
    (hg : ∀ x y, d x = d y → g x = g y)
    (h : ∀ z, ∑ x with d x = z, p x = ∑ x with d x = z, q x) :
    ∑ x, p x * g x = ∑ x, q x * g x := by
  have split (f : X → ℚ) :
      ∑ x, f x * g x = ∑ z ∈ univ.image d, ∑ x with d x = z, f x * g x :=
    (sum_fiberwise_of_maps_to (fun x _ => mem_image_of_mem d (mem_univ x)) _).symm
  rw [split p, split q]
  refine sum_congr rfl fun z hz => ?_
  obtain ⟨x₀, -, rfl⟩ := mem_image.mp hz
  have pull (f : X → ℚ) :
      ∑ x with d x = d x₀, f x * g x = (∑ x with d x = d x₀, f x) * g x₀ := by
    rw [sum_mul]
    exact sum_congr rfl fun x hx => by rw [hg x x₀ (mem_filter.mp hx).2]
  rw [pull p, pull q, h]

/-- **The repaired theorem.** If the merge leaves the player's labels alone, merged states give every plan
the same expected payoff, whatever the payoff reads from the record and the final merged state. Taking
indicator payoffs, the joint law of record, score and final merged state is the same. -/
theorem expect_eq {K : X → A → R → O → X → ℚ} {d : X → Y} (hK : LumpsByLabel K d) :
    ∀ {n : ℕ} (π : Plan A O n) (u : List (R × O) → Y → ℚ) (x y : X),
      d x = d y → expect K d π u x = expect K d π u y
  | _, .done, u, x, y, h => by simp only [expect, h]
  | _, .play a next, u, x, y, h => by
      simp only [expect]
      refine sum_congr rfl fun r _ => sum_congr rfl fun o _ => ?_
      exact sum_eq_of_class_totals d _ _ _
        (fun x' y' h' => expect_eq hK (next o) _ x' y' h') (hK x y h a r o)

/-- So a belief may be pushed through the merge: beliefs with the same merged weights give every plan the
same value, and therefore the same best value over any set of plans. -/
theorem expect_belief_eq {K : X → A → R → O → X → ℚ} {d : X → Y} (hK : LumpsByLabel K d)
    {n : ℕ} (π : Plan A O n) (u : List (R × O) → Y → ℚ) (β γ : X → ℚ)
    (h : ∀ z, ∑ x with d x = z, β x = ∑ x with d x = z, γ x) :
    ∑ x, β x * expect K d π u x = ∑ x, γ x * expect K d π u x :=
  sum_eq_of_class_totals d β γ _ (expect_eq hK π u) h

end Repair

/-! ## The counterexample

Sixes are trump and all seven have been played. Two tricks are left. Seat 0 leads, holding 3-0 and 4-0.
Seat 2 is the partner. One of seats 1 and 2 holds the double three and the other the double four, and
seat 0 does not know which. No tile left carries count, so a point is a trick. -/

/-- Domino literal. -/
def D (h l : ℕ) (hh : h < 7 := by decide) (hl : l < 7 := by decide) (hle : l ≤ h := by decide) :
    Domino := ⟨⟨h, hh⟩, ⟨l, hl⟩, hle⟩

/-- The position, given the double in seat 1's hand and the double in partner's. -/
def position (next partner : Domino) : PlayState where
  hands s :=
    if s = 0 then {D 3 0, D 4 0} else if s = 1 then {next, D 1 1}
    else if s = 2 then {partner, D 2 2} else {D 1 0, D 2 1}
  leader := 0
  trick := []
  score _ := 0
  contract := ⟨0, .point, 30, .pip 6⟩

/-- Partner holds the double three. -/
def partnerHasThree : PlayState := position (D 4 4) (D 3 3)

/-- Partner holds the double four. -/
def partnerHasFour : PlayState := position (D 3 3) (D 4 4)

/-- Rename threes to fours and fours to threes. -/
def renamed (d : Domino) : Domino := .ofPips (swap d.high) (swap d.low)
where swap (p : Pip) : Pip := if p = 3 then 4 else if p = 4 then 3 else p

/-- For the next `n` plays, `Y` is `X` with threes and fours renamed, whatever is played: the same seat is
to play, its legal plays are the renamed ones, and matching plays bring the same score. -/
def Mirror : ℕ → PlayState → PlayState → Prop
  | 0, X, Y => X.score 0 = Y.score 0 ∧ X.score 1 = Y.score 1
  | n + 1, X, Y =>
      X.actor = Y.actor ∧ X.score 0 = Y.score 0 ∧ X.score 1 = Y.score 1 ∧
      X.legalSet.image renamed = Y.legalSet ∧ (X.legalSet.image renamed).card = X.legalSet.card ∧
      ∀ d ∈ X.legalSet, Mirror n (X.step d) (Y.step (renamed d))

instance Mirror.decide : ∀ n X Y, Decidable (Mirror n X Y)
  | 0, _, _ => inferInstanceAs (Decidable (_ ∧ _))
  | n + 1, X, Y =>
      have := fun d => Mirror.decide n (X.step d) (Y.step (renamed d))
      inferInstanceAs (Decidable (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _))

/-- Whatever anyone plays for the next `n` plays, seats 0 and 2 finish with exactly `k` tricks. -/
def Always (k : ℕ) : ℕ → PlayState → Prop
  | 0, X => X.gamma = 0 ∧ X.score 0 = k
  | n + 1, X => X.legalSet.Nonempty ∧ ∀ d ∈ X.legalSet, Always k n (X.step d)

instance Always.decide (k : ℕ) : ∀ n X, Decidable (Always k n X)
  | 0, _ => inferInstanceAs (Decidable (_ ∧ _))
  | n + 1, X =>
      have := fun d => Always.decide k n (X.step d)
      inferInstanceAs (Decidable (_ ∧ _))

/-- Seat 0 sees the same thing in both deals: its hand, its legal leads, and the tiles it cannot place. -/
theorem same_view :
    partnerHasThree.hands 0 = partnerHasFour.hands 0 ∧
    partnerHasThree.legalSet = partnerHasFour.legalSet ∧
    univ.biUnion partnerHasThree.hands = univ.biUnion partnerHasFour.hands := by
  decide +kernel

/-- Renaming threes and fours carries one deal into the other for all eight plays that are left. Every
condition the parent asks of a merge holds, with that renaming as its transport. -/
theorem mirror : Mirror 8 partnerHasThree partnerHasFour := by decide +kernel

/-- One merged play, "lead the suit whose double partner holds", is 3-0 in the first deal and its renaming,
4-0, in the second. It takes both tricks in both deals, whatever the others do. -/
theorem merged_takes_both :
    renamed (D 3 0) = D 4 0 ∧
    Always 2 7 (partnerHasThree.step (D 3 0)) ∧
    Always 2 7 (partnerHasFour.step (renamed (D 3 0))) := by
  decide +kernel

/-- The wrong suit takes nothing, whatever the others do. -/
theorem wrong_suit_takes_none :
    Always 0 7 (partnerHasThree.step (D 4 0)) ∧ Always 0 7 (partnerHasFour.step (D 3 0)) := by
  decide +kernel

/-- The checks can fail: a wrong count is refused, and so is a deal that is not the renamed one. -/
theorem checks_can_fail :
    ¬ Always 1 7 (partnerHasThree.step (D 3 0)) ∧ ¬ Mirror 8 partnerHasThree partnerHasThree := by
  decide +kernel

/-- A player who cannot see the hands leads the same tile in both deals. Whichever it is, the two deals
together bring two tricks, so at even odds it averages one. -/
theorem every_lead_averages_one : ∀ d ∈ partnerHasThree.legalSet,
    ∃ a b, Always a 7 (partnerHasThree.step d) ∧ Always b 7 (partnerHasFour.step d) ∧ a + b = 2 := by
  intro d hd
  have two : d = D 3 0 ∨ d = D 4 0 := by
    have : partnerHasThree.legalSet = {D 3 0, D 4 0} := by decide +kernel
    simpa [this] using hd
  rcases two with rfl | rfl
  · exact ⟨2, 0, merged_takes_both.2.1, wrong_suit_takes_none.2, rfl⟩
  · exact ⟨0, 2, wrong_suit_takes_none.1, merged_takes_both.1 ▸ merged_takes_both.2.2, rfl⟩

end Texas42.HiddenMerge

/-! ## Axiom audit

The file fails to compile if a proof ever rests on anything beyond Lean's three standard axioms. -/

/-- info: 'Texas42.HiddenMerge.expect_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.expect_eq

/-- info: 'Texas42.HiddenMerge.expect_belief_eq' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.expect_belief_eq

/-- info: 'Texas42.HiddenMerge.same_view' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.same_view

/-- info: 'Texas42.HiddenMerge.mirror' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.mirror

/-- info: 'Texas42.HiddenMerge.merged_takes_both' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.merged_takes_both

/-- info: 'Texas42.HiddenMerge.wrong_suit_takes_none' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.wrong_suit_takes_none

/-- info: 'Texas42.HiddenMerge.checks_can_fail' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.checks_can_fail

/-- info: 'Texas42.HiddenMerge.every_lead_averages_one' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in #print axioms Texas42.HiddenMerge.every_lead_averages_one
