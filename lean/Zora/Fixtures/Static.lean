/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Bellman
import Zora.Blocker
import Zora.DecisionQuotient
import Zora.Quotient

/-!
# Static finite Zora fixtures

These are exact kernel-checked versions of the packet's small static tables.
They are regression theorems for semantic boundaries, not empirical premises.
-/

namespace Zora
namespace Fixtures
namespace Static

/-! ## ZF-02: optimizer disagreement is not a conflict -/

/-- The four-policy Boolean response table from packet fixture ZF-02. -/
def optimizerDisagreementSystem : BoolResponseSystem (Fin 2) (Fin 4) where
  succeeds ρ ξ :=
    (![![1, 1], ![1, 0], ![0, 1], ![0, 0]] :
      Fin 4 → Fin 2 → Nat) ρ ξ = 1
  decidable_succeeds _ _ := inferInstance

/-- Unit mass on the two ZF-02 atoms. -/
def optimizerDisagreementWeight : FinWeight (Fin 2) where
  mass := ![1, 1]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- ZF-02: distinct locally selected optimizers do not witness a conflict;
policy `0` is one common salvation policy and both exact and atomwise values
are two (`04-ZORA-FINITE-FIXTURES.md`, ZF-02). -/
theorem optimizerDisagreement_has_common_salvation_policy :
    optimizerDisagreementSystem.succeeds 1 0 ∧
    optimizerDisagreementSystem.succeeds 2 1 ∧
    (1 : Fin 4) ≠ 2 ∧
    optimizerDisagreementSystem.IsSalvationFace Finset.univ ∧
    ¬ optimizerDisagreementSystem.IsConflict Finset.univ ∧
    optimizerDisagreementSystem.bestMass optimizerDisagreementWeight = 2 ∧
    optimizerDisagreementSystem.atomwiseValue optimizerDisagreementWeight = 2 := by
  constructor
  · decide
  constructor
  · decide
  constructor
  · decide
  have hface : optimizerDisagreementSystem.IsSalvationFace Finset.univ := by
    refine ⟨0, ?_⟩
    decide
  refine ⟨hface, ?_, ?_, ?_⟩
  · exact fun hconflict => hconflict.1 hface
  · unfold BoolResponseSystem.bestMass
    apply le_antisymm
    · obtain ⟨ρ, hρ⟩ :=
        optimizerDisagreementSystem.toResponseSystem.exists_weightedValue_eq_bestValue
          optimizerDisagreementWeight
      rw [← hρ]
      fin_cases ρ <;>
        norm_num [ResponseSystem.weightedValue, optimizerDisagreementSystem,
          optimizerDisagreementWeight, BoolResponseSystem.toResponseSystem,
          Fin.sum_univ_succ]
    · have h :=
        optimizerDisagreementSystem.toResponseSystem.weightedValue_le_bestValue
          optimizerDisagreementWeight (0 : Fin 4)
      norm_num [ResponseSystem.weightedValue, optimizerDisagreementSystem,
        optimizerDisagreementWeight, BoolResponseSystem.toResponseSystem,
        Fin.sum_univ_succ] at h
      exact h
  · have hall : ∀ ξ, optimizerDisagreementSystem.IsSalvageable ξ := by
      intro ξ
      fin_cases ξ <;> exact ⟨0, by decide⟩
    norm_num [BoolResponseSystem.atomwiseValue, hall,
      optimizerDisagreementWeight, Fin.sum_univ_succ]

/-! ## ZF-05: strict merge before max -/

/-- ZF-05: the packet's two-cell table has shared value one, independently
split value two, and hence a strict merge-before-max gap
(`04-ZORA-FINITE-FIXTURES.md`, ZF-05). -/
theorem mergeBeforeMax_shared_one_split_two :
    ResponseTree.finiteMax (fun choice : Fin 2 ↦
      ∑ cell : Fin 2, ResponseTree.twoCellResponse choice cell) = 1 ∧
    (∑ cell : Fin 2, ResponseTree.finiteMax
      (fun choice : Fin 2 ↦ ResponseTree.twoCellResponse choice cell)) = 2 ∧
    ResponseTree.finiteMax (fun choice : Fin 2 ↦
      ∑ cell : Fin 2, ResponseTree.twoCellResponse choice cell) <
      ∑ cell : Fin 2, ResponseTree.finiteMax
        (fun choice : Fin 2 ↦ ResponseTree.twoCellResponse choice cell) := by
  refine ⟨ResponseTree.twoCellResponse_shared_max, ?_,
    ResponseTree.strict_merge_before_max_two_cells⟩
  simp [ResponseTree.twoCellResponse_cell_max]

/-! ## ZF-06: response-null belief movement -/

/-- The two response columns `(1,0,0)` and `(0,1,0)` from ZF-06. -/
def responseNullSystem : ResponseSystem (Fin 3) (Fin 2) where
  response := ![![1, 0, 0], ![0, 1, 0]]

/-- Belief `(3,2,5)/10` from ZF-06. -/
def responseNullBelief : FinWeight (Fin 3) where
  mass := ![3 / 10, 2 / 10, 5 / 10]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- Belief `(4,3,3)/10` from ZF-06. -/
def responseNullBelief' : FinWeight (Fin 3) where
  mass := ![4 / 10, 3 / 10, 3 / 10]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- ZF-06: the displacement `(1,1,-2)/10` is response-null, and the exact
`p-q` comparison is `1/10` under both beliefs
(`04-ZORA-FINITE-FIXTURES.md`, ZF-06). -/
theorem responseNullMovement_preserves_one_tenth_comparison :
    responseNullSystem.DecisionNull
      (fun ξ => responseNullBelief'.mass ξ - responseNullBelief.mass ξ) ∧
    responseNullSystem.rawPairwiseGap responseNullBelief.mass 0 1 = 1 / 10 ∧
    responseNullSystem.rawPairwiseGap responseNullBelief'.mass 0 1 = 1 / 10 := by
  constructor
  · intro ρ σ
    fin_cases ρ <;> fin_cases σ <;>
      norm_num [ResponseSystem.dot, ResponseSystem.responseDiff,
        responseNullSystem, responseNullBelief, responseNullBelief',
        Fin.sum_univ_succ]
  constructor <;>
    norm_num [ResponseSystem.rawPairwiseGap, ResponseSystem.rawWeightedValue,
      ResponseSystem.dot, responseNullSystem, responseNullBelief,
      responseNullBelief', Fin.sum_univ_succ]

/-! ## ZF-08: one higher-order salvation conflict -/

/-- The three two-of-three success sets from packet fixture ZF-08. -/
def higherConflictSystem : BoolResponseSystem (Fin 3) (Fin 3) where
  succeeds ρ ξ :=
    (![![1, 1, 0], ![0, 1, 1], ![1, 0, 1]] :
      Fin 3 → Fin 3 → Nat) ρ ξ = 1
  decidable_succeeds _ _ := inferInstance

/-- Atom weights `(2,3,5)` from ZF-08. -/
def higherConflictWeight : FinWeight (Fin 3) where
  mass := ![2, 3, 5]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- Computable salvation-face decision procedure for the finite ZF-08 table. -/
instance higherConflictSalvationFaceDecidable (C : Finset (Fin 3)) :
    Decidable (higherConflictSystem.IsSalvationFace C) := by
  unfold BoolResponseSystem.IsSalvationFace
  infer_instance

/-- Computable conflict decision procedure for the finite ZF-08 table. -/
instance higherConflictConflictDecidable (C : Finset (Fin 3)) :
    Decidable (higherConflictSystem.IsConflict C) := by
  unfold BoolResponseSystem.IsConflict BoolResponseSystem.IsNonface
  infer_instance

/-- ZF-08: the full three-atom set is the unique minimal conflict. -/
theorem higherConflict_unique (C : Finset (Fin 3)) :
    higherConflictSystem.IsConflict C ↔ C = Finset.univ := by
  decide +revert

/-- ZF-08: exact success is eight and total mass is ten. -/
theorem higherConflict_bestMass_eight_total_ten :
    higherConflictSystem.bestMass higherConflictWeight = 8 ∧
    higherConflictWeight.total = 10 := by
  constructor
  · unfold BoolResponseSystem.bestMass
    apply le_antisymm
    · obtain ⟨ρ, hρ⟩ :=
        higherConflictSystem.toResponseSystem.exists_weightedValue_eq_bestValue
          higherConflictWeight
      rw [← hρ]
      fin_cases ρ <;>
        norm_num [ResponseSystem.weightedValue, higherConflictSystem,
          higherConflictWeight, BoolResponseSystem.toResponseSystem,
          Fin.sum_univ_succ]
    · have h := higherConflictSystem.toResponseSystem.weightedValue_le_bestValue
          higherConflictWeight (1 : Fin 3)
      norm_num [ResponseSystem.weightedValue, higherConflictSystem,
        higherConflictWeight, BoolResponseSystem.toResponseSystem,
        Fin.sum_univ_succ] at h
      exact h
  · norm_num [FinWeight.total, higherConflictWeight, Fin.sum_univ_succ]

/-- ZF-08: unavoidable failure and the exact minimum transversal mass are two;
the singleton containing the weakest atom attains the lower bound. -/
theorem higherConflict_minimumTransversal_two :
    higherConflictSystem.failureMass higherConflictWeight = 2 ∧
    (∀ F, higherConflictSystem.HitsAllConflicts F →
      2 ≤ higherConflictWeight.setMass F) ∧
    higherConflictSystem.HitsAllConflicts ({0} : Finset (Fin 3)) ∧
    higherConflictWeight.setMass ({0} : Finset (Fin 3)) = 2 := by
  have hfailure : higherConflictSystem.failureMass higherConflictWeight = 2 := by
    unfold BoolResponseSystem.failureMass
    rw [higherConflict_bestMass_eight_total_ten.1,
      higherConflict_bestMass_eight_total_ten.2]
    norm_num
  refine ⟨hfailure, ?_, ?_, ?_⟩
  · intro F hF
    rw [← hfailure]
    exact higherConflictSystem.failureMass_le_setMass_of_hitsAllConflicts
      higherConflictWeight hF
  · intro C hC
    rw [(higherConflict_unique C).mp hC]
    simp
  · norm_num [FinWeight.setMass, higherConflictWeight]

/-- The single-conflict rational packing of weight two from ZF-08. -/
noncomputable def higherConflictPacking :
    BoolResponseSystem.ConflictPacking higherConflictSystem higherConflictWeight where
  weight C := if C = Finset.univ then 2 else 0
  nonneg C := by split_ifs <;> norm_num
  zero_of_not_conflict C hC := by
    have hne : C ≠ Finset.univ := fun h => hC ((higherConflict_unique C).mpr h)
    simp [hne]
  capacity ξ := by
    classical
    have hsum :
        (∑ C : Finset (Fin 3),
          if ξ ∈ C then (if C = Finset.univ then (2 : ℚ) else 0) else 0) = 2 := by
      rw [Finset.sum_eq_single (Finset.univ : Finset (Fin 3))]
      · simp
      · intro C _ hne
        simp [hne]
      · simp
    calc
      (∑ C : Finset (Fin 3),
          if ξ ∈ C then (if C = Finset.univ then (2 : ℚ) else 0) else 0) = 2 := hsum
      _ ≤ higherConflictWeight.mass ξ := by
        fin_cases ξ <;> norm_num [higherConflictWeight]

/-- The ZF-08 packing assigns weight two to the unique conflict. -/
theorem higherConflictPacking_value : higherConflictPacking.value = 2 := by
  classical
  unfold BoolResponseSystem.ConflictPacking.value higherConflictPacking
  rw [Finset.sum_eq_single (Finset.univ : Finset (Fin 3))]
  · simp
  · intro C _ hne
    simp [hne]
  · simp

/-- ZF-08: the weight-two conflict packing saturates the weakest capacity and
certifies the exact upper `10 - 2 = 8`. -/
theorem higherConflictPacking_saturates_exact_upper :
    higherConflictPacking.value = 2 ∧
    (∑ C : Finset (Fin 3),
      if (0 : Fin 3) ∈ C then higherConflictPacking.weight C else 0) = 2 ∧
    higherConflictSystem.bestMass higherConflictWeight =
      higherConflictWeight.total - higherConflictPacking.value := by
  constructor
  · exact higherConflictPacking_value
  constructor
  · classical
    change (∑ C : Finset (Fin 3),
      if (0 : Fin 3) ∈ C then (if C = Finset.univ then 2 else 0) else 0) = 2
    rw [Finset.sum_eq_single (Finset.univ : Finset (Fin 3))]
    · simp
    · intro C _ hne
      simp [hne]
    · simp
  · rw [higherConflict_bestMass_eight_total_ten.1,
      higherConflict_bestMass_eight_total_ten.2, higherConflictPacking_value]
    norm_num

/-! ## ZF-11: duplicate policy and latent-row quotients -/

/-- The three-column ZF-11 system whose first two columns are duplicates. -/
def duplicatePolicySystem : ResponseSystem (Fin 3) (Fin 3) where
  response := ![![1, 0, 1], ![1, 0, 1], ![0, 1, 0]]

/-- The exact two-column quotient of `duplicatePolicySystem`. -/
def duplicatePolicyQuotient :
    ResponseSystem.PolicyQuotient duplicatePolicySystem (Fin 2) where
  project ρ := if ρ = 2 then 1 else 0
  surjective code := by
    fin_cases code
    · exact ⟨0, by simp⟩
    · exact ⟨2, by simp⟩
  reduced := ![![1, 0, 1], ![0, 1, 0]]
  factor ρ ξ := by
    fin_cases ρ <;> fin_cases ξ <;> decide

/-- ZF-11: quotienting the duplicate policy columns preserves every support
value, for every nonnegative rational weight. -/
theorem duplicatePolicyQuotient_preservesEveryBestValue
    (μ : FinWeight (Fin 3)) :
    (duplicatePolicyQuotient.toResponseSystem duplicatePolicySystem).bestValue μ =
      duplicatePolicySystem.bestValue μ :=
  duplicatePolicyQuotient.bestValue_policyQuotient duplicatePolicySystem μ

/-- The ZF-11 system with duplicate latent rows `0` and `1`. -/
def duplicateRowSystem : ResponseSystem (Fin 3) (Fin 2) where
  response := ![![1, 1, 0], ![0, 0, 1]]

/-- The exact two-row quotient merging duplicate rows `0` and `1`. -/
def duplicateRowQuotient :
    ResponseSystem.RowQuotient duplicateRowSystem (Fin 2) where
  project ξ := if ξ = 2 then 1 else 0
  reduced := ![![1, 0], ![0, 1]]
  factor ρ ξ := by
    fin_cases ρ <;> fin_cases ξ <;> decide

/-- Original weights `(2,5,7)` for the duplicate-row fixture. -/
def duplicateRowWeight : FinWeight (Fin 3) where
  mass := ![2, 5, 7]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- ZF-11: pushing through the row quotient produces `(7,7)`, and both the
original and reduced systems have exact value seven. -/
theorem duplicateRowQuotient_weights_and_values :
    (duplicateRowWeight.pushWeight duplicateRowQuotient.project).mass = ![7, 7] ∧
    duplicateRowSystem.bestValue duplicateRowWeight = 7 ∧
    (duplicateRowQuotient.toResponseSystem duplicateRowSystem).bestValue
      (duplicateRowWeight.pushWeight duplicateRowQuotient.project) = 7 := by
  have hpush :
      (duplicateRowWeight.pushWeight duplicateRowQuotient.project).mass = ![7, 7] := by
    funext j
    fin_cases j
    · change (∑ ξ with ¬ξ = (2 : Fin 3), duplicateRowWeight.mass ξ) = 7
      have hfilter :
          (Finset.univ.filter fun ξ : Fin 3 => ¬ξ = 2) = {0, 1} := by
        decide
      rw [hfilter]
      norm_num [duplicateRowWeight]
    · change (∑ ξ with ξ = (2 : Fin 3), duplicateRowWeight.mass ξ) = 7
      have hfilter :
          (Finset.univ.filter fun ξ : Fin 3 => ξ = 2) = {2} := by
        decide
      rw [hfilter]
      simp only [Finset.sum_singleton]
      simp [duplicateRowWeight]
  have hvalue (ρ : Fin 2) :
      (duplicateRowQuotient.toResponseSystem duplicateRowSystem).weightedValue
        (duplicateRowWeight.pushWeight duplicateRowQuotient.project) ρ = 7 := by
    unfold ResponseSystem.weightedValue
    rw [hpush]
    fin_cases ρ <;>
      norm_num [duplicateRowQuotient,
        ResponseSystem.RowQuotient.toResponseSystem, Fin.sum_univ_succ]
  have hreduced :
      (duplicateRowQuotient.toResponseSystem duplicateRowSystem).bestValue
        (duplicateRowWeight.pushWeight duplicateRowQuotient.project) = 7 := by
    apply le_antisymm
    · obtain ⟨ρ, hρ⟩ :=
        (duplicateRowQuotient.toResponseSystem duplicateRowSystem).exists_weightedValue_eq_bestValue
          (duplicateRowWeight.pushWeight duplicateRowQuotient.project)
      rw [← hρ]
      exact (hvalue ρ).le
    · have h :=
        (duplicateRowQuotient.toResponseSystem duplicateRowSystem).weightedValue_le_bestValue
          (duplicateRowWeight.pushWeight duplicateRowQuotient.project) (0 : Fin 2)
      rw [hvalue 0] at h
      exact h
  refine ⟨hpush, ?_, hreduced⟩
  rw [← duplicateRowQuotient.bestValue_pushWeight duplicateRowSystem
    duplicateRowWeight]
  exact hreduced

#print axioms optimizerDisagreement_has_common_salvation_policy
#print axioms mergeBeforeMax_shared_one_split_two
#print axioms responseNullMovement_preserves_one_tenth_comparison
#print axioms higherConflict_unique
#print axioms higherConflict_bestMass_eight_total_ten
#print axioms higherConflict_minimumTransversal_two
#print axioms higherConflictPacking_value
#print axioms higherConflictPacking_saturates_exact_upper
#print axioms duplicatePolicyQuotient_preservesEveryBestValue
#print axioms duplicateRowQuotient_weights_and_values

end Static
end Fixtures
end Zora
