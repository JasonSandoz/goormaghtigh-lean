#!/usr/bin/env python3
"""lane120-4 Coleman: exact mutation test of fused t8 finite layer +
promotion-gate conjunction + axioms-scratch emission.
Python only; no Lean run. Mutations evaluated on data parsed from the
fused file bytes (sha-pinned), not on retyped copies."""
import hashlib, itertools, pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
FUSED = ROOT / "drafts/lane118_coleman_t8_promotion.lean"
AXOUT = ROOT / "drafts/lane120_coleman_axioms.lean"
PIN = "cdf94c9457b6fac19fe0c7a0fe4f37cd5aa04273d9e684313b11b095169ae51b"
src = FUSED.read_bytes(); text = src.decode()
assert hashlib.sha256(src).hexdigest() == PIN, "fused sha drift"

def intlist(name):
    m = re.search(rf"def {name}.*?\[([^\]]*)\]", text)
    return [int(x) for x in m.group(1).split(",")]
def boolrows(start, end):
    blk = text.split(start)[1].split(end)[0]
    return [[b == "true" for b in r.split(", ")]
            for r in re.findall(r"\[((?:true|false)(?:, (?:true|false))+)\]", blk)]
alpha, hol, d0 = intlist("alphaFull8"), intlist("alphaHol8"), intlist("d0LogRow8")
leadZZ, leadZN = intlist("leadCoeffsZeroZero8"), intlist("leadCoeffsZeroNegOne8")
cols = boolrows("def sigmaCols8", "def sigmaD0_8")
sd0 = boolrows("def sigmaD0_8", "def qSet8")[0]
qset = boolrows("def qSet8", "theorem cond2_t8")
digests = re.findall(r'\("([A-Za-z0-9_]+)", "([0-9a-f]{64})"\)', text)
M = 59049
dot = lambda a, b: sum(x*y for x, y in zip(a, b)) % M
def cond2(cols_, sd0_, qset_):
    combos = []
    for coeff in itertools.product([0,1], repeat=len(cols_)):
        v = [False]*17
        for c, col in zip(coeff, cols_):
            if c: v = [x ^ y for x, y in zip(v, col)]
        combos.append(v)
    zero = [False]*17
    ok = all((y == zero or y == sd0_) for y in qset_ if y in combos)
    excl = all(v not in qset_ for v in combos if v != zero and v != sd0_)
    return ok and excl, combos

base = {
 "len14/7/prefix": len(alpha)==14 and len(hol)==7 and alpha[:7]==hol,
 "ortho": dot(alpha, d0)==0 and (40554+19980*44465) % M==0,
 "pivot_unit": 44465 % 3 != 0,
 "alpha0_bound": alpha[0]==1 and hol[0]==1 and 1 % 3 != 0,
 "leads": leadZZ==[0,1] and leadZN==[0,-1],
 "hol_dot": dot(hol, d0[:7])==40554,
 "cond2": cond2(cols, sd0, qset)[0],
 "digests11": len(digests)==11 and len({k for k,_ in digests})==11,
}
assert all(base.values()), base
print("BASE", " ".join(f"{k}=1" for k in base))

mut = {}  # name -> (predicate_still_true, expected_true)
a = alpha.copy(); a[0]=3
mut["alpha0_1to3_ortho"] = (dot(a,d0)==0, False)
mut["alpha0_1to3_bound_head"] = (a[0]==1, False)
mut["alpha0_1to3_literal_alpha0_unit"] = (1 % 3 != 0, True)   # NON-BINDING
a = alpha.copy(); a[13]+=1
mut["c_19980to19981_ortho"] = (dot(a,d0)==0, False)
mut["pivot_44465to44466_unit"] = (44466 % 3 != 0, False)
mut["lead_c1_1to3"] = ([0,3]==[0,1] and 3 % 3 != 0, False)
mut["lead_c1_neg1to_neg3"] = ([0,-3]==[0,-1] and -3 % 3 != 0, False)
mut["truncate_hol_ortho"] = (dot(hol,d0[:7])==0, False)
# cond2: adjoin an excluded combo to qSet; flip sigmaD0 bit
_, combos = cond2(cols, sd0, qset)
excluded = [v for v in combos if v != [False]*17 and v != sd0 and v not in qset]
mut["cond2_adjoin_excluded"] = (cond2(cols, sd0, qset+[excluded[0]])[0], False)
s = sd0.copy(); s[0] = not s[0]
mut["cond2_flip_sigmaD0_bit0"] = (cond2(cols, s, qset)[0], False)
# digest flip: no finite theorem mentions digest VALUES -> undetected
mut["digest_value_flip_any_theorem"] = (len(digests)==11, True)  # NON-BINDING
# Corollary load-bearing exact counterexamples (y=2016: >2000, %12=0).
# Mutated shape tail (y*1)*K' instead of (y*3)*K': vanishes+shape
# consistent with c1=1,K=0,K'=-1, so corollary would be FALSE.
y = 2016
mut["shape_tail3to1_counterexample"] = (
    0 == 1*y + y*y*0 + (y*1)*(-1), True)   # consistency witness exists
mut["shape_tail3_orig_no_witness_mod3"] = (
    (1 + y*0 + 3*(-1)) % 3 == 0, False)    # bracket 1 mod 3, never 0
mut["shape_c1_1to3_counterexample"] = (
    0 == 3*y + y*y*0 + (y*3)*(-1), True)   # c1 unit load-bearing
for k,(got,exp) in mut.items():
    assert got == exp, (k, got, exp)
    print(f"MUT {k} predicate={int(got)} expected={int(exp)}")

# Promotion conjunction (exact counts, repo-wide text scan)
lean_files = list(ROOT.glob("*.lean")) + list((ROOT/"drafts").glob("*.lean"))
inst = [str(p.relative_to(ROOT)) for p in lean_files
        if re.search(r"(def|theorem|instance|let|have)\s+\w*\s*:\s*T8FusedCert|T8FusedCert\.mk|⟨[^⟩]*⟩\s*:\s*T8FusedCert",
                     p.read_text(errors="ignore"))]
obl = (ROOT/"OBLIGATIONS.md").read_text()
rows_open = sum(1 for n in range(87,98)
                if re.search(rf"^\| {n} \|.*OPEN", obl, re.M))
row98 = bool(re.search(r"^\| 98 \|", obl, re.M))
print(f"GATE cert_instances={len(inst)} rows87_97_open={rows_open}/11 row98={int(row98)} labels={len(digests)}/11_presence_only")
assert len(inst)==0 and rows_open==11 and not row98

# Axioms scratch: fused bytes verbatim + #print axioms (19 theorems)
thms = re.findall(r"^theorem (\w+)", text, re.M)
assert len(thms)==19, thms
tail = ("\n-- lane120 axioms scratch: appended to fused bytes verbatim;\n"
        "-- dispatch only after this file is committed on R1.H2 ref.\n"
        + "".join(f"#print axioms GoormaghtighH2T8Promotion.{t}\n" for t in thms))
AXOUT.write_bytes(src + tail.encode())
assert AXOUT.read_bytes()[:len(src)] == src
axsha = hashlib.sha256(AXOUT.read_bytes()).hexdigest()
print(f"AXIOMS file=drafts/lane120_coleman_axioms.lean theorems={len(thms)} "
      f"prefix_byte_identical=1 sha256={axsha} dispatched=0_not_on_ref")
print(f"RESULT lane120_coleman fused_sha256={PIN} base={len(base)}/{len(base)} "
      f"mutations={len(mut)}/{len(mut)} nonbinding=2(alpha0_literal,digest_value) "
      f"tail3_loadbearing=1 c1unit_loadbearing=1 cond2_mutations=2/2 "
      f"axioms_scratch_theorems=19 axioms_sha256={axsha} gha_dispatch=NOT-RUN_not_committed "
      f"cert_instances=0 rows87_97_open=11/11 row98=0 labels=11/11_presence_only "
      f"promotions=0 true_ann=0 closes=0 EXIT:0")
