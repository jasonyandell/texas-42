/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Play

/-!
# Texas 42 — the trick key agrees with the rules as written

PA-A12 (ALG-12). `Texas42.Prose` writes down the trick rules of
`docs/10_RULES.md` (R-SUIT, R-PLAY-04/05, R-FOLLOW, R-WIN, R-RANK, R-SCORE)
from the two ends of a domino and the name of the declaration. Its definitions
use nothing from the declaration algebra: no called set, effective suit, rank,
tier or key, and no `countPoints`.

The theorems then say that the algebra computes these rules:

* `Prose.wins_iff_key_lt`: a play wins by the rules exactly when its trick key
  is strictly above the other three;
* `Prose.existsUnique_wins`: the rules name exactly one winner;
* `Prose.trickWinner_eq_iff`: `PlayState.trickWinner` returns that player's
  seat, for every declaration, every leader and every ordered trick of four
  distinct dominoes;
* `Prose.trickPoints_eq`: the award agrees too.

The external receipt behind ALG-12 checks a declaration, a lead and an
*unordered* set of three followers, `737,100` cases (`card_cases`). The proof
here is general and covers all six orders of the followers, `4,422,600`
tricks (`card_ordered_tricks`). Nothing is enumerated.
-/

namespace Texas42

namespace Prose

/-! ## The rules, from the ends of a domino -/

/-- R-SUIT-01/02/03: the trumps are the dominoes containing the trump pip, or
the seven doubles, or nothing. -/
def IsTrump : Declaration → Domino → Prop
  | .pip p, d => d.high = p ∨ d.low = p
  | .doubles, d => d.high = d.low
  | .notrump, _ => False

instance : ∀ (δ : Declaration) (d : Domino), Decidable (IsTrump δ d)
  | .pip _, _ => inferInstanceAs (Decidable (_ ∨ _))
  | .doubles, _ => inferInstanceAs (Decidable (_ = _))
  | .notrump, _ => inferInstanceAs (Decidable False)

/-- R-PLAY-04/05 with R-SUIT-01/02: a trump lead asks for trumps. Any other
lead asks for the suit of its higher end, and a trump does not follow that. -/
def Follows (δ : Declaration) (lead d : Domino) : Prop :=
  if IsTrump δ lead then IsTrump δ d
  else ¬ IsTrump δ d ∧ (d.high = lead.high ∨ d.low = lead.high)

instance (δ : Declaration) (lead d : Domino) :
    Decidable (Follows δ lead d) :=
  inferInstanceAs (Decidable (if IsTrump δ lead then IsTrump δ d
    else ¬ IsTrump δ d ∧ (d.high = lead.high ∨ d.low = lead.high)))

/-- The other end of a domino in the suit of `p`. -/
def otherEnd (p : Pip) (d : Domino) : Pip :=
  if d.high = p then d.low else d.high

/-- R-RANK-01, and R-RANK-02 when `p` is trump: in the suit of `p` the double
is highest, and mixed dominoes go by their other end. `e` is above `d`. -/
def HigherInPip (p : Pip) (d e : Domino) : Prop :=
  d.high ≠ d.low ∧ (e.high = e.low ∨ otherEnd p d < otherEnd p e)

instance (p : Pip) (d e : Domino) : Decidable (HigherInPip p d e) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- R-RANK-02/03: `e` is a higher trump than `d`. When doubles are trump they
run from `6-6` down to `0-0`. -/
def HigherTrump : Declaration → Domino → Domino → Prop
  | .pip p, d, e => HigherInPip p d e
  | .doubles, d, e => d.high < e.high
  | .notrump, _, _ => False

instance : ∀ (δ : Declaration) (d e : Domino), Decidable (HigherTrump δ d e)
  | .pip p, d, e => inferInstanceAs (Decidable (HigherInPip p d e))
  | .doubles, _, _ => inferInstanceAs (Decidable (_ < _))
  | .notrump, _, _ => inferInstanceAs (Decidable False)

/-- R-WIN-01/02: play `i` wins the trick led by play `0`. Either it is the
highest trump played, or no trump was played and it is the highest domino that
follows the lead. -/
def Wins (δ : Declaration) (plays : Fin 4 → Domino) (i : Fin 4) : Prop :=
  (IsTrump δ (plays i)
    ∧ ∀ j, j ≠ i → IsTrump δ (plays j) → HigherTrump δ (plays j) (plays i))
  ∨ ((∀ j, ¬ IsTrump δ (plays j))
    ∧ Follows δ (plays 0) (plays i)
    ∧ ∀ j, j ≠ i → Follows δ (plays 0) (plays j) →
        HigherInPip (plays 0).high (plays j) (plays i))

instance (δ : Declaration) (plays : Fin 4 → Domino) (i : Fin 4) :
    Decidable (Wins δ plays i) :=
  inferInstanceAs (Decidable (_ ∨ _))

/-- R-SCORE-01: the five count dominoes, listed. -/
def count (d : Domino) : ℕ :=
  if (d.high = 5 ∧ d.low = 5) ∨ (d.high = 6 ∧ d.low = 4) then 10
  else if (d.high = 5 ∧ d.low = 0) ∨ (d.high = 4 ∧ d.low = 1)
    ∨ (d.high = 3 ∧ d.low = 2) then 5
  else 0

/-! ## The rules read as intended

Each line is an example the rules text gives, or a trick with its winner. -/

/-- With fours trump `4-2` does not follow a twos lead, though it would in
no-trump. -/
example : ¬ Follows (.pip 4) ⟨2, 1, by decide⟩ ⟨4, 2, by decide⟩
    ∧ Follows .notrump ⟨2, 1, by decide⟩ ⟨4, 2, by decide⟩ := by decide

/-- With doubles trump a double does not follow a natural lead, and a mixed
domino does not follow a double. -/
example : ¬ Follows .doubles ⟨6, 1, by decide⟩ ⟨6, 6, by decide⟩
    ∧ ¬ Follows .doubles ⟨6, 6, by decide⟩ ⟨6, 1, by decide⟩ := by decide

/-- `6-5` led, `6-6` follows, `5-5` is discarded, `1-0` comes last: the
six-double wins in no-trump, the small trump with blanks trump. -/
example : Wins .notrump
      ![⟨6, 5, by decide⟩, ⟨6, 6, by decide⟩, ⟨5, 5, by decide⟩,
        ⟨1, 0, by decide⟩] 1
    ∧ Wins (.pip 0)
      ![⟨6, 5, by decide⟩, ⟨6, 6, by decide⟩, ⟨5, 5, by decide⟩,
        ⟨1, 0, by decide⟩] 3 := by decide

/-! ## Agreement with the declaration algebra -/

variable {δ : Declaration} {plays : Fin 4 → Domino}

theorem isTrump_iff (δ : Declaration) (d : Domino) :
    IsTrump δ d ↔ δ.powered d := by
  cases δ <;> rfl

theorem follows_iff (δ : Declaration) (lead d : Domino) :
    Follows δ lead d ↔ δ.effMem d (δ.ledSuit lead) := by
  unfold Follows Declaration.ledSuit
  by_cases h : δ.called lead
  · rw [if_pos ((isTrump_iff δ lead).mpr h), if_pos h]
    exact isTrump_iff δ d
  · rw [if_neg (mt (isTrump_iff δ lead).mp h), if_neg h, isTrump_iff]
    exact and_comm

/-- Inside a pip suit the algebra's rank is the order of the rules. When
doubles are trump, no double is in a pip suit. -/
theorem rank_lt_iff {p : Pip} {d e : Domino}
    (hd : d.hasPip p) (he : e.hasPip p)
    (hδ : δ = .doubles → ¬ d.isDouble ∧ ¬ e.isDouble) :
    δ.rank d < δ.rank e ↔ HigherInPip p d e := by
  unfold HigherInPip
  by_cases dd : d.isDouble
  · have hne : δ ≠ .doubles := fun h => (hδ h).1 dd
    rw [Declaration.rank_of_isDouble_of_ne_doubles hne dd]
    exact iff_of_false not_top_lt fun h => h.1 dd
  rw [Declaration.rank_of_not_isDouble dd]
  by_cases de : e.isDouble
  · have hne : δ ≠ .doubles := fun h => (hδ h).2 de
    rw [Declaration.rank_of_isDouble_of_ne_doubles hne de]
    exact iff_of_true (WithTop.coe_lt_top _) ⟨dd, Or.inl de⟩
  rw [Declaration.rank_of_not_isDouble de, Nat.cast_lt]
  have ends : ∀ {f : Domino}, f.hasPip p →
      f.pipSum = p.val + (otherEnd p f).val := by
    intro f hf
    unfold otherEnd Domino.pipSum
    split_ifs with h
    · rw [h]
    · rw [hf.resolve_left h, add_comm]
  rw [ends hd, ends he, Nat.add_lt_add_iff_left]
  exact ⟨fun h => ⟨dd, Or.inr h⟩, fun h => h.2.resolve_left de⟩

/-- Among trumps the algebra's rank is the order of the rules. -/
theorem rank_lt_iff_of_trump {d e : Domino}
    (hd : IsTrump δ d) (he : IsTrump δ e) :
    δ.rank d < δ.rank e ↔ HigherTrump δ d e := by
  cases δ with
  | pip p => exact rank_lt_iff hd he nofun
  | doubles =>
      rw [Declaration.rank_doubles_of_isDouble hd,
        Declaration.rank_doubles_of_isDouble he, Nat.cast_lt]
      rfl
  | notrump => exact hd.elim

private theorem key_lt_iff (δ : Declaration) (q : Suit) (d e : Domino) :
    δ.key q d < δ.key q e ↔ δ.tier q d < δ.tier q e
      ∨ δ.tier q d = δ.tier q e ∧ δ.tier q e ≠ 0 ∧ δ.rank d < δ.rank e := by
  simp only [Declaration.key, Prod.Lex.lt_iff, ofLex_toLex]
  refine or_congr_right (and_congr_right fun h => ?_)
  by_cases h0 : δ.tier q e = 0 <;> simp [h, h0]

private theorem tier_trump {q : Suit} {d : Domino} (h : IsTrump δ d) :
    δ.tier q d = 2 := if_pos ((isTrump_iff δ d).mp h)

private theorem tier_follows {lead d : Domino} (h : ¬ IsTrump δ d) :
    δ.tier (δ.ledSuit lead) d = if Follows δ lead d then 1 else 0 := by
  unfold Declaration.tier
  rw [if_neg (mt (isTrump_iff δ d).mpr h)]
  simp only [follows_iff]

private theorem follows_lead (δ : Declaration) (lead : Domino) :
    Follows δ lead lead :=
  (follows_iff δ lead lead).mpr (δ.effMem_ledSuit lead)

/-- Two dominoes that follow a lead which is not trump are ranked by the order
of the led pip suit. -/
private theorem rank_lt_iff_of_follows {lead d e : Domino}
    (hl : ¬ IsTrump δ lead) (hd : Follows δ lead d) (he : Follows δ lead e) :
    δ.rank d < δ.rank e ↔ HigherInPip lead.high d e := by
  unfold Follows at hd he
  rw [if_neg hl] at hd he
  exact rank_lt_iff hd.2 he.2 (by rintro rfl; exact ⟨hd.1, he.1⟩)

/-- PA-A12, the content: a play wins by the rules exactly when its trick key
is strictly above every other. Distinctness is not needed. -/
theorem wins_iff_key_lt (δ : Declaration) (plays : Fin 4 → Domino)
    (i : Fin 4) :
    Wins δ plays i ↔ ∀ j, j ≠ i →
      δ.key (δ.ledSuit (plays 0)) (plays j)
        < δ.key (δ.ledSuit (plays 0)) (plays i) := by
  simp only [key_lt_iff]
  by_cases hi : IsTrump δ (plays i)
  · -- a trump: the other trumps are compared, everything else is below
    have : Wins δ plays i ↔ ∀ j, j ≠ i → IsTrump δ (plays j) →
        HigherTrump δ (plays j) (plays i) :=
      ⟨fun h => (h.resolve_right fun h => h.1 i hi).2, fun h => Or.inl ⟨hi, h⟩⟩
    rw [this]
    refine forall₂_congr fun j _ => ?_
    rw [tier_trump hi]
    by_cases hj : IsTrump δ (plays j)
    · rw [tier_trump hj, rank_lt_iff_of_trump hj hi]
      simp [hj]
    · rw [tier_follows hj]
      split_ifs <;> simp [hj]
  · constructor
    · rintro (h | ⟨none, hf, hh⟩) j hj
      · exact absurd h.1 hi
      rw [tier_follows (none j), tier_follows hi, if_pos hf]
      by_cases fj : Follows δ (plays 0) (plays j)
      · exact Or.inr ⟨if_pos fj, one_ne_zero,
          (rank_lt_iff_of_follows (none 0) fj hf).mpr (hh j hj fj)⟩
      · exact Or.inl (by rw [if_neg fj]; exact one_pos)
    · intro h
      have hti : δ.tier (δ.ledSuit (plays 0)) (plays i) ≤ 1 := by
        rw [tier_follows hi]; split_ifs <;> simp
      have none : ∀ j, ¬ IsTrump δ (plays j) := by
        intro j hj
        have := h j (by rintro rfl; exact hi hj)
        rw [tier_trump hj] at this
        omega
      have hf : Follows δ (plays 0) (plays i) := by
        by_cases h0 : (0 : Fin 4) = i
        · exact h0 ▸ follows_lead δ (plays 0)
        by_contra hf
        have := h 0 h0
        rw [tier_follows hi, if_neg hf] at this
        omega
      refine Or.inr ⟨none, hf, fun j hj fj => ?_⟩
      have := h j hj
      rw [tier_follows (none j), tier_follows hi, if_pos hf, if_pos fj] at this
      exact (rank_lt_iff_of_follows (none 0) fj hf).mp
        (this.resolve_left (lt_irrefl 1)).2.2

/-- With four distinct dominoes the rules' winner is the algebra's: the play
whose key is maximal. -/
theorem wins_iff_key_le (δ : Declaration) (hinj : Function.Injective plays)
    (i : Fin 4) :
    Wins δ plays i ↔ ∀ j,
      δ.key (δ.ledSuit (plays 0)) (plays j)
        ≤ δ.key (δ.ledSuit (plays 0)) (plays i) := by
  rw [wins_iff_key_lt]
  constructor
  · intro h j
    rcases eq_or_ne j i with rfl | hj
    · exact le_rfl
    · exact (h j hj).le
  · intro h j hj
    refine lt_of_le_of_ne (h j) fun hk => hj ?_
    exact (δ.existsUnique_winner plays hinj).unique (fun k => hk ▸ h k) h

/-- The rules name exactly one winner of four distinct dominoes. -/
theorem existsUnique_wins (δ : Declaration) (hinj : Function.Injective plays) :
    ∃! i, Wins δ plays i := by
  simpa only [wins_iff_key_le δ hinj] using δ.existsUnique_winner plays hinj

/-- R-WIN-03: a discard that is neither trump nor in the led suit cannot
win. -/
theorem not_wins_of_discard {i : Fin 4} (ht : ¬ IsTrump δ (plays i))
    (hf : ¬ Follows δ (plays 0) (plays i)) : ¬ Wins δ plays i :=
  fun h => h.elim (fun h => ht h.1) fun h => hf h.2.1

/-! ## The resolver used in play -/

/-- Four dominoes played clockwise from the leader `L`. -/
def seated (L : Seat) (plays : Fin 4 → Domino) : List (Seat × Domino) :=
  List.ofFn fun i => (L.after i, plays i)

/-- The resolver's fold returns one of the plays, with the greatest key. -/
theorem foldl_key_max (δ : Declaration) (q : Suit) :
    ∀ (l : List (Seat × Domino)) (a : Seat × Domino),
      l.foldl (fun acc p => if δ.key q acc.2 < δ.key q p.2 then p else acc) a
          ∈ a :: l
        ∧ ∀ p ∈ a :: l, δ.key q p.2 ≤ δ.key q (l.foldl
          (fun acc p => if δ.key q acc.2 < δ.key q p.2 then p else acc) a).2
  | [], a => by simp
  | b :: l, a => by
      obtain ⟨hm, hle⟩ := foldl_key_max δ q l
        (if δ.key q a.2 < δ.key q b.2 then b else a)
      rw [List.foldl_cons]
      have top := hle _ List.mem_cons_self
      refine ⟨?_, fun p hp => ?_⟩
      · rcases List.mem_cons.mp hm with h | h
        · rw [h]; split_ifs <;> simp
        · exact List.mem_cons_of_mem _ (List.mem_cons_of_mem _ h)
      · rcases List.mem_cons.mp hp with rfl | hp
        · refine le_trans ?_ top
          split_ifs with h
          · exact h.le
          · exact le_rfl
        rcases List.mem_cons.mp hp with rfl | hp
        · refine le_trans ?_ top
          split_ifs with h
          · exact le_rfl
          · exact not_lt.mp h
        · exact hle p (List.mem_cons_of_mem _ hp)

/-- PA-A12: `trickWinner` returns the seat of the play that wins by the rules
as written. -/
theorem trickWinner_eq (hinj : Function.Injective plays) (L : Seat)
    {i : Fin 4} (h : Wins δ plays i) :
    PlayState.trickWinner δ (seated L plays) = L.after i := by
  have hs : seated L plays = (L.after 0, plays 0)
      :: List.ofFn fun k : Fin 3 => (L.after k.succ, plays k.succ) := by
    simp [seated, List.ofFn_succ]
  obtain ⟨hm, hle⟩ := foldl_key_max δ (δ.ledSuit (plays 0))
    (seated L plays) (L.after 0, plays 0)
  have hsub : ∀ p, p ∈ (L.after 0, plays 0) :: seated L plays ↔
      ∃ k : Fin 4, (L.after k, plays k) = p := by
    intro p
    rw [hs, List.mem_cons, or_iff_right_of_imp
      (fun h => h ▸ List.mem_cons_self), ← hs]
    exact List.mem_ofFn
  obtain ⟨k, hk⟩ := (hsub _).mp hm
  have hw : Wins δ plays k := (wins_iff_key_le δ hinj k).mpr fun j => by
    have := hle _ ((hsub _).mpr ⟨j, rfl⟩)
    rwa [← hk] at this
  have hik := (existsUnique_wins δ hinj).unique hw h
  subst hik
  have : PlayState.trickWinner δ (seated L plays)
      = ((seated L plays).foldl (fun acc p =>
          if δ.key (δ.ledSuit (plays 0)) acc.2
            < δ.key (δ.ledSuit (plays 0)) p.2 then p else acc)
          (L.after 0, plays 0)).1 := by
    rw [hs]; rfl
  rw [this, ← hk]

/-- PA-A12 in both directions: on every declaration, leader and ordered trick
of four distinct dominoes, the resolver names a seat exactly when the rules
do. -/
theorem trickWinner_eq_iff (δ : Declaration)
    (hinj : Function.Injective plays) (L : Seat) (i : Fin 4) :
    PlayState.trickWinner δ (seated L plays) = L.after i ↔ Wins δ plays i := by
  refine ⟨fun h => ?_, trickWinner_eq hinj L⟩
  obtain ⟨k, hk, -⟩ := existsUnique_wins δ hinj
  have hki : L.after k = L.after i := (trickWinner_eq hinj L hk).symm.trans h
  have inj : ∀ (L : Seat) (a b : Fin 4), L.after a = L.after b → a = b := by
    decide
  exact inj L k i hki ▸ hk

/-- R-SCORE-01: the listed count dominoes are the algebra's pip sums five and
ten. -/
theorem count_eq : ∀ d : Domino, count d = d.countPoints := by decide

/-- R-SCORE-02/03: a trick is worth one point and its count, by the list as by
the algebra. -/
theorem trickPoints_eq (L : Seat) (plays : Fin 4 → Domino) :
    PlayState.trickPoints (seated L plays) = 1 + ∑ i, count (plays i) := by
  simp [PlayState.trickPoints, seated, count_eq, Fin.sum_univ_four, add_assoc]

/-! ## The size of the claim -/

/-- The external receipt's cases: a declaration, a lead and a set of three
other dominoes. -/
theorem card_cases :
    Fintype.card (Declaration × Σ lead : Domino,
      {T // T ∈ (Finset.univ.erase lead).powersetCard 3}) = 737100 := by
  simp only [Fintype.card_prod, Fintype.card_sigma, Fintype.card_coe,
    Finset.card_powersetCard, Finset.card_erase_of_mem (Finset.mem_univ _),
    Finset.card_univ, Finset.sum_const, card_declaration, Domino.card_domino]
  decide

/-- The theorems above cover every ordered trick, six for each case. -/
theorem card_ordered_tricks :
    Fintype.card (Declaration × (Fin 4 ↪ Domino)) = 4422600
      ∧ 4422600 = 6 * 737100 := by
  simp [Fintype.card_embedding_eq, card_declaration, Domino.card_domino,
    Nat.descFactorial]

end Prose

end Texas42
