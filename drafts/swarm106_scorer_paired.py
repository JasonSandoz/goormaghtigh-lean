#!/usr/bin/env python3
"""swarm106 certified-scorer PAIRED extension (t10/t11/C13, excl-S).

DELTA ONLY. Light: no git/Lean/GHA/CAS. Extends the certified scorer
(drafts/bddf_certified_scorer.py, t9/t12 REDUCED only) to the PAIRED
principal-witness logs, reproducing from banked logs the excl-S margins
  t10 +9.544615, t11 +3.777349, C13 +8.647360
(swarm105_delta_supersession_fold.md). Numeric gate only:
poitou_owed=1 delta_paid=0 grh=1 at every field; a margin here is
never delta paid until the Poitou explicit-formula gate discharges.

BLOCKER (t10): no banked t10 pairing log exists in drafts/ (swarm98
scored /tmp/swarm98_t10/slot.log, sha256 4b6fb508...06671a, 9513
lines, and asked parent to bank it; not done). This scorer therefore
reproduces t11/C13 from banked logs and reports t10 as
blocked=missing_banked_log with the expected sha pin; drop the log at
drafts/banked_20261221_t10pairing_50874508993.log (or --t10-log) and
it scores with no code change. Producer RESULT lines are never
trusted; W is recomputed from records that pass exact verification:

  p prime <=100000, p not in S_fin (S dropped, never double-counted;
  excl-S margins need no W_S), e=0, p not | index, g(r)=0 mod p,
  den not divisible by p, A(r)=0 mod p (alpha=A(z)/den in (p,z-r)),
  |N(A(z))| = p*den^n exactly (batched Bareiss determinant of the
  multiplication matrix, numpy object arrays in chunks; zero-pivot
  records fall back to scalar Bareiss), and alpha integral:
   - ell not | den: automatic (A in Z[z], den an ell-unit);
   - ell=2 | den: 2 is totally ramified (banked field fact, cf.
     bddf_certified_scorer.s_ideals), unique prime above 2 with
     e=n, f=1, so v_{p2}(A)=v2(N(A))=n*v2(den)=v_{p2}(den) (p odd),
     hence v_{p2}(alpha)=0;
   - ell=269 | den (C13 only, v269(den)=1, v269(index)=1):
     g = (x-173)^2 h mod 269 (h deg 23); theta=B(z)/269 with
     B=(x-173)h_lift is integral (checked once here by exact
     Faddeev-LeVerrier, bddf_prime_witness.charpoly_integral) and
     theta not in Z[z], so Z[z]+Z*theta localised at 269 equals
     O_K localised at 269 (both index 269 over Z_(269)[z]).
     Thus A/269 integral at 269 iff A = v*B (mod 269) in
     F269[z]/(g) for some v, iff A(173)=0 mod 269 and A=0 mod h
     (phi,h coprime; deg A<25=deg(phi*h)+1).
   - any other denominator prime: scalar exact charpoly integrality
     (bddf_prime_witness.charpoly_integral), counted as fallback.
  Then (alpha)=(p,z-r), [p]=0 in Cl_true, a fortiori in G_S+2Cl_S.

W_paired = sum over verified (p,r), deduped on (p,r mod p), of
sum_{m>=1} 4 log p/(p^m+1) f(m log p), f plateau autocorrelation
(bddf_plateau.py) at the banked (A,B_taper) per field; ceiling
log|D_K| - n(gamma+log4pi) - 1 + h_integral + 4*int_f_inf/d with
log|D_K|, index, S_fin from the selmer exports. Banked logs are
sha256-pinned; mismatch is a hard fail, not a rescore.

Usage: python3 drafts/swarm106_scorer_paired.py [--case 10|11|13]...
       python3 drafts/swarm106_scorer_paired.py --self-test
RESULT per case, summary last; missing RESULT = scorer did not run.

Friction: pure-Python scalar Bareiss/Faddeev-LeVerrier burned 300s+
for <1000 records (swarm98) while batched object-array Bareiss does
256 records in ~0.5s; rule: batch exact determinants across records,
scalar exact code only for zero-pivot/fallback records and one-off
integrality certificates (theta). Mutation controls (S double-count,
dedupe, bad alpha, p|index unverified) are in --self-test.
"""
import argparse, hashlib, json, math, re, sys
from fractions import Fraction
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

B0 = 100000
CASES = {  # t: export, A, Bt, B_slack, d, log, sha256, expected
    10: dict(export="t10_selmer_fast_v3.json", A=10.5, Bt=27.5, B=5, d=64,
             log="banked_20261221_t10pairing_50874508993.log",
             sha="4b6fb508ee8cb9056e87e942292a077fe4927d6ca0d66787f1836a26cf06671a",
             records=9442, W=32.859971, ceil=23.315356, margin=9.544615),
    11: dict(export="t11_selmer_fast_v3.json", A=10.25, Bt=26.25, B=4, d=32,
             log="banked_20261221_t11pairing_50862580735.log",
             sha="04ac83d3695e814aa5408e9258e6fe45abcac81f6657e208ba4a92469b5022e3",
             records=9322, W=33.708115, ceil=29.930766, margin=3.777349),
    13: dict(export="c13_selmer_export.json", A=32.5, Bt=32.5, B=8, d=512,
             log="banked_20261221_t13pairing_50863239138.log",
             sha="6e5a5a191cd05852dfe778f20418d24d84bbaf1a71343c218859e3805a222058",
             records=9778, W=35.557513, ceil=26.910153, margin=8.647360),
}
PAIRED_RE = re.compile(r"PAIRED\s+p=(\d+)\s+r=(\d+)\s+e=(\d+)\s+alpha=(.+)$")


def load_case(t):
    c = dict(CASES[t])
    e = json.loads((ROOT / "drafts" / c["export"]).read_text())
    n = 2 * t - 1
    assert (e["t"], e["degree"]) == (t, n), (t, e["t"], e["degree"])
    assert e["threshold"] - e["kerDimUpper"] == c["B"], (t, "slack")
    assert c["d"] == 2 ** (c["B"] + 1)
    c.update(n=n, index=e["index"], s_fin=e["descentPrimes"],
             logD=math.log(abs(int(e["fieldDisc"]))))
    return c


def parse_log(path):
    recs = []
    with open(path) as fh:  # streaming; logs are ~4-6 MB
        for line in fh:
            m = PAIRED_RE.search(line)
            if m:
                recs.append((int(m.group(1)), int(m.group(2)),
                             int(m.group(3)), wit.parse_gp_poly(m.group(4))))
    return recs


def batch_dets(A_list, n, chunk=512):
    """Exact det of mult-by-A(z) matrix per record (batched Bareiss).
    Returns list of ints; zero-pivot records via scalar Bareiss."""
    out = [None] * len(A_list)
    for s in range(0, len(A_list), chunk):
        batch = A_list[s:s + chunk]
        B = len(batch)
        M = np.zeros((B, n, n), dtype=object)
        cur = np.array(batch, dtype=object)  # coeffs of A(z) z^0
        for j in range(n):
            M[:, :, j] = cur
            top = cur[:, n - 1].copy()
            nxt = np.empty_like(cur)
            nxt[:, 0] = -4 * top  # z^n = -4(z^{n-1}+...+1)
            nxt[:, 1:] = cur[:, :n - 1] - 4 * top[:, None]
            cur = nxt
        prev = np.ones(B, dtype=object)
        fallback = np.zeros(B, dtype=bool)
        for k in range(n - 1):
            piv = M[:, k, k].copy()
            zero = (piv == 0) & ~fallback
            if zero.any():  # park as identity; scalar fallback below
                idx = np.where(zero)[0]
                M[idx] = np.eye(n, dtype=object)
                prev[idx] = 1
                piv[idx] = 1
                fallback[idx] = True
            sub, col, row = M[:, k+1:, k+1:], M[:, k+1:, k], M[:, k, k+1:]
            M[:, k+1:, k+1:] = (sub * piv[:, None, None]
                                - col[:, :, None] * row[:, None, :]) \
                // prev[:, None, None]
            prev = piv
        for i in range(B):
            out[s + i] = None if fallback[i] else int(M[i, n-1, n-1])
    for i, d in enumerate(out):
        if d is None:
            out[i] = wit.bareiss_det(wit.mult_matrix(A_list[i], n))
    return out


_theta13 = None


def theta13():
    """(a, h coeffs mod 269, reduction matrix) for C13 269-integrality.
    Verifies theta=B(z)/269 integral once, exactly."""
    global _theta13
    if _theta13 is not None:
        return _theta13
    p, n = 269, 25
    g = [4 % p] * n + [1]
    roots = [a for a in range(p)
             if (pow(a, n, p) + 4 * sum(pow(a, i, p) for i in range(n))) % p == 0]
    assert len(roots) == 1, roots
    a = roots[0]

    def div_lin(c):  # divide ascending poly by (x-a) mod p
        q, rem = [0] * (len(c) - 1), c[-1]
        for i in range(len(c) - 2, -1, -1):
            q[i] = rem
            rem = (c[i] + a * rem) % p
        assert rem == 0
        return q

    h = div_lin(div_lin(g))  # deg 23, monic
    assert len(h) == 24 and h[-1] == 1
    B = [0] * n
    for i, hi in enumerate(h):
        B[i] -= a * hi
        B[i + 1] += hi
    assert B[n - 1] == 1  # theta not in Z[z]: order of theta mod Z[z] is 269
    assert wit.charpoly_integral(B, p, n), "theta not integral"
    # reduction matrix R[i] = x^i mod h (coeffs deg<23), for A mod h
    R = np.zeros((n, 23), dtype=np.int64)
    cur = [1] + [0] * 22
    for i in range(n):
        R[i] = cur
        nxt = [0] * 23
        for j in range(22):
            nxt[j + 1] = cur[j]
        if cur[22]:  # x^23 = -(h - x^23)
            for j in range(23):
                nxt[j] = (nxt[j] - cur[22] * h[j]) % p
        cur = [v % p for v in nxt]
    _theta13 = (a, h, R)
    return _theta13


def integrality(t, items):
    """items: [(A coeffs, den)] with norm already exact. Returns
    (ok list, fallback count). See module docstring for the proof."""
    ok = [True] * len(items)
    fallback = 0
    need269 = []
    for i, (A, den) in enumerate(items):
        d, fac = den, {}
        q = 2
        while q * q <= d:
            while d % q == 0:
                fac[q] = fac.get(q, 0) + 1
                d //= q
            q += 1 if q == 2 else 2
        if d > 1:
            fac[d] = fac.get(d, 0) + 1
        for ell, v in fac.items():
            if ell == 2:
                continue  # totally ramified + norm, docstring
            if t == 13 and ell == 269 and v == 1:
                need269.append(i)
                continue
            fallback += 1
            if not wit.charpoly_integral(A, den, 2 * t - 1):
                ok[i] = False
    if need269:
        a, _h, R = theta13()
        Am = np.array([[v % 269 for v in items[i][0]] for i in need269],
                      dtype=np.int64)
        mod_h = (Am @ R) % 269
        powers = np.array([pow(a, i, 269) for i in range(25)], dtype=np.int64)
        at_a = (Am @ powers) % 269
        for j, i in enumerate(need269):
            if at_a[j] != 0 or mod_h[j].any():
                ok[i] = False
    return ok, fallback


def plateau_weight(p, A, Bt):
    lp, w, m = math.log(p), 0.0, 1
    while m * lp < A + 2 * Bt:
        w += 4 * lp / (p ** m + 1) * f_plateau(m * lp, A, Bt)
        m += 1
    return w


def score_records(t, c, recs):
    """recs: [(p,r,e,coeffs)]. Returns (W, counts). Only verified,
    deduped, non-S records contribute weight."""
    n, s_fin = c["n"], set(c["s_fin"])
    counts = dict(records=len(recs), verified=0, rejected=0, unverified=0,
                  dupes=0, s_dropped=0, fallback=0)
    seen, cand = set(), []
    for p, r, e, coeffs in recs:
        key = (p, r % p)
        if key in seen:
            counts["dupes"] += 1
            continue
        seen.add(key)
        if p in s_fin:
            counts["s_dropped"] += 1
            continue
        if e != 0 or p > B0 or not wit.is_prime(p) \
                or wit.gmod(r % p, p, n) != 0:
            counts["rejected"] += 1
            continue
        if c["index"] % p == 0:
            counts["unverified"] += 1
            continue
        den = 1
        for cf in coeffs:
            den = den * cf.denominator // math.gcd(den, cf.denominator)
        A = [int(cf * den) for cf in coeffs]
        if len(A) > n:
            A = wit.reduce_mod_g(A, n)
        A += [0] * (n - len(A))
        if den % p == 0:
            counts["unverified"] += 1
            continue
        if sum(v * pow(r, i, p) for i, v in enumerate(A)) % p != 0:
            counts["rejected"] += 1
            continue
        cand.append((p, A, den))
    dets = batch_dets([A for _p, A, _d in cand], n) if cand else []
    norm_ok = [(p, A, den) for (p, A, den), det in zip(cand, dets)
               if abs(det) == p * den ** n]
    counts["rejected"] += len(cand) - len(norm_ok)
    int_ok, fb = integrality(t, [(A, den) for _p, A, den in norm_ok])
    counts["fallback"] = fb
    W = 0.0
    for (p, _A, _den), good in zip(norm_ok, int_ok):
        if good:
            counts["verified"] += 1
            W += plateau_weight(p, c["A"], c["Bt"])
        else:
            counts["rejected"] += 1
    return W, counts


def ceiling(c):
    return (c["logD"] - c["n"] * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(c["n"], c["A"], c["Bt"])
            + 4.0 * int_f_inf(c["A"], c["Bt"]) / c["d"])


def score_case(t, log_override=None):
    c = load_case(t)
    path = Path(log_override) if log_override else ROOT / "drafts" / c["log"]
    if not path.exists():
        print(f"RESULT swarm106_scorer_paired t={t} reproduced=0 "
              f"blocked=missing_banked_log log={path.name} "
              f"expected_sha256={c['sha']} expected_records={c['records']} "
              f"expected_margin_excl_S=+{c['margin']:.6f} "
              f"poitou_owed=1 delta_paid=0 grh=1")
        return None
    sha = hashlib.sha256(path.read_bytes()).hexdigest()
    assert sha == c["sha"], (t, "sha mismatch", sha, c["sha"])
    W, counts = score_records(t, c, parse_log(path))
    ceil = ceiling(c)
    margin = W - ceil
    ok = (counts["verified"] == c["records"] and counts["rejected"] == 0
          and counts["unverified"] == 0 and counts["dupes"] == 0
          and abs(W - c["W"]) < 2e-6 and abs(ceil - c["ceil"]) < 2e-6
          and abs(margin - c["margin"]) < 2e-6)
    print(f"RESULT swarm106_scorer_paired t={t} n={c['n']} B={c['B']} "
          f"d={c['d']} A={c['A']} B_taper={c['Bt']} logD={c['logD']:.6f} "
          f"records={counts['records']} verified={counts['verified']} "
          f"rejected={counts['rejected']} unverified={counts['unverified']} "
          f"dupes={counts['dupes']} s_dropped={counts['s_dropped']} "
          f"fallback={counts['fallback']} W_paired={W:.6f} ceil={ceil:.6f} "
          f"margin_excl_S={margin:+.6f} expected_margin=+{c['margin']:.6f} "
          f"reproduced={int(ok)} closes_numeric_excl_S={int(margin > 0)} "
          f"poitou_owed=1 delta_paid=0 grh=1")
    return ok


def self_test():
    # Known verified t11 record from banked log: p=17 r=13 alpha=x^2+1.
    c11, c13 = load_case(11), load_case(13)
    good = (17, 13, 0, [Fraction(1), Fraction(0), Fraction(1)])
    W1, k1 = score_records(11, c11, [good])
    assert k1["verified"] == 1 and W1 > 0, k1
    # Mutation 1: duplicate must not double-count.
    W2, k2 = score_records(11, c11, [good, good])
    assert k2["dupes"] == 1 and k2["verified"] == 1 and W2 == W1, k2
    # Mutation 2: S prime (t11 p=3 in S_fin) dropped, zero weight.
    W3, k3 = score_records(11, c11, [(3, 1, 0, [Fraction(1)])])
    assert k3["s_dropped"] == 1 and W3 == 0.0, k3
    # Mutation 3: bad alpha (norm 1 != p) rejected, zero weight.
    W4, k4 = score_records(11, c11, [(17, 13, 0, [Fraction(1)])])
    assert k4["rejected"] == 1 and W4 == 0.0, k4
    # Mutation 4: tampered verified alpha rejected.
    bad = (17, 13, 0, [Fraction(2), Fraction(0), Fraction(1)])
    W5, k5 = score_records(11, c11, [bad])
    assert k5["rejected"] == 1 and W5 == 0.0, k5
    # Mutation 5: p | index (C13 p=269, not in S) unverified, zero weight.
    W6, k6 = score_records(13, c13, [(269, 173, 0, [Fraction(1)])])
    assert k6["unverified"] == 1 and W6 == 0.0, k6
    # Mutation 6: e != 0 rejected (clgp trivial shape).
    W7, k7 = score_records(11, c11, [(17, 13, 1, good[3])])
    assert k7["rejected"] == 1 and W7 == 0.0, k7
    print("RESULT swarm106_scorer_paired self_test=1 "
          "checks=dedupe,s_no_double_count,bad_alpha_zero,"
          "tampered_alpha_zero,p_divides_index_unverified,e_nonzero_zero "
          "poitou_owed=1 delta_paid=0 grh=1")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--case", type=int, action="append", choices=[10, 11, 13])
    ap.add_argument("--t10-log", default=None)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    results = {}
    for t in (a.case or [10, 11, 13]):
        results[t] = score_case(t, a.t10_log if t == 10 else None)
    reproduced = sum(1 for v in results.values() if v)
    blocked = [t for t, v in results.items() if v is None]
    failed = [t for t, v in results.items() if v is False]
    print(f"RESULT swarm106_scorer_paired_summary "
          f"reproduced={reproduced}/{len(results)} "
          f"blocked_missing_log={blocked} failed={failed} "
          f"poitou_owed=1 delta_paid=0 grh=1")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
