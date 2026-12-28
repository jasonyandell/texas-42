[Home](Home.md) · owns: the trust boundary, the K0–K15 spine, mechanization priorities, the scoreboard, and the queue of accepted Lean programs · Sources: **v0.7** `60_PROOF_ASSISTANT_HANDOFF.md` + `65_MECHANIZATION_LEDGER.md`; **rec** `60_PROOF_ASSISTANT_KERNEL.md` — complementary: v0.7 supplies the trust boundary, type discipline, priorities, and milestones; rec the dependency spine covering its new mathematics; `lean/Texas42/*` as of commit c00717d1 (2026-09-07); `walt/CENSUS-RULINGS.md` GT1-A8, GT1-A17, GT1-A23, GT1-A24, FZ-A4, CBS-A9; the walt math intakes. Related: [lean](lean.md) (the chapter), [lean-row-index](lean-row-index.md) (row → declaration), [zora](zora.md) (the independent Zora program), [verification](verification.md), [open-problems](open-problems.md).

# Proof-Assistant Plan (Merged)

**Status (2026-08-02, re-audited 2026-09-07): all 42 priority-0 rows
kernel-proved** — the scoreboard and what remains are at the end of the
walk-through; the paragraphs below walk the spine layer by layer in the order it
landed. Tier: **proof-assistant kernel** for every "landed" sentence unless a
paragraph says otherwise; the two trick-1 paragraphs and the M3 paragraph carry
their own labels. [`lean/`](../lean/README.md) is a Lean 4 + mathlib Lake
project (toolchain v4.33.0-rc1, mathlib `79d0395a`). Kernel theorems cover the
K0/K1 layer — `Fintype.card Domino = 28` (PA-A02), the natural incidence
covering and pair intersections (PA-A03), `∑ d, countPoints d = 35` (PA-A04) —
and the K2/K3 declaration algebra: nine declarations, effective suits with
membership bounds and called absorption (PA-A05/A06), follow exactness (PA-A07),
rank/tier/trick key (PA-A08), lead-nonzero-tier (PA-A09), key injectivity in
nonzero tiers (PA-A10), and the **unique trick winner** (PA-A11) — proved via
key injectivity as the spine demands, not by enumerating the 737,100 cases.
**Layer A is complete**: the resolver agrees with the rules as written, winner and
points, on every ordered trick (PA-A12, `ProseRules.lean`, 2026-12-28, also without
enumeration), BEATS exactness (PA-A13), threat monotonicity (PA-A14), the
lead-threat incompleteness witness (PA-A15), the count-preserving classification
`σ ∈ {id, 2↔3}` by the analytic forcing argument (PA-A16), and the scoped `2↔3`
transport — order-isomorphic exactly between layers 2 and 3 (PA-A17). All depend
on at most the standard axioms — no `sorry`, no `native_decide`. Working
discipline: [`lean/PROOFS.md`](../lean/PROOFS.md).
**Layer B core landed (K5)**: the auction machine with the `min(cap,5)` mark
ceiling (PA-B01–B03), deal worlds and counts (PA-B05), contract (PA-B06), the reduced
play state with legal-set characterization (PA-B07/B08), invariant-preserving
atomic transition (PA-B09), and conservation — 28 plays, seven tricks, 42 points
(PA-B10). The finite graded hand graph, physical congruence and unique settlement
including sweeps are proved (PA-B11–B13). Early settlement (B14) and the
auction counts (B04, `AuctionCount.lean`: a formula for every cap) followed on
2026-12-28. **Layer B is complete.**
**Layer C keystone landed (K6/K8): the losslessness theorem is kernel-proved.**
`lean/Texas42/Cells.lean` builds the public-record machine (played-by-seat,
voids, upper-bound-only updates — PA-C01/C02/C06), the coherence invariant with
void soundness, the derived cells and fiber (PA-C03/C04), and proves
`Φ(c) = ρ(Ω(I))` — soundness directly from coherence, completeness by the spec's
four-case induction (PA-C05/C07), plus the fixed-history bijection (PA-C09) and
viewer-play identity (PA-C10). Mechanization finding: the reverse construction
uses a fact implicit in the prose — a hidden seat's played tile must respect its
own previously recorded voids (derived from true-trajectory void soundness,
`hd_allowed`). Remaining P0 in C: none — C01–C07/C09/C10 are covered; C08 Hall,
the local-vs-marginal witness (C13), the marginal-edge characterization (C14) and
the rest of C15 were proved on 2026-12-27 (`HolderEdge.lean`); PA-C11 (counting by residual capacities)
was proved the same day in `CapacityCount.lean`. PA-C12 (uniform sampling) followed in `CapacitySampler.lean`, closing all 15 PA-C rows.
**Also landed**: PA-D09/D10 (Reachable + CertifiedState), PA-F05 (mechanical ≠
information, the §6.6 witness), the generic K7 cell kernel with the §7.9
canonical reduction and its coarsest-exact-quotient theorem (PA-C15),
and the finite belief layer PA-E01–E03 (rational FinPMF, Bayes conditioning
with normalization and the chain rule, policy-kernel history likelihood,
posterior, pushforward) closing with `physicalBelief_support_isWorld`: the
posterior's support lies inside the cell fiber.
**The §7.10 support normal form landed (K9): PA-D01–D05 kernel-proved.**
`lean/Texas42/NormalForm.lean` builds the marginal anatomy of a feasible cell
system (certain marks, ambiguous pool, residuals, active seats), proves the
active-seat trichotomy `{0,2,3}` with its binary/ternary holder patterns
(PA-D01) and the §7.11 strict singleton Hall inequality, defines the validated
`SupportNF` type with the handoff-§6 branch invariants including the §7.11
linear ternary validator (PA-D02), and proves the full inverse suite: decode
is feasible and reconstructs exactly the declared marginal relation via a
generic capacitated Hall lemma (slot expansion into mathlib Hall — also the
used for PA-C08), `decode ∘ compile = red`, `compile ∘ decode = id`
(PA-D03/D04), and the global classification `Φ(C) = Φ(Q) ↔ 𝒩̄(C) = 𝒩̄(Q)`
over all systems, feasible or not (PA-D05). No solver is imported anywhere —
feasibility flows from the linear validator through Hall, exactly as §7.11
promises.
**Strategic sufficiency landed: PA-E07 kernel-proved.**
`lean/Texas42/Strategic.lean` formalizes §§10.1–10.2 finite-first: a generic
finite-horizon viewer decision process with latent state (Markov
observation/latent kernel, exact record transition, Bayes filter, segment
reward, terminal utility) in which the §10.2 Bellman recursion in `(s, β)`
provably integrates the ground-truth latent value at every horizon — so every
fixed admissible strategy's expected value, and any finite-class best
response, is a function of the strategic state `B = (c, e, β)` alone, by
backward induction on the remaining-play grade exactly as §10.1 argues.
Zero-probability observation segments contribute zero with junk successors,
as §10.2 stipulates.
**Best responses landed 2026-12-27: PA-E08 and PA-E09 kernel-proved.**
`lean/Texas42/BestResponse.lean` proves that a deterministic information-set
best response exists and that private randomization cannot beat it, generically
and for the contracted hand, which `handProc` builds as a concrete
`BeliefProc`. It also proves when a coordinate determines a value. Feeding
`handProc` the posterior `physicalBelief` is not done: its belief is a
parameter.
**The last priority-1 rows landed 2026-12-28: PA-E11, PA-F01, PA-F07.**
`HandGauge.lean` plays the contracted hand in slot coordinates and proves that
values ignore the slot order and action values move with it. `Boundaries.lean`
reads two boundaries off the 90-world witness: a domino has no context-free
value, and a controller that sees both partners' hands does strictly better
with the utility the partners already share.
**The 90-world witness internalized: PA-E10 kernel-proved — Layer P0
complete.** `lean/Texas42/Witness.lean` carries §10.4 whole: the endpoint
(contract `P(31)` no-trump, five-trick prefix, six-tile pool) with its cells
computed from the public record; the 90-world fiber enumerated and proved
exactly equal to the cell fiber (`isWorld_iff`), every world realized by a
rule-compatible deal that legally replays the prefix (90 kernel replays);
both auction histories legal, distinct, same result; the two Bayes
posteriors with identical full support; and the value columns from 180
kernel-evaluated deterministic lowest-ID rollouts of the committed
`PlayState.step` — reproducing §10.4's anchor values and exact class means
(`-160/21, 10/7, -217/30, -52/5`; make `1/3, 16/35, 1/3, 1/5`) — closing
with `ninety_world_witness`: opposite optimal leads under both the
expected-differential and contract-make lenses. Mechanical state alone is
not an exact strategic state; no external receipt was imported (TRUST-01).
Full scenario and the piece-by-piece table: [lean](lean.md) §6.
**Priority-0 scoreboard: 42 of 42 rows kernel-proved. The first-release
target of the mechanization ledger is closed.** Next tiers, corrected against
the ledger on 2026-09-07 ([lean-row-index](lean-row-index.md) has the full
table): **no priority-1 row is open** (the last three, E11, F01 and F07, closed 2026-12-28);
**no priority-2 row is open** (the last, A12, closed the same day);
the one priority-3 row, PA-B04 (auction counts), closed the same day, and so did PA-D18 (the
26–46-bit interval, priority 4, `SupportCeiling.lean` and `SupportInterval.lean`) and PA-D17 (the
81-bit census, priority 4, `SupportCensus.lean`). **All 83 rows are proved.** B14 and D12 are priority 2, not 1 (the
list here said otherwise from 2026-08-02 to 2026-09-12); D12 and D07 (the
one-assignment component pass, `AlternatingGraph.lean`) were proved on 2026-12-27, and D08 (strict Hall and
essential exclusions, `StrictHall.lean`), E12 (the threshold reversal,
`ThresholdReversal.lean`), F02–F04 (seat turns, bidder anchoring, reflection
failure, `SeatGauge.lean`), F06 (the strategic quotient, `StrategicIso.lean`),
B14 (early settlement, `EarlySettlement.lean`) and A12 (agreement with the written
rules, `ProseRules.lean`) on 2026-12-28.

**GPU-native trick-1 foundation added 2026-08-16** (commit 3b4c6d60; tier:
**kernel as statements about Lean-defined arithmetic; what walt cites them for
is exploratory**). `lean/Texas42/Trick1Foundation.lean` (25 theorems)
kernel-proves the stable arithmetic and interval layer of the adjudicated GT1
design: the legal nonpass loss-budget bound including marks, the initialized and
transition-preserved seven-tile hand cap, actual-live-legal-set `1..7`
divisibility into 420, the concrete 212/217 magnitude windows, and a
`PlayState.Inv`-derived point invariant whose unbanked tile set provably
contains the unresolved current-trick prefix and whose total is preserved
after every legal step. It also proves all seven opening-cell counts through
`m = 6`, positive componentwise upper summation, one-shared-policy lower
summation, action dominance, and the non-strict-member/strict-unique root
distinction. It does **not** prove that the Rust projector realizes the
`(response,e)` partition or that the Metal ABI refines the Rust arithmetic;
those remain explicit successor obligations (GT1-A8), not imported executable
facts. Built by `walt/ci/check.sh` on every run.

**M2 finite Metal-gate foundation added 2026-08-17** (commit 813d5e81; tier as
above). `lean/Texas42/Trick1MetalFoundation.lean` (8 theorems) discharges the
finite obligations named by freeze 56: the 79,800-slot rectangular cap; the
exact 5,109,296-byte projector and 2,359,424-byte arithmetic arena equalities;
grade 1–7 coverage and the 46-task GradeMatching count; the at-most-ten
matching-vector bound over the complete finite domain; stable-filter
preservation of the frozen slot order; and the zero-task, zero-payload
acceptance shape after any failed conjunct. Its `#print axioms` transcript is a
committed file, `lean/trick1_metal_foundation_axioms_v1.txt`, byte-diffed by
`walt/ci/check.sh` and `check_m2_metal.sh`; four of the eight theorems depend on
`propext` alone. The engineering status this supports — **[walt exploratory]**
"M2 METAL PROJECTOR PARITY COMPLETE under freeze 56" (GT1-A17) — covers
arithmetic/projector parity only: it computes no action value, selected lead,
optimal set, information net, continuation, performance claim or player. The
semantic response partition, `A/C/W` formulas and conservation, Rust/Lean
correspondence, and Metal/Rust semantic correspondence remain named proof debt.
The M2 receipt supplies fixed-carrier executable evidence bearing on the last
relation, not a theorem or general correspondence proof.

**M3 perfect-recall-net abstract gate: statements committed 2026-08-17; built
and axiom-audited 2026-12-27** (tier: kernel as abstract statements; exploratory
as meaning).
`lean/Texas42/Trick1PerfectRecallNet.lean` is a facade of 103 `#print axioms`
lines over **eight** submodules (`Types`, `CodecReplay`, `LineageNetting`,
`Recurrence`, `MassObjectives`, `Reduction`, `Bounds`, `Evidence`; 103
theorems, 1,555 lines) stating the freeze-57 semantic spine of
`walt/GPU-NATIVE-TRICK1-M3.md` §12: typed and disjoint H/C codecs; replay
determination and hidden-world exclusion; strict lineage and complete-run
parent-local netting; revealed-world/block invariance; complete legal faces;
the sum-before-max recurrence and its exact free-product policy theorem; exact
carried-posterior mass and both M3 objective bridges; immutable reductions,
explicit continuation-code injections, command and memory bounds; and the
two-family/counter/writer/all-or-nothing evidence layer. It
entered in commit 97ce321a, titled "does not build", and had no recorded build until the
default `lake build` of 2026-12-27 passed with the sources unedited. All 103
theorems use only standard axioms; `walt/ci/check.sh` now builds the tree and
diffs `lean/trick1_perfect_recall_net_axioms_v2.txt`. That meets GT1-A23's "must
build and pass the axiom audit"; GT1-A24 (freeze 57) still **records no M3
result**. The facade's own boundary holds: Rust-to-Lean codecs/replay,
Metal-to-Rust kernels, general independent-oracle correctness, and
grade-4-to-trick-1 transport are explicit correspondence debt and need the
separate executable parity conjunction. Details: [lean](lean.md) §7.4.

**After 2026-08-17.** No commit has touched the Lean sources since 97ce321a
(this book rewrite adds only a status note to `lean/README.md`). What
changed around it: the Lean step of `walt/ci/check.sh` (since 813d5e81) builds
the two trick-1 modules and diffs the M2 receipt on every run — the first
mechanical enforcement of PROOFS.md rule 2 — and, since 2026-12-27, the M3 tree
and its receipt, while the 11 other modules remain built by no gate; the freeze-56 v2 manifest (2026-08-24, FZ-A4) pins every
`lean/` file by digest; the [[lean-catchup]] card (2026-08-24) asks for a
triaged P1 list in `lean/` and a mechanization-cost assessment of the
signed-pivotal identities, neither of which exists.

## Zora extension (merged 2026-12-27)

The independent [Zora proof program](zora.md) extends the Lake project without
changing the closed Texas 42 priority-0 scoreboard above. Its finite response
theory is a separate `Zora` library with no imports from `Texas42`; the
dependency points one way, through `Texas42.ZoraInstance`.

ZR-T01–ZR-T76 are kernel-checked definitions and theorems under the explicit
repairs in [`zora/FORMALIZATION-RULINGS.md`](../zora/FORMALIZATION-RULINGS.md).
All eleven finite fixtures are internalized. The eight conjectures are named
predicates, not assumptions. The row-by-row map from statement to declaration is
[`zora/THEOREM-STATUS.md`](../zora/THEOREM-STATUS.md), and the axiom audits for
Zora and the bridge are in the source tree. This is a theorem layer: it does not
claim that walt's implementation refines every abstract response-system input.

## Queued Lean programs with no kernel coverage (walt exploratory)

Accepted obligation lists that name Lean as their destination. **No file under
`lean/` corresponds to any of them, none has a ledger row, and the "Lean
side-project ledger" they are accepted into exists in no file** — only in the
accepting sentences cited here.

| Program | Source | Acceptance |
|---|---|---|
| CBS-O1..O15 (optimization-lock upper, independent lower witness, root survivor, cylinder partition, grammar/residual decomposition, cell aggregation, threat/safety bound, seat-factor closure, branch-mass ratio, factorized Bellman, refinement monotonicity, finite completeness, backend parity, factor identity sufficiency, risk composition) | `walt/math/counted_belief_sandwich_v0.1.md` Part XIII §54; candidate module map §55 | CBS-A9, 2026-08-30 |
| PS-T1..T15 (top-state soundness … threshold-envelope non-realizability witness) + a 42 instance layer | `walt/math/anytime_proof_state_score_v0.1.md` Part XV §§75–76 | APS intake, 2026-08-31 |
| MB-O1..O20 (augmented-world reduction … common-information prescription equivalence) | `walt/math/model_belief_base_player_v0.1.md` Part XII §70 | MB intake, Part XII row ("adopted verbatim as the round's gate language"; MB-O20 queued behind everything) |
| SC-O1..O15 and the §60 Lean order (a generic finite set-system layer, eight candidate files) | `walt/math/salvation_complex_v0.1.md` §§59–60 | SC-A1..A8 |
| the signed-pivotal boxed identities, the pmake objective, the seat-census rulings | [[lean-catchup]] | card opened 2026-08-24 |
| the C1 suffix-factorization theorem | [idea-retrograde-rank](idea-retrograde-rank.md), x:009 | exchange tier; "Lean mechanization pending (dispatch 011)" |

## Trust boundary (v0.7 Handoff §2; TRUST-01)

```
adopted Straight rule profile
        ↓ definitions
kernel-checked mathematical theorems
        ↓ proved refinement
extracted/reference executable functions
        ↓ conformance
external Python receipts and production implementations
```

A finite result becomes a kernel theorem only when, in the handoff's words,
"it has a direct formal proof; an internal Boolean decision procedure is proved
equivalent to the proposition and kernel evaluation closes the case; a
reflection procedure is proved sound and the kernel checks its certificate."
**Never import `PASS` as an axiom.** Walt's gates, rob's receipts and the
exchange's programs are on the bottom rung of this ladder for the kernel's
purposes — evidence, never premises.

## Non-negotiable design decisions (v0.7 Handoff §§3–6)

- **Finite first**: finite PMFs before any standard-Borel machinery; the native game
  never needs disintegration or measurable selection (rec Kernel §1 agrees).
- **Phase-indexed state types** (auction / declarationPending / play / handComplete)
  so illegal field combinations are unconstructible.
- **Reachability as a proof-irrelevant proposition**:
  `CertifiedState := { s // Reachable(s) }` (the handoff's identifier); equality,
  hashing and serialization through the projection only; witnesses erasable.
  The wiki's word for the object is *necessary outer profile* (D3), and the
  outer-profile check never constructs `Reachable`.
- **Derived views, not fields**: `deriveRuleCells`, `supportReduction`,
  `compileExactSupport`, `remainderFiber` are functions; caches live in a separate
  `CompiledView` with a coherence proof, outside the information partition.
- Sets/vectors first; bitmasks and packed codes only via proved refinement maps
  (`decode∘encode = id`, operation commutation); hashes are identifiers only after
  proved collision freedom.

## Dependency spine (rec Kernel §3, K0–K15)

K0 finite universe (28, covering) → K1 count antidiagonal (35) → K2 declaration
mechanics → K3 trick order (unique winner via key injectivity, *not* enumeration) →
K4 transports (3 unscored classes; keep `UnscoredMechanics` and `ScoredMechanics`
distinct structures) → K5 objective contracted hand (legality, conservation, 42) →
K6 information & remainder (typed deal/remainder distinction) → **K7 general finite
capacitated matching kernel** (formalize Hall/counting generically, then specialize) →
K8 Straight cell losslessness (4-case induction) → K9 marginal support + normal form
(quotient theorem; 81-bit census as finite arithmetic) → K10 dynamic support
(matching-minor = conditioning; monotonicity; 63-edge budget) → K11 symbolic
reachability (soundness by reversing typed transitions) → K12 folded play/support
kernel → K13 seat-frame gauges (D₄ only on the oriented family) → K14
future-equivalence minimum (Myhill–Nerode) → K15 finite belief layer (Bayes,
pushforward, uniform fiber law, **90-world witness as a named theorem**).

K10–K14 exist only in rec; K0–K9 and K15 appear in both plans with matching content.
Kernel coverage today: K0–K9 and K15 substantially (with the open rows above);
K11 only the reachability predicate and proof-irrelevant state; K10, K12, K13,
K14 none ([lean](lean.md) §5).

## Priorities and receipt-migration routes (v0.7 Ledger)

Priority-0 rows (must close for the first release): finite types and enumeration;
covering; count 35; effective suits; unique winner; legal-play characterization;
transition invariants; 42-point conservation; perfect-recall records; cells/fiber
definitions; losslessness induction; typed bijections; normal-form
trichotomy/compile/decode; reachability predicate + proof irrelevance; finite PMF
Bayes; strategic sufficiency; **the 90-world witness (PA-E10)**. All closed.

Receipt routes (Handoff §9): 737,100 winner cases → reflection (proved in general
instead, PA-A12); Hall corpus → prove
Hall generally, demote corpus to implementation test; 81-bit census → proved
enumerator + reflected cardinality or stay external; 26–46 interval → formal
injections for the bounds, external count stays a receipt; feasible-unreachable and
90-world witnesses → internal concrete witness proofs. Of these, the 90-world
witness is done and Hall is done generically; the rest are open.

Deferred by both plans: CFR/equilibria, team-coordinator constructions, neural
architectures, special contracts, full-match almost-sure termination, byte layouts,
exact reachable-support cardinality (as a *prerequisite* — it stays an open theorem
target), standard-Borel fields.

## Quotients that must stay distinct (rec Kernel §4)

Endpoint identity · slot gauge · unscored pip transport · scored `2↔3` · seat/oriented
frame gauges · support-fiber equality · future equivalence per output contract ·
value equality per field/utility. **No one implies another without a theorem.**

## Acceptance standard (v0.7 Handoff §13, merged with rec Kernel §8)

Every adopted rule an explicit definition/parameter; every core ledger row kernel
proved or honestly marked external/open; no semantic equality depending on
proof/witness/cache/hash; one mechanical source of truth for support; information
equality never silently coarsened to mechanical equality; the 90-world witness
internalized; extraction separated from optimized encodings; (rec) symbolic
reachability, reduced-kernel sufficiency, and output-relative minimality checked.
Against this standard as of 2026-09-07: the priority-0 rows, proof-irrelevant
reachability, derived views and the internalized witness are met; the
"honestly marked external/open" clause is met by [lean-row-index](lean-row-index.md);
the rec-only items (symbolic reachability soundness, reduced-kernel sufficiency,
output-relative minimality) are not started.
