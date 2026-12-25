import Zora.FiniteResponse

/-!
# Certified executable regret

This module proves theorem-ledger rows ZR-T72--T74.  Upper bounds are either
supplied together with a proof that they dominate the exact value, or are the
attained optimum of an explicitly finite outer response family.  No maximum is
taken over an arbitrary possibly unbounded set.
-/

namespace Zora

/-- A finite attained outer response family.  Every exact response column is
coordinatewise dominated by some outer column.  Nonnegative weights therefore
turn the outer family's finite best value into a valid numeric upper. -/
structure FiniteOuterFamily {Ξ Policy : Type*}
    (S : ResponseSystem Ξ Policy) (Outer : Type*) where
  system : ResponseSystem Ξ Outer
  dominates : ∀ policy, ∃ outer,
    ∀ ξ, S.response policy ξ ≤ system.response outer ξ

namespace FiniteOuterFamily

variable {Ξ Policy Outer : Type*}
variable {S : ResponseSystem Ξ Policy}

/-- Every exact policy value is bounded by the attained finite outer optimum. -/
theorem weightedValue_le [Fintype Ξ] [DecidableEq Ξ]
    [Fintype Outer] [DecidableEq Outer] [Nonempty Outer]
    (O : FiniteOuterFamily S Outer) (μ : FinWeight Ξ) (policy : Policy) :
    S.weightedValue μ policy ≤ O.system.bestValue μ := by
  obtain ⟨outer, houter⟩ := O.dominates policy
  calc
    S.weightedValue μ policy ≤ O.system.weightedValue μ outer := by
      apply Finset.sum_le_sum
      intro ξ _
      exact mul_le_mul_of_nonneg_left (houter ξ) (μ.nonneg ξ)
    _ ≤ O.system.bestValue μ :=
      O.system.weightedValue_le_bestValue μ outer

/-- The exact best value is below the attained optimum of a finite outer
family. -/
theorem bestValue_le [Fintype Ξ] [DecidableEq Ξ]
    [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]
    [Fintype Outer] [DecidableEq Outer] [Nonempty Outer]
    (O : FiniteOuterFamily S Outer) (μ : FinWeight Ξ) :
    S.bestValue μ ≤ O.system.bestValue μ := by
  obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
  rw [← hpolicy]
  exact O.weightedValue_le μ policy

end FiniteOuterFamily

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- Exact regret of a materialized lawful policy. -/
def regret (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (policy : Policy) : ℚ :=
  S.bestValue μ - S.weightedValue μ policy

/-- Exact regret is nonnegative because `bestValue` maximizes over every lawful
policy, including the materialized one. -/
theorem regret_nonneg (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (policy : Policy) :
    0 ≤ S.regret μ policy :=
  sub_nonneg.mpr (S.weightedValue_le_bestValue μ policy)

/-- **ZR-T72.** A proved executable lower and any proved numeric upper give the
certified regret sandwich
`0 ≤ Q - M(policy) ≤ upper - executableLower`. -/
theorem regret_le_upper_sub_lower (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (policy : Policy) (executableLower upper : ℚ)
    (hlower : executableLower ≤ S.weightedValue μ policy)
    (hupper : S.bestValue μ ≤ upper) :
    0 ≤ S.regret μ policy ∧
      S.regret μ policy ≤ upper - executableLower :=
  ⟨S.regret_nonneg μ policy, sub_le_sub hupper hlower⟩

/-- The numeric width of a lower/upper certificate. -/
def certifiedWidth (lower upper : ℚ) : ℚ :=
  upper - lower

/-- **ZR-T73 (monotonic narrowing).** Raising a valid lower and lowering a
valid upper cannot increase certified width. -/
theorem certifiedWidth_mono {lowerOld lowerNew upperOld upperNew : ℚ}
    (hlower : lowerOld ≤ lowerNew) (hupper : upperNew ≤ upperOld) :
    certifiedWidth lowerNew upperNew ≤ certifiedWidth lowerOld upperOld :=
  sub_le_sub hupper hlower

/-- **ZR-T73 (column monotonicity).** Adding policies to a nonempty executable
library cannot lower its exact executable lower. -/
theorem executableLower_mono (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) {old new : PolicyLibrary Policy}
    (hsub : old.policies ⊆ new.policies) :
    (S.restrictPolicies old).bestValue μ ≤
      (S.restrictPolicies new).bestValue μ :=
  S.bestValue_restrictPolicies_mono μ hsub

/-- Directional exactness from one materialized inner column and one valid
numeric upper. -/
theorem bestValue_eq_weightedValue_of_eq_upper
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (policy : Policy)
    (upper : ℚ) (hupper : S.bestValue μ ≤ upper)
    (hclose : S.weightedValue μ policy = upper) :
    S.bestValue μ = S.weightedValue μ policy := by
  apply le_antisymm
  · simpa [hclose] using hupper
  · exact S.weightedValue_le_bestValue μ policy

/-- **ZR-T74.** Equality of an inner policy support and a finite outer-family
support in one weight direction determines the exact value in that direction,
without requiring global equality of response hulls. -/
theorem bestValue_eq_of_policy_eq_finiteOuter
    {Outer : Type*} [Fintype Outer] [DecidableEq Outer] [Nonempty Outer]
    (S : ResponseSystem Ξ Policy) (O : FiniteOuterFamily S Outer)
    (μ : FinWeight Ξ) (policy : Policy)
    (hclose : S.weightedValue μ policy = O.system.bestValue μ) :
  S.bestValue μ = S.weightedValue μ policy :=
  S.bestValue_eq_weightedValue_of_eq_upper μ policy (O.system.bestValue μ)
    (O.bestValue_le μ) hclose

#print axioms FiniteOuterFamily.weightedValue_le
#print axioms FiniteOuterFamily.bestValue_le
#print axioms regret_le_upper_sub_lower
#print axioms certifiedWidth_mono
#print axioms executableLower_mono
#print axioms bestValue_eq_weightedValue_of_eq_upper
#print axioms bestValue_eq_of_policy_eq_finiteOuter

end ResponseSystem

end Zora
