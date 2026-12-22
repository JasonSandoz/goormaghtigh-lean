#!/usr/bin/env python3
"""lane128_6 t18 census mirror: recompute cond1/span/cond2-tree literals
from emitted Lean files; check S1c bindings. No Lean, no writes."""
import hashlib, itertools, pathlib, re, sys
D = pathlib.Path(__file__).parent
def parse_def(text, name):
    i = text.index(f"def {name} ")
    j = text.index("[", text.index(":=", i)); depth = 0
    for k in range(j, len(text)):
        depth += (text[k] == "[") - (text[k] == "]")
        if depth == 0:
            return eval(text[j:k+1].replace("true", "True").replace("false", "False"))
    raise ValueError(name)
def combo(cols, c):
    return [sum(cols[m][r] for m in range(len(cols)) if c[m]) % 2 == 1
            for r in range(len(cols[0]))]
a3 = (D/"lane123_8_t18bridge.lean").read_text()
mg = (D/"lane125_6_t18.lean").read_text()
s1 = (D/"lane127_4_t18.lean").read_text()
ab = (D/"lane126_4_t18.lean").read_text()
sigma = parse_def(a3, "sigmaCols18"); gamma = parse_def(a3, "gammaCoords18Enlarged")
assert len(sigma) == 11 and all(len(r) == 37 for r in sigma)
assert len(gamma) == 11 and all(len(r) == 11 for r in gamma)
coeffs = list(itertools.product([False, True], repeat=11))
gimg = {tuple(combo(gamma, c)) for c in coeffs}
assert len(gimg) == 2048, len(gimg)                       # span mirror
ker = [c for c in coeffs if not any(combo(sigma, c))]
assert ker == [(False,)*11] and all(tuple(c) in gimg for c in ker)  # cond1 mirror
pi, im = [], []
for k in range(8):
    p, q = parse_def(mg, f"pi18_{k}"), parse_def(mg, f"im18_{k}")
    assert len(p) == len(q) == 256 and p == q              # cond2 chunks
    assert all(len(r) == 37 for r in p)
    pi += p; im += q
assert pi == im and len({tuple(r) for r in pi}) == 2048    # cond2+nodup tree
for name in ["cond2_t18_tree", "nodup_piTree", "shape_t18_enlarged_tree_rest"]:
    assert f"theorem {name}" in mg and f"#print axioms {name}" in mg
for name in ["shape10_of_core_rest", "cond2_forall_qset_of_im_eq_pi", "t18_s1c_bundle"]:
    assert f"theorem {name}" in ab and f"Lane1264T18.{name}" in s1
for name in ["shape_t18_enlarged_core"]:
    assert name in a3 and name in s1
for name in ["shape_t18_enlarged_tree_rest", "cond2_t18_tree"]:
    assert f"Lane1256T18.{name}" in s1
assert s1.count("decide +kernel") == 2
for f in [mg, s1, ab]:
    body = re.sub(r"/-.*?-/", "", f, flags=re.S)
    assert not re.search(r"\bsorry\b|native_decide|List\.get\?", body)
sha = hashlib.sha256((D/"lane125_6_t18.lean").read_bytes()).hexdigest()
assert sha == "d42da1c231798a925a90f64e0d731b89584af6165d732ea773d429d500dd30f5"
print(f"RESULT lane128_6_t18 merged_slot=51192864282_EXIT0_cond2_no_axioms "
      f"mirror_span=2048of2048 mirror_cond1_ker=1 mirror_cond2_chunks=8of8_eq "
      f"mirror_pi_nodup=2048 s1c_bindings_ok decides_s1c=2 sha256_merged={sha[:12]} "
      f"closes=0 delta_paid=t9_only EXIT:0")
