import Zora.CertifiedRegret

/-!
# Finite response completion and column generation

This module proves theorem-ledger rows ZR-T75--T76 at the exact finite
response-column level.  The separation result is directional: for one supplied
weight, either the current library is exact or a strictly improving omitted
column exists.  Equality of the full finite response range gives the global
completion statement.  Convex-hull separation is a later geometric corollary,
not silently assumed here.
-/

namespace Zora

namespace PolicyLibrary

variable {Policy : Type*} [Fintype Policy] [DecidableEq Policy]

/-- The exhaustive policy library. -/
def full [Nonempty Policy] : PolicyLibrary Policy where
  policies := Finset.univ
  nonempty := Finset.univ_nonempty

/-- Add one policy column to a library. -/
def insert (L : PolicyLibrary Policy) (policy : Policy) :
    PolicyLibrary Policy where
  policies := {policy} ∪ L.policies
  nonempty := ⟨policy, by simp⟩

@[simp]
theorem mem_insert_self (L : PolicyLibrary Policy) (policy : Policy) :
    policy ∈ (L.insert policy).policies :=
  by simp [PolicyLibrary.insert]

end PolicyLibrary

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- **ZR-T75.** Exhaustively enumerating the finite policy type reproduces the
exact best value. -/
theorem bestValue_restrict_full (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    (S.restrictPolicies PolicyLibrary.full).bestValue μ = S.bestValue μ := by
  apply le_antisymm
  · exact S.bestValue_restrictPolicies_le μ PolicyLibrary.full
  · obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
    let fullPolicy : PolicyLibrary.full.Policy :=
      ⟨policy, Finset.mem_univ policy⟩
    calc
      S.bestValue μ = S.weightedValue μ policy := hpolicy.symm
      _ = (S.restrictPolicies PolicyLibrary.full).weightedValue μ fullPolicy :=
        rfl
      _ ≤ (S.restrictPolicies PolicyLibrary.full).bestValue μ :=
        (S.restrictPolicies PolicyLibrary.full).weightedValue_le_bestValue μ
          fullPolicy

/-- Every full response column is represented pointwise by the restricted
library.  This is the exact finite response-range completion predicate. -/
def ResponseCovered (S : ResponseSystem Ξ Policy) (L : PolicyLibrary Policy) :
    Prop :=
  ∀ policy, ∃ libraryPolicy : L.Policy,
    ∀ ξ, S.response policy ξ =
      (S.restrictPolicies L).response libraryPolicy ξ

/-- Full response-range coverage gives exact value for every weight.  Taking
convex hulls of the equal finite generating ranges yields the geometric
corollary, but no convex-hull API is needed for this theorem. -/
theorem bestValue_restrict_eq_of_responseCovered
    (S : ResponseSystem Ξ Policy) (L : PolicyLibrary Policy)
    (hcovered : S.ResponseCovered L) (μ : FinWeight Ξ) :
    (S.restrictPolicies L).bestValue μ = S.bestValue μ := by
  apply le_antisymm
  · exact S.bestValue_restrictPolicies_le μ L
  · obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
    obtain ⟨libraryPolicy, hresponse⟩ := hcovered policy
    calc
      S.bestValue μ = S.weightedValue μ policy := hpolicy.symm
      _ = (S.restrictPolicies L).weightedValue μ libraryPolicy := by
        apply Finset.sum_congr rfl
        intro ξ _
        rw [hresponse]
      _ ≤ (S.restrictPolicies L).bestValue μ :=
        (S.restrictPolicies L).weightedValue_le_bestValue μ libraryPolicy

/-- A current policy library has no improving column in one weight direction. -/
def NoImprovingColumn (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy) : Prop :=
  ∀ policy, S.weightedValue μ policy ≤
    (S.restrictPolicies L).bestValue μ

/-- **ZR-T76 (directional separation criterion).** A finite library is exact
in a supplied weight direction iff no full-policy response column improves its
current support value. -/
theorem bestValue_restrict_eq_iff_noImprovingColumn
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy) :
    (S.restrictPolicies L).bestValue μ = S.bestValue μ ↔
      S.NoImprovingColumn μ L := by
  constructor
  · intro hexact policy
    rw [hexact]
    exact S.weightedValue_le_bestValue μ policy
  · intro hclosed
    apply le_antisymm
    · exact S.bestValue_restrictPolicies_le μ L
    · obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
      rw [← hpolicy]
      exact hclosed policy

/-- If the current library lower is not exact, finite maximization exposes a
strictly improving column outside the library. -/
theorem exists_improving_column_of_lt
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy)
    (hlt : (S.restrictPolicies L).bestValue μ < S.bestValue μ) :
    ∃ policy, policy ∉ L.policies ∧
      (S.restrictPolicies L).bestValue μ < S.weightedValue μ policy := by
  obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
  refine ⟨policy, ?_, ?_⟩
  · intro hmem
    let libraryPolicy : L.Policy := ⟨policy, hmem⟩
    have hle := (S.restrictPolicies L).weightedValue_le_bestValue μ libraryPolicy
    have hvalue :
        (S.restrictPolicies L).weightedValue μ libraryPolicy =
          S.weightedValue μ policy := rfl
    rw [hvalue, hpolicy] at hle
    exact (not_lt_of_ge hle) hlt
  · simpa [hpolicy] using hlt

/-- Adding a supplied improving column strictly raises the executable lower. -/
theorem bestValue_restrict_insert_gt
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy) (policy : Policy)
    (himproves : (S.restrictPolicies L).bestValue μ <
      S.weightedValue μ policy) :
    (S.restrictPolicies L).bestValue μ <
      (S.restrictPolicies (L.insert policy)).bestValue μ := by
  let inserted : (L.insert policy).Policy :=
    ⟨policy, L.mem_insert_self policy⟩
  have hle :=
    (S.restrictPolicies (L.insert policy)).weightedValue_le_bestValue μ inserted
  exact himproves.trans_le hle

/-- Finite directional column-generation alternative: the current library is
already exact, or one omitted policy can be inserted to raise its lower
strictly.  Since the ambient policy type is finite, repeated distinct insertions
reach exhaustive completion after finitely many such failures. -/
theorem exact_or_exists_strict_insert
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy) :
    (S.restrictPolicies L).bestValue μ = S.bestValue μ ∨
      ∃ policy, policy ∉ L.policies ∧
        (S.restrictPolicies L).bestValue μ <
          (S.restrictPolicies (L.insert policy)).bestValue μ := by
  by_cases hexact : (S.restrictPolicies L).bestValue μ = S.bestValue μ
  · exact Or.inl hexact
  · right
    have hle := S.bestValue_restrictPolicies_le μ L
    have hlt : (S.restrictPolicies L).bestValue μ < S.bestValue μ :=
      lt_of_le_of_ne hle hexact
    obtain ⟨policy, hnot, himproves⟩ :=
      S.exists_improving_column_of_lt μ L hlt
    exact ⟨policy, hnot, S.bestValue_restrict_insert_gt μ L policy himproves⟩

#print axioms bestValue_restrict_full
#print axioms bestValue_restrict_eq_of_responseCovered
#print axioms bestValue_restrict_eq_iff_noImprovingColumn
#print axioms exists_improving_column_of_lt
#print axioms bestValue_restrict_insert_gt
#print axioms exact_or_exists_strict_insert

end ResponseSystem

end Zora
