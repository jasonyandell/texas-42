import Zora.FiniteResponse

/-!
# Policy optimality regions

This file proves the algebraic half-space content behind Zora's “normal fan”
language.  It deliberately calls the objects optimality regions: policy-indexed
regions need not by themselves include every face cone of a full polyhedral
normal fan.
-/

namespace Zora
namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- A policy is optimal at a finite weight when it weakly dominates every
other policy (`Zora` formal specification v0.1, §21). -/
def OptimalAt (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ : Policy) : Prop :=
  ∀ σ, S.weightedValue μ σ ≤ S.weightedValue μ ρ

/-- The pairwise closed half-space in which `ρ` weakly dominates `σ`
(`Zora` formal specification v0.1, §21). -/
def PairwiseHalfspace (S : ResponseSystem Ξ Policy) (ρ σ : Policy) :
    Set (FinWeight Ξ) :=
  {μ | S.weightedValue μ σ ≤ S.weightedValue μ ρ}

/-- The nonnegative finite-weight region on which `ρ` is optimal
(`Zora` formal specification v0.1, §21). -/
def OptimalityRegion (S : ResponseSystem Ξ Policy) (ρ : Policy) :
    Set (FinWeight Ξ) :=
  {μ | S.OptimalAt μ ρ}

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- **ZR-T51.** A policy's optimality region is exactly the intersection of
all pairwise half-spaces comparing it with another policy
(`02-ZORA-THEOREM-LEDGER.md`, ZR-T51; formal specification §21).
-/
theorem optimalityRegion_eq_iInter_pairwiseHalfspace
    (S : ResponseSystem Ξ Policy) (ρ : Policy) :
    S.OptimalityRegion ρ = ⋂ σ, S.PairwiseHalfspace ρ σ := by
  ext μ
  simp [OptimalityRegion, OptimalAt, PairwiseHalfspace]

omit [DecidableEq Ξ] [DecidableEq Policy] in
/-- Membership in an exact argmax face is equivalent to all pairwise
half-space comparisons. -/
theorem mem_argmax_iff_optimalAt (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) :
    ρ ∈ S.argmax μ ↔ S.OptimalAt μ ρ := by
  constructor
  · intro hρ σ
    rw [S.mem_argmax_iff μ ρ] at hρ
    rw [hρ]
    exact S.weightedValue_le_bestValue μ σ
  · intro hρ
    rw [S.mem_argmax_iff μ ρ]
    apply le_antisymm
    · exact S.weightedValue_le_bestValue μ ρ
    · obtain ⟨σ, hσ⟩ := S.exists_weightedValue_eq_bestValue μ
      rw [← hσ]
      exact hρ σ

omit [DecidableEq Ξ] [DecidableEq Policy] in
/-- **ZR-T52.** Inside a selected policy's optimality region, the exact best
value is that policy's linear weighted value
(`02-ZORA-THEOREM-LEDGER.md`, ZR-T52; formal specification §21).
-/
theorem bestValue_eq_weightedValue_of_optimalAt
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (ρ : Policy)
    (hρ : S.OptimalAt μ ρ) :
    S.bestValue μ = S.weightedValue μ ρ := by
  exact ((S.mem_argmax_iff μ ρ).mp
    ((S.mem_argmax_iff_optimalAt μ ρ).mpr hρ)).symm

#print axioms optimalityRegion_eq_iInter_pairwiseHalfspace
#print axioms mem_argmax_iff_optimalAt
#print axioms bestValue_eq_weightedValue_of_optimalAt

end ResponseSystem
end Zora
