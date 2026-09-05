# O5 — the cost of the no-void inner simplification, and the cost of fixing it

**EXPLORATORY TIER.** This directory sits below every evidentiary tier and
is cited by nothing above it. Probe numbers here become quotable results
only by brief amendment adding them to a verifier receipt. Estimates,
never receipts; not a P-A21 statement. No strength claim is made or
implied anywhere below.

Obligation O5 of `walt/SCENARIO-PLAYER.md` §10 — "cost of the no-void
inner simplification, ablation probe" — filed 2026-08-18, never run until
now.

## What this means and what it cost

**The defect.** SCENARIO-PLAYER.md Def 4.3 declares that walt's *modeled
minds* draw their belief worlds from the **no-void sizes-fiber** — a
shuffle of the unseen tiles into the other seats' hand sizes that ignores
the voids the public record has already proved. Walt's *outer* sampler has
always been void-correct. So the seat believes the truth about its
opponents while every mind it models believes a fiction, and the fiction
is not noise: every impossible world errs the same way, handing a void
seat a tile it cannot hold and draining that tile from the seats that must
hold it. **It is a bias floor, not variance. It does not shrink with n0 —
and measured below, the disagreement it causes GROWS with n0.**

**Three answers, in order of confidence.**

1. **The dead fraction is large and it is exact.** Over the 392 decision
   points of the corpus, the median decision at tricks 3 through 6 has a
   third of its modeled belief refuted by the record, and the worst has
   988 of every 1000 worlds refuted. These are exact integer counts, not
   estimates.
2. **It changes what the modeled minds do, and more as they think
   harder.** At the σ0 level the flip rate over 243 unforced points is
   102‰ at n0 = 2, 189‰ at n0 = 8, 164‰ at n0 = 32. Zero flips at points
   where the record has proved nothing, at every n0 — the fix is exactly
   inert where there is nothing to condition on, which is also a
   correctness signal.
3. **It changes what the live level-1 player plays, at 90‰ to 454‰ of
   decisions depending on the trick, and it does so through TWO
   independent channels.** The second channel was not anticipated by the
   obligation: even at trick 1, where the record has proved nothing at
   all, 12 of the 13 level-1 recommendation changes occur at points with a
   **zero** dead fraction. Those come from voids revealed *inside the
   modeled continuation* — a modeled seat that fails to follow deep in the
   tree proves a void that the void-aware key carries forward and the
   void-blind key discards.

**What the fix cost to build.** Nothing that shows up as a price. The
void-aware epoch is off by default and, with it off, 124 test binaries and
a 117-decision pre-slice σ0 oracle are unchanged. With it on, the π-cache
traffic moves by at most ±9% and the wall by at most +29% at trick 1;
over the whole level-1 corpus the aware arm was **faster** at four of the
six tricks measured. The feared memo blow-up from voids in the key did not
happen at this corpus: keying void-distinct positions apart costs a few
percent more distinct keys, and rejection sampling costs a few percent
more nodes, and the two roughly cancel against the smaller subtrees the
lawful fiber induces.

**What this does NOT establish.** Nothing here says the void-aware player
is stronger. A changed decision is a changed decision; only a match says
which is better. **The mirrored match was not run** — see "What was
skipped" below. A default swap is not this probe's to propose.

## Declared configuration

- **Corpus.** `rob/receipts/verify_player.txt` — 13 hands, rob's own
  determinism freeze, read here as a corpus of lawful play and never as an
  axiom (TRUST-01) — plus the Gran G1 anchor
  `walt/probes/gran/g1.receipt.txt` (1 hand, EXPLORATORY, on branch
  `walt-gran` at commit `32aa14f`). G1 is passed to every binary with
  `--extra <path>` rather than vendored here, so this probe never becomes
  a second authority for it. 14 hands, 392 decision points.
- **The two epochs.**
  - *void-blind* — `Level0Field::new(n0)`, id `field:level0-n{n0}-v1`.
    SCENARIO-PLAYER.md Def 4.3. The DEFAULT, and the epoch of every
    existing receipt, gate and frozen transcript.
  - *void-aware* — `Level0Field::void_aware(n0)`, id
    `field:level0-voidaware-n{n0}-v1`. O5 stage 2. A different field
    model, so a different policy id: the two are never compared as the
    same object.
- **The switch.** `Key::voids: Option<[u32; 4]>` — `None` is void-blind,
  `Some(v)` is void-aware. It is the SINGLE authority for the epoch: the
  root seeds it from the record's own derived voids
  (`ContinuationFrame::void_aware_key`), `key_step` and
  `Solver::child_after_play` recompute it from each play through the rules
  layer's own `Decl::follows`, and `Solver::pi` consumes it. Nothing
  stores voids and the record as two authorities that can drift.
- **The sampler.** Shuffle-and-reject, `solver::sample_belief` — the same
  function the outer sampler has always used, called with the carried mask
  instead of zero. Acceptance was never pathological on this corpus (the
  worst point accepts 12 of 1000 draws and is a 6-world fiber, so the loop
  is short in absolute terms); no exact classed sampler was needed and
  none was shipped. An empty lawful fiber is a loud panic naming the
  frame, never an unbounded retry: `sample_belief` decides emptiness by
  counting before it draws.
- **Live epoch, level 1.** n_outer = 50, n0 = 8, per-move 120 s, tie
  refinement per Def 6.3 (4× per round, bounded at 16×) — the
  `walt_bridge` defaults. Both arms share one frozen probe seed
  `0x0FE51A17000000A5`, so the OUTER draw sequence is identical and every
  difference is the modeled minds.
- **Randomness.** The frozen `INNER_SEED` derivation only. No wall clock,
  no global RNG, no ambient entropy. Both epochs are pure functions of
  (seat, hand, record).
- **Arithmetic.** Exact integers and rationals throughout; every ratio is
  reported in per-mille floored toward zero. No floats anywhere.
- **Walls** are the only approximate quantities here, are contended
  (the machine ran other agents' jobs concurrently), and are reported only
  as ratios plus raw microseconds.

## Stage 1 — the dead-sample census (exact)

`walt/src/bin/voidcensus.rs`; raw output `stage1_census.txt`.

Both counts come from the existing kernel authorities, not from new fiber
arithmetic: `Kernel::unconstrained_count()` is the sizes-fiber (σ0's
actual sampling space) and `Kernel::count()` is |Φ(C)|, the lawful fiber,
via the §2.1 grouped-multinomial DP. DEAD = sizes − lawful.

**Every decision point, by trick.** Dead fraction in per-mille.

| trick | n | min | median | max | all-dead‰ n0=2 (max) | all-dead‰ n0=8 (max) | nodes with a live void |
|---|---|---|---|---|---|---|---|
| 1 | 56 | 0 | 0 | 838 | 702 | 243 | 6/56 |
| 2 | 56 | 0 | 0 | 888 | 788 | 387 | 26/56 |
| 3 | 56 | 0 | 333 | 979 | 960 | 849 | 39/56 |
| 4 | 56 | 0 | 363 | 988 | 976 | 908 | 49/56 |
| 5 | 56 | 0 | 333 | 982 | 964 | 865 | 56/56 |
| 6 | 56 | 0 | 250 | 933 | 871 | 575 | 56/56 |
| 7 | 56 | 0 | 0 | 666 | 444 | 39 | 56/56 |

**Unforced points only** — where a mind actually samples. Trick 7 has
none: every seat holds one tile.

| trick | n | min | median | max |
|---|---|---|---|---|
| 1 | 39 | 0 | 0 | 815 |
| 2 | 36 | 0 | 333 | 888 |
| 3 | 42 | 0 | 333 | 979 |
| 4 | 43 | 0 | 363 | 965 |
| 5 | 42 | 0 | 285 | 982 |
| 6 | 41 | 0 | 333 | 933 |

**By void liveness.** The zero-void class is exactly the zero-dead class,
which is the sanity check the census owes: with no deduced void the two
fibers coincide.

| hidden slots carrying a void | n | median dead‰ | max dead‰ |
|---|---|---|---|
| 0 | 104 | 0 | 0 |
| 1 | 75 | 571 | 916 |
| 2 | 103 | 333 | 988 |
| 3 | 110 | 250 | 979 |

**The G1 anchor reproduced.** The Gran hand's walt seat is S2. Its own six
unforced decisions, exact:

| trick | ply | lawful | sizes | dead‰ |
|---|---|---|---|---|
| 1 | 2 | 46,558,512 | 46,558,512 | 0 |
| 2 | 2 | 432,432 | 2,018,016 | 785 |
| 3 | 2 | 17,640 | 90,090 | 804 |
| 4 | 0 | 8,820 | 34,650 | 745 |
| 5 | 0 | 300 | 1,680 | 821 |
| 6 | 2 | 12 | 12 | 0 |

That is the 100% / 21% / 20% / 25% / 18% / 100% lawful-ratio line the Gran
run reported, recomputed here from the kernel authorities.

## Stage 2 — void-aware inner minds, gated, default OFF

Library changes, all additive, all behind the epoch marker:

- `Key` and `PiKey` carry `voids: Option<[u32; 4]>`.
- `stepped_voids` — the one void update, applied by both `key_step` and
  `Solver::child_after_play`. Follow is decided by `Decl::follows` over
  `effective_incidence`, the rules layer's single predicate for every
  declaration including doubles-trump and no-trump. Suit logic is not
  reimplemented.
- `Solver::pi` replaces its inline shuffle with a call to
  `sample_belief`, passing the carried mask. With the mask all-zero the
  rejection test cannot fire, so the void-blind draw is bit-identical to
  the old inline loop: same stream, same shuffles, same worlds, same
  subsequent dice seeds.
- `ContinuationFrame::void_aware_key()` and `Level0Field::void_aware(n0)`
  are the opt-in; `Level0Field::new(n0)` is unchanged and remains the
  default everywhere.

**Gates** — `walt/tests/solver_inner_voids.rs`, 7 green, one coordinate
per law plus two pinned strictness witnesses:

| gate | law |
|---|---|
| `carried_voids_match_the_record_at_every_ply` | accumulation, against two independent derivations (`continuation_frame`'s own replay loop and `voids_before_trick`), at all 28 plies of all 13 receipt hands |
| `every_void_aware_world_is_lawful_and_the_blind_ones_are_not` | lawfulness by `Kernel::contains` at h8-t4, and the void-blind arm's ≥900‰ refuted draws there |
| `rejection_is_exactly_the_lawful_predicate` | uniformity BY CONSTRUCTION — on one seed the void-aware stream is element-for-element the lawful subsequence of the void-blind stream, so per-world probability is exactly 1/Z |
| `the_small_fiber_support_is_covered_exactly` | exhaustive support coverage on a 7-world fiber, plus a pinned per-world count vector |
| `a_void_distinct_pair_with_equal_kappa_keys_apart_only_in_the_new_epoch` | key distinctness: one key in the default epoch, two in the void-aware one, on an exhibited legal play pair |
| `the_void_aware_field_changes_a_pinned_sigma0_choice` | STRICTNESS — h8-t5 S3, blind plays 5-3, aware plays 0-0 |
| `the_default_epoch_reproduces_the_pre_slice_oracle` | the default epoch has not moved |

**The identity evidence, and why it is not self-certified.** The
pre-slice σ0 oracle in `preslice_sigma0_anchor.txt` — 117 decisions —
was produced by running byte-identical source in a detached worktree at
commit `a0d594b`, this slice's parent, *before* `Key` carried a marker.
The post-slice binary reproduces it with a clean `diff`. Separately, the
whole workspace suite is green with the flag off: **124 test binaries, 0
failed**.

## Stage 3 — the measurement

### σ0 alone

`walt/src/bin/o5flip.rs`; raw output `stage3_sigma0_flip.txt`. 243
unforced points, both epochs at the same information state.

**Flip rate per trick, per-mille of unforced points:**

| trick | n | n0 = 2 | n0 = 8 | n0 = 32 |
|---|---|---|---|---|
| 1 | 39 | 25 | 25 | 0 |
| 2 | 36 | 277 | 250 | 305 |
| 3 | 42 | 71 | 261 | 214 |
| 4 | 43 | 139 | 325 | 255 |
| 5 | 42 | 71 | 214 | 190 |
| 6 | 41 | 48 | 48 | 24 |
| all | 243 | **102** | **189** | **164** |

**Flip rate by dead-fraction band** — the effect tracks the cause, and is
exactly zero where the record has proved nothing:

| dead‰ band | n | n0 = 2 | n0 = 8 | n0 = 32 |
|---|---|---|---|---|
| 0 | 117 | 0 | 0 | 0 |
| 250–500 | 30 | 100 | 266 | 333 |
| 500–750 | 54 | 240 | 314 | 222 |
| 750–1000 | 42 | 214 | 500 | 428 |

**The n0 reading.** 102‰ → 189‰ → 164‰ is not a shrinking sequence. A
variance defect would shrink; a bias floor need not, and here the
disagreement rises sharply from n0 = 2 to n0 = 8 before flattening. The
natural reading is that more draws from the wrong distribution converge
harder onto the wrong argmax, so the two epochs separate rather than
converge. Stated as a reading, not a result: three n0 values on one
corpus do not establish a limit.

**σ0 price.** At the σ0 level the π cache is not exercised — a level-0
mind's inner field is Dice, so `pi` is entered exactly once per call, and
the hit rate is 0‰ in both arms by construction. What moves is nodes and
wall: aware/blind is 1012‰ of nodes and 1066‰ of wall at n0 = 2, and
1017‰ / 1113‰ at n0 = 8. Rejection sampling costs single-digit percent.

### The live level-1 player

`walt/src/bin/o5level1.rs`; raw outputs `stage3_level1_trick{1,2,3,4}.txt`,
`stage3_level1_trick5-7.txt`, `stage3_level1_g1.txt`. Both arms are
`level1_evaluate_counted` — the one authority, not a fourth copy of the
policy — at n_outer = 50, n0 = 8.

**Receipt corpus, recommendation changes:**

| trick | decisions | moved | rate‰ | π keys aware/blind‰ | π hit rate blind‰ | π hit rate aware‰ | wall aware/blind‰ |
|---|---|---|---|---|---|---|---|
| 1 | 35 | 13 | 371 | 1065 | 107 | 107 | 1288 |
| 2 | 33 | 15 | 454 | 1088 | 139 | 129 | 958 |
| 3 | 38 | 13 | 342 | 1068 | 238 | 239 | 1113 |
| 4 | 40 | 6 | 150 | 933 | 508 | 504 | 920 |
| 5–7 | 77 | 7 | 90 | 966 | 816 | 841 | 767 |

**G1, all four seats, tricks 1–7:** 20 decisions evaluated, **7 moved
(350‰)**; π keys aware/blind 1026‰, wall aware/blind 1015‰.

**G1, the walt seat S2 alone** — the hand Jason has the screenshots for:

| trick | dead‰ | blind plays | aware plays | moved |
|---|---|---|---|---|
| 1 | 0 | 6-4 (120‰) | 6-4 (180‰) | no — but the VALUE moves |
| 2 | 785 | 4-2 (240‰) | 4-2 (260‰) | no |
| 3 | 804 | 6-4 (240‰) | **5-2** (260‰) | **YES** |
| 4 | 745 | 2-2 (240‰) | 2-2 (260‰) | no |
| 5 | 821 | 4-2 (360‰) | **5-2** (400‰) | **YES** |
| 6 | 0 | 1-0 (915‰) | 1-0 (915‰) | no |
| 7 | — | forced 5-2 | forced 5-2 | — |

Over that line: 2 of 6 moved (333‰), π keys aware/blind 984‰, wall
aware/blind 860‰ — the aware arm was faster.

**The second channel, and it was not anticipated.** At trick 1 the
record has proved nothing: 31 of the 35 trick-1 level-1 decisions sit at
a dead fraction of exactly 0. Yet 13 recommendations moved, and **12 of
those 13 are at dead-fraction-0 points**. The σ0-only probe flips
*nothing* at dead 0 — a single σ0 call at a void-free root draws
identically in both epochs, as it must. The difference is depth: a
level-1 solve walks the modeled continuation, modeled seats fail to
follow inside it, and those proved voids are carried by the void-aware
key and thrown away by the void-blind one. So the no-void simplification
costs walt decisions **even in positions where the public record is
empty**, through voids the model itself has established. The census in
stage 1 measures the first channel only and is a lower bound on the
mechanism.

**The memo price, answered.** Voids in the key split positions the memo
used to merge, so the fear was a cache blow-up. Measured: distinct π keys
move by −7% to +9% across the corpus, hit rate by −1 to +3 points, wall by
−23% to +29%. There is no blow-up at this corpus. The likely reason is
that the split is offset — the lawful fiber is smaller and induces smaller
subtrees, so the aware arm does less work per node even while it can merge
less. **Caveat:** this is one 14-hand corpus at one epoch; the memo
argument has not been tested at the depths where transposition merging
matters most.

## What was skipped, and why

**Stage 4, the mirrored match, was NOT run.** The existing match harnesses
(`walt/src/bin/playout.rs`, `walt/src/bin/walt_bridge.rs`) each carry a
PRIVATE copy of `Key`, `PiKey` and `Solver` — `playout.rs`'s copy is
documented in its own header as deliberately retaining the filed §3.4
banked-PiKey defect. Running a match through them would mean writing a
second implementation of the void epoch inside a binary that is
intentionally frozen around a known defect. That is the opposite of the
discipline the rest of this slice followed (`level1_evaluate_counted`
exists precisely so no fourth copy of the level-1 policy was created).
The clean route is a small self-play driver over the library's
`level1_evaluate_counted`, which does not exist yet. It is the first item
on the kanban card `kanban/backlog/inner-voids.md`.

Consequently **no strength claim of any kind is available from this
probe**, and none is made.

**Not measured:** the void epoch at level 2 or above; behavior on
declarations other than the corpus's (pip trumps only appear in
`verify_player`; no doubles-trump or no-trump hand is in it, so the
follow semantics under those declarations are exercised by the rules
layer's own gates and by `stepped_voids`' delegation to it, not by this
corpus); and the memo cost at depths beyond trick 1.

## Reproducing

From `walt/`:

```
cargo build --release --bin voidcensus --bin o5flip --bin o5level1
G1=../walt/probes/gran/g1.receipt.txt   # branch walt-gran, commit 32aa14f

./target/release/voidcensus --extra $G1 > probes/o5/stage1_census.txt
./target/release/o5flip --n0 2 --n0 8 --n0 32 --tricks 1-7 --extra $G1 \
    > probes/o5/stage3_sigma0_flip.txt
for t in 1 2 3 4; do
  ./target/release/o5level1 --tricks $t-$t --n-outer 50 --n0 8 \
      > probes/o5/stage3_level1_trick$t.txt
done
./target/release/o5level1 --tricks 5-7 --n-outer 50 --n0 8 \
    > probes/o5/stage3_level1_trick5-7.txt
./target/release/o5level1 --extra $G1 --tricks 1-7 --n-outer 50 --n0 8 \
    > probes/o5/stage3_level1_g1.txt
```

Choices and counts are reproducible; walls are not.

The pre-slice anchor is regenerated by checking out `a0d594b` into a
detached worktree, copying `walt/src/bin/o5anchor.rs` in unchanged, and
running it — the comparison is only meaningful when the OLD binary
produces the file.
