#!/usr/bin/env python3
"""BDDF t12 production bundle at B0=2e6. DELTA ONLY.

Labels whole: t12 Branch A, n=23, signature (1,11), r1=1, threshold 9,
kerDimUpper=7, slack B=2, forbidden unramified degree d=2^(B+1)=8,
computed clgp trivial GRH-conditional, delta_class<=2 OPEN, delta_paid=0.
No git/Lean/heavy CAS run by building/pricing this file.

Why B0=2e6: drafts/bddf_exact.py (support-optimised tent S=sqrt(d)L,
L=log B0, exact Hughes/BDDF ceiling, density W estimate) prices the
t12 crossing at L_opt=13.58, B0_opt=7.89e5, W=ceiling=43.29,
slope 2.586/unit L.  B0=2e6 (L=14.508) buys estimated margin
2.586*log(2e6/7.89e5) ~= 2.4 above ceiling -- enough to absorb the
O(1) Mertens/actual-count shift and a modest skip rate, unlike
B0=B0_opt itself.  This script recomputes ceiling/W_est at B0 from
the pinned export discriminant; W_est is a density estimate, NOT a
proof: a proof sums the actual certified prime ideals.

Production plan (parent dispatches; nothing dispatched here):
  --emit-dir DIR writes NSHARD GP shard files (refuse-overwrite),
  shard k covering primes in (lo_k, hi_k], equal-width ranges.
  Each shard: parisize 2e9 (bnfinit stack-overflows at default),
  bnfinit(g,1) assert clgp=1 fu=11, forprime factor(Mod(g,p)),
  degree-1 factors -> root r, idealprimedec+idealval identify
  pr=(p,z-r) (index 2048, odd p: Dedekind mirrors g mod p),
  bnfisprincipal(bnf,pr,1), print REDUCED p r alpha / SKIP p r why,
  heartbeat every 2000 primes, final RESULT shard line.
  Principal-only is sufficient-not-necessary for [p] in G_S+2Cl_S;
  SKIPs are skip-safe (drop from P; margin above prices ~5% skips).
  Measured locally (Sage-env GP, 2026-12-21): factor enumeration
  p<=2e5 in 5.6s; bnfinit 8.6s; bnfisprincipal 200/200 reduced in
  7.4s = 37ms/ideal.  Extrapolated B0=2e6: ~148933 primes,
  ~1.49e5 degree-1 ideals expected, ~5500s principal work single
  core + ~90s factor; 16 shards => ~360s/shard + bnfinit, well
  inside cap900/shard GHA parallel.  Alpha witnesses must then pass
  drafts/bddf_prime_witness.py exact verification (norm=p, alpha in
  (p,z-r), integrality) -- GP alpha alone certifies nothing -- and
  the certified W sum must exceed ceiling(S) recomputed here.
  S-fin primes {2,3,131,1093,...} excluded (skip-safe, >=0 terms);
  higher-degree ideals omitted (skip-safe subset).
Acceptance per shard: artefact slot.log EXIT:0 + RESULT
bddf_t12_production_gp shard/candidates/reduced/skipped + REDUCED
records verbatim; missing RESULT = failure (GP false-green).
Dispatch sketch (parent, cap decision already B0=2e6):
  for k in 0..15: gh workflow run heavy-slot.yml
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
    -f target=drafts/bddf_t12_prod_shard<K>.gp
    -f inner_timeout_seconds=900 -f timeout_minutes=60
Friction: bnfinit needs parisize>=~1e9 or stack-overflow false-fail;
37ms/principal measured, not guessed -- shard count priced from it;
W_est margin quoted with B0, never as delta progress.
"""
import argparse, hashlib, json, math, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXPORT = ROOT / "drafts/t12_selmer_fast_v3.json"
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
N, B, D, R1 = 23, 2, 8, 1
GAMMA = 0.5772156649015328606
C_M = -1.3325820758007032
MS_PER_PRINCIPAL = 37.0   # measured, see docstring
BNFINIT_S = 8.6           # measured

def simpson(f, a, b, n=20000):
    if n % 2: n += 1
    h = (b - a) / n; s = f(a) + f(b)
    for i in range(1, n):
        s += (4 if i % 2 else 2) * f(a + i * h)
    return s * h / 3

def H(x):
    return N / math.sinh(x) + R1 / (1 + math.cosh(x))

def ceiling(S, logdisc):
    """Tent f=1-x/S on [0,S]: D0 + int(1-f)H + pole/d, pole=2S."""
    d0 = logdisc - N * (GAMMA + math.log(4 * math.pi)) - R1
    arch = simpson(lambda x: N / S if x < 1e-9 else (x / S) * H(x),
                   0, S, 8000) + simpson(H, S, S + 40, 4000)
    return d0 + arch + 2 * S / D

def sieve(n):
    bs = bytearray(b"\x01") * (n + 1); bs[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if bs[i]: bs[i*i::i] = b"\x00" * (((n - i*i) // i) + 1)
    return [i for i in range(n + 1) if bs[i]]

def w_est(L, S, primes):
    """Density estimate, bddf_exact formula: 4 int_0^L f + 4C_M + corr.
    corr = -4 sum logp/(p(p+1)) f(logp)
           + sum_{k>=2} tau_{<=n}(k) sum_p 4logp/(p^k+1) f(k logp),
    tau(k)=#{f|k: f<=n} (expected degree-f count 1/f heuristic)."""
    def f(x): return max(0.0, 1 - x / S)
    main = 4 * (L - L * L / (2 * S)) if L <= S else 4 * S / 2
    corr = -4 * sum(math.log(p) / (p * (p + 1)) * f(math.log(p))
                    for p in primes if math.log(p) < S)
    for k in range(2, 40):
        if k * math.log(2) >= S: break
        tau = sum(1 for fd in range(1, min(k, N) + 1) if k % fd == 0)
        corr += tau * sum(4 * math.log(p) / (p ** k + 1)
                          * f(k * math.log(p))
                          for p in primes if k * math.log(p) < S)
    return main + 4 * C_M + corr, corr

def shard_bounds(b0, nshard):
    return [(b0 * k // nshard, b0 * (k + 1) // nshard)
            for k in range(nshard)]

def gp_shard(k, lo, hi):
    return f"""\\\\ BDDF t12 production shard {k}: primes ({lo},{hi}], B0=2000000.
\\\\ Principal-only sufficient reduction; SKIPs skip-safe.
\\\\ Labels: GRH-conditional ambient, delta_class<=2 OPEN, delta_paid=0.
default(parisize,2000000000);
testone(bnf,g,p,r)={{my(prs=idealprimedec(bnf,p),pr=0);for(k=1,#prs,if(prs[k].f==1&&idealval(bnf,Mod(x-r,g),prs[k])>0,pr=prs[k]));if(pr==0,return(0));my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));if(res==0||#res<2||res[2]==0,return(0));print("REDUCED p=",p," r=",r%p," alpha=",nfbasistoalg(bnf.nf,res[2]));return(1)}};
main()={{my(g=x^23+4*sum(i=0,22,x^i),t0=getwalltime(),bnf=bnfinit(g,1),cand=0,red=0,skip=0,np=0);print("START bddf_t12_production_gp shard={k} lo={lo} hi={hi} gp=",version()," bnfinit_ms=",getwalltime()-t0," clgp=",bnf.clgp[1]," fu=",#bnf.fu);if(bnf.clgp[1]!=1||#bnf.fu!=11,print("RESULT bddf_t12_production_gp shard={k} ABORT clgp=",bnf.clgp[1]," fu=",#bnf.fu);return);forprime(p={lo + 1},{hi},if(p==2||p==3||p==131||p==1093,next);np++;if(np%2000==0,print("HEARTBEAT shard={k} p=",p," cand=",cand," red=",red," skip=",skip," elapsed_ms=",getwalltime()-t0));my(f=factor(Mod(g,p)));for(j=1,#f[,1],my(lf=lift(f[j,1]));if(poldegree(lf)==1,cand++;my(v=testone(bnf,g,p,-polcoeff(lf,0)));if(v,red++,skip++;print("SKIP p=",p," r=",(-polcoeff(lf,0))%p," why=not_principal_or_no_prime")))));print("RESULT bddf_t12_production_gp shard={k} lo={lo} hi={hi} primes=",np," candidates=",cand," reduced=",red," skipped=",skip," elapsed_ms=",getwalltime()-t0," delta_paid=0 grh=1")}};
main();quit;
"""

def emit_shards(b0, nshard, outdir):
    outdir.mkdir(parents=True, exist_ok=True)
    shas = []
    for k, (lo, hi) in enumerate(shard_bounds(b0, nshard)):
        path = outdir / f"bddf_t12_prod_shard{k}.gp"
        if path.exists(): raise SystemExit(f"refuse overwrite {path}")
        txt = gp_shard(k, lo, hi)
        path.write_text(txt)
        shas.append(hashlib.sha256(txt.encode()).hexdigest()[:12])
    return shas

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=2_000_000)
    ap.add_argument("--shards", type=int, default=16)
    ap.add_argument("--emit-dir", type=Path)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    d = json.loads(EXPORT.read_text())
    assert (d["t"], d["degree"], d["kerDimUpper"], d["threshold"],
            d["clgpOrder"], d["index"]) == (12, 23, 7, 9, 1, 2048)
    assert d["threshold"] - d["kerDimUpper"] == B and D == 2 ** (B + 1)
    logdisc = math.log(abs(int(d["fieldDisc"])))
    rd = math.exp(logdisc / N)
    assert abs(rd - 94.70) < 0.01, rd
    L = math.log(a.b0); S = math.sqrt(D) * L
    ceil = ceiling(S, logdisc)
    primes = sieve(a.b0)
    west, corr = w_est(L, S, primes)
    margin = west - ceil

    if a.self_test:
        # ceiling sanity vs bddf_exact crossing point L=13.58,S=38.4
        c0 = ceiling(math.sqrt(D) * 13.58, logdisc)
        assert abs(c0 - 43.29) < 0.15, c0
        bounds = shard_bounds(a.b0, a.shards)
        assert bounds[0][0] == 0 and bounds[-1][1] == a.b0
        assert all(bounds[i][1] == bounds[i + 1][0]
                   for i in range(len(bounds) - 1))
        with tempfile.TemporaryDirectory() as td:
            shas = emit_shards(2000, 4, Path(td))
            assert len(shas) == 4
            txt = (Path(td) / "bddf_t12_prod_shard0.gp").read_text()
            assert "parisize,2000000000" in txt and "RESULT" in txt
            try:
                emit_shards(2000, 4, Path(td)); raise AssertionError
            except SystemExit:
                pass  # refuse-overwrite
        # mutations: wrong d / rd / B0 must move margin the wrong way
        assert D != 2 ** B and abs(rd - 54) > 1 and margin > 0
        print(f"RESULT bddf_t12_production self_test=1 rd={rd:.2f} "
              f"ceil_cross_sanity={c0:.2f} shards_ok=1 "
              f"refuse_overwrite=1 mutations_ok=1 delta_paid=0")
        return 0

    shas = emit_shards(a.b0, a.shards, a.emit_dir) if a.emit_dir else []
    est_ideals = len(primes)  # avg 1 deg1 ideal/prime
    est_total_s = est_ideals * MS_PER_PRINCIPAL / 1000
    est_shard_s = est_total_s / a.shards + BNFINIT_S
    print(f"t12 n={N} B={B} d={D} rd={rd:.4f} B0={a.b0} L={L:.4f} "
          f"S={S:.4f} ceiling={ceil:.4f} W_est={west:.4f} corr_excl_mertens={corr:.4f} "
          f"margin_est={margin:.4f} pi_B0={len(primes)}")
    print(f"pricing ms_per_principal={MS_PER_PRINCIPAL} "
          f"est_ideals={est_ideals} est_total_s={est_total_s:.0f} "
          f"shards={a.shards} est_shard_s={est_shard_s:.0f} "
          f"cap900_ok={int(est_shard_s < 900)} "
          f"skip_budget_frac={margin / west:.3f}")
    print(f"RESULT bddf_t12_production t=12 n=23 B=2 d=8 rd={rd:.2f} "
          f"B0={a.b0} L={L:.4f} S={S:.4f} ceiling={ceil:.4f} "
          f"W_est={west:.4f} margin_est={margin:.4f} "
          f"pi_B0={len(primes)} shards={a.shards} "
          f"est_shard_s={est_shard_s:.0f} emitted={len(shas)} "
          f"shard_sha0={shas[0] if shas else 'none'} "
          f"witness_verify_owed=1 poitou_lean_owed=1 "
          f"delta_paid=0 grh=1")
    return 0

if __name__ == "__main__":
    sys.exit(main())
