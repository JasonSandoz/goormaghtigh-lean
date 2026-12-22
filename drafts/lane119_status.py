#!/usr/bin/env python3
"""lane119-10: re-run anchors vs current canonical files, emit apply-ready
patch drafts/lane119_status.patch. Read-only wrt canonical files."""
import difflib, subprocess, sys
from pathlib import Path
root = Path(__file__).resolve().parent.parent

R = {
"STATUS.md": [
("""**As of 2026-12-22 (lane114+lane115+lane116+lane117 fold at
head `40163f3`; supersedes the 2026-12-21 ~12:15 headline below
where they conflict, all other labels/ceilings stand; the
unapplied `drafts/lane115_status.md`, `drafts/lane116_status.md`
and `drafts/lane117_status.md` drafts are superseded wholesale
by this fold -- do not fold them again).""",
"""**As of 2026-12-22 (lane118 fold at head `e40beb8`,
apply-ready patch `drafts/lane119_status.patch`; supersedes
the lane114-117 fold headline below where they conflict, all
other labels/ceilings stand; `drafts/lane115_status.md`,
`drafts/lane116_status.md`, `drafts/lane117_status.md` and
`drafts/lane118_status.md` CLAIM/PENDING wording are
superseded wholesale by this fold -- do not fold them again)."""),
("""Bridge row apply-ready scope-copy but slots 51148214964
(bridge) / 51148230432 (axioms) SIGTERM exit 143, no
RESULT/EXIT, no Lean error -- NO VERDICT, not a math FAIL;
do not retry same shape (6146-line monolith), split owed.""",
"""Bridge monolith slots 51148214964/51148230432 SIGTERM
143, no RESULT/EXIT -- NO VERDICT, not a math FAIL, do not
retry same shape (6146-line monolith). Split set
lane116_t17_only(+axioms) Lean-checked EXIT:0 (GHA
51154123260/51154130775, head f764d4b, axioms 2 none +
2 propext-only; lane118 4-chunk set NOT dispatched,
dispatch one set only)."""),
("""gap c5+c6=1, t12 7/7 (moonshot239 v-first, below); span alone
closes nothing. C19 crack102 deg17 cells 25+32 killed, 4/4
half-lanes EXIT:0, hits=0; banked 56/72 half-lanes (28/36
cells), tested 1,636,963,328/2,110,524,416, remaining 16
half-lanes / 8 cells (0,26,27,28,30,33,34,35; corners 0/30/35
G4-held), next batch 26+33; isoUsed=1, kerDimUpper=7, GRH=1;
canonical-log fold script apply-ready
(`drafts/lane117_c19_canonical_fold.sh`, lane116+117 logs
missing from canonical names), not yet run.""",
"""gap c5+c6=1, t12 7/7 LIVE (below); span alone closes
nothing. C19 crack102 deg17 cells 26+33 killed, 4/4
half-lanes EXIT:0, hits=0; banked 60/72 half-lanes (30/36
cells), tested 1,753,303,552/2,110,524,416, remaining 12
half-lanes / 6 cells (0,27,28,30,34,35; corners 0/30/35
G4-held), next batch 27+34 -- untracked 27/34 logs in tree
are PENDING, do not count toward 60/72 until banked/
verified; isoUsed=1, kerDimUpper=7, GRH=1; canonical-log
fold apply-ready (lane115+116+117+118), not yet run."""),
("""5/7->7/7 full in the computed GRH-conditional kernel
(exact-verified, EXIT:0, `drafts/moonshot239.md`; smallest hits""",
"""5/7->7/7 full in the computed GRH-conditional kernel
-- LIVE, moonshot239 claim independently verified lane118-1
EXIT:0 (40/40 divides/coords/phi, D0 recomputed, mutations
rejected, `drafts/lane118_t12_verify.md`), superseding
CLAIM/PENDING wording; GRH-conditional only, smallest hits"""),
("""t15 full-16 margin_incl_S=+2.4883 (78,490 records,
exact-verified, acceptance >=+1 met numerically); t16 full
32/32 margin_incl_allS=+2.2167 (412,437 records
GP-exact-verified; canonical-python shard1 full + shard0
partial only). Lane117 single-harness scorer EXIT:0 reproduces
both margins summary-level (t15 +2.488294 hybrid, t16
+2.216736) but record-level acceptance refused both -- shard
record logs not banked in-repo; banking owed. delta_paid=0""",
"""Record-level delta acceptance MET (lane118, EXIT:0):
t15 16/16 shards, 78,490 records, margin +2.488271;
t16 32/32 shards, 412,437 records, margin +2.216737
(44 shard runs streamed/banked, dupes=0; alpha not in
extracts, sha-bound only). Acceptance met is not payment:
delta_paid=0"""),
("""emit+check byte-identical EXIT:0, verify 74/74, Lean
UNCHECKED, canonical target not on pushed ref, dispatch
NOT-RUN, package_terms=0 (cert layer only). Main landing +
Lean check + axioms + mutations owed; no promotion claim.""",
"""emit+check byte-identical EXIT:0, verify 74/74; fused
file Lean-checked PASS EXIT:0 (GHA 51151868211, head
40163f3, target drafts/lane117_coleman_t8_promotion.lean,
no RESULT token, Lean slot), canonical target not on
pushed ref, package_terms=0 (cert layer only). Main
landing + axioms + mutations owed; promotions=0, no
promotion claim."""),
("""C0-C7 nodup_pi: 0/8, all SIGTERM 143 (~61-154s, no slot.log)
-- NO VERDICT, cost unmeasured, no same-shape redispatch;
bridge not integrated/quoted as one theorem, delta_paid=0.""",
"""C0-C7 nodup_pi: 0/8, runs 51149924993..51150026879, all
SIGTERM 143 (~61-154s, no slot.log; earlier c0 pilot
51147822971 also 143), external ~90s canceller pattern
-- NO VERDICT, cost unmeasured, no redispatch, caps frozen.
Wave 3 chunks gated off (A1 passed). Bridge not
integrated/quoted as one theorem, delta_paid=0."""),
("""239 LIVE at
t12 (above), KILLED at C19 in its space. Next: t17 bridge
split/redispatch (protected slot, identify ~90s canceller);
C19 canonical fold then 26+33 + last gap + iso; t12 generator
bank + cond2-vacuity dispatch; delta shard-log banking +
Poitou ceiling/checker fix + cert-literal check; Coleman main
landing; t18 nodup_pi split + bridge integration; assembly""",
"""239 LIVE at
t12 (verified above), KILLED at C19 in its space. Next:
identify ~90s canceller; C19 canonical fold, bank/verify
27+34, then last gap + iso; t12 generator bank + cond2/
saturation; Poitou ceiling/checker fix + cert-literal
check; Coleman main landing; t18 nodup_pi split + bridge
integration; assembly"""),
],
"README.md": [
("## Status delta 2026-12-22 (lane114+lane115+lane116+lane117 fold, head `40163f3`)",
 "## Status delta 2026-12-22 (lane118 fold, head `e40beb8`; patch `drafts/lane119_status.patch`)"),
("""$q$=0, mutations 111/111; bridge slots SIGTERMed, no verdict,
Lean row owed, never bare "cond2=1", t17 not closed). Orbit
spans t17 5/5, t18 11/11, C19 5/6 (gap 1; crack102 56/72
half-lanes banked, next 26+33), t12 7/7 (moonshot239 v-first,
40 raising factors, exact-verified, GRH-conditional kernel;
banking/saturation/cond2 row owed); span closes nothing.""",
"""$q$=0, mutations 111/111; monolith slots SIGTERMed no
verdict, split lane116_t17_only(+axioms) EXIT:0 GHA
51154123260/51154130775, never bare "cond2=1", t17 not
closed). Orbit spans t17 5/5, t18 11/11, C19 5/6 (gap 1;
crack102 60/72 half-lanes banked, next 27+34 untracked
pending, do not count), t12 7/7 LIVE (moonshot239 claim
independently verified lane118-1 EXIT:0, GRH-conditional
kernel only; banking/saturation/cond2 row owed); span
closes nothing."""),
(r"""$\delta_{\mathrm{class}}$ paid at t9 only: t14 margin +2.144
incl-S, t15 full-16 +2.4883 and t16 full-32/32 +2.2167 are
numeric margins, not payments -- Poitou formalisation/Lean
consumption and shard-log banking owed, delta_paid=0 there.""",
r"""$\delta_{\mathrm{class}}$ paid at t9 only: t14 margin +2.144
incl-S; record-level acceptance MET t15 16/16 +2.488271
and t16 32/32 +2.216737 (lane118 EXIT:0) -- met is not
paid, Poitou formalisation/Lean consumption owed,
delta_paid=0 there."""),
("fused emission scope-copy, Lean-unchecked).",
 "fused file Lean-checked PASS EXIT:0 GHA 51151868211,\nscope-copy, canonical not on ref)."),
],
"OBLIGATIONS.md": [
("""Dated delta 2026-12-22 (lane114+lane115+lane116+lane117 fold,
head `40163f3`):""",
"""Dated delta 2026-12-22 (lane118 fold, head `e40beb8`;
patch `drafts/lane119_status.patch`):"""),
("""Lean UNCHECKED, canonical target not on ref, dispatch NOT-RUN,
cert layer only (package_terms=0); main landing + Lean check
+ axioms + mutations owed before any promotion language.""",
"""fused file Lean-checked PASS EXIT:0 (GHA 51151868211,
head 40163f3), canonical target not on ref, cert layer
only (package_terms=0); main landing + axioms + mutations
owed before any promotion language; promotions=0."""),
("""mutations 111/111); bridge slots 51148214964/51148230432
SIGTERM 143, no verdict, not a FAIL -- Lean row owed, split
before redispatch.""",
"""mutations 111/111); monolith slots 51148214964/51148230432
SIGTERM 143, no verdict, not a FAIL; split
lane116_t17_only(+axioms) EXIT:0 (51154123260/51154130775,
head f764d4b), lane118 4-chunk set not dispatched."""),
("""(iii) Delta margins are not payments:
t15 +2.4883, t16 full-32/32 +2.2167, t14 +2.144 incl-S leave
delta_paid=0 outside t9; lane117 harness summary-level only,
record-level acceptance refused (shard logs unbanked).""",
"""(iii) Delta margins are not payments: record-level
acceptance MET t15 16/16 +2.488271, t16 32/32 +2.216737
(lane118 EXIT:0), t14 +2.144 incl-S; delta_paid=0 outside
t9, Poitou consumption owed."""),
("""C19 5/6 (56/72 half-lanes, next 26+33, iso owed),
t12 7/7 via moonshot239 (GRH-conditional kernel; banking,
saturation, cond2 row, Coleman, delta owed).""",
"""C19 5/6 (60/72 half-lanes banked, next 27+34 untracked
pending do-not-count, iso owed), t12 7/7 LIVE (moonshot239
claim independently verified lane118-1 EXIT:0,
GRH-conditional kernel only; banking, saturation, cond2
row, Coleman, delta owed; supersedes CLAIM/PENDING)."""),
],
"plan.md": [
("## Execution fold 2026-12-22 (lane114+lane115+lane116+lane117, head `40163f3`; supersedes below where conflicts)",
 "## Execution fold 2026-12-22 (lane118, head `e40beb8`; patch `drafts/lane119_status.patch`; supersedes below where conflicts)"),
("""Done since 2026-12-21 fold: t17 iso discharged + enlarged-
Gamma cond2 vacuous (bridge slots SIGTERM no verdict -- split,
protected redispatch, Lean row owed); t12 span 7/7 via
moonshot239 v-first (bank generators, cond2-vacuity dispatch,
saturation owed); C19 56/72 half-lanes (canonical fold script,
then 26+33, gap c5+c6=1, iso owed); t15 +2.4883 / t16
full-32 +2.2167 margins (margins != paid, delta_paid=0
outside t9; bank shard logs, Poitou ceiling/checker fix, t10
cert-literal Lean check); Coleman emit_fused scope-copy only
(main landing + Lean check owed, promotions=0); t18 wave 1""",
"""Done since 2026-12-21 fold: t17 iso discharged + enlarged-
Gamma cond2 vacuous (monolith SIGTERM no verdict; split
lane116_t17_only(+axioms) EXIT:0 51154123260/51154130775);
t12 span 7/7 LIVE (moonshot239 independently verified
lane118-1 EXIT:0, GRH-conditional only; bank generators,
cond2/saturation owed); C19 60/72 half-lanes (canonical
fold, then bank/verify 27+34 untracked pending do-not-
count, gap c5+c6=1, iso owed); record-level delta MET
t15 16/16 +2.488271 / t16 32/32 +2.216737 (met != paid,
delta_paid=0 outside t9; Poitou ceiling/checker fix, t10
cert-literal Lean check); Coleman fused PASS EXIT:0
51151868211 scope-copy (main landing owed, promotions=0);
t18 wave 1"""),
("""Queue:
identify ~90s slot canceller; t17 bridge split; t12 banking/
cond2; C19 fold+26+33+iso; Poitou checker; Coleman landing;""",
"""Queue:
identify ~90s slot canceller; t12 banking/cond2; C19
fold+bank/verify 27+34+iso; Poitou checker; Coleman landing;"""),
],
}

# source anchors (lane118 banked facts)
src = {
 "drafts/lane118_coordinator.md": ["t12 7/7 independently","t15/t16 record-level delta","C19 60/72","closes=0"],
 "drafts/lane118_t12_verify.md": ["verdict=LIVE","grh_conditional=1","EXIT:0"],
 "drafts/lane118_delta.md": ["t15_complete=16/16","t15_margin_record_level=+2.488271","t16_complete=32/32","t16_margin_record_level=+2.216737","delta_paid=0"],
 "drafts/lane118_c19.md": ["banked=60/72_half-lanes","next_batch=27h0,27h1,34h0,34h1"],
 "drafts/lane118_status.md": ["51151868211","EXIT:0"],
 "drafts/lane118_t17_harvest.md": ["51154123260","51154130775","cond2_row=LANDED"],
}
ok = True
for f, anchors in src.items():
    t = (root/f).read_text()
    for a in anchors:
        c = t.count(a); print(f"SOURCE {f} count={c} {a!r}"); ok &= c >= 1
# untracked 27/34 guard: present in tree, NOT tracked, hence do-not-count
for f in ["drafts/lane118_c19_cell27_half0.log","drafts/lane118_c19_cell34_half0.log"]:
    tracked = subprocess.run(["git","ls-files","--error-unmatch",f],cwd=root,capture_output=True).returncode == 0
    print(f"UNTRACKED-GUARD {f} exists={(root/f).exists()} tracked={tracked}")
    ok &= (root/f).exists() and not tracked

patch = []
for fname, reps in R.items():
    orig = (root/fname).read_text()
    head = subprocess.run(["git","show",f"HEAD:{fname}"],cwd=root,capture_output=True,text=True,check=True).stdout
    print(f"WT==HEAD {fname} {orig==head}"); ok &= orig == head
    new = orig
    for i,(old,rep) in enumerate(reps):
        c = new.count(old); print(f"ANCHOR {fname}#{i} count={c} {old[:60]!r}"); ok &= c == 1
        new = new.replace(old, rep)
    # stale headline phrases must be gone from simulated headline region
    head_region = new[:7000]
    for stale in ["56/72","record-level acceptance refused","Lean\nUNCHECKED","next batch 26+33","next 26+33"]:
        if fname in ("STATUS.md","README.md","OBLIGATIONS.md","plan.md"):
            c = head_region.count(stale)
            print(f"STALE-ABSENT {fname} count={c} {stale!r}"); ok &= c == 0
    for need in (["60/72","+2.488271","+2.216737","51151868211","51154123260","7/7 LIVE","delta_paid=0","closes=0"] if fname=="STATUS.md" else []):
        c = head_region.count(need); print(f"NEW {fname} count={c} {need!r}"); ok &= c >= 1
    patch += list(difflib.unified_diff(orig.splitlines(keepends=True), new.splitlines(keepends=True),
                                       fromfile=f"a/{fname}", tofile=f"b/{fname}"))
out = root/"drafts/lane119_status.patch"
out.write_text("".join(patch))
print(f"PATCH {out} lines={len(patch)} hunks={sum(1 for l in patch if l.startswith('@@'))}")
print(f"RESULT lane119_status anchors_ok={int(ok)} files={len(R)} replacements={sum(len(v) for v in R.values())}")
print("EXIT:0" if ok else "EXIT:1")
sys.exit(0 if ok else 1)
