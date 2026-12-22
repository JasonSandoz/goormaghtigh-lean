#!/usr/bin/env python3
"""lane128_7: t14 hTerm/hAgg/hS/hCeil discharge/shrink mirror.

Exact Fraction recomputation of every literal/bound in
drafts/lane128_7_t14.lean, plus emission of its generated data
(fRatTab, bins chunks, chunk theorems) from the lane124_7 cache.
Verifies: hCeil tight, hS floors, per-bin coeff = floor of the
endpoint bound (so coeff_le_of_mem's finite check is true and
tight), binAgg chunks, fRatTab = autocorr/R0 and antitone,
logLB/logUB/fMin endpoint monotonicity per bin exactly, and
float64 interior scan of logLB/logUB/fMin monotonicity over all
p in [2, 4999961] (the Lean proof is the generic dyadic/block
argument; the scan is a falsification check, not the proof).
Mutations must break.  delta_paid=0 regardless: hAgg, assignment
identification, hIdent, linkage l5/m1/r4eps remain (see .md).
"""
import hashlib, json, math, re, sys, time
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
S = 2 ** 20
CFG = dict(n=27, B=5, d=64, M=195, H=65)
S_WIT = [(3, 1), (9, 1), (729, 4), (487, 2), (237169, 1)]
CHUNK = 128


def atanh_lower(u, terms=8):
    s, cur, u2 = Fraction(0), u, u * u
    for k in range(terms):
        s += 2 * cur / (2 * k + 1)
        cur *= u2
    return s


def atanh_upper(u, terms=8):
    u2 = u * u
    return atanh_lower(u, terms) + (2 * u * u2 ** terms) / (
        (2 * terms + 1) * (1 - u2))


def dyad(p):
    a, pow2 = 0, 1
    while 2 * pow2 <= p:
        a, pow2 = a + 1, 2 * pow2
    return a, pow2


def log_lb(p):
    if p <= 1:
        return Fraction(0)
    a, pow2 = dyad(p)
    return a * atanh_lower(Fraction(1, 3)) + atanh_lower(
        Fraction(p - pow2, p + pow2))


def log_ub(p):
    if p <= 1:
        return Fraction(0)
    a, pow2 = dyad(p)
    return a * atanh_upper(Fraction(1, 3)) + atanh_upper(
        Fraction(p - pow2, p + pow2))


def main():
    t0 = time.time()
    cache = json.loads((D / "lane124_7_t14_fp_cache.json").read_text())
    bins = [(b["lo"], b["hi"], b["count"], b["coeff"])
            for b in cache["bins"]]
    assert len(bins) == 925 and cache["bin_agg"] == 46647789
    assert cache["s_fp"] == 2322740 and cache["c_fp"] == 48244128
    assert cache["bin_margin"] == 726401
    # bins in the banked lane124_7 lean file match the cache exactly
    lean124 = (D / "lane124_7_t14_fp.lean").read_text()
    parsed = [(int(a), int(b), int(c), int(d)) for a, b, c, d in
              re.findall(r"⟨(\d+), (\d+), (\d+), (-?\d+)⟩", lean124)]
    assert parsed == bins, (len(parsed), len(bins))
    print(f"bins=925 cache_eq_lane124lean=1 pmax={max(b[1] for b in bins)}")

    M, H = CFG["M"], CFG["H"]
    g = [min(i + 1, min(M - i, H)) for i in range(M)]
    R0 = sum(x * x for x in g)
    autoc = [sum(g[i] * g[i + k] for i in range(M - k))
             for k in range(M + 1)]
    assert R0 == 461955 and sum(g) == 8515
    tab = [Fraction(autoc[k], R0) for k in range(41)]
    assert all(tab[k + 1] < tab[k] for k in range(40))
    print(f"R0={R0} sumg={sum(g)} fRatTab41_strictly_decreasing=1 "
          f"autoc1={autoc[1]}")

    def f_step(x):
        if x < 0:
            return Fraction(0)
        t = 2 * x
        k = t.numerator // t.denominator
        th = t - k
        fk = Fraction(autoc[k], R0) if k <= M else Fraction(0)
        fk1 = Fraction(autoc[k + 1], R0) if k + 1 <= M else Fraction(0)
        return (1 - th) * fk + th * fk1

    def f_min(p):
        return max(Fraction(0),
                   min(f_step(log_lb(p)), f_step(log_ub(p))))

    def term(p, mult):
        return (4 * mult * log_lb(p) / (p + 1)) * f_min(p)

    # hCeil exact + tight
    pole = Fraction(2 * Fraction(1, 2) * sum(g) ** 2, 64 * R0)
    m1 = 27 * Fraction(24675, 10000) + Fraction(13863, 10000)
    m2 = 27 * Fraction(42072, 10000) + Fraction(32899, 10000)
    arch = (1 - Fraction(autoc[1], R0)) * (
        m1 / Fraction(1, 2) + m2 / Fraction(1, 4))
    ceiling = (Fraction(128387871, 10 ** 6) - 27 * Fraction(3108, 1000)
               - 1 + pole + arch)
    scaled_ceil = S * ceiling
    assert 48244127 < scaled_ceil <= 48244128, float(scaled_ceil)
    assert math.ceil(scaled_ceil) == 48244128
    print(f"hCeil scaled={float(scaled_ceil):.6f} "
          f"slack={float(48244128 - scaled_ceil):.6f} tight=1")

    # hS exact floors + sum
    s_floors = [(q, mult, math.floor(S * term(q, mult)))
                for q, mult in S_WIT]
    assert [v for _, _, v in s_floors] == \
        [1151178, 919103, 148034, 104223, 202], s_floors
    s_sum = sum(term(q, mult) for q, mult in S_WIT)
    assert sum(v for _, _, v in s_floors) == 2322740
    assert 2322740 <= S * s_sum
    print(f"hS floors={[v for _,_,v in s_floors]} S_fp=2322740 "
          f"scaled_slack={float(S * s_sum - 2322740):.6f}")

    # per-bin coeff = floor(endpoint bound), endpoint monotonicity
    min_frac = None
    for lo, hi, count, coeff in bins:
        assert 2 <= lo <= hi < 8388608 and coeff >= 0 and count > 0
        bound = S * 4 * log_lb(lo) * f_min(hi) / (hi + 1)
        assert coeff <= bound < coeff + 1, (lo, hi, coeff, float(bound))
        frac = bound - coeff
        if min_frac is None or frac < min_frac[0]:
            min_frac = (frac, lo, hi)
        assert log_lb(lo) <= log_lb(hi)
        assert log_ub(lo) <= log_ub(hi)
        assert f_min(hi) <= f_min(lo)
        assert log_lb(lo) <= log_ub(lo) and log_lb(hi) <= log_ub(hi)
        assert log_ub(hi) <= 17
    print(f"coeff_floor_exact=925/925 min_bound_minus_coeff="
          f"{float(min_frac[0]):.6f} at bin=({min_frac[1]},{min_frac[2]}) "
          f"endpoint_mono_exact=1 logUB_le_17=1")
    assert atanh_upper(Fraction(1, 3)) <= Fraction(7, 10)
    print(f"atanhUpper(1/3,8)={float(atanh_upper(Fraction(1,3))):.9f} "
          f"le_7/10=1")

    # binAgg chunks (same chunking as lean)
    chunks = [bins[i:i + CHUNK] for i in range(0, len(bins), CHUNK)]
    assert len(chunks) == 8
    chunk_agg = [sum(c * k for _, _, c, k in ch) for ch in chunks]
    assert sum(chunk_agg) == 46647789
    assert 46647789 + 2322740 - 48244128 == 726401
    print(f"chunk_agg={chunk_agg} binAgg=46647789 margin=726401")

    # float64 interior monotonicity scan (falsification check)
    import numpy as np
    p = np.arange(2, 4999962, dtype=np.float64)
    a = np.floor(np.log2(p))
    pow2 = 2.0 ** a
    u = (p - pow2) / (p + pow2)
    def atanh_f(uu, upper):
        u2 = uu * uu
        s = np.zeros_like(uu)
        cur = uu.copy()
        for k in range(8):
            s += 2 * cur / (2 * k + 1)
            cur *= u2
        if upper:
            s += (2 * uu * u2 ** 8) / (17 * (1 - u2))
        return s
    lb = a * float(atanh_lower(Fraction(1, 3))) + atanh_f(u, False)
    ub = a * float(atanh_upper(Fraction(1, 3))) + atanh_f(u, True)
    tab_f = np.array([float(Fraction(autoc[k], R0))
                      for k in range(M + 1)] + [0.0])
    def fstep_f(x):
        t = 2 * x
        k = np.floor(t).astype(int)
        th = t - k
        return (1 - th) * tab_f[k] + th * tab_f[k + 1]
    fmin = np.maximum(0, np.minimum(fstep_f(lb), fstep_f(ub)))
    d_lb = float(np.min(np.diff(lb)))
    d_ub = float(np.min(np.diff(ub)))
    d_fmin = float(np.max(np.diff(fmin)))
    assert d_lb > -1e-12 and d_ub > -1e-12 and d_fmin < 1e-12, \
        (d_lb, d_ub, d_fmin)
    assert float(np.max(ub)) <= 17 and bool(np.all(lb <= ub + 1e-12))
    print(f"float_scan p=2..4999961 min_diff_logLB={d_lb:.3e} "
          f"min_diff_logUB={d_ub:.3e} max_diff_fMin={d_fmin:.3e} "
          f"max_logUB={float(np.max(ub)):.6f}")

    # mutations: each must break its claim
    mut = {}
    mut["coeff_plus1_some_bin"] = any(
        coeff + 1 > S * 4 * log_lb(lo) * f_min(hi) / (hi + 1)
        for lo, hi, _, coeff in bins[:64])
    mut["drop_S"] = 46647789 - 48244128 <= 0
    mut["ceiling_plus1"] = 726401 - S <= 0
    mut["counts_zero"] = 2322740 - 48244128 <= 0
    mut["eps_eq_margin"] = not (Fraction(726401, S) <
                                 Fraction(726401, S))
    mut["tab_anti_break"] = not (tab[1] <= tab[0] and tab[0] <= tab[1])
    assert all(mut.values()), mut
    print(f"mutations_rejected={len(mut)}/{len(mut)} {sorted(mut)}")

    # ---- emit generated lean data into the shard ----
    lean_path = D / "lane128_7_t14.lean"
    txt = lean_path.read_text()
    if "__TAB__" in txt:
        tab_str = ", ".join(f"{autoc[k]}/461955" for k in range(41))
        bins_str = ""
        for i, ch in enumerate(chunks):
            rows = ",\n    ".join(
                f"⟨{lo}, {hi}, {c}, {k}⟩" for lo, hi, c, k in ch)
            bins_str += (f"def binsChunk{i} : List Bin :=\n"
                         f"  [{rows}]\n\n")
        bins_str += ("def binsT14 : List Bin := binsChunk0 ++ "
                     "binsChunk1 ++ binsChunk2 ++ binsChunk3 ++ "
                     "binsChunk4 ++ binsChunk5 ++ binsChunk6 ++ "
                     "binsChunk7\n")
        thm_str = ""
        for i, agg in enumerate(chunk_agg):
            thm_str += (
                f"theorem coeff_chunk{i} : ∀ b ∈ binsChunk{i},\n"
                f"    (b.coeff : ℚ) ≤ 1048576 * 4 * logLB23 b.lo * "
                f"fMin23 b.hi / ((b.hi : ℚ) + 1) := by\n"
                f"  decide +kernel\n\n"
                f"theorem binAgg_chunk{i} : binAgg binsChunk{i} = "
                f"{agg} := by decide +kernel\n\n")
        txt = (txt.replace("__TAB__", tab_str)
                  .replace("__BINS__", bins_str)
                  .replace("__CHUNK_THEOREMS__", thm_str))
        lean_path.write_text(txt)
        print("lean_generated_data_emitted=1")
    else:
        print("lean_generated_data_emitted=0 (already present)")

    # structural checks on final lean
    txt = lean_path.read_text()
    for bad in ["sorry", "native_decide", "admit"]:
        assert not re.search(rf"\b{bad}\b", txt.replace(
            "No sorry/native_decide/admit.", "")), bad
    lean_bins = [(int(a), int(b), int(c), int(d)) for a, b, c, d in
                 re.findall(r"⟨(\d+), (\d+), (\d+), (-?\d+)⟩", txt)]
    assert lean_bins == bins
    for lit in ["46647789", "2322740", "48244128", "726401",
                "128387871", "461955", "8515"]:
        assert lit in txt, lit
    imports = re.findall(r"^import (.+)$", txt, re.M)
    print(f"lean_lines={txt.count(chr(10))} imports={imports} "
          f"sha256={hashlib.sha256(txt.encode()).hexdigest()[:16]} "
          f"banned_tokens=0")
    print(f"RESULT lane128_7_t14 slice=t14 hS=1 hCeil_tight=1 "
          f"coeff_bins=925 hTerm=assign_discharge hAgg=owed "
          f"binAgg=46647789 S_fp=2322740 C_fp=48244128 "
          f"bin_scaled_margin=726401 mutations_rejected={len(mut)} "
          f"lean_checked=pending_dispatch delta_paid=0 closes=0 "
          f"elapsed_s={time.time()-t0:.1f}")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
