/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Salvation

/-!
# Salvation blockers and exact failure duality

This file formalizes ZR-T16--ZR-T22 from tranche Z1 of
`02-ZORA-THEOREM-LEDGER.md`.  Conflicts are inclusion-minimal nonfaces.  Their
transversals price unavoidable failure exactly, while nonnegative fractional
conflict packings give certified lower bounds on that failure mass.
-/

namespace Zora

namespace FinWeight

variable {Ξ : Type*} [Fintype Ξ] [DecidableEq Ξ]

/-- A finite set and its complement partition total mass. -/
theorem setMass_add_setMass_compl (μ : FinWeight Ξ) (F : Finset Ξ) :
    μ.setMass F + μ.setMass (Finset.univ \ F) = μ.total := by
  unfold setMass total
  simpa using
    (Finset.sum_sdiff (s₁ := F) (s₂ := (Finset.univ : Finset Ξ))
      (Finset.subset_univ F) μ.mass)

/-- Mass is additive on disjoint finite unions. -/
theorem setMass_union_of_disjoint (μ : FinWeight Ξ) {A B : Finset Ξ}
    (h : Disjoint A B) :
    μ.setMass (A ∪ B) = μ.setMass A + μ.setMass B := by
  unfold setMass
  exact Finset.sum_union h

end FinWeight

namespace BoolResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- A nonface is an atom set no single policy can save. -/
def IsNonface (S : BoolResponseSystem Ξ Policy) (C : Finset Ξ) : Prop :=
  ¬S.IsSalvationFace C

/-- A salvation conflict is an inclusion-minimal nonface
(`03-ZORA-LEAN-PLAN.md`, section 7). -/
def IsConflict (S : BoolResponseSystem Ξ Policy) (C : Finset Ξ) : Prop :=
  S.IsNonface C ∧ ∀ D, D ⊂ C → S.IsSalvationFace D

/-- Every conflict is nonempty because the empty set is a salvation face. -/
theorem conflict_nonempty (S : BoolResponseSystem Ξ Policy) {C : Finset Ξ}
    (hC : S.IsConflict C) : C.Nonempty := by
  by_contra hempty
  have hCempty : C = ∅ := Finset.not_nonempty_iff_eq_empty.mp hempty
  exact hC.1 (hCempty ▸ S.empty_isSalvationFace)

/-- ZR-T16 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): every finite nonface
contains an inclusion-minimal nonface. -/
theorem exists_conflict_subset_of_nonface (S : BoolResponseSystem Ξ Policy)
    {C : Finset Ξ} (hC : S.IsNonface C) :
    ∃ D, D ⊆ C ∧ S.IsConflict D := by
  classical
  induction C using Finset.strongInductionOn with
  | _ C ih =>
      by_cases hsmaller : ∃ D, D ⊂ C ∧ S.IsNonface D
      · obtain ⟨D, hDC, hD⟩ := hsmaller
        obtain ⟨E, hED, hE⟩ := ih D hDC hD
        exact ⟨E, hED.trans hDC.1, hE⟩
      · refine ⟨C, Finset.Subset.rfl, hC, ?_⟩
        intro D hDC
        by_contra hD
        exact hsmaller ⟨D, hDC, hD⟩

/-- A finite failure set hits every minimal salvation conflict
(`03-ZORA-LEAN-PLAN.md`, section 7). -/
def HitsAllConflicts (S : BoolResponseSystem Ξ Policy) (F : Finset Ξ) : Prop :=
  ∀ C, S.IsConflict C → (F ∩ C).Nonempty

/-- ZR-T17 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): a set hits every
minimal conflict exactly when its complement is a salvation face. -/
theorem hitsAllConflicts_iff_compl_salvation
    (S : BoolResponseSystem Ξ Policy) (F : Finset Ξ) :
    S.HitsAllConflicts F ↔ S.IsSalvationFace (Finset.univ \ F) := by
  constructor
  · intro hhit
    by_contra hnonface
    obtain ⟨C, hCsub, hC⟩ := S.exists_conflict_subset_of_nonface hnonface
    obtain ⟨ξ, hξ⟩ := hhit C hC
    have hξF : ξ ∈ F := (Finset.mem_inter.mp hξ).1
    have hξC : ξ ∈ C := (Finset.mem_inter.mp hξ).2
    have hξcomp := hCsub hξC
    exact (Finset.mem_sdiff.mp hξcomp).2 hξF
  · intro hface C hC
    by_contra hempty
    have hsub : C ⊆ Finset.univ \ F := by
      intro ξ hξC
      refine Finset.mem_sdiff.mpr ⟨Finset.mem_univ ξ, ?_⟩
      intro hξF
      exact hempty ⟨ξ, Finset.mem_inter.mpr ⟨hξF, hξC⟩⟩
    exact hC.1 (S.isSalvationFace_mono hface hsub)

/-- The atoms on which one policy fails. -/
def failureSet (S : BoolResponseSystem Ξ Policy) (ρ : Policy) : Finset Ξ :=
  Finset.univ \ S.successSet ρ

/-- The complement of a policy failure set is its success set. -/
theorem compl_failureSet (S : BoolResponseSystem Ξ Policy) (ρ : Policy) :
    Finset.univ \ S.failureSet ρ = S.successSet ρ := by
  ext ξ
  simp [failureSet]

/-- Every policy failure set is a conflict transversal. -/
theorem failureSet_hitsAllConflicts (S : BoolResponseSystem Ξ Policy)
    (ρ : Policy) :
    S.HitsAllConflicts (S.failureSet ρ) := by
  apply (S.hitsAllConflicts_iff_compl_salvation (S.failureSet ρ)).mpr
  rw [S.compl_failureSet ρ]
  exact ⟨ρ, Finset.Subset.rfl⟩

/-- Unavoidable failure is total mass minus exact best success mass. -/
def failureMass (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) : ℚ :=
  μ.total - S.bestMass μ

/-- Every conflict transversal has mass at least unavoidable failure. -/
theorem failureMass_le_setMass_of_hitsAllConflicts
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) {F : Finset Ξ}
    (hF : S.HitsAllConflicts F) :
    S.failureMass μ ≤ μ.setMass F := by
  have hface := (S.hitsAllConflicts_iff_compl_salvation F).mp hF
  have hbest := S.setMass_le_bestMass_of_salvation μ hface
  have hsplit := μ.setMass_add_setMass_compl F
  unfold failureMass
  linarith

/-- An attaining policy supplies a minimum-mass conflict transversal. -/
theorem exists_hitsAllConflicts_setMass_eq_failureMass
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ F, S.HitsAllConflicts F ∧ μ.setMass F = S.failureMass μ := by
  obtain ⟨ρ, hρ⟩ :=
    S.toResponseSystem.exists_weightedValue_eq_bestValue μ
  refine ⟨S.failureSet ρ, S.failureSet_hitsAllConflicts ρ, ?_⟩
  have hsplit := μ.setMass_add_setMass_compl (S.successSet ρ)
  have hvalue := S.weightedValue_eq_setMass_successSet μ ρ
  have hbest : S.bestMass μ = μ.setMass (S.successSet ρ) := by
    unfold bestMass
    rw [← hρ, hvalue]
  unfold failureSet failureMass
  rw [hbest]
  linarith

/-- ZR-T18 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): theorem-facing exact
minimum-transversal identity, expressed by a universal lower bound and an
attaining conflict transversal. -/
theorem failureMass_transversal_spec (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    (∀ F, S.HitsAllConflicts F → S.failureMass μ ≤ μ.setMass F) ∧
      ∃ F, S.HitsAllConflicts F ∧ μ.setMass F = S.failureMass μ :=
  ⟨fun _ => S.failureMass_le_setMass_of_hitsAllConflicts μ,
    S.exists_hitsAllConflicts_setMass_eq_failureMass μ⟩

/-- A doom atom is individually unsalvageable by every policy. -/
def IsDoom (S : BoolResponseSystem Ξ Policy) (ξ : Ξ) : Prop :=
  ∀ ρ, ¬S.succeeds ρ ξ

/-- A singleton is a salvation face exactly when its atom is salvageable. -/
theorem singleton_isSalvationFace_iff (S : BoolResponseSystem Ξ Policy)
    (ξ : Ξ) :
    S.IsSalvationFace {ξ} ↔ S.IsSalvageable ξ := by
  constructor
  · rintro ⟨ρ, hρ⟩
    exact ⟨ρ, (S.mem_successSet_iff ρ ξ).mp (hρ (Finset.mem_singleton_self ξ))⟩
  · rintro ⟨ρ, hρ⟩
    refine ⟨ρ, ?_⟩
    intro η hη
    have hηξ : η = ξ := Finset.mem_singleton.mp hη
    subst η
    exact (S.mem_successSet_iff ρ ξ).mpr hρ

/-- ZR-T19a (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): doom atoms are
exactly singleton conflicts. -/
theorem isConflict_singleton_iff_isDoom (S : BoolResponseSystem Ξ Policy)
    (ξ : Ξ) :
    S.IsConflict {ξ} ↔ S.IsDoom ξ := by
  constructor
  · intro hC ρ hρ
    exact hC.1 ((S.singleton_isSalvationFace_iff ξ).mpr ⟨ρ, hρ⟩)
  · intro hdoom
    refine ⟨?_, ?_⟩
    · intro hface
      obtain ⟨ρ, hρ⟩ := (S.singleton_isSalvationFace_iff ξ).mp hface
      exact hdoom ρ hρ
    · intro D hD
      have hDempty : D = ∅ := Finset.eq_empty_of_ssubset_singleton hD
      exact hDempty ▸ S.empty_isSalvationFace

/-- ZR-T19b (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): a minimal conflict
containing a doom atom is precisely that singleton; no higher conflict contains
doom. -/
theorem conflict_eq_singleton_of_doom_mem
    (S : BoolResponseSystem Ξ Policy) {C : Finset Ξ} {ξ : Ξ}
    (hC : S.IsConflict C) (hdoom : S.IsDoom ξ) (hξC : ξ ∈ C) :
    C = {ξ} := by
  have hsub : {ξ} ⊆ C := Finset.singleton_subset_iff.mpr hξC
  by_cases heq : {ξ} = C
  · exact heq.symm
  · have hproper : {ξ} ⊂ C := Finset.ssubset_iff_subset_ne.mpr ⟨hsub, heq⟩
    have hface := hC.2 {ξ} hproper
    exact False.elim (((S.isConflict_singleton_iff_isDoom ξ).mpr hdoom).1 hface)

/-- The finite set of all doom atoms. -/
noncomputable def doomSet (S : BoolResponseSystem Ξ Policy) : Finset Ξ := by
  classical
  exact Finset.univ.filter S.IsDoom

@[simp]
theorem mem_doomSet_iff (S : BoolResponseSystem Ξ Policy) (ξ : Ξ) :
    ξ ∈ S.doomSet ↔ S.IsDoom ξ := by
  classical
  simp [doomSet]

/-- Doom mass is the weight forced by singleton conflicts. -/
noncomputable def doomMass (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) : ℚ :=
  μ.setMass S.doomSet

/-- A higher conflict, hence one whose cardinality is at least two. -/
def IsInformationConflict (S : BoolResponseSystem Ξ Policy)
    (C : Finset Ξ) : Prop :=
  S.IsConflict C ∧ 1 < C.card

/-- Higher conflicts contain no doom atoms. -/
theorem informationConflict_disjoint_doomSet
    (S : BoolResponseSystem Ξ Policy) {C : Finset Ξ}
    (hC : S.IsInformationConflict C) :
    Disjoint C S.doomSet := by
  rw [Finset.disjoint_left]
  intro ξ hξC hξdoom
  have hdoom := (S.mem_doomSet_iff ξ).mp hξdoom
  have heq := S.conflict_eq_singleton_of_doom_mem hC.1 hdoom hξC
  rw [heq] at hC
  simpa using hC.2

/-- An information transversal hits every higher conflict and carries no doom
atom, making the doom/information mass decomposition disjoint. -/
def IsInformationTransversal (S : BoolResponseSystem Ξ Policy)
    (I : Finset Ξ) : Prop :=
  Disjoint I S.doomSet ∧
    ∀ C, S.IsInformationConflict C → (I ∩ C).Nonempty

/-- Every full conflict transversal contains every doom atom. -/
theorem doomSet_subset_of_hitsAllConflicts
    (S : BoolResponseSystem Ξ Policy) {F : Finset Ξ}
    (hF : S.HitsAllConflicts F) :
    S.doomSet ⊆ F := by
  intro ξ hξdoom
  have hdoom := (S.mem_doomSet_iff ξ).mp hξdoom
  obtain ⟨η, hη⟩ := hF {ξ} ((S.isConflict_singleton_iff_isDoom ξ).mpr hdoom)
  have hηF := (Finset.mem_inter.mp hη).1
  have hηξ : η = ξ := Finset.mem_singleton.mp (Finset.mem_inter.mp hη).2
  simpa [hηξ] using hηF

/-- Removing the forced doom atoms from a full transversal leaves an
information transversal. -/
theorem sdiff_doomSet_isInformationTransversal
    (S : BoolResponseSystem Ξ Policy) {F : Finset Ξ}
    (hF : S.HitsAllConflicts F) :
    S.IsInformationTransversal (F \ S.doomSet) := by
  constructor
  · rw [Finset.disjoint_left]
    intro ξ hξsdiff hξdoom
    exact (Finset.mem_sdiff.mp hξsdiff).2 hξdoom
  · intro C hC
    obtain ⟨ξ, hξ⟩ := hF C hC.1
    have hξF : ξ ∈ F := (Finset.mem_inter.mp hξ).1
    have hξC : ξ ∈ C := (Finset.mem_inter.mp hξ).2
    have hξnotdoom : ξ ∉ S.doomSet := by
      intro hξdoom
      exact (Finset.disjoint_left.mp (S.informationConflict_disjoint_doomSet hC))
        hξC hξdoom
    exact ⟨ξ, Finset.mem_inter.mpr
      ⟨Finset.mem_sdiff.mpr ⟨hξF, hξnotdoom⟩, hξC⟩⟩

/-- Adjoining all doom atoms to an information transversal hits every
conflict. -/
theorem doomSet_union_hitsAllConflicts
    (S : BoolResponseSystem Ξ Policy) {I : Finset Ξ}
    (hI : S.IsInformationTransversal I) :
    S.HitsAllConflicts (S.doomSet ∪ I) := by
  intro C hC
  by_cases hone : C.card = 1
  · obtain ⟨ξ, hCeq⟩ := Finset.card_eq_one.mp hone
    have hdoom := (S.isConflict_singleton_iff_isDoom ξ).mp (hCeq ▸ hC)
    refine ⟨ξ, Finset.mem_inter.mpr ⟨?_, ?_⟩⟩
    · exact Finset.mem_union_left _ ((S.mem_doomSet_iff ξ).mpr hdoom)
    · simpa [hCeq]
  · have hcardpos : 0 < C.card := Finset.card_pos.mpr (S.conflict_nonempty hC)
    have hcard : 1 < C.card := by omega
    obtain ⟨ξ, hξ⟩ := hI.2 C ⟨hC, hcard⟩
    exact ⟨ξ, Finset.mem_inter.mpr
      ⟨Finset.mem_union_right _ (Finset.mem_inter.mp hξ).1,
        (Finset.mem_inter.mp hξ).2⟩⟩

/-- The residual unavoidable failure after removing forced doom mass. -/
noncomputable def informationFailureMass
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) : ℚ :=
  S.failureMass μ - S.doomMass μ

/-- Any information transversal has at least the residual information-failure
mass. -/
theorem informationFailureMass_le_setMass
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) {I : Finset Ξ}
    (hI : S.IsInformationTransversal I) :
    S.informationFailureMass μ ≤ μ.setMass I := by
  have hhit := S.doomSet_union_hitsAllConflicts hI
  have hlower := S.failureMass_le_setMass_of_hitsAllConflicts μ hhit
  have hunion := μ.setMass_union_of_disjoint hI.1.symm
  unfold informationFailureMass doomMass
  rw [hunion] at hlower
  linarith

/-- An exact minimum transversal splits into all doom atoms and an attaining
information transversal. -/
theorem exists_informationTransversal_setMass_eq
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ I, S.IsInformationTransversal I ∧
      μ.setMass I = S.informationFailureMass μ := by
  obtain ⟨F, hF, hmass⟩ :=
    S.exists_hitsAllConflicts_setMass_eq_failureMass μ
  let I := F \ S.doomSet
  have hdoomsub := S.doomSet_subset_of_hitsAllConflicts hF
  have hI : S.IsInformationTransversal I :=
    S.sdiff_doomSet_isInformationTransversal hF
  refine ⟨I, hI, ?_⟩
  have hunion : S.doomSet ∪ I = F := by
    exact Finset.union_sdiff_of_subset hdoomsub
  have hmasssplit := μ.setMass_union_of_disjoint hI.1.symm
  rw [hunion] at hmasssplit
  unfold informationFailureMass doomMass
  linarith

/-- ZR-T20 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): unavoidable failure is
the disjoint sum of forced doom mass and the minimum higher-conflict
transversal mass. -/
theorem failureMass_eq_doomMass_add_informationFailureMass
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    S.failureMass μ = S.doomMass μ + S.informationFailureMass μ := by
  unfold informationFailureMass
  ring

/-- Number of atoms in `C` saved by one policy. -/
def successCountOn (S : BoolResponseSystem Ξ Policy)
    (ρ : Policy) (C : Finset Ξ) : ℕ :=
  (C.filter fun ξ => S.succeeds ρ ξ).card

/-- ZR-T21 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): every conflict gives
the valid Boolean success inequality `sum x_C <= |C|-1`. -/
theorem successCountOn_le_card_sub_one
    (S : BoolResponseSystem Ξ Policy) (ρ : Policy) {C : Finset Ξ}
    (hC : S.IsConflict C) :
    S.successCountOn ρ C ≤ C.card - 1 := by
  have hsub : C.filter (fun ξ => S.succeeds ρ ξ) ⊆ C := Finset.filter_subset _ _
  have hne : C.filter (fun ξ => S.succeeds ρ ξ) ≠ C := by
    intro heq
    apply hC.1
    refine ⟨ρ, ?_⟩
    intro ξ hξC
    apply (S.mem_successSet_iff ρ ξ).mpr
    have : ξ ∈ C.filter (fun η => S.succeeds ρ η) := by
      rw [heq]
      exact hξC
    exact (Finset.mem_filter.mp this).2
  have hproper : C.filter (fun ξ => S.succeeds ρ ξ) ⊂ C :=
    Finset.ssubset_iff_subset_ne.mpr ⟨hsub, hne⟩
  have hlt := Finset.card_lt_card hproper
  unfold successCountOn
  omega

/-- A nonnegative rational packing of conflicts subject to atom capacities. -/
structure ConflictPacking (S : BoolResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) where
  weight : Finset Ξ → ℚ
  nonneg : ∀ C, 0 ≤ weight C
  zero_of_not_conflict : ∀ C, ¬S.IsConflict C → weight C = 0
  capacity : ∀ ξ,
    (∑ C : Finset Ξ, if ξ ∈ C then weight C else 0) ≤ μ.mass ξ

namespace ConflictPacking

variable {S : BoolResponseSystem Ξ Policy} {μ : FinWeight Ξ}

/-- Total packed conflict weight. -/
noncomputable def value (packing : ConflictPacking S μ) : ℚ :=
  ∑ C : Finset Ξ, packing.weight C

/-- Every conflict packing is bounded by the mass of any conflict
transversal. -/
theorem value_le_setMass_of_hits (packing : ConflictPacking S μ) {F : Finset Ξ}
    (hF : S.HitsAllConflicts F) :
    packing.value ≤ μ.setMass F := by
  classical
  unfold value FinWeight.setMass
  calc
    (∑ C : Finset Ξ, packing.weight C) ≤
        ∑ C : Finset Ξ, ∑ ξ ∈ F,
          if ξ ∈ C then packing.weight C else 0 := by
      apply Finset.sum_le_sum
      intro C _
      by_cases hC : S.IsConflict C
      · obtain ⟨ξ, hξ⟩ := hF C hC
        have hξF := (Finset.mem_inter.mp hξ).1
        have hξC := (Finset.mem_inter.mp hξ).2
        calc
          packing.weight C =
              (if ξ ∈ C then packing.weight C else 0) := by simp [hξC]
          _ ≤ ∑ η ∈ F, if η ∈ C then packing.weight C else 0 := by
            apply Finset.single_le_sum (fun η _ => by
              by_cases hη : η ∈ C <;> simp [hη, packing.nonneg C]) hξF
      · rw [packing.zero_of_not_conflict C hC]
        exact Finset.sum_nonneg fun ξ _ => by positivity
    _ = ∑ ξ ∈ F, ∑ C : Finset Ξ,
        if ξ ∈ C then packing.weight C else 0 := by
      rw [Finset.sum_comm]
    _ ≤ ∑ ξ ∈ F, μ.mass ξ := by
      exact Finset.sum_le_sum fun ξ _ => packing.capacity ξ

/-- ZR-T22 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z1): rational conflict
packing gives a lower bound on unavoidable failure, hence an upper bound on
exact success. -/
theorem value_le_failureMass (packing : ConflictPacking S μ) :
    packing.value ≤ S.failureMass μ := by
  obtain ⟨F, hF, hmass⟩ :=
    S.exists_hitsAllConflicts_setMass_eq_failureMass μ
  rw [← hmass]
  exact packing.value_le_setMass_of_hits hF

/-- Equivalent success upper induced by a conflict packing. -/
theorem bestMass_le_total_sub_value (packing : ConflictPacking S μ) :
    S.bestMass μ ≤ μ.total - packing.value := by
  have h := packing.value_le_failureMass
  unfold BoolResponseSystem.failureMass at h
  linarith

end ConflictPacking

end BoolResponseSystem

end Zora
