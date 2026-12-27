/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Threshold

/-!
# Threshold filtration fixture

This file internalizes packet fixture ZF-10.  The two policy score rows are
checked exactly at thresholds four and eight, followed by the corresponding
success-set, salvation-complex, salvation-corner, and best-value nesting
facts.
-/

namespace Zora
namespace Fixtures
namespace Threshold

/-- ZF-10's score rows `p = (0,5,10)` and `q = (4,7,3)`, with exact global
score bound ten. -/
def scoreSystem : ScoreSystem (Fin 3) (Fin 2) where
  score := ![![0, 5, 10], ![4, 7, 3]]
  maxScore := 10
  score_le ρ ξ := by
    fin_cases ρ <;> fin_cases ξ <;> norm_num

/-- The ZF-10 contract-four Boolean system. -/
def contractFour : BoolResponseSystem (Fin 3) (Fin 2) :=
  scoreSystem.atLeast 4

/-- The ZF-10 contract-eight Boolean system. -/
def contractEight : BoolResponseSystem (Fin 3) (Fin 2) :=
  scoreSystem.atLeast 8

/-- ZF-10: at threshold four the two response rows are `(0,1,1)` and
`(1,1,0)`. -/
theorem contractFour_response_table :
    contractFour.toResponseSystem.response =
      (![![0, 1, 1], ![1, 1, 0]] : Fin 2 → Fin 3 → ℚ) := by
  funext ρ ξ
  fin_cases ρ <;> fin_cases ξ <;>
    norm_num [contractFour, scoreSystem, ScoreSystem.atLeast,
      BoolResponseSystem.toResponseSystem]

/-- ZF-10: at threshold eight the two response rows are `(0,0,1)` and
`(0,0,0)`. -/
theorem contractEight_response_table :
    contractEight.toResponseSystem.response =
      (![![0, 0, 1], ![0, 0, 0]] : Fin 2 → Fin 3 → ℚ) := by
  funext ρ ξ
  fin_cases ρ <;> fin_cases ξ <;>
    norm_num [contractEight, scoreSystem, ScoreSystem.atLeast,
      BoolResponseSystem.toResponseSystem]

/-- The four exact policy success sets displayed by ZF-10. -/
theorem exact_success_sets :
    contractFour.successSet 0 = {1, 2} ∧
    contractFour.successSet 1 = {0, 1} ∧
    contractEight.successSet 0 = {2} ∧
    contractEight.successSet 1 = ∅ := by
  decide

/-- ZF-10's policywise success-set nesting from contract eight to contract
four. -/
theorem successSet_eight_subset_four (ρ : Fin 2) :
    contractEight.successSet ρ ⊆ contractFour.successSet ρ := by
  exact scoreSystem.successSet_mono_threshold (by norm_num) ρ

/-- ZF-10's salvation-complex nesting. -/
theorem salvationComplex_eight_subset_four (T : Finset (Fin 3)) :
    contractEight.IsSalvationFace T → contractFour.IsSalvationFace T := by
  exact scoreSystem.isSalvationFace_mono_threshold (by norm_num) T

/-- ZF-10's full rational salvation-corner nesting. -/
theorem salvationCorner_eight_subset_four :
    contractEight.salvationCorner ⊆ contractFour.salvationCorner := by
  exact scoreSystem.salvationCorner_mono_threshold (by norm_num)

/-- Unit atom weights for an exact numerical support-value check of ZF-10. -/
def unitWeight : FinWeight (Fin 3) where
  mass := ![1, 1, 1]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- The contract-four response saves exactly two unit-weight atoms. -/
theorem contractFour_bestMass_eq_two :
    contractFour.bestMass unitWeight = 2 := by
  unfold BoolResponseSystem.bestMass
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ :=
      contractFour.toResponseSystem.exists_weightedValue_eq_bestValue unitWeight
    rw [← hρ]
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, contractFour, scoreSystem,
        unitWeight, ScoreSystem.atLeast, BoolResponseSystem.toResponseSystem,
        Fin.sum_univ_succ]
  · have h := contractFour.toResponseSystem.weightedValue_le_bestValue
      unitWeight (0 : Fin 2)
    norm_num [ResponseSystem.weightedValue, contractFour, scoreSystem,
      unitWeight, ScoreSystem.atLeast, BoolResponseSystem.toResponseSystem,
      Fin.sum_univ_succ] at h
    exact h

/-- The contract-eight response saves exactly one unit-weight atom. -/
theorem contractEight_bestMass_eq_one :
    contractEight.bestMass unitWeight = 1 := by
  unfold BoolResponseSystem.bestMass
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ :=
      contractEight.toResponseSystem.exists_weightedValue_eq_bestValue unitWeight
    rw [← hρ]
    fin_cases ρ <;>
      norm_num [ResponseSystem.weightedValue, contractEight, scoreSystem,
        unitWeight, ScoreSystem.atLeast, BoolResponseSystem.toResponseSystem,
        Fin.sum_univ_succ]
  · have h := contractEight.toResponseSystem.weightedValue_le_bestValue
      unitWeight (0 : Fin 2)
    norm_num [ResponseSystem.weightedValue, contractEight, scoreSystem,
      unitWeight, ScoreSystem.atLeast, BoolResponseSystem.toResponseSystem,
      Fin.sum_univ_succ] at h
    exact h

/-- ZF-10 value nesting holds for every nonnegative atom weight; under unit
weights it is the strict numerical inequality `1 < 2`. -/
theorem bestMass_eight_le_four_and_strict_for_unit
    (μ : FinWeight (Fin 3)) :
    contractEight.bestMass μ ≤ contractFour.bestMass μ ∧
      contractEight.bestMass unitWeight < contractFour.bestMass unitWeight := by
  constructor
  · exact scoreSystem.bestMass_mono_threshold μ (by norm_num)
  · rw [contractEight_bestMass_eq_one, contractFour_bestMass_eq_two]
    norm_num

end Threshold
end Fixtures
end Zora
