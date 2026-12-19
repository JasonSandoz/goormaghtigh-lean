#!/usr/bin/env python3
"""Wave13 pinch: p|N=3y+1 jet-loss sharpness data.

y = 36n+20 (branch B), N = 3y+1 = 108n+61, D = y-1.
gain_p = min(0, -1 + k/3), k = v_p(N);  loss = -sum gain_p log p;
coeff c(y) = loss / log N  (current bound c <= 2/3).
Admissible = every p|N has p % 3 == 1 (necessary for a solution:
p|N and norm eq mod p force (D/p)=1, D = -4/3 mod p, i.e. p = 1 mod 3).
Also Hensel-lift local solutions mod p^(k+3) to exhibit exact
v_p(a1), v_p(b1), v_p(z1-+1) for t in {7,13,19}.
"""
import math
from array import array
from collections import Counter

YMAX = 1_800_020
NMAX = 3 * YMAX + 1

# smallest prime factor sieve
spf = array('I', [0]) * (NMAX + 1)
for i in range(2, int(NMAX ** 0.5) + 1):
    if spf[i] == 0:
        step = i
        start = i * i
        for j in range(start, NMAX + 1, step):
            if spf[j] == 0:
                spf[j] = i

def factor(n):
    out = []
    while n > 1:
        p = spf[n] or n
        k = 0
        while n % p == 0:
            n //= p
            k += 1
        out.append((p, k))
    return out

def loss_coeff(fac, N):
    loss = sum(-min(0.0, -1 + k / 3) * math.log(p) for p, k in fac)
    return loss, loss / math.log(N)

def quantiles(vals):
    s = sorted(vals)
    n = len(s)
    return {q: s[min(n - 1, int(q * n))] for q in (0.01, 0.05, 0.25, 0.5, 0.75, 0.95, 0.99)}

rows = []
for y in range(20, YMAX + 1, 36):
    N = 3 * y + 1
    fac = factor(N)
    loss, c = loss_coeff(fac, N)
    adm = all(p % 3 == 1 for p, k in fac)
    sqf = all(k == 1 for p, k in fac)
    rows.append(dict(y=y, N=N, fac=fac, loss=loss, c=c, adm=adm, sqf=sqf,
                     saving=(2 / 3) * math.log(N) - loss))

for name, sub in [("all y=20 mod 36", rows),
                  ("admissible (all p|N: p=1 mod 3)", [r for r in rows if r['adm']]),
                  ("admissible, y>2000", [r for r in rows if r['adm'] and r['y'] > 2000])]:
    n = len(sub)
    cs = [r['c'] for r in sub]
    print(f"\n== {name}: n={n} ({n/len(rows):.4%} of class) ==")
    print(f"  squarefree N: {sum(r['sqf'] for r in sub)/n:.4%}   (theory 9/pi^2 = {9/math.pi**2:.4%})")
    print(f"  mean c = {sum(cs)/n:.6f}   mean saving (2/3 logN - loss) = "
          f"{sum(r['saving'] for r in sub)/n:.4f}   mean logN = {sum(math.log(r['N']) for r in sub)/n:.3f}")
    print(f"  c <= 1/2: {sum(c <= 0.5 for c in cs)/n:.4%}    c <= 1/3: {sum(c <= 1/3 for c in cs)/n:.4%}"
          f"    c = 2/3 exactly (squarefree): {sum(abs(c-2/3) < 1e-12 for c in cs)/n:.4%}")
    print("  c quantiles:", {q: round(v, 4) for q, v in quantiles(cs).items()})
    kc = Counter()
    for r in sub:
        for p, k in r['fac']:
            kc[min(k, 4)] += 1
    tot = sum(kc.values())
    print("  prime-factor incidences by k=v_p(N):",
          {k: f"{kc[k]} ({kc[k]/tot:.3%})" for k in sorted(kc)})
    pm = Counter(p % 3 for r in sub for p, k in r['fac'])
    print("  p mod 3 incidences:", dict(pm))

# theoretical expected saving: sum_{p>=5} log p * E[s(k)], P(k=j)=(1-1/p)p^-j,
# s(0)=s(1)=0, s(2)=1, s(k)=2k/3 (k>=3)
def primes_upto(m):
    sieve = bytearray(b'\x01') * (m + 1)
    sieve[0:2] = b'\x00\x00'
    for i in range(2, int(m ** 0.5) + 1):
        if sieve[i]:
            sieve[i*i::i] = b'\x00' * len(sieve[i*i::i])
    return [i for i in range(m + 1) if sieve[i]]

esave = 0.0
for p in primes_upto(1_000_000):
    if p < 5:
        continue
    e = sum((1 - 1/p) * p**-k * (1 if k == 2 else 2*k/3) for k in range(2, 30))
    esave += math.log(p) * e
print(f"\nE[saving] heuristic sum_p log p E[s(v_p)] (p>=5, trunc 1e6) = {esave:.4f}")
print("=> E[c] ~ 2/3 - E[saving]/log N -> 2/3; saving is O(1), not proportional to log N.")

# Legendre check: p|N => (D/p)=1 iff p=1 mod 3  (D = -4/3 mod p)
bad = 0
for r in rows[:5000]:
    for p, k in r['fac']:
        leg = pow(r['y'] - 1, (p - 1) // 2, p)
        leg = -1 if leg == p - 1 else leg
        if (leg == 1) != (p % 3 == 1):
            bad += 1
print(f"Legendre (D/p)=1 <=> p=1 mod 3 check on first 5000 y: mismatches = {bad}")

# ---- Hensel local solutions: exact valuations of a1,b1,z1-+1 ----
def sqrt_mod_prime(a, p):
    a %= p
    for r in range(p):
        if r * r % p == a:
            return r
    return None

def hensel_sqrt(a, p, r, prec):
    """lift r^2=a mod p to mod p^prec (p odd, p not | r)"""
    mod = p
    for _ in range(1, prec):
        # Newton: r' = r - (r^2-a)/(2r) mod p^(e+1)
        mod2 = mod * p
        inv = pow(2 * r, -1, mod2)
        r = (r - (r * r - a) * inv) % mod2
        mod = mod2
    return r, mod

def vp_mod(x, p, prec):
    x %= p ** prec
    if x == 0:
        return f">={prec}"
    k = 0
    while x % p == 0:
        x //= p
        k += 1
    return k

print("\n== Hensel local examples (delta^2=D, X^2 D = 4y^(2t)-N mod p^(k+3)) ==")
examples = []
# explicit smallest: y=20, N=61 prime
examples.append((20, 61, 1))
for r in rows:
    if r['adm'] and r['y'] > 2000 and len(examples) < 4:
        p, k = max(r['fac'], key=lambda pk: pk[0])
        if k == 1:
            examples.append((r['y'], p, k))
# one k=2 admissible example if present
for r in rows:
    if r['adm'] and any(k == 2 for p, k in r['fac']):
        p, k = [(p, k) for p, k in r['fac'] if k == 2][0]
        examples.append((r['y'], p, k))
        break

for (y, p, k) in examples:
    N, D = 3 * y + 1, y - 1
    assert N % p**k == 0 and N % p**(k+1) != 0
    prec = k + 3
    mod = p ** prec
    d0 = sqrt_mod_prime(D, p)
    assert d0 is not None, (y, p, "D non-residue: not admissible")
    delta, _ = hensel_sqrt(D, p, d0, prec)
    for t in (7, 13, 19):
        rhs = (4 * pow(y, 2 * t, mod) - N) % mod          # = X^2 D
        x2 = rhs * pow(D, -1, mod) % mod
        x0 = sqrt_mod_prime(x2 % p, p)
        assert x0 is not None
        X, _ = hensel_sqrt(x2, p, x0, prec)
        a = (X * delta + 2 * pow(y, t, mod)) % mod
        b = (X * delta - 2 * pow(y, t, mod)) % mod
        va, vb = vp_mod(a, p, prec), vp_mod(b, p, prec)
        # z=a/b in Q_p: v(z)=va-vb; v(z-1)=v(a-b)-vb, v(z+1)=v(a+b)-vb
        print(f"y={y} p={p} k={k} t={t}: v_p(a1)={va} v_p(b1)={vb} "
              f"v_p(a1-b1)={vp_mod(a-b,p,prec)} v_p(a1+b1)={vp_mod(a+b,p,prec)} "
              f"=> v_p(z1)={va-vb}, v_p(z1-1)={vp_mod(a-b,p,prec)-vb}, v_p(z1+1)={vp_mod(a+b,p,prec)-vb}")

# ---- pinch impact if LB were attainable (illustrative, adapter constants) ----
S, rad, const = 73639/100000, 34032/10000, 235/100
print("\n== illustrative t=19 log-y ceiling vs hypothetical N-loss coeff LB ==")
print("   (S-2/3)*19*L <= (LB + 1/2 + rad/37)*L + const   [D-loss 1/2 retained]")
for LB in (2/3, 1/2, 1/3, 0.0):
    diff = (S - 2/3) * 19 - (LB + 0.5 + rad / 37)
    print(f"   LB={LB:.3f}: margin/L = {diff:.4f}, Lmax = {const/diff:.2f}, ymax ~ {math.exp(const/diff):.3g}")
