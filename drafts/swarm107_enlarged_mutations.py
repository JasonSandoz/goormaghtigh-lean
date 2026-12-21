#!/usr/bin/env python3
"""Mutation gate for gen_cond2_bridge.py enlarged extension (swarm105
spec section 4).  Each mutation must raise Refuse with a binding
label; unmutated C13/t15 must accept.  Light Python only."""
import copy, json, os, sys, tempfile
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__))))
import gen_cond2_bridge as g

SELMER = {"c13": "drafts/c13_selmer_export.json",
          "t15": "drafts/t15_selmer_fast_v3.json"}
ORBIT = "drafts/swarm105_orbit_cond2_verify.json"
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

def attempt(key, selmer_obj=None, orbit_obj=None):
    with tempfile.TemporaryDirectory() as td:
        sp, op = SELMER[key], ORBIT
        if selmer_obj is not None:
            sp = os.path.join(td, "selmer.json")
            json.dump(selmer_obj, open(sp, "w"))
        if orbit_obj is not None:
            op = os.path.join(td, "orbit.json")
            json.dump(orbit_obj, open(op, "w"))
        try:
            g.validate_enlarged(key, sp, op, [])
            return None
        except g.Refuse as e:
            return str(e)

results = []
def mut(name, key, fn, orbit=True):
    base = json.load(open(ORBIT if orbit else SELMER[key]))
    obj = copy.deepcopy(base); fn(obj, key)
    reason = attempt(key, orbit_obj=obj) if orbit else \
        attempt(key, selmer_obj=obj)
    results.append((name, key, reason))
    print(f"{'REJECT' if reason else 'ACCEPT-BAD'} {key} {name}: "
          f"{(reason or '')[:110]}")

for key in ("c13", "t15"):
    assert attempt(key) is None, key
    print(f"ACCEPT {key} unmutated")
    t = str(g.ENLARGED[key]["t"]); basis = g.ENLARGED[key]["basis"]
    mut("basis_coord_bitflip", key,
        lambda o,k,t=t,b=basis: o["slices"][t]["basis_coords"][b[1]]
        .__setitem__(0, 1-o["slices"][t]["basis_coords"][b[1]][0]))
    mut("basis_order_swap", key,
        lambda o,k,t=t: o["slices"][t].__setitem__(
            "basis", list(reversed(o["slices"][t]["basis"]))))
    mut("tag_flip", key, lambda o,k,t=t: o["slices"][t]["labels"]
        .__setitem__("tag", "q_computed"))
    mut("q_computed_0to1", key, lambda o,k,t=t: o["slices"][t]
        ["labels"].__setitem__("q_computed", 1))
    mut("qSet_supplied", key, lambda o,k,t=t: o["slices"][t]
        .__setitem__("qSet", []))
    mut("Y_supplied", key, lambda o,k,t=t: o["slices"][t]
        .__setitem__("Y", []))
    mut("GRH_1to0", key, lambda o,k,t=t: o["slices"][t]["labels"]
        .__setitem__("GRH", 0))
    mut("certify_0to1", key, lambda o,k,t=t: o["slices"][t]["labels"]
        .__setitem__("certifyResult", 1))
    mut("iso_0to1", key, lambda o,k,t=t: o["slices"][t]["labels"]
        .__setitem__("isoUsed", 1))
    mut("omitted_flip", key, lambda o,k,t=t: o["slices"][t]["labels"]
        .__setitem__("omittedModelBadPrimes",
                     [] if k == "c13" else [269]))
    mut("kerDim_plus1", key, lambda o,k,t=t: o["slices"][t]
        .__setitem__("kerDim", o["slices"][t]["kerDim"]+1))
    mut("kerDim_minus1", key, lambda o,k,t=t: o["slices"][t]
        .__setitem__("kerDim", o["slices"][t]["kerDim"]-1))
    mut("sigmaD0_bitflip", key, lambda o,k,t=t: o["slices"][t]
        ["sigmaD0"].__setitem__(0, 1-o["slices"][t]["sigmaD0"][0]))
    mut("old_pi2_substitution", key, lambda o,k,t=t: o["slices"][t]
        .__setitem__("pi2_enlarged",
                     [[0]*o["slices"][t]["local_dim"],
                      o["slices"][t]["sigmaD0"]]))
    mut("pi2_drop_element", key, lambda o,k,t=t: o["slices"][t]
        ["pi2_enlarged"].pop())
    mut("im_duplicate_element", key, lambda o,k,t=t: o["slices"][t]
        ["im_sigma"].__setitem__(1, o["slices"][t]["im_sigma"][0]))
    mut("wrong_selmer_sha_in_orbit", key, lambda o,k,t=t:
        o["slices"][t].__setitem__("export_sha256", "0"*64))
    # Selmer-side mutations (sha pin / label gates bind first)
    mut("selmer_sigma_entry_flip", key, lambda o,k:
        o["stollSigma"]["sigmaMatrix"][0].__setitem__(
            0, 1-o["stollSigma"]["sigmaMatrix"][0][0]), orbit=False)
    mut("selmer_kerSigmaDim_flip", key, lambda o,k:
        o["stollSigma"].__setitem__("kerSigmaDim", 1), orbit=False)
    mut("selmer_omitted_flip", key, lambda o,k: o.__setitem__(
        "omittedModelBadPrimes", [] if k == "c13" else [269]),
        orbit=False)
    mut("selmer_qSet_supplied", key, lambda o,k:
        o.__setitem__("qSet", []), orbit=False)

mut("pairing_entry_flip", "c13", lambda o,k: o["slices"]["13"]
    ["orbit"]["5"]["pairing"].__setitem__(
        0, 1-o["slices"]["13"]["orbit"]["5"]["pairing"][0]))
mut("pairing_entry_flip", "t15", lambda o,k: o["slices"]["15"]
    ["orbit"]["3"]["pairing"].__setitem__(
        0, 1-o["slices"]["15"]["orbit"]["3"]["pairing"][0]))
# Slice-specific: label swaps / promotion / relation breaks
mut("swap_D5_D23_labels", "c13", lambda o,k: o["slices"]["13"]
    ["basis_coords"].__setitem__("D5", o["slices"]["13"]["coords"]["D23"]))
mut("promote_D23_into_basis", "c13", lambda o,k: o["slices"]["13"]
    .__setitem__("basis", ["D0", "D23"]))
mut("relation_A_break_D25", "c13", lambda o,k: o["slices"]["13"]
    ["coords"]["D25"].__setitem__(0, 1))
mut("nonspanning_same_size_basis", "c13", lambda o,k: (
    o["slices"]["13"]["basis_coords"].__setitem__("D5", [1, 1]),
    o["slices"]["13"]["coords"].__setitem__("D5", [1, 1])))
mut("promote_D27_into_basis", "t15", lambda o,k: o["slices"]["15"]
    .__setitem__("basis", ["D0", "D3", "D6", "D9", "D27"]))
mut("relation_B_break_D27", "t15", lambda o,k: o["slices"]["15"]
    ["coords"]["D27"].__setitem__(0, 1))
mut("swap_D15_D30_labels", "t15", lambda o,k: o["slices"]["15"]
    ["basis_coords"].__setitem__("D15",
                                 o["slices"]["15"]["coords"]["D30"]))

# CLI q refusal + unknown slice
assert g.main(["--c13-enlarged-q", "x.json"]) == 1
print("REJECT cli --c13-enlarged-q supplied")
try:
    g.validate_enlarged("t16", SELMER["t15"], ORBIT, []); bad = True
except g.Refuse as e:
    bad = False; print(f"REJECT unknown slice t16: {str(e)[:90]}")
assert not bad
# Render reuse gate: enlarged C13 without q row refuses
row = g.validate_enlarged("c13", SELMER["c13"], ORBIT, [])
try:
    g.render([], [], [row]); bad = True
except g.Refuse as e:
    bad = False; print(f"REJECT render reuse w/o q row: {str(e)[:90]}")
assert not bad

n = len(results); ok = sum(1 for _, _, r in results if r)
print(f"RESULT swarm107_enlarged_mutations rejected={ok}/{n} "
      f"cli_q_refused=1 unknown_slice_refused=1 reuse_gate=1 "
      f"EXIT:{0 if ok == n else 1}")
sys.exit(0 if ok == n else 1)
