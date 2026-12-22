#!/usr/bin/env python3
"""lane121 C19 verifier: cell35 batch, box exhaustion 72/72.
Re-parses canonical+lane11*+lane120+lane121 RESULTs; asserts
batch 2/2 killed EXIT:0 hits=raising=0 tested=31135104 each,
unique banked 72/72, all 36 cells, remaining none, volume exact.
No hit => no u/v/coords; HIT/RAMIFIED in batch fails.
"""
import glob, re
pat = re.compile(r"RESULT crack102 .*cell=(\d+) piece=half(\d) .*tested=(\d+) "
                 r"hits=(\d+) raising_hits=(\d+).*kill=(\d)")
banked, batch = {}, {}
for path in sorted(glob.glob("drafts/crack102_cell*_half*.log") +
                   glob.glob("drafts/lane11*_c19_cell*.log") +
                   glob.glob("drafts/lane120_c19_cell*.log") +
                   glob.glob("drafts/lane121_c19_cell*.log")):
    txt = open(path).read()
    for m in pat.finditer(txt):
        cell, half, tested, hits, raising, kill = map(int, m.groups())
        assert hits == raising == 0 and kill == 1, (path, m.group(0))
        assert "EXIT:0" in txt, path
        if (cell, half) in banked:
            assert banked[(cell, half)] == tested, (path, cell, half)
        banked.setdefault((cell, half), tested)
        if "lane121" in path:
            assert "HIT " not in txt and "RAMIFIED" not in txt, path
            assert "self_test partition_exact=1 known_hits_survive=1 sparse_eq_brute=1" in txt, path
            assert "c0=3 c_top=3" in m.group(0), path
            batch[(cell, half)] = tested
assert sorted(batch) == [(35, 0), (35, 1)], batch
assert set(batch.values()) == {31135104}, batch
cells = {c for c, _ in banked}
remaining = sorted(set(range(36)) - cells)
# every cell both halves
assert banked.keys() == {(c,h) for c in range(36) for h in (0,1)}, (len(banked), remaining)
assert len(banked) == 72 and len(cells) == 36 and remaining == []
batch_tested = sum(batch.values())
total = 2048254208 + batch_tested  # lane120 cumulative
assert batch_tested == 62270208 and total == 2110524416, (batch_tested, total)
assert sum(banked.values()) == 2110524416, sum(banked.values())
print(f"RESULT lane121_c19_verify batch_cell=35 halves=2/2 hits=0 raising=0 kill=1 "
      f"banked={len(banked)}/72_half-lanes cells_killed={len(cells)}/36 "
      f"tested_batch={batch_tested} tested_total={total}/2110524416 "
      f"remaining_cells={remaining} volume_remaining=0 box_exhausted=1 "
      f"span=5/6 gap=c5+c6=1 closes=0")
print("EXIT:0")
