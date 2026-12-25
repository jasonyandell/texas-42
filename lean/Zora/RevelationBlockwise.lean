/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Revelation

/-!
# Blockwise finite revelation

This file completes the bivariate and equality packaging of ZR-T34 and
ZR-T36.  In particular, the equality criterion below is genuinely local to
an arbitrary coarse-to-fine refinement: every coarse block may choose its own
live signature code, but that one code must maximize every positive-mass fine
child of the block.  Fine children of zero mass impose no condition.
-/

namespace Zora

noncomputable section

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [Fintype Policy] [Nonempty Policy]

/-- Revelation value is the sum of the independent signature optima on its
partition blocks.  This is the exact finite ``sum of child maxima`` form used
in the blockwise ZR-T36 criterion. -/
theorem revelationValue_eq_sum_signatureValue_onBlock
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (p : FinPartition Ξ) (μ : FinWeight Ξ) :
    S.revelationValue s p μ =
      ∑ b, S.signatureValue s (μ.onBlock p b) := by
  apply le_antisymm
  · obtain ⟨a, ha⟩ :=
      (S.revelationSystem s p).exists_weightedValue_eq_bestValue μ
    change (S.revelationSystem s p).bestValue μ ≤ _
    rw [← ha, S.revelationWeightedValue_eq_sum_blocks s p μ a]
    exact Finset.sum_le_sum fun b _ =>
      (S.relaxationSystem s).weightedValue_le_bestValue (μ.onBlock p b) (a b)
  · choose a ha using fun b =>
      (S.relaxationSystem s).exists_weightedValue_eq_bestValue
        (μ.onBlock p b)
    change _ ≤ (S.revelationSystem s p).bestValue μ
    calc
      (∑ b, S.signatureValue s (μ.onBlock p b)) =
          ∑ b, (S.relaxationSystem s).weightedValue
            (μ.onBlock p b) (a b) := by
        apply Finset.sum_congr rfl
        intro b _
        exact (ha b).symm
      _ = (S.revelationSystem s p).weightedValue μ a :=
        (S.revelationWeightedValue_eq_sum_blocks s p μ a).symm
      _ ≤ (S.revelationSystem s p).bestValue μ :=
        (S.revelationSystem s p).weightedValue_le_bestValue μ a

/-- ZR-T34, with both monotone paths through the bivariate lattice written
out.  Latent refinement raises the value while signature refinement (from a
finer signature to a coarser one) also raises it. -/
theorem revelationValue_bivariate_chains (S : ResponseSystem Ξ Policy)
    {fineSig coarseSig : PolicySignature Policy}
    (rs : fineSig.Refines coarseSig)
    {finePart coarsePart : FinPartition Ξ}
    (rp : finePart.Refines coarsePart) (μ : FinWeight Ξ) :
    (S.revelationValue fineSig coarsePart μ ≤
          S.revelationValue fineSig finePart μ ∧
        S.revelationValue fineSig finePart μ ≤
          S.revelationValue coarseSig finePart μ) ∧
      (S.revelationValue fineSig coarsePart μ ≤
          S.revelationValue coarseSig coarsePart μ ∧
        S.revelationValue coarseSig coarsePart μ ≤
          S.revelationValue coarseSig finePart μ) := by
  exact
    ⟨⟨S.revelationValue_mono_partition fineSig rp μ,
        S.revelationValue_mono_signature rs finePart μ⟩,
      ⟨S.revelationValue_mono_signature rs coarsePart μ,
        S.revelationValue_mono_partition coarseSig rp μ⟩⟩

/-- A coarse-block selector is blockwise common-optimal when the code chosen
for a coarse block maximizes every positive-mass fine child mapped to that
block.  Zero-mass children are deliberately harmless. -/
def IsBlockwiseCommonOptimizer (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) {fine coarse : FinPartition Ξ}
    (r : fine.Refines coarse) (μ : FinWeight Ξ)
    (select : coarse.Block → s.LiveCode) : Prop :=
  ∀ d, 0 < (μ.onBlock fine d).total →
    (S.relaxationSystem s).weightedValue (μ.onBlock fine d)
        (select (r.project d)) =
      S.signatureValue s (μ.onBlock fine d)

/-- A coarse selector and its lift to a refining partition evaluate to the
same response column on every latent atom. -/
theorem revelationWeightedValue_lift (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) {fine coarse : FinPartition Ξ}
    (r : fine.Refines coarse) (μ : FinWeight Ξ)
    (select : coarse.Block → s.LiveCode) :
    (S.revelationSystem s fine).weightedValue μ
        (fun d => select (r.project d)) =
      (S.revelationSystem s coarse).weightedValue μ select := by
  apply Finset.sum_congr rfl
  intro ξ _
  change μ.mass ξ * S.envelope s (select (r.project (fine.block ξ))) ξ =
    μ.mass ξ * S.envelope s (select (coarse.block ξ)) ξ
  rw [r.commutes ξ]

/-- **ZR-T36, arbitrary coarse-to-fine blockwise form.**  Equality between
the coarse sum of parent maxima and the fine sum of child maxima holds exactly
when every coarse block has one live signature code which maximizes all of its
positive-mass fine children.  Different coarse blocks may use different
codes; zero-mass children impose no condition. -/
theorem revelationValue_eq_iff_exists_blockwiseCommonOptimizer
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    {fine coarse : FinPartition Ξ} (r : fine.Refines coarse)
    (μ : FinWeight Ξ) :
    S.revelationValue s coarse μ = S.revelationValue s fine μ ↔
      ∃ select : coarse.Block → s.LiveCode,
        S.IsBlockwiseCommonOptimizer s r μ select := by
  constructor
  · intro heq
    obtain ⟨select, hselect⟩ :=
      (S.revelationSystem s coarse).exists_weightedValue_eq_bestValue μ
    refine ⟨select, ?_⟩
    intro d _
    apply le_antisymm
      ((S.relaxationSystem s).weightedValue_le_bestValue
        (μ.onBlock fine d) (select (r.project d)))
    apply le_of_not_gt
    intro hstrict
    obtain ⟨δ, hδ⟩ :=
      (S.relaxationSystem s).exists_weightedValue_eq_bestValue
        (μ.onBlock fine d)
    let lifted : fine.Block → s.LiveCode :=
      fun e => select (r.project e)
    let improved : fine.Block → s.LiveCode :=
      fun e => if e = d then δ else lifted e
    have hsum :
        (∑ e, (S.relaxationSystem s).weightedValue
          (μ.onBlock fine e) (lifted e)) <
        ∑ e, (S.relaxationSystem s).weightedValue
          (μ.onBlock fine e) (improved e) := by
      apply Finset.sum_lt_sum
      · intro e _
        by_cases he : e = d
        · subst e
          simpa [lifted, improved, hδ] using le_of_lt hstrict
        · simp [improved, he]
      · refine ⟨d, Finset.mem_univ d, ?_⟩
        simpa [lifted, improved, hδ] using hstrict
    have himprove :
        (S.revelationSystem s fine).weightedValue μ lifted <
          (S.revelationSystem s fine).weightedValue μ improved := by
      rw [S.revelationWeightedValue_eq_sum_blocks s fine μ lifted,
        S.revelationWeightedValue_eq_sum_blocks s fine μ improved]
      exact hsum
    have hlift :
        (S.revelationSystem s fine).weightedValue μ lifted =
          (S.revelationSystem s coarse).weightedValue μ select :=
      S.revelationWeightedValue_lift s r μ select
    have hbound :=
      (S.revelationSystem s fine).weightedValue_le_bestValue μ improved
    change (S.revelationSystem s fine).weightedValue μ improved ≤
      (S.revelationSystem s fine).bestValue μ at hbound
    change (S.revelationSystem s coarse).bestValue μ =
      (S.revelationSystem s fine).bestValue μ at heq
    rw [hlift, hselect, heq] at himprove
    exact not_lt_of_ge hbound himprove
  · rintro ⟨select, hselect⟩
    let lifted : fine.Block → s.LiveCode :=
      fun d => select (r.project d)
    have hliftBest :
        (S.revelationSystem s fine).weightedValue μ lifted =
          S.revelationValue s fine μ := by
      rw [S.revelationWeightedValue_eq_sum_blocks s fine μ lifted,
        S.revelationValue_eq_sum_signatureValue_onBlock s fine μ]
      apply Finset.sum_congr rfl
      intro d _
      by_cases hpos : 0 < (μ.onBlock fine d).total
      · exact hselect d hpos
      · have hzero : (μ.onBlock fine d).total = 0 :=
          le_antisymm (le_of_not_gt hpos) (μ.onBlock fine d).total_nonneg
        rw [(S.relaxationSystem s).weightedValue_eq_zero_of_total_eq_zero
            (μ.onBlock fine d) hzero (lifted d),
          S.signatureValue_eq_zero_of_total_eq_zero s
            (μ.onBlock fine d) hzero]
    apply le_antisymm
    · exact S.revelationValue_mono_partition s r μ
    · calc
        S.revelationValue s fine μ =
            (S.revelationSystem s fine).weightedValue μ lifted :=
          hliftBest.symm
        _ = (S.revelationSystem s coarse).weightedValue μ select :=
          S.revelationWeightedValue_lift s r μ select
        _ ≤ S.revelationValue s coarse μ :=
          (S.revelationSystem s coarse).weightedValue_le_bestValue μ select

#print axioms revelationValue_eq_sum_signatureValue_onBlock
#print axioms revelationValue_bivariate_chains
#print axioms revelationWeightedValue_lift
#print axioms revelationValue_eq_iff_exists_blockwiseCommonOptimizer

end ResponseSystem

end

end Zora
