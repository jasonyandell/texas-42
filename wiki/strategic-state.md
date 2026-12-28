# Strategic State, Utility, Quotients, and Gauges

[Home](Home.md) · owns: the marked hand, the decision state (c, e, β), utility
lenses, quotients and gauges · Sources: both packages Math §§9–12, rec §12.7.1
(rec-only). Related: [belief-vs-support](belief-vs-support.md),
[reduced-viewer-kernel](reduced-viewer-kernel.md).

## The native marked hand (Math §9)

A hand is **not** an isolated induced 7-node graph: two ambient states with identical
owned structure can differ in which external tiles are live threats and who can hold
them [Constructed counterexample, HAND-01]. The exact object is the *owned marking in
the full 28-node declaration algebra* plus public location, voids, certain-holder
marks, and the tagged ambiguity component [Definition, HAND-02]. The ambient marked
structure determines the induced hand and every boundary query (live threats, holder
constraints), and the converse fails [Theorem — proved, HAND-03]; before the
declaration one physical hand is embedded in all nine algebra layers at once — the
auction is bid over that bundle, not over one algebra [Corollary/Synthesis, HAND-04];
and a legal play of an owned node is an *expenditure* that induces four transitions
together — physical, retained-record, support-typing and belief [Definition/Synthesis,
HAND-05]. Local slot order is a
gauge (physical values invariant, slot-indexed outputs equivariant) [Theorem — proved,
HAND-06]; additive "intrinsic + interaction" attributions are non-identifiable without
extra conventions [Theorem — proved, HAND-08].

## The exact decision state (Math §10)

`B = (c, e, β)`: mechanical/support state, **required retained continuation record**
(viewer-known residue the strategy/field/utility can still consult), and augmented
belief (measure over remainder worlds × latent field state on the admissible domain).
Under seven explicit assumptions (reconstruction, Markov physics/field, exact
filtering, retained utility residue, finite horizon, measurability/integrability),
fixed-strategy values and any attained best-response correspondence are functions of
`B` [Theorem — proved, STR-01]. `(c, β)` is exact shorthand only when `e` is
trivial/fixed [STR-02]. rec refines `c` to the reduced kernel `K`
([reduced-viewer-kernel](reduced-viewer-kernel.md), FAC-02).

**Bellman accounting** [Definition/Boundary, Math §10.2, STR-03]: the bundled
observation kernel, the cumulative reward, the retained-record update and the
successor filter must all use the *same* segment boundary — the recursion boundary
and the utility representation are named once, or points are counted twice.
([FINDINGS](FINDINGS.md) §6 names this the interface where implementation bugs live;
rec's utility accumulator `α_U` on [reduced-viewer-kernel](reduced-viewer-kernel.md)
is its concrete form.)

Coordinate-only value criterion [Theorem — proved, STR-04]: a scalar value factors
through a projection iff it is constant on projection fibers — and scalar
factorization is strictly weaker than action-value factorization [Constructed
counterexample, STR-04A]. The [90-world witness](belief-vs-support.md) shows the
mechanical projection fails the criterion for history-sensitive fields. In the other
direction, an isomorphism preserving posterior, retained record, field, utility and
transitions is **sufficient but not necessary** for equal value [Proposition/Boundary,
Math §§10.3, 12.2, STR-05] — which is why the quotients below are stated as
isomorphism theorems and never as "the" strategic quotient.

## Utility (Math §11)

Named lenses: declaring points, signed differential (`= 2·points − 42`, same ordering,
UTIL-02), contract success, hand marks, match win. Expected points and contract
success can rank lotteries **oppositely** [Constructed counterexample, UTIL-03], and
they can prefer different legal leads at one information state **[kernel, PA-E12]**; the
90-world witness flips the actual best action under all four hand lenses. Best
response: with finitely many reachable information records, bounded utility, fixed
field, a deterministic contingent policy attains the max; independent private
randomization can't beat it [Theorems — proved, UTIL-04A/B]; infinite signal models
need measurable-selection assumptions [Boundary, UTIL-04C]. **Shared partnership
utility does not merge partner information** — a both-hands controller is a different
game absent a proved equivalence [Proposition, TEAM-01].

## Quotients and gauges (Math §12)

- Physical congruence: the reduced play state is Markov for the hand; plus match
  residue (incl. shaker) for match continuation [QUO-01, PLAY-07].
- Strategic quotients are field/utility/information-relative isomorphism theorems,
  never automatic [QUO-02]; support can forget completed-play attribution, but
  evidence/likelihood generally cannot [QUO-03/04].
- Seat rotations form C₄ with team-orientation transport [SYM-01]; bidder anchoring is
  an exact post-auction gauge [SYM-02]; naked reflection **fails** (reverses clockwise
  successor) [Constructed counterexample, SYM-03].
- **rec-only [SYM-04, Theorem — proved + finite verification, rec Math §12.7.1]**:
  adding an orientation field `η ∈ {±1}` and transporting *everything* (actor order,
  partnerships, evidence, utility orientation) makes rotations + reflections an exact
  **D₄ coordinate gauge** on the oriented family — a canonicalization tool (≤2×
  further reduction), not an automorphism of the fixed clockwise game.
- Outcome-determined early settlement is a *scoped* quotient: preserves current-hand
  make/set, award, score update, match-end; later-hand match value only under explicit
  reset assumptions [QUO-07/08]. Full seven-trick play stays primitive.
- Explicit predicates (Math §12.8): intersecting an object with a named predicate
  restricts it and never redefines the unrestricted object [Corollary/Synthesis,
  FILT-01]; a bounded traversal (`traverseUntil`) returns a *frontier*, not terminal
  values — no quotient is supplied by stopping early [Boundary, FILT-02]. (walt's
  anytime intervals and certified regret, below the fence, are built on exactly this
  boundary: a frontier is an interval, never a value.)

## Mechanization status (proof-assistant kernel tier)

Rows are **v0.7** `65_MECHANIZATION_LEDGER.md` `PA-` rows (priority in parentheses);
"proved" = a declaration under `lean/Texas42/` checked by the Lean kernel over at most
`propext`/`Classical.choice`/`Quot.sound`, with no `sorry`, `native_decide` or local
axiom (grep re-verified 2026-09-12), as of commit d190b26 (2026-08-02; all 42
priority-0 rows closed). Map: [lean-row-index](lean-row-index.md). A kernel theorem
never promotes a corpus status. Kernel-proved here: strategic
sufficiency, best-response existence, the coordinate-only criterion, the
hand-order gauge, the seat gauges, the partner-information boundary, the threshold reversal, the
information/mechanical non-injectivity, the strategic quotient and early settlement;
the match-win lens is unlisted.

| Result on this page | Ledger row (priority) | Kernel status (d190b26) | Declaration (`lean/Texas42/`) |
|---|---|---|---|
| STR-01 exact decision state `B = (c, e, β)`: fixed-strategy values and best responses are functions of `B` under the §10.1 assumptions | PA-E07 (0) | **proved generically** (2026-07-31): for a finite-horizon viewer decision process with latent state, `beliefVal σ n s β = β.exp (latentVal σ n s)` at every horizon, zero-probability segments contribute zero; hence any finite-class best response is a function of `(s, β)`. The **Straight-42 instantiation** is `handProc` (2026-12-27, `BestResponse.lean`), for any belief; `physicalBelief` is not yet fed to it | `Strategic.lean` `BeliefProc`, `:153` `beliefVal_eq_exp_latentVal`, `:284` `bestResponse_eq` |
| STR-02 `(c, β)` shorthand | — | not stated | — |
| STR-04/04A coordinate-only value criterion; scalar ≠ action-value factorization | PA-E09 (1) | **proved** (2026-12-27): a value is a function of a coordinate iff constant on its fibers, for scalars and, given a transport of legal actions, for action values; the two-state example separates the two | `BestResponse.lean` `scalar_factorization_iff`, `action_factorization_iff`, `scalar_factorization_not_action` |
| UTIL-04A/B deterministic best response attains the max | PA-E08 (1) | **proved** (2026-12-27), generically and for the contracted hand: a deterministic legal policy on public lines attains the maximum, and a private tape choosing among policies cannot beat it | `BestResponse.lean` `exists_bestResponse`, `randomized_le_bestResponse`, `exists_hand_bestResponse` |
| UTIL-03 expected points vs contract success rank oppositely | PA-E12 (2, WITNESS) | **proved** (2026-12-28), and more than the row asks. The two lotteries of Math §11.3: `30 > 29.4` points, make `0 < 0.7`. Then two legal leads at one information state, with one belief and lowest-ID play after the lead: `4-1` has more expected points (`664/25` against `1897/75`), `3-1` makes `P(32)` more often (`1/3` against `8/25`), and `4-1` makes `P(35)` more often (`8/25` against `1/5`) | `ThresholdReversal.lean` `lottery_reversal`, `Witness.threshold_reversal`, `expected_points`, `make_best_low`, `make_best_high` |
| UTIL-02 points and signed differential give one ordering | no row | **proved** (2026-12-28) for expectations under any two beliefs | `ThresholdReversal.lean` `FinPMF.exp_differential_lt_iff` |
| TEAM-01 shared utility does not merge partner information | PA-F07 (1, PROVE/BOUNDARY) | **proved** (2026-12-28): a controller that sees both hands has a strictly finer record in every deal; at the 90-world endpoint one that adds partner's hand to the lead decision earns `48/7` where seat 3's own record allows at most `10/7`, same utility and belief; an observation the belief already fixes adds nothing | `Boundaries.lean` `mergedInfo_strict`, `Witness.merged_controller_gains`, `redundant_observation` |
| HAND-06 local slot order is a gauge | PA-F01 (1) | **proved** (2026-12-28) for the contracted hand: `V(χ') = V(χ)`, `Q_χ'(i) = Q_χ(ρ⁻¹ i)`, and both are the physical values when the belief lives on compatible deals; a rule on slot numbers is not invariant | `HandGauge.lean` `slotVal_reencode`, `slotQ_reencode`, `slotVal_eq_handVal`, `slotQ_eq_handQ`, `fixed_slot_not_invariant` |
| HAND-01/02/03/04/05/08 marked hand; boundary recoverability; the nine-algebra auction bundle; action as expenditure; non-identifiable attributions | no rows | not mechanized | — |
| STR-03 Bellman accounting; STR-05 structural isomorphism sufficient, not necessary; FILT-01/02 predicate restriction and stopping frontier | no rows | not mechanized (STR-03's one-segment-boundary discipline is what `Strategic.lean`'s `BeliefProc` *assumes* in its segment reward/filter signature, not a theorem about it) | — |
| The 90-world witness this page cites | PA-E10 (0) | **proved** — see [belief-vs-support](belief-vs-support.md) | `Witness.lean:728` |
| QUO-01 / PLAY-07 physical congruence (reduced play state Markov for the hand) | PA-B12 (1) | **proved** for the hand; match residue is not mechanized | `Play.lean` `physical_congruence` |
| INFO-10 mechanical projection ≠ information state (the boundary the quotients respect) | PA-F05 (0) | **proved**: two `DealLocalInfo` records differing only in which losing seat bid `P(30)` are distinct with identical mechanical projections | `Information.lean:47` `mech_not_injective` |
| QUO-02 field-relative strategic isomorphism | PA-F06 (2) | **proved** (2026-12-28) for any two finite-horizon decision processes: if records, legal actions, observations, latent states, kernel, record update, reward and utility correspond, every continuation and action value agrees, also when records are merged. In Straight 42, a field and utility that read only the reduced public record allow the order of past tricks to be forgotten; the belief is still an argument of the value | `StrategicIso.lean` `StrategicMap`, `optVal_eq`, `optQ_eq`, `bestVal_eq`, `handVal_eq_pub`, `handQ_eq_pub` |
| QUO-03/04 evidence cannot be forgotten | no rows | not mechanized | — |
| SYM-01 rotations `C₄` | PA-F02 (2) | **proved** (2026-12-28): auction, play, settlement, records, hidden worlds, posterior, and the hand's value and action values commute with a turn of all seats; an odd turn exchanges the team labels, and the sign of a fixed-label margin | `SeatGauge.lean` `step_turn`, `legalAuction_turn_iff`, `settlement_turn`, `posterior_turn`, `handVal_turn`, `handQ_turn`, `margin_turn_odd` |
| SYM-02 bidder anchoring | PA-F03 (2) | **proved** (2026-12-28): two records with a bidder have one anchored record exactly when one is a turn of the other; undefined exactly without a bidder | `SeatGauge.lean` `anchor_spec`, `anchor_eq_iff`, `anchor_eq_none_iff`, `anchor_values` |
| SYM-03 reflection fails | PA-F04 (2) | **proved** (2026-12-28), in every deal: after any lead the mirrored table waits for the wrong seat, and no legal reply is legal there | `SeatGauge.lean` `reflection_fails`, `reflection_witness`, `Seat.commutes_next_iff` |
| SYM-04 (rec) oriented `D₄` gauge | no row (rec Kernel spine K13) | not mechanized | — |
| QUO-07/08 early settlement is a scoped quotient | PA-B14 (2) | **proved** (2026-12-28): banked points that fix the contract fix the settlement, marks and match end of every legal completion, and stopping there keeps every value of a utility of the settlement, including a match continuation that reads only marks and shaker. Final points and the public line stay open: at a set `P(41)` the bidders can still take 40 or 18 | `EarlySettlement.lean` `settlement_of_fixed`, `marks_of_fixed`, `stoppedVal_eq`, `match_value_of_fixed`, `Witness.early_settlement_not_full_play` |
