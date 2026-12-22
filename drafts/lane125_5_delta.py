#!/usr/bin/env python3
"""Exact verifier for lane125_5_delta.lean (t11/t14 gamma-log ingredient).

Mirrors the Lean proof with Fraction arithmetic only:
  exp(1)       <= Taylor bound n=8  <= 2718282/1000000
  exp(531/1000)<= Taylor bound n=7  <= 1700633/1000000
  product      <  4 * 3141592/1000000 < 4*pi   (Real.pi_gt_d6)
hence 2531/1000 <= log(4*pi) via Real.le_log_iff_exp_le,
discharging the hlog hypothesis of lane120 gammaLog4piLower_le_of_split.
Also checks the Lean file has no sorry/admit/native_decide and that
pi_gt_d4 would NOT suffice (negative control).
"""
from fractions import Fraction
import math, pathlib, subprocess, sys

def taylor_bound(x: Fraction, n: int) -> Fraction:
    return (sum(x**m / Fraction(math.factorial(m)) for m in range(n))
            + x**n * (n + 1) / Fraction(math.factorial(n) * n))

b1 = taylor_bound(Fraction(1), 8)
b2 = taylor_bound(Fraction(531, 1000), 7)
c1, c2 = Fraction(2718282, 1000000), Fraction(1700633, 1000000)
assert b1 <= c1, (b1, c1)
assert b2 <= c2, (b2, c2)
prod = c1 * c1 * c2
target = 4 * Fraction(3141592, 1000000)
assert prod < target, (prod, target)
# negative control: pi > 3.1415 (d4) is insufficient for this route
assert prod > 4 * Fraction(31415, 10000)
# split arithmetic (lane120): 577 + 2531 = 3108
assert Fraction(577, 1000) + Fraction(2531, 1000) == Fraction(3108, 1000)
# exponent split: 1 + 1 + 531/1000 = 2531/1000
assert 1 + 1 + Fraction(531, 1000) == Fraction(2531, 1000)

lean = pathlib.Path(__file__).with_suffix(".lean").read_text()
for bad in ("sorry", "admit", "native_decide"):
    assert bad not in lean, bad
for name in ("log_four_pi_ge", "gammaLog4pi_ge_of_gamma",
             "t11_gamma_term_ge_of_gamma", "Real.pi_gt_d6",
             "Real.exp_bound'", "Real.le_log_iff_exp_le"):
    assert name in lean, name

head = subprocess.run(["git", "rev-parse", "--short", "HEAD"],
                      capture_output=True, text=True,
                      cwd=pathlib.Path(__file__).parent.parent).stdout.strip()
print(f"head={head}")
print(f"exp1_taylor8={float(b1):.12f} <= {float(c1)}")
print(f"exp531_taylor7={float(b2):.12f} <= {float(c2)}")
print(f"product={float(prod):.12f} < 4*pi_d6={float(target)} "
      f"slack={float(target-prod):.3e}")
print("d4_negative_control=insufficient_as_expected")
print("RESULT lane125_5_delta log_component=2531/1000_le_log4pi "
      "gamma_component_577=still_owed hlog_discharged=1 "
      "delta_paid=t9_only closes=0")
print("EXIT:0")
