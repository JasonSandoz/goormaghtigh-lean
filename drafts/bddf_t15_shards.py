#!/usr/bin/env python3
"""BDDF t15 pairing shard emit (cutoff p<=1,000,000, 16 shards) + verifier.

DELTA ONLY. No git/Lean/heavy CAS dispatch (parent dispatches).
Port of drafts/bddf_t14_shards.py per drafts/swarm129_delta_t15_pairing.md
(pricing) + drafts/swarm128_delta_t15_envelope.md (measured envelope).
t=15: K=Q[z]/(g30), g30=z^29+4(z^28+...+1), n=29, r1=1,
kerDimUpper=5, threshold 12, honest slack B=7, forbidden
unramified degree d=2^(B+1)=256, index 49152=2^14*3 (Dedekind
valid at all p not in {2,3}), S_fin=[2,3,3559559,338336653,
43188611737,3606249139079], computed clgp trivial (order 1,
cyc []), fu=14 (GRH, drafts/t15_selmer_fast_v3.json).
delta_class<=5 OPEN; delta_paid=0 always, GRH label whole,
poitou_owed=1, certified=0, closes=0.

WHOLE TUPLE (never quote a margin without it): actual_opt
A=58, B_taper=60, ceiling=48.2885, envelope B0=3,000,000 frozen,
W_exclS=49.4730, W_S(p=2,3)=6.1000125633, margin incl-S
envelope +7.2845, rho_needed incl-S 0.8689, certified non-S
weight needed = ceiling-W_S = 42.1885. Never mix with density
params (32.5/32.5, ceiling 47.8360, rho 0.8851).
WHY CUTOFF 1e6 (subset of frozen envelope B0=3e6, same f):
degree-1 candidates p<=1e6 number 78,490 with priced
W_deg1(58,60)=44.6746, margin incl-S +2.4861 if every candidate
pairs and verifies (break-even cutoff ~5.3e5; the 147 deg>=2
ideals of weight 0.5296 are already excluded from that price --
a degree-1 producer can never capture them). Full-range pairing
to 3e6 (217,156 cands, margin +6.7549) buys margin nobody needs
at 2.8x the candidates; do not dispatch it. The +2.49 buffer
absorbs producer skips / verifier rejects (t14: skip=0,
paired=candidates on all 32 shards, verifier rejected=0).
PAIRING SHAPE: computed Cl trivial => pairing collapses to
principal witnesses e=0, (alpha)=(p,z-r), certified per prime
by exact alpha witness, no bnf trust (t11/t12/t14 shape).
Index primes {2,3} are exactly the small S primes: excluded
from candidates AND rejected by the verifier (Dedekind invalid,
double-count guard); big S primes are all >1e6, absent from
the truncated range anyway.

EMIT (--emit-dir DIR, default drafts/, refuse-overwrite): 16 GP
shards bddf_t15_shard<K>.gp, shard k primes in (62500k,
62500(k+1)], k=0..15, partition of (0,1e6] asserted (~4.5-6.5k
candidates each, priced 1-3 min + bnfinit per shard). Each shard:
default(parisize,2e9) before bnfinit (stack trap), bnfinit(g,1)
assert clgp=1 cyc=[] fu=14 else ABORT RESULT (if bnfinit aborts:
STOP, pairing shape changes to non-principal e coords, reprice;
do not force e=0), forprime factor(Mod(g,p)) degree-1 roots,
skip p in {2,3}, idealprimedec match (p,z-r),
bnfisprincipal(bnf,pr,1), alpha=nfbasistoalg(bnf,res[2])
power-basis Mod form (res[2] alone is integral-basis vector,
not parseable). Records:
  PAIRED p=<p> r=<r> e=0 alpha=Mod(...)
  SKIP p=<p> r=<r> why=not_principal_or_no_prime|coord_outside
Heartbeat every 2000 primes; RESULT bddf_t15_pairing_gp last;
missing RESULT = slot failure (GP false-green).
Dispatch (parent, per shard K=0..15, script+shards pushed first
under standing H2 scope; wrong-ref runs are vacuous, require
RESULT+EXIT in slot.log; caps inside frozen cap900):
  gh workflow run heavy-slot.yml
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
    -f target=drafts/bddf_t15_shard<K>.gp
    -f inner_timeout_seconds=900 -f timeout_minutes=30
Acceptance: slot.log EXIT:0 + RESULT + PAIRED records scored by
--verify-log, never producer counts; dedupe (p,r) across shards.
Verified margin incl-S >= +1.0 on the full deduped 16-shard set
(priced +2.4861). If margin in [0,+1) or negative (skip/reject
rate far above t14's 0): extension shards (1e6,2e6] via
--lo 1000000 --b0 2000000 --nshard 16 --shard-offset 16, same
caps, priced +2.70 weight, still inside frozen B0=3e6, no new
decision needed.

VERIFIER (--t 15 --index 49152 --verify-log FILE...; t/index are
asserted, never defaulted -- bddf_prime_witness defaults index
only for t=12, so a t15 run without --index 49152 returns all
UNVERIFIED and looks like mass rejection): exact via
bddf_prime_witness.verify(t=15,index=49152): p prime <=cutoff,
p not in S_fin (double-count guard; S weight free in W_S),
g(r)=0 mod p, alpha integral, alpha in (p,z-r), |N(alpha)|=p
exact. Then [p]=0 in Cl_true, splits in putative Cl_S-quotient
L. W_paired at A=58, B_taper=60; margin_incl_S = W_paired +
W_S(6.1000125633) - ceiling(48.2885), printed whole. Exit 0 iff
every deduped record VERIFIED (integrity); the >=+1.0 margin
acceptance applies only to the full 16-shard deduped set, so a
single-shard verify can pass integrity with margin_ge_1=0.
Standalone equivalent for REDUCED-format logs:
  python3 drafts/bddf_prime_witness.py --t 15 --index 49152 --log FILE
delta_paid=0 regardless; Poitou formalisation/Lean consumption
owed before any delta_class payment.

SELF-TEST (--self-test): toy-verify ONE prime only (p=19, sole
root r=17 mod 19, asserted in-code): emit a 1-prime toy shard
(18,19] to a temp dir, run GP locally, exact-verify its single
PAIRED record, reject 5 mutations. No production shard is
emitted or run. --check: export/bounds/parameter asserts only.

Friction: rho_needed=0.8689 reads as "capture 87% of 217k
ideals" and prices like a full-range campaign; weight is
log-concentrated, so p<=1e6 (36% of candidates) captures 90%
of excl-S weight. Rule: price pairing lanes from checkpoint W
curves, not candidate counts; subtract exact deg>=2 weight
(0.5296) before quoting any truncated-cutoff margin; shard
verifier commands carry (t,index)=(15,49152) explicitly,
asserted against the export, in the emitted command.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys, time
import tempfile
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "t15_selmer_fast_v3.json"
S_FIN = [2, 3, 3559559, 338336653, 43188611737, 3606249139079]
T, N, B, D, INDEX = 15, 29, 7, 256, 49152
A_PLAT, BT_PLAT, CEILING = 58.0, 60.0, 48.2885
W_S = 6.1000125633
NEED_NON_S = CEILING - W_S  # 42.1884874367, quoted 42.1885
B0_ENVELOPE = 3000000
DEFAULT_B0, NSHARD = 1000000, 16  # pairing cutoff, subset of envelope
TOY_P, TOY_R = 19, 17  # sole root of g30 mod 19, asserted in self-test


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t15_shards fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["clgpCyc"], e["fuCount"], e["slack"]) == \
        (15, 29, 12, 5, INDEX, S_FIN, 1, [], 14, 7)
    assert abs(math.log(abs(int(e["fieldDisc"]))) - 138.2965) < 1e-3
    assert INDEX == 2**14 * 3 and DEFAULT_B0 < B0_ENVELOPE
    assert all(p > DEFAULT_B0 for p in S_FIN[2:])
    return e


def plateau_weight(p):
    lp, w, m = math.log(p), 0.0, 1
    while m * lp < A_PLAT + 2 * BT_PLAT:
        w += 4 * lp / (p ** m + 1) * f_plateau(m * lp, A_PLAT, BT_PLAT)
        m += 1
    return w


def shard_bounds(b0, nshard, lo=0):
    assert 0 <= lo < b0 <= B0_ENVELOPE, (lo, b0)
    assert (b0 - lo) % nshard == 0, (lo, b0, nshard)
    width = (b0 - lo) // nshard
    bounds = [(lo + width * k, lo + width * (k + 1))
              for k in range(nshard)]
    assert bounds[0][0] == lo and bounds[-1][1] == b0
    assert all(bounds[k][1] == bounds[k + 1][0]
               for k in range(nshard - 1))
    return bounds


def gp_shard(k, lo, hi, b0):
    skip = "||".join(f"p=={p}" for p in S_FIN if p <= b0)
    return f"""\\\\ BDDF t15 PAIRING shard {k}: primes ({lo},{hi}], cutoff={b0}.
\\\\ Generated by drafts/bddf_t15_shards.py, UNRUN. Computed clgp
\\\\ trivial => pairing=principal e=0 only. S primes {{2,3}} skipped
\\\\ (free W_S, double-count guard; also the index primes).
\\\\ alpha=nfbasistoalg(bnf,res[2]) power-basis Mod form; res[2]
\\\\ alone NOT parseable witness. A=58 B_taper=60 ceiling=48.2885.
\\\\ Labels: GRH ambient, delta_class<=5 OPEN, delta_paid=0.
default(parisize,2000000000);
testone(bnf,g,p,r)={{my(prs=idealprimedec(bnf,p),pr=0);for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));if(pr==0,return(0));my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));if(res==0||#res<2,return(0));if(#res[1]!=0,print("SKIP p=",p," r=",r%p," why=coord_outside e=",res[1]);return(-1));print("PAIRED p=",p," r=",r%p," e=0 alpha=",nfbasistoalg(bnf,res[2]));return(1)}};
main()={{my(g=x^29+4*sum(i=0,28,x^i),t0=getwalltime(),cand=0,paired=0,skip=0,np=0);
print("START bddf_t15_pairing_gp shard={k} lo={lo} hi={hi} gp=",version());
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||bnf.clgp[2]!=[]||#bnf.fu!=14,print("RESULT bddf_t15_pairing_gp shard={k} ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
forprime(p={lo + 1},{hi},if({skip},next);np++;
 if(np%2000==0,print("heartbeat shard={k} p=",p," cand=",cand," paired=",paired," skip=",skip," elapsed_ms=",getwalltime()-t0));
 my(f=factor(Mod(g,p)));
 for(j=1,#f[,1],my(lf=lift(f[j,1]));if(poldegree(lf)==1,cand++;my(v=testone(bnf,g,p,-polcoeff(lf,0)));if(v==1,paired++,skip++;if(v==0,print("SKIP p=",p," r=",(-polcoeff(lf,0))%p," why=not_principal_or_no_prime"))))));
print("RESULT bddf_t15_pairing_gp shard={k} lo={lo} hi={hi} primes=",np," candidates=",cand," paired=",paired," skipped=",skip," cutoff={b0} A=58 B_taper=60 ceiling=48.2885 index=49152 elapsed_ms=",getwalltime()-t0," delta_paid=0 grh=1")}};
main();quit;
"""


def emit_shards(outdir, b0, nshard, lo=0, shard_offset=0):
    bounds = shard_bounds(b0, nshard, lo)
    paths = [outdir / f"bddf_t15_shard{shard_offset + k}.gp"
             for k in range(nshard)]
    for p in paths:
        if p.exists():
            raise SystemExit(f"refuse overwrite {p}")
    shas = []
    for k, ((slo, shi), p) in enumerate(zip(bounds, paths)):
        txt = gp_shard(shard_offset + k, slo, shi, b0)
        p.write_text(txt)
        shas.append(hashlib.sha256(txt.encode()).hexdigest())
    return paths, bounds, shas


def records_from_log(path):
    recs = []
    for line in Path(path).read_text().splitlines():
        m = re.search(r"PAIRED\s+p=(\d+)\s+r=(\d+)\s+e=(\d+)\s+alpha=(.+)$",
                      line)
        if m:
            recs.append((int(m.group(1)), int(m.group(2)),
                         int(m.group(3)), wit.parse_gp_poly(m.group(4))))
    return recs


def verify_record(p, r, e, coeffs, b0, lo=0):
    if e != 0:
        return "REJECTED", "e_not_0_clgp_trivial"
    if p in S_FIN:
        return "REJECTED", "s_prime_double_count"
    if p > b0:
        return "REJECTED", "p_above_cutoff"
    if p <= lo:
        return "REJECTED", "p_at_or_below_lo"
    return wit.verify(T, p, r, coeffs, INDEX)


def verify_logs(paths, b0, lo=0, progress_every=1000):
    t_parse = time.monotonic()
    recs = []
    for i, path in enumerate(paths, 1):
        recs.extend(records_from_log(path))
        print(f"PROGRESS parse file={i}/{len(paths)} "
              f"recs_so_far={len(recs)} "
              f"elapsed_s={time.monotonic() - t_parse:.1f}",
              flush=True)
    seen, uniq = set(), []
    for rec in recs:
        key = (rec[0], rec[1] % rec[0])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    print(f"PROGRESS verify_start logs={len(paths)} "
          f"records={len(uniq)} "
          f"dupes_dropped={len(recs) - len(uniq)}", flush=True)
    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    w = 0.0
    t_verify = time.monotonic()
    for done, (p, r, e, coeffs) in enumerate(uniq, 1):
        status, why = verify_record(p, r, e, coeffs, b0, lo)
        counts[status] += 1
        if status == "VERIFIED":
            w += plateau_weight(p)
        else:
            print(f"{status} p={p} r={r % p} e={e} why={why}",
                  flush=True)
        if progress_every and done % progress_every == 0:
            elapsed = time.monotonic() - t_verify
            print(f"PROGRESS verify done={done}/{len(uniq)} "
                  f"verified={counts['VERIFIED']} "
                  f"rejected={counts['REJECTED']} "
                  f"unverified={counts['UNVERIFIED']} "
                  f"elapsed_s={elapsed:.1f} "
                  f"ms_per_rec={elapsed * 1000 / done:.2f} "
                  f"eta_s={(len(uniq) - done) * elapsed / done:.1f}",
                  flush=True)
    ok = counts["VERIFIED"] == len(uniq) and uniq
    margin = w + W_S - CEILING
    print(f"RESULT bddf_t15_shards_verify t={T} index={INDEX} "
          f"logs={len(paths)} "
          f"records={len(uniq)} dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_paired={w:.4f} A={A_PLAT:g} B_taper={BT_PLAT:g} "
          f"W_S={W_S} ceiling={CEILING} need_nonS={NEED_NON_S:.4f} "
          f"margin_incl_S={margin:+.4f} margin_ge_1={int(margin >= 1.0)} "
          f"lo={lo} cutoff={b0} pass={int(bool(ok))} "
          f"poitou_owed=1 delta_paid=0 grh=1", flush=True)
    return 0 if ok else 1


def check():
    bounds = shard_bounds(DEFAULT_B0, NSHARD)
    assert len(bounds) == 16 and bounds[0] == (0, 62500) \
        and bounds[-1] == (937500, 1000000)
    ext = shard_bounds(2000000, 16, lo=1000000)
    assert ext[0] == (1000000, 1062500) and ext[-1] == (1937500, 2000000)
    txt = gp_shard(0, *bounds[0], DEFAULT_B0)
    assert "p==2||p==3" in txt and "p==3559559" not in txt
    assert "#bnf.fu!=14" in txt and "nfbasistoalg(bnf,res[2])" in txt
    assert "default(parisize,2000000000);" in txt
    assert "x^29+4*sum(i=0,28,x^i)" in txt
    assert txt.rstrip().endswith("main();quit;")
    assert plateau_weight(19) > plateau_weight(999983) > 0
    print(f"RESULT bddf_t15_shards check=1 t={T} index={INDEX} "
          f"A={A_PLAT:g} B_taper={BT_PLAT:g} ceiling={CEILING} "
          f"W_S={W_S} need_nonS={NEED_NON_S:.4f} cutoff={DEFAULT_B0} "
          f"B0_envelope={B0_ENVELOPE} shards={NSHARD} width=62500 "
          f"extension_bounds_ok=1 gp_run=0 delta_paid=0 grh=1")
    return 0


def self_test():
    # toy-verify ONE prime only: p=19, sole root r=17 (asserted),
    # 1-prime toy shard (18,19] in a temp dir, exact-verify record.
    roots = [r for r in range(TOY_P) if wit.gmod(r, TOY_P, N) == 0]
    assert roots == [TOY_R], roots
    assert TOY_P not in S_FIN and INDEX % TOY_P != 0
    with tempfile.TemporaryDirectory() as td:
        paths, bounds, shas = emit_shards(Path(td), TOY_P, 1,
                                          lo=TOY_P - 1)
        assert bounds == [(TOY_P - 1, TOY_P)] and len(shas) == 1
        txt = paths[0].read_text()
        assert "nfbasistoalg(bnf,res[2])" in txt
        assert "default(parisize,2000000000);" in txt
        assert "p==2||p==3" in txt and "p==3559559" not in txt
        assert txt.rstrip().endswith("main();quit;")
        try:
            emit_shards(Path(td), TOY_P, 1, lo=TOY_P - 1)
            raise AssertionError("overwrite not refused")
        except SystemExit:
            pass
        t0 = time.monotonic()
        out = subprocess.run([find_gp(), "-q", str(paths[0])],
                             capture_output=True, text=True, timeout=600,
                             stdin=subprocess.DEVNULL)
        gp_s = time.monotonic() - t0
        assert out.returncode == 0, out.stderr[:500]
        assert "clgp=1" in out.stdout and "fu=14" in out.stdout, \
            out.stdout[-1000:]
        assert "RESULT bddf_t15_pairing_gp shard=0 " in out.stdout
        assert "candidates=1" in out.stdout \
            and "paired=1" in out.stdout \
            and "skipped=0" in out.stdout, out.stdout[-1000:]
        log = Path(td) / "toy.log"
        log.write_text(out.stdout)
        recs = records_from_log(log)
        assert len(recs) == 1, recs
        p, r, e, coeffs = recs[0]
        assert (p, r, e) == (TOY_P, TOY_R, 0), recs[0][:3]
        status, why = verify_record(p, r, e, coeffs, DEFAULT_B0)
        assert status == "VERIFIED", (p, r, status, why)
        assert verify_logs([log], DEFAULT_B0) == 0
        muts = [(p, r, 1, coeffs), (p, r, e, [2 * c for c in coeffs]),
                (p, (r + 1) % p, e, coeffs), (3, r, e, coeffs),
                (p, r, e, [Fraction(1)])]
        for mp, mr, me, mc in muts:
            status, _ = verify_record(mp, mr, me, mc, DEFAULT_B0)
            assert status == "REJECTED", (mp, mr, me, status)
    assert check() == 0
    print(f"RESULT bddf_t15_shards self_test=1 toy_prime={TOY_P} "
          f"toy_r={TOY_R} toy_paired=1 toy_verified=1 "
          f"mutations_rejected=5 gp_elapsed_s={gp_s:.1f} "
          f"prod_shards={NSHARD} cutoff={DEFAULT_B0} "
          f"A={A_PLAT:g} B_taper={BT_PLAT:g} ceiling={CEILING} "
          f"index={INDEX} delta_paid=0 grh=1")
    return 0


def main():
    try:
        sys.stdout.reconfigure(line_buffering=True)
    except (AttributeError, ValueError):
        pass
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=T)
    ap.add_argument("--index", type=int, default=INDEX)
    ap.add_argument("--b0", type=int, default=DEFAULT_B0,
                    help="pairing cutoff (hi bound), default 1000000")
    ap.add_argument("--lo", type=int, default=0,
                    help="lo bound, >0 only for extension shards")
    ap.add_argument("--nshard", type=int, default=NSHARD)
    ap.add_argument("--shard-offset", type=int, default=0)
    ap.add_argument("--emit-dir", type=Path)
    ap.add_argument("--verify-log", type=Path, nargs="+")
    ap.add_argument("--progress-every", type=int, default=1000)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    assert (a.t, a.index) == (15, 49152), \
        f"verifier must carry --t 15 --index 49152, got --t {a.t} " \
        f"--index {a.index} (index defaults only for t=12)"
    load_export()
    if a.self_test:
        return self_test()
    if a.check:
        return check()
    if a.verify_log:
        return verify_logs(a.verify_log, a.b0, a.lo, a.progress_every)
    outdir = a.emit_dir or (ROOT / "drafts")
    paths, bounds, shas = emit_shards(outdir, a.b0, a.nshard,
                                      a.lo, a.shard_offset)
    for k, ((lo, hi), p, sha) in enumerate(zip(bounds, paths, shas)):
        print(f"shard={a.shard_offset + k} lo={lo} hi={hi} "
              f"path={p} sha256={sha}")
    print(f"RESULT bddf_t15_shards_emit t={T} index={INDEX} "
          f"lo={a.lo} cutoff={a.b0} shards={a.nshard} "
          f"width={bounds[0][1] - bounds[0][0]} A={A_PLAT:g} "
          f"B_taper={BT_PLAT:g} ceiling={CEILING} W_S={W_S} "
          f"gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
