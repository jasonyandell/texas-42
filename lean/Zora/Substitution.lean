import Zora.Bellman

/-!
# Exact continuation substitution

This module proves theorem-ledger rows ZR-T69--T70 with an explicit
continuation interface.  Substitution is never justified by equality of one
scalar value: each policy is translated in both directions with pointwise
equality of its complete response vector.  Consequently every finite weight
direction is preserved.
-/

namespace Zora

/-- A response-preserving interface between two continuation systems.  The
maps need not be inverse on policy syntax; the load-bearing requirement is that
every policy response can be materialized on the other side, in both
directions. -/
structure ContinuationInterface {Ξ Original Replacement : Type*}
    (S : ResponseSystem Ξ Original) (T : ResponseSystem Ξ Replacement) where
  forward : Original → Replacement
  backward : Replacement → Original
  forward_response : ∀ policy ξ,
    T.response (forward policy) ξ = S.response policy ξ
  backward_response : ∀ policy ξ,
    S.response (backward policy) ξ = T.response policy ξ

namespace ContinuationInterface

variable {Ξ Original Replacement Third : Type*}
variable {S : ResponseSystem Ξ Original}
variable {T : ResponseSystem Ξ Replacement}
variable {U : ResponseSystem Ξ Third}

/-- Identity continuation interface. -/
def refl (S : ResponseSystem Ξ Original) : ContinuationInterface S S where
  forward := id
  backward := id
  forward_response _ _ := rfl
  backward_response _ _ := rfl

/-- Response-preserving continuation substitution composes. -/
def trans (I : ContinuationInterface S T) (J : ContinuationInterface T U) :
    ContinuationInterface S U where
  forward policy := J.forward (I.forward policy)
  backward policy := I.backward (J.backward policy)
  forward_response policy ξ :=
    (J.forward_response (I.forward policy) ξ).trans
      (I.forward_response policy ξ)
  backward_response policy ξ :=
    (I.backward_response (J.backward policy) ξ).trans
      (J.backward_response policy ξ)

/-- Forward policy transport preserves its value for every finite weight. -/
theorem weightedValue_forward [Fintype Ξ]
    (I : ContinuationInterface S T) (μ : FinWeight Ξ) (policy : Original) :
    T.weightedValue μ (I.forward policy) = S.weightedValue μ policy := by
  apply Finset.sum_congr rfl
  intro ξ _
  rw [I.forward_response]

/-- Backward policy transport preserves its value for every finite weight. -/
theorem weightedValue_backward [Fintype Ξ]
    (I : ContinuationInterface S T) (μ : FinWeight Ξ)
    (policy : Replacement) :
    S.weightedValue μ (I.backward policy) = T.weightedValue μ policy := by
  apply Finset.sum_congr rfl
  intro ξ _
  rw [I.backward_response]

/-- **ZR-T69.** A response-preserving continuation interface preserves the
exact best value in every weight direction.  This is the safe substitution
theorem: its premise is full response equality, not a value equality at one
belief. -/
theorem bestValue_eq [Fintype Ξ] [DecidableEq Ξ]
    [Fintype Original] [DecidableEq Original] [Nonempty Original]
    [Fintype Replacement] [DecidableEq Replacement] [Nonempty Replacement]
    (I : ContinuationInterface S T) (μ : FinWeight Ξ) :
    S.bestValue μ = T.bestValue μ := by
  apply le_antisymm
  · obtain ⟨policy, hpolicy⟩ := S.exists_weightedValue_eq_bestValue μ
    rw [← hpolicy, ← I.weightedValue_forward μ policy]
    exact T.weightedValue_le_bestValue μ (I.forward policy)
  · obtain ⟨policy, hpolicy⟩ := T.exists_weightedValue_eq_bestValue μ
    rw [← hpolicy, ← I.weightedValue_backward μ policy]
    exact S.weightedValue_le_bestValue μ (I.backward policy)

/-- One focal ancestor preserves a continuation interface action by action. -/
def focal {Action : Type*} [DecidableEq Ξ] (live : Finset Ξ)
    (OriginalPolicy ReplacementPolicy : Action → Type*)
    (original : (a : Action) → ResponseSystem Ξ (OriginalPolicy a))
    (replacement : (a : Action) → ResponseSystem Ξ (ReplacementPolicy a))
    (I : ∀ a, ContinuationInterface (original a) (replacement a)) :
    ContinuationInterface
      (ResponseTree.focalSystem live OriginalPolicy original)
      (ResponseTree.focalSystem live ReplacementPolicy replacement) where
  forward ap := ⟨ap.1, (I ap.1).forward ap.2⟩
  backward ap := ⟨ap.1, (I ap.1).backward ap.2⟩
  forward_response ap ξ := by
    by_cases hξ : ξ ∈ live
    · simp only [ResponseTree.focalSystem, ResponseTree.maskedResponse, hξ,
        if_true]
      exact (I ap.1).forward_response ap.2 ξ
    · simp [ResponseTree.focalSystem, ResponseTree.maskedResponse, hξ]
  backward_response ap ξ := by
    by_cases hξ : ξ ∈ live
    · simp only [ResponseTree.focalSystem, ResponseTree.maskedResponse, hξ,
        if_true]
      exact (I ap.1).backward_response ap.2 ξ
    · simp [ResponseTree.focalSystem, ResponseTree.maskedResponse, hξ]

/-- Focal ancestors preserve exact value after pointwise continuation
substitution in every action child. -/
theorem focal_bestValue_eq {Action : Type*} [Fintype Ξ] [DecidableEq Ξ]
    [Fintype Action] [DecidableEq Action] [Nonempty Action]
    (live : Finset Ξ) (OriginalPolicy ReplacementPolicy : Action → Type*)
    [∀ a, Fintype (OriginalPolicy a)] [∀ a, DecidableEq (OriginalPolicy a)]
    [∀ a, Nonempty (OriginalPolicy a)]
    [∀ a, Fintype (ReplacementPolicy a)]
    [∀ a, DecidableEq (ReplacementPolicy a)]
    [∀ a, Nonempty (ReplacementPolicy a)]
    (original : (a : Action) → ResponseSystem Ξ (OriginalPolicy a))
    (replacement : (a : Action) → ResponseSystem Ξ (ReplacementPolicy a))
    (I : ∀ a, ContinuationInterface (original a) (replacement a))
    (μ : FinWeight Ξ) :
    (ResponseTree.focalSystem live OriginalPolicy original).bestValue μ =
      (ResponseTree.focalSystem live ReplacementPolicy replacement).bestValue μ :=
  (focal live OriginalPolicy ReplacementPolicy original replacement I).bestValue_eq μ

/-- Simultaneous public-frontier substitution.  A public policy is already a
dependent product of independent branch policies, so pointwise interfaces on
the prefix-incomparable public branches paste into one parent interface. -/
def publicFrontier {Observation : Type*} [DecidableEq Ξ]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (OriginalPolicy ReplacementPolicy : Observation → Type*)
    (original : (o : Observation) → ResponseSystem Ξ (OriginalPolicy o))
    (replacement : (o : Observation) → ResponseSystem Ξ (ReplacementPolicy o))
    (I : ∀ o, ContinuationInterface (original o) (replacement o)) :
    ContinuationInterface
      (ResponseTree.publicSystem live obs OriginalPolicy original)
      (ResponseTree.publicSystem live obs ReplacementPolicy replacement) where
  forward select o := (I o).forward (select o)
  backward select o := (I o).backward (select o)
  forward_response select ξ := by
    by_cases hξ : ξ ∈ live
    · simp only [ResponseTree.publicSystem, hξ, if_true]
      exact (I (obs ξ)).forward_response (select (obs ξ)) ξ
    · simp [ResponseTree.publicSystem, hξ]
  backward_response select ξ := by
    by_cases hξ : ξ ∈ live
    · simp only [ResponseTree.publicSystem, hξ, if_true]
      exact (I (obs ξ)).backward_response (select (obs ξ)) ξ
    · simp [ResponseTree.publicSystem, hξ]

/-- **ZR-T70.** Simultaneously replacing every branch of a public,
prefix-incomparable frontier by a response-equivalent continuation preserves
the parent value for every finite weight. -/
theorem public_frontier_bestValue_eq {Observation : Type*}
    [Fintype Ξ] [DecidableEq Ξ]
    [Fintype Observation] [DecidableEq Observation]
    (live : Finset Ξ) (obs : Ξ → Observation)
    (OriginalPolicy ReplacementPolicy : Observation → Type*)
    [∀ o, Fintype (OriginalPolicy o)]
    [∀ o, DecidableEq (OriginalPolicy o)]
    [∀ o, Nonempty (OriginalPolicy o)]
    [∀ o, Fintype (ReplacementPolicy o)]
    [∀ o, DecidableEq (ReplacementPolicy o)]
    [∀ o, Nonempty (ReplacementPolicy o)]
    (original : (o : Observation) → ResponseSystem Ξ (OriginalPolicy o))
    (replacement : (o : Observation) → ResponseSystem Ξ (ReplacementPolicy o))
    (I : ∀ o, ContinuationInterface (original o) (replacement o))
    (μ : FinWeight Ξ) :
    (ResponseTree.publicSystem live obs OriginalPolicy original).bestValue μ =
      (ResponseTree.publicSystem live obs ReplacementPolicy replacement).bestValue μ := by
  classical
  exact (publicFrontier live obs OriginalPolicy ReplacementPolicy
    original replacement I).bestValue_eq μ

#print axioms weightedValue_forward
#print axioms weightedValue_backward
#print axioms bestValue_eq
#print axioms focal_bestValue_eq
#print axioms public_frontier_bestValue_eq

end ContinuationInterface

end Zora
