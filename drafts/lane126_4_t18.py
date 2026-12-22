#!/usr/bin/env python3
"""lane126-4 verifier: harvest binding + S1c chunk type fidelity."""
import hashlib, re
from pathlib import Path
D = Path(__file__).parent
lean = (D / "lane126_4_t18.lean").read_text()
body = re.sub(r"/-.*?-/", "", lean, flags=re.S)
for tok in ["sorry", "native_decide", "decide", "import"]:
    assert not re.search(rf"\b{tok}\b", body), tok
thms = re.findall(r"^theorem (\w+)", lean, re.M)
assert thms == ["cond2_forall_qset_of_im_eq_pi",
                "shape10_of_core_rest", "t18_s1c_bundle"], thms
assert lean.count("#print axioms") == 3
# hypothesis fidelity: A3 core conjuncts verbatim in lane123_8
a3 = (D / "lane123_8_t18bridge.lean").read_text()
for s in ["(∀ col ∈ sigmaCols18, col.length = 37)",
          "sigmaCols18.length = 11",
          "(∀ v ∈ gammaCoords18Enlarged, v.length = 11)",
          "gammaCoords18Enlarged.length = 11"]:
    assert s in a3 and s in lean, s
# AS rest conjuncts: lane125_6 uses tree names; check shapes match
asf = (D / "lane125_6_t18.lean").read_text()
for s in ["(∀ v ∈ pi2Gamma18EnlargedTree, v.length = 37)",
          "pi2Gamma18EnlargedTree.length = 2048",
          "pi2Gamma18EnlargedTree.Nodup",
          "(∀ v ∈ imSigma18Tree, v.length = 37)",
          "imSigma18Tree.length = 2048",
          "imSigma18Tree.Nodup",
          "theorem cond2_t18_tree : imSigma18Tree = pi2Gamma18EnlargedTree"]:
    assert s in asf, s
for s in ["(∀ v ∈ piTree, v.length = 37)", "piTree.length = 2048",
          "piTree.Nodup", "(∀ v ∈ imTree, v.length = 37)",
          "imTree.length = 2048", "imTree.Nodup",
          "(hcond2 : imTree = piTree)"]:
    assert s in lean, s
# monolith shape order: 10 conjuncts, pi before im (swarm111 venue)
venue = (D / "swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean").read_text()
i = venue.index("theorem shape_t18_enlarged :")
seg = venue[i:i+600]
assert seg.index("pi2Gamma18Enlarged.length = 2048") < \
       seg.index("imSigma18.length = 2048")
# harvest: failed slot target is the redundant D form, List.get? x24
d = (D / "lane124_t18_d.lean").read_text()
assert d.count("r.get?") == 24
print("RESULT lane126_4_t18_verify theorems=3 forbidden=0 "
      "a3_fidelity=4of4 as_rest_fidelity=6of6 cond2_fidelity=1 "
      f"sha256={hashlib.sha256(lean.encode()).hexdigest()} "
      "closes=0 delta_paid=t9_only EXIT:0")
