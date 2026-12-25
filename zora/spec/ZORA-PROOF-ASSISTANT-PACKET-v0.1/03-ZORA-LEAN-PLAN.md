# Zora — Lean 4 formalization plan v0.1

## 1. Architectural ruling

Create Zora as a separate Lean namespace and library.

```text
lean/
  Zora.lean
  Zora/
    FiniteResponse.lean
    Quotient.lean
    Salvation.lean
    Blocker.lean
    ResponsePolytope.lean
    SalvationCorner.lean
    Signature.lean
    SignatureSalvation.lean
    Revelation.lean
    ResponseTree.lean
    Bellman.lean
    Grammar.lean
    NormalFan.lean
    DecisionQuotient.lean
    Pivotal.lean
    Threshold.lean
    ModelBelief.lean
    ModelFactor.lean
    CertifiedRegret.lean
    Substitution.lean
    Tower.lean
    Fixtures.lean
    AxiomAudit.lean

  Texas42/
    ... existing modules ...
    ZoraInstance.lean       # later; imports Zora and Texas42.Strategic
```

Recommended `lakefile.toml` addition:

```toml
[[lean_lib]]
name = "Zora"
```

Do not move, rename, or generalize `Texas42.Strategic` during the first Zora tranches. Prove the independent core first. Add a bridge later. This preserves the existing kernel receipts and prevents a mathematical extraction project from becoming a repository-wide refactor.

## 2. Dependency fence

Core Zora modules may import mathlib but must not import `Texas42.*`.

`Texas42.ZoraInstance` may import both:

```lean
import Zora
import Texas42.Strategic
```

This gives a one-way dependency:

```text
Zora  ←  Texas42.ZoraInstance
```

not:

```text
Texas42  ←→  Zora
```

## 3. Formal scalar choice

Use exact rational weights and responses in the finite algebraic core.

```lean
abbrev Weight (Ξ : Type*) := Ξ → ℚ
abbrev Response (Ξ : Type*) := Ξ → ℚ
```

Attach nonnegativity as a predicate or structure:

```lean
structure FinWeight (Ξ : Type*) [Fintype Ξ] where
  mass : Ξ → ℚ
  nonneg : ∀ ξ, 0 ≤ mass ξ
```

Normalization is optional:

```lean
def FinWeight.total (μ : FinWeight Ξ) : ℚ := ∑ ξ, μ.mass ξ

def FinWeight.IsProb (μ : FinWeight Ξ) : Prop := μ.total = 1
```

This is preferable to importing the current `Texas42.FinPMF` into the core:

- exact-mass recurrences remain denominator-free;
- zero-total intermediate weights remain representable when useful;
- the core stays game-independent;
- a later adapter from `Texas42.FinPMF.mass` is immediate.

## 4. Suggested base structures

A minimal static system:

```lean
namespace Zora

structure ResponseSystem (Ξ Π : Type*) where
  response : Π → Ξ → ℚ

namespace ResponseSystem

variable {Ξ Π : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Π] [DecidableEq Π] [Nonempty Π]

instance : Nonempty (Finset.univ : Finset Π) := ...

def weightedValue
    (S : ResponseSystem Ξ Π)
    (μ : FinWeight Ξ)
    (ρ : Π) : ℚ :=
  ∑ ξ, μ.mass ξ * S.response ρ ξ

def bestValue
    (S : ResponseSystem Ξ Π)
    (μ : FinWeight Ξ) : ℚ :=
  (Finset.univ.image (S.weightedValue μ)).max' ...

end ResponseSystem
end Zora
```

Implementation latitude:

- `Finset.univ.sup'` may be cleaner than `image.max'`.
- A stable `argmax : Finset Π` should be defined early.
- Avoid storing a selected maximizer in the system; it is a derived view.

Boolean specialization can use a predicate with decidability:

```lean
structure BoolResponseSystem (Ξ Π : Type*) where
  succeeds : Π → Ξ → Prop
  decidable_succeeds : ∀ ρ ξ, Decidable (succeeds ρ ξ)
```

or a function to `Bool`. A `Prop` interface is theorem-friendly; a `Bool` interface is computation-friendly. A small bridge theorem can support both.

## 5. First tranche: finite algebra only

### `Zora/FiniteResponse.lean`

Definitions:

```lean
FinWeight
FinWeight.total
ResponseSystem
ResponseSystem.weightedValue
ResponseSystem.bestValue
ResponseSystem.argmax
ResponseSystem.restrictPolicies
```

Theorems:

```lean
bestValue_spec
weightedValue_le_bestValue
exists_weightedValue_eq_bestValue
bestValue_smul_of_nonneg
bestValue_add_le
bestValue_convex
bestValue_mono_policy_set
```

No convex-hull API is required in this file.

### `Zora/Quotient.lean`

Policy-response equivalence:

```lean
def PolicyEquivalent (S : ResponseSystem Ξ Π) (ρ σ : Π) : Prop :=
  S.response ρ = S.response σ
```

Latent aggregation:

```lean
structure RowQuotient (S : ResponseSystem Ξ Π) (J : Type*) where
  proj : Ξ → J
  reduced : Π → J → ℚ
  factor : ∀ ρ ξ, S.response ρ ξ = reduced ρ (proj ξ)
```

The principal theorem should compare finite sums after defining the pushforward weight:

```lean
def pushWeight (q : Ξ → J) (μ : FinWeight Ξ) : FinWeight J := ...

theorem bestValue_pushWeight ...
```

## 6. Boolean salvation implementation

Represent a success set as a `Finset Ξ`:

```lean
def successSet (S : BoolResponseSystem Ξ Π) (ρ : Π) : Finset Ξ :=
  Finset.univ.filter (S.succeeds ρ)
```

Represent the salvation complex as a predicate rather than enumerating a `Finset (Finset Ξ)` in theorem statements:

```lean
def IsSalvationFace
    (S : BoolResponseSystem Ξ Π)
    (T : Finset Ξ) : Prop :=
  ∃ ρ, T ⊆ S.successSet ρ
```

Downward closure is immediate and does not require an enumeration of all faces.

Weighted set mass:

```lean
def FinWeight.setMass (μ : FinWeight Ξ) (T : Finset Ξ) : ℚ :=
  ∑ ξ ∈ T, μ.mass ξ
```

The maximum-weight-face theorem can avoid taking a maximum over all faces. State it as equality between the policy maximum and the supremum property:

```lean
theorem setMass_le_bestValue_of_salvation
    (hT : S.IsSalvationFace T) :
    μ.setMass T ≤ S.toResponseSystem.bestValue μ

theorem exists_salvation_face_eq_bestValue :
    ∃ T, S.IsSalvationFace T ∧ μ.setMass T = S.toResponseSystem.bestValue μ
```

Then package the maximum statement if useful.

This proof shape is likely easier than defining a `Fintype` of all salvation faces first.

## 7. Conflict hypergraph implementation

Define nonface and minimal conflict:

```lean
def IsNonface (S : BoolResponseSystem Ξ Π) (C : Finset Ξ) : Prop :=
  ¬ S.IsSalvationFace C

def IsConflict (S : BoolResponseSystem Ξ Π) (C : Finset Ξ) : Prop :=
  S.IsNonface C ∧
  ∀ D, D ⊂ C → S.IsSalvationFace D
```

Use finiteness to prove every nonface contains a minimal nonface. Avoid choice over arbitrary sets; minimize `card` among a finite family of nonface subsets.

Hitting predicate:

```lean
def HitsAllConflicts
    (S : BoolResponseSystem Ξ Π)
    (F : Finset Ξ) : Prop :=
  ∀ C, S.IsConflict C → (F ∩ C).Nonempty
```

The blocker theorem should be proved before the weighted minimum statement:

```lean
theorem hitsAllConflicts_iff_compl_salvation ...
```

Because all sets are finite, use `Finset.univ \ F` as the complement.

The exact minimum-transversal identity can again be expressed through inequalities plus an attaining witness, avoiding early construction of a minimization type:

```lean
theorem failureMass_le_of_hits ...
theorem exists_hits_eq_failureOptimum ...
```

## 8. Convex-hull layer

Formalize the finite combinatorics first. Then define:

```lean
def responseSet (S : ResponseSystem Ξ Π) : Set (Ξ → ℚ) :=
  Set.range S.response

def responsePolytope : Set (Ξ → ℚ) :=
  convexHull ℚ S.responseSet
```

Potentially useful mathlib facts should be probed in scratch files rather than assumed by name:

- linear maps preserve convex hull;
- a linear functional bounded on generators is bounded on the hull;
- convex hull of a finite set;
- convexity of coordinate boxes in a Pi type.

### Support theorem proof route

Do not begin by looking for a ready-made `supportFunction_convexHull` theorem. A direct proof is small:

1. every generator lies in the hull, so generator maximum ≤ hull supremum;
2. define the half-space
   \[
   H=\{x:\langle\mu,x\rangle\le Q_\mu\};
   \]
3. prove `Convex ℚ H`;
4. every generator lies in `H` by definition of `bestValue`;
5. `convexHull_min` places the whole response polytope inside `H`.

This avoids compactness and real-analysis machinery.

### Salvation-corner equality

Split the proof into reusable lemmas:

```text
boxHull:
  convexHull ℚ {indicator T | T ⊆ S} = {x | 0 ≤ x ∧ x ≤ indicator S}

convexUnionBoxes:
  convexHull ℚ (⋃ ρ, boxBelow (response ρ))
  = downClosure (convexHull ℚ (range response))
```

The full set equality is more technical than its support-function consequence. It may be merged later without blocking the finite Zora core.

## 9. Policy signatures

A signature must use only inhabited image fibers. Recommended representation:

```lean
structure PolicySignature (Π : Type*) where
  Code : Type*
  [fintypeCode : Fintype Code]
  [decEqCode : DecidableEq Code]
  code : Π → Code
```

Then define the subtype of live codes:

```lean
def PolicySignature.LiveCode (s : PolicySignature Π) :=
  {γ : s.Code // ∃ ρ, s.code ρ = γ}
```

The signature fiber is nonempty by construction.

Envelope:

```lean
def envelope
    (S : ResponseSystem Ξ Π)
    (s : PolicySignature Π)
    (γ : s.LiveCode)
    (ξ : Ξ) : ℚ :=
  max over {ρ // s.code ρ = γ.1} of S.response ρ ξ
```

Signature refinement:

```lean
def Refines (fine coarse : PolicySignature Π) : Prop :=
  ∃ q : fine.Code → coarse.Code,
    coarse.code = q ∘ fine.code
```

The signature upper is just the best value of the finite envelope-column system. This allows reuse of the static core:

```lean
def relaxationSystem
    (S : ResponseSystem Ξ Π)
    (s : PolicySignature Π) :
    ResponseSystem Ξ s.LiveCode :=
  ⟨S.envelope s⟩
```

Then gluing monotonicity is a pointwise envelope comparison followed by `bestValue` monotonicity.

## 10. Finite latent partitions

Do not depend on an uncertain mathlib partition API. A small local structure is acceptable:

```lean
structure FinPartition (Ξ : Type*) [Fintype Ξ] [DecidableEq Ξ] where
  blocks : Finset (Finset Ξ)
  nonempty : ∀ C ∈ blocks, C.Nonempty
  pairwise_disjoint : Set.Pairwise ...
  cover : blocks.biUnion id = Finset.univ
```

Alternatively use a finite `Setoid` if quotient sums prove convenient. Pick one representation and prove a bridge only if needed.

Refinement:

```lean
def FinPartition.Refines (fine coarse : FinPartition Ξ) : Prop :=
  ∀ C ∈ fine.blocks, ∃ D ∈ coarse.blocks, C ⊆ D
```

Bivariate relaxation can be defined as a finite sum of block-local signature best values.

## 11. Response-tree formalization

A dependent tree over changing latent subtypes is mathematically clean but can be elaboration-heavy. Two viable approaches follow.

### Approach A — fixed ambient atoms plus live support

Every node carries a `Finset Ξ` of live atoms. Child responses are functions on the ambient `Ξ`, with values outside the child support ignored or fixed to zero. Public observations partition the live support.

Advantages:

- no dependent child atom types;
- Cartesian pasting is simple;
- response vectors always inhabit `Ξ → ℚ`.

### Approach B — dependent subtypes

A public branch child uses atom type `{ξ // obs ξ = o}`. This matches the mathematics exactly but introduces coercion and pasting overhead.

For a first formalization, Approach A is recommended.

Possible tree:

```lean
inductive ResponseTree (Ξ A O : Type*)
  | terminal (live : Finset Ξ) (reward : Ξ → ℚ)
  | focal
      (live : Finset Ξ)
      (legal : Finset A)
      (child : A → ResponseTree Ξ A O)
  | observe
      (live : Finset Ξ)
      (obs : Ξ → O)
      (child : O → ResponseTree Ξ A O)
```

The actual structure will need well-formedness predicates tying child live sets to the parent and observation partition.

A simpler first theorem can avoid defining policies explicitly: define the finite pure response set recursively and prove the support recursion. A later theorem identifies those response vectors with conventional perfect-recall strategies.

## 12. Normal fan without a fan library

Begin with pairwise half-spaces:

```lean
def OptimalAt (S : ResponseSystem Ξ Π) (μ : FinWeight Ξ) (ρ : Π) : Prop :=
  ∀ σ, S.weightedValue μ σ ≤ S.weightedValue μ ρ

def OptimalityCone (S : ResponseSystem Ξ Π) (ρ : Π) : Set (Ξ → ℚ) :=
  {μ | ∀ σ, dot μ (response ρ - response σ) ≥ 0}
```

Only after these theorems are stable should the phrase `normal fan` be attached.

Response-difference span:

```lean
def diffSubmodule (S : ResponseSystem Ξ Π) : Submodule ℚ (Ξ → ℚ) :=
  Submodule.span ℚ {d | ∃ ρ σ, d = S.response ρ - S.response σ}
```

The orthogonal complement can be defined by pairwise dot-product zero rather than requiring an inner-product-space instance over `ℚ`:

```lean
def DecisionNull (S : ResponseSystem Ξ Π) (δ : Ξ → ℚ) : Prop :=
  ∀ ρ σ, dot δ (S.response ρ - S.response σ) = 0
```

This is sufficient for the belief-quotient theorem. The submodule/dimension packaging can follow.

## 13. Score threshold module

Use an integer or natural score:

```lean
structure ScoreSystem (Ξ Π : Type*) where
  score : Π → Ξ → ℕ
  maxScore : ℕ
  score_le : ∀ ρ ξ, score ρ ξ ≤ maxScore
```

Define threshold Boolean response:

```lean
def atLeast (S : ScoreSystem Ξ Π) (c : ℕ) : BoolResponseSystem Ξ Π := ...
```

Then threshold filtration follows from `c ≤ d → d ≤ score → c ≤ score`.

Signature score ceilings can be natural-number maxima over nonempty fibers. The associated salvation mask is decidable.

## 14. Model-belief lift

The static product lift is easy:

```lean
abbrev Atom := Ω × Θ × Tape
```

Point-mass parity and type-separated upper should be proved before posterior factorization.

For type separation, represent the latent partition by the projection to `Θ`. The theorem becomes an instance of the bivariate revelation lattice rather than a separate max/sum proof.

### Posterior closure

Do not bake independence into the general model-belief type.

First prove an independent-factor theorem under explicit hypotheses:

```lean
W H θ = cover H * ∏ s, φ s (H s) (θ s)
```

Then prove a separate correlated-profile representation:

```lean
W H profile = priorWeight profile * physicalWeight profile H
```

or a global latent convention variable. The current implementation’s finite profile mixture is a valid exact representation and should guide the bridge.

## 15. Texas 42 bridge

The existing project already contains:

- exact finite rational PMFs and Bayes conditioning;
- a finite-horizon latent-state belief process;
- fixed-strategy latent and belief values;
- a theorem that fixed-strategy value factors through the strategic belief state;
- a finite-class best-response value.

The first bridge should not reconstruct Texas 42 game mechanics. It should show that a finite family of admissible strategies at a fixed `BeliefProc` state induces a Zora response system.

Conceptual adapter:

```lean
namespace Texas42

noncomputable def BeliefProc.toZora
    (P : BeliefProc S A O L)
    (n : ℕ)
    (s : S)
    (Strategies : Type*)
    [Fintype Strategies] [Nonempty Strategies]
    (run : Strategies → L → ℚ) :
    Zora.ResponseSystem L Strategies :=
  ⟨run⟩
```

For a concrete fixed strategy, `run` can be `P.latentVal`. For a finite strategy class, Zora `bestValue` should agree with the existing finite-class best response.

Later bridges may use the full deal/type/tape latent atom and Boolean make response.

### Bridge theorem targets

```text
Texas42.ZoraInstance.weight_eq_finPMF
Texas42.ZoraInstance.fixedValue_eq
Texas42.ZoraInstance.bestResponse_eq
Texas42.ZoraInstance.scoreThreshold_eq_make
Texas42.ZoraInstance.pivotal_eq_existing_pairwise
```

Do not import empirical Rust receipts into these proofs.

## 16. Fixtures and kernel computation

Small finite witnesses in `04-ZORA-FINITE-FIXTURES.md` should be internalized in Lean.

Preferred pattern:

- define policies and atoms as `Fin n`;
- define response tables by literal vectors or pattern matching;
- prove exact values with `by decide` or `norm_num` when cheap;
- use ordinary theorems to interpret the computed values.

Do not make the Python verifier an axiom or imported certificate.

## 17. Axiom audit

Create `Zora/AxiomAudit.lean` importing all completed Zora modules and printing axioms for every exported theorem.

Expected standard axioms only:

```text
propext
Classical.choice
Quot.sound
```

A theorem that can avoid `Classical.choice` should do so, but the project’s current trust boundary permits it.

## 18. Per-PR acceptance

Every tranche must:

1. compile under Lean/mathlib `v4.33.0-rc1`;
2. contain no `sorry`, `admit`, new `axiom`, or `native_decide`;
3. document definitions as the trust surface;
4. distinguish theorem statements from conjectures and finite-corpus examples;
5. update the theorem ledger status;
6. add `#print axioms` receipts;
7. avoid importing `Texas42` into `Zora` core modules;
8. preserve current Texas 42 theorem files unchanged until a separately reviewed bridge PR.

## 19. Recommended first proof-assistant assignment

Implement and prove only:

```text
Zora/FiniteResponse.lean
Zora/Salvation.lean
Zora/Blocker.lean
Zora/Fixtures.lean        # blocker and common-optimizer fixtures only
Zora/AxiomAudit.lean
Zora.lean
```

Required rows:

```text
ZR-T01–T08
ZR-T11–T22
```

The explicit convex-hull files are deliberately excluded from the first assignment. Once the finite duality is kernel-stable, the geometric layer can be added without risking that the core theory becomes hostage to a difficult API choice.
