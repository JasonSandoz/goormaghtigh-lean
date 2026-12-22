#!/usr/bin/env python3
"""lane118 C19 continuation verifier: parse banked crack102 RESULTs.

Asserts cells 27+34 (this batch) killed EXIT:0 hits=0, unique banked
half-lanes = 64/72, remaining cells exactly {0,28,30,35}, volume
arithmetic exact. No hit => nothing to exact-verify beyond fields;
any HIT/RAMIFIED line fails loudly.
"""
import glob, re, sys

pat = re.compile(r"RESULT crack102 .*cell=(\d+) piece=half(\d) .*tested=(\d+) "
                 r"hits=(\d+) raising_hits=(\d+).*kill=(\d)")
banked, batch = {}, {}
for path in sorted(glob.glob("drafts/crack102_cell*_half*.log") +
                   glob.glob("drafts/lane11*_c19_cell*.log")):
    txt = open(path).read()
    assert "HIT " not in txt and "RAMIFIED" not in txt, path
    for m in pat.finditer(txt):
        cell, half, tested, hits, raising, kill = map(int, m.groups())
        assert hits == raising == 0 and kill == 1, (path, m.group(0))
        assert "EXIT:0" in txt, path
        banked.setdefault((cell, half), tested)
        if cell in (27, 34) and "lane118" in path:
            batch[(cell, half)] = tested
assert sorted(batch) == [(27, 0), (27, 1), (34, 0), (34, 1)], batch
assert batch[(27, 0)] == batch[(27, 1)] == 27035008
assert batch[(34, 0)] == batch[(34, 1)] == 31135104
cells = {c for c, _ in banked}
remaining = sorted(set(range(36)) - cells)
assert len(banked) == 64 and len(cells) == 32, (len(banked), len(cells))
assert remaining == [0, 28, 30, 35], remaining
batch_tested = sum(batch.values())
total = 1753303552 + batch_tested  # lane118 26+33 cumulative, verified there
assert batch_tested == 116340224 and total == 1869643776
assert 2110524416 - total == 240880640 == 3 * 62270208 + 54070016
print(f"RESULT lane118_c19_verify batch_cells=27,34 halves=4/4 hits=0 "
      f"raising=0 kill=1 banked={len(banked)}/72_half-lanes "
      f"cells_killed={len(cells)}/36 tested_batch={batch_tested} "
      f"tested_total={total}/2110524416 remaining_cells={remaining} "
      f"volume_remaining=240880640 span=5/6 gap=c5+c6=1 closes=0")
print("EXIT:0")
