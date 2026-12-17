"""Demo 5 -- State-abstraction quotient in AI planning/search.

Grid-world BFS where the concrete state is (x, y, counter mod 16,
heading). Counter and heading are recorded in the state but do not
affect transitions, costs, or the goal -- they are irrelevant features.
Concrete BFS treats (x,y,c,h) and (x,y,c',h') as different states and
re-expands the same cell up to 16*4=64 times. The quotient map
(x,y,c,h) -> (x,y) merges them: BFS on the quotient (visited keyed by
the abstract state) expands each cell once and returns the same optimal
path length, because the abstraction is exact for this problem
(transitions/costs/goal depend only on the quotient).

This is the planning analogue of the sign lock: quotient out the part
of the state that cannot affect the answer, search the smaller space.
Honesty: the win exists BECAUSE the extra features are truly irrelevant
here by construction. If heading affected turn costs, this quotient
would be unsound for optimality and a finer abstraction would be
needed -- choosing a sound quotient is the whole design problem, in
planning exactly as in the Pell-orbit proof. Multiple seeded maps;
optimal lengths asserted equal per map.
"""
from __future__ import annotations

import random
from collections import deque

from common import timed

W = H = 40
N_OBSTACLES = 100  # random obstacles, plus two S-shaped walls (below)
COUNTER_MOD = 16
SEEDS = range(6)
START, GOAL = (0, 0), (W - 1, H - 1)


def make_map(seed):
    rng = random.Random(seed)
    obs = {(rng.randrange(W), rng.randrange(H)) for _ in range(N_OBSTACLES)}
    # S-shaped double wall forces a genuine detour (optimal length well
    # above the Manhattan bound 78): cross x=13 at the bottom gap, then
    # x=26 at the top gap.
    obs |= {(13, y) for y in range(0, 35)}
    obs |= {(26, y) for y in range(5, 40)}
    obs.discard(START)
    obs.discard(GOAL)
    # Keep both gaps passable regardless of random obstacles.
    obs -= {(13, 35), (13, 36), (12, 35), (14, 35),
            (26, 4), (26, 3), (25, 4), (27, 4)}
    return obs


def bfs(obstacles, abstract):
    """Return (expanded_nodes, optimal_length_or_None)."""
    start = (START[0], START[1], 0, 0)
    queue = deque([(start, 0)])
    seen = {START if abstract else start}
    expanded = 0
    while queue:
        (x, y, c, _h), d = queue.popleft()
        expanded += 1
        if (x, y) == GOAL:
            return expanded, d
        for i, (dx, dy) in enumerate(((1, 0), (-1, 0), (0, 1), (0, -1))):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and (nx, ny) not in obstacles:
                ns = (nx, ny, (c + 1) % COUNTER_MOD, i)
                key = (nx, ny) if abstract else ns
                if key not in seen:
                    seen.add(key)
                    queue.append((ns, d + 1))
    return expanded, None


def run():
    maps = [make_map(s) for s in SEEDS]
    conc, t_conc = timed(lambda: [bfs(m, False) for m in maps], repeats=3)
    abst, t_abst = timed(lambda: [bfs(m, True) for m in maps], repeats=3)
    per_seed = []
    for seed, (cn, cl), (an, al) in zip(SEEDS, conc, abst):
        assert cl == al, f"seed {seed}: optimal length {cl} != {al}"
        per_seed.append({"seed": seed, "concrete_expanded": cn,
                         "abstract_expanded": an, "optimal_length": cl})
    tot_c = sum(n for n, _ in conc)
    tot_a = sum(n for n, _ in abst)
    result = {
        "demo": "5_state_abstraction_planning",
        "grid": f"{W}x{H}", "random_obstacles_per_map": N_OBSTACLES,
        "walls": "x=13,y=0..34 and x=26,y=5..39 (S-detour, optimal 140)",
        "counter_mod": COUNTER_MOD, "headings": 4, "maps": len(maps),
        "concrete_expanded_total": tot_c, "abstract_expanded_total": tot_a,
        "node_reduction_x": round(tot_c / tot_a, 2),
        "median_s_concrete": round(t_conc, 4),
        "median_s_abstract": round(t_abst, 4),
        "per_seed": per_seed,
        "note": "Extra state features are irrelevant BY CONSTRUCTION; "
                "quotient is exact here. Unsound if they affected cost.",
    }
    print(f"[5] State-abstraction planning: {len(maps)} maps {W}x{H}, "
          f"state (x,y,counter%{COUNTER_MOD},heading) -> quotient (x,y)")
    print(f"    expanded {tot_c} -> {tot_a} "
          f"({result['node_reduction_x']}x fewer), same optimal lengths; "
          f"time {t_conc*1e3:.1f} ms -> {t_abst*1e3:.1f} ms")
    return result


if __name__ == "__main__":
    run()
