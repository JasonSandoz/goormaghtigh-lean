#!/usr/bin/env python3
"""BDDF t9 production: actual W sum + GP prime-reduction emit, B0=20000.

DELTA ONLY.  t=9: K=Q[z]/(g18), g18=z^17+4(z^16+...+1), n=17,
signature (1,8), r1=1, threshold 6, kerDimUpper=4, slack B=2,
forbidden unramified degree d=2^(B+1)=8, computed clgp order 2
(GRH-conditional), fu=8, index [O_K:Z[z]]=256=2^8, rd(K)=63.48
from export fieldDisc.  delta_class<=2 OPEN; delta_paid=0 always.

Ceiling (Hughes 2612.01388 Lemma; BDDF Math.Comp.77 (2008) sec.5
eq.(20); constants pinned in drafts/bddf_hughes_constants.py):
  W_P = sum_{p in P} sum_{m>=1} 4 log Q/(Q^m+1) f(m log Q), Q=Np,
  W_P <= log|D_K| - n(gamma+log(4pi)) - r1
         + int_0^inf (1-f) H dx + (4 int_0^inf f)/d,
  H(x) = n/sinh(x) + r1/(1+cosh(x)),  -r1 = -1 (NOT Hughes' -2,
  which is r1=2 there).  Tent f_S(x)=max(0,1-x/S), pole=2S.
Modes: tent S=log B0; opt S=sqrt(d)*log B0 (support-optimised tent).

Actual W (not density): every degree-1 prime ideal (p,r),
p<=B0=20000, p not in S_fin={2,3,71,131,9311,32939,548201}
(skip-safe exclusion, contributions >=0), r a root of g18 mod p
(index a power of 2, so Dedekind applies at odd p; ideal (p,z-r),
norm p).  Roots enumerated exactly via PARI factormod.
W_all_deg1 is the weight if EVERY such ideal were certified
splitting: margin<0 at B0=20000 (measured, see RESULT) means even
full reduction of this candidate set cannot close t9 under the
tent family -- larger B0 and/or optimised autocorrelation f and/or
degree>=2 ideals are still needed.  This production run certifies
the subset it can and prices the remainder; it does not close t9.

GP reduction emit (--emit-gp PATH, refuse-overwrite): batch for a
future GHA slot.  Candidates sorted by descending opt-tent weight
(so a partial/timeout log still banks the heaviest primes first).
Per candidate: idealprimedec identification of (p,z-r), then
bnfisprincipal(bnf,pr,1) = [e,alpha]; principal iff class-exponent
COLUMN vector e is ZERO (compare vector(#e)~ ; row vector(#e)
never equals [0]~ -- that bug zeroed run 50857863325 reduced=0
with 1158 e=[0]~ SKIP records, extraction delta_gha_0930.md) (alpha is nonzero also for non-principal pr, as
generator of pr/prod gen^e -- checking alpha!=0 would false-reduce;
e is printed on every SKIP so H_known/G_S+2Cl_S membership of the
skipped class can be priced later).  Principal-only is
sufficient-not-necessary for [p] in G_S+2Cl_S(K): REDUCED records
are splitting witnesses only after independent alpha verification
(owed verifier, drafts/bddf_prime_witness.py); SKIP is skip-safe
(drop from P, extend B0), never a refutation.  Heartbeat every
250 candidates; RESULT last; missing RESULT = slot failure
(GP false-green).  Dispatch (parent, cap decision):
  gh workflow run heavy-slot.yml \
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
    -f kind=gp -f target=drafts/bddf_t9_reduction.gp \
    -f inner_timeout_seconds=1800 -f timeout_minutes=60
Acceptance: artefact slot.log EXIT:0 + RESULT
bddf_t9_reduction_gp candidates/reduced/skipped + REDUCED/SKIP
records verbatim; reduced weight recomputed from records, never
from workflow conclusion.

No git/Lean/heavy CAS in building/running this script: root
enumeration to 20000 is a seconds-scale factormod sweep; the GP
reduction batch is emitted UNRUN.
Friction: margin at B0=20000 is negative even before reduction
losses, so quoting candidate count as progress would overclaim;
RESULT carries margin + required extra weight.  Rule: production
BDDF artefacts state W_all, ceiling, margin, and certified=0
until alpha witnesses verify.
"""
import argparse, hashlib, json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_exact import h_integral, GAMMA  # noqa: E402

EXPORT = ROOT / "drafts" / "t9_selmer_fast_v3.json"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
N, B, D, R1 = 17, 2, 8, 1
DEFAULT_B0 = 20000


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t9_production fail=no_gp delta_paid=0")


def candidates(b0):
    """[(p,r)] degree-1 prime ideals, p<=b0 odd, p not in S_FIN."""
    gp = find_gp()
    prog = (
        "g=x^17+4*sum(i=0,16,x^i);\n"
        f"forprime(p=3,{b0},f=factormod(g,p);"
        "for(i=1,#f[,1],if(poldegree(f[i,1])==1,"
        "print(p,\" \",lift(-polcoeff(f[i,1],0))%p))));\n"
        "quit;\n")
    out = subprocess.run([gp, "-q"], input=prog, capture_output=True,
                         text=True, timeout=600)
    if out.returncode != 0:
        raise SystemExit(f"gp failed rc={out.returncode}: {out.stderr[:500]}")
    cands = []
    for line in out.stdout.splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[0].isdigit():
            p, r = int(parts[0]), int(parts[1]) % int(parts[0])
            if p not in S_FIN:
                cands.append((p, r))
    assert len(cands) == len(set(cands)), "duplicate (p,r) from factormod"
    return sorted(cands)


def gmod(r, p):
    if r == 1:
        return 69 % p
    a = pow(r, 17, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p


def cand_weight(p, S):
    lp = math.log(p)
    w, m = 0.0, 1
    while m * lp < S:
        w += 4 * lp / (p ** m + 1) * (1 - m * lp / S)
        m += 1
    return w


def ceiling(logD, S):
    return (logD - N * (GAMMA + math.log(4 * math.pi)) - R1
            + h_integral(N, S) + 2 * S / D)


def emit_gp(cands, path, b0):
    if path.exists():
        raise SystemExit(f"refuse overwrite {path}")
    lst = ",".join(f"[{p},{r}]" for p, r in cands)
    gp = f"""\\\\ BDDF t9 prime reduction batch B0={b0}, generated by
\\\\ drafts/bddf_t9_production.py, UNRUN.  Candidates sorted by
\\\\ descending opt-tent weight.  Principal-only sufficient
\\\\ reduction; principal iff bnfisprincipal exponent vector e==0;
\\\\ SKIP prints e (class coords) and is skip-safe, not refutation.
main()={{my(g=x^17+4*sum(i=0,16,x^i),cands=[{lst}],red=0,skip=0,t0=getwalltime());
print("START bddf_t9_reduction_gp gp=",version()," candidates=",#cands," B0={b0}");
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=2||#bnf.fu!=8,print("RESULT bddf_t9_reduction_gp ABORT clgp=",bnf.clgp[1]," fu=",#bnf.fu," delta_paid=0");return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 if(k%250==0,print("heartbeat k=",k,"/",#cands," red=",red," skip=",skip," elapsed_ms=",getwalltime()-t0));
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0,skip++;print("SKIP p=",p," r=",r," why=error"),
   if(res[1]==vector(#res[1])~,red++;print("REDUCED p=",p," r=",r," alpha=",res[2]),
    skip++;print("SKIP p=",p," r=",r," why=not_principal e=",res[1])))));
print("RESULT bddf_t9_reduction_gp candidates=",#cands," reduced=",red," skipped=",skip," B0={b0} delta_paid=0 grh=1")}};
main();quit;
"""
    path.write_text(gp)
    return hashlib.sha256(gp.encode()).hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=DEFAULT_B0)
    ap.add_argument("--emit-gp", type=Path)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["fuCount"]) == (9, 17, 6, 4, 256, S_FIN, 2, 8)
    logD = math.log(abs(int(e["fieldDisc"])))
    rd = math.exp(logD / N)
    if a.self_test:
        cands = candidates(200)
        # naive root cross-check, every odd prime p<=200
        def primes(n):
            s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
            for i in range(2, int(n ** .5) + 1):
                if s[i]:
                    s[i*i::i] = b"\x00" * len(s[i*i::i])
            return [i for i in range(n + 1) if s[i]]
        naive = [(p, r) for p in primes(200) if p not in S_FIN and p != 2
                 for r in range(p) if gmod(r, p) == 0]
        assert cands == sorted(naive), (len(cands), len(naive))
        assert all(gmod(r, p) == 0 for p, r in cands)
        # mutation: shifted roots generically fail
        bad = [(p, (r + 1) % p) for p, r in cands if gmod((r + 1) % p, p) != 0]
        assert len(bad) >= len(cands) - 2
        # weight sanity: decreasing in p, positive, tent<opt at fixed p
        L = math.log(DEFAULT_B0)
        assert cand_weight(5, math.sqrt(D) * L) > cand_weight(5, L) > 0
        assert cand_weight(5, math.sqrt(D) * L) > cand_weight(19997, math.sqrt(D) * L)
        # GP emit shape on toy candidates, refuse-overwrite
        import tempfile
        with tempfile.TemporaryDirectory() as td:
            toy = Path(td) / "toy.gp"
            sha = emit_gp(cands[:5], toy, 200)
            txt = toy.read_text()
            assert "res[1]==vector(#res[1])~" in txt and "RESULT bddf_t9_reduction_gp" in txt
            assert txt.rstrip().endswith("main();quit;") and len(sha) == 64
            try:
                emit_gp(cands[:5], toy, 200)
                raise AssertionError("overwrite not refused")
            except SystemExit:
                pass
            # toy principal prime asserted REDUCED: (17,13) e=[0]~,
            # (11,9) e=[1]~ (measured GP 2.17.4); catches row/col bug
            toy2 = Path(td) / "toy2.gp"
            emit_gp([(17, 13), (11, 9)], toy2, 200)
            out = subprocess.run([find_gp(), "-q", str(toy2)],
                                 capture_output=True, text=True, timeout=300)
            assert out.returncode == 0, out.stderr[:500]
            assert "REDUCED p=17 r=13 alpha=" in out.stdout, out.stdout
            assert "SKIP p=11 r=9 why=not_principal e=[1]~" in out.stdout
            assert "candidates=2 reduced=1 skipped=1" in out.stdout
        assert abs(rd - 63.48) < 0.01 and D == 2 ** (B + 1)
        print(f"RESULT bddf_t9_production self_test=1 cands_le200={len(cands)} "
              f"naive_crosscheck=1 mutations_ok=1 gp_emit_shape=1 toy_principal_reduced=1 "
              f"rd={rd:.2f} delta_paid=0")
        return 0
    cands = candidates(a.b0)
    L = math.log(a.b0)
    results = {}
    for mode, S in [("tent", L), ("opt", math.sqrt(D) * L)]:
        w = sum(cand_weight(p, S) for p, _ in cands)
        c = ceiling(logD, S)
        results[mode] = (S, w, c, w - c)
        print(f"RESULT bddf_t9_production t=9 n=17 B=2 d=8 B0={a.b0} "
              f"mode={mode} S={S:.3f} candidates={len(cands)} "
              f"W_all_deg1={w:.4f} ceil={c:.4f} margin={w-c:.4f} "
              f"rd={rd:.2f} certified=0 deg_ge2_omitted=1 "
              f"delta_paid=0 grh=1")
    # GP batch ordered by descending opt weight (heaviest first)
    S_opt = results["opt"][0]
    ordered = sorted(cands, key=lambda pr: -cand_weight(pr[0], S_opt))
    sha = emit_gp(ordered, a.emit_gp, a.b0) if a.emit_gp else "none"
    margin_opt = results["opt"][3]
    print(f"RESULT bddf_t9_production_summary B0={a.b0} "
          f"candidates={len(cands)} margin_opt={margin_opt:.4f} "
          f"extra_weight_needed={max(0.0, -margin_opt):.4f} "
          f"closes_at_B0={1 if margin_opt > 0 else 0} "
          f"gp_path={a.emit_gp if a.emit_gp else 'none'} "
          f"gp_sha256={sha} gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
