/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.FiniteResponse

/-!
# Boolean salvation systems

This file formalizes ZR-T11--ZR-T15 from tranche Z1 of
`02-ZORA-THEOREM-LEDGER.md`.  A Boolean success predicate is embedded exactly
as a rational `0/1` response system.  The common-optimizer theorem is sensitive
to positive support: zero-mass atoms impose no compatibility requirement.
-/

namespace Zora

namespace FinWeight

variable {Ξ : Type*}

/-- Exact mass of a finite set of atoms
(`03-ZORA-LEAN-PLAN.md`, section 6). -/
def setMass (μ : FinWeight Ξ) (T : Finset Ξ) : ℚ :=
  ∑ ξ ∈ T, μ.mass ξ

/-- Finite-set mass is nonnegative. -/
theorem setMass_nonneg (μ : FinWeight Ξ) (T : Finset Ξ) :
    0 ≤ μ.setMass T :=
  Finset.sum_nonneg fun ξ _ => μ.nonneg ξ

/-- Set mass is monotone under inclusion. -/
theorem setMass_mono {μ : FinWeight Ξ} {T U : Finset Ξ} (h : T ⊆ U) :
    μ.setMass T ≤ μ.setMass U := by
  exact Finset.sum_le_sum_of_subset_of_nonneg h fun ξ _ _ => μ.nonneg ξ

/-- A weight has full support when every atom has strictly positive mass. -/
def HasFullSupport (μ : FinWeight Ξ) : Prop :=
  ∀ ξ, 0 < μ.mass ξ

end FinWeight

/-- A finite Boolean response family.  The explicit decidability field keeps
the theorem interface in `Prop` while supporting exact finite computation
(`03-ZORA-LEAN-PLAN.md`, section 4). -/
structure BoolResponseSystem (Ξ Policy : Type*) where
  succeeds : Policy → Ξ → Prop
  decidable_succeeds : ∀ ρ ξ, Decidable (succeeds ρ ξ)

namespace BoolResponseSystem

variable {Ξ Policy : Type*}

instance succeedsDecidable (S : BoolResponseSystem Ξ Policy)
    (ρ : Policy) (ξ : Ξ) : Decidable (S.succeeds ρ ξ) :=
  S.decidable_succeeds ρ ξ

/-- Exact rational indicator response associated to a Boolean system. -/
def toResponseSystem (S : BoolResponseSystem Ξ Policy) :
    ResponseSystem Ξ Policy where
  response ρ ξ := if S.succeeds ρ ξ then 1 else 0

variable [Fintype Ξ]

/-- The atoms saved by one policy (`03-ZORA-LEAN-PLAN.md`, section 6). -/
def successSet (S : BoolResponseSystem Ξ Policy) (ρ : Policy) : Finset Ξ :=
  Finset.univ.filter fun ξ => S.succeeds ρ ξ

@[simp]
theorem mem_successSet_iff (S : BoolResponseSystem Ξ Policy)
    (ρ : Policy) (ξ : Ξ) :
    ξ ∈ S.successSet ρ ↔ S.succeeds ρ ξ := by
  simp [successSet]

/-- A finite atom set is a salvation face when one policy saves every atom in
it (`03-ZORA-LEAN-PLAN.md`, section 6). -/
def IsSalvationFace (S : BoolResponseSystem Ξ Policy) (T : Finset Ξ) : Prop :=
  ∃ ρ, T ⊆ S.successSet ρ

variable [Nonempty Policy]

/-- The empty atom set is always a salvation face when a policy exists. -/
theorem empty_isSalvationFace (S : BoolResponseSystem Ξ Policy) :
    S.IsSalvationFace ∅ := by
  exact ⟨Classical.choice inferInstance, Finset.empty_subset _⟩

/-- ZR-T11 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): the salvation family is
downward closed. -/
theorem isSalvationFace_mono (S : BoolResponseSystem Ξ Policy)
    {T U : Finset Ξ} (hT : S.IsSalvationFace T) (hUT : U ⊆ T) :
    S.IsSalvationFace U := by
  obtain ⟨ρ, hρ⟩ := hT
  exact ⟨ρ, hUT.trans hρ⟩

/-- One Boolean policy's weighted response is exactly the mass of its success
set. -/
theorem weightedValue_eq_setMass_successSet (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) :
    S.toResponseSystem.weightedValue μ ρ = μ.setMass (S.successSet ρ) := by
  classical
  unfold ResponseSystem.weightedValue toResponseSystem FinWeight.setMass successSet
  rw [Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro ξ _
  by_cases hξ : S.succeeds ρ ξ <;> simp [hξ]

variable [Fintype Policy]

/-- Exact best Boolean response mass. -/
def bestMass (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) : ℚ :=
  S.toResponseSystem.bestValue μ

/-- Every salvation face has mass at most the exact best response mass. -/
theorem setMass_le_bestMass_of_salvation (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) {T : Finset Ξ} (hT : S.IsSalvationFace T) :
    μ.setMass T ≤ S.bestMass μ := by
  obtain ⟨ρ, hρ⟩ := hT
  calc
    μ.setMass T ≤ μ.setMass (S.successSet ρ) := FinWeight.setMass_mono hρ
    _ = S.toResponseSystem.weightedValue μ ρ :=
      (S.weightedValue_eq_setMass_successSet μ ρ).symm
    _ ≤ S.bestMass μ := S.toResponseSystem.weightedValue_le_bestValue μ ρ

/-- ZR-T12a (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): an attaining policy's
success set is a maximum-weight salvation face. -/
theorem exists_salvationFace_setMass_eq_bestMass
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ T, S.IsSalvationFace T ∧ μ.setMass T = S.bestMass μ := by
  obtain ⟨ρ, hρ⟩ :=
    S.toResponseSystem.exists_weightedValue_eq_bestValue μ
  refine ⟨S.successSet ρ, ⟨ρ, Finset.Subset.rfl⟩, ?_⟩
  rw [← S.weightedValue_eq_setMass_successSet μ ρ]
  exact hρ

/-- ZR-T12 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): theorem-facing maximum
characterization of the maximum-weight salvation face. -/
theorem bestMass_salvationFace_spec (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    (∀ T, S.IsSalvationFace T → μ.setMass T ≤ S.bestMass μ) ∧
      ∃ T, S.IsSalvationFace T ∧ μ.setMass T = S.bestMass μ :=
  ⟨fun _ => S.setMass_le_bestMass_of_salvation μ,
    S.exists_salvationFace_setMass_eq_bestMass μ⟩

/-- An atom is individually salvageable if some policy succeeds on it. -/
def IsSalvageable (S : BoolResponseSystem Ξ Policy) (ξ : Ξ) : Prop :=
  ∃ ρ, S.succeeds ρ ξ

noncomputable instance salvageableDecidable (S : BoolResponseSystem Ξ Policy)
    (ξ : Ξ) : Decidable (S.IsSalvageable ξ) :=
  Classical.dec _

/-- The atomwise relaxation: each atom may select its own policy. -/
noncomputable def atomwiseValue (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) : ℚ :=
  ∑ ξ, if S.IsSalvageable ξ then μ.mass ξ else 0

/-- Every fixed policy's coordinate contribution is bounded by the atomwise
coordinate contribution. -/
theorem policyTerm_le_atomwiseTerm (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) (ξ : Ξ) :
    μ.mass ξ * (if S.succeeds ρ ξ then 1 else 0) ≤
      (if S.IsSalvageable ξ then μ.mass ξ else 0) := by
  classical
  by_cases hρ : S.succeeds ρ ξ
  · have hsalv : S.IsSalvageable ξ := ⟨ρ, hρ⟩
    simp [hρ, hsalv]
  · by_cases hξ : S.IsSalvageable ξ
    · simp [hρ, hξ, μ.nonneg ξ]
    · simp [hρ, hξ]

/-- ZR-T13 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): the atomwise upper
dominates the exact best response. -/
theorem bestMass_le_atomwiseValue (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    S.bestMass μ ≤ S.atomwiseValue μ := by
  obtain ⟨ρ, hρ⟩ :=
    S.toResponseSystem.exists_weightedValue_eq_bestValue μ
  change S.toResponseSystem.bestValue μ ≤ S.atomwiseValue μ
  rw [← hρ]
  unfold ResponseSystem.weightedValue atomwiseValue toResponseSystem
  exact Finset.sum_le_sum fun ξ _ => S.policyTerm_le_atomwiseTerm μ ρ ξ

/-- A policy is atomwise optimal on the positive support of a weight exactly
when it saves every positive-mass atom that is individually salvageable. -/
def IsCommonOptimizer (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) : Prop :=
  ∀ ξ, 0 < μ.mass ξ → S.IsSalvageable ξ → S.succeeds ρ ξ

/-- A common optimizer's weighted value equals the atomwise relaxation. -/
theorem weightedValue_eq_atomwiseValue_of_commonOptimizer
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) (ρ : Policy)
    (hρ : S.IsCommonOptimizer μ ρ) :
    S.toResponseSystem.weightedValue μ ρ = S.atomwiseValue μ := by
  classical
  unfold ResponseSystem.weightedValue atomwiseValue toResponseSystem
  apply Finset.sum_congr rfl
  intro ξ _
  rcases (μ.nonneg ξ).eq_or_lt with hzero | hpos
  · have hzero' : μ.mass ξ = 0 := hzero.symm
    simp [hzero']
  · by_cases hξ : S.IsSalvageable ξ
    · have hs := hρ ξ hpos hξ
      simp [hs, hξ]
    · have hs : ¬S.succeeds ρ ξ := fun hs => hξ ⟨ρ, hs⟩
      simp [hs, hξ]

/-- If an attaining policy fails on a positive salvageable atom, its value is
strictly below the atomwise relaxation. -/
theorem weightedValue_lt_atomwiseValue_of_positive_failure
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) (ρ : Policy)
    {ξ : Ξ} (hpos : 0 < μ.mass ξ) (hsalv : S.IsSalvageable ξ)
    (hfail : ¬S.succeeds ρ ξ) :
    S.toResponseSystem.weightedValue μ ρ < S.atomwiseValue μ := by
  classical
  unfold ResponseSystem.weightedValue atomwiseValue toResponseSystem
  apply Finset.sum_lt_sum
  · intro η _
    exact S.policyTerm_le_atomwiseTerm μ ρ η
  · refine ⟨ξ, Finset.mem_univ ξ, ?_⟩
    simp [hfail, hsalv, hpos]

/-- ZR-T14 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): equality with the
atomwise upper holds exactly when one policy is atomwise optimal at every
positive-mass atom. -/
theorem bestMass_eq_atomwiseValue_iff_exists_commonOptimizer
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    S.bestMass μ = S.atomwiseValue μ ↔
      ∃ ρ, S.IsCommonOptimizer μ ρ := by
  constructor
  · intro heq
    obtain ⟨ρ, hρ⟩ :=
      S.toResponseSystem.exists_weightedValue_eq_bestValue μ
    refine ⟨ρ, ?_⟩
    intro ξ hpos hsalv
    by_contra hfail
    have hlt :=
      S.weightedValue_lt_atomwiseValue_of_positive_failure μ ρ hpos hsalv hfail
    rw [hρ, ← heq] at hlt
    exact (lt_irrefl _ hlt)
  · rintro ⟨ρ, hρ⟩
    apply le_antisymm (S.bestMass_le_atomwiseValue μ)
    rw [← S.weightedValue_eq_atomwiseValue_of_commonOptimizer μ ρ hρ]
    exact S.toResponseSystem.weightedValue_le_bestValue μ ρ

/-- ZR-T15 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): if full-support
atomwise fusion is zero, the same common policy proves zero fusion under every
nonnegative reweighting of the same finite atom type. -/
theorem bestMass_eq_atomwiseValue_of_fullSupport_reweight
    (S : BoolResponseSystem Ξ Policy) {μ : FinWeight Ξ}
    (hfull : μ.HasFullSupport)
    (heq : S.bestMass μ = S.atomwiseValue μ) (ν : FinWeight Ξ) :
    S.bestMass ν = S.atomwiseValue ν := by
  obtain ⟨ρ, hρ⟩ :=
    (S.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer μ).mp heq
  apply (S.bestMass_eq_atomwiseValue_iff_exists_commonOptimizer ν).mpr
  exact ⟨ρ, fun ξ _ hsalv => hρ ξ (hfull ξ) hsalv⟩

end BoolResponseSystem

end Zora
