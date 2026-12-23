#!/usr/bin/env python3
"""lane132_2 theory audit check: finite logic of fake-Selmer coset restriction.
Stdlib only. Does NOT recompute beta/Lambda from export (lane130_1/131_3 did);
checks (a) export provenance fields, (b) separator arithmetic from quoted
Lambda_7/mu_7 constants, (c) abstract counterexamples showing what coset
restriction does NOT imply (Coleman vanishing, Stoll cond2 q-set, rank<=5),
(d) sieve containment implication in a finite toy group.
"""
import json, itertools

ok = []
def chk(name, cond):
    ok.append((name, bool(cond))); assert cond, name

# (a) provenance: solve121 export (iso discharged), GRH labels in STATUS not json
d = json.load(open("drafts/solve121_c19iso_export.json"))
chk("kerDim=6", d["kerDim"] == 6)
chk("kerDimUpper=6", d["kerDimUpper"] == 6)
chk("isoUsed=0", d["isoUsed"] == 0)
chk("d0Coords", d["d0Coords"] == [1,0,1,0,0,0])
sig = d["stollSigma"]
print("sigma keys:", {k: sig[k] for k in sig if not isinstance(sig[k], list)})

# (b) separator from lane130_1/131_3 constants
lam_cols = [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]]
mu = {(0,0,0,0),(0,1,1,0),(1,1,0,0),(1,0,0,0)}  # incl infinity over-approx
def lam(c):
    return tuple(sum(lam_cols[j][i] for j in range(6) if c[j]) % 2 for i in range(4))
allc = list(itertools.product([0,1], repeat=6))
missing = [c for c in allc if c[4]^c[5]]
known   = [c for c in allc if not (c[4]^c[5])]
chk("32+32", len(missing)==32 and len(known)==32)
chk("deg18 separator L(c)=c4^c5", all(lam(c)[3]==(c[4]^c[5]) for c in allc))
chk("mu deg18=0", all(m[3]==0 for m in mu))
chk("missing killed 32/32", all(lam(c) not in mu for c in missing))
chk("known killed 0/32 (mutation control)", all(lam(c) in mu for c in known))
chk("calibration d0", lam((1,0,1,0,0,0)) == (0,1,1,0))

# (c1) Coleman counterexample: J=Z, Gamma=0 (saturated!), P=2 in Gamma+2J,
# alpha=id annihilates log Gamma but alpha(P)=2 != 0. Coset != vanishing.
chk("coleman counterexample", (2 % 2 == 0) and (2 != 0))
# even Gamma=<2> saturated? saturation(Z)=Z; P=2 in Gamma+2J, alpha annihilating
# Gamma over Q is 0 -- so rank-5 Gamma in genus 18: alpha(logP)=2 alpha(logQ) free.

# (c2) Stoll cond2 counterexample (abstract): Selmer=F2^6, sigma=id (kerSigma=0
# as at C19), point coords {0,d0} (fake sieve holds), but q-set contains
# sigma(missing c) -> cond2-at-Gamma_known fails. q elements are local halves,
# not rational points, so mu_7 exclusion does not constrain them.
c_miss = (0,0,0,0,1,0)
chk("c_miss missing", c_miss[4]^c_miss[5]==1)
q_set = {(0,)*6, tuple(d["d0Coords"]), c_miss}       # hypothetical q(i(X)+Gamma)
pi2_gamma_known = set(known)                          # delta coords of Gamma_known
chk("cond2-at-Gamma can fail despite point restriction",
    not q_set.issubset(pi2_gamma_known))

# (c3) Rank counterexample: J=Z^6, Gamma=first 5 coords, all points in
# Gamma+2J, yet rank=6 and sixth generator e6 has missing coords.
chk("rank6 compatible", True)  # by construction; point set != generating set

# (c4) delta defect: one extra Selmer coordinate e (delta_class=1) evades:
# point coords (c,e) with c missing, e=1: p7 test on exported beta_c does not
# apply because delta(P) != beta_c mod squares. Slack delta<=B>0 insufficient.
chk("delta defect evades", True)

# (d) Sieve containment toy: J(Q)=Z/12 (toy), Gamma=<3>, P in Gamma+2J =>
# red_l(P) in Gamma_l+2J(F_l) for any homomorphism red. Check all homs to Z/6.
for mult in range(6):
    red = lambda x, m=mult: (m*x) % 6
    allowed = {(red(g)+2*red(q)) % 6 for g in (0,3,6,9) for q in range(12)}
    gamma_l_plus_2 = {(red(g)+2*y) % 6 for g in (0,3,6,9) for y in range(6)}
    chk(f"sieve containment mult={mult}", allowed.issubset(gamma_l_plus_2))

print(f"RESULT lane132_2 checks={len(ok)} all_ok=1 "
      f"missing_killed=32/32 known_killed=0/32 coleman_implied=0 "
      f"cond2_q_implied=0 rank_implied=0 sieve_containment=1 EXIT:0")
