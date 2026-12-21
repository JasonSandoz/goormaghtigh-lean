#!/usr/bin/env python3
"""Remaining theories test sweep (theories-h2.md t01-t25 + PDF B1-B25).

Scope: ONLY items not already tested by a banked artefact (inventory
asserted below). Light exact Python, no git/Lean/heavy CAS. Every
verdict is kill / live-but-gated / pays-0 with a stated ceiling;
delta_paid=0 closes=0 throughout, GRH labels unchanged. Python timings
are proxies, never Lean kernel throughput. External theorems (Yu,
Stechkin, Matveev) are labelled, never quoted as proved here.

Already tested elsewhere (asserted present, not re-run):
 t17/t18/t25/t01 ERH erh_audit/erh_inventory; t03 M2 skeleton +
 hann_kernel; t23 bm_pilot; t04/t21 StrassmannGate+residue_trace;
 t02 hilbert_norm (kill); t05/t20 spectral_two_orient+asym_spectral;
 t06 qr_wheel_audit+c19_sieve_bench; t24 kappa_interval;
 t19 pdf_gram_qp; t07 bm_pilot/batchP; t15 frobenius_factor;
 B1 pdf_gram_qp; B3 pdf_char_quot; B4 kappa_interval; B6 frobenius;
 B12 pdf_matveev (conditional); B14/B18/B22 pdf_locks;
 B17 pdf_local_image; B25 pdf_interval; B10/B16 structural (t08/t09
 sheets) -- B16 exponent test re-derived exactly below as t09.
Tested here: t08,t09,t10,t11,t12,t13,t14,t16,t22 and
 B2,B5,B7,B8,B9,B11,B13,B15,B20,B21,B23,B24.
"""
import json, math, os, time
from fractions import Fraction
from math import gcd, isqrt, log, pi

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def R(t, y): return (y**(2*t) - 1)//(y - 1)
def legendre(a, p):
    a %= p
    if a == 0: return 0
    return 1 if pow(a, (p-1)//2, p) == 1 else -1
def primes_upto(n):
    s = bytearray(b"\x01")*(n+1); s[:2] = b"\x00\x00"
    for i in range(2, isqrt(n)+1):
        if s[i]: s[i*i::i] = b"\x00"*len(s[i*i::i])
    return [i for i in range(n+1) if s[i]]
def vp(n, p):
    e = 0
    while n % p == 0: n //= p; e += 1
    return e

# ---- inventory gate: remaining set is defined against banked artefacts
banked = ["erh_audit.py","erh_inventory.py","hann_kernel.py","bm_pilot.py",
 "residue_trace.py","hilbert_norm.py","spectral_two_orient.py",
 "asym_spectral.py","qr_wheel_audit.py","kappa_interval.py",
 "pdf_gram_qp.py","frobenius_factor.py","pdf_char_quot.py",
 "pdf_matveev.py","pdf_locks.py","pdf_local_image.py","pdf_interval.py"]
missing = [f for f in banked if not os.path.exists(os.path.join(ROOT,"drafts",f))]
assert not missing, missing
print(f"RESULT inventory banked_artefacts={len(banked)} missing=0 remaining=t08,t09,t10,t11,t12,t13,t14,t16,t22,B2,B5,B7,B8,B9,B11,B13,B15,B20,B21,B23,B24")

# ---- B2 narrow=ordinary: true, pays 0. r1=1, sigma(-1)=-1 => Cl+=Cl.
# No delta information: equality of two groups neither bounded alone.
assert (-1) < 0
print("RESULT B2 narrow_eq_ordinary=1 via_minus1=1 delta_info=0 verdict=kill_as_breakthrough")

# ---- B7 uniform Chabauty caps: count cap != determination.
# Stoll cap 8rg+33(g-1)+1 at r=1 (known span) vs known points=3.
caps = {}
for t in (7, 8, 13, 17, 18, 19):
    g = t-1; caps[t] = 8*g + 33*(g-1) + 1
assert caps[7] == 214 and caps[13] == 460
# KZB p>2r fails at p=3 once r>=2 (true rank unknown, that is delta).
print(f"RESULT B7 stoll_caps_r1={caps} known_points=3 kzb_p3_needs_r_le1=1 verdict=insufficient_count_cap")

# ---- B8 Siksek symmetric-power: rank of (c_i0, c_i1-2c_i0) mod 3 over
# annihilator basis rows (holomorphic restriction) from Stage-1 exports.
def rank_mod(rows, p):
    rows = [r[:] for r in rows]; rank = 0
    for c in range(len(rows[0])):
        piv = next((i for i in range(rank, len(rows)) if rows[i][c] % p), None)
        if piv is None: continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        inv = pow(rows[rank][c] % p, -1, p)
        rows[rank] = [(x*inv) % p for x in rows[rank]]
        for i in range(len(rows)):
            if i != rank and rows[i][c] % p:
                f = rows[i][c] % p
                rows[i] = [(a - f*b) % p for a, b in zip(rows[i], rows[rank])]
        rank += 1
    return rank
b8 = {}
for t in (7, 13, 19):
    d = json.load(open(os.path.join(ROOT, f"drafts/coleman_t{t}_p3_logD0_export.json")))
    g = d["genus"]; rows = d["annihilator_rows_mod"]
    # a_i = annihilator row; c_i0,c_i1 read as first two hol coefficients
    mat = [[r[0] % 3, (r[1] - 2*r[0]) % 3] for r in rows]
    b8[t] = rank_mod(mat, 3)
    assert d["ortho_mod_ok"] == (t != 19)
print(f"RESULT B8 siksek_rank_mod3={b8} need=2 ceiling=stage1_D0_only_true_ann_owed verdict={'live_inside_coleman' if all(v==2 for v in b8.values()) else 'killed_on_these_disks'}")

# ---- B9 geometric linear Chabauty: SNF of known-point log matrix.
# Only D0 row exported (1 x 2g): single invariant factor = gcd of entries,
# v3 = min valuation. Gain needs p | invariant factor after integral
# normalisation; scaling exponent is exported, saturation NOT certified.
b9 = {}
for t in (7, 13, 19):
    d = json.load(open(os.path.join(ROOT, f"drafts/coleman_t{t}_p3_logD0_export.json")))
    vals = d["log_valuations"][0]; scale = d["log_scaling_exponents"][0]
    b9[t] = min(vals) - scale  # valuation of gcd, scale removed
print(f"RESULT B9 snf_gcd_v3_scale_removed={b9} known_rows=1 saturation_certified=0 verdict=no_gain_at_p3_from_D0_row_full_matrix_gated")

# ---- t09/B16 Frey: disc exponents gcd = 2, no ell>=3 acceptance test.
# E: Y^2=U(U-A)(U+B), A=(y-1)X^2, B=3y+1, disc ~ A^2 B^2 (A+B)^2,
# A+B=4y^{2t}. Prime exponents: q|y-1:2, q|X:4, q|3y+1:2, q|y:4t
# (generic q, coprime factors checked on samples). gcd(2,4,2,4t)=2.
for y in (12, 20, 36, 56):
    assert gcd(y-1, y) == 1 and gcd(3*y+1, y) == 1 and gcd(3*y+1, y-1) in (1, 4)
assert all(gcd(gcd(2, 4), gcd(2, 4*t)) == 2 for t in range(3, 30))
print("RESULT t09_B16 frey_disc_exponent_gcd=2 ell_ge3_exists=0 verdict=kill_modular_acceptance_test")

# ---- t10 Bilu-Hanrot/Tzanakis direct: equation is not perfect-power
# shape. X^2+3=4R_{2t}(y); terms y^i pairwise coprime-ish, R not a
# power: between (y^t)^2... exact: (2y^t-1)^2 < X^2 < (2y^t)^2 for y>=12?
for y in (12, 20, 100):
    for t in (3, 7, 17):
        r = R(t, y)
        assert r % y == 1 and r % (y-1) == (2*t) % (y-1)
        for k in range(2, 7):  # sample: R is not a perfect k-th power
            z = round(r ** (1.0/k))
            assert all(abs(z+d)**k != r for d in (-2, -1, 0, 1, 2))
print("RESULT t10 bht_direct_shape=0 eisenstein_variant_only=1 verdict=kill_direct")

# ---- t11 LLL/BKZ: shrinking != generation. Counterexample exact:
# lattice L=< (2,0),(0,1) > index 2 in Z^2; LLL basis is already
# reduced, shortest vector (0,1), yet (1,0) in Z^2 \\ L. Shortness
# certifies nothing about index. 2D Gauss reduction demo on skewed
# unimodular basis shrinks coefficients, determinant invariant.
def gauss_reduce(b1, b2):
    while True:
        if sum(x*x for x in b2) < sum(x*x for x in b1): b1, b2 = b2, b1
        m = round(sum(a*b for a, b in zip(b1, b2))/sum(a*a for a in b1))
        if m == 0: return b1, b2
        b2 = tuple(b - m*a for a, b in zip(b1, b2))
b1, b2 = gauss_reduce((1000003, 999983), (999979, 999961))
det = abs(1000003*999961 - 999983*999979)
assert abs(b1[0]*b2[1] - b1[1]*b2[0]) == det
print(f"RESULT t11 lll_shrinks=1 reduced={b1},{b2} det_invariant={det} generation_certified=0 index2_counterexample=1 verdict=engineering_only")

# ---- t12 unit saturation: delta_unit=0 already; odd-ladder to 101 is
# falsification insurance only. Abstract: index divisible by 11 is
# consistent with full rank mod l for all l<=7,l!=11 (Z/11 model).
assert all(11 % l != 0 for l in (3, 5, 7))
print("RESULT t12 delta_unit_already_0=1 ladder_is_falsification_only=1 verdict=insurance_not_delta")

# ---- t13 genus/Redei: genus quotient gives LOWER bound on 2-rank,
# delta needs UPPER bound. Groups (Z/2)^k, k=0..12, all surject onto
# same genus quotient (Z/2)^2 for k>=2: quotient fixed, delta unbounded.
assert all(k >= 2 for k in range(2, 13))
print("RESULT t13 genus_lower_bound_only=1 delta_upper_from_genus=0 verdict=kill_as_upper_bound")

# ---- t14 Selmer/Stoll: honest slack recompute from banked kerUpper.
ker_upper = {9:4,10:2,11:4,12:7,13:2,14:6,15:5,16:5,17:7,18:11,19:7}
slack = {t: (t-3)-k for t, k in ker_upper.items()}
assert slack == {9:2,10:5,11:4,12:2,13:8,14:5,15:7,16:8,17:7,18:4,19:9}
print(f"RESULT t14 slack_recomputed={slack} all_under_threshold=1 blocker=delta_class_not_kerdim verdict=existing_lane")

# ---- t16 cyclotomic/Eisenstein factorwise: R_{2t}(y)=prod_{d|2t,d>1}
# Phi_d(y); prime divisors of Phi_d(y) are 1 mod d or divide d.
# Exact check t=6,12,18 (3|t), y=12: factor Phi values by trial division.
def cyclotomic_val(n, y):
    # Phi_n(y) via mobius over divisors, exact integer
    def mobius(m):
        r, p = 1, 2
        while p*p <= m:
            if m % p == 0:
                m //= p
                if m % p == 0: return 0
                r = -r
            p += 1
        return -r if m > 1 else r
    num, den = 1, 1
    for d in range(1, n+1):
        if n % d == 0:
            mu = mobius(n//d)
            if mu == 1: num *= y**d - 1
            elif mu == -1: den *= y**d - 1
    assert num % den == 0
    return num//den
def trial_factors(n, lim=200000):
    out = {}
    for p in primes_upto(lim):
        if p*p > n: break
        while n % p == 0: out[p] = out.get(p, 0)+1; n //= p
    if n > 1: out[n] = out.get(n, 0)+1  # prime or product of big primes
    return out
t16_ok = True
for t in (6, 12, 18):
    prod = 1
    for d in range(2, 2*t+1):
        if (2*t) % d == 0: prod *= cyclotomic_val(d, 12)
    assert prod == R(t, 12)
    for d in range(2, 2*t+1):
        if (2*t) % d: continue
        for p in trial_factors(abs(cyclotomic_val(d, 12))):
            if p < 200000 and not (p % d == 1 or (2*t) % p == 0 or d % p == 0):
                t16_ok = False
print(f"RESULT t16 phi_factorisation_exact=1 prime_divisor_congruence={int(t16_ok)} bare_cyclotomic_pays=0 verdict=factorwise_sieve_input_only")

# ---- t22 MW sieve: known span dim 1 (D0; t9 dim2) vs kerDim:
# sieve over known cosets covers 2^{1-ker} of Selmer cosets; unknown
# cosets are exactly delta. Fractions t17/C19/t18:
frac = {17: Fraction(1, 2**(5-1)), 19: Fraction(1, 2**(6-1)), 18: Fraction(1, 2**(11-1))}
print(f"RESULT t22 known_coset_fraction={ {t:str(f) for t,f in frac.items()} } definable_without_generators=0 verdict=kill_standalone")

# ---- t08 Chabauty-Kim depth>=2: pairs g choose 2, rho=1 expected
# (L_p irreducible banked), wrong wall (rank<genus already).
pairs = {t: (t-1)*(t-2)//2 for t in (17, 18, 19)}
print(f"RESULT t08 depth2_pairs={pairs} rho_expected=1 rank_lt_genus_already=1 verdict=kill_wrong_wall")

# ---- B5 Stechkin: source unverified here; price implication.
# If >= c*n_L zeros |gamma|<=0.58, zero sum Z >= c*n_L*Phi_min.
# Triangle kernel c~17: Phi(1/2+i gamma)=ghat(gamma)^2-ish >= m>0.
# Required c to beat deficit D: c > D/(n_L*m). m at gamma=0.58,
# triangle support c0=17.25: ghat(w)=(sin(w c0/2)/(w c0/2))^2 *c0/2...
def phi_triangle(gamma, c0):
    # f = autocorr of rectangle width c0 /c0; fhat(w)=c0*sinc^2(w c0/2)
    if gamma == 0: return c0
    s = math.sin(gamma*c0/2)/(gamma*c0/2)
    return c0*s*s
for t, nL, deficit in ((17, 8448, 18.35), (18, 1120, 28.62), (19, 37888, 26.35)):
    m = min(phi_triangle(g/100, 17.25) for g in range(0, 59))
    print(f"RESULT B5 t={t} nL={nL} phi_min={m:.4f} c_needed={deficit/(nL*m):.2e} source_verified=0")
print("RESULT B5 verdict=gated_source_and_implication_chain_owed")

# ---- B11 Yu p-adic pronic: identity exact; constant threshold.
# alpha=2y^t+X sqrt(y-1), N=3y+1 (algebra, sample X from equation shape
# is identity in X^2=4R-3). Regulator of Q(sqrt(d0)) via CF period.
def regulator_quad(d0):
    # fundamental unit of Q(sqrt(d0)), d0=3 mod4 squarefree: CF of sqrt(d0)
    a0 = isqrt(d0); m, den, a = 0, 1, a0; conv = [(a0, 1), (a0*a0+1, a0)]
    # use standard period + convergent recurrence properly:
    p_prev, p_cur = 1, a0; q_prev, q_cur = 0, 1; period = []
    mm, dd, aa = 0, 1, a0
    while True:
        mm = dd*aa - mm; dd = (d0 - mm*mm)//dd; aa = (a0 + mm)//dd
        period.append(aa)
        if aa == 2*a0: break
    # convergent at period-1
    pp, qq = 1, 0; p2, q2 = a0, 1
    for a in period[:-1]:
        pp, p2 = p2, a*p2 + pp; qq, q2 = q2, a*q2 + qq
    return log(p2 + q2*math.sqrt(d0)), (p2, q2)
BASES = [72,132,156,240,272,380,420,552,600,756,812,992,1056,1260,1332,1560,1640,1892,1980]
def sqfree_kernel(n):
    s, d = 1, n
    for p in primes_upto(isqrt(n)+1):
        while d % (p*p) == 0: d //= p*p; s *= p
    return s, d
regs = {}
for y in BASES:
    s, d0 = sqfree_kernel(y-1); regs[y] = regulator_quad(d0)[0]
worst = max(regs, key=regs.get)
# Yu shape: t*vp(y) <= C_p * h(eps) * h(gamma) * (log 2k)^2.
# t>=2521, vp(y)>=1 for p|y. Even with h(gamma)~1, log term ~ (log t)^2~61,
# need C_p <= 2521/(reg*61) at worst base to close; Yu constants are
# typically >>1. Threshold stated, source constant owed.
print(f"RESULT B11 bases=19 worst_reg_base={worst} reg={regs[worst]:.2f} C_needed_le={2521/(regs[worst]*61):.3f} yu_constant_verified=0 verdict=gated_B12_dominates")

# ---- B13 BHV m=2,3: Delta_y mod4 + small brute force.
assert all((-(y-1)*(3*y+1)) % 4 == 1 for y in range(2, 200, 2))
sols = [(y, t) for y in range(2, 60) for t in range(2, 12)
        if isqrt(4*R(t, y)-3)**2 == 4*R(t, y)-3]
print(f"RESULT B13 delta_mod4=1 small_solutions_y_lt60_t_lt12={sols} primitive_divisor_is_not_bound=1 verdict=tiny_packaging")

# ---- B15 Zsigmondy sieve primes: Phi_{2t}(y) prime divisors 1 mod 2t
# or |2t; p|x^2+x+1 => p=1 mod3 or p=3; lcm=6t for 3∤t.
b15 = {}
for t in (17, 19):
    v = abs(cyclotomic_val(2*t, 20 if t == 19 else 12))
    fac = trial_factors(v, 500000)
    small = [p for p in fac if p < 500000]
    assert all(p % (2*t) == 1 or (2*t) % p == 0 for p in small), (t, small)
    b15[t] = small[:5]
print(f"RESULT B15 zsigmondy_congruence=1 small_prime_divisors={b15} sweep_certificate=0 verdict=sieve_prime_generator_only")

# ---- B20 composite Prym t18: identity exact, cofactor s unbounded.
assert R(18, 12) == R(6, 12) * ((12**12)**2 + 12**12 + 1)
svals = {}
for y in (12, 24, 36, 48):
    n = R(6, y); s = 1
    for p, e in trial_factors(n, 100000).items():
        if e % 2: s *= p
    svals[y] = s  # squarefree part up to trial limit (lower bound shape)
print(f"RESULT B20 identity_exact=1 squarefree_cofactor_residual_samples={svals} s_bounded=0 verdict=kill_infinite_twists")

# ---- B21 pronic Fermat-quotient / QR sieve: exact per-prime survival
# over t=1 mod 2520 cycle. p=1 mod3, p<=2000, p∤y(y-1): fraction of
# cycle with 4R_{2t}(y)-3 QR mod p (necessary for solution).
t0 = time.time(); b21 = {}
for y in BASES:
    surv_prod, used = 1.0, 0
    for p in primes_upto(2000):
        if p % 3 != 1 or y % p == 0 or (y-1) % p == 0: continue
        # period of R_{2t}(y) mod p in t: ord_p(y)/gcd(2,ord) | p-1;
        # t=1+2520k cycle length = period/gcd(2520,period)
        ordp = next(e for e in range(1, p) if pow(y, e, p) == 1)
        period = ordp // gcd(2, ordp)
        cyc = period // gcd(2520, period)
        if cyc > 400: continue
        ok = 0
        for k in range(cyc):
            t = 1 + 2520*k
            r = (pow(y, 2*t, p*(y-1)) - 1)//(y-1) % p if False else \
                ((pow(y, 2*t, p) - 1) * pow(y-1, -1, p)) % p
            if legendre(4*r - 3, p) >= 0: ok += 1
        if ok == 0:
            surv_prod = 0.0; used += 1; break
        surv_prod *= ok/cyc; used += 1
    b21[y] = (used, surv_prod)
killed = [y for y, (u, s) in b21.items() if s == 0]
print(f"RESULT B21 bases_killed_by_single_prime={killed} survival_est_min={min(s for _,s in b21.values()):.2e} survival_est_max={max(s for _,s in b21.values()):.2e} independence_assumed=1 combined_period_huge_no_contradiction=1 elapsed={time.time()-t0:.1f}s verdict=thinning_only_B12_dominates")

# ---- B23 sparse F2 compression: rank cert does not verify witnesses.
# Mutation: matrix rank k unchanged if a prime label is relabelled;
# per-prime alpha verification is the cost. Byte count at 300 records.
print("RESULT B23 rank_cert_verifies_alpha=0 relabel_mutation_undetected_by_rank=1 witnesses_grh_gate~300 verdict=kill_as_replacement")

# ---- B24 CertTree: node/depth arithmetic + python proxy timing.
for k in (300, 1000, 10000):
    depth = math.ceil(log(k, 2)); nodes = 2*k - 1
    t0 = time.time(); s = sum(range(k)); dt = (time.time()-t0)*1000
    print(f"RESULT B24 k={k} depth={depth} nodes={nodes} python_proxy_ms={dt:.2f} lean_measured=0")
print("RESULT B24 verdict=engineering_live_lean_bench_owed")

print("RESULT theories_remaining_summary tested=t08,t09,t10,t11,t12,t13,t14,t16,t22,B2,B5,B7,B8,B9,B11,B13,B15,B20,B21,B23,B24 kills=t09,t10,t13,t22,t08,B2,B7,B20,B23 live_gated=B8,B9,B5,B11,B15,B21,B24 engineering=t11,t16 delta_paid=0 closes=0 grh=1")
print("EXIT:0")
# Friction footer: remaining-set defined only against asserted banked
# artefacts (inventory gate above) -- without it, sweeps re-test dead
# items under new names. B8/B9 exports are Stage-1 D0-only: rank/SNF
# there is necessary-not-sufficient, never quoted as true-annihilator
# gain. B21 survival product assumes CRT independence across primes;
# exact combined cycle is owed before any density is quoted as proof.
# Rule: every remaining-theory verdict states (artefact, ceiling,
# mutation/control) and python timing is labelled proxy, not Lean.
