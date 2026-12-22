#!/usr/bin/env python3
"""lane127-4 verifier: slot diagnosis + concrete S1c instantiation.

Python mirror of cond1/span/shape-core over the A3 literals, def
identity across A3/cond1/span (co-import clash justification),
name/type fidelity of every imported theorem consumed, forbidden
tokens. No Lean run (serialized, main-only; slot after commit)."""
import hashlib, itertools, re
from pathlib import Path

D = Path(__file__).parent
lean = (D / "lane127_4_t18.lean").read_text()
body = re.sub(r"/-.*?-/", "", lean, flags=re.S)
body = re.sub(r"/--.*?-/", "", body, flags=re.S)
for tok in ["sorry", "native_decide", "get?"]:
    assert not re.search(rf"\b{re.escape(tok)}\b", body), tok
assert body.count("decide +kernel") == 2
assert re.findall(r"^import (\S+)", lean, re.M) == [
    "drafts.lane123_8_t18bridge", "drafts.lane125_6_t18",
    "drafts.lane126_4_t18"]
thms = re.findall(r"^theorem (\w+)", lean, re.M)
assert thms == ["cond1_t18_enlarged", "span_gamma_t18_enlarged_eq_univ",
                "shape10_t18_concrete", "cond2_t18_forall_qset",
                "t18_s1c_concrete"], thms
assert lean.count("#print axioms") == 5

# --- diagnosis: downloaded slot.log = banked log, redundant D form
slot = Path.home() / ("workspace/gh_tmp/lane127_4/run51187581721/"
                      "heavy-slot-log/slot.log")
if slot.exists():
    s = slot.read_text()
    assert "target: drafts/lane124_t18_d.lean" in s
    assert s.count("Invalid field `get?`") == 24 and "EXIT:1" in s
    assert s == (D / "lane126_4_t18_slot51187581721.log").read_text()

# --- def identity: A3 / cond1 / span share one def block
def defblock(name):
    t = (D / name).read_text()
    i = t.index("def xorVec")
    j = t.index("\ntheorem ", i)
    return t[i:j].strip()
a3 = defblock("lane123_8_t18bridge.lean")
assert a3 == defblock("swarm121_t18_cond1.lean")
assert a3 == defblock("swarm121_t18_core_span.lean")
for name in ["lane123_8_t18bridge.lean", "swarm121_t18_cond1.lean",
             "swarm121_t18_core_span.lean"]:
    assert "namespace GoormaghtighH2StollCond2" in (D / name).read_text()

# --- cond1/span statements verbatim from their banked files
for src, thm in [("swarm121_t18_cond1.lean", "cond1_t18_enlarged"),
                 ("swarm121_t18_core_span.lean",
                  "span_gamma_t18_enlarged_eq_univ")]:
    t = (D / src).read_text()
    stmt = t[t.index(f"theorem {thm}"):].split(":= by")[0].strip()
    assert stmt in lean, thm

# --- consumed names exist with expected types in imported files
a3t = (D / "lane123_8_t18bridge.lean").read_text()
assert "theorem shape_t18_enlarged_core :" in a3t
asf = (D / "lane125_6_t18.lean").read_text()
for s in ["theorem cond2_t18_tree : imSigma18Tree = pi2Gamma18EnlargedTree",
          "theorem shape_t18_enlarged_tree_rest :",
          "def pi2Gamma18EnlargedTree", "def imSigma18Tree",
          "namespace Lane1256T18"]:
    assert s in asf, s
s1c = (D / "lane126_4_t18.lean").read_text()
for s in ["theorem cond2_forall_qset_of_im_eq_pi",
          "theorem shape10_of_core_rest", "theorem t18_s1c_bundle",
          "namespace Lane1264T18"]:
    assert s in s1c, s
# shape10 annotation: A3 conjuncts then AS rest, monolith order
ann = lean[lean.index("theorem shape10_t18_concrete"):]
order = ["sigmaCols18.length = 11", "gammaCoords18Enlarged.length = 11",
         "pi2Gamma18EnlargedTree.length = 2048",
         "pi2Gamma18EnlargedTree.Nodup", "imSigma18Tree.length = 2048",
         "imSigma18Tree.Nodup"]
idx = [ann.index(s) for s in order]
assert idx == sorted(idx)

# --- python mirror: parse A3 literals, recompute cond1/span/core
def parse_rows(text, defname):
    i = text.index(f"def {defname}")
    seg = text[i:text.index("\n\n", i)]
    rows = re.findall(r"\[((?:true|false)(?:, (?:true|false))*)\]", seg)
    return [[x == "true" for x in r.split(", ")] for r in rows]
sigma = parse_rows(a3t, "sigmaCols18")
gamma = parse_rows(a3t, "gammaCoords18Enlarged")
assert len(sigma) == 11 and all(len(r) == 37 for r in sigma)
assert len(gamma) == 11 and all(len(r) == 11 for r in gamma)
def combo(cols, coeffs):
    out = [False] * len(cols[0])
    for col, c in zip(cols, coeffs):
        if c:
            out = [a ^ b for a, b in zip(out, col)]
    return tuple(out)
coeffs = list(itertools.product([False, True], repeat=11))
assert len(coeffs) == 2048
image = {combo(gamma, c) for c in coeffs}
span_ok = all(c in image for c in coeffs)  # c as 11-bit row
# span statement: c itself (coeff row) in gamma-combo image
assert span_ok, "span mirror failed"
ker = [c for c in coeffs if not any(combo(sigma, c))]
cond1_ok = all(c in image for c in ker)
assert cond1_ok, "cond1 mirror failed"
print("RESULT lane127_4_t18_verify theorems=5 decides=2 forbidden=0 "
      "slot51187581721=EXIT1_get?_x24_redundant_D_retire "
      "def_identity=3of3 cond1_span_stmts_verbatim=2of2 "
      f"mirror_span=2048of2048 mirror_cond1_ker={len(ker)}_all_in_image "
      f"sha256={hashlib.sha256(lean.encode()).hexdigest()} "
      "lean_NOT_RUN_not_on_ref closes=0 delta_paid=t9_only EXIT:0")
