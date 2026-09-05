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

## The blocking item: the fix wins nothing measurable at the table

The mirrored match ran (`walt/src/bin/o5match.rs`, over the library
authority `solver::level1_evaluate`). At the LIVE epoch, 72 mirrored
deals finish **26 pairs to 26** with a point margin of 0.9% of the pool
and two fewer contracts made by the aware side; at n_outer 16 / n0 4, 192
mirrored deals finish 82 pairs to 81. The first two live chunks disagreed
in sign. **This is a dead heat, not a win, and it is the reason the flag
is off.**

So the case for a default swap is currently a correctness argument with
no play evidence behind it. Before the swap is even a question, the dead
heat has to be resolved one way or the other:

- **Enlarge the sample.** The reduced-epoch arm costs ~5 minutes per 192
  mirrored deals; 1000+ deals is an afternoon. If the true effect is a
  few points per hundred hands, that is the sample size that sees it.
- **Then explain it.** Three readings are open and untested. The bias may
  be self-cancelling in a mirrored pairing where both sides carry it in
  the blind arm. The pmake objective may be flat near the argmax, so a
  changed decision is usually a near-tie worth nothing. Or the sample is
  simply too small. The first is testable by pairing the aware epoch
  against a THIRD reference seat instead of against its own mirror.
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

The dead heat is resolved at a sample size that could see a real effect,
the arena gates are green, and Jason has said which epoch the live player
runs. Until then the flag stays off and the default stays void-blind.
