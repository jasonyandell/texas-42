/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Mathlib

/-!
# Zora finite weighted response algebra

This file formalizes the game-independent finite algebra in tranche Z0 of
`02-ZORA-THEOREM-LEDGER.md`.  Weights are exact nonnegative rationals and are
not required to be normalized.  In particular, scaling is an explicit
operation carrying a proof that the scalar is nonnegative; there is no
misleading unrestricted rational scalar action on `FinWeight`.
-/

namespace Zora

/-- An exact finite weight vector with nonnegative rational coordinates
(`03-ZORA-LEAN-PLAN.md`, section 3).  Normalization is a derived predicate. -/
structure FinWeight (Ξ : Type*) where
  mass : Ξ → ℚ
  nonneg : ∀ ξ, 0 ≤ mass ξ

namespace FinWeight

variable {Ξ : Type*}

/-- Total (not necessarily unit) mass of a finite weight vector
(`03-ZORA-LEAN-PLAN.md`, section 3). -/
def total [Fintype Ξ] (μ : FinWeight Ξ) : ℚ :=
  ∑ ξ, μ.mass ξ

/-- The optional normalization predicate from
`03-ZORA-LEAN-PLAN.md`, section 3. -/
def IsProb [Fintype Ξ] (μ : FinWeight Ξ) : Prop :=
  μ.total = 1

/-- Coordinatewise addition of nonnegative finite weights. -/
protected def add (μ ν : FinWeight Ξ) : FinWeight Ξ where
  mass ξ := μ.mass ξ + ν.mass ξ
  nonneg ξ := add_nonneg (μ.nonneg ξ) (ν.nonneg ξ)

instance : Add (FinWeight Ξ) := ⟨FinWeight.add⟩

@[simp]
theorem add_mass (μ ν : FinWeight Ξ) (ξ : Ξ) :
    (μ + ν).mass ξ = μ.mass ξ + ν.mass ξ :=
  rfl

@[simp]
theorem total_add [Fintype Ξ] (μ ν : FinWeight Ξ) :
    (μ + ν).total = μ.total + ν.total := by
  simp [total, Finset.sum_add_distrib]

/-- Safe scaling of a finite weight.  The nonnegativity witness is explicit,
as required by the Z0 scalar ruling in `03-ZORA-LEAN-PLAN.md`, section 3. -/
def scale (μ : FinWeight Ξ) (c : ℚ) (hc : 0 ≤ c) : FinWeight Ξ where
  mass ξ := c * μ.mass ξ
  nonneg ξ := mul_nonneg hc (μ.nonneg ξ)

@[simp]
theorem scale_mass (μ : FinWeight Ξ) (c : ℚ) (hc : 0 ≤ c) (ξ : Ξ) :
    (μ.scale c hc).mass ξ = c * μ.mass ξ :=
  rfl

@[simp]
theorem total_scale [Fintype Ξ] (μ : FinWeight Ξ) (c : ℚ) (hc : 0 ≤ c) :
    (μ.scale c hc).total = c * μ.total := by
  simp [total, scale, Finset.mul_sum]

/-- The exact rational convex combination of two nonnegative weights. -/
def mix (μ ν : FinWeight Ξ) (t : ℚ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    FinWeight Ξ :=
  μ.scale t ht0 + ν.scale (1 - t) (sub_nonneg.mpr ht1)

@[simp]
theorem mix_mass (μ ν : FinWeight Ξ) (t : ℚ) (ht0 : 0 ≤ t)
    (ht1 : t ≤ 1) (ξ : Ξ) :
    (μ.mix ν t ht0 ht1).mass ξ =
      t * μ.mass ξ + (1 - t) * ν.mass ξ :=
  rfl

/-- Convex combinations preserve normalization. -/
theorem isProb_mix [Fintype Ξ] {μ ν : FinWeight Ξ} {t : ℚ}
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1) (hμ : μ.IsProb) (hν : ν.IsProb) :
    (μ.mix ν t ht0 ht1).IsProb := by
  unfold IsProb at hμ hν ⊢
  simp [mix, hμ, hν]

end FinWeight

/-- A finite family of rational response columns
(`03-ZORA-LEAN-PLAN.md`, section 4). -/
structure ResponseSystem (Ξ Policy : Type*) where
  response : Policy → Ξ → ℚ

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ]
variable [Fintype Policy] [Nonempty Policy]

/-- Weighted value of one response column
(`03-ZORA-LEAN-PLAN.md`, section 4). -/
def weightedValue (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) (ρ : Policy) : ℚ :=
  ∑ ξ, μ.mass ξ * S.response ρ ξ

/-- The finite set of attainable weighted policy values. -/
def valueSet (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) : Finset ℚ :=
  Finset.univ.image (S.weightedValue μ)

/-- The attainable-value set is nonempty when the policy type is inhabited. -/
theorem valueSet_nonempty (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (S.valueSet μ).Nonempty :=
  Finset.univ_nonempty.image _

/-- Exact best response value: the maximum of the finite attainable-value set
(`03-ZORA-LEAN-PLAN.md`, section 4). -/
def bestValue (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) : ℚ :=
  (S.valueSet μ).max' (S.valueSet_nonempty μ)

/-- The finite set of policies attaining the exact best response value. -/
def argmax (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) : Finset Policy :=
  Finset.univ.filter fun ρ => S.weightedValue μ ρ = S.bestValue μ

/-- Every policy value is bounded by the finite maximum. -/
theorem weightedValue_le_bestValue (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (ρ : Policy) :
    S.weightedValue μ ρ ≤ S.bestValue μ := by
  unfold bestValue
  apply Finset.le_max'
  exact Finset.mem_image.mpr ⟨ρ, Finset.mem_univ ρ, rfl⟩

/-- ZR-T01 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): a finite nonempty
policy class has a policy attaining `weightedValue`'s maximum. -/
theorem exists_weightedValue_eq_bestValue (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    ∃ ρ, S.weightedValue μ ρ = S.bestValue μ := by
  have hm := Finset.max'_mem (S.valueSet μ) (S.valueSet_nonempty μ)
  rcases Finset.mem_image.mp hm with ⟨ρ, -, hρ⟩
  exact ⟨ρ, by simpa [bestValue] using hρ⟩

/-- ZR-T02 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): stable theorem-facing
normal form saying that `bestValue` is precisely the attained policy maximum. -/
theorem bestValue_spec (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (∀ ρ, S.weightedValue μ ρ ≤ S.bestValue μ) ∧
      ∃ ρ, S.weightedValue μ ρ = S.bestValue μ :=
  ⟨S.weightedValue_le_bestValue μ, S.exists_weightedValue_eq_bestValue μ⟩

/-- Membership in `argmax` is exactly attainment of `bestValue`. -/
@[simp]
theorem mem_argmax_iff (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (ρ : Policy) :
    ρ ∈ S.argmax μ ↔ S.weightedValue μ ρ = S.bestValue μ := by
  simp [argmax]

/-- The exact argmax set is nonempty. -/
theorem argmax_nonempty (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    (S.argmax μ).Nonempty := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
  exact ⟨ρ, (S.mem_argmax_iff μ ρ).mpr hρ⟩

omit [Fintype Policy] [Nonempty Policy] in
/-- Pointwise-equal response columns have equal weighted values. -/
theorem weightedValue_congr {S T : ResponseSystem Ξ Policy}
    (h : ∀ ρ ξ, S.response ρ ξ = T.response ρ ξ)
    (μ : FinWeight Ξ) (ρ : Policy) :
    S.weightedValue μ ρ = T.weightedValue μ ρ := by
  apply Finset.sum_congr rfl
  intro ξ _
  rw [h]

/-- Pointwise-equal response systems have equal best values. -/
theorem bestValue_congr {S T : ResponseSystem Ξ Policy}
    (h : ∀ ρ ξ, S.response ρ ξ = T.response ρ ξ)
    (μ : FinWeight Ξ) :
    S.bestValue μ = T.bestValue μ := by
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← hρ, S.weightedValue_congr h μ ρ]
    exact T.weightedValue_le_bestValue μ ρ
  · obtain ⟨ρ, hρ⟩ := T.exists_weightedValue_eq_bestValue μ
    rw [← hρ, ← S.weightedValue_congr h μ ρ]
    exact S.weightedValue_le_bestValue μ ρ

omit [Fintype Policy] [Nonempty Policy] in
/-- Scaling the weights scales every policy value. -/
theorem weightedValue_scale (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (c : ℚ) (hc : 0 ≤ c) (ρ : Policy) :
    S.weightedValue (μ.scale c hc) ρ = c * S.weightedValue μ ρ := by
  simp [weightedValue, FinWeight.scale, Finset.mul_sum, mul_assoc]

/-- ZR-T03 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): positive homogeneity
for an explicitly nonnegative rational scale. -/
theorem bestValue_scale (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (c : ℚ) (hc : 0 ≤ c) :
    S.bestValue (μ.scale c hc) = c * S.bestValue μ := by
  apply le_antisymm
  · obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue (μ.scale c hc)
    rw [← hρ, S.weightedValue_scale μ c hc]
    exact mul_le_mul_of_nonneg_left (S.weightedValue_le_bestValue μ ρ) hc
  · obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← hρ, ← S.weightedValue_scale μ c hc]
    exact S.weightedValue_le_bestValue (μ.scale c hc) ρ

omit [Fintype Policy] [Nonempty Policy] in
/-- Addition of finite weights adds each policy's value. -/
theorem weightedValue_add (S : ResponseSystem Ξ Policy) (μ ν : FinWeight Ξ)
    (ρ : Policy) :
    S.weightedValue (μ + ν) ρ =
      S.weightedValue μ ρ + S.weightedValue ν ρ := by
  simp [weightedValue, add_mul, Finset.sum_add_distrib]

/-- ZR-T04 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): `bestValue` is
subadditive on nonnegative finite weights. -/
theorem bestValue_add_le (S : ResponseSystem Ξ Policy) (μ ν : FinWeight Ξ) :
    S.bestValue (μ + ν) ≤ S.bestValue μ + S.bestValue ν := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue (μ + ν)
  rw [← hρ, S.weightedValue_add μ ν ρ]
  exact add_le_add (S.weightedValue_le_bestValue μ ρ)
    (S.weightedValue_le_bestValue ν ρ)

/-- The convexity inequality, valid even without normalization. -/
theorem bestValue_mix_le (S : ResponseSystem Ξ Policy) (μ ν : FinWeight Ξ)
    (t : ℚ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    S.bestValue (μ.mix ν t ht0 ht1) ≤
      t * S.bestValue μ + (1 - t) * S.bestValue ν := by
  simpa [FinWeight.mix, S.bestValue_scale μ t ht0,
    S.bestValue_scale ν (1 - t) (sub_nonneg.mpr ht1)] using
      S.bestValue_add_le (μ.scale t ht0)
        (ν.scale (1 - t) (sub_nonneg.mpr ht1))

/-- ZR-T05 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): convexity on
normalized finite beliefs. -/
theorem bestValue_convex (S : ResponseSystem Ξ Policy) {μ ν : FinWeight Ξ}
    (_hμ : μ.IsProb) (_hν : ν.IsProb) (t : ℚ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    S.bestValue (μ.mix ν t ht0 ht1) ≤
      t * S.bestValue μ + (1 - t) * S.bestValue ν :=
  S.bestValue_mix_le μ ν t ht0 ht1

end ResponseSystem

/-- A finite, explicitly nonempty policy library.  The nonemptiness field is
part of the trust surface because an exact maximum over an empty library is
not defined (`02-ZORA-THEOREM-LEDGER.md`, ZR-T06). -/
structure PolicyLibrary (P : Type*) [Fintype P] [DecidableEq P] where
  policies : Finset P
  nonempty : policies.Nonempty

namespace PolicyLibrary

variable {P : Type*} [Fintype P] [DecidableEq P]

/-- Policies carried by a particular finite library. -/
def Policy (L : PolicyLibrary P) := {ρ : P // ρ ∈ L.policies}

instance (L : PolicyLibrary P) : DecidableEq L.Policy :=
  Subtype.instDecidableEq
instance (L : PolicyLibrary P) : Fintype L.Policy :=
  Subtype.fintype _
instance (L : PolicyLibrary P) : Nonempty L.Policy :=
  ⟨⟨L.nonempty.choose, L.nonempty.choose_spec⟩⟩

end PolicyLibrary

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- Restrict a response system to an explicitly nonempty policy library. -/
def restrictPolicies (S : ResponseSystem Ξ Policy) (L : PolicyLibrary Policy) :
    ResponseSystem Ξ L.Policy where
  response ρ := S.response ρ.1

/-- ZR-T06a (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): restricting to a
nonempty policy library cannot increase the exact optimum. -/
theorem bestValue_restrictPolicies_le (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (L : PolicyLibrary Policy) :
    (S.restrictPolicies L).bestValue μ ≤ S.bestValue μ := by
  obtain ⟨ρ, hρ⟩ := (S.restrictPolicies L).exists_weightedValue_eq_bestValue μ
  rw [← hρ]
  exact S.weightedValue_le_bestValue μ ρ.1

omit [Nonempty Policy] in
/-- ZR-T06b (`02-ZORA-THEOREM-LEDGER.md`, tranche Z0): inclusion of
nonempty policy libraries monotonically raises the restricted optimum. -/
theorem bestValue_restrictPolicies_mono (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) {L₁ L₂ : PolicyLibrary Policy}
    (hsub : L₁.policies ⊆ L₂.policies) :
    (S.restrictPolicies L₁).bestValue μ ≤
      (S.restrictPolicies L₂).bestValue μ := by
  obtain ⟨ρ, hρ⟩ := (S.restrictPolicies L₁).exists_weightedValue_eq_bestValue μ
  rw [← hρ]
  let ρ₂ : L₂.Policy := ⟨ρ.1, hsub ρ.2⟩
  exact (S.restrictPolicies L₂).weightedValue_le_bestValue μ ρ₂

end ResponseSystem

end Zora
