[Home](Home.md) · owns: the map from mechanization-ledger rows to the Lean declarations that discharge them, and the explicit list of what the ledger still leaves open · Sources: **v0.7** `65_MECHANIZATION_LEDGER.md` (83 rows, recounted 2026-09-07); [lean/README.md](../lean/README.md); the `PA-` citations in the Lean docstrings under `lean/Texas42/` (as of commit c00717d1). Related: [lean](lean.md) (the chapter), [proof-assistant-plan](proof-assistant-plan.md) (the plan and scoreboard).

# Ledger Row → Lean Declaration Index

The mechanization ledger in the **v0.7** package is the proof-assistant work
queue. It is deliberately much smaller than the full claim ledger: a row enters
it only when later core theorems depend on it, or when it guards a known
historical overclaim. Each row carries a **route** — the ledger's own vocabulary,
verbatim:

> - `DEFINE` — introduce the object with decidable equality/finite enumeration;
> - `PROVE` — direct kernel proof preferred;
> - `REFLECT` — proved internal decision procedure plus kernel evaluation;
> - `WITNESS` — concrete internal counterexample/computation;
> - `DEFER` — not needed for the first closed finite foundation.

…and a **priority**. A *priority-0 row* is simply one whose priority cell reads
`0`, and the ledger's definition of done for the first release is that all of
them close:

> The first formal release should include all priority-0 rows and no unmarked
> axioms beyond the adopted Straight rule profile and ordinary foundational
> library assumptions. Every external finite receipt not yet internalized must
> remain visibly external in the generated theorem inventory.

The ledger has **83** `PA-` rows (17 A, 14 B, 15 C, 18 D, 12 E, 7 F). Exactly
**42** are priority 0 — 13 in A, 7 in B, 9 in C, 7 in D, 5 in E, 1 in F — and
as of 2026-08-02 (commit d190b264) all 42 are kernel-proved. Row IDs are not
contiguous: the gaps are rows at priority 1 or higher, several of which are also
proved (§ Beyond priority 0). **[bookkeeping: recounted against the ledger
2026-09-07]**

**Tier: proof-assistant kernel** — the declarations below are checked by the Lean
kernel over at most the standard axioms `propext`, `Classical.choice`,
`Quot.sound` ([Home](Home.md#evidentiary-tiers--never-promoted-never-blurred)).
Several receipts show a theorem depending on `[propext]` alone or on no axiom;
"at most the three" is the accurate wording.

**How this index is maintained.** By hand. Nothing generates or checks it: the
ledger lives in immutable ingest, the declarations live in `lean/`, and the join
between them is the `PA-` citations in the Lean docstrings (48 distinct rows
cited in source as of 2026-09-07) plus the layout list in
[lean/README.md](../lean/README.md). Treat a mismatch as a bug in this page
until proven otherwise, and re-derive from the docstrings. All modules below are
under `lean/Texas42/`.

**Modules with no ledger row.** `Trick1Foundation.lean`,
`Trick1MetalFoundation.lean` and the `Trick1PerfectRecallNet` tree carry **no
ledger row**; their citations are walt's GT1-A rulings (GT1-A8, GT1-A17,
GT1-A23/A24), not `PA-` rows, and what they certify about walt is exploratory
([lean](lean.md) §7). `ConstellationCore.lean` and `ConstellationSuffix.lean`
likewise carry no ledger row — they came from the exchange Lean thread
(x:013, x:015) and are not reconciled with the main layers ([lean](lean.md) §8).
None of the five appears in the tables below.

## A — finite rule algebra (13 rows)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-A01 | DEFINE | the finite types: pip, domino, seat, team, declaration, led suit | `Basic.lean`, `Trick.lean` | `Pip`, `Seat`, `Team`, `Domino`; `Declaration` + `card_declaration`, `Suit` + `card_suit` |
| PA-A02 | PROVE/REFLECT | exactly 28 canonical dominoes | `Basic.lean` | `Domino.card_domino` |
| PA-A03 | PROVE | natural incidence covering and pair intersections | `Basic.lean` | `Domino.incidence`, `card_incidence`, `card_pip_memberships`, `incidence_inter` |
| PA-A04 | PROVE/REFLECT | the count-point function and its total, 35 | `Basic.lean` | `Domino.countPoints`, `Domino.total_countPoints` |
| PA-A05 | DEFINE | called, powered and effective suit for the nine declarations | `Trick.lean` | `Declaration.called`, `.powered`, `.effMem`, `.ledSuit` |
| PA-A06 | PROVE | effective membership is one or two; called absorption | `Trick.lean` | `not_effMem_natural_of_called`, `effMem_natural_iff`, `card_effMem` |
| PA-A07 | PROVE | led context and follow exactness | `Trick.lean` | `Declaration.effMem_ledSuit` |
| PA-A08 | DEFINE | rank, tier, trick key | `Trick.lean` | `Declaration.rank`, `.tier`, `.key` |
| PA-A09 | PROVE | a lead always occupies a nonzero tier | `Trick.lean` | `Declaration.tier_ledSuit_pos` |
| PA-A10 | PROVE | rank is injective inside each possible winning tier | `Trick.lean` | `eq_of_key_eq`, with `eq_of_powered_of_rank_eq`, `eq_of_effMem_of_rank_eq`, `eq_of_hasPip_of_rank_eq` |
| PA-A11 | PROVE | the unique trick winner | `Trick.lean` | `Declaration.existsUnique_winner` |
| PA-A13 | PROVE | contextual BEATS exactness | `Trick.lean` | `Beats`, `beats_exact`, `beatsSet`, `threat` |
| PA-A14 | PROVE | live-threat monotonicity | `Trick.lean` | `threat_removal_mono` |

Layer A is complete. PA-A12 (priority 2), the agreement with an independent
prose resolver, was proved on 2026-12-28 and is listed with the rows above
priority 0 below.

## B — auction, contract, and objective hand (7 rows)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-B01 | DEFINE | configured Straight auction state and action types | `Auction.lean` | `Bid`, `Bid.value`, `AuctionConfig`, `AuctionState` |
| PA-B02 | DEFINE/PROVE | auction legality and the deterministic transition | `Auction.lean` | `legalBid`, `step`, `LegalAuction`, `result` |
| PA-B06 | DEFINE | contract, declaration and award | `Play.lean` | `Contract`, `.threshold`, `.stake`, `.Makes`, `.award`, `.ofBid` |
| PA-B07 | DEFINE | phase-indexed location and contracted-play state | `Play.lean` | `PlayState`, `.actor`, `.gamma`, `.tricksDone`, `.scoredTiles` |
| PA-B08 | PROVE | the legal-play characterization | `Play.lean` | `legalSet`, `legalSet_lead`, `legalSet_follow`, `legalSet_slough`, `legalSet_nonempty` |
| PA-B09 | PROVE | the atomic transition preserves partition and location invariants | `Play.lean` | `step`, `Inv`, `inv_step`, `inv_init` |
| PA-B10 | PROVE | seven tricks, 28 plays, 42 total points | `Play.lean` | `gamma_init`, `gamma_step`, `terminal_scores` |

## C — information, cells, and fiber (9 rows)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-C01 | DEFINE | primitive public/private event history and perfect-recall information | `Information.lean`, `Cells.lean` | `DealLocalInfo`; `ViewerCtx` |
| PA-C02 | DEFINE | mechanical projection and the derived unseen/capacity/possible cells | `Cells.lean` | `PubState`, `PubState.step`, `ViewerCtx.pool`, `.allowed`, `.capacity` |
| PA-C03 | DEFINE | cell dependency and the Hall feasibility statement | `Cells.lean`, `NormalForm.lean` | `ViewerCtx.capacity`/`.allowed`; `CellSys.Feasible` |
| PA-C04 | DEFINE | the current-remainder world and the fiber | `Cells.lean` | `ViewerCtx.IsWorld`, `.Compatible`, `.remainder` |
| PA-C05 | PROVE | the initial deal/remainder correspondence | `Cells.lean` | `ViewerCtx.losslessness` (see the note below) |
| PA-C06 | PROVE | the upper-bound-only observation update | `Cells.lean` | `PubState.voids_mono`, `.voidsAfter` and its lead/follow/slough lemmas |
| PA-C07 | PROVE by induction | cell/fiber losslessness over legal Straight prefixes | `Cells.lean` | `ViewerCtx.losslessness`, with completeness by `exists_deal_of_isWorld` |
| PA-C09 | PROVE | the hidden-play typed predecessor/successor bijection | `Cells.lean` | `ViewerCtx.remainder_injective`, groundwork `Coheres.step` |
| PA-C10 | PROVE | viewer-play identity on hidden remainders | `Cells.lean` | `hands_step_ne`, `legalSet_congr`, `allowed_step_viewer` |

**Two citation gaps worth knowing** (verified by grep, 2026-09-07). PA-C05 is
the one priority-0 row with no `PA-` citation anywhere in the Lean source: it is
covered by `Cells.lean`'s module docstring, which names the range PA-C01–PA-C07,
and by [lean/README.md](../lean/README.md), which tags `losslessness` as
PA-C05/C07 — but the theorem's own docstring names only PA-C07. PA-C03 is cited
in source only in a section-header comment, `(PA-C02/C03, Math §7.1)` at
`Cells.lean:412`, not in any declaration docstring. Every other priority-0 row is
cited in a docstring. Reported, not resolved; the discipline's rule that every
theorem docstring names its row would close both.

Layer C also produced the library's most interesting **mechanization finding**:
the completeness half of the losslessness induction needs a fact the prose leaves
implicit — a hidden seat's publicly played tile must respect that seat's
previously recorded voids. The Lean proof derives it (`hd_allowed`,
`Cells.lean:846`) from true-trajectory void soundness rather than assuming it
([lean](lean.md) §4.5).

## D — normal form and reachability (7 rows)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-D01 | PROVE | the determinate/binary/ternary trichotomy | `NormalForm.lean` | `active_trichotomy`, `holders_eq_active_of_two`, `excl_card_le_one_of_three` |
| PA-D02 | DEFINE | the well-formed feasible support normal form | `NormalForm.lean` | `SupportNF`, `SupportNF.WellFormed`, `CellSys.wellFormed_compile` |
| PA-D03 | PROVE | decode is feasible and reconstructs the reduced holder relation | `NormalForm.lean` | `SupportNF.decode`, `feasible_decode`, `decode_marginal` |
| PA-D04 | PROVE | the compile/decode inverse laws | `NormalForm.lean` | `CellSys.decode_compile`, `SupportNF.compile_decode` |
| PA-D05 | PROVE | the total support normal form classifies exact fibers | `NormalForm.lean` | `CellSys.totalNF`, `fiber_eq_iff_totalNF_eq` |
| PA-D09 | DEFINE | the reachability predicate on mechanical states | `Reachability.lean` | `Reachable`, `reachable_init` |
| PA-D10 | PROVE / extensionality | reachability is proof-irrelevant semantic evidence | `Reachability.lean` | `CertifiedState`, `.ext`, `.ext_iff` |

PA-D10 is the kernel-side counterpart of rob's INV-3 and the wiki's D3 ruling:
the certified state has no identity-bearing content, and its extensionality
lemma is what says so. (`CertifiedState` is Handoff §5's own identifier, quoted
as such; the wiki's word for the object is *necessary outer profile*.)

## E — finite belief and the strategic boundary (5 rows)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-E01 | DEFINE | the finite PMF prior and the policy/field kernel | `Belief.lean` | `FinPMF`, `PolicyKernel` |
| PA-E02 | PROVE | the history likelihood product and posterior normalization | `Belief.lean` | `FinPMF.condition`, `condition_mul`, `likelihoodFrom`, `likelihoodFrom_append`, `posterior` |
| PA-E03 | PROVE | pushforward of belief to the current remainder fiber | `Belief.lean` | `FinPMF.map`, `physicalBelief`, `physicalBelief_support_isWorld` |
| PA-E07 | PROVE | exact augmented strategic-state sufficiency for a fixed field and utility | `Strategic.lean` | `BeliefProc`, `.latentVal`, `.filter`, `.beliefVal`, `beliefVal_eq_exp_latentVal`, `bestResponse_eq` |
| PA-E10 | WITNESS/REFLECT | the same-support 90-world posterior and action reversal | `Witness.lean` | `Witness.ninety_world_witness` |

PA-E03's closing lemma is the precise kernel statement of *support is not belief*
from the other direction: the posterior's support lies **inside** the cell fiber,
so the fiber bounds belief exactly without determining it. PA-E10 is the
counterexample showing the bound cannot be tightened to an identity — see
[belief-vs-support](belief-vs-support.md) for the mathematics and [lean](lean.md)
§6 for what "internalized whole" means.

## F — quotients, gauges, and boundaries (1 row)

| Row | Route | Obligation | Module | Discharged by |
|---|---|---|---|---|
| PA-F05 | PROVE | physical congruence versus information-state equality | `Information.lean` | `mech_not_injective`, with `DealLocalInfo.mech` |

## Beyond priority 0

The ledger has 27 rows at priority 1, 11 at priority 2, one at priority 3 and
two at priority 4. **[bookkeeping against the ledger, 2026-09-07]**

### Priority-1 rows already kernel-proved (so that nobody proves them twice)

| Row | Priority | Discharged by |
|---|---|---|
| PA-A15 | 1 | `Declaration.lead_threat_incomplete` (`Trick.lean`) |
| PA-A16 | 1 | `countPreserving_iff` (`Transport.lean`) |
| PA-A17 | 1 | `swap23_transport_iff` (`Transport.lean`) |
| PA-B03 | 1 | `mark_le_ceiling`, `mark_five_reachable` (`Auction.lean`) |
| PA-B04 | 3 | `card_complete`, `historyCount`, `card_complete_table`, `card_complete_of_five_le`, `legalAuction_congr_cap`, `mem_histories`, `card_contract`, `mark_ceiling_reached` (`AuctionCount.lean`) |
| PA-B05 | 1 | `Deal` (`Deal.lean`), `Deal.card_deal` and `Deal.card_with_hand` (`DealCount.lean`) — 472,518,347,558,400 deals, 399,072,960 for any fixed seven-tile hand at any seat |
| PA-B11 | 1 | `finite_play_graph`, `replay_grade`, `no_cycle` (`Play.lean`) |
| PA-B12 | 1 | `physical_congruence` (`Play.lean`, fixed hand) |
| PA-B13 | 1 | `settlement_unique`, `sweep_iff`, `mark_iff_sweep` (`Play.lean`) |
| PA-A12 | 2 | the written rules `Prose.IsTrump`, `Follows`, `HigherInPip`, `HigherTrump`, `Wins`, `count`; the agreement `wins_iff_key_lt`, `existsUnique_wins`, `trickWinner_eq_iff`, `trickPoints_eq`; the size `card_cases`, `card_ordered_tricks` (`ProseRules.lean`) |
| PA-B14 | 2 | `Contract.fixed`, `fixed_eq_none_iff`; `PlayState.settlement_of_fixed`, `marks_of_fixed`; values `stoppedVal_eq`, `isGreatest_stoppedVal`, `handVal_of_fixed`, `match_value_of_fixed`; the scope `Witness.early_settlement_not_full_play`, `points_survive_settlement` (`EarlySettlement.lean`) |
| PA-C08 | 1 | `CellSys.feasible_iff_hall`; for the game `ViewerCtx.exists_world_iff_hall` (`HolderEdge.lean`), over `exists_partition_of_hall` (`NormalForm.lean`). The Hall form of Math §7.7; no flow network is defined |
| PA-C11 | 1 | `CellSys.card_step`, `count_eq_card`, `Witness.endpoint_count` (90 worlds, `CapacityCount.lean`) |
| PA-C13 | 1 | `CellSys.allowed_not_marginal` (`HolderEdge.lean`) |
| PA-C14 | 1 | `CellSys.mem_marginal_iff_force_feasible`, `mem_marginal_iff_force_hall`; for the game `ViewerCtx.exists_world_mem_iff` (`HolderEdge.lean`) |
| PA-C15 | 1 | `CellSys.red`, `isWorld_red_iff`, `red_red`, `fiber_eq_iff_red_eq`, `isWorld_iff_cellSys` (`Reduction.lean`); `marginal_mono`, `eq_red_iff_least` (`HolderEdge.lean`) |
| PA-D06 | 1 | `CellSys.existsUnique_totalNF_factor`, `ncard_totalNF_le` (`NormalForm.lean`) |
| PA-D07 | 2 | `CellSys.mem_marginal_iff_sameComponent`, `mem_marginal_iff_reaches`, `IsWorld.reaches`, `Reaches.mem_marginal`; for the game `ViewerCtx.exists_world_mem_iff_sameComponent` (`AlternatingGraph.lean`) |
| PA-D08 | 2 | `CellSys.strict_hall`, `tight_separates`, `tight_iff` and, on the payload, `SupportNF.strict_hall` (CELL-18); `SupportNF.exists_new_world_of_excl`, `fiber_ssubset_dropExcl` (CELL-19); `SupportNF.ternary_validator`, `wellFormed_iff_exists_compile` (CELL-20); the four-seat counterexample `CellSys.twoPairs_tight` (`StrictHall.lean`) |
| PA-D11 | 1 | `reachableSupports`, `LegalView.code_eq_iff`, `LegalView.existsUnique_factor`, `Reachable.compile_eq_iff`, `reachableSupports_eq` (viewer gauge), `reachableSupports_ssubset` (`ReachableSupport.lean`) |
| PA-D13 | 1 | `Declaration.card_leadContexts`, `leadContexts_eq`, `leadFiber_sizes`, `doubles_blanks_followed_not_led` (`LeadWitness.lean`) |
| PA-D14 | 1 | `Reachable.exists_lead_outside_pool`, `PubState.exists_played_lead_of_void`, `Reachable.voids_subset_leadContexts` (`LeadWitness.lean`) |
| PA-D15 | 1 | `SupportWitness.accepts`, `accepts_iff`, `sound`, `LegalView.exists_accepts`, `mem_reachableSupports_iff_accepts`, `mem_reachableSupports_iff_search`, `decidableMemReachableSupports` (`ReachabilityWitness.lean`) |
| PA-D16 | 1 | `feasible_not_reachable`; for every viewer and hidden seat, `BlankVoid.feasible`, `.red_support`, `.not_reachable` (`LeadWitness.lean`) |
| PA-D17 | 4 | `SupportCensus.support_census`, `fiber_census` (the same number for the sets of hidden deals), `ncard_determinate`, `ncard_binary`, `ncard_ternary`, `fixedWidth_support_code` (81 bits, both directions); on any tile type and capacity bound `ncard_native` (`SupportCensus.lean`) |
| PA-D18 | 4 | `Reachable.exists_outerProfile`, `card_outerProfiles`, `ncard_reachableSupports_le`, `ncard_supports_of_declaration_le`, `ncard_supports_of_capacities_le`, `ncard_supports_of_declaration_capacities_le` (`SupportCeiling.lean`); `exists_trumps`, `exists_view_of_pool`, `le_ncard_reachableSupports`, `reachableSupports_interval`, `clog_ncard_reachableSupports`, `fixedWidth_code` (`SupportInterval.lean`) |
| PA-E04 | 1 | `physics_belief_uniform` (BEL-07), `physics_belief_uniform_latent`, `physicalBelief_uniform`; BEL-07A is `physics_holder_marginal` and `physics_belief_eq_sampler` (`Posterior.lean`) |
| PA-E05 | 1 | `FinPMF.exponential_tilt` on any finite domain, `posterior_exponential_tilt`, `posterior_odds` (`Posterior.lean`) |
| PA-E06 | 1 | `PolicyKernel.Behavioral.forced` (BEL-12), `likelihood_forced`, `posterior_forced`, `posterior_odds_forced` (`Posterior.lean`) |
| PA-E08 | 1 | `BeliefProc.exists_bestResponse`, `randomized_le_bestResponse`, `isGreatest_bestVal`; for the game `handProc`, `handProc_latentVal_congr`, `exists_hand_bestResponse` (`BestResponse.lean`) |
| PA-E09 | 1 | `scalar_factorization_iff`, `BeliefProc.bestVal_factorization_iff`, `action_factorization_iff`, `scalar_factorization_not_action` (`BestResponse.lean`) |
| PA-E11 | 1 | `Witness.lead_values_opposite`, `no_contextfree_value`, `no_record_value`, `no_record_expected_value` (`Boundaries.lean`) |
| PA-E12 | 2 | `lottery_reversal` (the lotteries of Math §11.3); at a legal endpoint `Witness.threshold_reversal`, `points_best`, `make_best_low`, `make_best_high` (`ThresholdReversal.lean`) |
| PA-F01 | 1 | `slotVal_reencode`, `slotQ_reencode`, `slotChoices_reencode`; against the physical values `slotVal_eq_handVal`, `slotQ_eq_handQ`; the boundary `fixed_slot_not_invariant` (`HandGauge.lean`) |
| PA-F02 | 2 | the four turns compose: `PlayState.turn_turn`, `turn_zero`; auction `legalAuction_turn_iff`, `result_turn`; play `step_turn`, `legalFrom_turn`, `settlement_turn`; records `PubState.step_turn`, `ViewerCtx.isWorld_turn`, `DealLocalInfo.mech_turn`; belief `posterior_turn`; values `handVal_turn`, `handQ_turn`; team labels `Seat.team_turn_eq`, `margin_turn_odd` (`SeatGauge.lean`) |
| PA-F03 | 2 | `DealLocalInfo.anchor_spec`, `anchor_turn`, `anchor_eq_iff`, `anchor_eq_none_iff`; `PlayState.anchor_step`, `anchor_play`, `anchor_score`; `anchor_values` (`SeatGauge.lean`) |
| PA-F04 | 2 | `reflection_fails`, `reflection_witness`, `Seat.commutes_next_iff` (`SeatGauge.lean`) |
| PA-F06 | 2 | `StrategicMap`, `optVal_eq`, `optQ_eq`; on policies `bestVal_eq`, `actionVal_eq`, `bestVal_eq_optVal`, `actionVal_eq_optQ`; for the game `slotMap`, `turnMap`, `handVal_eq_pub`, `handQ_eq_pub`, `Witness.replay_merges` (`StrategicIso.lean`) |
| PA-F07 | 1 | `mergedInfo_eq_iff`, `mergedInfo_strict`, `Seat.team_partner`, `redundant_observation`, `Witness.merged_controller_gains` (`Boundaries.lean`) |

### Priority-1 rows open: none

The last three (PA-E11, PA-F01, PA-F07) were proved on 2026-12-28.

(Any list that names PA-B14 or PA-D12 as priority 1 is wrong: both are priority
2 in the ledger. [proof-assistant-plan](proof-assistant-plan.md) carried that
error from 2026-08-02 until 2026-09-12.)

### Priority 2 and above

PA-D12 (exactly 50 hidden-capacity profiles) was proved on 2026-12-27:
`mem_capacityProfiles`, `ncard_capacityProfiles`, `Reachable.capacity_le_succ`,
`Reachable.exists_capacity_level` (`CapacityProfiles.lean`). PA-C12 closes all 15 cell rows (2026-12-27). `CapacitySampler.lean` proves
`CellSys.weight_nonneg`, `weight_total`, `telescope`, `pathMass_eq`,
`sampler_order` and `Witness.endpoint_mass`. PA-D07 (one-assignment component pass) was proved the same day (`AlternatingGraph.lean`), and PA-D08 (strict Hall, essential exclusions, linear validator) on 2026-12-28 (`StrictHall.lean`). PA-E12 (threshold reversal) followed that day (`ThresholdReversal.lean`), and then PA-F02, F03 and F04 (seat turns, bidder anchoring, reflection failure; `SeatGauge.lean`), PA-F06 (strategic quotient, `StrategicIso.lean`) and PA-B14 (early settlement, `EarlySettlement.lean`), and last PA-A12 (agreement with the written rules, `ProseRules.lean`), by a general proof where the ledger planned reflection. No priority-2 row is open. PA-B04 (auction counts, priority 3, `AuctionCount.lean`) was proved the same day, and so was PA-D18 (the 26–46-bit interval, priority 4, `SupportCeiling.lean` and `SupportInterval.lean`). The last row was PA-D17 (the 81-bit support census, priority 4,
`SupportCensus.lean`), proved the same day. The ledger allowed it to stay external; it turned
out to follow from the normal form in one 631-line module, with no list of the 136,514
ternary signatures. **All 83 rows are now proved.**

[proof-assistant-plan](proof-assistant-plan.md) owns the scoreboard; the
walt-era programs with no kernel coverage (CBS-O1..O15, PS-T1..T15, MB-O1..O20,
SC-O1..O15, the [[lean-catchup]] card) are listed in [lean](lean.md) §10.2 —
they are outside this ledger entirely.
