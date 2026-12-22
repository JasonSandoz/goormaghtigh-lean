#!/usr/bin/env python3
"""lane121-10: combined lane118+119+120 status fold patch (5 files).
Read-only wrt canonical. Applies drafts/lane120_status.patch (itself
including unapplied lane119) in temp, then lane120-banked replacements
audited by drafts/moonshot248.py, emits drafts/lane121_status.patch
vs current canonical STATUS/README/OBLIGATIONS/plan/agents.md.
Apply lane121 ONLY, never lane119/lane120 also. Anchor-guarded,
fails closed if canonical dirty/moved. Re-run before applying:
head churns (venue/delta/t18/poitou landed post-caec247)."""
import difflib, subprocess, sys, tempfile
from pathlib import Path
root=Path(__file__).resolve().parent.parent
CANON=["STATUS.md","README.md","OBLIGATIONS.md","plan.md","agents.md"]
R=[
("STATUS.md","""**As of 2026-12-22 (lane118+lane119 fold at head `caec247`,
apply-ready combined patch `drafts/lane120_status.patch`,
which includes the unapplied lane118 fold
`drafts/lane119_status.patch` -- apply lane120 only, never
both; supersedes the lane114-117 fold headline below where""",
"""**As of 2026-12-22 (lane118+lane119+lane120 fold, base head
`caec247`, artefacts since landed on ref by lane121 commits;
apply-ready combined patch `drafts/lane121_status.patch`,
which includes `drafts/lane120_status.patch` (itself
including the lane118 fold `drafts/lane119_status.patch`)
-- apply lane121 only, never lane119/lane120 also;
supersedes the lane114-117 fold headline below where"""),
("STATUS.md","""51154123260/51154130775, head f764d4b, axioms 2 none +
2 propext-only; lane118 4-chunk set NOT dispatched,
dispatch one set only).""",
"""51154123260/51154130775, head f764d4b, axioms 2 none +
2 propext-only; re-harvested lane120 EXIT:0, dispatch_new=0;
lane118 4-chunk set NOT dispatched, dispatch one set only)."""),
("STATUS.md","""nothing. C19 crack102 deg17: 66/72 half-lanes (33/36
cells) killed EXIT:0 hits=0 (26+33, then 27+34 deduped
from lane118 logs, then cell 28 lane119-3, logs committed;
27/34 logs still untracked in tree -- commit them to bank
66/72 in-repo, do not quote 66/72 from HEAD alone until
then), tested 1,923,713,792/2,110,524,416, remaining
6 half-lanes / 3 cells (0,30,35), all corners G4-held,
next = G4 corner decision; span 5/6 gap c5+c6=1,
isoUsed=1, kerDimUpper=7, GRH=1; canonical-log fold
apply-ready (48->66), not yet run.""",
"""nothing. C19 crack102 deg17: 70/72 half-lanes (35/36
cells) killed EXIT:0 hits=0 (66/72 as before, then cells
0+30 lane120 4/4 halves, tested batch 124,540,416; logs
now on ref), tested 2,048,254,208/2,110,524,416, remaining
2 half-lanes / 1 cell (35, corner, volume 62,270,208),
next = cell 35 both halves exhausts the box (G4 corner);
span 5/6 gap c5+c6=1, isoUsed=1, kerDimUpper=7, GRH=1;
canonical-log fold apply-ready, not yet run."""),
("STATUS.md","""t10 subset literal (790 entries, exact margin +1.000858)
untracked/not on ref -- do NOT dispatch until committed.
t11/C13 BDDFCertData literals emitted lane119-7 EXIT:0
(subset FP margins +1.000054/+1.002876), Lean-unchecked,
untracked/not on ref.""",
"""t10 subset literal (790 entries, exact margin +1.000858);
lane120 r4 wiring (3 theorems, exact-verified EXIT:0,
gamma split 577+2531=3108) now on ref, Lean-UNCHECKED,
dispatch pending -- margin is not payment. t11/C13
BDDFCertData literals lane119-7 EXIT:0 (subset FP margins
+1.000054/+1.002876); lane120 audit imports 23/23 x2,
sorry=0 x2, shas match; now on ref, Lean-unchecked."""),
("STATUS.md","""main landing + axioms + mutations owed; promotions=0, no
promotion claim.""",
"""main landing owed; mutations 14/14 lane120 (2 nonbinding:
alpha0_literal, digest_value), axioms scratch 19 theorems
now on ref, slot verdict owed; promotions=0, no
promotion claim."""),
("STATUS.md","""per pilot gate; fix untested, regen+pilot owed. Bridge not""",
"""per pilot gate; lane120 fix gen+verify EXIT:0 (9 files,
2 core-name fixes/file), now on ref, UNDISPATCHED,
pilot-first gate, fix Lean-untested. Bridge not"""),
("STATUS.md","""(7) Assembly: fields still 8; venue+step4 patches now
applied-uncommitted in worktree (exact post-image shas,
workflow +33/-0, bridge +12/-4), venue NOT on pushed ref
so smoke NOT dispatched; land by exact-path split commits
with smoke between pushes, never a sweep.""",
"""(7) Assembly: fields still 8; venue patch LANDED on ref
post-caec247 (repo_deps input), step4 bridge patch still
applied-uncommitted in worktree (+12/-4), smoke verdict
owed before step4 lands; exact-path commits, never a sweep."""),
("STATUS.md","""lane116-230 (Aurifeuillean), 230-238, 243 (function-field
CF) and 244 (Bilu-Tichy standard pairs) KILLED; 239 LIVE
at t12 (verified above), KILLED at C19 in its space. Next:
C19 commit 27/34 logs + canonical fold + G4 corners + iso;
t12 generator bank + 5-saturation; Poitou ceiling patch
apply + commit subset/t11/C13 literals then dispatch;
Coleman canonical 2-file landing; t18 lemma fix + pilot
redispatch; assembly split-land venue, smoke, step4;""",
"""lane116-230 (Aurifeuillean), 230-238, 243 (function-field
CF), 244 (Bilu-Tichy standard pairs), 245 (rational-function
v=a/b at C19) and 246 (reduction-mod-l saturation/q-purity)
KILLED; 239 LIVE at t12 (verified above), KILLED at C19.
Next: C19 cell 35 + canonical fold + iso; t12 generator
bank + 5-saturation; Poitou ceiling patch apply + dispatch
on-ref subset/t11/C13 literals; Coleman canonical landing
+ axioms slot; t18 pilot dispatch (on ref, pilot-first);
assembly smoke then step4 land;"""),
("README.md","## Status delta 2026-12-22 (lane118+lane119 fold, head `caec247`; combined patch `drafts/lane120_status.patch`, includes unapplied lane119 patch -- apply lane120 only)",
"## Status delta 2026-12-22 (lane118+lane119+lane120 fold, base `caec247`; combined patch `drafts/lane121_status.patch`, includes lane120/lane119 patches -- apply lane121 only)"),
("README.md","""crack102 66/72 half-lanes killed, 27/34 logs untracked
-- commit to bank in-repo, remaining corners 0/30/35
G4-held)""",
"""crack102 70/72 half-lanes killed, logs on ref, remaining
cell 35 only, G4 corner)"""),
("README.md","""ceiling patch apply-ready
2 files/4 hunks, canonical unpatched, t10 subset + t11/C13
literals emitted EXIT:0 but untracked/not on ref,
Lean-unchecked, do not dispatch yet.""",
"""ceiling patch apply-ready
2 files/4 hunks, canonical unpatched; t10 subset (margin
+1.000858) + lane120 wiring and t11/C13 literals (imports
23/23 x2, sorry=0) now on ref, Lean-unchecked, dispatch
pending, margin != paid."""),
("README.md","""canonical 2-file land-ready manifest, not on ref). t18
bridge wave 1 19/19 EXIT:0, nodup_pi wave 2 0/8 SIGTERM,
pilot 51155637174 EXIT:1, c0-c7 not dispatched. Assembly
fields still 8 (venue+step4 applied-uncommitted, venue
not on ref, smoke not dispatched, split-land owed).
Phi checked in pieces only. Moonshots 228-238 killed, 239""",
"""canonical 2-file land-ready manifest, not on ref;
mutations 14/14, 2 nonbinding, axioms scratch on ref).
t18 bridge wave 1 19/19 EXIT:0, nodup_pi wave 2 0/8
SIGTERM, pilot 51155637174 EXIT:1; lane120 fixed
pilot+c0-c7 on ref, undispatched, pilot-first. Assembly
fields still 8 (venue landed on ref, step4 uncommitted,
smoke owed). Phi checked in pieces only. Moonshots
228-238, 243-246 killed, 239"""),
("OBLIGATIONS.md","""Dated delta 2026-12-22 (lane118+lane119 fold, head `caec247`;
combined patch `drafts/lane120_status.patch`, includes
unapplied lane119 patch -- apply lane120 only): no row""",
"""Dated delta 2026-12-22 (lane118+lane119+lane120 fold,
base `caec247`; combined patch `drafts/lane121_status.patch`,
includes lane120/lane119 patches -- apply lane121 only): no row"""),
("OBLIGATIONS.md","""only; ceiling patch apply-ready 2 files/4 hunks, canonical
unpatched; t10 subset + t11/C13 literals emitted EXIT:0,
untracked/not on ref, Lean check owed, no dispatch yet;""",
"""only; ceiling patch apply-ready 2 files/4 hunks, canonical
unpatched; t10 subset margin +1.000858 + lane120 wiring
and t11/C13 literals (imports 23/23 x2, sorry=0) on ref,
Lean check/dispatch owed, margin != paid;"""),
("OBLIGATIONS.md","""owed; nodup pilot 51155637174 EXIT:1, c0-c7 not dispatched),
C19 5/6 (66/72 half-lanes killed, 27/34 logs untracked --
commit to bank, corners 0/30/35 G4-held, iso owed)""",
"""owed; nodup pilot 51155637174 EXIT:1, lane120 fixed
pilot+c0-c7 on ref undispatched pilot-first),
C19 5/6 (70/72 half-lanes killed, logs on ref, cell 35
only G4 corner, iso owed)"""),
("OBLIGATIONS.md","""venue/step4 applied-uncommitted, venue not on ref, smoke
not dispatched, split-land owed -- no assembly row moves.
Moonshots 243/244 KILLED, no row moves.""",
"""venue landed on ref, step4 applied-uncommitted, smoke
owed -- no assembly row moves. Coleman mutations 14/14
(2 nonbinding), axioms scratch on ref, promotions=0.
Moonshots 243/244/245/246 KILLED, no row moves."""),
("plan.md","## Execution fold 2026-12-22 (lane118+lane119, head `caec247`; combined patch `drafts/lane120_status.patch`, includes unapplied lane119 patch -- apply lane120 only; supersedes below where conflicts)",
"## Execution fold 2026-12-22 (lane118+lane119+lane120, base `caec247`; combined patch `drafts/lane121_status.patch`, includes lane120/lane119 -- apply lane121 only; supersedes below where conflicts)"),
("plan.md","""bank generators owed); C19 66/72 half-lanes (commit 27/34
logs to bank, canonical fold, corners 0/30/35 G4-held,
gap c5+c6=1, iso owed); record-level delta MET
t15 16/16 +2.488271 / t16 32/32 +2.216737 (met != paid,
delta_paid=0 outside t9; Poitou ceiling patch apply,
commit t10 subset + t11/C13 literals, then dispatch);
Coleman fused PASS EXIT:0 51151868211 (canonical 2-file
landing owed, promotions=0); t18 wave 1 19/19 EXIT:0,
nodup_pi 0/8 SIGTERM, pilot 51155637174 EXIT:1 c0-c7 held
(lemma fix + pilot redispatch + integration owed);
assembly venue/step4 applied-uncommitted, venue not on
ref, smoke held, fields 8; moonshots 228-238, 243, 244
killed, 239 live t12. Queue: assembly split-land + smoke;
C19 log commit/G4; t12 banking/5-saturation; C19
fold+bank/verify 27+34+iso; Poitou checker; Coleman landing;""",
"""bank generators owed); C19 70/72 half-lanes (logs on ref,
cell 35 only, gap c5+c6=1, iso owed); record-level delta
MET t15 16/16 +2.488271 / t16 32/32 +2.216737 (met !=
paid, delta_paid=0 outside t9; Poitou ceiling patch apply,
dispatch on-ref t10 subset margin +1.000858 + t11/C13
imports 23/23); Coleman fused PASS EXIT:0 51151868211,
mutations 14/14 (2 nonbinding), axioms on ref (canonical
landing owed, promotions=0); t18 wave 1 19/19 EXIT:0,
nodup_pi 0/8 SIGTERM, pilot 51155637174 EXIT:1, lane120
fixed pilot+c0-c7 on ref undispatched pilot-first;
assembly venue landed, step4 uncommitted, smoke owed,
fields 8; moonshots 228-238, 243-246 killed, 239 live
t12. Queue: C19 cell35+fold+iso; assembly smoke/step4;
t12 banking/5-saturation; Poitou checker; Coleman landing;"""),
("agents.md","""  interpolated/priced figures are labelled as such or not
  folded. Bank shard/record logs same turn as margin claims.""",
"""  interpolated/priced figures are labelled as such or not
  folded. Bank shard/record logs same turn as margin claims.
- When a predecessor fold is still unapplied, ship ONE
  combined anchor-checked patch (apply newest only, never
  stack folds) and audit folded claims against logs first
  (lane120/121: head moved mid-lane, venue/delta/t18/Poitou
  landed post-base -- fold current on-ref state, not the
  base-head snapshot, and re-run the generator at apply)."""),
]
SOURCES={"drafts/lane120_c19.md":["70/72"],"drafts/lane120_t17.md":["LANDED"],
"drafts/lane120_t18.md":["dispatched=0"],"drafts/lane120_coleman.md":["mutations=14/14"],
"drafts/lane120_poitou.md":["+1.000858"],"drafts/lane120_delta.md":["imports=23/23"],
"drafts/lane120_assembly.md":["venue_not_on_ref"],"drafts/moonshot245.md":["KILLED"],
"drafts/moonshot246.md":["KILLED"],"drafts/moonshot248.log":["AUDIT_PASS"]}
def sh(*a,cwd=root): return subprocess.run(a,cwd=cwd,capture_output=True,text=True)
def main():
 head=sh("git","rev-parse","--short","HEAD").stdout.strip()
 for f in CANON:
  if sh("git","diff","--quiet","HEAD","--",f).returncode:
   print(f"FAIL canonical dirty: {f}"); return 1
 for f,anchors in SOURCES.items():
  txt=(root/f).read_text(errors="replace")
  for a in anchors:
   if a not in txt: print(f"FAIL source anchor {a!r} in {f}"); return 1
 orig={f:(root/f).read_text() for f in CANON}
 with tempfile.TemporaryDirectory() as td:
  td=Path(td)
  for f in CANON: (td/f).write_text(orig[f])
  r=sh("git","apply",str(root/"drafts/lane120_status.patch"),cwd=td)
  if r.returncode: print("FAIL lane120 patch in temp:",r.stderr); return 1
  new={f:(td/f).read_text() for f in CANON}
 for f,old,repl in R:
  n=new[f].count(old)
  if n!=1: print(f"FAIL anchor count={n} in {f}: {old[:80]!r}"); return 1
  new[f]=new[f].replace(old,repl)
 patch=[]; hunks=0
 for f in CANON:
  d=list(difflib.unified_diff(orig[f].splitlines(keepends=True),new[f].splitlines(keepends=True),fromfile=f"a/{f}",tofile=f"b/{f}"))
  hunks+=sum(1 for l in d if l.startswith("@@")); patch+=d
 (root/"drafts/lane121_status.patch").write_text("".join(patch))
 with tempfile.TemporaryDirectory() as td:
  td=Path(td)
  for f in CANON: (td/f).write_text(orig[f])
  r=sh("git","apply","--check",str(root/"drafts/lane121_status.patch"),cwd=td)
  if r.returncode: print("FAIL lane121 check:",r.stderr); return 1
  r=sh("git","apply",str(root/"drafts/lane121_status.patch"),cwd=td)
  if r.returncode: print("FAIL lane121 apply temp:",r.stderr); return 1
  for f in CANON:
   if (td/f).read_text()!=new[f]: print(f"FAIL temp postimage {f}"); return 1
 print(f"RESULT lane121_status head={head} base=caec247 combined_patch=drafts/lane121_status.patch files=5 hunks={hunks} replacements={len(R)} includes_lane120_patch=1 apply_check=temp_PASS canonical_edited=0 committed=0 c19=70/72_cell35 t17_cond2=LANDED_GRH t18=on_ref_undispatched coleman_mut14_prom0 poitou=+1.000858_unchecked delta_imports23 assembly=venue_landed_step4_uncommitted moon245_246=KILLED audit=moonshot248_PASS delta_paid=t9_only closes=0 judgement=86/60_unchanged")
 print("EXIT:0"); return 0
if __name__=="__main__": sys.exit(main())
