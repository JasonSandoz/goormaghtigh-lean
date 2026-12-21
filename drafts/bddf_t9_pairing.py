#!/usr/bin/env python3
"""BDDF t9 pairing reduction emit (B0=50000) + exact ratio verifier.

DELTA ONLY.  No git/Lean/heavy CAS.  t=9: K=Q[z]/(g18),
g18=z^17+4(z^16+...+1), n=17, r1=1, kerDimUpper=4, threshold 6,
slack B=2, forbidden unramified degree d=8, index 256,
S_fin={2,3,71,131,9311,32939,548201}, computed clgp=[2] (GRH),
fu=8.  delta_class<=2 OPEN; delta_paid=0 always, GRH label whole.

WHY PAIRING (drafts/bddf_gs_coverage.py): principal-only reduction
halved rho (e=[1] candidates skipped) although S-ideal coords in
Cl_comp already contain the generator class.  Pairing shape:
  e=0: alpha_p with (alpha_p)=p            (principal witness)
  e=1: alpha_p with (alpha_p)=p/gen, fixed S-ideal q=(3,z-1) with
       alpha_q=a10 (ambientGeneratorCoeffs[10], N(a10)=-3/23),
       beta=alpha_p/alpha_q, claim (beta)=p/q, i.e. [p]=[q] in the
       TRUE class group, so [p] in G_S_true and p splits in the
       putative Cl_S-quotient L (L is the Cl_S quotient, S classes
       vanish in Cl_S; drafts/bddf_gs_definition.py).
Coverage in Cl_comp is GRH-conditional and proves no true coverage;
the ratio witness below is what certifies each prime, exactly,
with no bnf trust.

GP EMIT (--emit-gp PATH, default B0=50000, refuse-overwrite):
candidates = degree-1 prime ideals (p,r), p<=B0, p not in S_fin
(factormod roots; index a 2-power so Dedekind at odd p), sorted by
descending plateau weight (A=6.125,B_taper=13.375) so a partial log
banks heaviest first.  Per candidate bnfisprincipal(bnf,pr,1)=[e,vec]
and alpha printed as nfbasistoalg(bnf,vec) (Mod(poly,g) power-basis
form).  NOTE: bnfisprincipal alpha is an integral-basis COLUMN
vector; printing res[2] verbatim (bddf_t9_reduction{,2}.gp) yields
records the exact witness parser cannot read -- nfbasistoalg is
load-bearing.  Records:
  PAIRED p=<p> r=<r> e=<0|1> alpha=Mod(...)
  SKIP p=<p> r=<r> why=no_deg1_prime|error|coord_outside e=<e>
Heartbeat every 250; RESULT bddf_t9_pairing_gp last; missing RESULT
= slot failure (GP false-green).  Abort if clgp!=2 or fu!=8.
Dispatch (parent): gh workflow run heavy-slot.yml
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
  -f target=drafts/bddf_t9_pairing.gp -f inner_timeout_seconds=1800
  -f timeout_minutes=60
Acceptance: slot.log EXIT:0 + RESULT + PAIRED records scored by
--verify-log below, never by producer counts.

VERIFIER (--verify-log FILE): independent exact check, pure Python.
beta = alpha (e=0) or alpha/a10 (e=1; a10 pinned from export,
N(a10)=-3/23 asserted, q=(3,z-1) prime since g(1)=69=0 mod 3 and
3 not | index).  Record VERIFIED iff all of:
  1. p prime, p<=B0, p not in S_fin (S weight is free in W_S;
     counting it here would double-count), g(r)=0 mod p;
  2. |N(beta)| = p (e=0) resp. p/3 (e=1), exact Bareiss norm;
  3. inclusion: beta in p (e=0), resp. 3*beta and (z-1)*beta in p
     (e=1, i.e. beta*q subseteq p), where gamma in p means gamma
     integral (coords in the pinned integral basis ZK are integers;
     ZK proved a basis of O_K in-code: each zk integral and
     |det Tr(zk_i zk_j)| = |fieldDisc|) and numerator eval at r
     = 0 mod p with denominator coprime to p (p not | index, so
     O_K/p = F_p[z]/(g), kernel of z|->r is p=(p,z-r)).
Then (beta) subseteq p resp. (beta)q subseteq p with equal norms
(p resp. (p/3)*3=p) forces equality of fractional ideals, so
[p]=0 resp. [p]=[q] in Cl_true.  No claim about alpha_q's own
ideal identity is needed: beta is checked directly.  Records
deduped on (p,r); REJECTED/UNVERIFIED score weight 0.  Reported
W_paired_plateau is the non-S certified weight at the density-opt
plateau f only; margin vs ceiling needs W_S + ceiling from
drafts/bddf_certified_scorer.py (which does not yet parse PAIRED --
extension owed) and Poitou in Lean.  delta_paid=0 regardless.

Friction: principal-only shape + vector-alpha printing each silently
halved/voided certified rho while looking like field properties.
Rule: reduction shapes price G_S+2Cl_comp coverage first, and alpha
records ship in power-basis Mod form with a same-bundle exact
verifier exercised on a toy e=0 AND e=1 prime before dispatch.
"""
import argparse, hashlib, json, math, os, re, shutil, subprocess, sys
import tempfile
from fractions import Fraction
from math import gcd
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau  # noqa: E402
import bddf_prime_witness as wit  # noqa: E402

EXPORT = ROOT / "drafts" / "t9_selmer_fast_v3.json"
S_FIN = [2, 3, 71, 131, 9311, 32939, 548201]
N, B, D, INDEX = 17, 2, 8, 256
A_PLAT, BT_PLAT = 6.125, 13.375
DEFAULT_B0 = 50000

# Integral basis zk (bnf.zk, GP 2.17.4), ascending power-basis coeffs.
# Proved a basis of O_K in check_zk_basis(), not trusted from GP.
def _zk():
    half = Fraction(1, 2)
    basis = [[Fraction(1)], [Fraction(0), Fraction(1)]]
    for k in range(9, 16):            # (z^(k+1)+3 z^k)/2, k=9..15
        c = [Fraction(0)] * (k + 2)
        c[k], c[k + 1] = Fraction(3, 2), half
        basis.append(c)
    c = [Fraction(2)] * 16 + [half]   # zk[9]=x^16/2+2(x^15+...+1)
    basis.append(c)
    basis += [
        [Fraction(0), Fraction(1), Fraction(1)],                    # z^2+z
        [Fraction(0), Fraction(-1), Fraction(2), Fraction(1)],     # z^3+2z^2-z
        [Fraction(0)] * 3 + [Fraction(3), Fraction(1)],             # z^4+3z^3
        [Fraction(0)] * 5 + [Fraction(3), Fraction(1)],             # z^6+3z^5
        [Fraction(0)] * 7 + [Fraction(-3), Fraction(-1)],           # -z^8-3z^7
        [Fraction(0)] * 4 + [Fraction(3), Fraction(1)],             # z^5+3z^4
        [Fraction(0)] * 8 + [Fraction(-3), Fraction(-1)],           # -z^9-3z^8
    ]
    assert len(basis) == N
    return [c + [Fraction(0)] * (N - len(c)) for c in basis]

ZK = _zk()


def find_gp():
    for cand in [os.environ.get("GP_BIN"), shutil.which("gp"),
                 str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if cand and Path(cand).exists():
            return cand
    raise SystemExit("RESULT bddf_t9_pairing fail=no_gp delta_paid=0")


def load_export():
    e = json.loads(EXPORT.read_text())
    assert (e["t"], e["degree"], e["threshold"], e["kerDimUpper"],
            e["index"], e["descentPrimes"], e["clgpOrder"],
            e["clgpCyc"], e["fuCount"]) == \
        (9, 17, 6, 4, INDEX, S_FIN, 2, [2], 8)
    return e


def a10_coeffs(export):
    a = [Fraction(int(x), int(y))
         for x, y in export["ambientGeneratorCoeffs"][10]]
    assert len(a) == N
    return a


# ---------- exact linear algebra over Q (small, n=17) ----------

def mat_inv(M):
    n = len(M)
    A = [row[:] + [Fraction(int(i == j)) for j in range(n)]
         for i, row in enumerate(M)]
    for col in range(n):
        piv = next(i for i in range(col, n) if A[i][col])
        A[col], A[piv] = A[piv], A[col]
        d = A[col][col]
        A[col] = [v / d for v in A[col]]
        for i in range(n):
            if i != col and A[i][col]:
                f = A[i][col]
                A[i] = [v - f * w for v, w in zip(A[i], A[col])]
    return [row[n:] for row in A]


def mat_vec(M, v):
    return [sum(a * b for a, b in zip(row, v)) for row in M]


def norm_frac(coeffs):
    """Exact N(sum c_i z^i) as Fraction."""
    den = 1
    for c in coeffs:
        den = den * c.denominator // gcd(den, c.denominator)
    A = [int(c * den) for c in coeffs] + [0] * (N - len(coeffs))
    return Fraction(wit.bareiss_det(wit.mult_matrix(A[:N], N)), den ** N)


def mul_coeffs(a, b):
    prod = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            prod[i + j] += x * y
    den = 1
    for c in prod:
        den = den * c.denominator // gcd(den, c.denominator)
    red = wit.reduce_mod_g([int(c * den) for c in prod], N)
    return [Fraction(v, den) for v in red]


def trace_frac(coeffs):
    den = 1
    for c in coeffs:
        den = den * c.denominator // gcd(den, c.denominator)
    A = [int(c * den) for c in coeffs] + [0] * (N - len(coeffs))
    M = wit.mult_matrix(A[:N], N)
    return Fraction(sum(M[i][i] for i in range(N)), den)


_ZK_INV = None

def check_zk_basis(export):
    """ZK subset O_K (each integral) and |disc(ZK)|=|fieldDisc|
    => ZK is a Z-basis of O_K.  Returns inverse coord matrix."""
    global _ZK_INV
    if _ZK_INV is not None:
        return _ZK_INV
    for c in ZK:
        den = 1
        for v in c:
            den = den * v.denominator // gcd(den, v.denominator)
        A = [int(v * den) for v in c]
        assert den == 1 or wit.charpoly_integral(A, den, N), c
    gram = [[trace_frac(mul_coeffs(ZK[i], ZK[j])) for j in range(N)]
            for i in range(N)]
    den = 1
    for row in gram:
        for v in row:
            den = den * v.denominator // gcd(den, v.denominator)
    det = Fraction(wit.bareiss_det(
        [[int(v * den) for v in row] for row in gram]), den ** N)
    assert abs(det) == abs(int(export["fieldDisc"])), (det, export["fieldDisc"])
    # coord matrix: columns are zk coeffs; gamma = ZKmat @ coords
    zkmat = [[ZK[j][i] for j in range(N)] for i in range(N)]
    _ZK_INV = mat_inv(zkmat)
    return _ZK_INV


def is_integral(coeffs, zk_inv):
    coords = mat_vec(zk_inv, list(coeffs) + [Fraction(0)] * (N - len(coeffs)))
    return all(c.denominator == 1 for c in coords)


# ---------- verifier ----------

class Verifier:
    def __init__(self, export, b0=DEFAULT_B0):
        self.b0 = b0
        self.zk_inv = check_zk_basis(export)
        self.a10 = a10_coeffs(export)
        assert norm_frac(self.a10) == Fraction(-3, 23)
        assert wit.gmod(1, 3, N) == 0 and INDEX % 3 != 0  # q=(3,z-1) prime
        # beta = alpha / a10: solve mult(a10) beta = alpha
        den = 1
        for c in self.a10:
            den = den * c.denominator // gcd(den, c.denominator)
        A = [int(c * den) for c in self.a10]
        M = [[Fraction(v, den) for v in row] for row in wit.mult_matrix(A, N)]
        self.a10_inv = mat_inv(M)

    def _in_prime(self, gamma, p, r):
        """gamma in p=(p,z-r): integral + eval 0 mod p.
        Returns (status, why); UNVERIFIED if p | denominator."""
        if not is_integral(gamma, self.zk_inv):
            return "REJECTED", "gamma_not_integral"
        den = 1
        for c in gamma:
            den = den * c.denominator // gcd(den, c.denominator)
        if den % p == 0:
            return "UNVERIFIED", "p_divides_denominator"
        num = [int(c * den) for c in gamma]
        if sum(a * pow(r, i, p) for i, a in enumerate(num)) % p != 0:
            return "REJECTED", "gamma_not_in_prime"
        return "VERIFIED", "in_prime"

    def verify(self, p, r, e, coeffs):
        if e not in (0, 1):
            return "REJECTED", "e_not_0_1"
        if not wit.is_prime(p):
            return "REJECTED", "p_not_prime"
        if p in S_FIN:
            return "REJECTED", "s_prime_double_count"
        if p > self.b0:
            return "REJECTED", "p_above_B0"
        r %= p
        if wit.gmod(r, p, N) != 0:
            return "REJECTED", "r_not_root_mod_p"
        coeffs = list(coeffs) + [Fraction(0)] * (N - len(coeffs))
        if all(c == 0 for c in coeffs):
            return "REJECTED", "alpha_zero"
        beta = coeffs if e == 0 else mat_vec(self.a10_inv, coeffs)
        want = Fraction(p) if e == 0 else Fraction(p, 3)
        if abs(norm_frac(beta)) != want:
            return "REJECTED", f"norm_mismatch_want_abs={want}"
        gammas = [beta] if e == 0 else [
            [3 * c for c in beta],
            mul_coeffs([Fraction(-1), Fraction(1)], beta)]  # (z-1)beta
        for gamma in gammas:
            status, why = self._in_prime(gamma, p, r)
            if status != "VERIFIED":
                return status, why
        return "VERIFIED", "principal_witness" if e == 0 else "paired_[p]=[q]"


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


def verify_log(path, export, b0):
    ver = Verifier(export, b0)
    recs = records_from_log(path)
    seen, uniq = set(), []
    for rec in recs:
        key = (rec[0], rec[1] % rec[0])
        if key not in seen:
            seen.add(key)
            uniq.append(rec)
    counts = {"VERIFIED": 0, "REJECTED": 0, "UNVERIFIED": 0}
    by_e = {0: 0, 1: 0}
    w = 0.0
    for p, r, e, coeffs in uniq:
        status, why = ver.verify(p, r, e, coeffs)
        counts[status] += 1
        print(f"{status} p={p} r={r % p} e={e} why={why}")
        if status == "VERIFIED":
            by_e[e] += 1
            w += plateau_weight(p)
    ok = counts["VERIFIED"] == len(uniq) and uniq
    print(f"RESULT bddf_t9_pairing_verify records={len(uniq)} "
          f"dupes_dropped={len(recs) - len(uniq)} "
          f"verified={counts['VERIFIED']} verified_e0={by_e[0]} "
          f"verified_e1={by_e[1]} rejected={counts['REJECTED']} "
          f"unverified={counts['UNVERIFIED']} "
          f"W_paired_plateau={w:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"B0={b0} pass={int(bool(ok))} scorer_paired_extension_owed=1 "
          f"delta_paid=0 grh=1")
    return 0 if ok else 1


# ---------- GP emit ----------

def candidates(b0):
    gp = find_gp()
    prog = ("g=x^17+4*sum(i=0,16,x^i);\n"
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
    gp = f"""\\\\ BDDF t9 PAIRING reduction batch B0={b0}, generated by
\\\\ drafts/bddf_t9_pairing.py, UNRUN.  Candidates descending plateau
\\\\ weight.  e=0 principal, e=1 paired against q=(3,z-1) via
\\\\ beta=alpha/a10 (verifier in drafts/bddf_t9_pairing.py).
\\\\ alpha=nfbasistoalg(bnf,res[2]) power-basis Mod form; res[2]
\\\\ alone is an integral-basis vector and is NOT parseable witness.
main()={{my(g=x^17+4*sum(i=0,16,x^i),cands=[{lst}],p0=0,p1=0,skip=0,t0=getwalltime());
print("START bddf_t9_pairing_gp gp=",version()," candidates=",#cands," B0={b0}");
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," elapsed_ms=",getwalltime()-t0);
if(bnf.clgp[1]!=2||bnf.clgp[2]!=[2]||#bnf.fu!=8,print("RESULT bddf_t9_pairing_gp ABORT clgp=",bnf.clgp[1]," cyc=",bnf.clgp[2]," fu=",#bnf.fu," delta_paid=0");return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 if(k%250==0,print("heartbeat k=",k,"/",#cands," paired0=",p0," paired1=",p1," skip=",skip," elapsed_ms=",getwalltime()-t0));
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0,skip++;print("SKIP p=",p," r=",r," why=error"),
   if(#res[1]==1&&(res[1][1]==0||res[1][1]==1),
    if(res[1][1]==0,p0++,p1++);
    print("PAIRED p=",p," r=",r," e=",res[1][1]," alpha=",nfbasistoalg(bnf,res[2])),
    skip++;print("SKIP p=",p," r=",r," why=coord_outside e=",res[1])))));
print("RESULT bddf_t9_pairing_gp candidates=",#cands," paired0=",p0," paired1=",p1," skipped=",skip," B0={b0} delta_paid=0 grh=1")}};
main();quit;
"""
    path.write_text(gp)
    return hashlib.sha256(gp.encode()).hexdigest()


# ---------- self-test ----------

def self_test(export):
    ver = Verifier(export, DEFAULT_B0)   # asserts zk basis, N(a10), q prime
    # toy GP emit+run: (17,13) e=0 principal, (11,9) e=1 paired,
    # (13,2) e=1 paired (measured GP 2.17.4)
    with tempfile.TemporaryDirectory() as td:
        toy = Path(td) / "toy_pairing.gp"
        sha = emit_gp([(17, 13), (11, 9), (13, 2)], toy, 200)
        txt = toy.read_text()
        assert "nfbasistoalg(bnf,res[2])" in txt
        assert txt.rstrip().endswith("main();quit;") and len(sha) == 64
        try:
            emit_gp([(17, 13)], toy, 200)
            raise AssertionError("overwrite not refused")
        except SystemExit:
            pass
        out = subprocess.run([find_gp(), "-q", str(toy)],
                             capture_output=True, text=True, timeout=300)
        assert out.returncode == 0, out.stderr[:500]
        log = Path(td) / "toy.log"
        log.write_text(out.stdout)
        recs = records_from_log(log)
        assert [(p, r, e) for p, r, e, _ in recs] == \
            [(17, 13, 0), (11, 9, 1), (13, 2, 1)], out.stdout
        assert "candidates=3 paired0=1 paired1=2 skipped=0" in out.stdout
        for p, r, e, coeffs in recs:
            status, why = ver.verify(p, r, e, coeffs)
            assert status == "VERIFIED", (p, r, e, status, why)
        # mutations on the e=1 record (11,9)
        p, r, e, coeffs = recs[1]
        muts = [
            (p, r, 0, coeffs),                       # e flip: norm p/23 != p
            (p, r, e, [2 * c for c in coeffs]),      # scaled alpha
            (p, (r + 1) % p, e, coeffs),             # wrong root/prime
            (3, 1, 1, coeffs),                       # S prime double-count
            (p, r, 2, coeffs),                       # coord outside {0,1}
            (p, r, e, [Fraction(1)]),                # alpha=1, norm 1
        ]
        for mp, mr, me, mc in muts:
            status, _ = ver.verify(mp, mr, me, mc)
            assert status == "REJECTED", (mp, mr, me, status)
        # e=0 record claimed as e=1 must also reject (norm 17 vs 17/3)
        p0, r0, _, c0 = recs[0]
        assert ver.verify(p0, r0, 1, c0)[0] == "REJECTED"
        # dedupe + weight in verify_log path
        dup = Path(td) / "dup.log"
        dup.write_text(out.stdout + out.stdout)
        assert verify_log(dup, export, DEFAULT_B0) == 0
    # candidate sweep sanity at small B0 vs naive roots
    cands = candidates(200)
    assert (11, 9) in cands and (17, 13) in cands
    assert all(p not in S_FIN for p, _ in cands)
    w = plateau_weight(11)
    assert w > plateau_weight(19997) > 0
    print(f"RESULT bddf_t9_pairing self_test=1 toy_paired_e0=1 "
          f"toy_paired_e1=2 mutations_rejected=7 zk_basis_disc=1 "
          f"a10_norm=-3/23 cands_le200={len(cands)} delta_paid=0")
    return 0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=DEFAULT_B0)
    ap.add_argument("--emit-gp", type=Path)
    ap.add_argument("--verify-log", type=Path)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    export = load_export()
    if a.self_test:
        return self_test(export)
    if a.verify_log:
        return verify_log(a.verify_log, export, a.b0)
    cands = candidates(a.b0)
    w_all = sum(plateau_weight(p) for p, _ in cands)
    sha = emit_gp(cands, a.emit_gp, a.b0) if a.emit_gp else "none"
    print(f"RESULT bddf_t9_pairing_emit B0={a.b0} candidates={len(cands)} "
          f"p_min={min(p for p, _ in cands)} p_max={max(p for p, _ in cands)} "
          f"W_all_deg1_plateau={w_all:.4f} A={A_PLAT} B_taper={BT_PLAT} "
          f"gp_path={a.emit_gp if a.emit_gp else 'none'} gp_sha256={sha} "
          f"gp_run=0 certified=0 delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
