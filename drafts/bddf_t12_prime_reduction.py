#!/usr/bin/env python3
"""BDDF t12 prime-reduction prototype: enumerate + emit GP slot.

Scope: this file only. No git/Lean/heavy CAS run by building it.
Labels whole: t12 Branch A, deg n=23, genus 11, threshold 9,
kerDimUpper=7, slack B=2, forbidden unramified degree d=2^(B+1)=8,
computed clgp trivial, GRH-conditional, delta_class<=2 OPEN.
Exact fieldDisc from drafts/t12_selmer_fast_v3.json gives
log10|dK|=45.4563, rd(K)=94.70 (not the ~54 in the pasted brief;
that estimate is superseded by the export). Index [O_K:Z[z]]=2048,
so for odd p Dedekind factorisation mirrors g mod p: degree-1
prime ideals above p are exactly roots r of g_24(z)=z^23+
4(z^22+...+1) mod p, ideal (p,z-r), norm p.

What this does (light, exact):
  * enumerate degree-1 candidates (p,r), p<=B0, p not in S_fin
    (S={2,3,131,...}; excluding S is skip-safe, contributions >=0);
  * candidate Fejer weight sum sum log p/sqrt(p)*(1-log p/T),
    T=log B0 -- MODEL weight only. Exact BDDF/Poitou normalisation
    and constants are OWED (see drafts/bddf_step0.py heuristic:
    B0~8.1e3 coeff 1/n, ~1.48e3 coeff 2/n); no inequality is
    claimed here, delta_paid=0 always;
  * --emit-gp PATH (refuse-overwrite) writes a GP batch that, in a
    future GHA slot, bnfinit's and for each candidate tries
    bnfisprincipal(bnf,pr,1): a returned alpha is a witness only
    after independent ideal-equality verification (owed verifier);
    failures are SKIPPED (skip-safe: drop from P, extend B0).
    [p] in G_S+2Cl_S is weaker than principal, so principal-only
    reduction is sufficient-not-necessary; skip count prices the
    b^2-allowance generalisation, it does not refute BDDF.
Higher-degree prime ideals (norm p^f, f>=2) are omitted: skip-safe
subset, their contributions are >=0 in the model sum.
Acceptance for a future slot: artefact slot.log EXIT:0 + RESULT
bddf_t12_prime_reduction_gp candidates/reduced/skipped + witness
records verbatim in log; missing RESULT = failure (GP false-green).
Dispatch (parent, after exact constants + cap decision):
  gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2
    -f kind=gp -f target=drafts/bddf_t12_reduction.gp
    -f inner_timeout_seconds=1800 -f timeout_minutes=60
Friction: brief rd~54 vs export rd=94.70 -- constants must be
recomputed from pinned export, never copied from briefs; candidate
enumeration != certified splitting until alpha witnesses verify.
"""
import argparse, hashlib, json, math, sys
from pathlib import Path

EXPORT = Path("drafts/t12_selmer_fast_v3.json")
S_FIN = [2, 3, 131, 1093, 1677323, 30156950740058633]
B, D, N = 2, 8, 23

def primes(n):
    s = bytearray(b"\x01") * (n + 1); s[0:2] = b"\x00\x00"
    for i in range(2, int(n ** .5) + 1):
        if s[i]: s[i*i::i] = b"\x00" * len(s[i*i::i])
    return [i for i in range(n + 1) if s[i]]

def gmod(r, p):
    if r == 1: return 93 % p
    a = pow(r, 23, p)
    return (a + 4 * (a - 1) * pow(r - 1, -1, p)) % p

def candidates(b0):
    out = []
    for p in primes(b0):
        if p in S_FIN: continue
        for r in range(p):
            if gmod(r, p) == 0: out.append((p, r))
    return out

def weight(cands, b0):
    T = math.log(b0)
    return sum(math.log(p) / math.sqrt(p) * (1 - math.log(p) / T)
               for p, _ in cands if p < b0)

def emit_gp(cands, path):
    if path.exists(): raise SystemExit(f"refuse overwrite {path}")
    lst = ",".join(f"[{p},{r}]" for p, r in cands)
    gp = f"""\\\\ BDDF t12 prime reduction batch, generated, UNRUN.
\\\\ Principal-only sufficient reduction; skip-safe failures.
main()={{my(g=x^23+4*sum(i=0,22,x^i),cands=[{lst}],red=0,skip=0);
print("START bddf_t12 gp=",version()," candidates=",#cands);
my(bnf=bnfinit(g,1));print("stage bnfinit_done clgp=",bnf.clgp[1]," fu=",#bnf.fu);
if(bnf.clgp[1]!=1||#bnf.fu!=11,print("RESULT bddf_t12_prime_reduction_gp ABORT clgp=",bnf.clgp[1]," fu=",#bnf.fu);return);
for(k=1,#cands,my(p=cands[k][1],r=cands[k][2],prs=idealprimedec(bnf,p),pr=0);
 for(j=1,#prs,if(prs[j].e==1&&prs[j].f==1&&idealval(bnf,Mod(x-r,g),prs[j])>0,pr=prs[j]));
 if(pr==0,skip++;print("SKIP p=",p," r=",r," why=no_deg1_prime"),
  my(res=iferr(bnfisprincipal(bnf,pr,1),E,0));
  if(res==0||#res<2||res[2]==0,skip++;print("SKIP p=",p," r=",r," why=not_principal_or_error"),
   red++;print("REDUCED p=",p," r=",r," alpha=",res[2]))));
print("RESULT bddf_t12_prime_reduction_gp candidates=",#cands," reduced=",red," skipped=",skip," delta_paid=0 grh=1")}};
main();quit;
"""
    path.write_text(gp)
    return hashlib.sha256(gp.encode()).hexdigest()

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--b0", type=int, default=8100)
    ap.add_argument("--emit-gp", type=Path)
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    d = json.loads(EXPORT.read_text())
    assert (d["t"], d["degree"], d["kerDimUpper"], d["slack"],
            d["clgpOrder"], d["index"]) == (12, 23, 7, 2, 1, 2048)
    disc = abs(int(d["fieldDisc"])); logrd = math.log(disc) / N
    rd = math.exp(logrd)
    if a.self_test:
        c = candidates(200)
        assert all(gmod(r, p) == 0 for p, r in c)
        assert (23, 19) in c and all(p not in S_FIN for p, _ in c)
        # mutation: shifted root must not verify (generically)
        bad = [(p, (r + 1) % p) for p, r in c if gmod((r + 1) % p, p) != 0]
        assert len(bad) >= len(c) - 2
        assert abs(rd - 94.70) < 0.01 and D == 2 ** (B + 1)
        print(f"RESULT bddf_t12_prime_reduction self_test=1 "
              f"cands_b0_200={len(c)} rd={rd:.2f} mutations_ok=1 delta_paid=0")
        return 0
    cands = candidates(a.b0); w = weight(cands, a.b0)
    sha = emit_gp(cands, a.emit_gp) if a.emit_gp else "none"
    print(f"RESULT bddf_t12_prime_reduction t=12 n=23 B=2 d=8 "
          f"B0={a.b0} candidates={len(cands)} weight={w:.4f} "
          f"weight_per_n={w/N:.4f} rd={rd:.2f} logrd={logrd:.4f} "
          f"gp_sha256={sha} reduced=0 delta_paid=0 grh=1 "
          f"exact_constants_owed=1")
    return 0

if __name__ == "__main__":
    sys.exit(main())
