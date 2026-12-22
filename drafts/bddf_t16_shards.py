#!/usr/bin/env python3
"""BDDF t16 pairing shard emit (FULL cutoff p<=6,000,000, 32 shards) + verifier.

DELTA ONLY. No git/Lean/heavy CAS dispatch (parent dispatches).
Port of drafts/bddf_t15_shards.py (itself a t14 port) per
drafts/swarm130_delta_t16_pairing.md (pricing) +
drafts/swarm129_delta_t16_envelope.md (measured envelope).
t=16: K=Q[z]/(g32), g32=z^31+4(z^30+...+1), n=31, r1=1,
kerDimUpper=5, threshold 13, honest slack B=10, forbidden
unramified degree d=2^(B+1)=512, index 32768=2^15 (Dedekind
valid at all odd p; only p=2 divides the index),
S_fin=[2,3,7,101,107,8651143,
3093114177462977494686107993820441047204845537], computed clgp
trivial (order 1, cyc []), fu=15 (GRH, certifyMode=0,
drafts/t16_selmer_fast_v3.json), isoUsed=2, log|D_K|=152.7470.
delta_class<=5 OPEN; delta_paid=0 always, GRH label whole,
poitou_owed=1, certified=0, closes=0.

WHOLE TUPLE (never quote a margin without it): actual_opt
A=65, B_taper=60, ceiling=55.9937, envelope B0=6,000,000 frozen,
W_exclS=49.8466, W_S(all S)=9.1879288114 (p=2 weight
2.1185190109 inside it), margin incl-all-S envelope +3.0407,
rho_needed incl-S 0.9485, certified non-S weight needed =
ceiling-W_S = 46.8058 = 93.90% of the excl-S envelope. Never
mix with density params (32.5/32.5, ceiling 55.7699; full-range
deg1-only density margin only +0.6651 -- the (65,60) params
are load-bearing for the buffer).
WHY FULL 6e6 (no truncation, unlike t15): degree-1 candidates
p<=6e6 number 412,437 with priced W_deg1(65,60)=49.0226,
margin incl-all-S +2.2168 if every candidate pairs and
verifies (break-even cutoff ~3.37e6; margin at 3e6 is -0.4513;
the 190 deg>=2 ideals of weight 0.8240 are already excluded
from that price -- a degree-1 producer can never capture
them, and that forfeiture is 27% of the total allowable loss
3.0407). The +2.2168 buffer is 4.52% of W_deg1 and absorbs a
weight loss rate up to 4.5% (t14: skip=0, paired=candidates
on all 32 shards, verifier rejected=0/unverified=0). There is
NO in-cap extension beyond 6e6: bounds guard asserts
b0<=6000000 always. If verified margin <0, STOP -- remaining
in-B0 recovery is a deg>=2 producer (+0.8240 max, shape
change, reprice first); beyond that is B0>6e6, a Jason cap
decision. Do not silently extend.
PAIRING SHAPE: computed Cl trivial => pairing collapses to
principal witnesses e=0, (alpha)=(p,z-r), certified per prime
by exact alpha witness, no bnf trust (t11/t12/t14/t15 shape).
Small S primes {2,3,7,101,107} are excluded from candidates
AND rejected by the verifier (their weight is free in W_S;
including them would double-count); 8651143>B0 and the huge
S prime are absent from the range anyway. Only p=2 divides
the index, so the other skipped S primes are a double-count
guard, not a Dedekind-validity guard.

EMIT (--emit-dir DIR, default drafts/, refuse-overwrite): 32 GP
shards bddf_t16_shard<K>.gp, shard k primes in (187500k,
187500(k+1)], k=0..31, partition of (0,6e6] asserted
(~11-17k candidates each, mean 12,889, priced 155-387 s +
bnfinit per shard at 12-30 ms/cand; shard logs ~7-10 MB
each, ~250 MB total -- check artifact retention before
dispatch, producer logs are the witness record). Each shard:
default(parisize,2e9) before bnfinit (stack trap), bnfinit(g,1)
assert clgp=1 cyc=[] fu=15 else ABORT RESULT (if bnfinit
aborts: STOP, pairing shape changes to non-principal e
coords, reprice; do not force e=0), forprime factor(Mod(g,p))
degree-1 roots, skip p in {2,3,7,101,107}, idealprimedec
match (p,z-r), bnfisprincipal(bnf,pr,1),
alpha=nfbasistoalg(bnf,res[2]) power-basis Mod form (res[2]
alone is integral-basis vector, not parseable). Records:
  PAIRED p=<p> r=<r> e=0 alpha=Mod(...)
  SKIP p=<p> r=<r> why=not_principal_or_no_prime|coord_outside
Heartbeat every 2000 primes; RESULT bddf_t16_pairing_gp last;
missing RESULT = slot failure (GP false-green).
Dispatch (parent, per shard K=0..31, script+shards pushed
first under standing H2 scope; wrong-ref runs are vacuous,
require RESULT+EXIT in slot.log; caps inside frozen cap900,
cap900 absorbs up to ~65 ms/cand):
  gh workflow run heavy-slot.yml
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
    -f target=drafts/bddf_t16_shard<K>.gp
    -f inner_timeout_seconds=900 -f timeout_minutes=30
Acceptance: slot.log EXIT:0 + RESULT + PAIRED records scored
by --verify-log, never producer counts; dedupe (p,r) across
shards. Verified margin incl-all-S >= +1.0 on the full
deduped 32-shard set (priced +2.2168). Margin in [0,+1):
gate still passes numerically; report buffer honestly, no
extension exists inside frozen B0. Margin <0: STOP, deg>=2
producer (+0.8240 max) then Jason B0 raise, in that order.

VERIFIER (--t 16 --index 32768 --verify-log FILE...; t/index
are asserted, never defaulted -- bddf_prime_witness defaults
index only for t=12, so a t16 run without --index 32768
returns all UNVERIFIED and looks like mass rejection): exact
via bddf_prime_witness.verify(t=16,index=32768): p prime
<=cutoff, p not in S_fin (double-count guard, checked before
the index test so p=2,3,7,101,107 are REJECTED not
UNVERIFIED), g(r)=0 mod p, alpha integral, alpha in (p,z-r),
|N(alpha)|=p exact. Then [p]=0 in Cl_true, splits in putative
Cl_S-quotient L. W_paired at A=65, B_taper=60;
margin_incl_S = W_paired + W_S(9.1879288114) -
ceiling(55.9937), printed whole with (A,B_taper,B0,S-inclusion)
-- incl-all-S, p=2 weight inside W_S. Exit 0 iff every
deduped record VERIFIED (integrity); the >=+1.0 margin
acceptance applies only to the full 32-shard deduped set, so
a single-shard verify can pass integrity with margin_ge_1=0.
Standalone equivalent for REDUCED-format logs:
  python3 drafts/bddf_prime_witness.py --t 16 --index 32768 --log FILE
delta_paid=0 regardless; Poitou formalisation/Lean consumption
owed before any delta_class payment. Note t16 cond2 production
is separately owed -- this lane is delta_class only.

SELF-TEST (--self-test): toy-verify ONE prime only (p=5, sole
root r=1 mod 5, asserted in-code; 5 not in S_fin, 32768 mod 5
!= 0): emit a 1-prime toy shard (4,5] to a temp dir, run GP
locally, exact-verify its single PAIRED record, reject 5
mutations. No production shard is emitted or run. --check:
export/bounds/parameter asserts only.

Friction: rho_needed=0.9485 vs t15's 0.8689 flips the dispatch
shape from "truncate at 1/3 of B0" to "full range, no
extension headroom"; rho alone hides the regime. Rule: quote
need_frac_excl (0.9390) and buffer_frac (0.0452) with every
rho; deg>=2 weight (0.8240) is a fixed tax on deg1-only
producers, subtracted exact norm<=C at every checkpoint;
shard verifier commands carry (t,index)=(16,32768)
explicitly, asserted against the export, in the emitted
command.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys, time
import tempfile
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "t16_selmer_fast_v3.json"
S_FIN = [2, 3, 7, 101, 107, 8651143,
         3093114177462977494686107993820441047204845537]
T, N, B, D, INDEX = 16, 31, 10, 512, 32768
A_PLAT, BT_PLAT, CEILING = 65.0, 60.0, 55.9937
W_S = 9.1879288114
NEED_NON_S = CEILING - W_S  # 46.8057711886, quoted 46.8058
B0_ENVELOPE = 6000000
DEFAULT_B0, NSHARD = 6000000, 32  # FULL envelope range, no truncation
TOY_P, TOY_R = 5, 1  # sole root of g32 mod 5, asserted in self-test


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t16_shards fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["clgpCyc"], e["fuCount"], e["slack"]) == \
        (16, 31, 13, 5, INDEX, S_FIN, 1, [], 15, 10)
    assert e["isoUsed"] == 2
    assert abs(math.log(abs(int(e["fieldDisc"]))) - 152.7470) < 1e-3
    assert INDEX == 2**15 and DEFAULT_B0 == B0_ENVELOPE
    assert [p for p in S_FIN if p <= DEFAULT_B0] == [2, 3, 7, 101, 107]
    assert all(p > DEFAULT_B0 for p in S_FIN[5:])
    return e


def plateau_weight(p):
    lp, w, m = math.log(p), 0.0, 1
    while m * lp < A_PLAT + 2 * BT_PLAT:
        w += 4 * lp / (p ** m + 1) * f_plateau(m * lp, A_PLAT, BT_PLAT)
        m += 1
    return w


def shard_bounds(b0, nshard, lo=0):
    # No extension beyond frozen B0=6e6 exists in-cap: b0 guard is
    # the stop line, not a suggestion (deg>=2 / Jason raise instead).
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
    return f"""\\\\ BDDF t16 PAIRING shard {k}: primes ({lo},{hi}], cutoff={b0}.
\\\\ Generated by drafts/bddf_t16_shards.py, UNRUN. Computed clgp
\\\\ trivial => pairing=principal e=0 only. S primes in range
\\\\ {{2,3,7,101,107}} skipped (free W_S, double-count guard; only
\\\\ p=2 divides index 32768). alpha=nfbasistoalg(bnf,res[2])
\\\\ power-basis Mod form; res[2] alone NOT parseable witness.
\\\\ A=65 B_taper=60 ceiling=55.9937. Labels: GRH ambient,
\\\\ delta_class<=5 OPEN, delta_paid=0.
default(parisize,2000000000);
testone(bnf,g,p,r)={{my(prs=idealprimedec(bnf,p),pr=0);for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));if(pr==0,return(0));my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));if(res==0||#res<2,return(0));if(#res[1]!=0,print("SKIP p=",p," r=",r%p," why=coord_outside e=",res[1]);return(-1));print("PAIRED p=",p," r=",r%p," e=0 alpha=",nfbasistoalg(bnf,res[2]));return(1)}};
main()={{my(g=x^31+4*sum(i=0,30,x^i),t0=getwalltime(),cand=0,paired=0,skip=0,np=0);
print("START bddf_t16_pairing_gp shard={k} lo={lo} hi={hi} gp=",version());
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||bnf.clgp[2]!=[]||#bnf.fu!=15,print("RESULT bddf_t16_pairing_gp shard={k} ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
forprime(p={lo + 1},{hi},if({skip},next);np++;
 if(np%2000==0,print("heartbeat shard={k} p=",p," cand=",cand," paired=",paired," skip=",skip," elapsed_ms=",getwalltime()-t0));
 my(f=factor(Mod(g,p)));
 for(j=1,#f[,1],my(lf=lift(f[j,1]));if(poldegree(lf)==1,cand++;my(v=testone(bnf,g,p,-polcoeff(lf,0)));if(v==1,paired++,skip++;if(v==0,print("SKIP p=",p," r=",(-polcoeff(lf,0))%p," why=not_principal_or_no_prime"))))));
print("RESULT bddf_t16_pairing_gp shard={k} lo={lo} hi={hi} primes=",np," candidates=",cand," paired=",paired," skipped=",skip," cutoff={b0} A=65 B_taper=60 ceiling=55.9937 index=32768 elapsed_ms=",getwalltime()-t0," delta_paid=0 grh=1")}};
main();quit;
"""


def emit_shards(outdir, b0, nshard, lo=0, shard_offset=0):
    bounds = shard_bounds(b0, nshard, lo)
    paths = [outdir / f"bddf_t16_shard{shard_offset + k}.gp"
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
    print(f"RESULT bddf_t16_shards_verify t={T} index={INDEX} "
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
    assert len(bounds) == 32 and bounds[0] == (0, 187500) \
        and bounds[-1] == (5812500, 6000000)
    # No extension: b0 beyond frozen envelope must abort, not emit.
    try:
        shard_bounds(B0_ENVELOPE + 187500, 1, lo=B0_ENVELOPE)
        raise AssertionError("extension beyond B0 not refused")
    except AssertionError as exc:
        assert "extension" not in str(exc), exc
    txt = gp_shard(0, *bounds[0], DEFAULT_B0)
    assert "p==2||p==3||p==7||p==101||p==107" in txt
    assert "p==8651143" not in txt
    assert "#bnf.fu!=15" in txt and "nfbasistoalg(bnf,res[2])" in txt
    assert "default(parisize,2000000000);" in txt
    assert "x^31+4*sum(i=0,30,x^i)" in txt
    assert txt.rstrip().endswith("main();quit;")
    assert plateau_weight(5) > plateau_weight(1000003) > 0
    print(f"RESULT bddf_t16_shards check=1 t={T} index={INDEX} "
          f"A={A_PLAT:g} B_taper={BT_PLAT:g} ceiling={CEILING} "
          f"W_S={W_S} need_nonS={NEED_NON_S:.4f} cutoff={DEFAULT_B0} "
          f"B0_envelope={B0_ENVELOPE} shards={NSHARD} width=187500 "
          f"full_range=1 extension_beyond_B0=refused gp_run=0 "
          f"delta_paid=0 grh=1")
    return 0


def self_test():
    # toy-verify ONE prime only: p=5, sole root r=1 (asserted),
    # 1-prime toy shard (4,5] in a temp dir, exact-verify record.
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
        # toy b0=5: skip list is S primes <=5 only; production
        # shard (check()) carries the full {2,3,7,101,107}.
        assert "p==2||p==3" in txt and "p==7" not in txt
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
        assert "clgp=1" in out.stdout and "fu=15" in out.stdout, \
            out.stdout[-1000:]
        assert "RESULT bddf_t16_pairing_gp shard=0 " in out.stdout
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
                (p, (r + 1) % p, e, coeffs), (7, r, e, coeffs),
                (p, r, e, [Fraction(1)])]
        for mp, mr, me, mc in muts:
            status, _ = verify_record(mp, mr, me, mc, DEFAULT_B0)
            assert status == "REJECTED", (mp, mr, me, status)
    assert check() == 0
    print(f"RESULT bddf_t16_shards self_test=1 toy_prime={TOY_P} "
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
                    help="pairing cutoff (hi bound), default 6000000 "
                         "(full frozen envelope; >6000000 refused)")
    ap.add_argument("--lo", type=int, default=0,
                    help="lo bound (toy/subrange only; no extension "
                         "beyond 6000000 exists in-cap)")
    ap.add_argument("--nshard", type=int, default=NSHARD)
    ap.add_argument("--shard-offset", type=int, default=0)
    ap.add_argument("--emit-dir", type=Path)
    ap.add_argument("--verify-log", type=Path, nargs="+")
    ap.add_argument("--progress-every", type=int, default=1000)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    assert (a.t, a.index) == (16, 32768), \
        f"verifier must carry --t 16 --index 32768, got --t {a.t} " \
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
    print(f"RESULT bddf_t16_shards_emit t={T} index={INDEX} "
          f"lo={a.lo} cutoff={a.b0} shards={a.nshard} "
          f"width={bounds[0][1] - bounds[0][0]} A={A_PLAT:g} "
          f"B_taper={BT_PLAT:g} ceiling={CEILING} W_S={W_S} "
          f"gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
