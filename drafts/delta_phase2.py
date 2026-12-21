#!/usr/bin/env python3
"""DELTA ONLY: what remains of t9 bnfcertify after Phase-1 shards.

No git/Lean/heavy run by this script. It (a) re-verifies the banked
Phase-1 shard aggregate, (b) prices Phase 2 from the certified ladder,
(c) scores a full-certify slot.log for Phase-2 evidence, and
(d) prints gated dispatch lines / emits a Phase-2-only GP evidence
file. Building/printing authorises nothing.

State (2026-12-21): t9, K=Q[z]/(x^17+4*sum_{i=0}^{16}x^i), sig (1,8),
computed clgp=2 (cyc [2]), fu=8, reg=436575628.84, slack B=2.
Phase-1 shards 16/16 complete, bad=0, tested=2870111 prime ideals of
norm <= BOUND1=47685028, e=bnfisprincipal in {0,1} everywhere
(drafts/delta_shard_aggregate.md). delta_paid=0, GRH label whole.

What bnfcertify still owes, exactly (PARI debug semantics, verified
on toy fields this session, GP 2.17.4, certify_one.gp MODE=diag):
  PHASE 1 [CLASS GROUP]:  Testing primes <= B1   (t9 B1=47685028)
  PHASE 2 [UNITS/RELATIONS]: Testing primes <= B2 (t9 B2 unprinted
      until a single run gets past Phase 1; B2 << B1 on the ladder)
  quotient bnfcertify(bnf,1) = Phase 1 ONLY (toy t3 verified:
      PHASE 1 bound 11, quotient=1, no PHASE 2 line).
So Phase 2 is a second, much smaller primes-good test, NOT a unit
saturation search and NOT analytic. Ladder measured diag cert=1:
  t   B1        B2     B2/B1    reg
  3   11        4      0.364    7.91
  4   86        12     0.140    86.5
  5   883       38     0.043    791
  6   3652      148    0.041    9457
  7   158265    2962   0.019    530621
  8   2598605   ?      ?        1.77e7 (diag killed in Phase 1
                                   at local timeout; cert=1 on
                                   record from earlier ladder)
  9   47685028  ?      ?        4.37e8
Extrapolations below are ESTIMATES (log-linear fits), never the
exact PARI bound: the specific Zimmert-twin bound PARI uses is
undocumented (Belabas, pari-users 2008-04-30: bound is based on
Zimmert twin classes C vs D*C^-1, specific form unreferenced).
Every estimate puts B2(t9) orders below B1, hence:
  * Phase-2 prime ideals are a SUBSET of the shard-tested ideals
    (norm <= B2 < B1, same bnfisprincipal e in {0,1}, bad=0), so
    no bad prime can appear in Phase 2 if B2<B1 and shard/internal
    semantics agree (spot identity pinned per shard at p=2 only;
    full equivalence is the assembly gap, see below).
  * Cost is negligible next to Phase 1 (~771s internal linear):
    seconds at internal rate 61886 p-units/s, minutes at GP shard
    rate ~1068 tested/s even for B2=5e6.
  * Therefore the already-authorised single full run cap1800
    (Jason "Ok so do it" 2026-12-21, run 50854840015) is predicted
    to return cert=1 iff internal Phase 1 matches shard semantics;
    its slot.log PHASE 2 bound line is the exact B2 artefact.
    Do NOT redispatch while that run is live/unfolded.

Remaining routes, in order:
  R-A (incumbent): score cap1800 slot.log with --score below.
      cert=1 + EXIT:0 => delta_class(t9)=0 (and delta_unit=0),
      GRH removed at t9 only. EXIT:124 after PHASE 2 line prices
      Phase 2 exactly; cap raise is a Jason decision, no silent
      escalation. cert=0 => STOP, rederive ambient.
  R-B (assembly, no rerun): shards + Zimmert-twin bound provenance
      + bnfisprincipal/testprimes equivalence => quotient
      conclusion (true Cl is a quotient of computed C2, so no
      extra 2-rank: delta_class paid in the weak/rank sense),
      plus delta_unit=0 already swept => delta=0 assembly.
      Gaps owed before quoting: (1) exact B1 formula/provenance
      (printed bound alone is PARI-trusted, twin-class D handled
      how?), (2) spot identity only at p=2 per shard, other e
      returns trusted, (3) Phase-2 relations content beyond
      prime goodness, if any. Until then delta_paid=0.
  R-C (evidence only): --emit-gp writes a Phase-2-only GP loop
      over primes <= chosen bound (default 5000000, ~10x the
      largest ladder extrapolation) re-testing e in {0,1};
      a PASS is evidence, never cert=1, delta_paid=0.
  Quotient rerun bnfcertify(bnf,1) is dominated: it redoes all of
  Phase 1 internally (~771s; PARI cannot ingest shard results)
  and pays strictly less than the full run already dispatched.

Acceptance: artefact slot.log EXIT + GP RESULT verbatim; missing
RESULT = failure even at EXIT:0. Labels whole until cert=1 lands:
t9 GRH-conditional, kerDim=4/threshold6/slack B=2, cond1 separate
(enlarged Gamma), closes no curve/leaf.

Usage:
  python3 drafts/delta_phase2.py [--plan]
  python3 drafts/delta_phase2.py --check-phase1 [LOG...]
  python3 drafts/delta_phase2.py --score SLOT.LOG
  python3 drafts/delta_phase2.py --dispatch
  python3 drafts/delta_phase2.py --emit-gp [--bound 5000000]
  python3 drafts/delta_phase2.py --self-test
"""
import argparse
import glob
import math
import re
import sys
import tempfile
from pathlib import Path

BOUND1 = 47_685_028
TESTED1 = 2_870_111
RATE_INTERNAL = 61_886      # p-units/s, R4b endpoint
RATE_GP = 1_068             # tested/s, shard calibration
REF = "Goormaghtigh.goormaghtigh_conjecture.R1.H2"
# (t, B1, B2 or None, reg) measured diag ladder, GP 2.17.4
LADDER = [
    (3, 11, 4, 7.907292814917391),
    (4, 86, 12, 86.50504538231012),
    (5, 883, 38, 791.2312419552982),
    (6, 3652, 148, 9457.422820313596),
    (7, 158265, 2962, 530620.5306607043),
    (8, 2598605, None, 17747582.92750996),
    (9, BOUND1, None, 436575628.8367033),
]
SHARD_RE = re.compile(
    r"RESULT delta_shard_t9 shard=(\d+) lo=(\d+) hi=(\d+) "
    r"primes=(\d+) tested=(\d+) skip=(\d+) e0=(\d+) e1=(\d+) "
    r"bad=(\d+) spot_ok=(\d+) clgp=2 fu=8 elapsed_ms=(\d+)")


def linfit(xs, ys):
    n = len(xs)
    mx, my = sum(xs) / n, sum(ys) / n
    sxy = sum((x - mx) * (y - my) for x, y in zip(xs, ys))
    sxx = sum((x - mx) ** 2 for x in xs)
    b = sxy / sxx
    return my - b * mx, b


def b2_estimates():
    """Three labelled extrapolations of B2(t9); none is the bound."""
    rows = [r for r in LADDER if r[2] is not None]
    out = {}
    a, b = linfit([math.log(r[1]) for r in rows],
                  [math.log(r[2]) for r in rows])
    out["logB2_vs_logB1"] = math.exp(a + b * math.log(BOUND1))
    a, b = linfit([r[0] for r in rows], [math.log(r[2]) for r in rows])
    out["logB2_vs_t"] = math.exp(a + b * 9)
    # last ratio held fixed: deliberately pessimistic ceiling
    out["last_ratio_held"] = BOUND1 * rows[-1][2] / rows[-1][1]
    return out


def check_phase1(logs):
    seen = {}
    for log in logs:
        ms = SHARD_RE.findall(Path(log).read_text(errors="replace"))
        if not ms:
            return 4, f"missing shard RESULT in {log}"
        for m in ms:
            i = int(m[0])
            if i in seen:
                return 4, f"duplicate shard {i}"
            seen[i] = dict(lo=int(m[1]), hi=int(m[2]),
                           tested=int(m[4]), e0=int(m[6]),
                           e1=int(m[7]), bad=int(m[8]),
                           spot=int(m[9]))
    if sorted(seen) != list(range(16)):
        return 4, f"shard set {sorted(seen)} != 0..15"
    if seen[0]["lo"] != 2 or seen[15]["hi"] != BOUND1:
        return 4, "partition endpoints wrong"
    for i in range(15):
        if seen[i]["hi"] + 1 != seen[i + 1]["lo"]:
            return 4, f"partition gap after shard {i}"
    for i, s in seen.items():
        if s["bad"] != 0 or s["spot"] != 1:
            return 4, f"shard {i} bad/spot {s}"
        if s["e0"] + s["e1"] != s["tested"]:
            return 4, f"shard {i} e0+e1 != tested"
    tested = sum(s["tested"] for s in seen.values())
    if tested != TESTED1:
        return 4, f"tested {tested} != banked {TESTED1}"
    return 0, (f"phase1_complete=1 tested={tested} bad=0 "
               f"bound1={BOUND1} phase2_owed=1 delta_paid=0")


def score(text):
    t = re.sub(r"\x1b\[[0-9;]*m", "", text)
    phases = re.findall(
        r"PHASE ([12]) \[(CLASS GROUP|UNITS/RELATIONS)\][^\n]*\n"
        r"\s*Testing primes <= (\d+)", t)
    gp = re.findall(r"^RESULT t9_certify\b.*$", t, re.M)
    cert = None
    if gp:
        m = re.search(r"\bcert=(-?\d+)", gp[-1])
        cert = int(m.group(1)) if m else None
    exits = re.findall(r"^EXIT:(-?\d+)\s*$", t, re.M)
    exit_ = int(exits[-1]) if exits else None
    b = {int(p[0]): int(p[2]) for p in phases}
    if cert == 1 and exit_ == 0 and 2 in b:
        verdict, paid = "CERTIFIED_PHASE2_SEEN", 1
    elif cert == 1 and exit_ == 0:
        verdict, paid = "CERTIFIED_NO_PHASE2_LINE", 1
    elif cert == 0:
        verdict, paid = "CERT_ZERO_STOP", 0
    elif exit_ == 124 and 2 in b:
        verdict, paid = "EXPIRY_PHASE2_PRICED", 0
    elif exit_ == 124:
        verdict, paid = "EXPIRY_PHASE1", 0
    elif exit_ == 0:
        verdict, paid = "FALSE_GREEN_NO_GP_RESULT", 0
    elif exit_ is not None:
        verdict, paid = "FAIL", 0
    else:
        verdict, paid = ("RUNNING_PHASE2" if 2 in b
                         else "RUNNING_PHASE1"), 0
    return dict(verdict=verdict, paid=paid, bound1=b.get(1),
                bound2=b.get(2), cert=cert, exit=exit_,
                bound2_lt_bound1=(None if 1 not in b or 2 not in b
                                  else int(b[2] < b[1])))


def gp_phase2(bound):
    head = (
        "\\\\ delta_phase2_t9.gp -- Phase-2-only evidence loop, "
        "primes <= %d.\n"
        "\\\\ Generated by drafts/delta_phase2.py; bound is an "
        "estimate x safety,\n"
        "\\\\ NOT the exact PARI Phase-2 bound. PASS = evidence "
        "only, never cert=1,\n"
        "\\\\ delta_paid=0. Per prime ideal norm<=bound: "
        "e=bnfisprincipal(bnf,pr,0)\n"
        "\\\\ in {0,1} (cyc=[2]); non-membership hangs "
        "(bad-prime localisation).\n" % bound)
    body = (
        'main()={my(t0=getwalltime(),g=x^17+4*sum(i=0,16,x^i),'
        'bnf=bnfinit(g,1));'
        'print("START delta_phase2_t9 bound=%d gp=",version());'
        'if(bnf.clgp[1]!=2||#bnf.fu!=8,'
        'print("RESULT delta_phase2_t9 ABORT clgp=",bnf.clgp[1],'
        '" fu=",#bnf.fu);return);'
        'my(pr0=idealprimedec(bnf,2)[1],r0=bnfisprincipal(bnf,pr0,3),'
        'spot=(idealmul(bnf,r0[2],idealfactorback(bnf,bnf.gen,r0[1]))'
        '==idealhnf(bnf,pr0)));'
        'print("stage spot_ok=",spot," e0=",r0[1]);'
        'if(!spot,print("RESULT delta_phase2_t9 ABORT spot");return);'
        'my(cnt=0,tested=0,skip=0,e0=0,e1=0,bad=0);'
        'forprime(p=2,%d,cnt++;my(L=idealprimedec(bnf,p));'
        'for(j=1,#L,my(pr=L[j],n=idealnorm(bnf,pr));'
        'if(n>%d,skip++);'
        'if(n<=%d,tested++;my(e=bnfisprincipal(bnf,pr,0));'
        'if(e==[0]~,e0++);if(e==[1]~,e1++);'
        'if(e!=[0]~&&e!=[1]~,bad++;print("BAD p=",p," norm=",n,'
        '" e=",e))));'
        'if(cnt%%20000==0,print("passing p = ",p," / %d",'
        '" tested=",tested," elapsed_ms=",getwalltime()-t0)));'
        'print("RESULT delta_phase2_t9 bound=%d primes=",cnt,'
        '" tested=",tested," skip=",skip," e0=",e0," e1=",e1,'
        '" bad=",bad," spot_ok=",spot," clgp=2 fu=8 elapsed_ms=",'
        'getwalltime()-t0," evidence_only=1 delta_paid=0")};\n'
        'main();\nquit;\n'
        % (bound, bound, bound, bound, bound, bound))
    return head + body


def plan():
    est = b2_estimates()
    print("t9 bnfcertify after Phase-1 shards: Phase 2 remains")
    print(f"  Phase1 done: tested={TESTED1} bad=0 bound1={BOUND1}")
    for t, b1, b2, reg in LADDER:
        print(f"  ladder t={t} B1={b1} B2={b2} reg={reg:.6g}")
    for k, v in est.items():
        print(f"  B2(t9) estimate {k}={v:.4g} "
              f"internal_s~{v/RATE_INTERNAL:.1f} "
              f"gp_shard_s~{v/RATE_GP:.0f} (estimate, not bound)")
    print("  routes: R-A score cap1800 run 50854840015 (do not "
          "redispatch while live); R-B assembly gaps in docstring; "
          "R-C --emit-gp evidence loop; quotient rerun dominated")
    print(f"RESULT delta_phase2 plan=1 phase1_complete=1 "
          f"phase2_owed=1 b2_est_max={max(est.values()):.4g} "
          f"b2_exact_owed=1 authorised=0 delta_paid=0 grh=1")
    return 0


def self_test():
    ok = []
    est = b2_estimates()
    assert all(0 < v < BOUND1 for v in est.values()), est
    assert est["last_ratio_held"] == max(est.values())
    ok.append("b2_estimates_below_bound1")
    # phase1 checker fixtures
    with tempfile.TemporaryDirectory() as td:
        td = Path(td)
        # synthetic partition with banked tested total
        logs, lo = [], 2
        per = TESTED1 // 16
        for i in range(16):
            hi = BOUND1 if i == 15 else lo + 1000
            tested = TESTED1 - per * 15 if i == 15 else per
            p = td / f"s{i}.log"
            p.write_text(
                f"RESULT delta_shard_t9 shard={i} lo={lo} hi={hi} "
                f"primes=100 tested={tested} skip=10 "
                f"e0={tested//2} e1={tested-tested//2} bad=0 "
                f"spot_ok=1 clgp=2 fu=8 elapsed_ms=5000\nEXIT:0\n")
            logs.append(str(p))
            lo = hi + 1
        rc, msg = check_phase1(logs)
        assert rc == 0 and "phase1_complete=1" in msg, msg
        assert check_phase1(logs[:15])[0] == 4
        bad = Path(logs[15]).read_text().replace("bad=0", "bad=1")
        Path(logs[15]).write_text(bad)
        assert check_phase1(logs)[0] == 4
        ok.append("phase1_fixtures")
    base = ("PHASE 1 [CLASS GROUP]: are all primes good ?\n"
            "  Testing primes <= 47685028\n")
    cases = [
        (base + "PHASE 2 [UNITS/RELATIONS]: are all primes good ?\n"
         "  Testing primes <= 500000\n"
         "RESULT t9_certify mode=diag cert=1 clgp=2 fu=8\nEXIT:0\n",
         "CERTIFIED_PHASE2_SEEN", 1),
        (base + "RESULT t9_certify mode=diag cert=0\nEXIT:0\n",
         "CERT_ZERO_STOP", 0),
        (base + "PHASE 2 [UNITS/RELATIONS]: are all primes good ?\n"
         "  Testing primes <= 500000\nEXIT:124\n",
         "EXPIRY_PHASE2_PRICED", 0),
        (base + "EXIT:124\n", "EXPIRY_PHASE1", 0),
        (base + "EXIT:0\n", "FALSE_GREEN_NO_GP_RESULT", 0),
        # wrapper RESULT alone never certifies
        (base + "RESULT t9_r4c_wrapper exit=0 cap=1800\nEXIT:0\n",
         "FALSE_GREEN_NO_GP_RESULT", 0),
        (base + "PHASE 2 [UNITS/RELATIONS]: are all primes good ?\n"
         "  Testing primes <= 500000\n", "RUNNING_PHASE2", 0),
    ]
    for text, want, paid in cases:
        s = score(text)
        assert s["verdict"] == want and s["paid"] == paid, (s, want)
    assert score(cases[0][0])["bound2_lt_bound1"] == 1
    ok.append("score_fixtures")
    gp = gp_phase2(5_000_000)
    assert gp.rstrip().endswith("quit;")
    assert gp.count("main()=") == 1
    assert "evidence_only=1 delta_paid=0" in gp
    assert "bnfisprincipal(bnf,pr,0)" in gp
    ok.append("gp_emit_shape")
    print(f"RESULT delta_phase2 self_test=1 checks={','.join(ok)} "
          f"b2_est_max={max(est.values()):.4g} delta_paid=0")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--plan", action="store_true")
    ap.add_argument("--check-phase1", nargs="*", metavar="LOG")
    ap.add_argument("--score", metavar="LOG")
    ap.add_argument("--dispatch", action="store_true")
    ap.add_argument("--emit-gp", action="store_true")
    ap.add_argument("--bound", type=int, default=5_000_000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args(argv)
    if a.self_test:
        return self_test()
    if a.check_phase1 is not None:
        logs = a.check_phase1 or sorted(glob.glob(
            "drafts/banked_20261221_delta_shard_t9_s*.log"))
        if not logs:
            print("RESULT delta_phase2 phase1_check=4 "
                  "reason=no_banked_shard_logs delta_paid=0")
            return 4
        rc, msg = check_phase1(logs)
        print(f"RESULT delta_phase2 phase1_check={rc} {msg}")
        return rc
    if a.score:
        s = score(Path(a.score).read_text(errors="replace"))
        print(f"RESULT delta_phase2 verdict={s['verdict']} "
              f"bound1={s['bound1']} bound2={s['bound2']} "
              f"bound2_lt_bound1={s['bound2_lt_bound1']} "
              f"cert={s['cert']} exit={s['exit']} "
              f"delta_paid={s['paid']} "
              f"grh={0 if s['paid'] else 1} closes=none")
        return 0 if s["paid"] else 1
    if a.emit_gp:
        path = Path("drafts/delta_phase2_t9.gp")
        if path.exists():
            print(f"REFUSE overwrite {path}")
            print("RESULT delta_phase2 emit=refused delta_paid=0")
            return 2
        path.write_text(gp_phase2(a.bound))
        print(f"wrote {path} bound={a.bound}")
        print("RESULT delta_phase2 emit=1 evidence_only=1 "
              "authorised=0 delta_paid=0")
        return 0
    if a.dispatch:
        print("# R-A incumbent already dispatched cap1800 run "
              "50854840015: score it, do not redispatch while live")
        print(f"gh workflow run heavy-slot.yml --ref {REF} "
              f"-f kind=gp -f target=drafts/delta_phase2_t9.gp "
              f"-f inner_timeout_seconds=600 -f timeout_minutes=30"
              f"  # R-C evidence only, after --emit-gp + main gate")
        print("RESULT delta_phase2 dispatch_printed=1 "
              "authorised=0 delta_paid=0")
        return 0
    return plan()


if __name__ == "__main__":
    sys.exit(main())

# Friction footer:
# - Trouble: "Phase 2 (units/relations)" read as an unpriced unit
#   saturation search; toy diag shows it is a second primes-good
#   test with B2 << B1, and quotient = Phase 1 only. Rule: price
#   phases from debug lines on the certified ladder, never from
#   phase names; B2 estimates carry fit name, exact bound only
#   from a slot.log PHASE 2 line.
# - Trouble: shard completion invites "certified" shorthand while
#   PARI cannot ingest shards and the twin-bound provenance /
#   equivalence gaps are open. Rule: delta_paid stays 0 in every
#   RESULT here except scorer CERTIFIED on GP cert=1 + EXIT:0;
#   assembly route lists its gaps in the docstring.
# - Measure: next artefact is cap1800 slot.log scored by --score
#   (verdict + exact bound2), 0 new Phase-2 sheets.
