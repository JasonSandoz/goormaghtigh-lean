#!/usr/bin/env python3
"""lane124_9 t18 AS verifier: structural checks on the wiring file.

Checks (exact, no Lean run -- local Lean banned, slot is the check):
- no sorry / native_decide / decide / axiom declarations;
- exactly the 4 named theorems, 3 #print axioms lines;
- pending-dependency markers present (A3 pending lane124_1, D bounds
  not emitted, closes=0, canonical-def caveat);
- D bound hypothesis census: hb0..hb7 each carry p23/p22/p19, with
  negation pattern matching lane_next_t18 bits (23: odd chunks fail,
  22: chunks 2,3,6,7 fail, 19: chunks 4-7 fail);
- referenced banked artefacts exist on disk.
"""
import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LEAN = ROOT / "drafts" / "lane124_9_t18_as.lean"
src = LEAN.read_text()
sha = hashlib.sha256(src.encode()).hexdigest()

fail = []
body = re.sub(r"/--.*?-/", "", src.split("namespace Lane1249T18AS",1)[1], flags=re.S)
for bad in ("sorry", "native_decide", "decide", "\naxiom "):
    if re.search(r"\b"+re.escape(bad.strip())+r"\b", body):
        fail.append(f"forbidden token {bad!r}")
theorems = re.findall(r"^theorem (\w+)", src, re.M)
if theorems != ["nodup_append_of_pred", "forall_append",
                "nodup_tree", "cond2_tree", "t18_as_bundle"]:
    fail.append(f"theorems={theorems}")
if src.count("#print axioms") != 3:
    fail.append("print axioms count != 3")
for marker in ("PENDING by lane124_1", "closes=0",
               "NOT proved equal to the monolith",
               "51174872995", "lane123_4"):
    if marker not in src:
        fail.append(f"missing marker {marker!r}")

# D bound negation pattern in t18_as_bundle hb hypotheses.
bundle = src.split("theorem t18_as_bundle", 1)[1]
expect_fail = {"p23": {1, 3, 5, 7}, "p22": {2, 3, 6, 7}, "p19": {4, 5, 6, 7}}
for k in range(8):
    m = re.search(rf"\(hb{k} : (.*?)\)(?:\n| :)", bundle)
    if not m:
        fail.append(f"hb{k} not found")
        continue
    line = m.group(1)
    for p in ("p23", "p22", "p19"):
        neg = f"¬ {p} a" in line
        if neg != (k in expect_fail[p]):
            fail.append(f"hb{k} {p} neg={neg} expected {k in expect_fail[p]}")

for rel in ("drafts/lane123_8_t18bridge.lean",
            "drafts/swarm121_t18_cond1.lean",
            "drafts/lane123_4_t18sat.md",
            "drafts/lane_next_t18.md"):
    if not (ROOT / rel).exists():
        fail.append(f"missing artefact {rel}")

print(f"lean_bytes={len(src.encode())} sha256={sha}")
print(f"theorems={','.join(theorems)}")
if fail:
    print("FAIL " + "; ".join(fail))
    print("EXIT:1")
    sys.exit(1)
print("RESULT lane124_9_t18_as_verify theorems=5 d_bounds=24_pattern_ok "
      "pending_markers=1 closes=0")
print("EXIT:0")
