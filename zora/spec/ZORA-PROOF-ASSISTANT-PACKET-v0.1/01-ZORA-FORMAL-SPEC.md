# Zora — Finite Response Geometry for Information-Constrained Decision Processes

## Formal mathematical specification v0.1

## 0. Scope and conventions

Zora begins with a finite decision problem after every exogenous random choice needed to make execution deterministic has been placed in the latent atom. A latent atom may therefore include a physical world, persistent behavioral types, and a random tape:

\[
\xi=(\omega,\theta,z)\in\Xi.
\]

The static core requires only:

- a finite nonempty latent set \(\Xi\);
- a finite nonempty set \(\Pi\) of lawful deterministic policies;
- a response function
  \[
  u:\Pi\times\Xi\to\mathbb Q;
  \]
- a nonnegative finite weight
  \[
  \mu:\Xi\to\mathbb Q_{\ge0}.
  \]

The weight need not be normalized. Define

\[
Z_\mu=\sum_{\xi\in\Xi}\mu_\xi.
\]

When \(Z_\mu>0\), the corresponding probability belief is

\[
b_\xi=\mu_\xi/Z_\mu.
\]

The unnormalized formulation is primary because it matches exact integer-mass dynamic programs and avoids division inside recurrences.

For policy \(\rho\in\Pi\), define its response vector

\[
v_\rho\in\mathbb Q^\Xi,
\qquad
v_\rho(\xi)=u(\rho,\xi),
\]

its weighted response mass

\[
M_\mu(\rho)=\langle\mu,v_\rho\rangle
=\sum_{\xi\in\Xi}\mu_\xi u(\rho,\xi),
\]

and the exact information-constrained optimum

\[
\boxed{
Q_\mu=\max_{\rho\in\Pi}M_\mu(\rho).
}
\]

For normalized \(b\), write \(Q(b)=Q_b\). For a Boolean contract objective, \(Q(b)\in[0,1]\) is the best attainable make probability.

### Boundary conditions

1. The policy class is fixed for one Zora system.
2. Every \(\rho\in\Pi\) is lawful and information-consistent.
3. The same policy is used across latent atoms that the decision maker cannot distinguish.
4. Any stochastic field or policy randomness used in evaluation is part of \(\xi\), or is integrated into an exact rational response value.
5. Changing the contract, utility, field semantics, admissible policy class, or latent law creates a different Zora system unless an explicit transport theorem applies.

---

# Part I — Static response geometry

## 1. The response polytope

Define the finite response set

\[
\mathcal V=\{v_\rho:\rho\in\Pi\}
\]

and the response polytope

\[
\boxed{
\mathcal R=\operatorname{conv}_{\mathbb Q}(\mathcal V)
\subseteq\mathbb Q^\Xi.
}
\]

### Zora theorem target 1.1 — support representation

For every weight \(\mu\),

\[
\boxed{
Q_\mu
=
\max_{x\in\mathcal R}\langle\mu,x\rangle.
}
\]

The maximum of a linear functional over a finite convex hull is attained at a generating response vector. Therefore randomized mixtures over deterministic policies cannot improve the expected-response optimum.

### Corollary 1.2 — positive homogeneity

For \(c\ge0\),

\[
Q_{c\mu}=cQ_\mu.
\]

### Corollary 1.3 — subadditivity and convexity

For nonnegative weights \(\mu,\nu\),

\[
Q_{\mu+\nu}\le Q_\mu+Q_\nu.
\]

For normalized beliefs \(b_0,b_1\) and \(\lambda\in[0,1]\),

\[
\boxed{
Q(\lambda b_0+(1-\lambda)b_1)
\le
\lambda Q(b_0)+(1-\lambda)Q(b_1).
}
\]

Thus exact best-response value is convex and piecewise linear in belief.

## 2. Policy columns and inner approximations

For a finite policy library \(\mathcal L\subseteq\Pi\), define

\[
\mathcal R^-_{\mathcal L}
=
\operatorname{conv}\{v_\rho:\rho\in\mathcal L\}
\]

and

\[
L_{\mathcal L}(\mu)
=
\max_{\rho\in\mathcal L}\langle\mu,v_\rho\rangle.
\]

Then

\[
\boxed{
L_{\mathcal L}(\mu)\le Q_\mu.
}
\]

If \(\mathcal L\subseteq\mathcal L'\), then

\[
L_{\mathcal L}(\mu)\le L_{\mathcal L'}(\mu).
\]

If an attaining policy is materialized, this lower is executable. If only existence inside a restricted policy class has been proved, it is a proof lower but not yet an executable recommendation.

## 3. Exact row and column quotients

### Policy quotient

Define

\[
\rho\sim_\Pi\rho'
\iff
v_\rho=v_{\rho'}.
\]

Replacing \(\Pi\) by the quotient of distinct response vectors leaves \(\mathcal R\) and every \(Q_\mu\) unchanged.

### Latent-row quotient

Suppose \(q:\Xi\to J\) and a reduced response \(\bar u:\Pi\times J\to\mathbb Q\) satisfy

\[
u(\rho,\xi)=\bar u(\rho,q(\xi))
\quad
\forall\rho,\xi.
\]

Define aggregated weights

\[
\bar\mu_j=\sum_{\xi:q(\xi)=j}\mu_\xi.
\]

Then

\[
\boxed{
Q_\mu(u)=Q_{\bar\mu}(\bar u).
}
\]

This is exact latent-state aggregation. It is not enough for two atoms to look strategically similar; every policy response must agree, or a weaker application-specific quotient theorem must be proved.

---

# Part II — Boolean specialization: salvation geometry

Assume from this point through Part IV that

\[
u(\rho,\xi)\in\{0,1\}.
\]

## 4. Success sets and the salvation complex

For policy \(\rho\), define its success set

\[
S_\rho=\{\xi:u(\rho,\xi)=1\}.
\]

Define the salvation complex

\[
\boxed{
\mathcal K
=
\{T\subseteq\Xi:\exists\rho\in\Pi,
T\subseteq S_\rho\}.
}
\]

Equivalently, \(T\in\mathcal K\) iff one lawful policy succeeds on every atom in \(T\). The family \(\mathcal K\) is downward closed.

For \(T\subseteq\Xi\), write

\[
\mu(T)=\sum_{\xi\in T}\mu_\xi.
\]

### Zora theorem target 4.1 — maximum-weight salvation face

\[
\boxed{
Q_\mu
=
\max_{T\in\mathcal K}\mu(T).
}
\]

Proof route: every \(T\in\mathcal K\) lies inside some \(S_\rho\), while every \(S_\rho\) itself belongs to \(\mathcal K\).

## 5. The salvation corner

Define

\[
\boxed{
\mathcal C
=
\operatorname{conv}
\{\mathbf1_T:T\in\mathcal K\}.
}
\]

Define the coordinatewise downward closure of the response polytope:

\[
\downarrow\mathcal R
=
\{x\in[0,1]^\Xi:
\exists y\in\mathcal R,
\ x\le y\text{ coordinatewise}\}.
\]

### Zora theorem target 5.1 — corner/downward-response equivalence

\[
\boxed{
\mathcal C=\downarrow\mathcal R.
}
\]

Proof route:

- If \(T\subseteq S_\rho\), then \(\mathbf1_T\le v_\rho\); convexity gives \(\mathcal C\subseteq\downarrow\mathcal R\).
- Conversely, if \(x\le\sum_j\lambda_jv_{\rho_j}\), distribute each coordinate of \(x\) among the available capacities \(\lambda_jv_{\rho_j}(\xi)\). This gives \(x=\sum_j\lambda_jz_j\) with \(0\le z_j\le v_{\rho_j}\). Each box \([0,v_{\rho_j}]\) is the convex hull of incidence vectors of subsets of \(S_{\rho_j}\), hence lies in \(\mathcal C\).

### Corollary 5.2 — identical support values in nonnegative directions

For \(\mu\ge0\),

\[
\boxed{
\max_{x\in\mathcal C}\langle\mu,x\rangle
=
\max_{x\in\mathcal R}\langle\mu,x\rangle
=
Q_\mu.
}
\]

The response polytope and salvation corner differ as sets but define the same Zora value in every belief direction.

## 6. Atomwise upper and common optimizers

Define the atomwise envelope

\[
g(\xi)=\max_{\rho\in\Pi}u(\rho,\xi)
\]

and the atomwise-revealed upper mass

\[
\boxed{
G_\mu=\sum_{\xi}\mu_\xi g(\xi).
}
\]

In a game application this is the fully latent-informed or “God” upper.

Always

\[
Q_\mu\le G_\mu.
\]

### Zora theorem target 6.1 — zero atomwise-revelation price

Assume \(\mu_\xi>0\) on the declared support. Then

\[
\boxed{
Q_\mu=G_\mu
\iff
\exists\rho^\star\in\Pi:
\ u(\rho^\star,\xi)=g(\xi)
\quad\forall\xi\in\operatorname{supp}\mu.
}
\]

For Boolean utility, \(\rho^\star\) succeeds on every individually saveable positive-mass atom.

Define the atomwise revelation price

\[
\Phi_{\mathrm{atom}}(\mu)=G_\mu-Q_\mu\ge0.
\]

A zero at a full-support weight is stable under every reweighting over the same atom support because the same common optimizer remains atomwise optimal.

---

# Part III — Salvation conflicts and the blocker dual

## 7. Minimal conflicts

A salvation conflict is an inclusion-minimal nonface of \(\mathcal K\):

\[
C\subseteq\Xi,
\qquad
C\notin\mathcal K,
\qquad
C'\in\mathcal K
\quad\forall C'\subsetneq C.
\]

Let \(\mathcal H\) be the finite hypergraph of all salvation conflicts.

For policy \(\rho\), define its failure set

\[
F_\rho=\Xi\setminus S_\rho.
\]

Every \(F_\rho\) intersects every conflict.

### Zora theorem target 7.1 — blocker equivalence

For any \(F\subseteq\Xi\),

\[
\boxed{
F\cap C\ne\varnothing
\quad\forall C\in\mathcal H
\iff
\Xi\setminus F\in\mathcal K.
}
\]

The nontrivial direction uses finiteness: if \(\Xi\setminus F\notin\mathcal K\), it contains an inclusion-minimal nonface disjoint from \(F\).

### Zora theorem target 7.2 — exact minimum-transversal identity

\[
\boxed{
Z_\mu-Q_\mu
=
\min
\left\{
\mu(F):
F\cap C\ne\varnothing
\quad\forall C\in\mathcal H
\right\}.
}
\]

For normalized beliefs,

\[
1-Q(b)=\tau_b(\mathcal H),
\]

the minimum belief mass of a transversal of the salvation-conflict hypergraph.

## 8. Doom as the singleton blocker

Define

\[
D=\{\xi:g(\xi)=0\}.
\]

Then

\[
\boxed{
\xi\in D
\iff
\{\xi\}\in\mathcal H.
}
\]

No higher-order minimal conflict contains a doomed atom. Let

\[
\mathcal H_{\ge2}=\{C\in\mathcal H:|C|\ge2\}.
\]

Then the unavoidable failure mass decomposes into physical doom plus information conflict:

\[
\boxed{
Z_\mu-Q_\mu
=
\mu(D)
+
\min\left\{
\mu(F):
F\subseteq\Xi\setminus D,
\ F\cap C\ne\varnothing
\ \forall C\in\mathcal H_{\ge2}
\right\}.
}
\]

Doom is not a separate geometry. It is the size-one part of the blocker.

## 9. Conflict inequalities and packing bounds

For any feasible success vector \(x=\mathbf1_T\) with \(T\in\mathcal K\), every conflict \(C\in\mathcal H\) satisfies

\[
\boxed{
\sum_{\xi\in C}x_\xi\le |C|-1.
}
\]

The same inequality holds throughout \(\mathcal C\).

Let \(\mathcal H'\subseteq\mathcal H\) be any verified conflict family. Let nonnegative rational charges \(\lambda_C\) satisfy

\[
\sum_{C\in\mathcal H':\xi\in C}\lambda_C
\le
\mu_\xi
\quad\forall\xi.
\]

### Zora theorem target 9.1 — conflict-packing upper

\[
\boxed{
\sum_{C\in\mathcal H'}\lambda_C
\le
Z_\mu-Q_\mu.
}
\]

Therefore

\[
\boxed{
Q_\mu
\le
Z_\mu-
\sum_{C\in\mathcal H'}\lambda_C.
}
\]

This is weak duality and requires no linear-programming duality theorem. A fractional transversal LP or stronger facets may tighten the outer corner, but ordinary conflict inequalities need not describe the full convex hull fractionally.

---

# Part IV — Signature gluing, salvation masks, and latent revelation

This part gives one common formalism for doom, salvation masks, partial policy gluing, physical-world revelation, behavioral-type revelation, and full atomwise revelation.

## 10. Policy signatures

Let

\[
s:\Pi\to\Gamma
\]

be a finite policy signature. Only signatures in \(\operatorname{im}s\) are used.

Examples:

- `unit` signature: all policies have the same signature; no policy coordinate is glued.
- identity signature: the entire policy is glued; this is exact information consistency.
- action at one information state.
- actions at a finite selected set of information states.
- a finite partial prescription or policy grammar coordinate.

For \(\gamma\in\operatorname{im}s\), define its envelope response

\[
\boxed{
e^s_\gamma(\xi)
=
\max_{\rho:s(\rho)=\gamma}u(\rho,\xi).
}
\]

This permits a different completion policy at each latent atom while requiring the same shared signature \(\gamma\).

Define the signature-relaxed response polytope

\[
\boxed{
\mathcal R_s
=
\operatorname{conv}
\{e^s_\gamma:\gamma\in\operatorname{im}s\}.
}
\]

and its coarse-latent upper

\[
\boxed{
U_s(\mu)
=
\max_{\gamma\in\operatorname{im}s}
\langle\mu,e^s_\gamma\rangle.
}
\]

Always

\[
Q_\mu\le U_s(\mu)\le G_\mu.
\]

### Endpoints

For identity signature,

\[
\boxed{U_{\mathrm{id}}(\mu)=Q_\mu.}
\]

For unit signature,

\[
\boxed{U_{\mathbf1}(\mu)=G_\mu.}
\]

Thus partial gluing is a monotone path from atomwise revelation to exact information consistency.

## 11. Signature refinement

Say \(s_f\) refines \(s_c\) if there exists \(q\) such that

\[
s_c=q\circ s_f.
\]

The fine signature fixes at least as much of the policy.

### Zora theorem target 11.1 — gluing monotonicity

If \(s_f\) refines \(s_c\), then

\[
\boxed{
U_{s_f}(\mu)\le U_{s_c}(\mu).
}
\]

Proof route: each fiber of \(s_f\) is contained in one fiber of \(s_c\), hence its coordinatewise envelope is no larger.

## 12. Projected salvation complexes

For Boolean response, define the salvation mask of atom \(\xi\) under signature \(s\):

\[
\boxed{
A^s_\xi
=
\{\gamma\in\operatorname{im}s:
\exists\rho,
\ s(\rho)=\gamma,
\ u(\rho,\xi)=1\}.
}
\]

Define the projected salvation complex

\[
\boxed{
\mathcal K_s
=
\{T\subseteq\Xi:
\exists\gamma,
\ \gamma\in A^s_\xi
\ \forall\xi\in T\}.
}
\]

A face is a set of atoms that can all be saved while sharing one signature, although different completion policies may be used atom by atom.

### Zora theorem target 12.1 — projected maximum-weight face

\[
\boxed{
U_s(\mu)
=
\max_{T\in\mathcal K_s}\mu(T).
}
\]

The projected salvation corner

\[
\mathcal C_s
=
\operatorname{conv}
\{\mathbf1_T:T\in\mathcal K_s\}
\]

is the downward closure of \(\mathcal R_s\).

If \(s_f\) refines \(s_c\), then

\[
\mathcal K_{s_f}\subseteq\mathcal K_{s_c}
\]

and the upper decreases.

### Special cases

- Unit signature: each non-doomed atom has the sole signature, so the only minimal projected conflicts are singleton doom atoms.
- One-information-state action signature: \(A^s_\xi\) is the ordinary salvation mask over legal actions.
- Full policy identity: \(\mathcal K_s=\mathcal K\), and projected conflicts are the complete salvation conflicts.

Thus doom, salvation masks, and higher-order gluing are different signature levels of one blocker geometry.

## 13. Latent revelation partitions

Let \(\mathscr P\) be a finite partition of \(\Xi\). The policy selector is told the partition block before choosing a shared signature.

Define

\[
\boxed{
U_{\mathscr P,s}(\mu)
=
\sum_{C\in\mathscr P}
\max_{\gamma\in\operatorname{im}s}
\sum_{\xi\in C}
\mu_\xi e^s_\gamma(\xi).
}
\]

Equivalently, define the outer response polytope

\[
\boxed{
\mathcal R_{\mathscr P,s}
=
\prod_{C\in\mathscr P}
\operatorname{proj}_C(\mathcal R_s),
}
\]

under the canonical identification of disjoint coordinate blocks. Then

\[
U_{\mathscr P,s}(\mu)
=
h_{\mathcal R_{\mathscr P,s}}(\mu).
\]

### Zora theorem target 13.1 — revelation monotonicity

If \(\mathscr P_f\) refines \(\mathscr P_c\), then

\[
\boxed{
U_{\mathscr P_c,s}(\mu)
\le
U_{\mathscr P_f,s}(\mu).
}
\]

More revealed latent information can only raise an admissible upper.

### Zora theorem target 13.2 — bivariate lattice

If \(\mathscr P_f\) refines \(\mathscr P_c\) and \(s_f\) refines \(s_c\), then

\[
U_{\mathscr P_c,s_f}
\le
U_{\mathscr P_f,s_f}
\le
U_{\mathscr P_f,s_c},
\]

and

\[
U_{\mathscr P_c,s_f}
\le
U_{\mathscr P_c,s_c}
\le
U_{\mathscr P_f,s_c}.
\]

Latent revelation enlarges the relaxation. Policy gluing shrinks it.

### Endpoints

Let \(\mathscr P_\bot=\{\Xi\}\) be the coarse partition and \(\mathscr P_\top\) the atomic partition.

\[
\boxed{
U_{\mathscr P_\bot,\mathrm{id}}=Q_\mu.
}
\]

\[
\boxed{
U_{\mathscr P,\mathbf1}=G_\mu
\quad\text{for every }\mathscr P.
}
\]

\[
\boxed{
U_{\mathscr P_\top,s}=G_\mu
\quad\text{for every }s.
}
\]

### Application slices

If \(\Xi=\Omega\times\Theta\):

- partition by \(\omega\), with identity signature, gives physical-world revelation;
- partition by \(\theta\), with identity signature, gives behavioral-type separation;
- atomic partition gives joint revelation;
- coarse partition plus a partial-policy signature gives gluing without latent revelation.

There is no general order between physical-world revelation and behavioral-type revelation.

## 14. Common-optimizer equality

Fix a coarse latent block \(C\) split into finer blocks \(D\). For fixed signature \(s\), define

\[
F_D(\gamma)
=
\sum_{\xi\in D}\mu_\xi e^s_\gamma(\xi).
\]

### Zora theorem target 14.1 — zero revelation price inside a block

Assume every relevant finer block has positive mass. Then

\[
\sum_D\max_\gamma F_D(\gamma)
=
\max_\gamma\sum_DF_D(\gamma)
\]

iff there exists one signature \(\gamma_C\) that maximizes \(F_D\) for every finer block \(D\subseteq C\).

This specializes to:

- God-tightness: one policy is atomwise optimal on every positive-mass atom;
- zero model-fusion price: one policy is optimal against every positive-mass behavioral type;
- zero physical-world fusion price: one policy is optimal in every positive-mass physical-world block.

### Zora theorem target 14.2 — exactness of a partial signature

For coarse latent partition, \(U_s(\mu)=Q_\mu\) iff there exist a signature \(\gamma^\star\) and one policy \(\rho^\star\) in its fiber such that:

1. \(\gamma^\star\) attains \(U_s(\mu)\);
2. for every positive-mass atom,
   \[
   u(\rho^\star,\xi)=e^s_{\gamma^\star}(\xi).
   \]

That policy is one common completion of the optimistically fused signature.

## 15. Necessary counterexample boundaries

### Unary glues can be jointly necessary

There is no general diminishing-returns law. Two one-coordinate glues can each have zero effect while their pair closes the entire gap. Therefore a sound scheduler may need short macro-coalitions of glues.

### Optimizer disagreement is not a conflict

Selecting different arbitrary atomwise maximizing policies does not prove incompatibility. A conflict requires the intersection of the relevant salvation sets or signature masks to be empty.

### Physical and behavioral fusion prices do not add

For \(\Xi=\Omega\times\Theta\), define

\[
\Delta_{\mathrm{int}}
=
U_{\Omega\Theta}-U_\Omega-U_\Theta+Q.
\]

The interaction can be positive or negative. Separate physical and behavioral prices must not be added unless an additional theorem establishes the required independence or modularity.

---

# Part V — Polytope-valued Bellman algebra

The static response matrix can itself be generated compositionally by a finite imperfect-information process.

## 16. Abstract response tree

A Zora response tree over a finite latent support has three node forms.

1. **Terminal:** one response vector \(r\).
2. **Focal decision:** one legal action must be selected for the entire current information state.
3. **Public observation:** the fixed environment partitions latent atoms by an observed public outcome; after observing the outcome, future policies on distinct branches may be chosen independently.

All stochasticity must already be in the latent atom, so a public observation is a deterministic function of the current atom and history.

Let \(\mathcal R_B\) be the response polytope of all lawful continuation policies from node \(B\).

## 17. Terminal, focal, and public-branch operations

### Zora theorem target 17.1 — terminal singleton

At a terminal node,

\[
\boxed{
\mathcal R_B=\{r_B\}.
}
\]

### Zora theorem target 17.2 — focal convex union

If \(B_a\) is the child after legal focal action \(a\), with every child response pulled back to the same current latent coordinate space, then

\[
\boxed{
\mathcal R_B
=
\operatorname{conv}
\left(
\bigcup_{a\in A(B)}\mathcal R_{B_a}
\right).
}
\]

A pure policy selects one action at this information state. Convexification represents mixtures but does not improve a linear objective.

### Zora theorem target 17.3 — public-branch Cartesian product

Suppose the fixed environment partitions current atoms into public branches

\[
\Xi_B=\dot\bigcup_{o\in O}\Xi_{B_o}.
\]

Then, under canonical coordinate pasting,

\[
\boxed{
\mathcal R_B
=
\prod_{o\in O}\mathcal R_{B_o}.
}
\]

The public observation distinguishes the branches, so continuation policies may be chosen independently on them.

## 18. Bellman recursion as support-function algebra

The support function satisfies

\[
h_{\operatorname{conv}(\cup_aP_a)}(\mu)
=
\max_a h_{P_a}(\mu)
\]

and, on disjoint coordinate blocks,

\[
h_{\prod_oP_o}(\mu)
=
\sum_o h_{P_o}(\mu|_{\Xi_o}).
\]

Therefore:

### Zora theorem target 18.1 — support-function Bellman recursion

\[
\boxed{
Q_B(\mu)
=
\begin{cases}
\langle\mu,r_B\rangle,
& B\text{ terminal},\\[4pt]
\max_{a\in A(B)}Q_{B_a}(\mu),
& B\text{ focal},\\[8pt]
\sum_oQ_{B_o}(\mu|_{\Xi_o}),
& B\text{ public observation}.
\end{cases}
}
\]

The familiar `max`/`sum` recursion is the support-function image of alternating convex-hull and Cartesian-product operations.

## 19. Merge before max

If two hidden cells produce the same public observation, the focal player cannot distinguish them. They belong to one branch coordinate block and must be merged before the next focal convex-hull operation.

Taking separate maxima replaces one shared policy choice with a Cartesian product of independent choices and enlarges the response polytope. This is strategy fusion.

### Zora theorem target 19.1 — merge-before-max inequality

For nonnegative weights and child values \(f_x(C)\),

\[
\boxed{
\max_x\sum_C f_x(C)
\le
\sum_C\max_x f_x(C).
}
\]

Equality requires a common maximizing action on every positive-mass cell, or an equivalent common-optimizer condition.

## 20. Grammars and residual policy regions

A policy grammar replaces the full action set at selected focal nodes with a subset. At the polytope level it replaces a focal convex union by a smaller union, hence produces an inner polytope.

Off-grammar continuations are the omitted components of the union. Their exact or bounded support values provide residual uppers.

This is the dynamic form of the static column-and-cut sandwich.

---

# Part VI — Belief geometry and the normal fan

## 21. Optimality cones

For policy \(\rho\), define its optimality cone

\[
\boxed{
N_\rho
=
\left\{
\mu:\langle\mu,v_\rho-v_{\rho'}\rangle\ge0
\quad\forall\rho'\in\Pi
\right\}.
}
\]

These cones form the normal fan of the response polytope, restricted in applications to the nonnegative weight cone or probability simplex.

Inside one cone, \(\rho\) remains optimal and the value is linear:

\[
Q_\mu=\langle\mu,v_\rho\rangle.
\]

A policy change can occur only on a tie hyperplane

\[
\langle\mu,v_\rho-v_{\rho'}\rangle=0.
\]

## 22. Response-difference quotient

Define the response-difference subspace

\[
\boxed{
L
=
\operatorname{span}_{\mathbb Q}
\{v_\rho-v_{\rho'}:\rho,\rho'\in\Pi\}.
}
\]

### Zora theorem target 22.1 — belief quotient

If

\[
\mu-\nu\in L^\perp,
\]

then every pairwise policy comparison is unchanged:

\[
\langle\mu,v_\rho-v_{\rho'}\rangle
=
\langle\nu,v_\rho-v_{\rho'}\rangle.
\]

Therefore the complete argmax set is identical under \(\mu\) and \(\nu\).

Action choice depends only on the projection of the weight onto \(L\).

Define the decision dimension

\[
\boxed{
d_{\mathrm{dec}}=\dim L.
}
\]

### Zora theorem target 22.2 — elementary dimension bound

For finite \(\Pi\) and \(\Xi\),

\[
\boxed{
d_{\mathrm{dec}}
\le
\min\{|\Xi|,|\Pi|-1\}.
}
\]

Use one base policy: every difference lies in the span of \(v_\rho-v_{\rho_0}\).

## 23. Pivotal geometry as policy-chord geometry

For two Boolean policies \(\rho,\rho'\), define their chord

\[
d=v_\rho-v_{\rho'}\in\{-1,0,1\}^\Xi.
\]

Let

\[
B=\sum_{\xi:d_\xi=1}\mu_\xi,
\qquad
H=\sum_{\xi:d_\xi=-1}\mu_\xi.
\]

Then

\[
\boxed{g=B-H=\langle\mu,d\rangle,}
\]

\[
\boxed{q=B+H=\langle\mu,|d|\rangle.}
\]

For \(q>0\), define \(\tau=g/q\), so

\[
\boxed{g=q\tau.}
\]

The pivotal set is the coordinate support of a policy chord. The pairwise decision boundary is a normal-fan hyperplane.

---

# Part VII — Score and contract filtration

## 24. Score response

Let

\[
s:\Pi\times\Xi\to\{0,1,\ldots,M\}
\]

be a finite integer score. For contract threshold \(c\), define

\[
u_c(\rho,\xi)=\mathbf1\{s(\rho,\xi)\ge c\}.
\]

If \(c\le c'\), then

\[
u_{c'}(\rho,\xi)\le u_c(\rho,\xi)
\]

for every policy and atom.

### Zora theorem target 24.1 — threshold filtration

\[
\boxed{
\mathcal K_{c'}\subseteq\mathcal K_c,
\qquad
\mathcal C_{c'}\subseteq\mathcal C_c,
\qquad
Q_{c'}(\mu)\le Q_c(\mu).
}
\]

This nesting is valid only while the policy responses themselves are evaluated under fixed semantics. If the environment changes behavior with the contract, the contract change creates a new response system.

## 25. Signature score ceilings

For policy signature \(s_0:\Pi\to\Gamma\), define

\[
\boxed{
C^{s_0}_\gamma(\xi)
=
\max_{\rho:s_0(\rho)=\gamma}s(\rho,\xi).
}
\]

Then the contract-level salvation mask is

\[
\boxed{
A^{s_0,c}_\xi
=
\{\gamma:C^{s_0}_\gamma(\xi)\ge c\}.
}
\]

This one score-ceiling tensor yields:

- unit signature: atomwise optimistic score and doom;
- one-state action signature: action-indexed salvation masks;
- multi-state signature: joint masks;
- identity signature: exact policy score matrix.

Exact score computation is unnecessary when a verified upper is already below \(c\), or a verified lower already reaches \(c\).

---

# Part VIII — Persistent behavioral types

## 26. Augmented model belief

Let

\[
\Xi=\Omega\times\Theta\times Z,
\]

where \(\Theta\) is a finite persistent behavioral-type profile and \(Z\) is an optional fixed tape.

A policy response vector is still simply

\[
v_\rho(\omega,\theta,z).
\]

All static Zora theorems apply unchanged.

### Zora theorem target 26.1 — augmented-state reduction

Any finite response problem with persistent latent behavioral type is an ordinary Zora system on \(\Xi\). No new optimization theorem is needed.

## 27. Point-mass parity and separated type upper

For point type \(\theta\), define

\[
q_\mu(\theta)
=
\max_\rho
\sum_{\omega,z}\mu(\omega,\theta,z)u(\rho,\omega,\theta,z).
\]

A point-mass type belief reproduces the corresponding fixed-field response problem exactly.

For type prior \(\nu\), the type-separated upper is

\[
\boxed{
U^{\mathrm{sep}}(\nu)
=
\sum_\theta\nu_\theta q(\theta).
}
\]

This is \(U_{\mathscr P_\Theta,\mathrm{id}}\): the selector is told the type block before selecting a full policy.

### Zora theorem target 27.1 — separated upper

\[
\boxed{
Q(\nu)\le U^{\mathrm{sep}}(\nu).
}
\]

### Zora theorem target 27.2 — zero model-fusion price

Assume positive prior on the declared type support. Then

\[
\boxed{
Q(\nu)=U^{\mathrm{sep}}(\nu)
}
\]

iff one lawful policy attains the point-mass optimum for every positive-mass type.

### Corollary 27.3 — full-support reweighting invariance

If equality holds at one full-support prior, the same common policy proves equality under every other prior over the same type set.

## 28. Persistent posterior update

For a public action \(a\) by modeled seat \(r\), let

\[
K_r(a\mid H_r,\theta_r,h)
\]

be the exact action likelihood under private hand \(H_r\), persistent type \(\theta_r\), and public history \(h\).

### Independent seat-type factorization

Assume an unnormalized belief of the form

\[
W_h(\vec H,\vec\theta)
=
\mathbf1\{\text{disjoint legal cover}\}
\prod_r\phi_{r,h}(H_r,\theta_r).
\]

After observing action \(a\) by seat \(r\), define

\[
\phi_{r,ha}(H,\theta)
=
\phi_{r,h}(H,\theta)
K_r(a\mid H,\theta,h),
\]

and leave every other factor unchanged.

### Zora theorem target 28.1 — hand-type posterior closure

The exact unnormalized posterior retains the same factorized form, with only the acting seat’s factor multiplied by the likelihood.

### Correlated types

A correlated type-profile prior is not generally a product of seat factors. It remains finite Zora mathematics by either:

1. using the complete profile \(\theta\) as one latent coordinate and maintaining a mixture of factor beliefs; or
2. introducing a finite global convention variable \(\kappa\) such that seat types are conditionally factorized given \(\kappa\).

No independence assumption may be inserted merely to obtain product factors.

## 29. Persistence is not action-wise resampling

A persistent type is sampled once for the relevant scope and updated by Bayes as observations arrive. Resampling a type independently at every action defines a different latent process.

A two-step witness: under a uniform persistent binary type, the event “both public actions are A-like” has probability \(1/2\); under independent action-wise resampling it has probability \(1/4\).

This distinction should be a theorem witness or a definitional non-equivalence, not an implementation comment.

## 30. Residual behavioral support

A finite type library can be falsified by an observed legal action outside every represented type’s support. A support-complete model therefore needs either:

- a residual stochastic type assigning positive likelihood to every legal action; or
- a credal/local envelope explicitly containing all unmodeled legal behavior.

The residual must exist before observation. Adding it after an impossible observation is model repair, not Bayesian conditioning.

This is an application design obligation rather than a theorem of the static core.

---

# Part IX — Fusion suffixes, substitution, and dynamics

## 31. Exact continuation substitution

At a continuation node \(B\), suppose one has:

- an exact value \(Q_B\);
- a materialized lawful policy attaining it;
- identities matching latent law, utility, contract, policy class, and environment semantics.

### Zora theorem target 31.1 — Bellman substitution

Replacing the complete subtree below \(B\) by the exact value and extracted policy leaves every ancestor value unchanged.

The theorem is ordinary backward induction. The identity premises are load-bearing.

## 32. Fusion-free regions

A node is atomwise tight if

\[
Q_B=G_B
\]

with a common optimizer witness on all positive-mass atoms.

A region is fusion-free when every reachable node in the region is atomwise tight under the declared semantics. A measured corpus frontier is not a theorem of a universal horizon.

A fusion-free suffix can be substituted into earlier recursions and may collapse a large imperfect-information tail into exact continuation values.

## 33. Best-response dynamics

Let \(\mathfrak F\) be a finite set of deterministic environment policies and let

\[
T:\mathfrak F\to\mathfrak F
\]

be a deterministic best-response constructor with all tie rules and budgets included in its identity.

### Zora theorem target 33.1 — eventual periodicity

For every \(F_0\in\mathfrak F\), the sequence

\[
F_{n+1}=T(F_n)
\]

is eventually periodic.

This proves detectability of fixed points and cycles. It does not prove convergence to an equilibrium or monotone improvement.

---

# Part X — Inner/outer solution and certified regret

## 34. Outer approximations

Let \(\mathcal O\) be any set satisfying

\[
\mathcal R\subseteq\mathcal O.
\]

Define

\[
U_\mathcal O(\mu)=\max_{x\in\mathcal O}\langle\mu,x\rangle.
\]

Then

\[
Q_\mu\le U_\mathcal O(\mu).
\]

Outer sets may come from:

- atomwise revelation;
- partial signatures;
- latent partitions;
- verified salvation conflicts;
- score ceilings;
- residual Bellman envelopes;
- field-transfer inequalities;
- combinations and intersections of the above.

The intersection of valid outer sets is valid and can only lower the support upper.

## 35. Certified executable regret

Let \(\widehat\rho\) be a materialized lawful policy with valid lower value \(L_{\mathrm{exec}}\le M_\mu(\widehat\rho)\). Let \(U\ge Q_\mu\) be any valid upper.

Then

\[
\boxed{
0
\le
Q_\mu-M_\mu(\widehat\rho)
\le
U-L_{\mathrm{exec}}.
}
\]

Define

\[
\boxed{
\Gamma_{\mathrm{exec}}=U-L_{\mathrm{exec}}.
}
\]

Adding policy columns cannot lower the best executable lower. Adding valid cuts or gluing constraints cannot raise the upper. Hence certified regret narrows monotonically under sound refinement.

## 36. Exactness in one belief direction

Global reconstruction of \(\mathcal R\) is unnecessary for one decision. If an inner and outer approximation satisfy

\[
\boxed{
h_{\mathcal R^-}(\mu)=h_{\mathcal R^+}(\mu),}
\]

then the exact Zora value at \(\mu\) is known even if

\[
\mathcal R^-\ne\mathcal R\ne\mathcal R^+.
\]

If the attaining inner column is materialized, the exact optimal policy is executable.

---

# Part XI — Formal conjectures motivated by current experiments

The following are **not theorem targets without additional hypotheses**. They should enter Lean, if at all, as named propositions or finite-corpus statements—not axioms.

## Zora conjecture C1 — low exposed-policy complexity

The number of response vertices exposed by beliefs arising in actual partnership trick-taking play is small relative to the full policy count.

## Zora conjecture C2 — low decision dimension

The response-difference dimension relevant to reachable beliefs is far smaller than the latent-state dimension.

## Zora conjecture C3 — sparse normal-fan crossings

A public-play posterior trajectory crosses only a small number of optimality-cone boundaries per hand.

## Zora conjecture C4 — broad fusion-free suffix

Past a game-dependent frontier, reachable continuation systems often admit common optimizers across individually saveable latent atoms and modeled types.

## Zora conjecture C5 — low-order conflict sufficiency

Most useful outer-bound movement can be obtained from conflicts involving few latent cells, few policy coordinates, or a short coalition of glues.

## Zora conjecture C6 — threshold geometry is simpler than exact action reproduction

A modeled environment’s exact action map may fragment into many classes while the threshold-response corner has few exposed faces or a low-dimensional quotient.

## Zora conjecture C7 — small behavioral basis plus explicit residual

A modest finite library of persistent behavioral types spans most useful response directions, while a support-complete residual safely contains unrepresented play.

## Zora conjecture C8 — joint fusion frontier

The augmented system over physical worlds and behavioral types may develop a common-optimizer suffix near the frontier at which the two separate fusion prices become nonzero.

Separate zero prices do not imply joint zero price; the interaction term can have either sign.

---

# Part XII — Minimal theorem package defining Zora

The name `Zora` should be considered earned once the proof assistant contains, at minimum:

1. finite weighted response value and exact finite best response;
2. response-polytope support representation;
3. Boolean salvation complex and maximum-weight-face theorem;
4. salvation-corner/downward-response equivalence, or at least its nonnegative-support-function consequence;
5. minimal-conflict blocker equivalence and exact minimum-transversal theorem;
6. policy-signature relaxation with exact and atomwise endpoints;
7. signature-gluing and latent-revelation monotonicity;
8. common-optimizer equality theorem;
9. terminal/focal/public-branch polytope Bellman algebra;
10. normal-fan pairwise comparison and belief quotient;
11. augmented persistent-type reduction and separated-upper theorem;
12. certified inner/outer regret.

Everything after that is an extension or application of the same finite object.
