/-
Copyright (c) 2026 Jason Yandell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Jason Yandell
-/
import Texas42.Auction
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Algebra.BigOperators.Intervals

/-!
# Texas 42 — counting the complete auctions

PA-B04 (Math §4.3, v0.7 `10_RULES.md` R-AUC-12): the exact number of complete
legal auction histories, for every mark cap.

The statements count auction states satisfying `LegalAuction` and `Complete`.
`histories` is a finite enumeration used in the proof, and `mem_histories`
says it is exactly that set. A history is the four bids in acting order from a
fixed shaker. The all-pass history is one of them: it is a complete attempt,
though it makes no contract (`card_contract` leaves it out).

* `legalAuction_congr_cap`: caps with the same `min cap 5` have the same legal
  auctions, so the whole tree, not just its size, is constant from cap five up.
* `card_complete`: for every cap the count is `historyCount cap`, a formula in
  binomial coefficients.
* `card_complete_table`: it is 2380, 3060, 3196, 3213, 3214, 3214, 3214 for caps
  one to seven, and `card_complete_of_five_le` gives 3214 from five up.
* `mark_ceiling_reached`: the ceiling `min cap 5` of PA-B03 is attained at
  every cap.
-/

namespace Texas42

namespace AuctionState

open Finset

/-! ### The tree depends only on `min cap 5` -/

private theorem legalAuction_of_cap {cfg cfg' : AuctionConfig}
    (hcap : min cfg.maxMarkBid 5 ≤ min cfg'.maxMarkBid 5) {a : AuctionState}
    (h : LegalAuction cfg a) : LegalAuction cfg' a := by
  induction h with
  | init s => exact .init s
  | @step a b ha hb ih =>
      refine .step ih ?_
      cases b with
      | pass => exact hb
      | point n => exact hb
      | mark m =>
          have hm : m ≤ min cfg.maxMarkBid 5 :=
            mark_le_ceiling (.step ha hb) (by simp [step])
          exact ⟨hb.1, hb.2.1, by omega, hb.2.2.2⟩

/-- PA-B04: two caps with the same reachable ceiling have the same legal
auctions. In particular every cap from five up gives one and the same tree. -/
theorem legalAuction_congr_cap {cfg cfg' : AuctionConfig}
    (hcap : min cfg.maxMarkBid 5 = min cfg'.maxMarkBid 5) (a : AuctionState) :
    LegalAuction cfg a ↔ LegalAuction cfg' a :=
  ⟨legalAuction_of_cap hcap.le, legalAuction_of_cap hcap.ge⟩

/-! ### Enumerating the histories -/

/-- The last bid of a legal auction was legal, and so was the auction before it. -/
theorem legalAuction_append_iff {cfg : AuctionConfig} {s : Seat} {l : List Bid} {b : Bid} :
    LegalAuction cfg ⟨s, l ++ [b]⟩ ↔
      LegalAuction cfg ⟨s, l⟩ ∧ legalBid cfg ⟨s, l⟩ b := by
  constructor
  · intro h
    generalize hc : (⟨s, l ++ [b]⟩ : AuctionState) = c at h
    cases h with
    | init s' => simp at hc
    | @step a b' ha hb =>
        obtain ⟨s', l'⟩ := a
        simp only [step, AuctionState.mk.injEq] at hc
        obtain ⟨rfl, hl⟩ := hc
        obtain ⟨rfl, hbb⟩ := List.append_inj' hl rfl
        obtain rfl : b = b' := by simpa using hbb
        exact ⟨ha, hb⟩
  · exact fun h => .step h.1 h.2

/-- A prefix of a legal auction is a legal auction. -/
theorem LegalAuction.of_append {cfg : AuctionConfig} {s : Seat} {l : List Bid} (t : List Bid)
    (h : LegalAuction cfg ⟨s, l ++ t⟩) : LegalAuction cfg ⟨s, l⟩ := by
  induction t using List.reverseRecOn with
  | nil => simpa using h
  | append_singleton t b ih =>
      rw [← List.append_assoc] at h
      exact ih (legalAuction_append_iff.1 h).1

/-- The legal bids at a state, as a finite set. -/
def legalBids (cfg : AuctionConfig) (a : AuctionState) : Finset Bid :=
  ({.pass} ∪ ((Icc 30 41).image Bid.point ∪ (Icc 1 cfg.maxMarkBid).image Bid.mark)).filter
    (a.legalBid cfg)

theorem mem_legalBids {cfg : AuctionConfig} {a : AuctionState} {b : Bid} :
    b ∈ legalBids cfg a ↔ a.legalBid cfg b := by
  cases b <;> simp [legalBids, legalBid] <;> tauto

/-- The legal bid lists that extend `l` by `k` more bids. -/
def finishes (cfg : AuctionConfig) (s : Seat) : ℕ → List Bid → Finset (List Bid)
  | 0, l => {l}
  | k + 1, l => (legalBids cfg ⟨s, l⟩).biUnion fun b => finishes cfg s k (l ++ [b])

theorem mem_finishes {cfg : AuctionConfig} {s : Seat} {k : ℕ} {l c : List Bid}
    (hl : LegalAuction cfg ⟨s, l⟩) :
    c ∈ finishes cfg s k l ↔
      LegalAuction cfg ⟨s, c⟩ ∧ c.length = l.length + k ∧ l <+: c := by
  induction k generalizing l with
  | zero =>
      simp only [finishes, mem_singleton, add_zero]
      constructor
      · rintro rfl
        exact ⟨hl, rfl, List.prefix_rfl⟩
      · rintro ⟨-, hlen, hp⟩
        exact (hp.eq_of_length hlen.symm).symm
  | succ k ih =>
      simp only [finishes, mem_biUnion, mem_legalBids]
      constructor
      · rintro ⟨b, hb, hc⟩
        obtain ⟨h1, h2, h3⟩ := (ih (legalAuction_append_iff.2 ⟨hl, hb⟩)).1 hc
        refine ⟨h1, ?_, (List.prefix_append l [b]).trans h3⟩
        simp only [List.length_append, List.length_singleton] at h2
        omega
      · rintro ⟨h1, h2, t, rfl⟩
        cases t with
        | nil => simp at h2
        | cons b t =>
            have h1' : LegalAuction cfg ⟨s, (l ++ [b]) ++ t⟩ := by simpa using h1
            have hb := h1'.of_append t
            refine ⟨b, (legalAuction_append_iff.1 hb).2, (ih hb).2 ⟨h1, ?_, t, by simp⟩⟩
            simp only [List.length_append, List.length_cons, List.length_nil] at h2 ⊢
            omega

/-- The complete legal bid lists from one shaker. -/
def histories (cfg : AuctionConfig) (s : Seat) : Finset (List Bid) :=
  finishes cfg s 4 []

/-- The enumeration is exactly the complete legal auctions. -/
theorem mem_histories {cfg : AuctionConfig} {s : Seat} {l : List Bid} :
    l ∈ histories cfg s ↔
      LegalAuction cfg ⟨s, l⟩ ∧ (⟨s, l⟩ : AuctionState).Complete := by
  rw [histories, mem_finishes (.init s)]
  simp [Complete]

/-! ### Counting them -/

/-- The number of ways to finish with `k` bids to come, given the high bid. -/
def finishCount (cap : ℕ) : ℕ → Option Bid → ℕ
  | 0, _ => 1
  | k + 1, hb =>
      finishCount cap k hb
        + ∑ n ∈ Icc 30 41, (if Exceeds hb n then finishCount cap k (some (.point n)) else 0)
        + ∑ m ∈ Icc 1 cap, (if MarkEntry hb m then finishCount cap k (some (.mark m)) else 0)

theorem card_finishes {cfg : AuctionConfig} {s : Seat} {k : ℕ} {l : List Bid}
    (hl : LegalAuction cfg ⟨s, l⟩) (hk : l.length + k = 4) :
    (finishes cfg s k l).card =
      finishCount cfg.maxMarkBid k (⟨s, l⟩ : AuctionState).highBid := by
  induction k generalizing l with
  | zero => simp [finishes, finishCount]
  | succ k ih =>
      have hlt : l.length < 4 := by omega
      have hstep : ∀ b ∈ legalBids cfg ⟨s, l⟩, (finishes cfg s k (l ++ [b])).card =
          finishCount cfg.maxMarkBid k ((⟨s, l⟩ : AuctionState).step b).highBid := by
        intro b hb
        refine ih (legalAuction_append_iff.2 ⟨hl, mem_legalBids.1 hb⟩) ?_
        simp only [List.length_append, List.length_singleton]
        omega
      rw [finishes, card_biUnion, sum_congr rfl hstep, legalBids, sum_filter, sum_union,
        sum_union, sum_image, sum_image, sum_singleton, finishCount, add_assoc]
      · congr 1
        · simp [legalBid, hlt, highBid_step]
        · congr 1
          · refine sum_congr rfl fun n hn => ?_
            have := mem_Icc.1 hn
            simp [legalBid, hlt, highBid_step, this]
          · refine sum_congr rfl fun m hm => ?_
            have := mem_Icc.1 hm
            simp [legalBid, hlt, highBid_step, this]
      · intro _ _ _ _ h
        exact Bid.mark.inj h
      · intro _ _ _ _ h
        exact Bid.point.inj h
      · rw [disjoint_left]
        intro b hb hb'
        obtain ⟨n, -, rfl⟩ := mem_image.1 hb
        obtain ⟨m, -, h⟩ := mem_image.1 hb'
        cases h
      · simp
      · intro b hb b' hb' hne
        rw [Function.onFun, disjoint_left]
        intro c hc hc'
        have h1 := ((mem_finishes (legalAuction_append_iff.2 ⟨hl, mem_legalBids.1 hb⟩)).1 hc).2.2
        have h2 := ((mem_finishes (legalAuction_append_iff.2 ⟨hl, mem_legalBids.1 hb'⟩)).1 hc').2.2
        have := (List.prefix_of_prefix_length_le h1 h2 (by simp)).eq_of_length (by simp)
        exact hne (by simpa using this)

/-- The number of complete auctions at a mark cap. The first term counts
auctions with no mark bid: the twelve point bids rise, so four seats choose in
`C(16, 4)` ways. In the sum, `i` seats act before the first mark bid
(`C(12 + i, i)` ways), that bid is `M(f)` with `f` one or two, and `j` of the
`3 - i` seats after it raise by one mark each, up to the cap. -/
def historyCount (cap : ℕ) : ℕ :=
  Nat.choose 16 4 +
    ∑ i ∈ range 4, Nat.choose (12 + i) i *
      ∑ f ∈ Icc 1 2, ∑ j ∈ range (4 - i), if f + j ≤ cap then Nat.choose (3 - i) j else 0

/-- The formula, too, sees only `min cap 5`. -/
theorem historyCount_min (cap : ℕ) : historyCount (min cap 5) = historyCount cap := by
  unfold historyCount
  congr 1
  refine sum_congr rfl fun i _ => ?_
  congr 1
  refine sum_congr rfl fun f hf => sum_congr rfl fun j hj => ?_
  have h1 := mem_Icc.1 hf
  have h2 := mem_range.1 hj
  exact if_congr (by omega) rfl rfl

private theorem finishCount_eq :
    ∀ cap ∈ Icc 1 5, finishCount cap 4 none = historyCount cap := by
  decide +kernel

theorem card_histories (cfg : AuctionConfig) (s : Seat) :
    (histories cfg s).card = historyCount cfg.maxMarkBid := by
  have hpos := cfg.maxMarkBid_pos
  obtain ⟨cfg', hc⟩ : ∃ c : AuctionConfig, c.maxMarkBid = min cfg.maxMarkBid 5 :=
    ⟨⟨min cfg.maxMarkBid 5, by omega⟩, rfl⟩
  have h : histories cfg s = histories cfg' s := by
    ext l
    rw [mem_histories, mem_histories,
      legalAuction_congr_cap (cfg := cfg) (cfg' := cfg') (by omega)]
  rw [h, histories, card_finishes (.init s) rfl, ← historyCount_min, hc]
  exact finishCount_eq _ (mem_Icc.2 ⟨by omega, by omega⟩)

private theorem complete_eq_image (cfg : AuctionConfig) (s : Seat) :
    {a : AuctionState | LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s} =
      ((histories cfg s).image (AuctionState.mk s) : Finset AuctionState) := by
  ext ⟨s', l⟩
  simp only [Set.mem_setOf_eq, coe_image, Set.mem_image, mem_coe, mem_histories,
    AuctionState.mk.injEq]
  constructor
  · rintro ⟨h1, h2, rfl⟩
    exact ⟨l, ⟨h1, h2⟩, rfl, rfl⟩
  · rintro ⟨l, ⟨h1, h2⟩, rfl, rfl⟩
    exact ⟨h1, h2, rfl⟩

/-- PA-B04: from any shaker, at every positive mark cap, the complete legal
auctions number `historyCount cap`. The all-pass auction is counted. -/
theorem card_complete (cfg : AuctionConfig) (s : Seat) :
    {a : AuctionState | LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s}.ncard =
      historyCount cfg.maxMarkBid := by
  rw [complete_eq_image, Set.ncard_coe_finset,
    card_image_of_injective _ fun _ _ h => (AuctionState.mk.inj h).2, card_histories]

theorem historyCount_table :
    (List.range 7).map (fun i => historyCount (i + 1)) =
      [2380, 3060, 3196, 3213, 3214, 3214, 3214] := by
  decide +kernel

/-- PA-B04, the ledger's table: caps one to seven. -/
theorem card_complete_table (s : Seat) :
    (List.range 7).map (fun i =>
        {a : AuctionState |
          LegalAuction ⟨i + 1, i.succ_pos⟩ a ∧ a.Complete ∧ a.shaker = s}.ncard) =
      [2380, 3060, 3196, 3213, 3214, 3214, 3214] := by
  simp only [card_complete]
  exact historyCount_table

/-- PA-B04: from cap five up the count is always 3214. -/
theorem card_complete_of_five_le {cfg : AuctionConfig} (h : 5 ≤ cfg.maxMarkBid) (s : Seat) :
    {a : AuctionState | LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s}.ncard = 3214 := by
  rw [card_complete, ← historyCount_min, min_eq_right h]
  decide +kernel

/-! ### Auctions that make a contract, and the ceiling attained -/

/-- A complete auction has no result exactly when all four seats passed. -/
theorem result_eq_none_iff_four_passes {a : AuctionState} (h : a.Complete) :
    a.result = none ↔ a.bids = [.pass, .pass, .pass, .pass] := by
  obtain ⟨s, l⟩ := a
  match l, h with
  | [b0, b1, b2, b3], _ =>
      cases b0 <;> cases b1 <;> cases b2 <;> cases b3 <;> simp [result]

/-- One history from each shaker makes no contract, so the auctions with a
winner number one fewer. -/
theorem card_contract (cfg : AuctionConfig) (s : Seat) :
    {a : AuctionState | LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s ∧
        a.result ≠ none}.ncard = historyCount cfg.maxMarkBid - 1 := by
  have hp : (⟨s, [.pass, .pass, .pass, .pass]⟩ : AuctionState) ∈
      {a : AuctionState | LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s} := by
    refine ⟨?_, rfl, rfl⟩
    exact .step (.step (.step (.step (.init s) (b := .pass) (by simp [legalBid]))
      (b := .pass) (by simp [legalBid, step])) (b := .pass) (by simp [legalBid, step]))
      (b := .pass) (by simp [legalBid, step])
  rw [← card_complete cfg s, ← Set.ncard_sdiff_singleton_of_mem hp]
  congr 1
  ext ⟨s', l⟩
  simp only [Set.mem_setOf_eq, Set.mem_sdiff, Set.mem_singleton_iff, AuctionState.mk.injEq]
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    exact ⟨⟨h1, h2, h3⟩, fun h => h4 ((result_eq_none_iff_four_passes h2).2 h.2)⟩
  · rintro ⟨⟨h1, h2, h3⟩, h4⟩
    exact ⟨h1, h2, h3, fun h => h4 ⟨h3, (result_eq_none_iff_four_passes h2).1 h⟩⟩

private theorem legalAuction_four {cfg : AuctionConfig} {s : Seat} {b0 b1 b2 b3 : Bid}
    (h0 : legalBid cfg ⟨s, []⟩ b0) (h1 : legalBid cfg ⟨s, [b0]⟩ b1)
    (h2 : legalBid cfg ⟨s, [b0, b1]⟩ b2) (h3 : legalBid cfg ⟨s, [b0, b1, b2]⟩ b3) :
    LegalAuction cfg ⟨s, [b0, b1, b2, b3]⟩ :=
  .step (.step (.step (.step (.init s) h0) h1) h2) h3

private theorem ceiling_bids {cfg : AuctionConfig} (s : Seat) (h5 : cfg.maxMarkBid ≤ 5) :
    ∃ b0 b1 b2 b3 : Bid, LegalAuction cfg ⟨s, [b0, b1, b2, b3]⟩ ∧
      Bid.mark cfg.maxMarkBid ∈ [b0, b1, b2, b3] := by
  obtain ⟨m, hm⟩ := cfg
  change m ≤ 5 at h5
  interval_cases m
  · exact ⟨.mark 1, .pass, .pass, .pass, legalAuction_four (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid]) (by simp [legalBid]) (by simp [legalBid]), by simp⟩
  · exact ⟨.mark 2, .pass, .pass, .pass, legalAuction_four (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid]) (by simp [legalBid]) (by simp [legalBid]), by simp⟩
  · exact ⟨.mark 2, .mark 3, .pass, .pass,
      legalAuction_four (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid, MarkEntry, highBid]) (by simp [legalBid]) (by simp [legalBid]), by simp⟩
  · exact ⟨.mark 2, .mark 3, .mark 4, .pass,
      legalAuction_four (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid, MarkEntry, highBid]) (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid]), by simp⟩
  · exact ⟨.mark 2, .mark 3, .mark 4, .mark 5,
      legalAuction_four (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid, MarkEntry, highBid]) (by simp [legalBid, MarkEntry, highBid])
      (by simp [legalBid, MarkEntry, highBid]), by simp⟩

/-- PA-B03's ceiling is attained at every cap: some complete legal auction from
any shaker contains the bid `M(min cap 5)`. With `mark_le_ceiling`, the largest
mark bid is exactly `min cap 5`. -/
theorem mark_ceiling_reached (cfg : AuctionConfig) (s : Seat) :
    ∃ a : AuctionState, LegalAuction cfg a ∧ a.Complete ∧ a.shaker = s ∧
      Bid.mark (min cfg.maxMarkBid 5) ∈ a.bids := by
  have hpos := cfg.maxMarkBid_pos
  obtain ⟨cfg', hc⟩ : ∃ c : AuctionConfig, c.maxMarkBid = min cfg.maxMarkBid 5 :=
    ⟨⟨min cfg.maxMarkBid 5, by omega⟩, rfl⟩
  obtain ⟨b0, b1, b2, b3, h, hm⟩ := ceiling_bids (cfg := cfg') s (by omega)
  exact ⟨_, (legalAuction_congr_cap (by omega) _).1 h, rfl, rfl, hc ▸ hm⟩

end AuctionState

end Texas42
