#!/usr/bin/env python3
"""BDDF certified scorer: plateau W from REDUCED records + free S weight.

DELTA ONLY.  No git/Lean/heavy CAS.  t in {9,12}: K=Q[z]/(g_{2t}),
n=2t-1, r1=1, honest slack B=2, forbidden unramified degree d=8.
delta_class<=2 OPEN for both; delta_paid=0, GRH label whole, even if
margin>0 below (Poitou explicit formula in Lean + quotient/H_known
accounting still owed; this scorer closes the numeric gate only).

W_cert(A,B_taper) = W_S + W_REDUCED, scored against the exact ceiling
  ceil = log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + 4 int f / d,
  H = n/sinh x + 1/(1+cosh x),  f plateau autocorrelation
  (drafts/bddf_plateau.py), term per split prime ideal, Q=Np:
  sum_{m>=1} 4 logQ/(Q^m+1) f(m logQ).

W_S: ALL prime ideals above S_fin split in the putative L because
L is the Cl_S quotient and S classes vanish in Cl_S
(drafts/bddf_gs_definition.py) -- no witness owed.  Enumerated by
factormod for odd S primes p<=2e6 (p not | index asserted, degree
checksum sum f*e=n asserted), p=2 totally ramified norm-2 ideal by
hand.  S primes >2e6 omitted: terms >=0, so W_S is a labelled lower
bound (omitted weight <~1e-4 at these supports).

W_REDUCED: only REDUCED records whose alpha witness passes the
independent exact verifier (drafts/bddf_prime_witness.py verify():
p prime, g(r)=0 mod p, p not | index, alpha integral, alpha in
(p,z-r), |N(alpha)|=p).  GP/bnf output is never trusted: a REDUCED
line with a bad/missing alpha scores 0.  Records deduped on (p,r mod p)
(overlapping shards double-count); records above S_fin dropped from
W_REDUCED (already in W_S -- counting both would double-count the
load-bearing S gain); REJECTED/UNVERIFIED counted, weight 0.
Principal witnesses are sufficient-not-necessary for
[p] in G_S+2Cl_S(K), so W_cert is a lower bound on certifiable weight.

Reported per t: density_opt (A,B_taper from bddf_plateau.py) and
certified_opt (grid-maximised margin on the certified terms; choosing
f after seeing the prime data is legitimate, a certificate then fixes
that f), W_S_lb, W_reduced, W_cert, ceil, margin, and
frac_needed = W_reduced/(ceil-W_S_lb), the fraction of the required
non-S weight already certified.  No REDUCED logs on disk yet (t9 run
50857863325 reduced=0 was a row-vs-column vector bug, alpha never
printed; drafts/delta_gha_0930.md), so the default run scores S only.

Usage:
  python3 drafts/bddf_certified_scorer.py [--t9-log F ...] [--t12-log F ...]
                                          [--t9-json F ...] [--t12-json F ...]
  python3 drafts/bddf_certified_scorer.py --self-test
RESULT per t, summary last; missing RESULT = scorer did not run.

Friction: three ways to fake this margin -- trust REDUCED counts
without alpha verification, double-count S (free in W_S and again as
REDUCED), dedupe failure across shards.  All three are mutation-tested
in --self-test.  Rule: certified W is recomputed from verified records
+ S enumeration, never from a producer RESULT line.
"""
import argparse, json, math, os, shutil, subprocess, sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, h_integral, int_f_inf, GAMMA  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

CASES = {  # t: (export, A_dens, Bt_dens, kerDimUpper, threshold)
    9: ("t9_selmer_fast_v3.json", 6.125, 13.375, 4, 6),
    12: ("t12_selmer_fast_v3.json", 10.000, 21.125, 7, 9),
}
B_SLACK, D = 2, 8
S_CUT = 2_000_000  # S primes above omitted -> W_S lower bound


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_certified_scorer fail=no_gp delta_paid=0")


def load_case(t):
    fname, A, Bt, ker_up, thr = CASES[t]
    e = json.loads((ROOT / "drafts" / fname).read_text())
    assert (e["t"], e["degree"], e["kerDimUpper"]) == (t, 2 * t - 1, ker_up)
    assert thr - ker_up == B_SLACK
    return e, A, Bt


def s_ideals(t, export):
    """[(p,f)] prime ideals above S_fin, p<=S_CUT; omitted list.
    p=2 by hand (totally ramified); odd p factormod, Dedekind since
    p not | index (asserted); checksum sum f*e = n per p."""
    n, index, s_fin = export["degree"], export["index"], export["descentPrimes"]
    assert s_fin[0] == 2
    odd = [p for p in s_fin if 2 < p <= S_CUT]
    for p in odd:
        assert index % p != 0, (t, p, index)
    prog = ("main()={my(g=x^%d+4*sum(i=0,%d,x^i));" % (n, n - 1)
            + "".join("my(f=factormod(g,%d));"
                      "for(i=1,#f[,1],print(%d,\",\",poldegree(f[i,1]),"
                      "\",\",f[i,2]));" % (p, p) for p in odd)
            + "};\nmain();\nquit;\n")
    out = subprocess.run([find_gp(), "-q"], input=prog,
                         capture_output=True, text=True, timeout=300)
    assert out.returncode == 0, out.stderr[:500]
    ideals, tot = [(2, 1)], {}
    for line in out.stdout.splitlines():
        parts = line.strip().split(",")
        if len(parts) != 3 or not all(v.isdigit() for v in parts):
            continue
        p, fdeg, exp = (int(v) for v in parts)
        assert p in odd
        tot[p] = tot.get(p, 0) + fdeg * exp
        ideals.append((p, fdeg))
    assert set(tot) == set(odd) and all(v == n for v in tot.values()), tot
    return ideals, [p for p in s_fin if p > S_CUT]


def terms_of_Q(Q):
    """[(x=m logQ, coeff=4 logQ/(Q^m+1))] m>=1, coeff floor 1e-13."""
    lQ, ts, m = math.log(Q), [], 1
    while True:
        coeff = 4.0 * lQ / (Q ** m + 1)
        if coeff < 1e-13 and m > 1:
            break
        ts.append((m * lQ, coeff))
        m += 1
        if m > 200:
            break
    return ts


def W(terms, A, Bt):
    supp = A + 2 * Bt
    return sum(c * f_plateau(x, A, Bt) for x, c in terms if x < supp)


def ceiling(logD, n, A, Bt):
    return (logD - n * (GAMMA + math.log(4 * math.pi)) - 1
            + h_integral(n, A, Bt) + 4.0 * int_f_inf(A, Bt) / D)


def score_records(t, export, recs):
    """recs from wit.records_from_log/json.  Returns (terms, counts).
    Only VERIFIED, deduped, non-S records contribute weight."""
    s_fin = set(export["descentPrimes"])
    seen, terms = set(), []
    counts = dict(records=len(recs), verified=0, rejected=0,
                  unverified=0, dupes=0, s_dropped=0)
    for (tt, p, r, coeffs, index) in recs:
        assert tt == t, (tt, t)
        key = (p, r % p)
        if key in seen:
            counts["dupes"] += 1
            continue
        seen.add(key)
        if p in s_fin:
            counts["s_dropped"] += 1
            continue
        status, _why = wit.verify(t, p, r, coeffs, index)
        counts[status.lower()] += 1
        if status == "VERIFIED":
            terms += terms_of_Q(p)  # degree-1 ideal, Q=p
    return terms, counts


def optimise(terms, logD, n):
    best = None
    def scan(Avals, Btvals):
        nonlocal best
        for A in Avals:
            for Bt in Btvals:
                marg = W(terms, A, Bt) - ceiling(logD, n, A, Bt)
                if best is None or marg > best[0]:
                    best = (marg, A, Bt)
    scan([0, 2, 4, 6, 8, 10, 14, 20],
         [4, 6, 8, 10, 12, 14, 17, 20, 25, 30])
    for step in (1.0, 0.25):
        _, A0, Bt0 = best
        scan([max(0.0, A0 + step * i) for i in range(-2, 3)],
             [max(0.5, Bt0 + step * i) for i in range(-2, 3)])
    return best  # (margin, A, Bt)


def score_t(t, log_files, json_files):
    export, A_dens, Bt_dens = load_case(t)
    n, index = export["degree"], export["index"]
    logD = math.log(abs(int(export["fieldDisc"])))
    idls, omitted = s_ideals(t, export)
    s_terms = [term for p, f in idls for term in terms_of_Q(p ** f)]
    recs = []
    for f in log_files:
        recs += wit.records_from_log(f, t, index)
    for f in json_files:
        recs += wit.records_from_json(f, t, index)
    r_terms, counts = score_records(t, export, recs)
    rows = {}
    for label, (A, Bt) in [("density_opt", (A_dens, Bt_dens))]:
        rows[label] = (A, Bt)
    marg, A_opt, Bt_opt = optimise(s_terms + r_terms, logD, n)
    rows["certified_opt"] = (A_opt, Bt_opt)
    out = {}
    for label, (A, Bt) in rows.items():
        w_s, w_r = W(s_terms, A, Bt), W(r_terms, A, Bt)
        ceil = ceiling(logD, n, A, Bt)
        w_cert = w_s + w_r
        need = ceil - w_s
        frac = w_r / need if need > 0 else float("inf")
        out[label] = dict(A=A, Bt=Bt, w_s=w_s, w_r=w_r, ceil=ceil,
                          margin=w_cert - ceil, frac=frac)
        print(f"RESULT bddf_certified_scorer t={t} n={n} B={B_SLACK} d={D} "
              f"mode={label} A={A} B_taper={Bt} support={A + 2 * Bt:.3f} "
              f"S_ideals={len(idls)} S_omitted_p={omitted} "
              f"W_S_lb={w_s:.4f} W_reduced={w_r:.4f} W_cert_lb={w_cert:.4f} "
              f"ceil={ceil:.4f} margin={w_cert - ceil:.4f} "
              f"frac_needed={frac:.4f} records={counts['records']} "
              f"verified={counts['verified']} rejected={counts['rejected']} "
              f"unverified={counts['unverified']} dupes={counts['dupes']} "
              f"s_dropped={counts['s_dropped']} "
              f"closes_numeric={int(w_cert > ceil)} poitou_owed=1 "
              f"delta_paid=0 grh=1")
    return out, counts


def self_test():
    # S weight positive, p=2 term present, ceiling > W_S at density opt
    # (S alone must not close either t -- else scorer/ceiling is wrong).
    for t in (9, 12):
        export, A, Bt = load_case(t)
        idls, omitted = s_ideals(t, export)
        s_terms = [term for p, f in idls for term in terms_of_Q(p ** f)]
        logD = math.log(abs(int(export["fieldDisc"])))
        assert 0 < W(s_terms, A, Bt) < ceiling(logD, export["degree"], A, Bt)
        assert (2, 1) in idls
        # t9: all S primes <=548201 < S_CUT, W_S exact, omitted=[];
        # t12: one huge S prime omitted, W_S a strict lower bound.
        assert omitted == ([] if t == 9 else [30156950740058633])
    # Mutation 1: S record (t12 p=3, alpha=z+1 verified by witness
    # self-test) must be dropped, not double-counted with W_S.
    export12, _, _ = load_case(12)
    rec_s = [(12, 3, 2, [Fraction(1), Fraction(1)], export12["index"])]
    terms, counts = score_records(12, export12, rec_s)
    assert terms == [] and counts["s_dropped"] == 1, counts
    # Mutation 2: duplicate verified-shape record counted once.
    # (p=3 dropped as S both times would mask dedupe; use bad-alpha
    # non-S record: dedupe must fire before verification counting.)
    export9x, _, _ = load_case(9)
    rec_bad = [(9, 11, 9, [Fraction(1)], export9x["index"])] * 2
    terms, counts = score_records(9, export9x, rec_bad)
    assert terms == [] and counts["dupes"] == 1 and counts["rejected"] == 1, counts
    # Mutation 3: unverified (p | index shape via index multiple of p;
    # r=9 is a root of g18 mod 11, so verify reaches the index check)
    # scores zero weight, counted separately from rejected.
    rec_unv = [(9, 11, 9, [Fraction(1)], 11)]
    terms, counts = score_records(9, export9x, rec_unv)
    assert terms == [] and counts["unverified"] == 1, counts
    # Weight formula: single Q term vs direct sum; f(0)=1, supp cutoff.
    ts = terms_of_Q(7)
    A, Bt = 6.125, 13.375
    direct = sum(4 * math.log(7) / (7 ** m + 1)
                 * f_plateau(m * math.log(7), A, Bt) for m in range(1, 50))
    assert abs(W(ts, A, Bt) - direct) < 1e-9
    assert abs(f_plateau(0.0, A, Bt) - 1.0) < 1e-12
    assert W(terms_of_Q(10 ** 30), A, Bt) == 0.0  # logQ > support
    # Optimiser never worse than density params on same terms.
    export9, A9, Bt9 = load_case(9)
    idls9, _ = s_ideals(9, export9)
    s9 = [term for p, f in idls9 for term in terms_of_Q(p ** f)]
    logD9 = math.log(abs(int(export9["fieldDisc"])))
    marg_opt, _, _ = optimise(s9, logD9, 17)
    marg_dens = W(s9, A9, Bt9) - ceiling(logD9, 17, A9, Bt9)
    assert marg_opt >= marg_dens - 1e-9
    print("RESULT bddf_certified_scorer self_test=1 "
          "checks=s_alone_open,s_no_double_count,dedupe,unverified_zero,"
          "weight_formula,supp_cutoff,opt_ge_density delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t9-log", nargs="*", default=[])
    ap.add_argument("--t12-log", nargs="*", default=[])
    ap.add_argument("--t9-json", nargs="*", default=[])
    ap.add_argument("--t12-json", nargs="*", default=[])
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    closes = {}
    for t, logs, jsons in [(9, a.t9_log, a.t9_json),
                           (12, a.t12_log, a.t12_json)]:
        out, _counts = score_t(t, logs, jsons)
        closes[t] = int(out["certified_opt"]["margin"] > 0)
    print(f"RESULT bddf_certified_scorer_summary t9_closes_numeric={closes[9]} "
          f"t12_closes_numeric={closes[12]} poitou_owed=1 "
          f"delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
