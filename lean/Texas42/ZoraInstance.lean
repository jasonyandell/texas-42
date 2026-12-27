/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Zora.FiniteResponse
import Zora.Pivotal
import Zora.Threshold
import Texas42.Strategic

/-!
# Texas 42 — Zora response-system bridge

This file is the one-way adapter promised by
`03-ZORA-LEAN-PLAN.md`, section 15.  It does not reconstruct Texas 42 game
mechanics.  A finite family of strategy runs at one fixed `BeliefProc` state
is viewed as a Zora response system on the existing latent type.  Existing
finite PMFs become normalized Zora weights, and the resulting weighted and
best-response values are identified with the already-proved Texas 42
expectation and Bellman definitions.
-/

namespace Texas42

namespace FinPMF

variable {L : Type} [Fintype L] [DecidableEq L]

/-- The mass function of a Texas 42 finite PMF, regarded as a Zora finite
weight.  This is deliberately a one-way bridge: Zora weights need not be
normalized, whereas every `FinPMF` is. -/
def toZoraWeight (β : FinPMF L) : Zora.FinWeight L where
  mass := β.mass
  nonneg := β.nonneg

@[simp]
theorem toZoraWeight_mass (β : FinPMF L) (l : L) :
    β.toZoraWeight.mass l = β.mass l :=
  rfl

/-- The Zora weight induced by a Texas 42 PMF has total mass one. -/
@[simp]
theorem toZoraWeight_total (β : FinPMF L) :
    β.toZoraWeight.total = 1 :=
  β.total

/-- The normalization field of `FinPMF` is exactly Zora's derived
probability predicate. -/
theorem toZoraWeight_isProb (β : FinPMF L) :
    β.toZoraWeight.IsProb :=
  β.total

end FinPMF

namespace BeliefProc

variable {S A O L : Type}
variable [Fintype O] [DecidableEq O] [Fintype L] [DecidableEq L]

/-- Section-15 conceptual adapter: at a fixed process state and horizon, a
finite inhabited family of supplied latent response columns is a Zora
response system.  `P`, `n`, and `s` record the Texas 42 context; `run` is the
only response data, so the bridge cannot invent game mechanics. -/
noncomputable def toZora (_P : BeliefProc S A O L) (_n : ℕ) (_s : S)
    (Strategies : Type*) [Fintype Strategies] [Nonempty Strategies]
    (run : Strategies → L → ℚ) : Zora.ResponseSystem L Strategies :=
  ⟨run⟩

/-- The response system whose columns are the existing fixed-strategy latent
values at one horizon and viewer state. -/
noncomputable def fixedStrategySystem (P : BeliefProc S A O L) (n : ℕ)
    (s : S) (Strategies : Type*) [Fintype Strategies] [Nonempty Strategies]
    (realize : Strategies → (S → A)) : Zora.ResponseSystem L Strategies :=
  P.toZora n s Strategies fun strategy => P.latentVal (realize strategy) n s

end BeliefProc

namespace ZoraInstance

/-! ## Contract-threshold and pairwise-pivotal bridges -/

/-- Texas 42 contract success is exactly Zora success at the contract's
declared score threshold.  The score table is supplied rather than derived:
this adapter identifies the two existing predicates without inventing a game
mechanic that computes declaring-team points. -/
theorem scoreThreshold_eq_make {Ξ Strategy : Type*} (K : Contract)
    (scoreSystem : Zora.ScoreSystem Ξ Strategy) (strategy : Strategy)
    (ξ : Ξ) :
    (scoreSystem.atLeast K.threshold).succeeds strategy ξ ↔
      K.Makes (scoreSystem.score strategy ξ) :=
  Iff.rfl

section Pivotal

variable {Ξ Strategy : Type}
variable [Fintype Ξ] [DecidableEq Ξ]
variable [Fintype Strategy] [DecidableEq Strategy] [Nonempty Strategy]

/-- The Zora signed policy chord is exactly the difference of the existing
Texas 42 finite-PMF expectations for the two response columns. -/
theorem signedGap_eq_finPMF_exp_sub
    (responseSystem : Zora.ResponseSystem Ξ Strategy) (β : FinPMF Ξ)
    (ρ σ : Strategy) :
    responseSystem.signedGap β.toZoraWeight ρ σ =
      β.exp (responseSystem.response ρ) -
        β.exp (responseSystem.response σ) := by
  rw [responseSystem.signedGap_eq_weightedValue_sub]
  rfl

/-- Bridge target `pivotal_eq_existing_pairwise`: for Boolean strategy
responses, Zora's positive-minus-negative pivotal mass is precisely the
difference of the two pre-existing Texas 42 expectations. -/
theorem pivotal_eq_existing_pairwise
    (responseSystem : Zora.ResponseSystem Ξ Strategy)
    (hBoolean : responseSystem.IsBoolean) (β : FinPMF Ξ)
    (ρ σ : Strategy) :
    responseSystem.positivePivotalMass β.toZoraWeight ρ σ -
        responseSystem.negativePivotalMass β.toZoraWeight ρ σ =
      β.exp (responseSystem.response ρ) -
        β.exp (responseSystem.response σ) := by
  rw [← responseSystem.signedGap_eq_positive_sub_negative hBoolean]
  exact signedGap_eq_finPMF_exp_sub responseSystem β ρ σ

end Pivotal

variable {S A O L : Type}
variable [Fintype O] [DecidableEq O] [Fintype L] [DecidableEq L]

/-- Bridge target ZR/Texas42-weight: the adapter preserves each finite-PMF
coordinate definitionally. -/
@[simp]
theorem weight_eq_finPMF (β : FinPMF L) (l : L) :
    β.toZoraWeight.mass l = β.mass l :=
  rfl

/-- Bridge target ZR/Texas42-normalization: the induced Zora weight is a
probability weight. -/
theorem weight_isProb (β : FinPMF L) : β.toZoraWeight.IsProb :=
  β.toZoraWeight_isProb

/-- An explicitly nonempty finite class of Texas 42 strategies.  Its policy
type below contains exactly these strategies; no finiteness assumption is
made on the ambient function space `S → A`. -/
structure FiniteStrategyClass (S A : Type) [DecidableEq (S → A)] where
  members : Finset (S → A)
  nonempty : members.Nonempty

namespace FiniteStrategyClass

variable {S A : Type} [DecidableEq (S → A)]

/-- A Zora policy indexed by a finite Texas 42 strategy class. -/
abbrev Policy (C : FiniteStrategyClass S A) := {σ // σ ∈ C.members}

instance (C : FiniteStrategyClass S A) : Fintype C.Policy :=
  Fintype.ofFinset C.members (fun _ => Iff.rfl)

instance (C : FiniteStrategyClass S A) : Nonempty C.Policy :=
  ⟨⟨C.nonempty.choose, C.nonempty.choose_spec⟩⟩

end FiniteStrategyClass

/-- Weighted evaluation through the generic bridge is exactly the existing
finite-PMF expectation. -/
theorem weightedValue_eq_exp (P : BeliefProc S A O L) (n : ℕ) (s : S)
    (Strategies : Type*) [Fintype Strategies] [Nonempty Strategies]
    (run : Strategies → L → ℚ) (β : FinPMF L) (strategy : Strategies) :
    (P.toZora n s Strategies run).weightedValue β.toZoraWeight strategy =
      β.exp (run strategy) :=
  rfl

/-- Bridge target `fixedValue_eq`: a Zora weighted latent response is exactly
the already-proved belief-state Bellman value for that fixed strategy. -/
theorem fixedValue_eq (P : BeliefProc S A O L) (n : ℕ) (s : S)
    (Strategies : Type*) [Fintype Strategies] [Nonempty Strategies]
    (realize : Strategies → (S → A)) (β : FinPMF L)
    (strategy : Strategies) :
    (P.fixedStrategySystem n s Strategies realize).weightedValue
        β.toZoraWeight strategy =
      P.beliefVal (realize strategy) n s β := by
  change β.exp (P.latentVal (realize strategy) n s) =
    P.beliefVal (realize strategy) n s β
  exact (P.beliefVal_eq_exp_latentVal (realize strategy) n s β).symm

variable [DecidableEq (S → A)]

/-- The Zora response system indexed by exactly the members of one existing
finite strategy class. -/
noncomputable def finiteClassSystem (P : BeliefProc S A O L) (n : ℕ)
    (s : S) (C : FiniteStrategyClass S A) :
    Zora.ResponseSystem L C.Policy :=
  P.fixedStrategySystem n s C.Policy fun strategy => strategy.1

/-- The Zora maximum for a finite strategy class is its existing latent-value
`Finset.sup'`. -/
theorem bestResponse_latent_eq (P : BeliefProc S A O L) (n : ℕ) (s : S)
    (C : FiniteStrategyClass S A) (β : FinPMF L) :
    (finiteClassSystem P n s C).bestValue β.toZoraWeight =
      C.members.sup' C.nonempty (fun σ => β.exp (P.latentVal σ n s)) := by
  apply le_antisymm
  · obtain ⟨strategy, hstrategy⟩ :=
      (finiteClassSystem P n s C).exists_weightedValue_eq_bestValue
        β.toZoraWeight
    rw [← hstrategy]
    change β.exp (P.latentVal strategy.1 n s) ≤
      C.members.sup' C.nonempty (fun σ => β.exp (P.latentVal σ n s))
    exact Finset.le_sup' (fun σ => β.exp (P.latentVal σ n s))
      strategy.property
  · apply Finset.sup'_le C.nonempty
    intro σ hσ
    let strategy : C.Policy := ⟨σ, hσ⟩
    have hvalue :
        (finiteClassSystem P n s C).weightedValue
            β.toZoraWeight strategy = β.exp (P.latentVal σ n s) :=
      rfl
    rw [← hvalue]
    exact (finiteClassSystem P n s C).weightedValue_le_bestValue
      β.toZoraWeight strategy

/-- Bridge target `bestResponse_eq`: Zora's finite-policy maximum is exactly
the existing finite-class `BeliefProc.beliefVal` best response. -/
theorem bestResponse_eq (P : BeliefProc S A O L) (n : ℕ) (s : S)
    (C : FiniteStrategyClass S A) (β : FinPMF L) :
    (finiteClassSystem P n s C).bestValue β.toZoraWeight =
      C.members.sup' C.nonempty (fun σ => P.beliefVal σ n s β) := by
  rw [bestResponse_latent_eq P n s C β]
  exact P.bestResponse_eq C.members C.nonempty n s β

#print axioms scoreThreshold_eq_make
#print axioms signedGap_eq_finPMF_exp_sub
#print axioms pivotal_eq_existing_pairwise

end ZoraInstance

end Texas42
