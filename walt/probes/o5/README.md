# O5 — the cost of the no-void inner simplification, and the cost of fixing it

> **On `main` this directory is the record only** (landed 2026-12-28). The code
> and the probe binaries it describes (`Level0Field::void_aware`, `voidcensus`,
> `o5flip`, `o5level1`, `o5match`, `o5anchor`, `tests/solver_inner_voids.rs`)
> and the `inner-voids` card are at commit `2981e090` only (branch `walt-o5`,
> kept on origin); build there to reproduce. Main's own void-aware sampler is
> `InnerBelief::VoidsCounted`, a separate implementation. The match was first
> reported as a "dead heat"; that is **withdrawn** (its seed lacked the deal
> index): stage 4 below is the repaired run.

**EXPLORATORY TIER.** This directory sits below every evidentiary tier and
is cited by nothing above it. Probe numbers here become quotable results
only by brief amendment adding them to a verifier receipt. Estimates,
never receipts; not a P-A21 statement. The mirrored match below is
sampled play at small n and its two epochs disagree; it settles nothing
about strength in either direction.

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
void-aware epoch is off by default and, with it off, the whole workspace
suite and a 117-decision pre-slice σ0 oracle are unchanged. With it on, at
the live epoch, the π-cache traffic moves by −7% to +9% and the wall by
−6% to +16%. The feared memo blow-up from voids in the key did not happen
at this corpus: keying void-distinct positions apart costs a few percent
more distinct keys, rejection sampling costs a few percent more nodes, and
both are partly offset by the smaller subtrees the lawful fiber induces.
**That verdict is epoch-dependent and one specimen already shows it can
break** — see the tie-refinement caveat below.

**Whether it makes walt stronger is UNRESOLVED, and the two epochs point
opposite ways.** The mirrored match was run at two epochs. At the LIVE
epoch, 72 mirrored deals give the aware side 33 pairs to 19 with 20 level
and +262 points of 6048; both halves of that run agree in sign. At
n_outer 16 / n0 4, 192 mirrored deals give the BLIND side 83 pairs to 76
with 33 level and +226 points of 16128. Per-pair margins are centred on
zero with a median of 0 and tails past ±60 in both runs, so neither
result is decisive and they disagree with each other. **O5 does not say
which epoch plays better.** The correctness case for the fix is strong and
the play case is unmade; a default swap is not this probe's to propose.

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
  **This is the measurement sampler, not the shipping design.** Jason's
  ruling of 2026-09-05 is that the flag carries a rank/unrank sampler over
  a counting DP before it could go default: no rejection loop, `N =
  |lawful fiber|` for free at every node, stratification for free, and
  uniformity structural rather than argued. It targets the same
  distribution on the same support, so nothing measured here changes.
  Design and constraints are on [[inner-voids]].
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
whole workspace suite is green with the flag off: **128 test binaries, 0
failed**, and `walt/ci/check.sh` reports **PASS** end to end (fmt, clippy
with `-D float_arithmetic`, the no-float gates, the byte-diffed M0/M1
receipt replay, the concurrent test run, and the Lean trick-1 foundations
with their axiom audit).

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

**THE QUANTITY.** Every per-mille below is **P(the declaring side makes
its contract)**, exact on the sample. `level1_evaluate` reports
`P(banked_T1 ≥ t1_frame_bid)` — the make probability of the solver's
INTERNAL T1 frame, which equals the declaring side's only when the
declaring team is already T1; on a T0-declared hand (G1, among others) the
raw value is the probability the declaring side is SET. `o5level1` rotates
it. The argmax is taken on the raw value with the seat's own maximize
direction, so the rotation never changes a chosen tile — a defending seat
is MINIMISING the number printed beside its choice. Cross-checked against
the level-2 record's level-1 control at the G1 S2 trick-1 root: at
n_outer 200, n0 4 the void-blind arm returns **6-2 at 900‰**, the record's
value for that action.

**Receipt corpus, recommendation changes:**

| trick | decisions | moved | rate‰ | π keys aware/blind‰ | π hit rate blind‰ | π hit rate aware‰ | wall aware/blind‰ |
|---|---|---|---|---|---|---|---|
| 1 | 35 | 13 | 371 | 1065 | 107 | 107 | 1157 |
| 2 | 33 | 15 | 454 | 1088 | 139 | 129 | 1134 |
| 3 | 38 | 13 | 342 | 1068 | 237 | 239 | 1083 |
| 4 | 40 | 6 | 150 | 933 | 507 | 503 | 939 |
| 5–7 | 77 | 7 | 90 | 966 | 815 | 841 | 1011 |

**G1, all four seats, tricks 1–7:** 20 decisions evaluated, **7 moved
(350‰)**; π keys aware/blind 1026‰, wall aware/blind 996‰.

**G1, the walt seat S2 alone** — the hand Jason has the screenshots for.
G1 is declared by T0, Gran's own side, so S2 is maximising the column.

| trick | dead‰ | blind plays | aware plays | moved |
|---|---|---|---|---|
| 1 | 0 | 6-4 at 880‰ | 6-4 at 820‰ | no, but the value moves |
| 2 | 785 | 4-2 at 760‰ | 4-2 at 740‰ | no |
| 3 | 804 | 6-4 at 760‰ | **5-2** at 740‰ | **YES** |
| 4 | 745 | 2-2 at 760‰ | 2-2 at 740‰ | no |
| 5 | 821 | 4-2 at 640‰ | **5-2** at 600‰ | **YES** |
| 6 | 0 | 1-0 at 85‰ | 1-0 at 85‰ | no |
| 7 | — | forced 5-2 | forced 5-2 | — |

Over that line: 2 of 6 moved (333‰), π keys aware/blind 984‰, wall
aware/blind 860‰.

The trick-3 move is legible in the per-action values, which the raw file
now carries. Under the void-blind belief the five candidates price at
1-0:680 2-2:600 4-2:620 5-2:620 6-4:760, and 6-4 wins. Under the lawful
belief they price at 1-0:660 2-2:500 4-2:520 5-2:740 6-4:680: 5-2 gains
120‰ and 6-4 loses 80‰, and the order changes. The 80% of Gran's modeled
belief that the record had already refuted was holding 6-4 up.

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

**The memo price, answered — with one loud caveat.** Voids in the key
split positions the memo used to merge, so the fear was a cache blow-up.
Measured at the live epoch: distinct π keys move by −7% to +9% across the
corpus, hit rate by −1 to +3 points, wall by −6% to +16%. No blow-up. The
likely reason is that the split is offset — the lawful fiber is smaller
and induces smaller subtrees, so the aware arm does less work per node
even while it can merge less.

**The caveat is not hypothetical.** At the G1 S2 trick-1 root run at
n_outer 200, n0 4 (the level-2 probe's epoch, not the live one), the aware
arm used **8.0× the distinct π keys and 6.0× the wall** of the blind arm.
Most of that is tie refinement rather than key splitting: the blind arm
separated its top two on the first pass (1 round), the aware arm did not
and bought a second round at 4× the worlds, which is ~5× the work before
any key effect. But it is a real cost, it is not visible at the live
epoch, and it points the same way as the general caveat: **this is one
14-hand corpus at one epoch, and the memo argument has not been tested
where transposition merging matters most.**

## Stage 4 — the mirrored match

`walt/src/bin/o5match.rs`; raw outputs `stage4_match_192deals_n16x4.txt`,
`stage4_match_live_deals0-24.txt`, `stage4_match_live_deals24-72.txt`.

The driver decides every play with `solver::level1_evaluate` — the library
authority — so it adds no fourth copy of the level-1 policy and no second
implementation of the epoch. It could not be built on `playout.rs` or
`walt_bridge.rs`: each carries a PRIVATE `Key`/`PiKey`/`Solver`, and
`playout.rs`'s copy deliberately retains the filed §3.4 banked-PiKey
defect.

**The mirror.** Each deal is played twice: game A with T1 void-aware and
T0 void-blind, game B with the epochs swapped. The deal is identical, so
deal luck cancels exactly and the pair totals sum to 84 (asserted every
deal, never assumed). **The frame is declared and artificial:** contract
P30 held by T1, S1 leads trick 1, declaration cycles over all nine
straight declarations (doubles-trump and no-trump included, which is where
`stepped_voids`' delegation to the rules layer gets exercised in play).
There is no auction, and no claim that P30 is a reasonable contract on any
given deal.

**Seeds.** Both arms of a pair share every belief seed: the stream is
`SplitMix64` over (deal index, seat, played mask), and the EPOCH is
deliberately not one of those coordinates. So within a pair the outer draw
sequence is identical and the only difference is the modeled minds. The
deal index entered that seed as a repair — the first version of this
driver omitted it, which gave every deal the same stream per seat at
trick 1, where the played mask is empty. The tables below are from the
repaired driver; the pre-repair run is described under "what moved" at the
end of this section.

| epoch | deals | games | aware pts | blind pts | margin | pairs aware/blind/level | contracts made aware/blind |
|---|---|---|---|---|---|---|---|
| n_outer 16, n0 4 | 192 | 384 | 7951 | 8177 | **−226 of 16128** | 76 / 83 / 33 | 61 / 61 |
| n_outer 50, n0 8 (LIVE) | 72 | 144 | 3155 | 2893 | **+262 of 6048** | **33 / 19 / 20** | 27 / 25 |

**Per-pair point margin, aware minus blind** — this is what sizes the
noise, and it is wide:

| epoch | deals | min | median | max | sum |
|---|---|---|---|---|---|
| n_outer 16, n0 4 | 192 | −64 | 0 | +46 | −226 |
| n_outer 50, n0 8 | 72 | −62 | 0 | +54 | +262 |

**The reading: unresolved, and the two epochs disagree.** At the live
epoch the aware side leads 33 decided pairs to 19, and both halves of that
run agree in sign (deals 0–24 give +112, deals 24–72 give +150). At the
reduced epoch, on a sample 2.7× larger, the blind side leads 83 to 76.
A median pair margin of exactly 0 with tails past ±60 in both runs is the
shape of a distribution whose mean is small compared with its spread. 33
against 19 over 52 decided pairs is suggestive and under-powered; no
interval is computed here because O6 is unbuilt, and this probe does not
convert it into a claim.

**What that means, stated carefully.** Fixing a large, exact, systematic
error in the modeled minds' beliefs moved a great many decisions and did
not clearly move the scoreboard. Readings that remain open, none chosen
here: the bias may be partly self-cancelling in a mirrored pairing where
both sides carry it in the blind arm; the pmake objective may be flat
enough near the argmax that a changed decision is usually a near-tie; the
effect may be real but smaller than these samples can see; or it may be
genuinely epoch-dependent, which is what a live-vs-reduced disagreement
would look like if the aware belief only pays once the outer sample is
wide enough to exploit it. The cheap next step is more deals at BOTH
epochs — the reduced arm costs about 6 minutes per 192 mirrored deals.

**What moved when the seed was repaired.** The pre-repair run, which
shared one stream per seat across deals at trick 1, reported the reduced
epoch at +158 for aware (82/81/29) and the live epoch at +52 (26/26/20).
Both flipped or widened under independent per-deal streams. That
sensitivity is itself a caution: at these sample sizes the result is not
stable against a change in the seeding of the draws, let alone against a
change of epoch.

## What was skipped, and why

**Not measured:** the void epoch at level 2 or above. And the
declarations are exercised unevenly — `verify_player` is all pip trumps,
so stages 1 and 3 see no doubles-trump and no no-trump hand. The stage-4
match cycles all nine declarations and so does exercise them in play, but
by a probe rather than by an assertion: no gate pins a doubles-trump or
no-trump void specimen. `stepped_voids` delegates follow to the rules
layer's `Decl::follows`, so those declarations are correct by delegation;
"correct by delegation" is an argument, not a gate.

**Under-tested:** the memo finding rests on one 14-hand corpus at one
epoch, and transposition merging matters most at depths this corpus is
thinnest at.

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

cargo build --release --bin o5match
./target/release/o5match --deals 192 --n-outer 16 --n0 4 \
    > probes/o5/stage4_match_192deals_n16x4.txt
./target/release/o5match --deals 24 --n-outer 50 --n0 8 \
    > probes/o5/stage4_match_live_deals0-24.txt
./target/release/o5match --from 24 --deals 48 --n-outer 50 --n0 8 \
    > probes/o5/stage4_match_live_deals24-72.txt
```

Choices and counts are reproducible; walls are not.

The pre-slice anchor is regenerated by checking out `a0d594b` into a
detached worktree, copying `walt/src/bin/o5anchor.rs` in unchanged, and
running it — the comparison is only meaningful when the OLD binary
produces the file.
