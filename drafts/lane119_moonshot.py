#!/usr/bin/env python3
"""Moonshot 244 (lane119-9): Bilu-Tichy standard-pair test for
R_{2t}(y) = x^2 + x + 1, t = 17,18,19.

Exact (sympy over Q). For f = R_{2t} (deg d = 2t-1) compute:
  gcd(f,f'), gcd(f',f''), gcd(4f-3, f')          (separability / genus)
  Res_y(f', z - f) factorisation over Q           (critical values)
Then enumerate every Bilu-Tichy standard-pair kind/orientation
compatible with (deg f, deg g) = (d, 2), g = x^2+x+1, even allowing
the outer polynomial phi to have arbitrary degree (in the theorem
phi is linear, so this is strictly stronger), and check the
necessary critical-value condition each form imposes on f:

  kind1 f-side : f = phi o x^m o lam, deg phi | 2
                 => #distinct critical values <= deg phi <= 2
  kind1 g-side : deg phi=1,m=2,r=1 (deg phi=2 impossible, d odd)
                 f - B = a z p(z)^2, deg p = (d-1)/2
                 => critical value B has resultant multiplicity
                    >= deg p >= 16
  kind2 f-side : d = 2 deg phi, impossible (d odd)
  kind2 g-side : d = 2 + 2 deg p, impossible (d odd)
  kind3/4      : deg phi | gcd(d,2) = 1, f = +-Dickson_d up to affine
                 => #distinct critical values <= 2
  kind5        : degrees (6,4)*deg phi, never (d,2)

Observed: f' separable and all d-1 critical values distinct
(resultant irreducible? checked squarefree, degree d-1), so every
form is excluded. Hence (f,g) is not a standard pair: Bilu-Tichy
gives finiteness only, already known from genus t-1, with no
effective height bound. KILLED as a closure route.
"""
import sympy as sp
from math import gcd

y, z = sp.symbols("y z")


def crit_data(f):
    fp = sp.diff(f, y)
    assert sp.degree(sp.gcd(f, fp)) == 0, "f not separable"
    assert sp.degree(sp.gcd(fp, sp.diff(fp, y))) == 0, "f' not separable"
    assert sp.degree(sp.gcd(4 * f - 3, fp)) == 0, "4f-3 not separable"
    r = sp.Poly(sp.resultant(fp, z - f, y), z)
    assert r.degree() == sp.degree(f) - 1
    sq = r // sp.gcd(r, r.diff())
    distinct = sq.degree()
    # max multiplicity of a critical value
    cur, maxmult = r, 0
    while cur.degree() > 0:
        g = sp.gcd(cur, cur.diff())
        maxmult += 1
        cur = g
    fac = sp.factor_list(r.as_expr(), z)[1]
    return distinct, maxmult, [(sp.Poly(a, z).degree(), e) for a, e in fac]


def standard_pair_forms(d):
    """All (kind, orientation, params, necessary condition) with
    degrees (d,2); condition = ('critvals<=',k) / ('critmult>=',k)
    / ('impossible', reason). phi degree D allowed arbitrary >=1."""
    out = []
    # kind 1: (phi o x^m, phi o a x^r p^m), 0<=r<m, gcd(r,m)=1 or r=0
    for orient in ("f=x^m side", "f=a x^r p^m side"):
        for D in range(1, 40):
            for m in range(1, 40):
                for r in range(0, m):
                    if r and gcd(r, m) != 1:
                        continue
                    for dp in range(0, 40):
                        d1, d2 = D * m, D * (r + m * dp)
                        if orient == "f=x^m side" and (d1, d2) == (d, 2):
                            out.append((1, orient, (D, m, r, dp),
                                        ("critvals<=", D)))
                        if orient != "f=x^m side" and (d2, d1) == (d, 2):
                            if D == 1 and m == 2 and r == 1:
                                out.append((1, orient, (D, m, r, dp),
                                            ("critmult>=", dp)))
                            elif D == 2 and m == 1:
                                out.append((1, orient, (D, m, r, dp),
                                            ("impossible", "d odd")))
                            else:
                                out.append((1, orient, (D, m, r, dp),
                                            ("critmult>=", max(dp, 2))))
    # kind 2: (phi o x^2, phi o (a x^2+b) p^2)
    for orient in ("f=x^2 side", "f=(ax^2+b)p^2 side"):
        for D in range(1, 40):
            for dp in range(0, 40):
                d1, d2 = 2 * D, D * (2 + 2 * dp)
                if orient == "f=x^2 side" and (d1, d2) == (d, 2):
                    out.append((2, orient, (D, dp), ("critvals<=", D)))
                if orient != "f=x^2 side" and (d2, d1) == (d, 2):
                    out.append((2, orient, (D, dp), ("critmult>=", dp)))
    # kinds 3/4: (phi o D_m, phi o +-D_n), gcd(m,n)=1
    for kind in (3, 4):
        for orient in ("f=D_m side", "f=+-D_n side"):
            for D in range(1, 40):
                for m in range(1, 40):
                    for n in range(1, 40):
                        if gcd(m, n) != 1:
                            continue
                        d1, d2 = D * m, D * n
                        if orient == "f=D_m side" and (d1, d2) == (d, 2):
                            out.append((kind, orient, (D, m, n),
                                        ("critvals<=", D + 1)))
                        if orient != "f=D_m side" and (d2, d1) == (d, 2):
                            out.append((kind, orient, (D, m, n),
                                        ("critvals<=", D + 1)))
    # kind 5: degrees (6,4) * D
    for D in range(1, 40):
        if (6 * D, 4 * D) == (d, 2) or (4 * D, 6 * D) == (d, 2):
            out.append((5, "either", (D,), ("critvals<=", 3)))
    return out


for t in (17, 18, 19):
    f = sum(y**i for i in range(2 * t))          # R_{2t}, deg 2t-1
    d = sp.degree(f)
    assert d == 2 * t - 1
    distinct, maxmult, fac = crit_data(f)
    print(f"t={t} deg={d} genus={(d-1)//2} f,f',4f-3 separable "
          f"distinct_critical_values={distinct} max_crit_mult={maxmult} "
          f"resultant_factors(deg,mult)={fac}")
    assert distinct == d - 1 and maxmult == 1
    forms = standard_pair_forms(d)
    for kind, orient, params, (cond, k) in forms:
        if cond == "critvals<=":
            ok = distinct > k
        elif cond == "critmult>=":
            ok = maxmult < k
        else:
            ok = True
        print(f"  kind{kind} {orient} params={params} needs {cond}{k} "
              f"-> {'EXCLUDED' if ok else 'SURVIVES'}")
        assert ok, (t, kind, orient, params)
    print(f"  standard-pair forms compatible by degree: {len(forms)}, "
          f"all excluded")

print("RESULT moonshot244 bilu_tichy_standard_pair=none "
      "t=17,18,19 distinct_critvals=32,34,36 max_crit_mult=1 "
      "verdict=KILLED qualitative_finiteness_only "
      "delta_paid=0 closes=0")
print("EXIT:0")
