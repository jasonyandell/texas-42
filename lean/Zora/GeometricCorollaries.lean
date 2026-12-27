/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Mathlib.Analysis.Convex.KreinMilman
import Zora.Blocker
import Zora.Grammar
import Zora.SalvationCorner

/-!
# Geometric corollaries for response systems

This file closes the geometric forms of theorem-ledger rows ZR-T10, ZR-T21,
and ZR-T49.  The proofs add no new game assumptions: they package the finite
response, salvation, and grammar results as statements about rational convex
hulls.
-/

namespace Zora

section FiniteHull

variable {ι : Type*} [Fintype ι]

/-- Coordinatewise inclusion of rational vectors into real vectors. -/
private def ratCastVector : (ι → ℚ) →ₗ[ℚ] (ι → ℝ) where
  toFun x i := (x i : ℝ)
  map_add' x y := by
    ext i
    simp
  map_smul' c x := by
    ext i
    change ((c * x i : ℚ) : ℝ) = (c : ℝ) * (x i : ℝ)
    norm_cast

private theorem ratCastVector_injective :
    Function.Injective (ratCastVector (ι := ι)) := by
  intro x y h
  funext i
  have hi := congrFun h i
  change (x i : ℝ) = (y i : ℝ) at hi
  exact_mod_cast hi

private theorem ratCastVector_mem_real_convexHull
    {A : Set (ι → ℚ)} {x : ι → ℚ} (hx : x ∈ convexHull ℚ A) :
    ratCastVector x ∈ convexHull ℝ (ratCastVector '' A) := by
  let B : Set (ι → ℚ) :=
    {y | ratCastVector y ∈ convexHull ℝ (ratCastVector '' A)}
  change x ∈ B
  apply convexHull_min (𝕜 := ℚ) ?_ ?_ hx
  · intro y hy
    exact (subset_convexHull ℝ (ratCastVector '' A))
      (Set.mem_image_of_mem ratCastVector hy)
  · rintro y hy z hz a b ha hb hab
    have hreal := (convex_convexHull ℝ (ratCastVector '' A)) hy hz
      (show 0 ≤ (a : ℝ) by exact_mod_cast ha)
      (show 0 ≤ (b : ℝ) by exact_mod_cast hb)
      (show (a : ℝ) + (b : ℝ) = 1 by exact_mod_cast hab)
    change ratCastVector (a • y + b • z) ∈ convexHull ℝ (ratCastVector '' A)
    have hcast : ratCastVector (a • y + b • z) =
        (a : ℝ) • ratCastVector y + (b : ℝ) • ratCastVector z := by
      ext i
      change (((a * y i + b * z i : ℚ) : ℚ) : ℝ) =
        (a : ℝ) * (y i : ℝ) + (b : ℝ) * (z i : ℝ)
      norm_cast
    rw [hcast]
    exact hreal

private theorem extreme_of_ratCastVector_extreme
    {A : Set (ι → ℚ)} {x : ι → ℚ} (hxA : x ∈ A)
    (hx : ratCastVector x ∈
      (convexHull ℝ (ratCastVector '' A)).extremePoints ℝ) :
    x ∈ (convexHull ℚ A).extremePoints ℚ := by
  refine ⟨(subset_convexHull ℚ A) hxA, ?_⟩
  intro y hy z hz hxyz
  apply ratCastVector_injective
  apply hx.2 (ratCastVector_mem_real_convexHull hy)
    (ratCastVector_mem_real_convexHull hz)
  obtain ⟨a, b, ha, hb, hab, hcomb⟩ := hxyz
  refine ⟨(a : ℝ), (b : ℝ), ?_, ?_, ?_, ?_⟩
  · exact_mod_cast ha
  · exact_mod_cast hb
  · exact_mod_cast hab
  · ext i
    have hi := congrFun hcomb i
    change a * y i + b * z i = x i at hi
    change (a : ℝ) * (y i : ℝ) + (b : ℝ) * (z i : ℝ) = (x i : ℝ)
    exact_mod_cast hi

private theorem finite_convexHull_has_generator_extreme
    {A : Set (ι → ℚ)} (hfinite : A.Finite) (hnonempty : A.Nonempty) :
    ∃ x ∈ A, x ∈ (convexHull ℚ A).extremePoints ℚ := by
  have himageFinite : (ratCastVector '' A).Finite := hfinite.image ratCastVector
  have himageNonempty : (ratCastVector '' A).Nonempty := hnonempty.image ratCastVector
  have hhullNonempty : (convexHull ℝ (ratCastVector '' A)).Nonempty :=
    convexHull_nonempty_iff.mpr himageNonempty
  obtain ⟨y, hy⟩ :=
    (himageFinite.isCompact_convexHull ℝ).extremePoints_nonempty hhullNonempty
  have hyimage : y ∈ ratCastVector '' A := extremePoints_convexHull_subset hy
  obtain ⟨x, hxA, rfl⟩ := hyimage
  exact ⟨x, hxA, extreme_of_ratCastVector_extreme hxA hy⟩

end FiniteHull

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- The original response columns that maximize the selected weight direction. -/
def maximizingResponseSet (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    Set (Ξ → ℚ) :=
  {x | ∃ ρ, x = S.response ρ ∧ S.weightedValue μ ρ = S.bestValue μ}

private theorem maximizingResponseSet_finite
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (S.maximizingResponseSet μ).Finite := by
  apply Set.Finite.subset (Set.finite_range S.response)
  rintro x ⟨ρ, rfl, -⟩
  exact Set.mem_range_self ρ

private theorem maximizingResponseSet_nonempty
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (S.maximizingResponseSet μ).Nonempty := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
  exact ⟨S.response ρ, ρ, rfl, hρ⟩

private theorem exposedMaxFace_eq_convexHull_maximizingResponseSet
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    S.exposedMaxFace μ = convexHull ℚ (S.maximizingResponseSet μ) := by
  apply Set.Subset.antisymm
  · rintro x ⟨hxpoly, hxvalue⟩
    obtain ⟨I, instI, w, z, hw0, hw1, hz, hsum⟩ :=
      mem_convexHull_iff_exists_fintype.mp hxpoly
    letI : Fintype I := instI
    have hzle : ∀ i, linearValue μ (z i) ≤ S.bestValue μ := by
      intro i
      obtain ⟨ρ, hρ⟩ := hz i
      rw [← hρ, linearValue_response]
      exact S.weightedValue_le_bestValue μ ρ
    have hlinear : ∑ i, w i * linearValue μ (z i) = linearValue μ x := by
      rw [← hsum]
      unfold linearValue
      simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul]
      simp_rw [Finset.mul_sum]
      rw [Finset.sum_comm]
      apply Finset.sum_congr rfl
      intro ξ _
      apply Finset.sum_congr rfl
      intro i _
      ring
    have hdeficit : ∑ i, w i * (S.bestValue μ - linearValue μ (z i)) = 0 := by
      simp_rw [mul_sub]
      rw [Finset.sum_sub_distrib, ← Finset.sum_mul, hw1, one_mul,
        hlinear, hxvalue]
      ring
    have htermzero : ∀ i, w i * (S.bestValue μ - linearValue μ (z i)) = 0 := by
      intro i
      apply (Finset.sum_eq_zero_iff_of_nonneg ?_).mp hdeficit i
        (Finset.mem_univ i)
      intro j _
      exact mul_nonneg (hw0 j) (sub_nonneg.mpr (hzle j))
    obtain ⟨m, hm⟩ := S.maximizingResponseSet_nonempty μ
    let z' : I → Ξ → ℚ := fun i => if w i = 0 then m else z i
    have hz'M : ∀ i, z' i ∈ S.maximizingResponseSet μ := by
      intro i
      by_cases hwi : w i = 0
      · simpa [z', hwi] using hm
      · have hvaluei : linearValue μ (z i) = S.bestValue μ := by
          have := htermzero i
          rcases mul_eq_zero.mp this with hwzero | hzero
          · exact (hwi hwzero).elim
          · linarith
        obtain ⟨ρ, hρ⟩ := hz i
        have hzi : z i ∈ S.maximizingResponseSet μ := by
          refine ⟨ρ, hρ.symm, ?_⟩
          simpa [← hρ, linearValue_response] using hvaluei
        simpa [z', hwi] using hzi
    have hsum' : ∑ i, w i • z' i = x := by
      rw [← hsum]
      apply Finset.sum_congr rfl
      intro i _
      by_cases hwi : w i = 0
      · simp [z', hwi]
      · simp [z', hwi]
    exact mem_convexHull_iff_exists_fintype.mpr
      ⟨I, inferInstance, w, z', hw0, hw1, hz'M, hsum'⟩
  · apply convexHull_min
    · rintro x ⟨ρ, rfl, hρ⟩
      exact ⟨S.response_mem_responsePolytope ρ, hρ⟩
    · exact S.convex_exposedMaxFace μ

/-- **ZR-T10 (vertex form).** For every rational weight direction, an
original deterministic response column is an extreme point of the maximizing
exposed face.  This is the precise Mathlib extreme-point formulation of the
ledger's exposed-vertex claim; it asserts existence, not that every maximizing
column is a vertex (`02-ZORA-THEOREM-LEDGER.md`, ZR-T10).
-/
theorem exists_originalColumn_extremePoint_exposedMaxFace
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ ρ, S.response ρ ∈ (S.exposedMaxFace μ).extremePoints ℚ := by
  obtain ⟨x, hxmax, hxextreme⟩ := finite_convexHull_has_generator_extreme
    (S.maximizingResponseSet_finite μ) (S.maximizingResponseSet_nonempty μ)
  obtain ⟨ρ, rfl, -⟩ := hxmax
  refine ⟨ρ, ?_⟩
  rwa [S.exposedMaxFace_eq_convexHull_maximizingResponseSet μ]

end ResponseSystem

namespace BoolResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- **ZR-T21 (salvation-corner form).** Every minimal conflict gives a valid
linear inequality on every point of the rational salvation corner, not only
on deterministic face indicators (`02-ZORA-THEOREM-LEDGER.md`, ZR-T21).
-/
theorem sum_le_card_sub_one_of_mem_salvationCorner
    (S : BoolResponseSystem Ξ Policy) {C : Finset Ξ}
    (hC : S.IsConflict C) {x : Ξ → ℚ} (hx : x ∈ S.salvationCorner) :
    (∑ ξ ∈ C, x ξ) ≤ (C.card : ℚ) - 1 := by
  let H : Set (Ξ → ℚ) := {y | (∑ ξ ∈ C, y ξ) ≤ (C.card : ℚ) - 1}
  change x ∈ H
  apply convexHull_min (𝕜 := ℚ) ?_ ?_ hx
  · rintro y ⟨T, hT, rfl⟩
    have hnot : ¬C ⊆ T := by
      intro hCT
      exact hC.1 (S.isSalvationFace_mono hT hCT)
    have hproper : C ∩ T ⊂ C := by
      apply Finset.ssubset_iff_subset_ne.mpr
      refine ⟨Finset.inter_subset_left, ?_⟩
      intro heq
      apply hnot
      intro ξ hξC
      have : ξ ∈ C ∩ T := heq.symm ▸ hξC
      exact (Finset.mem_inter.mp this).2
    have hcard := Finset.card_lt_card hproper
    have hcardQ : ((C ∩ T).card : ℚ) < C.card := by
      exact_mod_cast hcard
    have hsum : (∑ ξ ∈ C, faceIndicator T ξ) =
        ((C ∩ T).card : ℚ) := by
      simp [faceIndicator]
    change (∑ ξ ∈ C, faceIndicator T ξ) ≤ (C.card : ℚ) - 1
    rw [hsum]
    have hCpos : 1 ≤ C.card := by omega
    rw [← Nat.cast_one, ← Nat.cast_sub hCpos]
    exact_mod_cast (show (C ∩ T).card ≤ C.card - 1 by omega)
  · rintro y hy z hz a b ha hb hab
    change (∑ ξ ∈ C, y ξ) ≤ (C.card : ℚ) - 1 at hy
    change (∑ ξ ∈ C, z ξ) ≤ (C.card : ℚ) - 1 at hz
    change (∑ ξ ∈ C, (a • y + b • z) ξ) ≤ (C.card : ℚ) - 1
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul,
      Finset.sum_add_distrib, ← Finset.mul_sum]
    calc
      a * ∑ ξ ∈ C, y ξ + b * ∑ ξ ∈ C, z ξ ≤
          a * ((C.card : ℚ) - 1) + b * ((C.card : ℚ) - 1) :=
        add_le_add (mul_le_mul_of_nonneg_left hy ha)
          (mul_le_mul_of_nonneg_left hz hb)
      _ = (C.card : ℚ) - 1 := by rw [← add_mul, hab, one_mul]

end BoolResponseSystem

namespace ResponseTree

variable {Ξ Action : Type*} [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Action] [DecidableEq Action] [Nonempty Action]

/-- **ZR-T49 (polytope form).** The rational response polytope generated by a
nonempty focal action grammar is contained in the full focal response
polytope (`02-ZORA-THEOREM-LEDGER.md`, ZR-T49).
-/
theorem grammar_responsePolytope_subset (live : Finset Ξ)
    (Policy : Action → Type*)
    (child : (a : Action) → ResponseSystem Ξ (Policy a))
    (G : FocalGrammar Action) :
    (grammarSystem live Policy child G).responsePolytope ⊆
      (focalSystem live Policy child).responsePolytope := by
  exact convexHull_mono (grammar_response_range_subset live Policy child G)

end ResponseTree

#print axioms ResponseSystem.exists_originalColumn_extremePoint_exposedMaxFace
#print axioms BoolResponseSystem.sum_le_card_sub_one_of_mem_salvationCorner
#print axioms ResponseTree.grammar_responsePolytope_subset

end Zora
