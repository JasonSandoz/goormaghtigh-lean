#!/usr/bin/env python3
"""moonshot248: integration audit of lane120 claims vs logs (no new math).
Exact checks only; fails closed. No Lean/Magma/dispatch/commit."""
import hashlib, re, subprocess, sys
from pathlib import Path
root=Path(__file__).resolve().parent.parent
def rd(p): return (root/p).read_text(errors="replace")
def sh(*a): return subprocess.run(a,cwd=root,capture_output=True,text=True)
fails=[]; notes=[]
def ck(name,cond,detail=""):
    notes.append(f"{'PASS' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)
# C19
tot=0
for cell in (0,30):
 for h in (0,1):
  t=rd(f"drafts/lane120_c19_cell{cell}_half{h}.log")
  m=re.search(r"tested=(\d+) hits=0 raising_hits=0",t); ck(f"c19_cell{cell}_half{h}",bool(m) and "EXIT:0" in t)
  tot+=int(m.group(1)) if m else 0
ck("c19_batch_tested",tot==124540416,str(tot))
ck("c19_total_arith",1923713792+tot==2048254208 and 2110524416-2048254208==62270208==2*31135104)
v=rd("drafts/lane120_c19_verify.log"); ck("c19_verify_70_72","banked=70/72" in v and "remaining_cells=[35]" in v and "EXIT:0" in v)
ck("c19_md_matches","banked=70/72_half-lanes" in rd("drafts/lane120_c19.md"))
# t17
t=rd("drafts/lane120_t17_verify.log"); ck("t17_cond2_landed","cond2_row=LANDED_vacuous_enlarged_route" in t and "51154123260" in t and "51154130775" in t and "dispatch_new=0" in t and "GRH=1" in t)
# t18 undispatched
ck("t18_gen_verify","files=9" in rd("drafts/lane120_t18_gen.log") and "checks_failed=0" in rd("drafts/lane120_t18_verify.log"))
ck("t18_files_exist",all((root/f"drafts/lane120_t18_c{k}_nodup_code.lean").exists() for k in range(8)) and (root/"drafts/lane120_t18_code_pilot.lean").exists())
ck("t18_undispatched","dispatched=0" in rd("drafts/lane120_t18.md"))
ck("t18_not_on_ref_at_caec247",sh("git","ls-tree","-r","caec247","--","drafts/lane120_t18_code_pilot.lean").stdout.strip()=="")
ck("t18_SUPERSEDED_now_on_ref",bool(sh("git","ls-tree","-r","HEAD","--","drafts/lane120_t18_code_pilot.lean").stdout.strip()),"dispatch still gated pilot-first per lane120 sheet")
ck("c19_logs_now_on_ref",bool(sh("git","ls-tree","-r","HEAD","--","drafts/lane120_c19_cell0_half0.log").stdout.strip()))
ck("poitou_now_on_ref",bool(sh("git","ls-tree","-r","HEAD","--","drafts/lane120_poitou.lean").stdout.strip()))
# Coleman
c=rd("drafts/lane120_coleman.log"); ck("coleman_mut14_prom0","mutations=14/14" in c and "promotions=0" in c and "true_ann=0" in c and "nonbinding=2" in c and "gha_dispatch=NOT-RUN" in c)
# Poitou
p=rd("drafts/lane120_poitou_verify.log"); ck("poitou_margin_unchecked","margin_exact=+1.000858" in p and "lean_checked=0" in p and "subset_entries=790" in p and "dispatch=NOT-RUN" in p and "EXIT:0" in p)
# delta imports 23/23, sorry 0, undispatched, shas
d=rd("drafts/lane120_delta.log"); ck("delta_log","imports=23/23x2" in d and "sorry=0x2" in d and "dispatched=0" in d and "lean_checked=0" in d)
for f,sha in [("drafts/lane119_delta_t11.lean","53063b8e9ba73c9053204a115354e0200cdfb7212d99dab61a9e2a09130548e4"),
              ("drafts/lane119_delta_c13.lean","0fdbc2e709a34bf382956669849e3c6cdad7116581b313a685090f5627f7d0c3")]:
 b=(root/f).read_bytes(); txt=b.decode(errors="replace")
 imps=[l for l in txt.splitlines() if l.startswith("import ")]
 ck(f"delta_{f.split('_')[-1]}",hashlib.sha256(b).hexdigest()==sha and len(imps)==23 and len(set(imps))==23 and "sorry" not in txt,f"imports={len(imps)}")
# assembly uncommitted
ck("assembly_wt_modified",sh("git","diff","--quiet","HEAD","--",".github/workflows/heavy-slot.yml","h2_spectral_bridge_full.lean").returncode==1)
ck("assembly_venue_not_on_ref_at_caec247","repo_deps" not in sh("git","show","caec247:.github/workflows/heavy-slot.yml").stdout)
ck("assembly_venue_SUPERSEDED_now_on_ref","repo_deps" in sh("git","show","HEAD:.github/workflows/heavy-slot.yml").stdout,"venue landed post-caec247; step4 bridge still WT-modified")
ck("delta_SUPERSEDED_now_on_ref",bool(sh("git","ls-tree","-r","HEAD","--","drafts/lane119_delta_t11.lean").stdout.strip()))
ck("coleman_axioms_SUPERSEDED_now_on_ref",bool(sh("git","ls-tree","-r","HEAD","--","drafts/lane120_coleman_axioms.lean").stdout.strip()))
ck("assembly_md","venue_not_on_ref" in rd("drafts/lane120_assembly.md") and "smoke_dispatched=0" in rd("drafts/lane120_assembly.md"))
# moonshots
ck("moon245_killed","verdict=KILLED" in rd("drafts/lane120_moonshot245.log") and "span=5/6->5/6" in rd("drafts/lane120_moonshot245.log"))
ck("moon246_killed","verdict=KILLED" in rd("drafts/lane120_moonshot246.log") and "slices_obstructed=6/6" in rd("drafts/lane120_moonshot246.log"))
# lane120 status patch base: canonical 5 clean
for f in ["STATUS.md","README.md","OBLIGATIONS.md","plan.md","agents.md"]:
 ck(f"canonical_clean_{f}",sh("git","diff","--quiet","HEAD","--",f).returncode==0)
ck("caec247_ancestor",sh("git","merge-base","--is-ancestor","caec247","HEAD").returncode==0,sh("git","rev-parse","--short","HEAD").stdout.strip())
# overquote guards: no lane120 sheet claims closes/delta paid beyond t9
for f in ["lane120_c19","lane120_t17","lane120_t18","lane120_coleman","lane120_poitou","lane120_delta","lane120_assembly"]:
 t=rd(f"drafts/{f}.md"); ck(f"no_close_{f}","closes=0" in t)
print("\n".join(notes))
print(f"RESULT moonshot248 audit=lane120_claims_vs_logs checks={len(notes)} fails={len(fails)} c19=70/72_cell35_left t17_cond2=LANDED_GRH t18_nodup=on_ref_undispatched_pilot_gated coleman_mut=14/14_nonbinding2_prom0 poitou_margin=+1.000858_lean_unchecked_on_ref delta_imports=23/23x2_on_ref assembly=venue_landed_post_caec247_step4_uncommitted delta_coleman_axioms_now_on_ref moon245_246=KILLED delta_paid=t9_only closes=0 verdict={'AUDIT_PASS' if not fails else 'AUDIT_FAIL'}")
print("EXIT:0" if not fails else "EXIT:1")
sys.exit(0 if not fails else 1)
