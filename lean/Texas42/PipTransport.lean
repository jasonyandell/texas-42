/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.ReachabilityWitness
import Texas42.Transport

/-!
# Texas 42 — the seven pip trumps reach the same supports, up to a relabeling

Exchange item x:004. The pip transport `f_{t,u}` sends pip `t` to `u` and
keeps the order of the six other pips. It carries the effective suits, the
led suit and every trick comparison from trump `t` to trump `u`. It does not
keep the counts, so it is a symmetry of the play and not of the score.

* `RuleIso`: a relabeling of tiles and suits that keeps those three things.
  `pipIso t u` is one, for all 49 pairs.
* `nonempty_ruleIso_iff`: up to such a relabeling the nine declarations have
  exactly three sets of rules.
* `RuleIso.exists_view`: a rule isomorphism carries every legal view to a
  legal view, with its hidden cells relabeled.
* `RuleIso.supportsUnder_eq`: so it carries the reachable supports under one
  declaration exactly onto those under the other.
* `supportsUnder_pip`: `f_{t,u}(R_t) = R_u`; `ncard_supportsUnder_pip`: equal
  counts; `pipTransport_trans`: the transports compose.
* `sum_ncard_supportsUnder`: the count tagged by declaration is
  `7 · |R_0| + |R_DT| + |R_NT|`.
-/

namespace Texas42

/-! ## Relabeling the pips of a tile -/

namespace Domino

theorem ofPips_comm (a b : Pip) : ofPips a b = ofPips b a := by
  revert a b; decide

theorem mapPips_ofPips (σ : Equiv.Perm Pip) (a b : Pip) :
    (ofPips a b).mapPips σ = ofPips (σ a) (σ b) := by
  by_cases h : b ≤ a
  · rw [ofPips, dif_pos h]; rfl
  · rw [ofPips, dif_neg h]; exact ofPips_comm _ _

/-- A pip permutation permutes the 28 dominoes. -/
def permOfPips (σ : Equiv.Perm Pip) : Equiv.Perm Domino where
  toFun := mapPips σ
  invFun := mapPips σ.symm
  left_inv d := by
    change mapPips σ.symm (ofPips _ _) = d
    rw [mapPips_ofPips, σ.symm_apply_apply, σ.symm_apply_apply]
    exact dif_pos d.le
  right_inv d := by
    change mapPips σ (ofPips _ _) = d
    rw [mapPips_ofPips, σ.apply_symm_apply, σ.apply_symm_apply]
    exact dif_pos d.le

theorem permOfPips_trans (σ τ : Equiv.Perm Pip) :
    (permOfPips σ).trans (permOfPips τ) = permOfPips (σ.trans τ) :=
  Equiv.ext fun _ => mapPips_ofPips τ _ _

end Domino

/-- A pip permutation permutes the eight led contexts and fixes the called
suit. -/
def Suit.permOfPips (σ : Equiv.Perm Pip) : Equiv.Perm Suit where
  toFun := Suit.mapPips σ
  invFun := Suit.mapPips σ.symm
  left_inv q := by cases q <;> simp [Suit.mapPips]
  right_inv q := by cases q <;> simp [Suit.mapPips]

/-! ## Rule isomorphisms -/

/-- A relabeling of tiles and suits that carries the follow rule, the led
suit and every trick comparison of declaration `δ` to those of `δ'`. Counts
are left out. -/
structure RuleIso (δ δ' : Declaration) where
  tile : Equiv.Perm Domino
  suit : Equiv.Perm Suit
  effMem : ∀ d q, δ'.effMem (tile d) (suit q) ↔ δ.effMem d q
  ledSuit : ∀ d, δ'.ledSuit (tile d) = suit (δ.ledSuit d)
  beats : ∀ q d e, δ'.Beats (suit q) (tile d) (tile e) ↔ δ.Beats q d e

namespace RuleIso

variable {δ δ' δ'' : Declaration}

def symm (f : RuleIso δ δ') : RuleIso δ' δ where
  tile := f.tile.symm
  suit := f.suit.symm
  effMem d q := by simpa using (f.effMem (f.tile.symm d) (f.suit.symm q)).symm
  ledSuit d := by
    simpa using (congrArg f.suit.symm (f.ledSuit (f.tile.symm d))).symm
  beats q d e := by
    simpa using
      (f.beats (f.suit.symm q) (f.tile.symm d) (f.tile.symm e)).symm

def trans (f : RuleIso δ δ') (g : RuleIso δ' δ'') : RuleIso δ δ'' where
  tile := f.tile.trans g.tile
  suit := f.suit.trans g.suit
  effMem d q := (g.effMem _ _).trans (f.effMem d q)
  ledSuit d := (g.ledSuit _).trans (congrArg g.suit (f.ledSuit d))
  beats q d e := (g.beats _ _ _).trans (f.beats q d e)

end RuleIso

/-! ## The order-preserving pip transport -/

/-- The pip transport `f_{t,u}`: `t` goes to `u`, and the other six pips keep
their order. -/
def pipTransport (t u : Pip) : Equiv.Perm Pip :=
  (finSuccEquiv' t).trans (finSuccEquiv' u).symm

@[simp] theorem pipTransport_self_apply (t u : Pip) :
    pipTransport t u t = u := by
  simp [pipTransport]

/-- The transport is strictly increasing off the trump pip. -/
theorem pipTransport_lt : ∀ t u a b : Pip, a ≠ t → b ≠ t →
    (pipTransport t u a < pipTransport t u b ↔ a < b) := by
  decide +kernel

theorem pipTransport_symm (t u : Pip) :
    (pipTransport t u).symm = pipTransport u t := rfl

/-- The cocycle identity `f_{u,v} ∘ f_{t,u} = f_{t,v}`. -/
theorem pipTransport_trans (t u v : Pip) :
    (pipTransport t u).trans (pipTransport u v) = pipTransport t v := by
  ext a
  simp [pipTransport]

/-- Trump `t` to trump `0`, checked on every suit and pair of tiles. -/
def pipIsoZero (t : Pip) : RuleIso (.pip t) (.pip 0) where
  tile := Domino.permOfPips (pipTransport t 0)
  suit := Suit.permOfPips (pipTransport t 0)
  effMem := by revert t; decide +kernel
  ledSuit := by revert t; decide +kernel
  beats := by revert t; decide +kernel

/-- Exchange item x:004: `f_{t,u}` is a rule isomorphism from trump `t` to
trump `u`, for all 49 pairs. The way there goes through trump `0`. -/
def pipIso (t u : Pip) : RuleIso (.pip t) (.pip u) :=
  (pipIsoZero t).trans (pipIsoZero u).symm

theorem pipIso_tile (t u : Pip) :
    (pipIso t u).tile = Domino.permOfPips (pipTransport t u) := by
  rw [← pipTransport_trans t 0 u, ← Domino.permOfPips_trans]
  rfl

theorem pipIso_suit (t u : Pip) :
    (pipIso t u).suit = Suit.permOfPips (pipTransport t u) := by
  ext q
  rw [← pipTransport_trans t 0 u]
  cases q <;> rfl

/-! ### Exactly three classes -/

/-- A rule isomorphism keeps the number of tiles in each effective suit. -/
theorem RuleIso.card_effSuit {δ δ' : Declaration} (f : RuleIso δ δ')
    (q : Suit) : (δ'.effSuit (f.suit q)).card = (δ.effSuit q).card := by
  have h : δ'.effSuit (f.suit q)
      = (δ.effSuit q).map f.tile.toEmbedding := by
    ext x
    rw [Finset.mem_map_equiv, Declaration.mem_effSuit, Declaration.mem_effSuit,
      ← f.effMem, Equiv.apply_symm_apply]
  rw [h, Finset.card_map]

/-- How many effective suits have `n` tiles. -/
def Declaration.suitsOfSize (δ : Declaration) (n : ℕ) : ℕ :=
  (Finset.univ.filter fun q => (δ.effSuit q).card = n).card

theorem RuleIso.suitsOfSize_eq {δ δ' : Declaration} (f : RuleIso δ δ')
    (n : ℕ) : δ'.suitsOfSize n = δ.suitsOfSize n :=
  (Finset.card_equiv f.suit fun q => by
    simp only [Finset.mem_filter_univ, f.card_effSuit]).symm

/-- ALG-23: the nine declarations have exactly three sets of rules, up to
relabeling: the pip trumps, doubles-trump and no-trump. No-trump alone has
seven suits of seven tiles, and doubles-trump alone has no empty suit. -/
theorem nonempty_ruleIso_iff (δ δ' : Declaration) :
    Nonempty (RuleIso δ δ')
      ↔ δ = δ' ∨ ∃ t u, δ = .pip t ∧ δ' = .pip u := by
  constructor
  · rintro ⟨f⟩
    have key : ∀ δ δ' : Declaration, δ'.suitsOfSize 7 = δ.suitsOfSize 7 →
        δ'.suitsOfSize 0 = δ.suitsOfSize 0 →
        δ = δ' ∨ ∃ t u, δ = .pip t ∧ δ' = .pip u := by
      decide +kernel
    exact key δ δ' (f.suitsOfSize_eq 7) (f.suitsOfSize_eq 0)
  · rintro (rfl | ⟨t, u, rfl, rfl⟩)
    · exact ⟨⟨1, 1, fun _ _ => Iff.rfl, fun _ => rfl, fun _ _ _ => Iff.rfl⟩⟩
    · exact ⟨pipIso t u⟩

/-! ## Relabeling the tiles of a cell system -/

namespace CellSys

variable {H α β : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α] [Fintype β] [DecidableEq β]

/-- The cell system with its tiles relabeled. -/
def map (C : CellSys H α) (e : α ≃ β) : CellSys H β where
  pool := C.pool.map e.toEmbedding
  allowed h := (C.allowed h).map e.toEmbedding
  cap := C.cap

theorem isWorld_map (C : CellSys H α) (e : α ≃ β) (A : H → Finset α) :
    (C.map e).IsWorld (fun h => (A h).map e.toEmbedding) ↔ C.IsWorld A := by
  have hU : (Finset.univ.biUnion fun h => (A h).map e.toEmbedding)
      = (Finset.univ.biUnion A).map e.toEmbedding := by
    ext x; simp [Finset.mem_map_equiv]
  unfold IsWorld map
  simp only [Finset.map_subset_map, Finset.card_map, Finset.disjoint_map, hU,
    Finset.map_inj]

variable (C : CellSys H α) (e : α ≃ β)

theorem marginal_map (h : H) :
    (C.map e).marginal h = (C.marginal h).map e.toEmbedding := by
  ext x
  rw [Finset.mem_map_equiv]
  unfold marginal
  rw [Finset.mem_filter, Finset.mem_filter]
  refine and_congr Finset.mem_map_equiv ?_
  constructor
  · rintro ⟨A, hA, hx⟩
    have hback : (fun h => ((A h).map e.symm.toEmbedding).map e.toEmbedding)
        = A := by
      funext h; ext y; simp [Finset.mem_map_equiv]
    exact ⟨fun h => (A h).map e.symm.toEmbedding,
      (C.isWorld_map e _).mp (hback.symm ▸ hA),
      by simpa [Finset.mem_map_equiv] using hx⟩
  · rintro ⟨A, hA, hx⟩
    exact ⟨_, (C.isWorld_map e A).mpr hA, Finset.mem_map_equiv.mpr hx⟩

theorem holders_map (x : β) :
    (C.map e).holders x = C.holders (e.symm x) := by
  ext s
  rw [mem_holders, mem_holders, marginal_map, Finset.mem_map_equiv]

theorem certain_map (s : H) :
    (C.map e).certain s = (C.certain s).map e.toEmbedding := by
  ext x
  rw [Finset.mem_map_equiv, mem_certain, mem_certain, holders_map]
  exact and_congr_left' Finset.mem_map_equiv

theorem amb_map : (C.map e).amb = C.amb.map e.toEmbedding := by
  ext x
  simp only [amb, certain_map, Finset.mem_sdiff, Finset.mem_biUnion,
    Finset.mem_univ, true_and, Finset.mem_map_equiv]
  exact and_congr_left' Finset.mem_map_equiv

theorem resid_map : (C.map e).resid = C.resid := by
  funext s
  unfold resid
  rw [certain_map, Finset.card_map]
  rfl

theorem active_map : (C.map e).active = C.active := by
  ext s
  rw [mem_active, mem_active, resid_map]

end CellSys

namespace SupportNF

variable {H α β : Type} [Fintype H] [DecidableEq H] [Fintype α]
  [DecidableEq α] [Fintype β] [DecidableEq β]

/-- The normal form with its tiles relabeled. -/
def map (N : SupportNF H α) (e : α ≃ β) : SupportNF H β where
  certain h := (N.certain h).map e.toEmbedding
  amb := N.amb.map e.toEmbedding
  resid := N.resid
  excl x := N.excl (e.symm x)

theorem map_symm_map (N : SupportNF H α) (e : α ≃ β) :
    (N.map e).map e.symm = N := by
  cases N
  simp [map, Finset.map_map]

theorem map_injective (e : α ≃ β) :
    Function.Injective fun N : SupportNF H α => N.map e := fun N N' h => by
  rw [← N.map_symm_map e, ← N'.map_symm_map e]
  exact congrArg (fun M => M.map e.symm) h

end SupportNF

/-- The normal form commutes with a relabeling of the tiles. -/
theorem CellSys.compile_map {H α β : Type} [Fintype H] [DecidableEq H]
    [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]
    (C : CellSys H α) (e : α ≃ β) :
    (C.map e).compile = C.compile.map e := by
  unfold compile SupportNF.map
  simp only [SupportNF.mk.injEq]
  refine ⟨funext (C.certain_map e), C.amb_map e, C.resid_map e,
    funext fun x => ?_⟩
  have hx : x ∈ (C.map e).amb ↔ e.symm x ∈ C.amb := by
    rw [amb_map, Finset.mem_map_equiv]
  simp only [hx, active_map, holders_map]

/-! ## A rule isomorphism carries the play -/

namespace RuleIso

variable {δ δ' : Declaration} (f : RuleIso δ δ')

/-- Relabel a set of tiles. -/
def tiles (S : Finset Domino) : Finset Domino := S.map f.tile.toEmbedding

/-- Relabel the tiles of a trick; the seats stay. -/
def trick (l : List (Seat × Domino)) : List (Seat × Domino) :=
  l.map fun p => (p.1, f.tile p.2)

theorem mem_tiles {S : Finset Domino} {d : Domino} :
    f.tile d ∈ f.tiles S ↔ d ∈ S := Finset.mem_map' _

theorem tiles_erase (S : Finset Domino) (d : Domino) :
    (f.tiles S).erase (f.tile d) = f.tiles (S.erase d) :=
  (Finset.map_erase _ _ _).symm

theorem tiles_insert (S : Finset Domino) (d : Domino) :
    insert (f.tile d) (f.tiles S) = f.tiles (insert d S) :=
  (Finset.map_insert _ _ _).symm

theorem tiles_sdiff (S T : Finset Domino) :
    f.tiles S \ f.tiles T = f.tiles (S \ T) := (Finset.map_sdiff _ _).symm

theorem tiles_union (S T : Finset Domino) :
    f.tiles S ∪ f.tiles T = f.tiles (S ∪ T) := (Finset.map_union _ _).symm

theorem tiles_univ : f.tiles Finset.univ = Finset.univ :=
  Finset.map_univ_equiv _

theorem tiles_biUnion {ι : Type} [DecidableEq ι] (s : Finset ι)
    (A : ι → Finset Domino) :
    s.biUnion (fun i => f.tiles (A i)) = f.tiles (s.biUnion A) := by
  ext x; simp [tiles, Finset.mem_map_equiv]

theorem trick_snoc (l : List (Seat × Domino)) (s : Seat) (d : Domino) :
    f.trick l ++ [(s, f.tile d)] = f.trick (l ++ [(s, d)]) := by
  simp [trick]

theorem length_trick (l : List (Seat × Domino)) :
    (f.trick l).length = l.length := List.length_map _

/-- The same seat wins the relabeled trick. -/
theorem trickWinner_trick (l : List (Seat × Domino)) :
    PlayState.trickWinner δ' (f.trick l) = PlayState.trickWinner δ l := by
  rcases l with - | ⟨⟨s0, d0⟩, rest⟩
  · rfl
  have key : ∀ (l : List (Seat × Domino)) (acc : Seat × Domino),
      (f.trick l).foldl
        (fun acc p => if δ'.key (δ'.ledSuit (f.tile d0)) acc.2
          < δ'.key (δ'.ledSuit (f.tile d0)) p.2 then p else acc)
        (acc.1, f.tile acc.2)
      = (fun p : Seat × Domino => (p.1, f.tile p.2)) (l.foldl
        (fun acc p => if δ.key (δ.ledSuit d0) acc.2
          < δ.key (δ.ledSuit d0) p.2 then p else acc) acc) := by
    intro l
    induction l with
    | nil => exact fun _ => rfl
    | cons p l ih =>
        intro acc
        have hb := f.beats (δ.ledSuit d0) acc.2 p.2
        rw [← f.ledSuit] at hb
        unfold Declaration.Beats at hb
        simp only [trick, List.map_cons, List.foldl_cons, hb]
        split_ifs
        · exact ih p
        · exact ih acc
  have hwin := congrArg Prod.fst (key ((s0, d0) :: rest) (s0, d0))
  exact hwin

/-- `Y` is `X` with every tile relabeled. -/
structure PlayMap (X Y : PlayState) : Prop where
  source : X.declaration = δ
  target : Y.declaration = δ'
  leader : Y.leader = X.leader
  trick : Y.trick = f.trick X.trick
  hands : ∀ s, Y.hands s = f.tiles (X.hands s)

/-- `Q` is `P` with every tile and void suit relabeled. -/
structure PubMap (P Q : PubState) : Prop where
  source : P.declaration = δ
  target : Q.declaration = δ'
  leader : Q.leader = P.leader
  trick : Q.trick = f.trick P.trick
  played : ∀ s, Q.played s = f.tiles (P.played s)
  voids : ∀ s, Q.voids s = (P.voids s).map f.suit.toEmbedding

variable {f}

namespace PlayMap

variable {X Y : PlayState}

theorem actor (h : f.PlayMap X Y) : Y.actor = X.actor := by
  unfold PlayState.actor
  rw [h.leader, h.trick, length_trick]

theorem legalSet (h : f.PlayMap X Y) : Y.legalSet = f.tiles X.legalSet := by
  have hhand : Y.hands Y.actor = f.tiles (X.hands X.actor) := by
    rw [h.actor, h.hands]
  have hfollow : ∀ d0, Y.followSet (f.tile d0) = f.tiles (X.followSet d0) := by
    intro d0
    unfold PlayState.followSet
    rw [hhand, h.source, h.target, f.ledSuit]
    ext x
    obtain ⟨d, rfl⟩ := f.tile.surjective x
    rw [Finset.mem_filter, f.mem_tiles, f.mem_tiles, Finset.mem_filter,
      f.effMem]
  unfold PlayState.legalSet
  rw [h.trick]
  rcases X.trick with - | ⟨⟨s0, d0⟩, rest⟩
  · exact hhand
  · simp only [RuleIso.trick, List.map_cons, List.head?_cons, hfollow, hhand]
    simp only [tiles, Finset.map_nonempty]
    split_ifs <;> rfl

theorem step (h : f.PlayMap X Y) (d : Domino) :
    f.PlayMap (X.step d) (Y.step (f.tile d)) := by
  have hlen : Y.trick.length = X.trick.length := by
    rw [h.trick, length_trick]
  have hsource : (X.step d).declaration = δ :=
    (X.step_declaration d).trans h.source
  have htarget : (Y.step (f.tile d)).declaration = δ' :=
    (Y.step_declaration _).trans h.target
  have hhands : ∀ s, (Y.step (f.tile d)).hands s
      = f.tiles ((X.step d).hands s) := by
    intro s
    rw [PlayState.step_hands, PlayState.step_hands]
    unfold PlayState.handsAfter
    rw [h.actor]
    rcases eq_or_ne s X.actor with rfl | hs
    · rw [Function.update_self, Function.update_self, h.hands, tiles_erase]
    · rw [Function.update_of_ne hs, Function.update_of_ne hs, h.hands]
  by_cases h3 : X.trick.length = 3
  · refine ⟨hsource, htarget, ?_, ?_, hhands⟩
    · rw [Y.step_leader_complete _ (hlen.trans h3),
        X.step_leader_complete d h3, h.trick, h.actor, h.source, h.target,
        trick_snoc, trickWinner_trick]
    · rw [Y.step_trick_complete _ (hlen.trans h3), X.step_trick_complete d h3]
      rfl
  · have h3' : Y.trick.length ≠ 3 := fun hc => h3 (hlen.symm.trans hc)
    refine ⟨hsource, htarget, ?_, ?_, hhands⟩
    · rw [Y.step_leader_incomplete _ h3', X.step_leader_incomplete d h3,
        h.leader]
    · rw [Y.step_trick_incomplete _ h3', X.step_trick_incomplete d h3,
        h.trick, h.actor, trick_snoc]

/-- A line is legal exactly when the relabeled line is. -/
theorem legalFrom_iff (h : f.PlayMap X Y) (ds : List Domino) :
    Y.LegalFrom (ds.map f.tile) ↔ X.LegalFrom ds := by
  induction ds generalizing X Y with
  | nil => exact Iff.rfl
  | cons d ds ih =>
      exact and_congr (by rw [h.legalSet, mem_tiles]) (ih (h.step d))

end PlayMap

namespace PubMap

variable {P Q : PubState}

theorem actor (h : f.PubMap P Q) : Q.actor = P.actor := by
  unfold PubState.actor
  rw [h.leader, h.trick, length_trick]

theorem step (h : f.PubMap P Q) (d : Domino) :
    f.PubMap (P.step d) (Q.step (f.tile d)) := by
  have hlen : Q.trick.length = P.trick.length := by
    rw [h.trick, length_trick]
  refine ⟨h.source, h.target, ?_, ?_, ?_, ?_⟩
  · change (if Q.trick.length = 3 then _ else Q.leader)
      = if P.trick.length = 3 then _ else P.leader
    rw [hlen, h.trick, h.actor, h.source, h.target, h.leader, trick_snoc,
      trickWinner_trick]
  · change (if Q.trick.length = 3 then [] else _)
      = f.trick (if P.trick.length = 3 then [] else _)
    rw [hlen, h.trick, h.actor, trick_snoc]
    split_ifs <;> rfl
  · intro s
    rw [PubState.step_played, PubState.step_played, h.actor]
    rcases eq_or_ne s P.actor with rfl | hs
    · rw [Function.update_self, Function.update_self, h.played, tiles_insert]
    · rw [Function.update_of_ne hs, Function.update_of_ne hs, h.played]
  · intro s
    rw [PubState.step_voids, PubState.step_voids]
    unfold PubState.voidsAfter
    rw [h.trick, h.source, h.target, h.actor]
    rcases P.trick with - | ⟨⟨s0, d0⟩, rest⟩
    · exact h.voids s
    · simp only [RuleIso.trick, List.map_cons, List.head?_cons, f.ledSuit,
        f.effMem]
      split_ifs
      · exact h.voids s
      · rcases eq_or_ne s P.actor with rfl | hs
        · rw [Function.update_self, Function.update_self, h.voids,
            Finset.map_insert]
          rfl
        · rw [Function.update_of_ne hs, Function.update_of_ne hs, h.voids]

theorem foldl (h : f.PubMap P Q) (ds : List Domino) :
    f.PubMap (ds.foldl PubState.step P)
      ((ds.map f.tile).foldl PubState.step Q) := by
  induction ds generalizing P Q with
  | nil => exact h
  | cons d ds ih => exact ih (h.step d)

/-- The viewer with the relabeled hand derives the relabeled cells. -/
theorem hiddenSys (h : f.PubMap P Q) (m : Seat) (hand0 : Finset Domino) :
    ViewerCtx.hiddenSys ⟨m, f.tiles hand0⟩ Q
      = (ViewerCtx.hiddenSys ⟨m, hand0⟩ P).map f.tile := by
  have hpool : ViewerCtx.pool ⟨m, f.tiles hand0⟩ Q
      = f.tiles (ViewerCtx.pool ⟨m, hand0⟩ P) := by
    unfold ViewerCtx.pool ViewerCtx.hand
    rw [funext h.played, tiles_biUnion, tiles_sdiff, tiles_union,
      ← tiles_sdiff, tiles_univ]
  have hsuit : ∀ q, δ'.effSuit (f.suit q) = f.tiles (δ.effSuit q) := by
    intro q
    ext x
    obtain ⟨d, rfl⟩ := f.tile.surjective x
    rw [mem_tiles, Declaration.mem_effSuit, Declaration.mem_effSuit, f.effMem]
  refine CellSys.cellSys_ext hpool (funext fun i => ?_) (funext fun i => ?_)
  · change _ = f.tiles ((ViewerCtx.hiddenSys ⟨m, hand0⟩ P).allowed i)
    rw [ViewerCtx.hiddenSys_allowed, ViewerCtx.hiddenSys_allowed]
    unfold ViewerCtx.allowed
    rw [hpool, h.voids, h.source, h.target, ← tiles_sdiff, ← tiles_biUnion]
    congr 1
    ext x
    simp only [Finset.mem_biUnion, Finset.mem_map, Equiv.coe_toEmbedding,
      exists_exists_and_eq_and, hsuit]
  · change _ = (ViewerCtx.hiddenSys ⟨m, hand0⟩ P).cap i
    rw [ViewerCtx.hiddenSys_cap, ViewerCtx.hiddenSys_cap]
    unfold ViewerCtx.capacity
    rw [h.played, tiles, Finset.card_map]

end PubMap

end RuleIso

/-- The deal with every tile relabeled. -/
def Deal.relabel (ω : Deal) (e : Equiv.Perm Domino) : Deal where
  hands s := (ω.hands s).map e.toEmbedding
  card_hands s := (Finset.card_map _).trans (ω.card_hands s)
  disjoint s t hst := (Finset.disjoint_map _).mpr (ω.disjoint s t hst)

/-! ## The reachable supports of one declaration -/

/-- The supports viewer `m` can reach when `δ` is the declaration. -/
def supportsUnder (m : Seat) (δ : Declaration) :
    Set (SupportNF (Fin 3) Domino) :=
  {N | ∃ h : LegalView m, h.contract.declaration = δ ∧ h.code = N}

theorem finite_supportsUnder (m : Seat) (δ : Declaration) :
    (supportsUnder m δ).Finite :=
  (finite_reachableSupports m).subset fun _ ⟨h, _, hN⟩ => ⟨h, hN⟩

theorem iUnion_supportsUnder (m : Seat) :
    ⋃ δ, supportsUnder m δ = reachableSupports m := by
  ext N
  simp [supportsUnder, reachableSupports]

namespace RuleIso

variable {δ δ' : Declaration} (f : RuleIso δ δ')

/-- A rule isomorphism carries each legal view to a legal view: same bidder
and bid, relabeled hand and line, relabeled hidden cells. -/
theorem exists_view {m : Seat} (h : LegalView m)
    (hδ : h.contract.declaration = δ) :
    ∃ h' : LegalView m, h'.contract = { h.contract with declaration := δ' }
      ∧ h'.hand0 = f.tiles h.hand0 ∧ h'.plays = h.plays.map f.tile
      ∧ h'.cells = h.cells.map f.tile := by
  obtain ⟨ω, hv, hds⟩ := h.legal
  let K : Contract := { h.contract with declaration := δ' }
  have hplay : f.PlayMap (PlayState.init ω h.contract)
      (PlayState.init (ω.relabel f.tile) K) :=
    ⟨hδ, rfl, rfl, rfl, fun _ => rfl⟩
  have hpub : f.PubMap (PubState.init h.contract) (PubState.init K) :=
    ⟨hδ, rfl, rfl, rfl, fun _ => rfl, fun _ => rfl⟩
  exact ⟨⟨K, f.tiles h.hand0, h.plays.map f.tile, ω.relabel f.tile,
    congrArg f.tiles hv, (hplay.legalFrom_iff _).mpr hds⟩, rfl, rfl, rfl,
    (hpub.foldl h.plays).hiddenSys m h.hand0⟩

theorem map_mem {m : Seat} {N : SupportNF (Fin 3) Domino}
    (hN : N ∈ supportsUnder m δ) : N.map f.tile ∈ supportsUnder m δ' := by
  obtain ⟨h, hδ, rfl⟩ := hN
  obtain ⟨h', hK, -, -, hcells⟩ := f.exists_view h hδ
  exact ⟨h', congrArg Contract.declaration hK,
    (congrArg CellSys.compile hcells).trans (h.cells.compile_map f.tile)⟩

/-- Two declarations with isomorphic rules reach the same supports, up to the
relabeling of the tiles. -/
theorem supportsUnder_eq (m : Seat) :
    supportsUnder m δ' = (fun N => N.map f.tile) '' supportsUnder m δ := by
  refine Set.Subset.antisymm (fun N hN => ?_) ?_
  · exact ⟨_, f.symm.map_mem hN, N.map_symm_map f.tile.symm⟩
  · rintro _ ⟨N, hN, rfl⟩
    exact f.map_mem hN

end RuleIso

/-! ## The seven pip trumps -/

/-- Exchange item x:004, `f_{t,u}(R_t) = R_u`: the pip transport carries the
supports reachable under trump `t` exactly onto those under trump `u`. -/
theorem supportsUnder_pip (m : Seat) (t u : Pip) :
    supportsUnder m (.pip u)
      = (fun N => N.map (Domino.permOfPips (pipTransport t u)))
          '' supportsUnder m (.pip t) := by
  rw [← pipIso_tile]
  exact (pipIso t u).supportsUnder_eq m

/-- The same as a bijection. -/
theorem bijOn_supportsUnder_pip (m : Seat) (t u : Pip) :
    Set.BijOn (fun N => N.map (Domino.permOfPips (pipTransport t u)))
      (supportsUnder m (.pip t)) (supportsUnder m (.pip u)) := by
  rw [supportsUnder_pip m t u]
  exact (SupportNF.map_injective _).injOn.bijOn_image

/-- Every pip trump reaches equally many supports. -/
theorem ncard_supportsUnder_pip (m : Seat) (t u : Pip) :
    (supportsUnder m (.pip t)).ncard = (supportsUnder m (.pip u)).ncard := by
  rw [supportsUnder_pip m t u,
    Set.ncard_image_of_injective _ (SupportNF.map_injective _)]

/-- The count tagged by declaration needs three classes and not nine: any one
pip trump, doubles-trump and no-trump. -/
theorem sum_ncard_supportsUnder (m : Seat) (t : Pip) :
    ∑ δ, (supportsUnder m δ).ncard
      = 7 * (supportsUnder m (.pip t)).ncard
        + (supportsUnder m .doubles).ncard
        + (supportsUnder m .notrump).ncard := by
  have huniv : (Finset.univ : Finset Declaration)
      = insert .doubles (insert .notrump
        (Finset.univ.image Declaration.pip)) := by decide
  rw [huniv, Finset.sum_insert (by decide), Finset.sum_insert (by decide),
    Finset.sum_image (fun _ _ _ _ h => Declaration.pip.inj h),
    Finset.sum_congr rfl fun u _ => ncard_supportsUnder_pip m u t]
  simp
  ring

/-- Without tags the seven classes overlap, so three counts bound the whole
image. -/
theorem ncard_reachableSupports_le_classes (m : Seat) (t : Pip) :
    (reachableSupports m).ncard
      ≤ 7 * (supportsUnder m (.pip t)).ncard
        + (supportsUnder m .doubles).ncard
        + (supportsUnder m .notrump).ncard := by
  rw [← sum_ncard_supportsUnder, ← iUnion_supportsUnder]
  exact Set.ncard_iUnion_le_of_fintype _

end Texas42
