"""Demo 3 -- XOR/parity quotient propagation in SAT/CSP search.

An XOR constraint x_{i1} xor ... xor x_{ik} = rhs is a constraint in the
quotient ring GF(2) -- the parity shadow of the Boolean cube, the same
kind of sign/parity condition the sign lock extracts (sigma*tau^k = 1).
Backtracking search over random 3-SAT + XOR instances (seeded):

  A no-parity-propagation : XOR checked only when fully assigned
  B parity propagation    : an XOR with one unassigned variable forces
                            its value (quotient constraint propagation)

Both share identical clause checking and variable order; the ONLY
difference is B's parity forcing, so node counts isolate its effect.
Solution counts asserted equal per instance.

Honesty: this is a toy DPLL (no unit propagation on clauses, no clause
learning, no Gaussian elimination). Real XOR-aware solvers
(e.g. CryptoMiniSat) do far more; the point is the measured value of
the parity-quotient constraint alone, not a solver benchmark.
"""
from __future__ import annotations

import random

from common import timed

N_VARS = 22
N_CLAUSES = 80
N_XOR = 6
XOR_SIZE = 5
SEEDS = range(8)


def make_instance(seed):
    rng = random.Random(seed)
    clauses = [[rng.choice([-1, 1]) * v
                for v in rng.sample(range(1, N_VARS + 1), 3)]
               for _ in range(N_CLAUSES)]
    xors = [(rng.sample(range(N_VARS), XOR_SIZE), rng.randint(0, 1))
            for _ in range(N_XOR)]
    return clauses, xors


def solve(clauses, xors, parity_propagation):
    assign = [None] * N_VARS
    nodes = sols = 0

    def clause_false(c):
        for lit in c:
            v = assign[abs(lit) - 1]
            if v is not None and v == (lit > 0):
                return False
            if v is None:
                return False  # not yet falsified (may still be satisfied)
        return True

    def rec():
        nonlocal nodes, sols
        nodes += 1
        forced = []
        bad = False
        while True:
            if any(clause_false(c) for c in clauses):
                bad = True
                break
            new_forced = None
            for vars_, rhs in xors:
                un = [v for v in vars_ if assign[v] is None]
                parity = sum(assign[v] for v in vars_
                             if assign[v] is not None) % 2
                if not un:
                    if parity != rhs:
                        bad = True
                        break
                elif parity_propagation and len(un) == 1:
                    new_forced = (un[0], bool(parity ^ rhs))
                    break
            if bad or new_forced is None:
                break
            v, val = new_forced
            assign[v] = val
            forced.append(v)
        if not bad:
            nxt = next((j for j in range(N_VARS) if assign[j] is None), None)
            if nxt is None:
                sols += 1  # all clauses/XORs already verified non-false
            else:
                for val in (False, True):
                    assign[nxt] = val
                    rec()
                    assign[nxt] = None
        for v in forced:
            assign[v] = None

    rec()
    return nodes, sols


def run():
    per_seed = []
    tot_a = tot_b = tot_sols = 0

    def all_instances(prop):
        return [solve(*make_instance(s), prop) for s in SEEDS]

    res_a, t_a = timed(lambda: all_instances(False), repeats=3)
    res_b, t_b = timed(lambda: all_instances(True), repeats=3)
    for seed, (na, sa), (nb, sb) in zip(SEEDS, res_a, res_b):
        assert sa == sb, f"seed {seed}: solutions {sa} != {sb}"
        per_seed.append({"seed": seed, "nodes_no_prop": na,
                         "nodes_parity_prop": nb, "solutions": sa})
        tot_a += na
        tot_b += nb
        tot_sols += sa
    result = {
        "demo": "3_xor_parity_sat", "n_vars": N_VARS,
        "n_3sat_clauses": N_CLAUSES, "n_xor": N_XOR, "xor_size": XOR_SIZE,
        "instances": len(per_seed), "total_solutions": tot_sols,
        "nodes_no_prop": tot_a, "nodes_parity_prop": tot_b,
        "node_reduction_x": round(tot_a / tot_b, 2),
        "median_s_no_prop": round(t_a, 4),
        "median_s_parity_prop": round(t_b, 4),
        "per_seed": per_seed,
        "note": "Toy DPLL, identical clause checking/order both sides; "
                "only parity forcing differs. Not vs a real XOR solver.",
    }
    print(f"[3] XOR-parity SAT search: {len(per_seed)} instances "
          f"(n={N_VARS}, {N_CLAUSES} 3-clauses, {N_XOR} XOR-{XOR_SIZE}), "
          f"solutions={tot_sols}")
    print(f"    nodes {tot_a} -> {tot_b} ({result['node_reduction_x']}x fewer); "
          f"time {t_a*1e3:.1f} ms -> {t_b*1e3:.1f} ms")
    return result


if __name__ == "__main__":
    run()
