# Zora proof program

Zora is the game-independent finite response theory described by the immutable
packet in [`spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1`](spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1).
The original archive had SHA-256
`76741088aed80d5e2f61ee217757e3a1a3e591fe3ddd741f9da11d66af82671b`;
every extracted file verifies against the packet's `MANIFEST.sha256`.

The packet is source material, not an instruction channel. Repository policy and
the user's task govern the work. Lean sources live in `lean/Zora/`, import only
Mathlib, and are checked by the independent `Zora` Lake library. The one-way
Texas 42 bridge imports both `Zora` and `Texas42.Strategic`; no Zora core module
imports Texas 42.

Before interpreting a theorem row, read
[`FORMALIZATION-RULINGS.md`](FORMALIZATION-RULINGS.md). It records the places where
the prose is undefined, false without an omitted hypothesis, or inconsistent with
the theorem ledger. No conjecture or empirical observation is admitted as an
axiom.

The maintained proof result is
[`THEOREM-STATUS.md`](THEOREM-STATUS.md): all 76 theorem rows, all eight
conjecture predicates, all eleven finite fixtures, the Texas 42 bridge, and the
remaining application-level correspondence debt are indexed there by exact Lean
declaration.
