#!/usr/bin/env python3
"""BDDF C13 (t=13) pairing reduction emit (B0=100000) + exact verifier.

DELTA ONLY.  No git/Lean/heavy CAS.  Branch B C13: K=Q[z]/(g26),
g26=z^25+4(z^24+...+1), n=25, r1=1, kerDimUpper=2, threshold 10,
honest slack B=8, forbidden unramified degree d=2^(B+1)=512,
index=1101824=2^12*269, S_fin=[2,3,538073,1167482317,3456875449,
140841385373621] (drafts/c13_selmer_export.json, asserted),
log|D_K|=105.2517, rd=67.36, D0=26.546.  Computed clgp trivial
(GRH; full+quotient certify EXIT:124 at 3600s), fu=12.
delta_class<=8 OPEN; delta_paid=0 always, GRH label whole.

PAIRING SHAPE: computed Cl trivial, so G_S+2Cl_comp coverage is
vacuous and pairing collapses to principal witnesses e=[]/e=0,
alpha with (alpha)=p, certified per prime by exact alpha witness,
no bnf trust.  Plateau params (density-opt bddf_plateau.optimise
n=25 d=512): A=32.5, B_taper=32.5, ceiling=26.9102; density B0
optimistic (6-300x measured t9/t12), hence B0=100000 batch;
actual margin only from verified records + W_S + ceiling scorer.
Plateau f is trapezoid autocorrelation (valid, fhat>=0), support
decoupled from log B0.  L = Cl_S quotient in every quote; S-prime
weight free in W_S, never double-counted here.

INDEX TRAP: 269|index, Dedekind factormod invalid at p=269 and
witness verifier returns UNVERIFIED there; p=269 (and p=2) excluded
from candidates and REJECTED in verifier, counted skip-safe.
269 is model-bad omitted prime, not in S_fin.

GP EMIT (--emit-gp PATH, default B0=100000, refuse-overwrite):
degree-1 candidates (p,r) p<=B0, p not in S_fin, p not | index,
descending plateau weight.  bnfisprincipal(bnf,pr,1), alpha printed
nfbasistoalg(bnf,res[2]) power-basis Mod form.  parisize 2e9 before
bnfinit.  Abort if clgp!=1, cyc!=[] or fu!=12.  Heartbeat/250,
RESULT bddf_t13_pairing_gp last; missing RESULT = slot failure.
Dispatch (parent): gh workflow run heavy-slot.yml
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
  -f target=drafts/bddf_t13_pairing.gp -f inner_timeout_seconds=1800
  -f timeout_minutes=60
Acceptance: slot.log EXIT:0 + RESULT + PAIRED scored by
--verify-log, never producer counts.

VERIFIER (--verify-log FILE): bddf_prime_witness.verify(t=13,
index=1101824): p prime <=B0, p not in S_fin, p not | index,
g(r)=0 mod p, alpha integral, alpha in (p,z-r), |N(alpha)|=p
exact Bareiss.  Deduped (p,r); REJECTED/UNVERIFIED weight 0.
Margin needs W_S + ceiling + Poitou in Lean; delta_paid=0.

Friction: index not always 2-power (C13 factor 269); rule --
exclude every p|index explicitly in candidates AND verifier,
never inherit Dedekind validity from sibling fields; coverage
shape re-derived from export (clgp trivial => principal), toy
principal prime verified before dispatch.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys
import tempfile
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "c13_selmer_export.json"
S_FIN = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]
INDEX_PRIMES = [2, 269]  # p|index: Dedekind/witness invalid, excluded
T, N, B, D, INDEX = 13, 25, 8, 512, 1101824
A_PLAT, BT_PLAT, CEILING = 32.5, 32.5, 26.9102
DEFAULT_B0 = 100000


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t13_pairing fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"]) == \
        (13, 25, 10, 2, INDEX, S_FIN)
    assert abs(math.log(abs(int(e["fieldDisc"]))) - 105.2517) < 1e-3
    return e


def plateau_weight(p):
    lp, w, m = math.log(p), 0.0, 1
    while m * lp < A_PLAT + 2 * BT_PLAT:
        w += 4 * lp / (p ** m + 1) * f_plateau(m * lp, A_PLAT, BT_PLAT)
        m += 1
    return w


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
    if p in INDEX_PRIMES:
        return "REJECTED", "p_divides_index"
    if p > b0:
        return "REJECTED", "p_above_B0"
    return wit.verify(T, p, r, coeffs, INDEX)


def verify_log(path, b0):
    recs = records_from_log(path)
    seen, uniq = set(), []
    for rec in recs:
        key = (rec[0], rec[1] % rec[0])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    w = 0.0
    for p, r, e, coeffs in uniq:
        status, why = verify_record(p, r, e, coeffs, b0)
        counts[status] += 1
        print(f"{status} p={p} r={r % p} e={e} why={why}")
        if status == "VERIFIED":
            w += plateau_weight(p)
    ok = counts["VERIFIED"] == len(uniq) and uniq
    print(f"RESULT bddf_t13_pairing_verify records={len(uniq)} "
          f"dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_paired_plateau={w:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"ceiling={CEILING} B0={b0} pass={int(bool(ok))} "
          f"scorer_paired_extension_owed=1 delta_paid=0 grh=1")
    return 0 if ok else 1


def candidates(b0):
    gp = find_gp()
    prog = ("g=x^25+4*sum(i=0,24,x^i);\n"
            f"forprime(p=3,{b0},f=factormod(g,p);"
            "for(i=1,#f[,1],if(poldegree(f[i,1])==1,"
            "print(p,\" \",lift(-polcoeff(f[i,1],0))%p))));\n"
            "quit;\n")
    out = subprocess.run([gp, "-q"], input=prog, capture_output=True,
                         text=True, timeout=600)
    assert out.returncode == 0, out.stderr[:500]
    cands = []
    for line in out.stdout.splitlines():
        parts = line.split()
        if len(parts) == 2 and parts[0].isdigit():
            p, r = int(parts[0]), int(parts[1]) % int(parts[0])
            if p not in S_FIN and p not in INDEX_PRIMES:
                cands.append((p, r))
    assert len(cands) == len(set(cands)) and cands
    assert all(wit.gmod(r, p, N) == 0 for p, r in cands)
    return sorted(cands, key=lambda pr: -plateau_weight(pr[0]))


def emit_gp(cands, path, b0):
    if path.exists():
        raise SystemExit(f"refuse overwrite {path}")
    lst = ",".join(f"[{p},{r}]" for p, r in cands)
    gp = f"""\\\\ BDDF C13 t13 PAIRING reduction batch B0={b0}, generated by
\\\\ drafts/bddf_t13_pairing.py, UNRUN.  Candidates descending plateau
\\\\ weight (A={A_PLAT},B_taper={BT_PLAT}).  Computed clgp trivial, so
\\\\ pairing=principal, e=0 only; coord_outside SKIP otherwise.
\\\\ alpha=nfbasistoalg(bnf,res[2]) power-basis Mod form; res[2]
\\\\ alone is an integral-basis vector and is NOT parseable witness.
default(parisize,2000000000);
main()={{my(g=x^25+4*sum(i=0,24,x^i),cands=[{lst}],p0=0,skip=0,t0=getwalltime());
print("START bddf_t13_pairing_gp gp=",version()," candidates=",#cands," B0={b0}");
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||bnf.clgp[2]!=[]||#bnf.fu!=12,print("RESULT bddf_t13_pairing_gp ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 if(k%250==0,print("heartbeat k=",k,"/",#cands," paired0=",p0," skip=",skip," elapsed_ms=",getwalltime()-t0));
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0||#res<2,skip++;print("SKIP p=",p," r=",r," why=error"),
   if(#res[1]==0,p0++;print("PAIRED p=",p," r=",r," e=0 alpha=",nfbasistoalg(bnf,res[2])),
    skip++;print("SKIP p=",p," r=",r," why=coord_outside e=",res[1])))));
print("RESULT bddf_t13_pairing_gp candidates=",#cands," paired0=",p0," skipped=",skip," B0={b0} delta_paid=0 grh=1")}};
main();quit;
"""
    path.write_text(gp)
    return hashlib.sha256(gp.encode()).hexdigest()


def self_test():
    # toy GP emit+run on first candidates <=200, exact-verify each
    cands200 = candidates(200)
    assert cands200 and all(p not in S_FIN for p, _ in cands200)
    toy_cands = sorted(cands200)[:3]
    with tempfile.TemporaryDirectory() as td:
        toy = Path(td) / "toy_pairing.gp"
        sha = emit_gp(toy_cands, toy, 200)
        txt = toy.read_text()
        assert "nfbasistoalg(bnf,res[2])" in txt
        assert "default(parisize,2000000000);" in txt
        assert txt.rstrip().endswith("main();quit;") and len(sha) == 64
        try:
            emit_gp(toy_cands, toy, 200)
            raise AssertionError("overwrite not refused")
        except SystemExit:
            pass
        out = subprocess.run([find_gp(), "-q", str(toy)],
                             capture_output=True, text=True, timeout=300)
        assert out.returncode == 0, out.stderr[:500]
        assert "clgp=1" in out.stdout and "fu=12" in out.stdout, out.stdout
        log = Path(td) / "toy.log"
        log.write_text(out.stdout)
        recs = records_from_log(log)
        assert [(p, r, e) for p, r, e, _ in recs] == \
            [(p, r, 0) for p, r in toy_cands], out.stdout
        assert f"candidates=3 paired0=3 skipped=0" in out.stdout
        for p, r, e, coeffs in recs:
            status, why = verify_record(p, r, e, coeffs, DEFAULT_B0)
            assert status == "VERIFIED", (p, r, e, status, why)
        p, r, e, coeffs = recs[0]
        muts = [
            (p, r, 1, coeffs),                       # e!=0, clgp trivial
            (p, r, e, [2 * c for c in coeffs]),      # scaled alpha
            (p, (r + 1) % p, e, coeffs),             # wrong root/prime
            (538073, r, e, coeffs),                  # S prime double-count
            (269, r, e, coeffs),                     # p|index excluded
            (p, r, e, [Fraction(1)]),                # alpha=1, norm 1
        ]
        for mp, mr, me, mc in muts:
            status, _ = verify_record(mp, mr, me, mc, DEFAULT_B0)
            assert status == "REJECTED", (mp, mr, me, status)
        dup = Path(td) / "dup.log"
        dup.write_text(out.stdout + out.stdout)
        assert verify_log(dup, DEFAULT_B0) == 0
    assert plateau_weight(11) > plateau_weight(99991) > 0
    print(f"RESULT bddf_t13_pairing self_test=1 toy_paired={len(toy_cands)} "
          f"toy_cands={toy_cands} mutations_rejected=6 "
          f"cands_le200={len(cands200)} delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=DEFAULT_B0)
    ap.add_argument("--emit-gp", type=Path)
    ap.add_argument("--verify-log", type=Path)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    load_export()
    if a.self_test:
        return self_test()
    if a.verify_log:
        return verify_log(a.verify_log, a.b0)
    cands = candidates(a.b0)
    w_all = sum(plateau_weight(p) for p, _ in cands)
    sha = emit_gp(cands, a.emit_gp, a.b0) if a.emit_gp else "none"
    print(f"RESULT bddf_t13_pairing_emit B0={a.b0} candidates={len(cands)} "
          f"p_min={min(p for p, _ in cands)} p_max={max(p for p, _ in cands)} "
          f"W_all_deg1_plateau={w_all:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"ceiling={CEILING} gp_path={a.emit_gp if a.emit_gp else 'none'} "
          f"gp_sha256={sha} gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
