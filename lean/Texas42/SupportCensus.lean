/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.NormalForm

/-!
# Texas 42 — the 81-bit support census

Math §7.12.5 (claim CELL-27, ledger row PA-D17). Take every cell system on
the 28 labeled tiles with three hidden seats and capacities at most seven,
feasible or not. The sets of hidden deals they present are counted exactly:

    1 + 8,102,258,940,222,814 + 11,495,078,055,913,018,482
      + 1,830,955,704,129,296,418,354,864
      = 1,830,967,207,309,611,271,596,161,

for `Empty` and for zero, two and three active seats. The total lies between
`2 ^ 80` and `2 ^ 81`, so a fixed-width support code needs 81 bits and 81 do.

By PA-D04 and PA-D05 it is enough to count well-formed normal forms. One
formula covers the three branches. Fix the residual vector `r` and choose
the ambiguous pool `W` with `|W| = r₁ + r₂ + r₃`. What remains is two
independent choices of the same kind, three disjoint sets of bounded size:
the exclusion fibers inside `W` (`exclBound`) and the certain sets outside
it, at most `7 - r s` at seat `s` (`wellFormed_iff`, `ncard_native`).

This counts what the schema can say. Legal play reaches far fewer supports:
`SupportInterval.lean`.
-/

namespace Texas42

namespace SupportCensus

open Finset

/-! ## Three disjoint sets of bounded size -/

variable {α : Type} [Fintype α] [DecidableEq α]

/-- The subsets of `U` with at most `b` tiles. -/
def small (U : Finset α) (b : ℕ) : Finset (Finset α) :=
  U.powerset.filter fun A => A.card ≤ b

omit [Fintype α] [DecidableEq α] in
theorem mem_small {U A : Finset α} {b : ℕ} :
    A ∈ small U b ↔ A ⊆ U ∧ A.card ≤ b := by
  unfold small
  rw [mem_filter, mem_powerset]

omit [Fintype α] [DecidableEq α] in
theorem sum_small (U : Finset α) (b : ℕ) (g : ℕ → ℕ) :
    ∑ A ∈ small U b, g A.card
      = ∑ i ∈ range (b + 1), U.card.choose i * g i := by
  rw [← sum_fiberwise_of_maps_to (g := Finset.card) (t := range (b + 1))
    fun A hA => mem_range.mpr (Nat.lt_succ_of_le (mem_small.mp hA).2)]
  refine sum_congr rfl fun i hi => ?_
  have h : (small U b).filter (fun A => A.card = i) = U.powersetCard i := by
    ext A
    rw [mem_filter, mem_small, mem_powersetCard]
    have := mem_range.mp hi
    constructor
    · rintro ⟨⟨h1, -⟩, h2⟩
      exact ⟨h1, h2⟩
    · rintro ⟨h1, h2⟩
      exact ⟨⟨h1, by omega⟩, h2⟩
  rw [h, sum_congr rfl fun A hA => by rw [(mem_powersetCard.mp hA).2],
    sum_const, card_powersetCard, smul_eq_mul]

/-- Three disjoint subsets of `U`, the one at `s` with at most `b s` tiles. -/
def triples (U : Finset α) (b : Fin 3 → ℕ) : Finset (Fin 3 → Finset α) :=
  univ.filter fun A => (∀ s, A s ⊆ U ∧ (A s).card ≤ b s)
    ∧ ∀ s t, s ≠ t → Disjoint (A s) (A t)

theorem mem_triples {U : Finset α} {b : Fin 3 → ℕ} {A : Fin 3 → Finset α} :
    A ∈ triples U b ↔ (∀ s, A s ⊆ U ∧ (A s).card ≤ b s)
      ∧ ∀ s t, s ≠ t → Disjoint (A s) (A t) := by
  unfold triples
  rw [mem_filter_univ]

/-- The number of such triples in a set of `m` tiles. -/
def tripleCount (m : ℕ) (b : Fin 3 → ℕ) : ℕ :=
  ∑ i ∈ range (b 0 + 1), m.choose i *
    ∑ j ∈ range (b 1 + 1), (m - i).choose j *
      ∑ k ∈ range (b 2 + 1), (m - i - j).choose k

theorem card_triples (U : Finset α) (b : Fin 3 → ℕ) :
    (triples U b).card = tripleCount U.card b := by
  have hbij : (triples U b).card
      = ((small U (b 0)).sigma fun A => (small (U \ A) (b 1)).sigma
          fun B => small ((U \ A) \ B) (b 2)).card := by
    refine card_bij' (fun A _ => ⟨A 0, A 1, A 2⟩)
      (fun p _ => ![p.1, p.2.1, p.2.2]) ?_ ?_ ?_ ?_
    · intro A hA
      obtain ⟨h1, h2⟩ := mem_triples.mp hA
      simp only [mem_sigma, mem_small, subset_sdiff]
      exact ⟨h1 0, ⟨⟨(h1 1).1, h2 1 0 (by decide)⟩, (h1 1).2⟩,
        ⟨⟨(h1 2).1, h2 2 0 (by decide)⟩, h2 2 1 (by decide)⟩, (h1 2).2⟩
    · rintro ⟨A, B, C⟩ hp
      simp only [mem_sigma, mem_small, subset_sdiff] at hp
      obtain ⟨hA, ⟨⟨hB, hBA⟩, hB'⟩, ⟨⟨hC, hCA⟩, hCB⟩, hC'⟩ := hp
      refine mem_triples.mpr ⟨?_, ?_⟩
      · intro s
        fin_cases s
        exacts [hA, ⟨hB, hB'⟩, ⟨hC, hC'⟩]
      · intro s t hst
        fin_cases s <;> fin_cases t
        exacts [absurd rfl hst, hBA.symm, hCA.symm, hBA, absurd rfl hst,
          hCB.symm, hCA, hCB, absurd rfl hst]
    · intro A _
      funext s
      fin_cases s <;> rfl
    · intro p _
      rfl
  rw [hbij, card_sigma]
  unfold tripleCount
  rw [← sum_small U (b 0) fun i => ∑ j ∈ range (b 1 + 1),
    (U.card - i).choose j * ∑ k ∈ range (b 2 + 1), (U.card - i - j).choose k]
  refine sum_congr rfl fun A hA => ?_
  rw [card_sigma, ← card_sdiff_of_subset (mem_small.mp hA).1,
    ← sum_small (U \ A) (b 1) fun j =>
      ∑ k ∈ range (b 2 + 1), ((U \ A).card - j).choose k]
  refine sum_congr rfl fun B hB => ?_
  rw [← card_sdiff_of_subset (mem_small.mp hB).1, card_eq_sum_ones,
    sum_small _ _ fun _ => 1]
  simp only [mul_one]

/-! ## A normal form as three choices -/

/-- How many tiles may exclude seat `s`: with three active seats the linear
validator `r_s + n_s + 1 ≤ |W|`, otherwise none. -/
def exclBound (r : Fin 3 → ℕ) (s : Fin 3) : ℕ :=
  if ∀ t, 0 < r t then (∑ t, r t) - r s - 1 else 0

/-- The exclusion map with fibers `E`. -/
def exclOf (E : Fin 3 → Finset α) (d : α) : Option (Fin 3) :=
  if d ∈ E 0 then some 0 else if d ∈ E 1 then some 1
    else if d ∈ E 2 then some 2 else none

omit [Fintype α] in
theorem exclOf_eq_some {E : Fin 3 → Finset α}
    (hE : ∀ s t, s ≠ t → Disjoint (E s) (E t)) {d : α} {s : Fin 3} :
    exclOf E d = some s ↔ d ∈ E s := by
  have h01 : d ∈ E 0 → d ∉ E 1 :=
    fun h => Finset.disjoint_left.mp (hE 0 1 (by decide)) h
  have h02 : d ∈ E 0 → d ∉ E 2 :=
    fun h => Finset.disjoint_left.mp (hE 0 2 (by decide)) h
  have h12 : d ∈ E 1 → d ∉ E 2 :=
    fun h => Finset.disjoint_left.mp (hE 1 2 (by decide)) h
  unfold exclOf
  fin_cases s <;> split_ifs <;> simp_all

/-- The seat's exclusion fiber `{d : ε(d) = s}`. -/
def exclFiber (N : SupportNF (Fin 3) α) (s : Fin 3) : Finset α :=
  univ.filter fun d => N.excl d = some s

theorem mem_exclFiber {N : SupportNF (Fin 3) α} {s : Fin 3} {d : α} :
    d ∈ exclFiber N s ↔ N.excl d = some s := by
  unfold exclFiber
  rw [mem_filter_univ]

theorem exclOf_exclFiber (N : SupportNF (Fin 3) α) :
    exclOf (exclFiber N) = N.excl := by
  funext d
  have hE : ∀ s t, s ≠ t → Disjoint (exclFiber N s) (exclFiber N t) := by
    intro s t hst
    rw [Finset.disjoint_left]
    intro e hs ht
    rw [mem_exclFiber] at hs ht
    exact hst (Option.some_inj.mp (hs.symm.trans ht))
  exact Option.ext fun s => (exclOf_eq_some hE).trans mem_exclFiber

theorem active_card_three {N : SupportNF (Fin 3) α} :
    N.active.card = 3 ↔ ∀ t, 0 < N.resid t := by
  have h := card_eq_iff_eq_univ N.active
  rw [Fintype.card_fin] at h
  rw [h, eq_univ_iff_forall]
  simp only [SupportNF.mem_active]

/-- Well-formedness, field by field: an ambiguous pool of the right size,
three bounded exclusion fibers in it, and three disjoint certain sets
outside it. -/
theorem wellFormed_iff {N : SupportNF (Fin 3) α} {κ : Fin 3 → ℕ} :
    (N.WellFormed ∧ ∀ s, (N.certain s).card ≤ κ s)
      ↔ N.active.card ≠ 1 ∧ N.amb.card = ∑ s, N.resid s
        ∧ exclFiber N ∈ triples N.amb (exclBound N.resid)
        ∧ N.certain ∈ triples N.ambᶜ κ := by
  have hfib : ∀ (h : ∀ d s, N.excl d = some s → d ∈ N.amb) s,
      (N.amb.filter fun d => N.excl d = some s) = exclFiber N s := by
    intro h s
    ext d
    rw [mem_filter, mem_exclFiber]
    exact ⟨And.right, fun hd => ⟨h d s hd, hd⟩⟩
  constructor
  · rintro ⟨hN, hκ⟩
    have hf := hfib fun d s h => (hN.excl_mem d s h).1
    refine ⟨?_, hN.resid_sum.symm, mem_triples.mpr ⟨fun s => ⟨?_, ?_⟩, ?_⟩,
      mem_triples.mpr ⟨fun s => ⟨?_, hκ s⟩, hN.certain_disj⟩⟩
    · rcases hN.branch with h | h | h
      · rw [h]; decide
      · omega
      · omega
    · intro d hd
      exact (hN.excl_mem d s (mem_exclFiber.mp hd)).1
    · unfold exclBound
      split_ifs with h3
      · have h3' := active_card_three.mpr h3
        rcases hN.branch with h | h | h
        · rw [h] at h3'; simp at h3'
        · omega
        · have := h.2 s (SupportNF.mem_active.mpr (h3 s))
          rw [hf s] at this
          have := hN.resid_sum
          omega
      · rw [Nat.le_zero, card_eq_zero, eq_empty_iff_forall_notMem]
        intro d hd
        rw [mem_exclFiber] at hd
        rcases hN.branch with h | h | h
        · have := SupportNF.mem_active.mpr (hN.excl_mem d s hd).2
          rw [h] at this
          exact notMem_empty _ this
        · rw [h.2 d] at hd
          exact absurd hd (by simp)
        · exact h3 (active_card_three.mp h.1)
    · intro s t hst
      rw [Finset.disjoint_left]
      intro e hs ht
      rw [mem_exclFiber] at hs ht
      exact hst (Option.some_inj.mp (hs.symm.trans ht))
    · exact subset_compl_comm.mp
        (subset_compl_iff_disjoint_right.mpr (hN.amb_disj s))
  · rintro ⟨h1, hsum, hE, hK⟩
    obtain ⟨hE1, -⟩ := mem_triples.mp hE
    obtain ⟨hK1, hK2⟩ := mem_triples.mp hK
    have hin : ∀ d s, N.excl d = some s → d ∈ N.amb := fun d s h =>
      (hE1 s).1 (mem_exclFiber.mpr h)
    have hnone : (¬ ∀ t, 0 < N.resid t) → ∀ d, N.excl d = none := by
      intro h3 d
      by_contra hne
      obtain ⟨s, hs⟩ := Option.ne_none_iff_exists'.mp hne
      have := (hE1 s).2
      unfold exclBound at this
      rw [if_neg h3, Nat.le_zero, card_eq_zero] at this
      exact notMem_empty d (this ▸ mem_exclFiber.mpr hs)
    refine ⟨⟨hK2, fun s => ?_, hsum.symm, fun d s h => ⟨hin d s h, ?_⟩, ?_⟩,
      fun s => (hK1 s).2⟩
    · exact subset_compl_iff_disjoint_right.mp
        (subset_compl_comm.mp (hK1 s).1)
    · by_cases h3 : ∀ t, 0 < N.resid t
      · exact h3 s
      · rw [hnone h3 d] at h
        exact absurd h (by simp)
    · by_cases h3 : ∀ t, 0 < N.resid t
      · refine Or.inr (Or.inr ⟨active_card_three.mpr h3, fun s _ => ?_⟩)
        rw [hfib hin s]
        have := (hE1 s).2
        unfold exclBound at this
        rw [if_pos h3] at this
        have h0 := h3 0
        have h1' := h3 1
        have h2 := h3 2
        rw [Fin.sum_univ_three] at this hsum
        fin_cases s <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk] at this ⊢ <;> omega
      · have hle : N.active.card ≤ 3 := card_le_univ N.active
        have hne := mt active_card_three.mp h3
        rcases Nat.eq_zero_or_pos N.active.card with h | h
        · exact Or.inl (card_eq_zero.mp h)
        · exact Or.inr (Or.inl ⟨by omega, hnone h3⟩)

/-! ## The count -/

/-- The normal forms with residual vector in `R` whose capacities
`|K_s| + r_s` are at most `K`. -/
def native (α : Type) [Fintype α] [DecidableEq α] (K : ℕ)
    (R : Finset (Fin 3 → ℕ)) : Set (SupportNF (Fin 3) α) :=
  {N | N.WellFormed ∧ (∀ s, (N.certain s).card + N.resid s ≤ K)
    ∧ N.resid ∈ R}

/-- The number of normal forms on `m` tiles with residual vector `r`. -/
def residCount (m K : ℕ) (r : Fin 3 → ℕ) : ℕ :=
  m.choose (∑ s, r s) * (tripleCount (∑ s, r s) (exclBound r)
    * tripleCount (m - ∑ s, r s) fun s => K - r s)

theorem ncard_native (K : ℕ) (R : Finset (Fin 3 → ℕ))
    (hR : ∀ r ∈ R, (univ.filter fun s => 0 < r s).card ≠ 1 ∧ ∀ s, r s ≤ K) :
    (native α K R).Finite ∧ (native α K R).ncard
      = ∑ r ∈ R, residCount (Fintype.card α) K r := by
  set P := R.sigma fun r => (powersetCard (∑ s, r s) (univ : Finset α)).sigma
    fun W => triples W (exclBound r) ×ˢ triples Wᶜ fun s => K - r s with hP
  let mk : (Σ _ : Fin 3 → ℕ, Σ _ : Finset α,
      (Fin 3 → Finset α) × (Fin 3 → Finset α)) → SupportNF (Fin 3) α :=
    fun p => ⟨p.2.2.2, p.2.1, p.1, exclOf p.2.2.1⟩
  have hfib : ∀ p ∈ P, exclFiber (mk p) = p.2.2.1 := by
    rintro ⟨r, W, E, A⟩ hp
    simp only [hP, mem_sigma, mem_product] at hp
    funext s
    ext d
    rw [mem_exclFiber]
    exact exclOf_eq_some (mem_triples.mp hp.2.2.1).2
  have hinj : Set.InjOn mk P := by
    intro p hp q hq h
    have h4 : p.2.2.1 = q.2.2.1 := by rw [← hfib p hp, ← hfib q hq, h]
    obtain ⟨r, W, E, A⟩ := p
    obtain ⟨r', W', E', A'⟩ := q
    simp only [mk, SupportNF.mk.injEq] at h
    obtain ⟨rfl, rfl, rfl, -⟩ := h
    dsimp only at h4
    rw [h4]
  have himg : native α K R = mk '' P := by
    ext N
    have hcap : N.resid ∈ R → ((∀ s, (N.certain s).card + N.resid s ≤ K)
        ↔ ∀ s, (N.certain s).card ≤ K - N.resid s) := fun hr =>
      forall_congr' fun s => by
        have := (hR _ hr).2 s
        omega
    constructor
    · rintro ⟨hwf, hc, hr⟩
      obtain ⟨-, h2, h3, h4⟩ := wellFormed_iff.mp ⟨hwf, (hcap hr).mp hc⟩
      refine ⟨⟨N.resid, N.amb, exclFiber N, N.certain⟩, ?_, ?_⟩
      · rw [mem_coe, hP]
        simp only [mem_sigma, mem_product, mem_powersetCard]
        exact ⟨hr, ⟨subset_univ _, h2⟩, h3, h4⟩
      · exact SupportNF.ext' rfl rfl rfl (exclOf_exclFiber N)
    · rintro ⟨p, hp, rfl⟩
      have hE := hfib p hp
      rw [mem_coe, hP] at hp
      simp only [mem_sigma, mem_product, mem_powersetCard] at hp
      obtain ⟨hr, ⟨-, h2⟩, h3, h4⟩ := hp
      have := wellFormed_iff (N := mk p) (κ := fun s => K - p.1 s) |>.mpr
        ⟨(hR _ hr).1, h2, by rw [hE]; exact h3, h4⟩
      exact ⟨this.1, (hcap hr).mpr this.2, hr⟩
  rw [himg]
  refine ⟨P.finite_toSet.image mk, ?_⟩
  rw [hinj.ncard_image, Set.ncard_coe_finset, hP, card_sigma]
  refine sum_congr rfl fun r _ => ?_
  rw [card_sigma]
  unfold residCount
  rw [sum_congr rfl fun W hW => by
    rw [card_product, card_triples, card_triples, card_compl,
      (mem_powersetCard.mp hW).2], sum_const, card_powersetCard, card_univ,
    smul_eq_mul]

/-! ## Evaluation on 28 tiles

The kernel adds 512 terms. Binomial coefficients are read as base `2 ^ 32`
digits of `(1 + 2 ^ 32) ^ m`, and sums run by primitive recursion. -/

private def sumTo (n : ℕ) (f : ℕ → ℕ) : ℕ :=
  Nat.rec 0 (fun i acc => acc + f i) n

private theorem sum_range_eq_sumTo (n : ℕ) (f : ℕ → ℕ) :
    ∑ i ∈ range n, f i = sumTo n f := by
  induction n with
  | zero => rfl
  | succ n ih => rw [sum_range_succ, ih]; rfl

private def digit (m i : ℕ) : ℕ :=
  (1 + 2 ^ 32) ^ m / 2 ^ (32 * i) % 2 ^ 32

private theorem choose_eq_digit :
    ∀ m < 29, ∀ i < 29, m.choose i = digit m i := by
  decide +kernel

private def fastCount (m a b c : ℕ) : ℕ :=
  sumTo (a + 1) fun i => digit m i * sumTo (b + 1) fun j =>
    digit (m - i) j * sumTo (c + 1) fun k => digit (m - i - j) k

private theorem tripleCount_eq {m : ℕ} {b : Fin 3 → ℕ} (hm : m < 29)
    (hb : ∀ s, b s < 28) :
    tripleCount m b = fastCount m (b 0) (b 1) (b 2) := by
  have h0 := hb 0
  have h1 := hb 1
  have h2 := hb 2
  unfold tripleCount fastCount
  rw [← sum_range_eq_sumTo]
  refine sum_congr rfl fun i hi => ?_
  rw [mem_range] at hi
  rw [← sum_range_eq_sumTo, choose_eq_digit m hm i (by omega)]
  congr 1
  refine sum_congr rfl fun j hj => ?_
  rw [mem_range] at hj
  rw [← sum_range_eq_sumTo,
    choose_eq_digit (m - i) (by omega) j (by omega)]
  congr 1
  refine sum_congr rfl fun k hk => ?_
  rw [mem_range] at hk
  exact choose_eq_digit _ (by omega) k (by omega)

/-- The residual vectors with entries at most 7 and `k` active seats. -/
def residuals (k : ℕ) : Finset (Fin 3 → ℕ) :=
  (Fintype.piFinset fun _ => range 8).filter fun r =>
    (univ.filter fun s => 0 < r s).card = k

theorem mem_residuals {k : ℕ} {r : Fin 3 → ℕ} :
    r ∈ residuals k ↔ (∀ s, r s < 8)
      ∧ (univ.filter fun s => 0 < r s).card = k := by
  unfold residuals
  simp only [mem_filter, Fintype.mem_piFinset, mem_range]

private def activeCount (a b c : ℕ) : ℕ :=
  (if 0 < a then 1 else 0) + (if 0 < b then 1 else 0)
    + (if 0 < c then 1 else 0)

private def slack (a b c x : ℕ) : ℕ :=
  if 0 < a ∧ 0 < b ∧ 0 < c then a + b + c - x - 1 else 0

private def branchSum (k : ℕ) : ℕ :=
  sumTo 8 fun a => sumTo 8 fun b => sumTo 8 fun c =>
    if activeCount a b c = k then digit 28 (a + b + c)
      * (fastCount (a + b + c) (slack a b c a) (slack a b c b) (slack a b c c)
        * fastCount (28 - (a + b + c)) (7 - a) (7 - b) (7 - c)) else 0

private theorem residCount_eq {a b c : ℕ} (ha : a < 8) (hb : b < 8)
    (hc : c < 8) :
    residCount 28 7 ![a, b, c] = digit 28 (a + b + c)
      * (fastCount (a + b + c) (slack a b c a) (slack a b c b) (slack a b c c)
        * fastCount (28 - (a + b + c)) (7 - a) (7 - b) (7 - c)) := by
  have hsum : ∑ s, (![a, b, c] : Fin 3 → ℕ) s = a + b + c := by
    rw [Fin.sum_univ_three]
    rfl
  have hslack : ∀ s, exclBound ![a, b, c] s
      = slack a b c ((![a, b, c] : Fin 3 → ℕ) s) := by
    intro s
    unfold exclBound slack
    rw [hsum]
    refine if_congr ?_ rfl rfl
    rw [Fin.forall_fin_succ, Fin.forall_fin_two]
    rfl
  unfold residCount
  rw [hsum, choose_eq_digit 28 (by omega) _ (by omega),
    tripleCount_eq (by omega) fun s => ?_,
    tripleCount_eq (by omega) fun s => by omega, hslack, hslack, hslack]
  · rfl
  · rw [hslack]
    unfold slack
    split_ifs <;> omega

private theorem sum_residuals (k : ℕ) :
    ∑ r ∈ residuals k, residCount 28 7 r = branchSum k := by
  have hbij : ∑ r ∈ residuals k, residCount 28 7 r
      = ∑ p ∈ range 8 ×ˢ range 8 ×ˢ range 8,
        if activeCount p.1 p.2.1 p.2.2 = k
          then residCount 28 7 ![p.1, p.2.1, p.2.2] else 0 := by
    have hvec : ∀ r : Fin 3 → ℕ, ![r 0, r 1, r 2] = r := fun r => by
      funext s
      fin_cases s <;> rfl
    unfold residuals
    rw [sum_filter]
    refine sum_nbij' (fun r => (r 0, r 1, r 2))
      (fun p => ![p.1, p.2.1, p.2.2]) ?_ ?_ (fun r _ => hvec r)
      (fun _ _ => rfl) ?_
    · intro r hr
      have := Fintype.mem_piFinset.mp hr
      simp only [mem_product]
      exact ⟨this 0, this 1, this 2⟩
    · rintro ⟨a, b, c⟩ hp
      simp only [mem_product] at hp
      refine Fintype.mem_piFinset.mpr fun s => ?_
      fin_cases s
      exacts [hp.1, hp.2.1, hp.2.2]
    · intro r _
      dsimp only
      rw [hvec, card_filter, Fin.sum_univ_three]
      rfl
  rw [hbij, sum_product]
  unfold branchSum
  rw [← sum_range_eq_sumTo]
  refine sum_congr rfl fun a ha => ?_
  rw [sum_product, ← sum_range_eq_sumTo]
  refine sum_congr rfl fun b hb => ?_
  rw [← sum_range_eq_sumTo]
  refine sum_congr rfl fun c hc => ?_
  dsimp only
  rw [residCount_eq (mem_range.mp ha) (mem_range.mp hb) (mem_range.mp hc)]

private theorem branchSum_zero : branchSum 0 = 8102258940222814 := by
  decide +kernel

private theorem branchSum_two : branchSum 2 = 11495078055913018482 := by
  decide +kernel

private theorem branchSum_three :
    branchSum 3 = 1830955704129296418354864 := by
  decide +kernel

/-! ## PA-D17: the census -/

/-- The nonempty supports with `k` active seats over the native domain: 28
labeled tiles, three hidden seats, capacities at most seven. -/
def branch (k : ℕ) : Set (SupportNF (Fin 3) Domino) :=
  {N | N.WellFormed ∧ (∀ s, (N.certain s).card + N.resid s ≤ 7)
    ∧ N.active.card = k}

private theorem branch_count {k : ℕ} (hk : k ≠ 1) :
    (branch k).Finite ∧ (branch k).ncard = branchSum k := by
  have h : branch k = native Domino 7 (residuals k) := by
    ext N
    unfold branch native
    simp only [Set.mem_setOf_eq, mem_residuals]
    refine and_congr_right fun _ => and_congr_right fun hc => ?_
    exact ⟨fun h => ⟨fun s => by have := hc s; omega, h⟩, And.right⟩
  rw [h, ← sum_residuals, ← Domino.card_domino]
  refine ncard_native 7 _ fun r hr => ?_
  obtain ⟨h1, h2⟩ := mem_residuals.mp hr
  exact ⟨by rw [h2]; exact hk, fun s => Nat.le_of_lt_succ (h1 s)⟩

/-- CELL-27, determinate branch: nothing is ambiguous. -/
theorem ncard_determinate : (branch 0).ncard = 8102258940222814 :=
  (branch_count (by decide)).2.trans branchSum_zero

/-- CELL-27, binary branch. -/
theorem ncard_binary : (branch 2).ncard = 11495078055913018482 :=
  (branch_count (by decide)).2.trans branchSum_two

/-- CELL-27, ternary branch. -/
theorem ncard_ternary : (branch 3).ncard = 1830955704129296418354864 :=
  (branch_count (by decide)).2.trans branchSum_three

/-- The native domain: every cell system on the 28 tiles and three hidden
seats with capacities at most seven, feasible or not. -/
abbrev Native : Type :=
  {C : CellSys (Fin 3) Domino // ∀ s, C.cap s ≤ 7}

instance : Finite Native := by
  let f : Native → Finset Domino × (Fin 3 → Finset Domino) × (Fin 3 → Fin 8) :=
    fun C => (C.1.pool, C.1.allowed,
      fun s => ⟨C.1.cap s, Nat.lt_succ_of_le (C.2 s)⟩)
  refine Finite.of_injective f ?_
  rintro ⟨⟨p, a, c⟩, hC⟩ ⟨⟨p', a', c'⟩, hQ⟩ h
  simp only [f, Prod.mk.injEq, funext_iff, Fin.mk.injEq] at h
  obtain ⟨rfl, h2, h3⟩ := h
  obtain rfl : a = a' := funext h2
  obtain rfl : c = c' := funext h3
  rfl

/-- The total normal forms of the native domain: the `Empty` tag and the
three branches. -/
theorem range_totalNF :
    (Set.range fun C : Native => C.1.totalNF)
      = insert none (some '' (branch 0 ∪ (branch 2 ∪ branch 3))) := by
  have hH : Fintype.card (Fin 3) = 3 := Fintype.card_fin 3
  ext o
  constructor
  · rintro ⟨⟨C, hcap⟩, rfl⟩
    dsimp only
    unfold CellSys.totalNF
    split_ifs with hC
    · refine Or.inr ⟨C.compile, ?_, rfl⟩
      have hwf := CellSys.wellFormed_compile hH hC
      have hc : ∀ s, (C.compile.certain s).card + C.compile.resid s ≤ 7 := by
        intro s
        have h1 := CellSys.card_certain_le hC s
        have h2 := hcap s
        rw [CellSys.compile_resid, CellSys.compile_certain]
        unfold CellSys.resid
        omega
      rcases CellSys.active_trichotomy hH hC with h | h | h
      · exact Or.inl ⟨hwf, hc, h⟩
      · exact Or.inr (Or.inl ⟨hwf, hc, h⟩)
      · exact Or.inr (Or.inr ⟨hwf, hc, h⟩)
    · exact Or.inl rfl
  · rintro (rfl | ⟨N, hN, rfl⟩)
    · let C : CellSys (Fin 3) Domino := ⟨∅, fun _ => ∅, fun _ => 1⟩
      refine ⟨⟨C, fun _ => Nat.le_add_left 1 6⟩, if_neg fun hC => ?_⟩
      have := CellSys.sum_cap_eq_card_pool hC
      simp [C] at this
    · have hN' : N.WellFormed
          ∧ ∀ s, (N.certain s).card + N.resid s ≤ 7 := by
        rcases hN with h | h | h <;> exact ⟨h.1, h.2.1⟩
      refine ⟨⟨N.decode, hN'.2⟩, ?_⟩
      dsimp only
      unfold CellSys.totalNF
      rw [if_pos (SupportNF.feasible_decode hN'.1),
        SupportNF.compile_decode hN'.1]

/-- PA-D17 (CELL-27, Math §7.12.5): the native domain has exactly
1,830,967,207,309,611,271,596,161 total support normal forms, `Empty`
included. -/
theorem support_census :
    (Set.range fun C : Native => C.1.totalNF).ncard
      = 1830967207309611271596161 := by
  have f0 := (branch_count (k := 0) (by decide)).1
  have f2 := (branch_count (k := 2) (by decide)).1
  have f3 := (branch_count (k := 3) (by decide)).1
  have hd : ∀ {i j}, i ≠ j → Disjoint (branch i) (branch j) := fun hij =>
    Set.disjoint_left.mpr fun _ hi hj => hij (hi.2.2.symm.trans hj.2.2)
  rw [range_totalNF, Set.ncard_insert_of_notMem (by simp)
      ((f0.union (f2.union f3)).image _),
    Set.ncard_image_of_injective _ (Option.some_injective _),
    Set.ncard_union_eq (Set.disjoint_union_right.mpr
      ⟨hd (by decide), hd (by decide)⟩) f0 (f2.union f3),
    Set.ncard_union_eq (hd (by decide)) f2 f3, ncard_determinate,
    ncard_binary, ncard_ternary]

/-- The same number counts the supports themselves: the distinct sets of
hidden deals that a native system can present, the empty set included. -/
theorem fiber_census :
    (Set.range fun C : Native => {A | C.1.IsWorld A}).ncard
      = 1830967207309611271596161 :=
  (CellSys.ncard_totalNF_le (Fintype.card_fin 3) (fun C : Native => C.1)
    (fun C : Native => {A | C.1.IsWorld A}) id
    fun _ => rfl).1.symm.trans support_census

/-- PA-D17: 81 bits are necessary and sufficient. A code of `b` bits that
tells every two native supports apart exists exactly when `b ≥ 81`. -/
theorem fixedWidth_support_code (b : ℕ) :
    (∃ f : (Set.range fun C : Native => {A | C.1.IsWorld A})
        → (Fin b → Bool), Function.Injective f) ↔ 81 ≤ b := by
  set S := Set.range fun C : Native => {A | C.1.IsWorld A} with hS
  haveI : Fintype S := Fintype.ofFinite S
  have hR : Fintype.card S = 1830967207309611271596161 := by
    rw [← Nat.card_eq_fintype_card, Nat.card_coe_set_eq, hS, fiber_census]
  have hB : Fintype.card (Fin b → Bool) = 2 ^ b := by simp
  constructor
  · rintro ⟨f, hf⟩
    have hle := Fintype.card_le_of_injective f hf
    rw [hR, hB] at hle
    exact (Nat.pow_lt_pow_iff_right one_lt_two).mp
      (lt_of_lt_of_le (by norm_num) hle : 2 ^ 80 < 2 ^ b)
  · intro hb
    have hle : Fintype.card S ≤ Fintype.card (Fin b → Bool) := by
      rw [hR, hB]
      exact le_trans (by norm_num) (Nat.pow_le_pow_right two_pos hb)
    obtain ⟨f⟩ := Function.Embedding.nonempty_of_card_le hle
    exact ⟨f, f.injective⟩

end SupportCensus

end Texas42
