#!/usr/bin/env python3
"""lane119 C19 verifier: dedupe lane118 27+34, assert cell28 batch.

Re-parses all canonical+lane RESULTs; asserts 27+34 already killed
(not re-run), cell28 halves killed EXIT:0 hits=0, unique banked
66/72, remaining exactly corners {0,30,35}, volume arithmetic exact.
No hit => nothing to exact-verify beyond fields; HIT/RAMIFIED fails.
"""
import glob, re

pat = re.compile(r"RESULT crack102 .*cell=(\d+) piece=half(\d) .*tested=(\d+) "
                 r"hits=(\d+) raising_hits=(\d+).*kill=(\d)")
banked, batch, prior = {}, {}, {}
for path in sorted(glob.glob("drafts/crack102_cell*_half*.log") +
                   glob.glob("drafts/lane11*_c19_cell*.log")):
    txt = open(path).read()
    assert "HIT " not in txt and "RAMIFIED" not in txt, path
    for m in pat.finditer(txt):
        cell, half, tested, hits, raising, kill = map(int, m.groups())
        assert hits == raising == 0 and kill == 1, (path, m.group(0))
        assert "EXIT:0" in txt, path
        if (cell, half) in banked:
            assert banked[(cell, half)] == tested, (path, cell, half)
        banked.setdefault((cell, half), tested)
        if cell == 28 and "lane119" in path:
            batch[(cell, half)] = tested
        if cell in (27, 34) and "lane118" in path:
            prior[(cell, half)] = tested
assert sorted(prior) == [(27, 0), (27, 1), (34, 0), (34, 1)], prior
assert sorted(batch) == [(28, 0), (28, 1)], batch
assert batch[(28, 0)] == batch[(28, 1)] == 27035008
cells = {c for c, _ in banked}
remaining = sorted(set(range(36)) - cells)
assert len(banked) == 66 and len(cells) == 33, (len(banked), len(cells))
assert remaining == [0, 30, 35], remaining
batch_tested = sum(batch.values())
total = 1869643776 + batch_tested  # lane118 cont. cumulative, verified there
assert batch_tested == 54070016 and total == 1923713792
assert 2110524416 - total == 186810624 == 3 * 62270208
print(f"RESULT lane119_c19_verify prior_cells=27,34_deduped batch_cell=28 "
      f"halves=2/2 hits=0 raising=0 kill=1 banked={len(banked)}/72_half-lanes "
      f"cells_killed={len(cells)}/36 tested_batch={batch_tested} "
      f"tested_total={total}/2110524416 remaining_cells={remaining} "
      f"volume_remaining=186810624 span=5/6 gap=c5+c6=1 closes=0")
print("EXIT:0")
