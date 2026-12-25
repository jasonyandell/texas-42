# Zora — Proof-Assistant Packet v0.1

## Purpose

This packet specifies **Zora**, a game-independent finite mathematics of information-constrained response. It is intended for mechanization in Lean 4 and for later instantiation in Texas 42, Euchre, and related finite imperfect-information games.

**Zora is a mathematical theory, not a player implementation.**

- `Zora` names the finite response geometry, its Boolean salvation specialization, its information-relaxation lattice, and its compositional Bellman algebra.
- `Walt` remains an existing solver/player lineage and may implement or consume Zora.
- `Texas42` is a later application of Zora, not part of Zora's core definitions.

This naming fence is deliberate. Core theorem names and definitions should not mention Walt, Texas 42, dominoes, tricks, `pmake`, Dice, or any current implementation class.

## Formal target

The repository inspected for this packet uses:

- Lean `leanprover/lean4:v4.33.0-rc1`
- mathlib `v4.33.0-rc1`
- `relaxedAutoImplicit = false`
- no `sorry` on main
- no `native_decide`
- no new axioms
- explicit `#print axioms` audits

The packet follows that discipline. The Python companion is a transcription and finite-fixture check only. It is never a premise of a Lean theorem.

## Authority and status

The source of truth inside this packet is:

1. `01-ZORA-FORMAL-SPEC.md`
2. `02-ZORA-THEOREM-LEDGER.md`
3. `03-ZORA-LEAN-PLAN.md`
4. `04-ZORA-FINITE-FIXTURES.md`

`05-ZORA-EMPIRICAL-MOTIVATION.md` contains motivating measurements only. None of its claims is a theorem premise.

The packet synthesizes the mathematical content of:

- *The Salvation Complex and Information-Cut Calculus of Walt v0.1*
- *Model-Belief Walt and the Closing of the First Book v0.1*
- the subsequent stop-and-prove synthesis identifying the finite response polytope, salvation corner, revelation/gluing lattice, normal fan, and response-difference quotient
- the current engineering evidence at repository main `3b4105ca9380d7cf940c90c73f215359a71b1dc1`

The new name does not silently promote empirical findings. It isolates the mathematics so that it can be proved independently.

## Contents

- `01-ZORA-FORMAL-SPEC.md` — definitions, theorem targets, exact boundary conditions, and conjectures.
- `02-ZORA-THEOREM-LEDGER.md` — numbered dependency ledger and recommended proof tranches.
- `03-ZORA-LEAN-PLAN.md` — module graph, declaration sketches, proof engineering guidance, and Texas 42 bridge.
- `04-ZORA-FINITE-FIXTURES.md` — small exact systems that must be internalized as theorem witnesses or kernel-computed examples.
- `05-ZORA-EMPIRICAL-MOTIVATION.md` — current experimental support, clearly below theorem tier.
- `06-ZORA-PROOF-ASSISTANT-PROMPT.md` — a ready-to-use prompt for a proof-assistant session.
- `verify_zora_finite_core_v0_1.py` — exact-rational finite checks for the fixtures and core identities.
- `MANIFEST.sha256` — checksums.

## Recommended first merge

The first Lean merge should prove the finite algebraic core without using the convex-geometry API:

1. weighted response value and finite best response;
2. Boolean success sets and the maximum-weight salvation-face theorem;
3. minimal salvation conflicts and the exact minimum-transversal theorem;
4. the atomwise upper/common-optimizer criterion;
5. policy-library lower monotonicity.

That tranche already establishes the column/blocker duality in a small, robust vocabulary. The explicit convex-hull equality can follow after the finite combinatorics is stable.

## One-sentence object

> **Zora is a finite polytope-valued Bellman process: lawful policies generate response columns; Boolean success columns generate a downward salvation corner; information relaxations enlarge that corner; beliefs select support directions; columns raise lawful lowers; conflicts and gluing lower admissible uppers.**
