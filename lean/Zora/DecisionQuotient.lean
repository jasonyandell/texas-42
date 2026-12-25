import Zora.NormalFan

/-!
# Response-difference decision quotient

This file works first with arbitrary rational coordinate vectors.  The
orthogonality theorem is linear algebra and does not require nonnegativity.
Only the final argmax theorem specializes both vectors to valid `FinWeight`s.

The decision subspace is the span of every pairwise response difference.  It
is proved equal to the span of differences from one base policy, excluding the
zero base difference, which gives the exact elementary `|Policy| - 1` bound.
-/

namespace Zora
namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-! ## Raw rational comparison geometry -/

/-- Finite rational dot product on latent-coordinate vectors
(`Zora` formal specification v0.1, §22). -/
def dot (left right : Ξ → ℚ) : ℚ :=
  ∑ ξ, left ξ * right ξ

/-- The linear value of a policy under an arbitrary rational coordinate
vector.  Unlike `weightedValue`, the vector need not be nonnegative. -/
def rawWeightedValue (S : ResponseSystem Ξ Policy) (weight : Ξ → ℚ)
    (ρ : Policy) : ℚ :=
  dot weight (S.response ρ)

/-- The response chord from `σ` to `ρ`
(`Zora` formal specification v0.1, §22). -/
def responseDiff (S : ResponseSystem Ξ Policy) (ρ σ : Policy) : Ξ → ℚ :=
  fun ξ => S.response ρ ξ - S.response σ ξ

/-- The signed pairwise policy-value gap under a raw rational vector. -/
def rawPairwiseGap (S : ResponseSystem Ξ Policy) (weight : Ξ → ℚ)
    (ρ σ : Policy) : ℚ :=
  S.rawWeightedValue weight ρ - S.rawWeightedValue weight σ

/-- A raw rational direction is decision-null when it is orthogonal to every
pairwise response difference (`Zora` formal specification v0.1, §22). -/
def DecisionNull (S : ResponseSystem Ξ Policy) (delta : Ξ → ℚ) : Prop :=
  ∀ ρ σ, dot delta (S.responseDiff ρ σ) = 0

omit [DecidableEq Ξ] in
/-- Dot product is additive in its left coordinate. -/
theorem dot_add_left (left₁ left₂ right : Ξ → ℚ) :
    dot (fun ξ => left₁ ξ + left₂ ξ) right =
      dot left₁ right + dot left₂ right := by
  simp [dot, add_mul, Finset.sum_add_distrib]

omit [DecidableEq Ξ] in
/-- Dot product commutes with subtraction in its left coordinate. -/
theorem dot_sub_left (left₁ left₂ right : Ξ → ℚ) :
    dot (fun ξ => left₁ ξ - left₂ ξ) right =
      dot left₁ right - dot left₂ right := by
  simp [dot, sub_mul, Finset.sum_sub_distrib]

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- A pairwise value gap is the dot product with the corresponding response
difference. -/
theorem rawPairwiseGap_eq_dot_responseDiff
    (S : ResponseSystem Ξ Policy) (weight : Ξ → ℚ) (ρ σ : Policy) :
    S.rawPairwiseGap weight ρ σ = dot weight (S.responseDiff ρ σ) := by
  simp [rawPairwiseGap, rawWeightedValue, dot, responseDiff, mul_sub,
    Finset.sum_sub_distrib]

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- A valid finite weight has the same policy value through the raw-vector
interface. -/
@[simp]
theorem rawWeightedValue_mass (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) :
    S.rawWeightedValue μ.mass ρ = S.weightedValue μ ρ :=
  rfl

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- **ZR-T53 (raw comparison form).** If the difference between two arbitrary
rational vectors is orthogonal to every policy chord, every pairwise policy
gap is unchanged (`02-ZORA-THEOREM-LEDGER.md`, ZR-T53; formal specification
theorem target 22.1).
-/
theorem rawPairwiseGap_eq_of_decisionNull_sub
    (S : ResponseSystem Ξ Policy) (left right : Ξ → ℚ)
    (hnull : S.DecisionNull (fun ξ => left ξ - right ξ))
    (ρ σ : Policy) :
    S.rawPairwiseGap left ρ σ = S.rawPairwiseGap right ρ σ := by
  rw [S.rawPairwiseGap_eq_dot_responseDiff,
    S.rawPairwiseGap_eq_dot_responseDiff]
  have h := hnull ρ σ
  rw [dot_sub_left] at h
  exact sub_eq_zero.mp h

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- Decision-null displacement preserves each raw pairwise weak comparison. -/
theorem rawComparison_iff_of_decisionNull_sub
    (S : ResponseSystem Ξ Policy) (left right : Ξ → ℚ)
    (hnull : S.DecisionNull (fun ξ => left ξ - right ξ))
    (ρ σ : Policy) :
    S.rawWeightedValue left ρ ≤ S.rawWeightedValue left σ ↔
      S.rawWeightedValue right ρ ≤ S.rawWeightedValue right σ := by
  have hgap := S.rawPairwiseGap_eq_of_decisionNull_sub left right hnull ρ σ
  unfold rawPairwiseGap at hgap
  constructor <;> intro h <;> linarith

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- Decision-null displacement between two valid nonnegative weights preserves
every pairwise weak comparison. -/
theorem weightedComparison_iff_of_decisionNull_sub
    (S : ResponseSystem Ξ Policy) (μ ν : FinWeight Ξ)
    (hnull : S.DecisionNull (fun ξ => μ.mass ξ - ν.mass ξ))
    (ρ σ : Policy) :
    S.weightedValue μ ρ ≤ S.weightedValue μ σ ↔
      S.weightedValue ν ρ ≤ S.weightedValue ν σ := by
  simpa only [rawWeightedValue_mass] using
    S.rawComparison_iff_of_decisionNull_sub μ.mass ν.mass hnull ρ σ

omit [DecidableEq Ξ] [DecidableEq Policy] in
/-- **ZR-T53 (argmax form).** Two valid nonnegative weights whose difference
is response-null have exactly the same complete argmax set, including all
ties (`02-ZORA-THEOREM-LEDGER.md`, ZR-T53; formal specification theorem target
22.1).
-/
theorem argmax_eq_of_decisionNull_sub
    (S : ResponseSystem Ξ Policy) (μ ν : FinWeight Ξ)
    (hnull : S.DecisionNull (fun ξ => μ.mass ξ - ν.mass ξ)) :
    S.argmax μ = S.argmax ν := by
  unfold argmax
  apply Finset.filter_congr
  intro ρ _
  constructor
  · intro hρ
    have hoptμ : S.OptimalAt μ ρ := by
      intro σ
      rw [hρ]
      exact S.weightedValue_le_bestValue μ σ
    have hoptν : S.OptimalAt ν ρ := by
      intro σ
      exact (S.weightedComparison_iff_of_decisionNull_sub μ ν hnull σ ρ).mp
        (hoptμ σ)
    apply le_antisymm
    · exact S.weightedValue_le_bestValue ν ρ
    · obtain ⟨σ, hσ⟩ := S.exists_weightedValue_eq_bestValue ν
      rw [← hσ]
      exact hoptν σ
  · intro hρ
    have hoptν : S.OptimalAt ν ρ := by
      intro σ
      rw [hρ]
      exact S.weightedValue_le_bestValue ν σ
    have hoptμ : S.OptimalAt μ ρ := by
      intro σ
      exact (S.weightedComparison_iff_of_decisionNull_sub μ ν hnull σ ρ).mpr
        (hoptν σ)
    apply le_antisymm
    · exact S.weightedValue_le_bestValue μ ρ
    · obtain ⟨σ, hσ⟩ := S.exists_weightedValue_eq_bestValue μ
      rw [← hσ]
      exact hoptμ σ

/-! ## The exact response-difference span and its dimension -/

omit [Fintype Ξ] [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy]
  [Nonempty Policy] in
/-- A policy's response difference from itself is the zero vector. -/
theorem responseDiff_self (S : ResponseSystem Ξ Policy) (ρ : Policy) :
    S.responseDiff ρ ρ = 0 := by
  funext ξ
  simp [responseDiff]

/-- The set of all pairwise response differences
(`Zora` formal specification v0.1, §22). -/
def responseDifferenceSet (S : ResponseSystem Ξ Policy) : Set (Ξ → ℚ) :=
  Set.range fun pair : Policy × Policy => S.responseDiff pair.1 pair.2

/-- The exact rational span of all pairwise response differences
(`Zora` formal specification v0.1, §22). -/
noncomputable def responseDifferenceSpan
    (S : ResponseSystem Ξ Policy) : Submodule ℚ (Ξ → ℚ) :=
  Submodule.span ℚ S.responseDifferenceSet

/-- The finite nonzero anchored generating family obtained from one base
policy.  Removing `base` removes the identically zero anchored chord. -/
def anchoredDifferences (S : ResponseSystem Ξ Policy) (base : Policy) :
    Finset (Ξ → ℚ) :=
  (Finset.univ.erase base).image fun ρ => S.responseDiff ρ base

/-- The span of the finite anchored generating family. -/
noncomputable def anchoredDifferenceSpan
    (S : ResponseSystem Ξ Policy) (base : Policy) : Submodule ℚ (Ξ → ℚ) :=
  Submodule.span ℚ (S.anchoredDifferences base : Set (Ξ → ℚ))

omit [Fintype Ξ] [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy]
  [Nonempty Policy] in
/-- A pairwise difference is the difference of two chords anchored at any
common base policy. -/
theorem responseDiff_eq_sub_anchored (S : ResponseSystem Ξ Policy)
    (ρ σ base : Policy) :
    S.responseDiff ρ σ = S.responseDiff ρ base - S.responseDiff σ base := by
  funext ξ
  simp [responseDiff]

omit [DecidableEq Ξ] [Nonempty Policy] in
/-- The all-pairs decision subspace equals the span of the finite anchored
family with its zero base chord removed. -/
theorem responseDifferenceSpan_eq_anchoredDifferenceSpan
    (S : ResponseSystem Ξ Policy) (base : Policy) :
    S.responseDifferenceSpan = S.anchoredDifferenceSpan base := by
  apply le_antisymm
  · apply Submodule.span_le.mpr
    intro difference hdifference
    rcases hdifference with ⟨pair, rfl⟩
    change S.responseDiff pair.1 pair.2 ∈ S.anchoredDifferenceSpan base
    rw [S.responseDiff_eq_sub_anchored pair.1 pair.2 base]
    apply Submodule.sub_mem
    · by_cases hρ : pair.1 = base
      · rw [hρ, S.responseDiff_self base]
        exact Submodule.zero_mem _
      · apply Submodule.subset_span
        exact Finset.mem_coe.mpr <| Finset.mem_image.mpr
          ⟨pair.1, Finset.mem_erase.mpr ⟨hρ, Finset.mem_univ _⟩, rfl⟩
    · by_cases hσ : pair.2 = base
      · rw [hσ, S.responseDiff_self base]
        exact Submodule.zero_mem _
      · apply Submodule.subset_span
        exact Finset.mem_coe.mpr <| Finset.mem_image.mpr
          ⟨pair.2, Finset.mem_erase.mpr ⟨hσ, Finset.mem_univ _⟩, rfl⟩
  · apply Submodule.span_le.mpr
    intro difference hdifference
    rw [Finset.mem_coe] at hdifference
    rcases Finset.mem_image.mp hdifference with ⟨ρ, hρ, rfl⟩
    apply Submodule.subset_span
    exact ⟨(ρ, base), rfl⟩

omit [DecidableEq Ξ] [Fintype Policy] [DecidableEq Policy] [Nonempty Policy] in
/-- The exact response-difference span cannot exceed the ambient latent-vector
dimension. -/
theorem responseDifferenceSpan_finrank_le_card_latent
    (S : ResponseSystem Ξ Policy) :
    Module.finrank ℚ S.responseDifferenceSpan ≤ Fintype.card Ξ := by
  calc
    Module.finrank ℚ S.responseDifferenceSpan ≤
        Module.finrank ℚ (Ξ → ℚ) := Submodule.finrank_le _
    _ = Fintype.card Ξ := Module.finrank_pi ℚ

omit [DecidableEq Ξ] [Nonempty Policy] in
/-- The exact response-difference span cannot exceed one fewer than the number
of policies: anchored differences from one base policy generate it. -/
theorem responseDifferenceSpan_finrank_le_card_policy_sub_one
    (S : ResponseSystem Ξ Policy) (base : Policy) :
    Module.finrank ℚ S.responseDifferenceSpan ≤ Fintype.card Policy - 1 := by
  rw [S.responseDifferenceSpan_eq_anchoredDifferenceSpan base]
  calc
    Module.finrank ℚ (S.anchoredDifferenceSpan base) ≤
        (S.anchoredDifferences base).card := by
      exact finrank_span_finset_le_card (R := ℚ) (S.anchoredDifferences base)
    _ ≤ (Finset.univ.erase base).card := Finset.card_image_le
    _ = Fintype.card Policy - 1 := by simp

omit [DecidableEq Ξ] in
/-- **ZR-T54.** The decision dimension—the finrank of the full pairwise
response-difference span—is at most both the latent dimension and one fewer
than the number of policies
(`02-ZORA-THEOREM-LEDGER.md`, ZR-T54; formal specification theorem target
22.2).
-/
theorem responseDifferenceSpan_finrank_le_min
    (S : ResponseSystem Ξ Policy) :
    Module.finrank ℚ S.responseDifferenceSpan ≤
      min (Fintype.card Ξ) (Fintype.card Policy - 1) := by
  apply le_min
  · exact S.responseDifferenceSpan_finrank_le_card_latent
  · let base : Policy := Classical.choice (inferInstance : Nonempty Policy)
    exact S.responseDifferenceSpan_finrank_le_card_policy_sub_one base

#print axioms dot_add_left
#print axioms dot_sub_left
#print axioms rawPairwiseGap_eq_dot_responseDiff
#print axioms rawWeightedValue_mass
#print axioms rawPairwiseGap_eq_of_decisionNull_sub
#print axioms rawComparison_iff_of_decisionNull_sub
#print axioms weightedComparison_iff_of_decisionNull_sub
#print axioms argmax_eq_of_decisionNull_sub
#print axioms responseDiff_self
#print axioms responseDiff_eq_sub_anchored
#print axioms responseDifferenceSpan_eq_anchoredDifferenceSpan
#print axioms responseDifferenceSpan_finrank_le_card_latent
#print axioms responseDifferenceSpan_finrank_le_card_policy_sub_one
#print axioms responseDifferenceSpan_finrank_le_min

end ResponseSystem
end Zora
