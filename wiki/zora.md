# Zora — Finite Response Geometry

[Home](Home.md) · owns: the game-independent Zora v0.1 proof program, its
formalization rulings, theorem status, and Texas 42 bridge · Sources:
[`zora/spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1`](../zora/spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1/),
[`zora/FORMALIZATION-RULINGS.md`](../zora/FORMALIZATION-RULINGS.md),
[`zora/THEOREM-STATUS.md`](../zora/THEOREM-STATUS.md). Related:
[lean](lean.md), [proof-assistant-plan](proof-assistant-plan.md), [walt](walt.md).

Zora is the finite mathematics of choosing one policy against uncertain latent
worlds. Its primitive object is a finite response matrix: rows are latent worlds,
columns are policies, and a belief is an exact rational nonnegative weight on the
rows. Everything else in the packet—salvation sets, response polytopes,
revelation, public branching, model uncertainty, policy comparison, and certified
completion—is built from that object.

## Status

**Kernel formalization completed 2026-09-04.** The ZR-T01–ZR-T76 ledger is
realized in `lean/Zora/`, subject to the explicit statement repairs recorded in
the formalization rulings. ZR-C01–ZR-C08 remain named propositions/predicates,
not asserted theorems or axioms. All eleven finite fixtures ZF-01–ZF-11 are
internalized. The exact row-by-row classification and declaration names live in
the [theorem-status ledger](../zora/THEOREM-STATUS.md); that file is authoritative
when a prose row is conditional, definitional, or split across several lemmas.

The proof surface includes:

- finite best responses, convexity, policy and row quotients;
- salvation complexes, minimum blocker/transversal duality, conflict packings,
  response polytopes, exposed faces, and salvation corners;
- signature and physical revelation lattices, including the exact blockwise
  common-optimizer criterion;
- focal and public response trees, Bellman max/sum laws, grammar restrictions,
  and explicit response-polytope inclusions;
- policy optimality regions, decision-null quotients, pivotal chord geometry,
  and threshold monotonicity;
- conditional type kernels, model-fusion prices, persistent-type residuals,
  substitution, tower structure, certified regret, and finite completion;
- a genuine finite outer completion theorem: either add an omitted improving
  realized column or delete a spurious outer column, with a strictly decreasing
  measure and an existential finite run to exactness.

## What the mechanization changed

The packet's mathematical center survived, but Lean forced several implicit
boundaries into the statements. Restricted policy libraries must be nonempty;
scaling needs a nonnegative proof; an outer support must be finite or attained;
type kernels must be conditional rather than double-counting prior mass; public
branches require branchwise pasting; substitution is equality of the full visible
interface; policy optimality cones are not advertised as the entire normal fan;
and conjectures remain propositions. These are specification repairs, not hidden
assumptions. The complete list is in
[`FORMALIZATION-RULINGS.md`](../zora/FORMALIZATION-RULINGS.md).

One especially important repair is completion. A purported outer family made
only from realized columns would make the theorem circular. Zora instead carries
a finite nonempty candidate set that covers every realized response column but
may contain spurious columns. A support gap then exposes exactly the useful
dichotomy: add a missing real maximizer or erase a spurious outer maximizer.

## Relation to Walt and Texas 42

`Zora` imports no Texas 42 code. It is the reusable mathematical layer that says
what can be compressed, compared, revealed, bounded, and completed once a finite
response system has been supplied. It does not claim by itself that Walt's full
game mechanics or strategy generator realizes any particular response system.

The dependency goes one way through `Texas42.ZoraInstance`. The adapter proves
that existing `FinPMF` expectations are Zora weighted values, a finite Texas 42
strategy class has the same best-response value, a contract's `Makes` predicate
is the corresponding Zora threshold predicate for a supplied faithful score
table, and Zora pivotal mass is the existing pairwise expectation difference.
Constructing that score table from complete Texas 42 strategy/world mechanics is
still an application-layer obligation; the bridge does not invent it.

This separation is the promising simplification for Walt: the large game-specific
machine can remain responsible for producing faithful response columns, while a
small mathematical core can reason about only the geometry those columns induce.
The formalization proves the core's laws; it does not yet prove that Walt itself
can be reduced below any particular line count.

## Trust and reproduction

The immutable packet copy verifies against its manifest, and its Python verifier
passes 29 finite checks. Those checks are corroborating receipts only. No result
from the verifier is imported into Lean. The Zora library and its Texas 42 bridge
contain no `sorry`, `admit`, `native_decide`, or new axioms; the committed axiom
audits ask Lean's kernel for every exported theorem's dependencies.

From `lean/`, `lake build` checks both default libraries, `Texas42` and `Zora`.
`Zora/AxiomAudit.lean` and `Texas42/ZoraAxiomAudit.lean` are the two explicit
trust receipts.
