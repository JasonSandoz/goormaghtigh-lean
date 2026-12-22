#!/usr/bin/env python3
"""lane118-10 anchor check: STATUS.md working tree vs HEAD 40163f3.
Read-only. Present anchors = hunk old-texts (must count exactly 1 in WT)
and no-change facts. Absent anchors = lane118 additions not yet applied
and superseded lane117_status stale numbers."""
import subprocess, sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent
wt = (root / "STATUS.md").read_text()
head = subprocess.run(["git", "show", "HEAD:STATUS.md"], cwd=root,
                      capture_output=True, text=True, check=True).stdout
present_once = [
    # hunk old-text anchors
    "**As of 2026-12-22 (lane114+lane115+lane116+lane117 fold at\nhead `40163f3`;",
    "by this fold -- do not fold them again). H2 OPEN, closes=0,",
    "gap c5+c6=1, t12 7/7 (moonshot239 v-first, below); span alone",
    "(`drafts/lane117_c19_canonical_fold.sh`, lane116+117 logs\nmissing from canonical names), not yet run. t12: moonshot239",
    "5/7->7/7 full in the computed GRH-conditional kernel",
    "C0-C7 nodup_pi: 0/8, all SIGTERM 143 (~61-154s, no slot.log)",
    "239 LIVE at\nt12 (above), KILLED at C19 in its space.",
    "C19 canonical fold then 26+33 + last gap + iso; t12 generator\nbank + cond2-vacuity dispatch;",
    # no-change facts already folded in WT headline
    "~86% unconditional / ~60%",
    "delta_paid=0\noutside t9",
    "19/19 slots EXIT:0",
    "banked 56/72 half-lanes (28/36",
    "next batch 26+33",
    "6146-line monolith",
    "checkBDDFMargin=False\nby 51.165",
    "corrected margin +8.887",
    "canonical target not on pushed ref",
    "venue unlanded so smoke NOT",
    "record-level acceptance refused both",
]
absent = ["lane118", "PENDING lane118-1", "51149924993", "Wave 3",
          "52/72", "union 1,208", "CLAIM 5/7"]
ok = True
for a in present_once:
    c = wt.count(a); print(f"PRESENT count={c} {a!r}"); ok &= c == 1
for a in absent:
    c = wt.count(a); print(f"ABSENT  count={c} {a!r}"); ok &= c == 0
# apply-order guard: WT headline fold is uncommitted, absent at HEAD
for a in ["lane114+lane115+lane116+lane117 fold", "banked 56/72"]:
    cw, ch = wt.count(a), head.count(a)
    print(f"WTvsHEAD wt={cw} head={ch} {a!r}"); ok &= cw == 1 and ch == 0
# iso discharged / promotions anchors (count>=1 acceptable)
for a in ["DISCHARGED (GHA 51136831968", "promotions=0", "byte-identical"]:
    c = wt.count(a); print(f"PRESENT>=1 count={c} {a!r}"); ok &= c >= 1
print(f"RESULT lane118_status anchors_ok={int(ok)} present_once={len(present_once)} absent={len(absent)}")
print("EXIT:0" if ok else "EXIT:1")
sys.exit(0 if ok else 1)
