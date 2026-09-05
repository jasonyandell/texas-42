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

## The blocking item: no strength evidence exists

**Nothing in O5 says the void-aware player is stronger.** A changed
decision is a changed decision. The mirrored match (O5's stage 4) was
NOT run, and the reason is structural: the match harnesses
(`walt/src/bin/playout.rs`, `walt/src/bin/walt_bridge.rs`) each carry a
private copy of `Key`/`PiKey`/`Solver`, and `playout.rs`'s copy
deliberately retains the filed §3.4 banked-PiKey defect. Porting the
epoch into them would create a second implementation of it inside a
binary frozen around a known defect.

**The clean route** is a small self-play driver over the library's
`solver::level1_evaluate_counted` — the one authority the O5 level-1
probe already uses — seating a void-aware level-1 against a void-blind
level-1 on mirrored deals, both arms at the same declared epoch, and
reporting marks and points. 24–48 mirrored hands is informative; at the
live epoch (n_outer 50, n0 8) a level-1 decision runs ~0.1–1.5 s, so a
full mirrored pair is minutes, not hours. This driver does not exist.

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
3. **Declarations outside the corpus.** `verify_player` is all pip
   trumps. `stepped_voids` delegates follow to `Decl::follows` over
   `effective_incidence`, so doubles-trump and no-trump are correct by
   delegation rather than by this corpus — but they are not
   *exercised* by it. A specimen of each in the gate file would close
   that.
4. **Level 2 and above.** O5 measured σ0 and level 1 only. A level-2
   walt models its partner at level 0; whether the epoch composes up the
   stack is unmeasured.
5. **The frozen artifacts.** A default swap re-bases every receipt,
   transcript and pinned oracle that names a σ0 choice — including the
   117-decision pre-slice anchor the identity gate stands on. That
   re-basing is the swap's real cost and it is a freeze event, not a
   commit.

## Done when

The self-play driver exists over the library authority, a mirrored match
has been run and reported at exploratory tier, the arena gates are
green, and Jason has said which epoch the live player runs. Until then
the flag stays off and the default stays void-blind.
