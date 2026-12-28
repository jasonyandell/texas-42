[Home](Home.md) · owns: the kernel mechanization — the `lean/` library as an artifact, the tier it occupies, the discipline that governs it, what it has proved, what those proofs do and do not certify about the rest of the repository, and how to build and extend it · Sources: [lean/README.md](../lean/README.md), [lean/PROOFS.md](../lean/PROOFS.md), the 27 files under `lean/Texas42/` (statements quoted from source, file:line as of 2026-09-07, commit c00717d1); **v0.7** `60_PROOF_ASSISTANT_HANDOFF.md` §§2, 9, 13, 14 and `65_MECHANIZATION_LEDGER.md`; **rec** `60_PROOF_ASSISTANT_KERNEL.md` §§3, 6, 8; `exchange/README.md` rows 011/013/015; `walt/ci/check.sh`, `walt/ci/check_m2_metal.sh`, `walt/ci/verify_m2_sources.sh`; `walt/CENSUS-RULINGS.md` GT1-A8, GT1-A17, GT1-A23, GT1-A24, FZ-A4; `walt/GPU-NATIVE-TRICK1-M3.md` §12; `kanban/backlog/lean-catchup.md`; git history of `lean/`. Related: [proof-assistant-plan](proof-assistant-plan.md) (the plan: trust boundary, K0–K15 spine, priorities, scoreboard), [lean-row-index](lean-row-index.md) (ledger row → declaration), [zora](zora.md) (the second library in this Lake project), [verification](verification.md), [rob](rob.md), [walt](walt.md), [walt-gpu-native-trick1](walt-gpu-native-trick1.md).

# The Kernel — `lean/`, the proof-assistant mechanization

**Tier labels used on this page.** Every substantive statement below carries
one: **[kernel]** — a declaration under `lean/Texas42/` that the Lean kernel has
checked over at most `propext`, `Classical.choice`, `Quot.sound`;
**[corpus]** — a status the ingest packages assign; **[exchange]** — an
exchange-adjudicated result; **[bookkeeping]** — a count taken against the
ledger or the source tree; **[engineering]** — a fact about scripts, builds,
timings, or commits; **[measured 2026-09-12]** — a fresh measurement run on
this machine for this page; **[exploratory]** — anything under `walt/`, cited by
nothing above it; **[unverified]** — a claim someone made that no artifact on
this machine supports.

---

## 1. What this is, in three registers

**For the newcomer.** Everything else in this repository produces *evidence*:
a Python verifier prints `PASS`, a Rust program reproduces a number, an outside
model's answer survives three referees. This directory produces *theorems*. A
statement that builds under `lean/` has been checked, step by step, by a small
program (the Lean kernel) against a fixed list of three logical axioms, and no
amount of testing, prose, or agreement substitutes for that. The statements
proved here are the game's rules and its exact information structure — how
many tiles there are, who wins a trick, what a player can and cannot know about
the hidden hands — not a strategy and not a player.

**For the mathematician.** `lean/` is a Lean 4 + mathlib4 Lake project
formalizing the Straight Texas 42 foundation as fixed by the two immutable
ingest packages and reconciled in this wiki. Its objects are the finite algebra
of 28 dominoes under nine declarations, the objective contracted hand, the
viewer's rule-derived hidden support as three dependent capacity cells, the
support normal form as the coarsest exact quotient, exact rational Bayes
conditioning on the fiber, strategic sufficiency of the belief state, and the
90-world witness that separates support from belief. All 42 priority-0 rows of
the v0.7 mechanization ledger are kernel-proved **[kernel; scoreboard
bookkeeping]** (2026-08-02, commit d190b264). All 27 priority-1 rows are proved
too (2026-12-28). The reflection targets and the rows listed in §10 are open.

**For the engineer.** 27 `.lean` files, 8,504 lines, 365 theorem/lemma
declarations **[bookkeeping, counted 2026-09-12]**; toolchain
`leanprover/lean4:v4.33.0-rc1`, mathlib at `79d0395a` **[engineering]**;
`lake build` from `lean/` after `lake exe cache get`; incremental full build of
the priority-0 library 47 s once the cache is warm **[engineering, commit
d190b264]**. The trick-1 modules, including the M3 tree, are built and
axiom-audited by `walt/ci/check.sh` on every run; the standalone Lean gate covers both
libraries (§7.3).
Build instructions and the receipt format are in §12.

**The other library here.** The same Lake project also holds `Zora`
(`lean/Zora/`), a game-independent finite-response theory, merged 2026-12-27.
ZR-T01–ZR-T76 are kernel-proved under the statement rulings in
[`zora/FORMALIZATION-RULINGS.md`](../zora/FORMALIZATION-RULINGS.md); ZR-C01–ZR-C08
remain predicates, not assumptions **[kernel]**. `Zora` imports no Texas 42 module;
the one-way adapter is `Texas42.ZoraInstance`. The counts, status table and
module descriptions on this page cover the `Texas42` library as of the dates
they carry, before that adapter; [zora](zora.md) owns the rest.

---

## 2. Status as of 2026-09-07 (c00717d1)

| Item | Status | Tier |
|---|---|---|
| Priority-0 ledger rows | 42 of 42 kernel-proved (13 A, 7 B, 9 C, 7 D, 5 E, 1 F) | kernel; ledger recount |
| Axiom hygiene | `lean/ci/check.sh` checks both libraries for prohibited proof shortcuts and audits theorem dependencies (§7.3) | engineering |
| Rows above priority 0 also proved | PA-A15, A16, A17, B03, B05, B11, B12, B13, C08, C11, C12, C13, C14, C15, D06, D11, D12, D13, D14, D15, D16, E04, E05, E06, E08, E09, E11, F01, F07, and A12, B14, D07, D08, E12, F02–F04 and F06 at priority 2, in full (the C, D, E and F rows since 2026-12-27) | kernel |
| Open ledger rows | none at priority 1 or 2; one at priority 3, two at priority 4 | bookkeeping |
| Trick-1 modules (`Trick1Foundation`, `Trick1MetalFoundation`) | 25 + 8 theorems, kernel-checked as statements about Lean-defined arithmetic; built and receipt-diffed by `walt/ci/check.sh`; what they certify about walt is exploratory (§7) | kernel as arithmetic; exploratory as meaning |
| `Trick1PerfectRecallNet` tree (M3) | facade + 8 submodules, 103 theorems, kernel-checked 2026-12-27 with no source change, standard axioms only; gated and receipt-diffed since that day; says nothing about any Rust or Metal program (§7.4) | kernel as abstract statements; exploratory as meaning |
| Constellation modules (x:013/x:015) | sorry-free, kernel-evaluated; self-contained, unreconciled, no ledger row (§8) | kernel; exchange provenance |
| Last commit touching the Lean sources (`lean/Texas42/`, `Texas42.lean`, the pins, the receipts) | 97ce321a, 2026-08-17 (this book rewrite touches only `lean/README.md`'s status note) | engineering |
| Walt-era Lean programs | CBS-O1..O15, PS-T1..T15, MB-O1..O20, SC-O1..O15, the lean-catchup card: accepted, zero kernel coverage, ledgered in no file under `lean/` (§10) | exploratory |

---

## 3. The tier ladder and the trust boundary

The kernel is the **second** of the four evidentiary tiers, stated on
[Home](Home.md#evidentiary-tiers--never-promoted-never-blurred) as:

> 1. **Corpus statuses** — the packages' own labels ("Theorem — proved",
>    "Theorem — exhaustive finite verification", …); the ground truth.
> 2. **Proof-assistant kernel** — the target tier; external `PASS` is never imported
>    as an axiom (TRUST-01). Priority 0 closed 2026-08-02, 42 of 42 rows
>    ([lean](lean.md)); no `sorry`, no `native_decide`.
> 3. **Exchange-adjudicated CONFIRMED** — external result. The verdict rule actually
>    applied ([claim-ledger](claim-ledger.md)): the response's program executed
>    `ALL_PASS` on its own claims and the proof chain survived three adversarial
>    referees with **no referee demonstrating a real flaw**. One panel, REACH-20, was
>    2/3 SOUND + 1 UNVERIFIABLE that found no defect — the dissent travels verbatim and
>    is never presented as 3/3. Not a corpus theorem, not a kernel proof.
> 4. **rob conformance receipts** — byte-diffed Rust reproductions; `x-` prefixed
>    lines back exchange numbers. Evidence, never a status change.

(Quoted from [Home](Home.md) as rewritten 2026-09-13; the 2026-08-13 version of this
page quoted the earlier wording "First theorems landed" and "3/3 adversarial referees
SOUND", which [exchange](exchange.md) §1.3 explains was stricter than the rule applied.)

Below all four sits the exploratory tier — everything under `walt/`,
`experiments/`, ideas and analysis — cited by nothing above it.

The trust boundary is **v0.7** Handoff §2, verbatim:

> Use the following hierarchy.
>
> ```text
> adopted Straight rule profile
>         ↓ definitions
> kernel-checked mathematical theorems
>         ↓ proved refinement
> extracted/reference executable functions
>         ↓ conformance
> external Python receipts and production implementations
> ```
>
> The two Python verifier entry points are valuable regression oracles and
> witness generators. They are outside the proof kernel. A finite result becomes
> a kernel theorem only when one of these holds:
>
> - it has a direct formal proof;
> - an internal Boolean decision procedure is proved equivalent to the
>   proposition and kernel evaluation closes the case;
> - a reflection procedure is proved sound and the kernel checks its certificate.
>
> Do not import `PASS` output as an axiom in the final foundation.

That is TRUST-01. Its working consequence, in the words of
[lean/PROOFS.md](../lean/PROOFS.md) hard rule 3: external receipts — Python
verifiers, rob, and (since 2026-08-16) walt's gates — are evidence *for us*,
never premises *for the kernel*. A number rob has verified does not arrive in
Lean by citation; if it is worth having in the kernel, the kernel recomputes it.

Two consequences people find counterintuitive, stated plainly:

- **The tiers order kinds of evidence, not amounts.** Lean does not outrank a
  rob receipt because it is newer or more thorough. A kernel proof is a
  mechanically checked derivation from stated axioms; a receipt is a report that
  a program agreed with an expected string. The former can be wrong only if the
  definitions do not say what the specification meant; the latter can be wrong
  in many more ways. This is why §4 fixates on definitions.
- **A green receipt is evidence, never a status change.** The reverse also
  holds: a kernel theorem about Lean-defined arithmetic does not certify the Rust
  or Metal program it was written beside. §7 is the worked example.

---

## 4. The discipline

The methodological position of `lean/` is not a style guide. It is recorded in
[lean/PROOFS.md](../lean/PROOFS.md) and restated here with the measurements that
justify it.

### 4.1 The five hard rules (PROOFS.md, verbatim)

> 1. **No `sorry` on the main branch.** In-progress statements live on PR
>    branches only. A slice merges when it builds sorry-free.
> 2. **No `native_decide`, no new axioms.** Every theorem must close over the
>    standard axioms only (`propext`, `Classical.choice`, `Quot.sound`).
>    Verify with `#print axioms` in a scratch file before committing —
>    this is the receipt; record it in the commit message.
> 3. **Never import an external `PASS` as an axiom** (TRUST-01). External
>    receipts (Python verifiers, rob) are evidence for *us*, never premises
>    for the kernel.
> 4. **Definitions are the trust surface.** The kernel checks proofs; nothing
>    checks that a definition matches the ingest spec except review. Every
>    definition carries a docstring citing its ingest source (`Math §x.y`,
>    ledger row `PA-xNN`). When two packages disagree, the wiki's resolution
>    (`wiki/discrepancies.md`) governs; note it in the docstring.
> 5. **Statement fidelity over proof convenience.** Do not weaken a statement
>    to make it provable without flagging it loudly. If a ledger row can only
>    be proved in a weaker form, that is a *finding* — surface it, don't bury
>    it.

Rule 2 now has two receipt forms **[engineering]**: the commit-message block
(every priority-0 commit; the house format is in §12.4) and, since 2026-08-17, a
committed file regenerated by `lake env lean <file>` and byte-diffed by CI
(`lean/trick1_metal_foundation_axioms_v1.txt`). PROOFS.md's text names only the
first form; the second is recorded in `lean/README.md`'s status note and here.

Rule 4 is the one that deserves emphasis. A mechanized proof transfers all the
risk to the statement: once the kernel accepts it, the only remaining way to be
wrong is to have proved something other than what the specification meant. That
is why every definition carries a citation to the ingest section it formalizes
(48 distinct `PA-` rows are cited in source **[bookkeeping]**; the two citation
gaps are in [lean-row-index](lean-row-index.md)), why
[discrepancies](discrepancies.md) governs when the packages disagree, and why
the source of truth is *ingest as reconciled by the wiki*
([lean/README.md](../lean/README.md) "Authority order").

### 4.2 `decide` versus `native_decide`: who computes

Both tactics discharge a decidable proposition by computing it. `decide`
reduces the proposition inside the Lean kernel — the small audited program the
whole edifice already rests on — so a `decide` proof adds no trusted component;
it *is* kernel evaluation, which is exactly what the trust boundary's second
bullet permits. `native_decide` compiles the proposition to machine code, runs
it, and asks the kernel to believe the result; that imports the Lean compiler,
the runtime, and the C toolchain into the trusted base and shows up as an extra
axiom under `#print axioms`. This library has none **[engineering, grep
2026-09-12]**.

PROOFS.md is therefore permissive rather than grudging:

> Kernel `decide` is a legitimate proof (it *is* kernel evaluation — allowed
> by the trust boundary, unlike `native_decide`). Use it freely for
> finite-arithmetic facts: cardinalities, census counts, witnesses, per-domino
> case sweeps.

Measured capacity: a 9 × 8 × 28 × 28 sweep (about 56,000 trick-key comparisons,
`swap23_transport_iff`) elaborates in seconds; permutation spaces
(`Equiv.Perm` enumeration) and 7⁷ function sweeps do not kernel-reduce in
reasonable time, so `countPreserving_iff` uses the specification's analytic
forcing argument instead **[engineering, PROOFS.md]**.

### 4.3 Where structure is required anyway

Permission to compute is not permission to stop thinking. The unique trick
winner is derived from key injectivity — a structural argument about shared
pips (PA-A10 → PA-A11) — with `decide` nowhere in the chain, because the spine
(rec Kernel §3 K3) demands the *reason*: "The formal proof should use
injectivity of nonzero trick keys, not case enumeration." The
agreement with an independent prose resolver (PA-A12) is a separate theorem, and
it is structural too: the key order is compared with the written rules tier by
tier, so the 737,100 cases are never enumerated. The constellation modules (§8) make the opposite choice one level
down and the page says so.

### 4.4 `decide +kernel` and the cost model

Plain `decide` evaluates the proposition in the *elaborator* (`Meta.whnf`), not
the kernel — orders of magnitude slower, gigantic terms, no sharing.
`decide +kernel` produces the same proof term with the same axioms, evaluated
where it should be. The measurements, from commit d190b264 and PROOFS.md
**[engineering]**:

| Obligation | Under plain `decide` | Under `decide +kernel` |
|---|---|---|
| `Witness.lean` whole (180 rollouts + 90 replay checks) | out-of-memory kill after 16 h | 33 s |
| Full priority-0 library, incremental | — | 47 s |
| Four rollout anchors inside `refine ⟨by decide, …⟩` | a two-day hang at line 144 | seconds, once stated as top-level lemmas assembled with `exact ⟨…⟩` |
| 8-component replay fingerprint `DecidableEq` | "failed to synthesize" at the default instance-size cap of 128 | `set_option synthInstance.maxSize 2000 in` |

The rule that follows: use `decide +kernel` for anything that evaluates game
machinery. Read it as a rule for new work rather than a description of the
library — 35 `decide +kernel` uses are in `Witness.lean`, and since 2026-12-27
`LeadWitness.lean`, `CapacityProfiles.lean` and `HolderEdge.lean` have more **[bookkeeping,
grep 2026-09-12]**; `Transport.lean`, the constellation modules and the trick-1
modules use plain `decide` for their finite sweeps.

Two further idioms the witness forced **[engineering]**: no `ℚ` inside `decide`
(`Rat` normalisation runs a well-founded `Nat.gcd` that does not kernel-reduce
— compute integer moments by `decide`, lift to exact rationals analytically),
and amortise repeated kernel evaluation through verified tables (`decide` each
expensive column once into a literal table, then every downstream sum is
cheap). About twenty such idioms are in PROOFS.md; §12.5 lists the headline
ones. Most exist because their absence produced a multi-hour failure once.

### 4.5 Statement fidelity, with two worked examples

Rule 5 says a weakened or corrected statement is a finding to report. The
library has two:

**The `hd_allowed` finding (PA-C07, `Cells.lean`) [kernel].** The completeness
half of the losslessness induction — every member of the derived cell fiber is
realized by a rule-compatible deal — needs a fact the prose leaves implicit: a
hidden seat's publicly played tile must respect that seat's previously recorded
voids. The docstring of `exists_deal_of_isWorld` (`Cells.lean:688–697`) says
so, and the proof derives it at line 884 (`have hd_allowed : d ∈ v.allowed …`)
from true-trajectory void soundness (`Coheres.voids_sound`) rather than
assuming it. The theorem is proved in full; the finding is about what the prose
proof silently used.

**The x:011 correction (constellation thread) [exchange provenance].**
Dispatch 011 asked for key injectivity as the unique-winner theorem's
statement. Pro's response — an honest refusal to fabricate a compilation claim
— caught the specification error: tier-zero trick keys tie by design, so the
theorem is unique *winner*, not key injectivity. The correction was accepted
and the staged build that followed (013, 015) proved `unique_winner` in that
form (`exchange/README.md` row 011). A mechanization attempt catching a
dispatch's mis-statement is the same phenomenon as `hd_allowed` from the other
side.

---

## 5. The spine as proved (K0–K15)

The rec Kernel §3 dependency spine, walked layer by layer with the headline
theorem's exact statement and location. Everything in the "Proved" column is
**[kernel]**; row IDs are the v0.7 ledger's; the "Not in the kernel" column
names what the layer leaves external or open. The full row-by-row map is
[lean-row-index](lean-row-index.md).

### K0–K1 Finite universe and count (`Basic.lean`, PA-A01–A04)

```lean
theorem card_domino : Fintype.card Domino = 28                         -- Basic.lean:60
theorem total_countPoints : ∑ d : Domino, countPoints d = 35           -- Basic.lean:77
theorem card_incidence : ∀ p : Pip, (incidence p).card = 7             -- Basic.lean:106
theorem incidence_inter : ∀ p q : Pip, p ≠ q → …  -- σ_p ∩ σ_q = {p:q}  -- Basic.lean:118
```

`Domino` is the canonical `(high, low)` pair with `low ≤ high`, exactly as
Handoff §3 recommends. Not in the kernel: nothing at this layer.

### K2–K3 Declaration mechanics and trick order (`Trick.lean`, `ProseRules.lean`, PA-A05–A15)

```lean
theorem card_declaration : Fintype.card Declaration = 9                -- Trick.lean:38
theorem card_suit : Fintype.card Suit = 8                              -- Trick.lean:49
theorem tier_ledSuit_pos (δ : Declaration) (d : Domino) : …            -- Trick.lean:150  (PA-A09)
theorem eq_of_key_eq {δ : Declaration} {q : Suit} {d₁ d₂ : Domino}
    (h₁ : δ.tier q d₁ ≠ 0) (hk : δ.key q d₁ = δ.key q d₂) : d₁ = d₂    -- Trick.lean:234  (PA-A10)
theorem existsUnique_winner (δ : Declaration) (plays : Fin 4 → Domino)
    (hinj : Function.Injective plays) :
    ∃! i : Fin 4, ∀ j : Fin 4,
      δ.key (δ.ledSuit (plays 0)) (plays j)
        ≤ δ.key (δ.ledSuit (plays 0)) (plays i)                        -- Trick.lean:319  (PA-A11)
```

The winner theorem needs only distinctness and a designated lead — legality of
the three follower plays is not assumed. `beats_exact` (:277, PA-A13),
`threat_removal_mono` (:295, PA-A14) and the no-trump lead-threat
incompleteness witness `lead_threat_incomplete` (:304, PA-A15: `0:0` and `1:1`
have empty when-led threat sets yet different follow behaviour) close the
layer.

**[kernel, PA-A12]** `ProseRules.lean` writes the trick rules of v0.7
`10_RULES.md` (§§5–7) from the two ends of a domino, with no called set, suit, rank,
tier or key. `Prose.Wins` is R-WIN-01/02: the highest trump, or with no trump the
highest domino that follows. A play wins by these rules exactly when its trick key is
strictly above the others (`wins_iff_key_lt`), so the rules name one winner
(`existsUnique_wins`) and `PlayState.trickWinner`, the function `step` uses, returns
that seat (`trickWinner_eq_iff`); the points agree (`trickPoints_eq`). This holds for
every declaration, leader and ordered trick of four distinct dominoes. The external
receipts fix one order of the followers, 737,100 cases (`card_cases`); the theorem
covers all six, 4,422,600 tricks. What stays outside the kernel is the reading of the
English rules into `Prose`; three examples in the file check it on named tricks.

### K4 Transports (`Transport.lean`, PA-A16–A17)

```lean
theorem countPreserving_iff (σ : Equiv.Perm Pip) :
    CountPreserving σ ↔ σ = 1 ∨ σ = Equiv.swap 2 3                     -- Transport.lean:95
theorem swap23_transport_iff : ∀ δ : Declaration,
    (∀ (q : Suit) (d e : Domino),
      (δ.mapPips swap23).Beats (q.mapPips swap23)
          (d.mapPips swap23) (e.mapPips swap23) ↔ δ.Beats q d e)
      ↔ (δ = .pip 2 ∨ δ = .pip 3)                                      -- Transport.lean:201
```

The first is proved by the specification's forcing argument (`5:5` forces
`σ(5) = 5`; `6:4` forces `{σ(6), σ(4)} = {6, 4}`; …), not by sweeping 5,040
permutations; the second is a 9 × 8 × 28 × 28 kernel `decide`. The docstring
caveat travels with it: PA-A17 preserves the game-semantic order reduct, not
numeric rank labels. K4's three unscored mechanics classes are
`nonempty_ruleIso_iff` in `PipTransport.lean` (under K11). The slot gauge PA-F01 and the seat gauges PA-F02–F04 are under K15.

### K5 Objective contracted hand (`Auction.lean`, `Deal.lean`, `Play.lean`, `EarlySettlement.lean`, PA-B01–B03, B05–B14)

```lean
theorem mark_le_ceiling {cfg : AuctionConfig} {a : AuctionState}
    (h : LegalAuction cfg a) {m : ℕ} (hm : Bid.mark m ∈ a.bids) :
    m ≤ min cfg.maxMarkBid 5                                           -- Auction.lean:207  (PA-B03)
theorem mark_five_reachable {cfg : AuctionConfig} (hcap : 5 ≤ cfg.maxMarkBid) :
    ∃ a : AuctionState, LegalAuction cfg a ∧ Bid.mark 5 ∈ a.bids      -- Auction.lean:216  (PA-B03)
structure Deal where …  -- four labelled 7-tile pairwise-disjoint hands  -- Deal.lean:23    (PA-B05 define)
theorem inv_step {X : PlayState} (hX : X.Inv) {d : Domino}
    (hd : d ∈ X.legalSet) : (X.step d).Inv                             -- Play.lean:359    (PA-B09)
theorem gamma_init (ω : Deal) (K : Contract) : (init ω K).gamma = 28   -- Play.lean:526    (PA-B10)
theorem terminal_scores {X : PlayState} (hX : X.Inv) (hT : X.Terminal) :
    X.tricksDone = 7 ∧ X.score 0 + X.score 1 = 42                      -- Play.lean:559    (PA-B10)
```

`tricksDone` and `scoredTiles` are functions of the state, never fields — the
kernel-side form of the derived-views discipline (TYPE-02).

**[kernel]** PA-B05 in `DealCount.lean`: `Deal.card_deal` counts 472,518,347,558,400
deals. `Deal.card_with_hand` counts 399,072,960 deals for any given seat and
seven-tile hand. Both follow by choosing seven tiles per remaining seat.

**[kernel]** PA-B04 in `AuctionCount.lean`: from any shaker, the complete legal
auctions number 2380, 3060, 3196, 3213, 3214, 3214, 3214 for caps 1 to 7
(`card_complete_table`). `card_complete` gives the count at every cap:

`C(16,4) + Σ_{i=0..3} C(12+i, i) · Σ_{f=1,2} Σ_{j ≤ 3−i, f+j ≤ cap} C(3−i, j)`.

The first term counts auctions with no mark bid. Then `i` seats act before the
first mark bid `M(f)`, and `j` seats after it raise by one. Caps with the same
`min(cap, 5)` have the same legal auctions (`legalAuction_congr_cap`), so from
cap 5 up the count is 3214. The all-pass history is counted; the auctions that
make a contract are one fewer (`card_contract`). The counted set is
`LegalAuction` with `Complete`; the enumeration used in the proof is shown equal
to it (`mem_histories`).

**[kernel]** PA-B11–B13 in `Play.lean` use bounded legal lists for finiteness,
`replay_grade` for acyclicity and `physical_congruence` for equal legal
continuations from equal endpoints. `settlement_unique` fixes the award.
`sweep_iff` counts trick winners independently of the points banked.

**[kernel, PA-B14]** `EarlySettlement.lean`. `Contract.fixed` reads the two tests of
Math §12.9 off the banked points. When it answers, every legal end of the hand has that
settlement (`settlement_of_fixed`), so the same marks and match end (`marks_of_fixed`).
When it does not, the points still out can be split either way (`fixed_eq_none_iff`);
the hands themselves may decide the contract earlier. `stoppedVal` is the hand that ends
and pays there. For a utility of the settlement it has the value of the full hand, for
every policy, field and belief on compatible deals (`stoppedVal_eq`,
`isGreatest_stoppedVal`). Later hands are covered when their value is a function of the
new marks and the next shaker (`match_value_of_fixed`), which is the reset assumption of
Math §12.9. It is not full-play equality: at the 90-world endpoint `P(41)` is set, two
legal ends give the bidders 40 or 18 points (`early_settlement_not_full_play`), and the
leads still differ in expected points (`points_survive_settlement`).

### K6 Information and remainder (`Cells.lean`, `Information.lean`, PA-C01–C04, F05)

`PubState` (the public record: played-by-seat, voids, declaration),
`ViewerCtx` with derived `pool`, `allowed`, `capacity`, `IsWorld`, `Compatible`
and `remainder` are the definitions (PA-C01–C04); and

```lean
theorem mech_not_injective :
    ∃ I₁ I₂ : DealLocalInfo, I₁ ≠ I₂ ∧ I₁.mech = I₂.mech               -- Information.lean:47  (PA-F05)
```

is Math §6.6's witness: two perfect-recall records differing only in which
losing seat opened `P(30)` have identical mechanical projections.

### K7 Generic capacitated cell kernel (`Reduction.lean`, `NormalForm.lean`, `HolderEdge.lean`, `AlternatingGraph.lean`, `CapacityCount.lean`, `CapacitySampler.lean`, PA-C08, C11, C12, C13–C15, D07)

```lean
theorem red_red (C : CellSys H α) : C.red.red = C.red                  -- Reduction.lean:90
theorem fiber_eq_iff_red_eq {C Q : CellSys H α} (hpool : C.pool = Q.pool)
    (hcap : C.cap = Q.cap) :
    (∀ A, C.IsWorld A ↔ Q.IsWorld A) ↔ C.red = Q.red                   -- Reduction.lean:112
theorem exists_partition_of_hall (W : Finset α) (r : H → ℕ) …          -- NormalForm.lean:383
theorem feasible_iff_hall (C : CellSys H α) : C.Feasible ↔ C.Hall      -- HolderEdge.lean:45
theorem mem_marginal_iff_force_feasible (hd : d ∈ C.pool) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ C.allowed s ∧ 0 < C.cap s ∧ (C.force d s).Feasible         -- HolderEdge.lean:140
theorem mem_marginal_iff_sameComponent (hM : C.IsWorld M) (d : α) (s : H) :
    d ∈ C.marginal s
      ↔ d ∈ M s ∨ d ∈ C.allowed s ∧ C.SameComponent M (.inr d) (.inl s) -- AlternatingGraph.lean:206
```

Formalized generically over a holder type `H` and tile type `α` first, then
specialized: `isWorld_iff_cellSys` (`Reduction.lean:152`) instantiates the
game's cells. The capacitated Hall lemma is by slot expansion into mathlib's
Hall theorem, exactly the route rec Kernel §3 K7 allows.

`HolderEdge.lean` (2026-12-27) says which holder edges are real **[kernel]**. A
system has a world iff it passes the Hall test (PA-C08; Math §7.7 states no
max-flow form, and none is defined). `C.force d s` is the forced successor
`C^{d→s}`: tile `d` gone, the quota of `s` one lower. Tile `d` lies at `s` in some
world iff the edge is allowed, `s` has room, and the forced successor is
feasible, that is, passes one Hall test (PA-C14). `allowed_not_marginal`
(PA-C13) is Math §7.9's two-tile system: its only world leaves an allowed edge
unused. With `marginal_mono` and `eq_red_iff_least` (the reduction is monotone,
and is the only least system with its fiber) all seven clauses of the §7.9
theorem are proved, which completes PA-C15. For the game's own cells:
`ViewerCtx.exists_world_iff_hall` and `exists_world_mem_iff`.

**[kernel, PA-D07]** `AlternatingGraph.lean` replaces those Hall tests by one
graph pass. Given any world `M`, `Arc` runs from a seat to each tile it holds in
`M` and from a pool tile to each other seat allowed to hold it. An unused allowed
edge is marginal iff the seat reaches the tile, iff the two share a strongly
connected component. No possible holder is lost (`IsWorld.reaches`): the seats
reachable from `s` have the same total quota in both worlds, and every tile they
hold in `M` is held by one of them in the other world too, so the two sets of
tiles are equal. No impossible holder is kept (`Reaches.mem_marginal`): if the
forced successor failed the Hall test, some set of seats without `s` would be
allowed only the tiles it holds in `M`, `d` among them, and no arc enters that
set. Math §7.10 decomposes into cycles instead. The marginal sets do not mention
`M`, so every witness gives the same answer. `exists_world_mem_iff_sameComponent`
is the form for the game's cells. No component algorithm is defined or verified,
and nothing here is about rob's Rust compiler.

**[kernel, PA-C11]** In `CapacityCount.lean`, `CellSys.card_step` partitions the
worlds by the holder of any pool tile. Removing that tile gives a bijection
with the corresponding forced successor. `count_eq_card` proves that for any
duplicate-free listing of the pool, the residual-capacity recurrence counts
exactly the assignments satisfying `IsWorld`. An empty pool contributes one
iff every quota is zero. `Witness.endpoint_count` computes 90 in the kernel
from the cells after five tricks in Math §10.4.

**[kernel, PA-C12]** In `CapacitySampler.lean`, `holder` normalizes the
continuation counts over eligible seats. `telescope` cancels each positive
successor count along a world’s path. `pathMass_eq` gives zero outside the
fiber and reciprocal cardinality inside, so `sampler_order` identifies the
same rational law for every ordering. `Witness.endpoint_mass` gives 1/90
per world. All 15 PA-C rows are now proved.

### K8 Straight cell losslessness (`Cells.lean`, PA-C05–C07, C09, C10)

```lean
/-- PA-C07 (exact Straight 42 cell support, Math §7.5): for every legal
public play prefix, the derived cell fiber equals the remainder image of
the rule-compatible complete deals — **the losslessness theorem**. -/
theorem losslessness (ω : Deal) (K : Contract) (v : ViewerCtx)
    (hv : ω.hands v.viewer = v.hand0) {ds : List Domino}
    (hds : (PlayState.init ω K).LegalFrom ds) (A : Seat → Finset Domino) :
    v.IsWorld (PubState.replay K ds) A ↔
      ∃ ω' : Deal, v.Compatible K ds ω' ∧ v.remainder K ds ω' = A       -- Cells.lean:1022
theorem remainder_injective (v : ViewerCtx) (K : Contract)
    (ds : List Domino) {ω₁ ω₂ : Deal} (h₁ : v.Compatible K ds ω₁)
    (h₂ : v.Compatible K ds ω₂)
    (h : v.remainder K ds ω₁ = v.remainder K ds ω₂) : ω₁ = ω₂          -- Cells.lean:1037  (PA-C09)
```

Soundness comes directly from the coherence invariant; completeness is
`exists_deal_of_isWorld` (`Cells.lean:698`), the specification's four-case
induction — viewer action, hidden lead, hidden successful follow, hidden slough
— carrying the `hd_allowed` finding of §4.5. With `remainder_injective` the
remainder map is a bijection between compatible deals and the fiber.
`voids_mono` (`Cells.lean:244`) is the upper-bound-only observation update
(PA-C06). This layer is the keystone of [support-fiber](support-fiber.md)
(CELL-05/07 at corpus tier). `Cells.lean` is 1,098 lines and 37 theorems.

### K9 Marginal support and the normal form (`NormalForm.lean`, `StrictHall.lean`, PA-D01–D06, D08)

```lean
theorem active_trichotomy {C : CellSys H α} (hH : Fintype.card H = 3)
    (hC : C.Feasible) :
    C.active.card = 0 ∨ C.active.card = 2 ∨ C.active.card = 3          -- NormalForm.lean:349   (PA-D01)
theorem decode_compile {C : CellSys H α} (hH : Fintype.card H = 3)
    (hC : C.Feasible) : C.compile.decode = C.red                        -- NormalForm.lean:1126  (PA-D03/D04)
theorem compile_decode {N : SupportNF H α} (hwf : N.WellFormed) :
    N.decode.compile = N                                                -- NormalForm.lean:1251  (PA-D04)
theorem fiber_eq_iff_totalNF_eq (hH : Fintype.card H = 3)
    {C Q : CellSys H α} :
    (∀ A, C.IsWorld A ↔ Q.IsWorld A) ↔ C.totalNF = Q.totalNF           -- NormalForm.lean:1423  (PA-D05)
theorem existsUnique_totalNF_factor (hH : Fintype.card H = 3)
    {ι R : Type*} (cells : ι → CellSys H α) (E : ι → R)
    (D : R → Set (H → Finset α))
    (hD : ∀ i, D (E i) = {A | (cells i).IsWorld A}) :
    ∃! γ : Set.range E → Option (SupportNF H α),
      ∀ i, γ ⟨E i, i, rfl⟩ = (cells i).totalNF                          -- NormalForm.lean:1496  (PA-D06)
```

With `strict_singleton_hall` (:241, the §7.11 strict inequality),
`feasible_decode` (:849) and `decode_marginal` (:912). No solver is imported
anywhere: feasibility flows from the linear ternary validator through Hall.
PA-D06 (2026-12-27) says that any representation `E` from which the fiber can be
decoded determines the normal form, on any domain of systems; `ncard_totalNF_le`
adds that on a finite domain the normal form takes one value per fiber and no
exact representation takes fewer.
The longest module: 1,528 lines, 60 theorems. The marginal sets it compiles from can be read off one world
(PA-D07, under K7).

**[kernel, PA-D08]** `StrictHall.lean` proves Math §7.11. With at most three
active seats, every nonempty proper set of them can hold at least one more
ambiguous tile than its quotas ask (`strict_hall`, :85 for cells, :188 for the
payload). The proof is `tight_separates` (:62): when a set is exactly filled,
no tile it can hold can lie outside it. `twoPairs_tight` (:146) shows that four
seats are too many. Removing one stored exclusion `ε(d) = s` keeps the
payload well formed and adds a world with `d` at `s` (`exists_new_world_of_excl`,
:254). For a ternary payload meeting the common conditions, the three
comparisons hold iff it has a world and every edge it states is real
(`ternary_validator`, :282), and `WellFormed` accepts exactly the compiled forms of
feasible systems (`wellFormed_iff_exists_compile`, :343).

The 81-bit census is in the kernel since 2026-12-28 (PA-D17, `SupportCensus.lean`).
Over every cell system on the 28 tiles with three hidden seats and capacities at
most seven, the total normal form takes exactly `1,830,967,207,309,611,271,596,161`
values (`support_census`), and the systems present as many distinct sets of hidden
deals (`fiber_census`), `Empty` included. The determinate, binary and ternary
counts are separate theorems. A code of `b` bits exists iff `b ≥ 81`
(`fixedWidth_support_code`).

The proof does not list ternary signatures. Fix the residual vector `r` and an
ambiguous pool `W` of size `r₁ + r₂ + r₃`. A well-formed form is then two
independent choices of the same kind, three disjoint sets of bounded size: the
exclusion fibers inside `W`, and the certain sets outside it (`wellFormed_iff`).
So one formula covers every branch, for any tile type and capacity bound
(`ncard_native`), and the kernel adds 512 terms in about 10 s. **[corpus]**,
**[exchange]** x:005 and **[rob]** `r_nf_census_81` give the same four integers.

### K10 Dynamic support, K12 folded kernel, K13 seat-frame gauges, K14 future-equivalence minimum

rec-only layers. **No kernel coverage.** The matching-minor calculus, the
63-edge budget, the reduced viewer kernel `K = (δ, H_m, N, τ, α_U)`, the D₄
frame gauges and the Myhill–Nerode quotient are corpus-tier (rec) and, for
OPEN-01, exchange-tier (x:003) only — see [support-dynamics](support-dynamics.md),
[reduced-viewer-kernel](reduced-viewer-kernel.md).

### K11 Symbolic reachability (`Reachability.lean`, PA-D09–D10; `LeadWitness.lean`, PA-D13, D14, D16; `CapacityProfiles.lean`, PA-D12; `ReachableSupport.lean`, PA-D11; `ReachabilityWitness.lean`, PA-D15; `SupportCeiling.lean` and `SupportInterval.lean`, PA-D18; `TrickHistory.lean`, `OpeningSupports.lean`, `DoubleBooked.lean`, `SecondLead.lean`, `SecondTrick.lean`, `SecondCounts.lean`, `HandCounts.lean` and `UnwonTrick.lean`, OPEN-12; `PipTransport.lean`, x:004)

```lean
def Reachable (K : Contract) (v : ViewerCtx) (P : PubState) : Prop :=
  ∃ (ω : Deal) (ds : List Domino),
    ω.hands v.viewer = v.hand0
      ∧ (PlayState.init ω K).LegalFrom ds
      ∧ PubState.replay K ds = P                                       -- Reachability.lean:23
def CertifiedState (K : Contract) (v : ViewerCtx) : Type :=
  { P : PubState // Reachable K v P }                                  -- Reachability.lean:33
theorem CertifiedState.ext … (h : c₁.val = c₂.val) : c₁ = c₂            -- proof irrelevance surfaced as subtype extensionality
```

Reachability is a proposition; equality, hashing and serialization factor
through the projection alone. This is the kernel counterpart of rob's INV-3 and
the wiki's D3 ruling (necessary outer profile, never certificate — the Lean
identifier `CertifiedState` is Handoff §5's own name and is quoted as such).

`LeadWitness.lean` (2026-12-27) proves what a void needs, and that being feasible
is not being reachable:

```lean
theorem Declaration.leadFiber_sizes : ∀ δ,                              -- PA-D13; with card_leadContexts : … = 7
    δ.leadContexts.val.map (fun q => (δ.leadFiber q).card) = {1, 2, 3, 4, 5, 6, 7}
theorem Reachable.exists_lead_outside_pool (hP : Reachable K v P)       -- PA-D14
    (hq : q ∈ P.voids s) : (P.declaration.leadFiber q \ v.pool P).Nonempty
theorem BlankVoid.not_reachable (hP : Reachable K v P)                  -- PA-D16; with feasible, red_support
    (hs : s ≠ v.viewer) : ¬ ∀ A, v.IsWorld P A ↔ (support v.viewer s).IsWorld A
```

PA-D14 follows from the public record alone: a void is written down only when a
tile fails to follow a lead, and that lead is already on the table. PA-D16 covers
every contract, viewer, hand and legal prefix, and any hidden seat as the one
without blanks. Its proof is shorter than the corpus's and does not enumerate the
450 static generators. The support forbids `0:0` to one seat but still allows
that seat every non-blank of the pool. Under each declaration, a context that contains `0:0` and can be
led from outside the pool also contains a non-blank of the pool. So by PA-D14 no
record can forbid `0:0` alone, and the deal that hands `0:0` to that seat fits the
record though not the support.

`CapacityProfiles.lean` (2026-12-27) settles the hand sizes:

```lean
theorem Reachable.exists_capacity_level (hP : Reachable K v P) :        -- PA-D12, the invariant
    ∃ h ≤ 7, ∀ s, capacity P s + (if (s - P.leader).val < P.trick.length then 1 else 0) = h
theorem mem_capacityProfiles :                                          -- PA-D12, the characterization
    k ∈ capacityProfiles m ↔ (∀ i, k i ≤ 7) ∧ ∀ i j, k i ≤ k j + 1
theorem ncard_capacityProfiles (m : Seat) : (capacityProfiles m).ncard = 50
```

`capacityProfiles m` is the set of hidden-capacity triples that occur for viewer
`m` in some reachable state. One line of 28 plays shows them all. The leader
holds the doubles under no-trump, and the seat `i` places after the leader holds the tiles
`{j, j + i}` mod 7 and plays that one to trick `j`. Everybody can follow every
time and the leader wins every trick; the kernel checks the line legal for each
leader. Its prefixes over the four leaders cover all 50 triples for each viewer.

`ReachableSupport.lean` (2026-12-27) defines the set itself and shows what
restricting to it does and does not do:

```lean
def reachableSupports (m : Seat) : Set (SupportNF (Fin 3) Domino) :=
  Set.range (LegalView.code (m := m))
theorem LegalView.code_eq_iff (h : LegalView m) (h' : LegalView m') :   -- PA-D11, nothing merges
    h.code = h'.code ↔ h.fiber = h'.fiber
theorem LegalView.existsUnique_factor (E : LegalView m → R)             -- PA-D11, restricted minimality
    (D : R → Set (Fin 3 → Finset Domino)) (hD : ∀ h, D (E h) = h.fiber) :
    ∃! γ : Set.range E → SupportNF (Fin 3) Domino, ∀ h, γ ⟨E h, h, rfl⟩ = h.code
theorem reachableSupports_ssubset (m : Seat) :                          -- something is deleted (with PA-D16)
    reachableSupports m ⊂ {N | N.WellFormed}
theorem reachableSupports_eq (m m' : Seat) :                            -- PA-D11, viewer gauge
    reachableSupports m = reachableSupports m'
```

A `LegalView m` is a contract, the hand dealt to viewer `m`, and a prefix that is
legal from some deal with that hand. Its code is the normal form of the three
hidden seats' cells, the seats named by their offset clockwise from the viewer.
Every such code is well formed, so the `Empty` tag never occurs. The gauge theorem
replays the same tiles at a table turned by `r` seats and finds the same cells
(`LegalView.exists_turn`); scores are not turned, because no support depends on
them. `Reachable` lets the contract carry any bid, so `exists_legal_auction` shows
that this adds nothing: each reachable support already occurs under a bid of 30
that wins a legal auction.

`ReachabilityWitness.lean` (2026-12-27) checks a single claim of reachability:

```lean
def SupportWitness.accepts (w : SupportWitness m) : Bool :=
  decide ((PlayState.init w.deal w.contract).LegalFrom w.plays)
    && decide (CellSys.Presents w.claimed w.cells)
theorem SupportWitness.accepts_iff (w : SupportWitness m) :             -- PA-D15, what it checks
    w.accepts = true ↔ (PlayState.init w.deal w.contract).LegalFrom w.plays
      ∧ w.cells.compile = w.claimed
theorem mem_reachableSupports_iff_accepts :                             -- PA-D15, sound and complete
    N ∈ reachableSupports m ↔ ∃ w : SupportWitness m, w.claimed = N ∧ w.accepts = true
theorem mem_reachableSupports_iff_search :                              -- PA-D15, finite search
    N ∈ reachableSupports m ↔ ∃ (b : Seat) (δ : Declaration) (ω : Deal),
      ∃ ds ∈ (PlayState.init ω (contract30 b δ)).legalLines 28,
        SupportWitness.accepts (m := m) ⟨contract30 b δ, ω, ds, N⟩ = true
```

The checker runs in well under a second. It does not compile the normal form,
which by definition lists worlds; it asks whether the claimed form is well formed
and decodes to the reduced cells, with the marginals from the Hall test of PA-C14.
The plays carry tiles only, since the play machine names each actor. In
`DoublesLead.called_accepts` the kernel runs it on one example: seat 0 leads a
double with doubles as trumps, nobody follows, and seat 1 knows the leader's whole
hand. A claim that forgets the voids is refused, and so is a line that starts with
another seat's tile. `decidableMemReachableSupports` makes membership decidable by
the finite search. It compiles as a program, but no machine will finish it.

The 26–46-bit interval (PA-D18) is two modules, both of 2026-12-28.

```lean
theorem Reachable.exists_outerProfile (hP : Reachable K v P) :           -- REACH-06 (necessity), 07
    ∃ p : OuterProfile, p.Admissible ∧ p.cells = v.hiddenSys P ∧ p.1 = P.declaration
theorem card_outerProfiles : outerProfiles.card = 64123542674901         -- REACH-11
theorem le_ncard_reachableSupports (m : Seat) :                          -- REACH-12
    44352165 ≤ (reachableSupports m).ncard
theorem clog_ncard_reachableSupports (m : Seat) :                        -- REACH-13
    26 ≤ Nat.clog 2 (reachableSupports m).ncard
      ∧ Nat.clog 2 (reachableSupports m).ncard ≤ 46
```

`SupportCeiling.lean`: a profile is a declaration, three capacities, a pool, and
the seats void in each context. Replay shows that a completed trick adds at most
one void context, and the current trick at most one more, held only by its
followers. The count is exact and lists nothing: choosing a pool is choosing a
part of each lead fiber, so the generating function is a product of eight
factors. The kernel evaluates it at `x = 2^40`, `y = x^32` and reads the
coefficients off as digits. The ceilings of REACH-11A are separate theorems about
reachable supports.

`SupportInterval.lean`: capacities and pool can be read off a support code, so it
is enough to realize pairs. While every hidden seat holds six or seven tiles,
every pool of the right size occurs. The `n ≤ 3` tiles played by hidden seats are
chosen among the `7 + n` outside the pool to be trumps together
(`exists_trumps`), so they are legal from every deal.

Beyond the ledger, OPEN-12 has five exact tests, the last for the whole hand, and two refuted candidates (2026-12-28).

```lean
theorem mem_reachableSupports_iff_firstTrick (h6 : ∀ i, 6 ≤ N.decode.cap i) :  -- REACH-22
    N ∈ reachableSupports m ↔ N.FirstTrick
theorem DoubleBooked.not_reachable (m : Seat) :                                -- REACH-23
    support.compile ∉ reachableSupports m
theorem mem_reachableSupports_iff_secondLead (hw : w ≠ 0)                      -- REACH-24
    (hk : N.decode.cap = leadCap w) : N ∈ reachableSupports m ↔ N.SecondLead w
theorem mem_reachableSupports_iff_secondTrick (hS : S.Nonempty)                -- REACH-27
    (hk : N.decode.cap = midCap S) : N ∈ reachableSupports m ↔ N.SecondTrick S
theorem mem_reachableSupports_iff_secondCounts (hS : S.Nonempty)               -- REACH-28
    (hk : N.decode.cap = midCap S) : N ∈ reachableSupports m ↔ N.SecondCounts S
theorem mem_reachableSupports_iff_handCounts :                                 -- REACH-29
    N ∈ reachableSupports m ↔ N.HandCounts
theorem LegalView.exists_distinctTricks (h : LegalView m) :                    -- REACH-25
    ∃ δ M T, DistinctTricks m h.cells.cap h.cells.pool δ M T
      ∧ h.cells = voidCells h.cells.cap h.cells.pool δ M
theorem Unwon.not_reachable (m : Seat) :                                       -- REACH-25
    support.compile ∉ reachableSupports m
theorem supportsUnder_pip (m : Seat) (t u : Pip) :                             -- x:004
    supportsUnder m (.pip u)
      = (fun N => N.map (Domino.permOfPips (pipTransport t u)))
          '' supportsUnder m (.pip t)
```

`TrickHistory.lean` recovers what the public record forgets: a list of completed
tricks in which every play and every void is seen, with no tile twice. If no hidden
seat has played twice, one trick explains all their voids, which gives necessity in
`OpeningSupports.lean`. For sufficiency a finite check names a leader who leaves at
most one other hidden seat to follow; one lemma (`play_one`) then shows that a trick
in which each seat follows, or holds nothing to follow with, is legal and records
exactly the voids wanted. `DoubleBooked.lean` uses the same history the other way: the
two tricks behind its voids would both contain `6:4`.

`SecondLead.lean` also uses that the winner of a trick leads the next (`Linked`, in the
history). `exists_plays` picks the four tiles of a trick with a given lead and a given
winner; `compile_mem_of_lead` plays them and the winner's lead. `UnwonTrick.lean` picks,
for each void context, a trick of the history that shows it: different contexts were led
in different tricks, so the tiles are distinct. Its counterexample is refuted by the
`SecondLead` test.

`SecondTrick.lean` treats every set `S` of hidden seats that have played to the second
trick at once, and the viewer as a seat like the others. It adds the order of the voids
(`ordered`, in the history: a seat never plays a context after showing itself void in it).
`History.card_played` counts a seat's plays, so the capacities give the two tricks
(`exists_two_tricks`; at (5,5,5) the second may already be complete). For sufficiency
`exists_first_plays` picks the four tiles of the first trick from the nine or more seen
tiles that are not named, and `play_trick`, the general form of `play_one`, plays the
second after it, with any legal tile for a viewer who answers.

`SecondCounts.lean` removes the names (`secondTrick_iff_secondCounts`). Given the suits led
and who followed, each play is a place with a set of tiles that fit. `exists_covering_iff`
says when distinct tiles can fill all places and also include a given set `Q`: mathlib's
Hall theorem, applied after adding one place for every tile left over, which refuses `Q`.

`HandCounts.lean` does this for any number of tricks and has no hypothesis on capacities. A
level for each complete trick makes winning a condition on one tile at a time.
`History.exists_tricks` numbers the tricks of a history from the first, with their leaders;
for sufficiency an induction plays the complete tricks with `play_trick`. It uses
`exists_covering_iff` and nothing else from the second-trick tests.

`PipTransport.lean` shows that the seven pip trumps reach the same supports up to a
relabeling. A `RuleIso` relabels tiles and suits and keeps effective membership, the led
suit and every trick comparison. Any such map carries a legal view to a legal view with its
hidden cells relabeled (`RuleIso.exists_view`), by the step-by-step simulation that
`ReachableSupport.lean` uses for a turn of the table, and compiling to the normal form commutes with relabeling
(`CellSys.compile_map`). The 49 pip transports come from seven kernel checks, one from each
trump to trump `0`, by composition. Counts are not kept, so nothing here is about scores.

Not in the kernel: the exchange-tier narrowing of the interval and the exact
count REACH-21, both owned by [reachability](reachability.md), whose dissent
caveats travel with them.

### K15 Finite belief layer (`Belief.lean`, `Posterior.lean`, `Strategic.lean`, `BestResponse.lean`, `HandGauge.lean`, `SeatGauge.lean`, `StrategicIso.lean`, `Boundaries.lean`, `ThresholdReversal.lean`, `Witness.lean`, PA-E01–E12, F01–F04, F06, F07; `TwoWorldWitness.lean`, no row)

```lean
theorem physicalBelief_support_isWorld (prior : FinPMF Deal)
    (v : ViewerCtx) (π : Seat → PolicyKernel)
    (hπ : ∀ s v P d, 0 ≤ π s v P d) (K : Contract) (ds : List Domino)
    (hZ : 0 < ∑ ω', prior.mass ω' * bayesWeight v π K ds ω')
    {A : Seat → Finset Domino}
    (hA : A ∈ (physicalBelief prior v π hπ K ds hZ).support) :
    v.IsWorld (PubState.replay K ds) A                                  -- Belief.lean:274     (PA-E03)
theorem beliefVal_eq_exp_latentVal (P : BeliefProc S A O L) (σ : S → A)
    (n : ℕ) (s : S) (β : FinPMF L) :
    P.beliefVal σ n s β = β.exp (P.latentVal σ n s)                    -- Strategic.lean:153  (PA-E07)
theorem bestResponse_eq (P : BeliefProc S A O L)
    (Cls : Finset (S → A)) (hne : Cls.Nonempty) (n : ℕ) (s : S)
    (β : FinPMF L) :
    Cls.sup' hne (fun σ => β.exp (P.latentVal σ n s))
      = Cls.sup' hne (fun σ => P.beliefVal σ n s β)                     -- Strategic.lean:284  (PA-E07)
```

`FinPMF` is an exact rational finite PMF; `condition_mul` (:97) is the Bayes
chain rule; `likelihoodFrom_append` (:171) the history-likelihood product.
`physicalBelief_support_isWorld` is the precise kernel form of *support is not
belief* read from the other side: the posterior's support lies **inside** the
cell fiber, so the fiber bounds belief exactly without determining the weights.
`beliefVal_eq_exp_latentVal` is strategic sufficiency for a generic
finite-horizon viewer process with latent state: the belief-Bellman recursion
integrates the ground-truth latent value at every horizon, so every fixed
admissible strategy's value and any finite-class best response is a function
of `B = (c, e, β)`. The Straight-42 instantiation of the process is `handProc`
(below); its belief is a parameter, and no theorem yet feeds it `physicalBelief`.
The witness is §6.

**[kernel, PA-E04–E06]** `Posterior.lean` says what can move this posterior.
`physics_belief_uniform`: if every deal consistent with the viewer's hand has
equal prior mass, the rule-only posterior pushes forward to exactly
`1 / |fiber|` on each world. The `_latent` form asks this only of the deal
marginal, so inherited latent state is allowed. `physics_holder_marginal` and
`physics_belief_eq_sampler` give the holder ratios and the exactness of the
PA-C12 sampler. `posterior_exponential_tilt` writes the posterior as `u·e^g / Σ u·e^g`,
with `u` the rule-only posterior and `g` the log-likelihood in the extended
reals, so `log 0 = -∞` is literal. `PolicyKernel.Behavioral` is a policy
normalized over the legal set its actor can compute. `posterior_forced` shows
that a play forced in every compatible deal leaves the deal posterior
unchanged; `posterior_odds_forced` covers any two deals in which it was forced
when the observer is unsure about the rest.

**[kernel, PA-E08]** `BestResponse.lean`. `exists_bestResponse` (:81): in any
`BeliefProc` whose records each allow finitely many actions, one deterministic
policy is at least as good as every other. A policy is a function of the record,
so it cannot look at the hidden world. Only finitely many records are reachable,
hence finitely many values, hence a maximum. `randomized_le_bestResponse` (:106):
a private tape that picks a whole policy, independent of the latent state,
cannot beat it (the mixed form of Math §11.4; randomizing afresh at each record
is not stated separately). `handProc` (:277) is the contracted hand of Straight 42:
the record is the ordered public line, each step is one public play, and the
latent state is the deal with the field's state. `handProc_latentVal_congr`
(:307) ties it to the game: from a compatible deal only legal, completed hands
are ever paid. `exists_hand_bestResponse` (:357) is the theorem for that process,
from any public line, belief, field and utility of the completed hand.

**[kernel, PA-E09]** `scalar_factorization_iff` (:144): a scalar value is a function
of a coordinate iff it is constant on the fibers of the projection;
`bestVal_factorization_iff` says it of best-response values on strategic states.
`action_factorization_iff` is the action-value form, with the transport of legal
actions as data. `scalar_factorization_not_action` is the two-state example of
Math §10.3: the best value factors, the action values do not, and no action is
optimal in both states.

**[kernel, PA-F01]** `HandGauge.lean`. An encoding `χ` puts the seven dealt tiles
into slots, and `slotProc` is `handProc` with the viewer naming slots.
`slotVal_reencode` is `V(χ') = V(χ)`; `slotQ_reencode` is `Q_χ'(i) = Q_χ(ρ⁻¹ i)`,
where an action value is the best over policies that start with that action.
`slotVal_eq_handVal` and `slotQ_eq_handQ` identify both with the physical values
when the belief lives on deals compatible with the record.
`fixed_slot_not_invariant` is the caveat of Math §9.6: the rule "play slot `i`"
does not obey the gauge by itself.

**[kernel, PA-F02–F04]** `SeatGauge.lean`. `turn r` moves every seat `r` places, in
the auction, deal, contract, play state, public record, viewer, policies, belief and
utility. The four turns compose as `ℤ/4`, and each rule commutes with them: the legal
auctions and the winning bid, the legal lines of tiles, the atomic play with its scores,
the settlement, the cells and hidden worlds, and the posterior. `handVal_turn` and
`handQ_turn` conclude that the contracted hand keeps its value and every tile keeps its
action value. An odd turn exchanges the two team labels, so a utility with fixed labels
has to be turned too: team 0's points less team 1's changes sign (`margin_turn_odd`).

Bidder anchoring is the turn by `-b`. The anchored record has its bidder at zero and
keeps the distances of shaker and viewer (`anchor_spec`). Two records with a bidder have
one anchored record exactly when one is a turn of the other (`anchor_eq_iff`), so it
forgets the seat labels and nothing else. It is undefined exactly when the auction is
unfinished or passed out (`anchor_eq_none_iff`).

The reflection `s ↦ -s` mirrors the opening lead correctly and fails at the first reply,
in every deal and for every lead: the mirrored table waits for the wrong seat, and no
reply that is legal at the real table is legal there (`reflection_fails`).
`Seat.commutes_next_iff` adds that the four turns are the only seat maps that keep the
clockwise order. The counterclockwise variant of Math §12.7 is not formalized.

**[kernel, PA-F06]** `StrategicIso.lean`. `StrategicMap` lists the hypotheses of Math
§12.2 for two decision processes: records, legal actions, observations and latent states
correspond, and the kernel, record update, reward and utility are preserved. The kernel
is joint, so it holds the physics, the observations and the field together. Then the
posterior is carried along, and every continuation value (`optVal_eq`) and action value
(`optQ_eq`) at a strategic state `(s, β)` agrees. The record map may merge records. If it
does not, the best policies on records also earn the same (`bestVal_eq`, `actionVal_eq`).
`optVal` is the Bellman optimum; with perfect recall a policy on records attains it
(`bestVal_eq_optVal`), and the contracted hand has perfect recall.

PA-F01 and PA-F02 are instances (`slotMap`, `turnMap`). `pubMap` is a proper quotient: if
the field and the utility read only the reduced public record `PubState`, the value of
the hand is computed on that record (`handVal_eq_pub`, `handQ_eq_pub`), and the order of
past tricks is forgotten (`replay_merges` has two legal lines with one record). The
belief stays an argument: two lines with one record may support different beliefs.

**[kernel, PA-E11]** `Boundaries.lean`. In two compatible deals of the 90-world
endpoint the legal lead `4-1` is worth `-22` and `22`
(`lead_values_opposite`), so no function of the tile is its exact value
(`no_contextfree_value`). Adding the viewer's hand and the public play record
does not help, for worlds (`no_record_value`) or for beliefs, where the two
auctions of PA-E10 give `10/7` and `-52/5` (`no_record_expected_value`).

**[kernel, PA-F07]** `mergedInfo_strict`: in every deal, for every seat, a
controller that also sees the partner's hand separates deals that the seat
cannot. `merged_controller_gains` shows that this matters under the same shared
utility: at the 90-world endpoint, under the belief of auction A and lowest-ID
play after the lead, every legal lead rule on seat 3's record earns at most
`10/7`, and "lead `4-1` if the partner was dealt `4-4`, else `3-1`" earns `48/7`.
`redundant_observation` is the exception: an observation the belief already
fixes is worth nothing. The controller here changes only the lead, not
the partner's later plays.

**[kernel, PA-E12]** `ThresholdReversal.lean`. `lottery_reversal` is the example of
Math §11.3: 30 points for sure against 42 with chance 0.7. The spec does not
claim that those two are actions at one legal information state, so
`threshold_reversal` gives two that are. It is the 90-world endpoint again, after
the auction `P(30), P(31), pass, P(n)`:

| Lead | Expected points | Makes `P(32)` | Makes `P(35)` |
|---|---|---|---|
| `4-1` | 664/25 = 26.56 | 8/25 | **8/25** |
| `3-1` | 1897/75 ≈ 25.29 | **1/3** | 1/5 |

The belief, the worlds, the legal leads and the lowest-ID field are the same for
every `n`; only the threshold moves. `points_bidP` proves that the amount of the
bid does not change the play. `make_best_low` covers 32 to 34 and
`make_best_high` 35 to 39. The auction likelihood is a chosen model, as
in §6: seats 0 and 1 each bid with chance `2/3` holding `4-4`, else `1/3`, and
seat 2 always passes.

### 5.1 Which numbers are kernel-proved and which remain external

| Number | Where it is kernel-proved **[kernel]** | Still external |
|---|---|---|
| 28 dominoes; 35 count points; 7 tiles per incidence; 9 declarations; 8 led contexts | `Basic.lean`, `Trick.lean` | — |
| 28 plays, 7 tricks, 42 points | `Play.lean` `gamma_init`, `terminal_scores` | — |
| mark ceiling `min(cap, 5)`, attained at every cap | `Auction.lean`, `AuctionCount.lean` `mark_ceiling_reached` | — |
| auction history counts 2380…3214, for every cap | `AuctionCount.lean` `card_complete`, `card_complete_table` (PA-B04) | — |
| `{id, 2↔3}` count-preserving maps; transport exactly at δ ∈ {2, 3} | `Transport.lean` | — |
| 90 worlds; posterior weight sums 210 and 120; the four values and four make probabilities of §6 | `Witness.lean` | — |
| 2, the least number of worlds with an auction-induced reversal | `TwoWorldWitness.lean` `two_le_ncard_of_reversal`, `TwoWorld.two_world_witness` | the trick-6-lead witness at capacities `(2,2,2)` (rob) |
| 56,448 = 9·8·28·28 key comparisons | `ConstellationCore.positive_key_injective` (and `swap23_transport_iff`'s sweep) | — |
| suffix values −11 and 16 | `ConstellationSuffix.lean` examples | the C1 factorization theorem (x:009, exchange tier) |
| 399,072,960 = 21!/(7!·7!·7!) | `Trick1Foundation.openingDealCount_eq_multinomial` and `Deal.card_with_hand` (PA-B05) | — |
| 420 = lcm(1..7) divisibility; 2²¹¹ ≤ D < 2²¹²; 2²¹⁶ ≤ 42D < 2²¹⁷; opening-cell counts 7980, 1140, 2166, 3408, 5172, 7800, 11730 | `Trick1Foundation.lean` | the projector formulas that produce them in Rust (§7.1) |
| 79,800 slots; 5,109,296 and 2,359,424 arena bytes; 46 GradeMatching tasks; ≤ 10 matching vectors | `Trick1MetalFoundation.lean` | Rust/Lean and Metal/Rust correspondence (§7.2) |
| 737,100 unique-winner / prose-resolver cases; 4,422,600 ordered tricks | `ProseRules.lean` `card_cases`, `card_ordered_tricks`, `trickWinner_eq_iff` (PA-A12) | — (also corpus finite verification, rob `r_alg_unique_winner`, `r_alg_prose_agreement`) |
| 472,518,347,558,400 ordered deals | `Deal.card_deal` (PA-B05) | — |
| 50 hidden-capacity profiles | `CapacityProfiles.lean` `ncard_capacityProfiles` | — (also rob `r_nf_capacity_profiles`) |
| 81-bit census 1,830,967,207,309,611,271,596,161 | `SupportCensus.lean` `support_census`, `fiber_census` (PA-D17) | — (also corpus, x:005, rob `r_nf_census_81`) |
| 64,123,542,674,901 outer profiles; 7,124,838,074,989 a declaration; at most 839,220,930,919 a declaration and capacity profile | `SupportCeiling.lean` `card_outerProfiles`, `OuterCount.sum_card_block`, `OuterCount.card_block_le` (PA-D18) | — (also rob `r_out_profiles`) |
| 44,352,165 reachable supports at least; 26 to 46 bits | `SupportInterval.lean` `le_ncard_reachableSupports`, `clog_ncard_reachableSupports` (PA-D18) | the exchange-tier narrowing, the stratum count and the exact count: see [reachability](reachability.md) with its dissent |

---

## 6. The 90-world witness, internalized whole

`Witness.lean` (757 lines, 39 theorems; commit d190b264, 2026-08-02) is K15's
named theorem and PA-E10, and "internalized whole" means something specific:
not one number in it is imported. **[kernel throughout]**

**The scenario (Math §10.4, as defined in the file).** Contract `P(31)`
no-trump, bid by seat 3 (`theContract : Contract := ⟨3, BidKind.point, 31,
Declaration.notrump⟩`). A common public prefix of five tricks — twenty plays,
in play order:

```
6:3 6:1 6:4 6:0 | 0:0 2:2 5:0 2:0 | 4:3 4:2 4:0 5:4 | 1:1 3:0 3:3 2:1 | 1:0 6:6 5:2 5:1
```

The viewer (seat 3) holds `{4:1, 3:1}`; the unseen pool is
`{5:5, 4:4, 3:2, 6:5, 5:3, 6:2}`; at the endpoint the banked scores are 2 (team
0) and 18 (team 1), seat 3 to lead, no trick pending (the
`encodeState` tuple asserted by `replay_check`).

**What is proved, piece by piece.**

| Piece | Declaration | Statement |
|---|---|---|
| the fiber has 90 worlds | `card_worldPairs` (:99) | `worldPairs.card = 90` — 6!/(2!)³, seat 0's pair × seat 1's pair, seat 2 takes the rest |
| the fiber is exactly the cells | `isWorld_iff` (:590) | `v.IsWorld Pend A ↔ (A 0, A 1) ∈ worldPairs ∧ A 2 = poolW \ (A 0 ∪ A 1) ∧ A 3 = ∅` — the endpoint cells are computed from the public record by kernel evaluation, not asserted |
| every world is rule-realized | `replay_check` (:692), `deal_props`, `rule_fiber` (:708) | each of the 90 complete deals is a genuine `Deal` and legally replays the twenty plays to the common endpoint — 90 kernel replays |
| two legal histories, one endpoint | `auction_histories` (:506) | `histA = [pass, P30, pass, P31]` and `histB = [P30, pass, pass, P31]` are both `LegalAuction` from shaker seat 3, `histA ≠ histB`, both result in `some (3, .point 31)` |
| same full support | `same_full_support` (:233) | `∀ i : Fin 90, 0 < μA.mass i ∧ 0 < μB.mass i` — the posteriors `μA`, `μB` are exact-rational Bayes conditionings (PA-E02) of the uniform fiber prior by the auction likelihoods (`lA ∈ {1/9, 4/9, 2/9}`, `lB ∈ {2/3, 1/3}`, keyed on where `4:4` sits); integer weight sums 210 and 120 |
| the value columns | `Q31_table`, `Q41_table`, `anchor_values` (:147) | `Q w d` = the signed differential `(score 1 − 18) − (score 0 − 2)` after a 7-ply rollout of the committed `PlayState.step` under the lowest-ID field policy — 180 deterministic kernel rollouts; the two displayed worlds give `Q = 10, −22` and `−22, 22` |
| the expectations | `expected_differentials` (:400) | `μA`: `Q(3:1) = −160/21`, `Q(4:1) = 10/7`; `μB`: `Q(3:1) = −217/30`, `Q(4:1) = −52/5` |
| the contract lens | `make_probabilities` (:438) | make ⇔ `Q ≥ 4`; `μA`: `1/3`, `16/35`; `μB`: `1/3`, `1/5` |
| the reversal | `posterior_action_reversal` (:477) | under `μA` the `4:1` lead is strictly better on both lenses; under `μB` the `3:1` lead is |
| the named theorem | `ninety_world_witness` (:728) | the seven-way conjunction: distinct legal histories with equal auction result ∧ fiber = the 90 worlds ∧ `card = 90` ∧ every world rule-realized ∧ identical full support ∧ both reversals |

**What it establishes.** Two legal histories with the same mechanical
endpoint, the same 90-world fiber and the same posterior support have opposite
optimal leads; mechanical state alone is not an exact strategic state. The
mathematics is owned by [belief-vs-support](belief-vs-support.md); at corpus
tier it is a finite verification, and since 2026-08-02 it is also a kernel
theorem. The remaining two §10.4 lenses are positive affine transforms of the
two proved and are not separately stated.

**What it does not establish.** The values `Q` are those of one named field
policy (lowest-ID); the theorem is about that field, exactly as §10.4 is. Nor is
90 the least number of worlds with such a flip.

**The least is two [kernel, no ledger row].** `TwoWorldWitness.lean`, 2026-12-28.
`two_le_ncard_of_reversal`: at any record, two beliefs that order two choices
oppositely need two worlds, if each choice has the same payoff in each world after
both auctions. `TwoWorld.two_world_witness` attains two. The contract is again
`P(31)`, no-trump, by seat 3; the auctions are `[pass, pass, P30, P31]` and
`[pass, P30, pass, P31]`; 23 plays are out and seat 3 completes the sixth trick
with `4-4` or `5-1`. The voids leave `6-4` to seat 0, and seats 1 and 2 hold `1-0`
and `4-1`, one each:

| `1-0` is with | belief after the first auction | after the second | points for `4-4` | for `5-1` |
|---|---|---|---|---|
| seat 1 | 1/5 | 2/3 | 34 | 18 |
| seat 2 | 4/5 | 1/3 | 18 | 34 |

Every later play is forced, so `value_eq` holds for every `PlayField`: random, with
its own state, and a different one after each auction. The reversal needs only
`u 18 < u 34`; `lenses` checks the four utilities of §10.4, and
`reversal_inhabited` that the hypotheses can be met. As in §10.4 the bidding model is
chosen: a seat able to bid `P(30)` does so with chance `2/3` holding `1-0`, else
`1/3`. Rob has the same witness (`two_world_policy_independent_witness_check`).

---

## 7. What the kernel says about the player

Three modules were added in the walt GPU-native trick-1 program
([walt-gpu-native-trick1](walt-gpu-native-trick1.md)). This section is where
the book teaches the reader to separate *theorem proved* from *what it
certifies*.

The rule, stated once: **a theorem in these files is [kernel] as a statement
about Lean-defined arithmetic and Lean-defined structures. Its correspondence
to the Rust and Metal programs that motivated it is unproved and named as debt
in the files' own docstrings. Therefore everything walt cites these theorems
for stays [exploratory].** Neither `Trick1*` module carries a ledger row; their
citations are GT1-A rulings, not `PA-` rows.

### 7.1 `Trick1Foundation.lean` (2026-08-16, commit 3b4c6d60; 480 lines, 25 theorems)

Module docstring: "It deliberately does not formalize the GPU implementation
or claim that its search is complete." Imports `Texas42.Play`. Kernel-checked
**[kernel as arithmetic]**:

| Group | Theorems | Statement |
|---|---|---|
| contract arithmetic (GT1-A2) | `legal_point_lossAllowance_le_twelve`, `legal_bid_lossAllowance_le_twelve` | every legal nonpass bid's derived loss budget is ≤ 12, mark contracts having budget 0 |
| field scale (GT1-A3) | `card_one_to_seven_dvd_420`, `scaled_cardinality_exact`, `legalSet_card_one_to_seven`, `legalSet_card_dvd_fieldScale` | a live legal set has 1..7 members and its size divides 420 |
| hand cap | `handCapSeven_init`, `handCapSeven_step` | seven-tile hands, initialized and step-preserved |
| magnitudes (GT1-A3) | `openingDealCount_eq_multinomial` (`399072960 = 21!/(7!·7!·7!)`), `rootDenominator_bit_window` (`2^211 ≤ D < 2^212`, `D = 399072960·420^21`), `utilityMagnitude_bit_window` (`2^216 ≤ 42·D < 2^217`) | `norm_num` identities |
| point invariant | `stateUnbankedPoints_conservation`, `_step`, `trickTiles_subset_stateUnbankedTiles` | `score 0 + score 1 + unbanked = 42` with the unresolved current-trick tiles inside the unbanked set, preserved by every legal step (from `PlayState.Inv`) — the repaired mid-trick decidedness bound |
| cell counts (GT1-A4) | `openingCellCount_values`, `openingCellCount_le_11730` | `openingCellCount m` for `m = 0..6` is `7980, 1140, 2166, 3408, 5172, 7800, 11730`; max 11,730 |
| interval algebra (GT1-A7) | `componentwise_upper_sum`, `componentwise_upper_bounds_action`, `shared_policy_lower_bounds_action`, `action_dominance`, `nonstrict_interval_certifies_optimal_member`, `strict_interval_certifies_unique_optimal` | componentwise uppers sum; lowers sum only under one shared policy; dominance; non-strict membership vs strict uniqueness |

Not proved, per GT1-A8 verbatim: "the semantic `(response,e)` partition, the
`A/C/W` formulas or global conservation, posterior stratification/factorization,
the exact information-key equivalence, canonical least-index verdict, sparse-DP
or meet-in-the-middle refinement, Rust/Lean correspondence, or Metal/Rust
correspondence. Those are explicit proof debt." So the cell counts are a
kernel theorem about the counting *formula*, and the fact that walt's projector
emits those counts is a **[exploratory]** receipt
(`walt/receipts/gpu_native_trick1_m0_m1_v1/`).

### 7.2 `Trick1MetalFoundation.lean` (2026-08-17, commit 813d5e81; 141 lines, 8 theorems)

Module docstring: "They deliberately do not claim Rust/Lean or Metal/Rust
semantic correspondence, nor do they formalize the opening projector's `A/C/W`
formulas." The eight, with the axioms each closes over per the committed
receipt **[kernel as arithmetic]**:

| Theorem | Statement | Axioms |
|---|---|---|
| `candidateSlotCount_le_79800` | `10·(3g)(3g−1)(3g−2) ≤ 79800` for grades 1..7 | propext, Classical.choice, Quot.sound |
| `projectorArenaBytes_eq` | `32 + 1936 + (79800 + 2)·64 = 5109296` | propext |
| `arithmeticArenaBytes_eq` | `16384·80 + (16384 + 2)·64 = 2359424` | propext |
| `gradeMatching_covers_every_grade` | every grade 1..7 has its `m = 0` coordinate | all three |
| `gradeMatchingTaskCount_eq_46` | `∑_{g=1}^{7} (min 6 (3g) + 1) = 46` | all three |
| `matchingVectorCount_le_ten` | every admitted `(grade, mask, matching)` has ≤ 10 matching-count vectors — checked over the complete finite domain by `decide` | all three |
| `filter_preserves_occursBefore` | stable filtering preserves `OccursBefore` | propext |
| `failed_conjunction_accepts_nothing` | a failed conjunction accepts exactly `⟨0 tasks, 0 payload bytes⟩` | propext |

Four of the eight depend on `propext` alone — the accurate wording for the
library is "at most the three standard axioms", not "all three". The status
this module supports in walt, "M2 METAL PROJECTOR PARITY COMPLETE under freeze
56", is **[exploratory]** (GT1-A17; [walt-math-freezes](walt-math-freezes.md)
row 56): it is an arithmetic/projector parity receipt, not a correspondence
theorem.

### 7.3 The CI wiring **[engineering]**

Run `./lean/ci/check.sh` from the repository root. It scans both source trees
and their umbrella files for `sorry`, `admit` and `native_decide` in code, then
builds Texas42 and Zora. It imports every source module explicitly so a new
file is covered even before it joins the umbrella imports. [Audit.lean](../lean/ci/Audit.lean)
selects theorems by defining module, regardless of declaration namespace, and
uses Lean's `collectAxioms` to check transitive dependencies against
`propext`, `Classical.choice` and `Quot.sound`. An unused axiom declaration
alone does not fail this dependency check.

Walt additionally checks exact receipts for selected modules:

| Script | What it does with Lean | When |
|---|---|---|
| `walt/ci/check.sh` | step `== Lean trick-1 foundations and exact axiom audit`: `lake build Texas42.Trick1Foundation Texas42.Trick1MetalFoundation`, then `lake env lean Texas42/Trick1MetalFoundation.lean` and `diff -u trick1_metal_foundation_axioms_v1.txt <output>`; since 2026-12-27 the same build and diff for `Texas42.Trick1PerfectRecallNet` against `trick1_perfect_recall_net_axioms_v2.txt`; `lakefile.toml` and `lake-manifest.json` are also in the no-float TOML/JSON check's file list | every run, in a scrubbed environment with the fixed `~/.elan/bin/lake` path. Since 2026-12-26 the same step also compiles the companion of §7.5 |
| `walt/ci/check_m2_metal.sh` (lines 669–688) | `== final Lean foundation and exact axiom audit`: the M2 build and diff (not M3) from an immutable exact-HEAD source snapshot with the live `.lake/packages` bound in read-only | the elevated freeze-56 Metal gate (hardware) |
| `walt/ci/verify_m2_sources.sh` (lines 275–277, 373, 383–387) | closes the complete `lean/Texas42` tree plus `Texas42.lean`, `lakefile.toml`, `lake-manifest.json`, `lean-toolchain` and the M2 receipt by SHA-256 in the cumulative source manifest | freeze events only (FZ-A5) |

The receipt file `lean/trick1_metal_foundation_axioms_v1.txt` (8 entries) is
the mechanical form of PROOFS.md rule 2; it is pinned by digest in both
freeze-56 source manifests (`walt/math/gpu_native_trick1_m0_m2_sources_v1.sha256`,
23 `lean/` entries, pre-M3; `_v2.sha256`, 32 entries covering every module).
**[measured 2026-09-12]**: running `lean Texas42/Trick1MetalFoundation.lean`
from this worktree against the main checkout's built oleans (via `LEAN_PATH`,
no `lake`, nothing written) reproduced the committed receipt byte-identically,
exit 0, 27 s wall.

The `lean/.github/` workflows are inert (GitHub runs workflows only from a
repository root, and there is no `.github/` at the root) and are kept against a
possible split. `rob/ci/check.sh` never touches Lean.

### 7.4 `Trick1PerfectRecallNet` — builds, standard axioms only (2026-12-27)

**Verified [engineering, 2026-12-27].** The default `lake build`, run from a fresh
worktree at `e72ae172` with no prior `Texas42` or `Zora` output, exits 0 (8,724
jobs), and the facade and all eight submodules compile as committed on
2026-08-17, unedited. All 103 `#print axioms` lines name only `propext`,
`Classical.choice` and `Quot.sound`; 12 theorems use no axiom. The commit title
"does not build" does not hold for the Lean tree. The same commit carried the M3
Rust and Metal crates, deleted as unbuildable on 2026-08-24, so it may have meant
those; the commit does not say.

Background **[engineering, verified 2026-09-12 unless dated otherwise]**:

- **Shape.** `Texas42/Trick1PerfectRecallNet.lean` (a 129-line facade of 103
  `#print axioms` lines, no theorems of its own) plus eight submodules under
  `Trick1PerfectRecallNet/`: `Types` (6 theorems), `CodecReplay` (9),
  `LineageNetting` (9), `Recurrence` (9), `MassObjectives` (13), `Reduction`
  (23), `Bounds` (16), `Evidence` (18) — 103 theorems, 1,555 lines with the
  facade. Import chain `Types ← CodecReplay ← LineageNetting ← Recurrence ←
  MassObjectives ← Reduction ← Bounds ← Evidence ← facade`; `Types` imports
  `Texas42.Trick1Foundation`. The facade docstring names the debts: "Rust-to-Lean
  codec and replay correspondence, Metal-to-Rust kernel correspondence, general
  independent-oracle correctness, and grade-4-to-trick-1 transport remain named
  implementation debts."
- **What it states** (the obligations of `walt/GPU-NATIVE-TRICK1-M3.md` §12):
  H/C codec injectivity and disjointness; replay determination; unique
  parent/action lineage; complete-run netting; block-partition invariance;
  complete legal faces; sum-before-max as the free product of lawful
  perfect-recall policies; the carried-posterior mass `(1/1200)·∏(1/d)`;
  terminal scale/U256 limbs; the five-bucket differential and P30-make bridges
  (make ⇔ future defender spend ≤ 11); 216/432 continuation-code injections;
  the 769 aggregate reduction base; 168/12,600 sequence counts; 936/13,368
  command bounds; `< 2^21` semantic ranges; ABI/live-memory/spill ledgers;
  four-epoch and sixteen-treatment counters; all-or-nothing evidence
  composition.
- **How it was committed.** 97ce321a, 2026-08-17 09:45 −0500, titled "WIP: M3
  perfect-recall net scaffolding (mid-flight, does not build)"; body: "Committed
  only so the work survives the worktree." The same commit added the module to
  `lean/Texas42.lean`'s import list and the M3 paragraph to
  [proof-assistant-plan](proof-assistant-plan.md). No later
  commit has touched these nine files.
- **Gate.** None from 2026-08-17 to 2026-12-27, which is why the question stayed
  open. `walt/ci/check.sh` now builds the tree and diffs its axiom output (§7.3).
- **Receipts.** `lean/trick1_perfect_recall_net_axioms_v2.txt` (2026-12-27) is
  the live one, with all 103 names. `trick1_perfect_recall_net_axioms_v1.txt`
  (97ce321a, 94 names) is kept unchanged because the v2 source manifest pins it
  by digest, so editing it is a freeze event (FZ-A5). Its 94 entries agree with
  the new receipt exactly; the nine it lacks are `accepted_censuses_common`,
  `accepted_family_aggregate_bound`, `activeNextCounts_le_bound`,
  `allTwoOrderContinuation_card_le_432`,
  `encodeAllTwoOrderContinuation_injective`,
  `encodeFixedOrderContinuation_injective`, `failed_check_accepts_nothing`,
  `fixedOrderContinuation_card_le_216` and `three_mul_activeNextCount_le`.
- **The rulings.** GT1-A23 makes "must build and pass the axiom audit" an
  *obligation* of the M3 gate; GT1-A24 (freeze 57) authorizes the gate and
  records **no M3 result**; the sentence "M3 PERFECT-RECALL NET PARITY COMPLETE
  under freeze 57" has never been issued. The M3 Rust/Metal crates were deleted
  as unbuildable WIP at the 2026-08-24 unification (ad355e9); the Lean tree was
  kept, FZ-A4 calling it "kernel-audited freeze-57 mathematics, protected work,
  not scaffolding". No artifact supported "kernel-audited" when that was ruled;
  the build and receipt of 2026-12-27 do.

**Status, in one sentence: the 103 statements are kernel-checked on standard
axioms [kernel, as abstract statements]; what they mean for walt stays
exploratory.** The build meets the Lean obligation of GT1-A23 only. It is not an
M3 result: the executable parity conjunction has not been run, its crates are
deleted, and the correspondence debts named in the facade remain open.

### 7.5 The v0.5 errata's companion, kept outside the library (2026-12-26)

[`walt/math/equivariant_lumpability_v0.5_errata.lean`](../walt/math/equivariant_lumpability_v0.5_errata.lean)
imports `Texas42.Play` and proves two things for the errata (ECL-A1). One is the
repaired theorem in general form: `expect_eq`, `expect_belief_eq`. The other is
the counterexample, in the library's own `PlayState`: `mirror`,
`merged_takes_both`, `every_lead_averages_one`. Eight theorems, on the three
standard axioms. It has no ledger row, and what it means for walt is
**[exploratory]**, like its parent. It sits beside the errata because the
freeze-56 manifest closes `lean/Texas42/`. The gate compiles it on every run,
and the file refuses to compile if one of its proofs picks up another axiom.

---

## 8. The Pro-authored constellation thread

Two modules came from the exchange's Lean thread on 2026-08-01, under the
iteration policy (refine in-conversation, no adversary panel until
finalizable) — [exchange](exchange.md) owns the dispatch table. **[kernel]** for
the theorems that build; **[exchange provenance]** for how they arrived.

| Dispatch | Sent → harvested | Outcome |
|---|---|---|
| x:011 `constellation-lean-formalization` | 2026-08-01 07:38Z → 14:27Z | honest refusal to fabricate a compilation claim; proposed the staged build; caught the dispatch spec error (tier-zero keys tie by design — the theorem is unique winner, not key injectivity); correction accepted |
| x:013 `constellation-lean-stage1` | 14:28Z → 15:10Z | **STAGE 1 GREEN**: 278-line core; `lake build` clean under the pin after two mechanical local fixes (`set_option … in` chaining → section scope); `unique_winner` kernel-checked, zero sorries, including the 56,448-case `decide` and two worked tricks; wired into `Texas42.lean` (commit 1d36ddb8) |
| x:015 `constellation-lean-stage2` | 15:15Z → 15:58Z | **STAGE 2 GREEN after local repair**: suffix positions, mid-trick legality, fuel-indexed exact minimax, `value_k1_forced`; the kernel evaluates two `k = 1` values, `−11` (fours trump) and `16` (no-trump). Local fixes: `prefix` reserved-keyword rename → `pending`; `step_remaining` proof restructured (`fin_cases` → pointwise `by_cases` + 4-way `omega`); a `LinearOrder Domino` lift instance; `SuffixPos` namespace (commit f0de9333) |

Division of labour: Pro writes, this side lake-builds under the pin and returns
the log.

What landed: `ConstellationCore.lean` (272 lines; its own `Constellation`
namespace with `Domino` as a subtype, `trickKey : Fin 42`, `winner_maximal`,
`positive_key_injective` by `decide` over every declaration, context and tile
pair, `unique_winner`) and `ConstellationSuffix.lean` (274 lines; `SuffixPos k`,
the `MidState` machine, `legalMoves_subset_hand`, `step_remaining`, `minimax`,
`value`, `value_k1_forced`, and `example : value pipTrumpK1 = -11 := by decide`,
`example : value noTrumpK1 = 16 := by decide`).

What did not: the C1 suffix-factorization theorem the thread was built toward
(suffix minimax factors through the declaration-free constellation key) was
never stated in Lean. It remains exchange-tier only (x:009, PARTIAL — the proof
chain survived 3/3, the corroboration artifacts were quarantined;
[claim-ledger](claim-ledger.md)'s C1 row "Lean mechanization pending
(dispatch 011)" is still accurate; [idea-retrograde-rank](idea-retrograde-rank.md)
holds the idea).

Two things a reader comparing files should know. The modules are
**self-contained** — they re-derive their own domino and declaration algebra
rather than importing `Basic`/`Trick`, and are not reconciled with them; they
carry no ledger row and are not part of the priority-0 scoreboard, though they
are in the default build target so the hygiene greps cover them. And they
differ from the spine one level below the headline: `Trick.lean` proves key
injectivity by the shared-pip argument, `ConstellationCore` discharges it by a
56,448-case `decide`. Both routes are legitimate under the trust boundary; the
choice of how much of a theorem should have a reason rather than a computation
is unresolved, not an oversight. Whether the thread is parked or dead is an
open question (§10).

---

## 9. Layout

27 files under `lean/Texas42/`, 8,504 lines, 365 theorem/lemma declarations
**[bookkeeping, counted 2026-09-12]**; 19 top-level modules imported by the
root `lean/Texas42.lean`, whose import list includes the M3 tree (§12.2). Only `Basic.lean` and
`ConstellationCore.lean` `import Mathlib` wholesale. Per-declaration detail is
in [lean/README.md](../lean/README.md); ledger rows in
[lean-row-index](lean-row-index.md).

| Module | Lines | Thms | Imports | Proves | Tier of meaning |
|---|---|---|---|---|---|
| `Basic.lean` | 149 | 7 | Mathlib | dominoes as canonical pairs; 28; 35; incidence covering (K0–K1) | kernel |
| `Trick.lean` | 345 | 18 | Basic | nine declarations, eight led contexts, follow, rank, tier, key, key injectivity, **unique trick winner**, BEATS, threat monotonicity, lead-threat witness (K2–K3) | kernel |
| `Transport.lean` | 209 | 9 | Trick | count-preserving maps `{id, 2↔3}`; the scoped 2↔3 transport (K4) | kernel |
| `Auction.lean` | 230 | 3 | Basic | Straight auction: bids, decidable legality, deterministic step, mark ceiling `min(cap, 5)` | kernel |
| `AuctionCount.lean` | 350 | 21 | Auction | the number of complete legal auctions at every mark cap; the tree is constant from cap 5; the ceiling is attained (PA-B04; added 2026-12-28) | kernel |
| `Deal.lean` | 72 | 5 | Basic | ordered deal worlds, computable owner (the counts are in `DealCount.lean`) | kernel |
| `Play.lean` | 585 | 20 | Trick, Auction, Deal | contract; reduced play state; legal-set characterization; invariant-preserving step; 28 plays / 7 tricks / 42 points (K5) | kernel |
| `ProseRules.lean` | 403 | 20 | Play | the trick rules as written, from the ends of a domino; the resolver and the points agree with them on every trick (K3, PA-A12) | kernel |
| `Cells.lean` | 1,098 | 37 | Play | public record, upper-bound-only voids, derived cells and fiber, **losslessness**, remainder bijection (K6, K8) | kernel |
| `Reachability.lean` | 59 | 3 | Cells | `Reachable`, `CertifiedState`, extensionality (K11 predicate) | kernel |
| `LeadWitness.lean` | 362 | 22 | Reachability, Reduction | seven leadable contexts, lead-witness necessity, a feasible reduced support that is unreachable (K11; added 2026-12-27, after the counts above) | kernel |
| `CapacityProfiles.lean` | 236 | 12 | Belief, Reachability | exactly 50 hidden-capacity profiles, and which ones (K11; added 2026-12-27, after the counts above) | kernel |
| `HolderEdge.lean` | 244 | 10 | NormalForm | feasible iff Hall; a holder edge is marginal iff its forced successor is feasible; allowed ≠ marginal; the reduction is monotone and uniquely least (K7; added 2026-12-27, after the counts above) | kernel |
| `AlternatingGraph.lean` | 247 | 10 | HolderEdge | one world and one strongly-connected-component pass give every marginal holder edge, both directions (K7, PA-D07) | kernel |
| `StrictHall.lean` | 353 | 16 | NormalForm | strict Hall for every proper set of active seats, every stored exclusion essential, the linear ternary validator as an equivalence (K9, PA-D08) | kernel |
| `ReachableSupport.lean` | 574 | 42 | LeadWitness, NormalForm | the reachable supports; restricting to them merges nothing; the same set for every viewer; not every well-formed form (K11; added 2026-12-27, after the counts above) | kernel |
| `ReachabilityWitness.lean` | 303 | 14 | Belief, CapacityProfiles, HolderEdge, ReachableSupport | the reachability-witness checker, sound and complete; membership in the reachable supports is decidable and the set is finite (K11; added 2026-12-27, after the counts above) | kernel |
| `SupportCeiling.lean` | 928 | 34 | CapacityProfiles, ReachabilityWitness | the necessary outer profiles, counted exactly; every reachable support has one, so 46 bits suffice (PA-D18; added 2026-12-28) | kernel |
| `SupportCensus.lean` | 631 | 27 | NormalForm | the exact number of normal forms over the native domain, by branch, and 81 bits both ways (K9, PA-D17; added 2026-12-28) | kernel |
| `SupportInterval.lean` | 485 | 18 | SupportCeiling | every pool occurs while the hidden hands hold six or seven; the interval of 26 to 46 bits (PA-D18; added 2026-12-28) | kernel |
| `TrickHistory.lean` | 372 | 14 | LeadWitness | the completed tricks behind a public record: every play and void has its trick, no tile twice, the winner leads next, voids are kept (K11; added 2026-12-28) | kernel |
| `OpeningSupports.lean` | 789 | 18 | SupportInterval, TrickHistory | reachability decided from the support alone while the hidden hands hold six or seven (K11, OPEN-12; added 2026-12-28) | kernel |
| `DoubleBooked.lean` | 317 | 15 | SupportCeiling, TrickHistory | a support that meets every one-context condition and is unreachable (K11, OPEN-12; added 2026-12-28) | kernel |
| `SecondLead.lean` | 838 | 20 | OpeningSupports, ProseRules | reachability decided from the support alone when the partner or right has led the second trick (K11, OPEN-12; added 2026-12-28) | kernel |
| `SecondTrick.lean` | 771 | 10 | SecondLead | reachability decided from the support alone for the whole second trick (K11, OPEN-12; added 2026-12-28) | kernel |
| `SecondCounts.lean` | 523 | 7 | SecondTrick | the second-trick test by counts of seen tiles, none named (K11, OPEN-12; added 2026-12-28) | kernel |
| `HandCounts.lean` | 667 | 11 | SecondCounts | reachability decided by counts of seen tiles for the whole hand, at every capacity profile (K11, closes OPEN-12; added 2026-12-28) | kernel |
| `UnwonTrick.lean` | 332 | 10 | DoubleBooked, SecondLead | distinct tiles for all void contexts at once: necessary at every profile, not sufficient (K11, OPEN-12; added 2026-12-28) | kernel |
| `PipTransport.lean` | 656 | 49 | ReachabilityWitness, Transport | rules isomorphic up to relabeling: the seven pip trumps reach the same supports, and the nine declarations have three sets of rules (K4, K11, x:004; added 2026-12-28) | kernel |
| `Information.lean` | 58 | 1 | Cells | mechanical ≠ information-state (§6.6 witness) | kernel |
| `Reduction.lean` | 180 | 6 | Cells | generic capacitated cell kernel: `red`, idempotence, coarsest exact quotient; game instantiation (K7) | kernel |
| `NormalForm.lean` | 1,528 | 60 | Reduction | trichotomy, strict Hall, generic capacitated Hall, `SupportNF`, compile/decode inverses, total form classifies fibers, every exact representation factors onto it (K9; lines and theorems as of 2026-12-27) | kernel |
| `Belief.lean` | 291 | 11 | Cells | exact rational `FinPMF`, Bayes conditioning, likelihoods, posterior, pushforward with support inside the fiber (K15) | kernel |
| `Posterior.lean` | 438 | 26 | CapacitySampler | physics-only uniformity, exponential tilt, forced actions (K15, PA-E04–E06) | kernel |
| `Strategic.lean` | 294 | 7 | Belief | `BeliefProc`, strategic sufficiency, best response as a function of `B` (K15) | kernel |
| `BestResponse.lean` | 392 | 15 | Strategic, CapacityProfiles, Posterior | a deterministic best response exists, generically and for the contracted hand; when a coordinate determines the value (K15, PA-E08, PA-E09) | kernel |
| `HandGauge.lean` | 378 | 19 | BestResponse | the slot order of a hand is a gauge: values ignore it, action values move with it (PA-F01) | kernel |
| `SeatGauge.lean` | 1029 | 81 | HandGauge, Information, ReachableSupport | the four turns of the table are a symmetry, the bidder can be seated at zero, a reflection fails (PA-F02–F04) | kernel |
| `StrategicIso.lean` | 621 | 29 | SeatGauge | the field-relative strategic quotient; the reduced public record is enough for a field that reads only it (PA-F06) | kernel |
| `Boundaries.lean` | 247 | 17 | Witness, Information, Posterior | no context-free domino value; partners share utility, not hands (PA-E11, PA-F07) | kernel |
| `ThresholdReversal.lean` | 503 | 39 | Boundaries | one belief, two legal leads: points and making the bid disagree, and the threshold decides (PA-E12) | kernel |
| `EarlySettlement.lean` | 348 | 16 | ThresholdReversal, HandGauge | a contract fixed by the banked points can be settled early; points cannot (PA-B14) | kernel |
| `TwoWorldWitness.lean` | 608 | 36 | BestResponse, ThresholdReversal | two worlds are enough for an auction-induced reversal, against every field, and one is not (K15; added 2026-12-28) | kernel; no ledger row |
| `Witness.lean` | 757 | 39 | Strategic | **the 90-world witness**, internalized whole (K15, PA-E10) | kernel |
| `ConstellationCore.lean` | 272 | 3 (+2 ex.) | Mathlib | self-contained core; `unique_winner` by 56,448-case `decide` (x:013) | kernel; no ledger row |
| `ConstellationSuffix.lean` | 274 | 4 (+2 ex.) | ConstellationCore | suffix positions, exact minimax, `−11` and `16` (x:015) | kernel; no ledger row |
| `Trick1Foundation.lean` | 480 | 25 | Play | trick-1 arithmetic: loss allowance ≤ 12, 420, 399,072,960, 212/217-bit windows, unbanked-point invariant, cell counts to 11,730, interval algebra (GT1-A8) | kernel as arithmetic; exploratory as meaning; gated |
| `Trick1MetalFoundation.lean` | 141 | 8 | Trick1Foundation | 79,800 slots, arena bytes, 46 tasks, ≤ 10 vectors, stable filter, fail-closed acceptance (GT1-A17, freeze 56) | kernel as arithmetic; exploratory as meaning; gated + receipt-diffed |
| `Trick1PerfectRecallNet.lean` + 8 submodules | 1,555 | 103 | Trick1Foundation (via `Types`) | the freeze-57 M3 abstract obligations (§7.4) | kernel as abstract statements; exploratory as meaning; gated + receipt-diffed |

Spine (14 modules): 5,782 lines, 222 theorems. Constellation: 546 lines, 7
theorems and 4 examples. Trick-1 modules: 621 lines, 33 theorems. M3 tree:
1,555 lines, 103 theorems.

Three receipt files sit beside the sources: `trick1_metal_foundation_axioms_v1.txt`
(8 entries) and `trick1_perfect_recall_net_axioms_v2.txt` (103 entries), both
live and CI-diffed, and `trick1_perfect_recall_net_axioms_v1.txt` (94 entries;
superseded, kept because the v2 manifest pins it). None is mentioned in PROOFS.md.

---

## 10. What remains

### 10.1 The ledger queue **[bookkeeping against v0.7 `65_MECHANIZATION_LEDGER.md`]**

Ledger: 83 `PA-` rows (17 A, 14 B, 15 C, 18 D, 12 E, 7 F); 42 at priority 0,
all proved; 27 at priority 1, all proved (the last three, E11, F01 and F07, on 2026-12-28). PA-B04, the one
priority-3 row, and the two priority-4 rows, PA-D18 (the 26–46-bit interval) and PA-D17 (the 81-bit
census), were proved that day too. **No row is open: all 83 are proved.**
(The last priority-2 rows: C12, D07 and D12 proved 2026-12-27; A12, B14, D08, E12, F02–F04 and F06 on 2026-12-28).

**Open outside the ledger:** the Straight-42 instantiation of `BeliefProc`; the minimality of
the 90-world witness; reconciliation of the constellation modules with the
spine; the two citation gaps (PA-C05 uncited in source, PA-C03 cited only in a
section-header comment at `Cells.lean:412`).

### 10.2 Walt-era programs with zero kernel coverage **[exploratory]**

Every item below is accepted mathematics or an accepted obligation list in
walt's documents. **None has a file under `lean/`, none has a ledger row, and
the "Lean side-project ledger" they are said to enter exists in no file** —
its only trace is the sentence accepting each program.

| Program | Where the obligations are stated | Acceptance | Size |
|---|---|---|---|
| [[lean-catchup]] card | `kanban/backlog/lean-catchup.md` (opened 2026-08-24) | done when a triaged P1 list exists in `lean/` and the signed-pivotal boxed identities are assessed for mechanization cost; neither exists; also names the pmake objective and seat-census rulings as uncovered | — |
| CBS-O1..O15 | `walt/math/counted_belief_sandwich_v0.1.md` Part XIII §54, with a candidate module map in §55 (`Walt/RootSandwich.lean` … `Walt/EmpiricalMaxUpper.lean`, `Texas42/CurrentRemainderFactor.lean`, `Texas42/PmakeCellBounds.lean` — filenames quoted from the source) | CBS-A9, 2026-08-30: "accepted into the Lean side-project ledger (Jason + Pro track; deterministic finite theorems before the probability formalization)" | 15 obligations, 13 candidate files |
| PS-T1..T15 | `walt/math/anytime_proof_state_score_v0.1.md` Part XV (§75, plus a 42 instance layer in §76) | APS intake Part XV row, 2026-08-31: "ACCEPTED into the Lean side-project ledger (Jason + Pro track)" | 15 theorems, game-independent |
| MB-O1..O20 | `walt/math/model_belief_base_player_v0.1.md` Part XII §70 | MB intake Part XII row: "ADOPTED verbatim as the round's gate language"; MB-O20 (common-information prescription equivalence) "queued behind everything" | 20 obligations |
| SC-O1..O15 and the §60 Lean order | `walt/math/salvation_complex_v0.1.md` §59 (obligations) and §60 (`Walt/Salvation/Incidence.lean` … `Texas42/WaltSalvationInstance.lean` — filenames quoted) | SC-A1..A8 rulings; the generic finite set-system layer is named "an attractive next formalization tranche" | 15 obligations, 8 candidate files |
| C1 suffix factorization | [idea-retrograde-rank](idea-retrograde-rank.md), x:009 | exchange tier; "Lean mechanization pending (dispatch 011)" since 2026-08-01 | 1 theorem |

The mechanization-cost lessons of §4.4 are what make this queue expensive:
anything that evaluates game machinery needs `decide +kernel`, verified tables
and integer moments, and a silent long run is a hang until proven otherwise.

---

## 11. What Lean is for

**The independent verification path.** Lean is the route by which a finite
claim stops being "we ran a program and it agreed" and becomes a theorem. It is
independent because it may not read anyone else's answers — not the ingest
Python verifiers, not exchange programs, not [rob](rob.md), not walt's gates.
When [walt](walt.md) needs mechanical verification, its standing no-rescue
policy routes it here ([walt-math-open-questions](walt-math-open-questions.md)'s
promotion path), and §7 shows the price: a theorem about Lean-defined arithmetic
certifies the Rust beside it only through a correspondence proof nobody has
written.

**The place where definitions get pinned down.** Mechanizing a section forces
every implicit assumption in the prose into the open; `hd_allowed` and the
x:011 correction (§4.5) are the two findings of that kind so far. Rule 5 exists
so that such findings are reported, not hidden.

---

## 12. Building and extending

### 12.1 Toolchain pins **[engineering]**

| Pin | Value | Where |
|---|---|---|
| Lean | `leanprover/lean4:v4.33.0-rc1` (Lean 4.33.0-rc1, commit 62eed1db; Lake 5.0.0 — `~/.elan/bin/lean --version` from `lean/`, 2026-09-12) | `lean/lean-toolchain` |
| mathlib | `rev = "v4.33.0-rc1"`, resolved to `79d0395a1825a6264ad5d269e35e60537518955e` | `lean/lakefile.toml`, `lean/lake-manifest.json` |
| Lake options | `relaxedAutoImplicit = false`, `weak.linter.mathlibStandardSet = true`, `maxSynthPendingDepth = 3`, default targets `Texas42` and `Zora` | `lean/lakefile.toml` |
| Packages pulled by mathlib | aesop, batteries, Cli, importGraph, LeanSearchClient, plausible, proofwidgets, Qq | `lean/.lake/packages/` |

`elan` lives in `~/.elan/bin` and must be on `PATH` (or invoked by absolute
path; running `lean` outside `lean/` fails with "no default toolchain
configured" because the pin is read from `lean-toolchain`).

### 12.2 Building

```sh
cd lean
lake exe cache get   # prebuilt mathlib artifacts, multi-GB, once
lake build           # default targets = lean/Texas42.lean (INCLUDING the M3 tree) and lean/Zora.lean
```

- **The cache step is not optional in practice** — without it `lake build`
  compiles mathlib from source.
- **The default build passes [engineering, 2026-12-27].** From a fresh worktree at
  `e72ae172` with cloned packages, `lake build` completed all 8,724 jobs with exit
  0 in 215 s on a busy machine (504 CPU s). Every axiom line it printed names only
  `propext`, `Classical.choice` and `Quot.sound`, as do the 317 lines of
  `Zora/AxiomAudit.lean` and the 12 of `Texas42/ZoraAxiomAudit.lean`, run
  separately because the default targets do not include them.
- **Smaller targets.** The gated modules are `lake build Texas42.Trick1Foundation
  Texas42.Trick1MetalFoundation Texas42.Trick1PerfectRecallNet`; Zora and its
  bridge are `lake build Zora Zora.AxiomAudit Texas42.ZoraAxiomAudit`.
- **In a fresh worktree, clone the artifacts instead of refetching.** On APFS,
  `cp -Rc <main>/lean/.lake <worktree>/lean/.lake` is instant and
  copy-on-write; a never-built worktree has no `.lake` at all (this one has
  none). The main checkout's `.lake` is 7.5 GB.
- **Never run two `lake build`s in the same directory concurrently.**
- Budget: once the cache is warm, an incremental full build of the spine is
  20–60 s (47 s measured at d190b264); `Witness.lean` alone 33 s. Budget for
  that loop rather than for interactive elaboration.
- A read-only check of a single file against existing oleans, without `lake`,
  is `LEAN_PATH=<main>/lean/.lake/build/lib/lean:<each package>/.lake/build/lib/lean
  ~/.elan/bin/lean Texas42/<File>.lean` — it writes nothing and is how the two
  2026-09-12 measurements on this page were taken.

### 12.3 Adding a proof (the PROOFS.md per-slice checklist, with mechanics)

1. **Read the ingest sections being formalized** — both packages if they
   overlap. [discrepancies](discrepancies.md) resolves conflicts; do not resolve
   them in the Lean file.
2. **Create `lean/Texas42/<Name>.lean`** with the house preamble: the copyright
   block, an import of the nearest layer (not `Mathlib` wholesale unless truly
   needed), a module docstring naming the Math sections and ledger rows the file
   covers, `namespace Texas42`.
3. **Register it** by adding `import Texas42.<Name>` to `lean/Texas42.lean` in
   dependency order; no lakefile edit is needed.
4. **Land the definitions first, with citations** (rule 4), keeping them
   minimal: derived views are functions, not fields. For a match-defined
   predicate you will `decide` over, write the `Decidable` instances
   per-constructor.
5. **Prove the row's theorems**, each docstring naming its `PA-` row (or, for
   walt-facing work, its ruling ID). Kernel `decide` for finite arithmetic;
   `decide +kernel` for anything that evaluates game machinery; top-level
   lemmas assembled with `exact`, never a heavy `decide` inside `refine`.
6. **Build clean and check axioms.** `lake build`, then `#print axioms` on
   every new theorem in a scratch file. Expected: a subset of
   `[propext, Classical.choice, Quot.sound]`.
7. **Update the doc surfaces** — the layout list in
   [lean/README.md](../lean/README.md), the status in
   [proof-assistant-plan](proof-assistant-plan.md), and the row map in
   [lean-row-index](lean-row-index.md) — and commit with the receipt.

A proof *counts* only when all of that holds: on main, sorry-free,
`native_decide`-free, closing over at most the three standard axioms with the
receipt recorded, definitions cited, and the statement not quietly weakened.

### 12.4 Receipt formats

**Commit-message form** (every priority-0 commit; d190b264 verbatim):

```
Receipts (#print axioms, all [propext, Classical.choice, Quot.sound]):
anchor_values, card_worldPairs, isWorld_iff, rule_fiber,
auction_histories, same_full_support, expected_differentials,
make_probabilities, posterior_action_reversal, ninety_world_witness.
No sorry, no native_decide.
```

**File form** (the M2 module): `#print axioms <name>` lines at the end of the
module, `lake env lean Texas42/<File>.lean > <file>_axioms_v1.txt` committed
beside the sources, byte-diffed by the gate, regenerated only through Lean,
never hand-edited. Output lines look like
`'Texas42.Trick1MetalFoundation.projectorArenaBytes_eq' depends on axioms: [propext]`.
The two trick-1 commits (3b4c6d60, 813d5e81) carry no receipt in their bodies;
the file is their receipt.

### 12.5 Idiom pointers (PROOFS.md carries the full list)

`Fin` arithmetic → destructure, `simp only [… Fin.ext_iff …]`, `omega`; ground
every non-literal atom for `omega` first; `ofLex_toLex` in the simp set for
lex keys; `WithTop ℕ` ranks via `coe_ne_top`/`coe_inj`; per-constructor
`Decidable` instances; `simp only`/`unfold` rather than `rw` for plain defs;
probe mathlib names with `lake env lean probe.lean` and `exact?` before
guessing; `show … from congrArg _ h` for projections of computed structures;
never `rw` into proof-dependent terms; `Finset.choose` under a `dif` guard for
order-free extraction; function-level `have`s near binders; capacitated
matching by slot expansion into mathlib's Hall; index concrete families by
`Fin n` into a computable `List`, never a `Finset`-membership subtype; no `ℚ`
inside `decide`; opaque indicators (`makeInd`) inside expectations; one-pass
state fingerprints (`encodeState`); verified tables; `decide +kernel`; no heavy
`decide` inside `refine`; `synthInstance.maxSize` for wide products; bound every
declaration with default heartbeats in a diagnostic pass and use `sample <pid>`
to tell elaborator frames from kernel evaluation.

---

## 13. Timeline **[engineering, from `git log -- lean/` and the exchange ledger]**

| Date | Event | Commit |
|---|---|---|
| 2026-07-27 | `lean/` created: Lake skeleton, mathlib pin v4.33.0-rc1, `Basic.lean` (65 lines), inert template workflows | 8ea2ff24 |
| 2026-07-28 | K2–K3: declaration algebra and the unique trick winner (`Trick.lean`) | 01d33951 |
| 2026-07-29 | Layer A complete (BEATS/threat, witnesses, 2↔3 transport); Layer B core (auction, deal, contract, play); Layer C stage 1; **the losslessness theorem**; reachability + certified states, mech ≠ info; generic reduction kernel + finite belief layer | 95ffcb24, 10ae1a4b, c9b195b5, a904c163, d82e385c, 8512a56d |
| 2026-07-31 | **the support normal form** (PA-D01–D05); strategic sufficiency (PA-E07) | 54fb2acc, 38031a9e |
| 2026-08-01 | x:011 honest refusal (caught the spec error); x:013 Stage 1 GREEN; x:015 Stage 2 GREEN after local repair; constellation modules land sorry-free | 1d36ddb8, f0de9333 |
| 2026-08-02 | **the 90-world witness** (PA-E10) — priority 0 complete, 42/42; `decide +kernel` idioms recorded | d190b264 |
| 2026-08-03 | merge into main; oleans for all 16 modules built 09:07–09:08 | 0d1bf7ea |
| 2026-08-13 | `wiki/lean.md` and `wiki/lean-row-index.md` first written | 55855c87 |
| 2026-08-16 | `Trick1Foundation.lean` with freeze 55 (GT1-A8); `lake build Texas42.Trick1Foundation` joins the M0/M1 conjunction | 3b4c6d60 |
| 2026-08-17 | `Trick1MetalFoundation.lean` + committed axiom receipt + the Lean step in `walt/ci/check.sh` and `check_m2_metal.sh` (freeze 56); later the same day the M3 `Trick1PerfectRecallNet` tree committed as WIP "does not build" with its 94-entry receipt and the plan page's M3 paragraph; freeze 57 (GT1-A24) authorizes the M3 gate, records no result | 813d5e81, 97ce321a |
| 2026-08-24 | freeze-56 v2 re-issue absorbs the `Texas42.lean` drift and pins all 32 `lean/` entries by digest (FZ-A4); closure check demoted to freeze events (FZ-A5); M3 crates deleted, Lean tree kept; [[lean-catchup]] opened | c92175ae, ad355e9 |
| 2026-08-30 | CBS-A9: CBS-O1..O15 accepted into the Lean side-project ledger (no file) | — |
| 2026-08-31 | APS intake: PS-T1..T15 accepted into the Lean side-project ledger (no file) | — |
| 2026-09-03 | `Trick1Foundation`/`Trick1MetalFoundation` oleans rebuilt in main's `.lake` at 23:09 (a CI run); no M3 outputs | — |
| 2026-09-07 | survey for this book: 27 files, 8,504 lines, 365 theorems; no sorry/native_decide/axiom; 32/32 manifest digests match | c00717d1 |
| 2026-09-12 | this page: counts re-taken; M2 receipt reproduced byte-identically read-only (27 s); M3 `Types.lean` elaborates (3 s); no commit to the Lean sources since 2026-08-17 (the book rewrite adds a status note to `lean/README.md`) | — |
| 2026-12-27 | default `lake build` passes with the M3 tree unedited; 103-name receipt `trick1_perfect_recall_net_axioms_v2.txt` added; `walt/ci/check.sh` builds and diffs the M3 tree | — |
| 2026-12-27 | `LeadWitness.lean`: PA-D13, D14 and D16 (seven leadable contexts, lead-witness necessity, the feasible-but-unreachable support); standard axioms only | — |
| 2026-12-27 | `CapacityProfiles.lean`: PA-D12 (exactly 50 hidden-capacity profiles); standard axioms only | — |
| 2026-12-27 | `HolderEdge.lean`: PA-C08, C13, C14, and the rest of C15 (Hall feasibility, allowed ≠ marginal, the forced-successor test, monotone and uniquely least reduction); standard axioms only | — |
| 2026-12-27 | `ReachableSupport.lean`: PA-D11 (the reachable supports, restricted minimality, viewer gauge); PA-D06 in `NormalForm.lean` (every exact representation factors onto the normal form); standard axioms only | — |
| 2026-12-27 | `ReachabilityWitness.lean`: PA-D15 (the witness checker is sound and complete; membership is decidable); `Fintype Deal` in `Belief.lean` is now computable; standard axioms only | — |
| 2026-12-27 | `CapacityCount.lean`: PA-C11, exact capacity recurrence and the 90-world endpoint, standard axioms only | — |
| 2026-12-27 | `Posterior.lean`: PA-E04–E06, uniform fiber law, exponential tilt, forced actions | — |
| 2026-12-27 | `CapacitySampler.lean`: PA-C12, uniform law in every order and 1/90 at the endpoint | — |
| 2026-12-27 | `AlternatingGraph.lean`: PA-D07, the one-assignment component pass, sound and complete; standard axioms only | — |
| 2026-12-27 | `BestResponse.lean`: PA-E08 (deterministic best response, also for the contracted hand) and PA-E09 (coordinate-only values); standard axioms only | — |
| 2026-12-28 | `HandGauge.lean`: PA-F01 (slot order is a gauge); `Boundaries.lean`: PA-E11 (no context-free domino value) and PA-F07 (shared utility does not merge partner information). No priority-1 row is open; standard axioms only | — |
| 2026-12-28 | `StrictHall.lean`: PA-D08 (strict Hall, essential exclusions, linear ternary validator); standard axioms only | — |
| 2026-12-28 | `ThresholdReversal.lean`: PA-E12 (expected points against making the bid, as lotteries and as legal leads); standard axioms only | — |
| 2026-12-28 | `SeatGauge.lean`: PA-F02 (seat turns), PA-F03 (bidder anchoring), PA-F04 (reflection fails); standard axioms only | — |
| 2026-12-28 | `StrategicIso.lean`: PA-F06 (field-relative strategic quotient, with the reduced public record as an instance); `EarlySettlement.lean`: PA-B14 (early settlement as a scoped quotient); standard axioms only | — |
| 2026-12-28 | `ProseRules.lean`: PA-A12 (the resolver agrees with the written trick rules, winner and points, by a general proof). No priority-2 row is open; standard axioms only | — |
| 2026-12-28 | `AuctionCount.lean`: PA-B04 (the number of complete auctions, a formula for every cap). Only the census rows PA-D17/D18 are open; standard axioms only | — |
| 2026-12-28 | `SupportCeiling.lean`, `SupportInterval.lean`: PA-D18 (a reachable support takes 26 to 46 bits). Only the census row PA-D17 is open; standard axioms only | — |
| 2026-12-28 | `SupportCensus.lean`: PA-D17 (the exact 81-bit support census). All 83 ledger rows are proved; standard axioms only | — |
| 2026-12-28 | `TrickHistory.lean`, `OpeningSupports.lean`, `DoubleBooked.lean`: OPEN-12, a support-only reachability test for the first trick, and a proof that such conditions fail in the second. No ledger row; standard axioms only | — |
| 2026-12-28 | `SecondLead.lean`, `UnwonTrick.lean`: OPEN-12, the test extended to capacities (6,5,6) and (6,6,5); distinct tiles for all tricks are necessary everywhere and not sufficient. `TrickHistory.lean` now records that winners lead. No ledger row; standard axioms only | — |
| 2026-12-28 | `SecondAnswer.lean`: OPEN-12, the test extended to capacities (5,6,6), where two contexts can be void. `TrickHistory.lean` now records that a void is kept. No ledger row; standard axioms only | — |
| 2026-12-28 | `SecondTrick.lean`: OPEN-12, one test for the whole second trick, seven capacity profiles; it replaces `SecondAnswer.lean`. `play_trick` in `OpeningSupports.lean` plays a trick after any legal line. No ledger row; standard axioms only | — |
| 2026-12-28 | `SecondCounts.lean`: OPEN-12, the second-trick test by counting, through Hall’s theorem. No ledger row; standard axioms only | — |
| 2026-12-28 | `HandCounts.lean`: OPEN-12 closed, the test by counting at all 50 capacity profiles. No ledger row; standard axioms only | — |
| 2026-12-28 | `PipTransport.lean`: x:004 (the pip transports carry reachable supports onto reachable supports; three classes of declaration). No ledger row; standard axioms only | — |
| 2026-12-28 | `TwoWorldWitness.lean`: open problem 3 (the least number of worlds with an auction-induced reversal is two, against every field). No ledger row; standard axioms only | — |
