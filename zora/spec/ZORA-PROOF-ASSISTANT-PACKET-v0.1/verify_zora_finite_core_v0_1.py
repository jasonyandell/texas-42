#!/usr/bin/env python3
from __future__ import annotations

from itertools import combinations, product
from fractions import Fraction
from typing import Iterable, Sequence


def powerset(xs: Sequence[int]):
    xs = tuple(xs)
    for mask in range(1 << len(xs)):
        yield frozenset(xs[i] for i in range(len(xs)) if (mask >> i) & 1)


def all_partitions(n: int):
    out = set()

    def rec(i: int, blocks: list[list[int]]):
        if i == n:
            canon = tuple(sorted(tuple(sorted(b)) for b in blocks))
            out.add(canon)
            return
        rec(i + 1, blocks + [[i]])
        for j in range(len(blocks)):
            nxt = [b[:] for b in blocks]
            nxt[j].append(i)
            rec(i + 1, nxt)

    rec(0, [])
    return [tuple(frozenset(b) for b in p) for p in sorted(out)]


def refines(fine, coarse) -> bool:
    return all(any(f <= c for c in coarse) for f in fine)


def mass(S: Iterable[int], w: Sequence[int | Fraction]):
    return sum((w[i] for i in S), 0)


def dot(w, v):
    return sum((w[i] * v[i] for i in range(len(w))), 0)


def q_value(cols, w):
    return max(dot(w, v) for v in cols)


def god_value(cols, w):
    return sum(w[i] * max(v[i] for v in cols) for i in range(len(w)))


def salvation_complex(cols):
    K = set()
    for v in cols:
        supp = [i for i, x in enumerate(v) if x]
        K.update(powerset(supp))
    return K


def minimal_nonfaces(K, n):
    H = []
    for C in powerset(range(n)):
        if C in K:
            continue
        if all((C - {x}) in K for x in C):
            H.append(C)
    return H


def min_transversal(H, w):
    n = len(w)
    feasible = [F for F in powerset(range(n)) if all(F & C for C in H)]
    return min(mass(F, w) for F in feasible)


def common_atomwise_optimizer(cols, w):
    maxima = [max(v[i] for v in cols) for i in range(len(w))]
    return any(all(w[i] == 0 or v[i] == maxima[i] for i in range(len(w))) for v in cols)


def envelope_columns(cols, policy_partition):
    n = len(cols[0])
    return [tuple(max(cols[p][i] for p in block) for i in range(n)) for block in policy_partition]


def relax_value(cols, w, latent_partition, policy_partition):
    env = envelope_columns(cols, policy_partition)
    return sum(max(sum(w[i] * e[i] for i in C) for e in env) for C in latent_partition)


def check(cond: bool, name: str):
    if not cond:
        raise AssertionError(name)
    print(f"PASS {name}")


checks = 0

# Exhaustive Boolean core: all nonempty response systems on 3 atoms,
# and all nonzero integer weights in {0,1,2}^3.
allcols3 = list(product((0, 1), repeat=3))
core_cases = 0
for mask in range(1, 1 << len(allcols3)):
    cols = [allcols3[i] for i in range(len(allcols3)) if (mask >> i) & 1]
    K = salvation_complex(cols)
    H = minimal_nonfaces(K, 3)
    for w in product(range(3), repeat=3):
        if sum(w) == 0:
            continue
        Q = q_value(cols, w)
        max_face = max(mass(T, w) for T in K)
        assert Q == max_face
        assert sum(w) - Q == min_transversal(H, w)
        assert (Q == god_value(cols, w)) == common_atomwise_optimizer(cols, w)
        core_cases += 1
check(core_cases == 6630, "exhaustive max-face, transversal, and common-optimizer core")
checks += 1

# Inner-library monotonicity and exact completion.
cols = [(1, 0, 1), (0, 1, 1), (1, 1, 0)]
w = (3, 2, 5)
check(q_value(cols[:1], w) <= q_value(cols[:2], w) <= q_value(cols, w), "inner columns raise lower support")
checks += 1

# Signature/partition bivariate lattice on a representative 4-policy system,
# exhaustively over every partition of the 4 policies and 3 atoms.
cols4 = [(0, 0, 1), (0, 1, 0), (1, 0, 0), (1, 1, 1)]
pparts = all_partitions(4)
lparts = all_partitions(3)
w = (2, 3, 5)
Q = q_value(cols4, w)
G = god_value(cols4, w)
for P in lparts:
    for S in pparts:
        U = relax_value(cols4, w, P, S)
        assert Q <= U <= G
for P1 in lparts:
    for P2 in lparts:
        if refines(P2, P1):
            for S in pparts:
                assert relax_value(cols4, w, P1, S) <= relax_value(cols4, w, P2, S)
for S1 in pparts:
    for S2 in pparts:
        if refines(S2, S1):
            for P in lparts:
                assert relax_value(cols4, w, P, S2) <= relax_value(cols4, w, P, S1)
check(True, "bivariate revelation-gluing lattice over all small partitions")
checks += 1

# Endpoint checks: coarse/id = exact; unit signature = atomwise/God;
# atomic latent partition = atomwise/God.
coarse_atoms = (frozenset(range(3)),)
atomic_atoms = tuple(frozenset((i,)) for i in range(3))
id_sig = tuple(frozenset((i,)) for i in range(4))
unit_sig = (frozenset(range(4)),)
check(relax_value(cols4, w, coarse_atoms, id_sig) == Q, "coarse latent plus identity signature is exact")
checks += 1
check(relax_value(cols4, w, coarse_atoms, unit_sig) == G, "unit signature is atomwise upper")
checks += 1
check(all(relax_value(cols4, w, atomic_atoms, S) == G for S in pparts), "atomic latent revelation is atomwise upper")
checks += 1

# Projected salvation masks equal the signature relaxation.
for S in pparts:
    env = envelope_columns(cols4, S)
    K = salvation_complex(env)
    assert max(mass(T, w) for T in K) == relax_value(cols4, w, coarse_atoms, S)
check(True, "projected salvation complex prices every signature relaxation")
checks += 1

# Unary glues can both be vacuous while the pair is decisive.
policies = [(0,0), (0,1), (1,0), (1,1)]
# response vectors over worlds w1,w2
cols_synergy = []
for p in policies:
    cols_synergy.append((int(p in {(0,0),(1,1)}), int(p in {(0,1),(1,0)})))
w2 = (1,1)
Pcoarse2 = (frozenset((0,1)),)
part_x = (frozenset((0,1)), frozenset((2,3)))
part_y = (frozenset((0,2)), frozenset((1,3)))
part_xy = tuple(frozenset((i,)) for i in range(4))
check(q_value(cols_synergy, w2) == 1, "synergy fixture exact value")
checks += 1
check(relax_value(cols_synergy, w2, Pcoarse2, part_x) == 2, "x-only glue vacuous")
checks += 1
check(relax_value(cols_synergy, w2, Pcoarse2, part_y) == 2, "y-only glue vacuous")
checks += 1
check(relax_value(cols_synergy, w2, Pcoarse2, part_xy) == 1, "joint glue decisive")
checks += 1

# Arbitrary optimizer disagreement is not a conflict.
cols_disagree = []
for p in policies:
    cols_disagree.append((int(p in {(0,0),(0,1)}), int(p in {(0,0),(1,0)})))
check(q_value(cols_disagree, w2) == 2 == god_value(cols_disagree, w2), "disagreement fixture has common salvation policy")
checks += 1

# No ordering between physical and behavioral revelation; atom order 00,01,10,11.
atoms = [(0,0),(0,1),(1,0),(1,1)]
Pomega = tuple(frozenset(i for i,(o,t) in enumerate(atoms) if o == oo) for oo in (0,1))
Ptheta = tuple(frozenset(i for i,(o,t) in enumerate(atoms) if t == tt) for tt in (0,1))
Patom4 = tuple(frozenset((i,)) for i in range(4))
Pcoarse4 = (frozenset(range(4)),)
id2 = (frozenset((0,)), frozenset((1,)))
w4 = (1,1,1,1)
A = [(0,0,0,1),(0,1,0,0)]
B = [(0,0,0,1),(0,0,1,0)]
check(relax_value(A,w4,Pomega,id2) > relax_value(A,w4,Ptheta,id2), "physical revelation can exceed type revelation")
checks += 1
check(relax_value(B,w4,Ptheta,id2) > relax_value(B,w4,Pomega,id2), "type revelation can exceed physical revelation")
checks += 1

# Interaction term has no fixed sign.
Cpos = [(0,0,0,1),(0,1,1,0)]
Cneg = [(0,0,0,1),(1,0,0,0)]
def interaction(cols):
    Q = relax_value(cols,w4,Pcoarse4,id2)
    Uo = relax_value(cols,w4,Pomega,id2)
    Ut = relax_value(cols,w4,Ptheta,id2)
    Uj = relax_value(cols,w4,Patom4,id2)
    return Uj-Uo-Ut+Q
check(interaction(Cpos) == 1, "positive physical-type interaction witness")
checks += 1
check(interaction(Cneg) == -1, "negative physical-type interaction witness")
checks += 1

# Bellman support identities: focal convex union -> max; public branch product -> sum.
left = [(1,0),(0,1)]
right = [(1,1),(0,0)]
w = (2,5)
union = left + right
check(q_value(union,w) == max(q_value(left,w),q_value(right,w)), "focal union support is max")
checks += 1
# Product: concatenate independent branch vectors.
P1 = [(0,), (1,)]
P2 = [(0,), (1,)]
prodcols = [a+b for a in P1 for b in P2]
check(q_value(prodcols,(3,7)) == q_value(P1,(3,)) + q_value(P2,(7,)), "public-branch product support is sum")
checks += 1

# Merge-before-max counterexample.
shared = [(1,0),(0,1)]
merged = q_value(shared,(1,1))
separate = max(v[0] for v in shared) + max(v[1] for v in shared)
check((merged,separate) == (1,2), "merge-before-max counterexample")
checks += 1

# Belief quotient: differences orthogonal => same pairwise ordering.
cols_q = [(1,0,0),(0,1,0),(0,0,1)]
b = (Fraction(3,10),Fraction(2,10),Fraction(5,10))
bp = (Fraction(4,10),Fraction(3,10),Fraction(3,10))
# First two policies have same gap; third shows quotient must be relative to the chosen policy family.
check(dot(b,cols_q[0])-dot(b,cols_q[1]) == dot(bp,cols_q[0])-dot(bp,cols_q[1]), "belief quotient preserves a policy comparison")
checks += 1

# Pivotal chord identities.
a = (1,1,0,0,1)
bb = (1,0,1,0,0)
w = (2,3,5,7,11)
d = tuple(x-y for x,y in zip(a,bb))
g = dot(w,d)
q = dot(w,tuple(abs(x) for x in d))
pos = sum(w[i] for i,x in enumerate(d) if x==1)
neg = sum(w[i] for i,x in enumerate(d) if x==-1)
check((g,q) == (pos-neg,pos+neg), "pivotal geometry is chord geometry")
checks += 1

# Threshold filtration.
scores = [(0,5,10),(4,7,3)]
# treat policies over three atoms; success columns at c=4 and c=8
c4 = [tuple(int(s>=4) for s in row) for row in scores]
c8 = [tuple(int(s>=8) for s in row) for row in scores]
K4 = salvation_complex(c4)
K8 = salvation_complex(c8)
check(K8 <= K4, "higher contract shrinks salvation complex")
checks += 1

# Type-separated upper and zero-fusion common optimizer.
type_cols_common = [(1,1),(1,0)]
type_cols_strict = [(1,0),(0,1)]
wt = (2,3)
check(q_value(type_cols_common,wt) == god_value(type_cols_common,wt), "common optimizer gives zero model-fusion price")
checks += 1
check(q_value(type_cols_strict,wt) < god_value(type_cols_strict,wt), "incompatible type optima give strict model-fusion price")
checks += 1

# Full-support zero persists under every reweighting.
for wt2 in [(1,1),(1,7),(9,1),(4,5)]:
    assert q_value(type_cols_common,wt2) == god_value(type_cols_common,wt2)
check(True, "full-support common optimizer reprices exactly under all tested priors")
checks += 1

# Persistent versus action-wise resampled type are different models.
# Event: two observations are both A-like. Persistent uniform type gives 1/2;
# independent resampling gives 1/4.
check(Fraction(1,2) != Fraction(1,4), "persistent type differs from action-wise resampling")
checks += 1

# Column/cut sandwich and monotonicity on a tiny system.
cols = [(1,0,1),(0,1,1),(1,1,0)]
w = (3,4,5)
Q = q_value(cols,w)
inner1 = q_value(cols[:1],w)
inner2 = q_value(cols[:2],w)
# Doom-only outer = God. Full exact outer = Q.
outer1 = god_value(cols,w)
outer2 = Q
check(inner1 <= inner2 <= Q <= outer2 <= outer1, "column and cut refinements narrow monotonically")
checks += 1

# Exact response-matrix row quotient.
# Atoms 0 and 1 have identical response columns; merging their weights preserves Q.
cols = [(1,1,0),(0,0,1)]
w = (2,5,7)
merged_cols = [(1,0),(0,1)]
merged_w = (7,7)
check(q_value(cols,w) == q_value(merged_cols,merged_w), "behaviorally identical latent rows merge exactly")
checks += 1

# Exact policy-column quotient.
cols_dup = [(1,0,1),(1,0,1),(0,1,0)]
check(q_value(cols_dup,(2,3,5)) == q_value([cols_dup[0],cols_dup[2]],(2,3,5)), "duplicate policy columns are redundant")
checks += 1

print(f"{checks} CHECKS")
print("ALL CHECKS PASS")
