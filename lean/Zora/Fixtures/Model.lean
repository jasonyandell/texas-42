/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Salvation

/-!
# Finite behavioral-model fixtures

These fixtures separate persistent latent types from action-wise resampling
and check the exact model-fusion examples from the Zora packet.
-/

namespace Zora
namespace Fixtures
namespace Model

/-! ## ZF-07: persistence is not action-wise resampling -/

/-- A deterministic two-step behavioral kernel.  Action `0` is the A-like
action and action `1` is the B-like action. -/
abbrev TwoStepKernel (Sample : Type*) := Sample → Fin 2 → Fin 2

/-- In the persistent kernel, one sampled type controls both steps
(`FORMALIZATION-RULINGS.md`, ruling 9; packet fixture ZF-07). -/
def persistentKernel : TwoStepKernel (Fin 2) :=
  fun kind _ => kind

/-- In the resampled kernel, the finite latent sample contains two independent
draws and the corresponding draw controls each step
(`FORMALIZATION-RULINGS.md`, ruling 9; packet fixture ZF-07). -/
def resampledKernel : TwoStepKernel (Fin 2 × Fin 2) :=
  fun draws step => ![draws.1, draws.2] step

/-- Uniform mass on the single persistent type draw. -/
def persistentUniform : FinWeight (Fin 2) where
  mass _ := 1 / 2
  nonneg _ := by norm_num

/-- Product-uniform mass on the two independent type draws. -/
def resampledUniform : FinWeight (Fin 2 × Fin 2) where
  mass _ := 1 / 4
  nonneg _ := by norm_num

/-- The mass of one action at one step under a deterministic finite kernel. -/
def actionMass {Sample : Type*} [Fintype Sample]
    (μ : FinWeight Sample) (kernel : TwoStepKernel Sample)
    (step action : Fin 2) : ℚ :=
  ∑ sample, if kernel sample step = action then μ.mass sample else 0

/-- The mass of the event that both deterministic outputs are A-like. -/
def bothALikeMass {Sample : Type*} [Fintype Sample]
    (μ : FinWeight Sample) (kernel : TwoStepKernel Sample) : ℚ :=
  ∑ sample,
    if kernel sample 0 = 0 ∧ kernel sample 1 = 0 then μ.mass sample else 0

/-- ZF-07: both models have exactly the same binary action marginal at each
step, despite using different deterministic latent kernels. -/
theorem persistent_resampled_same_oneStep_marginals
    (step action : Fin 2) :
    actionMass persistentUniform persistentKernel step action =
      actionMass resampledUniform resampledKernel step action := by
  fin_cases step <;> fin_cases action <;>
    norm_num [actionMass, persistentUniform, persistentKernel,
      resampledUniform, resampledKernel, Fintype.sum_prod_type,
      Fin.sum_univ_succ]

/-- ZF-07: a single persistent uniform draw gives the both-A-like event mass
`1/2`, while two independent uniform draws give `1/4`.  Thus equal one-step
marginals do not identify the two-step law (`04-ZORA-FINITE-FIXTURES.md`,
ZF-07; `FORMALIZATION-RULINGS.md`, ruling 9). -/
theorem persistent_resampled_distinct_twoStep_laws :
    bothALikeMass persistentUniform persistentKernel = 1 / 2 ∧
    bothALikeMass resampledUniform resampledKernel = 1 / 4 ∧
    bothALikeMass persistentUniform persistentKernel ≠
      bothALikeMass resampledUniform resampledKernel := by
  norm_num [bothALikeMass, persistentUniform, persistentKernel,
    resampledUniform, resampledKernel, Fintype.sum_prod_type,
    Fin.sum_univ_succ]

/-- ZF-07 packaged boundary: normalized finite laws, identical one-step
marginals, and a concrete event distinguishing their two-step laws. -/
theorem persistence_not_resampling :
    persistentUniform.total = 1 ∧
    resampledUniform.total = 1 ∧
    (∀ step action,
      actionMass persistentUniform persistentKernel step action =
        actionMass resampledUniform resampledKernel step action) ∧
    bothALikeMass persistentUniform persistentKernel = 1 / 2 ∧
    bothALikeMass resampledUniform resampledKernel = 1 / 4 := by
  refine ⟨?_, ?_, persistent_resampled_same_oneStep_marginals,
    persistent_resampled_distinct_twoStep_laws.1,
    persistent_resampled_distinct_twoStep_laws.2.1⟩
  · norm_num [FinWeight.total, persistentUniform, Fin.sum_univ_succ]
  · norm_num [FinWeight.total, resampledUniform, Fintype.sum_prod_type,
      Fin.sum_univ_succ]

/-! ## ZF-09: exact model-fusion values -/

/-- ZF-09 common-optimizer table: policy `0` succeeds on both types, while
policy `1` succeeds only on type `0`. -/
def commonOptimizerSystem : BoolResponseSystem (Fin 2) (Fin 2) where
  succeeds ρ ξ :=
    (![![1, 1], ![1, 0]] : Fin 2 → Fin 2 → Nat) ρ ξ = 1
  decidable_succeeds _ _ := inferInstance

/-- ZF-09 strict-fusion table: the two policies optimize opposite types. -/
def strictTypeFusionSystem : BoolResponseSystem (Fin 2) (Fin 2) where
  succeeds ρ ξ :=
    (![![1, 0], ![0, 1]] : Fin 2 → Fin 2 → Nat) ρ ξ = 1
  decidable_succeeds _ _ := inferInstance

/-- Positive type weights `(2,3)` from ZF-09. -/
def typeWeight : FinWeight (Fin 2) where
  mass := ![2, 3]
  nonneg ξ := by fin_cases ξ <;> norm_num

/-- ZF-09: the common-optimizer table has exact and type-separated values
both equal to five (`04-ZORA-FINITE-FIXTURES.md`, ZF-09). -/
theorem commonOptimizer_exact_and_separated_values_five :
    commonOptimizerSystem.bestMass typeWeight = 5 ∧
    commonOptimizerSystem.atomwiseValue typeWeight = 5 ∧
    commonOptimizerSystem.IsCommonOptimizer typeWeight 0 := by
  have hcommon : commonOptimizerSystem.IsCommonOptimizer typeWeight 0 := by
    intro ξ _ _
    fin_cases ξ <;> decide
  have hatom : commonOptimizerSystem.atomwiseValue typeWeight = 5 := by
    have hall : ∀ ξ, commonOptimizerSystem.IsSalvageable ξ := by
      intro ξ
      fin_cases ξ <;> exact ⟨0, by decide⟩
    norm_num [BoolResponseSystem.atomwiseValue, typeWeight, hall,
      Fin.sum_univ_succ]
  have hbest : commonOptimizerSystem.bestMass typeWeight = 5 := by
    rw [(commonOptimizerSystem.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer
      typeWeight).mpr ⟨0, hcommon⟩]
    exact hatom
  exact ⟨hbest, hatom, hcommon⟩

/-- ZF-09 reweighting persistence: policy `0` is a common optimizer for every
nonnegative reweighting, so exact and type-separated values remain equal. -/
theorem commonOptimizer_persists_under_every_reweighting
    (ν : FinWeight (Fin 2)) :
    commonOptimizerSystem.bestMass ν = commonOptimizerSystem.atomwiseValue ν := by
  apply (commonOptimizerSystem.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer ν).mpr
  refine ⟨0, ?_⟩
  intro ξ _ _
  fin_cases ξ <;> decide

/-- ZF-09: incompatible typewise optimizers give exact value three and
type-separated value five under weights `(2,3)`. -/
theorem strictTypeFusion_exact_three_separated_five :
    strictTypeFusionSystem.bestMass typeWeight = 3 ∧
    strictTypeFusionSystem.atomwiseValue typeWeight = 5 ∧
    strictTypeFusionSystem.bestMass typeWeight <
      strictTypeFusionSystem.atomwiseValue typeWeight := by
  have hatom : strictTypeFusionSystem.atomwiseValue typeWeight = 5 := by
    have hall : ∀ ξ, strictTypeFusionSystem.IsSalvageable ξ := by
      intro ξ
      fin_cases ξ
      · exact ⟨0, by decide⟩
      · exact ⟨1, by decide⟩
    norm_num [BoolResponseSystem.atomwiseValue, typeWeight, hall,
      Fin.sum_univ_succ]
  have hbest : strictTypeFusionSystem.bestMass typeWeight = 3 := by
    unfold BoolResponseSystem.bestMass
    apply le_antisymm
    · obtain ⟨ρ, hρ⟩ :=
        strictTypeFusionSystem.toResponseSystem.exists_weightedValue_eq_bestValue
          typeWeight
      rw [← hρ]
      fin_cases ρ <;>
        norm_num [ResponseSystem.weightedValue, strictTypeFusionSystem,
          typeWeight, BoolResponseSystem.toResponseSystem, Fin.sum_univ_succ]
    · have h :=
        strictTypeFusionSystem.toResponseSystem.weightedValue_le_bestValue
          typeWeight (1 : Fin 2)
      norm_num [ResponseSystem.weightedValue, strictTypeFusionSystem,
        typeWeight, BoolResponseSystem.toResponseSystem,
        Fin.sum_univ_succ] at h
      exact h
  exact ⟨hbest, hatom, by rw [hbest, hatom]; norm_num⟩

/-- ZF-09: there is no single common optimizer for the strict table on the
positive `(2,3)` support. -/
theorem strictTypeFusion_has_no_common_optimizer :
    ¬∃ ρ, strictTypeFusionSystem.IsCommonOptimizer typeWeight ρ := by
  intro h
  have heq :=
    (strictTypeFusionSystem.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer
      typeWeight).mpr h
  rw [strictTypeFusion_exact_three_separated_five.1,
    strictTypeFusion_exact_three_separated_five.2.1] at heq
  norm_num at heq

#print axioms persistent_resampled_same_oneStep_marginals
#print axioms persistent_resampled_distinct_twoStep_laws
#print axioms persistence_not_resampling
#print axioms commonOptimizer_exact_and_separated_values_five
#print axioms commonOptimizer_persists_under_every_reweighting
#print axioms strictTypeFusion_exact_three_separated_five
#print axioms strictTypeFusion_has_no_common_optimizer

end Model
end Fixtures
end Zora
