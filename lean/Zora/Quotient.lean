/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.FiniteResponse

/-!
# Exact policy and latent-row quotients for Zora

This file proves ZR-T07 and ZR-T08 from tranche Z0 of
`02-ZORA-THEOREM-LEDGER.md`.  Both quotients are response preserving, so their
proofs are exact finite-sum identities rather than probabilistic arguments.
-/

namespace Zora

namespace FinWeight

variable {Ξ J : Type*}

/-- Push a finite nonnegative weight through a finite map by summing each
fiber (`03-ZORA-LEAN-PLAN.md`, section 5, latent aggregation). -/
def pushWeight [Fintype Ξ] [Fintype J] [DecidableEq J]
    (proj : Ξ → J) (μ : FinWeight Ξ) : FinWeight J where
  mass j := ∑ ξ with proj ξ = j, μ.mass ξ
  nonneg _ := Finset.sum_nonneg fun ξ _ => μ.nonneg ξ

@[simp]
theorem pushWeight_mass [Fintype Ξ] [Fintype J] [DecidableEq J]
    (proj : Ξ → J) (μ : FinWeight Ξ) (j : J) :
    (μ.pushWeight proj).mass j = ∑ ξ with proj ξ = j, μ.mass ξ :=
  rfl

/-- Pushforward preserves the total raw mass. -/
theorem total_pushWeight [Fintype Ξ] [Fintype J] [DecidableEq J]
    (proj : Ξ → J) (μ : FinWeight Ξ) :
    (μ.pushWeight proj).total = μ.total := by
  unfold total pushWeight
  simpa using
    (Finset.sum_fiberwise_eq_sum_filter
      (Finset.univ : Finset Ξ) (Finset.univ : Finset J) proj μ.mass)

end FinWeight

namespace ResponseSystem

variable {Ξ Policy Code J : Type*}
variable [Fintype Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- Two policies are equivalent when their complete response columns agree
(`03-ZORA-LEAN-PLAN.md`, section 5). -/
def PolicyEquivalent (S : ResponseSystem Ξ Policy) (ρ σ : Policy) : Prop :=
  S.response ρ = S.response σ

omit [Fintype Ξ] [Fintype Policy] [Nonempty Policy] in
/-- Policy equivalence is an equivalence relation. -/
theorem policyEquivalent_equivalence (S : ResponseSystem Ξ Policy) :
    Equivalence S.PolicyEquivalent where
  refl _ := rfl
  symm h := h.symm
  trans h₁ h₂ := h₁.trans h₂

omit [Fintype Policy] [Nonempty Policy] in
/-- Equivalent policies have equal value under every finite weight. -/
theorem weightedValue_eq_of_policyEquivalent (S : ResponseSystem Ξ Policy)
    {ρ σ : Policy} (h : S.PolicyEquivalent ρ σ) (μ : FinWeight Ξ) :
    S.weightedValue μ ρ = S.weightedValue μ σ := by
  unfold PolicyEquivalent at h
  apply Finset.sum_congr rfl
  intro ξ _
  rw [h]

/-- A finite policy quotient: every original response factors through a
surjective code, so no response column is gained or lost. -/
structure PolicyQuotient (S : ResponseSystem Ξ Policy) (Code : Type*) where
  project : Policy → Code
  surjective : Function.Surjective project
  reduced : Code → Ξ → ℚ
  factor : ∀ ρ ξ, S.response ρ ξ = reduced (project ρ) ξ

namespace PolicyQuotient

/-- The response system carried by the quotient codes. -/
def toResponseSystem (S : ResponseSystem Ξ Policy)
    (q : PolicyQuotient S Code) : ResponseSystem Ξ Code where
  response := q.reduced

variable [Fintype Code] [Nonempty Code]

omit [Fintype Policy] [Nonempty Policy] [Fintype Code] [Nonempty Code] in
/-- A policy and its quotient code have identical weighted value. -/
theorem weightedValue_project (S : ResponseSystem Ξ Policy)
    (q : PolicyQuotient S Code) (μ : FinWeight Ξ) (ρ : Policy) :
    (q.toResponseSystem S).weightedValue μ (q.project ρ) =
      S.weightedValue μ ρ := by
  apply Finset.sum_congr rfl
  intro ξ _
  change μ.mass ξ * q.reduced (q.project ρ) ξ =
    μ.mass ξ * S.response ρ ξ
  rw [q.factor]

/-- ZR-T07 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): quotient-identifying
duplicate response columns preserves every exact best value. -/
theorem bestValue_policyQuotient (S : ResponseSystem Ξ Policy)
    (q : PolicyQuotient S Code) (μ : FinWeight Ξ) :
    (q.toResponseSystem S).bestValue μ = S.bestValue μ := by
  apply le_antisymm
  · obtain ⟨code, hcode⟩ :=
      (q.toResponseSystem S).exists_weightedValue_eq_bestValue μ
    obtain ⟨ρ, hρ⟩ := q.surjective code
    rw [← hcode, ← hρ, q.weightedValue_project S μ ρ]
    exact S.weightedValue_le_bestValue μ ρ
  · obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← hρ, ← q.weightedValue_project S μ ρ]
    exact (q.toResponseSystem S).weightedValue_le_bestValue μ (q.project ρ)

end PolicyQuotient

/-- A response-preserving quotient of latent rows.  `factor` states that every
policy response is constant on fibers of `project`
(`03-ZORA-LEAN-PLAN.md`, section 5). -/
structure RowQuotient (S : ResponseSystem Ξ Policy) (J : Type*) where
  project : Ξ → J
  reduced : Policy → J → ℚ
  factor : ∀ ρ ξ, S.response ρ ξ = reduced ρ (project ξ)

namespace RowQuotient

/-- The response system on aggregated latent rows. -/
def toResponseSystem (S : ResponseSystem Ξ Policy)
    (q : RowQuotient S J) : ResponseSystem J Policy where
  response := q.reduced

variable [Fintype J] [DecidableEq J]

omit [Fintype Policy] [Nonempty Policy] in
/-- Finite summation over fibers preserves each policy value exactly. -/
theorem weightedValue_pushWeight (S : ResponseSystem Ξ Policy)
    (q : RowQuotient S J) (μ : FinWeight Ξ) (ρ : Policy) :
    (q.toResponseSystem S).weightedValue (μ.pushWeight q.project) ρ =
      S.weightedValue μ ρ := by
  unfold weightedValue FinWeight.pushWeight
  calc
    (∑ j, (∑ ξ with q.project ξ = j, μ.mass ξ) * q.reduced ρ j) =
        ∑ j, ∑ ξ with q.project ξ = j, μ.mass ξ * q.reduced ρ j := by
          apply Finset.sum_congr rfl
          intro j _
          rw [Finset.sum_mul]
    _ = ∑ j, ∑ ξ with q.project ξ = j,
        μ.mass ξ * q.reduced ρ (q.project ξ) := by
          apply Finset.sum_congr rfl
          intro j _
          apply Finset.sum_congr rfl
          intro ξ hξ
          have hproject : q.project ξ = j := (Finset.mem_filter.mp hξ).2
          rw [hproject]
    _ = ∑ ξ, μ.mass ξ * q.reduced ρ (q.project ξ) := by
          simpa using
            (Finset.sum_fiberwise_eq_sum_filter
              (Finset.univ : Finset Ξ) (Finset.univ : Finset J) q.project
              (fun ξ => μ.mass ξ * q.reduced ρ (q.project ξ)))
    _ = ∑ ξ, μ.mass ξ * S.response ρ ξ := by
          apply Finset.sum_congr rfl
          intro ξ _
          rw [q.factor]

/-- ZR-T08 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): exact aggregation
through a response-preserving latent-row map preserves the optimum for every
finite nonnegative weight. -/
theorem bestValue_pushWeight (S : ResponseSystem Ξ Policy)
    (q : RowQuotient S J) (μ : FinWeight Ξ) :
    (q.toResponseSystem S).bestValue (μ.pushWeight q.project) =
      S.bestValue μ := by
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ :=
      (q.toResponseSystem S).exists_weightedValue_eq_bestValue
        (μ.pushWeight q.project)
    rw [← hρ, q.weightedValue_pushWeight S μ ρ]
    exact S.weightedValue_le_bestValue μ ρ
  · obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← hρ, ← q.weightedValue_pushWeight S μ ρ]
    exact (q.toResponseSystem S).weightedValue_le_bestValue
      (μ.pushWeight q.project) ρ

end RowQuotient

end ResponseSystem

end Zora
