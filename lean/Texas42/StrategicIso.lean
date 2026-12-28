/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.SeatGauge

/-!
# Texas 42 — the field-relative strategic quotient (PA-F06)

Math §12.2 (**QUO-02**). A `StrategicMap` from one decision process to
another carries records, legal actions, observations and latent states, and
preserves the kernel (physics, field and latent transition together), the
record update, the rewards and the final utility. Then every continuation
value and every action value agrees (`optVal_eq`, `optQ_eq`), with the belief
carried along. The record map may send several records to one, so this covers
quotients as well as isomorphisms. If it is injective the best policies on
records also have equal values (`bestVal_eq`, `actionVal_eq`).

`optVal` is the Bellman optimum on strategic states `(s, β)`. With perfect
recall it is the value of the best policy on records
(`bestVal_eq_optVal`), and the contracted hand has perfect recall.

Three instances in Straight 42: the slots of a hand (`slotMap`), the turn of
the table (`turnMap`), and a proper quotient (`pubMap`). When field and
utility read only the reduced public record `PubState`, the order of the past
tricks can be forgotten (`handVal_eq_pub`). For a field that reads the order
the kernel hypothesis fails, which is why the quotient is field-relative.
-/

namespace Texas42

namespace BeliefProc

section Optimum

variable {S A O L : Type} [Fintype O] [DecidableEq O] [Fintype L]
  [DecidableEq L]

/-- One step of the Bellman recursion of Math §10.2 for action `a`, with `W`
as the value of the next strategic state. -/
def backup (P : BeliefProc S A O L) (W : S → FinPMF L → ℚ) (s : S)
    (β : FinPMF L) (a : A) : ℚ :=
  ∑ o, P.obsProb s a β o *
    (P.condReward s a β o + W (P.stepS s a o) (P.filter s a β o))

/-- PA-F06: the continuation value at the strategic state `(s, β)`, the best
allowed action being taken at every step. -/
def optVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) : ℕ → S → FinPMF L → ℚ
  | 0, s, β => β.exp (P.util s)
  | n + 1, s, β => (C s).sup' (hC s) (P.backup (optVal P hC n) s β)

/-- PA-F06: the action value of `a` with `n` steps to follow. -/
def optQ (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) (a : A) : ℚ :=
  P.backup (P.optVal hC n) s β a

theorem beliefVal_succ (P : BeliefProc S A O L) (σ : S → A) (n : ℕ) (s : S)
    (β : FinPMF L) :
    P.beliefVal σ (n + 1) s β = P.backup (P.beliefVal σ n) s β (σ s) := rfl

theorem backup_mono (P : BeliefProc S A O L) {W W' : S → FinPMF L → ℚ}
    {s : S} {a : A} (h : ∀ o γ, W (P.stepS s a o) γ ≤ W' (P.stepS s a o) γ)
    (β : FinPMF L) : P.backup W s β a ≤ P.backup W' s β a :=
  Finset.sum_le_sum fun o _ => mul_le_mul_of_nonneg_left
    (add_le_add_right (h o _) _) (P.obsProb_nonneg s a β o)

/-- No policy on records beats the Bellman optimum. -/
theorem beliefVal_le_optVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) {σ : S → A} (hσ : σ ∈ Policies C) (n : ℕ)
    (s : S) (β : FinPMF L) : P.beliefVal σ n s β ≤ P.optVal hC n s β := by
  induction n generalizing s β with
  | zero => exact le_rfl
  | succ n ih =>
      rw [beliefVal_succ]
      exact (P.backup_mono (fun o γ => ih _ γ) β).trans
        (Finset.le_sup' (P.backup (P.optVal hC n) s β) (hσ s))

/-- Perfect recall: a record never comes back, and different observations
lead to records that never meet again. -/
def PerfectRecall (P : BeliefProc S A O L) (C : S → Finset A) : Prop :=
  ∀ s, ∀ a ∈ C s, ∀ n o, s ∉ P.records C n (P.stepS s a o)
    ∧ ∀ o', o ≠ o' → Disjoint (P.records C n (P.stepS s a o))
        (P.records C n (P.stepS s a o'))

/-- With perfect recall some policy on records attains the optimum. -/
theorem exists_policy_optVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (tree : P.PerfectRecall C) (n : ℕ) (s : S)
    (β : FinPMF L) :
    ∃ σ ∈ Policies C, P.beliefVal σ n s β = P.optVal hC n s β := by
  classical
  induction n generalizing s β with
  | zero => exact ⟨fun r => (hC r).choose, fun r => (hC r).choose_spec, rfl⟩
  | succ n ih =>
      obtain ⟨a, ha, top⟩ :=
        Finset.exists_mem_eq_sup' (hC s) (P.backup (P.optVal hC n) s β)
      choose τ hτ eq using fun o => ih (P.stepS s a o) (P.filter s a β o)
      let R : O → Set S := fun o => P.records C n (P.stepS s a o)
      let σ : S → A := fun r =>
        if r = s then a
        else if h : ∃ o, r ∈ R o then τ h.choose r else (hC r).choose
      have hσ : σ ∈ Policies C := by
        intro r
        simp only [σ]
        split_ifs with h h'
        · exact h ▸ ha
        · exact hτ _ r
        · exact (hC r).choose_spec
      have here : σ s = a := if_pos rfl
      have agree : ∀ o, ∀ r ∈ R o, σ r = τ o r := by
        intro o r hr
        have ne : r ≠ s := fun h =>
          (tree s a ha n o).1 (show s ∈ R o from h ▸ hr)
        have some : ∃ o, r ∈ R o := ⟨o, hr⟩
        have same : some.choose = o := by
          by_contra h
          exact Set.disjoint_left.mp ((tree s a ha n _).2 _ h)
            some.choose_spec hr
        simp only [σ, if_neg ne, dif_pos some, same]
      refine ⟨σ, hσ, ?_⟩
      rw [beliefVal_succ, here]
      refine Eq.trans ?_ top.symm
      refine Finset.sum_congr rfl fun o _ => ?_
      rw [← eq o, beliefVal_eq_exp_latentVal, beliefVal_eq_exp_latentVal,
        P.latentVal_congr hσ n _ (agree o)]

/-- PA-F06: with perfect recall the best policy on records earns the Bellman
optimum. -/
theorem bestVal_eq_optVal (P : BeliefProc S A O L) {C : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (tree : P.PerfectRecall C) (n : ℕ) (s : S)
    (β : FinPMF L) : P.bestVal hC n s β = P.optVal hC n s β := by
  have best := P.isGreatest_bestVal hC n s β
  refine le_antisymm ?_ ?_
  · obtain ⟨σ, hσ, eq⟩ := best.1
    rw [← eq]
    exact (P.beliefVal_eq_exp_latentVal σ n s β).symm.trans_le
      (P.beliefVal_le_optVal hC hσ n s β)
  · obtain ⟨σ, hσ, eq⟩ := P.exists_policy_optVal hC tree n s β
    rw [← eq, beliefVal_eq_exp_latentVal]
    exact best.2 ⟨σ, hσ, rfl⟩

theorem records_mono (P : BeliefProc S A O L) {C C' : S → Finset A}
    (h : ∀ s, C' s ⊆ C s) (n : ℕ) (s : S) :
    P.records C' n s ⊆ P.records C n s := by
  induction n generalizing s with
  | zero => exact subset_rfl
  | succ n ih =>
      exact Set.insert_subset_insert <| Set.iUnion₂_subset fun a ha =>
        Set.iUnion_subset fun o => (ih _).trans <|
          Set.subset_iUnion₂_of_subset a (h s ha) <|
            Set.subset_iUnion (fun o => P.records C n (P.stepS s a o)) o

/-- The optimum depends only on the choices at the reachable records. -/
theorem optVal_congr (P : BeliefProc S A O L) {C C' : S → Finset A}
    (hC : ∀ s, (C s).Nonempty) (hC' : ∀ s, (C' s).Nonempty) (n : ℕ) (s : S)
    (h : ∀ r ∈ P.records C n s, C' r = C r) (β : FinPMF L) :
    P.optVal hC' n s β = P.optVal hC n s β := by
  induction n generalizing s β with
  | zero => rfl
  | succ n ih =>
      refine Finset.sup'_congr _ (h s (Set.mem_insert ..)) fun a ha => ?_
      refine Finset.sum_congr rfl fun o _ => ?_
      rw [ih _ fun r hr => h r <| Set.mem_insert_of_mem _ <|
        Set.mem_biUnion ((h s (Set.mem_insert ..)) ▸ ha) (Set.mem_iUnion.mpr ⟨o, hr⟩)]

theorem pin_subset [DecidableEq S] {C : S → Finset A} {s : S} {a : A}
    (ha : a ∈ C s) (r : S) : pin C s a r ⊆ C r := by
  by_cases h : r = s
  · subst h; simpa [pin] using ha
  · simp [pin, h]

/-- PA-F06: with perfect recall the action value over policies on records is
the Bellman action value. -/
theorem actionVal_eq_optQ [DecidableEq S] (P : BeliefProc S A O L)
    {C : S → Finset A} (hC : ∀ s, (C s).Nonempty) (tree : P.PerfectRecall C)
    (n : ℕ) (s : S) (β : FinPMF L) {a : A} (ha : a ∈ C s) :
    P.actionVal hC (n + 1) s β a = P.optQ hC n s β a := by
  have sub := pin_subset (C := C) ha
  have tree' : P.PerfectRecall (pin C s a) := fun r b hb m o =>
    ⟨fun h => (tree r b (sub r hb) m o).1 (P.records_mono sub m _ h),
      fun o' ne => ((tree r b (sub r hb) m o).2 o' ne).mono
        (P.records_mono sub m _) (P.records_mono sub m _)⟩
  rw [actionVal, bestVal_eq_optVal _ _ tree']
  have one : pin C s a s = {a} := by simp [pin]
  refine (Finset.sup'_congr _ one fun _ _ => rfl).trans ?_
  rw [Finset.sup'_singleton]
  refine Finset.sum_congr rfl fun o _ => ?_
  rw [P.optVal_congr hC (pin_nonempty hC s a) n (P.stepS s a o)]
  intro r hr
  have ne : r ≠ s := fun h => (tree s a ha n o).1 (h ▸ hr)
  simp [pin, ne]

end Optimum

/-! ## The theorem -/

variable {S A O L S' A' O' L' : Type} [Fintype O] [DecidableEq O] [Fintype L]
  [DecidableEq L] [Fintype O'] [DecidableEq O'] [Fintype L'] [DecidableEq L']

/-- PA-F06 (**QUO-02**, Math §12.2): the hypotheses of the strategic
quotient, one field for each item of its list. Only allowed actions are
constrained. The kernel is the joint law of observation and next latent state,
so it carries the physics, the observations and the field at once. -/
structure StrategicMap (P : BeliefProc S A O L) (C : S → Finset A)
    (P' : BeliefProc S' A' O' L') (C' : S' → Finset A') where
  /-- The retained continuation record. Several records may share an image. -/
  record : S → S'
  /-- The action correspondence at each record. -/
  act : S → A → A'
  /-- The correspondence of viewer observations. -/
  obs : S → A → O ≃ O'
  /-- The correspondence of latent states: deal and field state. -/
  latent : L ≃ L'
  legal : ∀ s a', a' ∈ C' (record s) ↔ ∃ a ∈ C s, act s a = a'
  kernel : ∀ s, ∀ a ∈ C s, ∀ l o l',
    (P'.kernel (record s) (act s a) (latent l)).mass (obs s a o, latent l')
      = (P.kernel s a l).mass (o, l')
  step : ∀ s, ∀ a ∈ C s, ∀ o,
    P'.stepS (record s) (act s a) (obs s a o) = record (P.stepS s a o)
  reward : ∀ s, ∀ a ∈ C s, ∀ l o,
    P'.reward (record s) (act s a) (latent l) (obs s a o) = P.reward s a l o
  util : ∀ s l, P'.util (record s) (latent l) = P.util s l

namespace StrategicMap

variable {P : BeliefProc S A O L} {C : S → Finset A}
  {P' : BeliefProc S' A' O' L'} {C' : S' → Finset A'}

/-- A sum weighted by the carried belief is the sum before carrying. -/
private theorem sum_relabel (M : StrategicMap P C P' C') (β : FinPMF L)
    (f : L' → ℚ) :
    ∑ l', (β.relabel M.latent).mass l' * f l'
      = ∑ l, β.mass l * f (M.latent l) := FinPMF.exp_relabel β M.latent f

theorem predMass_eq (M : StrategicMap P C P' C') {s : S} {a : A}
    (ha : a ∈ C s) (β : FinPMF L) (o : O) (l' : L) :
    P'.predMass (M.record s) (M.act s a) (β.relabel M.latent)
        (M.obs s a o, M.latent l') = P.predMass s a β (o, l') := by
  unfold predMass
  rw [M.sum_relabel]
  simp only [M.kernel s a ha]

theorem obsProb_eq (M : StrategicMap P C P' C') {s : S} {a : A}
    (ha : a ∈ C s) (β : FinPMF L) (o : O) :
    P'.obsProb (M.record s) (M.act s a) (β.relabel M.latent) (M.obs s a o)
      = P.obsProb s a β o := by
  unfold obsProb
  rw [← Equiv.sum_comp M.latent]
  simp only [M.predMass_eq ha]

/-- The posterior is carried along. -/
theorem filter_eq (M : StrategicMap P C P' C') {s : S} {a : A}
    (ha : a ∈ C s) (β : FinPMF L) (o : O) :
    P'.filter (M.record s) (M.act s a) (β.relabel M.latent) (M.obs s a o)
      = (P.filter s a β o).relabel M.latent := by
  unfold filter
  simp only [M.obsProb_eq ha]
  split_ifs with h
  · apply FinPMF.ext
    funext l'
    obtain ⟨l, rfl⟩ := M.latent.surjective l'
    simp only [FinPMF.relabel, Equiv.symm_apply_apply]
    exact congrArg (· / _) (M.predMass_eq ha β o l)
  · rfl

theorem condReward_eq (M : StrategicMap P C P' C') {s : S} {a : A}
    (ha : a ∈ C s) (β : FinPMF L) (o : O) :
    P'.condReward (M.record s) (M.act s a) (β.relabel M.latent) (M.obs s a o)
      = P.condReward s a β o := by
  unfold condReward
  rw [M.obsProb_eq ha]
  simp only [mul_assoc]
  rw [M.sum_relabel]
  congr 1
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [M.reward s a ha, ← Equiv.sum_comp M.latent]
  simp only [M.kernel s a ha]

private theorem backup_eq (M : StrategicMap P C P' C')
    {W : S → FinPMF L → ℚ} {W' : S' → FinPMF L' → ℚ}
    (h : ∀ r γ, W' (M.record r) (γ.relabel M.latent) = W r γ) {s : S} {a : A}
    (ha : a ∈ C s) (β : FinPMF L) :
    P'.backup W' (M.record s) (β.relabel M.latent) (M.act s a)
      = P.backup W s β a := by
  unfold backup
  rw [← Equiv.sum_comp (M.obs s a)]
  refine Finset.sum_congr rfl fun o _ => ?_
  rw [M.obsProb_eq ha, M.condReward_eq ha, M.filter_eq ha, M.step s a ha, h]

/-- PA-F06 (**QUO-02**, Math §12.2): every continuation value is preserved. -/
theorem optVal_eq (M : StrategicMap P C P' C') (hC : ∀ s, (C s).Nonempty)
    (hC' : ∀ s, (C' s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) :
    P'.optVal hC' n (M.record s) (β.relabel M.latent) = P.optVal hC n s β := by
  induction n generalizing s β with
  | zero =>
      refine (FinPMF.exp_relabel β M.latent _).trans ?_
      exact congrArg β.exp (funext (M.util s))
  | succ n ih =>
      apply le_antisymm
      · refine Finset.sup'_le _ _ fun a' ha' => ?_
        obtain ⟨a, ha, rfl⟩ := (M.legal s a').mp ha'
        rw [M.backup_eq ih ha]
        exact Finset.le_sup' (P.backup (P.optVal hC n) s β) ha
      · refine Finset.sup'_le _ _ fun a ha => ?_
        rw [← M.backup_eq ih ha]
        exact Finset.le_sup' (P'.backup (P'.optVal hC' n) _ _)
          ((M.legal s _).mpr ⟨a, ha, rfl⟩)

/-- PA-F06 (**QUO-02**, Math §12.2): every legal action keeps its value. -/
theorem optQ_eq (M : StrategicMap P C P' C') (hC : ∀ s, (C s).Nonempty)
    (hC' : ∀ s, (C' s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) {a : A}
    (ha : a ∈ C s) :
    P'.optQ hC' n (M.record s) (β.relabel M.latent) (M.act s a)
      = P.optQ hC n s β a :=
  M.backup_eq (M.optVal_eq hC hC' n) ha β

/-- Corresponding policies have equal values, belief by belief. -/
theorem beliefVal_eq (M : StrategicMap P C P' C') {σ : S → A} {τ : S' → A'}
    (hσ : σ ∈ Policies C) (h : ∀ s, τ (M.record s) = M.act s (σ s)) (n : ℕ)
    (s : S) (β : FinPMF L) :
    P'.beliefVal τ n (M.record s) (β.relabel M.latent)
      = P.beliefVal σ n s β := by
  induction n generalizing s β with
  | zero =>
      refine (FinPMF.exp_relabel β M.latent _).trans ?_
      exact congrArg β.exp (funext (M.util s))
  | succ n ih =>
      rw [beliefVal_succ, beliefVal_succ, h]
      exact M.backup_eq ih (hσ s) β

/-- PA-F06: when no two records are merged, the best policies on records earn
the same. Perfect recall is not needed. -/
theorem bestVal_eq (M : StrategicMap P C P' C')
    (inj : Function.Injective M.record) (hC : ∀ s, (C s).Nonempty)
    (hC' : ∀ s, (C' s).Nonempty) (n : ℕ) (s : S) (β : FinPMF L) :
    P'.bestVal hC' n (M.record s) (β.relabel M.latent)
      = P.bestVal hC n s β := by
  classical
  have best := P.isGreatest_bestVal hC n s β
  have best' := P'.isGreatest_bestVal hC' n (M.record s) (β.relabel M.latent)
  simp only [← beliefVal_eq_exp_latentVal] at best best'
  refine le_antisymm ?_ ?_
  · obtain ⟨τ, hτ, eq⟩ := best'.1
    choose σ hσ same using fun r => (M.legal r _).mp (hτ (M.record r))
    rw [← eq]
    exact (M.beliefVal_eq hσ (fun r => (same r).symm) n s β).trans_le
      (best.2 ⟨σ, hσ, rfl⟩)
  · obtain ⟨σ, hσ, eq⟩ := best.1
    let τ : S' → A' := fun r' =>
      if h : ∃ r, M.record r = r' then M.act h.choose (σ h.choose)
      else (hC' r').choose
    have same : ∀ r, τ (M.record r) = M.act r (σ r) := fun r => by
      have some : ∃ q, M.record q = M.record r := ⟨r, rfl⟩
      simp only [τ, dif_pos some, inj some.choose_spec]
    have hτ : τ ∈ Policies C' := fun r' => by
      by_cases h : ∃ r, M.record r = r'
      · obtain ⟨r, rfl⟩ := h
        rw [same]
        exact (M.legal r _).mpr ⟨_, hσ r, rfl⟩
      · simp only [τ, dif_neg h]
        exact (hC' r').choose_spec
    rw [← eq]
    exact (M.beliefVal_eq hσ same n s β).symm.trans_le (best'.2 ⟨τ, hτ, rfl⟩)

/-- The map with a legal action prescribed at one record. -/
def pin [DecidableEq S] [DecidableEq S'] (M : StrategicMap P C P' C')
    (inj : Function.Injective M.record) (s : S) {a : A} (ha : a ∈ C s) :
    StrategicMap P (BeliefProc.pin C s a) P'
      (BeliefProc.pin C' (M.record s) (M.act s a)) where
  record := M.record
  act := M.act
  obs := M.obs
  latent := M.latent
  legal r a' := by
    by_cases h : r = s
    · subst h; simp [BeliefProc.pin, eq_comm]
    · simpa [BeliefProc.pin, h, inj.ne h] using M.legal r a'
  kernel r b hb := M.kernel r b (pin_subset ha r hb)
  step r b hb := M.step r b (pin_subset ha r hb)
  reward r b hb := M.reward r b (pin_subset ha r hb)
  util := M.util

/-- PA-F06: and so does the best policy that takes a given legal action. -/
theorem actionVal_eq [DecidableEq S] [DecidableEq S']
    (M : StrategicMap P C P' C') (inj : Function.Injective M.record)
    (hC : ∀ s, (C s).Nonempty) (hC' : ∀ s, (C' s).Nonempty) (n : ℕ) (s : S)
    (β : FinPMF L) {a : A} (ha : a ∈ C s) :
    P'.actionVal hC' n (M.record s) (β.relabel M.latent) (M.act s a)
      = P.actionVal hC n s β a :=
  (M.pin inj s ha).bestVal_eq inj _ _ n s β

end StrategicMap

end BeliefProc

open BeliefProc

/-! ## The contracted hand -/

section Hand

variable {Z : Type} [Fintype Z] [DecidableEq Z] {K : Contract}

private theorem records_prefix (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (C : List Domino → Finset Domino) (n : ℕ)
    (ds : List Domino) : ∀ r ∈ (handProc v F U).records C n ds, ds <+: r := by
  induction n generalizing ds with
  | zero => exact fun r hr => hr.elim
  | succ n ih =>
      rintro r (rfl | hr)
      · exact List.prefix_refl r
      · simp only [Set.mem_iUnion] at hr
        obtain ⟨a, -, d, hr⟩ := hr
        exact (List.prefix_append ds [d]).trans (ih (ds ++ [d]) r hr)

/-- PA-F06: the contracted hand has perfect recall, since its record is the
whole public line. -/
theorem handProc_perfectRecall (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (C : List Domino → Finset Domino) :
    (handProc v F U).PerfectRecall C := by
  intro ds a _ n d
  refine ⟨fun h => ?_, fun d' ne => Set.disjoint_left.mpr fun r h h' => ne ?_⟩
  · have := (records_prefix v F U C n (ds ++ [d]) ds h).length_le
    simp at this
  · have p := records_prefix v F U C n (ds ++ [d]) r h
    have p' := records_prefix v F U C n (ds ++ [d']) r h'
    have same := (List.prefix_of_prefix_length_le p p' (by simp)).eq_of_length
      (by simp)
    simpa using same

/-- PA-F06: the value of a position is its Bellman optimum. -/
theorem handVal_eq_optVal (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) :
    handVal v F U ds β = (handProc v F U).optVal (handChoices_nonempty K v)
      (28 - ds.length) ds β :=
  bestVal_eq_optVal _ _ (handProc_perfectRecall v F U _) _ _ _

/-! ### Two gauges as strategic maps -/

/-- PA-F06 covers PA-F01: moving the slots of the viewer's hand. -/
def slotMap (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (χ : SlotOrder v)
    (ρ : Equiv.Perm (Fin 7)) :
    StrategicMap (slotProc v F U χ) (slotChoices K v χ)
      (slotProc v F U (χ.reencode ρ)) (slotChoices K v (χ.reencode ρ)) where
  record := id
  act _ := ρ
  obs _ _ := Equiv.refl _
  latent := Equiv.refl _
  legal ds i := by 
    rw [id, slotChoices_reencode, Finset.mem_map]
    rfl
  kernel ds i _ x d y := by simp [slotProc, relabel, SlotOrder.reencode]
  step _ _ _ _ := rfl
  reward _ _ _ _ _ := rfl
  util _ _ := rfl

/-- PA-F06 covers PA-F02: turning the table. -/
def turnMap (v : ViewerCtx) (F : PlayField K Z)
    (U : Deal × Z → List Domino → ℚ) (r : Seat) :
    StrategicMap (handProc v F U) (handChoices K v)
      (handProc (v.turn r) (F.turn r) (turnUtil U r))
      (handChoices (K.turn r) (v.turn r)) where
  record := id
  act _ := id
  obs _ _ := Equiv.refl _
  latent := latentTurn Z r
  legal ds d := by simp [handChoices_turn]
  kernel ds a _ x d y := by
    have law : (if (PubState.replay (K.turn r) ds).actor = (v.turn r).viewer
          then FinPMF.pure a
          else (F.turn r).law (latentTurn Z r x).2
            ⟨(PubState.replay (K.turn r) ds).actor, (latentTurn Z r x).1.hands
              (PubState.replay (K.turn r) ds).actor⟩ ds)
        = if (PubState.replay K ds).actor = v.viewer then FinPMF.pure a
          else F.law x.2 ⟨(PubState.replay K ds).actor,
            x.1.hands (PubState.replay K ds).actor⟩ ds := by
      rw [PubState.replay_turn, PubState.actor_turn]
      simp only [ViewerCtx.turn, add_left_inj]
      split_ifs
      · rfl
      · change F.law x.2 ⟨(PubState.replay K ds).actor + r + -r,
          x.1.hands ((PubState.replay K ds).actor + r - r)⟩ ds = _
        rw [add_neg_cancel_right, add_sub_cancel_right]
    simp only [handProc, id, law, FinPMF.map, Equiv.refl_apply, Prod.mk.injEq,
      EmbeddingLike.apply_eq_iff_eq]
  step _ _ _ _ := rfl
  reward _ _ _ _ _ := rfl
  util ds x := congrArg (fun y => U y ds) ((latentTurn Z r).symm_apply_apply x)

/-- The seat gauge of the hand's value follows from the general theorem. -/
example (v : ViewerCtx) (F : PlayField K Z) (U : Deal × Z → List Domino → ℚ)
    (ds : List Domino) (β : FinPMF (Deal × Z)) (r : Seat) :
    handVal (v.turn r) (F.turn r) (turnUtil U r) ds
      (β.relabel (latentTurn Z r)) = handVal v F U ds β :=
  (turnMap v F U r).bestVal_eq Function.injective_id _ _ _ ds β

/-! ### A proper quotient: forgetting the order of past tricks -/

/-- PA-F06: a field that reads the reduced public record and its own hand. -/
structure PubField (Z : Type) where
  law : Z → ViewerCtx → PubState → FinPMF Domino
  legal : ∀ z v P d, v.viewer = P.actor → (v.legalSet P).Nonempty →
    0 < (law z v P).mass d → d ∈ v.legalSet P

/-- The same field on public lines. -/
def PubField.onLines (F : PubField Z) (K : Contract) : PlayField K Z where
  law z v ds := F.law z v (PubState.replay K ds)
  legal z v ds := F.legal z v (PubState.replay K ds)

/-- PA-F06: the contracted hand with the reduced public record as its state. -/
def pubProc (v : ViewerCtx) (F : PubField Z) (U : Deal × Z → PubState → ℚ) :
    BeliefProc PubState Domino Domino (Deal × Z) where
  kernel P a x :=
    (if P.actor = v.viewer then FinPMF.pure a
      else F.law x.2 ⟨P.actor, x.1.hands P.actor⟩ P).map fun d => (d, x)
  reward _ _ _ _ := 0
  stepS P _ d := P.step d
  util P x := U x P

/-- The viewer's allowed tiles at a reduced record. -/
def pubChoices (v : ViewerCtx) (P : PubState) : Finset Domino :=
  if P.actor = v.viewer ∧ (v.legalSet P).Nonempty then v.legalSet P
  else Finset.univ

theorem pubChoices_nonempty (v : ViewerCtx) (P : PubState) :
    (pubChoices v P).Nonempty := by
  unfold pubChoices
  split_ifs with h
  · exact h.2
  · exact ⟨Domino.ofPips 0 0, Finset.mem_univ _⟩

/-- PA-F06: the replay is a strategic map, for a field and a utility that
read the reduced record. It merges lines. -/
def pubMap (K : Contract) (v : ViewerCtx) (F : PubField Z)
    (U : Deal × Z → PubState → ℚ) :
    StrategicMap
      (handProc v (F.onLines K) fun x ds => U x (PubState.replay K ds))
      (handChoices K v) (pubProc v F U) (pubChoices v) where
  record := PubState.replay K
  act _ := id
  obs _ _ := Equiv.refl _
  latent := Equiv.refl _
  legal ds d := by simp [handChoices, pubChoices]
  kernel _ _ _ _ _ _ := rfl
  step ds _ _ d := by simp [pubProc, handProc, PubState.replay]
  reward _ _ _ _ _ := rfl
  util _ _ := rfl

private theorem relabel_refl {α : Type} [Fintype α] [DecidableEq α]
    (p : FinPMF α) : p.relabel (Equiv.refl α) = p := rfl

/-- PA-F06: the hand's value computed on reduced public records. -/
theorem handVal_eq_pub (v : ViewerCtx) (F : PubField Z)
    (U : Deal × Z → PubState → ℚ) (ds : List Domino)
    (β : FinPMF (Deal × Z)) :
    handVal v (F.onLines K) (fun x ds => U x (PubState.replay K ds)) ds β
      = (pubProc v F U).optVal (pubChoices_nonempty v) (28 - ds.length)
          (PubState.replay K ds) β := by
  rw [handVal_eq_optVal]
  exact ((pubMap K v F U).optVal_eq _ _ _ ds β).symm

/-- PA-F06: and so are the values of the viewer's allowed tiles. -/
theorem handQ_eq_pub (v : ViewerCtx) (F : PubField Z)
    (U : Deal × Z → PubState → ℚ) {ds : List Domino} (short : ds.length < 28)
    (β : FinPMF (Deal × Z)) {d : Domino} (hd : d ∈ handChoices K v ds) :
    handQ v (F.onLines K) (fun x ds => U x (PubState.replay K ds)) ds β d
      = (pubProc v F U).optQ (pubChoices_nonempty v) (27 - ds.length)
          (PubState.replay K ds) β d := by
  rw [handQ, show 28 - ds.length = 27 - ds.length + 1 by omega,
    actionVal_eq_optQ _ _ (handProc_perfectRecall v _ _ _) _ _ _ hd]
  exact ((pubMap K v F U).optQ_eq _ _ _ ds β hd).symm

/-- PA-F06: two pasts with one reduced record have one value under one
belief. The belief is a hypothesis: the two lines may support different ones. -/
theorem handVal_of_same_record (v : ViewerCtx) (F : PubField Z)
    (U : Deal × Z → PubState → ℚ) {ds ds' : List Domino}
    (same : PubState.replay K ds = PubState.replay K ds')
    (len : ds.length = ds'.length) (β : FinPMF (Deal × Z)) :
    handVal v (F.onLines K) (fun x ds => U x (PubState.replay K ds)) ds β
      = handVal v (F.onLines K) (fun x ds => U x (PubState.replay K ds)) ds' β := by
  rw [handVal_eq_pub, handVal_eq_pub, same, len]

end Hand

/-! ### The quotient is proper -/

namespace Witness

/-- Seat 3 holds the seven doubles. -/
def doublesDeal : Deal where
  hands s :=
    if s = 0 then {D 6 0, D 5 0, D 4 0, D 3 0, D 2 0, D 1 0, D 6 4}
    else if s = 1 then {D 6 1, D 5 1, D 4 1, D 3 1, D 2 1, D 6 3, D 5 3}
    else if s = 2 then {D 6 2, D 5 2, D 4 2, D 3 2, D 6 5, D 5 4, D 4 3}
    else {D 6 6, D 5 5, D 4 4, D 3 3, D 2 2, D 1 1, D 0 0}
  card_hands := by decide +kernel
  disjoint := by decide +kernel

/-- PA-F06: two legal lines of one deal with one reduced record. Seat 3 cashes
the double six and the double five in either order. -/
theorem replay_merges :
    ∃ ds ds' : List Domino, ds ≠ ds' ∧ ds.length = ds'.length
      ∧ (PlayState.init doublesDeal theContract).LegalFrom ds
      ∧ (PlayState.init doublesDeal theContract).LegalFrom ds'
      ∧ PubState.replay theContract ds = PubState.replay theContract ds' := by
  refine ⟨[D 6 6, D 6 0, D 6 1, D 6 2, D 5 5, D 5 0, D 5 1, D 5 2],
    [D 5 5, D 5 0, D 5 1, D 5 2, D 6 6, D 6 0, D 6 1, D 6 2],
    by decide, rfl, by decide +kernel, by decide +kernel, ?_⟩
  have ext : ∀ P Q : PubState, P.contract = Q.contract → P.leader = Q.leader →
      P.trick = Q.trick → P.played = Q.played → P.voids = Q.voids →
      P.score = Q.score → P = Q := by
    rintro ⟨⟩ ⟨⟩ rfl rfl rfl rfl rfl rfl
    rfl
  apply ext <;> decide +kernel

end Witness

end Texas42
