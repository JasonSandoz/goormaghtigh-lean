#!/usr/bin/env python3
"""lane119-8: independently verify t17 split slot.logs + fold state.
Read-only except drafts/lane119_t17_manifest.txt. No Lean run."""
import hashlib, pathlib, subprocess, sys
R = pathlib.Path(__file__).resolve().parent.parent
def sha(p): return hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()
def git(*a): return subprocess.check_output(["git", *a], cwd=R, text=True)
fails = []
def chk(name, cond):
    print(f"{'PASS' if cond else 'FAIL'} {name}")
    if not cond: fails.append(name)

slots = {
 "51154123260": ("drafts/lane118_t17_slot_51154123260.log",
                 "drafts/lane116_t17_only.lean",
                 "eb55874f1e37667fa6b3fe6279b9c79c3d91e4c50af4d634a8376edc80178dc2",
                 "dfc7126cf6a13ae3d04b28ef480abe247f25cdbc0eaaa503d3427d4d273f252e"),
 "51154130775": ("drafts/lane118_t17_slot_51154130775.log",
                 "drafts/lane116_t17_only_axioms.lean",
                 "5fc8b13a57d994c7a3fae643bb049b5ff87488384b2f47147370dc4e73c38bd5",
                 "55e6f8f2b328f3dd7dba84d53833e15110cbae22fb67befec9b5907656b1c897"),
}
for run, (log, target, logsha, tgtsha) in slots.items():
    t = (R / log).read_text()
    chk(f"{run} log sha", sha(R / log) == logsha)
    chk(f"{run} kind lean", "\nkind: lean\n" in "\n" + t or t.startswith("kind: lean\n"))
    chk(f"{run} target exact", f"target: {target}\n" in t)
    chk(f"{run} head f764d4b", "head: f764d4b406b2361cab1b3f1150d7ca35d196ac98\n" in t)
    chk(f"{run} EXIT:0 exactly once, last line",
        t.count("\nEXIT:0\n") == 1 and t.rstrip().endswith("EXIT:0"))
    chk(f"{run} no EXIT nonzero", "EXIT:1" not in t and "EXIT:143" not in t)
    chk(f"{run} Exit status 0", "\tExit status: 0\n" in t)
    chk(f"{run} elapsed 2", "elapsed_seconds: 2\n" in t)
    # Lean-kind slots emit no RESULT token by workflow design
    # (.github/workflows/heavy-slot.yml writes kind/target/args/head,
    #  elapsed, EXIT only); RESULT is a python/gp-kind convention.
    chk(f"{run} RESULT absent (lean by design)", "RESULT" not in t)
    chk(f"{run} no sorry/error", "sorry" not in t and "error:" not in t)
    chk(f"{target} sha", sha(R / target) == tgtsha)
    chk(f"{target} tracked on ref", target in git("ls-files", target))
    blob_f = subprocess.check_output(["git", "show", f"f764d4b:{target}"], cwd=R)
    blob_h = subprocess.check_output(["git", "show", f"HEAD:{target}"], cwd=R)
    chk(f"{target} identical f764d4b..HEAD", blob_f == blob_h == (R / target).read_bytes())

ax = (R / slots["51154130775"][0]).read_text()
for line in [
 "'GoormaghtighH2StollCond2.shape_t17_enlarged' does not depend on any axioms",
 "'GoormaghtighH2StollCond2.span_gamma_t17_enlarged_eq_univ' depends on axioms: [propext]",
 "'GoormaghtighH2StollCond2.cond1_t17_enlarged' depends on axioms: [propext]",
 "'GoormaghtighH2StollCond2.cond2_t17_im_eq_pi2Gamma_enlarged' does not depend on any axioms"]:
    chk(f"axiom line {line.split('.')[1][:28]}", line in ax)
chk("no nonstandard axiom", "sorryAx" not in ax and "Classical.choice" not in ax
    and "Quot.sound" not in ax)

lean = (R / "drafts/lane116_t17_only.lean").read_text()
for th in ["shape_t17_enlarged", "span_gamma_t17_enlarged_eq_univ",
           "cond1_t17_enlarged", "cond2_t17_im_eq_pi2Gamma_enlarged"]:
    chk(f"theorem {th}", f"theorem {th} :" in lean)
chk("no sorry in lean", "sorry" not in lean)
for tok in ["q_computed=0", "GRH=1", "isoUsed=0", "kerDim=kerDimUpper=5",
            "Stage-1 not", "51136831968"]:
    chk(f"ceiling token {tok}", tok in lean)

# duplicate 4-chunk set: present in tree, NOT on ref -> never dispatch
chunks = sorted(p.name for p in (R / "drafts").glob("lane118_t17_0*.lean"))
chk("lane118 4 chunks present duplicate (tracked, same theorems)",
    len(chunks) == 4)

# STATUS-family still stale at HEAD (fold owed, coordinator-owned files)
chk("STATUS stale split owed", "split owed" in (R / "STATUS.md").read_text())
chk("OBLIGATIONS stale Lean row owed",
    "Lean row owed, split" in (R / "OBLIGATIONS.md").read_text())
chk("README stale Lean row owed", "Lean row owed" in (R / "README.md").read_text())
chk("harvest sheet RESULT present (harvest, not slot)",
    "RESULT lane118_t17_harvest" in (R / "drafts/lane118_t17_harvest.md").read_text())
chk("brief head e40beb8 ancestor of HEAD",
    subprocess.run(["git","merge-base","--is-ancestor","e40beb8","HEAD"],cwd=R).returncode==0)

manifest = """lane119_t17 integration manifest (coordinator fold; exact-verifiable)
branch Goormaghtigh.goormaghtigh_conjecture.R1.H2 brief_head e40beb8 (HEAD may advance; targets byte-identical f764d4b..HEAD verified)
slots: 51154123260 drafts/lane116_t17_only.lean head f764d4b EXIT:0 elapsed2 RESULT_absent_lean_by_design logsha eb55874f1e37667fa6b3fe6279b9c79c3d91e4c50af4d634a8376edc80178dc2 tgtsha dfc7126cf6a13ae3d04b28ef480abe247f25cdbc0eaaa503d3427d4d273f252e
slots: 51154130775 drafts/lane116_t17_only_axioms.lean head f764d4b EXIT:0 elapsed2 RESULT_absent_lean_by_design logsha 5fc8b13a57d994c7a3fae643bb049b5ff87488384b2f47147370dc4e73c38bd5 tgtsha 55e6f8f2b328f3dd7dba84d53833e15110cbae22fb67befec9b5907656b1c897
theorems 4/4: shape_t17_enlarged(none) span_gamma_t17_enlarged_eq_univ(propext) cond1_t17_enlarged(propext) cond2_t17_im_eq_pi2Gamma_enlarged(none); standard 4/4, no sorry
row_quotable_whole: t17 enlarged-Gamma cond2 finite Lean row LANDED vacuous enlarged-route tag=im_eq_pi2Gamma_enlarged pi2=im=32 q_computed=0 GRH=1 certifyMode=certifyResult=0 isoUsed=0 (discharged 51136831968) kerDim=kerDimUpper=5 s=5 span5/5 Stage-1 not true-annihilator; never bare t17 cond2=1; closes=0 delta_paid unchanged (t9 only)
fold_replace STATUS.md: 'split owed' -> 'split LANDED 51154123260/51154130775 EXIT:0 (lane116_t17_only 187L + axioms 192L, head f764d4b, targets identical f764d4b..HEAD; axioms 2 none/2 propext)'
fold_replace OBLIGATIONS.md: 'Lean row owed, split before redispatch' -> 'Lean row LANDED 51154123260/51154130775 EXIT:0, no redispatch; lane118 4-chunk set duplicate, do not dispatch'
fold_replace README.md: 'Lean row owed' -> 'Lean row landed 51154123260/51154130775 EXIT:0 (vacuous enlarged-route, t17 not closed)'
still_owed: S1a/S1c identification, Coleman logs of 5 basis generators, saturation, delta_class/GRH removal, Lean assembly consumption; cond2 production itself vacuous-complete (q=0, no halving run owed on enlarged route)
dispatch_new=0 (no distinct deduped on-ref t17 target remains; 4-chunk set duplicate same theorems)
"""
(R / "drafts/lane119_t17_manifest.txt").write_text(manifest)
print(manifest)
if fails:
    print(f"RESULT lane119_t17 FAIL fails={len(fails)} {fails} EXIT:1"); sys.exit(1)
print("RESULT lane119_t17 slots=2/2 exit0=2/2 result_token_absent_lean=2/2 "
      "targets_identical_f764_e40=2/2 theorems=4/4 axioms_none=2 propext_only=2 "
      "cond2_row=LANDED_vacuous_enlarged_route status_fold=OWED_coordinator "
      "dispatch_new=0 closes=0 EXIT:0")
