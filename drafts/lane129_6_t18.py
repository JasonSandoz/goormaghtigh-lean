#!/usr/bin/env python3
"""lane129_6 t18 mirror: pi<->gamma / im<->sigma membership binding
recomputed from emitted literals with exact Lean semantics
(allCoeffs order, combo zip-truncation fold), plus mutations and
static audit of lane129_6_t18.lean. No Lean, no writes."""
import pathlib, re, sys
D = pathlib.Path(__file__).parent
def parse_def(text, name):
    i = text.index(f"def {name} ")
    j = text.index("[", text.index(":=", i)); depth = 0
    for k in range(j, len(text)):
        depth += (text[k] == "[") - (text[k] == "]")
        if depth == 0:
            return eval(text[j:k+1].replace("true", "True").replace("false", "False"))
    raise ValueError(name)
def all_coeffs(n):  # exact Lean recursion: first coord fastest
    if n == 0: return [[]]
    return [x for c in all_coeffs(n-1) for x in ([False]+c, [True]+c)]
def xor_vec(a, b): return [x ^ y for x, y in zip(a, b)]
def combo(cols, coeffs):  # exact Lean foldl, zip truncation
    acc = [False] * (len(cols[0]) if cols else 0)
    for col, sel in zip(cols, coeffs):
        if sel: acc = xor_vec(acc, col)
    return acc

a3 = (D/"lane123_8_t18bridge.lean").read_text()
mg = (D/"lane125_6_t18.lean").read_text()
s1 = (D/"lane127_4_t18.lean").read_text()
own = (D/"lane129_6_t18.lean").read_text()
sigma = parse_def(a3, "sigmaCols18"); gamma = parse_def(a3, "gammaCoords18Enlarged")
assert len(sigma) == 11 and all(len(r) == 37 for r in sigma)
assert len(gamma) == 11 and all(len(r) == 11 for r in gamma)
coeffs = all_coeffs(11)
assert len(coeffs) == 2048 and coeffs[1] == [True]+[False]*10  # first fastest
pi_tree, im_tree = [], []
for k in range(8):
    pi_tree += parse_def(mg, f"pi18_{k}"); im_tree += parse_def(mg, f"im18_{k}")
pi_enum = [combo(sigma, combo(gamma, c)) for c in coeffs]
im_enum = [combo(sigma, c) for c in coeffs]
# the 4 decide statements, mirrored exactly (membership inclusions)
assert all(v in pi_tree for v in pi_enum), "piEnum_subset_piTree FALSE"
assert all(v in pi_enum for v in pi_tree), "piTree_subset_piEnum FALSE"
assert all(v in im_tree for v in im_enum), "imEnum_subset_imTree FALSE"
assert all(v in im_enum for v in im_tree), "imTree_subset_imEnum FALSE"
# set-level equality + shape facts the integration relies on
for name, tree, enum in [("pi", pi_tree, pi_enum), ("im", im_tree, im_enum)]:
    assert len(tree) == len(enum) == 2048
    assert len({tuple(r) for r in tree}) == 2048, f"{name} tree nodup"
    assert len({tuple(r) for r in enum}) == 2048, f"{name} enum nodup"
    assert {tuple(r) for r in tree} == {tuple(r) for r in enum}
    assert all(len(r) == 37 for r in tree + enum)
assert pi_tree == im_tree  # cond2 tree, list level (banked 51192864282)
# audit: binding is membership-only -- lists differ, tree sorted, enum not
assert pi_tree == sorted(pi_tree) and im_tree == sorted(im_tree)
assert pi_enum != pi_tree and im_enum != im_tree
first_diff = next(i for i in range(2048) if pi_enum[i] != pi_tree[i])

# mutations: (label, predicate-that-binding-survives, expected_survives)
def survives(sig, gam, pt, it):
    pe = [combo(sig, combo(gam, c)) for c in coeffs]
    ie = [combo(sig, c) for c in coeffs]
    return ({tuple(r) for r in pe} == {tuple(r) for r in pt}
            and {tuple(r) for r in ie} == {tuple(r) for r in it})
import copy
m = []
s2 = copy.deepcopy(sigma); s2[0][0] ^= True
m.append(("sigma_bit_flip", survives(s2, gamma, pi_tree, im_tree), False))
g2 = copy.deepcopy(gamma); g2[0][0] ^= True
# pi set = sigma(image gamma); ANY surjective gamma gives pi=im set,
# so an invertibility-preserving gamma flip survives -- binding pins
# gamma only through surjectivity (span), not entrywise. Audited.
m.append(("gamma_bit_flip_still_surjective", survives(sigma, g2, pi_tree, im_tree), True))
g4 = copy.deepcopy(gamma); g4[1] = list(g4[0])
m.append(("gamma_row_duplicate_nonsurj", survives(sigma, g4, pi_tree, im_tree), False))
g5 = copy.deepcopy(gamma); g5[0] = [False]*11
m.append(("gamma_row_zero_nonsurj", survives(sigma, g5, pi_tree, im_tree), False))
p2 = copy.deepcopy(pi_tree); p2[0][0] ^= True
m.append(("pi_row_bit_flip", survives(sigma, gamma, p2, im_tree), False))
p3 = copy.deepcopy(pi_tree); p3[0], p3[1] = p3[1], p3[0]
m.append(("pi_row_swap_order_only", survives(sigma, gamma, p3, im_tree), True))
g3 = [gamma[i] for i in [1,0,2,3,4,5,6,7,8,9,10]]
m.append(("gamma_basis_permute", survives(sigma, g3, pi_tree, im_tree), True))
s3 = [sigma[i] for i in [1,0,2,3,4,5,6,7,8,9,10]]
# sigma col permute: im set unchanged (c ranges over all coeffs) and
# pi set = sigma_perm(image gamma) = im set by gamma surjectivity.
m.append(("sigma_col_permute", survives(s3, gamma, pi_tree, im_tree), True))
p4 = copy.deepcopy(pi_tree); p4[1] = list(p4[0])
m.append(("pi_duplicate_row", survives(sigma, gamma, p4, im_tree), False))
m.append(("pi_truncate_2047", survives(sigma, gamma, pi_tree[:2047], im_tree), False))
for label, got, want in m:
    assert got == want, f"mutation {label}: survives={got} want={want}"
rejected = sum(1 for _, g, _ in m if not g)

# static audit of own Lean + dep binding names
body = re.sub(r"/-.*?-/|--.*", "", own, flags=re.S)
assert not re.search(r"\bsorry\b|native_decide|List\.get\?|\badmit\b", body)
assert body.count("decide +kernel") == 4 and body.count("#print axioms") == 8
imports = re.findall(r"^import (\S+)$", own, flags=re.M)
assert imports == ["drafts.lane123_8_t18bridge", "drafts.lane125_6_t18",
                   "drafts.lane126_4_t18", "drafts.lane127_4_t18"], imports
for name in ["shape10_t18_concrete", "cond2_t18_forall_qset",
             "cond1_t18_enlarged", "span_gamma_t18_enlarged_eq_univ"]:
    assert f"theorem {name}" in s1 and f"Lane1274T18.{name}" in own, name
for name in ["cond2_t18_tree", "pi2Gamma18EnlargedTree", "imSigma18Tree"]:
    assert name in mg and f"Lane1256T18.{name}" in own, name
for name in ["sigmaCols18", "gammaCoords18Enlarged", "combo", "allCoeffs"]:
    assert f"def {name}" in a3, name
# no list-equality claim smuggled in: tree = enum never stated
assert "pi2Gamma18EnlargedTree = piEnum18" not in own
assert "imSigma18Tree = imEnum18" not in own
print(f"RESULT lane129_6_t18 mirror_binding=pi+im_set_eq_2048of2048 "
      f"decides_mirrored=4of4_true tree_sorted=1 enum_list_ne_tree=1 "
      f"first_diff_idx={first_diff} mutations={len(m)}_rejected={rejected} "
      f"survive_as_audited={sum(1 for _,g,_ in m if g)} imports_audited=4 "
      f"lean_NOT_RUN closes=0 delta_paid=t9_only EXIT:0")
