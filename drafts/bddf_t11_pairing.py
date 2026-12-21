#!/usr/bin/env python3
"""BDDF t11 pairing reduction emit (B0=100000) + exact verifier.

DELTA ONLY.  No git/Lean/heavy CAS.  t=11: K=Q[z]/(g22),
g22=z^21+4(z^20+...+1), n=21, r1=1, kerDimUpper=4, threshold 8,
honest slack B=4, forbidden unramified degree d=2^(B+1)=32,
index 1024, S_fin={2,3,1933,13128136722805800971319222468217},
computed clgp trivial (order 1, cyc []), fu=10 (GRH, export
drafts/t11_selmer_fast_v3.json).  delta_class<=4 OPEN;
delta_paid=0 always, GRH label whole.

PAIRING SHAPE: computed Cl trivial, so G_S+2Cl_comp coverage is
vacuous and pairing collapses to principal witnesses: every
candidate coord e=[] (empty), alpha with (alpha)=p.  This is a
reduction-shape statement about Cl_comp only; true coverage is
certified per prime by the exact alpha witness below, no bnf
trust.  (Contrast t9 clgp=[2], where e=1 needed S-pairing.)
Plateau params (density-opt, bddf_plateau.optimise n=21 d=32,
log|D_K|=93.0821, rd=84.14, D0=26.809): A=10.25, B_taper=26.25,
ceiling=29.931, density B0~2885 -- density is optimistic
(measured 6-300x at t9/t12), hence B0=100000 batch; actual
margin only from verified records + W_S + ceiling scorer.

GP EMIT (--emit-gp PATH, default B0=100000, refuse-overwrite):
candidates = degree-1 prime ideals (p,r), p<=B0, p not in S_fin
(factormod roots; index a 2-power so Dedekind at odd p), sorted
by descending plateau weight so a partial log banks heaviest
first.  Per candidate bnfisprincipal(bnf,pr,1)=[e,vec], alpha
printed nfbasistoalg(bnf,vec) (Mod(poly,g) power-basis form;
res[2] alone is an integral-basis vector, not parseable).
default(parisize,2e9) before bnfinit (t12 stack-overflow trap).
Records:
  PAIRED p=<p> r=<r> e=0 alpha=Mod(...)
  SKIP p=<p> r=<r> why=no_deg1_prime|error|coord_outside e=<e>
Heartbeat every 250; RESULT bddf_t11_pairing_gp last; missing
RESULT = slot failure (GP false-green).  Abort if clgp!=1,
cyc!=[] or fu!=10.
Dispatch (parent): gh workflow run heavy-slot.yml
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
  -f target=drafts/bddf_t11_pairing.gp -f inner_timeout_seconds=1800
  -f timeout_minutes=60
Acceptance: slot.log EXIT:0 + RESULT + PAIRED records scored by
--verify-log below, never by producer counts.

VERIFIER (--verify-log FILE): independent exact check via
bddf_prime_witness.verify(t=11, index=1024): p prime <=B0,
p not in S_fin (S weight free in W_S, double-count guard),
g(r)=0 mod p, alpha integral, alpha in (p,z-r), |N(alpha)|=p
exact Bareiss.  Then (alpha)=(p,z-r), [p]=0 in Cl_true, p
splits in putative Cl_S-quotient L.  Deduped on (p,r);
REJECTED/UNVERIFIED weight 0.  W_paired_plateau is non-S
certified weight at plateau f above; margin needs W_S +
ceiling (bddf_certified_scorer) + Poitou in Lean.
delta_paid=0 regardless.

Friction: principal-only halved rho at t9 because coverage was
not priced first; here coverage is vacuous (clgp trivial) and
that fact is asserted in GP (abort) and verifier (e must be 0),
never assumed from the t9 template.  Rule: transplanted
reduction templates re-derive coord shape from the export and
toy-verify a known principal prime before dispatch.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys
import tempfile
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "t11_selmer_fast_v3.json"
S_FIN = [2, 3, 1933, 13128136722805800971319222468217]
T, N, B, D, INDEX = 11, 21, 4, 32, 1024
A_PLAT, BT_PLAT, CEILING = 10.25, 26.25, 29.9308
DEFAULT_B0 = 100000


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t11_pairing fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["clgpCyc"], e["fuCount"]) == \
        (11, 21, 8, 4, INDEX, S_FIN, 1, [], 10)
    assert abs(math.log(abs(int(e["fieldDisc"]))) - 93.0821) < 1e-3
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
    print(f"RESULT bddf_t11_pairing_verify records={len(uniq)} "
          f"dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_paired_plateau={w:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"ceiling={CEILING} B0={b0} pass={int(bool(ok))} "
          f"scorer_paired_extension_owed=1 delta_paid=0 grh=1")
    return 0 if ok else 1


def candidates(b0):
    gp = find_gp()
    prog = ("g=x^21+4*sum(i=0,20,x^i);\n"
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
            if p not in S_FIN:
                cands.append((p, r))
    assert len(cands) == len(set(cands)) and cands
    assert all(wit.gmod(r, p, N) == 0 for p, r in cands)
    return sorted(cands, key=lambda pr: -plateau_weight(pr[0]))


def emit_gp(cands, path, b0):
    if path.exists():
        raise SystemExit(f"refuse overwrite {path}")
    lst = ",".join(f"[{p},{r}]" for p, r in cands)
    gp = f"""\\\\ BDDF t11 PAIRING reduction batch B0={b0}, generated by
\\\\ drafts/bddf_t11_pairing.py, UNRUN.  Candidates descending plateau
\\\\ weight (A={A_PLAT},B_taper={BT_PLAT}).  Computed clgp trivial, so
\\\\ pairing=principal, e=0 only; coord_outside SKIP otherwise.
\\\\ alpha=nfbasistoalg(bnf,res[2]) power-basis Mod form; res[2]
\\\\ alone is an integral-basis vector and is NOT parseable witness.
default(parisize,2000000000);
main()={{my(g=x^21+4*sum(i=0,20,x^i),cands=[{lst}],p0=0,skip=0,t0=getwalltime());
print("START bddf_t11_pairing_gp gp=",version()," candidates=",#cands," B0={b0}");
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=1||bnf.clgp[2]!=[]||#bnf.fu!=10,print("RESULT bddf_t11_pairing_gp ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 if(k%250==0,print("heartbeat k=",k,"/",#cands," paired0=",p0," skip=",skip," elapsed_ms=",getwalltime()-t0));
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0||#res<2,skip++;print("SKIP p=",p," r=",r," why=error"),
   if(#res[1]==0,p0++;print("PAIRED p=",p," r=",r," e=0 alpha=",nfbasistoalg(bnf,res[2])),
    skip++;print("SKIP p=",p," r=",r," why=coord_outside e=",res[1])))));
print("RESULT bddf_t11_pairing_gp candidates=",#cands," paired0=",p0," skipped=",skip," B0={b0} delta_paid=0 grh=1")}};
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
        assert "clgp=1" in out.stdout and "fu=10" in out.stdout, out.stdout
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
            (1933, r, e, coeffs),                    # S prime double-count
            (p, r, e, [Fraction(1)]),                # alpha=1, norm 1
        ]
        for mp, mr, me, mc in muts:
            status, _ = verify_record(mp, mr, me, mc, DEFAULT_B0)
            assert status == "REJECTED", (mp, mr, me, status)
        dup = Path(td) / "dup.log"
        dup.write_text(out.stdout + out.stdout)
        assert verify_log(dup, DEFAULT_B0) == 0
    assert plateau_weight(11) > plateau_weight(99991) > 0
    print(f"RESULT bddf_t11_pairing self_test=1 toy_paired={len(toy_cands)} "
          f"toy_cands={toy_cands} mutations_rejected=5 "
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
    print(f"RESULT bddf_t11_pairing_emit B0={a.b0} candidates={len(cands)} "
          f"p_min={min(p for p, _ in cands)} p_max={max(p for p, _ in cands)} "
          f"W_all_deg1_plateau={w_all:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"ceiling={CEILING} gp_path={a.emit_gp if a.emit_gp else 'none'} "
          f"gp_sha256={sha} gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
