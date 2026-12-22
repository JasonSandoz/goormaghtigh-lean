#!/usr/bin/env python3
"""lane115: split lane114_t18_c0.lean (killed SIGTERM 143 x3, no slot.log)
into fault-localising pieces. Verbatim defs/theorems, no data change.
- c0_shape: both defs + shape_chunk0_lengths only (expected ~B0 cost, 8s)
- c0_nodup_pi: pi18_0 def only + nodup_pi_chunk0 only.
  nodup_im_chunk0 dropped: redundant, follows from B0 eq_chunk0
  (im18_0 = pi18_0, EXIT:0 run 51140591008) by rewriting in assembly.
"""
import hashlib, pathlib
src = pathlib.Path("drafts/lane114_t18_c0.lean").read_text()
assert hashlib.sha256(src.encode()).hexdigest() == \
    "a6741d168e926e210bbc81c83ecc86c906551d7e5041482226b93f50e4edb12b"
head = ("set_option maxRecDepth 10000\n\n")
pi_start = src.index("def pi18_0")
im_start = src.index("def im18_0")
shape_start = src.index("theorem shape_chunk0_lengths")
nodup_pi_start = src.index("theorem nodup_pi_chunk0")
nodup_im_start = src.index("theorem nodup_im_chunk0")
pi_def, im_def = src[pi_start:im_start], src[im_start:shape_start]
shape_thm = src[shape_start:nodup_pi_start]
nodup_pi_thm = src[nodup_pi_start:nodup_im_start]
for seg, rows in [(pi_def, 256), (im_def, 256)]:
    assert seg.count("[false") + seg.count("[true") == rows, rows
shape = ("/- lane115 t18 C0-shape: verbatim defs+shape theorem from\n"
         "   drafts/lane114_t18_c0.lean; nodup theorems split out. -/\n"
         + head + pi_def + im_def + shape_thm)
nodup = ("/- lane115 t18 C0-nodup-pi: verbatim pi18_0 def + nodup_pi_chunk0\n"
         "   from drafts/lane114_t18_c0.lean; im def/theorem dropped\n"
         "   (nodup_im follows from B0 eq_chunk0). -/\n"
         + head + pi_def + nodup_pi_thm)
for name, text in [("drafts/lane115_t18_c0_shape.lean", shape),
                   ("drafts/lane115_t18_c0_nodup_pi.lean", nodup)]:
    pathlib.Path(name).write_text(text)
    print(name, len(text.encode()),
          hashlib.sha256(text.encode()).hexdigest())
print("EXIT:0")
