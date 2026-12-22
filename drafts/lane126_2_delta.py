#!/usr/bin/env python3
"""Exact verifier for lane126_2_delta.lean (r4 ingredient (ii)).

Fraction arithmetic only:
  increment identity 1+y+y^2/2 = (a+1)/a + 1/(8 a^2 (a+1)^2),
    y = 1/a - 1/(2a(a+1)), checked as a polynomial identity
    (numerator coefficients) -- gives seq increments
    >= 1/(2(n+1)(n+2)), telescoping 20 -> 100000;
  H_20 = 55835135/15519504 exact;
  log 21 <= 304453/100000 via exp(1) > 27182818283/10^10
    (Real.exp_one_gt_d9) cubed times degree-3 Taylor sum at
    4453/100000 (floored to 1045536177027/10^12) > 21;
  total >= 577/1000 with exact slack;
  log(4 pi) half: lane125_5 product bound rechecked.
Negative controls: seq 20 alone (no tail) and the weaker
log bound 3044549/1000000 both fail to reach 577/1000;
Taylor degree 2 for the small factor fails to reach 21.
"""
from fractions import Fraction
import math, pathlib, subprocess

# --- increment identity as polynomial identity in a ---
# (1 + y + y^2/2 - (a+1)/a) * 8 a^2 (a+1)^2 = 1,
# y = (2a+1)/(2a(a+1)).  Multiply out with dict polynomials.
def mul(p, q):
    r = {}
    for i, c in p.items():
        for j, d in q.items():
            r[i + j] = r.get(i + j, Fraction(0)) + c * d
    return {k: v for k, v in r.items() if v}
def add(p, q, s=Fraction(1)):
    r = dict(p)
    for k, v in q.items():
        r[k] = r.get(k, Fraction(0)) + s * v
    return {k: v for k, v in r.items() if v}
def scale(p, s):
    return {k: v * s for k, v in p.items() if v * s}
a = {1: Fraction(1)}
one = {0: Fraction(1)}
ap1 = add(a, one)
den = scale(mul(a, ap1), Fraction(2))          # 2a(a+1)
y_num = add(scale(a, Fraction(2)), one)        # 2a+1
# common denominator 8 a^2 (a+1)^2 = 2 * den^2
common = scale(mul(den, den), Fraction(2))
# 1 + y + y^2/2 - (a+1)/a over common:
#   common + y_num*common/den + y_num^2 * common/(2 den^2)
#   - (a+1) * common/a
term1 = common
term2 = mul(y_num, scale(den, Fraction(2)))    # y_num * 2*den... check below
# common/den = 2*den, so y term numerator = y_num * 2 * den
term3 = mul(y_num, y_num)                      # y^2/2: common/(2 den^2)=1
term4 = scale(mul(ap1, mul(a, mul(ap1, ap1))), Fraction(8))
total = add(add(add(term1, term2), term3), term4, Fraction(-1))
assert total == {0: Fraction(1)}, total

# --- H_20 and telescope ---
H20 = sum(Fraction(1, k) for k in range(1, 21))
assert H20 == Fraction(55835135, 15519504), H20
tail = Fraction(1, 2) * (Fraction(1, 21) - Fraction(1, 100001))
# telescope identity spot-check exact finite sum, small case
s = sum(Fraction(1, 2 * k * (k + 1)) for k in range(21, 51))
assert s == Fraction(1, 2) * (Fraction(1, 21) - Fraction(1, 51))

# --- log 21 bound ---
x = Fraction(4453, 100000)
taylor3 = sum(x**m / Fraction(math.factorial(m)) for m in range(4))
floor12 = Fraction(1045536177027, 10**12)
assert floor12 <= taylor3, (floor12, taylor3)
prod = Fraction(27182818283, 10**10) ** 3 * floor12
assert prod > 21, prod
# negative control: degree-2 Taylor insufficient
taylor2 = sum(x**m / Fraction(math.factorial(m)) for m in range(3))
assert Fraction(27182818283, 10**10) ** 3 * taylor2 < 21

log21_bound = Fraction(304453, 100000)
gamma_bound = H20 - log21_bound + tail
assert gamma_bound > Fraction(577, 1000), gamma_bound
slack = gamma_bound - Fraction(577, 1000)
# negative controls
assert H20 - log21_bound < Fraction(577, 1000)          # no tail
assert H20 - Fraction(3044549, 1000000) + tail < Fraction(577, 1000)

# --- log(4 pi) half (lane125_5 recheck) ---
def taylor_bound(xx, n):
    return (sum(xx**m / Fraction(math.factorial(m)) for m in range(n))
            + xx**n * (n + 1) / Fraction(math.factorial(n) * n))
assert taylor_bound(Fraction(1), 8) <= Fraction(2718282, 1000000)
assert taylor_bound(Fraction(531, 1000), 7) <= Fraction(1700633, 1000000)
assert (Fraction(2718282, 1000000) ** 2
        * Fraction(1700633, 1000000)
        < 4 * Fraction(3141592, 1000000))
assert Fraction(577, 1000) + Fraction(2531, 1000) == Fraction(3108, 1000)

lean = pathlib.Path(__file__).with_suffix(".lean").read_text()
for bad in ("sorry", "admit", "native_decide"):
    assert bad not in lean, bad
for name in ("seq_succ_sub_ge", "seq_ge_of_ge20",
             "log_twentyone_le", "gamma_ge", "log_four_pi_ge",
             "gammaLog4pi_ge", "t11_gamma_term_ge",
             "t14_gamma_term_ge", "Real.quadratic_le_exp_of_nonneg",
             "Real.eulerMascheroniSeq_lt_eulerMascheroniConstant",
             "Real.exp_one_gt_d9", "1045536177027"):
    assert name in lean, name
assert lean.count("#print axioms") == 8

head = subprocess.run(["git", "rev-parse", "--short", "HEAD"],
                      capture_output=True, text=True,
                      cwd=pathlib.Path(__file__).parent.parent
                      ).stdout.strip()
print(f"head={head}")
print(f"H20={H20} tail={float(tail):.12f}")
print(f"exp_prod={float(prod):.12f} > 21")
print(f"gamma_bound={float(gamma_bound):.12f} "
      f"slack_over_577_1000={float(slack):.3e}")
print("negative_controls=no_tail_fail weaker_log_fail "
      "taylor2_fail as_expected")
print("RESULT lane126_2_delta gamma_ge=577/1000_le_gamma "
      "gammaLog4pi_ge=3108/1000_unconditional r4_ingredient_ii=1 "
      "r1_arch_fPole_m1_owed=1 delta_paid=t9_only closes=0")
print("EXIT:0")
