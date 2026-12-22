#!/usr/bin/env python3
"""crack105 (lane2): C19 gap next-cell light preflight + probe.

Context (2026-12-22): C19 span 5/6, gap c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1.
H2 open. crack102 deg17 w7 |3| producer box: 40/72 half-lanes
banked kill=1 (cells 1-19,23, both halves; crack104c,
defaults105_c19_dispatch), next canonical B3 batch
20h0,20h1 (interior (+1,-1), tested exact 27,035,008/half) +
24h0,24h1 (endpoint (+2,-3), 31,135,104/half), corners
0/30/35 G4-held. Full lanes are timeout-300 producer runs
(GHA heavy-slot per defaults105 sheet, target not yet pushed
at that snapshot); this lane does NOT re-run a full cell
locally (duplicate/contention risk beside concurrent lanes,
MemAvailable ~228MiB at spawn) and banks NO kill/coverage.

What this light script does, executed:
1. Re-derives banked state from the RESULT+EXIT logs
   themselves (drafts/crack102_cell<cell>_half<half>.log,
   enumerated by directory scan, never a stale header count):
   exactly one RESULT per log, filename==RESULT cell/piece,
   c0/c_top==CELLS[cell], tested==exact lane count,
   hits=raising_hits=0, kill=1, EXIT:0 present, no dup lanes.
   Asserts the 40-lane floor (cells 1-19,23) so a lost log
   fails loud; allows growth if a next-batch lane lands.
2. Derives the canonical next batch from that banked set
   (B3: ascending cell, half0 before half1, skip banked,
   corners {0,30,35} held, 2 interior + 2 endpoint lanes)
   and prints exact copy-paste lane commands.
3. Machinery preflight for the two next cells: crack102
   partition asserts (box 2,110,524,416, empirical per-cell
   assignment counts), argv accept/reject controls, and
   mutation controls on the banked-record validator.
4. Exact-screen probe (NOT coverage): first 64 supports of
   half0 + last 64 supports of half1 for each next-batch cell
   (128 supports/cell; tested 864,256 interior + 995,328
   endpoint = 1,859,584), through crack102.subcell_survivors (root screen
   primes 5..101), crack33.norm_screen (101..149), then the
   same exact Norm+square / separability / reconstruct_v_exact
   / verify_hit / kernel-coords scoring as crack102.main for
   any norm survivor. A probe raising hit would be a
   candidate only (stop queue, independent re-verification);
   probe raising=0 kills nothing -- the full half-lanes are
   still owed exactly as priced. Probe timing/RSS price the
   full lanes; they do not license a cap change (timeout 300
   frozen).

RESULT template:
RESULT crack105_c19_next_cell banked=<n>/72 cells_killed=<n>/36
next_batch=<lanes> next_tested=<int>_<end> probe_supports=256
probe_tested=1859584 probe_root_survivors=<n>
probe_norm_survivors=<n> probe_hits=<n> probe_raising_hits=<n>
mutations_rejected=<n> argv_controls=<n> probe_kill=0
span=5/6 gap=c5+c6=1 isoUsed=1 kerDimUpper=7 delta_paid=0
closes=0 grh=1 elapsed_s=<s> rss_mb=<n>
EXIT:0

Friction: brief named drafts/crack105.py, which did not exist
at spawn (create-vs-run unstated, cell/half unstated); next
cell had to be re-derived from crack104c + defaults105 sheet
+ direct RESULT grep, and a concurrent `gh run view` (targets
unknown) plus ~228MiB MemAvailable made a full local cell a
duplicate/contention risk. Rule: briefs naming a script state
create-or-run + exact cell/half + venue (local vs GHA); a
light lane beside a dispatched batch probes/preflights only
and never banks coverage. No git/Lean/heavy CAS in this lane.
"""
import re
import resource
import sys
import time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))

import numpy as np  # noqa: E402

import crack102 as c102  # noqa: E402
import crack19  # noqa: E402
import crack33 as c33  # noqa: E402
import orbit_coords as oc  # noqa: E402
from mumford_gap import (is_square_int, norm_in_algebra,  # noqa: E402
                         remainder_mod_monic)

INTERIOR = [7, 8, 9, 10, 13, 14, 15, 16, 19, 20, 21, 22,
            25, 26, 27, 28]
ENDPOINT = [0, 1, 2, 3, 4, 5, 6, 11, 12, 17, 18, 23, 24,
            29, 30, 31, 32, 33, 34, 35]
CORNERS_HELD = {0, 30, 35}
FLOOR_CELLS = list(range(1, 20)) + [23]
PROBE_PER_HALF = 64

RESULT_RE = re.compile(
    r"^RESULT crack102 c19_deg17_w7_abs3 cell=(\d+) "
    r"piece=half([01]) c0=(-?\d+) c_top=(-?\d+) tested=(\d+) "
    r"hits=(\d+) raising_hits=(\d+) root_survivors=(\d+) "
    r"norm_survivors=(\d+) exact_norm_pass=(\d+) "
    r"ramified_square=(\d+) ramified_other=(\d+) "
    r"deferred=(\d+) kill=(\d+) t19_span=5/6->(\d+)/6 "
    r"isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1$",
    re.M)
NAME_RE = re.compile(r"^crack102_cell(\d+)_half([01])\.log$")


def validate_record(rec):
    """Banked-kill validator; mutations must raise."""
    cell, half = rec["cell"], rec["half"]
    assert 0 <= cell < 36 and half in (0, 1)
    assert (rec["c0"], rec["c_top"]) == c102.CELLS[cell], rec
    exact = c102.lane_count(c102.CELLS[cell], c102.HALVES[half])
    assert rec["tested"] == exact, (rec, exact)
    assert rec["hits"] == 0 and rec["raising_hits"] == 0, rec
    assert rec["kill"] == 1 and rec["span_to"] == 5, rec
    assert rec["deferred"] == c102.BOX - exact, rec
    return exact


def banked_lanes():
    banked = {}
    for path in sorted((ROOT / "drafts").iterdir()):
        m = NAME_RE.match(path.name)
        if not m:
            continue
        txt = path.read_text()
        hits = RESULT_RE.findall(txt)
        assert len(hits) == 1, (path.name, len(hits))
        assert "\nEXIT:0" in txt or txt.startswith("EXIT:0"), \
            path.name
        v = list(map(int, hits[0]))
        rec = dict(zip(
            ["cell", "half", "c0", "c_top", "tested", "hits",
             "raising_hits", "root_survivors", "norm_survivors",
             "exact_norm_pass", "ramified_square",
             "ramified_other", "deferred", "kill", "span_to"], v))
        assert (rec["cell"], rec["half"]) == \
            (int(m.group(1)), int(m.group(2))), (path.name, rec)
        validate_record(rec)
        key = (rec["cell"], rec["half"])
        assert key not in banked, key
        banked[key] = rec
    return banked


def next_batch(banked):
    batch = []
    for cells in (INTERIOR, ENDPOINT):
        lanes = [(c, h) for c in cells if c not in CORNERS_HELD
                 for h in (0, 1) if (c, h) not in banked]
        batch.extend(lanes[:2])
    return batch


def probe_cell(cell_idx):
    """Exact-screen probe: head of half0 + tail of half1."""
    cell = c102.CELLS[cell_idx]
    supports = (c102.HALVES[0][:PROBE_PER_HALF]
                + c102.HALVES[1][-PROBE_PER_HALF:])
    tested, surv = 0, []
    for n, rows in c102.subcell_survivors(cell, supports):
        tested += n
        if len(rows):
            surv.append(rows)
    assert tested == len(supports) * c102.per_support(cell)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, c102.M), dtype=np.int8))
    root_len = len(coeffs)
    coeffs = c33.norm_screen(19, coeffs)

    hits, raising, ramified_other, ramified_square = [], [], 0, 0
    norm_pass = 0
    base = None
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == cell[0]
        top = max(i for i, c in enumerate(u[:-1]) if c)
        assert u[top] == cell[1] and any(
            abs(c) == 3 for c in u[:-1])
        wpoly = remainder_mod_monic(19, u)
        if all(x == 0 for x in wpoly):
            ramified_other += 1
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified_other += 1
            continue
        if is_square_int(nrm) is None:
            continue
        norm_pass += 1
        from sympy import Poly, factor_list, symbols
        from sympy import gcd as poly_gcd
        y = symbols("y")
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        if poly_gcd(up, up.diff()).degree() > 0:
            fac = factor_list(up.as_expr())[1]
            if all(e % 2 == 0 for _, e in fac):
                ramified_square += 1
            else:
                ramified_other += 1
            continue
        if base is None:
            base = c33.build_base(19)
        sl, base_local, _ = base
        cfg = c33.SLICES[19]
        for v in crack19.reconstruct_v_exact(19, u, wpoly):
            assert c33.verify_hit(19, u, v), (u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else cfg["gap"](kernel)
            hit = (u, v, kernel, g, new_span)
            hits.append(hit)
            if g == 1:
                raising.append(hit)
            print(f"    PROBE_HIT cell={cell_idx} u={u} v={v} "
                  f"kernel_coords={kernel} c5plusc6={g} "
                  f"new_span={new_span}/6 candidate_only=1",
                  flush=True)
    return dict(cell=cell_idx, supports=len(supports),
                tested=tested, root=root_len,
                norm=len(coeffs), norm_pass=norm_pass,
                hits=len(hits), raising=len(raising),
                ramified_square=ramified_square,
                ramified_other=ramified_other)


def main():
    t0 = time.monotonic()
    c102.check_partition()
    banked = banked_lanes()
    floor = {(c, h) for c in FLOOR_CELLS for h in (0, 1)}
    assert floor <= set(banked), sorted(floor - set(banked))
    cells_killed = sorted({c for c, _ in banked
                           if (c, 0) in banked
                           and (c, 1) in banked})
    batch = next_batch(banked)
    batch_s = ",".join(f"{c}h{h}" for c, h in batch)
    print(f"banked={len(banked)}/72 cells_killed="
          f"{len(cells_killed)}/36 {cells_killed} "
          f"next_batch={batch_s}", flush=True)
    for c, h in batch:
        exact = c102.lane_count(c102.CELLS[c], c102.HALVES[h])
        print(f"  next cell={c} half={h} cell_xy={c102.CELLS[c]} "
              f"tested_exact={exact} cmd=timeout 300 python3 -u "
              f"drafts/crack102.py {c} {h}", flush=True)

    # argv controls: accept next lanes, reject malformed.
    argv_ok = 0
    for c, h in batch:
        idx, label, sup = c102.parse_argv(
            ["crack102.py", str(c), str(h)])
        assert (idx, label, len(sup)) == (c, f"half{h}", 4004)
        argv_ok += 1
    for bad in (["crack102.py"], ["crack102.py", "20"],
                ["crack102.py", "36", "0"],
                ["crack102.py", "20", "2"],
                ["crack102.py", "20", "Q0"],
                ["crack102.py", "20", "0", "extra"]):
        try:
            c102.parse_argv(bad)
        except SystemExit:
            argv_ok += 1
        else:
            raise AssertionError(f"argv accepted {bad}")

    # Mutation controls on the banked validator.
    sample = dict(next(iter(banked.values())))
    muts = [dict(sample, hits=1), dict(sample, raising_hits=1),
            dict(sample, kill=0),
            dict(sample, tested=sample["tested"] + 1),
            dict(sample, c0=sample["c0"] + 1),
            dict(sample, span_to=6)]
    mut_rej = 0
    for mut in muts:
        try:
            validate_record(mut)
        except AssertionError:
            mut_rej += 1
    assert mut_rej == len(muts), mut_rej

    probes = []
    for c in sorted({c for c, _ in batch}):
        tp = time.monotonic()
        p = probe_cell(c)
        p["elapsed_s"] = time.monotonic() - tp
        probes.append(p)
        print(f"  probe cell={c} supports={p['supports']} "
              f"tested={p['tested']} root_survivors={p['root']} "
              f"norm_survivors={p['norm']} "
              f"exact_norm_pass={p['norm_pass']} hits={p['hits']} "
              f"raising_hits={p['raising']} "
              f"ramified_square={p['ramified_square']} "
              f"ramified_other={p['ramified_other']} "
              f"elapsed_s={p['elapsed_s']:.2f} probe_kill=0",
              flush=True)

    tested = sum(p["tested"] for p in probes)
    assert tested == 1859584, tested
    rss_mb = resource.getrusage(
        resource.RUSAGE_SELF).ru_maxrss // 1024
    print(f"RESULT crack105_c19_next_cell banked={len(banked)}/72 "
          f"cells_killed={len(cells_killed)}/36 "
          f"next_batch={batch_s} "
          f"next_tested=27035008_int_31135104_end "
          f"probe_supports={sum(p['supports'] for p in probes)} "
          f"probe_tested={tested} "
          f"probe_root_survivors={sum(p['root'] for p in probes)} "
          f"probe_norm_survivors={sum(p['norm'] for p in probes)} "
          f"probe_hits={sum(p['hits'] for p in probes)} "
          f"probe_raising_hits={sum(p['raising'] for p in probes)} "
          f"mutations_rejected={mut_rej} argv_controls={argv_ok} "
          f"probe_kill=0 span=5/6 gap=c5+c6=1 isoUsed=1 "
          f"kerDimUpper=7 delta_paid=0 closes=0 grh=1 "
          f"elapsed_s={time.monotonic() - t0:.1f} rss_mb={rss_mb}",
          flush=True)
    print("EXIT:0", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
