#!/usr/bin/env python3
"""lane116 t16 full-32 scorer. Reuses lane115 method: W per verified
record = sum_m 4 log p/(p^m+1) * f_plateau(m log p, A=65, B_taper=60)
(bddf_certified_scorer.terms_of_Q/W), dedupe (p,r), margin incl-all-S
= W + W_S(9.1879288114) - ceiling(55.9937). Control: excluding shard11
must reproduce lane115 TOTAL31 W=48.685650 margin=+1.879879.
Inputs: /tmp/lane115_t16/shard<k>.log (31, GP-verified lane115) +
drafts/lane116_t16_tmp/shard11.log (GP-verified lane116)."""
import math, re, sys
sys.path.insert(0, "drafts")
from bddf_plateau import f_plateau

A, BT, W_S, CEIL = 65, 60, 9.1879288114, 55.9937
pat = re.compile(r"^PAIRED p=(\d+) r=(\d+) e=0 ")

def w_of_p(p):
    lq, tot, m = math.log(p), 0.0, 1
    while True:
        c = 4.0 * lq / (p ** m + 1)
        if c < 1e-13 and m > 1:
            break
        x = m * lq
        if x < A + 2 * BT:
            tot += c * f_plateau(x, A, BT)
        m += 1
        if m > 200:
            break
    return tot

seen, per = set(), {}
for k in range(32):
    path = ("drafts/lane116_t16_tmp/shard11.log" if k == 11
            else f"/tmp/lane115_t16/shard{k}.log")
    cnt, w = 0, 0.0
    for line in open(path):
        mm = pat.match(line)
        if not mm:
            continue
        p, r = int(mm.group(1)), int(mm.group(2))
        assert (p, r) not in seen, ("dupe", p, r)
        seen.add((p, r)); cnt += 1; w += w_of_p(p)
    per[k] = (cnt, w)
    print(f"shard={k} records={cnt} W={w:.6f}")
tot31 = sum(v[1] for k, v in per.items() if k != 11)
rec31 = sum(v[0] for k, v in per.items() if k != 11)
print(f"CONTROL31 records={rec31} W={tot31:.6f} "
      f"margin_incl_allS={tot31 + W_S - CEIL:+.6f} "
      f"(lane115 W=48.685650 margin=+1.879879)")
assert rec31 == 399595 and abs(tot31 - 48.685650) < 5e-7, tot31
tot = sum(v[1] for v in per.values())
rec = sum(v[0] for v in per.values())
print(f"TOTAL32 records={rec} unique={len(seen)} dupes=0 W_verified_gp={tot:.6f} "
      f"W_shard11={per[11][1]:.6f} records_shard11={per[11][0]} "
      f"W_S={W_S} ceiling={CEIL} margin_incl_allS={tot + W_S - CEIL:+.6f} "
      f"need_nonS={CEIL - W_S:.6f} margin_ge_1={int(tot + W_S - CEIL >= 1)} "
      f"A={A} B_taper={BT} B0=6000000 delta_paid=0 poitou_owed=1 grh=1")
