/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.SignatureSalvation

/-!
# Finite latent revelation

This file formalizes ZR-T33--ZR-T36 from tranche Z2 of
`02-ZORA-THEOREM-LEDGER.md`.  A partition is represented by a finite block
label and an observation map.  Unused labels are allowed; they carry zero
weight and therefore do not affect any value or equality criterion.
-/

namespace Zora

noncomputable section

/-- A finite latent partition represented by its block-label map
(`03-ZORA-LEAN-PLAN.md`, section 10). -/
structure FinPartition (Ξ : Type*) where
  Block : Type*
  fintypeBlock : Fintype Block
  decEqBlock : DecidableEq Block
  block : Ξ → Block

namespace FinPartition

variable {Ξ : Type*}

instance blockFintype (p : FinPartition Ξ) : Fintype p.Block :=
  p.fintypeBlock

instance blockDecidableEq (p : FinPartition Ξ) : DecidableEq p.Block :=
  p.decEqBlock

/-- The coarse partition has one block. -/
def coarse : FinPartition Ξ where
  Block := Unit
  fintypeBlock := inferInstance
  decEqBlock := inferInstance
  block _ := ()

/-- The atomic partition reveals the atom itself. -/
def atomic [Fintype Ξ] : FinPartition Ξ where
  Block := Ξ
  fintypeBlock := inferInstance
  decEqBlock := Classical.decEq _
  block := id

/-- `fine` refines `coarse` when the coarse observation factors through the
fine observation. -/
structure Refines (fine coarse : FinPartition Ξ) where
  project : fine.Block → coarse.Block
  commutes : ∀ ξ, project (fine.block ξ) = coarse.block ξ

end FinPartition

namespace FinWeight

variable {Ξ : Type*} [Fintype Ξ]

/-- Weight restricted to one block of a finite partition. -/
def onBlock (μ : FinWeight Ξ) (p : FinPartition Ξ) (b : p.Block) :
    FinWeight Ξ where
  mass ξ := if p.block ξ = b then μ.mass ξ else 0
  nonneg ξ := by split <;> simp_all [μ.nonneg ξ]

/-- The uniform unit weight on a finite type. -/
def counting (α : Type*) [Fintype α] : FinWeight α where
  mass _ := 1
  nonneg _ := by norm_num

/-- Every coordinate of a nonnegative finite weight is bounded by its total. -/
theorem mass_le_total (μ : FinWeight Ξ) (ξ : Ξ) : μ.mass ξ ≤ μ.total := by
  unfold total
  exact Finset.single_le_sum (fun η _ => μ.nonneg η) (Finset.mem_univ ξ)

/-- A zero-total nonnegative finite weight is coordinatewise zero. -/
theorem mass_eq_zero_of_total_eq_zero (μ : FinWeight Ξ) (h : μ.total = 0)
    (ξ : Ξ) : μ.mass ξ = 0 := by
  apply le_antisymm
  · simpa [h] using μ.mass_le_total ξ
  · exact μ.nonneg ξ

/-- Total mass is nonnegative. -/
theorem total_nonneg (μ : FinWeight Ξ) : 0 ≤ μ.total :=
  Finset.sum_nonneg fun ξ _ => μ.nonneg ξ

end FinWeight

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [Fintype Policy] [Nonempty Policy]

/-- Policies under latent revelation choose one live signature code separately
for every observed block. -/
def revelationSystem (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (p : FinPartition Ξ) :
    ResponseSystem Ξ (p.Block → s.LiveCode) where
  response a ξ := S.envelope s (a (p.block ξ)) ξ

/-- The blockwise revelation value. -/
def revelationValue (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (p : FinPartition Ξ)
    (μ : FinWeight Ξ) : ℚ :=
  (S.revelationSystem s p).bestValue μ

/-- ZR-T33 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): refining the latent
partition can only raise the revelation upper. -/
theorem revelationValue_mono_partition (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) {fine coarse : FinPartition Ξ}
    (r : fine.Refines coarse) (μ : FinWeight Ξ) :
    S.revelationValue s coarse μ ≤ S.revelationValue s fine μ := by
  obtain ⟨a, ha⟩ :=
    (S.revelationSystem s coarse).exists_weightedValue_eq_bestValue μ
  let afine : fine.Block → s.LiveCode := fun b => a (r.project b)
  change (S.revelationSystem s coarse).bestValue μ ≤
    (S.revelationSystem s fine).bestValue μ
  rw [← ha]
  calc
    (S.revelationSystem s coarse).weightedValue μ a =
        (S.revelationSystem s fine).weightedValue μ afine := by
      apply Finset.sum_congr rfl
      intro ξ _
      change μ.mass ξ * S.envelope s (a (coarse.block ξ)) ξ =
        μ.mass ξ * S.envelope s (a (r.project (fine.block ξ))) ξ
      rw [r.commutes ξ]
    _ ≤ (S.revelationSystem s fine).bestValue μ :=
      (S.revelationSystem s fine).weightedValue_le_bestValue μ afine

/-- Signature refinement lowers revelation value at every fixed latent
partition. -/
theorem revelationValue_mono_signature (S : ResponseSystem Ξ Policy)
    {fine coarse : PolicySignature Policy} (r : fine.Refines coarse)
    (p : FinPartition Ξ) (μ : FinWeight Ξ) :
    S.revelationValue fine p μ ≤ S.revelationValue coarse p μ := by
  obtain ⟨a, ha⟩ :=
    (S.revelationSystem fine p).exists_weightedValue_eq_bestValue μ
  let acoarse : p.Block → coarse.LiveCode := fun b => r.mapLive (a b)
  change (S.revelationSystem fine p).bestValue μ ≤
    (S.revelationSystem coarse p).bestValue μ
  rw [← ha]
  calc
    (S.revelationSystem fine p).weightedValue μ a ≤
        (S.revelationSystem coarse p).weightedValue μ acoarse := by
      apply Finset.sum_le_sum
      intro ξ _
      exact mul_le_mul_of_nonneg_left
        (S.envelope_mono_refinement r (a (p.block ξ)) ξ) (μ.nonneg ξ)
    _ ≤ (S.revelationSystem coarse p).bestValue μ :=
      (S.revelationSystem coarse p).weightedValue_le_bestValue μ acoarse

/-- ZR-T34 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): the bivariate lattice
order raises the upper under latent refinement and lowers it under signature
refinement. -/
theorem revelationValue_bivariate_mono (S : ResponseSystem Ξ Policy)
    {fineSig coarseSig : PolicySignature Policy}
    (rs : fineSig.Refines coarseSig)
    {finePart coarsePart : FinPartition Ξ}
    (rp : finePart.Refines coarsePart) (μ : FinWeight Ξ) :
    S.revelationValue fineSig coarsePart μ ≤
      S.revelationValue coarseSig finePart μ :=
  (S.revelationValue_mono_signature rs coarsePart μ).trans
    (S.revelationValue_mono_partition coarseSig rp μ)

/-- The coarsest latent partition leaves exactly the signature relaxation. -/
theorem revelationValue_coarse (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) :
    S.revelationValue s (FinPartition.coarse (Ξ := Ξ)) μ =
      S.signatureValue s μ := by
  apply le_antisymm
  · obtain ⟨a, ha⟩ :=
      (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).exists_weightedValue_eq_bestValue μ
    change (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).bestValue μ ≤
      (S.relaxationSystem s).bestValue μ
    rw [← ha]
    calc
      (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).weightedValue μ a =
          (S.relaxationSystem s).weightedValue μ (a ()) := by
        apply Finset.sum_congr rfl
        intro ξ _
        rfl
      _ ≤ (S.relaxationSystem s).bestValue μ :=
        (S.relaxationSystem s).weightedValue_le_bestValue μ (a ())
  · obtain ⟨γ, hγ⟩ :=
      (S.relaxationSystem s).exists_weightedValue_eq_bestValue μ
    let a : (FinPartition.coarse (Ξ := Ξ)).Block → s.LiveCode := fun _ => γ
    change (S.relaxationSystem s).bestValue μ ≤
      (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).bestValue μ
    rw [← hγ]
    calc
      (S.relaxationSystem s).weightedValue μ γ =
          (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).weightedValue μ a := by
        apply Finset.sum_congr rfl
        intro ξ _
        rfl
      _ ≤ (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).bestValue μ :=
        (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).weightedValue_le_bestValue μ a

/-- The unit signature makes every latent partition atomwise. -/
theorem revelationValue_unitSignature (S : ResponseSystem Ξ Policy)
    (p : FinPartition Ξ) (μ : FinWeight Ξ) :
    S.revelationValue (PolicySignature.unit (Policy := Policy)) p μ =
      S.atomwiseBestValue μ := by
  obtain ⟨a, ha⟩ :=
    (S.revelationSystem (PolicySignature.unit (Policy := Policy)) p)
      |>.exists_weightedValue_eq_bestValue μ
  change (S.revelationSystem (PolicySignature.unit (Policy := Policy)) p).bestValue μ =
    S.atomwiseBestValue μ
  rw [← ha]
  apply Finset.sum_congr rfl
  intro ξ _
  change μ.mass ξ * S.envelope (PolicySignature.unit (Policy := Policy))
    (a (p.block ξ)) ξ = μ.mass ξ * S.atomwiseResponse ξ
  rw [S.envelope_unit (a (p.block ξ)) ξ]

/-- Every atomwise response coordinate is attained by an original policy. -/
theorem exists_response_eq_atomwiseResponse (S : ResponseSystem Ξ Policy)
    (ξ : Ξ) : ∃ ρ, S.response ρ ξ = S.atomwiseResponse ξ := by
  have hm := Finset.max'_mem (S.atomwiseValueSet ξ)
    (Finset.univ_nonempty.image _)
  obtain ⟨ρ, -, hρ⟩ := Finset.mem_image.mp hm
  exact ⟨ρ, by simpa [atomwiseResponse] using hρ⟩

/-- The atomic latent partition makes every signature atomwise. -/
theorem revelationValue_atomicPartition (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) :
    S.revelationValue s (FinPartition.atomic (Ξ := Ξ)) μ =
      S.atomwiseBestValue μ := by
  choose ρ hρ using fun ξ => S.exists_response_eq_atomwiseResponse ξ
  let a : (FinPartition.atomic (Ξ := Ξ)).Block → s.LiveCode :=
    fun ξ => ⟨s.code (ρ ξ), ⟨ρ ξ, rfl⟩⟩
  have henv (ξ : Ξ) :
      S.envelope s (a ξ) ξ = S.atomwiseResponse ξ := by
    apply le_antisymm (S.envelope_le_atomwiseResponse s (a ξ) ξ)
    calc
      S.atomwiseResponse ξ = S.response (ρ ξ) ξ := (hρ ξ).symm
      _ ≤ S.envelope s (a ξ) ξ :=
        S.response_le_envelope s (a ξ) (ρ ξ) rfl ξ
  apply le_antisymm
  · obtain ⟨a', ha'⟩ :=
      (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ)))
        |>.exists_weightedValue_eq_bestValue μ
    change (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ))).bestValue μ ≤
      S.atomwiseBestValue μ
    rw [← ha']
    apply Finset.sum_le_sum
    intro ξ _
    exact mul_le_mul_of_nonneg_left
      (S.envelope_le_atomwiseResponse s (a' ξ) ξ) (μ.nonneg ξ)
  · change S.atomwiseBestValue μ ≤
      (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ))).bestValue μ
    calc
      S.atomwiseBestValue μ =
          (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ))).weightedValue μ a := by
        apply Finset.sum_congr rfl
        intro ξ _
        change μ.mass ξ * S.atomwiseResponse ξ =
          μ.mass ξ * S.envelope s (a ξ) ξ
        rw [henv ξ]
      _ ≤ (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ))).bestValue μ :=
        (S.revelationSystem s (FinPartition.atomic (Ξ := Ξ))).weightedValue_le_bestValue μ a

/-- ZR-T35 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): the coarse/identity
corner is exact. -/
theorem revelationValue_coarse_identity (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    S.revelationValue PolicySignature.identity
      (FinPartition.coarse (Ξ := Ξ)) μ = S.bestValue μ := by
  rw [S.revelationValue_coarse, S.signatureValue_identity]

/-- Weighted revelation separates as a sum of independently weighted block
codes. -/
theorem revelationWeightedValue_eq_sum_blocks
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (p : FinPartition Ξ) (μ : FinWeight Ξ) (a : p.Block → s.LiveCode) :
    (S.revelationSystem s p).weightedValue μ a =
      ∑ b, (S.relaxationSystem s).weightedValue (μ.onBlock p b) (a b) := by
  classical
  change (∑ ξ, μ.mass ξ * S.envelope s (a (p.block ξ)) ξ) =
    ∑ b, ∑ ξ, (μ.onBlock p b).mass ξ * S.envelope s (a b) ξ
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro ξ _
  simp [FinWeight.onBlock]

/-- A zero-total weight gives every policy weighted value zero. -/
theorem weightedValue_eq_zero_of_total_eq_zero
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (hμ : μ.total = 0)
    (ρ : Policy) : S.weightedValue μ ρ = 0 := by
  unfold weightedValue
  apply Finset.sum_eq_zero
  intro ξ _
  rw [μ.mass_eq_zero_of_total_eq_zero hμ ξ]
  simp

/-- A zero-total weight gives signature value zero. -/
theorem signatureValue_eq_zero_of_total_eq_zero
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) (hμ : μ.total = 0) :
    S.signatureValue s μ = 0 := by
  obtain ⟨γ, hγ⟩ :=
    (S.relaxationSystem s).exists_weightedValue_eq_bestValue μ
  change (S.relaxationSystem s).bestValue μ = 0
  rw [← hγ]
  exact (S.relaxationSystem s).weightedValue_eq_zero_of_total_eq_zero μ hμ γ

/-- A live code is a common block optimizer when it maximizes every child
block carrying positive total mass.  Empty or unused block labels impose no
condition. -/
def IsCommonBlockOptimizer (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (p : FinPartition Ξ)
    (μ : FinWeight Ξ) (γ : s.LiveCode) : Prop :=
  ∀ b, 0 < (μ.onBlock p b).total →
    (S.relaxationSystem s).weightedValue (μ.onBlock p b) γ =
      S.signatureValue s (μ.onBlock p b)

/-- Every finite partition refines the coarse partition. -/
def partitionRefinesCoarse (p : FinPartition Ξ) :
    p.Refines (FinPartition.coarse (Ξ := Ξ)) where
  project _ := ()
  commutes _ := rfl

/-- ZR-T36 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): revealing a finite
partition has zero additional value exactly when one live signature code
maximizes every positive-mass child block. -/
theorem revelationValue_coarse_eq_iff_exists_commonBlockOptimizer
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (p : FinPartition Ξ) (μ : FinWeight Ξ) :
    S.revelationValue s (FinPartition.coarse (Ξ := Ξ)) μ =
        S.revelationValue s p μ ↔
      ∃ γ, S.IsCommonBlockOptimizer s p μ γ := by
  constructor
  · intro heq
    obtain ⟨γ, hγ⟩ :=
      (S.relaxationSystem s).exists_weightedValue_eq_bestValue μ
    refine ⟨γ, ?_⟩
    intro b _
    apply le_antisymm
      ((S.relaxationSystem s).weightedValue_le_bestValue (μ.onBlock p b) γ)
    apply le_of_not_gt
    intro hstrict
    obtain ⟨δ, hδ⟩ :=
      (S.relaxationSystem s).exists_weightedValue_eq_bestValue (μ.onBlock p b)
    let constant : p.Block → s.LiveCode := fun _ => γ
    let improved : p.Block → s.LiveCode := fun c => if c = b then δ else γ
    have hsum :
        (∑ c, (S.relaxationSystem s).weightedValue (μ.onBlock p c)
          (constant c)) <
        ∑ c, (S.relaxationSystem s).weightedValue (μ.onBlock p c)
          (improved c) := by
      apply Finset.sum_lt_sum
      · intro c _
        by_cases hc : c = b
        · subst c
          simpa [constant, improved, hδ] using le_of_lt hstrict
        · simp [constant, improved, hc]
      · refine ⟨b, Finset.mem_univ b, ?_⟩
        simpa [constant, improved, hδ] using hstrict
    have himprove :
        (S.revelationSystem s p).weightedValue μ constant <
          (S.revelationSystem s p).weightedValue μ improved := by
      rw [S.revelationWeightedValue_eq_sum_blocks s p μ constant,
        S.revelationWeightedValue_eq_sum_blocks s p μ improved]
      exact hsum
    have hconstant :
        (S.revelationSystem s p).weightedValue μ constant =
          (S.relaxationSystem s).weightedValue μ γ := by
      apply Finset.sum_congr rfl
      intro ξ _
      rfl
    have hp : S.revelationValue s p μ = S.signatureValue s μ := by
      calc
        S.revelationValue s p μ =
            S.revelationValue s (FinPartition.coarse (Ξ := Ξ)) μ := heq.symm
        _ = S.signatureValue s μ := S.revelationValue_coarse s μ
    have hbound := (S.revelationSystem s p).weightedValue_le_bestValue μ improved
    rw [hconstant, hγ] at himprove
    change (S.revelationSystem s p).weightedValue μ improved ≤
      S.revelationValue s p μ at hbound
    rw [hp] at hbound
    exact (not_lt_of_ge hbound himprove)
  · rintro ⟨γ, hγ⟩
    apply le_antisymm
    · exact S.revelationValue_mono_partition s (partitionRefinesCoarse p) μ
    · obtain ⟨a, ha⟩ :=
        (S.revelationSystem s p).exists_weightedValue_eq_bestValue μ
      let constant : p.Block → s.LiveCode := fun _ => γ
      have hblock (b : p.Block) :
          (S.relaxationSystem s).weightedValue (μ.onBlock p b) (a b) ≤
            (S.relaxationSystem s).weightedValue (μ.onBlock p b) γ := by
        by_cases hpos : 0 < (μ.onBlock p b).total
        · rw [hγ b hpos]
          exact (S.relaxationSystem s).weightedValue_le_bestValue
            (μ.onBlock p b) (a b)
        · have hzero : (μ.onBlock p b).total = 0 :=
            le_antisymm (le_of_not_gt hpos) (μ.onBlock p b).total_nonneg
          rw [(S.relaxationSystem s).weightedValue_eq_zero_of_total_eq_zero
              (μ.onBlock p b) hzero (a b),
            (S.relaxationSystem s).weightedValue_eq_zero_of_total_eq_zero
              (μ.onBlock p b) hzero γ]
      change (S.revelationSystem s p).bestValue μ ≤
        (S.revelationSystem s (FinPartition.coarse (Ξ := Ξ))).bestValue μ
      rw [← ha]
      calc
        (S.revelationSystem s p).weightedValue μ a =
            ∑ b, (S.relaxationSystem s).weightedValue (μ.onBlock p b) (a b) :=
          S.revelationWeightedValue_eq_sum_blocks s p μ a
        _ ≤ ∑ b, (S.relaxationSystem s).weightedValue (μ.onBlock p b)
            (constant b) := Finset.sum_le_sum fun b _ => hblock b
        _ = (S.revelationSystem s p).weightedValue μ constant :=
          (S.revelationWeightedValue_eq_sum_blocks s p μ constant).symm
        _ = (S.relaxationSystem s).weightedValue μ γ := by
          apply Finset.sum_congr rfl
          intro ξ _
          rfl
        _ ≤ S.signatureValue s μ :=
          (S.relaxationSystem s).weightedValue_le_bestValue μ γ
        _ = S.revelationValue s (FinPartition.coarse (Ξ := Ξ)) μ :=
          (S.revelationValue_coarse s μ).symm

end ResponseSystem

end

end Zora
