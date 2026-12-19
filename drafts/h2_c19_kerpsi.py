"""C19 ker(psi) GRH-removal probes (2026-12-19). No Lean, no bnfcertify.

Run: ~/workspace/tools/pari-venv/bin/python h2_c19_kerpsi.py
Candidate generation shells out to /usr/bin/python3 (numpy) for root-value
filtering only; every candidate is then verified exactly in PARI
(nfeltnorm + idealfactor), so numerics are proposals, not proof.

Probes:
 1. Gal(g) = S_37 via factorisation types mod p (transposition + transitive).
 2. Genus candidates d in Q* (ramified primes + sign): valuation parity.
 3. Cubic counterexample to any genus bound dim Cl[2] <= t-1:
    x^3+4x^2-4x+9, disc -6571 (t=1), Cl = [2,2], bnfcertify = 1.
 4. Explicit smooth relations among prime ideals of norm <= 10000 from
    small-norm elements h(z), h in Z[x] small coefficients; F2 rank of the
    relation matrix on the factor base (and sub-bases).  This is relation
    saturation by explicit elements only -- NOT bnfinit's lattice search.
 5. Bound arithmetic: Bach (GRH) vs Minkowski (unconditional) vs regulator
    lower bound (Friedman) for the analytic h/m route.
"""
import json, math, os, subprocess, sys, time
from fractions import Fraction

T0 = time.time()
def log(*a): print(f"[{time.time()-T0:.1f}s]", *a, flush=True)

CAND_CODE = r'''
import itertools, json, math
import numpy as np
roots = np.roots([1] + [4]*37)
def lognorms(lst):
    C = np.array(lst, dtype=float)
    powers = np.vander(roots, N=C.shape[1], increasing=True)
    vals = C @ powers.T
    return np.sum(np.log(np.abs(vals) + 1e-300), axis=1)
pool = {}
def add(lst, tag):
    ln = lognorms(lst)
    kept = 0
    for i, tup in enumerate(lst):
        if ln[i] < 30:
            t = tuple(int(v) for v in tup)
            while len(t) > 1 and t[-1] == 0: t = t[:-1]
            if t not in pool or ln[i] < pool[t][0]:
                pool[t] = (float(ln[i]), tag); kept += 1
    print(tag, len(lst), "kept(lognorm<30)", kept)
for coeffs, deg, tag in [([-1,0,1], 12, "ternary12"),
                         ([-2,-1,0,1,2], 8, "quinary8"),
                         ([-3,-2,-1,0,1,2,3], 6, "septenary6")]:
    lst = []
    for tup in itertools.product(coeffs, repeat=deg+1):
        if all(v == 0 for v in tup): continue
        hi = max(i for i, v in enumerate(tup) if v)
        if tup[hi] < 0: continue
        g = 0
        for v in tup: g = math.gcd(g, v)
        if g > 1: continue
        lst.append(tup)
    add(lst, tag)
out = sorted((v[0], list(k), v[1]) for k, v in pool.items())
print("pool", len(out))
json.dump(out, open("/tmp/c19_kerpsi_pool.json", "w"))
'''

def rank_f2_bitsets(rows):
    basis = {}
    rk = 0
    for r in rows:
        x = r
        while x:
            piv = x.bit_length() - 1
            if piv in basis: x ^= basis[piv]
            else:
                basis[piv] = x; rk += 1; break
    return rk

def main():
    from cypari2 import Pari
    p = Pari(); p.allocatemem(1_000_000_000)
    log("PARI", p("version()"))
    p("g=x^37+4*sum(i=0,36,x^i)")
    assert str(p("polisirreducible(g)")) == "1"
    log("g irreducible, polsturm r1 =", p("polsturm(g)"))
    t = time.time(); p("nf=nfinit(g)"); log("nfinit s", round(time.time()-t, 2))
    disc = int(str(p("nf.disc"))); ld = math.log(abs(disc))
    log("disc factor =", p("factor(nf.disc)"))
    log("log|disc| =", ld)

    # 1. Galois group types
    def degs_mod(q):
        s = str(p(f"apply(f->poldegree(f),factormod(g,{q})[,1])"))
        return sorted(int(x) for x in s.strip('[]~').split(',') if x.strip())
    for q in (59, 89, 457):
        log(f"factor degrees mod {q}:", degs_mod(q))
    # mod 89 type [2,35]: Frobenius^35 is a transposition; g irreducible =>
    # Gal transitive; transitive subgroup of S_37 containing a transposition
    # is S_37 (conjugate transpositions = edges of a connected graph).

    # 2. Ramified primes, splitting, genus parity
    ram = [2, 433, 467, 22259, 393611657377,
           362510470041896853815854444840444253302767198698173]
    for q in ram[:-1]:
        ef = p(f"apply(pr->[pr[3],pr[4]], idealprimedec(nf,{q}))")
        log(f"ramified {q}: (e,f) list {ef}")
    log("ramified huge prime: (e,f) from h2_c19_selmer.md:",
        "[(1,1),(2,1),(1,2),(1,4),(1,28)] (not recomputed)")
    # genus d: v_P(d) parity. Odd ramified q has e=1 primes => v=1 odd there;
    # v_{P2}(2)=37 odd. So only d a square has even valuation everywhere,
    # and N(d)=d^37 square iff d square. Genus subgroup trivial.
    log("genus: every ramified prime has an e-odd prime above it",
        "(odd q: e=1 primes; 2: e=37) => no nontrivial genus class")

    # 3. Cubic counterexample, certified
    p("h=x^3+4*x^2-4*x+9")
    log("cubic h disc =", p("nfdisc(h)"), p("factor(nfdisc(h))"),
        "clgp =", p("bnfinit(h).clgp"),
        "bnfcertify =", p("bnfcertify(bnfinit(h))"))

    # 4. Explicit smooth relations, factor base norm <= B
    B = 10000
    log("candidate generation via /usr/bin/python3 + numpy (proposals only)")
    r = subprocess.run(["/usr/bin/python3", "-c", CAND_CODE],
                       capture_output=True, text=True)
    print(r.stdout, r.stderr, flush=True)
    assert r.returncode == 0
    pool = json.load(open("/tmp/c19_kerpsi_pool.json"))
    log("pool size", len(pool))

    # factor base: prime ideals norm <= B, key (p, gen-string)
    p("""compactF(expr)=my(F=idealfactor(nf,expr));
         vector(matsize(F)[1],i,[F[i,1][1],F[i,1][4],F[i,2],Str(F[i,1][2])])""")
    fb = {}   # key -> (index, norm)
    t = time.time()
    primes = []
    sieve = [True]*(B+1)
    for i in range(2, B+1):
        if sieve[i]:
            primes.append(i)
            for j in range(i*i, B+1, i): sieve[j] = False
    for q in primes:
        p(f"L=idealprimedec(nf,{q})")
        n = int(str(p("#L")))
        for i in range(1, n+1):
            f = int(str(p(f"L[{i}][4]")))
            if q**f <= B:
                gen = str(p(f"Str(L[{i}][2])")).strip('"')
                fb[(q, gen)] = (len(fb), q**f)
    log(f"factor base norm<={B}: {len(fb)} prime ideals",
        f"({time.time()-t:.1f}s)")
    for sub in (100, 500, 1000, 5000, 10000):
        log(f"  sub-base norm<={sub}:",
            sum(1 for _, nrm in fb.values() if nrm <= sub))

    # exact norms, smoothness, relations
    def poly_expr(coeffs):
        terms = [f"({c})*x^{i}" for i, c in enumerate(coeffs) if c]
        return "+".join(terms) if terms else "0"
    rows = []          # (bitset over fb, max norm in support)
    smooth = 0; checked = 0
    for ln, coeffs, tag in pool:
        expr = poly_expr(coeffs)
        nrm = int(str(p(f"nfeltnorm(nf,{expr})")))
        checked += 1
        if nrm == 0: continue
        m = abs(nrm)
        for q in primes:
            if q*q > m: break
            while m % q == 0: m //= q
        if m != 1: continue          # not B-smooth rational norm
        p(f"FF=compactF({expr})")
        bits = 0; maxn = 0; ok = True
        nf_ = int(str(p("#FF")))
        for i in range(1, nf_+1):
            q = int(str(p(f"FF[{i}][1]")))
            f = int(str(p(f"FF[{i}][2]")))
            e = int(str(p(f"FF[{i}][3]")))
            gen = str(p(f"FF[{i}][4]")).strip('"')
            if q**f > B or (q, gen) not in fb:
                ok = False; break
            maxn = max(maxn, q**f)
            if e % 2:
                bits |= 1 << fb[(q, gen)][0]
        if not ok: continue
        smooth += 1
        rows.append((bits, maxn))
    log(f"candidates exact-checked {checked}, B-smooth relations {smooth}")
    for sub in (100, 500, 1000, 5000, 10000):
        subrows = [b for b, maxn in rows if maxn <= sub]
        # restrict columns to sub-base: rows already supported inside it
        ncols = sum(1 for _, nrm in fb.values() if nrm <= sub)
        rk = rank_f2_bitsets(subrows)
        log(f"  relations supported norm<={sub}: {len(subrows)},",
            f"F2 rank {rk}, sub-base size {ncols}, nullity {ncols-rk}")

    # 5. Bound arithmetic
    bach = 12*ld**2
    grenie = 4.01*ld**2
    mink = (4/math.pi)**18 * math.factorial(37)/37**37 * math.sqrt(abs(disc))
    log(f"Bach GRH bound 12 log^2|disc| = {bach:.0f}")
    log(f"Grenie-Molteni GRH bound 4.01 log^2|disc| = {grenie:.0f}")
    log(f"Minkowski bound = {mink:.3e}")
    log(f"Minkowski/Bach ratio = {mink/bach:.3e}")
    # analytic h/m route: H=<fu> index m odd (2-saturation), R_H from json
    R_H = 7.529646432418545e26
    friedman = 2*0.0031*math.exp(0.241*37+0.497*1)   # R_K >= this (w=2)
    log(f"Friedman regulator lower bound R_K >= {friedman:.1f}")
    log(f"unit index m = R_H/R_K <= {R_H/friedman:.3e} (and m odd)")
    log(f"log root discriminant = {ld/37:.3f}, root disc = {math.exp(ld/37):.1f}")

    # 6. Odd ell-saturation of the unit subgroup H=<fu1..fu18>:
    # rank 18 symbol matrix => ell does not divide index m=[O_K^*:H].
    import json as _json
    data = _json.load(open(os.path.expanduser(
        "~/workspace/goormaghtigh-lean/drafts/pari_prime_fields_t19.json")))
    p("FU=" + data["fundamental_units"])
    assert int(str(p("#FU"))) == 18
    for j in range(1, 19):
        assert int(str(p(f"nfeltnorm(nf,FU[{j}])"))) in (1, -1)
        assert str(p(f"denominator(nfalgtobasis(nf,FU[{j}]))")) == "1"
    log("fu1..fu18 verified units (integral, norm +-1)")
    def rank_mod(rows, ell):
        mat = [r[:] for r in rows]; rk = 0
        for c in range(18):
            piv = next((i for i in range(rk, len(mat)) if mat[i][c] % ell), None)
            if piv is None: continue
            mat[rk], mat[piv] = mat[piv], mat[rk]
            inv = pow(mat[rk][c], -1, ell)
            mat[rk] = [(v*inv) % ell for v in mat[rk]]
            for i in range(len(mat)):
                if i != rk and mat[i][c] % ell:
                    f = mat[i][c]
                    mat[i] = [(a-f*b) % ell for a, b in zip(mat[i], mat[rk])]
            rk += 1
        return rk
    ells = [3,5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97,101]
    for ell in ells:
        rows = []; used = []; prime = 3
        while rank_mod(rows, ell) < 18 and prime < 20000:
            p(f"dec=idealprimedec(nf,{prime})"); n = int(str(p("#dec")))
            for i in range(1, n+1):
                f = int(str(p(f"dec[{i}].f"))); q = prime**f
                if (q-1) % ell: continue
                p(f"pr=dec[{i}]; mp=nfmodprinit(nf,pr)")
                for j in range(1, 19):
                    p(f"v{j}=(nfmodpr(nf,FU[{j}],mp))^(({q}-1)/{ell})")
                ref = next((j for j in range(1, 19)
                            if str(p(f"v{j}==1")) != "1"), None)
                if ref is None: continue
                row = []
                for j in range(1, 19):
                    kfound = next(k for k in range(ell)
                                  if str(p(f"v{j}==v{ref}^{k}")) == "1")
                    row.append(kfound)
                if rank_mod(rows+[row], ell) > rank_mod(rows, ell):
                    rows.append(row); used.append((prime, i, f))
                    if rank_mod(rows, ell) >= 18: break
            prime = int(str(p(f"nextprime({prime}+1)")))
        log(f"ell={ell}: symbol rank {rank_mod(rows, ell)}/18,",
            f"max prime used {max(u[0] for u in used)}")
        assert rank_mod(rows, ell) == 18
    log("CERTIFIED: index m=[O_K^*:H] odd (2-saturation, prior draft)",
        "and not divisible by any prime ell<=101; m=1 or m>=103")
    log("done", round(time.time()-T0, 1), "s")

if __name__ == "__main__":
    main()
