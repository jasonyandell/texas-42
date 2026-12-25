# Zora theorem ledger v0.1

## Status vocabulary

- **CORE** — finite theorem intended for proof now.
- **GEOMETRIC** — theorem is exact but may require more mathlib convex-geometry infrastructure.
- **PROCESS** — theorem requires a formal finite response-tree or belief-process structure.
- **APPLICATION** — theorem belongs in a later game or model-belief instance.
- **WITNESS** — finite counterexample or strictness specimen to internalize.
- **CONJECTURE** — empirical structural hypothesis; never an axiom.

## Dependency notation

`A → B` means theorem B should import or use theorem A. Definitions are listed before theorem rows and are not repeated in each dependency list.

---

# Tranche Z0 — finite weighted response algebra

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T01 | CORE | A finite nonempty policy class has an attaining maximizer for `weightedValue`. | finite nonempty policy set | `Zora/FiniteResponse.lean` |
| ZR-T02 | CORE | `bestValue μ = max ρ, dot μ (response ρ)`. This is definitional but should have a stable theorem-facing normal form. | ZR-T01 | `Zora/FiniteResponse.lean` |
| ZR-T03 | CORE | Positive homogeneity: `bestValue (c • μ) = c * bestValue μ` for `c ≥ 0`. | ZR-T02 | `Zora/FiniteResponse.lean` |
| ZR-T04 | CORE | Subadditivity: `bestValue (μ+ν) ≤ bestValue μ + bestValue ν`. | ZR-T02 | `Zora/FiniteResponse.lean` |
| ZR-T05 | CORE | Convexity on normalized beliefs. | ZR-T03, ZR-T04 | `Zora/FiniteResponse.lean` |
| ZR-T06 | CORE | Policy-library lower: restricting policies cannot increase the optimum; library inclusion raises the lower monotonically. | ZR-T02 | `Zora/FiniteResponse.lean` |
| ZR-T07 | CORE | Duplicate policy columns may be quotient-identified without changing any value. | response equality | `Zora/Quotient.lean` |
| ZR-T08 | CORE | Latent-row quotient: exact aggregation through a response-preserving map preserves every policy value and the optimum. | finite sum over fibers | `Zora/Quotient.lean` |
| ZR-T09 | GEOMETRIC | The best value is the support function of the rational convex hull of response columns. | ZR-T02, finite convex combinations | `Zora/ResponsePolytope.lean` |
| ZR-T10 | GEOMETRIC | A maximizing policy column may be chosen on an exposed face; at least one exposed vertex is an original response column. | ZR-T09 | `Zora/ResponsePolytope.lean` |

### Z0 acceptance

- No probability or game-tree definitions.
- Raw nonnegative rational weights are primary.
- No Texas 42 imports.
- `#print axioms` on every theorem.

---

# Tranche Z1 — Boolean salvation corner and blocker

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T11 | CORE | The salvation family is downward closed. | success-set definition | `Zora/Salvation.lean` |
| ZR-T12 | CORE | Maximum-weight salvation face: `bestMass μ = max { μ(T) | T ∈ salvationComplex }`. | ZR-T02 | `Zora/Salvation.lean` |
| ZR-T13 | CORE | Atomwise upper dominates exact best response. | finite max/sum inequality | `Zora/Salvation.lean` |
| ZR-T14 | CORE | Common-optimizer criterion: atomwise upper equals exact value iff one policy is atomwise optimal on every positive-mass atom. | nonnegative sum zero lemma | `Zora/Salvation.lean` |
| ZR-T15 | CORE | Full-support zero atomwise fusion remains zero under every reweighting on the same atom set. | ZR-T14 | `Zora/Salvation.lean` |
| ZR-T16 | CORE | Minimal nonfaces exist inside every finite nonface. | finiteness | `Zora/Blocker.lean` |
| ZR-T17 | CORE | Blocker equivalence: `F` hits every minimal conflict iff `Ξ \ F` is a salvation face. | ZR-T16 | `Zora/Blocker.lean` |
| ZR-T18 | CORE | Exact minimum-transversal identity: failure optimum equals minimum weight of a conflict transversal. | ZR-T12, ZR-T17 | `Zora/Blocker.lean` |
| ZR-T19 | CORE | Doom atoms are exactly singleton conflicts; no higher minimal conflict contains doom. | definitions, minimality | `Zora/Blocker.lean` |
| ZR-T20 | CORE | Doom/information split of unavoidable failure mass. | ZR-T18, ZR-T19 | `Zora/Blocker.lean` |
| ZR-T21 | CORE | Every conflict yields the valid success inequality `∑_{ξ∈C} xξ ≤ |C|-1`. | conflict definition | `Zora/Blocker.lean` |
| ZR-T22 | CORE | Rational conflict packing gives a lower bound on unavoidable failure and therefore an upper on success. | ZR-T17, finite double sum | `Zora/Blocker.lean` |
| ZR-T23 | GEOMETRIC | Salvation corner equals the coordinatewise downward closure of the response polytope. | ZR-T11, ZR-T09, box-hull lemma | `Zora/SalvationCorner.lean` |
| ZR-T24 | GEOMETRIC | Response polytope and salvation corner have identical support in every nonnegative direction. | ZR-T23, or independently ZR-T12 | `Zora/SalvationCorner.lean` |

### Z1 recommended first merge

A practical first merge may prove ZR-T11–T22 and defer ZR-T23 as a named geometric target. ZR-T24 already follows combinatorially from ZR-T12 and is enough for value semantics.

---

# Tranche Z2 — policy signatures, salvation masks, and revelation

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T25 | CORE | Signature envelope is well-defined over the image of a finite policy signature. | finite nonempty signature fibers | `Zora/Signature.lean` |
| ZR-T26 | CORE | Signature upper sandwiches exact and atomwise values: `Q ≤ U_s ≤ G`. | ZR-T13 | `Zora/Signature.lean` |
| ZR-T27 | CORE | Identity signature gives exact response; unit signature gives atomwise response. | definitions | `Zora/Signature.lean` |
| ZR-T28 | CORE | Signature refinement lowers the upper. | fiber inclusion | `Zora/Signature.lean` |
| ZR-T29 | CORE | Projected salvation complex prices the signature upper by a maximum-weight face. | ZR-T12 applied to envelope columns | `Zora/SignatureSalvation.lean` |
| ZR-T30 | CORE | Refining a signature shrinks the projected salvation complex and its conflict relaxation. | ZR-T28, mask mapping | `Zora/SignatureSalvation.lean` |
| ZR-T31 | CORE | One-state salvation-mask formula: `U_s = maxγ μ{ξ | γ ∈ mask ξ}`. | ZR-T29 | `Zora/SignatureSalvation.lean` |
| ZR-T32 | CORE | Exactness criterion for a partial signature: equality with `Q` iff an attaining signature has one common completion that meets its atomwise envelope on positive support. | nonnegative deficit sum | `Zora/Signature.lean` |
| ZR-T33 | CORE | Latent partition revelation raises the upper. | finite max/sum inequality | `Zora/Revelation.lean` |
| ZR-T34 | CORE | Bivariate lattice: latent refinement raises, signature refinement lowers. | ZR-T28, ZR-T33 | `Zora/Revelation.lean` |
| ZR-T35 | CORE | Endpoint identities: coarse/id is exact; unit signature or atomic latent partition is atomwise. | ZR-T27, definitions | `Zora/Revelation.lean` |
| ZR-T36 | CORE | Common-signature equality across a partition refinement iff one signature maximizes every positive-mass child block. | nonnegative deficit sum | `Zora/Revelation.lean` |
| ZR-T37 | WITNESS | Two unary glues may each be vacuous while their pair is decisive. | fixture ZF-01 | `Zora/Fixtures.lean` |
| ZR-T38 | WITNESS | Arbitrary optimizer disagreement is not a salvation conflict. | fixture ZF-02 | `Zora/Fixtures.lean` |
| ZR-T39 | WITNESS | Physical revelation and type revelation are incomparable. | fixtures ZF-03A/B | `Zora/Fixtures.lean` |
| ZR-T40 | WITNESS | Physical/type interaction term can have either sign. | fixtures ZF-04A/B | `Zora/Fixtures.lean` |

---

# Tranche Z3 — polytope-valued Bellman process

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T41 | PROCESS | Terminal response set/polytope is a singleton. | response-tree definition | `Zora/ResponseTree.lean` |
| ZR-T42 | PROCESS | At a focal information state, response polytope is the convex hull of the union of action-child polytopes. | lawful one-action choice | `Zora/ResponseTree.lean` |
| ZR-T43 | PROCESS | At a public observation partition, response polytope is the Cartesian product of child polytopes under coordinate pasting. | public-history branch independence | `Zora/ResponseTree.lean` |
| ZR-T44 | PROCESS | Support of focal convex union is maximum of child supports. | ZR-T42, linear support | `Zora/Bellman.lean` |
| ZR-T45 | PROCESS | Support of public-branch product is sum of child supports. | ZR-T43 | `Zora/Bellman.lean` |
| ZR-T46 | PROCESS | Zora Bellman recursion: terminal dot product, focal max, public-branch sum. | ZR-T41–T45 | `Zora/Bellman.lean` |
| ZR-T47 | CORE | Merge-before-max inequality. | finite max/sum | `Zora/Bellman.lean` |
| ZR-T48 | WITNESS | Strict merge-before-max counterexample. | fixture ZF-05 | `Zora/Fixtures.lean` |
| ZR-T49 | PROCESS | Grammar restriction produces an inner continuation polytope. | ZR-T42 | `Zora/Grammar.lean` |
| ZR-T50 | PROCESS | Off-grammar regions cover the omitted focal union and support residual upper recurrences. | policy-cylinder partition | `Zora/Grammar.lean` |

### Load-bearing process hypotheses

- The current focal information state is shared across all represented atoms.
- Public observations distinguish future branches.
- Perfect recall or explicit history typing prevents later re-merging of distinct public histories.
- Stochastic environment choices are latent-tape coordinates or exact kernels whose outcomes are public observations.

---

# Tranche Z4 — normal fan, quotient, and pivotal chords

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T51 | CORE | Policy optimality region is the intersection of pairwise half-spaces. | ZR-T02 | `Zora/NormalFan.lean` |
| ZR-T52 | CORE | Inside an optimality region, the best value equals the selected policy’s linear value. | ZR-T51 | `Zora/NormalFan.lean` |
| ZR-T53 | CORE | Belief quotient: orthogonality to the response-difference span preserves every pairwise comparison and the argmax set. | finite dot-product algebra | `Zora/DecisionQuotient.lean` |
| ZR-T54 | CORE | Decision-dimension bound: `dim L ≤ min(card Ξ, card Π - 1)`. | one-base-policy spanning set | `Zora/DecisionQuotient.lean` |
| ZR-T55 | CORE | Boolean pivotal gap and mass are the signed and absolute weighted coordinates of a policy chord. | definitions | `Zora/Pivotal.lean` |
| ZR-T56 | CORE | Pairwise tie boundary is the hyperplane orthogonal to the policy chord. | ZR-T55 | `Zora/Pivotal.lean` |
| ZR-T57 | WITNESS | Beliefs differing in a response-null direction preserve the selected pairwise order. | fixture ZF-06 | `Zora/Fixtures.lean` |

The term “normal fan” may be introduced after the half-space results are proved. The algebraic comparison theorems do not require mathlib’s polyhedral fan API.

---

# Tranche Z5 — score thresholds and model belief

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T58 | CORE | Higher score threshold shrinks every policy success set, salvation complex, and salvation corner; best make value is monotone downward. | Boolean definitions | `Zora/Threshold.lean` |
| ZR-T59 | CORE | Signature score ceilings project exactly to contract salvation masks. | finite max | `Zora/Threshold.lean` |
| ZR-T60 | CORE | Augmented latent state `Ω × Θ × Tape` is an ordinary Zora response system. | currying/product equivalence | `Zora/ModelBelief.lean` |
| ZR-T61 | CORE | Point-mass type prior reproduces the corresponding fixed-environment response problem. | ZR-T60 | `Zora/ModelBelief.lean` |
| ZR-T62 | CORE | Type-separated upper dominates the mixture response. | ZR-T33 or direct max/sum | `Zora/ModelBelief.lean` |
| ZR-T63 | CORE | Zero type-fusion price iff one policy attains every positive-mass point-type optimum. | ZR-T36 | `Zora/ModelBelief.lean` |
| ZR-T64 | CORE | Full-support zero type-fusion persists under every reweighting on the same type set. | ZR-T63 | `Zora/ModelBelief.lean` |
| ZR-T65 | PROCESS | Independent hand-type factor posterior closure: observing a seat-local action multiplies only the acting factor. | finite Bayes/product algebra | `Zora/ModelFactor.lean` |
| ZR-T66 | PROCESS | Correlated-profile lift: a finite correlated type prior is represented exactly as a mixture over profile-indexed physical factors. | finite sum rearrangement | `Zora/ModelFactor.lean` |
| ZR-T67 | WITNESS | Persistent type and action-wise resampling define different processes. | fixture ZF-07 | `Zora/Fixtures.lean` |
| ZR-T68 | APPLICATION | A support-complete residual model prevents impossible-observation posterior collapse. | explicit positive likelihood assumption | later application |

---

# Tranche Z6 — fusion suffixes, dynamics, and completion

| ID | Status | Statement | Dependencies | Suggested file |
|---|---|---|---|---|
| ZR-T69 | PROCESS | Exact continuation value/policy with matching identity may replace its subtree without changing ancestor values. | ZR-T46 | `Zora/Substitution.lean` |
| ZR-T70 | PROCESS | A frontier of exact continuation receipts can be substituted simultaneously when frontier nodes are prefix-incomparable. | ZR-T69 | `Zora/Substitution.lean` |
| ZR-T71 | CORE | Deterministic iteration on a finite environment-policy set is eventually periodic. | pigeonhole principle | `Zora/Tower.lean` |
| ZR-T72 | CORE | Inner-column lower and outer-relaxation upper yield certified executable regret. | ZR-T06, outer containment | `Zora/CertifiedRegret.lean` |
| ZR-T73 | CORE | Adding columns cannot lower the executable lower; intersecting valid outer sets cannot raise the upper. | max/min monotonicity | `Zora/CertifiedRegret.lean` |
| ZR-T74 | CORE | Equality of inner and outer support in one weight direction proves the exact value in that direction without global polytope equality. | sandwich antisymmetry | `Zora/CertifiedRegret.lean` |
| ZR-T75 | CORE | Finite completeness by exhaustive policy-column enumeration. | finiteness | `Zora/Completion.lean` |
| ZR-T76 | GEOMETRIC | Finite completeness by exact outer-hull separation plus column generation. | finite polytope separation | `Zora/Completion.lean` |

---

# Conjecture ledger

| ID | Proposition | Formal treatment |
|---|---|---|
| ZR-C01 | Reachable beliefs expose few policy vertices. | Define finite-corpus count; do not assert universally. |
| ZR-C02 | Reachable response-difference dimension is small. | Define rank on a declared response-column panel. |
| ZR-C03 | Public posterior paths cross few optimality-cone boundaries. | Define crossings relative to a declared policy library first. |
| ZR-C04 | A broad fusion-free suffix exists in partnership trick-taking games. | State per game/corpus/field/contract; current trick-5 observation is empirical only. |
| ZR-C05 | Low-order salvation conflicts close most useful uppers. | Measure conflict size and upper movement. |
| ZR-C06 | Contract projection is much simpler than exact environment-action reproduction. | Compare action-class count with threshold response rank/facets. |
| ZR-C07 | A small behavioral basis plus explicit residual is sufficient for a strong base player. | Arena and support-falsification question, not pure theorem. |
| ZR-C08 | Joint physical/type fusion becomes active near the separately observed frontier. | Requires direct augmented common-optimizer census. |

---

# Recommended proof order

1. **PR Z0:** ZR-T01–T08.
2. **PR Z1a:** ZR-T11–T22.
3. **PR Z2:** ZR-T25–T40, including all small counterexamples.
4. **PR Z3:** ZR-T41–T50.
5. **PR Z4:** ZR-T51–T57.
6. **PR Z1b:** ZR-T09–T10 and ZR-T23–T24 using convex-hull infrastructure.
7. **PR Z5:** ZR-T58–T67.
8. **PR Z6:** ZR-T69–T75.
9. **Texas42 bridge:** instantiate Zora from the existing finite belief/strategic machinery.

This order proves the finite combinatorial value theory before committing to a particular convex-set representation in Lean.
