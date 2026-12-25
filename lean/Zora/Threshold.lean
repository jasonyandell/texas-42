/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.SalvationCorner
import Zora.Signature

/-!
# Finite score thresholds

This file proves ZR-T58--ZR-T59.  A bounded natural-valued score table is
thresholded without changing the underlying policy semantics.  Raising the
threshold therefore removes pointwise successes, salvation faces, salvation
corner points, and attainable weighted value.  For a finite policy signature,
one score-ceiling table exactly determines every threshold salvation mask.
-/

namespace Zora

/-- A finite bounded natural score response table
(`03-ZORA-LEAN-PLAN.md`, section 13). -/
structure ScoreSystem (Ξ Policy : Type*) where
  score : Policy → Ξ → ℕ
  maxScore : ℕ
  score_le : ∀ ρ ξ, score ρ ξ ≤ maxScore

namespace ScoreSystem

variable {Ξ Policy : Type*}

/-- The Boolean response system which succeeds exactly when the fixed score
reaches the supplied threshold. -/
def atLeast (S : ScoreSystem Ξ Policy) (threshold : ℕ) :
    BoolResponseSystem Ξ Policy where
  succeeds ρ ξ := threshold ≤ S.score ρ ξ
  decidable_succeeds _ _ := inferInstance

/-- A success at a higher threshold is a success at every lower threshold. -/
theorem atLeast_succeeds_mono (S : ScoreSystem Ξ Policy) {low high : ℕ}
    (h : low ≤ high) (ρ : Policy) (ξ : Ξ) :
    (S.atLeast high).succeeds ρ ξ → (S.atLeast low).succeeds ρ ξ :=
  fun hhigh => h.trans hhigh

/-- The rational indicator response at a higher threshold is pointwise no
larger than at a lower threshold. -/
theorem atLeast_response_mono (S : ScoreSystem Ξ Policy) {low high : ℕ}
    (h : low ≤ high) (ρ : Policy) (ξ : Ξ) :
    (S.atLeast high).toResponseSystem.response ρ ξ ≤
      (S.atLeast low).toResponseSystem.response ρ ξ := by
  by_cases hhigh : (S.atLeast high).succeeds ρ ξ
  · have hlow := S.atLeast_succeeds_mono h ρ ξ hhigh
    simp [BoolResponseSystem.toResponseSystem, hhigh, hlow]
  · by_cases hlow : (S.atLeast low).succeeds ρ ξ <;>
      simp [BoolResponseSystem.toResponseSystem, hhigh, hlow]

variable [Fintype Ξ]

/-- ZR-T58 (success-set form): each policy's higher-threshold success set is
contained in its lower-threshold success set. -/
theorem successSet_mono_threshold (S : ScoreSystem Ξ Policy)
    {low high : ℕ} (h : low ≤ high) (ρ : Policy) :
    (S.atLeast high).successSet ρ ⊆ (S.atLeast low).successSet ρ := by
  intro ξ hξ
  apply ((S.atLeast low).mem_successSet_iff ρ ξ).mpr
  apply S.atLeast_succeeds_mono h ρ ξ
  exact ((S.atLeast high).mem_successSet_iff ρ ξ).mp hξ

variable [Nonempty Policy]

/-- ZR-T58 (salvation-complex form): every higher-threshold salvation face
remains a salvation face at a lower threshold. -/
theorem isSalvationFace_mono_threshold (S : ScoreSystem Ξ Policy)
    {low high : ℕ} (h : low ≤ high) (T : Finset Ξ) :
    (S.atLeast high).IsSalvationFace T →
      (S.atLeast low).IsSalvationFace T := by
  rintro ⟨ρ, hρ⟩
  exact ⟨ρ, hρ.trans (S.successSet_mono_threshold h ρ)⟩

variable [DecidableEq Ξ] [Fintype Policy]

/-- The generators of the higher-threshold salvation corner are generators
of the lower-threshold corner. -/
theorem salvationGeneratorSet_mono_threshold (S : ScoreSystem Ξ Policy)
    {low high : ℕ} (h : low ≤ high) :
    (S.atLeast high).salvationGeneratorSet ⊆
      (S.atLeast low).salvationGeneratorSet := by
  rintro x ⟨T, hT, rfl⟩
  exact ⟨T, S.isSalvationFace_mono_threshold h T hT, rfl⟩

/-- ZR-T58 (corner form): raising a threshold shrinks the entire rational
salvation corner, not merely its Boolean generators. -/
theorem salvationCorner_mono_threshold (S : ScoreSystem Ξ Policy)
    {low high : ℕ} (h : low ≤ high) :
    (S.atLeast high).salvationCorner ⊆
      (S.atLeast low).salvationCorner :=
  convexHull_mono (S.salvationGeneratorSet_mono_threshold h)

/-- ZR-T58 (value form): with the score table and policy semantics fixed,
raising the threshold cannot increase the exact best make value. -/
theorem bestMass_mono_threshold (S : ScoreSystem Ξ Policy)
    (μ : FinWeight Ξ) {low high : ℕ} (h : low ≤ high) :
    (S.atLeast high).bestMass μ ≤ (S.atLeast low).bestMass μ := by
  obtain ⟨ρ, hρ⟩ :=
    (S.atLeast high).toResponseSystem.exists_weightedValue_eq_bestValue μ
  change (S.atLeast high).toResponseSystem.bestValue μ ≤
    (S.atLeast low).toResponseSystem.bestValue μ
  rw [← hρ]
  calc
    (S.atLeast high).toResponseSystem.weightedValue μ ρ ≤
        (S.atLeast low).toResponseSystem.weightedValue μ ρ := by
      apply Finset.sum_le_sum
      intro ξ _
      exact mul_le_mul_of_nonneg_left (S.atLeast_response_mono h ρ ξ)
        (μ.nonneg ξ)
    _ ≤ (S.atLeast low).toResponseSystem.bestValue μ :=
      (S.atLeast low).toResponseSystem.weightedValue_le_bestValue μ ρ

/-! ## Signature score ceilings -/

/-- The finite set of scores attained at one atom inside one live signature
fiber. -/
noncomputable def signatureFiberScoreSet (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode) (ξ : Ξ) :
    Finset ℕ :=
  Finset.univ.image fun ρ : signature.Fiber γ => S.score ρ.1 ξ

/-- Every live signature fiber has a nonempty score set. -/
theorem signatureFiberScoreSet_nonempty (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode) (ξ : Ξ) :
    (S.signatureFiberScoreSet signature γ ξ).Nonempty :=
  Finset.univ_nonempty.image _

/-- Maximum fixed score in one live signature fiber at one atom. -/
noncomputable def scoreCeiling (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode) (ξ : Ξ) : ℕ :=
  (S.signatureFiberScoreSet signature γ ξ).max'
    (S.signatureFiberScoreSet_nonempty signature γ ξ)

/-- Every strategy in a live signature fiber is bounded by its score ceiling. -/
theorem score_le_scoreCeiling (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode)
    (ρ : Policy) (hρ : signature.code ρ = γ.1) (ξ : Ξ) :
    S.score ρ ξ ≤ S.scoreCeiling signature γ ξ := by
  unfold scoreCeiling
  apply Finset.le_max'
  exact Finset.mem_image.mpr
    ⟨(⟨ρ, hρ⟩ : signature.Fiber γ), Finset.mem_univ _, rfl⟩

/-- A signature score ceiling remains below the declared global score bound. -/
theorem scoreCeiling_le_maxScore (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode) (ξ : Ξ) :
    S.scoreCeiling signature γ ξ ≤ S.maxScore := by
  unfold scoreCeiling
  apply Finset.max'_le
  intro value hvalue
  obtain ⟨ρ, -, rfl⟩ := Finset.mem_image.mp hvalue
  exact S.score_le ρ.1 ξ

/-- The natural-number maximum defining a live signature ceiling is attained
inside that fiber. -/
theorem exists_score_eq_scoreCeiling (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode) (ξ : Ξ) :
    ∃ ρ : signature.Fiber γ,
      S.score ρ.1 ξ = S.scoreCeiling signature γ ξ := by
  have hmax := Finset.max'_mem (S.signatureFiberScoreSet signature γ ξ)
    (S.signatureFiberScoreSet_nonempty signature γ ξ)
  obtain ⟨ρ, -, hρ⟩ := Finset.mem_image.mp hmax
  exact ⟨ρ, by simpa [scoreCeiling] using hρ⟩

/-- ZR-T59: a signature score ceiling reaches a threshold exactly when some
strategy in that live signature fiber succeeds at the threshold. -/
theorem threshold_le_scoreCeiling_iff (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode)
    (ξ : Ξ) (threshold : ℕ) :
    threshold ≤ S.scoreCeiling signature γ ξ ↔
      ∃ ρ : signature.Fiber γ,
        (S.atLeast threshold).succeeds ρ.1 ξ := by
  constructor
  · intro h
    obtain ⟨ρ, hρ⟩ := S.exists_score_eq_scoreCeiling signature γ ξ
    refine ⟨ρ, ?_⟩
    change threshold ≤ S.score ρ.1 ξ
    simpa [hρ] using h
  · rintro ⟨ρ, hρ⟩
    change threshold ≤ S.score ρ.1 ξ at hρ
    exact hρ.trans (S.score_le_scoreCeiling signature γ ρ.1 ρ.2 ξ)

/-- The contract-level salvation mask of live signature codes, obtained by
thresholding the score-ceiling tensor. -/
noncomputable def signatureSalvationMask (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (threshold : ℕ) (ξ : Ξ) :
    Finset signature.LiveCode :=
  Finset.univ.filter fun γ => threshold ≤ S.scoreCeiling signature γ ξ

/-- ZR-T59 (mask form): membership in the signature salvation mask is exactly
the ceiling-at-least-threshold test. -/
@[simp]
theorem mem_signatureSalvationMask_iff (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (threshold : ℕ) (ξ : Ξ)
    (γ : signature.LiveCode) :
    γ ∈ S.signatureSalvationMask signature threshold ξ ↔
      threshold ≤ S.scoreCeiling signature γ ξ := by
  classical
  simp [signatureSalvationMask]

/-- Equivalently, a live code is in the signature salvation mask exactly when
its fiber contains a policy that succeeds at the threshold. -/
theorem mem_signatureSalvationMask_iff_exists_success
    (S : ScoreSystem Ξ Policy) (signature : PolicySignature Policy)
    (threshold : ℕ) (ξ : Ξ) (γ : signature.LiveCode) :
    γ ∈ S.signatureSalvationMask signature threshold ξ ↔
      ∃ ρ : signature.Fiber γ,
        (S.atLeast threshold).succeeds ρ.1 ξ := by
  rw [S.mem_signatureSalvationMask_iff signature threshold ξ γ,
    S.threshold_le_scoreCeiling_iff signature γ ξ threshold]

/-- The thresholded response envelope of a live signature fiber is precisely
the indicator of the ceiling-defined salvation mask. -/
theorem threshold_envelope_eq_indicator (S : ScoreSystem Ξ Policy)
    (signature : PolicySignature Policy) (γ : signature.LiveCode)
    (ξ : Ξ) (threshold : ℕ) :
    (S.atLeast threshold).toResponseSystem.envelope signature γ ξ =
      if threshold ≤ S.scoreCeiling signature γ ξ then 1 else 0 := by
  by_cases h : threshold ≤ S.scoreCeiling signature γ ξ
  · rw [if_pos h]
    obtain ⟨ρ, hρ⟩ :=
      (S.threshold_le_scoreCeiling_iff signature γ ξ threshold).mp h
    apply le_antisymm
    · apply (S.atLeast threshold).toResponseSystem.envelope_le
      intro policy
      exact ((S.atLeast threshold).response_mem_Icc policy.1 ξ).2
    · have hle := (S.atLeast threshold).toResponseSystem.response_le_envelope
          signature γ ρ.1 ρ.2 ξ
      simpa [BoolResponseSystem.toResponseSystem, hρ] using hle
  · rw [if_neg h]
    apply le_antisymm
    · apply (S.atLeast threshold).toResponseSystem.envelope_le
      intro ρ
      have hfail : ¬(S.atLeast threshold).succeeds ρ.1 ξ := by
        intro hs
        apply h
        exact (S.threshold_le_scoreCeiling_iff signature γ ξ threshold).mpr
          ⟨ρ, hs⟩
      simp [BoolResponseSystem.toResponseSystem, hfail]
    · obtain ⟨ρ, hρ⟩ :=
        (S.atLeast threshold).toResponseSystem.exists_response_eq_envelope
          signature γ ξ
      rw [← hρ]
      exact ((S.atLeast threshold).response_mem_Icc ρ.1 ξ).1

end ScoreSystem

end Zora
