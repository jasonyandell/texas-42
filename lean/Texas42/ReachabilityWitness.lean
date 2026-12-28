/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Belief
import Texas42.CapacityProfiles
import Texas42.HolderEdge
import Texas42.ReachableSupport

/-!
# Texas 42 — checking that a support is reachable

Math §7.13.4 (claims REACH-08, REACH-09; ledger row PA-D15). A *witness*
for a support code is a contract, a complete deal, a list of plays and the
claimed code. The checker replays the plays and answers a `Bool`.

* The checker says yes exactly when the plays are legal from the deal and
  the claimed code is the normal form of the viewer's cells
  (`SupportWitness.accepts_iff`). It runs: it asks a Hall condition per
  tile and seat, and never lists worlds.
* A code is a reachable support iff the checker accepts some witness for
  it (`mem_reachableSupports_iff_accepts`).
* Bids of 30, the finitely many deals and the legal prefixes of at most 28
  plays are enough (`mem_reachableSupports_iff_search`), so membership is
  decidable, by a search far too long to run, and there are finitely many
  reachable supports.
-/

namespace Texas42

/-! ## Comparing a claimed normal form with a cell system -/

namespace SupportNF

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

instance (N : SupportNF H α) : Decidable N.WellFormed :=
  decidable_of_iff
    ((∀ s t : H, s ≠ t → Disjoint (N.certain s) (N.certain t))
      ∧ (∀ s, Disjoint N.amb (N.certain s))
      ∧ ∑ s, N.resid s = N.amb.card
      ∧ (∀ d s, N.excl d = some s → d ∈ N.amb ∧ 0 < N.resid s)
      ∧ (N.active = ∅
        ∨ (N.active.card = 2 ∧ ∀ d, N.excl d = none)
        ∨ (N.active.card = 3 ∧ ∀ s ∈ N.active,
            N.resid s + (N.amb.filter fun d => N.excl d = some s).card + 1
              ≤ N.amb.card)))
    ⟨fun ⟨h₁, h₂, h₃, h₄, h₅⟩ => ⟨h₁, h₂, h₃, h₄, h₅⟩,
      fun ⟨h₁, h₂, h₃, h₄, h₅⟩ => ⟨h₁, h₂, h₃, h₄, h₅⟩⟩

end SupportNF

namespace CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α]

/-- The marginal support of Math §7.9 by the Hall test of PA-C14, one
condition per tile, with no enumeration of worlds. -/
def hallMarginal (C : CellSys H α) (s : H) : Finset α :=
  C.pool.filter fun d => d ∈ C.allowed s ∧ 0 < C.cap s ∧ (C.force d s).Hall

theorem hallMarginal_eq (C : CellSys H α) : C.hallMarginal = C.marginal := by
  funext s
  ext d
  rw [hallMarginal, Finset.mem_filter]
  constructor
  · rintro ⟨hd, h⟩
    exact (mem_marginal_iff_force_hall hd s).mpr h
  · intro h
    have hd := C.marginal_subset_pool s h
    exact ⟨hd, (mem_marginal_iff_force_hall hd s).mp h⟩

/-- `N` presents the reduced cells of `C`: a test of the claim
`C.compile = N` that compiles nothing. -/
def Presents (N : SupportNF H α) (C : CellSys H α) : Prop :=
  N.WellFormed ∧ N.decode.pool = C.pool ∧ N.decode.cap = C.cap
    ∧ N.decode.allowed = C.hallMarginal

instance (N : SupportNF H α) (C : CellSys H α) : Decidable (Presents N C) :=
  inferInstanceAs (Decidable (_ ∧ _))

/-- For feasible cells the test is exact. -/
theorem presents_iff {C : CellSys H α} (hH : Fintype.card H = 3)
    (hC : C.Feasible) (N : SupportNF H α) :
    Presents N C ↔ C.compile = N := by
  constructor
  · rintro ⟨hwf, hpool, hcap, hallowed⟩
    have hred : N.decode = C.red :=
      cellSys_ext hpool (hallowed.trans C.hallMarginal_eq) hcap
    have hfib : ∀ A, C.IsWorld A ↔ N.decode.IsWorld A := fun A => by
      rw [hred, isWorld_red_iff]
    have hfeas : N.decode.Feasible := hC.imp fun A => (hfib A).mp
    have h := (fiber_eq_iff_totalNF_eq hH).mp hfib
    rw [totalNF, totalNF, if_pos hC, if_pos hfeas, Option.some_inj] at h
    rw [h, SupportNF.compile_decode hwf]
  · rintro rfl
    refine ⟨wellFormed_compile hH hC, ?_⟩
    rw [decode_compile hH hC, hallMarginal_eq]
    exact ⟨rfl, rfl, rfl⟩

end CellSys

/-! ## The witness and its checker -/

/-- A Straight support-reachability witness for the viewer `m`
(Math §7.13.4): a contract, a complete deal, the public plays in order,
and the claimed support code. The play machine names the actor of each
play, so the list carries tiles only. -/
structure SupportWitness (m : Seat) where
  contract : Contract
  deal : Deal
  plays : List Domino
  claimed : SupportNF (Fin 3) Domino

namespace SupportWitness

variable {m : Seat}

/-- The hidden cells the viewer derives after the plays. -/
def cells (w : SupportWitness m) : CellSys (Fin 3) Domino :=
  ViewerCtx.hiddenSys ⟨m, w.deal.hands m⟩
    (PubState.replay w.contract w.plays)

/-- The checker: every play is legal, and the claimed code presents the
cells the plays leave. -/
def accepts (w : SupportWitness m) : Bool :=
  decide ((PlayState.init w.deal w.contract).LegalFrom w.plays)
    && decide (CellSys.Presents w.claimed w.cells)

/-- PA-D15: the checker accepts exactly when the plays are legal from the
deal and the normal form of the replayed cells is the claimed one
(Math §7.13.4, the validator's definition). -/
theorem accepts_iff (w : SupportWitness m) :
    w.accepts = true ↔
      (PlayState.init w.deal w.contract).LegalFrom w.plays
        ∧ w.cells.compile = w.claimed := by
  rw [accepts, Bool.and_eq_true, decide_eq_true_iff, decide_eq_true_iff]
  refine and_congr_right fun hds => ?_
  exact CellSys.presents_iff (Fintype.card_fin 3)
    (Reachable.hiddenSys_feasible ⟨w.deal, w.plays, rfl, hds, rfl⟩) _

/-- PA-D15 (REACH-08, soundness): the claim of an accepted witness is a
reachable support (Math §7.13.4). -/
theorem sound {w : SupportWitness m} (h : w.accepts = true) :
    w.claimed ∈ reachableSupports m := by
  obtain ⟨hds, hcode⟩ := w.accepts_iff.mp h
  exact ⟨⟨w.contract, w.deal.hands m, w.plays, w.deal, rfl, hds⟩, hcode⟩

end SupportWitness

/-- PA-D15 (REACH-08, completeness): every legal view gives an accepted
witness for its code, with its own contract and plays (Math §7.13.4). -/
theorem LegalView.exists_accepts {m : Seat} (h : LegalView m) :
    ∃ ω : Deal, ω.hands m = h.hand0
      ∧ SupportWitness.accepts (m := m) ⟨h.contract, ω, h.plays, h.code⟩
        = true := by
  obtain ⟨K, hand0, ds, ω, rfl, hds⟩ := h
  exact ⟨ω, rfl, (SupportWitness.accepts_iff _).mpr ⟨hds, rfl⟩⟩

/-- PA-D15 (REACH-08): a code is a reachable support iff the checker
accepts some witness for it (Math §7.13.4). -/
theorem mem_reachableSupports_iff_accepts {m : Seat}
    {N : SupportNF (Fin 3) Domino} :
    N ∈ reachableSupports m ↔
      ∃ w : SupportWitness m, w.claimed = N ∧ w.accepts = true := by
  constructor
  · rintro ⟨h, rfl⟩
    obtain ⟨ω, -, hω⟩ := h.exists_accepts
    exact ⟨_, rfl, hω⟩
  · rintro ⟨w, rfl, hw⟩
    exact w.sound hw

/-! ## The checker at work -/

namespace DoublesLead

/-- Seat `0` holds the seven doubles, makes them trumps and leads `0:0`;
nobody can follow. Seat `1` now knows that the leader's six tiles are the
other doubles. The claim: those are certain at the seat three places after
the viewer, and the twelve other unseen tiles lie six and six in the two
seats between, in any way. -/
def called : SupportWitness 1 where
  contract := ⟨0, .point, 30, .doubles⟩
  deal := deal 0
  plays := line.take 4
  claimed :=
    { certain := ![∅, ∅, (deal 0).hands 0 \ {tile 0 0}]
      amb := ((deal 0).hands 2 \ {tile 2 0}) ∪ ((deal 0).hands 3 \ {tile 3 0})
      resid := ![6, 6, 0]
      excl := fun _ => none }

theorem called_accepts : called.accepts = true := by
  decide +kernel

theorem called_reachable : called.claimed ∈ reachableSupports 1 :=
  SupportWitness.sound called_accepts

/-- The same play with a claim that forgets the voids is refused. -/
theorem forgetful_refused :
    SupportWitness.accepts (m := 1) { called with
      claimed :=
        { certain := fun _ => ∅
          amb := (Finset.univ.erase 1).biUnion fun s : Seat =>
            (deal 0).hands s \ {tile s 0}
          resid := fun _ => 6
          excl := fun _ => none } } = false := by
  decide +kernel

/-- A lead of seat `1`'s tile, which the leader does not hold, is refused. -/
theorem misplayed_refused :
    SupportWitness.accepts (m := 1) { called with plays := [tile 1 0] }
      = false := by
  decide +kernel

end DoublesLead

/-! ## Finitely many witnesses are enough -/

namespace PlayState

/-- A legal line is no longer than the tiles in hand. -/
theorem LegalFrom.length_le {X : PlayState} {ds : List Domino}
    (hds : X.LegalFrom ds) : ds.length ≤ X.gamma := by
  induction ds generalizing X with
  | nil => exact Nat.zero_le _
  | cons d ds ih =>
      have h := ih hds.2
      rw [gamma_step hds.1] at h
      have hpos := X.gamma_pos (X.legalSet_subset hds.1)
      rw [List.length_cons]
      omega

/-- The legal lines of at most `n` plays from a state, generated along the
play tree. -/
def legalLines : ℕ → PlayState → Finset (List Domino)
  | 0, _ => {[]}
  | n + 1, X => insert [] (X.legalSet.biUnion fun d =>
      (legalLines n (X.step d)).image (d :: ·))

theorem mem_legalLines {n : ℕ} {X : PlayState} {ds : List Domino} :
    ds ∈ legalLines n X ↔ X.LegalFrom ds ∧ ds.length ≤ n := by
  induction n generalizing X ds with
  | zero =>
      rw [legalLines, Finset.mem_singleton, Nat.le_zero, List.length_eq_zero_iff]
      exact ⟨fun h => ⟨h ▸ trivial, h⟩, And.right⟩
  | succ n ih =>
      cases ds with
      | nil => simp [legalLines]
      | cons d ds => simp [legalLines, LegalFrom, ih, and_assoc]

end PlayState

/-- The contracts the search tries: a bid of 30, by any seat, under any
declaration. -/
def contract30 (b : Seat) (δ : Declaration) : Contract := ⟨b, .point, 30, δ⟩

/-- PA-D15 (REACH-09): the finite search is exact. Trying every bidder,
declaration and deal, and every legal prefix of at most 28 plays, finds an
accepted witness iff the code is a reachable support (Math §7.13.4). By
`exists_legal_auction` each of these contracts wins a legal auction. -/
theorem mem_reachableSupports_iff_search {m : Seat}
    {N : SupportNF (Fin 3) Domino} :
    N ∈ reachableSupports m ↔
      ∃ (b : Seat) (δ : Declaration) (ω : Deal),
        ∃ ds ∈ (PlayState.init ω (contract30 b δ)).legalLines 28,
          SupportWitness.accepts (m := m) ⟨contract30 b δ, ω, ds, N⟩
            = true := by
  constructor
  · rintro ⟨h, rfl⟩
    obtain ⟨h', hK, -, -, hcells⟩ := h.exists_turn 0 (add_zero m).symm
      (contract30 h.contract.bidder h.contract.declaration)
      (add_zero _).symm rfl
    obtain ⟨ω, -, hω⟩ := h'.exists_accepts
    rw [hK, show h'.code = h.code from congrArg CellSys.compile hcells] at hω
    have hds := ((SupportWitness.accepts_iff _).mp hω).1
    refine ⟨_, _, ω, h'.plays, PlayState.mem_legalLines.mpr ⟨hds, ?_⟩, hω⟩
    exact hds.length_le.trans (PlayState.gamma_init _ _).le
  · rintro ⟨b, δ, ω, ds, -, h⟩
    exact SupportWitness.sound h

/-- PA-D15 (REACH-09): membership in the reachable support image is
decidable (Math §7.13.4). This is a program, though no machine will finish
it, so it is no instance; the checker above is the practical test. -/
abbrev decidableMemReachableSupports (m : Seat)
    (N : SupportNF (Fin 3) Domino) : Decidable (N ∈ reachableSupports m) :=
  decidable_of_iff _ mem_reachableSupports_iff_search.symm

/-- There are finitely many reachable supports. -/
theorem finite_reachableSupports (m : Seat) : (reachableSupports m).Finite := by
  let code : (Σ p : Seat × Declaration × Deal,
      ↥((PlayState.init p.2.2 (contract30 p.1 p.2.1)).legalLines 28)) →
        SupportNF (Fin 3) Domino := fun w =>
    SupportWitness.cells (m := m)
      ⟨contract30 w.1.1 w.1.2.1, w.1.2.2, w.2.1,
        ⟨fun _ => ∅, ∅, fun _ => 0, fun _ => none⟩⟩ |>.compile
  refine (Set.finite_range code).subset fun N hN => ?_
  obtain ⟨b, δ, ω, ds, hds, h⟩ := mem_reachableSupports_iff_search.mp hN
  exact ⟨⟨(b, δ, ω), ds, hds⟩, ((SupportWitness.accepts_iff _).mp h).2⟩

end Texas42
