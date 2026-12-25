/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.ResponseTree
import Zora.ResponsePolytope

/-!
# Convex-hull response semantics for finite response trees

This file supplies the geometric packaging of ZR-T41--ZR-T43 from
`02-ZORA-THEOREM-LEDGER.md`.  The pure response-range identities remain in
`Zora.ResponseTree`; here they are convexified over `ℚ`.
-/

namespace Zora
namespace ResponseTree

variable {Ξ : Type*}

/-- ZR-T41 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z3): a terminal response
polytope is the singleton containing its masked terminal reward. -/
theorem terminal_responsePolytope [DecidableEq Ξ] (live : Finset Ξ)
    (reward : Ξ → ℚ) :
    (terminalSystem live reward).responsePolytope =
      {maskedResponse live reward} := by
  rw [ResponseSystem.responsePolytope, ResponseSystem.responseSet,
    terminal_response_range, convexHull_singleton]

/-- The generating response set for one focal child, after applying the
parent node's live mask. -/
def focalChildResponseSet {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) (a : Action) :
    Set (Ξ → ℚ) :=
  Set.range fun policy : Policy a =>
    maskedResponse live ((child a).response policy)

/-- The rational response polytope of one masked focal child. -/
def focalChildPolytope {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) (a : Action) :
    Set (Ξ → ℚ) :=
  convexHull ℚ (focalChildResponseSet live Policy child a)

/-- Convexifying a union is unchanged if every member set is convexified
first. -/
theorem convexHull_iUnion_convexHull {ι E : Type*}
    [AddCommGroup E] [Module ℚ E] (t : ι → Set E) :
    convexHull ℚ (⋃ i, convexHull ℚ (t i)) =
      convexHull ℚ (⋃ i, t i) := by
  apply Set.Subset.antisymm
  · apply convexHull_min
    · apply Set.iUnion_subset
      intro i
      exact convexHull_mono (Set.subset_iUnion t i)
    · exact convex_convexHull ℚ _
  · apply convexHull_mono
    apply Set.iUnion_mono
    intro i
    exact subset_convexHull ℚ (t i)

/-- The focal pure-response range is the union of the masked child generating
sets. -/
theorem focal_responseSet_eq_iUnion {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) :
    (focalSystem live Policy child).responseSet =
      ⋃ a, focalChildResponseSet live Policy child a := by
  ext v
  rw [ResponseSystem.responseSet, mem_focal_response_range_iff]
  simp only [focalChildResponseSet, Set.mem_iUnion, Set.mem_range]
  constructor
  · rintro ⟨a, policy, rfl⟩
    exact ⟨a, policy, rfl⟩
  · rintro ⟨a, policy, rfl⟩
    exact ⟨a, policy, rfl⟩

/-- ZR-T42 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z3): the focal response
polytope is the convex hull of the union of its masked action-child
polytopes.  The one-action choice law is exactly the sigma policy type used by
`focalSystem`. -/
theorem focal_responsePolytope {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) :
    (focalSystem live Policy child).responsePolytope =
      convexHull ℚ (⋃ a, focalChildPolytope live Policy child a) := by
  rw [ResponseSystem.responsePolytope, focal_responseSet_eq_iUnion]
  exact (convexHull_iUnion_convexHull
    (fun a => focalChildResponseSet live Policy child a)).symm

/-- Restrict a child response to one public observation branch. -/
def publicBranchResponse {Observation : Type*}
    [DecidableEq Ξ] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation) (o : Observation)
    (v : Ξ → ℚ) : Ξ → ℚ :=
  fun ξ => if ξ ∈ live ∧ obs ξ = o then v ξ else 0

/-- The pure response set available on one public branch. -/
def publicBranchResponseSet {Observation : Type*}
    [DecidableEq Ξ] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o))
    (o : Observation) : Set (Ξ → ℚ) :=
  Set.range fun policy : Policy o =>
    publicBranchResponse live obs o ((child o).response policy)

/-- The rational response polytope available on one public branch. -/
def publicBranchPolytope {Observation : Type*}
    [DecidableEq Ξ] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o))
    (o : Observation) : Set (Ξ → ℚ) :=
  convexHull ℚ (publicBranchResponseSet live obs Policy child o)

/-- Paste branch-supported response vectors into one ambient response. -/
def pastePublic {Observation : Type*} (obs : Ξ → Observation)
    (branch : Observation → Ξ → ℚ) : Ξ → ℚ :=
  fun ξ => branch (obs ξ) ξ

/-- Public pasting is rational-linear in the branch response family. -/
theorem pastePublic_isLinearMap {Observation : Type*} (obs : Ξ → Observation) :
    IsLinearMap ℚ (pastePublic obs) := by
  apply IsLinearMap.mk
  · intro x y
    funext ξ
    rfl
  · intro c x
    funext ξ
    rfl

/-- Pure public responses are exactly pastings of independently selected
pure branch responses. -/
theorem public_responseSet_eq_paste_pi {Observation : Type*}
    [Fintype Observation] [DecidableEq Ξ] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o)) :
    (publicSystem live obs Policy child).responseSet =
      pastePublic obs ''
        Set.univ.pi (publicBranchResponseSet live obs Policy child) := by
  classical
  ext v
  constructor
  · rintro ⟨select, rfl⟩
    let branch : Observation → Ξ → ℚ := fun o =>
      publicBranchResponse live obs o ((child o).response (select o))
    refine ⟨branch, ?_, ?_⟩
    · intro o _
      exact ⟨select o, rfl⟩
    · funext ξ
      simp [pastePublic, branch, publicBranchResponse, publicSystem]
  · rintro ⟨branch, hbranch, rfl⟩
    have hbranch' : ∀ o, branch o ∈
        publicBranchResponseSet live obs Policy child o := by
      intro o
      exact hbranch o (Set.mem_univ o)
    choose select hselect using hbranch'
    refine ⟨select, ?_⟩
    funext ξ
    have hξ := congrFun (hselect (obs ξ)) ξ
    simp [pastePublic, publicBranchResponse, publicSystem] at hξ ⊢
    exact hξ

/-- ZR-T43 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z3): a public response
polytope is the linear pasting image of the Cartesian product of its branch
polytopes.  Finiteness of the observation type is the finite-product
hypothesis used by `convexHull_pi`; branch-policy independence is supplied by
the dependent product policy of `publicSystem`. -/
theorem public_responsePolytope_eq_paste_pi {Observation : Type*}
    [Fintype Observation] [DecidableEq Ξ] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o)) :
    (publicSystem live obs Policy child).responsePolytope =
      pastePublic obs ''
        Set.univ.pi (publicBranchPolytope live obs Policy child) := by
  rw [ResponseSystem.responsePolytope, public_responseSet_eq_paste_pi,
    ← (pastePublic_isLinearMap obs).image_convexHull,
    convexHull_pi]
  rfl

end ResponseTree
end Zora
