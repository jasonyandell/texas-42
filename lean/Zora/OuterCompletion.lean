/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.Completion
import Zora.ResponsePolytope

/-!
# Finite outer-column completion

This module gives the genuine finite-outer form of ZR-T73 and ZR-T76.  An
outer candidate family is a finite nonempty set of rational response vectors
containing every true policy column.  Candidate columns may be spurious.

This is the finite/attained boundary required by `FORMALIZATION-RULINGS.md`,
ruling 3.  It does not assume that outer columns are true columns.
-/

namespace Zora
namespace ResponseSystem

noncomputable section

variable {Ξ Policy : Type*}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Policy] [DecidableEq Policy] [Nonempty Policy]

/-- A finite outer candidate set: it is nonempty and contains every true
response column.  Extra (spurious) vectors are allowed. -/
structure FiniteOuterColumns (S : ResponseSystem Ξ Policy) where
  columns : Finset (Ξ → ℚ)
  nonempty : columns.Nonempty
  covers : ∀ ρ, S.response ρ ∈ columns

namespace FiniteOuterColumns

variable {S : ResponseSystem Ξ Policy}

/-- Candidate vectors, viewed as a finite policy type. -/
abbrev Candidate (O : S.FiniteOuterColumns) := O.columns

instance candidateNonempty (O : S.FiniteOuterColumns) : Nonempty O.Candidate := by
  obtain ⟨x, hx⟩ := O.nonempty
  exact ⟨⟨x, hx⟩⟩

/-- The response system whose policies are precisely the current outer
candidate vectors. -/
def toResponseSystem (O : S.FiniteOuterColumns) :
    ResponseSystem Ξ O.Candidate where
  response x := x.1

/-- Attained support of a finite outer candidate hull. -/
def support (O : S.FiniteOuterColumns) (μ : FinWeight Ξ) : ℚ :=
  O.toResponseSystem.bestValue μ

@[simp]
theorem candidate_weightedValue (O : S.FiniteOuterColumns)
    (μ : FinWeight Ξ) (x : O.Candidate) :
    O.toResponseSystem.weightedValue μ x = linearValue μ x.1 :=
  rfl

/-- A finite outer support is attained by one of its candidate vectors. -/
theorem exists_linearValue_eq_support (O : S.FiniteOuterColumns)
    (μ : FinWeight Ξ) :
    ∃ x, x ∈ O.columns ∧ linearValue μ x = O.support μ := by
  obtain ⟨x, hx⟩ := O.toResponseSystem.exists_weightedValue_eq_bestValue μ
  exact ⟨x.1, x.2, hx⟩

/-- **ZR-T72/T73 outer validity.** Coverage of every true response column makes
the finite candidate support a valid upper bound on the exact Zora value. -/
theorem bestValue_le_support (O : S.FiniteOuterColumns) (μ : FinWeight Ξ) :
    S.bestValue μ ≤ O.support μ := by
  obtain ⟨ρ, hρ⟩ := S.exists_weightedValue_eq_bestValue μ
  let x : O.Candidate := ⟨S.response ρ, O.covers ρ⟩
  calc
    S.bestValue μ = S.weightedValue μ ρ := hρ.symm
    _ = O.toResponseSystem.weightedValue μ x := rfl
    _ ≤ O.support μ := O.toResponseSystem.weightedValue_le_bestValue μ x

/-- Inclusion of candidate sets lowers outer support.  Both sides retain their
explicit nonempty/coverage certificates in the structure. -/
theorem support_mono {inner outer : S.FiniteOuterColumns}
    (hsub : inner.columns ⊆ outer.columns) (μ : FinWeight Ξ) :
    inner.support μ ≤ outer.support μ := by
  obtain ⟨x, hx⟩ := inner.toResponseSystem.exists_weightedValue_eq_bestValue μ
  let y : outer.Candidate := ⟨x.1, hsub x.2⟩
  calc
    inner.support μ = inner.toResponseSystem.weightedValue μ x := hx.symm
    _ = outer.toResponseSystem.weightedValue μ y := rfl
    _ ≤ outer.support μ := outer.toResponseSystem.weightedValue_le_bestValue μ y

/-- Intersection of two certified finite outers.  Coverage itself proves the
intersection nonempty because the true policy type is inhabited. -/
def inter (left right : S.FiniteOuterColumns) : S.FiniteOuterColumns where
  columns := left.columns ∩ right.columns
  nonempty := by
    let ρ : Policy := Classical.choice inferInstance
    exact ⟨S.response ρ, Finset.mem_inter.mpr ⟨left.covers ρ, right.covers ρ⟩⟩
  covers ρ := Finset.mem_inter.mpr ⟨left.covers ρ, right.covers ρ⟩

/-- **ZR-T73 (finite intersection, left side).** Intersecting two nonempty
covered candidate sets cannot increase support. -/
theorem support_inter_le_left (left right : S.FiniteOuterColumns)
    (μ : FinWeight Ξ) :
    (left.inter right).support μ ≤ left.support μ :=
  support_mono (by intro x hx; exact (Finset.mem_inter.mp hx).1) μ

/-- **ZR-T73 (finite intersection, right side).** -/
theorem support_inter_le_right (left right : S.FiniteOuterColumns)
    (μ : FinWeight Ξ) :
    (left.inter right).support μ ≤ right.support μ :=
  support_mono (by intro x hx; exact (Finset.mem_inter.mp hx).2) μ

/-- Erase a candidate certified not to be any true response column.  The
coverage invariant, and hence nonemptiness, survives. -/
def eraseSpurious (O : S.FiniteOuterColumns) (x : Ξ → ℚ)
    (hspurious : ∀ ρ, S.response ρ ≠ x) : S.FiniteOuterColumns where
  columns := O.columns.erase x
  nonempty := by
    let ρ : Policy := Classical.choice inferInstance
    exact ⟨S.response ρ, Finset.mem_erase.mpr ⟨hspurious ρ, O.covers ρ⟩⟩
  covers ρ := Finset.mem_erase.mpr ⟨hspurious ρ, O.covers ρ⟩

/-- Erasing a present spurious candidate strictly decreases candidate count. -/
theorem card_eraseSpurious_lt (O : S.FiniteOuterColumns) (x : Ξ → ℚ)
    (hx : x ∈ O.columns) (hspurious : ∀ ρ, S.response ρ ≠ x) :
    (O.eraseSpurious x hspurious).columns.card < O.columns.card := by
  classical
  simpa [eraseSpurious] using Finset.card_erase_lt_of_mem hx

/-- Erasing a spurious candidate cannot increase outer support. -/
theorem support_eraseSpurious_le (O : S.FiniteOuterColumns) (x : Ξ → ℚ)
    (hspurious : ∀ ρ, S.response ρ ≠ x) (μ : FinWeight Ξ) :
    (O.eraseSpurious x hspurious).support μ ≤ O.support μ := by
  apply support_mono
  intro y hy
  exact Finset.erase_subset x O.columns hy

/-- Equality of a certified library lower and a covered finite outer support
squeezes the full exact value to the same number. -/
theorem bestValue_restrict_eq_of_lower_eq_support
    (O : S.FiniteOuterColumns) (μ : FinWeight Ξ) (L : PolicyLibrary Policy)
    (heq : (S.restrictPolicies L).bestValue μ = O.support μ) :
    (S.restrictPolicies L).bestValue μ = S.bestValue μ := by
  apply le_antisymm (S.bestValue_restrictPolicies_le μ L)
  calc
    S.bestValue μ ≤ O.support μ := O.bestValue_le_support μ
    _ = (S.restrictPolicies L).bestValue μ := heq.symm

/-- **ZR-T76 constructive finite-outer step.** If a library lower is strictly
below a finite attained outer support, a maximizing candidate is either a true
response column, yielding an omitted strictly improving policy insertion, or
is spurious and can be erased while preserving nonempty coverage and strictly
decreasing the finite candidate count. -/
theorem exists_improving_insert_or_spurious_erase
    (O : S.FiniteOuterColumns) (μ : FinWeight Ξ) (L : PolicyLibrary Policy)
    (hlt : (S.restrictPolicies L).bestValue μ < O.support μ) :
    (∃ ρ, ρ ∉ L.policies ∧
        (S.restrictPolicies L).bestValue μ < S.weightedValue μ ρ ∧
        (S.restrictPolicies L).bestValue μ <
          (S.restrictPolicies (L.insert ρ)).bestValue μ) ∨
      ∃ x, x ∈ O.columns ∧ linearValue μ x = O.support μ ∧
        ∃ hspurious : (∀ ρ, S.response ρ ≠ x),
          (O.eraseSpurious x hspurious).columns.Nonempty ∧
          (∀ ρ, S.response ρ ∈ (O.eraseSpurious x hspurious).columns) ∧
          (O.eraseSpurious x hspurious).columns.card < O.columns.card ∧
          (O.eraseSpurious x hspurious).support μ ≤ O.support μ := by
  obtain ⟨x, hx, hmax⟩ := O.exists_linearValue_eq_support μ
  by_cases hrealized : ∃ ρ, S.response ρ = x
  · left
    obtain ⟨ρ, hρ⟩ := hrealized
    have hvalue : S.weightedValue μ ρ = O.support μ := by
      change linearValue μ (S.response ρ) = O.support μ
      rw [hρ, hmax]
    have hmissing : ρ ∉ L.policies := by
      intro hmem
      let libraryPolicy : L.Policy := ⟨ρ, hmem⟩
      have hle :=
        (S.restrictPolicies L).weightedValue_le_bestValue μ libraryPolicy
      have hsamelower :
          (S.restrictPolicies L).weightedValue μ libraryPolicy =
            S.weightedValue μ ρ := rfl
      rw [hsamelower, hvalue] at hle
      exact (not_lt_of_ge hle) hlt
    have himproves :
        (S.restrictPolicies L).bestValue μ < S.weightedValue μ ρ := by
      rw [hvalue]
      exact hlt
    exact ⟨ρ, hmissing, himproves,
      S.bestValue_restrict_insert_gt μ L ρ himproves⟩
  · right
    have hspurious : ∀ ρ, S.response ρ ≠ x := by
      intro ρ hρ
      exact hrealized ⟨ρ, hρ⟩
    refine ⟨x, hx, hmax, hspurious,
      (O.eraseSpurious x hspurious).nonempty,
      (O.eraseSpurious x hspurious).covers, ?_, ?_⟩
    · exact O.card_eraseSpurious_lt x hx hspurious
    · exact O.support_eraseSpurious_le x hspurious μ

/-- A completion state carries both independently certified sides: a nonempty
true-policy library for the executable lower bound, and a finite covered
candidate family for the outer upper bound. -/
structure CompletionState (S : ResponseSystem Ξ Policy) where
  library : PolicyLibrary Policy
  outer : S.FiniteOuterColumns

namespace CompletionState

variable {S : ResponseSystem Ξ Policy}

/-- Number of ambient policies absent from the state's current library. -/
def missingPolicies (state : CompletionState S) : ℕ :=
  (Finset.univ \ state.library.policies).card

/-- Lexicographically unnecessary but convenient additive finite measure:
missing true policies plus current outer candidates.  Every permitted repair
strictly decreases one summand and leaves the other unchanged. -/
def measure (state : CompletionState S) : ℕ :=
  state.missingPolicies + state.outer.columns.card

end CompletionState

/-- Adding an omitted policy strictly decreases the absent-policy count. -/
private theorem missingPolicies_insert_lt (L : PolicyLibrary Policy)
    (policy : Policy) (hmissing : policy ∉ L.policies) :
    (Finset.univ \ (L.insert policy).policies).card <
      (Finset.univ \ L.policies).card := by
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

/-- One certified completion step, oriented from the next state to the current
state so that it is a decreasing relation.  An insertion must be genuinely
improving; an erasure must remove a present vector that is not a true column. -/
inductive CompletionStep (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    CompletionState S → CompletionState S → Prop
  | insert (current : CompletionState S) (policy : Policy)
      (hmissing : policy ∉ current.library.policies)
      (himproves :
        (S.restrictPolicies current.library).bestValue μ <
          S.weightedValue μ policy) :
      CompletionStep S μ
        ⟨current.library.insert policy, current.outer⟩ current
  | erase (current : CompletionState S) (x : Ξ → ℚ)
      (hx : x ∈ current.outer.columns)
      (hspurious : ∀ policy, S.response policy ≠ x) :
      CompletionStep S μ
        ⟨current.library, current.outer.eraseSpurious x hspurious⟩ current

/-- Every certified completion step strictly decreases the finite measure. -/
theorem completionStep_measure_lt {S : ResponseSystem Ξ Policy}
    {μ : FinWeight Ξ} {next current : CompletionState S}
    (hstep : CompletionStep S μ next current) :
    next.measure < current.measure := by
  cases hstep with
  | insert current policy hmissing himproves =>
      unfold CompletionState.measure CompletionState.missingPolicies
      exact Nat.add_lt_add_right
        (missingPolicies_insert_lt current.library policy hmissing) _
  | erase current x hx hspurious =>
      unfold CompletionState.measure CompletionState.missingPolicies
      exact Nat.add_lt_add_left
        (current.outer.card_eraseSpurious_lt x hx hspurious) _

/-- The combined insertion/outer-erasure completion relation is well-founded. -/
theorem completionStep_wellFounded (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) :
    WellFounded (CompletionStep S μ) := by
  have hw : WellFounded (Function.onFun (· < ·)
      (fun state : CompletionState S => state.measure)) :=
    Nat.lt_wfRel.wf.onFun
  apply hw.mono
  intro next current hstep
  exact completionStep_measure_lt hstep

/-- Unless the executable library is already exact in the supplied direction,
finite attainment of the outer maximum supplies a certified decreasing repair
step.  No algorithmic oracle or choice of maximizer is hidden in the state. -/
theorem exact_or_exists_completionStep (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (state : CompletionState S) :
    (S.restrictPolicies state.library).bestValue μ = S.bestValue μ ∨
      ∃ next, CompletionStep S μ next state := by
  by_cases hexact :
      (S.restrictPolicies state.library).bestValue μ = S.bestValue μ
  · exact Or.inl hexact
  · right
    have hlower :
        (S.restrictPolicies state.library).bestValue μ < S.bestValue μ :=
      lt_of_le_of_ne (S.bestValue_restrictPolicies_le μ state.library) hexact
    have houter :
        (S.restrictPolicies state.library).bestValue μ <
          state.outer.support μ :=
      hlower.trans_le (state.outer.bestValue_le_support μ)
    rcases state.outer.exists_improving_insert_or_spurious_erase μ
        state.library houter with hinsert | herase
    · obtain ⟨policy, hmissing, himproves, hinsertValue⟩ := hinsert
      exact ⟨⟨state.library.insert policy, state.outer⟩,
        CompletionStep.insert state policy hmissing himproves⟩
    · obtain ⟨x, hx, hmax, hspurious, hnonempty, hcovered,
          hcard, hsupport⟩ := herase
      exact ⟨⟨state.library, state.outer.eraseSpurious x hspurious⟩,
        CompletionStep.erase state x hx hspurious⟩

/-- Finite trace of certified repairs, written in execution order from an
initial state to a terminal state. -/
inductive CompletionRun (S : ResponseSystem Ξ Policy) (μ : FinWeight Ξ) :
    CompletionState S → CompletionState S → Prop
  | refl (state : CompletionState S) : CompletionRun S μ state state
  | step {current next final : CompletionState S}
      (hstep : CompletionStep S μ next current)
      (hrun : CompletionRun S μ next final) :
      CompletionRun S μ current final

/-- **ZR-T76 finite completion.** From every certified finite outer/library
state there exists a finite sequence of omitted improving insertions and
spurious-candidate erasures ending with the exact directional value.  The
proof is well-founded induction on the explicit sum of remaining policies and
outer candidates; it is an existence theorem, not an executable maximization
oracle. -/
theorem exists_completionRun_to_exact (S : ResponseSystem Ξ Policy)
    (μ : FinWeight Ξ) (start : CompletionState S) :
    ∃ final, CompletionRun S μ start final ∧
      (S.restrictPolicies final.library).bestValue μ = S.bestValue μ := by
  refine (completionStep_wellFounded S μ).induction
    (C := fun current => ∃ final, CompletionRun S μ current final ∧
      (S.restrictPolicies final.library).bestValue μ = S.bestValue μ)
    start ?_
  intro current ih
  rcases exact_or_exists_completionStep S μ current with hexact | ⟨next, hstep⟩
  · exact ⟨current, CompletionRun.refl current, hexact⟩
  · obtain ⟨final, hrun, hfinal⟩ := ih next hstep
    exact ⟨final, CompletionRun.step hstep hrun, hfinal⟩

end FiniteOuterColumns

end

end ResponseSystem
end Zora
