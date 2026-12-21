#!/usr/bin/env python3
"""t12 REDUCED conversion-stats (swarm97 spec S2, swarm100 execute).

Streams drafts/t12_reduced/shard00..15.reduced.txt.gz one shard at a
time (never holds all records; only the (p,r) dedupe set, running
aggregates, capped failure examples). Per record
REDUCED p=<p> r=<r> alpha=<Mod(poly,g24)>:
  * parse alpha coeffs ascending as exact Fractions via
    parse_gp_poly from bddf_prime_witness.py (rational coeffs
    possible; never assume integer coeffs);
  * den = lcm of alpha coeff denominators (den != 1 does not fit
    the Lean Witness shape as-is; counted, never silently repaired);
  * exact derivation: det of the 23x23 multiplication matrix of
    A = den*alpha (Bareiss, augmented with the solve) must satisfy
    |det| = p*den^23 (i.e. |N(alpha)| = p), and alpha' = sign*p/alpha
    from the same fraction-free elimination;
  * SIGN CONVENTION (spec inconsistency, resolved for the concrete
    witness): swarm97 S2.3 writes N(alpha) = sign*p, but S2.4 and
    PoitouGateAndChecker.witnessT12P3 require p=3, alpha=z+1 to
    derive sign=+1 with alpha' alternating -1/-3, whereas
    N(z+1) = -3 exactly (det check in self-test). Both cannot hold.
    This script follows S2.4 / witnessT12P3: sign := -N(alpha)/p,
    alpha' := sign*p/alpha, so alpha*alpha' = sign*p and the p=3
    self-test reproduces witnessT12P3 verbatim. The raw norm sign
    N(alpha)/p is also counted (norm_sign_plus/minus) so the
    convention flip is reversible from the stats alone; |alpha'|,
    pack/kron, den and witness_fit are unaffected by the flip.
  * exact per-record verify: reduceModG(alpha*alpha') = sign*p,
    g24(r) % p = 0, alpha(r) % p = 0;
  * checker-shape stats (PoitouGateAndChecker.lean definitions):
    maxAbs alpha / alpha', packOk failure = any |c| >= 2^63
    (encodeSigned c >= 2^64) in alpha, alpha', or either;
    kronBoundOk failure = 23*maxAbs alpha*maxAbs alpha' >= 2^127;
    floor-log2 histograms of maxAbs alpha / alpha';
  * set-level: (p,r) dupes, p range, r in [0,p), S record
    p=1677323 presence (expected exactly 1, flagged s_dropped=1
    for scoring but still derived and counted here).

Accounting (mutually exclusive buckets, in this priority order):
  records = parse_fail + norm_fail + verify_fail + den_ne_1
          + alphap_nonintegral + witness_fit
where den_ne_1 bucket = derived+verified but den != 1, and
alphap_nonintegral bucket = den == 1 but alpha' non-integral.
Raw counts den_ne_1_raw / alphap_nonintegral_raw (over all derived
records, overlaps included) are reported alongside; the RESULT
line carries both. witness_fit_scored = witness_fit - (1 if the
S record is itself witness-fit else 0).

Kernel: pure-Python exact Bareiss. GP (PARI) is not installed on
this machine (which gp: none), so the spec S2.4 GP fallback is
unavailable; the 512-record benchmark gate (first 512 records of
shard 0, timed in-stream, aggregates retained) prints ms/record
and the projected total before the remaining shards are touched,
and aborts before writing stats if --wall-cap-sec is given and
the projection exceeds it. Self-tests (p=3 witness + mutations)
must pass before any real record is read.

This script emits stats only: no Lean chunks, no converted
witnesses. Nonzero den_ne_1_raw / alphap_nonintegral_raw /
pack_fail / kron_fail blocks Lean chunk generation until main
prices the repair/fallback. delta_paid=0, grh=1 throughout.

Exit: 0 = reconciled, parse_fail=norm_fail=verify_fail=dupes=0,
S count = 1, shard counts match the spec table (den/pack/kron
nonzero is a measured unknown, not an exit failure);
1 = any of those gates failed; 2 = usage / benchmark-cap abort /
self-test failure. RESULT line printed last on every path.
"""
import argparse
import gzip
import json
import math
import re
import sys
import time
from collections import Counter
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bddf_prime_witness import parse_gp_poly  # noqa: E402

N = 23
S_PRIME = 1677323
EXPECTED_SHARD_RECORDS = [11635, 10198, 9942, 9628, 9562, 9364,
                          9082, 9077, 8863, 8826, 8853, 8902,
                          8860, 8665, 8784, 8751]
EXPECTED_TOTAL = 148992
PACK_LIMIT = 1 << 63          # |c| >= 2^63  <=>  encodeSigned c >= 2^64
KRON_LIMIT = 1 << 127         # kronBoundOk: 23*maxA*maxAp < 2^127
REC_RE = re.compile(r"^REDUCED p=(\d+) r=(\d+) alpha=(.+)$")


# ---------- exact arithmetic ----------

def lcm_den(coeffs):
    den = 1
    for c in coeffs:
        den = den * c.denominator // math.gcd(den, c.denominator)
    return den


def reduce_mod_g_int(coeffs):
    """Reduce integer poly (ascending) mod g24 = z^23+4*sum_{i<23} z^i."""
    c = list(coeffs) + [0] * max(0, N - len(coeffs))
    for k in range(len(c) - 1, N - 1, -1):
        if c[k]:
            ck = c[k]
            for i in range(N):
                c[i + k - N] -= 4 * ck
            c[k] = 0
    return c[:N]


def derive(p, coeffs):
    """Exact sign + alpha' for alpha=coeffs (Fractions, len<=N after
    caller reduction). Returns dict with den, A (int coeffs of
    den*alpha), det, sign (None if norm mismatch), alphap
    (list[Fraction] or None). Solves A*Y = den*p (Y = p/alpha) by
    Bareiss fraction-free elimination on [M_A | den*p*e0];
    alpha' = sign*Y. det(M_A) = sign*p*den^N iff N(alpha)=sign*p.
    """
    den = lcm_den(coeffs)
    A = [c.numerator * (den // c.denominator) for c in coeffs] \
        + [0] * (N - len(coeffs))
    # Columns of M_A by repeated multiply-by-z mod g24:
    # z*sum a_i z^i -> [-4*a22, a0-4*a22, ..., a21-4*a22].
    cols = []
    col = A[:]
    for _ in range(N):
        cols.append(col)
        top = col[-1]
        col = [-4 * top] + [v - 4 * top for v in col[:-1]]
    M = [[cols[j][i] for j in range(N)] + [(den * p if i == 0 else 0)]
         for i in range(N)]
    swap_sign = 1
    prev = 1
    for k in range(N - 1):
        if M[k][k] == 0:
            piv = next((i for i in range(k + 1, N) if M[i][k]), None)
            if piv is None:
                return {"den": den, "A": A, "det": 0, "sign": None,
                        "norm_sign": None, "B": None, "denp": None,
                        "singular": True}
            M[k], M[piv] = M[piv], M[k]
            swap_sign = -swap_sign
        Mk = M[k]
        akk = Mk[k]
        tail = Mk[k + 1:]
        for i in range(k + 1, N):
            Mi = M[i]
            aik = Mi[k]
            if aik:
                Mi[k + 1:] = [(a * akk - aik * b) // prev
                              for a, b in zip(Mi[k + 1:], tail)]
            elif akk != prev:
                Mi[k + 1:] = [a * akk // prev for a in Mi[k + 1:]]
            Mi[k] = 0
        prev = akk
    det = swap_sign * M[N - 1][N - 1]
    if abs(det) != p * den ** N:
        return {"den": den, "A": A, "det": det, "sign": None,
                "norm_sign": None, "B": None, "denp": None,
                "singular": False}
    norm_sign = 1 if det > 0 else -1
    sign = -norm_sign  # witnessT12P3 convention; see module docstring
    # Back substitution for Y = p/alpha, alpha' = sign*Y, keeping
    # computed entries as integers X[j] over one common denominator
    # Q = lcm of reduced denominators so far (Q = denp at the end;
    # observed denp = den in {1,2}). Exact for any denp; avoids
    # O(N^2) Fraction ops with minor-sized intermediates.
    X = [0] * N
    Q = 1
    for i in range(N - 1, -1, -1):
        Mi = M[i]
        acc = Mi[N] * Q
        for j in range(i + 1, N):
            if Mi[j]:
                acc -= Mi[j] * X[j]
        denom = Mi[i] * Q
        g = math.gcd(acc, denom)
        num, den_i = acc // g, denom // g
        if den_i < 0:
            num, den_i = -num, -den_i
        new_q = Q * den_i // math.gcd(Q, den_i)
        if new_q != Q:
            scale = new_q // Q
            X = [v * scale for v in X]
            Q = new_q
        X[i] = num * (Q // den_i)
    B = [sign * v for v in X]  # alpha' = B / Q
    return {"den": den, "A": A, "det": det, "sign": sign,
            "norm_sign": norm_sign, "B": B, "denp": Q,
            "singular": False}


def verify_record(p, r, den, A, sign, B, denp):
    """Exact checks; returns list of failure reasons (empty = ok)."""
    fails = []
    if not (0 <= r < p):
        fails.append("r_out_of_range")
    # g24(r) % p: coeffs [4]*23 + [1] ascending, Horner mod p.
    acc = 0
    for c in [1] + [4] * N:
        acc = (acc * r + c) % p
    if acc != 0:
        fails.append("g_r_not_0_mod_p")
    # alpha(r) % p via A = den*alpha (den not divisible by p here
    # is checked by caller classification; A(r)%p==0 is the
    # numerator form of alpha(r)==0 in F_p when p∤den).
    acc = 0
    for a in reversed(A):
        acc = (acc * r + a) % p
    if acc != 0:
        fails.append("alpha_r_not_0_mod_p")
    # reduceModG(alpha*alpha') = sign*p, integer form:
    # A*B reduced = sign*p*den*denp e0, B = denp*alpha'.
    prod = [0] * (2 * N - 1)
    for i, a in enumerate(A):
        if a:
            for j, b in enumerate(B):
                if b:
                    prod[i + j] += a * b
    red = reduce_mod_g_int(prod)
    if red != [sign * p * den * denp] + [0] * (N - 1):
        fails.append("product_not_sign_p")
    return fails


def floor_log2_frac(v):
    """floor(log2(v)) for Fraction v > 0; None for v == 0."""
    if v == 0:
        return None
    e = v.numerator.bit_length() - v.denominator.bit_length()
    # 2^(e-1) < v < 2^(e+1); adjust.
    if e >= 0:
        if v < (1 << e):
            e -= 1
    else:
        if v < Fraction(1, 1 << (-e)):
            e -= 1
    return e


# ---------- self-tests (mandatory, before real records) ----------

P3_ALPHAP = [-1, -3] * 11 + [-1]  # alternating -1/-3, length 23


def self_test():
    """p=3, r=2, alpha=z+1 derives sign=+1 and witnessT12P3 alpha';
    mutations (sign flip, alpha scaled by 2, wrong r) rejected."""
    coeffs = [Fraction(1), Fraction(1)]
    d = derive(3, coeffs)
    assert d["norm_sign"] == -1, d  # N(z+1) = -3 exactly
    assert d["sign"] == 1, d        # witnessT12P3 convention
    assert d["denp"] == 1 and d["B"] == P3_ALPHAP, d
    assert verify_record(3, 2, d["den"], d["A"], 1,
                         d["B"], d["denp"]) == []
    # Mutation 1: sign flip must fail product verification.
    assert verify_record(3, 2, d["den"], d["A"], -1,
                         d["B"], d["denp"]) != []
    # Mutation 2: alpha scaled by 2 must fail the norm requirement.
    d2 = derive(3, [Fraction(2), Fraction(2)])
    assert d2["sign"] is None, d2
    # Mutation 3: wrong r (r=1: alpha(1)=2 != 0 mod 3) must fail.
    assert verify_record(3, 1, d["den"], d["A"], 1,
                         d["B"], d["denp"]) != []
    # Mutation 4: alpha' scaled by 2 must fail product verification.
    assert verify_record(3, 2, d["den"], d["A"], 1,
                         [2 * v for v in d["B"]], d["denp"]) != []
    print("SELFTEST t12_reduced_convert p3_sign=1 p3_alphap_ok=1 "
          "mutations_rejected=4 (sign_flip,alpha_x2,wrong_r,alphap_x2)",
          flush=True)


# ---------- stats aggregation ----------

class Stats:
    def __init__(self):
        self.records = 0
        self.parse_fail = 0
        self.norm_fail = 0
        self.verify_fail = 0
        self.den_ne_1 = 0              # exclusive bucket
        self.alphap_nonintegral = 0    # exclusive bucket (den==1)
        self.witness_fit = 0
        self.derived = 0               # parse ok + norm ok
        self.den_ne_1_raw = 0
        self.alphap_nonintegral_raw = 0
        self.sign_plus = 0
        self.sign_minus = 0
        self.norm_sign_plus = 0
        self.norm_sign_minus = 0
        self.den_dist = Counter()
        self.alphap_den_dist = Counter()
        self.degree_gt_22 = 0
        self.coeff_len_dist = Counter()
        self.r_out_of_range = 0
        self.pack_fail_alpha = 0
        self.pack_fail_alphap = 0
        self.pack_fail = 0             # either, over derived
        self.kron_fail = 0             # over derived
        self.pack_fail_witness_fit = 0
        self.kron_fail_witness_fit = 0
        self.maxabs_alpha = Fraction(0)
        self.maxabs_alpha_at = None    # {p,r}
        self.maxabs_alphap = Fraction(0)
        self.maxabs_alphap_at = None
        self.hist_alpha = Counter()    # floor log2 of maxAbs alpha
        self.hist_alphap = Counter()
        self.examples = {k: [] for k in
                         ("parse_fail", "norm_fail", "verify_fail",
                          "den_ne_1", "alphap_nonintegral",
                          "pack_fail", "kron_fail", "dupe")}
        self.p_min = None
        self.p_max = None

    def example(self, cls, p, r, reason):
        if len(self.examples[cls]) < 5:
            self.examples[cls].append({"p": p, "r": r, "reason": reason})

    def merge(self, o):
        for k in ("records", "parse_fail", "norm_fail", "verify_fail",
                  "den_ne_1", "alphap_nonintegral", "witness_fit",
                  "derived", "den_ne_1_raw", "alphap_nonintegral_raw",
                  "sign_plus", "sign_minus", "norm_sign_plus",
                  "norm_sign_minus", "degree_gt_22",
                  "r_out_of_range", "pack_fail_alpha",
                  "pack_fail_alphap", "pack_fail", "kron_fail",
                  "pack_fail_witness_fit", "kron_fail_witness_fit"):
            setattr(self, k, getattr(self, k) + getattr(o, k))
        self.den_dist.update(o.den_dist)
        self.alphap_den_dist.update(o.alphap_den_dist)
        self.coeff_len_dist.update(o.coeff_len_dist)
        self.hist_alpha.update(o.hist_alpha)
        self.hist_alphap.update(o.hist_alphap)
        if o.maxabs_alpha > self.maxabs_alpha:
            self.maxabs_alpha = o.maxabs_alpha
            self.maxabs_alpha_at = o.maxabs_alpha_at
        if o.maxabs_alphap > self.maxabs_alphap:
            self.maxabs_alphap = o.maxabs_alphap
            self.maxabs_alphap_at = o.maxabs_alphap_at
        for cls, exs in o.examples.items():
            for e in exs:
                self.example(cls, e["p"], e["r"], e["reason"])
        if o.p_min is not None:
            self.p_min = o.p_min if self.p_min is None else min(
                self.p_min, o.p_min)
            self.p_max = o.p_max if self.p_max is None else max(
                self.p_max, o.p_max)

    def to_json(self):
        def frac_str(v):
            return (str(v.numerator) if v.denominator == 1
                    else f"{v.numerator}/{v.denominator}")
        return {
            "records": self.records,
            "parse_fail": self.parse_fail,
            "norm_fail": self.norm_fail,
            "verify_fail": self.verify_fail,
            "den_ne_1": self.den_ne_1,
            "alphap_nonintegral": self.alphap_nonintegral,
            "witness_fit": self.witness_fit,
            "derived": self.derived,
            "den_ne_1_raw": self.den_ne_1_raw,
            "alphap_nonintegral_raw": self.alphap_nonintegral_raw,
            "sign_plus": self.sign_plus,
            "sign_minus": self.sign_minus,
            "norm_sign_plus": self.norm_sign_plus,
            "norm_sign_minus": self.norm_sign_minus,
            "den_dist": {str(k): v for k, v in
                         sorted(self.den_dist.items())},
            "alphap_den_dist": {str(k): v for k, v in
                                sorted(self.alphap_den_dist.items())},
            "degree_gt_22": self.degree_gt_22,
            "coeff_len_dist": {str(k): v for k, v in
                               sorted(self.coeff_len_dist.items())},
            "r_out_of_range": self.r_out_of_range,
            "pack_fail_alpha": self.pack_fail_alpha,
            "pack_fail_alphap": self.pack_fail_alphap,
            "pack_fail": self.pack_fail,
            "kron_fail": self.kron_fail,
            "pack_fail_witness_fit": self.pack_fail_witness_fit,
            "kron_fail_witness_fit": self.kron_fail_witness_fit,
            "maxabs_alpha": frac_str(self.maxabs_alpha),
            "maxabs_alpha_at": self.maxabs_alpha_at,
            "maxabs_alphap": frac_str(self.maxabs_alphap),
            "maxabs_alphap_at": self.maxabs_alphap_at,
            "hist_maxabs_alpha_floor_log2": {
                str(k): v for k, v in sorted(self.hist_alpha.items())},
            "hist_maxabs_alphap_floor_log2": {
                str(k): v for k, v in sorted(self.hist_alphap.items())},
            "p_min": self.p_min,
            "p_max": self.p_max,
            "examples": self.examples,
        }


def process_record(st, p, r, alpha_expr):
    """Classify one record into st; returns bucket name."""
    st.records += 1
    st.p_min = p if st.p_min is None else min(st.p_min, p)
    st.p_max = p if st.p_max is None else max(st.p_max, p)
    if not (0 <= r < p):
        st.r_out_of_range += 1
    try:
        coeffs = parse_gp_poly(alpha_expr)
    except Exception as e:  # counted, never dropped from accounting
        st.parse_fail += 1
        st.example("parse_fail", p, r, f"parse_error:{e}"[:80])
        return "parse_fail"
    st.coeff_len_dist[len(coeffs)] += 1
    if len(coeffs) > N:
        st.degree_gt_22 += 1
        den0 = lcm_den(coeffs)
        A0 = [int(c * den0) for c in coeffs]
        coeffs = [Fraction(v, den0) for v in reduce_mod_g_int(A0)]
    coeffs = coeffs + [Fraction(0)] * (N - len(coeffs))
    d = derive(p, coeffs)
    den = d["den"]
    st.den_dist[den] += 1
    if d["sign"] is None:
        st.norm_fail += 1
        st.example("norm_fail", p, r,
                   "singular" if d["singular"] else "norm_not_pm_p")
        return "norm_fail"
    sign, B, denp = d["sign"], d["B"], d["denp"]
    st.derived += 1
    if sign > 0:
        st.sign_plus += 1
    else:
        st.sign_minus += 1
    if d["norm_sign"] > 0:
        st.norm_sign_plus += 1
    else:
        st.norm_sign_minus += 1
    st.alphap_den_dist[denp] += 1
    if den != 1:
        st.den_ne_1_raw += 1
    if denp != 1:
        st.alphap_nonintegral_raw += 1
    # Checker-shape stats over derived records (exact, integer form:
    # maxAbs alpha = max|A|/den, maxAbs alpha' = max|B|/denp).
    max_a_int = max(abs(v) for v in d["A"])
    max_ap_int = max(abs(v) for v in B)
    max_a = Fraction(max_a_int, den)
    max_ap = Fraction(max_ap_int, denp)
    if max_a > st.maxabs_alpha:
        st.maxabs_alpha = max_a
        st.maxabs_alpha_at = {"p": p, "r": r}
    if max_ap > st.maxabs_alphap:
        st.maxabs_alphap = max_ap
        st.maxabs_alphap_at = {"p": p, "r": r}
    ha = floor_log2_frac(max_a)
    if ha is not None:
        st.hist_alpha[ha] += 1
    hap = floor_log2_frac(max_ap)
    if hap is not None:
        st.hist_alphap[hap] += 1
    pack_a = max_a_int >= PACK_LIMIT * den
    pack_ap = max_ap_int >= PACK_LIMIT * denp
    if pack_a:
        st.pack_fail_alpha += 1
    if pack_ap:
        st.pack_fail_alphap += 1
    pack_fail = pack_a or pack_ap
    kron_fail = (N * max_a_int * max_ap_int
                 >= KRON_LIMIT * den * denp)
    if pack_fail:
        st.pack_fail += 1
        st.example("pack_fail", p, r,
                   "alpha" if pack_a else "alphap")
    if kron_fail:
        st.kron_fail += 1
        st.example("kron_fail", p, r, "23*maxA*maxAp>=2^127")
    fails = verify_record(p, r, den, d["A"], sign, B, denp)
    if fails:
        st.verify_fail += 1
        st.example("verify_fail", p, r, ",".join(fails))
        return "verify_fail"
    if den != 1:
        st.den_ne_1 += 1
        st.example("den_ne_1", p, r, f"den={den}")
        return "den_ne_1"
    if denp != 1:
        st.alphap_nonintegral += 1
        st.example("alphap_nonintegral", p, r, f"alphap_den={denp}")
        return "alphap_nonintegral"
    st.witness_fit += 1
    if pack_fail:
        st.pack_fail_witness_fit += 1
    if kron_fail:
        st.kron_fail_witness_fit += 1
    return "witness_fit"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", type=Path,
                    default=Path(__file__).resolve().parent
                    / "t12_reduced")
    ap.add_argument("--out", type=Path, default=None,
                    help="default <dir>/conversion_stats.json")
    ap.add_argument("--wall-cap-sec", type=float, default=None,
                    help="abort after 512-record benchmark if "
                         "projected total exceeds this cap")
    ap.add_argument("--benchmark-only", action="store_true",
                    help="self-test + 512-record benchmark, no stats")
    a = ap.parse_args()
    out_path = a.out or (a.dir / "conversion_stats.json")
    t_start = time.time()
    try:
        self_test()
    except AssertionError as e:
        print(f"RESULT t12_conversion_stats self_test=0 fail={e} "
              f"delta_paid=0 grh=1")
        print("EXIT:2")
        return 2

    agg = Stats()
    per_shard = []
    seen = set()
    dupes = 0
    s_records = []  # {shard,p,r,bucket}
    benchmark = None
    shard_count_mismatch = []

    for shard in range(16):
        path = a.dir / f"shard{shard:02d}.reduced.txt.gz"
        st = Stats()
        t_shard = time.time()
        with gzip.open(path, "rt") as f:
            for line in f:
                line = line.strip()
                if not line:
                    continue
                m = REC_RE.match(line)
                if not m:
                    st.records += 1
                    st.parse_fail += 1
                    st.example("parse_fail", -1, -1, "line_shape")
                    continue
                p, r = int(m.group(1)), int(m.group(2))
                if (p, r) in seen:
                    dupes += 1
                    agg.example("dupe", p, r, f"shard={shard}")
                else:
                    seen.add((p, r))
                bucket = process_record(st, p, r, m.group(3))
                if p == S_PRIME:
                    s_records.append({"shard": shard, "p": p, "r": r,
                                      "bucket": bucket})
                if benchmark is None and shard == 0 \
                        and st.records == 512:
                    elapsed = time.time() - t_start
                    ms = elapsed * 1000 / 512
                    proj = elapsed / 512 * EXPECTED_TOTAL
                    benchmark = {"records": 512, "shard": 0,
                                 "elapsed_sec": round(elapsed, 3),
                                 "ms_per_record": round(ms, 3),
                                 "projected_total_sec": round(proj, 1),
                                 "kernel": "python",
                                 "wall_cap_sec": a.wall_cap_sec}
                    print(f"BENCHMARK t12_conversion records=512 "
                          f"ms_per_record={ms:.3f} "
                          f"projected_total_sec={proj:.1f} "
                          f"kernel=python gp_available=0", flush=True)
                    if a.benchmark_only:
                        print("RESULT t12_conversion_stats "
                              "benchmark_only=1 records=512 "
                              f"ms_per_record={ms:.3f} "
                              f"projected_total_sec={proj:.1f} "
                              "kernel=python delta_paid=0 grh=1")
                        print("EXIT:0")
                        return 0
                    if a.wall_cap_sec is not None \
                            and proj > a.wall_cap_sec:
                        print("RESULT t12_conversion_stats "
                              "benchmark_gate=abort "
                              f"projected_total_sec={proj:.1f} "
                              f"wall_cap_sec={a.wall_cap_sec} "
                              "kernel=python delta_paid=0 grh=1")
                        print("EXIT:2")
                        return 2
        if st.records != EXPECTED_SHARD_RECORDS[shard]:
            shard_count_mismatch.append(
                {"shard": shard, "records": st.records,
                 "expected": EXPECTED_SHARD_RECORDS[shard]})
        agg.merge(st)
        per_shard.append({"shard": shard, "file": path.name,
                          "elapsed_sec": round(time.time() - t_shard, 3),
                          **st.to_json()})
        print(f"SHARD {shard} records={st.records} "
              f"den_ne_1_raw={st.den_ne_1_raw} "
              f"alphap_nonintegral_raw={st.alphap_nonintegral_raw} "
              f"witness_fit={st.witness_fit} "
              f"sign_plus={st.sign_plus} sign_minus={st.sign_minus} "
              f"pack_fail={st.pack_fail} kron_fail={st.kron_fail} "
              f"elapsed_sec={time.time() - t_shard:.1f}", flush=True)

    total_elapsed = time.time() - t_start
    s_count = len(s_records)
    s_dropped = 1 if s_count == 1 else 0
    s_fit = 1 if (s_count == 1
                  and s_records[0]["bucket"] == "witness_fit") else 0
    witness_fit_scored = agg.witness_fit - s_fit
    scored = agg.records - s_dropped
    reconciled = (agg.records == agg.parse_fail + agg.norm_fail
                  + agg.verify_fail + agg.den_ne_1
                  + agg.alphap_nonintegral + agg.witness_fit)
    chunk_blocked = int(agg.den_ne_1_raw > 0
                        or agg.alphap_nonintegral_raw > 0
                        or agg.pack_fail > 0 or agg.kron_fail > 0)
    ok = (reconciled and agg.records == EXPECTED_TOTAL
          and not shard_count_mismatch and agg.parse_fail == 0
          and agg.norm_fail == 0 and agg.verify_fail == 0
          and dupes == 0 and s_count == 1)
    stats = {
        "spec": "drafts/swarm97_t12_reduced_recovery_spec.md S2",
        "kernel": "python",
        "gp_available": 0,
        "benchmark": benchmark,
        "total_elapsed_sec": round(total_elapsed, 3),
        "ms_per_record_overall": round(
            total_elapsed * 1000 / max(agg.records, 1), 3),
        "aggregate": agg.to_json(),
        "per_shard": per_shard,
        "dupes": dupes,
        "unique_pr": len(seen),
        "s_prime": S_PRIME,
        "s_count": s_count,
        "s_records": s_records,
        "s_dropped": s_dropped,
        "scored": scored,
        "witness_fit_scored": witness_fit_scored,
        "reconciled": int(reconciled),
        "expected_total": EXPECTED_TOTAL,
        "shard_count_mismatch": shard_count_mismatch,
        "chunk_generation_blocked": chunk_blocked,
        "delta_paid": 0,
        "grh": 1,
    }
    out_path.write_text(json.dumps(stats, indent=1) + "\n")
    aj = agg.to_json()
    print(f"RESULT t12_conversion_stats records={agg.records} "
          f"scored={scored} s_dropped={s_dropped} "
          f"parse_fail={agg.parse_fail} den_ne_1={agg.den_ne_1} "
          f"alphap_nonintegral={agg.alphap_nonintegral} "
          f"norm_fail={agg.norm_fail} verify_fail={agg.verify_fail} "
          f"witness_fit={agg.witness_fit} "
          f"sign_plus={agg.sign_plus} sign_minus={agg.sign_minus} "
          f"maxabs_alpha={aj['maxabs_alpha']} "
          f"maxabs_alphap={aj['maxabs_alphap']} "
          f"pack_fail={agg.pack_fail} kron_fail={agg.kron_fail} "
          f"dupes={dupes} kernel=python "
          f"den_ne_1_raw={agg.den_ne_1_raw} "
          f"alphap_nonintegral_raw={agg.alphap_nonintegral_raw} "
          f"pack_fail_alpha={agg.pack_fail_alpha} "
          f"pack_fail_alphap={agg.pack_fail_alphap} "
          f"pack_fail_witness_fit={agg.pack_fail_witness_fit} "
          f"kron_fail_witness_fit={agg.kron_fail_witness_fit} "
          f"witness_fit_scored={witness_fit_scored} "
          f"norm_sign_plus={agg.norm_sign_plus} "
          f"norm_sign_minus={agg.norm_sign_minus} "
          f"s_count={s_count} reconciled={int(reconciled)} "
          f"chunk_generation_blocked={chunk_blocked} "
          f"delta_paid=0 grh=1")
    print(f"EXIT:{0 if ok else 1}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
