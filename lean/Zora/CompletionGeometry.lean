/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Completion
import Zora.ResponsePolytope

/-!
# Geometric finite completion corollaries

This file packages ZR-T76 from `02-ZORA-THEOREM-LEDGER.md` on top of the
finite column-generation theorems in `Zora.Completion`.  All maxima below are
over explicit finite nonempty column types.  No maximum or separation oracle
is asserted for an arbitrary, possibly unbounded outer set.
-/

namespace Zora

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- Response coverage identifies the restricted and full deterministic
response sets. -/
theorem responseSet_restrict_eq_of_responseCovered
    (S : ResponseSystem Ξ Policy) (L : PolicyLibrary Policy)
    (hcovered : S.ResponseCovered L) :
    (S.restrictPolicies L).responseSet = S.responseSet := by
  ext x
  constructor
  · rintro ⟨libraryPolicy, rfl⟩
    exact ⟨libraryPolicy.1, rfl⟩
  · rintro ⟨policy, rfl⟩
    obtain ⟨libraryPolicy, hresponse⟩ := hcovered policy
    refine ⟨libraryPolicy, ?_⟩
    funext ξ
    exact (hresponse ξ).symm

/-- ZR-T76 coverage corollary (`02-ZORA-THEOREM-LEDGER.md`, tranche Z6):
covering every full response column makes the restricted rational response
polytope exactly equal to the full response polytope. -/
theorem responsePolytope_restrict_eq_of_responseCovered
    (S : ResponseSystem Ξ Policy) (L : PolicyLibrary Policy)
    (hcovered : S.ResponseCovered L) :
    (S.restrictPolicies L).responsePolytope = S.responsePolytope := by
  unfold responsePolytope
  rw [S.responseSet_restrict_eq_of_responseCovered L hcovered]

/-- ZR-T76 exposed-column corollary: a strict support gap against the full
finite response polytope is witnessed by an omitted original response column
whose linear value strictly improves the current library support. -/
theorem exists_omitted_responseColumn_of_strict_supportGap
    (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy)
    (hlt : (S.restrictPolicies L).bestValue μ < S.bestValue μ) :
    ∃ policy, policy ∉ L.policies ∧
      S.response policy ∈ S.responsePolytope ∧
      (S.restrictPolicies L).bestValue μ <
        linearValue μ (S.response policy) := by
  obtain ⟨policy, hmissing, himproves⟩ :=
    S.exists_improving_column_of_lt μ L hlt
  exact ⟨policy, hmissing, S.response_mem_responsePolytope policy,
    by simpa using himproves⟩

/-- Every column of a finite outer response system is realized by a full
policy column.  This explicit oracle/realizability assumption is the missing
boundary needed to turn an outer support gap into an insertable full policy. -/
def OuterColumnsRealizedBy {OuterPolicy : Type*}
    (S : ResponseSystem Ξ Policy) (O : ResponseSystem Ξ OuterPolicy) : Prop :=
  ∀ outer, ∃ policy, ∀ ξ, O.response outer ξ = S.response policy ξ

/-- A strict gap to a finite, attained outer maximum exposes an improving
omitted full-policy column when every outer column is realizable.  Finiteness,
nonemptiness, and column realizability are the precise assumptions replacing
an invalid unrestricted `max` claim for an arbitrary outer hull. -/
theorem exists_omitted_responseColumn_of_finiteOuter_supportGap
    {OuterPolicy : Type*} [Fintype OuterPolicy] [Nonempty OuterPolicy]
    (S : ResponseSystem Ξ Policy) (O : ResponseSystem Ξ OuterPolicy)
    (hrealized : S.OuterColumnsRealizedBy O) (μ : FinWeight Ξ)
    (L : PolicyLibrary Policy)
    (hlt : (S.restrictPolicies L).bestValue μ < O.bestValue μ) :
    ∃ policy, policy ∉ L.policies ∧
      (S.restrictPolicies L).bestValue μ < S.weightedValue μ policy := by
  obtain ⟨outer, houter⟩ := O.exists_weightedValue_eq_bestValue μ
  obtain ⟨policy, hresponse⟩ := hrealized outer
  have hvalue : O.weightedValue μ outer = S.weightedValue μ policy := by
    apply Finset.sum_congr rfl
    intro ξ _
    rw [hresponse ξ]
  have himproves :
      (S.restrictPolicies L).bestValue μ < S.weightedValue μ policy := by
    rw [← hvalue, houter]
    exact hlt
  refine ⟨policy, ?_, himproves⟩
  intro hmem
  let libraryPolicy : L.Policy := ⟨policy, hmem⟩
  have hle :=
    (S.restrictPolicies L).weightedValue_le_bestValue μ libraryPolicy
  exact (not_lt_of_ge hle) himproves

end ResponseSystem

namespace PolicyLibrary

variable {Policy : Type*} [Fintype Policy] [DecidableEq Policy]

/-- Number of ambient policies not yet present in a finite library. -/
def missingCount (L : PolicyLibrary Policy) : ℕ :=
  (Finset.univ \ L.policies).card

/-- Inserting an omitted policy strictly decreases the finite missing-column
measure. -/
theorem missingCount_insert_lt (L : PolicyLibrary Policy) (policy : Policy)
    (hmissing : policy ∉ L.policies) :
    (L.insert policy).missingCount < L.missingCount := by
  unfold missingCount
  apply Finset.card_lt_card
  apply Finset.ssubset_iff_subset_ne.mpr
  constructor
  · intro x hx
    simp only [Finset.mem_sdiff, Finset.mem_univ, true_and] at hx ⊢
    intro hxold
    exact hx (by simp [PolicyLibrary.insert, hxold])
  · intro heq
    have hold : policy ∈ Finset.univ \ L.policies := by simp [hmissing]
    have hnew : policy ∉ Finset.univ \ (L.insert policy).policies := by
      simp [PolicyLibrary.insert]
    rw [heq] at hnew
    exact hnew hold

/-- One proper insertion step, oriented from the next library to the current
library so that it is a decreasing relation. -/
def ProperInsertion (next current : PolicyLibrary Policy) : Prop :=
  ∃ policy, policy ∉ current.policies ∧ next = current.insert policy

/-- ZR-T76 finite-termination corollary: repeated insertion of omitted
columns is well-founded, because every step strictly decreases `missingCount`.
Thus an improving-column loop cannot continue indefinitely. -/
theorem properInsertion_wellFounded :
    WellFounded (ProperInsertion (Policy := Policy)) := by
  have hw : WellFounded (Function.onFun (· < ·)
      (fun L : PolicyLibrary Policy => L.missingCount)) :=
    Nat.lt_wfRel.wf.onFun
  apply hw.mono
  intro next current hstep
  obtain ⟨policy, hmissing, rfl⟩ := hstep
  exact missingCount_insert_lt current policy hmissing

end PolicyLibrary

namespace ResponseSystem

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- ZR-T76 exhaustive endpoint: the well-founded insertion process has the
full finite library as an exact endpoint in every weight direction and at the
response-polytope level. -/
theorem fullLibrary_exact_value_and_polytope (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    (S.restrictPolicies PolicyLibrary.full).bestValue μ = S.bestValue μ ∧
      (S.restrictPolicies PolicyLibrary.full).responsePolytope =
        S.responsePolytope := by
  constructor
  · exact S.bestValue_restrict_full μ
  · apply S.responsePolytope_restrict_eq_of_responseCovered
    intro policy
    exact ⟨⟨policy, Finset.mem_univ policy⟩, fun _ => rfl⟩

end ResponseSystem

end Zora
