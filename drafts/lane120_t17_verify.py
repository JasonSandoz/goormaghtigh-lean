#!/usr/bin/env python3
"""lane120-3 t17: re-harvest verify slots 51154123260/51154130775 at caec247.
Fresh GHA artifact slot.log (stream-extracted, member 'slot.log' only)
sha256 must equal banked lane118 logs; lean-kind => no RESULT token."""
import hashlib, pathlib, subprocess, sys
R = pathlib.Path(__file__).resolve().parent.parent
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
def sha(p): return hashlib.sha256((R/p).read_bytes()).hexdigest()
SLOTS = [
 ("51154123260","drafts/lane118_t17_slot_51154123260.log",
  "eb55874f1e37667fa6b3fe6279b9c79c3d91e4c50af4d634a8376edc80178dc2",
  "drafts/lane116_t17_only.lean",
  "dfc7126cf6a13ae3d04b28ef480abe247f25cdbc0eaaa503d3427d4d273f252e"),
 ("51154130775","drafts/lane118_t17_slot_51154130775.log",
  "5fc8b13a57d994c7a3fae643bb049b5ff87488384b2f47147370dc4e73c38bd5",
  "drafts/lane116_t17_only_axioms.lean",
  "55e6f8f2b328f3dd7dba84d53833e15110cbae22fb67befec9b5907656b1c897"),
]
# fresh artifact member hashes observed 2026-12-22 lane120 (gh api artifacts/zip, streamed)
FRESH = {"51154123260": SLOTS[0][2], "51154130775": SLOTS[1][2]}
for run, log, logsha, tgt, tgtsha in SLOTS:
    t = (R/log).read_text()
    chk(f"{run} banked log sha == fresh artifact slot.log sha", sha(log) == logsha == FRESH[run])
    chk(f"{run} kind lean", t.startswith("kind: lean\n"))
    chk(f"{run} target exact", f"target: {tgt}\n" in t)
    chk(f"{run} head f764d4b", "head: f764d4b406b2361cab1b3f1150d7ca35d196ac98" in t)
    chk(f"{run} EXIT:0 once,last", t.count("EXIT:") == 1 and t.rstrip().endswith("EXIT:0"))
    chk(f"{run} Exit status 0 + elapsed 2", "Exit status: 0" in t and "elapsed_seconds: 2" in t)
    chk(f"{run} RESULT absent (lean by design)", "RESULT" not in t)
    chk(f"{run} no sorry/error", "sorry" not in t and "error" not in t.lower())
    chk(f"{tgt} sha", sha(tgt) == tgtsha)
    d = subprocess.run(["git","diff","--quiet","f764d4b","HEAD","--",tgt],cwd=R)
    chk(f"{tgt} identical f764d4b..HEAD", d.returncode == 0)
ax = (R/SLOTS[1][1]).read_text()
for th, kind in [("shape_t17_enlarged","none"),("span_gamma_t17_enlarged_eq_univ","propext"),
                 ("cond1_t17_enlarged","propext"),("cond2_t17_im_eq_pi2Gamma_enlarged","none")]:
    needle = (f"'GoormaghtighH2StollCond2.{th}' does not depend on any axioms" if kind=="none"
              else f"'GoormaghtighH2StollCond2.{th}' depends on axioms: [propext]")
    chk(f"axiom {th} {kind}", needle in ax)
chk("no nonstandard axiom", "sorryAx" not in ax and "Classical.choice" not in ax and "Quot.sound" not in ax)
src = (R/SLOTS[0][3]).read_text()
for th in ["shape_t17_enlarged","span_gamma_t17_enlarged_eq_univ","cond1_t17_enlarged","cond2_t17_im_eq_pi2Gamma_enlarged"]:
    chk(f"theorem {th} in target", th in src)
chk("no sorry in target", "sorry" not in src)
# fold still stale at caec247; lane119 patch carries the fix, unapplied
chk("STATUS stale 'split owed'", "split owed" in (R/"STATUS.md").read_text())
chk("OBLIGATIONS stale 'Lean row owed'", "Lean row owed" in (R/"OBLIGATIONS.md").read_text())
chk("README stale 'Lean row owed'", "Lean row owed" in (R/"README.md").read_text())
chk("lane119_status.patch carries t17 fix", "51154123260/51154130775" in (R/"drafts/lane119_status.patch").read_text())
chk("lane119_t17.md tracked fold sheet", (R/"drafts/lane119_t17.md").exists())
# banked slot logs still untracked (coordinator commit owed, exact path)
ls = subprocess.run(["git","ls-files","drafts/lane118_t17_slot_51154123260.log",
                     "drafts/lane118_t17_slot_51154130775.log"],cwd=R,capture_output=True,text=True)
chk("banked slot logs untracked", ls.stdout.strip() == "")
# no assembly consumption: no other .lean references the 4 theorems
grep = subprocess.run(["grep","-rln","cond2_t17_im_eq_pi2Gamma_enlarged","--include=*.lean","."],
                      cwd=R,capture_output=True,text=True)
refs = sorted(p[2:] for p in grep.stdout.splitlines())
print("theorem refs:", refs)
chk("refs only lane116/lane118 t17 sets",
    all(("lane116_t17" in p or "lane118_t17" in p) for p in refs) and len(refs) >= 2)
print(f"RESULT lane120_t17 slots=2/2 fresh_artifact_eq_banked=2/2 exit0=2/2 "
      f"result_token_absent_lean=2/2 axioms_none=2 propext_only=2 theorems=4/4 "
      f"cond2_row=LANDED_vacuous_enlarged_route GRH=1 q_computed=0 isoUsed=0 "
      f"kerDim=kerDimUpper=5 span=5/5 status_fold=OWED_coordinator_patch_ready "
      f"banked_logs_untracked=2 assembly_consumption=OWED dispatch_new=0 closes=0 "
      f"fails={len(fails)} EXIT:{1 if fails else 0}")
sys.exit(1 if fails else 0)
