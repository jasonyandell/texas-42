/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Salvation

/-!
# Finite policy signatures and envelope relaxations

This file formalizes ZR-T25--ZR-T28 and ZR-T32 from tranche Z2 of
`02-ZORA-THEOREM-LEDGER.md`.  Signature optimization ranges only over live
codes in the image of the policy map, so every envelope fiber is inhabited.
-/

namespace Zora

/-- A finite code attached to every policy (`03-ZORA-LEAN-PLAN.md`, section
9).  No surjectivity onto `Code` is required; `LiveCode` removes empty fibers. -/
structure PolicySignature (Policy : Type*) where
  Code : Type*
  fintypeCode : Fintype Code
  code : Policy → Code

namespace PolicySignature

variable {Policy : Type*}

instance codeFintype (s : PolicySignature Policy) : Fintype s.Code :=
  s.fintypeCode

/-- The inhabited image of a policy signature. -/
def LiveCode (s : PolicySignature Policy) :=
  {γ : s.Code // ∃ ρ, s.code ρ = γ}

noncomputable instance liveCodeFintype (s : PolicySignature Policy) :
    Fintype s.LiveCode := by
  letI : Fintype s.Code := s.fintypeCode
  change Fintype {γ : s.Code // ∃ ρ, s.code ρ = γ}
  exact Fintype.ofFinite _

noncomputable instance liveCodeDecidableEq (s : PolicySignature Policy) :
    DecidableEq s.LiveCode :=
  Classical.decEq _

instance liveCodeNonempty [Nonempty Policy] (s : PolicySignature Policy) :
    Nonempty s.LiveCode := by
  let ρ := Classical.choice (inferInstance : Nonempty Policy)
  exact ⟨⟨s.code ρ, ⟨ρ, rfl⟩⟩⟩

/-- Policies in one inhabited signature fiber. -/
def Fiber (s : PolicySignature Policy) (γ : s.LiveCode) :=
  {ρ : Policy // s.code ρ = γ.1}

noncomputable instance fiberFintype [Fintype Policy]
    (s : PolicySignature Policy) (γ : s.LiveCode) : Fintype (s.Fiber γ) := by
  change Fintype {ρ : Policy // s.code ρ = γ.1}
  exact Fintype.ofFinite _

instance fiberNonempty (s : PolicySignature Policy) (γ : s.LiveCode) :
    Nonempty (s.Fiber γ) := by
  obtain ⟨ρ, hρ⟩ := γ.2
  exact ⟨⟨ρ, hρ⟩⟩

/-- Identity policy signature. -/
def identity [Fintype Policy] : PolicySignature Policy where
  Code := Policy
  fintypeCode := inferInstance
  code := id

/-- Unit policy signature, which glues every policy into one fiber. -/
def unit : PolicySignature Policy where
  Code := Unit
  fintypeCode := inferInstance
  code _ := ()

/-- `fine` refines `coarse` when the coarse code factors through the fine
code (`03-ZORA-LEAN-PLAN.md`, section 9). -/
structure Refines (fine coarse : PolicySignature Policy) where
  project : fine.Code → coarse.Code
  commutes : ∀ ρ, project (fine.code ρ) = coarse.code ρ

namespace Refines

/-- Refinement maps every inhabited fine code to an inhabited coarse code. -/
noncomputable def mapLive {fine coarse : PolicySignature Policy}
    (r : fine.Refines coarse) (γ : fine.LiveCode) : coarse.LiveCode :=
  ⟨r.project γ.1, Classical.choose γ.2, by
    rw [← r.commutes (Classical.choose γ.2), Classical.choose_spec γ.2]⟩

end Refines

end PolicySignature

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [Fintype Policy] [Nonempty Policy]

/-- The finite set of response coordinates attained inside one live signature
fiber at one atom. -/
noncomputable def signatureFiberValueSet (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) : Finset ℚ :=
  Finset.univ.image fun ρ : s.Fiber γ => S.response ρ.1 ξ

/-- Every live signature fiber yields a nonempty coordinate-value set. -/
theorem signatureFiberValueSet_nonempty (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) :
    (S.signatureFiberValueSet s γ ξ).Nonempty :=
  Finset.univ_nonempty.image _

/-- Coordinatewise envelope of an inhabited signature fiber. -/
noncomputable def envelope (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (γ : s.LiveCode) (ξ : Ξ) : ℚ :=
  (S.signatureFiberValueSet s γ ξ).max'
    (S.signatureFiberValueSet_nonempty s γ ξ)

/-- Every response in a signature fiber is bounded by its envelope. -/
theorem response_le_envelope (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ρ : Policy)
    (hρ : s.code ρ = γ.1) (ξ : Ξ) :
    S.response ρ ξ ≤ S.envelope s γ ξ := by
  unfold envelope
  apply Finset.le_max'
  exact Finset.mem_image.mpr
    ⟨(⟨ρ, hρ⟩ : s.Fiber γ), Finset.mem_univ _, rfl⟩

/-- An upper bound on every response in a live fiber bounds its envelope. -/
theorem envelope_le (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) (q : ℚ)
    (h : ∀ ρ : s.Fiber γ, S.response ρ.1 ξ ≤ q) :
    S.envelope s γ ξ ≤ q := by
  unfold envelope
  apply Finset.max'_le
  intro y hy
  obtain ⟨ρ, -, rfl⟩ := Finset.mem_image.mp hy
  exact h ρ

/-- ZR-T25 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): every signature
envelope coordinate is attained by a policy in its inhabited fiber. -/
theorem exists_response_eq_envelope (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) :
    ∃ ρ : s.Fiber γ, S.response ρ.1 ξ = S.envelope s γ ξ := by
  have hm := Finset.max'_mem (S.signatureFiberValueSet s γ ξ)
    (S.signatureFiberValueSet_nonempty s γ ξ)
  obtain ⟨ρ, -, hρ⟩ := Finset.mem_image.mp hm
  exact ⟨ρ, by simpa [envelope] using hρ⟩

/-- The response system whose policy columns are signature envelopes. -/
noncomputable def relaxationSystem (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) : ResponseSystem Ξ s.LiveCode where
  response := S.envelope s

/-- Exact support value of the signature-envelope relaxation. -/
noncomputable def signatureValue (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) : ℚ :=
  (S.relaxationSystem s).bestValue μ

/-- The finite set of all policy responses at one atom. -/
def atomwiseValueSet (S : ResponseSystem Ξ Policy) (ξ : Ξ) : Finset ℚ :=
  Finset.univ.image fun ρ => S.response ρ ξ

/-- Atomwise best response coordinate. -/
def atomwiseResponse (S : ResponseSystem Ξ Policy) (ξ : Ξ) : ℚ :=
  (S.atomwiseValueSet ξ).max' (Finset.univ_nonempty.image _)

/-- The fully atomwise support upper for an arbitrary rational response
system. -/
def atomwiseBestValue (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) : ℚ :=
  ∑ ξ, μ.mass ξ * S.atomwiseResponse ξ

/-- Every policy response is bounded by the atomwise response. -/
theorem response_le_atomwiseResponse (S : ResponseSystem Ξ Policy)
    (ρ : Policy) (ξ : Ξ) :
    S.response ρ ξ ≤ S.atomwiseResponse ξ := by
  unfold atomwiseResponse atomwiseValueSet
  apply Finset.le_max'
  exact Finset.mem_image.mpr ⟨ρ, Finset.mem_univ _, rfl⟩

/-- Every envelope coordinate is bounded by the fully atomwise response. -/
theorem envelope_le_atomwiseResponse (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) :
    S.envelope s γ ξ ≤ S.atomwiseResponse ξ :=
  S.envelope_le s γ ξ _ fun ρ => S.response_le_atomwiseResponse ρ.1 ξ

/-- One original policy is bounded by the envelope at its own live code. -/
theorem weightedValue_le_signatureCode (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) (ρ : Policy) :
    S.weightedValue μ ρ ≤
      (S.relaxationSystem s).weightedValue μ
        ⟨s.code ρ, ⟨ρ, rfl⟩⟩ := by
  apply Finset.sum_le_sum
  intro ξ _
  exact mul_le_mul_of_nonneg_left
    (S.response_le_envelope s ⟨s.code ρ, ⟨ρ, rfl⟩⟩ ρ rfl ξ)
    (μ.nonneg ξ)

/-- ZR-T26a (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): exact response is at
most the signature upper. -/
theorem bestValue_le_signatureValue (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) :
    S.bestValue μ ≤ S.signatureValue s μ := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
  rw [← hρ]
  exact (S.weightedValue_le_signatureCode s μ ρ).trans
    ((S.relaxationSystem s).weightedValue_le_bestValue μ _)

/-- ZR-T26b (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): every signature upper
is at most the fully atomwise upper. -/
theorem signatureValue_le_atomwiseBestValue (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) :
    S.signatureValue s μ ≤ S.atomwiseBestValue μ := by
  obtain ⟨γ, hγ⟩ :=
    (S.relaxationSystem s).exists_weightedValue_eq_bestValue μ
  change (S.relaxationSystem s).bestValue μ ≤ S.atomwiseBestValue μ
  rw [← hγ]
  apply Finset.sum_le_sum
  intro ξ _
  exact mul_le_mul_of_nonneg_left
    (S.envelope_le_atomwiseResponse s γ ξ) (μ.nonneg ξ)

/-- ZR-T26: the complete exact/signature/atomwise sandwich. -/
theorem bestValue_le_signatureValue_le_atomwiseBestValue
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) :
    S.bestValue μ ≤ S.signatureValue s μ ∧
      S.signatureValue s μ ≤ S.atomwiseBestValue μ :=
  ⟨S.bestValue_le_signatureValue s μ,
    S.signatureValue_le_atomwiseBestValue s μ⟩

/-- The identity-signature envelope is the original policy response. -/
theorem envelope_identity (S : ResponseSystem Ξ Policy)
    (γ : (PolicySignature.identity (Policy := Policy)).LiveCode) (ξ : Ξ) :
    S.envelope PolicySignature.identity γ ξ = S.response γ.1 ξ := by
  apply le_antisymm
  · apply S.envelope_le
    intro ρ
    have hρ : ρ.1 = γ.1 := ρ.2
    simpa [hρ]
  · exact S.response_le_envelope PolicySignature.identity γ γ.1 rfl ξ

/-- ZR-T27a (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): identity signature
reproduces the exact best response. -/
theorem signatureValue_identity (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    S.signatureValue PolicySignature.identity μ = S.bestValue μ := by
  apply le_antisymm
  · obtain ⟨γ, hγ⟩ :=
      (S.relaxationSystem PolicySignature.identity).exists_weightedValue_eq_bestValue μ
    change (S.relaxationSystem PolicySignature.identity).bestValue μ ≤ S.bestValue μ
    rw [← hγ]
    calc
      (S.relaxationSystem PolicySignature.identity).weightedValue μ γ =
          S.weightedValue μ γ.1 := by
        apply Finset.sum_congr rfl
        intro ξ _
        have henv :
            (S.relaxationSystem PolicySignature.identity).response γ ξ =
              S.response γ.1 ξ := by
          change S.envelope PolicySignature.identity γ ξ = S.response γ.1 ξ
          exact S.envelope_identity γ ξ
        rw [henv]
      _ ≤ S.bestValue μ := S.weightedValue_le_bestValue μ γ.1
  · exact S.bestValue_le_signatureValue PolicySignature.identity μ

/-- The unit-signature envelope is the fully atomwise response. -/
theorem envelope_unit (S : ResponseSystem Ξ Policy)
    (γ : (PolicySignature.unit (Policy := Policy)).LiveCode) (ξ : Ξ) :
    S.envelope (PolicySignature.unit (Policy := Policy)) γ ξ =
      S.atomwiseResponse ξ := by
  apply le_antisymm
    (S.envelope_le_atomwiseResponse (PolicySignature.unit (Policy := Policy)) γ ξ)
  unfold atomwiseResponse atomwiseValueSet
  apply Finset.max'_le
  intro y hy
  obtain ⟨ρ, -, rfl⟩ := Finset.mem_image.mp hy
  exact S.response_le_envelope (PolicySignature.unit (Policy := Policy)) γ ρ
    (by
      change (Unit.unit : Unit) = (γ.1 : Unit)
      exact Subsingleton.elim _ _) ξ

/-- ZR-T27b (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): unit signature gives
the atomwise upper. -/
theorem signatureValue_unit (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    S.signatureValue (PolicySignature.unit (Policy := Policy)) μ =
      S.atomwiseBestValue μ := by
  obtain ⟨γ, hγ⟩ :=
    (S.relaxationSystem (PolicySignature.unit (Policy := Policy))).exists_weightedValue_eq_bestValue μ
  change (S.relaxationSystem (PolicySignature.unit (Policy := Policy))).bestValue μ =
    S.atomwiseBestValue μ
  rw [← hγ]
  apply Finset.sum_congr rfl
  intro ξ _
  have henv :
      (S.relaxationSystem (PolicySignature.unit (Policy := Policy))).response γ ξ =
        S.atomwiseResponse ξ := by
    change S.envelope (PolicySignature.unit (Policy := Policy)) γ ξ =
      S.atomwiseResponse ξ
    exact S.envelope_unit γ ξ
  rw [henv]

/-- Refinement makes every fine envelope no larger than its containing coarse
envelope. -/
theorem envelope_mono_refinement (S : ResponseSystem Ξ Policy)
    {fine coarse : PolicySignature Policy} (r : fine.Refines coarse)
    (γ : fine.LiveCode) (ξ : Ξ) :
    S.envelope fine γ ξ ≤ S.envelope coarse (r.mapLive γ) ξ := by
  apply S.envelope_le
  intro ρ
  apply S.response_le_envelope
  calc
    coarse.code ρ.1 = r.project (fine.code ρ.1) := (r.commutes ρ.1).symm
    _ = r.project γ.1 := congrArg r.project ρ.2
    _ = (r.mapLive γ).1 := rfl

/-- ZR-T28 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): refining a policy
signature can only lower its envelope upper. -/
theorem signatureValue_mono_refinement (S : ResponseSystem Ξ Policy)
    {fine coarse : PolicySignature Policy} (r : fine.Refines coarse)
    (μ : FinWeight Ξ) :
    S.signatureValue fine μ ≤ S.signatureValue coarse μ := by
  obtain ⟨γ, hγ⟩ :=
    (S.relaxationSystem fine).exists_weightedValue_eq_bestValue μ
  change (S.relaxationSystem fine).bestValue μ ≤ S.signatureValue coarse μ
  rw [← hγ]
  calc
    (S.relaxationSystem fine).weightedValue μ γ ≤
        (S.relaxationSystem coarse).weightedValue μ (r.mapLive γ) := by
      apply Finset.sum_le_sum
      intro ξ _
      exact mul_le_mul_of_nonneg_left (S.envelope_mono_refinement r γ ξ)
        (μ.nonneg ξ)
    _ ≤ S.signatureValue coarse μ :=
      (S.relaxationSystem coarse).weightedValue_le_bestValue μ _

/-- A live signature code attains the signature relaxation. -/
def IsAttainingSignatureCode (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) (γ : s.LiveCode) : Prop :=
  (S.relaxationSystem s).weightedValue μ γ = S.signatureValue s μ

/-- One completion realizes every envelope coordinate on positive support. -/
def IsExactEnvelopeCompletion (S : ResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) (γ : s.LiveCode)
    (ρ : Policy) : Prop :=
  s.code ρ = γ.1 ∧
    ∀ ξ, 0 < μ.mass ξ → S.response ρ ξ = S.envelope s γ ξ

/-- Equality of a policy and its code-envelope weighted values forces equality
of every positive-mass coordinate. -/
theorem response_eq_envelope_on_positive_of_weightedValue_eq
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) (γ : s.LiveCode) (ρ : Policy)
    (hcode : s.code ρ = γ.1)
    (heq : S.weightedValue μ ρ =
      (S.relaxationSystem s).weightedValue μ γ) :
    ∀ ξ, 0 < μ.mass ξ → S.response ρ ξ = S.envelope s γ ξ := by
  intro ξ hpos
  by_contra hne
  have hstrict : S.response ρ ξ < S.envelope s γ ξ :=
    lt_of_le_of_ne (S.response_le_envelope s γ ρ hcode ξ) hne
  have hsum : S.weightedValue μ ρ <
      (S.relaxationSystem s).weightedValue μ γ := by
    apply Finset.sum_lt_sum
    · intro η _
      exact mul_le_mul_of_nonneg_left
        (S.response_le_envelope s γ ρ hcode η) (μ.nonneg η)
    · exact ⟨ξ, Finset.mem_univ _, mul_lt_mul_of_pos_left hstrict hpos⟩
  exact (ne_of_lt hsum) heq

/-- An exact completion on positive support has the same weighted value as its
envelope code. -/
theorem weightedValue_eq_signatureCode_of_exactCompletion
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) (γ : s.LiveCode) (ρ : Policy)
    (h : S.IsExactEnvelopeCompletion s μ γ ρ) :
    S.weightedValue μ ρ =
      (S.relaxationSystem s).weightedValue μ γ := by
  apply Finset.sum_congr rfl
  intro ξ _
  rcases (μ.nonneg ξ).eq_or_lt with hzero | hpos
  · have hz : μ.mass ξ = 0 := hzero.symm
    simp [hz]
  · change μ.mass ξ * S.response ρ ξ = μ.mass ξ * S.envelope s γ ξ
    rw [h.2 ξ hpos]

/-- ZR-T32 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): a partial signature is
exact in a weight direction exactly when an attaining live code has one common
completion realizing its envelope on every positive-mass atom. -/
theorem bestValue_eq_signatureValue_iff_exactCompletion
    (S : ResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) :
    S.bestValue μ = S.signatureValue s μ ↔
      ∃ (γ : s.LiveCode) (ρ : Policy),
        S.IsAttainingSignatureCode s μ γ ∧
          S.IsExactEnvelopeCompletion s μ γ ρ := by
  constructor
  · intro hexact
    obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
    let γ : s.LiveCode := ⟨s.code ρ, ⟨ρ, rfl⟩⟩
    have hle := S.weightedValue_le_signatureCode s μ ρ
    have hupper := (S.relaxationSystem s).weightedValue_le_bestValue μ γ
    have hvalues : S.weightedValue μ ρ =
        (S.relaxationSystem s).weightedValue μ γ := by
      apply le_antisymm hle
      rw [hρ, hexact]
      exact hupper
    refine ⟨γ, ρ, ?_, rfl, ?_⟩
    · change (S.relaxationSystem s).weightedValue μ γ =
        (S.relaxationSystem s).bestValue μ
      calc
        (S.relaxationSystem s).weightedValue μ γ =
            S.weightedValue μ ρ := hvalues.symm
        _ = S.bestValue μ := hρ
        _ = S.signatureValue s μ := hexact
        _ = (S.relaxationSystem s).bestValue μ := rfl
    · exact S.response_eq_envelope_on_positive_of_weightedValue_eq
        s μ γ ρ rfl hvalues
  · rintro ⟨γ, ρ, hγ, hcompletion⟩
    have hvalues :=
      S.weightedValue_eq_signatureCode_of_exactCompletion s μ γ ρ hcompletion
    apply le_antisymm (S.bestValue_le_signatureValue s μ)
    rw [← hγ, ← hvalues]
    exact S.weightedValue_le_bestValue μ ρ

end ResponseSystem

end Zora
