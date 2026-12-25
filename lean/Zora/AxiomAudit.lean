/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Bellman
import Zora.Blocker
import Zora.CertifiedRegret
import Zora.Completion
import Zora.CompletionGeometry
import Zora.Conjectures
import Zora.DecisionQuotient
import Zora.FiniteResponse
import Zora.Fixtures
import Zora.GeometricCorollaries
import Zora.Grammar
import Zora.ModelBelief
import Zora.ModelFactor
import Zora.NormalFan
import Zora.OuterCompletion
import Zora.Pivotal
import Zora.Quotient
import Zora.Residual
import Zora.ResponsePolytope
import Zora.ResponseTree
import Zora.ResponseTreePolytope
import Zora.Revelation
import Zora.RevelationBlockwise
import Zora.Salvation
import Zora.SalvationCorner
import Zora.Signature
import Zora.SignatureSalvation
import Zora.Substitution
import Zora.Threshold
import Zora.Tower
import Zora.Fixtures.Model
import Zora.Fixtures.Revelation
import Zora.Fixtures.Static
import Zora.Fixtures.Threshold

/-!
# Central Zora axiom audit

This file imports every completed game-independent Zora module and finite
fixture directly, then asks the kernel for the axiom dependencies of every
explicitly exported theorem or lemma.  Generated recursor, projection, equation,
and implementation-proof declarations are not public theorem declarations and
are therefore not duplicated here.

Audited explicit theorem/lemma declarations: 317.
-/

/-! ## Zora/Bellman.lean -/
#print axioms Zora.ResponseTree.sum_maskedResponse_eq_restrictWeight
#print axioms Zora.ResponseTree.terminal_bestValue
#print axioms Zora.ResponseTree.focal_weightedValue
#print axioms Zora.ResponseTree.le_finiteMax
#print axioms Zora.ResponseTree.finiteMax_le
#print axioms Zora.ResponseTree.exists_eq_finiteMax
#print axioms Zora.ResponseTree.focal_bestValue
#print axioms Zora.ResponseTree.public_weightedValue_eq_sum
#print axioms Zora.ResponseTree.public_bestValue
#print axioms Zora.ResponseTree.finiteMax_sum_le_sum_finiteMax
#print axioms Zora.ResponseTree.finiteMax_sum_lt_sum_finiteMax
#print axioms Zora.ResponseTree.twoCellResponse_shared_sum
#print axioms Zora.ResponseTree.twoCellResponse_shared_max
#print axioms Zora.ResponseTree.twoCellResponse_cell_max
#print axioms Zora.ResponseTree.strict_merge_before_max_two_cells
/-! ## Zora/Blocker.lean -/
#print axioms Zora.FinWeight.setMass_add_setMass_compl
#print axioms Zora.FinWeight.setMass_union_of_disjoint
#print axioms Zora.BoolResponseSystem.conflict_nonempty
#print axioms Zora.BoolResponseSystem.exists_conflict_subset_of_nonface
#print axioms Zora.BoolResponseSystem.hitsAllConflicts_iff_compl_salvation
#print axioms Zora.BoolResponseSystem.compl_failureSet
#print axioms Zora.BoolResponseSystem.failureSet_hitsAllConflicts
#print axioms Zora.BoolResponseSystem.failureMass_le_setMass_of_hitsAllConflicts
#print axioms Zora.BoolResponseSystem.exists_hitsAllConflicts_setMass_eq_failureMass
#print axioms Zora.BoolResponseSystem.failureMass_transversal_spec
#print axioms Zora.BoolResponseSystem.singleton_isSalvationFace_iff
#print axioms Zora.BoolResponseSystem.isConflict_singleton_iff_isDoom
#print axioms Zora.BoolResponseSystem.conflict_eq_singleton_of_doom_mem
#print axioms Zora.BoolResponseSystem.mem_doomSet_iff
#print axioms Zora.BoolResponseSystem.informationConflict_disjoint_doomSet
#print axioms Zora.BoolResponseSystem.doomSet_subset_of_hitsAllConflicts
#print axioms Zora.BoolResponseSystem.sdiff_doomSet_isInformationTransversal
#print axioms Zora.BoolResponseSystem.doomSet_union_hitsAllConflicts
#print axioms Zora.BoolResponseSystem.informationFailureMass_le_setMass
#print axioms Zora.BoolResponseSystem.exists_informationTransversal_setMass_eq
#print axioms Zora.BoolResponseSystem.failureMass_eq_doomMass_add_informationFailureMass
#print axioms Zora.BoolResponseSystem.successCountOn_le_card_sub_one
#print axioms Zora.BoolResponseSystem.ConflictPacking.value_le_setMass_of_hits
#print axioms Zora.BoolResponseSystem.ConflictPacking.value_le_failureMass
#print axioms Zora.BoolResponseSystem.ConflictPacking.bestMass_le_total_sub_value
/-! ## Zora/CertifiedRegret.lean -/
#print axioms Zora.FiniteOuterFamily.weightedValue_le
#print axioms Zora.FiniteOuterFamily.bestValue_le
#print axioms Zora.ResponseSystem.regret_nonneg
#print axioms Zora.ResponseSystem.regret_le_upper_sub_lower
#print axioms Zora.ResponseSystem.certifiedWidth_mono
#print axioms Zora.ResponseSystem.executableLower_mono
#print axioms Zora.ResponseSystem.bestValue_eq_weightedValue_of_eq_upper
#print axioms Zora.ResponseSystem.bestValue_eq_of_policy_eq_finiteOuter
/-! ## Zora/Completion.lean -/
#print axioms Zora.PolicyLibrary.mem_insert_self
#print axioms Zora.ResponseSystem.bestValue_restrict_full
#print axioms Zora.ResponseSystem.bestValue_restrict_eq_of_responseCovered
#print axioms Zora.ResponseSystem.bestValue_restrict_eq_iff_noImprovingColumn
#print axioms Zora.ResponseSystem.exists_improving_column_of_lt
#print axioms Zora.ResponseSystem.bestValue_restrict_insert_gt
#print axioms Zora.ResponseSystem.exact_or_exists_strict_insert
/-! ## Zora/CompletionGeometry.lean -/
#print axioms Zora.ResponseSystem.responseSet_restrict_eq_of_responseCovered
#print axioms Zora.ResponseSystem.responsePolytope_restrict_eq_of_responseCovered
#print axioms Zora.ResponseSystem.exists_omitted_responseColumn_of_strict_supportGap
#print axioms Zora.ResponseSystem.exists_omitted_responseColumn_of_finiteOuter_supportGap
#print axioms Zora.PolicyLibrary.missingCount_insert_lt
#print axioms Zora.PolicyLibrary.properInsertion_wellFounded
#print axioms Zora.ResponseSystem.fullLibrary_exact_value_and_polytope
/-! ## Zora/DecisionQuotient.lean -/
#print axioms Zora.ResponseSystem.dot_add_left
#print axioms Zora.ResponseSystem.dot_sub_left
#print axioms Zora.ResponseSystem.rawPairwiseGap_eq_dot_responseDiff
#print axioms Zora.ResponseSystem.rawWeightedValue_mass
#print axioms Zora.ResponseSystem.rawPairwiseGap_eq_of_decisionNull_sub
#print axioms Zora.ResponseSystem.rawComparison_iff_of_decisionNull_sub
#print axioms Zora.ResponseSystem.weightedComparison_iff_of_decisionNull_sub
#print axioms Zora.ResponseSystem.argmax_eq_of_decisionNull_sub
#print axioms Zora.ResponseSystem.responseDiff_self
#print axioms Zora.ResponseSystem.responseDiff_eq_sub_anchored
#print axioms Zora.ResponseSystem.responseDifferenceSpan_eq_anchoredDifferenceSpan
#print axioms Zora.ResponseSystem.responseDifferenceSpan_finrank_le_card_latent
#print axioms Zora.ResponseSystem.responseDifferenceSpan_finrank_le_card_policy_sub_one
#print axioms Zora.ResponseSystem.responseDifferenceSpan_finrank_le_min
/-! ## Zora/FiniteResponse.lean -/
#print axioms Zora.FinWeight.add_mass
#print axioms Zora.FinWeight.total_add
#print axioms Zora.FinWeight.scale_mass
#print axioms Zora.FinWeight.total_scale
#print axioms Zora.FinWeight.mix_mass
#print axioms Zora.FinWeight.isProb_mix
#print axioms Zora.ResponseSystem.valueSet_nonempty
#print axioms Zora.ResponseSystem.weightedValue_le_bestValue
#print axioms Zora.ResponseSystem.exists_weightedValue_eq_bestValue
#print axioms Zora.ResponseSystem.bestValue_spec
#print axioms Zora.ResponseSystem.mem_argmax_iff
#print axioms Zora.ResponseSystem.argmax_nonempty
#print axioms Zora.ResponseSystem.weightedValue_congr
#print axioms Zora.ResponseSystem.bestValue_congr
#print axioms Zora.ResponseSystem.weightedValue_scale
#print axioms Zora.ResponseSystem.bestValue_scale
#print axioms Zora.ResponseSystem.weightedValue_add
#print axioms Zora.ResponseSystem.bestValue_add_le
#print axioms Zora.ResponseSystem.bestValue_mix_le
#print axioms Zora.ResponseSystem.bestValue_convex
#print axioms Zora.ResponseSystem.bestValue_restrictPolicies_le
#print axioms Zora.ResponseSystem.bestValue_restrictPolicies_mono
/-! ## Zora/GeometricCorollaries.lean -/
#print axioms Zora.ResponseSystem.exists_originalColumn_extremePoint_exposedMaxFace
#print axioms Zora.BoolResponseSystem.sum_le_card_sub_one_of_mem_salvationCorner
#print axioms Zora.ResponseTree.grammar_responsePolytope_subset
/-! ## Zora/Grammar.lean -/
#print axioms Zora.ResponseTree.grammar_response_range_subset
#print axioms Zora.ResponseTree.grammar_bestValue_le
#print axioms Zora.ResponseTree.focal_response_range_eq_grammar_union_residual
#print axioms Zora.ResponseTree.focal_bestValue_le_max_grammar_residual
/-! ## Zora/ModelBelief.lean -/
#print axioms Zora.ConditionalTypeKernel.augmentedSystem_response
#print axioms Zora.ConditionalTypeKernel.typePartition_block
#print axioms Zora.ConditionalTypeKernel.augmentedWeight_mass
#print axioms Zora.ConditionalTypeKernel.augmentedWeight_total
#print axioms Zora.ConditionalTypeKernel.augmentedWeight_isProb
#print axioms Zora.ConditionalTypeKernel.weightedValue_augmented_eq_sum_types
#print axioms Zora.ConditionalTypeKernel.pointTypeWeight_mass_same
#print axioms Zora.ConditionalTypeKernel.pointTypeWeight_total
#print axioms Zora.ConditionalTypeKernel.weightedValue_pointType
#print axioms Zora.ConditionalTypeKernel.bestValue_pointType
#print axioms Zora.ConditionalTypeKernel.bestValue_le_typeSeparatedValue
#print axioms Zora.ConditionalTypeKernel.bestValue_eq_typeSeparatedValue_iff_exists_commonTypeOptimizer
#print axioms Zora.ConditionalTypeKernel.bestValue_eq_typeSeparatedValue_of_fullSupport_reweight
/-! ## Zora/ModelFactor.lean -/
#print axioms Zora.SeatFactorWeight.observe_cover
#print axioms Zora.SeatFactorWeight.observe_factor_self
#print axioms Zora.SeatFactorWeight.observe_factor_of_ne
#print axioms Zora.SeatFactorWeight.observe_mass
#print axioms Zora.CorrelatedProfileWeight.jointMass_nonneg
#print axioms Zora.CorrelatedProfileWeight.total_jointMass_eq_profile_mixture
#print axioms Zora.CorrelatedProfileWeight.jointValue_eq_profile_mixture
/-! ## Zora/NormalFan.lean -/
#print axioms Zora.ResponseSystem.optimalityRegion_eq_iInter_pairwiseHalfspace
#print axioms Zora.ResponseSystem.mem_argmax_iff_optimalAt
#print axioms Zora.ResponseSystem.bestValue_eq_weightedValue_of_optimalAt
/-! ## Zora/OuterCompletion.lean -/
#print axioms Zora.ResponseSystem.FiniteOuterColumns.candidate_weightedValue
#print axioms Zora.ResponseSystem.FiniteOuterColumns.exists_linearValue_eq_support
#print axioms Zora.ResponseSystem.FiniteOuterColumns.bestValue_le_support
#print axioms Zora.ResponseSystem.FiniteOuterColumns.support_mono
#print axioms Zora.ResponseSystem.FiniteOuterColumns.support_inter_le_left
#print axioms Zora.ResponseSystem.FiniteOuterColumns.support_inter_le_right
#print axioms Zora.ResponseSystem.FiniteOuterColumns.card_eraseSpurious_lt
#print axioms Zora.ResponseSystem.FiniteOuterColumns.support_eraseSpurious_le
#print axioms Zora.ResponseSystem.FiniteOuterColumns.bestValue_restrict_eq_of_lower_eq_support
#print axioms Zora.ResponseSystem.FiniteOuterColumns.exists_improving_insert_or_spurious_erase
#print axioms Zora.ResponseSystem.FiniteOuterColumns.completionStep_measure_lt
#print axioms Zora.ResponseSystem.FiniteOuterColumns.completionStep_wellFounded
#print axioms Zora.ResponseSystem.FiniteOuterColumns.exact_or_exists_completionStep
#print axioms Zora.ResponseSystem.FiniteOuterColumns.exists_completionRun_to_exact
/-! ## Zora/Pivotal.lean -/
#print axioms Zora.ResponseSystem.policyChord_eq_neg_one_or_zero_or_one
#print axioms Zora.ResponseSystem.signedGap_eq_weightedValue_sub
#print axioms Zora.ResponseSystem.signedGap_eq_positive_sub_negative
#print axioms Zora.ResponseSystem.totalPivotalMass_eq_sum_abs_policyChord
#print axioms Zora.ResponseSystem.positivePivotalMass_nonneg
#print axioms Zora.ResponseSystem.negativePivotalMass_nonneg
#print axioms Zora.ResponseSystem.totalPivotalMass_nonneg
#print axioms Zora.ResponseSystem.pairwise_tie_iff_signedGap_eq_zero
/-! ## Zora/Quotient.lean -/
#print axioms Zora.FinWeight.pushWeight_mass
#print axioms Zora.FinWeight.total_pushWeight
#print axioms Zora.ResponseSystem.policyEquivalent_equivalence
#print axioms Zora.ResponseSystem.weightedValue_eq_of_policyEquivalent
#print axioms Zora.ResponseSystem.PolicyQuotient.weightedValue_project
#print axioms Zora.ResponseSystem.PolicyQuotient.bestValue_policyQuotient
#print axioms Zora.ResponseSystem.RowQuotient.weightedValue_pushWeight
#print axioms Zora.ResponseSystem.RowQuotient.bestValue_pushWeight
/-! ## Zora/Residual.lean -/
#print axioms Zora.ActionLikelihood.evidence_nonneg
#print axioms Zora.ActionLikelihood.evidence_pos_of_supportCompleteResidual
#print axioms Zora.ActionLikelihood.evidence_ne_zero_of_supportCompleteResidual
/-! ## Zora/ResponsePolytope.lean -/
#print axioms Zora.ResponseSystem.linearValue_isLinearMap
#print axioms Zora.ResponseSystem.linearValue_response
#print axioms Zora.ResponseSystem.response_mem_responsePolytope
#print axioms Zora.ResponseSystem.linearValue_le_bestValue_of_mem_responsePolytope
#print axioms Zora.ResponseSystem.exists_response_mem_responsePolytope_linearValue_eq_bestValue
#print axioms Zora.ResponseSystem.bestValue_responsePolytope_support_spec
#print axioms Zora.ResponseSystem.convex_exposedMaxFace
#print axioms Zora.ResponseSystem.exists_originalColumn_mem_exposedMaxFace
/-! ## Zora/ResponseTree.lean -/
#print axioms Zora.ResponseTree.maskedResponse_apply
#print axioms Zora.ResponseTree.maskedResponse_of_mem
#print axioms Zora.ResponseTree.maskedResponse_of_not_mem
#print axioms Zora.ResponseTree.restrictWeight_mass
#print axioms Zora.ResponseTree.branchWeight_mass
#print axioms Zora.ResponseTree.terminal_response_range
#print axioms Zora.ResponseTree.mem_focal_response_range_iff
#print axioms Zora.ResponseTree.publicSystem_response_apply
#print axioms Zora.ResponseTree.mem_public_response_range_iff
/-! ## Zora/ResponseTreePolytope.lean -/
#print axioms Zora.ResponseTree.terminal_responsePolytope
#print axioms Zora.ResponseTree.convexHull_iUnion_convexHull
#print axioms Zora.ResponseTree.focal_responseSet_eq_iUnion
#print axioms Zora.ResponseTree.focal_responsePolytope
#print axioms Zora.ResponseTree.pastePublic_isLinearMap
#print axioms Zora.ResponseTree.public_responseSet_eq_paste_pi
#print axioms Zora.ResponseTree.public_responsePolytope_eq_paste_pi
/-! ## Zora/Revelation.lean -/
#print axioms Zora.FinWeight.mass_le_total
#print axioms Zora.FinWeight.mass_eq_zero_of_total_eq_zero
#print axioms Zora.FinWeight.total_nonneg
#print axioms Zora.ResponseSystem.revelationValue_mono_partition
#print axioms Zora.ResponseSystem.revelationValue_mono_signature
#print axioms Zora.ResponseSystem.revelationValue_bivariate_mono
#print axioms Zora.ResponseSystem.revelationValue_coarse
#print axioms Zora.ResponseSystem.revelationValue_unitSignature
#print axioms Zora.ResponseSystem.exists_response_eq_atomwiseResponse
#print axioms Zora.ResponseSystem.revelationValue_atomicPartition
#print axioms Zora.ResponseSystem.revelationValue_coarse_identity
#print axioms Zora.ResponseSystem.revelationWeightedValue_eq_sum_blocks
#print axioms Zora.ResponseSystem.weightedValue_eq_zero_of_total_eq_zero
#print axioms Zora.ResponseSystem.signatureValue_eq_zero_of_total_eq_zero
#print axioms Zora.ResponseSystem.revelationValue_coarse_eq_iff_exists_commonBlockOptimizer
/-! ## Zora/RevelationBlockwise.lean -/
#print axioms Zora.ResponseSystem.revelationValue_eq_sum_signatureValue_onBlock
#print axioms Zora.ResponseSystem.revelationValue_bivariate_chains
#print axioms Zora.ResponseSystem.revelationWeightedValue_lift
#print axioms Zora.ResponseSystem.revelationValue_eq_iff_exists_blockwiseCommonOptimizer
/-! ## Zora/Salvation.lean -/
#print axioms Zora.FinWeight.setMass_nonneg
#print axioms Zora.FinWeight.setMass_mono
#print axioms Zora.BoolResponseSystem.mem_successSet_iff
#print axioms Zora.BoolResponseSystem.empty_isSalvationFace
#print axioms Zora.BoolResponseSystem.isSalvationFace_mono
#print axioms Zora.BoolResponseSystem.weightedValue_eq_setMass_successSet
#print axioms Zora.BoolResponseSystem.setMass_le_bestMass_of_salvation
#print axioms Zora.BoolResponseSystem.exists_salvationFace_setMass_eq_bestMass
#print axioms Zora.BoolResponseSystem.bestMass_salvationFace_spec
#print axioms Zora.BoolResponseSystem.policyTerm_le_atomwiseTerm
#print axioms Zora.BoolResponseSystem.bestMass_le_atomwiseValue
#print axioms Zora.BoolResponseSystem.weightedValue_eq_atomwiseValue_of_commonOptimizer
#print axioms Zora.BoolResponseSystem.weightedValue_lt_atomwiseValue_of_positive_failure
#print axioms Zora.BoolResponseSystem.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer
#print axioms Zora.BoolResponseSystem.bestMass_eq_atomwiseValue_of_fullSupport_reweight
/-! ## Zora/SalvationCorner.lean -/
#print axioms Zora.BoolResponseSystem.response_mem_Icc
#print axioms Zora.BoolResponseSystem.responsePolytope_mem_unitCube
#print axioms Zora.BoolResponseSystem.convex_downwardResponsePolytope
#print axioms Zora.BoolResponseSystem.salvationGenerator_mem_downwardResponsePolytope
#print axioms Zora.BoolResponseSystem.salvationCorner_subset_downwardResponsePolytope
#print axioms Zora.BoolResponseSystem.boxBelowResponse_subset_salvationCorner
#print axioms Zora.BoolResponseSystem.downwardResponsePolytope_subset_salvationCorner
#print axioms Zora.BoolResponseSystem.salvationCorner_eq_downwardResponsePolytope
#print axioms Zora.BoolResponseSystem.linearValue_le_bestMass_of_mem_salvationCorner
#print axioms Zora.BoolResponseSystem.exists_common_support_attainer
#print axioms Zora.BoolResponseSystem.responsePolytope_salvationCorner_support_spec
/-! ## Zora/Signature.lean -/
#print axioms Zora.ResponseSystem.signatureFiberValueSet_nonempty
#print axioms Zora.ResponseSystem.response_le_envelope
#print axioms Zora.ResponseSystem.envelope_le
#print axioms Zora.ResponseSystem.exists_response_eq_envelope
#print axioms Zora.ResponseSystem.response_le_atomwiseResponse
#print axioms Zora.ResponseSystem.envelope_le_atomwiseResponse
#print axioms Zora.ResponseSystem.weightedValue_le_signatureCode
#print axioms Zora.ResponseSystem.bestValue_le_signatureValue
#print axioms Zora.ResponseSystem.signatureValue_le_atomwiseBestValue
#print axioms Zora.ResponseSystem.bestValue_le_signatureValue_le_atomwiseBestValue
#print axioms Zora.ResponseSystem.envelope_identity
#print axioms Zora.ResponseSystem.signatureValue_identity
#print axioms Zora.ResponseSystem.envelope_unit
#print axioms Zora.ResponseSystem.signatureValue_unit
#print axioms Zora.ResponseSystem.envelope_mono_refinement
#print axioms Zora.ResponseSystem.signatureValue_mono_refinement
#print axioms Zora.ResponseSystem.response_eq_envelope_on_positive_of_weightedValue_eq
#print axioms Zora.ResponseSystem.weightedValue_eq_signatureCode_of_exactCompletion
#print axioms Zora.ResponseSystem.bestValue_eq_signatureValue_iff_exactCompletion
/-! ## Zora/SignatureSalvation.lean -/
#print axioms Zora.BoolResponseSystem.projected_response_eq_envelope
#print axioms Zora.BoolResponseSystem.projected_weightedValue_eq_signatureCode
#print axioms Zora.BoolResponseSystem.projected_bestMass_eq_signatureValue
#print axioms Zora.BoolResponseSystem.signatureValue_projectedSalvationFace_spec
#print axioms Zora.BoolResponseSystem.mem_signatureMask_iff
#print axioms Zora.BoolResponseSystem.signatureMask_eq_projectedSuccessSet
#print axioms Zora.BoolResponseSystem.signatureValue_mask_spec
#print axioms Zora.BoolResponseSystem.projectedSalvation_mono_refinement
/-! ## Zora/Substitution.lean -/
#print axioms Zora.ContinuationInterface.weightedValue_forward
#print axioms Zora.ContinuationInterface.weightedValue_backward
#print axioms Zora.ContinuationInterface.bestValue_eq
#print axioms Zora.ContinuationInterface.focal_bestValue_eq
#print axioms Zora.ContinuationInterface.public_frontier_bestValue_eq
/-! ## Zora/Threshold.lean -/
#print axioms Zora.ScoreSystem.atLeast_succeeds_mono
#print axioms Zora.ScoreSystem.atLeast_response_mono
#print axioms Zora.ScoreSystem.successSet_mono_threshold
#print axioms Zora.ScoreSystem.isSalvationFace_mono_threshold
#print axioms Zora.ScoreSystem.salvationGeneratorSet_mono_threshold
#print axioms Zora.ScoreSystem.salvationCorner_mono_threshold
#print axioms Zora.ScoreSystem.bestMass_mono_threshold
#print axioms Zora.ScoreSystem.signatureFiberScoreSet_nonempty
#print axioms Zora.ScoreSystem.score_le_scoreCeiling
#print axioms Zora.ScoreSystem.scoreCeiling_le_maxScore
#print axioms Zora.ScoreSystem.exists_score_eq_scoreCeiling
#print axioms Zora.ScoreSystem.threshold_le_scoreCeiling_iff
#print axioms Zora.ScoreSystem.mem_signatureSalvationMask_iff
#print axioms Zora.ScoreSystem.mem_signatureSalvationMask_iff_exists_success
#print axioms Zora.ScoreSystem.threshold_envelope_eq_indicator
/-! ## Zora/Tower.lean -/
#print axioms Zora.iterate_add_eq_iterate_add_of_eq
#print axioms Zora.exists_iterate_collision
#print axioms Zora.exists_eventual_period
/-! ## Zora/Fixtures/Model.lean -/
#print axioms Zora.Fixtures.Model.persistent_resampled_same_oneStep_marginals
#print axioms Zora.Fixtures.Model.persistent_resampled_distinct_twoStep_laws
#print axioms Zora.Fixtures.Model.persistence_not_resampling
#print axioms Zora.Fixtures.Model.commonOptimizer_exact_and_separated_values_five
#print axioms Zora.Fixtures.Model.commonOptimizer_persists_under_every_reweighting
#print axioms Zora.Fixtures.Model.strictTypeFusion_exact_three_separated_five
#print axioms Zora.Fixtures.Model.strictTypeFusion_has_no_common_optimizer
/-! ## Zora/Fixtures/Revelation.lean -/
#print axioms Zora.Fixtures.Revelation.twoBit_bestValue
#print axioms Zora.Fixtures.Revelation.twoBit_atomwiseBestValue
#print axioms Zora.Fixtures.Revelation.twoBit_firstBitValue
#print axioms Zora.Fixtures.Revelation.twoBit_secondBitValue
#print axioms Zora.Fixtures.Revelation.twoBit_jointIdentityValue
#print axioms Zora.Fixtures.Revelation.twoBit_glueSynergy
#print axioms Zora.Fixtures.Revelation.physicalAxisAdvantage_exactValues
#print axioms Zora.Fixtures.Revelation.typeAxisAdvantage_exactValues
#print axioms Zora.Fixtures.Revelation.revelationAxes_areIncomparable
#print axioms Zora.Fixtures.Revelation.positiveInteraction_exactValues
#print axioms Zora.Fixtures.Revelation.negativeInteraction_exactValues
/-! ## Zora/Fixtures/Static.lean -/
#print axioms Zora.Fixtures.Static.optimizerDisagreement_has_common_salvation_policy
#print axioms Zora.Fixtures.Static.mergeBeforeMax_shared_one_split_two
#print axioms Zora.Fixtures.Static.responseNullMovement_preserves_one_tenth_comparison
#print axioms Zora.Fixtures.Static.higherConflict_unique
#print axioms Zora.Fixtures.Static.higherConflict_bestMass_eight_total_ten
#print axioms Zora.Fixtures.Static.higherConflict_minimumTransversal_two
#print axioms Zora.Fixtures.Static.higherConflictPacking_value
#print axioms Zora.Fixtures.Static.higherConflictPacking_saturates_exact_upper
#print axioms Zora.Fixtures.Static.duplicatePolicyQuotient_preservesEveryBestValue
#print axioms Zora.Fixtures.Static.duplicateRowQuotient_weights_and_values
/-! ## Zora/Fixtures/Threshold.lean -/
#print axioms Zora.Fixtures.Threshold.contractFour_response_table
#print axioms Zora.Fixtures.Threshold.contractEight_response_table
#print axioms Zora.Fixtures.Threshold.exact_success_sets
#print axioms Zora.Fixtures.Threshold.successSet_eight_subset_four
#print axioms Zora.Fixtures.Threshold.salvationComplex_eight_subset_four
#print axioms Zora.Fixtures.Threshold.salvationCorner_eight_subset_four
#print axioms Zora.Fixtures.Threshold.contractFour_bestMass_eq_two
#print axioms Zora.Fixtures.Threshold.contractEight_bestMass_eq_one
#print axioms Zora.Fixtures.Threshold.bestMass_eight_le_four_and_strict_for_unit
