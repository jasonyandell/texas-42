/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.ResponsePolytope
import Zora.Salvation

/-!
# The Boolean salvation corner

For a Boolean response family, the convex hull of all salvageable incidence
vectors is exactly the nonnegative coordinatewise downward closure of the
response polytope.  All convex hulls and coordinates remain rational.
-/

namespace Zora
namespace BoolResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- The rational incidence vector of a finite atom set. -/
def faceIndicator (T : Finset Ξ) : Ξ → ℚ :=
  fun ξ => if ξ ∈ T then 1 else 0

/-- Incidence vectors of all salvation faces. -/
def salvationGeneratorSet (S : BoolResponseSystem Ξ Policy) : Set (Ξ → ℚ) :=
  {x | ∃ T, S.IsSalvationFace T ∧ x = faceIndicator T}

/-- The rational salvation corner (`01-ZORA-FORMAL-SPEC.md`, §5). -/
def salvationCorner (S : BoolResponseSystem Ξ Policy) : Set (Ξ → ℚ) :=
  convexHull ℚ S.salvationGeneratorSet

/-- The coordinate box below one Boolean response column. -/
def boxBelowResponse (S : BoolResponseSystem Ξ Policy) (ρ : Policy) :
    Set (Ξ → ℚ) :=
  {x | ∀ ξ, 0 ≤ x ξ ∧ x ξ ≤ S.toResponseSystem.response ρ ξ}

/-- The explicitly bounded coordinatewise downward closure of the response
polytope (`01-ZORA-FORMAL-SPEC.md`, §5). -/
def downwardResponsePolytope (S : BoolResponseSystem Ξ Policy) :
    Set (Ξ → ℚ) :=
  {x | (∀ ξ, 0 ≤ x ξ ∧ x ξ ≤ 1) ∧
    ∃ y ∈ S.toResponseSystem.responsePolytope, ∀ ξ, x ξ ≤ y ξ}

omit [Fintype Ξ] [DecidableEq Ξ] [Fintype Policy] [Nonempty Policy] in
/-- Every Boolean response coordinate lies in the rational unit interval. -/
theorem response_mem_Icc (S : BoolResponseSystem Ξ Policy)
    (ρ : Policy) (ξ : Ξ) :
    0 ≤ S.toResponseSystem.response ρ ξ ∧
      S.toResponseSystem.response ρ ξ ≤ 1 := by
  by_cases hs : S.succeeds ρ ξ <;> simp [toResponseSystem, hs]

omit [Fintype Ξ] [DecidableEq Ξ] [Fintype Policy] [Nonempty Policy] in
/-- Every point of a Boolean response polytope lies in the unit cube. -/
theorem responsePolytope_mem_unitCube (S : BoolResponseSystem Ξ Policy)
    {y : Ξ → ℚ} (hy : y ∈ S.toResponseSystem.responsePolytope) :
    ∀ ξ, 0 ≤ y ξ ∧ y ξ ≤ 1 := by
  apply convexHull_min (𝕜 := ℚ) ?_ ?_ hy
  · rintro _ ⟨ρ, rfl⟩ ξ
    exact S.response_mem_Icc ρ ξ
  · intro x hx y hy a b ha hb hab ξ
    constructor
    · exact add_nonneg (mul_nonneg ha (hx ξ).1) (mul_nonneg hb (hy ξ).1)
    · calc
        a * x ξ + b * y ξ ≤ a * 1 + b * 1 :=
          add_le_add (mul_le_mul_of_nonneg_left (hx ξ).2 ha)
            (mul_le_mul_of_nonneg_left (hy ξ).2 hb)
        _ = 1 := by linarith

omit [Fintype Ξ] [DecidableEq Ξ] [Fintype Policy] [Nonempty Policy] in
/-- The bounded downward closure of the Boolean response polytope is convex. -/
theorem convex_downwardResponsePolytope (S : BoolResponseSystem Ξ Policy) :
    Convex ℚ S.downwardResponsePolytope := by
  rintro x ⟨hx, yx, hyx, hxy⟩ y ⟨hy, yy, hyy, hyy'⟩ a b ha hb hab
  refine ⟨?_, ⟨a • yx + b • yy,
    (convex_convexHull ℚ S.toResponseSystem.responseSet) hyx hyy ha hb hab,
    ?_⟩⟩
  · intro ξ
    constructor
    · exact add_nonneg (mul_nonneg ha (hx ξ).1) (mul_nonneg hb (hy ξ).1)
    · calc
        a * x ξ + b * y ξ ≤ a * 1 + b * 1 :=
          add_le_add (mul_le_mul_of_nonneg_left (hx ξ).2 ha)
            (mul_le_mul_of_nonneg_left (hy ξ).2 hb)
        _ = 1 := by linarith
  · intro ξ
    exact add_le_add (mul_le_mul_of_nonneg_left (hxy ξ) ha)
      (mul_le_mul_of_nonneg_left (hyy' ξ) hb)

omit [Fintype Policy] [Nonempty Policy] in
/-- Every salvation generator lies in the bounded downward response hull. -/
theorem salvationGenerator_mem_downwardResponsePolytope
    (S : BoolResponseSystem Ξ Policy) {x : Ξ → ℚ}
    (hx : x ∈ S.salvationGeneratorSet) :
    x ∈ S.downwardResponsePolytope := by
  obtain ⟨T, ⟨ρ, hT⟩, rfl⟩ := hx
  refine ⟨?_, ⟨S.toResponseSystem.response ρ,
    S.toResponseSystem.response_mem_responsePolytope ρ, ?_⟩⟩
  · intro ξ
    simp only [faceIndicator]
    split_ifs <;> simp
  · intro ξ
    by_cases hξ : ξ ∈ T
    · have hs : S.succeeds ρ ξ :=
        (S.mem_successSet_iff ρ ξ).mp (hT hξ)
      simp [faceIndicator, hξ, toResponseSystem, hs]
    · by_cases hs : S.succeeds ρ ξ <;>
        simp [faceIndicator, hξ, toResponseSystem, hs]

omit [Fintype Policy] [Nonempty Policy] in
/-- The salvation corner is contained in the bounded downward response hull. -/
theorem salvationCorner_subset_downwardResponsePolytope
    (S : BoolResponseSystem Ξ Policy) :
    S.salvationCorner ⊆ S.downwardResponsePolytope := by
  exact convexHull_min (fun _ hx =>
      S.salvationGenerator_mem_downwardResponsePolytope hx)
    S.convex_downwardResponsePolytope

omit [Fintype Policy] [Nonempty Policy] in
/-- Every rational point in the coordinate box below a single Boolean policy
column belongs to the salvation corner.  The proof uses the product-of-segments
description of a finite cube, so the boundary values `0` and `1` are included. -/
theorem boxBelowResponse_subset_salvationCorner
    (S : BoolResponseSystem Ξ Policy) (ρ : Policy) :
    S.boxBelowResponse ρ ⊆ S.salvationCorner := by
  intro x hx
  let endpoints : Ξ → Set ℚ :=
    fun ξ => {0, S.toResponseSystem.response ρ ξ}
  have hxHull : x ∈ convexHull ℚ (Set.univ.pi endpoints) := by
    rw [convexHull_pi]
    intro ξ _
    change x ξ ∈ convexHull ℚ {0, S.toResponseSystem.response ρ ξ}
    rw [convexHull_pair, segment_eq_Icc (S.response_mem_Icc ρ ξ).1]
    exact hx ξ
  apply convexHull_min (𝕜 := ℚ) ?_ (convex_convexHull ℚ S.salvationGeneratorSet) hxHull
  intro z hz
  classical
  let T : Finset Ξ := Finset.univ.filter fun ξ => z ξ = 1
  have hface : S.IsSalvationFace T := by
    refine ⟨ρ, ?_⟩
    intro ξ hξ
    have hz1 : z ξ = 1 := (Finset.mem_filter.mp hξ).2
    have hzchoice := hz ξ (Set.mem_univ ξ)
    simp only [endpoints, Set.mem_insert_iff, Set.mem_singleton_iff] at hzchoice
    rcases hzchoice with hz0 | hzresp
    · linarith
    · apply (S.mem_successSet_iff ρ ξ).mpr
      by_contra hfail
      have : S.toResponseSystem.response ρ ξ = 0 := by
        simp [toResponseSystem, hfail]
      linarith
  have hzIndicator : z = faceIndicator T := by
    funext ξ
    by_cases hz1 : z ξ = 1
    · simp [faceIndicator, T, hz1]
    · have hzchoice := hz ξ (Set.mem_univ ξ)
      simp only [endpoints, Set.mem_insert_iff, Set.mem_singleton_iff] at hzchoice
      rcases hzchoice with hz0 | hzresp
      · simp [faceIndicator, T, hz0]
      · by_cases hs : S.succeeds ρ ξ
        · have : z ξ = 1 := by simpa [toResponseSystem, hs] using hzresp
          exact (hz1 this).elim
        · have : z ξ = 0 := by simpa [toResponseSystem, hs] using hzresp
          simp [faceIndicator, T, this]
  apply subset_convexHull ℚ
  exact ⟨T, hface, hzIndicator⟩

omit [Fintype Policy] [Nonempty Policy] in
/-- A coordinatewise thinning of a convex combination of Boolean response
columns remains in the salvation corner. -/
theorem downwardResponsePolytope_subset_salvationCorner
    (S : BoolResponseSystem Ξ Policy) :
    S.downwardResponsePolytope ⊆ S.salvationCorner := by
  rintro x ⟨hx, y, hy, hxy⟩
  obtain ⟨I, instI, w, z, hw0, hw1, hz, hsum⟩ :=
    mem_convexHull_iff_exists_fintype.mp hy
  letI : Fintype I := instI
  let ratio : Ξ → ℚ := fun ξ => if y ξ = 0 then 0 else x ξ / y ξ
  let thinned : I → Ξ → ℚ := fun i ξ => ratio ξ * z i ξ
  have hyrange : ∀ ξ, 0 ≤ y ξ ∧ y ξ ≤ 1 :=
    S.responsePolytope_mem_unitCube hy
  have hratio : ∀ ξ, 0 ≤ ratio ξ ∧ ratio ξ ≤ 1 := by
    intro ξ
    by_cases hy0 : y ξ = 0
    · simp [ratio, hy0]
    · have hypos : 0 < y ξ := lt_of_le_of_ne (hyrange ξ).1 (Ne.symm hy0)
      simp only [ratio, hy0, if_false]
      exact ⟨div_nonneg (hx ξ).1 hypos.le, (div_le_one hypos).mpr (hxy ξ)⟩
  have hthinned : ∀ i, thinned i ∈ S.salvationCorner := by
    intro i
    obtain ⟨ρ, hρ⟩ := hz i
    apply S.boxBelowResponse_subset_salvationCorner ρ
    intro ξ
    change 0 ≤ ratio ξ * z i ξ ∧
      ratio ξ * z i ξ ≤ S.toResponseSystem.response ρ ξ
    have hznonneg : 0 ≤ z i ξ := by
      rw [← hρ]
      exact (S.response_mem_Icc ρ ξ).1
    rw [hρ]
    constructor
    · exact mul_nonneg (hratio ξ).1 hznonneg
    · exact mul_le_of_le_one_left hznonneg (hratio ξ).2
  have hcombination : (∑ i, w i • thinned i) = x := by
    funext ξ
    have hcoord := congrFun hsum ξ
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at hcoord ⊢
    calc
      ∑ i, w i * thinned i ξ =
          ∑ i, ratio ξ * (w i * z i ξ) := by
        apply Finset.sum_congr rfl
        intro i _
        simp [thinned, mul_left_comm]
      _ = ratio ξ * ∑ i, w i * z i ξ := by
        rw [Finset.mul_sum]
      _ = ratio ξ * y ξ := by rw [hcoord]
      _ = x ξ := by
        by_cases hy0 : y ξ = 0
        · have hx0 : x ξ = 0 := le_antisymm (hy0 ▸ hxy ξ) (hx ξ).1
          simp [ratio, hy0, hx0]
        · simp [ratio, hy0]
  rw [← hcombination]
  exact (convex_convexHull ℚ S.salvationGeneratorSet).sum_mem
    (t := Finset.univ) (fun i _ => hw0 i) (by simpa using hw1)
    (fun i _ => hthinned i)

omit [Fintype Policy] [Nonempty Policy] in
/-- **ZR-T23.** For a finite Boolean response system, the rational salvation
corner is exactly the explicitly bounded coordinatewise downward closure of
the rational response polytope (`02-ZORA-THEOREM-LEDGER.md`, ZR-T23; formal
specification theorem target 5.1). -/
theorem salvationCorner_eq_downwardResponsePolytope
    (S : BoolResponseSystem Ξ Policy) :
    S.salvationCorner = S.downwardResponsePolytope :=
  Set.Subset.antisymm S.salvationCorner_subset_downwardResponsePolytope
    S.downwardResponsePolytope_subset_salvationCorner

/-- Every point of the salvation corner has support at most `bestMass` in a
nonnegative weight direction. -/
theorem linearValue_le_bestMass_of_mem_salvationCorner
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) (x : Ξ → ℚ)
    (hx : x ∈ S.salvationCorner) :
    ResponseSystem.linearValue μ x ≤ S.bestMass μ := by
  rw [S.salvationCorner_eq_downwardResponsePolytope] at hx
  obtain ⟨_, y, hy, hxy⟩ := hx
  calc
    ResponseSystem.linearValue μ x ≤ ResponseSystem.linearValue μ y := by
      unfold ResponseSystem.linearValue
      exact Finset.sum_le_sum fun ξ _ =>
        mul_le_mul_of_nonneg_left (hxy ξ) (μ.nonneg ξ)
    _ ≤ S.bestMass μ :=
      S.toResponseSystem.linearValue_le_bestValue_of_mem_responsePolytope μ y hy

/-- A Boolean response column attaining `bestMass` belongs to both the response
polytope and the salvation corner and attains the same functional value. -/
theorem exists_common_support_attainer
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    ∃ ρ, S.toResponseSystem.response ρ ∈ S.toResponseSystem.responsePolytope ∧
      S.toResponseSystem.response ρ ∈ S.salvationCorner ∧
      ResponseSystem.linearValue μ (S.toResponseSystem.response ρ) = S.bestMass μ := by
  obtain ⟨ρ, hmem, hvalue⟩ :=
    S.toResponseSystem.exists_response_mem_responsePolytope_linearValue_eq_bestValue μ
  refine ⟨ρ, hmem, ?_, hvalue⟩
  apply S.boxBelowResponse_subset_salvationCorner ρ
  intro ξ
  exact ⟨(S.response_mem_Icc ρ ξ).1, le_rfl⟩

/-- **ZR-T24.** In every nonnegative rational direction, the response
polytope and salvation corner have identical support: `bestMass` bounds both,
and one original Boolean response column lies in both sets and attains it
(`02-ZORA-THEOREM-LEDGER.md`, ZR-T24; formal specification corollary 5.2). -/
theorem responsePolytope_salvationCorner_support_spec
    (S : BoolResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (∀ x ∈ S.toResponseSystem.responsePolytope,
        ResponseSystem.linearValue μ x ≤ S.bestMass μ) ∧
    (∀ x ∈ S.salvationCorner,
        ResponseSystem.linearValue μ x ≤ S.bestMass μ) ∧
    ∃ ρ, S.toResponseSystem.response ρ ∈ S.toResponseSystem.responsePolytope ∧
      S.toResponseSystem.response ρ ∈ S.salvationCorner ∧
      ResponseSystem.linearValue μ (S.toResponseSystem.response ρ) = S.bestMass μ := by
  exact ⟨fun x hx =>
      S.toResponseSystem.linearValue_le_bestValue_of_mem_responsePolytope μ x hx,
    S.linearValue_le_bestMass_of_mem_salvationCorner μ,
    S.exists_common_support_attainer μ⟩

#print axioms responsePolytope_mem_unitCube
#print axioms convex_downwardResponsePolytope
#print axioms salvationCorner_subset_downwardResponsePolytope
#print axioms boxBelowResponse_subset_salvationCorner
#print axioms downwardResponsePolytope_subset_salvationCorner
#print axioms salvationCorner_eq_downwardResponsePolytope
#print axioms linearValue_le_bestMass_of_mem_salvationCorner
#print axioms exists_common_support_attainer
#print axioms responsePolytope_salvationCorner_support_spec

end BoolResponseSystem
end Zora
