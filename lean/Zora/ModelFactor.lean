import Mathlib

/-!
# Finite model-factor algebra

This file isolates two exact, game-independent facts about unnormalized finite
weights.  A factorized hand/type weight remains factorized after a seat-local
observation, with only the acting seat's factor changed.  A possibly correlated
profile prior is represented without any independence assumption by treating
the complete profile as one finite mixture index.

No normalization or conditioning operation is used here.  Consequently the
results remain valid when the evidence mass is zero; a later normalized
posterior theorem must carry an explicit positive-evidence hypothesis.
-/

namespace Zora

/-! ## Seat-local factor update -/

/-- A nonnegative unnormalized weight with a global physical factor and one
hand/type factor per seat.

`cover` may be the indicator of a disjoint legal cover, as in Zora formal
specification v0.1, §28.  Allowing an arbitrary nonnegative physical factor is
slightly more general and does not change the factor-update theorem.
-/
structure SeatFactorWeight (Seat Hand Kind : Type*) where
  cover : (Seat → Hand) → ℚ
  factor : Seat → Hand → Kind → ℚ
  cover_nonneg : ∀ hands, 0 ≤ cover hands
  factor_nonneg : ∀ seat hand kind, 0 ≤ factor seat hand kind

namespace SeatFactorWeight

variable {Seat Hand Kind : Type*}

/-- The exact unnormalized mass of one complete hand/type assignment
(Zora formal specification v0.1, §28). -/
def mass [Fintype Seat] (W : SeatFactorWeight Seat Hand Kind)
    (hands : Seat → Hand) (kinds : Seat → Kind) : ℚ :=
  W.cover hands * ∏ seat, W.factor seat (hands seat) (kinds seat)

/-- Unnormalized Bayes multiplication by one seat-local public-action
likelihood.  No normalization is performed.

This is the posterior numerator from Zora formal specification v0.1, §28 and
the construction used in theorem-ledger row ZR-T65.
-/
def observe [DecidableEq Seat]
    (W : SeatFactorWeight Seat Hand Kind) (actor : Seat)
    (likelihood : Hand → Kind → ℚ)
    (likelihood_nonneg : ∀ hand kind, 0 ≤ likelihood hand kind) :
    SeatFactorWeight Seat Hand Kind where
  cover := W.cover
  factor seat hand kind :=
    W.factor seat hand kind *
      (if seat = actor then likelihood hand kind else 1)
  cover_nonneg := W.cover_nonneg
  factor_nonneg seat hand kind := by
    apply mul_nonneg (W.factor_nonneg seat hand kind)
    split
    · exact likelihood_nonneg hand kind
    · exact zero_le_one

/-- A seat-local observation leaves the global physical factor unchanged
(ZR-T65, Zora formal specification v0.1, §28). -/
@[simp]
theorem observe_cover [DecidableEq Seat]
    (W : SeatFactorWeight Seat Hand Kind) (actor : Seat)
    (likelihood : Hand → Kind → ℚ)
    (likelihood_nonneg : ∀ hand kind, 0 ≤ likelihood hand kind) :
    (W.observe actor likelihood likelihood_nonneg).cover = W.cover :=
  rfl

/-- A seat-local observation multiplies the acting seat's factor by its exact
likelihood (ZR-T65, Zora formal specification v0.1, §28). -/
@[simp]
theorem observe_factor_self [DecidableEq Seat]
    (W : SeatFactorWeight Seat Hand Kind)
    (actor : Seat) (likelihood : Hand → Kind → ℚ)
    (likelihood_nonneg : ∀ hand kind, 0 ≤ likelihood hand kind)
    (hand : Hand) (kind : Kind) :
    (W.observe actor likelihood likelihood_nonneg).factor actor hand kind =
      W.factor actor hand kind * likelihood hand kind := by
  simp [observe]

/-- A seat-local observation leaves every nonacting seat factor unchanged
(ZR-T65, Zora formal specification v0.1, §28). -/
@[simp]
theorem observe_factor_of_ne [DecidableEq Seat]
    (W : SeatFactorWeight Seat Hand Kind)
    (actor seat : Seat) (hseat : seat ≠ actor)
    (likelihood : Hand → Kind → ℚ)
    (likelihood_nonneg : ∀ hand kind, 0 ≤ likelihood hand kind)
    (hand : Hand) (kind : Kind) :
    (W.observe actor likelihood likelihood_nonneg).factor seat hand kind =
      W.factor seat hand kind := by
  simp [observe, hseat]

/-- **ZR-T65.** Exact unnormalized hand/type posterior closure: multiplying a
factorized weight by the likelihood of an action from `actor` is exactly the
factorized weight obtained by multiplying only `actor`'s local factor.

This is an algebraic posterior-numerator identity.  It assumes the displayed
factorization; it does not claim that an arbitrary correlated type law factors
by seat, and it does not perform undefined zero-evidence normalization (Zora
formal specification v0.1, theorem target 28.1).
-/
theorem observe_mass [Fintype Seat] [DecidableEq Seat]
    (W : SeatFactorWeight Seat Hand Kind) (actor : Seat)
    (likelihood : Hand → Kind → ℚ)
    (likelihood_nonneg : ∀ hand kind, 0 ≤ likelihood hand kind)
    (hands : Seat → Hand) (kinds : Seat → Kind) :
    (W.observe actor likelihood likelihood_nonneg).mass hands kinds =
      W.mass hands kinds * likelihood (hands actor) (kinds actor) := by
  classical
  simp only [mass, observe]
  rw [Finset.prod_mul_distrib]
  simp
  ring

end SeatFactorWeight

/-! ## Correlated complete-profile mixture -/

/-- A finite mixture indexed by complete persistent type profiles.

The profile index is deliberately opaque: `prior` is an arbitrary nonnegative
weight on whole profiles, not a product of seat marginals.  Thus this structure
represents correlated profile laws without inserting an independence
assumption (Zora formal specification v0.1, §28, correlated-types boundary).
-/
structure CorrelatedProfileWeight (Profile Physical : Type*) where
  prior : Profile → ℚ
  physical : Profile → Physical → ℚ
  prior_nonneg : ∀ profile, 0 ≤ prior profile
  physical_nonneg : ∀ profile state, 0 ≤ physical profile state

namespace CorrelatedProfileWeight

variable {Profile Physical : Type*}

/-- Joint mass on the complete-profile/physical-state latent product
(ZR-T66, Zora formal specification v0.1, §28). -/
def jointMass (W : CorrelatedProfileWeight Profile Physical)
    (x : Profile × Physical) : ℚ :=
  W.prior x.1 * W.physical x.1 x.2

/-- Every represented joint mass is nonnegative. -/
theorem jointMass_nonneg (W : CorrelatedProfileWeight Profile Physical)
    (x : Profile × Physical) : 0 ≤ W.jointMass x :=
  mul_nonneg (W.prior_nonneg x.1) (W.physical_nonneg x.1 x.2)

/-- **ZR-T66 (mass form).** The total joint mass of a correlated complete-profile
model is exactly the mixture of its profile-indexed physical masses.

No factorization of `prior` across seats is present or required (Zora formal
specification v0.1, §28, correlated-types boundary).
-/
theorem total_jointMass_eq_profile_mixture
    [Fintype Profile] [Fintype Physical]
    (W : CorrelatedProfileWeight Profile Physical) :
    (∑ x : Profile × Physical, W.jointMass x) =
      ∑ profile, W.prior profile * ∑ state, W.physical profile state := by
  classical
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro profile _
  simp only [jointMass]
  rw [Finset.mul_sum]

/-- **ZR-T66 (response form).** Exact correlated-profile representation and sum
rearrangement: evaluating a response on the joint latent product equals a
finite mixture of profile-indexed physical response values.

The response may depend on the entire persistent profile.  Hence this theorem
does not hide either seatwise independence or action-wise resampling (Zora
formal specification v0.1, §28; theorem-ledger row ZR-T66).
-/
theorem jointValue_eq_profile_mixture
    [Fintype Profile] [Fintype Physical]
    (W : CorrelatedProfileWeight Profile Physical)
    (response : Profile → Physical → ℚ) :
    (∑ x : Profile × Physical, W.jointMass x * response x.1 x.2) =
      ∑ profile, W.prior profile *
        ∑ state, W.physical profile state * response profile state := by
  classical
  rw [Fintype.sum_prod_type]
  apply Finset.sum_congr rfl
  intro profile _
  simp only [jointMass]
  rw [Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro state _
  ring

end CorrelatedProfileWeight

#print axioms SeatFactorWeight.observe_cover
#print axioms SeatFactorWeight.observe_factor_self
#print axioms SeatFactorWeight.observe_factor_of_ne
#print axioms SeatFactorWeight.observe_mass
#print axioms CorrelatedProfileWeight.jointMass_nonneg
#print axioms CorrelatedProfileWeight.total_jointMass_eq_profile_mixture
#print axioms CorrelatedProfileWeight.jointValue_eq_profile_mixture

end Zora
