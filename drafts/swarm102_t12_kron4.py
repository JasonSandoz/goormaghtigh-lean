#!/usr/bin/env python3
"""swarm102: t12 den2 kronecker x4 recheck (spec swarm101 S4).

Streaming, one shard at a time, reusing drafts/t12_reduced_convert.py
derive()/parse logic exactly. Per record: A=2*alpha, B=2*alpha'
(sign=-N(alpha)/p), Q=23*maxAbs(A)*maxAbs(B) [=4x swarm100 quantity],
kron_fail_den2 iff Q>=2^127; pack_fail_X iff maxAbs(X)>=2^63.
Counts raw (all 148992) and scored (minus S p=1677323).
Writes drafts/t12_reduced/kron4_stats.json. delta_paid=0 grh=1.
"""
import gzip, json, sys, time
from collections import Counter
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from t12_reduced_convert import (  # noqa: E402
    EXPECTED_SHARD_RECORDS, EXPECTED_TOTAL, N, REC_RE, S_PRIME,
    derive, parse_gp_poly, reduce_mod_g_int, self_test)

KRON_LIMIT = 1 << 127
PACK_LIMIT = 1 << 63


def floor_log2_ratio(num, den):
    """floor(log2(num/den)) for num,den>0, exact."""
    e = num.bit_length() - den.bit_length()
    if e >= 0:
        if num < (den << e):
            e -= 1
    elif (num << (-e)) < den:
        e -= 1
    return e


def den2_self_test():
    # p=3, alpha=z+1, sign=+1, alpha' alternating -1/-3 (swarm101 S2).
    d = derive(3, [Fraction(1), Fraction(1)])
    assert d["sign"] == 1 and d["den"] == 1 and d["denp"] == 1, d
    A = [2 * v for v in d["A"]]          # 2*alpha
    B = [2 * v for v in d["B"]]          # 2*alpha'
    def prod_red(X, Y):
        prod = [0] * (2 * N - 1)
        for i, a in enumerate(X):
            if a:
                for j, b in enumerate(Y):
                    if b:
                        prod[i + j] += a * b
        return reduce_mod_g_int(prod)
    target = [4 * 1 * 3] + [0] * (N - 1)          # 4*sign*p
    assert prod_red(A, B) == target
    # den2 mutations must reject: A_x2, B_sign_flip, forgotten factor 4.
    assert prod_red([2 * v for v in A], B) != target
    assert prod_red(A, [-v for v in B]) != target
    assert prod_red(A, B) != [1 * 3] + [0] * (N - 1)
    print("SELFTEST swarm102 den2 p3_sign=1 AB=4signp_ok=1 "
          "mutations_rejected=3 (A_x2,B_sign_flip,forgot_factor4)",
          flush=True)


def main():
    t0 = time.time()
    self_test()
    den2_self_test()
    c = Counter()
    hist_q = Counter()        # floor_log2(Q), scored
    hist_q_raw = Counter()
    hist_margin = Counter()   # floor_log2(2^127/Q), scored
    den_dist, denp_dist = Counter(), Counter()
    per_shard = []
    seen = set()
    s_record = None
    pack_b_scored, kron_scored = [], []
    max_q = None              # (num, den, p, r)
    max_a2 = max_b2 = None    # (num, den, p, r) value=num/den
    examples = {"parse_fail": [], "norm_fail": []}

    for shard in range(16):
        path = HERE / "t12_reduced" / f"shard{shard:02d}.reduced.txt.gz"
        sc = Counter()
        ts = time.time()
        with gzip.open(path, "rt") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                sc["records"] += 1
                m = REC_RE.match(line)
                if not m:
                    sc["parse_fail"] += 1
                    continue
                p, r = int(m.group(1)), int(m.group(2))
                key = (p << 32) | r
                if key in seen:
                    sc["dupes"] += 1
                else:
                    seen.add(key)
                try:
                    coeffs = parse_gp_poly(m.group(3))
                except Exception as e:
                    sc["parse_fail"] += 1
                    if len(examples["parse_fail"]) < 5:
                        examples["parse_fail"].append(
                            {"p": p, "r": r, "reason": str(e)[:80]})
                    continue
                if len(coeffs) > N:
                    sc["degree_gt_22"] += 1
                    from t12_reduced_convert import lcm_den
                    den0 = lcm_den(coeffs)
                    coeffs = [Fraction(v, den0) for v in
                              reduce_mod_g_int(
                                  [int(v * den0) for v in coeffs])]
                coeffs = coeffs + [Fraction(0)] * (N - len(coeffs))
                d = derive(p, coeffs)
                den, denp, sign = d["den"], d["denp"], d["sign"]
                den_dist[den] += 1
                if sign is None:
                    sc["norm_fail"] += 1
                    if len(examples["norm_fail"]) < 5:
                        examples["norm_fail"].append({"p": p, "r": r})
                    continue
                denp_dist[denp] += 1
                sc["derived"] += 1
                scored = (p != S_PRIME)
                sc["sign_plus" if sign > 0 else "sign_minus"] += 1
                if scored:
                    sc["sign_plus_scored" if sign > 0
                       else "sign_minus_scored"] += 1
                max_a = max(abs(v) for v in d["A"])   # den*alpha
                max_b = max(abs(v) for v in d["B"])   # denp*alpha'
                # A=2a, B=2a': maxAbs(A)=2*max_a/den etc.
                pack_a = 2 * max_a >= PACK_LIMIT * den
                pack_b = 2 * max_b >= PACK_LIMIT * denp
                pack_b_orig = max_b >= PACK_LIMIT * denp
                # Q = 23*(2 max_a/den)*(2 max_b/denp)
                q_num, q_den = 23 * 4 * max_a * max_b, den * denp
                kron = q_num >= KRON_LIMIT * q_den
                kron_orig = q_num >= 4 * KRON_LIMIT * q_den
                e = floor_log2_ratio(q_num, q_den)
                hist_q_raw[e] += 1
                for name, val in (("pack_fail_A", pack_a),
                                  ("pack_fail_B", pack_b),
                                  ("pack_fail_B_orig", pack_b_orig),
                                  ("kron_fail_den2", kron),
                                  ("kron_fail_orig", kron_orig)):
                    if val:
                        sc[name] += 1
                        if scored:
                            sc[name + "_scored"] += 1
                if scored:
                    sc["scored"] += 1
                    hist_q[e] += 1
                    hist_margin[floor_log2_ratio(
                        KRON_LIMIT * q_den, q_num)] += 1
                    if pack_b:
                        pack_b_scored.append(
                            {"p": p, "r": r, "shard": shard})
                    if kron and len(kron_scored) < 200:
                        kron_scored.append(
                            {"p": p, "r": r, "shard": shard,
                             "floor_log2_Q": e})
                    if max_q is None or q_num * max_q[1] > max_q[0] * q_den:
                        max_q = (q_num, q_den, p, r)
                    if max_a2 is None or (2 * max_a) * max_a2[1] > \
                            max_a2[0] * den:
                        max_a2 = (2 * max_a, den, p, r)
                    if max_b2 is None or (2 * max_b) * max_b2[1] > \
                            max_b2[0] * denp:
                        max_b2 = (2 * max_b, denp, p, r)
                else:
                    s_record = {"shard": shard, "p": p, "r": r,
                                "sign": sign, "den": den, "denp": denp,
                                "pack_fail_A": int(pack_a),
                                "pack_fail_B": int(pack_b),
                                "kron_fail_den2": int(kron),
                                "floor_log2_Q": e}
        c.update(sc)
        per_shard.append({"shard": shard,
                          "elapsed_sec": round(time.time() - ts, 1),
                          **dict(sc)})
        print(f"SHARD {shard} records={sc['records']} "
              f"scored={sc['scored']} sign_plus={sc['sign_plus']} "
              f"pack_fail_B_scored={sc['pack_fail_B_scored']} "
              f"kron_fail_den2_scored={sc['kron_fail_den2_scored']} "
              f"elapsed_sec={time.time()-ts:.1f}", flush=True)

    elapsed = time.time() - t0
    ok = (c["records"] == EXPECTED_TOTAL
          and [s["records"] for s in per_shard]
              == EXPECTED_SHARD_RECORDS
          and c["scored"] == EXPECTED_TOTAL - 1
          and c["parse_fail"] == 0 and c["norm_fail"] == 0
          and c["dupes"] == 0
          and c["sign_plus"] == 74379 and c["sign_minus"] == 74613
          and c["pack_fail_A_scored"] == 0
          and c["pack_fail_B_scored"] in (91, 92)
          and s_record is not None)
    def frac(t):
        v = Fraction(t[0], t[1])
        return {"value": str(v.numerator) if v.denominator == 1
                else f"{v.numerator}/{v.denominator}",
                "floor_log2": floor_log2_ratio(t[0], t[1]),
                "p": t[2], "r": t[3]}
    stats = {
        "spec": "drafts/swarm101_t12_den2_checker_spec.md S4",
        "kernel": "python-streaming",
        "elapsed_sec": round(elapsed, 1),
        "records": c["records"], "scored": c["scored"],
        "s_dropped": 1 if s_record else 0, "s_record": s_record,
        "parse_fail": c["parse_fail"], "norm_fail": c["norm_fail"],
        "dupes": c["dupes"], "derived": c["derived"],
        "degree_gt_22": c["degree_gt_22"],
        "sign_plus": c["sign_plus"], "sign_minus": c["sign_minus"],
        "sign_plus_scored": c["sign_plus_scored"],
        "sign_minus_scored": c["sign_minus_scored"],
        "den_dist": {str(k): v for k, v in sorted(den_dist.items())},
        "denp_dist": {str(k): v for k, v in sorted(denp_dist.items())},
        "pack_fail_A": c["pack_fail_A"],
        "pack_fail_A_scored": c["pack_fail_A_scored"],
        "pack_fail_B": c["pack_fail_B"],
        "pack_fail_B_scored": c["pack_fail_B_scored"],
        "pack_fail_B_orig": c["pack_fail_B_orig"],
        "pack_fail_B_orig_scored": c["pack_fail_B_orig_scored"],
        "kron_fail_den2": c["kron_fail_den2"],
        "kron_fail_den2_scored": c["kron_fail_den2_scored"],
        "kron_fail_orig": c["kron_fail_orig"],
        "kron_fail_orig_scored": c["kron_fail_orig_scored"],
        "hist_floor_log2_Q_scored": {
            str(k): v for k, v in sorted(hist_q.items())},
        "hist_floor_log2_Q_raw": {
            str(k): v for k, v in sorted(hist_q_raw.items())},
        "hist_floor_log2_margin_scored": {
            str(k): v for k, v in sorted(hist_margin.items())},
        "max_Q_scored": frac(max_q),
        "maxabs_A_scored": frac(max_a2),
        "maxabs_B_scored": frac(max_b2),
        "pack_fail_B_scored_records": pack_b_scored,
        "kron_fail_den2_scored_examples": kron_scored,
        "examples": examples,
        "per_shard": per_shard,
        "ok": int(ok), "delta_paid": 0, "grh": 1,
    }
    out = HERE / "t12_reduced" / "kron4_stats.json"
    out.write_text(json.dumps(stats, indent=1) + "\n")
    print(f"RESULT t12_kron4 records={c['records']} scored={c['scored']} "
          f"s_dropped={stats['s_dropped']} "
          f"sign_plus={c['sign_plus']} sign_minus={c['sign_minus']} "
          f"sign_plus_scored={c['sign_plus_scored']} "
          f"sign_minus_scored={c['sign_minus_scored']} "
          f"pack_fail_A_scored={c['pack_fail_A_scored']} "
          f"pack_fail_B={c['pack_fail_B']} "
          f"pack_fail_B_scored={c['pack_fail_B_scored']} "
          f"kron_fail_den2={c['kron_fail_den2']} "
          f"kron_fail_den2_scored={c['kron_fail_den2_scored']} "
          f"kron_fail_orig={c['kron_fail_orig']} "
          f"parse_fail={c['parse_fail']} norm_fail={c['norm_fail']} "
          f"dupes={c['dupes']} elapsed_sec={elapsed:.1f} "
          f"delta_paid=0 grh=1", flush=True)
    print(f"EXIT:{0 if ok else 1}", flush=True)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
