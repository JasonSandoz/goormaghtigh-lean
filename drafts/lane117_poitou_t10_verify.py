#!/usr/bin/env python3
"""lane117 exact verifier: t10 BDDFCertData literal vs banked data.

DELTA ONLY. No git/Lean/dispatch. Parses drafts/lane117_poitou_t10.lean
literal, compares every field against banked sources (sha256-pinned),
and replicates the frozen PoitouBDDFCert definitions exactly over
fractions.Fraction (no float is used as proof; decimals printed via
integer arithmetic, floats only as labelled display).

Sources:
  drafts/banked_20261221_t10pairing_50874508993.log (9442 PAIRED,
    alphas exact-verified in drafts/swarm98_delta_t10_alpha_verify.md;
    alpha norm/integrality NOT redone here)
  drafts/t10_selmer_fast_v3.json (fieldDisc, degree, descentPrimes)
  drafts/lane116_poitou.lean (must be byte-prefix of the literal file)

Findings proved exactly:
  1. literal fields/witnesses == banked data (aggregation by p).
  2. Frozen checkBDDFMargin = False: poitouCeilingUpper (83.417642..)
     > certWeightLower (32.252653..), gap 51.164989.. -- the frozen
     ceiling omits -n*(gamma+log(4pi))-r1, so hC has no honest
     witness at t10 under the frozen definition.
  3. Corrected ceiling (term restored, gamma+log(4pi) >= 3108/1000,
     formalisation of that bound owed) < certWeightLower exactly,
     margin +8.887011...
delta_paid=0 poitou_owed=1 grh=1 regardless: Lean unchecked, linkage
fields owed, logNat soundness (PoitouLogSound L3.4/L3.5) owed.
"""
import hashlib, json, re, sys
sys.set_int_max_str_digits(1000000)
from collections import Counter
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
PINNED = {
    "banked_20261221_t10pairing_50874508993.log":
        "4b6fb508ee8cb9056e87e942292a077fe4927d6ca0d66787f1836a26cf06671a",
    "t10_selmer_fast_v3.json":
        "339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf",
    "lane116_poitou.lean":
        "dd6a8c143ae118ebaff9433cb642399e5381c84bb3a81ad38e1664e45f86c7cd",
    "PoitouBDDFCert.lean":
        "5e38d819018a87ae75f78c44d326fbdeb8b7a4f2cf33f7e994f5bce1c6935e68",
}
C_LOWER = Fraction(3108, 1000)  # gamma+log(4pi) >= 3.108, owed formalisation


def dec(fr, digits=6):
    """Exact decimal string of a Fraction via integer arithmetic."""
    sign = "-" if fr < 0 else ""
    fr = abs(fr)
    ip, rem = divmod(fr.numerator, fr.denominator)
    out = []
    for _ in range(digits):
        rem *= 10
        q, rem = divmod(rem, fr.denominator)
        out.append(str(q))
    return f"{sign}{ip}." + "".join(out)


# ---- exact replication of frozen PoitouBDDFCert definitions ----
def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / ((2 * terms + 1) * (1 - u2))


def dyadic(p):
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    return a, pow2


def log_nat_lower(p, terms):
    if p <= 1:
        return Fraction(0)
    a, pow2 = dyadic(p)
    return a * atanh_lower(Fraction(1, 3), terms) + \
        atanh_lower(Fraction(p - pow2, p + pow2), terms)


def log_nat_upper(p, terms):
    if p <= 1:
        return Fraction(0)
    a, pow2 = dyadic(p)
    return a * atanh_upper(Fraction(1, 3), terms) + \
        atanh_upper(Fraction(p - pow2, p + pow2), terms)


def is_prime(p):
    if p < 2:
        return False
    i = 2
    while i * i <= p:
        if p % i == 0:
            return False
        i += 1 if i == 2 else 2
    return True


def main():
    for name, want in PINNED.items():
        got = hashlib.sha256((D / name).read_bytes()).hexdigest()
        assert got == want, (name, got, want)
    print("source_shas=PASS", len(PINNED))

    lean = (D / "lane117_poitou_t10.lean").read_text()
    prefix = (D / "lane116_poitou.lean").read_bytes()
    assert (D / "lane117_poitou_t10.lean").read_bytes().startswith(prefix)
    assert "sorry" not in lean and "admit" not in lean
    print("lane116_prefix_verbatim=PASS sorry_admit=0")

    # parse literal
    wit = [(int(p), int(m), int(a), int(mult)) for p, m, a, mult in re.findall(
        r"\{ p := (\d+), m := (\d+), alphaNorm := (\d+), "
        r"kind := WitnessKind\.principal, mult := (\d+) \}", lean)]
    fields = {k: int(v) for k, v in re.findall(
        r"^  (?:\{ |  )(n|r1|d|B|logDK_num|logDK_den|M|h_num|h_den|logTerms) := (\d+)$",
        lean, re.M)}
    assert fields == dict(n=19, r1=1, d=64, B=5, logDK_num=81705625,
                          logDK_den=1000000, M=131, h_num=1, h_den=2,
                          logTerms=8), fields
    assert "g := fun i => min (i.val + 1) (min (131 - i.val) 55)" in lean
    assert fields["d"] == 2 ** (fields["B"] + 1)
    print("literal_fields=PASS", fields)

    # banked records vs literal witnesses
    log = (D / "banked_20261221_t10pairing_50874508993.log").read_text()
    recs = [(int(p), int(r)) for p, r in
            re.findall(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=", log, re.M)]
    assert len(recs) == 9442 and len(set(recs)) == 9442
    assert "paired0=9442 skipped=0" in log and "EXIT:0" in log
    agg = Counter(p for p, _ in recs)
    assert wit == [(p, 1, p, agg[p]) for p in sorted(agg)], "witness mismatch"
    assert sum(w[3] for w in wit) == 9442 and len(wit) == 5934
    export = json.loads((D / "t10_selmer_fast_v3.json").read_text())
    S = export["descentPrimes"]
    assert export["degree"] == 19 and S == [2, 3, 3253, 346501,
                                             17594986063, 58665747109]
    for p, r in recs:  # g(r)=0 mod p, g=x^19+4(x^18+...+1); p not in S
        assert p not in S and 0 <= r < p
        assert (pow(r, 19, p) + 4 * sum(pow(r, i, p) for i in range(19))) % p == 0
    assert all(is_prime(p) and 2 <= p <= 100000 for p in agg)
    # checkWitnessValid, exact: 2<=p, 1<=m, 1<=mult, alphaNorm=p
    assert all(2 <= p and m >= 1 and mult >= 1 and a == p
               for p, m, a, mult in wit)
    print("witnesses=PASS entries=5934 mult_sum=9442 records=9442 "
          "distinct_pr=9442 prime=1 not_in_S=1 g_r_mod_p=0 valid=1 "
          "alpha_exact=swarm98_cited_not_redone")

    # step function / pole / arch, exact
    M, h = fields["M"], Fraction(fields["h_num"], fields["h_den"])
    g = [min(i + 1, min(131 - i, 55)) for i in range(M)]
    autocorr = [sum(g[i] * g[i + k] for i in range(M) if i + k < M)
                for k in range(M + 2)]
    R0 = autocorr[0]
    assert (R0, sum(g)) == (177485, 4235)
    f_rat = [Fraction(a, R0) for a in autocorr]

    def f_step_rat(x):
        if x < 0:
            return Fraction(0)
        t = x / h
        k = t.numerator // t.denominator
        th = t - k
        fk1 = f_rat[k + 1] if k + 1 < len(f_rat) else Fraction(0)
        return (1 - th) * f_rat[k] + th * fk1

    pole = (2 * h * sum(g) ** 2) / (fields["d"] * R0)
    assert pole == Fraction(46585, 29504)
    m1 = 19 * Fraction(24675, 10000) + Fraction(13863, 10000)
    m2 = 19 * Fraction(42072, 10000) + Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    print(f"R0={R0} sum_g={sum(g)} pole={pole}={dec(pole)} "
          f"archUpper={dec(arch)} f1={dec(f_rat[1], 9)}")

    # logDK upper: exact comparison against logNatUpper(|disc|,12);
    # soundness of logNatUpper as log bound is owed (LogSound L3.5).
    disc = abs(int(export["fieldDisc"]))
    assert disc == 305001524786371789870011466344300544
    log_dk = Fraction(fields["logDK_num"], fields["logDK_den"])
    lu, ll = log_nat_upper(disc, 12), log_nat_lower(disc, 12)
    assert ll < lu <= log_dk and log_dk - ll < Fraction(1, 100000)
    print(f"logDKUpper={dec(log_dk)} logNatBracket=[{dec(ll)},{dec(lu)}] "
          f"bracket_width_lt=1e-5 soundness_owed=LogSound_L3.5")

    # certWeightLower, exact (witnessTermLower per frozen def, m=1)
    terms = fields["logTerms"]
    weight, weight_sub = Fraction(0), Fraction(0)
    for p, m, _a, mult in wit:
        lb, ub = log_nat_lower(p, terms), log_nat_upper(p, terms)
        assert lb < ub
        f_min = max(Fraction(0), min(f_step_rat(m * lb), f_step_rat(m * ub)))
        term = (4 * mult * lb / (p ** m + 1)) * f_min
        weight += term
        if p <= 20000:
            weight_sub += term
    frozen_ceiling = log_dk + pole + arch
    corrected = log_dk - 19 * C_LOWER - 1 + pole + arch
    print(f"certWeightLower={dec(weight)} exact_num_digits="
          f"{len(str(weight.numerator))} den_digits={len(str(weight.denominator))}")
    print(f"poitouCeilingUpper_frozen={dec(frozen_ceiling)} "
          f"gap_ceiling_minus_weight={dec(frozen_ceiling - weight)}")
    print(f"correctedCeilingUpper={dec(corrected)} "
          f"margin_weight_minus_corrected={dec(weight - corrected)}")
    print(f"subset_p_le_20000 entries={sum(1 for w in wit if w[0] <= 20000)} "
          f"W={dec(weight_sub)} margin_vs_corrected={dec(weight_sub - corrected)}")

    # frozen checker outcome, exact: validity true, margin decide false
    check = (0 < M and 0 < R0 and frozen_ceiling < weight)
    assert check is False and weight < frozen_ceiling
    assert corrected < weight and corrected < weight_sub
    print("checkBDDFMargin_frozen=False_exact "
          "corrected_margin_positive=1_exact")
    print("RESULT lane117_poitou_t10 cert_literal=1 entries=5934 "
          "mult_sum=9442 W_m1=32.252653 frozen_ceiling=83.417641 "
          "frozen_gap=-51.164988 checkBDDFMargin=0 "
          "corrected_ceiling=23.365641 corrected_margin=+8.887011 "
          "subset20000_margin=+3.274905 lean_checked=0 "
          "delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
