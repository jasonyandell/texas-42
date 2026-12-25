import Zora.FiniteResponse

/-!
# Boolean policy chords and pivotal mass

This file formalizes the game-independent pairwise policy geometry from
`01-ZORA-FORMAL-SPEC.md`, section 23, and theorem-ledger rows ZR-T55--T56.
-/

namespace Zora

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- A response system is Boolean-valued when every policy response is exactly
zero or one (`01-ZORA-FORMAL-SPEC.md`, Part II). -/
def IsBoolean (S : ResponseSystem Ξ Policy) : Prop :=
  ∀ ρ ξ, S.response ρ ξ = 0 ∨ S.response ρ ξ = 1

/-- The policy chord `v_ρ - v_σ` from `01-ZORA-FORMAL-SPEC.md`, section 23. -/
def policyChord (S : ResponseSystem Ξ Policy) (ρ σ : Policy) (ξ : Ξ) : ℚ :=
  S.response ρ ξ - S.response σ ξ

/-- A Boolean policy chord has coordinates only in `{-1, 0, 1}`. -/
theorem policyChord_eq_neg_one_or_zero_or_one (S : ResponseSystem Ξ Policy)
    (hS : S.IsBoolean) (ρ σ : Policy) (ξ : Ξ) :
    S.policyChord ρ σ ξ = -1 ∨
      S.policyChord ρ σ ξ = 0 ∨ S.policyChord ρ σ ξ = 1 := by
  rcases hS ρ ξ with hρ | hρ <;>
    rcases hS σ ξ with hσ | hσ <;>
    simp [policyChord, hρ, hσ]

/-- Positive pivotal mass `B`: the weight of atoms on which `ρ` succeeds and
`σ` fails (`01-ZORA-FORMAL-SPEC.md`, section 23; ZR-T55). -/
def positivePivotalMass (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ σ : Policy) : ℚ :=
  ∑ ξ, if S.policyChord ρ σ ξ = 1 then μ.mass ξ else 0

/-- Negative pivotal mass `H`: the weight of atoms on which `ρ` fails and
`σ` succeeds (`01-ZORA-FORMAL-SPEC.md`, section 23; ZR-T55). -/
def negativePivotalMass (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ σ : Policy) : ℚ :=
  ∑ ξ, if S.policyChord ρ σ ξ = -1 then μ.mass ξ else 0

/-- Signed pairwise policy gap, expressed as the weighted dot product with the
policy chord (`01-ZORA-FORMAL-SPEC.md`, section 23; ZR-T55). -/
def signedGap (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ σ : Policy) : ℚ :=
  ∑ ξ, μ.mass ξ * S.policyChord ρ σ ξ

/-- Total pivotal mass `q = B + H` (`01-ZORA-FORMAL-SPEC.md`, section 23;
ZR-T55). -/
def totalPivotalMass (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ σ : Policy) : ℚ :=
  S.positivePivotalMass μ ρ σ + S.negativePivotalMass μ ρ σ

/-- The signed chord dot product is the difference of the two policy values. -/
theorem signedGap_eq_weightedValue_sub (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ σ : Policy) :
    S.signedGap μ ρ σ = S.weightedValue μ ρ - S.weightedValue μ σ := by
  simp [signedGap, policyChord, weightedValue, mul_sub, Finset.sum_sub_distrib]

/-- **ZR-T55 (signed identity).** For Boolean responses, the signed policy gap
is positive pivotal mass minus negative pivotal mass: `g = B - H`. -/
theorem signedGap_eq_positive_sub_negative (S : ResponseSystem Ξ Policy)
    (hS : S.IsBoolean) (μ : FinWeight Ξ) (ρ σ : Policy) :
    S.signedGap μ ρ σ =
      S.positivePivotalMass μ ρ σ - S.negativePivotalMass μ ρ σ := by
  rw [signedGap, positivePivotalMass, negativePivotalMass,
    ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro ξ _
  rcases hS ρ ξ with hρ | hρ <;>
    rcases hS σ ξ with hσ | hσ <;>
    norm_num [policyChord, hρ, hσ]

/-- **ZR-T55 (absolute identity).** For Boolean responses, total pivotal mass
is the weighted dot product with the coordinatewise absolute policy chord:
`q = ⟨μ, |v_ρ - v_σ|⟩ = B + H`. -/
theorem totalPivotalMass_eq_sum_abs_policyChord (S : ResponseSystem Ξ Policy)
    (hS : S.IsBoolean) (μ : FinWeight Ξ) (ρ σ : Policy) :
    S.totalPivotalMass μ ρ σ =
      ∑ ξ, μ.mass ξ * |S.policyChord ρ σ ξ| := by
  rw [totalPivotalMass, positivePivotalMass, negativePivotalMass,
    ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro ξ _
  rcases hS ρ ξ with hρ | hρ <;>
    rcases hS σ ξ with hσ | hσ <;>
    norm_num [policyChord, hρ, hσ]

/-- Positive pivotal mass is nonnegative. -/
theorem positivePivotalMass_nonneg (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ σ : Policy) :
    0 ≤ S.positivePivotalMass μ ρ σ := by
  apply Finset.sum_nonneg
  intro ξ _
  split <;> simp [μ.nonneg]

/-- Negative pivotal mass is nonnegative. -/
theorem negativePivotalMass_nonneg (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ σ : Policy) :
    0 ≤ S.negativePivotalMass μ ρ σ := by
  apply Finset.sum_nonneg
  intro ξ _
  split <;> simp [μ.nonneg]

/-- Total pivotal mass is nonnegative. -/
theorem totalPivotalMass_nonneg (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ σ : Policy) :
    0 ≤ S.totalPivotalMass μ ρ σ :=
  add_nonneg (S.positivePivotalMass_nonneg μ ρ σ)
    (S.negativePivotalMass_nonneg μ ρ σ)

/-- **ZR-T56.** Two policies tie exactly on the hyperplane orthogonal to their
policy chord.  No Boolean hypothesis is needed for this linear identity. -/
theorem pairwise_tie_iff_signedGap_eq_zero (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ σ : Policy) :
    S.weightedValue μ ρ = S.weightedValue μ σ ↔
      S.signedGap μ ρ σ = 0 := by
  rw [S.signedGap_eq_weightedValue_sub μ ρ σ, sub_eq_zero]

#print axioms policyChord_eq_neg_one_or_zero_or_one
#print axioms signedGap_eq_weightedValue_sub
#print axioms signedGap_eq_positive_sub_negative
#print axioms totalPivotalMass_eq_sum_abs_policyChord
#print axioms positivePivotalMass_nonneg
#print axioms negativePivotalMass_nonneg
#print axioms totalPivotalMass_nonneg
#print axioms pairwise_tie_iff_signedGap_eq_zero

end ResponseSystem

end Zora
