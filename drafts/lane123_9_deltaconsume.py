#!/usr/bin/env python3
"""lane123-9 delta consumption: t14 exact cert-shape pricing + S-witness need.

Slice choice: t10 = lane2 (hC redispatch), t11/C13 = lane3 (chunked).
Next slices t12/t14/t15/t16 all have incl-S load-bearing margins
(lane118_poitou table), so none can pass checkBDDFMargin with
principal-only witnesses. t14 is most-ready: alpha records in-repo
(32 banked shards, 348145 records), plateau A=B_taper=32.5 = C13
shape (M=195,h=1/2,H=65), S ideals enumerated (swarm120: 9 odd
ideals Q=3,9,729x4,487x2,237169; p=2 + huge S omitted, lower bound).
t12/t15/t16 alpha records are artifact-only / partial in-repo.

This checker replicates the Lean checker arithmetic exactly
(Fraction, lane119 slice_math form): witnessTermLower m=1,
logNatLower/Upper 8 terms, fStep endpoint-min, FP scale 2^20,
corrected ceiling logDKUpper - n*3108/1000 - r1 + pole + arch.
S witnesses enter as m=1 terms at norm Q (dropping m>=2: loss
priced in md; m>=2 entries would need w5 disjointness weakening).
Alpha not re-verified here (banked verifier PASS, swarm120 caveat:
shards1-31 per-shard W lines not banked). delta_paid=0 regardless.
"""
import hashlib, json, re, sys, time
from collections import Counter
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
S = 2 ** 20
CFG = dict(n=27, B=5, d=64, ker=6, t=14, M=195, H=65, h_num=1, h_den=2)
S_FIN = [2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]
# (Q, mult) aggregated S-ideal witnesses, swarm120_t14_ws_scorer:
# p=3: Q=3,9,729x4 ; p=487: Q=487x2 (e=1,2), 237169 ; f=22 omitted.
S_WIT = [(3, 1), (9, 1), (729, 4), (487, 2), (237169, 1)]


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
    fn = atanh_upper if upper else atanh_lower
    return a * fn(Fraction(1, 3), terms) + fn(Fraction(p - pow2, p + pow2), terms)


def main():
    t0 = time.time()
    agg, seen, tot = Counter(), set(), 0
    shard_counts = []
    for i in range(32):
        txt = (D / f"banked_t14_shard{i}" / "slot.log").read_text(errors="ignore")
        assert "EXIT:0" in txt, i
        recs = [(int(p), int(r)) for p, r in
                re.findall(r"^PAIRED p=(\d+) r=(\d+) e=0 alpha=", txt, re.M)]
        shard_counts.append(len(recs))
        tot += len(recs)
        for p, r in recs:
            assert p not in S_FIN and p <= 5_000_000, (p, i)
            assert (p, r) not in seen, (p, r)
            seen.add((p, r))
            agg[p] += 1
    assert tot == 348145, tot
    print(f"records={tot} entries={len(agg)} dupes=0 pmax={max(agg)} "
          f"shard0={shard_counts[0]} parse_s={time.time()-t0:.1f}", flush=True)

    export = json.loads((D / "t14_selmer_fast_v3.json").read_text())
    assert (export["degree"], export["kerDimUpper"], export["descentPrimes"]) == \
        (27, 6, S_FIN)
    disc = abs(int(export["fieldDisc"]))
    M, H = CFG["M"], CFG["H"]
    h = Fraction(CFG["h_num"], CFG["h_den"])
    g = [min(i + 1, min(M - i, H)) for i in range(M)]
    R0 = sum(x * x for x in g)
    autoc = [sum(g[i] * g[i + k] for i in range(M - k)) for k in range(M + 1)]
    f_rat = [Fraction(a, R0) for a in autoc] + [Fraction(0)]

    def f_step(x):
        if x < 0:
            return Fraction(0)
        t = x / h
        k = t.numerator // t.denominator
        th = t - k
        fk = f_rat[k] if k < len(f_rat) else Fraction(0)
        fk1 = f_rat[k + 1] if k + 1 < len(f_rat) else Fraction(0)
        return (1 - th) * fk + th * fk1

    lu = log_nat(disc, 12, True)
    log_dk_num = -((-lu * 10 ** 6).numerator // (lu * 10 ** 6).denominator)
    log_dk = Fraction(log_dk_num, 10 ** 6)
    assert log_nat(disc, 12, False) < lu <= log_dk
    pole = (2 * h * sum(g) ** 2) / (CFG["d"] * R0)
    m1 = CFG["n"] * Fraction(24675, 10000) + Fraction(13863, 10000)
    m2 = CFG["n"] * Fraction(42072, 10000) + Fraction(32899, 10000)
    arch = (1 - f_rat[1]) * (m1 / h + m2 / h ** 2)
    ceiling = log_dk - CFG["n"] * Fraction(3108, 1000) - 1 + pole + arch
    c_fp = -((-S * ceiling).numerator // (S * ceiling).denominator)
    print(f"logDK_num={log_dk_num} ceiling={float(ceiling):.6f} C_fp={c_fp} "
          f"pole={float(pole):.6f} arch={float(arch):.6f}", flush=True)

    def fp_term(p, mult):
        lb, ub = log_nat(p, 8, False), log_nat(p, 8, True)
        f_min = max(Fraction(0), min(f_step(lb), f_step(ub)))
        term = (4 * mult * lb / (p + 1)) * f_min
        return (S * term).numerator // (S * term).denominator

    s_fp_list = [(q, mult, fp_term(q, mult)) for q, mult in S_WIT]
    s_fp = sum(v for _, _, v in s_fp_list)
    print(f"S_witnesses={s_fp_list} S_fp={s_fp} S_margin={s_fp/S:.6f}", flush=True)

    w_fp_list, cum = [], 0
    price = {}
    for idx, p in enumerate(sorted(agg), 1):
        v = fp_term(p, agg[p])
        w_fp_list.append(v)
        cum += v
        for target in (0, S):
            if target not in price and cum + s_fp - c_fp > target:
                price[target] = (idx, p, cum)
        if idx % 50000 == 0:
            print(f"  entries_done={idx} cum_fp={cum} elapsed_s={time.time()-t0:.1f}",
                  flush=True)
    w_fp = sum(w_fp_list)
    total_fp = w_fp + s_fp
    print(f"W_fp_principal={w_fp} ({w_fp/S:.6f}) total_fp={total_fp} "
          f"({total_fp/S:.6f}) fp_margin={(total_fp-c_fp)/S:.6f} "
          f"scaled_margin={total_fp-c_fp}", flush=True)
    print(f"excl_S_fp_margin={(w_fp-c_fp)/S:.6f} (must be <0: S load-bearing)")
    for target, label in ((0, "margin>0"), (S, "margin>1")):
        if target in price:
            idx, p, c = price[target]
            print(f"prefix_{label}: entries={idx} p_max={p} "
                  f"principal_fp={c} scaled_margin={c+s_fp-c_fp}")
        else:
            print(f"prefix_{label}: UNREACHABLE full_scaled_margin={total_fp-c_fp}")
    # mutations, all must fail the margin clause
    mut = {
        "drop_S": w_fp - c_fp,
        "ceiling_plus_2": total_fp - c_fp - 2 * S,
        "S_mult_collapsed": w_fp + sum(fp_term(q, 1) for q, _ in S_WIT) - c_fp,
    }
    for name, v in mut.items():
        print(f"mutation_{name}: scaled_margin={v} rejected={v <= 0}")
    assert total_fp > c_fp and w_fp < c_fp
    assert mut["drop_S"] <= 0 and mut["ceiling_plus_2"] <= 0
    print(f"RESULT lane123_9_deltaconsume slice=t14 records={tot} "
          f"entries={len(agg)} dupes=0 ceiling={float(ceiling):.6f} "
          f"C_fp={c_fp} W_fp_principal={w_fp} S_fp={s_fp} "
          f"fp_margin={(total_fp-c_fp)/S:.6f} scaled_margin={total_fp-c_fp} "
          f"excl_S_fp_margin={(w_fp-c_fp)/S:.6f} "
          f"prefix_gt0_entries={price[0][0]} prefix_gt0_pmax={price[0][1]} "
          f"prefix_gt1_entries={price.get(S,(0,0))[0]} prefix_gt1_pmax={price.get(S,(0,0))[1]} "
          f"logDK_num={log_dk_num} alpha_reverified=0 delta_paid=0 "
          f"poitou_owed=1 grh=1 closes=0 elapsed_s={time.time()-t0:.1f}")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
