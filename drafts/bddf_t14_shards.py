#!/usr/bin/env python3
"""BDDF t14 pairing shard emit (B0=5,000,000, 32 shards) + verifier.

DELTA ONLY. No git/Lean/heavy CAS dispatch (parent dispatches).
t=14: K=Q[z]/(g28), g28=z^27+4(z^26+...+1), n=27, r1=1,
kerDimUpper=6, threshold 11, honest slack B=5, forbidden
unramified degree d=2^(B+1)=64, index 8192=2^13 (Dedekind valid
at all odd p), S_fin=[2,3,487,48779677,172948729,
125247914016097,1659235422904441], computed clgp trivial
(order 1, cyc []), fu=13 (GRH, drafts/t14_selmer_fast_v3.json).
delta_class<=5 OPEN; delta_paid=0 always, GRH label whole.

WHY B0=5e6: actual prime-ideal sums (bddf_plateau_actual_t14_large)
at B0=5e6 give excl-S margin -0.0706, incl-S-odd margin +2.9419,
rho_needed=0.9403 (L=Cl_S quotient, S classes vanish; S gain is
load-bearing and legitimate, W_S from odd S ideals p=3,487 at this
B0, lower bound). Plateau density-opt (bddf_plateau.optimise
n=27 d=64, log|D_K|=128.3879, rd=116.18, D0=43.465): A=32.5,
B_taper=32.5, ceiling=45.967. Density B0 is optimistic; actual
margin only from verified records + W_S + ceiling scorer.
PAIRING SHAPE: computed Cl trivial => pairing collapses to
principal witnesses e=0, (alpha)=p, certified per prime by exact
alpha witness, no bnf trust (t11/t12 shape; contrast t9 clgp=[2]).

EMIT (--emit-dir DIR, default drafts/, refuse-overwrite): 32 GP
shards bddf_t14_shard<K>.gp, shard k primes in (lo_k,hi_k],
equal width 156250, partition of (0,5e6] asserted. Each shard:
default(parisize,2e9) before bnfinit (stack trap), bnfinit(g,1)
assert clgp=1 cyc=[] fu=13 else ABORT RESULT, forprime
factor(Mod(g,p)) degree-1 roots, skip p in S_fin (2,3,487 at
this B0; larger S primes >B0), idealprimedec match (p,z-r),
bnfisprincipal(bnf,pr,1), alpha=nfbasistoalg(bnf,res[2])
power-basis Mod form (res[2] alone is integral-basis vector,
not parseable). Records:
  PAIRED p=<p> r=<r> e=0 alpha=Mod(...)
  SKIP p=<p> r=<r> why=not_principal_or_no_prime|coord_outside
Heartbeat every 2000 primes; RESULT bddf_t14_pairing_gp last;
missing RESULT = slot failure (GP false-green).
Pricing: t12 measured 37ms/principal; ~348k primes<=5e6, deg1
candidates ~1/prime avg => ~11k candidates/shard, ~400s/shard
+ bnfinit, inside cap900 GHA parallel per shard.
Dispatch (parent, per shard K=0..31):
  gh workflow run heavy-slot.yml
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
    -f target=drafts/bddf_t14_shard<K>.gp
    -f inner_timeout_seconds=900 -f timeout_minutes=30
Acceptance: slot.log EXIT:0 + RESULT + PAIRED records scored by
--verify-log, never producer counts; dedupe (p,r) across shards.

VERIFIER (--verify-log FILE...): exact via
bddf_prime_witness.verify(t=14,index=8192): p prime <=B0,
p not in S_fin (double-count guard; S weight free in W_S),
g(r)=0 mod p, alpha integral, alpha in (p,z-r), |N(alpha)|=p
exact. Then [p]=0 in Cl_true, splits in putative Cl_S-quotient
L. W_paired_plateau non-S certified weight at A=B_taper=32.5;
margin needs W_S + ceiling scorer + Poitou in Lean.
delta_paid=0 regardless.

Friction: t14 excl-S margin at 5e6 is negative (-0.07) while
incl-S is +2.94 -- quoting either without S-inclusion label
misprices the lane by 3.0; rule: every t14 margin quote carries
(A,B_taper,B0,S-inclusion) and shard RESULTs never sum to a
margin without verifier + W_S scorer.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys, time
import tempfile
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "t14_selmer_fast_v3.json"
S_FIN = [2, 3, 487, 48779677, 172948729, 125247914016097,
         1659235422904441]
T, N, B, D, INDEX = 14, 27, 5, 64, 8192
A_PLAT, BT_PLAT, CEILING = 32.5, 32.5, 45.9673
DEFAULT_B0, NSHARD = 5000000, 32


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t14_shards fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["clgpCyc"], e["fuCount"]) == \
        (14, 27, 11, 6, INDEX, S_FIN, 1, [], 13)
    assert abs(math.log(abs(int(e["fieldDisc"]))) - 128.3879) < 1e-3
    return e


def plateau_weight(p):
    lp, w, m = math.log(p), 0.0, 1
    while m * lp < A_PLAT + 2 * BT_PLAT:
        w += 4 * lp / (p ** m + 1) * f_plateau(m * lp, A_PLAT, BT_PLAT)
        m += 1
    return w


def shard_bounds(b0, nshard):
    bounds = [(b0 * k // nshard, b0 * (k + 1) // nshard)
              for k in range(nshard)]
    assert bounds[0][0] == 0 and bounds[-1][1] == b0
    assert all(bounds[k][1] == bounds[k + 1][0]
               for k in range(nshard - 1))
    return bounds


def gp_shard(k, lo, hi, b0):
    skip = "||".join(f"p=={p}" for p in S_FIN if p <= b0)
    return f"""\\\\ BDDF t14 PAIRING shard {k}: primes ({lo},{hi}], B0={b0}.
\\\\ Generated by drafts/bddf_t14_shards.py, UNRUN. Computed clgp
\\\\ trivial => pairing=principal e=0 only. S primes skipped
\\\\ (free W_S, double-count guard). alpha=nfbasistoalg(bnf,res[2])
\\\\ power-basis Mod form; res[2] alone NOT parseable witness.
\\\\ Labels: GRH ambient, delta_class<=5 OPEN, delta_paid=0.
default(parisize,2000000000);
testone(bnf,g,p,r)={{my(prs=idealprimedec(bnf,p),pr=0);for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));if(pr==0,return(0));my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));if(res==0||#res<2,return(0));if(#res[1]!=0,print("SKIP p=",p," r=",r%p," why=coord_outside e=",res[1]);return(-1));print("PAIRED p=",p," r=",r%p," e=0 alpha=",nfbasistoalg(bnf,res[2]));return(1)}};
main()={{my(g=x^27+4*sum(i=0,26,x^i),t0=getwalltime(),cand=0,paired=0,skip=0,np=0);
print("START bddf_t14_pairing_gp shard={k} lo={lo} hi={hi} gp=",version());
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||bnf.clgp[2]!=[]||#bnf.fu!=13,print("RESULT bddf_t14_pairing_gp shard={k} ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
forprime(p={lo + 1},{hi},if({skip},next);np++;
 if(np%2000==0,print("heartbeat shard={k} p=",p," cand=",cand," paired=",paired," skip=",skip," elapsed_ms=",getwalltime()-t0));
 my(f=factor(Mod(g,p)));
 for(j=1,#f[,1],my(lf=lift(f[j,1]));if(poldegree(lf)==1,cand++;my(v=testone(bnf,g,p,-polcoeff(lf,0)));if(v==1,paired++,skip++;if(v==0,print("SKIP p=",p," r=",(-polcoeff(lf,0))%p," why=not_principal_or_no_prime"))))));
print("RESULT bddf_t14_pairing_gp shard={k} lo={lo} hi={hi} primes=",np," candidates=",cand," paired=",paired," skipped=",skip," B0={b0} elapsed_ms=",getwalltime()-t0," delta_paid=0 grh=1")}};
main();quit;
"""


def emit_shards(outdir, b0, nshard):
    bounds = shard_bounds(b0, nshard)
    paths = [outdir / f"bddf_t14_shard{k}.gp" for k in range(nshard)]
    for p in paths:
        if p.exists():
            raise SystemExit(f"refuse overwrite {p}")
    shas = []
    for k, ((lo, hi), p) in enumerate(zip(bounds, paths)):
        txt = gp_shard(k, lo, hi, b0)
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


def verify_record(p, r, e, coeffs, b0):
    if e != 0:
        return "REJECTED", "e_not_0_clgp_trivial"
    if p in S_FIN:
        return "REJECTED", "s_prime_double_count"
    if p > b0:
        return "REJECTED", "p_above_B0"
    return wit.verify(T, p, r, coeffs, INDEX)


def verify_logs(paths, b0, progress_every=1000):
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
        status, why = verify_record(p, r, e, coeffs, b0)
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
    print(f"RESULT bddf_t14_shards_verify logs={len(paths)} "
          f"records={len(uniq)} dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_paired_plateau={w:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"ceiling={CEILING} B0={b0} pass={int(bool(ok))} "
          f"W_S_and_scorer_owed=1 delta_paid=0 grh=1", flush=True)
    return 0 if ok else 1


def self_test():
    # toy shard over primes <=200: emit, run GP, exact-verify records
    with tempfile.TemporaryDirectory() as td:
        paths, bounds, shas = emit_shards(Path(td), 200, 2)
        assert bounds == [(0, 100), (100, 200)] and len(shas) == 2
        for p in paths:
            txt = p.read_text()
            assert "nfbasistoalg(bnf,res[2])" in txt
            assert "default(parisize,2000000000);" in txt
            assert "p==487" not in txt  # S>B0 not in skip list
            assert txt.rstrip().endswith("main();quit;")
        try:
            emit_shards(Path(td), 200, 2)
            raise AssertionError("overwrite not refused")
        except SystemExit:
            pass
        logs, total_paired = [], 0
        for k, p in enumerate(paths):
            out = subprocess.run([find_gp(), "-q", str(p)],
                                 capture_output=True, text=True, timeout=600, stdin=subprocess.DEVNULL)
            assert out.returncode == 0, out.stderr[:500]
            assert "clgp=1" in out.stdout and "fu=13" in out.stdout, \
                out.stdout[-1000:]
            assert f"RESULT bddf_t14_pairing_gp shard={k} " in out.stdout
            assert "skipped=0" in out.stdout, out.stdout[-1000:]
            log = Path(td) / f"toy{k}.log"
            log.write_text(out.stdout)
            logs.append(log)
            recs = records_from_log(log)
            assert recs and all(e == 0 and p_ not in S_FIN
                                for p_, _, e, _ in recs)
            total_paired += len(recs)
            for p_, r, e, coeffs in recs:
                status, why = verify_record(p_, r, e, coeffs, DEFAULT_B0)
                assert status == "VERIFIED", (p_, r, status, why)
        assert verify_logs(logs, DEFAULT_B0) == 0
        p, r, e, coeffs = records_from_log(logs[0])[0]
        muts = [(p, r, 1, coeffs), (p, r, e, [2 * c for c in coeffs]),
                (p, (r + 1) % p, e, coeffs), (487, r, e, coeffs),
                (p, r, e, [Fraction(1)])]
        for mp, mr, me, mc in muts:
            status, _ = verify_record(mp, mr, me, mc, DEFAULT_B0)
            assert status == "REJECTED", (mp, mr, me, status)
    bounds = shard_bounds(DEFAULT_B0, NSHARD)
    assert len(bounds) == 32 and bounds[0] == (0, 156250) \
        and bounds[-1] == (4843750, 5000000)
    assert plateau_weight(11) > plateau_weight(4999999) > 0
    print(f"RESULT bddf_t14_shards self_test=1 toy_shards=2 "
          f"toy_paired={total_paired} mutations_rejected=5 "
          f"prod_shards={NSHARD} B0={DEFAULT_B0} delta_paid=0")
    return 0


def main():
    try:
        sys.stdout.reconfigure(line_buffering=True)
    except (AttributeError, ValueError):
        pass
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=DEFAULT_B0)
    ap.add_argument("--nshard", type=int, default=NSHARD)
    ap.add_argument("--emit-dir", type=Path)
    ap.add_argument("--verify-log", type=Path, nargs="+")
    ap.add_argument("--progress-every", type=int, default=1000)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    load_export()
    if a.self_test:
        return self_test()
    if a.verify_log:
        return verify_logs(a.verify_log, a.b0, a.progress_every)
    outdir = a.emit_dir or (ROOT / "drafts")
    paths, bounds, shas = emit_shards(outdir, a.b0, a.nshard)
    for k, ((lo, hi), p, sha) in enumerate(zip(bounds, paths, shas)):
        print(f"shard={k} lo={lo} hi={hi} path={p} sha256={sha}")
    print(f"RESULT bddf_t14_shards_emit B0={a.b0} shards={a.nshard} "
          f"width={bounds[0][1] - bounds[0][0]} A={A_PLAT} "
          f"B_taper={BT_PLAT} ceiling={CEILING} gp_run=0 certified=0 "
          f"delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
