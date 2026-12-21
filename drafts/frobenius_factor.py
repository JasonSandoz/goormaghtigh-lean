#!/usr/bin/env python3
"""Frobenius L_p(T) factorisation test for C_t: X^2 = 4*R_{2t}(y)-3, t=17,18,19.

Moonshot 15 (drafts/theories/t15.md): if J_t = Jac(C_t) were isogenous over Q
to a product A x B (nontrivial), L_p(T) would be reducible over Z at every
good prime p. One irreducible L_p kills Q-split-Jacobian permanently.
(Caveat: splitting only over an extension, with Frobenius permuting factors,
is not ruled out by a single irreducible L_p.)

Method: Sage HyperellipticCurve.zeta_function() over GF(p) (Kedlaya-type /
counting internally), numerator = L_p(T). Independent checks in pure Python:
  * brute-force #C(F_p) matches p+1+coeff of T (a1 = -sum alpha_i)
  * functional equation L(T) = p^g T^{2g} L(1/(pT)) coefficientwise
  * Weil bound |a_k| <= binom(2g,k) p^{k/2} (checked squared, integers)
  * good reduction asserted via disc(f) mod p != 0 (Sage) before scoring
Self-test: genus-1 curve X^2 = y^3 - y over F_5, known #C(F_5)=8, L=1+2T+5T^2
(reducible? no: disc 4-20<0, irreducible over Z -- factor degrees [2] expected);
plus a split-Jacobian positive control: genus-2 X^2=(y^2-1)(y^2-4)(y^2-9)
over F_7 has extra involution, L_p must be reducible (degrees sum to 4, >1 factor
or a squared factor) -- if Sage returns irreducible there, harness is broken.

Run: python3 drafts/frobenius_factor.py   (needs sage on PATH or ~/miniforge3)
No git / heavy dispatch. RESULT line at end.
"""
import json, math, os, subprocess, sys, tempfile

SAGE_CODE = r'''
import json, sys
out = []
def zeta_num(f, p):
    C = HyperellipticCurve(f)
    z = C.zeta_function()
    num = z.numerator()
    coeffs = [int(c) for c in num.list()]
    fac = num.factor()
    degs = sorted([int(g.degree()) for g, e in fac for _ in range(int(e))])
    return C.genus(), coeffs, degs

# self-tests
R.<y> = PolynomialRing(GF(5))
g, coeffs, degs = zeta_num(y^3 - y, 5)
out.append({"kind":"selftest_ell", "genus":int(g), "coeffs":coeffs, "factor_degrees":degs})
R7.<y> = PolynomialRing(GF(7))
g, coeffs, degs = zeta_num((y^2-1)*(y^2-4)*(y^2-9), 7)
out.append({"kind":"selftest_split", "genus":int(g), "coeffs":coeffs, "factor_degrees":degs})

for t in [17, 18, 19]:
    for p in [3, 5, 7, 11]:
        R.<y> = PolynomialRing(GF(p))
        f = 4*sum(y^i for i in range(2*t)) - 3
        disc_ok = bool(f.discriminant() != 0)
        if not disc_ok:
            out.append({"kind":"curve","t":int(t),"p":int(p),"good":False})
            continue
        g, coeffs, degs = zeta_num(f, p)
        out.append({"kind":"curve","t":int(t),"p":int(p),"good":True,"genus":int(g),
                    "coeffs":coeffs,"factor_degrees":degs})
print("JSON:" + json.dumps(out))
'''


def find_sage():
    for cand in ["sage", os.path.expanduser("~/miniforge3/envs/sage/bin/sage")]:
        try:
            r = subprocess.run([cand, "--version"], capture_output=True, text=True, timeout=60,
                               env={**os.environ, "PATH": os.path.expanduser("~/miniforge3/envs/sage/bin") + ":" + os.environ["PATH"]})
            if r.returncode == 0:
                return cand
        except Exception:
            pass
    raise SystemExit("sage not found")


def brute_count(t, p):
    # #C(F_p): sum_y (1 + legendre(f(y))) + 1 point at infinity (odd degree)
    n = 1
    for y in range(p):
        fy = (4 * sum(pow(y, i, p) for i in range(2 * t)) - 3) % p
        if fy == 0:
            n += 1
        elif pow(fy, (p - 1) // 2, p) == 1:
            n += 2
    return n


def brute_count_p2(t, p):
    # #C(F_{p^2}) by brute force over GF(p^2)=F_p[x]/(irred quad), p<=11.
    # find irreducible x^2+ax+b over F_p
    for a in range(p):
        for b in range(p):
            if all((x * x + a * x + b) % p != 0 for x in range(p)):
                A, B = a, b
                break
        else:
            continue
        break
    def mul(u, v):
        # (u0+u1 x)(v0+v1 x), x^2 = -A x - B
        return ((u[0] * v[0] - u[1] * v[1] * B) % p,
                (u[0] * v[1] + u[1] * v[0] - u[1] * v[1] * A) % p)
    def pw(u, e):
        r = (1, 0)
        while e:
            if e & 1: r = mul(r, u)
            u = mul(u, u); e >>= 1
        return r
    n = 1  # infinity
    for y0 in range(p):
        for y1 in range(p):
            y = (y0, y1)
            s, term = (0, 0), (1, 0)
            for _ in range(2 * t):
                s = ((s[0] + term[0]) % p, (s[1] + term[1]) % p)
                term = mul(term, y)
            fy = ((4 * s[0] - 3) % p, (4 * s[1]) % p)
            if fy == (0, 0):
                n += 1
            elif pw(fy, (p * p - 1) // 2) == (1, 0):
                n += 2
    return n


def check_row(row):
    t, p, g, c = row["t"], row["p"], row["genus"], row["coeffs"]
    assert g == t - 1, (t, g)
    assert len(c) == 2 * g + 1 and c[0] == 1, (t, p, len(c))
    # point count: #C(F_p) = p + 1 + c[1]  since c[1] = -sum alpha_i
    bc = brute_count(t, p)
    assert bc == p + 1 + c[1], (t, p, bc, c[1])
    # #C(F_{p^2}) = p^2+1-(c1^2-2 c2) by Newton identities, brute-forced
    bc2 = brute_count_p2(t, p)
    assert bc2 == p * p + 1 - (c[1] ** 2 - 2 * c[2]), (t, p, bc2, c[1], c[2])
    # functional equation: c[2g-k] = p^(g-k) c[k]
    for k in range(2 * g + 1):
        if k <= g:
            assert c[2 * g - k] == p ** (g - k) * c[k], (t, p, k)
    # Weil bounds squared
    for k in range(2 * g + 1):
        assert c[k] ** 2 <= math.comb(2 * g, k) ** 2 * p ** k, (t, p, k, c[k])
    assert sum(row["factor_degrees"]) == 2 * g
    return bc


def main():
    sage = find_sage()
    env = {**os.environ, "PATH": os.path.expanduser("~/miniforge3/envs/sage/bin") + ":" + os.environ["PATH"]}
    with tempfile.NamedTemporaryFile("w", suffix=".sage", delete=False) as fh:
        fh.write(SAGE_CODE)
        path = fh.name
    r = subprocess.run([sage, path], capture_output=True, text=True, timeout=600, env=env)
    if r.returncode != 0:
        print(r.stdout[-2000:]); print(r.stderr[-2000:]); raise SystemExit("sage failed")
    rows = json.loads([ln[5:] for ln in r.stdout.splitlines() if ln.startswith("JSON:")][0])

    # self-tests
    ell = next(x for x in rows if x["kind"] == "selftest_ell")
    assert ell["coeffs"] == [1, 2, 5] and ell["factor_degrees"] == [2], ell
    split = next(x for x in rows if x["kind"] == "selftest_split")
    assert split["genus"] == 2 and len(split["factor_degrees"]) > 1, split
    print(f"self_test=1 ell_coeffs={ell['coeffs']} split_factor_degrees={split['factor_degrees']}")

    irreducible_at = {}
    for row in rows:
        if row["kind"] != "curve":
            continue
        t, p = row["t"], row["p"]
        if not row["good"]:
            print(f"t={t} p={p} BAD_REDUCTION skipped")
            continue
        bc = check_row(row)
        degs = row["factor_degrees"]
        irr = degs == [2 * row["genus"]]
        if irr:
            irreducible_at.setdefault(t, []).append(p)
        print(f"t={t} p={p} genus={row['genus']} count_Fp={bc} a1={row['coeffs'][1]} "
              f"factor_degrees={degs} irreducible={int(irr)}")
    killed = sorted(irreducible_at)
    print("RESULT frobenius_factor " +
          " ".join(f"t{t}_irreducible_p={','.join(map(str, irreducible_at.get(t, []))) or 'none'}"
                   for t in (17, 18, 19)) +
          f" q_split_jacobian_killed={','.join(map(str, killed)) or 'none'}"
          " closes=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
