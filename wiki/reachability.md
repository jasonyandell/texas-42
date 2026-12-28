# Strict Straight Reachability

[Home](Home.md) · owns: feasible ≠ reachable, the unreachable witnesses, the first-trick test, the exact
reachable count (43 bits) and the older bounds, symbolic (deal-free) reachability witnesses · Sources: both packages Math §7.13, **rec Math
§7.13.7** (rec-only). Related: [minimal-support-normal-form](minimal-support-normal-form.md),
[support-dynamics](support-dynamics.md), [open-problems](open-problems.md).

**Feasibility is not reachability.** Hall answers "does a hidden assignment exist
now?"; reachability asks "could a valid deal plus a legal actor-attributed prefix have
produced exactly this support?" The reachable support image `R_Str^m` is the image of
legal contracted-hand prefixes under the feasible normal form [Definition, REACH-01].

## Structure theorems (all shared)

- **Viewer gauge** [Corollary — proved, REACH-01A]: seat rotation bijects all four
  viewer-indexed domains; a viewer-relative code stores no absolute viewer id.
- **Reachable-domain minimality** [Theorem — proved, REACH-02]: restricting the normal
  form to legal prefixes deletes unrealized classes but never lets two distinct
  reachable fibers merge.
- **No runtime flag** [Corollary — proved, REACH-03]: states built by legal
  constructors are reachable by induction; external states need exact validation,
  after which tag and witness are erasable. v0.7 sharpens this into the
  *proof-irrelevance* clarification (witnesses never refine game equality) — see
  [discrepancies D1](discrepancies.md).
- **50 capacity profiles** [Theorem — proved + finite verification, REACH-04]: a
  hidden-capacity triple occurs iff `max − min ≤ 1`; exactly `8 + 7·6 = 50` labeled
  profiles, so capacities are *derived from trick progress*, never three free fields.
- **Seven leadable contexts** per declaration with lead-fiber sizes `{1..7}`
  [Theorem — proved, REACH-05] ([declaration-algebra](declaration-algebra.md)).
- **Schedule language** [Theorem — proved (projection-exact), REACH-06]: with `j`
  completed tricks, at most `j` distinct void contexts, or `j+1` when the newest is
  held only by already-acted current-trick followers `F(B)`; census counts `A_j`,
  `T_{j,1}`, `T_{j,2}` verified [REACH-06A].
- **Lead-witness necessity** [Theorem — proved, REACH-07]: every used void context
  must have a lead-fiber tile already outside the hidden pool.
- **Exact witness criterion + decidability** [Theorems — proved, REACH-08/09]:
  a support is reachable iff a replay witness (deal + contract + legal prefix +
  claimed normal form) validates; membership is decidable by (impractically large)
  exhaustive search.

## Feasible-but-unreachable witness

**[Constructed counterexample + finite verification, Math §7.13.5, REACH-10]**
Capacities (6,6,6); 18-tile pool `σ₀ ∪ doubles ∪ {2:1,3:1,3:2,4:1,4:2}`;
`P₁ = U \ σ₀`, `P₂ = P₃ = U`. Hall-feasible and already reduced — yet among all 450
static zero/one-void-context generators only two decode to it (zeros-trump called-7
and NT context-0, both with only seat 1 void), and in both the *entire lead fiber is
inside the hidden pool*, violating lead-witness necessity. In the Lean kernel since
2026-12-27, by a shorter argument (`LeadWitness.lean`; see [lean](lean.md) §5, K11). Hence
`R_Str ⊊ N(feasible)`: reachability is not capacities, not schedule, not Hall.

## Second feasible-but-unreachable witness — and the follower-supply obstruction

**[Exchange-adjudicated CONFIRMED (ALL_PASS; 3/3 referees SOUND) — external tier
([claim-ledger](claim-ledger.md)), not a corpus theorem, not a kernel proof]**
Witness `(NT, capacities (6,6,6), V₁={6}, 18-tile pool)`. Unlike REACH-10, this support
*passes* all four outer necessary checks — capacity shape, schedule admissibility,
**lead-witness**, and Hall — yet is still unreachable: exhausting all 450 static
generators yields exactly three decoder matches and, across all 425,520 trace
candidates, **0 realizers**. So the outer necessary language is *not tight* even at the
`j=1` equal-capacity one-void phase, settling [open-problems](open-problems.md) Q2
negatively. Source: `exchange/inbox/002-outer-language-tightness.md`, verified program
`exchange/adjudication/programs/002.py` (16/16 PASS, 0.9s); three referees each
re-verified by an independent method (1,276,560-trace single-layer enumeration; a
301,860-state recursive game DFS with max-flow feasibility; corpus ID/integer
cross-check).

**Follower-supply obstruction** — a new fifth, mechanically-checkable necessary
condition beyond the four outer checks: a singleton hidden void in context `q` at the
`(6,6,6)` phase requires at least two distinct `σ_q` tiles outside the used pool `U`;
here `σ₆ \ U = {6:6}` supplies only one, which is exactly what kills this witness.
This is exactly what dispatch 007 quantified — see REACH-19 below: the generalized
filtered census drops the ceiling from 46 to **45 bits** (exchange-adjudicated).

rob's `verify_unreachable` binary independently reproduces all of this in Rust —
4/4 classic checks pass, 3 of 450 generators decode, 425,520 candidates, 0 realizers,
fifth check rejects (`x-r_unr_002_*` lines; [verification](verification.md)) —
conformance evidence, not a status upgrade.

## The exact count: 6,518,424,077,811 (REACH-21, closes OPEN-11)

**`|R_Str^m|` = 6,518,424,077,811**, between 2⁴² and 2⁴³, so the optimal fixed-width
standalone code has **43 bits**. [Exhaustive computation, 2026-12-25, by two programs
that share no code and use different methods. Not a corpus theorem, not a kernel
proof, no exchange panel. **Not reproduced by rob as a whole**; rob reproduces the
opening (`1,145,980,847`), (6,6,6) (`2,247,550,740`), (6,5,6) and (6,6,5) (`3,474,948,235` each), six-completed-trick slice (`159,771`) and terminal singleton (`1`) below — conformance
evidence only, the five remaining one-trick profiles and tricks 2–5 remain unchecked by rob.]

| completed tricks `7 − max k` | reachable supports |
|---|---:|
| 0 | 1,145,980,847 |
| 1 | 155,254,187,341 |
| 2 | 2,168,292,095,794 |
| 3 | 3,626,368,998,985 |
| 4 | 563,746,386,948 |
| 5 | 3,616,268,124 |
| 6 | 159,771 |
| 7 | 1 |
| all 50 capacity profiles | **6,518,424,077,811** |

- **Method.** The first program counts the supports that satisfy necessary conditions
  and subtracts those that no legal play produces, found with complete tables of the
  sets of tiles that can have been played (a SAT decider settles the leftovers with
  five and six completed tricks). The second lists all records of all nine
  declarations for one pool of each pip-renaming class, groups them by support, and
  searches a legal play for each record, from the last trick back to the first. They
  agree in each of the 35 profiles counted separately and in each of the 131,315
  classes of pools.
- **It is the same object.** Same moments (every point between two plays, all 50
  profiles), viewer fixed, hidden seats labelled, declaration, leader, own hand and
  void record forgotten, one terminal support. On 2026-12-27 the v0.7 package's own
  code was run against the count's definitions: the rules agree on all 9 × 28 leads
  and every pair of tiles; at 5,800 moments of 200 random legal hands the records fit,
  and 2,654 supports enumerated deal by deal gave the same normal form; the count's
  decider finds a play for 200 of them, and rejects both unreachable witnesses above.
- **It fits every bound on this page**: 44,352,165 < 17,668,066,045 < 36,913,384,410 <
  36,978,961,138 < **6,518,424,077,811** < 33,297,009,347,414 < 33,737,166,807,767 <
  64,123,542,674,901. In every single profile it also lies between the no-void count
  (REACH-20) and the REACH-11 outer count, and it equals the no-void count in the
  seven profiles where no void can change the support: (7,7,7), (7,6,7), (7,7,6), the three with one
  hidden tile, and the end.
- **What it rests on.** Both programs use the same written arguments: when two records
  give the same support, three necessary conditions, and the renaming of pips and
  hidden seats (the profiles with only seat 3, or seats 1 and 3, one tile short are
  taken from their mirror images). Each program had an error that testing exposed and
  that was corrected before the final comparison.
- **What it does not give.** A short test for reachability at every capacity profile
  (OPEN-12, next section), a practical
  43-bit numbering, or the declaration-*tagged* census `|R~|`, which was not counted.
- **Source.** The programs, their results per class, and the definition check are in
  the project's private papers repository (`verify/exact/`, `verify/exact/second/`,
  `verify/same_question.py`).
- **Rob six-trick endgame reproduction** [rob conformance receipt, tier 4,
  2026-12-28 — **six-trick slice and terminal singleton in this run**; completed tricks 1–5
  not checked]: `rob/crates/verify` (`verify_reach21_six`, receipt
  `rob/receipts/verify_reach21_six.txt`, regression suite
  `rob/crates/verify/tests/r_reach21_six.rs`) independently derives the count for the
  seven six-completed-trick profiles (`max k = 1`) and the terminal singleton
  (`(0,0,0)`) using only `rob_core`'s declaration algebra, legal-play rules, and
  support normal form, without importing either census output. For each profile and
  each `C(28, n)` pool, it enumerates every distinct `FeasibleSupportNormalForm`
  statically decodable by at least one `(declaration, void_masks)` passing
  lead-witness (REACH-07) and schedule admissibility (REACH-06) (upper bound), then
  constructs a concrete `SymbolicTraceCertificate` for every candidate support and
  validates it through `rob_core::validate_symbolic_trace` (lower bound). Result:
  **159,771** distinct reachable supports at six completed tricks (`156,285` at
  `(1,1,1)` across 3,276 pools; `1,134` at each of `(0,1,1)`, `(1,0,1)`, `(1,1,0)`
  across 378 pools; `28` at each of `(1,0,0)`, `(0,1,0)`, `(0,0,1)` across 28 pools;
  `0` unresolved) and **1** at `(0,0,0)` (`0` unresolved), matching the REACH-21
  rows for completed tricks 6 and 7. At `(1,1,1)`, `4,239` of the `160,524`
  well-formed feasible supports are unreachable (regression witness: pool
  `{2:1, 3:1, 3:2}` with one tile excluded per hidden seat). Rerun commands (apple
  silicon, ~20–25 s wall in release mode):
  `cd rob && cargo run --quiet --release --bin verify_reach21_six` and
  `cd rob && cargo test --release --test r_reach21_six` (conformance evidence, not a
  status upgrade).

## A test that replays nothing (REACH-22 to REACH-29; OPEN-12)

**[Theorems — kernel-proved 2026-12-28, for every viewer and all nine declarations;
no corpus row]** Can a support be checked without replaying any history? Yes, at all 50
capacity profiles, by counting seen tiles (REACH-29, at the end of this section). During the
first trick a short test does it. After that two things go wrong with short tests: one tile gets counted for two tricks (REACH-23), and a
trick has no winner that fits (REACH-25).

**The first trick (REACH-22).** Let every hidden seat still hold six or seven tiles:
eight of the 50 capacity profiles, (7,7,7) to (6,6,6). "Played" means a capacity of
six. Then a support is reachable **iff** it is the normal form of its pool and
capacities with either no void at all, or one context `q` of one declaration denied to
a set `V` of hidden seats, where

1. every seat in `V` has played, and is the left-hand seat or sits after a hidden seat
   that has played (so it can have followed);
2. some tile outside the pool leads `q`;
3. two tiles of `q` are outside the pool, in the one case where `V` is a single seat,
   left and partner have both played, and either all three have played or `V` is the
   left-hand seat. Then a second hidden or viewer play had to follow suit.

Rob conformance evidence (tier 4). [The opening verifier](verification.md#reach-21-opening)
checks the seven profiles with at least one seven. The eighth profile belongs
to the one-completed-trick row.

The test tries 9 declarations, 8 contexts and 8 sets of seats. It names no deal, leader
or play. With no voids every pool of the right size passes. The exact count
(REACH-21) has 1,145,980,847 supports in the first seven of these profiles and
2,247,550,740 at (6,6,6), and found that its conditions exclude nothing further there;
so the test decides 3,393,531,587 supports [that number is computation, the test is
proved]. Before the proof, a SAT decider agreed with the test on 3,399 random supports,
713 of them reachable.

**The next trick (REACH-23).** One well-formed support that passes everything of this
kind and that no legal play produces. Capacities (5,5,6): one trick is complete, left
and partner have played to the second. Seen: `6:6, 6:4, 4:4` and every tile with both
ends at most three except `0:0`. Right holds no six, left holds no four. Under
no-trump:

- the capacities, the pool size and the schedule (two contexts, the second held by a
  current follower) are admissible, and a deal fits;
- each context has a seen lead, `6:6` and `4:4`;
- each context has the two seen tiles that condition 3 asks for: `6:6, 6:4` and
  `6:4, 4:4`.

**The missing obstruction: one tile cannot serve two tricks.** Left and partner both
followed in the trick that sixes led, so `6:6` and `6:4` were played there. In the
current trick the viewer led a four and the partner followed: two more tiles, and only
`4:4` is left. The two contexts together need four plays and three of their tiles are
seen. The supply conditions have to be met by *distinct* tiles, for all void contexts
at once. The proof covers every declaration, not only no-trump.

At this stage the failures are common, not rare: in the exact count's tables
2,140,510,937 of the 65,238,722,432 supports at (5,5,6) meet its conditions and cannot
arise. After one to four complete tricks 91,992,479,100 do so in all; after five or six,
none.

**When a hidden seat has led the second trick (REACH-24).** Capacities (6,5,6) or
(6,6,5): one trick is complete and only the partner, or only right, has played to the
next. That seat, `w`, leads, so it won the first trick; and every void was shown in the
first trick. A support is reachable **iff** it is the normal form of its pool and
capacities with either no void at all, or one context `q` denied to a set `V` of hidden
seats, where

1. some tile outside the pool leads `q`;
2. at least `3 − |V|` tiles of `q` are outside the pool, one for each hidden seat that
   followed;
3. if `w` is in `V`: `q` is not the trump suit, and some trump is outside the pool. `w`
   did not follow and still won, so it trumped;
4. if `w` is not in `V` and `q` is not the trump suit: at least `|V|` tiles outside the
   pool are neither in `q` nor trumps. `w` followed and won, so the seats of `V` did
   not trump.

With no voids every pool of the right size passes. The test tries 9 declarations, 8
contexts and 8 sets of seats, and names no deal, leader or play. For sufficiency, the
winner gets the strongest seen tile it may play; whoever holds the lead tile leads; and
the viewer follows exactly when a tile of `q` is left over. Before the proof, a SAT
decider agreed with the test on 23,593 random supports, 18,658 of them reachable.

[Rob conformance, 2026-12-28] `verify_reach21_second` counts **3,474,948,235**
supports in each of these two profiles and excludes the partner-void example
below. [Replay and receipt](verification.md#reach-21-second-lead-2026-12-28).

**Distinct tiles for all tricks at once (REACH-25).** Conditions 1 and 2 are what is
left, in these two profiles, of a condition that makes sense everywhere: give each void
context a trick of its own, led in it, played in turn from seen tiles, followed by every
seat that is not void and not followed by one that is; use no tile twice; leave at most
one trick unfinished; ask of no seat more tiles than it has played
(`DistinctTricks`). Every reachable support meets it, at all 50 profiles. It rejects
the support of REACH-23 [SAT decider, not Lean].

It is not sufficient. Capacities (6,5,6); seen: `6:6, 6:5`, and the nine tiles `0:0` to
`3:2` with both ends at most three, all but `3:3`. The partner holds no six; nothing else
is ruled out. The tiles for the first trick are there: left leads `6:6`, the partner
plays `0:0`, right follows with `6:5`, the viewer plays any other. But the partner has
led to the second trick, so won the first, without following suit. Under no-trump that is
impossible. Under any other declaration the suit led no longer holds all five hidden
sixes, or it has lost one of the two seen ones, or it is the trump suit itself. The proof
covers every contract, viewer, hand and legal play.

**The next obstruction: every trick needs a winner, and the winner leads the next one.**
One void context and one complete trick are enough for it. In random samples of about
200,000 supports over the seven profiles from (5,6,6) to (5,5,5), a SAT decider with
"the winner leads next" switched off accepted 6,228 unreachable supports. Another 293
passed distinct tiles and failed because a seat that had shown a void would have had to
follow that suit later. [Computation, on supports drawn to have voids; the rates are
not those of the whole set.]

**The whole second trick (REACH-27; REACH-26 is its case (5,6,6)).** One trick is
complete and the hidden seats of a nonempty set `S` have played to the next: seven
capacity profiles, (6,5,6), (6,6,5), (5,6,6), (5,6,5), (6,5,5), (5,5,6) and (5,5,5). Two
contexts can now be void. A support is reachable **iff**, for some declaration, context
`q`, set `F` of seats (the viewer counts as one), seat `w`, and a seen tile `b(s)` for `w`
and for each seat of `S`, it is the normal form of: the hidden seats outside `F` void in
`q`, and each seat of `S` void in the suit that `b(w)` leads unless its own tile belongs to
it; and

1. `S` is the set of hidden seats that have had their turn when `w` leads;
2. the named tiles are distinct, and a seat outside `F` has no tile of `q` among them;
3. among the *other* seen tiles, one leads `q` and at least `|F|` are in `q`; exactly
   `|F|` if the viewer is not in `F`;
4. `w` can have won the first trick with those tiles. If `w` is in `F`, at least `4 − |F|`
   of them are neither in `q` nor trumps. If not, `q` is not the trump suit and a trump is
   among them.

`F` is who followed in the first trick, `w` who won it and led `b(w)`. These are the three
demands found above, and here they suffice: distinct tiles (2 and 3), a winner who leads
next (4), and voids that are kept (2, and the last clause of 3, since the viewer's hand is
seen). The test names no deal, no leader of the first trick and none of its plays, but it
does name the tiles of the second, at most four. *When the viewer answers a hidden leader,
its tile is not named and asks for nothing:* the viewer always has a legal play, and all
its tiles are seen whichever one it was. That settles (5,6,5), where right leads, the
viewer answers and then the left.

Before the proof, a SAT decider agreed with the test on all 12,181 random supports tried
at the four profiles with two or three hidden plays, 6,330 of them reachable (at (5,5,5)
1,036 and 699). [That comparison is computation, on supports drawn to have voids; the test
is proved.] REACH-26 was first proved in a file of its own, `SecondAnswer.lean` at
e764b711, which the general proof replaced.

**The same test by counting (REACH-28).** No tile has to be named. Say what the two tricks
showed in suits and seats only: `q` was led, by `ℓ`; the seats `F` followed; `w` won and led
a tile of suit `r`; the seats `R`, among those of `S` that answered, did not follow. Each
play is then a *place*, with a set of tiles that fit it:

| Place | Tiles that fit |
|---|---|
| first trick, `ℓ` | those that lead `q` |
| first trick, another seat of `F` | `q` |
| first trick, `w` outside `F` | trumps (and `q` is not the trump suit) |
| first trick, any other seat, if `w` is in `F` | neither `q` nor trumps |
| second trick, `w` | those that lead `r` |
| second trick, a seat of `S` | `r`, or outside `r` if the seat is in `R` |

and a seat outside `F` plays no tile of `q` in the second trick. The viewer's answer, and a
seat that neither followed nor won when `w` ruffed, are not places: a tile for them is never
lacking. A support is reachable **iff**, for some such description, it is the normal form of
its pool with the voids shown, `S` is the set whose turn has come, and for every set `X` of
places

1. at least `|X|` seen tiles fit some place of `X`;
2. if the viewer is not in `F`: the seen tiles of `q` that fit no place of `X` are at most
   as many as the places outside `X`.

These are at most eight places, so at most 256 sets, and each side is the size of a union of
suit classes among the seen tiles. (1) is Hall's condition for distinct tiles. (2) says all
seen tiles of `q` can be used up, as they must be when the viewer, whose hand is seen, holds
none. One assignment does both: give every tile left over a place of its own that refuses
the seen tiles of `q`, and (1) and (2) become Hall's condition for the larger problem.

So in the second trick named tiles were a convenience, not an obstruction. The proof goes
through REACH-27: the counts hold exactly when there are tiles to name. It is a test by
counting, not a shorter one: no attempt was made to find which of the 256 inequalities can
be dropped. Apart from the proof, a SAT decider agreed with the counts on all 231,387 random supports
tried over the seven profiles, 123,842 of them reachable. Without (2) the counts accepted
63 unreachable supports, all at (5,6,6) and (5,5,6). [Computation, on supports drawn to
have voids.]

**The whole hand (REACH-29).** Counting needs each play to have a set of tiles that fits it
on its own. A winner has to beat the others in its trick, which is a condition on several
tiles at once. In the first trick that costs nothing: whichever tiles of `q` are played, the
best can go to the winner. In a later trick a seat's earlier voids limit what it can play, so
tiles cannot be passed around freely, and counts that say nothing about strength are wrong
from (5,5,4) on [computation, below]. One more word in the description repairs them: a
*level* for each complete trick, a trick key that the winner's tile reaches and the other
three do not. Now each play has its own condition again.

A description of `j` complete tricks and `c ≤ 3` further plays gives, for each trick `t`, its
leader, the suit `q_t` led, the seats that have played and did not follow, and a level. The
winner of a trick is the leader of the next. A tile fits the place of seat `s` in trick `t`
when

- it leads `q_t`, if `s` leads the trick;
- it is outside `q_t` exactly if `s` is marked as not following;
- it reaches the level if `s` leads trick `t + 1`, and is below it if not (complete tricks);
- it belongs to no suit that `s` failed to follow in an earlier trick.

A support, at any capacity profile, is reachable **iff**, for some such description, it is the
normal form of its pool and capacities with the voids shown; each hidden seat's capacity is
seven less its plays; and for every set `X` of places

1. at least `|X|` seen tiles fit some place of `X`;
2. of the seen tiles in suits the viewer did not follow, those that fit no place of `X` are at
   most as many as the places outside `X`.

The proof is shorter than those for the second trick, because every play is a place, the
viewer's too, and no play is argued away. One way reads the description off the history
behind a view. The other gets distinct tiles from Hall's theorem, deals them, and plays the
tricks one after the other.

*What this is not.* It is a finite test (only the 28 keys matter as levels), and it names no
tile, deal or play. It is not short. The descriptions multiply with each trick, and `n` plays
give `2^n` sets `X`; for a given description, finding distinct tiles by matching is quicker
than checking the inequalities. It gives no new count of the reachable supports, and it has
not been run at every profile.

*Against a SAT decider at (5,5,4)* [computation, on supports drawn to have voids]: right has
won the second trick and led the third. On all 32,257 random
supports tried (seeds 1 to 7 and 11), 21,810 of them reachable, the counts with levels agreed
with the decider. Without levels they accepted 119 that cannot arise, and rejected none that
can. One of the 119: seen `0:0, 1:0, 3:0, 4:0, 6:0, 2:1, 3:1, 4:1, 5:1, 5:2, 5:3, 5:4, 5:5, 6:5`;
only right can hold `2:0`, only left or partner `5:0`. With fives trumps, trumps were led
once, to show right void, and blanks once, to show left and partner void. Only `0:0` leads
blanks, and it is the best of them. Right did not lead it, having no trump to win the first
trick with; so right could not win the second. The other readings fail too [SAT decider]. The test run there describes the first trick
as in REACH-28, without a level, and the second with one. Script (this Mac):
`~/code/shared/109f5cb98d1646a769d4231d/check_third_lead.py`.

Lean: `OpeningSupports.lean` `mem_reachableSupports_iff_firstTrick`;
`DoubleBooked.lean` `DoubleBooked.not_reachable`, `exists_admissible_not_reachable`;
`SecondLead.lean` `mem_reachableSupports_iff_secondLead`;
`SecondTrick.lean` `mem_reachableSupports_iff_secondTrick`; `SecondCounts.lean`
`mem_reachableSupports_iff_secondCounts`, `exists_covering_iff`; `HandCounts.lean`
`mem_reachableSupports_iff_handCounts`; `UnwonTrick.lean`
`LegalView.exists_distinctTricks`, `Unwon.not_reachable`,
`exists_distinctTricks_not_reachable`;
`TrickHistory.lean` `Reachable.exists_history`, the completed tricks behind a record.

## The bounds that came first (history, 2026-07)

Tier summary, as it stood before the count: the corpus-proved interval is **[26,46]** (REACH-11/12; kernel-proved too since 2026-12-28). At the
exchange-adjudicated tier — not the kernel-proved tier — the combined REACH-17 +
REACH-18 families give floor 36,913,384,410 > 2³⁵, and the REACH-19 filtered census
gives ceiling 45, so the exchange-tier interval is **[36,45]**. Keep the two tiers'
endpoints distinct: corpus [26,46], exchange [36,45]. rob's Rust receipts
independently reproduce the outer censuses, both unreachability witnesses, the
transport corpus, and the x:001 floor totals — conformance evidence, not a status
change ([verification](verification.md)).

- **Ceiling** [Theorem — exhaustive finite verification, REACH-11]: the necessary
  outer language (reachable capacity shape × schedule-admissible void masks ×
  pool with lead witnesses), declaration-tagged, has exactly
  **64,123,542,674,901 < 2⁴⁶** members (7,124,838,074,989 per declaration < 2⁴³;
  largest fixed-profile block < 2⁴⁰). Every reachable support has ≥1 outer profile ⇒
  ≤46 bits standalone. Context-relative: ≤43 with declaration supplied, ≤43 with
  capacities, ≤40 with both, **0 supplemental bits** given a certified mechanical
  state [REACH-11A; CELL-17].
  *Naming*: v0.7 calls these **necessary outer profiles** (they may decode to
  infeasible/unreachable supports — not certificates); rec's older "outer
  certificates" naming is deprecated ([discrepancies D3](discrepancies.md)).
- **Sharpened ceiling — filtered outer census** [exchange-adjudicated CONFIRMED
  (17/17 PASS 44.1s; 3/3 SOUND), REACH-19]: augmenting the outer language with the
  proved follower-supply family — the licensed `(6,6,6)`-singleton fifth condition,
  an unconditional **context-capacity supply bound** (`a_q ≥ |S_q| − Σ_{s∉M(q)} k_s`,
  pure set arithmetic from the void definition), and a temporal follower rule from
  complete finite enumeration of current-trick prefix cases — cuts the tagged census
  to exactly **33,297,009,347,414**, strictly inside `(2⁴⁴, 2⁴⁵)`, decomposing as
  `7·3,739,199,825,401 + 3,739,199,825,401 + 3,383,410,744,206` (pip class ×7 / DT /
  NT). Hence **ceiling 45 bits**, interval **[36,45]**. Necessity evidence: ~986,000
  machine-generated legal prefixes (116k in-program + 870k referee, fresh seeds) with
  **zero** over-rejections; the 002 witness is rejected by the new filter and REACH-10
  by lead-witness, as required. Robustness (referee-proved): keeping only the
  unconditional capacity bound and discarding the temporal apparatus still yields
  **33,737,166,807,767 < 2⁴⁵**, so the 45-bit ceiling does not depend on the delicate
  rule. Tier caveats: the temporal rule's necessity rests on exhaustive finite
  trick-prefix enumeration + smoke testing, not an end-to-end machine proof; the 7×
  pip multiplicity is licensed by the transport theorem (REACH-19 recomputed pip-0 and
  DT equal in-program, not all seven). Intermediate certified counts: fifth-only
  64,123,217,904,861; generalized temporal supply 63,529,591,020,871. Source:
  `exchange/inbox/007-fifth-condition-ceiling.md`, verified program
  `exchange/adjudication/programs/007.py`.
- **Exact no-void slice — SATURATED** [exchange-adjudicated CONFIRMED (ALL_PASS 38/38,
  71.8s; panel **2/3 SOUND + 1 UNVERIFIABLE that found no defect** — the dissent is
  recorded in [claim-ledger](claim-ledger.md), never presented as 3/3), REACH-20]: the
  first *exactly counted* stratum of what was then OPEN-11. Every capacity-consistent pool is
  void-free reachable, so the no-void slice is exactly
  `Σ over the 50 range-≤1 profiles of C(28, Σk)` = **624,892,870**. Evidence shape:
  necessary-coverage decomposition machine-exact per phase (covered + missing =
  C(28,|T|)); all **5,430** exceptional pools individually realized and replayed
  end-to-end; 1,030 strided realization replays across all 50 profiles; fixed-hand
  j≤2 brute force matches the folded count (pip/DT/NT: 81,974 / 379 / 208,874).
  Tier caveat (heaviest yet): the stitching lemma is machine-verified at module
  granularity (3,808 module-winner assignments), the j=1 block rests on the checked
  K₈-star pigeonhole + strided samples, and no-overcount rests on corpus-proved
  CELL-14. Consequences: 001's `559,316,142` was the *grammar-family* count — a
  proper subfamily, undercount exactly 65,576,728 (REACH-17 is not contradicted; it
  never claimed no-void completeness — see [discrepancies D17](discrepancies.md));
  derived corollary (not separately adjudicated): substituting the full slice into
  the combined floor gives 36,913,384,410 → **36,978,961,138** (disjointness
  automatic — the added supports are no-void, the other components all carry voids),
  interval **[36,45]** unchanged. (The census over void contexts was open then; REACH-21 above has it.)
  Source: `exchange/inbox/008-no-void-exact-census.md`, verified program
  `exchange/adjudication/programs/008.py`.
- **Floor** [Theorem — proved + finite verification, REACH-12]: four disjoint
  universally reachable no-void families — pools at capacities (7,7,7), (6,7,7)×3,
  (6,6,7)×3, (6,6,6) — give `C(28,21) + 3·C(28,20) + 3·C(28,19) + C(28,18)` =
  **44,352,165 > 2²⁵** reachable supports ⇒ ≥26 bits. (The (6,6,6) construction uses a
  pigeonhole: a 10-tile complement with ≤2 doubles has ≥18 pip incidences over 7 pips,
  so some pip sits on ≥3 tiles, providing a legal 3-play prefix.)
- **Sharpened floor** [exchange-adjudicated CONFIRMED (ALL_PASS 15.9s; 3/3 SOUND),
  REACH-17]: a certified *disjoint*
  family of **17,668,066,045 > 2³⁴** reachable supports — `559,316,142` no-void
  (001's grammar-family count; REACH-20 later showed this a proper subfamily of the
  full 624,892,870 no-void slice) + `8,387,350,664` called-void + `8,721,399,239`
  natural-void — proving **≥35 bits**
  standalone and narrowing the standalone interval to **[35,46]**. Verification tier
  (kept visible): reachability and disjointness of the counted family rest on prose
  trace-templates closed by each referee's adversarial replay, **not** on end-to-end
  machine replay. Machine-hardened fallback tiers: discarding all four winning-void-trick
  rows still leaves `14,144,456,893 > 2³³` (i.e. **[34,46]**); the no-void family alone
  (`559,316,142`) gives **≥30 bits**. Ceiling unchanged corpus ground truth (REACH-11).
  Source: `exchange/inbox/001-reachable-support-cardinality.md`, verified program
  `exchange/adjudication/programs/001.py`. (REACH-12's 44,352,165 family remains the
  earlier *corpus-proved* floor of ≥26 bits.) REACH-17 is now a **component of the
  REACH-18 combined floor** below — both families are needed for ≥36 bits; neither is
  superseded.
- **Second sharpened floor — two-void-context family** [exchange-adjudicated CONFIRMED
  (16/16 PASS 17.3s; 3/3 SOUND); same tier and same verification-tier caveat as
  REACH-17, REACH-18]: a certified
  family of **19,245,318,365** additional reachable supports built from a *two*-void-
  context construction — a called star plus a disjoint natural effective suit under pip
  trump, with the connecting tile `t:q` retained in the hidden pool. Phase blocks:
  9,471,489,300 / 4,501,822,325 / 3,249,441,195 / 2,022,565,545. Structural disjointness
  from the *entire* REACH-17 family: all 519 retained classes carry two distinct proper
  holder categories with nonempty `N`, impossible for any 001-family support (referee-
  verified independently, and the disjointness from the 001 *no-void* subfamily is
  unconditional). Combined floor **17,668,066,045 + 19,245,318,365 = 36,913,384,410 >
  2³⁵** ⇒ **≥36 bits** standalone; margin over 2³⁵ is
  2,553,646,042. Verification tier (kept visible): reachability machine-replayed for
  3,114 template representatives; within-class generalization and disjointness-from-001
  close via prose argument + referee adversarial replay, **not** end-to-end machine
  replay of all ~19B members. Fallbacks: the new family alone is > 2³⁴ (≥35 bits
  independent of 001); no single sub-block reaches ≥36 without the full family
  (largest block + 001 floor = 27,139,555,345 < 2³⁵). The REACH-11 ceiling
  64,123,542,674,901 < 2⁴⁶ was independently re-reproduced in the same run. The
  response explicitly disclaims closing the exact census or any full declaration
  class. Source: `exchange/inbox/006-exact-reachable-census.md`, verified program
  `exchange/adjudication/programs/006.py`.
- **Transport-commutation** [exchange-adjudicated CONFIRMED (ALL_PASS 4.6s; 3/3
  SOUND)]: the order-preserving complement transport commutes with
  legal-prefix generation, `f_{t,u}(R_t)=R_u`, so `|R_t|` is independent of the pip
  trump `t` and the declaration-tagged reachable census collapses from nine tags to
  **three classes** (one pip-trump class, doubles-trump `R_DT`, no-trump `R_NT`). Tagged
  census `|R~| = 7·r_pip + |R_DT| + |R_NT|`; depth-0 overlap `≥ C(28,7) = 1,184,040`
  normal forms common to all nine `R_δ`; union bound
  `|R| ≤ 7·r_pip + |R_DT| + |R_NT| − 8·C(28,7)`. Verified anchors: 307,328 ALG-22
  comparisons; 45,472 commutation checks (38,976 nontrivial) over 6,496 prefixes / 224
  deals / depths 0–28 / all 7 trumps; 4/4 injected mutations caught. The Step-15
  quotient-cardinality corollary depended on the cocycle identity
  `f_{u,v} ∘ f_{t,u} = f_{t,v}`; that identity is now discharged by finite check over
  all 343 ordered pip-trump triples on the 28-tile transports (finite verification
  receipt, exchange-side: `exchange/adjudication/programs/004-cocycle.py`, ALL_PASS),
  so the corollary no longer stands CONDITIONAL. Source:
  `exchange/inbox/004-transport-reachability-commutation.md`, verified program
  `exchange/adjudication/programs/004.py`.
  rob's `verify_transport` reproduces the commutation on 588 transported hands —
  16,464 symbolically-accepted transitions, 17,052 depth-wise NF equalities
  `f(N_t(prefix)) = N_u(f(prefix))` — plus the 3-class quotient
  ([verification](verification.md)); conformance evidence, not a status upgrade.
  Kernel-proved since 2026-12-28 for every legal prefix (`PipTransport.lean`), all but the
  depth-0 overlap and the term it takes off the union bound.
- **[REACH-13 / OPEN-11]**: both packages list the exact `|R_Str^m|` as UNRESOLVED and
  refuse to collapse the interval by guesswork; that text is immutable and dated.
  REACH-21 above answers it by exhaustive computation. Evidentiary note (as of
  2026-12-28): rob has reproduced none of REACH-18..20 and has not reproduced the full
  REACH-21 total; its conformance covers x:001 (`verify_floor`), x:002
  (`verify_unreachable`), x:004 (`verify_transport`), and the REACH-21 six-trick
  endgame slice (`159,771`) plus terminal singleton (`1`) (`verify_reach21_six`)
  and all eight REACH-22 profiles (`3,393,531,587` together, `verify_reach21_zero` and `verify_reach21_first`)
  and both REACH-24 profiles (`3,474,948,235` each, `verify_reach21_second`)
  and REACH-26 (`21,553,664,016`, `verify_reach21_left`)
  and REACH-27 at (5,5,6) only in addition to those cases (`63,098,211,495`, `verify_reach21_pair`)
  ([verification](verification.md), [rob-slices](rob-slices.md)).

Boundary [REACH-03A + rec TRANS-08]: standalone reachable support is not a complete
game state (no declaration/actor/trick/score); but rec proves support *is* a closed
transition state once declaration and the typed public observation context are
supplied — see [support-dynamics](support-dynamics.md).

## rec-only: symbolic support reachability (deal-free certificates)

(Vocabulary note: "certificate" in this section is rec's own name for REACH-15's
*sufficient* replay witness — a trace that provably realizes the support — not the
necessary-only outer profile that [discrepancies D3](discrepancies.md) forbids calling
a certificate.)

**[Theorem — proved, rec Math §7.13.7, REACH-14]** Replay a public trace against the
*support itself*: start from unrestricted 21-tile support; accept a hidden action iff
its typed conditioned successor support is nonempty; accept viewer actions iff legal in
the known hand. A trace is accepted **iff at least one complete deal legally realizes
it**, and the final symbolic support is exactly the trace's rule fiber.
(Completeness: carry a realizing deal forward. Soundness: reverse the typed
transitions from any final world back to a full deal via the fixed-history bijection.)

Corollaries [REACH-15/16]: an exact reachability certificate needs **no hidden deal**
— viewer hand + contract/declaration + leader + attributed trace + claimed normal form
suffices; and the symbolic play/support graph is a finite, remaining-tile-graded DAG
whose support-output image is exactly `R_Str^m`. (The exact
count, REACH-21, did not walk this DAG.) Receipt: 108
deterministic complete hands, 3,024 transitions replayed symbolically
(`verify_reduced_kernel.py`).

## Mechanization status (proof-assistant kernel tier)

Rows are **v0.7** `65_MECHANIZATION_LEDGER.md` `PA-` rows (priority in parentheses);
"proved" = a declaration under `lean/Texas42/` checked by the Lean kernel over at most
`propext`/`Classical.choice`/`Quot.sound`, with no `sorry`, `native_decide` or local
axiom (grep re-verified 2026-09-12), as of commit d190b26 (2026-08-02; all 42
priority-0 rows closed). Row-to-declaration map: [lean-row-index](lean-row-index.md).
A kernel theorem never promotes a corpus status; rob receipts named here are
conformance evidence, never a status change; exchange-adjudicated results are a third
tier, neither corpus nor kernel. Of this page's content only the *definition* of
reachability and its proof-irrelevance are kernel-proved (both priority 0), and
since 2026-12-27 so are REACH-01A, REACH-02, REACH-04, REACH-05, REACH-07, REACH-08, REACH-09 and REACH-10. Since 2026-12-28 so
is the corpus interval [26,46]: REACH-11, 11A, 12 and the necessary half of REACH-06, and so is the transport theorem x:004.
The other theorems, the second witness, the exact count and the whole exchange-tier interval
are **not mechanized**.

| Result on this page | Ledger row (priority) | Kernel status (d190b26) | Declaration (`lean/Texas42/`) |
|---|---|---|---|
| REACH-01 reachable support image (the predicate: some deal + legal public prefix replays to the state); the initial record is reachable | PA-D09 (0) | **defined / proved** | `Reachability.lean:23` `Reachable`, `:54` `reachable_init` |
| REACH-03 no runtime flag → v0.7 proof-irrelevance (TYPE-01; [discrepancies D1](discrepancies.md)) | PA-D10 (0) | **proved**: `CertifiedState := {P // Reachable K v P}`; equality, hashing and serialization factor through `.val` — the kernel counterpart of rob's INV-3 | `Reachability.lean:33` `CertifiedState`, `.ext`, `.ext_iff` |
| REACH-01A viewer gauge; REACH-02 restricted-domain minimality | PA-D11 (1) | **proved** 2026-12-27: the image is a set of normal forms over the three hidden seats by offset; equal codes iff equal fibers; every exact representation on legal prefixes factors uniquely through the code; the set is the same for all four viewers and a strict subset of the well-formed forms | `ReachableSupport.lean` `reachableSupports`, `LegalView.code_eq_iff`, `LegalView.existsUnique_factor`, `reachableSupports_eq`, `reachableSupports_ssubset` |
| REACH-04 exactly 50 capacity profiles | PA-D12 (2) | **proved** 2026-12-27, for every viewer; also rob `r_nf_capacity_profiles` (50) conformance | `CapacityProfiles.lean` `mem_capacityProfiles`, `ncard_capacityProfiles` |
| REACH-05 seven leadable contexts | PA-D13 (1) | **proved** 2026-12-27; also rob `r_alg_contexts` conformance | `LeadWitness.lean` `Declaration.card_leadContexts`, `leadFiber_sizes` |
| REACH-06/06A schedule language and its census rows | no row | necessity **proved** 2026-12-28 as part of PA-D18: every reachable state obeys the schedule. That every schedule pattern occurs, and the counts `A_j`, `T_{j,1}`, `T_{j,2}`, are not mechanized; rob `r_out_schedule` reproduces all three rows | `SupportCeiling.lean` `VoidMap.Scheduled`, `Reachable.exists_outerProfile` |
| REACH-07 lead-witness necessity | PA-D14 (1) | **proved** 2026-12-27 | `LeadWitness.lean` `Reachable.exists_lead_outside_pool` |
| REACH-08/09 exact witness criterion; decidability | PA-D15 (1) | **proved** 2026-12-27: a `Bool` checker on (contract, deal, plays, claimed form) that tests Hall conditions and never lists worlds; a form is reachable iff the checker accepts some witness for it; bids of 30, all deals and the legal lines of at most 28 plays suffice, so membership is decidable and the image is finite. The search is far too long to run | `ReachabilityWitness.lean` `SupportWitness.accepts_iff`, `mem_reachableSupports_iff_accepts`, `mem_reachableSupports_iff_search`, `decidableMemReachableSupports` |
| REACH-10 feasible-but-unreachable witness | PA-D16 (1, WITNESS) | **proved** 2026-12-27: feasible, already reduced, and the fiber of no reachable state, for every contract, viewer, hand and legal prefix. The proof needs no list of generators; that exhaustion stays with rob: `r_unr_reach10` "450 generators; 2 matches; lead-fiber sizes (7, 1); all lead tiles hidden" conformance | `LeadWitness.lean` `feasible_not_reachable`, `BlankVoid.not_reachable` |
| REACH-11/11A ceiling 46 (64,123,542,674,901); REACH-12 floor 26 (44,352,165); REACH-13 interval `[26,46]` | PA-D18 (4, PROVE/REFLECT) | **proved** 2026-12-28, for every viewer. The outer profiles number exactly 64,123,542,674,901 and cover every reachable support; with the declaration supplied the bound is 7,124,838,074,989, with the capacities 9 · 839,220,930,919, with both 839,220,930,919. The floor counts pairs of capacities and pool, which a support code determines; the kernel does not claim that these supports have no voids. Also the ingest verifier (re-run 2026-09-12: "proved standalone reachable-support interval: 26..46 bits"), rob `r_out_profiles`, `r_nf_floor`, `r_out_interval` conformance | `SupportCeiling.lean` `card_outerProfiles`, `ncard_reachableSupports_le`, `ncard_supports_of_declaration_le`, `ncard_supports_of_capacities_le`, `ncard_supports_of_declaration_capacities_le`; `SupportInterval.lean` `le_ncard_reachableSupports`, `reachableSupports_interval`, `clog_ncard_reachableSupports`, `fixedWidth_code` |
| REACH-14/15/16 (rec) symbolic support reachability, deal-free replay | no row (rec-only; rec Kernel spine K11) | not mechanized; rob `r_sym_corpus` (108 hands; 3,024 transitions), `r_sym_reject` (324) conformance | — |
| x:002 outer language not tight; follower-supply obstruction | exchange tier; no row | not mechanized; rob `x-r_unr_002_*` conformance | — |
| x:001 REACH-17, x:006 REACH-18, x:007 REACH-19, x:008 REACH-20 (interval `[36,45]`, no-void slice 624,892,870 with the 2/3 panel) | exchange tier; no rows | not mechanized; rob conformance for x:001 only (`x-r_flo_total`); none for x:006/007/008 | — |
| REACH-22 exact first-trick test (capacities six or seven) | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `OpeningSupports.lean` `SupportNF.FirstTrick`, `mem_reachableSupports_iff_firstTrick` |
| REACH-23 one-context conditions are not sufficient: a tile counted for two tricks | no row (OPEN-12) | **proved** 2026-12-28, for every contract, viewer, hand and legal prefix | `DoubleBooked.lean` `DoubleBooked.not_reachable`, `exists_admissible_not_reachable` |
| REACH-24 exact test when the partner or right has led the second trick (capacities (6,5,6), (6,6,5)) | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `SecondLead.lean` `SupportNF.SecondLead`, `mem_reachableSupports_iff_secondLead` |
| REACH-25 distinct seen tiles for all void contexts at once: necessary at all 50 profiles, not sufficient (no fitting winner) | no row (OPEN-12) | **proved** 2026-12-28 | `UnwonTrick.lean` `LegalView.exists_distinctTricks`, `Unwon.not_reachable`, `exists_distinctTricks_not_reachable` |
| REACH-26 exact test when only the left has played to the second trick (capacities (5,6,6)) | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `SecondTrick.lean` `mem_reachableSupports_iff_secondTrick`, `S = {0}` |
| REACH-27 exact test for the whole second trick (seven profiles, (6,5,6) to (5,5,5)) | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `SecondTrick.lean` `SupportNF.SecondTrick`, `mem_reachableSupports_iff_secondTrick` |
| REACH-28 the same by counting seen tiles, none named (seven profiles) | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `SecondCounts.lean` `SupportNF.SecondCounts`, `mem_reachableSupports_iff_secondCounts` |
| REACH-29 exact test by counting for the whole hand (all 50 profiles), with a strength level for each complete trick | no row (OPEN-12) | **proved** 2026-12-28, both directions, for every viewer | `HandCounts.lean` `SupportNF.HandCounts`, `mem_reachableSupports_iff_handCounts` |
| REACH-21 exact count 6,518,424,077,811 | two-program exhaustive computation; no row | not mechanized; rob `verify_reach21_six` reproduces the 6-trick slice (`159,771`) and terminal singleton (`1`) (conformance evidence); `verify_reach21_zero` reproduces the opening (1,145,980,847); `verify_reach21_first` reproduces (6,6,6) (2,247,550,740). `verify_reach21_second` reproduces (6,5,6) and (6,6,5) (3,474,948,235 each). `verify_reach21_left` reproduces (5,6,6) (21,553,664,016). Four other one-trick profiles and tricks 2–5 remain unchecked by rob | — |
| x:004 transport commutation, 9 → 3 classes | exchange tier; no row | **proved** 2026-12-28, for all 49 pairs of pip trumps and every viewer: `f_{t,u}(R_t) = R_u`, equal counts, the cocycle identity, and tagged census `7·r_pip + \|R_DT\| + \|R_NT\|`. The union bound is proved without its `− 8·C(28,7)` term; the depth-0 overlap is not mechanized. Also rob `verify_transport` conformance | `PipTransport.lean` `supportsUnder_pip`, `bijOn_supportsUnder_pip`, `ncard_supportsUnder_pip`, `pipTransport_trans`, `sum_ncard_supportsUnder`, `ncard_reachableSupports_le_classes` |
