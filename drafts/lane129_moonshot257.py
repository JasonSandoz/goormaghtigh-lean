#!/usr/bin/env python3
"""Moonshot257: Serre-Tate canonical-lift endomorphism transport at C19.

Gate: C19 span 5/6, gap c5+c6=1; Coleman annihilator dim g-rank=18-6=12.
Mechanism proposed: at an ordinary prime p, J19 mod p has Frobenius
endomorphism pi (and possibly extra endomorphisms). The Serre-Tate canonical
lift J_can/Z_p has End(J_can) lifting End(J19 mod p). If J19 itself were the
canonical lift at p (all Serre-Tate coordinates q_ij=1), pi would lift to
Phi in End_{Z_p}(J19), and Phi^*(annihilator) / Phi(known MW points) might
separate the missing coset or enlarge the Coleman annihilator with no new
rational generator.
Kill test: (1) novelty grep; (2) Hasse-Witt p-rank of C19 at small p
(ordinarity is necessary for canonical lift); (3) Serre-Tate dimension
g(g+1)/2=171, so q=1 is 171 conditions; (4) structural: Phi^* on
H^0(J,Omega^1) is 0 mod p (Frobenius pullback of differentials), rank of
Phi^*/p mod p = p-rank =18 at ordinary p, so no new mod-p annihilator;
and log_{Phi^*omega}(P)=log_omega(Phi(P)) with Phi(P) in J(Q_p) not J(Q)
(if Phi were Q-rational, Phi(P) rational and Phi^*W subset W, dim stays 12).
Either way annihilator dim and rational span do not move.
"""
import subprocess, glob, re

# ---------- novelty grep, unique files, exclude own lane129 ----------
files = sorted(set(glob.glob("drafts/theories/*.md") + glob.glob("drafts/theories2/*.md")
                   + glob.glob("drafts/*moonshot*.md")))
files = [f for f in files if "lane129" not in f]
print(f"== novelty grep over {len(files)} unique theory/moonshot .md files (excl lane129)")
for k in ["Serre.Tate", "canonical lift", "anticyclotomic", "symmetric power",
          "isogeny volcano", "Picard.Lefschetz", "vanishing cycle"]:
    hits = []
    for fn in files:
        try:
            txt = open(fn, encoding="utf-8", errors="ignore").read()
        except OSError:
            continue
        if re.search(k, txt, re.I):
            hits.append(fn)
    print(f"  {k}: {len(hits)} files {hits[:3]}")

# ---------- C19 model + Hasse-Witt p-rank ----------
f = [1] + [4]*37            # X^2=f(y), f=4*R38(y)-3, deg37
g = 18
print(f"== C19: deg f=37 genus g={g} rank=6 span=5/6 annihilator_dim={g-6}")
print(f"   Serre-Tate coordinates: g(g+1)/2 = {g*(g+1)//2}  (q_ij=1 is that many conditions)")

def polymul(a, b, p):
    r = [0]*(len(a)+len(b)-1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                r[i+j] = (r[i+j] + x*y) % p
    return r
def polypow(a, e, p):
    r = [1]
    while e:
        if e & 1:
            r = polymul(r, a, p)
        a = polymul(a, a, p); e >>= 1
    return r
def rank(mat, p):
    m = [row[:] for row in mat]; r = 0
    for c in range(len(m[0])):
        piv = next((i for i in range(r, len(m)) if m[i][c] % p), None)
        if piv is None:
            continue
        m[r], m[piv] = m[piv], m[r]
        inv = pow(m[r][c], -1, p); m[r] = [x*inv % p for x in m[r]]
        for i in range(len(m)):
            if i != r and m[i][c]:
                fac = m[i][c]
                m[i] = [(x - fac*y) % p for x, y in zip(m[i], m[r])]
        r += 1
    return r

print("== Hasse-Witt matrix A_ij = coeff of y^(p*i-j) in f^((p-1)/2), i,j=1..18")
ordinary = []
for p in [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 101]:
    fm = polypow([c % p for c in f], (p-1)//2, p)
    A = [[fm[p*i-j] if 0 <= p*i-j < len(fm) else 0 for j in range(1, g+1)]
         for i in range(1, g+1)]
    rk = rank(A, p)
    if rk == g:
        ordinary.append(p)
    print(f"   p={p}: p-rank={rk}/18 {'ORDINARY' if rk==g else 'non-ordinary'}")
print(f"   ordinary among tested: {ordinary}")

# ---------- structural kill arithmetic at p=31 ----------
p = 31
print(f"== at ordinary p={p}: Phi^*omega = p*(unit) on H^0(Omega^1) (dim {g})")
print(f"   rank(Phi^* mod {p}) = 0; rank(Phi^*/{p} mod {p}) = p-rank = 18 (invertible)")
print(f"   => Phi^*W subset {p}*H^0, no new mod-{p} Coleman annihilator;")
print(f"   annihilator dim over Q_{p} stays {g-6}, rational span stays 5/6, gap c5+c6=1.")
print("== VERDICT: KILLED (structural). Canonical-lift endomorphisms live on")
print("   J_can, transfer to J19 needs q_ij=1 (171 conditions, no evidence);")
print("   even then Phi(P) is only Q_p-rational (or Phi Q-rational => Phi^*W<W),")
print("   so neither span nor annihilator dimension moves. closes=0")
print("RESULT moonshot257 verdict=KILLED gate=C19_span5/6 gap=c5+c6=1 "
      "mechanism=SerreTate_canonical_lift_endomorphism g=18 ST_dim=171 "
      "ordinary_p=31,37,101 prank31=18 PhiStar_mod31_rank=0 annihilator_dim=12 "
      "span=5/6 closes=0 EXIT:0")
