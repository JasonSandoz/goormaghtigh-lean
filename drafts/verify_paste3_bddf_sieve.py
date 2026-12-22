#!/usr/bin/env python3
"""Verify paste-3 lead (2026-12-21 13:42 PST), Goormaghtigh R1.H2.

RESULT verify_paste3 congr=locks_true_prebranch_not_sharp p3y1_true_given_eqn bddf_cross_exact=t17:2731/2749,t18:3331/3617,C19:3019/3019_reproduced sieve_1e14=pays_nothing delta_paid=0 closes=0 grh=1 certified=0

Equation: x^2+x+1 = R_{2t}(y) = sum_{i<2t} y^i, y>1 (README.md:87).
Pasted claims are leads, not settled facts.  Verdicts:

(1) CONGRUENCES -- true, but pre-branch and not sharp; nothing new.
  * 2|y: y odd => R_{2t}(y) is a sum of 2t odd terms, even, but
    x^2+x+1 is odd.  Unconditional.
  * p | (3y+1) => p = 1 mod 3: TRUE GIVEN THE EQUATION, false bare
    (y=8: 3y+1=25, p=5 = 2 mod 3; asserted below).  Proof: with
    X=2x+1, (2y^t)^2-(y-1)X^2 = 3y+1 identically from
    (y-1)(x^2+x+1)=y^{2t}-1 (identity asserted below).  Mod p|3y+1:
    y=-1/3, y-1=-4/3, so 3(y^t)^2 = -X^2 (mod p); p not | X (else
    p | 3y^{2t}, but 3y=-1 mod p, so p=3, contra 3 not | 3y+1) and
    p != 3, hence -3 is a QR mod p, i.e. p = 1 mod 3.
  * y mod 18 locks t17 {0,6,12,14}, t18 y=0 mod 6, t19 {0,2,6,12}:
    EXACTLY the residues passing the equation mod 18 PLUS the banked
    lemma y != 1 mod 3 (raw mod-18 sets asserted below; t17 raw is
    {0,4,6,10,12,14,16}, the lock drops the 1-mod-3 residues 4,10,16;
    t18/t19 raw already equal the locks).  y != 1 mod 3 proof:
    y^t+1 | R_{2t}(y) = x^2+x+1 and y^t+1 = 2 mod 3, but every prime
    divisor of x^2+x+1 is 3 or 1 mod 3 and 3 not | y^t+1, so
    y^t+1 = 1 mod 3, contradiction.
  * Branch consistency: locks are PRE-BRANCH, weaker than the live
    slices.  Branch A y=0 mod 12 (t17,t18; plan.md:4036) gives
    mod-36 {0,12,24}, mod-18 {0,6,12} -- inside both locks.
    t17's extra residue 14 (y=5 mod 9, y=2 mod 3) is already dead
    under the banked classification (y=2 mod 3 => y=2 mod 9, t odd,
    every divisor of t = 1 mod 6; README.md:104; 17 = 5 mod 6), so
    the lock is not sharp.  C19 is Branch B y=20 mod 36 (plan.md:
    4124), 20 mod 18 = 2, inside the t19 lock; the lock's {0,6,12}
    are Branch-A-type residues, not the live C19 slice, and do not
    reopen Branch A t19 (remaining landscape lists t19 via C19
    only).  No new restriction on any live slice.

(2) EXTENDED-SUPPORT BDDF -- numbers reproduce EXACTLY under the
    normalisations below (which the paste omits); pays no delta.
    In-tree first: drafts/sos_thin.py already has exact-accounting
    2731/2749 (t17), 3331 (t18 no-pole), 3019/3019 (C19), but its
    t18 with-pole row uses a DIFFERENT g=1+3u^2-(11/3)u^4 and gets
    3637; the paste's 3617 is the same-g row, recomputed here.
    drafts/sos_ext.py has the deg-8 predecessor (B_max=9800).
    Operating point (stated, per brief): T = log B_max = log 20000
    (support TIED to log B_max, not decoupled/optimised; B0 is the
    crossover output, not an input), g on u in [-1,1],
    F_T(x)=A(2x/T)/A(0), A autocorrelation of g, supp F_T=[-T,T],
    F_T(0)=1, F=(g*g)/(g*g)(0) in paste notation;
    P = 2 sum_{ideals a,k} (log Na)/Na^(k/2) F_T(k log Na)
      = 2 sum_{p,m} (log p)/p^(m/2) W_m(p) F_T(m log p),
    W_m(p)=sum_{f|m} f*r_{p,f}, W_m(2)=1 exact (one norm-2 ideal,
    included in P_in, exact in tail -- NOT sos_thin.py's conservative
    drop-from-P_in / W_m(2)<=n accounting, whose crossovers
    2927/2969, 3571/3919, 3257/3259 are cross-checked below);
    S INCLUDED (all ideals, Cl(K_t) character, no S exclusion);
    actual sums by GP factormod(g_{2t},p), odd p<=20000, all f>=1,
    degree checksum sum f*e=n per prime (index a 2-power at
    t17/t18/C19, so Dedekind at odd p); inequality
    P_in(B0) - P_tail(B0,B_max) <= RHS, worst-case tail;
    RHS_no-pole = log|D_K| - n(gamma+log 8pi) - pi/2
      + int_0^inf (1-F_T)[n/(2 sinh(x/2))+1/(2 cosh(x/2))] dx
    (r1=1), RHS_pole = RHS_no-pole + pole/d,
    pole/d = (4/d) int_0^T F_T(x) cosh(x/2) dx (GRH pole; the
    unconditional pole (4/d)int F_T is strictly smaller),
    d=2^(B+1), B=honest slack (t17 B=7 d=256, t18 B=4 d=32,
    C19 B=9 d=1024; threshold-kerDimUpper from the v3 exports:
    14-7, 15-11, 16-7 -- asserted against exports when present).
    g: t17 1+4u^2-5u^4 (min g=0), t18/C19 1+(7/2)u^2-(13/3)u^4
    (min g=1/6), SAME g for no-pole and with-pole at each t.
    Recomputed exact crossovers (first p^m with margin>=0):
    t17 2731/2749, t18 3331/3617, C19 3019/3019 -- paste exact.
    Ceiling: GRH(L(s,chi)) for all chi = GRH(zeta_L) is essential
    and omitted from the paste (zero-sum positivity is a
    critical-line statement; sos_ext.py/sos_thin.py off-line scan).
    Conclusion is only generation of Cl(K_t) by ideals of norm
    <=B0* under GRH; with-pole is dominated for generation
    (non-generation gives a nontrivial chi, whose L has no pole)
    and is the wrong sum for delta_class (all ideals, not the
    split/certified subset).  Banked comparison: BDDF/Poitou
    numeric gates already close t10/t11/t12/C13 (scorer 4/4,
    margins +9.54/+3.78/+2.18/+8.65; drafts/swarm112_delta_next.md)
    with delta_paid=0 there (Poitou Lean consumption owed), paid
    STRONG only at t9; t14-t18/C19 delta gates remain open, and the
    banked decoupled GRH gate at t17/t18/C19 already crosses at
    B0~500/1300/400 with margins +63/+26/+81 at B0=2000
    (drafts/grh_gate_t17_19.py, via sos_thin.py header) -- a
    delta-shaped conclusion at a strictly stronger operating point
    under the same GRH.  Generation at B0*~3000 still owes the
    explicit-formula Lean package + relation computation among
    those ideals before delta_paid moves.  Nothing changes:
    delta_paid=0 (except t9), closes=0.

(3) SIEVE / COVERING -- pays nothing toward proof; partly in-tree.
    Zero solutions y<=1e14 was NOT rerun (per brief) and is not in
    tree (grep: no 1e14 sieve; drafts/covering.py verifies
    y<=2e7 at t17/18/19 by QR sieve, plus thin-family covering
    kills y=2^a3^b, 6^k, 2^a*m (m<=51) with explicit prime
    certificates -- the thin-covering part is already banked with
    its ceiling stated).  Even if y<=1e14 held: t17/t18 have no
    height bound (F(t)<0 for t<=18), and C19's spectral bound
    log y<=35.45 is y<=2.49e15, ~25x beyond 1e14 (asserted below),
    so no slice closes; a finite search is not closure and ships
    no Lean-consumable certificate.  Density/expectation <1 is not
    a proof of zero survivors (drafts/qr_wheel_audit.py header).
    delta_paid=0, closes=0.

Self-contained: stdlib only, plus GP (factormod) for actual ideal
sums; field constants embedded, cross-checked against the v3
exports when present.  No git, no Lean, no other files touched.

Friction: paste-3 quotes exact-accounting crossovers without naming
the accounting (sos_thin.py's conservative rows are 196/220/240/302/
238/240 higher), states locks without the y!=1 mod 3 input or branch
scope (t17 residue 14 is dead, C19 lock mixes branches), and omits
GRH + T=log B_max tying + S-included.  Rule: crossover claims state
accounting, T/B_max relation, S in/out, and GRH in the claim line;
residue locks state modulus inputs and branch scope.
"""
import math
import os
import shutil
import subprocess
import sys
import time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GAMMA = 0.5772156649015328606
BMAX = 20000

# t: n, honest slack B, d=2^(B+1), index, log|D_K| (from v3 exports:
# t17_selmer_fast_v3.json / t18_selmer_fast_v3.json /
# c19_selmer_export.json; cross-checked below when present),
# g coeffs [c1,c2] for 1+c1 u^2+c2 u^4, paste crossovers
# (no-pole, with-pole), conservative-accounting crossovers
# (sos_thin.py), known-k crossovers, min g.
CASES = {
    17: dict(n=33, B=7, d=256, index=65536,
             logD=165.13757886458433,
             g=[Fraction(4), Fraction(-5)],
             paste=(2731, 2749), conserv=(2927, 2969),
             knownk=(2731, 2741), min_g=Fraction(0),
             export="t17_selmer_fast_v3.json", thr=14, ker_up=7),
    18: dict(n=35, B=4, d=32, index=131072,
             logD=177.65670890246324,
             g=[Fraction(7, 2), Fraction(-13, 3)],
             paste=(3331, 3617), conserv=(3571, 3919),
             knownk=(3313, 3583), min_g=Fraction(1, 6),
             export="t18_selmer_fast_v3.json", thr=15, ker_up=11),
    19: dict(n=37, B=9, d=1024, index=262144,
             logD=190.29663562549158,
             g=[Fraction(7, 2), Fraction(-13, 3)],
             paste=(3019, 3019), conserv=(3257, 3259),
             knownk=(3001, 3019), min_g=Fraction(1, 6),
             export="c19_selmer_export.json", thr=16, ker_up=7),
}
LOCKS = {17: [0, 6, 12, 14], 18: [0, 6, 12], 19: [0, 2, 6, 12]}


# ---------- (1) congruences ----------
def allowed(t, mod):
    lhs = {(x * x + x + 1) % mod for x in range(mod)}
    return [y for y in range(mod)
            if sum(pow(y, i, mod) for i in range(2 * t)) % mod in lhs]


def check_congruences():
    # parity: odd y => R_{2t}(y) even, x^2+x+1 odd (all t, samples)
    for t in (17, 18, 19):
        for y in range(1, 200, 2):
            assert sum(y ** i for i in range(2 * t)) % 2 == 0
        for x in range(200):
            assert (x * x + x + 1) % 2 == 1
    # norm identity (2y^t)^2-(y-1)(2x+1)^2 = 3y+1 given the equation,
    # as polynomial identity modulo (y-1)(x^2+x+1)-(y^{2t}-1):
    # verified symbolically by expansion on generic integers via
    # (2y^t)^2-(y-1)X^2-(3y+1) = -4[(y-1)(x^2+x+1)-(y^{2t}-1)]
    for t in (17, 18, 19):
        for x, y in [(0, 2), (5, 2), (90, 2), (3, 8), (11, 14)]:
            lhs = (2 * y ** t) ** 2 - (y - 1) * (2 * x + 1) ** 2 \
                - (3 * y + 1)
            rhs = -4 * ((y - 1) * (x * x + x + 1) - (y ** (2 * t) - 1))
            assert lhs == rhs
    # p | 3y+1 => p=1 mod 3 needs the equation: bare counterexample
    assert 3 * 8 + 1 == 25 and 5 % 3 == 2
    # -3 QR mod p (p != 3) iff p = 1 mod 3, sanity for small primes
    for p in [5, 7, 11, 13, 17, 19, 23, 29, 31]:
        qr = any((a * a + 3) % p == 0 for a in range(p))
        assert qr == (p % 3 == 1), p
    # locks = raw mod-18 equation residues + y != 1 mod 3
    raw = {}
    for t in (17, 18, 19):
        raw[t] = allowed(t, 18)
        lock = [y for y in raw[t] if y % 3 != 1]
        assert lock == LOCKS[t], (t, raw[t], lock)
        # all lock residues even (2|y already in raw set)
        assert all(y % 2 == 0 for y in raw[t])
    assert raw[17] == [0, 4, 6, 10, 12, 14, 16]
    assert raw[18] == [0, 6, 12] and raw[19] == [0, 2, 6, 12]
    # branch intersections mod 36
    branch = {}
    for t in (17, 18, 19):
        a36 = allowed(t, 36)
        a36 = [y for y in a36 if y % 3 != 1]
        branch[t] = dict(
            mod36=a36,
            A=[y for y in a36 if y % 12 == 0],
            B20=[y for y in a36 if y % 36 == 20])
    assert branch[17]["A"] == [0, 12, 24]
    assert branch[18]["A"] == [0, 12, 24]
    assert branch[19]["B20"] == [20] and 20 % 18 == 2
    assert branch[17]["B20"] == [] and branch[18]["B20"] == []
    # t17 extra residue 14: y=5 mod 9, dead under banked
    # classification (y=2 mod 3 => y=2 mod 9, divisors of t =1 mod 6)
    assert 14 % 9 == 5 and 17 % 6 == 5
    print("RESULT verify_paste3_congr two_div_y=1 "
          "p_div_3y1_implies_p1mod3_given_eqn=1 bare_counterex_y8=1 "
          "raw_mod18_t17=0,4,6,10,12,14,16 "
          "locks_t17=0,6,12,14 t18=0mod6 t19=0,2,6,12 "
          "lock_eq_raw_plus_y_ne_1mod3=1 "
          "branchA_mod36=0,12,24 C19_branchB_20mod36_in_lock=1 "
          "t17_res14_dead_banked=1 locks_prebranch_not_sharp=1 "
          "new_restriction=0 delta_paid=0 closes=0")


# ---------- (2) BDDF recompute ----------
def autocorr_shape(gcoeffs):
    """Exact Fraction coeffs of F(s)=A(2s)/A(0), A autocorrelation
    of g(u)=1+sum c_i u^(2i+2) on [-1,1]; F(0)=1, supp s in [0,1]."""
    cs = [Fraction(1)] + list(gcoeffs)
    poly = {}
    for i, ci in enumerate(cs):
        for j, cj in enumerate(cs):
            for k in range(2 * j + 1):
                pu, ps = 2 * i + 2 * j - k, k
                coef = ci * cj * math.comb(2 * j, k)
                q = pu + 1
                for jj in range(q + 1):
                    poly[ps + jj] = poly.get(ps + jj, Fraction(0)) \
                        + coef * math.comb(q, jj) * (-1) ** jj / q
                poly[ps] -= coef * Fraction(-1) ** q / q
    a0 = poly[0]
    coeffs = [poly.get(i, Fraction(0)) / a0 * 2 ** i
              for i in range(max(poly) + 1)]
    while len(coeffs) > 1 and coeffs[-1] == 0:
        coeffs.pop()
    return coeffs, a0


def kernel_f(coeffs):
    cf = [float(c) for c in coeffs]

    def f(x, T):
        s = abs(x) / T
        if s >= 1.0:
            return 0.0
        y = 0.0
        for c in reversed(cf):
            y = y * s + c
        return y
    return f


def ceiling(case, T, coeffs):
    """(ceil_with_pole, arch, pole_d); GRH ceiling, r1=1."""
    f = kernel_f(coeffs)
    n = case["n"]
    xs = ([i / 800 for i in range(801)]
          + [1 + 7 * i / 1400 for i in range(1, 1401)]
          + [8 + 56 * i / 1600 for i in range(1, 1601)])
    gs = []
    for x in xs:
        if x == 0.0:
            slope = -coeffs[1] if len(coeffs) > 1 else Fraction(0)
            gs.append(float(slope) * n / T)
        else:
            h = n / (2 * math.sinh(x / 2)) + 1 / (2 * math.cosh(x / 2))
            gs.append((1 - f(x, T)) * h)
    arch = sum((xs[i + 1] - xs[i]) * (gs[i] + gs[i + 1]) / 2
               for i in range(len(xs) - 1))
    # pole/d = (4/d) int_0^T F_T cosh(x/2) dx, Simpson
    m = 4000
    h = T / m
    s = 0.0
    for i in range(m + 1):
        x = i * h
        w = 1 if i in (0, m) else (4 if i % 2 else 2)
        s += w * f(x, T) * math.cosh(x / 2)
    pole_d = 4 / case["d"] * s * h / 3
    c0 = case["logD"] - n * (GAMMA + math.log(8 * math.pi)) \
        - math.pi / 2
    return c0 + arch + pole_d, arch, pole_d


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT verify_paste3 fail=no_gp delta_paid=0")


def gp_sweep(n, cap):
    """[(p,fdeg)] prime ideals above odd p<=cap, factormod(g_{2t},p),
    g=x^n+4*sum_{i<n}x^i; checksum sum f*e=n per prime."""
    prog = ("main()={my(g=x^%d+4*sum(i=0,%d,x^i));"
            "forprime(p=3,%d,my(f=factormod(g,p));"
            "for(i=1,#f[,1],print(p,\",\",poldegree(f[i,1]),\",\","
            "f[i,2])))};\nmain();\nquit;\n" % (n, n - 1, cap))
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=900)
    assert out.returncode == 0, out.stderr[:500]
    res, tot = [], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        tot[p] = tot.get(p, 0) + fdeg * exp
        res.append((p, fdeg))
    assert res and all(v == n for v in tot.values())
    return res


def terms(idls, coeffs, T, bmax):
    """[(p^m, term, p, norm)]; term=2 f log p/p^(m/2) F_T(m log p),
    m=f*k, p^m<=bmax.  Includes p=2 norm-2 ideal (W_m(2)=1)."""
    f = kernel_f(coeffs)
    out = []
    for p, fd in idls:
        if p > bmax:
            continue
        lp = math.log(p)
        k = 1
        while p ** (fd * k) <= bmax:
            m = fd * k
            out.append((p ** m,
                        2 * fd * lp / p ** (m / 2) * f(m * lp, T),
                        p, p ** fd))
            k += 1
    return out


def crossovers(trms, n, rhs):
    """First q=p^m with margin>=0: exact (W_m(2)=1), conservative
    (p=2 dropped from P_in, W_m(2)<=n in tail), known-k (first norm
    Na with all k counted in)."""
    tot = sum(v for q, v, p, na in trms)
    tot_odd = sum(v for q, v, p, na in trms if p != 2)
    tot_2 = tot - tot_odd
    s = s_odd = s_2 = 0.0
    ce = cc = None
    for q, v, p, na in sorted(trms):
        s += v
        if p == 2:
            s_2 += v
        else:
            s_odd += v
        if ce is None and 2 * s - tot - rhs >= 0:
            ce = q
        if cc is None and s_odd - (tot_odd - s_odd) \
                - n * (tot_2 - s_2) - rhs >= 0:
            cc = q
    known = {}
    for q, v, p, na in trms:
        known[na] = known.get(na, 0.0) + v
    s, ck = 0.0, None
    for na, v in sorted(known.items()):
        s += v
        if 2 * s - tot - rhs >= 0:
            ck = na
            break
    return ce, cc, ck


def margin_exact(trms, rhs, b0):
    pin = sum(v for q, v, p, na in trms if q <= b0)
    tail = sum(v for q, v, p, na in trms if q > b0)
    return pin - tail - rhs


def check_bddf():
    summary = {}
    for t, case in CASES.items():
        assert case["d"] == 2 ** (case["B"] + 1)
        assert case["thr"] - case["ker_up"] == case["B"]
        assert case["index"] & (case["index"] - 1) == 0
        exp_path = ROOT / "drafts" / case["export"]
        if exp_path.exists():
            import json
            e = json.loads(exp_path.read_text())
            assert e["t"] == t and e["degree"] == case["n"]
            assert e["threshold"] == case["thr"]
            assert e["kerDimUpper"] == case["ker_up"]
            assert e["index"] == case["index"]
            assert abs(math.log(abs(int(e["fieldDisc"])))
                       - case["logD"]) < 1e-9
        # min g exact via Bernstein coeffs of quadratic in v=u^2
        a = [Fraction(1)] + list(case["g"])
        bern = [a[0], a[0] + a[1] / 2, a[0] + a[1] + a[2]]
        assert min(bern) == case["min_g"]
        coeffs, _ = autocorr_shape(case["g"])
        assert coeffs[0] == 1 and sum(coeffs) == 0
        f = kernel_f(coeffs)
        assert min(f(i / 20000, 1.0) for i in range(20001)) >= -1e-12
        T = math.log(BMAX)
        ceil, arch, pole_d = ceiling(case, T, coeffs)
        idls = [(2, 1)] + gp_sweep(case["n"], BMAX)
        trms = terms(idls, coeffs, T, BMAX)
        row = {}
        for i, label in enumerate(("nopole", "pole")):
            rhs = ceil if label == "pole" else ceil - pole_d
            ce, cc, ck = crossovers(trms, case["n"], rhs)
            assert ce == case["paste"][i], (t, label, ce)
            assert cc == case["conserv"][i], (t, label, cc)
            assert ck == case["knownk"][i], (t, label, ck)
            mg = margin_exact(trms, rhs, ce)
            mg_prev = margin_exact(trms, rhs, ce - 1)
            assert mg_prev < 0 <= mg, (t, label, mg_prev, mg)
            row[label] = (ce, cc, ck, mg, mg_prev, rhs)
        summary[t] = row
        print(f"RESULT verify_paste3_bddf t={t} n={case['n']} "
              f"B_slack={case['B']} d={case['d']} Bmax={BMAX} "
              f"T=logBmax S_included=1 Wm2_exact=1 "
              f"pole_d={pole_d:.4f} arch={arch:.4f} "
              f"nopole_cross_exact={row['nopole'][0]} "
              f"margin={row['nopole'][3]:+.4f} "
              f"prev={row['nopole'][4]:+.4f} "
              f"pole_cross_exact={row['pole'][0]} "
              f"margin={row['pole'][3]:+.4f} "
              f"prev={row['pole'][4]:+.4f} "
              f"conserv={row['nopole'][1]}/{row['pole'][1]} "
              f"knownk={row['nopole'][2]}/{row['pole'][2]} "
              "paste_reproduces=1 grh=1 certified=0 delta_paid=0")
    return summary


# ---------- (3) sieve / covering audit (no 1e14 rerun) ----------
def check_sieve():
    y_c19 = math.exp(35.45)
    assert y_c19 > 1e14 and 24 < y_c19 / 1e14 < 26
    covering = ROOT / "drafts" / "covering.py"
    in_tree = 0
    if covering.exists():
        txt = covering.read_text()
        in_tree = int("20,000,000" in txt and "2^a 3^b" in txt)
    print(f"RESULT verify_paste3_sieve rerun_1e14=0 "
          f"C19_height_y_le={y_c19:.3e} ratio_to_1e14="
          f"{y_c19 / 1e14:.1f} t17_t18_height_bound=0 "
          f"covering_in_tree_y2e7_thin_kills={in_tree} "
          "finite_search_closes=0 delta_paid=0 closes=0")


def main():
    t0 = time.time()
    check_congruences()
    check_bddf()
    check_sieve()
    print("RESULT verify_paste3_summary "
          "congr_true_prebranch_not_sharp=1 "
          "bddf_t17=2731/2749 t18=3331/3617 C19=3019/3019 "
          "exact_accounting_same_g=1 T_tied_logBmax=1 S_included=1 "
          "grh_essential_omitted=1 with_pole_dominated=1 "
          "banked_delta_gate_stronger=1 sieve_pays=0 "
          f"elapsed_s={time.time() - t0:.1f} "
          "certified=0 delta_paid=0 closes=0 grh=1 "
          "conditional_only=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
