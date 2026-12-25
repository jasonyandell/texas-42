# Zora v0.1 formalization rulings

Status: **proof-engineering interpretation**, below Lean kernel evidence.

The packet is internally strong, but several prose targets are not well-formed
without an explicit boundary condition. These rulings preserve the intended
mathematics and make every narrowing reviewable. References are to the immutable
packet under `spec/ZORA-PROOF-ASSISTANT-PACKET-v0.1/`.

1. **Restricted libraries are nonempty.** The maximum defining a policy-library
   lower in Formal Spec §2 is undefined for an empty library. ZR-T06 therefore
   quantifies over a finite nonempty policy subtype or carries a nonemptiness
   witness.
2. **Nonnegative scaling is proof-bearing.** `FinWeight` is closed under addition,
   but not under multiplication by an arbitrary rational. ZR-T03 uses a derived
   scale operation with an explicit `0 ≤ c` premise.
3. **Outer support must exist.** Formal Spec §34 quantifies over an arbitrary outer
   set and writes `max`; an arbitrary rational set may be unbounded or fail to
   attain a maximum. ZR-T72–T74 use a supplied finite/attained upper (or an
   equivalent proved support bound). ZR-T76 must state the finite separation
   representation it actually proves.
4. **Type separation uses conditional kernels.** Formal Spec §§26–27 switches from
   a joint slice `q_mu(theta)` to `q(theta)` and would double-count type mass if the
   former were multiplied by the prior again. ZR-T61–T64 use a fixed conditional
   physical/tape kernel per type and a separate type weight; reweighting holds the
   conditional kernels fixed.
5. **Public branches require pasting closure.** ZR-T43 is false for a policy class
   that couples choices across distinguishable public branches. The response-tree
   interface carries the ledger's perfect-recall/branchwise-pasting hypothesis.
6. **Substitution is interface equality, not one scalar equality.** ZR-T69–T70
   require equality on every continuation state/weight visible to ancestors, plus
   matching latent law, utility, contract, policy class, and environment identity.
7. **Policy cones are not by themselves the whole normal fan.** ZR-T51–T52 call
   them policy optimality cones. The complete fan additionally contains cones of
   exposed faces and their intersections.
8. **Projected conflict relaxation needs a definition.** ZR-T30 first proves the
   sound complex inclusion. Any claimed polyhedral relaxation is stated only after
   defining its box constraints and conflict inequalities; minimal-conflict
   hypergraphs are not assumed monotone under refinement.
9. **ZF-07 fixes the omitted kernels.** Type A deterministically emits the A-like
   action at both steps and type B never does. The witness then compares one
   persistent uniform draw (`1/2`) with two independent uniform draws (`1/4`).
10. **Plan omissions follow the ledger.** `Quotient.lean` is included for ZR-T07–T08,
    and `Completion.lean` is included for ZR-T75–T76. ZF-08–ZF-11 are formalized
    even though the ledger omitted dedicated witness rows.
11. **Conjectures remain propositions, not theorems.** ZR-C01–ZR-C08 may be named
    as corpus-indexed definitions later. No universal claim is asserted and none
    is an assumption of the proved library.

