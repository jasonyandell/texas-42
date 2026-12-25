/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Signature

/-!
# Salvation complexes projected through policy signatures

This file formalizes ZR-T29--ZR-T31 from tranche Z2 of
`02-ZORA-THEOREM-LEDGER.md`.  Projection uses the inhabited live codes of a
signature, so each projected Boolean policy is backed by at least one original
policy.
-/

namespace Zora

noncomputable section

namespace BoolResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [Fintype Policy] [Nonempty Policy]

/-- A live code succeeds on an atom when at least one policy in that code's
fiber succeeds (`03-ZORA-LEAN-PLAN.md`, section 10). -/
def projectedSystem (S : BoolResponseSystem Ξ Policy)
    (s : PolicySignature Policy) : BoolResponseSystem Ξ s.LiveCode where
  succeeds γ ξ := ∃ ρ, s.code ρ = γ.1 ∧ S.succeeds ρ ξ
  decidable_succeeds := fun _ _ => Classical.dec _

/-- The rational indicator of projected success is exactly the envelope of
the original Boolean response inside that signature fiber. -/
theorem projected_response_eq_envelope (S : BoolResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) :
    (S.projectedSystem s).toResponseSystem.response γ ξ =
      S.toResponseSystem.envelope s γ ξ := by
  classical
  by_cases h : ∃ ρ, s.code ρ = γ.1 ∧ S.succeeds ρ ξ
  · obtain ⟨ρ, hcode, hsuccess⟩ := h
    have hlo : 1 ≤ S.toResponseSystem.envelope s γ ξ := by
      simpa [toResponseSystem, hsuccess] using
        (S.toResponseSystem.response_le_envelope s γ ρ hcode ξ)
    have hup : S.toResponseSystem.envelope s γ ξ ≤ 1 := by
      apply S.toResponseSystem.envelope_le
      intro ρ'
      simp only [toResponseSystem]
      split <;> norm_num
    have henv : S.toResponseSystem.envelope s γ ξ = 1 :=
      le_antisymm hup hlo
    have hexists : ∃ ρ, s.code ρ = γ.1 ∧ S.succeeds ρ ξ :=
      ⟨ρ, hcode, hsuccess⟩
    have hleft :
        (S.projectedSystem s).toResponseSystem.response γ ξ = 1 := by
      simp [toResponseSystem, projectedSystem, hexists]
    rw [hleft, henv]
  · have hup : S.toResponseSystem.envelope s γ ξ ≤ 0 := by
      apply S.toResponseSystem.envelope_le
      intro ρ
      have hfail : ¬S.succeeds ρ.1 ξ := fun hs => h ⟨ρ.1, ρ.2, hs⟩
      simp [toResponseSystem, hfail]
    let ρ : s.Fiber γ := Classical.choice inferInstance
    have hlo : 0 ≤ S.toResponseSystem.envelope s γ ξ := by
      have hle := S.toResponseSystem.response_le_envelope s γ ρ.1 ρ.2 ξ
      have hfail : ¬S.succeeds ρ.1 ξ := fun hs => h ⟨ρ.1, ρ.2, hs⟩
      simpa [toResponseSystem, hfail] using hle
    have henv : S.toResponseSystem.envelope s γ ξ = 0 :=
      le_antisymm hup hlo
    have hleft :
        (S.projectedSystem s).toResponseSystem.response γ ξ = 0 := by
      simp [toResponseSystem, projectedSystem, h]
    rw [hleft, henv]

/-- Projected Boolean weighted value agrees with the rational signature-code
weighted value. -/
theorem projected_weightedValue_eq_signatureCode
    (S : BoolResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) (γ : s.LiveCode) :
    (S.projectedSystem s).toResponseSystem.weightedValue μ γ =
      (S.toResponseSystem.relaxationSystem s).weightedValue μ γ := by
  apply Finset.sum_congr rfl
  intro ξ _
  change μ.mass ξ * (S.projectedSystem s).toResponseSystem.response γ ξ =
    μ.mass ξ * S.toResponseSystem.envelope s γ ξ
  rw [S.projected_response_eq_envelope s γ ξ]

/-- The projected Boolean optimum is exactly the signature-envelope value. -/
theorem projected_bestMass_eq_signatureValue
    (S : BoolResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) :
    (S.projectedSystem s).bestMass μ =
      S.toResponseSystem.signatureValue s μ := by
  change (S.projectedSystem s).toResponseSystem.bestValue μ =
    (S.toResponseSystem.relaxationSystem s).bestValue μ
  apply ResponseSystem.bestValue_congr
  intro γ ξ
  exact S.projected_response_eq_envelope s γ ξ

/-- ZR-T29 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): signature pricing is
the maximum weight of a projected salvation face. -/
theorem signatureValue_projectedSalvationFace_spec
    (S : BoolResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (μ : FinWeight Ξ) :
    (∀ T, (S.projectedSystem s).IsSalvationFace T →
        μ.setMass T ≤ S.toResponseSystem.signatureValue s μ) ∧
      ∃ T, (S.projectedSystem s).IsSalvationFace T ∧
        μ.setMass T = S.toResponseSystem.signatureValue s μ := by
  rw [← S.projected_bestMass_eq_signatureValue s μ]
  exact (S.projectedSystem s).bestMass_salvationFace_spec μ

/-- A code mask records exactly the atoms saved by its projected fiber. -/
def signatureMask (S : BoolResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) : Finset Ξ := by
  classical
  exact Finset.univ.filter fun ξ =>
    ∃ ρ, s.code ρ = γ.1 ∧ S.succeeds ρ ξ

@[simp]
theorem mem_signatureMask_iff (S : BoolResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (γ : s.LiveCode) (ξ : Ξ) :
    ξ ∈ S.signatureMask s γ ↔
      ∃ ρ, s.code ρ = γ.1 ∧ S.succeeds ρ ξ := by
  classical
  simp [signatureMask]

/-- A signature mask is the success set of the corresponding projected
Boolean policy. -/
theorem signatureMask_eq_projectedSuccessSet
    (S : BoolResponseSystem Ξ Policy) (s : PolicySignature Policy)
    (γ : s.LiveCode) :
    S.signatureMask s γ = (S.projectedSystem s).successSet γ := by
  classical
  ext ξ
  simp [projectedSystem]

/-- ZR-T31 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): the signature upper is
the maximum mass of a live code mask, in universal-bound plus attaining-witness
form. -/
theorem signatureValue_mask_spec (S : BoolResponseSystem Ξ Policy)
    (s : PolicySignature Policy) (μ : FinWeight Ξ) :
    (∀ γ, μ.setMass (S.signatureMask s γ) ≤
        S.toResponseSystem.signatureValue s μ) ∧
      ∃ γ, μ.setMass (S.signatureMask s γ) =
        S.toResponseSystem.signatureValue s μ := by
  constructor
  · intro γ
    rw [S.signatureMask_eq_projectedSuccessSet s γ,
      ← (S.projectedSystem s).weightedValue_eq_setMass_successSet μ γ,
      ← S.projected_bestMass_eq_signatureValue s μ]
    exact (S.projectedSystem s).toResponseSystem.weightedValue_le_bestValue μ γ
  · obtain ⟨γ, hγ⟩ :=
      (S.projectedSystem s).toResponseSystem.exists_weightedValue_eq_bestValue μ
    refine ⟨γ, ?_⟩
    rw [S.signatureMask_eq_projectedSuccessSet s γ,
      ← (S.projectedSystem s).weightedValue_eq_setMass_successSet μ γ,
      hγ]
    simpa [bestMass] using S.projected_bestMass_eq_signatureValue s μ

/-- ZR-T30 (`02-ZORA-THEOREM-LEDGER.md`, tranche Z2): refinement embeds the
fine projected salvation complex into the coarse projected salvation complex.
This is the well-defined combinatorial monotonicity statement; no separate
conflict-polyhedron monotonicity is asserted without a chosen polyhedron. -/
theorem projectedSalvation_mono_refinement
    (S : BoolResponseSystem Ξ Policy)
    {fine coarse : PolicySignature Policy} (r : fine.Refines coarse)
    {T : Finset Ξ} (hT : (S.projectedSystem fine).IsSalvationFace T) :
    (S.projectedSystem coarse).IsSalvationFace T := by
  obtain ⟨γ, hγ⟩ := hT
  refine ⟨r.mapLive γ, ?_⟩
  intro ξ hξ
  have hsuccess : (S.projectedSystem fine).succeeds γ ξ := by
    simpa using hγ hξ
  obtain ⟨ρ, hcode, hs⟩ := hsuccess
  have hcoarse : coarse.code ρ = (r.mapLive γ).1 := by
    calc
      coarse.code ρ = r.project (fine.code ρ) := (r.commutes ρ).symm
      _ = r.project γ.1 := congrArg r.project hcode
      _ = (r.mapLive γ).1 := rfl
  simpa [projectedSystem] using (show
    (S.projectedSystem coarse).succeeds (r.mapLive γ) ξ from
      ⟨ρ, hcoarse, hs⟩)

end BoolResponseSystem

end

end Zora
