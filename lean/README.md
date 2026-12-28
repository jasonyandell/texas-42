# Texas42 and Zora — Lean 4 formalization

Kernel-checked formalization of the Texas 42 foundations and the independent
Zora finite-response theory, as a
[Lake](https://github.com/leanprover/lean4/tree/master/src/lake) project
depending on [mathlib4](https://github.com/leanprover-community/mathlib4).

This file is the **layout index**: what each module contains, declaration by
declaration. Three companions carry the rest, and this file does not duplicate
them:

- [`PROOFS.md`](PROOFS.md) — the working discipline: the hard rules, what
  `decide` may do, and the idioms that work here. Read it before a new slice.
- [`../wiki/lean.md`](../wiki/lean.md) — the artifact in context: why the
  `decide`/`native_decide` line falls where it does, the build and extension
  workflow, and where the kernel sits in the evidence hierarchy.
- [`../wiki/lean-row-index.md`](../wiki/lean-row-index.md) — the mechanization
  ledger's rows mapped to the declarations that discharge them.

The plan above all of it — the trust boundary, the K0–K15 spine, mechanization
priorities and the scoreboard — is
[`../wiki/proof-assistant-plan.md`](../wiki/proof-assistant-plan.md).

## Authority order

Lean formalizes **ingest as reconciled by the wiki**: the source of truth is
`ingest/texas-42-foundations-source-of-truth-v0.7/` (plus the reconstructed
package), reconciled through `wiki/` (see `wiki/proof-assistant-plan.md`).
`rob/` is outside the kernel trust boundary and cross-validates via receipts.
Per the trust boundary (TRUST-01): external `PASS` receipts are never imported
as axioms — finite claims enter the kernel only via direct proof, a
proved-sound decision procedure, or proved reflection.

Zora has a separate authority packet under
[`../zora/spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1`](../zora/spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1/).
The interpretations needed to make its prose statements precise are recorded in
[`../zora/FORMALIZATION-RULINGS.md`](../zora/FORMALIZATION-RULINGS.md), and the
row-by-row result is
[`../zora/THEOREM-STATUS.md`](../zora/THEOREM-STATUS.md). The packet's finite
verifier is evidence only and is never a proof premise.

## Zora library

`Zora.lean` is the facade for a game-independent library over finite rational
response systems. Its modules prove ZR-T01–ZR-T76 across finite maximization,
quotients, salvation/blocker geometry, response polytopes, signature and physical
revelation, response-tree Bellman laws, policy cones and pivotal geometry,
thresholds, model uncertainty, residuals, substitution, certified regret, and
finite inner/outer completion. `Zora.Conjectures` names ZR-C01–ZR-C08 as
predicates only; `Zora.Fixtures` internalizes ZF-01–ZF-11.

`Zora/AxiomAudit.lean` audits every explicit exported theorem/lemma in the Zora
surface. The dependency direction is enforced: nothing in `Zora/` imports
`Texas42`. `Texas42/ZoraInstance.lean` is the one-way adapter from existing Texas
42 finite PMFs and belief-process values, with its own receipt in
`Texas42/ZoraAxiomAudit.lean`.

## Layout

- `Texas42/Basic.lean` — Layer A finite algebra, first slice:
  - `Pip` (`Fin 7`), `Seat`/`Team`, `Domino` (canonical `(high, low)` pair
    with `low ≤ high`), with `DecidableEq` and `Fintype` instances (PA-A01);
  - `Domino.card_domino : Fintype.card Domino = 28` (PA-A02);
  - the natural incidence covering `σ_p`: `card_incidence` (`|σ_p| = 7`),
    `card_pip_memberships` (doubles in one incidence, mixed in two), and
    `incidence_inter` (`σ_p ∩ σ_q = {p:q}`) (PA-A03);
  - `Domino.countPoints` and
    `Domino.total_countPoints : ∑ d : Domino, countPoints d = 35` (PA-A04);
  - the shared-pip injectivity helpers behind rank injectivity
    (`eq_of_hasPip_of_pipSum_eq`, `eq_double_of_hasPip`).
- `Texas42/Trick.lean` — Layer A declaration algebra, second slice:
  - `Declaration` (nine, `card_declaration`) and `Suit` (eight led contexts,
    `card_suit`) (PA-A01/PA-A05);
  - `called`/`powered`, `effMem` (the follow relation), `ledSuit` (PA-A05);
  - effective-membership bounds and called absorption (`card_effMem`,
    `not_effMem_natural_of_called`, `effMem_natural_iff`) and follow
    exactness (`effMem_ledSuit`) (PA-A06/PA-A07);
  - `rank`, `tier`, and the lexicographic trick `key` (PA-A08);
  - `tier_ledSuit_pos` — a lead always occupies a nonzero tier (PA-A09);
  - `eq_of_key_eq` — key injectivity in nonzero tiers, via the structural
    shared-pip argument, not enumeration (PA-A10);
  - `existsUnique_winner` — four distinct dominoes with a designated lead
    have a unique key-maximal winner (PA-A11);
  - `Beats`/`beatsSet`/`threat`, `beats_exact` (PA-A13),
    `threat_removal_mono` (PA-A14), `lead_threat_incomplete` (PA-A15).
- `Texas42/Transport.lean` — Layer A close-out, pip transports:
  - `Domino.mapPips`/`Suit.mapPips`/`Declaration.mapPips` (Math §3.9);
  - `countPreserving_iff` — a pip permutation preserves every count label
    iff it is the identity or the swap `2 ↔ 3`, by the spec's analytic
    forcing argument (PA-A16);
  - `swap23_bijective`, `swap23_called`/`swap23_effMem`/`swap23_ledSuit`,
    and `swap23_transport_iff` — the swap transports contextual game order
    exactly between the layers of declarations 2 and 3 (PA-A17).

- `Texas42/ProseRules.lean` — the trick rules as written, and their agreement
  with the algebra (PA-A12; imports `Play.lean` for `trickWinner`):
  - `Prose.IsTrump`, `Follows`, `HigherInPip`, `HigherTrump`, `Wins`, `count` —
    R-SUIT, R-PLAY, R-FOLLOW, R-RANK, R-WIN and R-SCORE from the two ends of a
    domino, with nothing taken from `Trick.lean` but the declaration names;
  - `wins_iff_key_lt`, `existsUnique_wins`, `not_wins_of_discard` — winning by
    the rules is having the strictly highest trick key;
  - `trickWinner_eq_iff`, `trickPoints_eq` — the resolver used in play returns
    that winner and those points, for every ordered trick of four distinct
    dominoes;
  - `card_cases`, `card_ordered_tricks` — the external receipt's 737,100 cases
    and the 4,422,600 ordered tricks covered here.

Layer A is complete.

- `Texas42/Auction.lean` — Layer B, the Straight auction (Math §4.3):
  - `Bid` (with the `P(30) < ⋯ < P(41) < M(1) < ⋯` value embedding),
    `AuctionConfig`, `AuctionState` (PA-B01);
  - decidable `legalBid` (range, exceedance, mark entry/overcall) and the
    deterministic `step`; `LegalAuction` derivations (PA-B02);
  - `mark_le_ceiling` and `mark_five_reachable` — the structural
    reachable mark ceiling `min(maxMarkBid, 5)` (PA-B03).
- `Texas42/AuctionCount.lean` — the number of complete legal auctions (PA-B04):
  - `legalAuction_congr_cap` — caps with the same `min cap 5` have the same legal
    auctions, so the tree is constant from cap five up;
  - `histories`, `mem_histories` — a finite enumeration, proved to be exactly the
    states with `LegalAuction` and `Complete`;
  - `card_complete` — the count at every cap, as the binomial formula
    `historyCount`; `card_complete_table` (2380, 3060, 3196, 3213, 3214, 3214,
    3214) and `card_complete_of_five_le`;
  - `card_contract` — one fewer make a contract, since the all-pass history is
    counted; `mark_ceiling_reached` — the ceiling is attained at every cap.
- `Texas42/Deal.lean` — Layer B, ordered deal worlds (Math §4.1, PA-B05
  define and prove): `Deal` (four labeled seven-tile hands, pairwise disjoint),
  `biUnion_eq_univ`, `existsUnique_mem`, computable `owner`.
- `Texas42/DealCount.lean` — `Deal.card_deal` counts 472,518,347,558,400 deals
  (28!/(7!)⁴). `Deal.card_with_hand` counts 399,072,960 completions (21!/(7!)³)
  for any seat and any seven-tile hand.
- `Texas42/Play.lean` — Layer B, contract and contracted play
  (Math §§4.5, 5.1–5.6):
  - `Contract` with derived `threshold`/`stake`/`Makes`/`award` (PA-B06);
  - `PlayState` — the reduced `X_t`: hands, leader, trick prefix, banked
    scores, contract; `actor`, `gamma`, derived `tricksDone` and
    `scoredTiles` (PA-B07);
  - `legalSet` with the lead/follow/slough characterization and
    `legalSet_nonempty` (PA-B08);
  - `step` (trick resolution via the key-maximal winner), the `Inv`
    partition/location invariant, `inv_step`, `inv_init` (PA-B09);
  - conservation: `gamma_init`/`gamma_step` (28 plays), and
    `terminal_scores` — seven tricks and 42 total points at any terminal
    invariant state (PA-B10);
  - finite graded graph of legal replays (PA-B11), equal physical endpoints
    give identical legal continuations and scores (PA-B12), unique settlement
    and 42 points iff seven wins (`sweep_iff`, PA-B13).
- `Texas42/Trick1Foundation.lean` — the bounded foundation for the adjudicated
  GPU-native opening design (GT1-A):
  - the derived loss allowance is at most 12 for every legal nonpass bid,
    including the zero allowance for marks;
  - the seven-tile hand cap holds initially and is transition-preserved, so an
    actual live `PlayState.legalSet` has cardinality `1..7` and divides 420;
  - the concrete opening-deal count `399072960`, the 212-bit root denominator,
    and the 217-magnitude-bit utility bound;
  - a state-tied unbanked-point invariant derived from `PlayState.Inv`, with the
    unresolved current-trick tiles proved to remain in the unbanked set and the
    invariant preserved across every legal step;
  - the seven exact nonempty opening-cell counts for `m = 0..6`, with sharp
    maximum 11,730;
  - positive componentwise upper summation, one-shared-policy lower summation,
    action dominance, and the distinction between non-strict optimal membership
    and strict uniqueness.

  This is deliberately a foundation, not an implementation-refinement theorem:
  the `(response,e)` partition, projector code, and Rust/Metal correspondence
  remain named proof debt.
- `Texas42/Trick1MetalFoundation.lean` — the freeze-56 M2 finite Metal-gate
  obligations: fixed arena arithmetic, complete grade coverage, the exact
  46-task census, the at-most-ten matching-vector theorem, stable compaction,
  and all-or-nothing acceptance.
- `Texas42/Trick1PerfectRecallNet.lean` and
  `Texas42/Trick1PerfectRecallNet/*.lean` — the freeze-57 M3 abstract gate:
  - disjoint typed H/C codecs, scoped injectivity, replay determination, hidden
    identity exclusion, strict extension and unique parent/action lineage;
  - complete multi-run parent/action/child netting, C-world separation and
    block-partition invariance;
  - complete legal faces, sum-before-max, equivalence with the free product of
    lawful perfect-recall policies, full argmax retention, and no-max repricing;
  - exact exponent-framed carried posterior, field-mass conservation, terminal
    scale/U256 limbs, five-bucket differential and P30 make bridges;
  - immutable reduction/compaction facts, explicit 216/432 continuation-code
    injections, command/level bounds, ABI/live-memory and H/C spill ledgers;
  - two-family use, scratch separation, four-epoch and sixteen-treatment
    counters, disjoint writers, selected-terminal folds and all-or-nothing
    evidence composition.

  The facade audits every new theorem with `#print axioms`. Rust-to-Lean,
  Metal-to-Rust, general independent-oracle correctness, and
  grade-4-to-trick-1 transport remain explicit correspondence debts; executable
  parity does not silently promote any of them.
- `Texas42/Cells.lean` — Layer C, the public record, capacity cells, and
  **the losslessness theorem** (Math §§6.3–6.4, 7.1–7.5):
  - replay machinery (`replayFrom`/`LegalFrom`) and `legalSet_congr` —
    legality is public given the actor's hand;
  - `PubState` — the public record machine (leader, trick, played-by-seat
    `B_s`, voids `V_s`, scores) computed from the action list alone, with
    the upper-bound-only void update `voids_mono` (PA-C01/C02/C06);
  - `Coheres` — the invariant tying a deal's objective replay to the
    public replay, carrying void soundness; preserved by every legal play
    (PA-C09/C10 groundwork);
  - the derived cells `pool`/`allowed`/`capacity` and the fiber `IsWorld`
    (PA-C02–C04), `Compatible` deals and the `remainder` map (Math §6.3);
  - **`losslessness`** (PA-C05/C07): the cell fiber equals the remainder
    image of the rule-compatible deals — soundness direct from coherence,
    completeness by the spec's four-case induction (viewer act / hidden
    lead / hidden follow / hidden slough);
  - `remainder_injective` (PA-C09): the fixed-history bijection.

  Mechanization finding: the reverse construction needs a fact the prose
  leaves implicit — a hidden seat's publicly played tile must respect that
  seat's previously recorded voids; it is derived from true-trajectory
  void soundness (`hd_allowed` inside the completeness proof).
- `Texas42/Reachability.lean` — `Reachable`, `CertifiedState` with
  equality through the projection (PA-D09/D10, TYPE-01).
- `Texas42/LeadWitness.lean` — seven leadable contexts per declaration with
  lead fibers of sizes 1 to 7 (PA-D13); a public void needs an already-played
  tile that leads its context (PA-D14); an 18-tile support that is feasible and
  already reduced but is the fiber of no reachable state (PA-D16).
- `Texas42/CapacityProfiles.lean` — the three hidden capacities of a reachable
  state differ by at most one, every such triple occurs for every viewer, and
  there are exactly 50 (PA-D12).
- `Texas42/ReachableSupport.lean` — the set of support codes that legal play
  can produce (PA-D11): two legal views have the same code iff they have the
  same hidden fiber, every exact representation on legal views factors through
  the code, all four viewers have the same set, and it is a strict subset of
  the well-formed normal forms.
- `Texas42/ReachabilityWitness.lean` — a runnable checker for reachability
  witnesses (contract, deal, plays, claimed code), sound and complete
  (PA-D15): a code is a reachable support iff the checker accepts some witness
  for it. Bids of 30, all deals and the legal lines of at most 28 plays are
  enough, so membership is decidable and the set is finite.
- `Texas42/SupportCeiling.lean` — at most 46 bits for a reachable support (PA-D18):
  - `OuterProfile`, `OuterProfile.Admissible` — declaration, hidden capacities,
    pool and void contexts, with the conditions every legal prefix meets;
  - `Reachable.exists_outerProfile` — every reachable state has one with its cells
    (this includes the void schedule of REACH-06, in the necessary direction);
  - `card_outerProfiles` — there are exactly 64,123,542,674,901;
  - `ncard_reachableSupports_le`, and the ceilings with the declaration, the
    capacities or both supplied.
- `Texas42/SupportCensus.lean` — the exact 81-bit support census (PA-D17):
  - `wellFormed_iff`, `ncard_native` — a normal form is an ambiguous pool and two
    choices of three disjoint bounded sets; the count for any tile type and cap;
  - `ncard_determinate`, `ncard_binary`, `ncard_ternary` — the three branches;
  - `support_census`, `fiber_census` — 1,830,967,207,309,611,271,596,161 normal
    forms, and as many distinct sets of hidden deals;
  - `fixedWidth_support_code` — `b` bits are enough iff `b ≥ 81`.
- `Texas42/SupportInterval.lean` — at least 26 bits, and the interval (PA-D18):
  - `exists_view_of_pool` — while every hidden seat holds six or seven tiles, every
    pool of the right size occurs;
  - `le_ncard_reachableSupports` — at least 44,352,165 supports;
  - `reachableSupports_interval`, `clog_ncard_reachableSupports`,
    `fixedWidth_code` — between 26 and 46 bits, for every viewer.
- `Texas42/TrickHistory.lean` — the completed tricks behind a public record:
  `Reachable.exists_history` gives every play and every void its trick, with no tile
  played twice, the winner of a trick leading the next, and no seat playing a suit it
  has shown itself void in.
- `Texas42/OpeningSupports.lean` — a short reachability test for the first trick
  (OPEN-12, no ledger row): `mem_reachableSupports_iff_firstTrick`, for hidden hands of
  six or seven tiles.
- `Texas42/DoubleBooked.lean` — why that kind of test stops there:
  `DoubleBooked.not_reachable`, a support that meets every condition on one void
  context at a time and that no legal play produces.
- `Texas42/SecondLead.lean` — the test once more, when the partner or the right-hand
  seat has just led the second trick: `mem_reachableSupports_iff_secondLead`.
- `Texas42/SecondTrick.lean` — one test for the whole second trick, whichever hidden seats
  have played to it: `mem_reachableSupports_iff_secondTrick`.
- `Texas42/SecondCounts.lean` — the same by counting seen tiles, with none named:
  `mem_reachableSupports_iff_secondCounts`. `exists_covering_iff` is Hall's theorem for
  filling every place and using up a given set of tiles at once.
- `Texas42/HandCounts.lean` — the test by counting for the whole hand, every capacity
  profile: `mem_reachableSupports_iff_handCounts`. A strength level for each complete
  trick says who won it without comparing tiles.
- `Texas42/UnwonTrick.lean` — `LegalView.exists_distinctTricks`, distinct tiles for all
  void contexts at once, necessary at every capacity profile; and
  `Unwon.not_reachable`, a support that has them and that no legal play produces.
- `Texas42/PipTransport.lean` — exchange x:004: `supportsUnder_pip`, the order-preserving
  pip transport carries the supports reachable under one pip trump exactly onto those
  under another; `nonempty_ruleIso_iff`, the nine declarations have three sets of rules.
- `Texas42/Information.lean` — `DealLocalInfo` and `mech_not_injective`:
  the Math §6.6 counterexample (PA-F05).
- `Texas42/Reduction.lean` — the generic capacitated cell kernel
  (rec K7): `CellSys`, marginal holder support, and the canonical
  reduction — fiber-preserving, contractive, idempotent, coordinatewise
  least, with the coarsest-exact-quotient equivalence
  `Φ(C) = Φ(Q) ↔ red(C) = red(Q)` (Math §7.9, PA-C15); the game
  cells instantiate it (`ViewerCtx.cellSys`).
- `Texas42/HolderEdge.lean` — a cell system has a world iff it passes the
  Hall test (PA-C08); a tile can lie at a seat iff the forced successor is
  feasible (PA-C14), and being allowed there is not enough (PA-C13); the
  reduction is monotone and the unique least system with its fiber (PA-C15).
- `Texas42/AlternatingGraph.lean` — one world and one strongly-connected-
  component pass give every real holder edge (PA-D07, Math §7.10), both
  directions, for any world; by counting tiles, with no cycle decomposition.
- `Texas42/StrictHall.lean` — nothing in the ambiguity component can be split
  off or dropped (PA-D08, Math §7.11): the strict Hall inequality for every
  nonempty proper set of active seats (CELL-18), a new world for every stored
  exclusion removed (CELL-19), and the linear ternary validator as an
  equivalence (CELL-20). The first needs at most three active seats:
  `twoPairs_tight` is a counterexample with four.
- `Texas42/CapacityCount.lean` — exact residual-capacity counting in any
  pool order (PA-C11, Math §7.8), evaluated on the §10.4 replay (90 worlds).
- `Texas42/NormalForm.lean` — the exact support normal form
  (Math §§7.10–7.11, PA-D01–D06):
  - the marginal anatomy of a feasible system — exact holder sets
    `A(d)`, certain marks `K_s`, ambiguous pool `W`, residuals,
    active seats — with the pinning lemma `K_s ⊆ A s` in every world;
  - `active_trichotomy` — with three holders `|J⁺| ∈ {0,2,3}`, plus the
    binary (`A(d) = J⁺`) and ternary (`≤ 1` exclusion) patterns
    (PA-D01);
  - `strict_singleton_hall` — the §7.11 inequality `|N({s})| ≥ r_s + 1`,
    proved at the marginal level with no matching theory;
  - `exists_partition_of_hall` — a generic capacitated Hall lemma by
    slot expansion into mathlib's Hall theorem (used for PA-C08);
  - `SupportNF` with `WellFormed` — the validated normal-form type of
    handoff §6, its ternary branch carrying the §7.11 linear validator
    (PA-D02);
  - `decode` with `feasible_decode` and `decode_marginal` — well-formed
    forms decode to feasible systems whose marginal relation is exactly
    the declared payload; every declared edge is realized through the
    forced-edge partition (PA-D03);
  - `compile` with `wellFormed_compile`, `decode_compile`
    (`decode (𝒩(C)) = red(C)`), and `compile_decode`
    (`𝒩(decode N) = N`) — the inverse laws (PA-D03/D04);
  - `totalNF` and **`fiber_eq_iff_totalNF_eq`** — the `Empty`-tagged
    total form classifies exact fibers over *all* systems, feasible or
    not: `Φ(C) = Φ(Q) ↔ 𝒩̄(C) = 𝒩̄(Q)` (PA-D05, the §7.10 global
    representation-minimal support quotient);
  - `existsUnique_totalNF_factor`, `ncard_totalNF_le` — every exact
    representation of the fiber factors onto the total form, which takes the
    fewest values possible on a finite domain (PA-D06).
- `Texas42/Belief.lean` — the finite belief layer (PA-E01–E03,
  Math §§8.1–8.3): exact rational `FinPMF` with Bayes `condition`
  (normalization + the `condition_mul` chain rule), policy kernels and
  the history-likelihood product, `posterior` on the fixed deal domain,
  `physicalBelief` pushforward, and
  `physicalBelief_support_isWorld` — the posterior's support lies inside
  the cell fiber (support is not belief; the fiber bounds it exactly).

- `Texas42/Posterior.lean` — what moves a posterior (PA-E04–E06,
  Math §§8.4, 8.5, 8.7):
  - `physics_belief_uniform` — with a uniform deal and no action likelihood,
    belief is uniform on the remainder fiber (latent state allowed);
    `physics_holder_marginal` and `physics_belief_eq_sampler` give count
    ratios and the exact sampler;
  - `posterior_exponential_tilt` — any policy model tilts that law by `e^g`,
    `g` the log-likelihood with `log 0 = -∞`;
  - `PolicyKernel.Behavioral.forced`, `posterior_forced` — a forced action
    has probability one and leaves the posterior on deals unchanged.

- `Texas42/Strategic.lean` — strategic sufficiency (PA-E07,
  Math §§10.1–10.2): `BeliefProc`, a finite-horizon viewer decision
  process with latent state — Markov observation/latent kernel, exact
  record transition, Bayes filter (`filter`), segment reward and
  terminal utility; `latentVal` (ground truth along true latent
  trajectories) and `beliefVal` (the §10.2 Bellman recursion in
  `(s, β)`, one boundary convention, zero-probability segments
  contributing zero); **`beliefVal_eq_exp_latentVal`** — the expected
  continuation value of every fixed admissible strategy is a function
  of the strategic state `B = (c, e, β)`, by backward induction on the
  remaining-play grade exactly as §10.1; `bestResponse_eq` — the
  fixed-field best-response value over any finite strategy class is a
  function of `B`.

- [`Texas42/Walt.lean`](Texas42/Walt.lean) — sampled play with fixed tapes,
  nested seats and one-move delegation. `attained` and `upper_bound` give
  the exact maximum over contingent plans without delegation. `dominates`
  and `root_optimal` compare legal record policies, including the opening
  choice. `walt_optimal` specializes the guarantee to each level, even when
  smaller seats delegate. This is a generic finite game with supplied sampling, menus and
  scoring. Rust correspondence and population optimality remain open.
- `Texas42/BestResponse.lean` — best responses and coordinate-only values
  (PA-E08, PA-E09, Math §§10.3, 11.4):
  - `exists_bestResponse` — a deterministic policy on information records
    attains the maximum; `randomized_le_bestResponse` — private randomization
    cannot beat it;
  - `handProc` — the contracted hand as a `BeliefProc`, one public play per
    step; `handProc_latentVal_congr` — it pays only legal, completed hands;
    `exists_hand_bestResponse` — the best response for Straight 42;
  - `scalar_factorization_iff`, `action_factorization_iff` — a value is a
    function of a coordinate iff it is constant on the fibers;
    `scalar_factorization_not_action` — the scalar form does not give the
    action form.

- `Texas42/HandGauge.lean` — local hand order is a gauge (PA-F01, Math §9.6):
  - `slotProc` — the contracted hand played by naming slots of an encoding `χ`;
  - `slotVal_reencode`, `slotQ_reencode` — `V(χ') = V(χ)` and
    `Q_χ'(i) = Q_χ(ρ⁻¹ i)`;
  - `slotVal_eq_handVal`, `slotQ_eq_handQ` — slots compute the physical
    values, when the belief lives on compatible deals;
  - `fixed_slot_not_invariant` — the rule "play slot `i`" is not invariant.

- `Texas42/SeatGauge.lean` — turning the table (PA-F02–F04, Math §§12.5–12.7):
  - `turn` on every seat-indexed object, `ℤ/4` composition, and the auction,
    play, settlement, records, posterior and values commuting with it
    (`step_turn`, `settlement_turn`, `posterior_turn`, `handVal_turn`);
  - `margin_turn_odd` — an odd turn exchanges the teams, so utility turns too;
  - `DealLocalInfo.anchor_eq_iff`, `anchor_values` — the bidder at seat zero is
    an exact gauge once there is a bidder;
  - `reflection_fails` — the mirrored table waits for the wrong seat after any
    lead; `Seat.commutes_next_iff` — only the four turns keep the order.

- `Texas42/StrategicIso.lean` — the field-relative strategic quotient (PA-F06,
  Math §12.2):
  - `BeliefProc.StrategicMap` — the hypotheses: records, legal actions,
    observations, latent states, kernel, update, reward and utility correspond;
    `optVal_eq`, `optQ_eq` — then every continuation and action value agrees,
    also when the map merges records;
  - `bestVal_eq`, `actionVal_eq` — the same for the best policies on records
    when no records merge; `bestVal_eq_optVal` — with perfect recall those
    policies attain the Bellman optimum;
  - `slotMap`, `turnMap` — PA-F01 and PA-F02 as instances; `handVal_eq_pub`,
    `handQ_eq_pub` — a field and utility that read only `PubState` let the
    order of past tricks be forgotten; `Witness.replay_merges` — this merges
    legal lines.

- `Texas42/Boundaries.lean` — two boundaries read off the 90-world witness
  (PA-E11, PA-F07, Math §§9.7, 11.5):
  - `Witness.no_contextfree_value`, `no_record_value`,
    `no_record_expected_value` — the value of `4-1` is no function of the
    tile, nor of the tile with the viewer's hand and the public play record;
  - `mergedInfo_strict` — a controller that sees both partners' hands has a
    strictly finer record, in every deal; `Witness.merged_controller_gains` —
    it gains (`48/7` against at most `10/7`) with the utility the partners
    already share; `redundant_observation` — it gains nothing when the belief
    already fixes what it adds.

- `Texas42/ThresholdReversal.lean` — expected points and making the bid can
  prefer different choices (PA-E12, Math §11.3):
  - `lottery_reversal` — the two score lotteries of §11.3, at threshold 31;
  - `Witness.threshold_reversal` — the same at a legal endpoint, one belief and
    one field: `4-1` has more expected points, `3-1` makes `P(32)` more often,
    and `4-1` makes `P(35)` more often.

- `Texas42/EarlySettlement.lean` — early settlement is a scoped quotient
  (PA-B14, Math §12.9):
  - `PlayState.settlement_of_fixed`, `marks_of_fixed` — once the banked points
    fix the contract (`Contract.fixed`), every legal end of the hand has that
    settlement, those marks and that match end;
  - `stoppedVal_eq`, `isGreatest_stoppedVal`, `match_value_of_fixed` — stopping
    there changes no value of a utility that reads only the settlement;
  - `Witness.early_settlement_not_full_play`, `points_survive_settlement` — at
    a set `P(41)` the bidders can still take 40 or 18, and the leads differ in
    expected points.

- `Texas42/Witness.lean` — **the exact legal 90-world witness**
  (PA-E10, Math §10.4; K15's named theorem):
  - the §10.4 endpoint internalized — contract `P(31)` no-trump by
    seat 3, the five-trick public prefix, the six-tile pool, and the
    endpoint cells computed from the public record (voids, capacities,
    pool) by kernel evaluation;
  - the 90-world fiber enumerated (`Fin 90`-indexed, tied to the
    `powersetCard` cells by decidable image equality) and characterized:
    `isWorld_iff` proves the cell fiber is exactly the 90 worlds, and
    `rule_fiber` realizes every world by a rule-compatible complete
    deal replaying the prefix legally (90 kernel replays);
  - both §10.4 auction histories legal, distinct, same result;
  - the two Bayes posteriors (PA-E02 conditioning of the uniform fiber
    prior), with identical full support;
  - the value columns `Q(·, 3:1)`, `Q(·, 4:1)` kernel-verified by 180
    deterministic lowest-ID rollouts of `PlayState.step`, matching
    §10.4's anchors and class means exactly (`-160/21, 10/7, -217/30,
    -52/5`; make probabilities `1/3, 16/35, 1/3, 1/5`);
  - **`ninety_world_witness`** — same mechanical endpoint, same
    90-world fiber, same posterior support, opposite optimal leads
    under both the expected-differential and contract-make lenses.
    Mechanical state alone is not an exact strategic state.

- `Texas42/TwoWorldWitness.lean` — two worlds are enough for that reversal, and
  one is not (open problem 3; no ledger row):
  - `two_le_ncard_of_reversal` — at any record, two beliefs that order two
    choices oppositely, each choice having one payoff in each world, need at
    least two worlds;
  - `latentVal_of_forced` — when every later play is forced, a choice is worth
    the utility of that one line, whatever the field;
  - **`TwoWorld.two_world_witness`** — two legal auctions with one result, 23
    common plays, exactly two worlds, both possible after either auction, and
    opposite best plays (`4-4`, `5-1`) against every field, even one that knows
    the auction, for every utility that prefers 34 points to 18;
  - `reversal_inhabited` — such policies, beliefs and fields exist.

- `Texas42/ConstellationCore.lean` — the constellation thread's core, in its
  own `Constellation` namespace (x:013):
  - `Pip`, `Domino` (canonical `(high, low)` subtype), `countPoints`, the nine
    `Declaration`s and eight `SuitContext`s, the called set, effective-suit
    `follows` and `ledContext`;
  - the lexicographic tier/rank trick key `trickKey : Fin 42`, with `winner`
    and `award` on a completed `Trick`;
  - `winner_maximal`, `positive_key_injective` (by `decide` over every
    declaration/context/tile pair), and `unique_winner` — four distinct
    dominoes led by the first play have a unique key-maximal winner; two
    worked tricks are checked by kernel evaluation.
- `Texas42/ConstellationSuffix.lean` — depth-`k` suffix play and its exact
  value (x:015):
  - `SuffixPos k` (four `k`-tile hands, a leader, a declaration) and the
    `MidState` machine — `actor`, lead/follow-if-possible `legalMoves`,
    trick-resolving `step`, with `legalMoves_subset_hand` and
    `step_remaining`;
  - fuel-indexed exact `minimax` over the `4 * k` remaining plays, signed
    from the `(0,2)` partnership, and `value` with `value_k1_forced` — at
    depth one the forced trick alone fixes the margin;
  - two `k = 1` values (`-11`, `16`) evaluated by the kernel.

  These two files are self-contained: they re-derive their own core rather
  than importing Layers A–B, and are not yet reconciled with `Basic.lean` and
  `Trick.lean`.

All theorems in both libraries depend only on the standard axioms
(`propext`, `Classical.choice`, `Quot.sound`) — no `sorry`, no `native_decide`.

## Status note (2026-09-12)

Added to this file without altering the layout above; it qualifies the
closing line and records what the layout omits.

- **Receipt files in the layout.** Two committed `#print axioms` transcripts
  sit beside the sources: `trick1_metal_foundation_axioms_v1.txt` (8 entries,
  the receipt for `Texas42/Trick1MetalFoundation.lean`; regenerated by
  `lake env lean Texas42/Trick1MetalFoundation.lean` and byte-diffed by
  `walt/ci/check.sh` on every run and by `walt/ci/check_m2_metal.sh`, the
  elevated freeze-56 Metal gate, when that gate is run) and
  `trick1_perfect_recall_net_axioms_v1.txt` (94 entries, committed in
  97ce321a; superseded by the 103-entry `_v2` file below). Both are pinned by digest in
  `walt/math/gpu_native_trick1_m0_m2_sources_v2.sha256`, so regenerating
  either is a freeze event (FZ-A5).
- **The `Trick1PerfectRecallNet` tree builds (2026-12-27).** It entered in commit
  97ce321a (2026-08-17) under the title "WIP: M3 perfect-recall net scaffolding
  (mid-flight, does not build)" and had no recorded build until 2026-12-27, when the
  default `lake build` passed with its sources unedited. All 103 theorems use
  only `propext`, `Classical.choice` and `Quot.sound`. The live receipt is
  `trick1_perfect_recall_net_axioms_v2.txt`, regenerated by
  `lake env lean Texas42/Trick1PerfectRecallNet.lean` and byte-diffed by
  `walt/ci/check.sh` on every run. These are abstract statements; the Rust and
  Metal correspondence debts named in the facade remain open.
- **PROOFS.md rule 2 has a second form.** Rule 2 says to record the
  `#print axioms` receipt in the commit message; every priority-0 commit did.
  Since 2026-08-17 the receipt may instead be a committed file regenerated
  through Lean and byte-diffed by CI, as for the M2 module — the two trick-1
  commits (3b4c6d60, 813d5e81) carry no receipt text in their bodies and the
  file is their receipt. Never hand-edit a receipt file.
- Context, counts and the open queue: `wiki/lean.md` (the chapter),
  `wiki/lean-row-index.md`, `wiki/proof-assistant-plan.md`.

## Checking both libraries

Run `./lean/ci/check.sh` from the repository root with Python 3 and Lake.
It rejects `sorry`, `admit` and `native_decide` in code, builds Texas42 and Zora,
then checks every theorem in both libraries with Lean’s `collectAxioms`.
Only `propext`, `Classical.choice` and `Quot.sound` may occur transitively.
Keep recording the receipts required by [PROOFS.md](PROOFS.md).

## Building

```sh
# elan (toolchain manager) must be on PATH; it lives in ~/.elan/bin
cd lean
lake exe cache get   # fetch prebuilt mathlib oleans (multi-GB, one-time)
lake build
```

The toolchain is pinned by `lean-toolchain` to match mathlib's pin.
Build artifacts live in `.lake/` (gitignored). The `.github/` workflows from
the mathlib template are inert while `lean/` is a subdirectory (GitHub only
runs workflows from the repository root); they are kept for a possible future
split into a standalone repo.
