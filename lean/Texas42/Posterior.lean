/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.CapacitySampler
import Mathlib.Analysis.SpecialFunctions.Log.ENNRealLogExp

/-!
# Texas 42 — what moves a posterior, and what does not (PA-E04–PA-E06)

Math §§8.4, 8.5, 8.7. With no action likelihood, a uniform deal gives a
uniform belief on the remainder fiber (PA-E04). Any policy model tilts that
law by the history likelihood and by nothing else (PA-E05). A forced action
has likelihood one, so it tilts nothing (PA-E06).
-/

namespace Texas42

namespace FinPMF

variable {α β : Type} [Fintype α] [DecidableEq α] [Fintype β] [DecidableEq β]

/-- Conditioning depends only on the products `prior · likelihood`. -/
theorem condition_congr {p : FinPMF α} {L M : α → ℚ} {hL : ∀ a, 0 ≤ L a}
    {hM : ∀ a, 0 ≤ M a} {hZ : 0 < ∑ a, p.mass a * L a}
    {hW : 0 < ∑ a, p.mass a * M a} (h : ∀ a, p.mass a * L a = p.mass a * M a) :
    p.condition L hL hZ = p.condition M hM hW := by
  apply ext
  funext a
  simp only [condition, h]

/-- PA-E04 (latent state, Math §8.4): evidence about `f a` alone may be
applied before or after marginalizing onto `f`. -/
theorem map_condition_comp (p : FinPMF α) (f : α → β) (L : β → ℚ)
    (hL : ∀ b, 0 ≤ L b) (hZ : 0 < ∑ a, p.mass a * L (f a))
    (hW : 0 < ∑ b, (p.map f).mass b * L b) :
    (p.condition (fun a => L (f a)) (fun a => hL (f a)) hZ).map f
      = (p.map f).condition L hL hW := by
  have fiber (b : β) : ∑ a ∈ Finset.univ.filter (fun a => f a = b), p.mass a * L (f a)
      = (∑ a ∈ Finset.univ.filter (fun a => f a = b), p.mass a) * L b := by
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun a ha => by rw [(Finset.mem_filter.mp ha).2]
  have evidence : ∑ b, (p.map f).mass b * L b = ∑ a, p.mass a * L (f a) := by
    simp only [map, ← fiber]
    exact Finset.sum_fiberwise _ _ _
  apply ext
  funext b
  simp only [condition, evidence]
  simp only [map, ← Finset.sum_div, fiber]

/-- PA-E04 (the counting step of Math §8.4): a law constant on `T` and zero
elsewhere, pushed along a map that is a bijection from `T` to `S`, is uniform
on `S`. -/
theorem map_uniform {q : FinPMF α} {f : α → β} {T : α → Prop} {S : Finset β} {c : ℚ}
    (const : ∀ a, T a → q.mass a = c) (off : ∀ a, ¬ T a → q.mass a = 0)
    (inj : ∀ a b, T a → T b → f a = f b → a = b)
    (onto : ∀ b, b ∈ S ↔ ∃ a, T a ∧ f a = b) (b : β) :
    (q.map f).mass b = if b ∈ S then 1 / (S.card : ℚ) else 0 := by
  have value (b : β) : (q.map f).mass b = if b ∈ S then c else 0 := by
    simp only [map]
    split
    · rename_i hb
      obtain ⟨a, ha, rfl⟩ := (onto b).mp hb
      rw [Finset.sum_eq_single_of_mem a (by simp), const a ha]
      intro x hx ne
      exact off x fun hT => ne (inj x a hT ha (Finset.mem_filter.mp hx).2)
    · rename_i hb
      refine Finset.sum_eq_zero fun a ha => off a fun hT => hb ?_
      exact (onto b).mpr ⟨a, hT, (Finset.mem_filter.mp ha).2⟩
  have total := (q.map f).total
  simp only [value, Finset.sum_ite_mem, Finset.univ_inter, Finset.sum_const,
    nsmul_eq_mul] at total
  rw [value, eq_one_div_of_mul_eq_one_right total]

/-- PA-E05: the exponential of a log-likelihood, with `log 0 = -∞`
(Math §8.5), returns the likelihood. -/
theorem exp_log_likelihood {x : ℚ} (hx : 0 ≤ x) :
    (EReal.exp (ENNReal.log (ENNReal.ofReal (x : ℝ)))).toReal = x := by
  rw [ENNReal.exp_log, ENNReal.toReal_ofReal (by exact_mod_cast hx)]

/-- PA-E05 (BEL-08, Math §8.5) on any finite world domain, inherited latent
state included: let `u` be the prior restricted by the rule indicator `R`.
The Bayes posterior is `u · e^g / Σ u · e^g` with `g = log L`. -/
theorem exponential_tilt (p : FinPMF α) (R L : α → ℚ) (hR : ∀ a, 0 ≤ R a)
    (hL : ∀ a, 0 ≤ L a) (hZR : 0 < ∑ a, p.mass a * R a)
    (hZ : 0 < ∑ a, p.mass a * (R a * L a)) (a : α) :
    let g := fun a => ENNReal.log (ENNReal.ofReal (L a : ℝ))
    let u := p.condition R hR hZR
    (((p.condition (fun a => R a * L a) (fun a => mul_nonneg (hR a) (hL a)) hZ).mass a : ℚ) : ℝ)
      = u.mass a * (EReal.exp (g a)).toReal
        / ∑ b, (u.mass b : ℝ) * (EReal.exp (g b)).toReal := by
  have tilted : ∑ b, (p.condition R hR hZR).mass b * L b
      = (∑ b, p.mass b * (R b * L b)) / ∑ b, p.mass b * R b := by
    rw [Finset.sum_div]
    exact Finset.sum_congr rfl fun b _ => by simp only [condition]; ring
  have hW : 0 < ∑ b, (p.condition R hR hZR).mass b * L b := tilted ▸ div_pos hZ hZR
  intro g u
  simp only [g, exp_log_likelihood (hL _)]
  rw [condition_mul p R L hR hL hZR hZ hW]
  simp only [condition, u]
  push_cast
  rfl

/-- PA-E05: posterior odds are prior odds times the likelihood ratio,
cross-multiplied so that no denominator needs a side condition. -/
theorem condition_odds (p : FinPMF α) (L : α → ℚ) (hL : ∀ a, 0 ≤ L a)
    (hZ : 0 < ∑ a, p.mass a * L a) (a b : α) :
    (p.condition L hL hZ).mass a * (p.mass b * L b)
      = (p.condition L hL hZ).mass b * (p.mass a * L a) := by
  simp only [condition]
  ring

end FinPMF

namespace CellSys

variable {H α : Type} [Fintype H] [DecidableEq H] [Fintype α] [DecidableEq α]
  {C : CellSys H α} {q : FinPMF (H → Finset α)} {d : α} {s : H}

open private branch_card from Texas42.CapacityCount in
/-- PA-E04 (BEL-07A) for any cell system: under the uniform fiber law a
candidate holds `d` with probability successor count over fiber count. -/
theorem holder_marginal
    (uniform : ∀ A, q.mass A = if C.IsWorld A then 1 / (C.assignments.card : ℚ) else 0)
    (hd : d ∈ C.pool) (hs : s ∈ C.candidates d) :
    ∑ A with d ∈ A s, q.mass A = ((C.force d s).assignments.card : ℚ) / C.assignments.card := by
  simp only [uniform, ← mem_assignments]
  rw [← branch_card hd hs, ← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul,
    mul_one_div, Finset.filter_filter]
  congr 3
  ext A
  simp [and_comm]

/-- PA-E04 (BEL-07A) for any cell system: other seats hold `d` with
probability zero. -/
theorem holder_marginal_zero
    (uniform : ∀ A, q.mass A = if C.IsWorld A then 1 / (C.assignments.card : ℚ) else 0)
    (hs : s ∉ C.candidates d) : ∑ A with d ∈ A s, q.mass A = 0 := by
  refine Finset.sum_eq_zero fun A hA => ?_
  rw [uniform, if_neg]
  intro hw
  have hdA := (Finset.mem_filter.mp hA).2
  exact hs (Finset.mem_filter.mpr ⟨Finset.mem_univ _, (hw.1 s).1 hdA,
    (hw.1 s).2 ▸ Finset.card_pos.mpr ⟨d, hdA⟩⟩)

end CellSys

/-! ## PA-E04 — physics-only belief (Math §8.4) -/

/-- PA-E04: the physics-only weight. The discretionary likelihood is left
out and only rule compatibility remains. -/
def physicsWeight (v : ViewerCtx) (K : Contract) (ds : List Domino) (ω : Deal) : ℚ :=
  if v.Compatible K ds ω then 1 else 0

theorem physicsWeight_nonneg (v : ViewerCtx) (K : Contract) (ds : List Domino)
    (ω : Deal) : 0 ≤ physicsWeight v K ds ω := by
  unfold physicsWeight
  split_ifs <;> norm_num

/-- PA-E04: the normalized rule-only restriction `ν_phys` of the deal prior. -/
noncomputable def physicsPosterior (prior : FinPMF Deal) (v : ViewerCtx) (K : Contract)
    (ds : List Domino) (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) :
    FinPMF Deal :=
  prior.condition (physicsWeight v K ds) (physicsWeight_nonneg v K ds) hZ

/-- PA-E04's premise: the prior gives equal mass to every deal consistent
with the viewer's initial hand. It says nothing about the other deals. -/
def UniformGivenHand (prior : FinPMF Deal) (v : ViewerCtx) : Prop :=
  ∀ ω₁ ω₂ : Deal, ω₁.hands v.viewer = v.hand0 → ω₂.hands v.viewer = v.hand0 →
    prior.mass ω₁ = prior.mass ω₂

/-- The baseline law, uniform over all deals, meets PA-E04's premise at
every seat and hand. -/
theorem uniformGivenHand_of_uniform {prior : FinPMF Deal}
    (h : ∀ ω, prior.mass ω = 1 / Fintype.card Deal) (v : ViewerCtx) :
    UniformGivenHand prior v := fun ω₁ ω₂ _ _ => (h ω₁).trans (h ω₂).symm

/-- Positive evidence exhibits a compatible deal. -/
theorem exists_compatible_of_evidence {prior : FinPMF Deal} {v : ViewerCtx}
    {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) :
    ∃ ω, v.Compatible K ds ω ∧ 0 < prior.mass ω := by
  obtain ⟨ω, _, h⟩ := Finset.exists_ne_zero_of_sum_ne_zero hZ.ne'
  refine ⟨ω, ?_, (prior.nonneg ω).lt_of_ne' (left_ne_zero_of_mul h)⟩
  by_contra hc
  exact h (by simp [physicsWeight, hc])

/-- PA-E04 (**BEL-07**, Math §8.4): if the prior is uniform given the
viewer's hand, the physics-only belief is uniform on the exact remainder
fiber. Positive evidence already supplies the legal prefix. -/
theorem physics_belief_uniform {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v) {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) (A : Seat → Finset Domino) :
    ((physicsPosterior prior v K ds hZ).map (v.remainder K ds)).mass A
      = if (v.cellSys (PubState.replay K ds)).IsWorld A
        then 1 / ((v.cellSys (PubState.replay K ds)).assignments.card : ℚ) else 0 := by
  obtain ⟨ω, hω, _⟩ := exists_compatible_of_evidence hZ
  simp only [← CellSys.mem_assignments]
  refine FinPMF.map_uniform (T := v.Compatible K ds)
    (c := prior.mass ω / ∑ ω, prior.mass ω * physicsWeight v K ds ω) ?_ ?_ ?_ ?_ A
  · intro ω' h
    simp only [physicsPosterior, FinPMF.condition]
    rw [uniform ω' ω h.1 hω.1]
    simp [physicsWeight, h]
  · intro ω' h
    simp [physicsPosterior, FinPMF.condition, physicsWeight, h]
  · exact fun _ _ h₁ h₂ => v.remainder_injective K ds h₁ h₂
  · intro B
    rw [CellSys.mem_assignments, ← v.isWorld_iff_cellSys]
    exact v.losslessness ω K hω.1 hω.2 B

/-- PA-E04 with inherited latent state `Z`: only the deal marginal of the
joint prior has to be uniform (Math §8.4's stated premise). -/
theorem physics_belief_uniform_latent {Z : Type} [Fintype Z] [DecidableEq Z]
    {prior : FinPMF (Deal × Z)} {v : ViewerCtx}
    (uniform : UniformGivenHand (prior.map Prod.fst) v) {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ξ, prior.mass ξ * physicsWeight v K ds ξ.1)
    (hW : 0 < ∑ ω, (prior.map Prod.fst).mass ω * physicsWeight v K ds ω)
    (A : Seat → Finset Domino) :
    (((prior.condition (fun ξ => physicsWeight v K ds ξ.1)
        (fun ξ => physicsWeight_nonneg v K ds ξ.1) hZ).map Prod.fst).map
        (v.remainder K ds)).mass A
      = if (v.cellSys (PubState.replay K ds)).IsWorld A
        then 1 / ((v.cellSys (PubState.replay K ds)).assignments.card : ℚ) else 0 := by
  rw [FinPMF.map_condition_comp prior Prod.fst (physicsWeight v K ds)
    (physicsWeight_nonneg v K ds) hZ hW]
  exact physics_belief_uniform uniform hW A

/-- PA-E04 (world-constant likelihood): a policy model that gives every
compatible deal the same history likelihood leaves the physics-only
posterior unchanged. -/
theorem posterior_eq_physics {prior : FinPMF Deal} {v : ViewerCtx}
    {π : Seat → PolicyKernel} {hπ : ∀ s v P d, 0 ≤ π s v P d}
    {K : Contract} {ds : List Domino} {c : ℚ}
    (const : ∀ ω, v.Compatible K ds ω →
      likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) ds = c)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω)
    (hP : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) :
    posterior prior v π hπ K ds hZ = physicsPosterior prior v K ds hP := by
  have scale (ω : Deal) : bayesWeight v π K ds ω = physicsWeight v K ds ω * c := by
    unfold bayesWeight physicsWeight
    split
    · rename_i h
      rw [const ω h]
    · simp
  have sum : ∑ ω, prior.mass ω * bayesWeight v π K ds ω
      = (∑ ω, prior.mass ω * physicsWeight v K ds ω) * c := by
    rw [Finset.sum_mul]
    exact Finset.sum_congr rfl fun ω _ => by rw [scale, mul_assoc]
  have hc : c ≠ 0 := by
    rintro rfl
    rw [sum, mul_zero] at hZ
    exact hZ.false
  apply FinPMF.ext
  funext ω
  simp only [posterior, physicsPosterior, FinPMF.condition]
  rw [sum, scale, ← mul_assoc, mul_div_mul_right _ _ hc]

/-- PA-E04: with a uniform prior and a world-constant likelihood, the
physical belief itself is uniform on the fiber. -/
theorem physicalBelief_uniform {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v)
    {π : Seat → PolicyKernel} {hπ : ∀ s v P d, 0 ≤ π s v P d}
    {K : Contract} {ds : List Domino} {c : ℚ}
    (const : ∀ ω, v.Compatible K ds ω →
      likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) ds = c)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω)
    (hP : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) (A : Seat → Finset Domino) :
    (physicalBelief prior v π hπ K ds hZ).mass A
      = if (v.cellSys (PubState.replay K ds)).IsWorld A
        then 1 / ((v.cellSys (PubState.replay K ds)).assignments.card : ℚ) else 0 := by
  unfold physicalBelief
  rw [posterior_eq_physics const hZ hP]
  exact physics_belief_uniform uniform hP A

/-- PA-E04 (**BEL-07A**, sampler half): the count-ratio sampler of Math §7.8
samples the physics-only belief exactly, in any tile order. -/
theorem physics_belief_eq_sampler {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v) {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) {ts : List Domino}
    (hn : ts.Nodup) (hp : ts.toFinset = (v.cellSys (PubState.replay K ds)).pool)
    (hf : (v.cellSys (PubState.replay K ds)).Feasible) :
    (physicsPosterior prior v K ds hZ).map (v.remainder K ds)
      = CellSys.sampler hn hp hf := by
  apply FinPMF.ext
  funext A
  rw [physics_belief_uniform uniform]
  exact (CellSys.pathMass_eq hn hp A).symm

/-- PA-E04 (**BEL-07A**, holder half): the physics-only probability that seat
`s` holds the unseen tile `d` is the successor count over the fiber count.
A seat that cannot take `d` has probability zero
(`physics_holder_marginal_zero`). -/
theorem physics_holder_marginal {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v) {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) {d : Domino} {s : Seat}
    (hd : d ∈ (v.cellSys (PubState.replay K ds)).pool)
    (hs : s ∈ (v.cellSys (PubState.replay K ds)).candidates d) :
    ∑ A with d ∈ A s, ((physicsPosterior prior v K ds hZ).map (v.remainder K ds)).mass A
      = (((v.cellSys (PubState.replay K ds)).force d s).assignments.card : ℚ)
        / (v.cellSys (PubState.replay K ds)).assignments.card :=
  CellSys.holder_marginal (physics_belief_uniform uniform hZ) hd hs

/-- PA-E04 (BEL-07A): a seat outside the tile's candidates never holds it. -/
theorem physics_holder_marginal_zero {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v) {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) {d : Domino} {s : Seat}
    (hs : s ∉ (v.cellSys (PubState.replay K ds)).candidates d) :
    ∑ A with d ∈ A s, ((physicsPosterior prior v K ds hZ).map (v.remainder K ds)).mass A
      = 0 :=
  CellSys.holder_marginal_zero (physics_belief_uniform uniform hZ) hs

/-! ## PA-E05 — the game posterior is a tilt (Math §8.5) -/

/-- PA-E05 (**BEL-08**): the posterior is the physics-only posterior tilted
by `e^g`, where `g` is the log of the history likelihood and `log 0 = -∞`. -/
theorem posterior_exponential_tilt (prior : FinPMF Deal) (v : ViewerCtx)
    (π : Seat → PolicyKernel) (hπ : ∀ s v P d, 0 ≤ π s v P d)
    (K : Contract) (ds : List Domino)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω)
    (hP : 0 < ∑ ω, prior.mass ω * physicsWeight v K ds ω) (ω : Deal) :
    let g := fun ω => ENNReal.log (ENNReal.ofReal
      (likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) ds : ℝ))
    let u := physicsPosterior prior v K ds hP
    (((posterior prior v π hπ K ds hZ).mass ω : ℚ) : ℝ)
      = u.mass ω * (EReal.exp (g ω)).toReal
        / ∑ ω', (u.mass ω' : ℝ) * (EReal.exp (g ω')).toReal :=
  FinPMF.exponential_tilt prior (physicsWeight v K ds)
    (fun ω => likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) ds)
    (physicsWeight_nonneg v K ds) (fun ω => likelihoodFrom_nonneg hπ ω _ _ ds) hP hZ ω

/-- PA-E05: relative to the uniform fiber law, the posterior odds of two
compatible deals are exactly their likelihood ratio. -/
theorem posterior_odds {prior : FinPMF Deal} {v : ViewerCtx}
    (uniform : UniformGivenHand prior v)
    {π : Seat → PolicyKernel} {hπ : ∀ s v P d, 0 ≤ π s v P d}
    {K : Contract} {ds : List Domino}
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω) {ω₁ ω₂ : Deal}
    (h₁ : v.Compatible K ds ω₁) (h₂ : v.Compatible K ds ω₂) :
    (posterior prior v π hπ K ds hZ).mass ω₁
        * likelihoodFrom π ω₂ (PlayState.init ω₂ K) (PubState.init K) ds
      = (posterior prior v π hπ K ds hZ).mass ω₂
        * likelihoodFrom π ω₁ (PlayState.init ω₁ K) (PubState.init K) ds := by
  simp only [posterior, FinPMF.condition, bayesWeight, if_pos h₁, if_pos h₂, one_mul,
    uniform ω₁ ω₂ h₁.1 h₂.1]
  ring

/-! ## PA-E06 — forced actions (Math §8.7) -/

/-- PA-E06: the legal set an actor computes from its own hand and the public
record. No hidden hand enters. -/
def ViewerCtx.legalSet (v : ViewerCtx) (P : PubState) : Finset Domino :=
  (PlayState.mk (fun _ => v.hand P) P.leader P.trick P.score P.contract).legalSet

/-- The actor's own calculation gives the objective legal set. -/
theorem Coheres.legalSet {ω : Deal} {X : PlayState} {P : PubState} (h : Coheres ω X P) :
    ViewerCtx.legalSet ⟨X.actor, ω.hands X.actor⟩ P = X.legalSet :=
  PlayState.legalSet_congr h.leader h.trick h.contract (h.hands X.actor).symm

/-- PA-E06: a normalized behavioral policy. Its masses are nonnegative, and
when the acting seat has a legal tile they sum to one over its legal set. -/
structure PolicyKernel.Behavioral (σ : PolicyKernel) : Prop where
  nonneg : ∀ v P d, 0 ≤ σ v P d
  total : ∀ v P, v.viewer = P.actor → (v.legalSet P).Nonempty →
    ∑ d ∈ v.legalSet P, σ v P d = 1

/-- PA-E06 (**BEL-12**, Math §8.7): at a singleton legal set every behavioral
policy plays the sole action with probability one. -/
theorem PolicyKernel.Behavioral.forced {σ : PolicyKernel} (h : σ.Behavioral)
    {v : ViewerCtx} {P : PubState} (actor : v.viewer = P.actor) {d : Domino}
    (single : v.legalSet P = {d}) : σ v P d = 1 := by
  have total := h.total v P actor (single ▸ Finset.singleton_nonempty d)
  rwa [single, Finset.sum_singleton] at total

/-- `d` is the only legal play after `ds` in the deal `ω`. -/
def Forced (K : Contract) (ds : List Domino) (d : Domino) (ω : Deal) : Prop :=
  ((PlayState.init ω K).replayFrom ds).legalSet = {d}

/-- PA-E06: a forced action multiplies the history likelihood by one. -/
theorem likelihood_forced {π : Seat → PolicyKernel} (hπ : ∀ s, (π s).Behavioral)
    {K : Contract} {ds : List Domino} {d : Domino} {ω : Deal}
    (legal : (PlayState.init ω K).LegalFrom ds) (forced : Forced K ds d ω) :
    likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) (ds ++ [d])
      = likelihoodFrom π ω (PlayState.init ω K) (PubState.init K) ds := by
  have co := Coheres.replay ω K legal
  have one := (hπ ((PlayState.init ω K).replayFrom ds).actor).forced co.actor.symm
    (co.legalSet.trans forced)
  rw [likelihoodFrom_append]
  simp only [likelihoodFrom, mul_one]
  exact (congrArg _ one).trans (mul_one _)

/-- PA-E06: a forced action leaves the Bayes weight of its deal unchanged. -/
theorem bayesWeight_forced {π : Seat → PolicyKernel} (hπ : ∀ s, (π s).Behavioral)
    {v : ViewerCtx} {K : Contract} {ds : List Domino} {d : Domino} {ω : Deal}
    (forced : v.Compatible K ds ω → Forced K ds d ω) :
    bayesWeight v π K (ds ++ [d]) ω = bayesWeight v π K ds ω := by
  unfold bayesWeight
  by_cases h : v.Compatible K ds ω
  · have next : v.Compatible K (ds ++ [d]) ω := by
      refine ⟨h.1, (PlayState.legalFrom_append _ _ _).mpr ⟨h.2, ?_, trivial⟩⟩
      rw [forced h]
      exact Finset.mem_singleton_self d
    rw [if_pos h, if_pos next, likelihood_forced hπ h.2 (forced h)]
  · have next : ¬ v.Compatible K (ds ++ [d]) ω := fun hc =>
      h ⟨hc.1, ((PlayState.legalFrom_append _ _ _).mp hc.2).1⟩
    rw [if_neg h, if_neg next, zero_mul, zero_mul]

/-- PA-E06 (**world-nondiscrimination**): an action forced in every compatible
deal leaves the whole posterior on deals unchanged. -/
theorem posterior_forced {prior : FinPMF Deal} {v : ViewerCtx}
    {π : Seat → PolicyKernel} (hπ : ∀ s, (π s).Behavioral)
    {K : Contract} {ds : List Domino} {d : Domino}
    (forced : ∀ ω, v.Compatible K ds ω → Forced K ds d ω)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω)
    (hZ' : 0 < ∑ ω, prior.mass ω * bayesWeight v π K (ds ++ [d]) ω) :
    posterior prior v π (fun s => (hπ s).nonneg) K (ds ++ [d]) hZ'
      = posterior prior v π (fun s => (hπ s).nonneg) K ds hZ :=
  FinPMF.condition_congr fun ω => by rw [bayesWeight_forced hπ (forced ω)]

/-- PA-E06 when an observer cannot tell whether the action was forced: two
deals in which it was forced keep their odds. Other deals may lose weight or
be ruled out (Math §8.7). -/
theorem posterior_odds_forced {prior : FinPMF Deal} {v : ViewerCtx}
    {π : Seat → PolicyKernel} (hπ : ∀ s, (π s).Behavioral)
    {K : Contract} {ds : List Domino} {d : Domino} {ω₁ ω₂ : Deal}
    (h₁ : Forced K ds d ω₁) (h₂ : Forced K ds d ω₂)
    (hZ : 0 < ∑ ω, prior.mass ω * bayesWeight v π K ds ω)
    (hZ' : 0 < ∑ ω, prior.mass ω * bayesWeight v π K (ds ++ [d]) ω) :
    (posterior prior v π (fun s => (hπ s).nonneg) K (ds ++ [d]) hZ').mass ω₁
        * (posterior prior v π (fun s => (hπ s).nonneg) K ds hZ).mass ω₂
      = (posterior prior v π (fun s => (hπ s).nonneg) K (ds ++ [d]) hZ').mass ω₂
        * (posterior prior v π (fun s => (hπ s).nonneg) K ds hZ).mass ω₁ := by
  simp only [posterior, FinPMF.condition, bayesWeight_forced hπ (fun _ => h₁),
    bayesWeight_forced hπ (fun _ => h₂)]
  ring

end Texas42
