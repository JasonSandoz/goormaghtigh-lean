#!/usr/bin/env python3
"""Numeric + static verification for solve121_poitou.lean.

Checks (pricing/sanity only, not proof): pi^2/4 vs frozen
24675/10000 slack; odd-lattice partial sum + integral tail bound
brackets pi^2/4; pointwise series vs x/sinh x at sample points;
Lean file sorry/admit/native_decide absent, target theorem names
present, c_x_sinh_upper literal matches canonical PoitouBDDFCert.
RESULT template: RESULT solve121_poitou_verify ... EXIT:0
"""
import math
import pathlib
import re
import sys

root = pathlib.Path(__file__).resolve().parent.parent
lean = (root / "drafts/solve121_poitou.lean").read_text()
canon = (root / "drafts/PoitouBDDFCert.lean").read_text()

exact = math.pi**2 / 4
frozen = 24675 / 10000
slack = frozen - exact
assert 0 < slack < 1e-4, slack
# pi_lt_d4 route: (31416/10000)^2/4 must already beat frozen
assert (31416 / 10000) ** 2 / 4 <= frozen

# odd lattice: partial sum N terms + tail <= int_{2N-1}^inf 2/u^2 du-ish
# tail sum_{k>=N} 2/(2k+1)^2 <= 2/(2N+1)^2 + int_N^inf 2/(2t+1)^2 dt
#                                   = 2/(2N+1)^2 + 1/(2N+1)
N = 200000
partial = sum(2.0 / (2 * k + 1) ** 2 for k in range(N))
tail_hi = 2.0 / (2 * N + 1) ** 2 + 1.0 / (2 * N + 1)
assert partial < exact < partial + tail_hi, (partial, exact, tail_hi)

# pointwise series identity samples
for x in (0.01, 0.3, 1.0, 3.0):
    s = sum(2 * x * math.exp(-(2 * k + 1) * x) for k in range(20000))
    assert abs(s - x / math.sinh(x)) < 1e-9, (x, s)

assert not re.search(r"\bsorry\b|\badmit\b|native_decide", lean)
for name in ("moment_x_sinh_eq", "moment_x_sinh_le", "odd_zeta_two",
             "term_integral", "tsum_term_eq"):
    assert name in lean, name
assert "def c_x_sinh_upper : ℚ := 24675 / 10000" in canon
assert "PoitouBDDF.c_x_sinh_upper" in lean
assert lean.count("#print axioms") == 2

print(f"exact_pi2_over_4={exact:.12f} frozen={frozen} slack={slack:.3e}")
print(f"odd_partial_N={N} {partial:.12f} tail_hi={tail_hi:.3e}")
print("RESULT solve121_poitou_verify numeric=1 static=1 "
      f"slack={slack:.3e} delta_paid=0 closes=0")
print("EXIT:0")
sys.exit(0)
