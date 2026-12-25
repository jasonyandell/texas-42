# Zora theorem status

This is the maintained row-to-kernel index for packet v0.1. The packet prose
was not copied unchanged into Lean: all boundary repairs are recorded in
[`FORMALIZATION-RULINGS.md`](FORMALIZATION-RULINGS.md). `kernel-proved` means a
Lean theorem checked without project axioms; ordinary Mathlib foundations
(`propext`, `Classical.choice`, and `Quot.sound`) may appear in its axiom
receipt.

## Kernel receipts

- [`Zora/AxiomAudit.lean`](../lean/Zora/AxiomAudit.lean): 317/317 explicit
  public theorem/lemma declarations audited; axiom union is exactly
  `propext`, `Classical.choice`, and `Quot.sound`.
- [`Texas42/ZoraAxiomAudit.lean`](../lean/Texas42/ZoraAxiomAudit.lean): 12/12
  public bridge theorems audited with the same union (the make-threshold
  bridge itself is axiom-free).
- Neither receipt reports `sorryAx` or a project-specific axiom.

## Theorem ledger

| Row | Status | Exact Lean declaration(s) | Source |
|---|---|---|---|
| ZR-T01 | kernel-proved | `Zora.ResponseSystem.exists_weightedValue_eq_bestValue` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T02 | kernel-proved | `Zora.ResponseSystem.bestValue_spec` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T03 | kernel-proved under formalization ruling 2 | `Zora.ResponseSystem.bestValue_scale` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T04 | kernel-proved | `Zora.ResponseSystem.bestValue_add_le` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T05 | kernel-proved | `Zora.ResponseSystem.bestValue_convex` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T06 | kernel-proved under formalization ruling 1 | `Zora.ResponseSystem.bestValue_restrictPolicies_le`; `Zora.ResponseSystem.bestValue_restrictPolicies_mono` | [`FiniteResponse.lean`](../lean/Zora/FiniteResponse.lean) |
| ZR-T07 | kernel-proved | `Zora.ResponseSystem.PolicyQuotient.bestValue_policyQuotient` | [`Quotient.lean`](../lean/Zora/Quotient.lean) |
| ZR-T08 | kernel-proved | `Zora.ResponseSystem.RowQuotient.weightedValue_pushWeight`; `Zora.ResponseSystem.RowQuotient.bestValue_pushWeight` | [`Quotient.lean`](../lean/Zora/Quotient.lean) |
| ZR-T09 | kernel-proved | `Zora.ResponseSystem.bestValue_responsePolytope_support_spec` | [`ResponsePolytope.lean`](../lean/Zora/ResponsePolytope.lean) |
| ZR-T10 | kernel-proved | `Zora.ResponseSystem.exists_originalColumn_extremePoint_exposedMaxFace` | [`GeometricCorollaries.lean`](../lean/Zora/GeometricCorollaries.lean) |
| ZR-T11 | kernel-proved | `Zora.BoolResponseSystem.isSalvationFace_mono` | [`Salvation.lean`](../lean/Zora/Salvation.lean) |
| ZR-T12 | kernel-proved | `Zora.BoolResponseSystem.bestMass_salvationFace_spec` | [`Salvation.lean`](../lean/Zora/Salvation.lean) |
| ZR-T13 | kernel-proved | `Zora.BoolResponseSystem.bestMass_le_atomwiseValue` | [`Salvation.lean`](../lean/Zora/Salvation.lean) |
| ZR-T14 | kernel-proved | `Zora.BoolResponseSystem.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer` | [`Salvation.lean`](../lean/Zora/Salvation.lean) |
| ZR-T15 | kernel-proved | `Zora.BoolResponseSystem.bestMass_eq_atomwiseValue_of_fullSupport_reweight` | [`Salvation.lean`](../lean/Zora/Salvation.lean) |
| ZR-T16 | kernel-proved | `Zora.BoolResponseSystem.exists_conflict_subset_of_nonface` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T17 | kernel-proved | `Zora.BoolResponseSystem.hitsAllConflicts_iff_compl_salvation` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T18 | kernel-proved | `Zora.BoolResponseSystem.failureMass_transversal_spec` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T19 | kernel-proved | `Zora.BoolResponseSystem.isConflict_singleton_iff_isDoom`; `Zora.BoolResponseSystem.conflict_eq_singleton_of_doom_mem` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T20 | kernel-proved | `Zora.BoolResponseSystem.failureMass_eq_doomMass_add_informationFailureMass` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T21 | kernel-proved | `Zora.BoolResponseSystem.sum_le_card_sub_one_of_mem_salvationCorner` | [`GeometricCorollaries.lean`](../lean/Zora/GeometricCorollaries.lean) |
| ZR-T22 | kernel-proved | `Zora.BoolResponseSystem.ConflictPacking.value_le_failureMass`; `Zora.BoolResponseSystem.ConflictPacking.bestMass_le_total_sub_value` | [`Blocker.lean`](../lean/Zora/Blocker.lean) |
| ZR-T23 | kernel-proved | `Zora.BoolResponseSystem.salvationCorner_eq_downwardResponsePolytope` | [`SalvationCorner.lean`](../lean/Zora/SalvationCorner.lean) |
| ZR-T24 | kernel-proved | `Zora.BoolResponseSystem.responsePolytope_salvationCorner_support_spec` | [`SalvationCorner.lean`](../lean/Zora/SalvationCorner.lean) |
| ZR-T25 | kernel-proved | `Zora.ResponseSystem.exists_response_eq_envelope`; `Zora.ResponseSystem.signatureFiberValueSet_nonempty` | [`Signature.lean`](../lean/Zora/Signature.lean) |
| ZR-T26 | kernel-proved | `Zora.ResponseSystem.bestValue_le_signatureValue_le_atomwiseBestValue` | [`Signature.lean`](../lean/Zora/Signature.lean) |
| ZR-T27 | kernel-proved | `Zora.ResponseSystem.envelope_identity`; `Zora.ResponseSystem.signatureValue_identity`; `Zora.ResponseSystem.envelope_unit`; `Zora.ResponseSystem.signatureValue_unit` | [`Signature.lean`](../lean/Zora/Signature.lean) |
| ZR-T28 | kernel-proved | `Zora.ResponseSystem.signatureValue_mono_refinement` | [`Signature.lean`](../lean/Zora/Signature.lean) |
| ZR-T29 | kernel-proved | `Zora.BoolResponseSystem.signatureValue_projectedSalvationFace_spec` | [`SignatureSalvation.lean`](../lean/Zora/SignatureSalvation.lean) |
| ZR-T30 | kernel-proved under formalization ruling 8 | `Zora.BoolResponseSystem.projectedSalvation_mono_refinement` | [`SignatureSalvation.lean`](../lean/Zora/SignatureSalvation.lean) |
| ZR-T31 | kernel-proved | `Zora.BoolResponseSystem.signatureValue_mask_spec` | [`SignatureSalvation.lean`](../lean/Zora/SignatureSalvation.lean) |
| ZR-T32 | kernel-proved | `Zora.ResponseSystem.bestValue_eq_signatureValue_iff_exactCompletion` | [`Signature.lean`](../lean/Zora/Signature.lean) |
| ZR-T33 | kernel-proved | `Zora.ResponseSystem.revelationValue_mono_partition` | [`Revelation.lean`](../lean/Zora/Revelation.lean) |
| ZR-T34 | kernel-proved | `Zora.ResponseSystem.revelationValue_bivariate_chains`; `Zora.ResponseSystem.revelationValue_bivariate_mono` | [`RevelationBlockwise.lean`](../lean/Zora/RevelationBlockwise.lean), [`Revelation.lean`](../lean/Zora/Revelation.lean) |
| ZR-T35 | kernel-proved | `Zora.ResponseSystem.revelationValue_coarse_identity`; `Zora.ResponseSystem.revelationValue_unitSignature`; `Zora.ResponseSystem.revelationValue_atomicPartition` | [`Revelation.lean`](../lean/Zora/Revelation.lean) |
| ZR-T36 | kernel-proved | `Zora.ResponseSystem.revelationValue_eq_iff_exists_blockwiseCommonOptimizer`; special case `Zora.ResponseSystem.revelationValue_coarse_eq_iff_exists_commonBlockOptimizer` | [`RevelationBlockwise.lean`](../lean/Zora/RevelationBlockwise.lean), [`Revelation.lean`](../lean/Zora/Revelation.lean) |
| ZR-T37 | finite kernel witness | `Zora.Fixtures.Revelation.twoBit_glueSynergy` | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZR-T38 | finite kernel witness | `Zora.Fixtures.Static.optimizerDisagreement_has_common_salvation_policy` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZR-T39 | finite kernel witness | `Zora.Fixtures.Revelation.revelationAxes_areIncomparable` | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZR-T40 | finite kernel witness | `Zora.Fixtures.Revelation.positiveInteraction_exactValues`; `Zora.Fixtures.Revelation.negativeInteraction_exactValues` | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZR-T41 | kernel-proved | `Zora.ResponseTree.terminal_response_range`; `Zora.ResponseTree.terminal_responsePolytope` | [`ResponseTree.lean`](../lean/Zora/ResponseTree.lean), [`ResponseTreePolytope.lean`](../lean/Zora/ResponseTreePolytope.lean) |
| ZR-T42 | kernel-proved | `Zora.ResponseTree.mem_focal_response_range_iff`; `Zora.ResponseTree.focal_responsePolytope` | [`ResponseTree.lean`](../lean/Zora/ResponseTree.lean), [`ResponseTreePolytope.lean`](../lean/Zora/ResponseTreePolytope.lean) |
| ZR-T43 | kernel-proved under formalization ruling 5 | `Zora.ResponseTree.mem_public_response_range_iff`; `Zora.ResponseTree.public_responsePolytope_eq_paste_pi` | [`ResponseTree.lean`](../lean/Zora/ResponseTree.lean), [`ResponseTreePolytope.lean`](../lean/Zora/ResponseTreePolytope.lean) |
| ZR-T44 | kernel-proved | `Zora.ResponseTree.focal_bestValue` | [`Bellman.lean`](../lean/Zora/Bellman.lean) |
| ZR-T45 | kernel-proved under formalization ruling 5 | `Zora.ResponseTree.public_bestValue` | [`Bellman.lean`](../lean/Zora/Bellman.lean) |
| ZR-T46 | kernel-proved under formalization ruling 5 | `Zora.ResponseTree.terminal_bestValue`; `Zora.ResponseTree.focal_bestValue`; `Zora.ResponseTree.public_bestValue` | [`Bellman.lean`](../lean/Zora/Bellman.lean) |
| ZR-T47 | kernel-proved | `Zora.ResponseTree.finiteMax_sum_le_sum_finiteMax` | [`Bellman.lean`](../lean/Zora/Bellman.lean) |
| ZR-T48 | finite kernel witness | `Zora.ResponseTree.strict_merge_before_max_two_cells`; `Zora.Fixtures.Static.mergeBeforeMax_shared_one_split_two` | [`Bellman.lean`](../lean/Zora/Bellman.lean), [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZR-T49 | kernel-proved | `Zora.ResponseTree.grammar_responsePolytope_subset`; response/value forms `Zora.ResponseTree.grammar_response_range_subset`, `Zora.ResponseTree.grammar_bestValue_le` | [`GeometricCorollaries.lean`](../lean/Zora/GeometricCorollaries.lean), [`Grammar.lean`](../lean/Zora/Grammar.lean) |
| ZR-T50 | kernel-proved | `Zora.ResponseTree.focal_response_range_eq_grammar_union_residual`; `Zora.ResponseTree.focal_bestValue_le_max_grammar_residual` | [`Grammar.lean`](../lean/Zora/Grammar.lean) |
| ZR-T51 | kernel-proved under formalization ruling 7 | `Zora.ResponseSystem.optimalityRegion_eq_iInter_pairwiseHalfspace` | [`NormalFan.lean`](../lean/Zora/NormalFan.lean) |
| ZR-T52 | kernel-proved under formalization ruling 7 | `Zora.ResponseSystem.bestValue_eq_weightedValue_of_optimalAt` | [`NormalFan.lean`](../lean/Zora/NormalFan.lean) |
| ZR-T53 | kernel-proved | `Zora.ResponseSystem.rawComparison_iff_of_decisionNull_sub`; `Zora.ResponseSystem.argmax_eq_of_decisionNull_sub` | [`DecisionQuotient.lean`](../lean/Zora/DecisionQuotient.lean) |
| ZR-T54 | kernel-proved | `Zora.ResponseSystem.responseDifferenceSpan_finrank_le_min` | [`DecisionQuotient.lean`](../lean/Zora/DecisionQuotient.lean) |
| ZR-T55 | kernel-proved | `Zora.ResponseSystem.signedGap_eq_positive_sub_negative`; `Zora.ResponseSystem.totalPivotalMass_eq_sum_abs_policyChord` | [`Pivotal.lean`](../lean/Zora/Pivotal.lean) |
| ZR-T56 | kernel-proved | `Zora.ResponseSystem.pairwise_tie_iff_signedGap_eq_zero` | [`Pivotal.lean`](../lean/Zora/Pivotal.lean) |
| ZR-T57 | finite kernel witness | `Zora.Fixtures.Static.responseNullMovement_preserves_one_tenth_comparison` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZR-T58 | kernel-proved | `Zora.ScoreSystem.successSet_mono_threshold`; `Zora.ScoreSystem.isSalvationFace_mono_threshold`; `Zora.ScoreSystem.salvationCorner_mono_threshold`; `Zora.ScoreSystem.bestMass_mono_threshold` | [`Threshold.lean`](../lean/Zora/Threshold.lean) |
| ZR-T59 | kernel-proved | `Zora.ScoreSystem.threshold_le_scoreCeiling_iff`; `Zora.ScoreSystem.mem_signatureSalvationMask_iff`; `Zora.ScoreSystem.threshold_envelope_eq_indicator` | [`Threshold.lean`](../lean/Zora/Threshold.lean) |
| ZR-T60 | kernel-proved | `Zora.ConditionalTypeKernel.augmentedSystem`; `Zora.ConditionalTypeKernel.augmentedSystem_response` | [`ModelBelief.lean`](../lean/Zora/ModelBelief.lean) |
| ZR-T61 | kernel-proved under formalization ruling 4 | `Zora.ConditionalTypeKernel.weightedValue_pointType`; `Zora.ConditionalTypeKernel.bestValue_pointType` | [`ModelBelief.lean`](../lean/Zora/ModelBelief.lean) |
| ZR-T62 | kernel-proved under formalization ruling 4 | `Zora.ConditionalTypeKernel.bestValue_le_typeSeparatedValue` | [`ModelBelief.lean`](../lean/Zora/ModelBelief.lean) |
| ZR-T63 | kernel-proved under formalization ruling 4 | `Zora.ConditionalTypeKernel.bestValue_eq_typeSeparatedValue_iff_exists_commonTypeOptimizer` | [`ModelBelief.lean`](../lean/Zora/ModelBelief.lean) |
| ZR-T64 | kernel-proved under formalization ruling 4 | `Zora.ConditionalTypeKernel.bestValue_eq_typeSeparatedValue_of_fullSupport_reweight` | [`ModelBelief.lean`](../lean/Zora/ModelBelief.lean) |
| ZR-T65 | kernel-proved | `Zora.SeatFactorWeight.observe_factor_self`; `Zora.SeatFactorWeight.observe_factor_of_ne`; `Zora.SeatFactorWeight.observe_mass` | [`ModelFactor.lean`](../lean/Zora/ModelFactor.lean) |
| ZR-T66 | kernel-proved | `Zora.CorrelatedProfileWeight.total_jointMass_eq_profile_mixture`; `Zora.CorrelatedProfileWeight.jointValue_eq_profile_mixture` | [`ModelFactor.lean`](../lean/Zora/ModelFactor.lean) |
| ZR-T67 | finite kernel witness | `Zora.Fixtures.Model.persistence_not_resampling` (with its exact one-step/two-step component theorems; ruling 9) | [`Fixtures/Model.lean`](../lean/Zora/Fixtures/Model.lean) |
| ZR-T68 | kernel-proved | `Zora.ActionLikelihood.evidence_pos_of_supportCompleteResidual`; `Zora.ActionLikelihood.evidence_ne_zero_of_supportCompleteResidual` | [`Residual.lean`](../lean/Zora/Residual.lean) |
| ZR-T69 | kernel-proved under formalization ruling 6 | `Zora.ContinuationInterface.bestValue_eq`; `Zora.ContinuationInterface.focal_bestValue_eq` | [`Substitution.lean`](../lean/Zora/Substitution.lean) |
| ZR-T70 | kernel-proved under formalization ruling 6 | `Zora.ContinuationInterface.public_frontier_bestValue_eq` | [`Substitution.lean`](../lean/Zora/Substitution.lean) |
| ZR-T71 | kernel-proved | `Zora.exists_iterate_collision`; `Zora.exists_eventual_period` | [`Tower.lean`](../lean/Zora/Tower.lean) |
| ZR-T72 | kernel-proved under formalization ruling 3 | `Zora.ResponseSystem.regret_le_upper_sub_lower`; `Zora.FiniteOuterFamily.bestValue_le`; `Zora.ResponseSystem.FiniteOuterColumns.bestValue_le_support` | [`CertifiedRegret.lean`](../lean/Zora/CertifiedRegret.lean), [`OuterCompletion.lean`](../lean/Zora/OuterCompletion.lean) |
| ZR-T73 | kernel-proved under formalization ruling 3 | `Zora.ResponseSystem.certifiedWidth_mono`; `Zora.ResponseSystem.executableLower_mono`; `Zora.ResponseSystem.FiniteOuterColumns.support_inter_le_left`; `Zora.ResponseSystem.FiniteOuterColumns.support_inter_le_right` | [`CertifiedRegret.lean`](../lean/Zora/CertifiedRegret.lean), [`OuterCompletion.lean`](../lean/Zora/OuterCompletion.lean) |
| ZR-T74 | kernel-proved under formalization ruling 3 | `Zora.ResponseSystem.bestValue_eq_of_policy_eq_finiteOuter`; `Zora.ResponseSystem.FiniteOuterColumns.bestValue_restrict_eq_of_lower_eq_support` | [`CertifiedRegret.lean`](../lean/Zora/CertifiedRegret.lean), [`OuterCompletion.lean`](../lean/Zora/OuterCompletion.lean) |
| ZR-T75 | kernel-proved | `Zora.ResponseSystem.bestValue_restrict_full`; `Zora.ResponseSystem.fullLibrary_exact_value_and_polytope` | [`Completion.lean`](../lean/Zora/Completion.lean), [`CompletionGeometry.lean`](../lean/Zora/CompletionGeometry.lean) |
| ZR-T76 | kernel-proved under formalization ruling 3 | `Zora.ResponseSystem.bestValue_restrict_eq_iff_noImprovingColumn`; `Zora.ResponseSystem.exact_or_exists_strict_insert`; `Zora.ResponseSystem.exists_omitted_responseColumn_of_finiteOuter_supportGap`; `Zora.ResponseSystem.FiniteOuterColumns.exists_improving_insert_or_spurious_erase`; `Zora.ResponseSystem.FiniteOuterColumns.exists_completionRun_to_exact` | [`Completion.lean`](../lean/Zora/Completion.lean), [`CompletionGeometry.lean`](../lean/Zora/CompletionGeometry.lean), [`OuterCompletion.lean`](../lean/Zora/OuterCompletion.lean) |

## Conjecture ledger

Per formalization ruling 11, these are scoped predicates, not asserted
theorems and not axioms.

| Row | Status | Exact Lean declaration | Source |
|---|---|---|---|
| ZR-C01 | formalized conjecture predicate (not proved) | `Zora.Conjectures.ExposedPolicyCountAtMost` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C02 | formalized conjecture predicate (not proved) | `Zora.Conjectures.PanelResponseDifferenceRankAtMost` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C03 | formalized conjecture predicate (not proved) | `Zora.Conjectures.PathCrossingCountAtMost` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C04 | formalized conjecture predicate (not proved) | `Zora.Conjectures.IsFusionFreeSuffix` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C05 | formalized conjecture predicate (not proved) | `Zora.Conjectures.LowOrderConflictClosure` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C06 | formalized conjecture predicate (not proved) | `Zora.Conjectures.ThresholdSimplerThanAction` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C07 | formalized conjecture predicate (not proved) | `Zora.Conjectures.BasisPlusResidualAdequate` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |
| ZR-C08 | formalized conjecture predicate (not proved) | `Zora.Conjectures.JointFusionActiveNearFrontier` | [`Conjectures.lean`](../lean/Zora/Conjectures.lean) |

## Finite fixture ledger

| Fixture | Status | Exact Lean declaration(s) | Source |
|---|---|---|---|
| ZF-01 | finite kernel witness | `Zora.Fixtures.Revelation.twoBit_glueSynergy` and its five exact component-value theorems | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZF-02 | finite kernel witness | `Zora.Fixtures.Static.optimizerDisagreement_has_common_salvation_policy` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZF-03 | finite kernel witness | `Zora.Fixtures.Revelation.physicalAxisAdvantage_exactValues`; `Zora.Fixtures.Revelation.typeAxisAdvantage_exactValues`; `Zora.Fixtures.Revelation.revelationAxes_areIncomparable` | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZF-04 | finite kernel witness | `Zora.Fixtures.Revelation.positiveInteraction_exactValues`; `Zora.Fixtures.Revelation.negativeInteraction_exactValues` | [`Fixtures/Revelation.lean`](../lean/Zora/Fixtures/Revelation.lean) |
| ZF-05 | finite kernel witness | `Zora.ResponseTree.strict_merge_before_max_two_cells`; `Zora.Fixtures.Static.mergeBeforeMax_shared_one_split_two` | [`Bellman.lean`](../lean/Zora/Bellman.lean), [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZF-06 | finite kernel witness | `Zora.Fixtures.Static.responseNullMovement_preserves_one_tenth_comparison` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZF-07 | finite kernel witness | `Zora.Fixtures.Model.persistent_resampled_same_oneStep_marginals`; `Zora.Fixtures.Model.persistent_resampled_distinct_twoStep_laws`; `Zora.Fixtures.Model.persistence_not_resampling` (ruling 9) | [`Fixtures/Model.lean`](../lean/Zora/Fixtures/Model.lean) |
| ZF-08 | finite kernel witness | `Zora.Fixtures.Static.higherConflict_unique`; `Zora.Fixtures.Static.higherConflict_minimumTransversal_two`; `Zora.Fixtures.Static.higherConflictPacking_saturates_exact_upper` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |
| ZF-09 | finite kernel witness | `Zora.Fixtures.Model.commonOptimizer_exact_and_separated_values_five`; `Zora.Fixtures.Model.strictTypeFusion_exact_three_separated_five`; `Zora.Fixtures.Model.strictTypeFusion_has_no_common_optimizer` | [`Fixtures/Model.lean`](../lean/Zora/Fixtures/Model.lean) |
| ZF-10 | finite kernel witness | `Zora.Fixtures.Threshold.exact_success_sets`; `Zora.Fixtures.Threshold.salvationCorner_eight_subset_four`; `Zora.Fixtures.Threshold.bestMass_eight_le_four_and_strict_for_unit` | [`Fixtures/Threshold.lean`](../lean/Zora/Fixtures/Threshold.lean) |
| ZF-11 | finite kernel witness | `Zora.Fixtures.Static.duplicatePolicyQuotient_preservesEveryBestValue`; `Zora.Fixtures.Static.duplicateRowQuotient_weights_and_values` | [`Fixtures/Static.lean`](../lean/Zora/Fixtures/Static.lean) |

## Texas 42 bridge

The bridge is one-way: Texas 42 definitions instantiate Zora interfaces; Zora
does not import Texas 42.

| Bridge target | Status | Exact Lean declaration(s) | Source |
|---|---|---|---|
| PMF mass and normalization | kernel-proved | `Texas42.FinPMF.toZoraWeight_mass`; `Texas42.FinPMF.toZoraWeight_total`; `Texas42.FinPMF.toZoraWeight_isProb`; aliases `Texas42.ZoraInstance.weight_eq_finPMF`, `Texas42.ZoraInstance.weight_isProb` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Generic finite response adapter | definition | `Texas42.BeliefProc.toZora`; `Texas42.BeliefProc.fixedStrategySystem` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Existing expectation equality | kernel-proved | `Texas42.ZoraInstance.weightedValue_eq_exp`; `Texas42.ZoraInstance.fixedValue_eq` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Finite-class best response | kernel-proved | `Texas42.ZoraInstance.bestResponse_latent_eq`; `Texas42.ZoraInstance.bestResponse_eq` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Contract make threshold | kernel-proved | `Texas42.ZoraInstance.scoreThreshold_eq_make` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Pairwise pivotal expectation | kernel-proved | `Texas42.ZoraInstance.signedGap_eq_finPMF_exp_sub`; `Texas42.ZoraInstance.pivotal_eq_existing_pairwise` | [`ZoraInstance.lean`](../lean/Texas42/ZoraInstance.lean) |
| Bridge axiom receipt | kernel-checked index | 12/12 public bridge theorems printed by `#print axioms` | [`ZoraAxiomAudit.lean`](../lean/Texas42/ZoraAxiomAudit.lean) |

## Residual correspondence and application debt

- No theorem yet constructs the concrete Zora `ScoreSystem` declaring-team
  score table from Texas 42 play/run semantics. `scoreThreshold_eq_make` is
  exact once that score table is supplied.
- No theorem yet identifies a particular solver policy enumeration as the
  exhaustive lawful Texas 42 policy class. The finite-class bridge is exact
  for the supplied class.
- The pivotal bridge is exact for supplied Boolean response columns, but the
  concrete Texas 42 contract-make response family has not yet been wired to
  those columns.
- ZR-T68 proves conditional evidence positivity for a supplied
  support-complete residual; support completeness and positive legal-action
  likelihoods have not yet been established for a concrete Texas 42 residual
  model.
- ZR-C01–ZR-C08 still require corpus data or application-specific witnesses;
  their Lean declarations intentionally assert nothing universally.
