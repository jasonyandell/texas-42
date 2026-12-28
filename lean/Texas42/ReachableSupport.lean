/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.LeadWitness
import Texas42.NormalForm

/-!
# Texas 42 — the reachable supports

Math §7.13 (claims REACH-01, REACH-01A, REACH-02; ledger row PA-D11). A
viewer's *support code* is the exact normal form of the three hidden
seats' cells, the seats named by their offset clockwise from the viewer.
The *reachable supports* of a viewer are the codes of the legal views: a
contract, the viewer's dealt hand, and a legal public prefix.

* Every reachable code is a well-formed normal form; the `Empty` tag of
  the total form never occurs (`LegalView.totalNF_eq`).
* Restricting to legal play merges nothing: two legal views have the same
  code exactly when they have the same hidden fiber
  (`LegalView.code_eq_iff`), and every exact representation of the fiber
  on legal views factors uniquely through the code
  (`LegalView.existsUnique_factor`).
* It does delete something: some well-formed normal form is no reachable
  support (`reachableSupports_ssubset`, from PA-D16).
* All four viewers have the same set of reachable supports
  (`reachableSupports_eq`), and every one of them already occurs under a
  bid of 30 that wins a legal auction (`exists_legal_auction`).
-/

namespace Texas42

/-! ## The hidden seats, by offset from the viewer -/

/-- The hidden seat `i + 1` places after the viewer `m`: `h₁, h₂, h₃` of
Math §7.13. -/
def hiddenSeat (m : Seat) (i : Fin 3) : Seat := m + i.succ

theorem hiddenSeat_ne : ∀ (m : Seat) (i : Fin 3), hiddenSeat m i ≠ m := by
  decide

theorem hiddenSeat_injective : ∀ (m : Seat) (i j : Fin 3),
    hiddenSeat m i = hiddenSeat m j → i = j := by
  decide

theorem eq_or_hiddenSeat : ∀ m s : Seat, s = m ∨ ∃ i, s = hiddenSeat m i := by
  decide

/-- The assignment to four seats that gives the viewer nothing and hidden
seat `i` the tiles `B i`. -/
def seatHidden {α : Type} (m : Seat) (B : Fin 3 → Finset α) :
    Seat → Finset α :=
  fun s => (Fin.cons ∅ B : Fin 4 → Finset α) (s - m)

theorem seatHidden_viewer {α : Type} (m : Seat) (B : Fin 3 → Finset α) :
    seatHidden m B m = ∅ := by
  simp [seatHidden]

theorem seatHidden_hidden {α : Type} (m : Seat) (B : Fin 3 → Finset α)
    (i : Fin 3) : seatHidden m B (hiddenSeat m i) = B i := by
  simp [seatHidden, hiddenSeat]

namespace CellSys

variable {α : Type} [Fintype α] [DecidableEq α]

/-- The cells of the three seats other than `m`, by offset from `m`. -/
def hidden (C : CellSys Seat α) (m : Seat) : CellSys (Fin 3) α where
  pool := C.pool
  allowed i := C.allowed (hiddenSeat m i)
  cap i := C.cap (hiddenSeat m i)

/-- When seat `m` has no quota, dropping its coordinate loses nothing. -/
theorem isWorld_iff_hidden {C : CellSys Seat α} {m : Seat}
    (hcap : C.cap m = 0) (A : Seat → Finset α) :
    C.IsWorld A ↔
      A m = ∅ ∧ (C.hidden m).IsWorld (fun i => A (hiddenSeat m i)) := by
  have hunion : A m = ∅ →
      Finset.univ.biUnion (fun i => A (hiddenSeat m i))
        = Finset.univ.biUnion A := by
    intro hm
    ext x
    simp only [Finset.mem_biUnion, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨i, hi⟩
      exact ⟨_, hi⟩
    · rintro ⟨s, hs⟩
      rcases eq_or_hiddenSeat m s with rfl | ⟨i, rfl⟩
      · rw [hm] at hs
        cases hs
      · exact ⟨i, hs⟩
  constructor
  · rintro ⟨hcell, hdisj, hcons⟩
    have hm : A m = ∅ := Finset.card_eq_zero.mp ((hcell m).2.trans hcap)
    exact ⟨hm, fun i => hcell _,
      fun i j hij => hdisj _ _ fun h => hij (hiddenSeat_injective m i j h),
      (hunion hm).trans hcons⟩
  · rintro ⟨hm, hcell, hdisj, hcons⟩
    refine ⟨fun s => ?_, fun s t hst => ?_, (hunion hm).symm.trans hcons⟩
    · rcases eq_or_hiddenSeat m s with rfl | ⟨i, rfl⟩
      · rw [hm, hcap]
        exact ⟨Finset.empty_subset _, rfl⟩
      · exact hcell i
    · rcases eq_or_hiddenSeat m s with rfl | ⟨i, rfl⟩
      · rw [hm]
        exact Finset.disjoint_empty_left _
      · rcases eq_or_hiddenSeat m t with rfl | ⟨j, rfl⟩
        · rw [hm]
          exact Finset.disjoint_empty_right _
        · exact hdisj i j fun h => hst (h ▸ rfl)

/-- Every assignment to the hidden seats comes from one to all four. -/
theorem hidden_isWorld_iff {C : CellSys Seat α} {m : Seat}
    (hcap : C.cap m = 0) (B : Fin 3 → Finset α) :
    (C.hidden m).IsWorld B ↔ C.IsWorld (seatHidden m B) := by
  rw [isWorld_iff_hidden hcap]
  simp only [seatHidden_viewer, seatHidden_hidden, true_and]

/-- Equal fibers at four seats are equal fibers at the hidden three. -/
theorem hidden_fiber_eq_iff {C Q : CellSys Seat α} {m : Seat}
    (hC : C.cap m = 0) (hQ : Q.cap m = 0) :
    (∀ B, (C.hidden m).IsWorld B ↔ (Q.hidden m).IsWorld B)
      ↔ ∀ A, C.IsWorld A ↔ Q.IsWorld A := by
  constructor
  · intro h A
    rw [isWorld_iff_hidden hC, isWorld_iff_hidden hQ, h]
  · intro h B
    rw [hidden_isWorld_iff hC, hidden_isWorld_iff hQ, h]

/-- The normal form of a feasible system decodes to its fiber. -/
theorem decode_compile_isWorld_iff {H : Type} [Fintype H] [DecidableEq H]
    {C : CellSys H α} (hH : Fintype.card H = 3) (hC : C.Feasible)
    (A : H → Finset α) : C.compile.decode.IsWorld A ↔ C.IsWorld A := by
  rw [decode_compile hH hC, isWorld_red_iff]

end CellSys

namespace ViewerCtx

/-- The cells `𝐂(c(h,m))` of the three hidden seats, by offset from the
viewer. -/
def hiddenSys (v : ViewerCtx) (P : PubState) : CellSys (Fin 3) Domino :=
  (v.cellSys P).hidden v.viewer

theorem cellSys_cap_viewer (v : ViewerCtx) (P : PubState) :
    (v.cellSys P).cap v.viewer = 0 := if_pos rfl

theorem hiddenSys_allowed (v : ViewerCtx) (P : PubState) (i : Fin 3) :
    (v.hiddenSys P).allowed i = v.allowed P (hiddenSeat v.viewer i) :=
  if_neg (hiddenSeat_ne _ _)

theorem hiddenSys_cap (v : ViewerCtx) (P : PubState) (i : Fin 3) :
    (v.hiddenSys P).cap i = capacity P (hiddenSeat v.viewer i) :=
  if_neg (hiddenSeat_ne _ _)

/-- The worlds of the hidden cells are the remainder fiber `Φ` of
Math §7.3. -/
theorem hiddenSys_isWorld_iff (v : ViewerCtx) (P : PubState)
    (B : Fin 3 → Finset Domino) :
    (v.hiddenSys P).IsWorld B ↔ v.IsWorld P (seatHidden v.viewer B) := by
  rw [isWorld_iff_cellSys]
  exact CellSys.hidden_isWorld_iff (v.cellSys_cap_viewer P) B

/-- For one viewer, equal hidden fibers are equal fibers. -/
theorem hiddenSys_fiber_eq_iff {v v' : ViewerCtx} (hv : v.viewer = v'.viewer)
    (P P' : PubState) :
    (∀ B, (v.hiddenSys P).IsWorld B ↔ (v'.hiddenSys P').IsWorld B)
      ↔ ∀ A, v.IsWorld P A ↔ v'.IsWorld P' A := by
  simp only [isWorld_iff_cellSys]
  have h' := v'.cellSys_cap_viewer P'
  unfold hiddenSys
  rw [← hv] at h' ⊢
  exact CellSys.hidden_fiber_eq_iff (v.cellSys_cap_viewer P) h'

end ViewerCtx

/-- The hidden cells of a reachable state are feasible: the deal that was
played is one of their worlds. -/
theorem Reachable.hiddenSys_feasible {K : Contract} {v : ViewerCtx}
    {P : PubState} (hP : Reachable K v P) : (v.hiddenSys P).Feasible := by
  obtain ⟨ω, ds, hv, hds, rfl⟩ := hP
  have h := v.isWorld_remainder K ds ⟨hv, hds⟩
  rw [v.isWorld_iff_cellSys,
    CellSys.isWorld_iff_hidden (v.cellSys_cap_viewer _)] at h
  exact ⟨_, h.2⟩

/-! ## The reachable support image -/

/-- `𝓗_Str^m` of Math §7.13: a contract, the hand dealt to the viewer `m`,
and a public prefix that is legal from some deal with that hand. The deal
itself is not part of the view. -/
structure LegalView (m : Seat) where
  contract : Contract
  hand0 : Finset Domino
  plays : List Domino
  legal : ∃ ω : Deal, ω.hands m = hand0
    ∧ (PlayState.init ω contract).LegalFrom plays

namespace LegalView

variable {m : Seat}

def ctx (h : LegalView m) : ViewerCtx := ⟨m, h.hand0⟩

def state (h : LegalView m) : PubState := PubState.replay h.contract h.plays

theorem reachable (h : LegalView m) : Reachable h.contract h.ctx h.state :=
  let ⟨ω, hv, hds⟩ := h.legal
  ⟨ω, h.plays, hv, hds, rfl⟩

/-- The hidden cells the viewer derives. -/
def cells (h : LegalView m) : CellSys (Fin 3) Domino := h.ctx.hiddenSys h.state

/-- The fiber `Φ(c(h,m))`: what the three hidden seats may hold now. -/
def fiber (h : LegalView m) : Set (Fin 3 → Finset Domino) :=
  {B | h.cells.IsWorld B}

/-- The support code `𝒩(𝐂(c(h,m)))`. It names no absolute seat. -/
def code (h : LegalView m) : SupportNF (Fin 3) Domino := h.cells.compile

theorem feasible (h : LegalView m) : h.cells.Feasible :=
  h.reachable.hiddenSys_feasible

theorem fiber_nonempty (h : LegalView m) : h.fiber.Nonempty := h.feasible

/-- PA-D11: the `Empty` branch of the total normal form never occurs on
legal views (Math §7.13). -/
theorem totalNF_eq (h : LegalView m) : h.cells.totalNF = some h.code :=
  if_pos h.feasible

theorem wellFormed_code (h : LegalView m) : h.code.WellFormed :=
  CellSys.wellFormed_compile (Fintype.card_fin 3) h.feasible

/-- PA-D11: the code is exact — it decodes to the fiber (Math §7.13). -/
theorem decode_code (h : LegalView m) :
    {B | h.code.decode.IsWorld B} = h.fiber :=
  Set.ext fun B =>
    CellSys.decode_compile_isWorld_iff (Fintype.card_fin 3) h.feasible B

/-- PA-D11 (REACH-02), restricting to legal play merges nothing: two legal
views, even of different viewers, have the same code exactly when they
have the same hidden fiber (Math §7.13). -/
theorem code_eq_iff {m' : Seat} (h : LegalView m) (h' : LegalView m') :
    h.code = h'.code ↔ h.fiber = h'.fiber := by
  rw [← Option.some_inj, ← h.totalNF_eq, ← h'.totalNF_eq,
    ← CellSys.fiber_eq_iff_totalNF_eq (Fintype.card_fin 3), Set.ext_iff]
  rfl

/-- PA-D11 (REACH-02, reachable-domain support minimality): let `E`
represent legal views so that a decoder `D` recovers the fiber. Then the
code is a function of `E`, in exactly one way on the values `E` takes
(Math §7.13). -/
theorem existsUnique_factor {R : Type*} (E : LegalView m → R)
    (D : R → Set (Fin 3 → Finset Domino)) (hD : ∀ h, D (E h) = h.fiber) :
    ∃! γ : Set.range E → SupportNF (Fin 3) Domino,
      ∀ h, γ ⟨E h, h, rfl⟩ = h.code :=
  existsUnique_range_factor E code fun h h' hE =>
    (h.code_eq_iff h').mpr (by rw [← hD, ← hD, hE])

end LegalView

/-- PA-D11 (REACH-01): the reachable support image `𝓡_Str^m`
(Math §7.13). -/
def reachableSupports (m : Seat) : Set (SupportNF (Fin 3) Domino) :=
  Set.range (LegalView.code (m := m))

/-- The image, through the reachability predicate of PA-D09. -/
theorem mem_reachableSupports {m : Seat} {N : SupportNF (Fin 3) Domino} :
    N ∈ reachableSupports m ↔
      ∃ K v P, v.viewer = m ∧ Reachable K v P ∧ (v.hiddenSys P).compile = N := by
  constructor
  · rintro ⟨h, rfl⟩
    exact ⟨_, h.ctx, h.state, rfl, h.reachable, rfl⟩
  · rintro ⟨K, ⟨_, hand0⟩, P, rfl, ⟨ω, ds, hv, hds, rfl⟩, rfl⟩
    exact ⟨⟨K, hand0, ds, ω, hv, hds⟩, rfl⟩

/-- PA-D11 (REACH-02), stated for reachable states: for one viewer, two
reachable states have the same support code exactly when they have the
same remainder fiber (Math §7.13). -/
theorem Reachable.compile_eq_iff {K K' : Contract} {v v' : ViewerCtx}
    {P P' : PubState} (hP : Reachable K v P) (hP' : Reachable K' v' P')
    (hv : v.viewer = v'.viewer) :
    (v.hiddenSys P).compile = (v'.hiddenSys P').compile
      ↔ ∀ A, v.IsWorld P A ↔ v'.IsWorld P' A := by
  rw [← ViewerCtx.hiddenSys_fiber_eq_iff hv,
    CellSys.fiber_eq_iff_totalNF_eq (Fintype.card_fin 3),
    CellSys.totalNF, CellSys.totalNF, if_pos hP.hiddenSys_feasible,
    if_pos hP'.hiddenSys_feasible, Option.some_inj]

/-- PA-D11 with PA-D16: the reachable supports are well-formed normal
forms, but not all of them. -/
theorem reachableSupports_ssubset (m : Seat) :
    reachableSupports m ⊂ {N | N.WellFormed} := by
  refine Set.ssubset_iff_subset_ne.mpr ⟨?_, fun heq => ?_⟩
  · rintro _ ⟨h, rfl⟩
    exact h.wellFormed_code
  have hs : hiddenSeat m 0 ≠ m := hiddenSeat_ne m 0
  let C := BlankVoid.support m (hiddenSeat m 0)
  have hcap : C.cap m = 0 := if_pos rfl
  have hfeas : (C.hidden m).Feasible := by
    obtain ⟨A, hA⟩ := BlankVoid.feasible m (hiddenSeat m 0) hs
    exact ⟨_, ((CellSys.isWorld_iff_hidden hcap A).mp hA).2⟩
  have hmem : (C.hidden m).compile ∈ reachableSupports m := by
    rw [heq]
    exact CellSys.wellFormed_compile (Fintype.card_fin 3) hfeas
  obtain ⟨K, v, P, rfl, hP, hcode⟩ := mem_reachableSupports.mp hmem
  refine BlankVoid.not_reachable hP hs fun A => ?_
  rw [v.isWorld_iff_cellSys]
  refine (CellSys.hidden_fiber_eq_iff (v.cellSys_cap_viewer P) hcap).mp ?_ A
  refine (CellSys.fiber_eq_iff_totalNF_eq (Fintype.card_fin 3)).mpr ?_
  exact (if_pos hP.hiddenSys_feasible).trans
    ((congrArg some hcode).trans (if_pos hfeas).symm)

/-! ## The viewer gauge: turning the table

A play prefix is replayed at two tables that differ by a rotation of the
seats. The two contracts need only agree on the bidder (rotated) and the
declaration, since the bid itself never touches hands, turns or voids.
Scores are left out: no support depends on them. -/

private theorem after_add : ∀ (L r : Seat) (n : ℕ),
    (L + r).after n = L.after n + r := fun L r _ => add_right_comm L r _

/-- Turn an actor-attributed list of plays by `r` seats. -/
private def turnPlays (r : Seat) (l : List (Seat × Domino)) :
    List (Seat × Domino) := l.map fun p => (p.1 + r, p.2)

private theorem trickWinner_turn (δ : Declaration) (r : Seat)
    {l : List (Seat × Domino)} (hl : l ≠ []) :
    PlayState.trickWinner δ (turnPlays r l) = PlayState.trickWinner δ l + r := by
  obtain ⟨⟨s0, d0⟩, rest, rfl⟩ := List.exists_cons_of_ne_nil hl
  have key : ∀ (l : List (Seat × Domino)) (acc : Seat × Domino),
      (turnPlays r l).foldl
        (fun acc p =>
          if δ.key (δ.ledSuit d0) acc.2 < δ.key (δ.ledSuit d0) p.2 then p
          else acc) (acc.1 + r, acc.2)
      = (fun p : Seat × Domino => (p.1 + r, p.2)) (l.foldl
        (fun acc p =>
          if δ.key (δ.ledSuit d0) acc.2 < δ.key (δ.ledSuit d0) p.2 then p
          else acc) acc) := by
    intro l
    induction l with
    | nil => exact fun _ => rfl
    | cons p l ih =>
        intro acc
        simp only [turnPlays, List.map_cons, List.foldl_cons]
        split_ifs
        · exact ih p
        · exact ih acc
  exact congrArg Prod.fst (key ((s0, d0) :: rest) (s0, d0))

private theorem update_turn {β : Type} {f g : Seat → β} {r : Seat}
    (h : ∀ s, g (s + r) = f s) (a : Seat) (b : β) (s : Seat) :
    Function.update g (a + r) b (s + r) = Function.update f a b s := by
  rcases eq_or_ne s a with rfl | hs
  · simp
  · rw [Function.update_of_ne hs,
      Function.update_of_ne (fun h => hs (add_right_cancel h)), h]

/-- `Y` is `X` with every seat moved `r` places. -/
private structure PlayTurn (r : Seat) (X Y : PlayState) : Prop where
  declaration : Y.declaration = X.declaration
  leader : Y.leader = X.leader + r
  trick : Y.trick = turnPlays r X.trick
  hands : ∀ s, Y.hands (s + r) = X.hands s

/-- `Q` is `P` with every seat moved `r` places. -/
private structure PubTurn (r : Seat) (P Q : PubState) : Prop where
  declaration : Q.declaration = P.declaration
  leader : Q.leader = P.leader + r
  trick : Q.trick = turnPlays r P.trick
  played : ∀ s, Q.played (s + r) = P.played s
  voids : ∀ s, Q.voids (s + r) = P.voids s

private theorem turnPlays_snoc (r : Seat) (l : List (Seat × Domino))
    (s : Seat) (d : Domino) :
    turnPlays r l ++ [(s + r, d)] = turnPlays r (l ++ [(s, d)]) := by
  simp [turnPlays]

private theorem length_turnPlays (r : Seat) (l : List (Seat × Domino)) :
    (turnPlays r l).length = l.length := List.length_map _

namespace PlayTurn

variable {r : Seat} {X Y : PlayState}

theorem actor (h : PlayTurn r X Y) : Y.actor = X.actor + r := by
  unfold PlayState.actor
  rw [h.leader, h.trick, length_turnPlays, after_add]

theorem legalSet (h : PlayTurn r X Y) : Y.legalSet = X.legalSet := by
  have hhand : Y.hands Y.actor = X.hands X.actor := by rw [h.actor, h.hands]
  have hfollow : ∀ d0, Y.followSet d0 = X.followSet d0 := by
    intro d0
    unfold PlayState.followSet
    rw [hhand, h.declaration]
  unfold PlayState.legalSet
  rw [h.trick]
  rcases X.trick with - | ⟨⟨s0, d0⟩, rest⟩
  · exact hhand
  · simp only [turnPlays, List.map_cons, List.head?_cons, hfollow, hhand]

theorem step (h : PlayTurn r X Y) (d : Domino) :
    PlayTurn r (X.step d) (Y.step d) := by
  have hlen : Y.trick.length = X.trick.length := by
    rw [h.trick, length_turnPlays]
  have hhands : ∀ s, (Y.step d).hands (s + r) = (X.step d).hands s := by
    intro s
    rw [PlayState.step_hands, PlayState.step_hands]
    unfold PlayState.handsAfter
    rw [h.actor, h.hands]
    exact update_turn h.hands _ _ s
  have hdecl : (Y.step d).declaration = (X.step d).declaration := by
    rw [PlayState.step_declaration, PlayState.step_declaration, h.declaration]
  by_cases h3 : X.trick.length = 3
  · refine ⟨hdecl, ?_, ?_, hhands⟩
    · rw [Y.step_leader_complete d (hlen.trans h3),
        X.step_leader_complete d h3, h.trick, h.actor, h.declaration,
        turnPlays_snoc, trickWinner_turn _ _ (by simp)]
    · rw [Y.step_trick_complete d (hlen.trans h3), X.step_trick_complete d h3]
      rfl
  · have h3' : Y.trick.length ≠ 3 := fun hc => h3 (hlen.symm.trans hc)
    refine ⟨hdecl, ?_, ?_, hhands⟩
    · rw [Y.step_leader_incomplete d h3', X.step_leader_incomplete d h3,
        h.leader]
    · rw [Y.step_trick_incomplete d h3', X.step_trick_incomplete d h3,
        h.trick, h.actor, turnPlays_snoc]

theorem legalFrom (h : PlayTurn r X Y) {ds : List Domino}
    (hds : X.LegalFrom ds) : Y.LegalFrom ds := by
  induction ds generalizing X Y with
  | nil => trivial
  | cons d ds ih => exact ⟨h.legalSet ▸ hds.1, ih (h.step d) hds.2⟩

end PlayTurn

namespace PubTurn

variable {r : Seat} {P Q : PubState}

theorem actor (h : PubTurn r P Q) : Q.actor = P.actor + r := by
  unfold PubState.actor
  rw [h.leader, h.trick, length_turnPlays, after_add]

theorem step (h : PubTurn r P Q) (d : Domino) :
    PubTurn r (P.step d) (Q.step d) := by
  have hlen : Q.trick.length = P.trick.length := by
    rw [h.trick, length_turnPlays]
  refine ⟨h.declaration, ?_, ?_, ?_, ?_⟩
  · change (if Q.trick.length = 3 then _ else Q.leader)
      = (if P.trick.length = 3 then _ else P.leader) + r
    rw [hlen, h.trick, h.actor, h.declaration, h.leader, turnPlays_snoc,
      trickWinner_turn _ _ (by simp)]
    split_ifs <;> rfl
  · change (if Q.trick.length = 3 then [] else _)
      = turnPlays r (if P.trick.length = 3 then [] else _)
    rw [hlen, h.trick, h.actor, turnPlays_snoc]
    split_ifs <;> rfl
  · intro s
    rw [PubState.step_played, PubState.step_played, h.actor, h.played]
    exact update_turn h.played _ _ s
  · intro s
    rw [PubState.step_voids, PubState.step_voids]
    unfold PubState.voidsAfter
    rw [h.trick, h.declaration, h.actor, h.voids]
    rcases P.trick with - | ⟨⟨s0, d0⟩, rest⟩
    · exact h.voids s
    · simp only [turnPlays, List.map_cons, List.head?_cons]
      split_ifs
      · exact h.voids s
      · exact update_turn h.voids _ _ s

theorem foldl (h : PubTurn r P Q) (ds : List Domino) :
    PubTurn r (ds.foldl PubState.step P) (ds.foldl PubState.step Q) := by
  induction ds generalizing P Q with
  | nil => exact h
  | cons d ds ih => exact ih (h.step d)

/-- The turned viewer derives the same hidden cells, since those are
labeled by offset. -/
theorem hiddenSys (h : PubTurn r P Q) (m : Seat) (hand0 : Finset Domino) :
    ViewerCtx.hiddenSys ⟨m + r, hand0⟩ Q = ViewerCtx.hiddenSys ⟨m, hand0⟩ P := by
  have hseat : ∀ i, hiddenSeat (m + r) i = hiddenSeat m i + r :=
    fun i => add_right_comm m r _
  have hunion : Finset.univ.biUnion Q.played = Finset.univ.biUnion P.played := by
    ext x
    simp only [Finset.mem_biUnion, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨s, hs⟩
      exact ⟨s - r, by rwa [← h.played, sub_add_cancel]⟩
    · rintro ⟨s, hs⟩
      exact ⟨s + r, by rwa [h.played]⟩
  have hpool : ViewerCtx.pool ⟨m + r, hand0⟩ Q
      = ViewerCtx.pool ⟨m, hand0⟩ P := by
    unfold ViewerCtx.pool ViewerCtx.hand
    rw [h.played, hunion]
  refine CellSys.cellSys_ext hpool (funext fun i => ?_) (funext fun i => ?_)
  · rw [ViewerCtx.hiddenSys_allowed, ViewerCtx.hiddenSys_allowed]
    unfold ViewerCtx.allowed
    rw [hpool, hseat, h.voids, h.declaration]
  · rw [ViewerCtx.hiddenSys_cap, ViewerCtx.hiddenSys_cap]
    unfold ViewerCtx.capacity
    rw [hseat, h.played]

end PubTurn

/-- The deal with every hand moved `r` places. -/
def Deal.turn (ω : Deal) (r : Seat) : Deal where
  hands s := ω.hands (s - r)
  card_hands _ := ω.card_hands _
  disjoint _ _ hst := ω.disjoint _ _ fun h => hst (sub_left_injective h)

/-- PA-D11 (REACH-01A), on witnesses: turn the table by `r` seats, and use
any contract with the turned bidder and the same declaration. The same
tiles are again a legal prefix, and the turned viewer has the same hidden
cells (Math §7.13). -/
theorem LegalView.exists_turn {m m' : Seat} (h : LegalView m) (r : Seat)
    (hm : m' = m + r) (K : Contract) (hb : K.bidder = h.contract.bidder + r)
    (hδ : K.declaration = h.contract.declaration) :
    ∃ h' : LegalView m', h'.contract = K ∧ h'.hand0 = h.hand0
      ∧ h'.plays = h.plays ∧ h'.cells = h.cells := by
  subst hm
  obtain ⟨ω, hv, hds⟩ := h.legal
  have hplay : PlayTurn r (PlayState.init ω h.contract)
      (PlayState.init (ω.turn r) K) :=
    ⟨hδ, hb, rfl, fun s => by simp [PlayState.init, Deal.turn]⟩
  have hpub : PubTurn r (PubState.init h.contract) (PubState.init K) :=
    ⟨hδ, hb, rfl, fun _ => rfl, fun _ => rfl⟩
  exact ⟨⟨K, h.hand0, h.plays, ω.turn r, by simpa [Deal.turn] using hv,
    hplay.legalFrom hds⟩, rfl, rfl, rfl, (hpub.foldl h.plays).hiddenSys m h.hand0⟩

/-- PA-D11 (REACH-01A, viewer gauge): all four viewers have the same
reachable supports, so a support code need not say who is looking
(Math §7.13). -/
theorem reachableSupports_eq (m m' : Seat) :
    reachableSupports m = reachableSupports m' := by
  have hsub : ∀ m m' : Seat, reachableSupports m ⊆ reachableSupports m' := by
    rintro m m' _ ⟨h, rfl⟩
    obtain ⟨h', -, -, -, hcells⟩ := h.exists_turn (m' - m)
      (add_sub_cancel m m').symm
      { h.contract with bidder := h.contract.bidder + (m' - m) } rfl rfl
    exact ⟨h', congrArg CellSys.compile hcells⟩
  exact (hsub m m').antisymm (hsub m' m)

/-- `Reachable` asks nothing of the bid. Asking for a legal auction would
change no support: each reachable support occurs under a contract at 30
that wins a complete legal auction, for every auction configuration. -/
theorem exists_legal_auction (cfg : AuctionConfig) {m : Seat}
    {N : SupportNF (Fin 3) Domino} (hN : N ∈ reachableSupports m) :
    ∃ (h : LegalView m) (a : AuctionState) (w : Seat × Bid),
      h.code = N ∧ AuctionState.LegalAuction cfg a ∧ a.Complete
        ∧ a.result = some w
        ∧ Contract.ofBid w.1 w.2 h.contract.declaration = some h.contract := by
  obtain ⟨h, rfl⟩ := hN
  obtain ⟨h', hK, -, -, hcells⟩ := h.exists_turn 0 (add_zero m).symm
    ⟨h.contract.bidder, .point, 30, h.contract.declaration⟩
    (add_zero _).symm rfl
  have h0 : AuctionState.LegalAuction cfg ⟨h.contract.bidder - 1, []⟩ :=
    .init _
  have h1 : AuctionState.LegalAuction cfg
      ⟨h.contract.bidder - 1, [.point 30, .pass, .pass, .pass]⟩ :=
    .step (b := .pass) (.step (b := .pass) (.step (b := .pass)
      (.step (b := .point 30) h0
        ⟨by change 0 < 4; decide, le_rfl, by decide, trivial⟩)
      (by change 1 < 4; decide)) (by change 2 < 4; decide))
      (by change 3 < 4; decide)
  refine ⟨h', _, (h.contract.bidder, .point 30),
    congrArg CellSys.compile hcells, h1, rfl, ?_, ?_⟩
  · simp [AuctionState.result]
  · rw [hK]
    rfl

end Texas42
