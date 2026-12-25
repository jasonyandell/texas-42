/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.FiniteResponse

/-!
# Rational response polytopes

This file supplies the convex-hull realization of the finite response algebra.
The support value is expressed by an upper-bound-and-attainment specification,
so no topological compactness or extended-real supremum is introduced.
-/

namespace Zora
namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- The set of deterministic response columns (`01-ZORA-FORMAL-SPEC.md`, §1). -/
def responseSet (S : ResponseSystem Ξ Policy) : Set (Ξ → ℚ) :=
  Set.range S.response

/-- The rational convex hull of the deterministic response columns
(`01-ZORA-FORMAL-SPEC.md`, §1). -/
def responsePolytope (S : ResponseSystem Ξ Policy) : Set (Ξ → ℚ) :=
  convexHull ℚ S.responseSet

/-- Evaluation of a response vector in a finite rational weight direction. -/
def linearValue (μ : FinWeight Ξ) (x : Ξ → ℚ) : ℚ :=
  ∑ ξ, μ.mass ξ * x ξ

omit [Fintype Policy] [Nonempty Policy] in
/-- Evaluation is a rational linear map in the response vector. -/
theorem linearValue_isLinearMap (μ : FinWeight Ξ) :
    IsLinearMap ℚ (linearValue μ) := by
  apply IsLinearMap.mk
  · intro x y
    simp [linearValue, mul_add, Finset.sum_add_distrib]
  · intro c x
    simp only [linearValue, Pi.smul_apply, smul_eq_mul]
    rw [Finset.mul_sum]
    simp [mul_left_comm]

omit [Fintype Policy] [Nonempty Policy] in
/-- Evaluating a generating response column is its ordinary weighted value. -/
@[simp]
theorem linearValue_response (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) :
    linearValue μ (S.response ρ) = S.weightedValue μ ρ :=
  rfl

omit [Fintype Ξ] [Fintype Policy] [Nonempty Policy] in
/-- Every deterministic response column belongs to the response polytope. -/
theorem response_mem_responsePolytope (S : ResponseSystem Ξ Policy)
    (ρ : Policy) :
    S.response ρ ∈ S.responsePolytope := by
  apply subset_convexHull ℚ
  exact ⟨ρ, rfl⟩

/-- Every point of the response polytope is bounded by the finite best value
in the selected weight direction. -/
theorem linearValue_le_bestValue_of_mem_responsePolytope
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (x : Ξ → ℚ)
    (hx : x ∈ S.responsePolytope) :
    linearValue μ x ≤ S.bestValue μ := by
  apply convexHull_min (𝕜 := ℚ) ?_ (convex_halfSpace_le (linearValue_isLinearMap μ)
    (S.bestValue μ)) hx
  rintro _ ⟨ρ, rfl⟩
  exact S.weightedValue_le_bestValue μ ρ

/-- A generating deterministic response column attains the support bound. -/
theorem exists_response_mem_responsePolytope_linearValue_eq_bestValue
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ ρ, S.response ρ ∈ S.responsePolytope ∧
      linearValue μ (S.response ρ) = S.bestValue μ := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
  exact ⟨ρ, S.response_mem_responsePolytope ρ, hρ⟩

/-- **ZR-T09.** `bestValue` is the support value of the rational response
polytope: it bounds the functional everywhere on the hull and is attained
there by an original response column (`02-ZORA-THEOREM-LEDGER.md`, ZR-T09;
formal specification theorem target 1.1). -/
theorem bestValue_responsePolytope_support_spec
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (∀ x ∈ S.responsePolytope, linearValue μ x ≤ S.bestValue μ) ∧
      ∃ ρ, S.response ρ ∈ S.responsePolytope ∧
        linearValue μ (S.response ρ) = S.bestValue μ :=
  ⟨fun x hx => S.linearValue_le_bestValue_of_mem_responsePolytope μ x hx,
    S.exists_response_mem_responsePolytope_linearValue_eq_bestValue μ⟩

/-- The maximizing exposed face cut out by a rational weight direction. -/
def exposedMaxFace (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    Set (Ξ → ℚ) :=
  {x | x ∈ S.responsePolytope ∧ linearValue μ x = S.bestValue μ}

/-- The maximizing exposed face is convex. -/
theorem convex_exposedMaxFace (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) : Convex ℚ (S.exposedMaxFace μ) := by
  exact (convex_convexHull ℚ S.responseSet).inter
    (convex_hyperplane (linearValue_isLinearMap μ) (S.bestValue μ))

/-- **ZR-T10.** The exposed maximizing face contains an original deterministic
response column.  This generator formulation remains correct even when policy
columns are duplicated or a maximizing generator is not itself an extreme
point (`02-ZORA-THEOREM-LEDGER.md`, ZR-T10; formal specification target 1.1). -/
theorem exists_originalColumn_mem_exposedMaxFace
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ ρ, S.response ρ ∈ S.exposedMaxFace μ := by
  obtain ⟨ρ, hmem, hvalue⟩ :=
    S.exists_response_mem_responsePolytope_linearValue_eq_bestValue μ
  exact ⟨ρ, hmem, hvalue⟩

#print axioms linearValue_isLinearMap
#print axioms response_mem_responsePolytope
#print axioms linearValue_le_bestValue_of_mem_responsePolytope
#print axioms exists_response_mem_responsePolytope_linearValue_eq_bestValue
#print axioms bestValue_responsePolytope_support_spec
#print axioms convex_exposedMaxFace
#print axioms exists_originalColumn_mem_exposedMaxFace

end ResponseSystem
end Zora
