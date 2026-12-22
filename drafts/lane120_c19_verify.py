#!/usr/bin/env python3
"""lane120 C19 verifier: cells 0+30 batch, exact fields/arithmetic.

Re-parses canonical+lane11*+lane120 RESULTs; asserts batch 4/4
killed EXIT:0 hits=raising=0 tested=31135104 each, unique banked
70/72, remaining exactly corner {35}, volume arithmetic exact.
No hit => no u/v/coords to exact-verify; HIT/RAMIFIED fails.
Also asserts each batch log self-test flags all 1.
"""
import glob, re

pat = re.compile(r"RESULT crack102 .*cell=(\d+) piece=half(\d) .*tested=(\d+) "
                 r"hits=(\d+) raising_hits=(\d+).*kill=(\d)")
banked, batch = {}, {}
for path in sorted(glob.glob("drafts/crack102_cell*_half*.log") +
                   glob.glob("drafts/lane11*_c19_cell*.log") +
                   glob.glob("drafts/lane120_c19_cell*.log")):
    txt = open(path).read()
    assert "HIT " not in txt and "RAMIFIED" not in txt, path
    for m in pat.finditer(txt):
        cell, half, tested, hits, raising, kill = map(int, m.groups())
        assert hits == raising == 0 and kill == 1, (path, m.group(0))
        assert "EXIT:0" in txt, path
        if (cell, half) in banked:
            assert banked[(cell, half)] == tested, (path, cell, half)
        banked.setdefault((cell, half), tested)
        if "lane120" in path:
            assert "self_test partition_exact=1 known_hits_survive=1 " \
                   "sparse_eq_brute=1" in txt, path
            batch[(cell, half)] = tested
assert sorted(batch) == [(0, 0), (0, 1), (30, 0), (30, 1)], batch
assert set(batch.values()) == {31135104}, batch
cells = {c for c, _ in banked}
remaining = sorted(set(range(36)) - cells)
assert len(banked) == 70 and len(cells) == 35, (len(banked), len(cells))
assert remaining == [35], remaining
batch_tested = sum(batch.values())
total = 1923713792 + batch_tested  # lane119 cumulative, verified there
assert batch_tested == 124540416 and total == 2048254208
assert 2110524416 - total == 62270208
print(f"RESULT lane120_c19_verify batch_cells=0,30 halves=4/4 hits=0 "
      f"raising=0 kill=1 banked={len(banked)}/72_half-lanes "
      f"cells_killed={len(cells)}/36 tested_batch={batch_tested} "
      f"tested_total={total}/2110524416 remaining_cells={remaining} "
      f"volume_remaining=62270208 span=5/6 gap=c5+c6=1 closes=0")
print("EXIT:0")
