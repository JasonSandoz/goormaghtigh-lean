#!/usr/bin/env python3
"""lane122-5: split lane121 cond2 consumption (+474L into 5968L venue,
patched 6442L sha d6d23a0a) into two separately dispatchable pieces.

Shape justification (see lane122_cond2.md): venue+one-row (6305L/6116L)
and fragment+repo_deps=venue both re-elaborate the venue monolith,
which already failed same-shape (50969258636, ~48min, no artifact;
6146L SIGTERM precedent). Instead: one small prelude module holding
ONLY the verbatim venue slice the rows actually reference (helpers
xorVec/combo/allCoeffs, zero* defs, sigmaCols12/sigmaD0_12), and one
target per row importing it via repo_deps. Each row then elaborates
in namespace GoormaghtighH2StollCond2 against venue-verbatim
helpers/data in a separate module -- the consumption topology S1c
will use -- with no monolith re-check. Row bodies are byte-identical
to the lane121 patch insertion (partition check below reconstructs
patched sha d6d23a0a). Wiring prep only: BridgeInputs stays 7,
closes=0, delta_paid t9 only. No local Lean."""
import hashlib, re
from pathlib import Path
D = Path('drafts')
def sha(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def names(txt): return re.findall(r'^(?:def|theorem) (\w+)', txt, re.M)

venue = D/'swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean'
t12row_p, t17row_p = D/'lane119_t12_row.txt', D/'lane121_cond2consume_t17_row.txt'
t17src = D/'lane116_t17_only.lean'
assert sha(venue) == 'afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e'
assert sha(t12row_p) == '9dccd0ad19651cf0500f84a540eb1a62860b12d62b77e2880050b3a10da243e4'
assert sha(t17src) == 'dfc7126cf6a13ae3d04b28ef480abe247f25cdbc0eaaa503d3427d4d273f252e'
assert sha(D/'lane121_cond2consume.patch') == \
  '5ee4e6635b198d4d6a8d49914b70e6237e7827ef3af7b49720f2569b8a34f601'
vt = venue.read_text()

# --- verbatim venue slices for the prelude ---
helpers = vt.split('namespace GoormaghtighH2StollCond2\n', 1)[1] \
            .split('/-! ## Generated data: C7', 1)[0].rstrip() + '\n'
sigma12 = vt.split('/-- Columns of σ at t12. -/', 1)[1] \
            .split('/-- π₂(Γ) at t12', 1)[0]
sigma12 = '/-- Columns of σ at t12. -/' + sigma12.rstrip() + '\n'
assert helpers.rstrip() in vt and sigma12.rstrip() in vt
assert names(helpers) == ['xorVec','combo','allCoeffs','zero15','zero27',
  'zero13','zero17','zero11','zero39','zero25','zero29','zero21',
  'zero23','zero9','zero31','zero37'], names(helpers)
assert names(sigma12) == ['sigmaCols12', 'sigmaD0_12']

prelude = """\
/-
  lane122 cond2 consumption prelude: verbatim slice of the enlarged
  cond2 venue drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
  (5968L, sha256 afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99
  466fbce8c6d7e): helpers xorVec/combo/allCoeffs + zero* defs
  (venue namespace block, before C7 data) and sigmaCols12/sigmaD0_12
  (venue t12 data block). Nothing else from the venue: the venue
  monolith failed same-shape (50969258636) and must not be
  re-elaborated to consume one row. Imported via heavy-slot
  repo_deps by lane122_cond2_t12.lean / lane122_cond2_t17.lean.
  Wiring prep only; closes=0, BridgeInputs unchanged (7).
-/

namespace GoormaghtighH2StollCond2

""" + helpers + "\n" + sigma12 + "\nend GoormaghtighH2StollCond2\n"

# --- row fragments, verbatim ---
t12frag = t12row_p.read_text().rstrip() + '\n'
t17txt = t17row_p.read_text()
t17frag = t17txt[t17txt.index('def zero35'):].rstrip() + '\n'
assert t17frag.rstrip() in t17src.read_text()  # verbatim lane116:49-185
t17header = t17txt[:t17txt.index('def zero35')]

# partition check: fragments + lane121 t17 header reconstruct the
# exact lane121 patched venue (6442L, sha d6d23a0a) -- the split
# pieces are the same insertion, checked separately.
vl = vt.splitlines(keepends=True)
vend = next(i for i, l in enumerate(vl)
            if l.startswith('end GoormaghtighH2StollCond2'))
assert vend + 1 == 5911
patched = ''.join(vl[:vend]) + t12frag + '\n' + t17header + t17frag \
          + '\n' + ''.join(vl[vend:])
patched_sha = hashlib.sha256(patched.encode()).hexdigest()
assert patched_sha == \
  'd6d23a0a02133354c236e555c74c057c0efa85a2f32c438d682b07345daa5a73', patched_sha
assert patched.count('\n') == 6442

def target(row, frag, ceilings, thms):
    return f"""\
/-
  lane122 cond2 consumption split, {row} row alone (lane121 patch
  +474L split; NOT the 6442L monolith). Imports the verbatim venue
  slice drafts/lane122_cond2_prelude.lean via heavy-slot repo_deps
  and inserts the {row} enlarged row fragment verbatim inside
  namespace GoormaghtighH2StollCond2, exactly as the lane121 patch
  inserts it into the venue before its end-namespace line.
{ceilings}
  Wiring prep only: BridgeInputs unchanged (7), closes=0,
  delta_paid t9 only. S1a/S1c, Coleman logs, saturation,
  delta_class still owed. decide +kernel only.
-/
import drafts.lane122_cond2_prelude

namespace GoormaghtighH2StollCond2

""" + frag + "\nend GoormaghtighH2StollCond2\n\n" + ''.join(
        f'#print axioms GoormaghtighH2StollCond2.{t}\n' for t in thms)

t12 = target('t12', t12frag, """\
  Ceilings whole: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous
  enlarged, GRH=1, certify 0/0, isoUsed=depUsed=0,
  kerDim=kerDimUpper=7, s=kerDim=7, span 7/7, pi2=im sigma
  128=128, Stage-1 not true-annihilator, 5-saturation UNKNOWN;
  standalone slot 51156480742 EXIT:0. Never bare "t12 cond2=1".""",
  ['shape_t12_enlarged','span_gamma_t12_enlarged_eq_univ',
   'cond1_t12_enlarged','cond2_t12_im_eq_pi2Gamma_enlarged'])
t17 = target('t17', t17frag, """\
  Ceilings whole: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous
  enlarged, GRH=1, certify 0/0, isoUsed=0 (discharged
  51136831968), kerDim=kerDimUpper=5, s=kerDim=5, span 5/5,
  pi2=im sigma 32=32, Stage-1 not true-annihilator; standalone
  slots 51154123260/51154130775 EXIT:0. Never bare "t17 cond2=1".""",
  ['shape_t17_enlarged','span_gamma_t17_enlarged_eq_univ',
   'cond1_t17_enlarged','cond2_t17_im_eq_pi2Gamma_enlarged'])

files = {'lane122_cond2_prelude.lean': prelude,
         'lane122_cond2_t12.lean': t12, 'lane122_cond2_t17.lean': t17}
for fn, txt in files.items():
    (D/fn).write_text(txt)

# --- static verification ---
venue_names = set(names(vt)); pre_names = names(prelude)
assert len(pre_names) == len(set(pre_names)) and set(pre_names) <= venue_names
checks = {}
for row, txt in [('t12', t12), ('t17', t17)]:
    rn = names(txt)
    checks[row] = {
      'lines': txt.count('\n'), 'new_names': rn,
      'collisions_venue': sorted(set(rn) & venue_names),
      'collisions_prelude': sorted(set(rn) & set(pre_names)),
      'dup_names': sorted({n for n in rn if rn.count(n) > 1}),
      'sorry': len(re.findall(r'\bsorry\b', txt)),
      'imports': re.findall(r'^import .*$', txt, re.M),
      'axiom_prints': txt.count('#print axioms')}
    c = checks[row]
    assert not c['collisions_venue'] and not c['collisions_prelude'] \
       and not c['dup_names'] and c['sorry'] == 0
    assert c['imports'] == ['import drafts.lane122_cond2_prelude']
    assert c['axiom_prints'] == 4
assert len(names(t12)) == 7 and len(names(t17)) == 10  # 17 = lane121
assert not set(names(t12)) & set(names(t17))
assert len(re.findall(r'\bsorry\b', prelude)) == 0
assert not re.findall(r'^import ', prelude, re.M)
for fn in files:
    print(f"{fn} lines={files[fn].count(chr(10))} sha256={sha(D/fn)}")
for row in ('t12', 't17'):
    print(row, checks[row])
print(f"prelude_names={pre_names} subset_venue=1")
print(f"patched_reconstruct_sha={patched_sha} patched_lines=6442")
print('RESULT lane122_cond2_gen split=t12_alone+t17_alone '
      'shape=prelude_slice+repo_deps_import venue_monolith_recheck=0 '
      't12_names=7 t17_names=10 collisions=0 sorry=0 '
      'partition_eq_lane121_patch=1 bridgeinputs_fields_changed=0 closes=0')
print('EXIT:0')
