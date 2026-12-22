#!/usr/bin/env python3
"""lane124-4: verify A3 binding data + D bit-separation vs B chunks."""
import hashlib, re
chunks = []
for k in range(8):
    path = 'drafts/lane114_t18_b0.lean' if k == 0 else f'drafts/lane116_t18_b{k}.lean'
    t = open(path).read()
    m = re.search(r'def pi18_%d.*?\[(\n.*?)\n  \]' % k, t, re.S)
    rows = [[x.strip() == 'true' for x in r.split(',')]
            for r in re.findall(r'\[([^\]]*)\]', m.group(1))]
    assert len(rows) == 256 and all(len(r) == 37 for r in rows), k
    for j, bit in [(23, k & 1), (22, (k >> 1) & 1), (19, (k >> 2) & 1)]:
        assert all(r[j] == bool(bit) for r in rows), (k, j)
    chunks.append(rows)
allr = [r for c in chunks for r in c]
assert len(allr) == 2048 and len(set(map(tuple, allr))) == 2048
assert allr == sorted(allr)
lean = open('drafts/lane124_t18_d.lean').read()
body = re.sub(r'/-.*?-/', '', lean, flags=re.S)
assert 'sorry' not in body and 'native_decide' not in body
assert body.count('decide +kernel') == 26  # 24 bit bounds + lengths + row lengths
for k in range(8):
    for j in (23, 22, 19):
        assert f'theorem lane124_bit{k}_{j} ' in lean
for name in ('lane124_nodup_pi_all_of_chunks', 'lane124_im_eq_pi_all',
             'lane124_pi_lengths', 'lane124_pi_row_lengths'):
    assert f'theorem {name}' in lean
print(f"d_bytes={len(lean)} d_sha256={hashlib.sha256(lean.encode()).hexdigest()}")
print("RESULT lane124_t18_verify chunks=8x256x37 bits19_22_23=chunk_index "
      "global_nodup_py=2048 sorted=1 decides=26 max_decide_rows=256 EXIT:0")
