#!/usr/bin/env python3
"""lane120-10: combined lane118+lane119 status fold patch + commit manifest.

Read-only wrt canonical files. Applies drafts/lane119_status.patch in a
temp copy (lane118 fold, still unapplied at head caec247), then lane120
replacements for lane119 banked facts, emits ONE combined patch
drafts/lane120_status.patch vs current canonical files, plus grouped
uncommitted inventory drafts/lane120_status.manifest.txt (pycache and
bulk logs excluded from the commit manifest). Anchor-guarded: every
old anchor must occur exactly once in the post-lane119 text; source
anchors must occur in the lane119 sheets. Re-run before applying;
never force-apply. In-flight lane120 artefacts are inventoried, NOT
folded (banked facts only)."""
import difflib, subprocess, sys, tempfile
from pathlib import Path

root = Path(__file__).resolve().parent.parent
CANON = ["STATUS.md", "README.md", "OBLIGATIONS.md", "plan.md"]

# (file, old-in-post-lane119-text, new) -- lane119 banked facts only.
R = [
("STATUS.md",
"""**As of 2026-12-22 (lane118 fold at head `e40beb8`,
apply-ready patch `drafts/lane119_status.patch`; supersedes
the lane114-117 fold headline below where they conflict, all
other labels/ceilings stand; `drafts/lane115_status.md`,
`drafts/lane116_status.md`, `drafts/lane117_status.md` and
`drafts/lane118_status.md` CLAIM/PENDING wording are
superseded wholesale by this fold -- do not fold them again).""",
"""**As of 2026-12-22 (lane118+lane119 fold at head `caec247`,
apply-ready combined patch `drafts/lane120_status.patch`,
which includes the unapplied lane118 fold
`drafts/lane119_status.patch` -- apply lane120 only, never
both; supersedes the lane114-117 fold headline below where
they conflict, all other labels/ceilings stand;
`drafts/lane115_status.md`, `drafts/lane116_status.md`,
`drafts/lane117_status.md` and `drafts/lane118_status.md`
CLAIM/PENDING wording are superseded wholesale by this
fold -- do not fold them again)."""),
("STATUS.md",
"""nothing. C19 crack102 deg17 cells 26+33 killed, 4/4
half-lanes EXIT:0, hits=0; banked 60/72 half-lanes (30/36
cells), tested 1,753,303,552/2,110,524,416, remaining 12
half-lanes / 6 cells (0,27,28,30,34,35; corners 0/30/35
G4-held), next batch 27+34 -- untracked 27/34 logs in tree
are PENDING, do not count toward 60/72 until banked/
verified; isoUsed=1, kerDimUpper=7, GRH=1; canonical-log
fold apply-ready (lane115+116+117+118), not yet run.""",
"""nothing. C19 crack102 deg17: 66/72 half-lanes (33/36
cells) killed EXIT:0 hits=0 (26+33, then 27+34 deduped
from lane118 logs, then cell 28 lane119-3, logs committed;
27/34 logs still untracked in tree -- commit them to bank
66/72 in-repo, do not quote 66/72 from HEAD alone until
then), tested 1,923,713,792/2,110,524,416, remaining
6 half-lanes / 3 cells (0,30,35), all corners G4-held,
next = G4 corner decision; span 5/6 gap c5+c6=1,
isoUsed=1, kerDimUpper=7, GRH=1; canonical-log fold
apply-ready (48->66), not yet run."""),
("STATUS.md",
"""(0 raising / 20,484 distinct u). Still owed at t12: generator
banking, saturation of enlarged Gamma, enlarged-Gamma cond2
row (vacuity candidate), Coleman fusion, delta_class.""",
"""(0 raising / 20,484 distinct u). Enlarged-Gamma cond2 row
LANDED Lean-checked EXIT:0 (GHA 51156480742, head a5dd1d6,
128=128 pi2=im sigma, axioms 3 none/2 propext; quotable
only tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1, never
bare "t12 cond2=1"). Still owed at t12: generator banking,
5-saturation UNKNOWN (not claimed), Coleman fusion,
delta_class."""),
("STATUS.md",
"""corrected margin +8.887; ceiling fix + fixed-point checker
redesign owed, literal Lean-unchecked, dispatch not run.
Linkage fields (m1 BDF08 waiver-vs-fetch gated) owed,
delta_paid=0.""",
"""corrected margin +8.887; ceiling patch apply-ready exact
scope 2 canonical files/4 hunks (lane119-4, apply-check
EXIT:0), canonical files still unpatched, defect live;
t10 subset literal (790 entries, exact margin +1.000858)
untracked/not on ref -- do NOT dispatch until committed.
t11/C13 BDDFCertData literals emitted lane119-7 EXIT:0
(subset FP margins +1.000054/+1.002876), Lean-unchecked,
untracked/not on ref. Linkage fields (m1 BDF08
waiver-vs-fetch gated) owed, delta_paid=0."""),
("STATUS.md",
"""pushed ref, package_terms=0 (cert layer only). Main
landing + axioms + mutations owed; promotions=0, no
promotion claim.""",
"""pushed ref, package_terms=0 (cert layer only). Canonical
2-file land-ready manifest lane119-5 (no distinct slot
warranted: byte-identical duplicate of fused PASS);
main landing + axioms + mutations owed; promotions=0, no
promotion claim."""),
("STATUS.md",
"""Wave 3 chunks gated off (A1 passed). Bridge not
integrated/quoted as one theorem, delta_paid=0.
(7) Assembly: fields still 8, step4 NOT applied; venue+step4
split patches apply-ready (apply-check EXIT:0, concat =
lane116 combined patch), venue unlanded so smoke NOT
dispatched; steps 6/7 green brief-only (log absent). Wiring
moves no %, closes=0. (8) Phi checked in pieces only -- no
integrated/monolith claim. (9) Moonshots: 228, 229,
lane116-230 (Aurifeuillean) and 230-238 KILLED; 239 LIVE at
t12 (verified above), KILLED at C19 in its space. Next:
identify ~90s canceller; C19 canonical fold, bank/verify
27+34, then last gap + iso; t12 generator bank + cond2/
saturation; Poitou ceiling/checker fix + cert-literal
check; Coleman main landing; t18 nodup_pi split + bridge
integration; assembly
venue commit + smoke + step4; saturation/Coleman fusion,""",
"""Wave 3 chunks gated off (A1 passed). Nodup pilot
51155637174 EXIT:1 (two core-name errors in shared lemma,
List.mem_cons_self/List.mem_append), c0-c7 NOT dispatched
per pilot gate; fix untested, regen+pilot owed. Bridge not
integrated/quoted as one theorem, delta_paid=0.
(7) Assembly: fields still 8; venue+step4 patches now
applied-uncommitted in worktree (exact post-image shas,
workflow +33/-0, bridge +12/-4), venue NOT on pushed ref
so smoke NOT dispatched; land by exact-path split commits
with smoke between pushes, never a sweep. Steps 6/7
run-level green, RESULT line unbanked. Wiring moves no %,
closes=0. (8) Phi checked in pieces only -- no
integrated/monolith claim. (9) Moonshots: 228, 229,
lane116-230 (Aurifeuillean), 230-238, 243 (function-field
CF) and 244 (Bilu-Tichy standard pairs) KILLED; 239 LIVE
at t12 (verified above), KILLED at C19 in its space. Next:
C19 commit 27/34 logs + canonical fold + G4 corners + iso;
t12 generator bank + 5-saturation; Poitou ceiling patch
apply + commit subset/t11/C13 literals then dispatch;
Coleman canonical 2-file landing; t18 lemma fix + pilot
redispatch; assembly split-land venue, smoke, step4;
saturation/Coleman fusion,"""),
("README.md",
"## Status delta 2026-12-22 (lane118 fold, head `e40beb8`; patch `drafts/lane119_status.patch`)",
"## Status delta 2026-12-22 (lane118+lane119 fold, head `caec247`; combined patch `drafts/lane120_status.patch`, includes unapplied lane119 patch -- apply lane120 only)"),
("README.md",
"""crack102 60/72 half-lanes banked, next 27+34 untracked
pending, do not count), t12 7/7 LIVE (moonshot239 claim
independently verified lane118-1 EXIT:0, GRH-conditional
kernel only; banking/saturation/cond2 row owed); span""",
"""crack102 66/72 half-lanes killed, 27/34 logs untracked
-- commit to bank in-repo, remaining corners 0/30/35
G4-held), t12 7/7 LIVE (moonshot239 claim independently
verified lane118-1 EXIT:0, GRH-conditional kernel only;
enlarged-Gamma cond2 row Lean EXIT:0 GHA 51156480742,
GRH=1 Stage-1, 5-saturation UNKNOWN; banking/Coleman/
delta owed); span"""),
("README.md",
"""Poitou import-fix copy and adapter Lean PASSED (EXIT:0,
standard axioms; wiring only); t10 cert literal emitted but
frozen ceiling defect found (corrected margin +8.887, checker
fix owed, Lean-unchecked). Coleman t8 labels 11/11 present
(presence only; true_ann=0, promotions=0, rows 87-97 OPEN;
fused file Lean-checked PASS EXIT:0 GHA 51151868211,
scope-copy, canonical not on ref). t18 bridge wave 1
19/19 EXIT:0, nodup_pi wave 2 0/8 SIGTERM no verdict.
Assembly fields still 8 (patches apply-ready, unapplied).""",
"""Poitou import-fix copy and adapter Lean PASSED (EXIT:0,
standard axioms; wiring only); ceiling patch apply-ready
2 files/4 hunks, canonical unpatched, t10 subset + t11/C13
literals emitted EXIT:0 but untracked/not on ref,
Lean-unchecked, do not dispatch yet. Coleman t8 labels
11/11 present (presence only; true_ann=0, promotions=0,
rows 87-97 OPEN; fused PASS EXIT:0 GHA 51151868211,
canonical 2-file land-ready manifest, not on ref). t18
bridge wave 1 19/19 EXIT:0, nodup_pi wave 2 0/8 SIGTERM,
pilot 51155637174 EXIT:1, c0-c7 not dispatched. Assembly
fields still 8 (venue+step4 applied-uncommitted, venue
not on ref, smoke not dispatched, split-land owed)."""),
("OBLIGATIONS.md",
"""Dated delta 2026-12-22 (lane118 fold, head `e40beb8`;
patch `drafts/lane119_status.patch`): no row discharged by this fold; H2 open,""",
"""Dated delta 2026-12-22 (lane118+lane119 fold, head `caec247`;
combined patch `drafts/lane120_status.patch`, includes
unapplied lane119 patch -- apply lane120 only): no row
discharged by this fold; H2 open,"""),
("OBLIGATIONS.md",
"""Poitou import-fix + adapter Lean PASSED EXIT:0 as wiring
only; t10 cert literal emitted, frozen-ceiling defect
(corrected margin +8.887), checker fix + Lean check owed;""",
"""Poitou import-fix + adapter Lean PASSED EXIT:0 as wiring
only; ceiling patch apply-ready 2 files/4 hunks, canonical
unpatched; t10 subset + t11/C13 literals emitted EXIT:0,
untracked/not on ref, Lean check owed, no dispatch yet;"""),
("OBLIGATIONS.md",
"""owed), C19 5/6 (60/72 half-lanes banked, next 27+34 untracked
pending do-not-count, iso owed), t12 7/7 LIVE (moonshot239
claim independently verified lane118-1 EXIT:0,
GRH-conditional kernel only; banking, saturation, cond2
row, Coleman, delta owed; supersedes CLAIM/PENDING). (v) Assembly
fields still 8; venue/step4 patches apply-ready, unapplied,
steps 6/7 log absent -- no assembly row moves.""",
"""owed; nodup pilot 51155637174 EXIT:1, c0-c7 not dispatched),
C19 5/6 (66/72 half-lanes killed, 27/34 logs untracked --
commit to bank, corners 0/30/35 G4-held, iso owed), t12
7/7 LIVE (moonshot239 claim independently verified
lane118-1 EXIT:0, GRH-conditional kernel only; enlarged-
Gamma cond2 row Lean EXIT:0 GHA 51156480742 GRH=1 Stage-1,
5-saturation UNKNOWN; banking, Coleman, delta owed;
supersedes CLAIM/PENDING). (v) Assembly fields still 8;
venue/step4 applied-uncommitted, venue not on ref, smoke
not dispatched, split-land owed -- no assembly row moves.
Moonshots 243/244 KILLED, no row moves."""),
("plan.md",
"## Execution fold 2026-12-22 (lane118, head `e40beb8`; patch `drafts/lane119_status.patch`; supersedes below where conflicts)",
"## Execution fold 2026-12-22 (lane118+lane119, head `caec247`; combined patch `drafts/lane120_status.patch`, includes unapplied lane119 patch -- apply lane120 only; supersedes below where conflicts)"),
("plan.md",
"""lane118-1 EXIT:0, GRH-conditional only; bank generators,
cond2/saturation owed); C19 60/72 half-lanes (canonical
fold, then bank/verify 27+34 untracked pending do-not-
count, gap c5+c6=1, iso owed); record-level delta MET
t15 16/16 +2.488271 / t16 32/32 +2.216737 (met != paid,
delta_paid=0 outside t9; Poitou ceiling/checker fix, t10
cert-literal Lean check); Coleman fused PASS EXIT:0
51151868211 scope-copy (main landing owed, promotions=0);
t18 wave 1
19/19 EXIT:0, nodup_pi 0/8 SIGTERM (split + integration
owed); assembly venue/step4 patches apply-ready, unapplied,
fields 8; moonshots 228-238 killed, 239 live t12. Queue:
identify ~90s slot canceller; t12 banking/cond2; C19""",
"""lane118-1 EXIT:0, GRH-conditional only; enlarged-Gamma
cond2 row Lean EXIT:0 51156480742, 5-saturation UNKNOWN,
bank generators owed); C19 66/72 half-lanes (commit 27/34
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
C19 log commit/G4; t12 banking/5-saturation; C19"""),
]

SOURCES = {  # banked-fact anchors in lane119 sheets
 "drafts/lane119_c19.md": ["66/72", "remaining_cells=0,30,35"],
 "drafts/lane119_t12.md": ["51156480742", "5-saturation UNKNOWN"],
 "drafts/lane119_t18.md": ["51155637174", "c0_c7_dispatched=0"],
 "drafts/lane119_poitou.md": ["subset_on_ref=0", "delta_paid=0"],
 "drafts/lane119_coleman.md": ["canonical_on_ref=0", "promotions=0"],
 "drafts/lane119_assembly.md": ["venue_not_on_ref", "smoke_dispatched=0"],
 "drafts/lane119_t17.md": ["51154123260", "dispatch_new=0"],
 "drafts/lane119_moonshot.md": ["KILLED", "closes=0"],
 "drafts/lane119_delta_gen.log": ["slices=t11,c13", "lean_checked=0"],
 "drafts/lane119_status.md": ["60/72", "delta_paid=0"],
}

def sh(*a, cwd=root):
    return subprocess.run(a, cwd=cwd, capture_output=True, text=True)

def main():
    head = sh("git", "rev-parse", "--short", "HEAD").stdout.strip()
    for f in CANON:  # canonical must be clean or patch base is wrong
        if sh("git", "diff", "--quiet", "HEAD", "--", f).returncode:
            print(f"FAIL canonical dirty: {f}"); return 1
    for f, anchors in SOURCES.items():
        txt = (root / f).read_text(errors="replace")
        for a in anchors:
            if a not in txt:
                print(f"FAIL source anchor {a!r} missing in {f}"); return 1
    orig = {f: (root / f).read_text() for f in CANON}
    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        for f in CANON: (td / f).write_text(orig[f])
        r = sh("git", "apply", str(root / "drafts/lane119_status.patch"), cwd=td)
        if r.returncode:
            print("FAIL lane119 patch apply in temp:", r.stderr); return 1
        new = {f: (td / f).read_text() for f in CANON}
    for f, old, repl in R:
        n = new[f].count(old)
        if n != 1:
            print(f"FAIL anchor count={n} in {f}: {old[:70]!r}"); return 1
        new[f] = new[f].replace(old, repl)
    patch, hunks = [], 0
    for f in CANON:
        d = list(difflib.unified_diff(orig[f].splitlines(keepends=True),
                 new[f].splitlines(keepends=True),
                 fromfile=f"a/{f}", tofile=f"b/{f}"))
        hunks += sum(1 for l in d if l.startswith("@@"))
        patch += d
    (root / "drafts/lane120_status.patch").write_text("".join(patch))
    # verify combined patch applies to pristine canonical copy
    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        for f in CANON: (td / f).write_text(orig[f])
        r = sh("git", "apply", "--check",
               str(root / "drafts/lane120_status.patch"), cwd=td)
        if r.returncode:
            print("FAIL combined patch check:", r.stderr); return 1
    # grouped uncommitted inventory + commit manifest
    st = sh("git", "status", "--porcelain=v1", "-uall").stdout.splitlines()
    entries = [(l[:2], l[3:]) for l in st]
    pyc = [p for _, p in entries if "__pycache__" in p]
    rest = [(s, p) for s, p in entries if "__pycache__" not in p]
    def bulk(p):
        q = root / p
        return p.endswith(".log") and q.exists() and q.stat().st_size > 100_000
    groups = [
      ("A modified canonical -- SPLIT exact-path commits only, smoke between pushes, never sweep",
       [(s, p) for s, p in rest if s.strip() == "M" and not p.startswith("drafts/")]),
      ("B bulk logs -- EXCLUDE from commit (banked/streamed elsewhere; >100KB .log)",
       [(s, p) for s, p in rest if bulk(p)]),
      ("C lane118 untracked evidence -- commit exact paths (c19 27/34 logs bank 66/72; poitou subset must be on ref before dispatch; t12_bridge superseded by committed lane119_t12, keep as provenance or drop by coordinator choice)",
       [(s, p) for s, p in rest if "lane118_" in p and not bulk(p)]),
      ("D lane119 untracked -- commit exact paths (delta t11/C13 literals must be on ref before any dispatch)",
       [(s, p) for s, p in rest if "lane119_" in p and not bulk(p)]),
      ("E moonshot untracked -- commit exact paths (243 killed; 244 .py, .md committed caec247)",
       [(s, p) for s, p in rest if "moonshot24" in p and not bulk(p)]),
      ("F lane120 in-flight -- NOT folded, owner lanes commit exact paths when banked",
       [(s, p) for s, p in rest if "lane120_" in p and "lane120_status" not in p and not bulk(p)]),
      ("G lane120_status deliverables -- this lane",
       sorted({(s, p) for s, p in rest if "lane120_status" in p} |
              {("??", f"drafts/lane120_status.{e}")
               for e in ("md", "py", "log", "patch", "manifest.txt")})),
    ]
    grouped = {p for _, g in groups for _, p in g}
    other = [(s, p) for s, p in rest if p not in grouped]
    if other: groups.append(("H other uncommitted -- coordinator triage", other))
    lines = [f"# lane120_status manifest snapshot head={head} "
             f"uncommitted_nonpycache={len(rest)} pycache_excluded={len(pyc)}",
             "# Re-run drafts/lane120_status.py before committing; "
             "exact paths only, never git add -A."]
    for title, g in groups:
        tot = sum((root / p).stat().st_size for _, p in g if (root / p).exists())
        lines.append(f"\n## {title}  [{len(g)} files, {tot} bytes]")
        lines += [f"{s} {p}" for s, p in sorted(g, key=lambda x: x[1])]
    (root / "drafts/lane120_status.manifest.txt").write_text("\n".join(lines) + "\n")
    print(f"RESULT lane120_status head={head} combined_patch=drafts/lane120_status.patch "
          f"files=4 hunks={hunks} lane120_replacements={len(R)} includes_lane119_patch=1 "
          f"apply_check=temp_PASS canonical_edited=0 uncommitted_nonpycache={len(rest)} "
          f"pycache_excluded={len(pyc)} groups={','.join(str(len(g)) for _, g in groups)} "
          f"c19=66/72_27_34_logs_untracked t12_cond2=51156480742_EXIT0_GRH_Stage1 "
          f"t18_pilot=51155637174_EXIT1_c0c7_held poitou_subset_on_ref=0 "
          f"coleman_promotions=0 assembly_venue_on_ref=0 smoke=0 "
          f"moonshots243_244=KILLED delta_paid=0 closes=0 judgement=86/60_unchanged")
    print("EXIT:0")
    return 0

if __name__ == "__main__":
    sys.exit(main())
