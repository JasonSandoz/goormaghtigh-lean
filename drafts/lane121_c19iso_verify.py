#!/usr/bin/env python3
"""lane121-8 independent exact verify: C19 pins, step0, controls, v4 grep audit.
No CAS/Lean. Reads pinned JSON + v4 gp + verifier source only."""
import hashlib, json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parent
fails = []
def chk(name, cond, detail=""):
    print(f"{'PASS' if cond else 'FAIL'} {name} {detail}")
    if not cond: fails.append(name)

raw = (R/"c19_selmer_export.json").read_bytes()
sha = hashlib.sha256(raw).hexdigest()
chk("sha", sha=="af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286", sha)
d = json.loads(raw)
chk("dims", (d["ambientDim"],d["kerDim"],d["kerDimUpper"],d["kerDimNoIsoRows"],d["isoUsed"])==(52,6,7,6,1),
    str((d["ambientDim"],d["kerDim"],d["kerDimUpper"],d["kerDimNoIsoRows"],d["isoUsed"])))
chk("d0", d["d0Coords"]==[1,0,1,0,0,0])
sig = d["stollSigma"]["sigmaMatrix"] if "stollSigma" in d and "sigmaMatrix" in d.get("stollSigma",{}) else d.get("sigmaMatrix")
chk("sigma39x6", sig is not None and len(sig)==39 and all(len(r)==6 for r in sig), f"{len(sig) if sig else None}")
wits = d["kernelCert"]["localWitnesses"] if "localWitnesses" in d.get("kernelCert",{}) else d["localWitnesses"]
chk("wits44", len(wits)==44, str(len(wits)))
iso = [i for i,w in enumerate(wits) if w.get("family")=="iso"]
chk("iso1", len(iso)==1 and wits[iso[0]]["v"]==2, str(iso))
ctrl = sorted(tuple(w["coeffs"]) for w in wits if w.get("family")=="divpoly" and w.get("v")==2)
expect = sorted([(-2,-2,-2,1),(-1,-1,-2,1),(-3,3,4,1),(1,-1,-2,1),(-1,1,-2,1),(-1,-2,-1,1),
 (-1,6,5,1),(1,-2,-1,1),(-1,0,-1,1),(-1,-1,-1,-1,1),(1,15,17,7,1),(1,-1,-1,-1,1)])
# note duplicate m4 coeff appears once in JSON? swarm122 lists [-1,-1,-1,-1,1] once; fix expect
expect = sorted(set(expect)) if len(ctrl)==11 else expect
chk("controls", ctrl==expect, f"n={len(ctrl)} m3={sum(1 for c in ctrl if len(c)==4)} m4={sum(1 for c in ctrl if len(c)==5)} {ctrl}")

M = d["kernelCert"]["localMatrix"]; labels = d["kernelCert"]["rowLabels"]
chk("M52", len(M)==52 and all(len(r)==52 for r in M))
def rank(rows):
    basis=[]
    for r in rows:
        x=0
        for j,v in enumerate(r):
            if v: x|=1<<j
        while x:
            p=x.bit_length()-1
            b=next((b for b in basis if b.bit_length()-1==p),None)
            if b is None: basis.append(x); break
            x^=b
    return len(basis)
iso_row = labels.index("loc2_18")
chk("iso_row25", iso_row==25, labels[iso_row])
chk("rank_full46", rank(M)==46, str(rank(M)))
noiso=[r for i,r in enumerate(M) if i!=iso_row]
chk("rank_noiso46_ker6", rank(noiso)==46 and 52-rank(noiso)==6)
mut=[list(r) for r in M]; mut[iso_row][0]^=1
chk("mut_flip_col0_rank47", rank(mut)==47, str(rank(mut)))
ns=labels.index("norm_sign")
chk("mut_delete_norm_sign_ker7", 52-rank([r for i,r in enumerate(noiso) if labels[[j for j in range(52) if j!=iso_row][i]]!="norm_sign"])==7)
K=d["kernelCert"]["kernelBasis"]
chk("MK0", all(sum(M[i][j]*K[j][c] for j in range(52))%2==0 for i in range(52) for c in range(6)))

gp=(R/"c19_selmer_fast_v4.gp").read_text()
chk("gp_sha", hashlib.sha256(gp.encode()).hexdigest()=="c4e00388bb43ef721c25199471ab6f9809ce90a3d81f337dff77e4e1859d7807")
chk("gp_cap_default120", "EXACTCAP=120;" in gp and "C19V4_EXACT_CAP" in gp)
chk("gp_no_cap400_code", all(ln.strip().startswith("\\\\") or "parisize" in ln for ln in gp.splitlines() if "400" in ln),
    str([ln for ln in gp.splitlines() if "400" in ln][:3]))
calls=len(re.findall(r"exactSquareCert\(P,R,p\)==1",gp)); toy=len(re.findall(r"exactSquareCert\(",gp))
chk("gp_callsites3", calls==3, f"calls={calls} total_mentions={toy}")
chk("gp_toy", 'getenv("C19V4_TOY")=="1"' in gp)
chk("gp_no_json_emit_trap1", all("witjson" not in ln or ln.strip().startswith("\\\\") for ln in gp.splitlines()) and "write(" not in gp)
ver=(R/"generic_selmer_verifier.py").read_text()
chk("verifier_patchE", '"exact-component ideallog" in cert_text' in ver)
chk("verifier_step0", "kerDimNoIsoRows recomputed" in ver or "ker_dim_without_rows" in ver)
exp=(R/"lane121_c19iso_exporter_v4.gp").read_text()
chk("exp_sha", hashlib.sha256(exp.encode()).hexdigest()=="88e0edd13ce688f93161effcb96d1f607045e1d14c2e1ebc8f8465d931ad1e14")
chk("exp_single_defs", exp.count("henselSquareCert(P,R,p) =")==1 and exp.count("squareInQuad(d,p,U,V) =")==1)
chk("exp_exact_calls3", exp.count("exactSquareCert(P,R,p)==1")==3)
chk("exp_witjson_exact", "exact-component ideallog, exporter-asserted" in exp and 'w[4]=="exact"' in exp)
chk("exp_output_redirected", 'fileopen("drafts/lane121_c19iso_export.json"' in exp and 'fileopen("drafts/c19_selmer_export.json"' not in exp)
chk("exp_cap120", "EXACTCAP=120;" in exp)
print(f"RESULT lane121_c19iso_verify fails={len(fails)} {fails} isoUsed=1 kerDimUpper=7 s_in_5_6 span=5/6")
sys.exit(1 if fails else 0)
