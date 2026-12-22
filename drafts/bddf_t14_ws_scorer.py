#!/usr/bin/env python3
"""BDDF t14 W_S + margin scorer (codifies swarm120_t14_ws_scorer.md §2/§4).

DELTA ONLY. No Lean/GHA/git/long CAS. Caps frozen: A=B_taper=32.5,
B0=5000000, ceiling=45.9673. Disjoint from t9/t12 scorer
(bddf_certified_scorer.py conventions differ: t14 B=5,d=64, p=2
omitted from W_S, S cut = B0).

Inputs: 32 producer logs drafts/banked_t14_shard{0..31}/slot.log
(PAIRED p= r= e= only; alpha NOT re-verified here -- that is what
the banked verifier PASS certifies, see swarm120 §3 caveat:
shards1-31 per-shard verifier RESULT/W lines not yet banked,
sum-check owed by main) + GP factormod(g28,p) for p=3,487 only.

Method: assert e=0, p not in S_fin (double-count guard), p<=B0,
dedupe (p, r mod p), sum w(p)=sum_{m>=1,m*log p<97.5}
4*log p/(p^m+1)*f_plateau(m*log p,32.5,32.5) (bddf_plateau.py,
identical to bddf_t14_shards.plateau_weight). W_S: assert
sum f*e=27 per p in {3,487}, drop Q=p^f>B0 and p=2, sum w(Q) once
per distinct ideal (ramification e does NOT multiply). W_S is a
lower bound (p=2 + S>B0 omitted). Quote both margins with
(A,B_taper,B0,S-inclusion); excl-S must be <0 (construction check),
incl-S-odd-lb >0 is the numeric gate. Pays nothing by itself:
delta_paid=0, poitou_owed=1, grh=1, closes=0.

Self-test mutations (run first, must all behave): S record present
=> reject; dupe => dropped once; e=2 S ideal counted once;
excl-S>0 => fail; plus e!=0 / p>B0 paired rejects, Q>B0 and p=2
S-ideal drops, sum f*e!=27 reject.

Expected (swarm120 §2): records=348145 dupes=0
W_paired_plateau=45.1027473259 W_S_odd_lb=3.0085746244 (9 ideals)
margin_excl_S=-0.8646 margin_incl_S_odd=+2.1440 shard0_W=32.5276.
Runtime ~16s local.
"""
import math, os, re, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402

S_FIN = [2, 3, 487, 48779677, 172948729, 125247914016097,
         1659235422904441]
A_PLAT, BT_PLAT, CEILING, B0, NSHARD = 32.5, 32.5, 45.9673, 5000000, 32
W_ALL_ENVELOPE = 45.8967  # priced all-ideals envelope, rho denom only
EXP_RECORDS, EXP_W_PAIRED = 348145, 45.1027473259
EXP_W_S, EXP_MARGIN_INCL, EXP_SHARD0_W = 3.0085746244, 2.1440, 32.5276

_cache = {}


def weight(q):
    """Plateau weight of a prime ideal of norm q (once, e-free)."""
    if q not in _cache:
        lq, w, m = math.log(q), 0.0, 1
        while m * lq < A_PLAT + 2 * BT_PLAT:
            w += 4 * lq / (q ** m + 1) * f_plateau(m * lq, A_PLAT, BT_PLAT)
            m += 1
        _cache[q] = w
    return _cache[q]


def score_records(records):
    """records: iterable of (p,r,e). Returns (W, n_kept, dupes).
    Raises ValueError on S prime / e!=0 / p>B0 (reject, never skip)."""
    seen, w, dupes = set(), 0.0, 0
    for p, r, e in records:
        if p in S_FIN:
            raise ValueError(f"S record present p={p} (double-count)")
        if e != 0:
            raise ValueError(f"paired e!=0 p={p} e={e}")
        if p > B0:
            raise ValueError(f"paired p>B0 p={p}")
        key = (p, r % p)
        if key in seen:
            dupes += 1
            continue
        seen.add(key)
        w += weight(p)
    return w, len(seen), dupes


def ws_from_ideals(ideals):
    """ideals: iterable of (p,f,e) for odd S primes. Returns
    (W_S_odd_lb, n_included). Each distinct ideal counted ONCE
    regardless of e; Q=p^f>B0 dropped; p=2 dropped (omitted lb).
    Raises if sum f*e != 27 for any p present."""
    by_p = {}
    for p, f, e in ideals:
        by_p.setdefault(p, []).append((f, e))
    w, n = 0.0, 0
    for p, fes in sorted(by_p.items()):
        if sum(f * e for f, e in fes) != 27:
            raise ValueError(f"sum f*e != 27 at p={p}: {fes}")
        if p == 2:
            continue
        for f, e in fes:
            q = p ** f
            if q > B0:
                continue
            w += weight(q)  # once per ideal; e does not multiply
            n += 1
    return w, n


def margins(w_paired, w_s):
    excl = w_paired - CEILING
    incl = w_paired + w_s - CEILING
    if excl > 0:
        raise ValueError(f"excl-S margin >0 ({excl:+.4f}): "
                         "bug/double-count signal, STOP")
    return excl, incl


def self_tests():
    ok = []
    def rejects(name, fn):
        try:
            fn()
        except ValueError:
            ok.append(name); return
        raise AssertionError(f"mutation not rejected: {name}")
    rejects("s_record_reject", lambda: score_records([(3, 1, 0)]))
    rejects("s487_record_reject", lambda: score_records([(487, 1, 0)]))
    rejects("e_nonzero_reject", lambda: score_records([(11, 9, 1)]))
    rejects("p_gt_b0_reject", lambda: score_records([(5000011, 1, 0)]))
    w1, n1, d1 = score_records([(11, 9, 0), (11, 9, 0), (11, 20, 0)])
    assert (n1, d1) == (1, 2) and abs(w1 - weight(11)) < 1e-12
    ok.append("dupe_dropped_once")  # r mod p: 20 mod 11 == 9
    # e=2 ideal counted once: p=487 shape (1,1),(1,2),(2,1),(22,1)
    w_s, n_s = ws_from_ideals([(487, 1, 1), (487, 1, 2),
                               (487, 2, 1), (487, 22, 1)])
    assert n_s == 3
    assert abs(w_s - (2 * weight(487) + weight(487 ** 2))) < 1e-12
    ok.append("e2_ideal_counted_once_q_gt_b0_dropped")
    w2, n2 = ws_from_ideals([(2, 27, 1)])  # p=2 omitted from lb
    assert (w2, n2) == (0.0, 0)
    ok.append("p2_omitted")
    rejects("sum_fe_ne_27_reject",
            lambda: ws_from_ideals([(3, 1, 1), (3, 2, 1)]))
    rejects("excl_s_positive_fail", lambda: margins(CEILING + 0.1, 3.0))
    excl, incl = margins(45.1027473259, 3.0085746244)
    assert abs(excl - (-0.8646)) < 5e-5 and abs(incl - 2.1440) < 5e-5
    ok.append("margin_arithmetic")
    return ok


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t14_ws_scorer fail=no_gp delta_paid=0")


def gp_s_ideals():
    """factormod(g28,p), p=3,487: returns [(p,f,e),...]."""
    script = (
        "g=x^27+4*sum(i=0,26,x^i);"
        "forprime_dummy=0;"
        "foreach([3,487],p,my(F=factormod(g,p));"
        "for(j=1,matsize(F)[1],"
        "print(\"SIDEAL p=\",p,\" f=\",poldegree(F[j,1]),"
        "\" e=\",F[j,2])));"
        "quit;\n")
    out = subprocess.run([find_gp(), "-q"], input=script,
                         capture_output=True, text=True, timeout=120)
    if out.returncode != 0:
        raise SystemExit(f"RESULT bddf_t14_ws_scorer fail=gp_rc"
                         f"={out.returncode} err={out.stderr[:200]}")
    ideals = [(int(a), int(b), int(c)) for a, b, c in
              re.findall(r"SIDEAL p=(\d+) f=(\d+) e=(\d+)", out.stdout)]
    assert sorted({p for p, _, _ in ideals}) == [3, 487], ideals
    return ideals


PAIRED_RE = re.compile(r"^PAIRED p=(\d+) r=(-?\d+) e=(\d+)")


def main():
    t0 = time.time()
    muts = self_tests()
    print(f"self_tests={len(muts)}/{len(muts)} pass: {','.join(muts)}")
    per_shard, all_records = [], []
    for k in range(NSHARD):
        path = ROOT / "drafts" / f"banked_t14_shard{k}" / "slot.log"
        recs = []
        with path.open() as fh:
            for line in fh:
                m = PAIRED_RE.match(line)
                if m:
                    recs.append(tuple(int(x) for x in m.groups()))
        w_k, n_k, d_k = score_records(recs)
        per_shard.append((k, n_k, d_k, w_k))
        all_records.extend(recs)
    w_paired, records, dupes = score_records(all_records)
    ideals = gp_s_ideals()
    w_s, n_s = ws_from_ideals(ideals)
    excl, incl = margins(w_paired, w_s)
    shard0_w = per_shard[0][3]
    print(f"t14 BDDF numeric fold: B0={B0} A=B_taper={A_PLAT} "
          f"ceiling={CEILING}")
    print(f"  records={records} dupes_dropped={dupes} "
          f"(alpha not re-checked; banked verifier PASS, swarm120 §3)")
    print(f"  W_paired_plateau={w_paired:.10f}")
    print(f"  W_S_odd_lb={w_s:.10f} ({n_s} ideals p=3,487; "
          f"p=2 + S>B0 omitted) ideals={sorted(ideals)}")
    print(f"  margin_excl_S={excl:+.4f} margin_incl_S_odd={incl:+.4f}"
          f" [L=Cl_S quotient; S gain load-bearing; Poitou debt 3]")
    print(f"  rho_deg1={w_paired / W_ALL_ENVELOPE:.4f} "
          f"frac_needed_incl={(CEILING - w_s) / w_paired:.4f}")
    print("  per_shard_W=" + ",".join(f"{w:.10f}"
                                       for _, _, _, w in per_shard))
    assert records == EXP_RECORDS, records
    assert dupes == 0, dupes
    assert abs(w_paired - EXP_W_PAIRED) < 1e-6, w_paired
    assert abs(w_s - EXP_W_S) < 1e-9, w_s
    assert abs(incl - EXP_MARGIN_INCL) < 5e-5, incl
    assert abs(shard0_w - EXP_SHARD0_W) < 5e-5, shard0_w
    assert n_s == 9, n_s
    print(f"RESULT bddf_t14_ws_scorer scorer_run=1 "
          f"elapsed_s={time.time() - t0:.0f} records={records} "
          f"dupes={dupes} shard0_W_match={shard0_w:.4f} "
          f"W_paired_plateau={w_paired:.10f} "
          f"W_S_odd_lb={w_s:.10f} s_odd_ideals={n_s} "
          f"margin_excl_S={excl:+.4f} margin_incl_S_odd={incl:+.4f} "
          f"ceiling={CEILING} A=B_taper={A_PLAT} B0={B0} "
          f"rho_deg1={w_paired / W_ALL_ENVELOPE:.4f} "
          f"mutations={len(muts)}/{len(muts)} "
          f"caveat=shards1_31_verifier_W_lines_not_banked_sumcheck_owed "
          f"delta_paid=0 poitou_owed=1 grh=1 closes=0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
