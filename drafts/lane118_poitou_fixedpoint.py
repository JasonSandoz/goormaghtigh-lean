#!/usr/bin/env python3
"""lane118 Poitou ceiling fix + fixed-point checker prototype.

Scope: drafts/lane118_poitou_* only. No git, no Lean, no dispatch.
Reads (sha256-pinned) drafts/lane117_poitou_t10.lean literal and
drafts/PoitouBDDFCert.lean (to pin the defective ceiling text).

Defect: PoitouBDDFCert.lean:571-574 poitouCeilingUpper =
  logDKUpper + poleTerm + archUpper
omits -n*(gamma+log(4pi)) - r1, present in linkage aPin
(PoitouLinkage.lean:246-252, as -1 at r1=1), BDF08 eq.(16)/(20)
(swarm110), swarm106 derivation, and every Python scorer ceiling.

Prototype checker (mirrors the proposed Lean patch exactly):
  scale S = 2^20
  W_fp  = sum_w floor(S * witnessTermLower w)      (integer foldl)
  C_fp  = ceil (S * correctedCeilingUpper)         (integer)
  check = C_fp < W_fp
Soundness (no float anywhere in the decision):
  correctedCeiling <= C_fp/S < W_fp/S <= certWeightLower,
  because ceil(x) >= x and floor(x) <= x termwise. Strictness is
  inherited from the integer <. Completeness loss is explicit:
  W_fp/S > W - entries/S and C_fp/S < ceiling + 1/S, so the check
  passes whenever exact margin > (entries+1)/S.
witnessTermLower / pole / arch / log bounds replicate the frozen
Lean definitions over fractions.Fraction exactly (as lane117).
Per-witness terms are floored BEFORE summation, so no cross-witness
denominator ever forms (lane117: exact sum denominator 304,792
digits; here every intermediate is one witness term, floored to an
integer <= ~2^23, sum < 2^36).
"""
import hashlib, math, re, sys, time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
PINNED = {
    "lane117_poitou_t10.lean":
        "39df3501df0d635821f2d9017242b07f26fc0106c05cdeab058a11ea4d179a26",
    "PoitouBDDFCert.lean":
        "5e38d819018a87ae75f78c44d326fbdeb8b7a4f2cf33f7e994f5bce1c6935e68",
    "PoitouLinkage.lean": None,  # sha printed, text-pinned below
}
S = 2 ** 20
C_LOWER = Fraction(3108, 1000)  # <= gamma+log(4pi)=3.1082399118...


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


# ---- exact replication of frozen PoitouBDDFCert definitions ----
def atanh_lower(u, terms):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / (
        (2 * terms + 1) * (1 - u2))


def log_nat(p, terms, upper):
    if p <= 1:
        return Fraction(0)
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    f = atanh_upper if upper else atanh_lower
    return a * f(Fraction(1, 3), terms) + f(
        Fraction(p - pow2, p + pow2), terms)


def main():
    t0 = time.time()
    for name, want in PINNED.items():
        got = hashlib.sha256((D / name).read_bytes()).hexdigest()
        print(f"sha256 {name} {got}")
        if want is not None:
            assert got == want, (name, got, want)
    cert_src = (D / "PoitouBDDFCert.lean").read_text()
    # pin the defect text verbatim (lines 569-574 shape)
    assert ("def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=\n"
            "  cert.logDKUpper\n"
            "    + poleTerm cert.M cert.g cert.stepH cert.d\n"
            "    + archUpper cert.M cert.g cert.stepH cert.n cert.r1"
            ) in cert_src
    assert "3108" not in cert_src and "eulerMascheroni" not in cert_src
    link_src = (D / "PoitouLinkage.lean").read_text()
    assert ("aPin : A = Real.log |(discK : ℝ)| -\n"
            "      (cert.n : ℝ) * (Real.eulerMascheroniConstant +\n"
            "        Real.log (4 * Real.pi)) - 1 +") in link_src
    print("defect_text_pinned=PASS ceiling_omits=-n*(gamma+log4pi)-r1 "
          "aPin_has_term=1")

    lean = (D / "lane117_poitou_t10.lean").read_text()
    wit = [(int(p), int(m), int(mult)) for p, m, _a, mult in re.findall(
        r"\{ p := (\d+), m := (\d+), alphaNorm := (\d+), "
        r"kind := WitnessKind\.principal, mult := (\d+) \}", lean)]
    assert len(wit) == 5934 and sum(w[2] for w in wit) == 9442
    n, r1, d, M, log_terms = 19, 1, 64, 131, 8
    log_dk = Fraction(81705625, 1000000)
    h = Fraction(1, 2)
    g = [min(i + 1, min(131 - i, 55)) for i in range(M)]
    autocorr = [sum(g[i] * g[i + k] for i in range(M) if i + k < M)
                for k in range(M + 2)]
    R0 = autocorr[0]
    assert R0 == 177485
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
    frozen = log_dk + pole + arch
    corrected = log_dk - n * C_LOWER - r1 + pole + arch
    shift = frozen - corrected
    assert shift == n * C_LOWER + r1 == Fraction(60052, 1000)
    print(f"pole={dec(pole)} archUpper={dec(arch)} "
          f"frozen_ceiling={dec(frozen)} corrected_ceiling={dec(corrected)} "
          f"shift_nC_plus_r1={dec(shift)}")

    # per-witness exact terms, floored to fixed point before summing
    terms = []
    max_num_digits = max_den_digits = 0
    for p, m, mult in wit:
        lb = log_nat(p, log_terms, False)
        ub = log_nat(p, log_terms, True)
        f_min = max(Fraction(0), min(f_step(m * lb), f_step(m * ub)))
        term = (4 * mult * lb / (p ** m + 1)) * f_min
        terms.append((p, mult, term))
        max_num_digits = max(max_num_digits, len(str(term.numerator)))
        max_den_digits = max(max_den_digits, len(str(term.denominator)))
    print(f"per_witness_term_max_digits num={max_num_digits} "
          f"den={max_den_digits} (vs exact-sum den 304792, lane117)")

    def check_fp(witness_terms, ceiling):
        """The proposed Lean check, integer-only decision."""
        w_fp = sum(math.floor(S * t) for _p, _m, t in witness_terms)
        c_fp = math.ceil(S * ceiling)
        return c_fp < w_fp, w_fp, c_fp

    ok, w_fp, c_fp = check_fp(terms, corrected)
    entries = len(terms)
    loss_bound = Fraction(entries + 1, S)
    # exact margin for cross-check only (huge-denominator sum, python)
    w_exact = sum(t for _p, _m, t in terms)
    margin_exact = w_exact - corrected
    margin_fp = Fraction(w_fp - c_fp, S)
    assert ok and margin_fp > 0
    assert margin_exact - loss_bound < margin_fp <= margin_exact
    assert Fraction(w_fp, S) <= w_exact < Fraction(w_fp + entries, S)
    print(f"t10_fixedpoint S=2^20 entries={entries} W_fp={w_fp} "
          f"C_fp={c_fp} W_fp/S={dec(Fraction(w_fp, S))} "
          f"C_fp/S={dec(Fraction(c_fp, S))}")
    print(f"t10 margin_fp={dec(margin_fp)} margin_exact={dec(margin_exact)} "
          f"loss_bound_(entries+1)/S={dec(loss_bound)} "
          f"check_corrected=PASS")

    # subset positive control: p<=20000 (1389 entries, lane117 +3.274905)
    sub = [x for x in terms if x[0] <= 20000]
    ok_sub, w_sub, c_sub = check_fp(sub, corrected)
    assert ok_sub and len(sub) == 1389
    print(f"subset_p_le_20000 entries={len(sub)} "
          f"margin_fp={dec(Fraction(w_sub - c_sub, S))} check=PASS")

    # ---- mutation controls: every one must FAIL the fp check ----
    muts = {}
    # M1 old (frozen) ceiling, same witnesses: the defect itself
    muts["old_frozen_ceiling"] = check_fp(terms, frozen)[0]
    # M2 constant dropped (C=0, keep -r1): partial fix must still fail
    muts["C_zero"] = check_fp(terms, log_dk - r1 + pole + arch)[0]
    # M3 logDKUpper inflated by +10 (falsified discriminant bound)
    muts["logDK_plus_10"] = check_fp(terms, corrected + 10)[0]
    # M4 witnesses truncated to p<=2000 (data loss)
    muts["witnesses_p_le_2000"] = check_fp(
        [x for x in terms if x[0] <= 2000], corrected)[0]
    # M5 mult collapsed to 1 (aggregation dropped: 9442 -> 5934 ideals)
    muts["mult_all_1"] = check_fp(
        [(p, 1, t / mult) for p, mult, t in terms], corrected)[0]
    # M6 n mutated 19 -> 17 in ceiling only (wrong slice degree;
    #    ceiling rises by 2*C=6.216, margin 8.887 -> still passes:
    #    recorded as sensitivity datum, NOT a must-fail control)
    sens_n17 = check_fp(terms, log_dk - 17 * C_LOWER - r1 + pole + arch)
    print(f"sensitivity n=17_in_ceiling check={sens_n17[0]} "
          f"margin_fp={dec(Fraction(sens_n17[1] - sens_n17[2], S))} "
          f"(k1 cert.n=finrank is the guard, not the margin)")
    for name, res in muts.items():
        print(f"mutation {name} check={res} must_fail=1")
        assert res is False, name
    print(f"mutations_rejected={len(muts)}/{len(muts)}")

    # ---- per-slice shift / frozen-vs-corrected accounting ----
    # Banked scorer margins already use the corrected ceiling
    # (swarm105 t10-C13; swarm120 t14; lane114 t15; lane115/116 t16;
    # swarm129 t17/t18/C19 estimates). The Lean-def fix therefore
    # moves NO banked margin; it removes shift=n*C+r1 of spurious
    # ceiling from the frozen Lean def at every slice. Frozen-def
    # margin (illustrative, banked W/ceiling shapes differ from a
    # cert literal) = banked margin - shift_true, C_true display
    # float only, never in a decision above.
    c_true = 0.5772156649015329 + math.log(4 * math.pi)
    slices = [  # t, banked margin, label
        (10, 9.544615, "excl-S all-m plateau (cert m1 step +8.887011)"),
        (11, 3.777349, "excl-S"),
        (12, 2.183851, "incl-S_lb"),
        (13, 8.647360, "C13 excl-S"),
        (14, 2.1440, "incl-S (excl-S -0.8646)"),
        (15, 2.4883, "incl-S"),
        (16, 2.216737, "incl-all-S"),
        (17, -18.27, "incl-all-S est +-1.5 B0=1e6"),
        (18, -25.59, "incl-all-S est +-1.5 B0=1e6"),
        (19, -30.35, "C19 incl-all-S est +-1.5 B0=1e6"),
    ]
    for t, margin, label in slices:
        nn = 2 * t - 1
        sh = nn * c_true + 1
        print(f"slice t{t} n={nn} banked_margin={margin:+.6f} [{label}] "
              f"frozen_def_shift={sh:.3f} "
              f"frozen_def_margin_approx={margin - sh:+.3f} "
              f"corrected_positive={int(margin > 0)}")
    # fixed-point completeness headroom at the tightest slices:
    # loss < (entries+1)/2^20; record counts are upper bounds on
    # aggregated entry counts.
    for t, records, margin in [(12, 148991, 2.183851),
                               (14, 348145, 2.1440),
                               (16, 412437, 2.216737)]:
        print(f"fp_headroom t{t} records<={records} "
              f"loss_bound={dec(Fraction(records + 1, S))} "
              f"margin={margin} headroom_ok="
              f"{int(Fraction(records + 1, S) < Fraction(str(margin)))}")

    print(f"elapsed_s={time.time() - t0:.1f}")
    print("RESULT lane118_poitou_fixedpoint t10_check_corrected_fp=1 "
          f"margin_fp={dec(margin_fp)} margin_exact={dec(margin_exact)} "
          f"loss_bound={dec(loss_bound)} subset20000_check=1 "
          f"mutations_rejected={len(muts)}/{len(muts)} "
          "old_ceiling_check=0 slices_corrected_positive=t10,t11,t12,"
          "C13,t14,t15,t16 slices_still_negative=t17,t18,C19 "
          "lean_checked=0 delta_paid=0 poitou_owed=1 grh=1 closes=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
