# Zora finite fixtures v0.1

These fixtures are exact finite theorem witnesses. They are not empirical game data. Each may be internalized in Lean with `Fin n`, literal response tables, and kernel computation.

All listed values are **unnormalized response masses**. Divide by total weight for probabilities.

---

# ZF-01 — two individually useless glues whose pair is decisive

Latent atoms:

\[
\Xi=\{\xi_0,\xi_1\},
\qquad
\mu=(1,1).
\]

Policies are two-bit prescriptions:

\[
\Pi=\{00,01,10,11\}.
\]

Response table:

| policy | \(\xi_0\) | \(\xi_1\) |
|---|---:|---:|
| `00` | 1 | 0 |
| `01` | 0 | 1 |
| `10` | 0 | 1 |
| `11` | 1 | 0 |

Exact value:

\[
Q=1.
\]

Atomwise upper:

\[
G=2.
\]

Let `x` be the first policy bit and `y` the second.

- Signature `x` alone has envelope `(1,1)` in each signature class, so
  \[
  U_x=2.
  \]
- Signature `y` alone also gives
  \[
  U_y=2.
  \]
- Full signature `(x,y)` is policy identity, so
  \[
  U_{x,y}=Q=1.
  \]

Required conclusion:

> Signature-gluing gain is not generally submodular, and zero immediate gain from each singleton glue does not imply zero gain from their coalition.

---

# ZF-02 — optimizer disagreement is not a conflict

Use the same atoms, weights, and four policies. Response table:

| policy | \(\xi_0\) | \(\xi_1\) |
|---|---:|---:|
| `00` | 1 | 1 |
| `01` | 1 | 0 |
| `10` | 0 | 1 |
| `11` | 0 | 0 |

An atomwise optimizer may select `01` at \(\xi_0\) and `10` at \(\xi_1\), so the selected optimizers disagree. Nevertheless `00` succeeds on both atoms:

\[
Q=G=2.
\]

Required conclusion:

> Different arbitrarily chosen local optimizers are not a valid incompatibility witness. A salvation conflict requires empty common intersection.

---

# ZF-03 — physical and behavioral revelation are incomparable

Let

\[
\Xi=\Omega\times\Theta,
\qquad
\Omega=\Theta=\{0,1\},
\]

with atom order

\[
(0,0),(0,1),(1,0),(1,1)
\]

and uniform unnormalized weights `(1,1,1,1)`.

Let \(U_\Omega\) reveal physical world, \(U_\Theta\) reveal behavioral type, and \(U_{\Omega\Theta}\) reveal the complete atom.

## ZF-03A — physical revelation is stronger

Policies:

\[
p=(0,0,0,1),
\qquad
q=(0,1,0,0).
\]

Then

\[
Q=1,
\qquad
U_\Omega=2,
\qquad
U_\Theta=1,
\qquad
U_{\Omega\Theta}=2.
\]

## ZF-03B — behavioral revelation is stronger

Policies:

\[
p=(0,0,0,1),
\qquad
q=(0,0,1,0).
\]

Then

\[
Q=1,
\qquad
U_\Omega=1,
\qquad
U_\Theta=2,
\qquad
U_{\Omega\Theta}=2.
\]

Required conclusion:

\[
U_\Omega\not\le U_\Theta
\quad\text{and}\quad
U_\Theta\not\le U_\Omega
\]

in general.

---

# ZF-04 — physical/type interaction has no fixed sign

Use the same four atoms and unit weights. Define

\[
\Delta_{\mathrm{int}}
=
U_{\Omega\Theta}-U_\Omega-U_\Theta+Q.
\]

## ZF-04A — positive interaction

Policies:

\[
p=(0,0,0,1),
\qquad
q=(0,1,1,0).
\]

Then

\[
Q=2,
\quad
U_\Omega=2,
\quad
U_\Theta=2,
\quad
U_{\Omega\Theta}=3,
\]

so

\[
\boxed{\Delta_{\mathrm{int}}=1.}
\]

## ZF-04B — negative interaction

Policies:

\[
p=(0,0,0,1),
\qquad
q=(1,0,0,0).
\]

Then

\[
Q=1,
\quad
U_\Omega=2,
\quad
U_\Theta=2,
\quad
U_{\Omega\Theta}=2,
\]

so

\[
\boxed{\Delta_{\mathrm{int}}=-1.}
\]

Required conclusion:

> Separate physical-world and behavioral-type fusion prices cannot be added without an additional theorem.

---

# ZF-05 — strict merge-before-max

Two indistinguishable latent cells of weight one and two available focal actions:

\[
v_x=(1,0),
\qquad
v_y=(0,1).
\]

One common action gives

\[
\max\{1,1\}=1.
\]

Illegally maximizing after splitting the indistinguishable cells gives

\[
1+1=2.
\]

Thus

\[
\boxed{
\max_a\sum_\xi\mu_\xi u(a,\xi)
<
\sum_\xi\mu_\xi\max_a u(a,\xi).
}
\]

---

# ZF-06 — response-null belief movement

Atoms \(\xi_0,\xi_1,\xi_2\). Policies:

\[
p=(1,0,0),
\qquad
q=(0,1,0).
\]

Beliefs:

\[
b=(3,2,5)/10,
\qquad
b'=(4,3,3)/10.
\]

Their difference is

\[
b'-b=(1,1,-2)/10,
\]

which is orthogonal to

\[
v_p-v_q=(1,-1,0).
\]

Therefore

\[
\langle b,v_p-v_q\rangle
=
\langle b',v_p-v_q\rangle
=1/10.
\]

The posterior moved, but this policy comparison did not.

---

# ZF-07 — persistent type is not action-wise resampling

Let a binary behavioral type \(\theta\in\{A,B\}\) be uniform.

- Under the persistent model, one type is sampled once and determines two public actions. The event “both actions are A-like” has probability
  \[
  1/2.
  \]
- Under independent action-wise resampling, the event has probability
  \[
  (1/2)^2=1/4.
  \]

Required conclusion:

> Persistence and per-action resampling define different latent processes even when their one-step marginals coincide.

---

# ZF-08 — one higher-order salvation conflict

Atoms \(\Xi=\{0,1,2\}\) with weights

\[
\mu=(2,3,5).
\]

Three policy success sets:

\[
S_0=\{0,1\},
\qquad
S_1=\{1,2\},
\qquad
S_2=\{0,2\}.
\]

Then every proper subset of \(\Xi\) is jointly saveable, but \(\Xi\) is not. The unique minimal conflict is

\[
C=\{0,1,2\}.
\]

The exact response mass is

\[
Q=\max\{5,8,7\}=8.
\]

Total mass is 10, and the minimum conflict transversal has weight 2:

\[
10-Q=2.
\]

The rational packing \(\lambda_C=2\) saturates the weakest atom capacity and proves the exact upper

\[
Q\le10-2=8.
\]

---

# ZF-09 — common optimizer and model-fusion strictness

Two types with positive weights \((2,3)\).

## Common optimizer

Policy columns across types:

\[
p=(1,1),
\qquad
q=(1,0).
\]

Then

\[
Q=U^{\mathrm{sep}}=5.
\]

Policy \(p\) is optimal for each type separately, so equality persists under every reweighting.

## Strict model fusion

Policy columns:

\[
p=(1,0),
\qquad
q=(0,1).
\]

Then

\[
Q=3,
\qquad
U^{\mathrm{sep}}=5.
\]

The pointwise type optima are incompatible.

---

# ZF-10 — threshold filtration

Two policies over three atoms have scores

\[
s_p=(0,5,10),
\qquad
s_q=(4,7,3).
\]

At contract 4:

\[
u_4(p)=(0,1,1),
\qquad
u_4(q)=(1,1,0).
\]

At contract 8:

\[
u_8(p)=(0,0,1),
\qquad
u_8(q)=(0,0,0).
\]

Every contract-8 success set is contained in the corresponding contract-4 success set, hence

\[
\mathcal K_8\subseteq\mathcal K_4.
\]

---

# ZF-11 — duplicate row and column quotients

## Duplicate policy columns

\[
v_0=(1,0,1),
\quad
v_1=(1,0,1),
\quad
v_2=(0,1,0).
\]

Removing either duplicate leaves every support value unchanged.

## Duplicate latent rows

Policies:

\[
p=(1,1,0),
\qquad
q=(0,0,1),
\]

with weights \((2,5,7)\). Atoms 0 and 1 have identical responses across all policies, so merging them gives reduced weights \((7,7)\) and reduced columns

\[
\bar p=(1,0),
\qquad
\bar q=(0,1).
\]

Both systems have exact value 7.

---

# Lean fixture expectations

At minimum, internalize ZF-01 through ZF-08. They protect the following semantic boundaries:

- no greedy one-glue theorem;
- no conflict from optimizer disagreement;
- no total order between physical and model revelation;
- no additive fusion-price assumption;
- merge before max;
- belief-null directions;
- persistent type semantics;
- higher-order conflicts beyond doom.

The fixture theorem names should describe the property, not the historical motivation.
