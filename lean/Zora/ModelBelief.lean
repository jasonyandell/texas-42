/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Revelation

/-!
# Persistent behavioral-type belief

This file proves ZR-T60--ZR-T64.  The augmented atom is explicitly
`Ω × (Θ × Tape)`.  A conditional physical/tape kernel is normalized inside
each persistent type, while an independent nonnegative `FinWeight Θ` supplies
the type mass exactly once.  This separation prevents the prior from being
silently counted both in the kernel and outside it.
-/

namespace Zora

/-- ZR-T60's augmented latent atom: physical world, persistent behavioral
type, and optional deterministic tape. -/
abbrev ModelAtom (Ω Θ Tape : Type*) := Ω × (Θ × Tape)

/-- A normalized conditional physical/tape kernel for every persistent type.
The type prior is intentionally not a field of this structure. -/
structure ConditionalTypeKernel (Ω Θ Tape : Type*) [Fintype Ω] [Fintype Tape] where
  weight : Θ → FinWeight (Ω × Tape)
  isProb : ∀ θ, (weight θ).IsProb

namespace ConditionalTypeKernel

variable {Ω Θ Tape Policy : Type*}
variable [Fintype Ω] [Fintype Θ] [Fintype Tape]

/-- A supplied response on the augmented atom is an ordinary Zora response
system; persistent type adds no new optimization primitive (ZR-T60). -/
def augmentedSystem (run : Policy → ModelAtom Ω Θ Tape → ℚ) :
    ResponseSystem (ModelAtom Ω Θ Tape) Policy :=
  ⟨run⟩

@[simp]
theorem augmentedSystem_response (run : Policy → ModelAtom Ω Θ Tape → ℚ)
    (ρ : Policy) (atom : ModelAtom Ω Θ Tape) :
    (augmentedSystem run).response ρ atom = run ρ atom :=
  rfl

/-- The partition which reveals exactly the persistent type coordinate. -/
noncomputable def typePartition : FinPartition (ModelAtom Ω Θ Tape) where
  Block := Θ
  fintypeBlock := inferInstance
  decEqBlock := Classical.decEq _
  block atom := atom.2.1

@[simp]
theorem typePartition_block (atom : ModelAtom Ω Θ Tape) :
    (typePartition (Ω := Ω) (Θ := Θ) (Tape := Tape)).block atom = atom.2.1 :=
  rfl

/-- The joint augmented weight.  The conditional kernel contains only
physical/tape mass; `ν.mass θ` is multiplied once, here. -/
def augmentedWeight (K : ConditionalTypeKernel Ω Θ Tape) (ν : FinWeight Θ) :
    FinWeight (ModelAtom Ω Θ Tape) where
  mass atom := ν.mass atom.2.1 * (K.weight atom.2.1).mass (atom.1, atom.2.2)
  nonneg atom := mul_nonneg (ν.nonneg atom.2.1)
    ((K.weight atom.2.1).nonneg (atom.1, atom.2.2))

@[simp]
theorem augmentedWeight_mass (K : ConditionalTypeKernel Ω Θ Tape)
    (ν : FinWeight Θ) (ω : Ω) (θ : Θ) (tape : Tape) :
    (K.augmentedWeight ν).mass (ω, θ, tape) =
      ν.mass θ * (K.weight θ).mass (ω, tape) :=
  rfl

/-- Normalized conditional kernels ensure that augmenting by type preserves
the type weight's total mass. -/
theorem augmentedWeight_total (K : ConditionalTypeKernel Ω Θ Tape)
    (ν : FinWeight Θ) :
    (K.augmentedWeight ν).total = ν.total := by
  change (∑ atom : Ω × (Θ × Tape),
      ν.mass atom.2.1 * (K.weight atom.2.1).mass (atom.1, atom.2.2)) =
    ∑ θ, ν.mass θ
  simp only [Fintype.sum_prod_type]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro θ _
  calc
    (∑ ω, ∑ tape,
        ν.mass θ * (K.weight θ).mass (ω, tape)) =
        ν.mass θ * ∑ ω, ∑ tape, (K.weight θ).mass (ω, tape) := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro ω _
      rw [Finset.mul_sum]
    _ = ν.mass θ * (K.weight θ).total := by
      rw [FinWeight.total, Fintype.sum_prod_type]
    _ = ν.mass θ := by rw [K.isProb θ]; ring

/-- In particular, a normalized type prior induces a normalized augmented
latent weight. -/
theorem augmentedWeight_isProb (K : ConditionalTypeKernel Ω Θ Tape)
    {ν : FinWeight Θ} (hν : ν.IsProb) :
    (K.augmentedWeight ν).IsProb := by
  unfold FinWeight.IsProb at hν ⊢
  rw [K.augmentedWeight_total, hν]

/-- Restrict an augmented response table to one fixed persistent type. -/
def fixedTypeSystem (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (θ : Θ) : ResponseSystem (Ω × Tape) Policy where
  response ρ physicalTape :=
    R.response ρ (physicalTape.1, θ, physicalTape.2)

variable [Fintype Policy] [Nonempty Policy]

/-- The exact no-double-counting expansion: augmented weighted value is the
sum of type mass times conditional physical/tape value. -/
theorem weightedValue_augmented_eq_sum_types
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (ν : FinWeight Θ) (ρ : Policy) :
    R.weightedValue (K.augmentedWeight ν) ρ =
      ∑ θ, ν.mass θ * (fixedTypeSystem R θ).weightedValue (K.weight θ) ρ := by
  change (∑ atom : Ω × (Θ × Tape),
      (ν.mass atom.2.1 * (K.weight atom.2.1).mass (atom.1, atom.2.2)) *
        R.response ρ atom) =
    ∑ θ, ν.mass θ *
      ∑ physicalTape : Ω × Tape,
        (K.weight θ).mass physicalTape *
          R.response ρ (physicalTape.1, θ, physicalTape.2)
  simp only [Fintype.sum_prod_type]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro θ _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ω _
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro tape _
  ring

/-- Unit mass on one persistent type. -/
noncomputable def pointTypeWeight (θ : Θ) : FinWeight Θ := by
  classical
  exact
    { mass := fun η => if η = θ then 1 else 0
      nonneg := fun η => by split_ifs <;> norm_num }

@[simp]
theorem pointTypeWeight_mass_same (θ : Θ) :
    (pointTypeWeight θ).mass θ = 1 := by
  simp [pointTypeWeight]

theorem pointTypeWeight_total (θ : Θ) :
    (pointTypeWeight θ).total = 1 := by
  classical
  simp [FinWeight.total, pointTypeWeight]

/-- ZR-T61 (fixed-policy form): point type mass reproduces the corresponding
fixed-environment physical/tape value exactly. -/
theorem weightedValue_pointType
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (θ : Θ) (ρ : Policy) :
    R.weightedValue (K.augmentedWeight (pointTypeWeight θ)) ρ =
      (fixedTypeSystem R θ).weightedValue (K.weight θ) ρ := by
  rw [K.weightedValue_augmented_eq_sum_types]
  classical
  simp [pointTypeWeight]

/-- ZR-T61 (best-response form): the point-mass augmented problem and the
corresponding fixed-type response problem have identical optimal value. -/
theorem bestValue_pointType
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy) (θ : Θ) :
    R.bestValue (K.augmentedWeight (pointTypeWeight θ)) =
      (fixedTypeSystem R θ).bestValue (K.weight θ) := by
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ :=
      R.exists_weightedValue_eq_bestValue
        (K.augmentedWeight (pointTypeWeight θ))
    rw [← hρ, K.weightedValue_pointType R θ ρ]
    exact (fixedTypeSystem R θ).weightedValue_le_bestValue (K.weight θ) ρ
  · obtain ⟨ρ, hρ⟩ :=
      (fixedTypeSystem R θ).exists_weightedValue_eq_bestValue (K.weight θ)
    rw [← hρ, ← K.weightedValue_pointType R θ ρ]
    exact R.weightedValue_le_bestValue
      (K.augmentedWeight (pointTypeWeight θ)) ρ

/-- The type-separated upper: the selector may choose a complete policy
independently for every persistent type. -/
def typeSeparatedValue (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (ν : FinWeight Θ) : ℚ :=
  ∑ θ, ν.mass θ * (fixedTypeSystem R θ).bestValue (K.weight θ)

/-- ZR-T62: exact mixture best response is bounded by the type-separated
upper. -/
theorem bestValue_le_typeSeparatedValue
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (ν : FinWeight Θ) :
    R.bestValue (K.augmentedWeight ν) ≤ K.typeSeparatedValue R ν := by
  obtain ⟨ρ, hρ⟩ :=
    R.exists_weightedValue_eq_bestValue (K.augmentedWeight ν)
  rw [← hρ, K.weightedValue_augmented_eq_sum_types]
  unfold typeSeparatedValue
  apply Finset.sum_le_sum
  intro θ _
  exact mul_le_mul_of_nonneg_left
    ((fixedTypeSystem R θ).weightedValue_le_bestValue (K.weight θ) ρ)
    (ν.nonneg θ)

/-- One policy is a common type optimizer when it attains every fixed-type
optimum carrying positive type mass. -/
def IsCommonTypeOptimizer (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (ν : FinWeight Θ) (ρ : Policy) : Prop :=
  ∀ θ, 0 < ν.mass θ →
    (fixedTypeSystem R θ).weightedValue (K.weight θ) ρ =
      (fixedTypeSystem R θ).bestValue (K.weight θ)

/-- ZR-T63: type-fusion has zero price exactly when one lawful policy attains
every positive-mass point-type optimum. -/
theorem bestValue_eq_typeSeparatedValue_iff_exists_commonTypeOptimizer
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    (ν : FinWeight Θ) :
    R.bestValue (K.augmentedWeight ν) = K.typeSeparatedValue R ν ↔
      ∃ ρ, K.IsCommonTypeOptimizer R ν ρ := by
  constructor
  · intro heq
    obtain ⟨ρ, hρ⟩ :=
      R.exists_weightedValue_eq_bestValue (K.augmentedWeight ν)
    refine ⟨ρ, ?_⟩
    intro θ hpos
    let value : Θ → ℚ := fun η =>
      (fixedTypeSystem R η).weightedValue (K.weight η) ρ
    let optimum : Θ → ℚ := fun η =>
      (fixedTypeSystem R η).bestValue (K.weight η)
    have hvalues : (∑ η, ν.mass η * value η) =
        ∑ η, ν.mass η * optimum η := by
      calc
        (∑ η, ν.mass η * value η) =
            R.weightedValue (K.augmentedWeight ν) ρ := by
          exact (K.weightedValue_augmented_eq_sum_types R ν ρ).symm
        _ = R.bestValue (K.augmentedWeight ν) := hρ
        _ = K.typeSeparatedValue R ν := heq
        _ = ∑ η, ν.mass η * optimum η := rfl
    have hterm_nonneg (η : Θ) :
        0 ≤ ν.mass η * (optimum η - value η) :=
      mul_nonneg (ν.nonneg η) (sub_nonneg.mpr
        ((fixedTypeSystem R η).weightedValue_le_bestValue (K.weight η) ρ))
    have hsumzero : ∑ η, ν.mass η * (optimum η - value η) = 0 := by
      calc
        (∑ η, ν.mass η * (optimum η - value η)) =
            (∑ η, ν.mass η * optimum η) -
              ∑ η, ν.mass η * value η := by
          rw [← Finset.sum_sub_distrib]
          apply Finset.sum_congr rfl
          intro η _
          ring
        _ = 0 := sub_eq_zero.mpr hvalues.symm
    have hallzero := (Finset.sum_eq_zero_iff_of_nonneg
      (fun η (_ : η ∈ Finset.univ) => hterm_nonneg η)).mp hsumzero
    have hθ := hallzero θ (Finset.mem_univ θ)
    have hdiff : optimum θ - value θ = 0 :=
      (mul_eq_zero.mp hθ).resolve_left (ne_of_gt hpos)
    exact sub_eq_zero.mp hdiff |>.symm
  · rintro ⟨ρ, hρ⟩
    apply le_antisymm (K.bestValue_le_typeSeparatedValue R ν)
    calc
      K.typeSeparatedValue R ν =
          ∑ θ, ν.mass θ *
            (fixedTypeSystem R θ).weightedValue (K.weight θ) ρ := by
        unfold typeSeparatedValue
        apply Finset.sum_congr rfl
        intro θ _
        rcases (ν.nonneg θ).eq_or_lt with hzero | hpos
        · have hz : ν.mass θ = 0 := hzero.symm
          simp [hz]
        · rw [hρ θ hpos]
      _ = R.weightedValue (K.augmentedWeight ν) ρ :=
        (K.weightedValue_augmented_eq_sum_types R ν ρ).symm
      _ ≤ R.bestValue (K.augmentedWeight ν) :=
        R.weightedValue_le_bestValue (K.augmentedWeight ν) ρ

/-- ZR-T64: if zero type-fusion holds under one full-support type weight,
the same common optimizer proves zero type-fusion under every nonnegative
reweighting, with all conditional kernels fixed. -/
theorem bestValue_eq_typeSeparatedValue_of_fullSupport_reweight
    (K : ConditionalTypeKernel Ω Θ Tape)
    (R : ResponseSystem (ModelAtom Ω Θ Tape) Policy)
    {ν : FinWeight Θ} (hfull : ν.HasFullSupport)
    (heq : R.bestValue (K.augmentedWeight ν) = K.typeSeparatedValue R ν)
    (ν' : FinWeight Θ) :
    R.bestValue (K.augmentedWeight ν') = K.typeSeparatedValue R ν' := by
  obtain ⟨ρ, hρ⟩ :=
    (K.bestValue_eq_typeSeparatedValue_iff_exists_commonTypeOptimizer R ν).mp heq
  apply (K.bestValue_eq_typeSeparatedValue_iff_exists_commonTypeOptimizer
    R ν').mpr
  exact ⟨ρ, fun θ _ => hρ θ (hfull θ)⟩

end ConditionalTypeKernel

end Zora
