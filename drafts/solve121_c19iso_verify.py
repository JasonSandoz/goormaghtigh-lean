#!/usr/bin/env python3
"""solve121 C19 iso: verify toy+full cap120 slot logs (+export JSON if harvested).
Acceptance (swarm116 pricing s4, cap120 variant): discharged iff full RESULT
isoUsed=0 kerDimUpper=kerDim=6 exactCertAccepted>=1 controls 12/12
exactCap=120 exactCapHit=0 EXIT:0. capHit=1 => truncation, proves nothing,
isoUsed=1/kerDimUpper=7 unchanged, cap400 still Jason decision."""
import json, re, sys, hashlib, pathlib
D = pathlib.Path(__file__).parent
fails = []
def chk(name, cond, extra=""):
    print(("PASS" if cond else "FAIL"), name, extra)
    if not cond: fails.append(name)

toy = (D/"solve121_c19iso_toy_slot.log").read_text() if (D/"solve121_c19iso_toy_slot.log").exists() else ""
chk("toy_result", "RESULT c19_v4_toy pass=1 r=[1, 0, 1, 0, 1, 1] tests=6 prec=40 issquareQp0=0 exactTests=6" in toy)
chk("toy_exit0", "\nEXIT:0" in toy)
chk("toy_run", "51167788804" in toy)

full_p = D/"solve121_c19iso_full_slot.log"
full = full_p.read_text() if full_p.exists() else ""
m = re.search(r"RESULT c19_selmer rank=(\d+) kerDim=(\d+) sigma_rank=(\d+)/39 cond1=(\d+) g0ok=(\d+) isoUsed=(\d+) depUsed=(\d+) exactCertAccepted=(\d+) exactTests=(\d+) exactMs=(\d+) exactControlTests=(\d+) exactControlAccepted=(\d+) exactErrors=(\d+) exactCap=(\d+) exactCapHit=(\d+) GRH=1", full)
chk("full_result_parse", m is not None)
state = "unknown"
if m:
    rank,ker,sig,cond1,g0,iso,dep,acc,tests,ms,ct,ca,err,cap,hit = map(int, m.groups())
    print(f"INFO rank={rank} kerDim={ker} sigma={sig}/39 cond1={cond1} isoUsed={iso} depUsed={dep} exactCertAccepted={acc} exactTests={tests} exactMs={ms} controls={ca}/{ct} exactErrors={err} exactCap={cap} exactCapHit={hit}")
    chk("cap120_frozen", cap == 120, f"cap={cap}")
    chk("controls_12of12", (ct, ca) == (12, 12), f"{ca}/{ct}")
    chk("exact_errors0", err == 0)
    chk("sigma39_cond1_g0", (sig, cond1, g0) == (39, 1, 1))
    chk("ker6", ker == 6)
    if iso == 0:
        state = "discharged"
        chk("iso0_accept>=1", acc >= 1)
        chk("iso0_no_caphit", hit == 0)
    else:
        state = "truncated" if hit == 1 else "exhausted_noaccept"
        chk("iso1_unchanged", iso == 1)
chk("full_exit0", "\nEXIT:0" in full)
chk("full_run", "51168049992" in full)

exp_p = D/"solve121_c19iso_export.json"
if exp_p.exists():
    raw = exp_p.read_bytes()
    print("INFO export sha256", hashlib.sha256(raw).hexdigest(), "bytes", len(raw))
    try:
        j = json.loads(raw)
        def find(k, o):
            if isinstance(o, dict):
                if k in o: return o[k]
                for v in o.values():
                    r = find(k, v)
                    if r is not None: return r
            return None
        print("INFO export isoUsed", find("isoUsed", j), "kerDimUpper", find("kerDimUpper", j), "kerDim", find("kerDim", j))
    except Exception as e:
        chk("export_json_parse", False, str(e))
    # drift vs pinned af8a7938 export: cond2 pins must be identical
    pin_p = D/"c19_selmer_export.json"
    if pin_p.exists():
        a = json.loads(pin_p.read_bytes())
        for k in ["stollSigma","testCoeffs","testLabels","d0","d0Coords","kerDim","ambientDim"]:
            chk(f"drift_same_{k}", a.get(k) == j.get(k))
        chk("drift_iso_1to0", (a.get("isoUsed"), j.get("isoUsed")) == (1, 0))
        chk("drift_kerUpper_7to6", (a.get("kerDimUpper"), j.get("kerDimUpper")) == (7, 6))
        Ma, Mb = a["kernelCert"]["localMatrix"], j["kernelCert"]["localMatrix"]
        diff = [i for i,(x,y) in enumerate(zip(Ma,Mb)) if x != y]
        chk("drift_localMatrix_only_row25", diff == [25], str(diff))
        chk("drift_kernelBasis_same", a["kernelCert"]["kernelBasis"] == j["kernelCert"]["kernelBasis"])
        wa, wb = a["localWitnesses"], j["localWitnesses"]
        wd = [i for i,(x,y) in enumerate(zip(wa,wb)) if x != y]
        chk("drift_witness_only_idx17", wd == [17], str(wd))
        if wd == [17]:
            chk("wit17_iso_to_exact_m5", wa[17]["family"] == "iso" and wb[17]["family"] == "divpoly"
                and wb[17]["coeffs"] == [-1,-1,0,-1,-1,1] and "exact-component" in wb[17]["squareCertificate"])
else:
    print("INFO export json not harvested")

print(f"RESULT solve121_c19iso_verify fails={len(fails)} {fails} state={state}")
sys.exit(1 if fails else 0)
