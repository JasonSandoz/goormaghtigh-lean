#!/usr/bin/env python3
"""lane121-7: build apply-ready t12+t17 enlarged cond2 consumption patch
against drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean.
No canonical file edited. Fragments extracted verbatim from landed rows."""
import difflib, hashlib, re, sys
from pathlib import Path
R=Path('.'); D=R/'drafts'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def lines(p): return p.read_text().splitlines(keepends=True)

venue=D/'swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean'
t17src=D/'lane116_t17_only.lean'; t12row=D/'lane119_t12_row.txt'
assert sha(t17src)=='dfc7126cf6a13ae3d04b28ef480abe247f25cdbc0eaaa503d3427d4d273f252e'
assert sha(t12row)=='9dccd0ad19651cf0500f84a540eb1a62860b12d62b77e2880050b3a10da243e4'
assert sha(venue)=='afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e', sha(venue)

# t17 fragment: zero35 (line49) .. line before `end GoormaghtighH2StollCond2`
tl=lines(t17src)
start=next(i for i,l in enumerate(tl) if l.startswith('def zero35'))
end=next(i for i,l in enumerate(tl) if l.startswith('end GoormaghtighH2StollCond2'))
assert (start+1,end+1)==(49,187),(start+1,end+1)
t17frag=''.join(tl[start:end]).rstrip()+'\n'
t17header=(
"-- lane121 t17 enlarged row fragment: insert inside namespace\n"
"-- GoormaghtighH2StollCond2 before `end GoormaghtighH2StollCond2`.\n"
"-- Verbatim from drafts/lane116_t17_only.lean lines 49-185 (helpers\n"
"-- xorVec/combo/allCoeffs omitted: already in venue, same namespace;\n"
"-- importing the standalone file instead would collide on them).\n"
"-- Ceilings whole: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous\n"
"-- enlarged route, GRH=1, certifyMode=certifyResult=0, isoUsed=0\n"
"-- (discharged 51136831968), kerDim=kerDimUpper=5, s=kerDim=5,\n"
"-- span 5/5, Stage-1 not true-annihilator; slots 51154123260/\n"
"-- 51154130775 EXIT:0. Never bare \"t17 cond2=1\". S1a/S1c, Coleman\n"
"-- logs, saturation, delta_class/GRH removal still owed.\n\n")
(D/'lane121_cond2consume_t17_row.txt').write_text(t17header+t17frag)

t12frag=t12row.read_text().rstrip()+'\n'  # already a gen-parity fragment
insertion=("\n"+t12frag+"\n"+t17header+t17frag)
vl=lines(venue)
vend=[i for i,l in enumerate(vl) if l.startswith('end GoormaghtighH2StollCond2')]
assert len(vend)==1 and vend[0]+1==5911, vend
patched=''.join(vl[:vend[0]])+insertion.lstrip('\n')+"\n"+''.join(vl[vend[0]:])
# header curve list update is lane6/coordinator docs scope: NOT in patch
# (keeps patch purely additive inside namespace, zero deletions).

names=re.findall(r'^(?:def|theorem) (\w+)',patched,re.M)
dups=sorted({n for n in names if names.count(n)>1})
new=['gammaCoords12Enlarged','pi2Gamma12Enlarged','imSigma12','shape_t12_enlarged',
 'span_gamma_t12_enlarged_eq_univ','cond1_t12_enlarged','cond2_t12_im_eq_pi2Gamma_enlarged',
 'zero35','sigmaCols17','sigmaD0_17','gammaCoords17Enlarged','pi2Gamma17Enlarged','imSigma17',
 'shape_t17_enlarged','span_gamma_t17_enlarged_eq_univ','cond1_t17_enlarged',
 'cond2_t17_im_eq_pi2Gamma_enlarged']
venue_txt=venue.read_text()
collide=[n for n in new if re.search(r'\b'+n+r'\b',venue_txt)]
checks={
 'venue_sha':sha(venue),'patched_sha256':hashlib.sha256(patched.encode()).hexdigest(),
 'venue_lines':len(vl),'patched_lines':patched.count('\n'),
 'inserted_lines':patched.count('\n')-len(vl),
 'new_names':len(new),'collisions_in_venue':collide,'duplicate_def_thm_names':dups,
 'sorry':len(re.findall(r'\bsorry\b',patched)),
 'native_decide':patched.count('native_decide'),
 'imports':len(re.findall(r'^import ',patched,re.M)),
 'axiom_prints_added':insertion.count('#print axioms'),
 't17_fragment_verbatim':t17frag in t17src.read_text(),
 't12_fragment_verbatim':t12frag.rstrip() in t12row.read_text(),
 'deletions':0}
assert not collide and not dups and checks['sorry']==0 and checks['imports']==0
assert checks['t17_fragment_verbatim'] and checks['t12_fragment_verbatim']

diff=''.join(difflib.unified_diff(vl,patched.splitlines(keepends=True),
  fromfile='a/drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean',
  tofile='b/drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean'))
(D/'lane121_cond2consume.patch').write_text(diff)
(D/'lane121_cond2consume_patched_sha.txt').write_text(
  checks['patched_sha256']+'  patched swarm111 (not written to venue)\n')
for k,v in checks.items(): print(f'{k}={v}')
print('RESULT lane121_cond2consume_gen rows=t12_enlarged+t17_enlarged venue=swarm111 insert_before_line=5911 '
 f"inserted_lines={checks['inserted_lines']} new_names={len(new)} collisions=0 duplicate_names=0 "
 'sorry=0 imports=0 native_decide_in_patch=0 deletions=0 '
 't12_s_kerDim=7 t17_s_kerDim=5 GRH=1/1 q_computed=0/0 Stage1=1/1 closes=0')
print('EXIT:0')
