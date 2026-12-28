/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Belief
import Texas42.Reachability

/-!
# Texas 42 — the 50 hidden-capacity profiles

Math §7.13.1 (claim REACH-04, ledger row PA-D12): the capacities of the
three hidden seats in a reachable state differ by at most one, every such
triple in `{0, …, 7}³` occurs, whoever the viewer is, and there are
exactly 50 of them.

Necessity is an invariant of legal play: a seat that has already played to
the current trick holds one tile less than a seat that has not. For
sufficiency one line of play serves every profile and every viewer. The
leader `L` holds the doubles under no-trump and the seat `i` places after
`L` holds the tiles `{j, j + i}` (pips mod 7); in trick `j` it plays that
tile. Everybody always follows, `L` always wins, and the prefixes of these
28 plays, over the four choices of `L`, show all the profiles.
-/

namespace Texas42

/-! ## Necessity: capacities follow trick progress -/

namespace PlayState

/-- Seat `s` has already played to the current trick. -/
def Acted (X : PlayState) (s : Seat) : Prop :=
  (s - X.leader).val < X.trick.length

instance (X : PlayState) (s : Seat) : Decidable (X.Acted s) :=
  inferInstanceAs (Decidable (_ < _))

/-- All four hands have the same size once each seat's play to the current
trick is counted back in. -/
def Level (X : PlayState) (h : ℕ) : Prop :=
  ∀ s, (X.hands s).card + (if X.Acted s then 1 else 0) = h

private theorem acted_actor_iff : ∀ (L s : Seat) (n : Fin 4),
    ((s - L).val < n.val + 1 ↔ (s - L).val < n.val ∨ s = L.after n.val)
      ∧ ¬ (L.after n.val - L).val < n.val := by
  decide

/-- A legal play keeps the hands level; the common size drops by one
exactly when the trick completes. -/
theorem Level.step {X : PlayState} (hX : X.Inv) {h : ℕ} (hl : X.Level h)
    {d : Domino} (hd : d ∈ X.legalSet) :
    ∃ h' ≤ h, (X.step d).Level h' := by
  have hdh := X.legalSet_subset hd
  have hlen := hX.trick_len
  have hact : ∀ s, ((s - X.leader).val < X.trick.length + 1 ↔
      X.Acted s ∨ s = X.actor) := fun s =>
    (acted_actor_iff X.leader s ⟨X.trick.length, by omega⟩).1
  have hnot : ¬ X.Acted X.actor :=
    (acted_actor_iff X.leader 0 ⟨X.trick.length, by omega⟩).2
  -- after the play, the actor counts among those who have acted
  have key : ∀ s, ((X.step d).hands s).card
      + (if (s - X.leader).val < X.trick.length + 1 then 1 else 0) = h := by
    intro s
    have hs := hl s
    rcases eq_or_ne s X.actor with rfl | hne
    · rw [if_neg hnot] at hs
      rw [if_pos ((hact _).mpr (Or.inr rfl)), hands_step_actor,
        Finset.card_erase_of_mem hdh]
      have := Finset.card_pos.mpr ⟨d, hdh⟩
      omega
    · rw [hands_step_ne X d hne]
      simpa only [hact s, hne, or_false] using hs
  rcases eq_or_ne X.trick.length 3 with h3 | h3
  · refine ⟨h - 1, by omega, fun s => ?_⟩
    have hs := key s
    rw [if_pos (by omega)] at hs
    rw [if_neg (by unfold Acted; rw [step_trick_complete X d h3]; simp)]
    omega
  · refine ⟨h, le_rfl, fun s => ?_⟩
    have hiff : (X.step d).Acted s ↔
        (s - X.leader).val < X.trick.length + 1 := by
      unfold Acted
      rw [step_leader_incomplete X d h3, step_trick_incomplete X d h3,
        List.length_append, List.length_singleton]
    simpa only [hiff] using key s

/-- Every legal replay of a deal is level, at a size of at most seven. -/
theorem exists_level (ω : Deal) (K : Contract) (ds : List Domino)
    (hds : (init ω K).LegalFrom ds) :
    ∃ h ≤ 7, ((init ω K).replayFrom ds).Level h := by
  induction ds using List.reverseRecOn with
  | nil =>
      refine ⟨7, le_rfl, fun s => ?_⟩
      simp [init, Acted, ω.card_hands]
  | append_singleton l d ih =>
      obtain ⟨hl, hd⟩ := (legalFrom_append _ l [d]).mp hds
      obtain ⟨h, h7, hlev⟩ := ih hl
      obtain ⟨h', hle, hlev'⟩ :=
        hlev.step (inv_replayFrom (inv_init ω K) hl) hd.1
      rw [replayFrom_append]
      exact ⟨h', hle.trans h7, hlev'⟩

end PlayState

/-- PA-D12: in a reachable state every seat's capacity is a common size
`h ≤ 7`, less one for a seat that has played to the current trick
(Math §7.13.1). -/
theorem Reachable.exists_capacity_level {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) :
    ∃ h ≤ 7, ∀ s, ViewerCtx.capacity P s
      + (if (s - P.leader).val < P.trick.length then 1 else 0) = h := by
  obtain ⟨ω, ds, -, hds, rfl⟩ := hP
  have hC := Coheres.replay ω K hds
  obtain ⟨h, h7, hlev⟩ := PlayState.exists_level ω K ds hds
  refine ⟨h, h7, fun s => ?_⟩
  have hs := hlev s
  rw [hC.hands s, Finset.card_sdiff_of_subset (hC.played_sub s),
    ω.card_hands] at hs
  unfold ViewerCtx.capacity
  rw [hC.leader, hC.trick]
  exact hs

/-- PA-D12 (REACH-04), necessity: in a reachable state no two seats'
capacities differ by more than one (Math §7.13.1). -/
theorem Reachable.capacity_le_succ {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) (s t : Seat) :
    ViewerCtx.capacity P s ≤ ViewerCtx.capacity P t + 1 := by
  obtain ⟨h, -, hlev⟩ := hP.exists_capacity_level
  have hs := hlev s
  have ht := hlev t
  split_ifs at hs ht <;> omega

/-! ## Sufficiency: one line of play shows every profile -/

namespace DoublesLead

/-- The tile played to trick `j` by the seat `i` places after the leader:
the double `j:j` for the leader itself, else `{j, j + i}` mod 7. -/
def tile (i : Seat) (j : Pip) : Domino :=
  Domino.ofPips j (j + ⟨i.val, by omega⟩)

/-- The deal: the leader `L` holds the seven doubles, and the other three
seats the mixed tiles at pip distance 1, 2 and 3. -/
def deal (L : Seat) : Deal where
  hands s := Finset.univ.image (tile (s - L))
  card_hands := by revert L; decide +kernel
  disjoint := by revert L; decide +kernel

/-- `L` holds the contract, at a bid of 30 without trumps. -/
def contract (L : Seat) : Contract := ⟨L, .point, 30, .notrump⟩

/-- All 28 plays, trick by trick. They do not depend on `L`. -/
def line : List Domino :=
  (List.finRange 7).flatMap fun j => (List.finRange 4).map fun i => tile i j

theorem legal_line : ∀ L : Seat,
    (PlayState.init (deal L) (contract L)).LegalFrom line := by
  decide +kernel

/-- After `n` plays the seat `i` places after `L` has played
`⌊(n + 3 - i) / 4⌋` tiles. -/
theorem capacity_take : ∀ (L : Seat) (n : Fin 29) (s : Seat),
    ViewerCtx.capacity (PubState.replay (contract L) (line.take n)) s
      = 7 - (n.val + 3 - (s - L).val) / 4 := by
  decide +kernel

theorem reachable (L m : Seat) (n : ℕ) :
    Reachable (contract L) ⟨m, (deal L).hands m⟩
      (PubState.replay (contract L) (line.take n)) := by
  refine ⟨deal L, line.take n, rfl, ?_, rfl⟩
  have h := legal_line L
  rw [← List.take_append_drop n line, PlayState.legalFrom_append] at h
  exact h.1

end DoublesLead

/-! ## The profiles, exactly -/

/-- The capacities of the three hidden seats, in play order after the
viewer `m`. -/
def hiddenCapacities (m : Seat) (P : PubState) : Fin 3 → ℕ :=
  fun i => ViewerCtx.capacity P (m + i.succ)

/-- The hidden-capacity profiles that occur for viewer `m`: some contract,
some hand, some reachable state (Math §7.13.1). -/
def capacityProfiles (m : Seat) : Set (Fin 3 → ℕ) :=
  {k | ∃ K v P, v.viewer = m ∧ Reachable K v P ∧ hiddenCapacities m P = k}

/-- Triples in `{0, …, 7}³` with range at most one. -/
def narrowTriples : Finset (Fin 3 → Fin 8) :=
  Finset.univ.filter fun k => ∀ i j, (k i).val ≤ (k j).val + 1

theorem card_narrowTriples : narrowTriples.card = 50 := by
  decide +kernel

private theorem narrow_occurs : ∀ m : Seat, ∀ k ∈ narrowTriples,
    ∃ L : Seat, ∃ n : Fin 29, ∀ i : Fin 3,
      7 - (n.val + 3 - (m + i.succ - L).val) / 4 = (k i).val := by
  decide +kernel

/-- PA-D12 (REACH-04): a triple of hidden capacities occurs in a reachable
state exactly when its entries are at most seven and differ by at most
one, for every viewer (Math §7.13.1). -/
theorem mem_capacityProfiles {m : Seat} {k : Fin 3 → ℕ} :
    k ∈ capacityProfiles m ↔ (∀ i, k i ≤ 7) ∧ ∀ i j, k i ≤ k j + 1 := by
  constructor
  · rintro ⟨K, v, P, -, hP, rfl⟩
    exact ⟨fun i => Nat.sub_le _ _, fun i j => hP.capacity_le_succ _ _⟩
  · rintro ⟨h7, h1⟩
    obtain ⟨L, n, hk⟩ := narrow_occurs m
      (fun i => ⟨k i, Nat.lt_succ_of_le (h7 i)⟩)
      (Finset.mem_filter.mpr ⟨Finset.mem_univ _, h1⟩)
    refine ⟨_, _, _, rfl, DoublesLead.reachable L m n, funext fun i => ?_⟩
    exact (DoublesLead.capacity_take L n _).trans (hk i)

/-- PA-D12 (REACH-04): exactly 50 hidden-capacity profiles occur, for
every viewer (Math §7.13.1). -/
theorem ncard_capacityProfiles (m : Seat) :
    (capacityProfiles m).ncard = 50 := by
  have h : capacityProfiles m
      = (fun k : Fin 3 → Fin 8 => fun i => (k i).val) '' narrowTriples := by
    ext k
    rw [mem_capacityProfiles]
    constructor
    · rintro ⟨h7, h1⟩
      exact ⟨fun i => ⟨k i, Nat.lt_succ_of_le (h7 i)⟩,
        Finset.mem_coe.mpr (Finset.mem_filter.mpr ⟨Finset.mem_univ _, h1⟩), rfl⟩
    · rintro ⟨k', hk', rfl⟩
      exact ⟨fun i => Nat.le_of_lt_succ (k' i).isLt,
        (Finset.mem_filter.mp (Finset.mem_coe.mp hk')).2⟩
  rw [h, Set.ncard_image_of_injective _
    (fun a b hab => funext fun i => Fin.ext (congrFun hab i)),
    Set.ncard_coe_finset, card_narrowTriples]

end Texas42
