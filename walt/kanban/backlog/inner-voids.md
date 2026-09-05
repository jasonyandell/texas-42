---
id: [[inner-voids]]
opened: 2026-09-04

## What

The void-aware inner minds exist and are gated, default OFF
(`Key::voids: Option<[u32; 4]>`, `Level0Field::void_aware`,
`ContinuationFrame::void_aware_key`; gates in
`walt/tests/solver_inner_voids.rs`; measurement in
`walt/probes/o5/README.md`). This card is what remains before the flag
could become the default — which is **Jason's word, not a builder's**.
Nothing below authorizes a default swap; it lists what would have to be
true first.

Why it matters: measured at O5, the void-blind modeled minds believe a
fiber that the record has already refuted, at a median 250–363‰ from
trick 3 on and up to 988‰ at the worst point. It is a bias floor, not
variance — the σ0 flip rate GROWS with n0 (102‰ at n0 = 2, 189‰ at
n0 = 8). Level-1 recommendations move at 90–454‰ by trick.

## First: replace the sampler with rank/unrank over a counting DP

**Jason's ruled design, 2026-09-05.** The shipped void-aware sampler is
shuffle-and-reject (`solver::sample_belief` called with the carried mask).
That was the right thing to measure O5 with — it is the outer sampler's
own authority and it reuses a proved-uniform path — but it is NOT the
design the flag should carry to default. Replace it with **rank/unrank
over a counting DP**. Not shuffle-and-reject, and not the classed
(void-signature) sampler.

Shape:

- Fixed order over the unseen tiles. DP state = (tile index, remaining
  capacity per hidden seat). A tile's eligible seats are those not void in
  its suit(s) under the declaration AND with capacity left. The DP counts
  completions, memoized; the state space is tiny, capacities ≤ 7.
- The root count is `N = |lawful fiber|` — **the same number stage 1's
  census already needs**, so one DP serves both. That is the
  recompute-once rule: the census and the sampler must not each own a
  counter.
- Sampling: draw one integer uniform in `[0, N)` from the existing seeded
  PRNG, then at each tile pick the seat whose completion-count bracket
  contains the index, subtract, descend.

What it buys: no rejection loop at all; `N` for free at every node, which
is the exact fiber size the record wants anyway; and stratification for
free, since indices can be spread deliberately instead of drawn
independently.

Uniformity becomes structural rather than argued. Every index corresponds
to exactly one lawful deal, so gate (iii) of `solver_inner_voids.rs`
changes from "the void-aware stream is the lawful subsequence of the
void-blind stream" to **"`N` indices unrank to `N` distinct lawful deals,
and `rank(unrank(i)) == i`"** on a pinned small root, keeping the existing
`Kernel::contains` lawfulness assertion beside it. An empty fiber becomes
`N == 0`, an assert-and-refuse with no loop that could spin.

Two constraints on the build:

1. **Check whether the counter already exists before writing one.**
   `solver/model_belief.rs` carries the exact-cover / capacity DP that
   `FACTOR-BELIEF.md` calls the tile-pattern capacity DP (the uniform-root
   special case), and `kernel/fiber.rs`'s `FiberDp` already counts Φ(C) by
   grouped multinomials and already drives uniform sampling. If either IS
   this counter, add `unrank` beside it rather than shipping a second
   counter.
2. **Match the rules layer's follow semantics exactly** for "void in
   suit" — doubles-as-suit and trump-as-suit under the declaration go
   through `Decl::effective_incidence` / `Decl::follows`, as
   `stepped_voids` already does. Never reimplement suit logic.

The O5 measurements were NOT rerun for this ruling and do not need to be:
the two samplers target the same distribution on the same support, so the
census, the flip rates and the match stand. What changes is the cost
profile and the shape of the uniformity gate.

## The blocking item: the play evidence is unresolved and self-contradictory

The mirrored match ran (`walt/src/bin/o5match.rs`, over the library
authority `solver::level1_evaluate`). The two epochs point opposite ways:

| epoch | deals | pairs aware/blind/level | points |
|---|---|---|---|
| n_outer 50, n0 8 (live) | 72 | 33 / 19 / 20 | +262 of 6048 |
| n_outer 16, n0 4 | 192 | 76 / 83 / 33 | −226 of 16128 |

Per-pair margins have a median of exactly 0 and tails past ±60 in both
runs. The live lean is suggestive and under-powered; the reduced-epoch
lean goes the other way on a 2.7× larger sample. **The correctness case
for the fix is strong and the play case is unmade, and that is why the
flag is off.**

The result is also not stable against methodology: an earlier run of this
driver shared one belief stream per seat across deals at trick 1 (the
deal index was missing from the seed), and reported +158/82-81 reduced and
+52/26-26 live. Repairing the seed flipped both. At these sample sizes
that sensitivity is the headline.

Before a swap is even a question:

- **Enlarge the sample at BOTH epochs.** The reduced arm costs ~6 minutes
  per 192 mirrored deals; 1000+ deals per epoch is an afternoon. That is
  the sample size that could see an effect of a few points per hundred.
- **Then explain the epoch disagreement.** It may be noise. It may also be
  real: the aware belief might only pay once the outer sample is wide
  enough to exploit it, which is exactly what a live-beats-reduced split
  would look like. Sweeping n_outer at fixed n0 separates those.
- **Test the self-cancelling hypothesis.** In a mirrored pair both sides
  carry the bias in their blind arm. Pairing the aware epoch against a
  THIRD reference seat instead of against its own mirror would show
  whether the effect is being masked.
- **Bid, don't fix the contract.** The match frame is artificial: P30 held
  by T1 on every deal with no auction. A belief error about opponents'
  voids plausibly matters most on contracts that are close, which a fixed
  P30 on a random deal usually is not.

## Then, in order

1. **Arena gates.** The void-aware field is a new field model with its
   own policy id (`field:level0-voidaware-n{n0}-v1`). Whatever
   conformance the live field carries, the new one has to earn
   separately; a green O5 gate file is not an arena receipt.
2. **The deeper corpora.** O5's memo finding — that keying void-distinct
   positions apart costs −7% to +9% of distinct π keys and does not blow
   up — rests on one 14-hand corpus at one epoch. Transposition merging
   matters most where the O5 corpus is thinnest. Re-price on the FH
   corpus roots before trusting it.
3. **Declarations outside the corpus, in a GATE.** `verify_player` is all
   pip trumps; the O5 match cycles all nine declarations, so
   doubles-trump and no-trump are exercised in play — but only by a probe,
   never by an assertion. A pinned specimen of each in
   `tests/solver_inner_voids.rs` would close that properly.
4. **Level 2 and above.** O5 measured σ0 and level 1 only. A level-2
   walt models its partner at level 0; whether the epoch composes up the
   stack is unmeasured.
5. **The frozen artifacts.** A default swap re-bases every receipt,
   transcript and pinned oracle that names a σ0 choice — including the
   117-decision pre-slice anchor the identity gate stands on. That
   re-basing is the swap's real cost and it is a freeze event, not a
   commit.

## Done when

The epoch disagreement is resolved at a sample size that could see a real
effect, the arena gates are green, and Jason has said which epoch the live
player runs. Until then the flag stays off and the default stays
void-blind.
