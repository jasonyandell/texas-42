/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.BestResponse
import Texas42.ThresholdReversal

/-!
# Texas 42 — two worlds are enough, and one is not

The 90-world witness (PA-E10, `Witness.lean`) shows two legal auctions with one
winning bid, after which the same tricks leave the same possible worlds, but
opposite choices are best. Ninety is not the least number of worlds.

* `two_le_ncard_of_reversal`: at any record, if two beliefs on its worlds order
  two choices oppositely (for a fixed payoff of each choice in each world), the
  record has at least two worlds.
* `TwoWorld.two_world_witness`: two are enough. It is seat 3's last play of the
  sixth trick. Seat 0 must hold `6-4`; seats 1 and 2 hold `1-0` and `4-1`, one
  each. After either choice every play is forced, so the reversal holds against
  **every** field, even one that knows the auction, and for every utility of the
  final points that prefers 34 to 18.

The auction likelihoods `lA`, `lB` are a fixed model of the bidding, as in Math
§10.4: a seat able to bid `P(30)` does so with chance `2/3` if it was dealt the
key tile, here `1-0`, and `1/3` if not.
-/

namespace Texas42

set_option maxRecDepth 1000000

/-! ## One world is not enough -/

/-- Strictly opposite orders of two payoffs under two beliefs need at least two
points of positive mass in all. -/
theorem FinPMF.exists_ne_of_reversal {α : Type} [Fintype α] [DecidableEq α]
    {μ ν : FinPMF α} {f g : α → ℚ}
    (left : μ.exp f < μ.exp g) (right : ν.exp g < ν.exp f) :
    ∃ a b, a ≠ b ∧ 0 < μ.mass a ∧ 0 < ν.mass b := by
  obtain ⟨a, -, ha⟩ := Finset.exists_lt_of_sum_lt left
  obtain ⟨b, -, hb⟩ := Finset.exists_lt_of_sum_lt right
  have pa : 0 < μ.mass a := (μ.nonneg a).lt_of_ne fun h => by simp [← h] at ha
  have pb : 0 < ν.mass b := (ν.nonneg b).lt_of_ne fun h => by simp [← h] at hb
  refine ⟨a, b, ?_, pa, pb⟩
  rintro rfl
  exact lt_asymm (lt_of_mul_lt_mul_left ha pa.le) (lt_of_mul_lt_mul_left hb pb.le)

/-- At any public record, two beliefs on the worlds that order two choices
strictly oppositely need at least two worlds. `f` and `g` are the payoffs of the
two choices in each world, the same under both beliefs. -/
theorem two_le_ncard_of_reversal (v : ViewerCtx) (P : PubState)
    {μ ν : FinPMF (Seat → Finset Domino)}
    (hμ : ∀ A, 0 < μ.mass A → v.IsWorld P A)
    (hν : ∀ A, 0 < ν.mass A → v.IsWorld P A)
    {f g : (Seat → Finset Domino) → ℚ}
    (left : μ.exp f < μ.exp g) (right : ν.exp g < ν.exp f) :
    2 ≤ {A | v.IsWorld P A}.ncard := by
  obtain ⟨A, B, ne, hA, hB⟩ := FinPMF.exists_ne_of_reversal left right
  rw [← Set.ncard_pair ne]
  refine Set.ncard_le_ncard ?_ (Set.toFinite _)
  rintro C (rfl | rfl)
  exacts [hμ _ hA, hν _ hB]

/-- A mean depends only on the values at points of positive mass. -/
theorem FinPMF.exp_congr_pos {α : Type} [Fintype α] [DecidableEq α] (p : FinPMF α)
    {f g : α → ℚ} (h : ∀ a, 0 < p.mass a → f a = g a) : p.exp f = p.exp g := by
  refine Finset.sum_congr rfl fun a _ => ?_
  rcases (p.nonneg a).eq_or_lt with zero | pos
  · rw [← zero, zero_mul, zero_mul]
  · rw [h a pos]

/-- The image of a point of positive mass has positive mass. -/
theorem FinPMF.map_pos {α β : Type} [Fintype α] [DecidableEq α] [Fintype β]
    [DecidableEq β] (p : FinPMF α) (f : α → β) {a : α} (pos : 0 < p.mass a) :
    0 < (p.map f).mass (f a) :=
  pos.trans_le (Finset.single_le_sum (f := p.mass) (fun b _ => p.nonneg b)
    (Finset.mem_filter.mpr ⟨Finset.mem_univ a, rfl⟩))

/-- The mean of a function of the image. -/
theorem FinPMF.exp_map {α β : Type} [Fintype α] [DecidableEq α] [Fintype β]
    [DecidableEq β] (p : FinPMF α) (f : α → β) (g : β → ℚ) :
    (p.map f).exp g = p.exp fun a => g (f a) := by
  simp only [FinPMF.exp, FinPMF.map, Finset.sum_mul]
  rw [← Finset.sum_fiberwise Finset.univ f]
  refine Finset.sum_congr rfl fun b _ => Finset.sum_congr rfl fun a ha => ?_
  rw [(Finset.mem_filter.mp ha).2]

/-! ## Forced lines -/

/-- From `X` the plays `ds` are forced, one legal tile each time, and end the
hand. -/
def PlayState.Forced : List Domino → PlayState → Prop
  | [], X => X.Terminal
  | d :: ds, X => X.legalSet = {d} ∧ Forced ds (X.step d)

instance PlayState.decidableForced : ∀ (ds : List Domino) (X : PlayState),
    Decidable (PlayState.Forced ds X)
  | [], X => inferInstanceAs (Decidable (X.gamma = 0 ∧ X.trick = []))
  | d :: ds, X =>
      have := decidableForced ds (X.step d)
      inferInstanceAs (Decidable (X.legalSet = {d} ∧ Forced ds (X.step d)))

/-- A finished hand has no legal play. -/
theorem PlayState.Terminal.legalSet_eq {X : PlayState} (h : X.Terminal) :
    X.legalSet = ∅ := by
  have none : (X.hands X.actor).card = 0 :=
    Finset.sum_eq_zero_iff.mp h.1 _ (Finset.mem_univ _)
  exact Finset.subset_empty.mp
    (Finset.card_eq_zero.mp none ▸ X.legalSet_subset)

/-- The only legal way to finish a forced line is the line itself. -/
theorem PlayState.Forced.unique {ds : List Domino} : ∀ {X : PlayState},
    Forced ds X → ∀ {rest : List Domino}, X.LegalFrom rest →
      (X.replayFrom rest).Terminal → rest = ds := by
  induction ds with
  | nil =>
      intro X hX rest legal _
      cases rest with
      | nil => rfl
      | cons d rest =>
          have := legal.1
          rw [PlayState.Terminal.legalSet_eq hX] at this
          exact absurd this (Finset.notMem_empty d)
  | cons d ds ih =>
      intro X hX rest legal last
      cases rest with
      | nil =>
          have := hX.1
          rw [PlayState.Terminal.legalSet_eq (X := X) last] at this
          exact absurd this.symm (Finset.singleton_ne_empty d)
      | cons e rest =>
          obtain rfl : e = d := Finset.mem_singleton.mp (hX.1 ▸ legal.1)
          rw [ih hX.2 legal.2 last]

/-- The contracting team's points at the end of `line`. -/
def finalPoints (K : Contract) (ω : Deal) (line : List Domino) : ℕ :=
  ((PlayState.init ω K).replayFrom line).score K.bidder.team

/-- If every play after `ds ++ [d]` is forced along `rest`, then choosing `d` at
`ds` is worth the utility of that one line, whatever the field, its state, and
the viewer's policy elsewhere. -/
theorem latentVal_of_forced {K : Contract} {Z : Type} [Fintype Z] [DecidableEq Z]
    {v : ViewerCtx} (F : PlayField K Z) (u : ℕ → ℚ) {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices K v)) {ω : Deal} (z : Z)
    {ds rest : List Domino} {d : Domino} (turn : (PubState.replay K ds).actor = v.viewer)
    (choice : ρ ds = d) (hω : v.Compatible K (ds ++ [d]) ω) (n : ℕ)
    (hn : ds.length + 1 + n = 28)
    (forced : PlayState.Forced rest ((PlayState.init ω K).replayFrom (ds ++ [d]))) :
    (handProc v F fun x line => u (finalPoints K x.1 line)).latentVal ρ (n + 1) ds (ω, z)
      = u (finalPoints K ω (ds ++ [d] ++ rest)) := by
  have const : ∀ (c : ℚ) (n : ℕ) (ds : List Domino) (x : Deal × Z),
      (handProc v F fun _ _ => c).latentVal ρ n ds x = c := by
    intro c n
    induction n with
    | zero => intro ds x; rfl
    | succ n ih =>
        intro ds x
        change ∑ y : Domino × (Deal × Z),
          ((handProc v F fun _ _ => c).kernel ds (ρ ds) x).mass y
            * (0 + (handProc v F fun _ _ => c).latentVal ρ n (ds ++ [y.1]) y.2) = c
        simp only [ih, zero_add]
        rw [← Finset.sum_mul, FinPMF.total, one_mul]
  have after : (handProc v F fun x line => u (finalPoints K x.1 line)).latentVal ρ n
      (ds ++ [d]) (ω, z) = u (finalPoints K ω (ds ++ [d] ++ rest)) := by
    rw [handProc_latentVal_congr v F
      (U' := fun _ _ => u (finalPoints K ω (ds ++ [d] ++ rest))) hρ n (ds ++ [d]) hω
      (by simp; omega), const]
    rintro line ⟨tail, rfl⟩ legal last
    rw [PlayState.legalFrom_append] at legal
    rw [PlayState.replayFrom_append] at last
    rw [forced.unique legal.2 last]
  change ∑ y : Domino × (Deal × Z),
    ((if (PubState.replay K ds).actor = v.viewer then FinPMF.pure (ρ ds)
      else F.law z ⟨(PubState.replay K ds).actor,
        ω.hands (PubState.replay K ds).actor⟩ ds).map fun e => (e, (ω, z))).mass y
      * (0 + (handProc v F fun x line => u (finalPoints K x.1 line)).latentVal ρ n
          (ds ++ [y.1]) y.2) = _
  rw [if_pos turn, choice]
  have mean := FinPMF.exp_map (FinPMF.pure d) (fun e => (e, ((ω, z) : Deal × Z)))
    fun y => 0 + (handProc v F fun x line => u (finalPoints K x.1 line)).latentVal ρ n
      (ds ++ [y.1]) y.2
  refine mean.trans ?_
  simp [FinPMF.exp, FinPMF.pure, after]

namespace TwoWorld

open Witness (D theContract cfg encodeState seat_cases)

/-! ## The deal and the record -/

/-- The 23 plays: five tricks and three plays of the sixth. -/
def line : List Domino :=
  [D 5 4, D 5 3, D 6 2, D 5 0,
   D 6 1, D 6 3, D 6 6, D 5 5,
   D 2 0, D 2 1, D 3 2, D 2 2,
   D 6 5, D 4 2, D 0 0, D 4 0,
   D 6 0, D 1 1, D 3 0, D 3 3,
   D 3 1, D 4 3, D 5 2]

/-- The tiles each seat has played. -/
def played (s : Seat) : Finset Domino :=
  if s = 0 then {D 5 3, D 6 3, D 2 2, D 6 5, D 6 0, D 3 1}
  else if s = 1 then {D 6 2, D 6 6, D 2 0, D 4 2, D 1 1, D 4 3}
  else if s = 2 then {D 5 0, D 5 5, D 2 1, D 0 0, D 3 0, D 5 2}
  else {D 5 4, D 6 1, D 3 2, D 4 0, D 3 3}

/-- Seat 3's two remaining tiles. -/
def viewerHand : Finset Domino := {D 4 4, D 5 1}

/-- The hidden hands: `1-0` is with seat 1 in world 0, with seat 2 in world 1. -/
def world (i : Fin 2) : Seat → Finset Domino := fun s =>
  if s = 0 then {D 6 4}
  else if s = 1 then (if i = 0 then {D 1 0} else {D 4 1})
  else if s = 2 then (if i = 0 then {D 4 1} else {D 1 0})
  else ∅

/-- The dealt hands of a world. -/
def dealHands (i : Fin 2) : Seat → Finset Domino := fun s =>
  played s ∪ if s = 3 then viewerHand else world i s

theorem deal_props : ∀ i : Fin 2,
    (∀ s : Seat, (dealHands i s).card = 7)
      ∧ ∀ s t : Seat, s ≠ t → Disjoint (dealHands i s) (dealHands i t) := by
  decide +kernel

/-- The complete deal of a world. -/
def deal (i : Fin 2) : Deal := ⟨dealHands i, (deal_props i).1, (deal_props i).2⟩

theorem deal_injective : Function.Injective deal := by
  intro i j h
  have hands : dealHands i 1 = dealHands j 1 := congrArg (fun ω => ω.hands 1) h
  revert i j
  decide +kernel

/-- Seat 3 and the hand it was dealt. -/
def v : ViewerCtx := ⟨3, played 3 ∪ viewerHand⟩

/-- The public record after the 23 plays. -/
def Pend : PubState := PubState.replay theContract line

/-- Seat 3 is to play, and both its tiles are legal. -/
theorem choice : Pend.actor = v.viewer ∧ v.legalSet Pend = {D 4 4, D 5 1} := by
  decide +kernel

private theorem length : line.length + 1 + 4 = 28 := by decide

private theorem turn : (PubState.replay theContract line).actor = v.viewer := choice.1

private theorem legal_line :
    v.legalSet (PubState.replay theContract line) = {D 4 4, D 5 1} := choice.2

/-! ## The two worlds -/

private theorem pool_eq : v.pool Pend = {D 6 4, D 4 1, D 1 0} := by decide +kernel

private theorem cells : ∀ s : Seat, s ≠ 3 → ViewerCtx.capacity Pend s = 1
    ∧ v.allowed Pend s = if s = 0 then {D 6 4, D 4 1, D 1 0} else {D 4 1, D 1 0} := by
  decide +kernel

/- Opening a hypothesis about `Pend` would replay the record in the elaborator.
The kernel evaluations are not affected. -/
attribute [local irreducible] Pend ViewerCtx.allowed ViewerCtx.capacity ViewerCtx.pool
  ViewerCtx.legalSet

/-- The worlds of the record are exactly these two. The voids of seats 1 and 2 in
sixes leave `6-4` to seat 0. -/
theorem isWorld_iff (A : Seat → Finset Domino) :
    v.IsWorld Pend A ↔ ∃ i, A = world i := by
  have table : ∀ a ∈ ({D 6 4, D 4 1, D 1 0} : Finset Domino),
      ∀ b ∈ ({D 4 1, D 1 0} : Finset Domino),
      ∀ c ∈ ({D 4 1, D 1 0} : Finset Domino), a ≠ b → a ≠ c → b ≠ c →
      ∃ i, {a} = world i 0 ∧ {b} = world i 1 ∧ {c} = world i 2 := by
    decide +kernel
  constructor
  · rintro ⟨h3, cell, disj, -⟩
    have one : ∀ s : Seat, s ≠ 3 → ∃ d ∈ v.allowed Pend s, A s = {d} := by
      intro s hs
      obtain ⟨sub, card⟩ := cell s hs
      rw [(cells s hs).1] at card
      obtain ⟨d, hd⟩ := Finset.card_eq_one.mp card
      exact ⟨d, sub (hd ▸ Finset.mem_singleton_self d), hd⟩
    obtain ⟨a, ha, h0⟩ := one 0 (by decide)
    obtain ⟨b, hb, h1⟩ := one 1 (by decide)
    obtain ⟨c, hc, h2⟩ := one 2 (by decide)
    rw [(cells 0 (by decide)).2, if_pos rfl] at ha
    rw [(cells 1 (by decide)).2, if_neg (by decide)] at hb
    rw [(cells 2 (by decide)).2, if_neg (by decide)] at hc
    have ab := disj 0 1 (by decide)
    have ac := disj 0 2 (by decide)
    have bc := disj 1 2 (by decide)
    rw [h0, h1, Finset.disjoint_singleton] at ab
    rw [h0, h2, Finset.disjoint_singleton] at ac
    rw [h1, h2, Finset.disjoint_singleton] at bc
    obtain ⟨i, w0, w1, w2⟩ := table a ha b hb c hc ab ac bc
    refine ⟨i, funext fun s => ?_⟩
    rcases seat_cases s with rfl | rfl | rfl | rfl
    exacts [h0.trans w0, h1.trans w1, h2.trans w2, h3]
  · rintro ⟨i, rfl⟩
    have facts : ∀ i : Fin 2, world i 3 = ∅
        ∧ (∀ s : Seat, s ≠ 3 → (world i s).card = 1 ∧ world i s
            ⊆ if s = 0 then {D 6 4, D 4 1, D 1 0} else {D 4 1, D 1 0})
        ∧ (∀ s t : Seat, s ≠ t → Disjoint (world i s) (world i t))
        ∧ Finset.univ.biUnion (world i) = {D 6 4, D 4 1, D 1 0} := by
      decide +kernel
    obtain ⟨h3, cell, disj, all⟩ := facts i
    refine ⟨h3, fun s hs => ?_, disj, all.trans pool_eq.symm⟩
    rw [(cells s hs).1, (cells s hs).2]
    exact ⟨(cell s hs).2, (cell s hs).1⟩

theorem world_injective : Function.Injective world := by
  intro i j h
  have hands : world i 1 = world j 1 := congrFun h 1
  revert i j
  decide +kernel

/-- The record has exactly two worlds. -/
theorem ncard_worlds : {A | v.IsWorld Pend A}.ncard = 2 := by
  have image : {A | v.IsWorld Pend A} = Set.range world := by
    ext A
    rw [Set.mem_setOf_eq, isWorld_iff]
    exact exists_congr fun i => eq_comm
  rw [image, ← Set.image_univ, Set.ncard_image_of_injective _ world_injective,
    Set.ncard_univ, Nat.card_eq_fintype_card, Fintype.card_fin]

/-! ## The play -/

/-- Seat 3's options: play `4-4` or play `5-1`. -/
def option (a : Bool) : Domino := if a then D 5 1 else D 4 4

/-- The last trick, after either choice in either world. -/
def lastTrick (i : Fin 2) (a : Bool) : List Domino :=
  let x := if a then D 4 4 else D 5 1
  if i = 0 then [D 1 0, D 4 1, x, D 6 4] else [D 4 1, D 1 0, x, D 6 4]

/-- The seven tricks: 34 points for seat 3's team if it keeps the tile that wins
the last trick, 18 if not. -/
def result (i : Fin 2) (a : Bool) : ℕ := if (i = 0) = (a = false) then 34 else 18

/-- Both worlds legally replay the record, both choices are then legal, every
later play is forced, and these are the points. -/
theorem play_check : ∀ (i : Fin 2) (a : Bool),
    (PlayState.init (deal i) theContract).LegalFrom (line ++ [option a])
      ∧ PlayState.Forced (lastTrick i a)
        ((PlayState.init (deal i) theContract).replayFrom (line ++ [option a]))
      ∧ finalPoints theContract (deal i) (line ++ [option a] ++ lastTrick i a)
        = result i a := by
  decide +kernel

private theorem option_compatible (i : Fin 2) (a : Bool) :
    v.Compatible theContract (line ++ [option a]) (deal i) :=
  ⟨rfl, (play_check i a).1⟩

/-- Each world comes from a complete deal that fits all seat 3 has seen. -/
theorem deal_compatible (i : Fin 2) :
    v.Compatible theContract line (deal i)
      ∧ v.remainder theContract line (deal i) = world i := by
  have hands : ∀ i : Fin 2, ∀ s : Seat,
      v.remainder theContract line (deal i) s = world i s := by
    decide +kernel
  exact ⟨⟨rfl, ((PlayState.legalFrom_append _ _ _).mp (play_check i false).1).1⟩,
    funext (hands i)⟩

/-! ## The two auctions and the beliefs they give -/

/-- History `A`: seat 1 passes and seat 2 bids `P(30)`. -/
def histA : List Bid := [.pass, .pass, .point 30, .point 31]

/-- History `B`: seat 1 bids `P(30)`, so seat 2 no longer can. -/
def histB : List Bid := [.pass, .point 30, .pass, .point 31]

/-- Both auctions are legal, they differ, and seat 3 wins both at `P(31)`. -/
theorem auction_histories :
    AuctionState.LegalAuction cfg ⟨3, histA⟩ ∧ AuctionState.LegalAuction cfg ⟨3, histB⟩
      ∧ histA ≠ histB
      ∧ (⟨3, histA⟩ : AuctionState).result = some (3, .point 31)
      ∧ (⟨3, histB⟩ : AuctionState).result = some (3, .point 31) := by
  refine ⟨?_, ?_, by decide, by decide, by decide⟩ <;>
  exact .step (.step (.step (.step (.init 3) (by decide)) (by decide))
      (by decide)) (by decide)

/-- The chance that a seat able to bid `P(30)` does so, from its dealt hand. -/
def bidChance (hand : Finset Domino) : ℚ := if D 1 0 ∈ hand then 2 / 3 else 1 / 3

/-- The chance of history `A` in a world. -/
def lA (i : Fin 2) : ℚ := (1 - bidChance (dealHands i 1)) * bidChance (dealHands i 2)

/-- The chance of history `B` in a world. Seat 2 has to pass. -/
def lB (i : Fin 2) : ℚ := bidChance (dealHands i 1)

theorem likelihoods : lA 0 = 1 / 9 ∧ lA 1 = 4 / 9 ∧ lB 0 = 2 / 3 ∧ lB 1 = 1 / 3 := by
  have h10 : D 1 0 ∈ dealHands 0 1 := by decide +kernel
  have h11 : D 1 0 ∉ dealHands 1 1 := by decide +kernel
  have h20 : D 1 0 ∉ dealHands 0 2 := by decide +kernel
  have h21 : D 1 0 ∈ dealHands 1 2 := by decide +kernel
  simp only [lA, lB, bidChance, h10, h11, h20, h21, if_true, if_false]
  norm_num

theorem lA_pos (i : Fin 2) : 0 < lA i := by
  obtain ⟨a0, a1, -, -⟩ := likelihoods
  fin_cases i
  · exact a0 ▸ (by norm_num)
  · exact a1 ▸ (by norm_num)

theorem lB_pos (i : Fin 2) : 0 < lB i := by
  obtain ⟨-, -, b0, b1⟩ := likelihoods
  fin_cases i
  · exact b0 ▸ (by norm_num)
  · exact b1 ▸ (by norm_num)

/-- Before the auction the two deals are equally likely. -/
def prior : FinPMF (Fin 2) where
  mass _ := 1 / 2
  nonneg _ := by norm_num
  total := by norm_num

theorem ZA_pos : 0 < ∑ i, prior.mass i * lA i :=
  Finset.sum_pos (fun i _ => mul_pos (by norm_num [prior]) (lA_pos i))
    Finset.univ_nonempty

theorem ZB_pos : 0 < ∑ i, prior.mass i * lB i :=
  Finset.sum_pos (fun i _ => mul_pos (by norm_num [prior]) (lB_pos i))
    Finset.univ_nonempty

/-- Seat 3's belief after history `A`, by Bayes conditioning (PA-E02). -/
def μA : FinPMF (Fin 2) := prior.condition lA (fun i => (lA_pos i).le) ZA_pos

/-- Seat 3's belief after history `B`. -/
def μB : FinPMF (Fin 2) := prior.condition lB (fun i => (lB_pos i).le) ZB_pos

/-- The beliefs are `(1/5, 4/5)` and `(2/3, 1/3)`. -/
theorem beliefs : μA.mass 0 = 1 / 5 ∧ μA.mass 1 = 4 / 5
    ∧ μB.mass 0 = 2 / 3 ∧ μB.mass 1 = 1 / 3 := by
  obtain ⟨a0, a1, b0, b1⟩ := likelihoods
  simp only [μA, μB, FinPMF.condition, prior, Fin.sum_univ_two, a0, a1, b0, b1]
  norm_num

/-- Both beliefs give both worlds positive chance. -/
theorem same_full_support (i : Fin 2) : 0 < μA.mass i ∧ 0 < μB.mass i := by
  obtain ⟨a0, a1, b0, b1⟩ := beliefs
  fin_cases i
  · exact ⟨a0 ▸ (by norm_num), b0 ▸ (by norm_num)⟩
  · exact ⟨a1 ▸ (by norm_num), b1 ▸ (by norm_num)⟩

/-! ## The reversal against every field -/

section Field

attribute [local irreducible] PlayState.replayFrom PlayState.Forced finalPoints line
  deal handProc handChoices

variable {Z : Type} [Fintype Z] [DecidableEq Z]

/-- Seat 3's expected utility from the record on: policy `ρ`, field `F`, belief
`β` on deals and field states, utility `u` of its team's final points. -/
def value (F : PlayField theContract Z) (u : ℕ → ℚ) (β : FinPMF (Deal × Z))
    (ρ : List Domino → Domino) : ℚ :=
  β.exp ((handProc v F fun x l => u (finalPoints theContract x.1 l)).latentVal ρ 5 line)

/-- The value of a choice is fixed by the belief on the two worlds alone. The
field, its state, and seat 3's policy at other records do not matter. -/
theorem value_eq (F : PlayField theContract Z) (u : ℕ → ℚ) {β : FinPMF (Deal × Z)}
    {μ : FinPMF (Fin 2)} (hβ : β.map Prod.fst = μ.map deal)
    {ρ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices theContract v)) {a : Bool}
    (ha : ρ line = option a) :
    value F u β ρ = μ.exp fun i => u (result i a) := by
  let g : Deal → ℚ := fun ω => if ω = deal 0 then u (result 0 a) else u (result 1 a)
  have g_deal : ∀ i, g (deal i) = u (result i a) := by
    intro i
    fin_cases i
    · exact if_pos rfl
    · exact if_neg fun h => absurd (deal_injective h) (by decide)
  have pay : value F u β ρ = β.exp fun x => g x.1 := by
    refine β.exp_congr_pos fun x pos => ?_
    have image := β.map_pos Prod.fst pos
    rw [hβ] at image
    obtain ⟨i, -, hi⟩ := FinPMF.exists_preimage_of_mem_support_map image
    obtain ⟨ω, z⟩ := x
    obtain rfl : deal i = ω := hi
    obtain ⟨-, forced, points⟩ := play_check i a
    have line_value := latentVal_of_forced F u hρ z turn ha (option_compatible i a) 4
      length forced
    exact line_value.trans ((congrArg u points).trans (g_deal i).symm)
  rw [pay, ← FinPMF.exp_map β Prod.fst g, hβ, FinPMF.exp_map]
  exact congrArg μ.exp (funext g_deal)

end Field

/-- The four expected utilities. -/
theorem expected (u : ℕ → ℚ) :
    μA.exp (fun i => u (result i false)) = 1 / 5 * u 34 + 4 / 5 * u 18
      ∧ μA.exp (fun i => u (result i true)) = 1 / 5 * u 18 + 4 / 5 * u 34
      ∧ μB.exp (fun i => u (result i false)) = 2 / 3 * u 34 + 1 / 3 * u 18
      ∧ μB.exp (fun i => u (result i true)) = 2 / 3 * u 18 + 1 / 3 * u 34 := by
  obtain ⟨a0, a1, b0, b1⟩ := beliefs
  have r : result 0 false = 34 ∧ result 1 false = 18 ∧ result 0 true = 18
      ∧ result 1 true = 34 := by decide
  simp only [FinPMF.exp, Fin.sum_univ_two, a0, a1, b0, b1, r.1, r.2.1, r.2.2.1,
    r.2.2.2, and_self]

/-- After history `A` playing `5-1` is better; after history `B` playing `4-4`
is. The two fields may differ, so a field may know the auction. The policies are
any that make the choice named. -/
theorem reversal {u : ℕ → ℚ} (hu : u 18 < u 34)
    {Y Z : Type} [Fintype Y] [DecidableEq Y] [Fintype Z] [DecidableEq Z]
    (FA : PlayField theContract Y) (FB : PlayField theContract Z)
    {βA : FinPMF (Deal × Y)} {βB : FinPMF (Deal × Z)}
    (hA : βA.map Prod.fst = μA.map deal) (hB : βB.map Prod.fst = μB.map deal)
    {ρ σ : List Domino → Domino}
    (hρ : ρ ∈ BeliefProc.Policies (handChoices theContract v))
    (hσ : σ ∈ BeliefProc.Policies (handChoices theContract v))
    (h44 : ρ line = D 4 4) (h51 : σ line = D 5 1) :
    value FA u βA ρ < value FA u βA σ ∧ value FB u βB σ < value FB u βB ρ := by
  obtain ⟨e1, e2, e3, e4⟩ := expected u
  rw [value_eq FA u hA hρ (a := false) h44, value_eq FA u hA hσ (a := true) h51,
    value_eq FB u hB hσ (a := true) h51, value_eq FB u hB hρ (a := false) h44,
    e1, e2, e3, e4]
  constructor <;> linarith

/-- The four utilities of Math §10.4 all prefer 34 points to 18: points, signed
differential, making the contract, and one mark won or lost. -/
theorem lenses : ((18 : ℕ) : ℚ) < (34 : ℕ)
    ∧ 2 * ((18 : ℕ) : ℚ) - 42 < 2 * ((34 : ℕ) : ℚ) - 42
    ∧ theContract.makeUtil 18 < theContract.makeUtil 34
    ∧ 2 * theContract.makeUtil 18 - 1 < 2 * theContract.makeUtil 34 - 1 := by
  have lose : ¬ theContract.Makes 18 := by decide
  have make : theContract.Makes 34 := by decide
  simp only [Contract.makeUtil, if_neg lose, if_pos make]
  norm_num

/-- `reversal` is not empty: for either choice some legal policy makes it, any
belief on the worlds goes with any field state, and there is a field. -/
theorem reversal_inhabited :
    (∀ a, ∃ ρ ∈ BeliefProc.Policies (handChoices theContract v), ρ line = option a)
      ∧ (∀ {Z : Type} [Fintype Z] [DecidableEq Z] (z : Z) (μ : FinPMF (Fin 2)),
          (μ.map fun i => (deal i, z)).map Prod.fst = μ.map deal)
      ∧ Nonempty (PlayField theContract Unit) := by
  refine ⟨fun a => ?_, fun z μ => ?_, ⟨?_⟩⟩
  · choose ρ hρ using handChoices_nonempty theContract v
    refine ⟨Function.update ρ line (option a), fun ds => ?_, Function.update_self ..⟩
    by_cases h : ds = line
    · subst h
      rw [Function.update_self]
      have mem : option a ∈ v.legalSet (PubState.replay theContract line) := by
        rw [legal_line]
        cases a
        · exact Finset.mem_insert_self _ _
        · exact Finset.mem_insert_of_mem (Finset.mem_singleton_self _)
      rw [handChoices, if_pos ⟨turn, ⟨_, mem⟩⟩]
      exact mem
    · rw [Function.update_of_ne h]
      exact hρ ds
  · refine FinPMF.ext (funext fun ω => ?_)
    have mean : ∀ p : FinPMF Deal, p.mass ω = p.exp fun x => if x = ω then 1 else 0 := by
      intro p
      simp [FinPMF.exp]
    rw [mean, mean, FinPMF.exp_map, FinPMF.exp_map, FinPMF.exp_map]
  · classical
    exact
      { law := fun _ w ds =>
          if h : (w.legalSet (PubState.replay theContract ds)).Nonempty
            then FinPMF.pure h.choose else FinPMF.pure (D 0 0)
        legal := by
          intro _ w ds d _ some pos
          rw [dif_pos some] at pos
          have : d = some.choose := by
            by_contra ne
            simp [FinPMF.pure, ne] at pos
          exact this ▸ some.choose_spec }

/-! ## The named theorem -/

/-- **Two worlds are enough** (with `two_le_ncard_of_reversal`, the least number).
Two distinct legal auctions have one result. After the same 23 plays seat 3 may
play `4-4` or `5-1`, and exactly two worlds are possible, each realized by a deal
that fits the record. Both auctions leave both worlds possible. Yet the first
makes `5-1` strictly better and the second `4-4`, against every field and for
every utility that prefers 34 points to 18. -/
theorem two_world_witness :
    (histA ≠ histB
      ∧ AuctionState.LegalAuction cfg ⟨3, histA⟩ ∧ AuctionState.LegalAuction cfg ⟨3, histB⟩
      ∧ (⟨3, histA⟩ : AuctionState).result = (⟨3, histB⟩ : AuctionState).result)
      ∧ (Pend.actor = v.viewer ∧ v.legalSet Pend = {D 4 4, D 5 1})
      ∧ {A | v.IsWorld Pend A}.ncard = 2
      ∧ (∀ A, v.IsWorld Pend A ↔ ∃ i, A = world i)
      ∧ (∀ i, v.Compatible theContract line (deal i)
          ∧ v.remainder theContract line (deal i) = world i)
      ∧ (∀ i, 0 < μA.mass i ∧ 0 < μB.mass i)
      ∧ ∀ u : ℕ → ℚ, u 18 < u 34 →
          ∀ (Y Z : Type) [Fintype Y] [DecidableEq Y] [Fintype Z] [DecidableEq Z]
            (FA : PlayField theContract Y) (FB : PlayField theContract Z)
            (βA : FinPMF (Deal × Y)) (βB : FinPMF (Deal × Z)),
          βA.map Prod.fst = μA.map deal → βB.map Prod.fst = μB.map deal →
          ∀ ρ ∈ BeliefProc.Policies (handChoices theContract v),
          ∀ σ ∈ BeliefProc.Policies (handChoices theContract v),
          ρ line = D 4 4 → σ line = D 5 1 →
            value FA u βA ρ < value FA u βA σ ∧ value FB u βB σ < value FB u βB ρ := by
  obtain ⟨hA, hB, hne, hrA, hrB⟩ := auction_histories
  exact ⟨⟨hne, hA, hB, hrA.trans hrB.symm⟩, choice, ncard_worlds, isWorld_iff,
    deal_compatible, same_full_support,
    fun _ hu _ _ _ _ _ _ FA FB _ _ bA bB _ hρ _ hσ h44 h51 =>
      reversal hu FA FB bA bB hρ hσ h44 h51⟩

end TwoWorld

end Texas42
