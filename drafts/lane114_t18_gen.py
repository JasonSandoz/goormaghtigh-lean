#!/usr/bin/env python3
"""lane114 t18 pilot: emit maxRecDepth-fixed copies of B0/C0 pilot targets.

B0 slot.log (run 51136872751, head d1b629d) EXIT:1 in 5s:
  swarm122_t18_chunk0.lean:4:4 / :264:4 maximum recursion depth
  (256-row List (List Bool) literal elaboration, default maxRecDepth).
Fix is the repo's existing idiom (108 uses): set_option maxRecDepth 10000.
No data/theorem change: output = header + verbatim source.
A1 (11x37 core) needs no fix unless its slot says otherwise.
"""
import hashlib, pathlib
D = pathlib.Path(__file__).parent
JOBS = [("drafts/swarm122_t18_chunk0.lean", "lane114_t18_b0.lean", "B0"),
        ("drafts/swarm121_t18_shape_chunk0.lean", "lane114_t18_c0.lean", "C0")]
for src, out, tag in JOBS:
    text = (D.parent / src).read_text()
    assert "maxRecDepth" not in text and "sorry" not in text
    header = (f"/- lane114 t18 pilot {tag}: verbatim {src} with maxRecDepth fix\n"
              f"   (B0 run 51136872751 EXIT:1 maxRecDepth at literal defs). -/\n"
              f"set_option maxRecDepth 10000\n\n")
    (D / out).write_text(header + text)
    print(tag, out, hashlib.sha256((header + text).encode()).hexdigest(),
          len(header + text))
print("RESULT lane114_t18_gen emitted=2 EXIT:0")
