import Zora.FiniteResponse

/-!
# Finite pure-response tree operations

This module gives the pure-response semantics needed for theorem-ledger rows
ZR-T41--T43.  All response vectors live on one fixed ambient finite atom type.
Node support is represented by a `Finset` and values outside that support are
zeroed.

The public-observation constructor makes the load-bearing branch-independence
hypothesis true by construction: a pure public policy is a dependent function
selecting one continuation policy independently for every public branch.  The
convex-hull and Cartesian-product packaging is intentionally left to the later
response-polytope layer; the exact generating response sets are proved here.
-/

namespace Zora

namespace ResponseTree

variable {Ξ : Type*}

/-- Restrict a response vector to a live subset of the fixed ambient atoms. -/
def maskedResponse [DecidableEq Ξ] (live : Finset Ξ) (v : Ξ → ℚ) : Ξ → ℚ :=
  fun ξ ↦ if ξ ∈ live then v ξ else 0

@[simp]
theorem maskedResponse_apply [DecidableEq Ξ] (live : Finset Ξ) (v : Ξ → ℚ)
    (ξ : Ξ) :
    maskedResponse live v ξ = if ξ ∈ live then v ξ else 0 :=
  rfl

@[simp]
theorem maskedResponse_of_mem [DecidableEq Ξ] {live : Finset Ξ} {v : Ξ → ℚ}
    {ξ : Ξ} (hξ : ξ ∈ live) :
    maskedResponse live v ξ = v ξ := by
  simp [maskedResponse, hξ]

@[simp]
theorem maskedResponse_of_not_mem [DecidableEq Ξ] {live : Finset Ξ}
    {v : Ξ → ℚ} {ξ : Ξ} (hξ : ξ ∉ live) :
    maskedResponse live v ξ = 0 := by
  simp [maskedResponse, hξ]

/-- Restrict a finite weight to a live subset.  This is the weight-side dual
of `maskedResponse` and keeps all Bellman sums on the ambient atom type. -/
def restrictWeight [DecidableEq Ξ] (μ : FinWeight Ξ) (live : Finset Ξ) :
    FinWeight Ξ where
  mass ξ := if ξ ∈ live then μ.mass ξ else 0
  nonneg ξ := by
    split
    · exact μ.nonneg ξ
    · exact le_rfl

@[simp]
theorem restrictWeight_mass [DecidableEq Ξ] (μ : FinWeight Ξ)
    (live : Finset Ξ) (ξ : Ξ) :
    (restrictWeight μ live).mass ξ = if ξ ∈ live then μ.mass ξ else 0 :=
  rfl

/-- Weight restricted to one public observation branch inside the live set. -/
def branchWeight {Observation : Type*} [DecidableEq Ξ] [DecidableEq Observation]
    (μ : FinWeight Ξ) (live : Finset Ξ) (obs : Ξ → Observation)
    (o : Observation) : FinWeight Ξ where
  mass ξ := if ξ ∈ live ∧ obs ξ = o then μ.mass ξ else 0
  nonneg ξ := by
    split
    · exact μ.nonneg ξ
    · exact le_rfl

@[simp]
theorem branchWeight_mass {Observation : Type*} [DecidableEq Ξ]
    [DecidableEq Observation] (μ : FinWeight Ξ) (live : Finset Ξ)
    (obs : Ξ → Observation) (o : Observation) (ξ : Ξ) :
    (branchWeight μ live obs o).mass ξ =
      if ξ ∈ live ∧ obs ξ = o then μ.mass ξ else 0 :=
  rfl

/-- The one pure policy at a terminal node.  Its response is the declared
terminal reward on live atoms and zero elsewhere. -/
def terminalSystem [DecidableEq Ξ] (live : Finset Ξ) (reward : Ξ → ℚ) :
    ResponseSystem Ξ Unit where
  response _ := maskedResponse live reward

/-- **ZR-T41 (pure-response form).** The terminal pure-response set is a
singleton.  Convexifying this equality gives the terminal singleton polytope. -/
theorem terminal_response_range [DecidableEq Ξ] (live : Finset Ξ)
    (reward : Ξ → ℚ) :
    Set.range (terminalSystem live reward).response =
      {maskedResponse live reward} := by
  ext v
  constructor
  · rintro ⟨policy, rfl⟩
    simp [terminalSystem]
  · intro hv
    have hv' : v = maskedResponse live reward := by simpa using hv
    subst v
    exact ⟨(), rfl⟩

/-- A focal pure policy chooses one public legal action and then one policy in
that action's continuation family. -/
abbrev FocalPolicy {Action : Type*} (Policy : Action → Type*) :=
  Sigma Policy

/-- A focal composite policy exists when there is an action and every action
continuation family is inhabited. -/
noncomputable instance focalPolicyNonempty {Action : Type*} [Nonempty Action]
    (Policy : Action → Type*) [∀ a, Nonempty (Policy a)] :
    Nonempty (FocalPolicy Policy) := by
  let a : Action := Classical.choice (inferInstance : Nonempty Action)
  exact ⟨⟨a, Classical.choice (inferInstance : Nonempty (Policy a))⟩⟩

/-- Focal-node composition.  All children are pulled back to the same ambient
atom type; the parent live support is applied after choosing the child. -/
def focalSystem {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) :
    ResponseSystem Ξ (FocalPolicy Policy) where
  response ap := maskedResponse live ((child ap.1).response ap.2)

/-- **ZR-T42 (pure-response form).** Focal responses are exactly the union of
the action-child response families, pulled back and masked to the current live
support.  Convexifying both sides yields the focal convex-union theorem. -/
theorem mem_focal_response_range_iff {Action : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a)) (v : Ξ → ℚ) :
    v ∈ Set.range (focalSystem live Policy child).response ↔
      ∃ a, ∃ policy : Policy a,
        v = maskedResponse live ((child a).response policy) := by
  constructor
  · rintro ⟨⟨a, policy⟩, hv⟩
    exact ⟨a, policy, hv.symm⟩
  · rintro ⟨a, policy, rfl⟩
    exact ⟨⟨a, policy⟩, rfl⟩

/-- A pure policy after a public observation independently selects one
continuation policy for every distinguishable branch.  This dependent product
is the formal branchwise-pasting law required by ZR-T43. -/
abbrev PublicPolicy {Observation : Type*} (Policy : Observation → Type*) :=
  (o : Observation) → Policy o

/-- Public-observation composition on fixed ambient atoms.  The observation is
deterministic in the latent atom; each coordinate uses the independently chosen
policy for its observed branch. -/
def publicSystem {Observation : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o)) :
    ResponseSystem Ξ (PublicPolicy Policy) where
  response select ξ :=
    if ξ ∈ live then (child (obs ξ)).response (select (obs ξ)) ξ else 0

@[simp]
theorem publicSystem_response_apply {Observation : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o))
    (select : PublicPolicy Policy) (ξ : Ξ) :
    (publicSystem live obs Policy child).response select ξ =
      if ξ ∈ live then (child (obs ξ)).response (select (obs ξ)) ξ else 0 :=
  rfl

/-- **ZR-T43 (pure-response form).** A public-node response is attainable iff
it is obtained by branchwise pasting of independently attainable child
responses.  No unrestricted-policy closure assumption is hidden: the selector
itself is the branchwise dependent product. -/
theorem mem_public_response_range_iff {Observation : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (Policy : Observation → Type*)
    (child : (o : Observation) → ResponseSystem Ξ (Policy o)) (v : Ξ → ℚ) :
    v ∈ Set.range (publicSystem live obs Policy child).response ↔
      ∃ select : PublicPolicy Policy,
        ∀ ξ, v ξ =
          if ξ ∈ live then
            (child (obs ξ)).response (select (obs ξ)) ξ
          else 0 := by
  constructor
  · rintro ⟨select, hv⟩
    refine ⟨select, ?_⟩
    intro ξ
    rw [← hv]
    rfl
  · rintro ⟨select, hv⟩
    refine ⟨select, ?_⟩
    funext ξ
    exact (hv ξ).symm

#print axioms terminal_response_range
#print axioms mem_focal_response_range_iff
#print axioms mem_public_response_range_iff

end ResponseTree

end Zora
