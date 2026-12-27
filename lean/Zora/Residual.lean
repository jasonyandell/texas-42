/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.FiniteResponse

/-!
# Pre-existing residual observation support

ZR-T68 is an application theorem with explicit hypotheses, not an
unconditional property of static response systems.  A residual component must
already have positive prior weight and positive likelihood for every legal
action.  Under precisely those assumptions, observing a legal action has
positive evidence and ordinary conditioning does not encounter a zero
denominator.
-/

namespace Zora

/-- A nonnegative action-likelihood table indexed by persistent model type. -/
structure ActionLikelihood (Model Action : Type*) where
  likelihood : Model → Action → ℚ
  nonneg : ∀ model action, 0 ≤ likelihood model action

namespace ActionLikelihood

variable {Model Action : Type*} [Fintype Model]

/-- Unnormalized evidence for one observed action under a finite model
weight. -/
def evidence (K : ActionLikelihood Model Action) (ν : FinWeight Model)
    (action : Action) : ℚ :=
  ∑ model, ν.mass model * K.likelihood model action

/-- Action evidence is nonnegative. -/
theorem evidence_nonneg (K : ActionLikelihood Model Action)
    (ν : FinWeight Model) (action : Action) :
    0 ≤ K.evidence ν action :=
  Finset.sum_nonneg fun model _ =>
    mul_nonneg (ν.nonneg model) (K.nonneg model action)

/-- A residual-support certificate which is part of the prior model before
the observation: one component has positive weight and gives every legal
action positive likelihood. -/
structure SupportCompleteResidual (K : ActionLikelihood Model Action)
    (ν : FinWeight Model) (Legal : Action → Prop) where
  residual : Model
  positiveWeight : 0 < ν.mass residual
  positiveLikelihood : ∀ action, Legal action →
    0 < K.likelihood residual action

/-- ZR-T68: a pre-existing support-complete residual makes the evidence of
every legal observation strictly positive.  The result is conditional on the
residual certificate and makes no static or post-hoc support claim. -/
theorem evidence_pos_of_supportCompleteResidual
    (K : ActionLikelihood Model Action) (ν : FinWeight Model)
    (Legal : Action → Prop) (residual : K.SupportCompleteResidual ν Legal)
    {action : Action} (hlegal : Legal action) :
    0 < K.evidence ν action := by
  unfold evidence
  apply Finset.sum_pos'
  · intro model _
    exact mul_nonneg (ν.nonneg model) (K.nonneg model action)
  · exact ⟨residual.residual, Finset.mem_univ _,
      mul_pos residual.positiveWeight
        (residual.positiveLikelihood action hlegal)⟩

/-- Consequently, Bayesian normalization for a legal observation has a
nonzero evidence denominator. -/
theorem evidence_ne_zero_of_supportCompleteResidual
    (K : ActionLikelihood Model Action) (ν : FinWeight Model)
    (Legal : Action → Prop) (residual : K.SupportCompleteResidual ν Legal)
    {action : Action} (hlegal : Legal action) :
    K.evidence ν action ≠ 0 :=
  ne_of_gt (K.evidence_pos_of_supportCompleteResidual ν Legal residual hlegal)

end ActionLikelihood

end Zora
