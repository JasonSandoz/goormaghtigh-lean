#!/usr/bin/env python3
"""Exact FP replication for solve121_delta certT10sub + structural."""
import re
from fractions import Fraction
from functools import lru_cache
from pathlib import Path
D = Path(__file__).resolve().parent
s = (D / "solve121_delta.lean").read_text()
assert "sorry" not in s and "native_decide" not in s
assert "mul_lt_mul_left" not in s and "set_option profiler" not in s
assert "\nset_option maxRecDepth 100000\n" in s
wit = [(int(p), int(m), int(mult)) for p, m, mult in re.findall(
    r"\{ p := (\d+), m := (\d+), alphaNorm := \d+, "
    r"kind := WitnessKind\.principal, mult := (\d+) \}", s)]
assert len(wit) == 790 and wit[-1][0] == 10091 and sum(w[2] for w in wit) == 1222, (len(wit), wit[-1])
SCALE = 1 << 20

@lru_cache(maxsize=None)
def atanh_lower(u, terms):
    tot, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        tot += 2 * cur / (2 * k + 1); cur *= u2
    return tot

def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))

def log_nat(p, terms, upper):
    if p <= 1: return Fraction(0)
    a, pow2 = 0, 1
    while 2 * pow2 <= p: a, pow2 = a + 1, 2 * pow2
    u = Fraction(p - pow2, p + pow2)
    f = atanh_upper if upper else atanh_lower
    return a * f(Fraction(1, 3), terms) + f(u, terms)

M, g = 131, [min(i + 1, min(131 - i, 55)) for i in range(131)]
autocorr = [sum(g[i] * g[i + k] for i in range(M) if i + k < M) for k in range(M + 2)]
R0 = autocorr[0]; assert R0 == 177485 and sum(g) == 4235
def f_step(x):
    if x < 0: return Fraction(0)
    t = x / Fraction(1, 2); k = t.numerator // t.denominator; th = t - k
    fr = lambda j: Fraction(autocorr[j], R0) if j < len(autocorr) else Fraction(0)
    return (1 - th) * fr(k) + th * fr(k + 1)

def term(p, m, mult):
    lb, ub = log_nat(p, 8, False), log_nat(p, 8, True)
    fmin = max(Fraction(0), min(f_step(m * lb), f_step(m * ub)))
    return (4 * mult * lb) / (p ** m + 1) * fmin

W = sum(term(*w) for w in wit)
Wfp = sum((SCALE * term(*w)).numerator // (SCALE * term(*w)).denominator for w in wit)
pole = (2 * Fraction(1, 2) * sum(g) ** 2) / (64 * R0)
arch = (1 - Fraction(autocorr[1], R0)) * (
    (19 * Fraction(24675, 10000) + Fraction(13863, 10000)) / Fraction(1, 2)
    + (19 * Fraction(42072, 10000) + Fraction(32899, 10000)) / Fraction(1, 4))
ceil = Fraction(81705625, 1000000) - 19 * Fraction(3108, 1000) - 1 + pole + arch
Cfp = -((-SCALE * ceil).numerator // (-SCALE * ceil).denominator)
print(f"W={float(W):.6f} ceil={float(ceil):.6f} margin={float(W-ceil):.6f}")
print(f"W_fp={Wfp} C_fp={Cfp} fp_margin={Wfp-Cfp}")
assert (Wfp, Cfp, Wfp - Cfp) == (25549730, 24500652, 1049078)
assert abs(float(W - ceil) - 1.000858) < 1e-6
# mutation: take 613 must fail FP
W613 = sum((SCALE * term(*w)).numerator // (SCALE * term(*w)).denominator for w in wit[:613])
assert W613 <= Cfp
print(f"mutation_take613_Wfp={W613} rejected=1")
print("RESULT solve121_delta_verify entries=790 margin_exact=+1.000858 W_fp=25549730 C_fp=24500652 fp_margin=1049078 mutations=1/1 delta_paid=0 closes=0")
print("EXIT:0")
