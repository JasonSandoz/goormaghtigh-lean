"""Demo 2 -- Abstract interpretation: quotient reachability prunes search.

A loop/program steps a 2-D integer state by one of 4 moves. Query: how
many length-DEPTH paths from (0,0) end exactly at a target? Concrete
search explores the full 4^DEPTH tree. The abstract domain is the
quotient (Z/m)^2: precompute, for each remaining-step count r, the set of
residues that can reach the target residue in exactly r abstract steps
(reverse DP over m^2 states). A concrete node whose residue is outside
that set cannot reach the target -- prune it. Sound necessary condition,
exactly the sign-lock move (quotient -> cheap constraint -> prune),
with a modulus chosen by the analyst.

Honesty: this is exhaustive path counting (no visited-set / DP merging
on the concrete side), so it measures tree-search pruning, not a claim
against a memoised concrete solver. Modulus sweep reported in full:
small m saturates (abstract reachable set = everything) and prunes
little; larger m stays informative within the horizon at m^2 precompute
cost. Unreachable-residue targets are reported separately from
reachable ones so a root-kill does not inflate the average.
"""
from __future__ import annotations

from common import timed

MOVES = [(2, 1), (1, -1), (-1, -2), (-1, 1)]  # x+y change in {3,0,-3,0}
DEPTH = 9
REACHABLE_TARGETS = [(5, 4), (6, 3), (3, 3), (9, 0), (4, 5)]
UNREACHABLE_TARGETS = [(5, 5), (1, 0)]  # x+y not divisible by 3


def search(target, abstract_m=None):
    """Exhaustive DFS path count. abstract_m=None -> concrete."""
    can = None
    if abstract_m:
        m = abstract_m
        can = [set() for _ in range(DEPTH + 1)]
        can[0] = {(target[0] % m, target[1] % m)}
        for r in range(1, DEPTH + 1):
            can[r] = {(a, b) for a in range(m) for b in range(m)
                      if any(((a + dx) % m, (b + dy) % m) in can[r - 1]
                             for dx, dy in MOVES)}
    nodes = sols = 0
    stack = [(0, 0, DEPTH)]
    while stack:
        x, y, r = stack.pop()
        nodes += 1
        if can is not None and (x % abstract_m, y % abstract_m) not in can[r]:
            continue
        if r == 0:
            sols += (x, y) == target
            continue
        for dx, dy in MOVES:
            stack.append((x + dx, y + dy, r - 1))
    return nodes, sols


def _run_group(targets, abstract_m):
    nodes = sols = 0
    for t in targets:
        n, s = search(t, abstract_m)
        nodes += n
        sols += s
    return nodes, sols


def run():
    groups = {}
    for label, targets in (("reachable", REACHABLE_TARGETS),
                           ("unreachable", UNREACHABLE_TARGETS)):
        (c_nodes, c_sols), t_conc = timed(lambda: _run_group(targets, None),
                                          repeats=1)
        entry = {"targets": targets, "concrete_nodes": c_nodes,
                 "solutions": c_sols, "concrete_s": round(t_conc, 4),
                 "by_modulus": {}}
        for m in (3, 5, 7, 11):
            (a_nodes, a_sols), t_abs = timed(
                lambda m=m: _run_group(targets, m), repeats=1)
            assert a_sols == c_sols, f"solution count differs m={m} {label}"
            entry["by_modulus"][str(m)] = {
                "abstract_nodes": a_nodes,
                "node_reduction_x": round(c_nodes / a_nodes, 2),
                "abstract_s": round(t_abs, 4),
                "abstract_domain_states": m * m,
            }
        groups[label] = entry
        print(f"[2] abstract interpretation ({label}, depth={DEPTH}, "
              f"{len(targets)} targets): concrete {c_nodes} nodes, "
              f"{c_sols} paths, {t_conc:.2f} s")
        for m, e in entry["by_modulus"].items():
            print(f"    m={m:>2}: {e['abstract_nodes']} nodes "
                  f"({e['node_reduction_x']}x fewer), {e['abstract_s']:.2f} s, "
                  f"domain {e['abstract_domain_states']} states")
    return {"demo": "2_abstract_interpretation", "depth": DEPTH,
            "moves": MOVES, "groups": groups,
            "note": "Exhaustive tree search both sides; no concrete "
                    "memoisation. Small moduli saturate and prune little."}


if __name__ == "__main__":
    run()
