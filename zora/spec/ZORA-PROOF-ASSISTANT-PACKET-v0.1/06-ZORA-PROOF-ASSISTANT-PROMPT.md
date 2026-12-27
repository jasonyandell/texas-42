# Ready-to-use proof-assistant prompt — Zora tranche Z0/Z1

You are formalizing a new game-independent finite theory named **Zora** in Lean 4.

## Environment

Your output will be built in the existing Lake project pinned to:

```text
leanprover/lean4:v4.33.0-rc1
mathlib:v4.33.0-rc1
```

The repository’s proof discipline is binding:

- no `sorry` or `admit` in a mergeable result;
- no `native_decide`;
- no new axioms;
- theorem axiom audits with `#print axioms`;
- definitions are the trust surface;
- statement fidelity is more important than proof convenience.

## Source of truth

The attached Zora packet governs, in this order:

1. `01-ZORA-FORMAL-SPEC.md`
2. `02-ZORA-THEOREM-LEDGER.md`
3. `03-ZORA-LEAN-PLAN.md`
4. `04-ZORA-FINITE-FIXTURES.md`

`05-ZORA-EMPIRICAL-MOTIVATION.md` is not a theorem source and must not be imported as assumptions.

## Naming and dependency fence

`Zora` is the mathematical theory. `Walt` is an existing solver lineage and Texas 42 is a later application.

Core files must live under namespace `Zora` and must not import `Texas42.*`.

Do not refactor or edit `Texas42.Strategic` in this tranche.

## Assignment

Implement the first finite combinatorial tranche:

```text
Zora/FiniteResponse.lean
Zora/Quotient.lean
Zora/Salvation.lean
Zora/Blocker.lean
Zora/Fixtures.lean
Zora/AxiomAudit.lean
Zora.lean
```

Target theorem rows:

```text
ZR-T01–ZR-T08
ZR-T11–ZR-T22
```

The explicit convex-hull rows ZR-T09, ZR-T10, ZR-T23, and ZR-T24 are deferred. Do not let convex-geometry API issues weaken or delay the finite combinatorial core.

## Required definitions

Use exact nonnegative rational weights, not normalized probabilities, as the base object.

Define at least:

```text
FinWeight
total
setMass
ResponseSystem
weightedValue
bestValue
argmax
BoolResponseSystem
successSet
IsSalvationFace
IsNonface
IsConflict
HitsAllConflicts
```

A policy class and latent class are finite and nonempty where required.

## Required theorem content

Prove:

1. finite attainment of `bestValue`;
2. positive homogeneity, subadditivity, and convexity;
3. restriction to a policy library gives a monotone lower;
4. exact policy-column quotient and exact latent-row aggregation;
5. salvation faces are downward closed;
6. every salvation-face mass is bounded by the best policy mass;
7. some policy success set attains the best mass;
8. atomwise upper dominates the exact optimum;
9. equality with the atomwise upper iff one policy is atomwise optimal on every positive-mass atom;
10. every finite nonface contains a minimal conflict;
11. a failure set hits every minimal conflict iff its complement is a salvation face;
12. the exact minimum-transversal identity, expressed through lower-bound and attaining-witness theorems if direct `min` packaging is awkward;
13. doom atoms are exactly singleton conflicts;
14. higher minimal conflicts contain no doom atom;
15. every conflict yields a valid success inequality;
16. rational conflict packing lower-bounds unavoidable failure.

## Required fixtures

Internalize at least:

- ZF-01: two unary glues individually vacuous, pair decisive;
- ZF-02: optimizer disagreement is not a conflict;
- ZF-08: one three-atom higher-order conflict with exact transversal mass.

Only the blocker/common-optimizer facts need to be proved in this tranche. Signature-gluing APIs themselves belong to the next tranche.

## Definition discipline

- Prefer predicates over enumerated powersets when a theorem does not need the full enumeration.
- Use `Finset.univ \ F` for finite complements.
- Minimize over a finite family by cardinality or weight; do not invoke an unproved compactness argument.
- Keep selected maximizers as derived witnesses, not stored fields.
- Do not use an external Python `PASS` as a premise.

## Deliverable

Return:

1. complete Lean source files;
2. a brief declaration-to-ledger map;
3. `lake build` result;
4. `#print axioms` output for every exported theorem;
5. any statement that required narrowing, clearly identified as a mathematical finding rather than silently weakened.
