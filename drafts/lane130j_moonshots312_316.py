#!/usr/bin/env python3
"""lane130j moonshots 312-316. Stdlib+numpy, exact, streamed/small.
Equation x^2+x+1=R_{2t}(y), y even; X^2=f_t(y)=1+4*sum_{i=1}^{2t-1} y^i.
Pre-registered gates:
312 covering sieve by forbidden primes p=2 mod3 | R38(y):
    KILL if CRT survivor density prod(1-d_p)>0 (exact check mod M).
313 2-adic disk pruning (solutions have y even): proportion of
    even y mod 2^k with f_t(y) a square mod 2^k. KILL if =1 all k
    (no residue-disk elimination). Mutation coeff 4->2 must drop.
    (First draft 313=p-rank, 314=Nagao replicated moonshot47/258
    exactly; novelty-grep caught it, replaced before reporting.)
314 Sato-Tate moments of a_p=Tr Frob_p, C19, p<=5000 good p:
    USp(36) predicts E[(a_p/sqrt p)^2]=1. KILL extra-endomorphism
    lead if var in [0.7,1.3]; LIVE only if var>>1. Control CM
    elliptic y^2=x^3+x.
315 bad primes of f19 (p|disc) p<=10000 via gcd(f,f') mod p:
    KILL small-bad-prime route if none beyond small known set.
316 ell=2 descent splitting: V={even wt in F2^37}/<1>, S37 action
    (transposition+37-cycle, cf 269 Gal=S37). KILL splitting if
    orbit-span of every weight-2 vector = V (dim36). Mutation:
    partition-preserving generator must give span<V.
"""
import math
import numpy as np

def primes_upto(n):
    s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if s[i]: s[i*i::i] = b"\x00" * len(s[i*i::i])
    return [i for i in range(n + 1) if s[i]]

# ---------- 312 ----------
def Rmod(y, t, p):
    return sum(pow(y, i, p) for i in range(2 * t)) % p

ps = [p for p in primes_upto(199) if p % 3 == 2]
dens = []
for p in ps:
    roots = sum(1 for y in range(p) if Rmod(y, 19, p) == 0)
    dens.append((p, roots))
surv = math.prod(1 - r / p for p, r in dens)
M = 5 * 11 * 17 * 23
sub = [(p, r) for p, r in dens if p in (5, 11, 17, 23)]
exact_surv = sum(1 for y in range(M)
                 if all(Rmod(y % p, 19, p) != 0 for p, _ in sub))
pred = M * math.prod(1 - r / p for p, r in sub)
even_surv = sum(1 for y in range(0, 2 * M, 2)
                if all(Rmod(y % p, 19, p) != 0 for p, _ in sub))
print(f"312 forbidden primes<=199: {dens}")
print(f"312 survivor_density={surv:.6f} exact_mod{M}={exact_surv} "
      f"pred={pred:.1f} even_survivors_mod{2*M}={even_surv} "
      f"verdict={'KILLED_CRT' if exact_surv == round(pred) and surv > 0 else 'CHECK'}")

# ---------- 313 ----------
for t in (12, 18, 19):
    for coeff in (4, 2):
        props = []
        for k in range(3, 15):
            mod = 1 << k
            squares = {(x * x) % mod for x in range(1, mod, 2)}
            ok = tot = 0
            for y in range(0, mod, 2):
                f = (1 + coeff * sum(pow(y, i, mod)
                     for i in range(1, 2 * t))) % mod
                tot += 1; ok += f in squares
            props.append(f"{ok}/{tot}")
        print(f"313 t={t} coeff={coeff} even-y square-mod-2^k k=3..14: {props}")

# ---------- 314 ----------
def a_p(t, p, coeff=4):
    y = np.arange(p, dtype=np.int64)
    acc = np.zeros(p, dtype=np.int64)
    for _ in range(2 * t - 1):
        acc = (acc * y + coeff) % p
    f = (acc * y + 1) % p
    qr = np.zeros(p, dtype=bool)
    qr[(np.arange(1, p, dtype=np.int64) ** 2) % p] = True
    leg = np.where(f == 0, 0, np.where(qr[f], 1, -1))
    return -int(leg.sum())

# independent brute check a_p small p
for p in (5, 7, 11):
    cnt = 1 + sum(1 for y in range(p) for x in range(p)
                  if (x * x - (1 + 4 * sum(pow(y, i, p)
                        for i in range(1, 38)))) % p == 0)
    print(f"314 brute #C19(F_{p})={cnt} a_p={p+1-cnt} fast={a_p(19,p)}")
vals = []
for p in primes_upto(5000):
    if p <= 3 or p in (433, 467): continue
    vals.append(a_p(19, p) / math.sqrt(p))
v = np.array(vals)
print(f"314 C19 n={len(v)} mean={v.mean():.3f} E[u^2]={(v**2).mean():.3f} "
      f"E[u^4]={(v**4).mean():.3f} max|u|={abs(v).max():.2f} (USp36 Diaconis-Shahshahani: 0,1,3)")
cm = []
for p in primes_upto(5000):
    if p <= 2: continue
    y = np.arange(p, dtype=np.int64); f = (y**3 + y) % p
    qr = np.zeros(p, dtype=bool)
    qr[(np.arange(1, p, dtype=np.int64) ** 2) % p] = True
    leg = np.where(f == 0, 0, np.where(qr[f], 1, -1))
    cm.append(-int(leg.sum()) / math.sqrt(p))
cm = np.array(cm)
print(f"314 control CM y^2=x^3+x n={len(cm)} mean={cm.mean():.3f} "
      f"E[u^2]={(cm**2).mean():.3f} (expect 1: half a_p=0, half semicircle)")

# ---------- 315 ----------
def poly_mod(a, p):
    a = [c % p for c in a]
    while len(a) > 1 and a[-1] == 0: a.pop()
    return a

def poly_gcd_deg(a, b, p):
    a, b = poly_mod(a, p), poly_mod(b, p)
    while not (len(b) == 1 and b[0] == 0):
        r = a[:]
        while len(r) >= len(b) and not (len(r) == 1 and r[0] == 0):
            coef = r[-1] * pow(b[-1], -1, p) % p
            sh = len(r) - len(b)
            for i in range(len(b)):
                r[sh + i] = (r[sh + i] - coef * b[i]) % p
            r = poly_mod(r, p)
        a, b = b, r
    return len(a) - 1

f19 = [1] + [4] * 37
df19 = [4 * i for i in range(1, 38)]
bad = [p for p in primes_upto(10000) if poly_gcd_deg(f19, df19, p) >= 1]
mut = [p for p in primes_upto(1000)
       if poly_gcd_deg([1] + [5] * 37, [5 * i for i in range(1, 38)], p) >= 1]
print(f"315 bad_primes_f19<=10000={bad} mutation_coeff5<=1000={mut}")

# ---------- 316 ----------
FULL = (1 << 37) - 1
def canon(v):  # quotient by all-ones: fix bit0=0 representative
    return v ^ FULL if v & 1 else v

def span_dim(vecs):
    basis = {}
    for v in vecs:
        v = canon(v)
        while v:
            hb = v.bit_length() - 1
            if hb in basis: v ^= basis[hb]
            else: basis[hb] = v; break
    return len(basis), basis

def orbit_span_dim(v, gens):
    _, basis = span_dim([v]); frontier = [canon(v)]; seen = {canon(v)}
    # closure: apply gens to basis vectors until span stable
    changed = True
    while changed:
        changed = False
        for b in list(basis.values()):
            for g in gens:
                w = canon(g(b))
                if w and w not in seen:
                    seen.add(w)
                    d0 = len(basis)
                    _, basis = span_dim(list(basis.values()) + [w])
                    if len(basis) > d0: changed = True
        if len(basis) == 36: break
    return len(basis)

def transp(v):
    b0, b1 = v & 1, (v >> 1) & 1
    return (v & ~3) | (b1) | (b0 << 1)

def cycle37(v):
    return ((v << 1) & FULL) | (v >> 36)

dims = [orbit_span_dim((1 << i) | (1 << j), [transp, cycle37])
        for i in range(37) for j in range(i + 1, 37)]
print(f"316 weight2_orbit_span_dims min={min(dims)} max={max(dims)} "
      f"count={len(dims)} dimV=36")
def cycle_lo(v):  # mutation: acts only on {0..17}, fixes 18..36
    lo = v & ((1 << 18) - 1)
    return (v & ~((1 << 18) - 1)) | (((lo << 1) & ((1 << 18) - 1)) | (lo >> 17))
print("316 mutation lo-only-action span of e0+e18 (expect 18):",
      orbit_span_dim((1 << 0) | (1 << 18), [transp, cycle_lo]))
print("RESULT lane130j 312-316 done closes=0 EXIT:0")
