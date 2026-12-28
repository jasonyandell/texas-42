/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Reachability
import Texas42.Reduction

/-!
# Texas 42 — who can lead what, and a feasible support that cannot arise

Math §§7.13.2, 7.13.4, 7.13.5 (claims REACH-05, REACH-07, REACH-10):

* PA-D13: every declaration has exactly seven leadable contexts, whose
  lead fibers have sizes `1, …, 7`;
* PA-D14: a public void in context `q` needs a tile leading `q` that has
  already been played, hence lies outside the hidden pool;
* PA-D16: an explicit 18-tile support at capacities `(6,6,6)` that is
  feasible and already reduced, yet is the remainder fiber of no reachable
  state, whatever the contract, the viewer's hand, or the play.

The unreachability proof does not enumerate static generators, as the
source does. It uses PA-D14 once: no public record can forbid `0:0` to a
seat that may still hold every non-blank of this pool.
-/

namespace Texas42

/-! ## PA-D13: the seven leadable contexts -/

namespace Declaration

/-- The lead fiber `L_{δ,q} = {d : ℓ(d,δ) = q}` (Math §7.13.2). -/
def leadFiber (δ : Declaration) (q : Suit) : Finset Domino :=
  Finset.univ.filter fun d => δ.ledSuit d = q

theorem mem_leadFiber {δ : Declaration} {q : Suit} {d : Domino} :
    d ∈ δ.leadFiber q ↔ δ.ledSuit d = q := by
  simp [leadFiber]

/-- The lead-context image `Λ_δ = {ℓ(d,δ) : d ∈ 𝒟}` (Math §7.13.2). -/
def leadContexts (δ : Declaration) : Finset Suit :=
  Finset.univ.image δ.ledSuit

theorem mem_leadContexts {δ : Declaration} {q : Suit} :
    q ∈ δ.leadContexts ↔ ∃ d, δ.ledSuit d = q := by
  simp [leadContexts]

/-- The one context no lead can name: the trump pip's natural suit, the
natural blanks under doubles-trump, the called suit under no-trump. -/
def unleadable : Declaration → Suit
  | pip p => .natural p
  | doubles => .natural 0
  | notrump => .called

/-- PA-D13: the leadable contexts are all eight but one (Math §7.13.2). -/
theorem leadContexts_eq : ∀ δ : Declaration,
    δ.leadContexts = Finset.univ.erase δ.unleadable := by
  decide +kernel

/-- PA-D13 (REACH-05): every declaration has exactly seven leadable
contexts (Math §7.13.2). -/
theorem card_leadContexts (δ : Declaration) : δ.leadContexts.card = 7 := by
  rw [leadContexts_eq, Finset.card_erase_of_mem (Finset.mem_univ _),
    Finset.card_univ, card_suit]

/-- PA-D13 (REACH-05): the seven lead fibers have sizes `1, 2, …, 7`, each
once, under every declaration (Math §7.13.2). -/
theorem leadFiber_sizes : ∀ δ : Declaration,
    δ.leadContexts.val.map (fun q => (δ.leadFiber q).card)
      = {1, 2, 3, 4, 5, 6, 7} := by
  decide +kernel

/-- PA-D13: under doubles-trump the natural blanks can be followed but
never led — a true reachability restriction, not an empty suit
(Math §7.13.2). -/
theorem doubles_blanks_followed_not_led :
    (doubles.effSuit (.natural 0)).Nonempty
      ∧ doubles.leadFiber (.natural 0) = ∅ := by
  decide +kernel

end Declaration

/-! ## PA-D14: lead-witness necessity -/

namespace PubState

/-- Every tile the public record shows as played, by any seat. -/
def playedTiles (P : PubState) : Finset Domino :=
  Finset.univ.biUnion P.played

theorem playedTiles_step (P : PubState) (d : Domino) :
    (P.step d).playedTiles = insert d P.playedTiles := by
  unfold playedTiles
  rw [step_played, biUnion_update_insert]

/-- The replay invariant behind PA-D14: current-trick tiles are recorded
as played, and every recorded void has a played lead of its context. -/
private def LeadsPlayed (P : PubState) : Prop :=
  (∀ p ∈ P.trick, p.2 ∈ P.playedTiles)
    ∧ ∀ s, ∀ q ∈ P.voids s, ∃ d ∈ P.playedTiles, P.declaration.ledSuit d = q

private theorem LeadsPlayed.step {P : PubState} (h : P.LeadsPlayed)
    (d : Domino) : (P.step d).LeadsPlayed := by
  obtain ⟨htrick, hvoid⟩ := h
  constructor
  · intro p hp
    rw [playedTiles_step, Finset.mem_insert]
    change p ∈ (if P.trick.length = 3 then [] else P.trick ++ [(P.actor, d)])
      at hp
    split_ifs at hp
    · cases hp
    · rw [List.mem_append, List.mem_singleton] at hp
      rcases hp with hp | rfl
      · exact Or.inr (htrick p hp)
      · exact Or.inl rfl
  · intro s q hq
    rw [step_declaration, playedTiles_step]
    have hold : q ∈ P.voids s →
        ∃ e ∈ insert d P.playedTiles, P.declaration.ledSuit e = q := by
      intro hq
      obtain ⟨e, he, heq⟩ := hvoid s q hq
      exact ⟨e, Finset.mem_insert_of_mem he, heq⟩
    rw [step_voids] at hq
    rcases htr : P.trick.head? with - | ⟨s0, d0⟩
    · rw [P.voidsAfter_lead d htr] at hq
      exact hold hq
    · by_cases hf : P.declaration.effMem d (P.declaration.ledSuit d0)
      · rw [P.voidsAfter_follow d htr hf] at hq
        exact hold hq
      · rw [P.voidsAfter_slough d htr hf] at hq
        rcases eq_or_ne s P.actor with rfl | hs
        · rw [Function.update_self, Finset.mem_insert] at hq
          rcases hq with rfl | hq
          · exact ⟨d0, Finset.mem_insert_of_mem
              (htrick (s0, d0) (List.mem_of_head? htr)), rfl⟩
          · exact hold hq
        · rw [Function.update_of_ne hs] at hq
          exact hold hq

/-- PA-D14, on the public machine: a recorded void in context `q` has an
already-played tile that leads `q`. Legality of the plays is not needed
(Math §7.13.4). -/
theorem exists_played_lead_of_void (K : Contract) (ds : List Domino)
    {s : Seat} {q : Suit} (hq : q ∈ (replay K ds).voids s) :
    ∃ d ∈ (replay K ds).playedTiles,
      (replay K ds).declaration.ledSuit d = q := by
  have h : (replay K ds).LeadsPlayed := by
    clear hq
    induction ds using List.reverseRecOn with
    | nil => exact ⟨by simp [init], by simp [init]⟩
    | append_singleton l d ih => rw [replay_snoc]; exact ih.step d
  exact h.2 s q hq

end PubState

/-- A publicly played tile is never in the hidden pool. -/
theorem ViewerCtx.notMem_pool_of_played (v : ViewerCtx) {P : PubState}
    {d : Domino} (hd : d ∈ P.playedTiles) : d ∉ v.pool P := by
  unfold ViewerCtx.pool
  rw [Finset.mem_sdiff, Finset.mem_union]
  exact fun h => h.2 (Or.inr hd)

/-- PA-D14 (REACH-07, lead-witness necessity): in a reachable state, a
seat's void in context `q` needs a tile outside the hidden pool that can
lead `q`: `L_{δ,q} \ U ≠ ∅` (Math §7.13.4). -/
theorem Reachable.exists_lead_outside_pool {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) {s : Seat} {q : Suit}
    (hq : q ∈ P.voids s) :
    (P.declaration.leadFiber q \ v.pool P).Nonempty := by
  obtain ⟨-, ds, -, -, rfl⟩ := hP
  obtain ⟨d, hd, hdq⟩ := PubState.exists_played_lead_of_void K ds hq
  exact ⟨d, Finset.mem_sdiff.mpr
    ⟨Declaration.mem_leadFiber.mpr hdq, v.notMem_pool_of_played hd⟩⟩

/-- PA-D13 with PA-D14: only the seven leadable contexts ever occur as
public voids, so seven void bits per seat suffice (Math §7.13.2). -/
theorem Reachable.voids_subset_leadContexts {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) (s : Seat) :
    P.voids s ⊆ P.declaration.leadContexts := by
  intro q hq
  obtain ⟨d, hd⟩ := hP.exists_lead_outside_pool hq
  exact Declaration.mem_leadContexts.mpr
    ⟨d, Declaration.mem_leadFiber.mp (Finset.mem_sdiff.mp hd).1⟩

/-! ## PA-D16: feasible, reduced, and unreachable -/

namespace BlankVoid

open Domino

/-- The seven blanks `σ₀`. -/
def blanks : Finset Domino := incidence 0

/-- The five mixed tiles `2:1, 3:1, 3:2, 4:1, 4:2`. -/
def mixed : Finset Domino :=
  {ofPips 2 1, ofPips 3 1, ofPips 3 2, ofPips 4 1, ofPips 4 2}

/-- The 18-tile pool `U = σ₀ ∪ doubles ∪ mixed` (Math §7.13.5). -/
def pool : Finset Domino :=
  blanks ∪ Finset.univ.filter isDouble ∪ mixed

theorem card_pool : pool.card = 18 := by
  decide +kernel

/-- The support of Math §7.13.5 for viewer `m`: hidden seat `s` may hold
anything in the pool but a blank, the other two hidden seats anything in
the pool, and each hidden seat holds six tiles. -/
def support (m s : Seat) : CellSys Seat Domino where
  pool := pool
  allowed := fun t =>
    if t = m then ∅ else if t = s then pool \ blanks else pool
  cap := fun t => if t = m then 0 else 6

/-- The assignment giving `X` to `s`, `Y` to `o`, and the rest of the pool
to the remaining hidden seat. -/
def deal (m s o : Seat) (X Y : Finset Domino) : Seat → Finset Domino :=
  fun t => if t = m then ∅ else if t = s then X else if t = o then Y
    else pool \ (X ∪ Y)

/-- Doubles `a:a` for the listed pips. -/
def dbl (l : Finset Pip) : Finset Domino := l.image fun p => ofPips p p

/-- Six blanks: all but `6:0`. -/
def sixBlanks : Finset Domino := blanks.erase (ofPips 6 0)

/-- Three hands for the seat without blanks that together use every
non-blank of the pool, and leave each such tile to others at least once. -/
def hand : Fin 3 → Finset Domino
  | 0 => dbl {1, 2, 3, 4, 5, 6}
  | 1 => insert (ofPips 1 1) mixed
  | 2 => insert (ofPips 2 2) mixed

theorem isWorld_deal : ∀ m s o : Seat, s ≠ m → o ≠ m → o ≠ s →
    ∀ i, (support m s).IsWorld (deal m s o (hand i) sixBlanks) := by
  decide +kernel

/-- Every permitted holding occurs in one of the listed worlds. -/
theorem covered : ∀ m s t : Seat, s ≠ m →
    ∀ d ∈ (support m s).allowed t,
      ∃ o : Seat, (o ≠ m ∧ o ≠ s) ∧ ∃ i, d ∈ deal m s o (hand i) sixBlanks t := by
  decide +kernel

theorem exists_world {m s t : Seat} (hs : s ≠ m) {d : Domino}
    (hd : d ∈ (support m s).allowed t) :
    ∃ A, (support m s).IsWorld A ∧ d ∈ A t := by
  obtain ⟨o, ⟨hom, hos⟩, i, hdi⟩ := covered m s t hs d hd
  exact ⟨_, isWorld_deal m s o hs hom hos i, hdi⟩

/-- PA-D16, first half: the support is feasible — some conserved deal of
the pool fits it. -/
theorem feasible (m s : Seat) (hs : s ≠ m) :
    ∃ A, (support m s).IsWorld A := by
  have h : ∀ m s : Seat, s ≠ m → ∃ o : Seat, o ≠ m ∧ o ≠ s := by decide
  obtain ⟨o, hom, hos⟩ := h m s hs
  exact ⟨_, isWorld_deal m s o hs hom hos 0⟩

/-- PA-D16, first half: the support is already reduced, so it is its own
canonical representative and not a loose description of a smaller one. -/
theorem red_support (m s : Seat) (hs : s ≠ m) :
    (support m s).red = support m s := by
  have h : (support m s).marginal = (support m s).allowed := by
    funext t
    refine Finset.Subset.antisymm (CellSys.marginal_subset _ t) ?_
    intro d hd
    exact Finset.mem_filter.mpr ⟨hd, exists_world hs hd⟩
  unfold CellSys.red
  rw [h]

/-- The finite heart of PA-D16: under every declaration, a context that
excludes `0:0` and can be led from outside the pool also excludes some
non-blank of the pool. -/
theorem context_excludes_nonblank : ∀ (δ : Declaration) (d : Domino),
    d ∉ pool → δ.effMem (ofPips 0 0) (δ.ledSuit d) →
      ∃ e ∈ pool \ blanks, δ.effMem e (δ.ledSuit d) := by
  decide +kernel

/-- The deal that gives `0:0` to the seat denied blanks. -/
def crossDeal (m s o : Seat) : Seat → Finset Domino :=
  deal m s o (dbl {0, 1, 2, 3, 4, 5}) (insert (ofPips 6 6) mixed)

/-- `crossDeal` breaks the support only by `0:0` at seat `s`. -/
theorem crossDeal_spec : ∀ m s o : Seat, s ≠ m → o ≠ m → o ≠ s →
    ((∀ t, (∀ d ∈ crossDeal m s o t,
          d ∈ (support m s).allowed t ∨ (t = s ∧ d = ofPips 0 0))
        ∧ (crossDeal m s o t).card = (support m s).cap t)
      ∧ (∀ t t' : Seat, t ≠ t' →
          Disjoint (crossDeal m s o t) (crossDeal m s o t'))
      ∧ Finset.univ.biUnion (crossDeal m s o) = pool)
    ∧ ofPips 0 0 ∈ crossDeal m s o s
    ∧ ofPips 0 0 ∉ (support m s).allowed s
    ∧ ofPips 0 0 ∈ pool := by
  decide +kernel

/-- PA-D16, second half (REACH-10): no reachable state — any contract, any
viewer's hand, any legal prefix, any choice of the seat denied blanks — has
this support's worlds as its remainder fiber (Math §7.13.5). -/
theorem not_reachable {K : Contract} {v : ViewerCtx} {P : PubState}
    (hP : Reachable K v P) {s : Seat} (hs : s ≠ v.viewer) :
    ¬ ∀ A, v.IsWorld P A ↔ (support v.viewer s).IsWorld A := by
  intro hfib
  have hfib' : ∀ A, (support v.viewer s).IsWorld A → (v.cellSys P).IsWorld A :=
    fun A hA => (v.isWorld_iff_cellSys P A).mp ((hfib A).mpr hA)
  obtain ⟨A₀, hA₀⟩ := feasible v.viewer s hs
  have hC₀ := hfib' A₀ hA₀
  have hpool : v.pool P = pool := hC₀.2.2.symm.trans hA₀.2.2
  have hcap : ∀ t, (v.cellSys P).cap t = (support v.viewer s).cap t :=
    fun t => (hC₀.1 t).2.symm.trans (hA₀.1 t).2
  have hallowed : ∀ t, ∀ d ∈ (support v.viewer s).allowed t,
      d ∈ (v.cellSys P).allowed t := by
    intro t d hd
    obtain ⟨A, hA, hdA⟩ := exists_world hs hd
    exact ((hfib' A hA).1 t).1 hdA
  have hcell : (v.cellSys P).allowed s = v.allowed P s := if_neg hs
  have ho : ∀ m s : Seat, s ≠ m → ∃ o : Seat, o ≠ m ∧ o ≠ s := by decide
  obtain ⟨o, hom, hos⟩ := ho v.viewer s hs
  obtain ⟨⟨hhold, hdisj, hcons⟩, hmem, hnot, h00⟩ :=
    crossDeal_spec v.viewer s o hs hom hos
  -- no recorded void of seat `s` excludes `0:0`
  have hzero : ofPips 0 0 ∈ (v.cellSys P).allowed s := by
    rw [hcell]
    refine Finset.mem_sdiff.mpr ⟨hpool ▸ h00, ?_⟩
    rw [Finset.mem_biUnion]
    rintro ⟨q, hq, hzq⟩
    obtain ⟨d, hd⟩ := hP.exists_lead_outside_pool hq
    obtain ⟨hdq, hdU⟩ := Finset.mem_sdiff.mp hd
    obtain rfl := Declaration.mem_leadFiber.mp hdq
    obtain ⟨e, he, heq⟩ := context_excludes_nonblank P.declaration d
      (hpool ▸ hdU) (Declaration.mem_effSuit.mp hzq)
    have hes : e ∈ (support v.viewer s).allowed s := by
      unfold support
      simpa only [if_neg hs, if_true] using he
    have hea := hallowed s e hes
    rw [hcell] at hea
    exact (Finset.mem_sdiff.mp hea).2
      (Finset.mem_biUnion.mpr ⟨_, hq, Declaration.mem_effSuit.mpr heq⟩)
  -- so the crossed deal is a world of the state, though not of the support
  have hworld : (v.cellSys P).IsWorld (crossDeal v.viewer s o) := by
    refine ⟨fun t => ⟨fun d hd => ?_, (hhold t).2.trans (hcap t).symm⟩,
      hdisj, hcons.trans hpool.symm⟩
    rcases (hhold t).1 d hd with h | ⟨rfl, rfl⟩
    · exact hallowed t d h
    · exact hzero
  have := (hfib _).mp ((v.isWorld_iff_cellSys P _).mpr hworld)
  exact hnot ((this.1 s).1 hmem)

end BlankVoid

/-- PA-D16 (REACH-10, feasible is not reachable): there is a cell system
that is feasible and already reduced, and is the remainder fiber of no
reachable state seen by seat `0` (Math §7.13.5). -/
theorem feasible_not_reachable :
    ∃ C : CellSys Seat Domino, (∃ A, C.IsWorld A) ∧ C.red = C
      ∧ ∀ (K : Contract) (v : ViewerCtx) (P : PubState), v.viewer = 0 →
          Reachable K v P → ¬ ∀ A, v.IsWorld P A ↔ C.IsWorld A := by
  refine ⟨BlankVoid.support 0 1, BlankVoid.feasible 0 1 (by decide),
    BlankVoid.red_support 0 1 (by decide), ?_⟩
  intro K v P hv hP
  have h := BlankVoid.not_reachable hP (s := 1) (by rw [hv]; decide)
  rwa [hv] at h

end Texas42
