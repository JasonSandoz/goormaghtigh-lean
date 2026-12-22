#!/usr/bin/env python3
"""Exact verifier for the lane118 Poitou priced-subset consumption file.

Replicates the patched checker definitions (corrected ceiling,
fixed-point margin at scale 2^20) exactly over Fraction on the
take-790 subset of lane117 certT10, checks the generated Lean file
structurally (witness lines byte-equal to lane117 prefix, transforms
present, sorry/admit=0), and runs must-fail mutation controls.
Floats are display-only via exact decimal truncation.
delta_paid=0 regardless: linkage fields remain hypotheses.
"""
import hashlib
import re
import sys
from fractions import Fraction
from functools import lru_cache
from pathlib import Path

sys.set_int_max_str_digits(1000000)
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
C0 = Fraction(3108, 1000)
SCALE = 1 << 20
TAKE = 790


def dec(fr, digits=6):
    sign = "-" if fr < 0 else ""
    fr = abs(fr)
    ip, rem = divmod(fr.numerator, fr.denominator)
    out = []
    for _ in range(digits):
        rem *= 10
        q, rem = divmod(rem, fr.denominator)
        out.append(str(q))
    return f"{sign}{ip}." + "".join(out)


@lru_cache(maxsize=None)
def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


def log_nat(p, terms, upper):
    if p <= 1:
        return Fraction(0)
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    u = Fraction(p - pow2, p + pow2)
    f = atanh_upper if upper else atanh_lower
    return a * f(Fraction(1, 3), terms) + f(u, terms)


def main():
    lean117 = (D / "lane117_poitou_t10.lean").read_text()
    gen = (D / "lane118_poitou_subset.lean").read_text()
    for name in ("lane116_poitou.lean", "lane117_poitou_t10.lean",
                 "lane118_poitou_subset.lean"):
        print(f"sha256 {name} "
              f"{hashlib.sha256((D / name).read_bytes()).hexdigest()}")

    wit = [(int(p), int(m), int(mult)) for p, m, mult in re.findall(
        r"\{ p := (\d+), m := (\d+), alphaNorm := \d+, "
        r"kind := WitnessKind\.principal, mult := (\d+) \}", lean117)]
    assert len(wit) == 5934 and sum(w[2] for w in wit) == 9442
    assert wit == sorted(wit)
    sub = wit[:TAKE]
    assert sub[-1][0] == 10091 and wit[TAKE][0] == 10093
    assert sum(w[2] for w in sub) == 1222
    assert all(p >= 2 and m == 1 and mult >= 1 for p, m, mult in sub)

    # Structural checks on the generated Lean file.
    wit_re = re.compile(r"^  \{ p := \d+, m := 1, alphaNorm := \d+, "
                        r"kind := WitnessKind\.principal, mult := \d+ \},?$", re.M)
    lines117 = wit_re.findall(lean117)
    linesgen = wit_re.findall(gen)
    assert len(lines117) == 5934 and len(linesgen) == TAKE
    norm = lambda ls: [ln.rstrip(",") for ln in ls]
    assert norm(linesgen) == norm(lines117[:TAKE]), "subset not byte-prefix"
    for needle in ("def gammaLog4piLower : ℚ := 3108 / 1000",
                   "- (cert.n : ℚ) * gammaLog4piLower",
                   "def marginScale : ℤ := 1048576",
                   "decide (poitouCeilingUpperFP cert < certWeightLowerFP cert)",
                   "Real.log (4 * Real.pi)) - (cert.r1 : ℝ) +",
                   "theorem check_certT10sub : checkBDDFMargin certT10sub = true",
                   "theorem delta_le_5_of_linkage_t10sub",
                   "theorem budget_t10sub",
                   "checkBDDFMargin (certT10subTake 400) = false"):
        assert gen.count(needle) == 1, needle
    assert "sorry" not in gen and "admit" not in gen
    assert "native_decide" not in gen
    print(f"structural subset_byte_prefix={TAKE} transforms=9/9 "
          f"sorry=0 admit=0 native_decide=0 lines={gen.count(chr(10))}")

    # Exact checker replication (certT10 scalar fields).
    n, r1, d, B, M, log_terms = 19, 1, 64, 5, 131, 8
    log_dk, h = Fraction(81705625, 1000000), Fraction(1, 2)
    g = [min(i + 1, min(131 - i, 55)) for i in range(M)]
    autocorr = [sum(g[i] * g[i + k] for i in range(M) if i + k < M)
                for k in range(M + 2)]
    R0 = autocorr[0]
    assert (R0, sum(g)) == (177485, 4235)
    f_rat = [Fraction(a, R0) for a in autocorr]

    def f_step(x):
        if x < 0:
            return Fraction(0)
        t = x / h
        k = t.numerator // t.denominator
        th = t - k
        fk1 = f_rat[k + 1] if k + 1 < len(f_rat) else Fraction(0)
        return (1 - th) * f_rat[k] + th * fk1

    pole = (2 * h * sum(g) ** 2) / (d * R0)
    m1 = n * Fraction(24675, 10000) + r1 * Fraction(13863, 10000)
    m2 = n * Fraction(42072, 10000) + r1 * Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    ceiling_old = log_dk + pole + arch
    ceiling = log_dk - n * C0 - r1 + pole + arch
    print(f"pole={dec(pole)} arch={dec(arch)} ceiling_old={dec(ceiling_old)} "
          f"ceiling_corrected={dec(ceiling)}")

    def term(p, m, mult):
        lb, ub = log_nat(p, log_terms, False), log_nat(p, log_terms, True)
        f_min = max(Fraction(0), min(f_step(m * lb), f_step(m * ub)))
        return (4 * mult * lb / (p ** m + 1)) * f_min

    terms = [term(p, m, mult) for p, m, mult in wit]
    sub_terms = terms[:TAKE]
    W = sum(sub_terms)
    margin = W - ceiling
    print(f"subset entries={TAKE} p_max=10091 mult_sum=1222 W={dec(W)} "
          f"margin_exact={dec(margin)}")
    assert margin > 1
    # Minimality: 789 does not reach margin > 1; 614 first > 0.
    assert W - sub_terms[-1] - ceiling <= 1
    acc, first_pos = Fraction(0), None
    for i, t in enumerate(terms, 1):
        acc += t
        if first_pos is None and acc - ceiling > 0:
            first_pos = i
        if i == TAKE:
            break
    assert first_pos == 614, first_pos
    print(f"minimal_prefix margin_gt_1_first={TAKE} margin_gt_0_first=614 "
          f"margin_at_789={dec(W - sub_terms[-1] - ceiling)}")

    def fp_check(ts, ceil):
        w_fp = sum((t * SCALE).numerator // (t * SCALE).denominator for t in ts)
        c_fp = -((-ceil * SCALE).numerator // (-ceil * SCALE).denominator)
        return w_fp, c_fp, c_fp < w_fp

    w_fp, c_fp, ok = fp_check(sub_terms, ceiling)
    print(f"fp scale=2^20 W_fp={w_fp} C_fp={c_fp} scaled_margin={w_fp - c_fp} "
          f"margin_fp={dec(Fraction(w_fp - c_fp, SCALE))} check={ok} "
          f"loss_bound={dec(Fraction(TAKE + 1, SCALE))}")
    assert ok and w_fp - c_fp == 1049078
    # Probes must be false.
    for k in (100, 200, 400):
        _, _, okk = fp_check(terms[:k], ceiling)
        assert not okk
        print(f"probe take{k} check=False margin_exact="
              f"{dec(sum(terms[:k]) - ceiling)}")

    # Mutation controls, all must-fail.
    muts = {
        "old_ceiling": fp_check(sub_terms, ceiling_old)[2],
        "C0_zero": fp_check(sub_terms, log_dk - r1 + pole + arch)[2],
        "logDK_plus_2": fp_check(sub_terms, ceiling + 2)[2],
        "take613": fp_check(terms[:613], ceiling)[2],
        "mult_all_1": fp_check([term(p, m, 1) for p, m, _ in sub], ceiling)[2],
    }
    for name, res in muts.items():
        print(f"mutation {name} check={res} must_fail=1")
        assert res is False, name
    print(f"mutations_rejected={len(muts)}/{len(muts)}")
    print("RESULT lane118_poitou_subset_verify entries=790 p_max=10091 "
          "mult_sum=1222 margin_exact=+1.000858 fp_scaled_margin=1049078 "
          f"W_fp={w_fp} C_fp={c_fp} check=1 probes_false=100,200,400 "
          "mutations_rejected=5/5 subset_byte_prefix=1 sorry=0 "
          "lean_checked=0 delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
