#!/usr/bin/env python3
"""True-annihilator status for ALL H2 curves (one table, no new maths).

Generalises drafts/true_ann_intersection.py (which analyses only the 4
curves with BOTH a Stage-1 Coleman export and a Stoll cond2 export:
t7, t8, t13, t19) to every curve in scope, classifying each by the
first missing/refusing half.  Promotion logic is imported, never
copied: a curve is PROMOTED_SLICE only if analyse() recomputes
ortho mod p^prec + gate != 0 + cond1 + cond2 + pi2 + claimed cond2.

Statuses (first blocker wins, in this order):
  PROMOTED_SLICE   both halves landed, analyse() promoted=1
  REFUSED          both halves landed, analyse() promoted=0 (reason named;
                   e.g. t19 ortho_vp=9 < prec=10, genuine refusal)
  AWAITING_COLEMAN cond2 export landed (cond2=True), no Coleman export;
                   exporter script named if built (dispatch gated on Sage
                   smoke), else exporter_owed
  COND1_DEFECT     t9: kerSigmaDim=1, cond1=0 genuine (paircheck PASS);
                   cond2 route blocked until enlarged Gamma D1 found
  AWAITING_COND2   no cond2 export yet (t15 precision ceiling decision,
                   t16/t17 iso v4, t18 diag, t4 bridge-only, t3 genus-2)
Labels travel whole: GRH header / certify provenance quoted per curve;
PROMOTED_SLICE is slice-true-Ann modulo labelled theory fields, closes
no curve/leaf, nothing uploadable.  Missing RESULT = failure.

Usage: true_ann_all.py [--self-test] [--json]
"""
import argparse, glob, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from true_ann_intersection import PAIRS, analyse, load

HERE = os.path.dirname(os.path.abspath(__file__))
# Branch A t=3..18 (t19/20/21 handled: 19=C19 Branch B, 20/21 closed
# finite), Branch B t in {7,13,19}.  t7 appears in both; counted once.
SCOPE = list(range(3, 19)) + [19]
# Known non-artefact blockers, stated not inferred.
BLOCKERS = {
    3:  "AWAITING_COND2 genus2 kerDim=1 thr=0 by design, Coleman p13 exporter built",
    4:  "AWAITING_COND2 bridge row only, no stoll export",
    9:  "COND1_DEFECT kerSigmaDim=1 cond1=0 paircheck PASS, enlarged-Gamma D1 owed",
    15: "AWAITING_COND2 precision EXIT:4 at N=6200 ceiling, Jason decision owed",
    16: "AWAITING_COND2 isoUsed=2, v4 exact-component exporter+verifier built",
    17: "AWAITING_COND2 isoUsed=2, v4 exact-component exporter built",
    18: "AWAITING_COND2 s=11 subset-diag in flight, prod wrapper gated on LOSSCHECK",
}

def stoll_file(t):
    for pat in (f"stoll_q_t{t}_export.json", f"stoll_q_c{t}_export.json"):
        if os.path.exists(os.path.join(HERE, pat)):
            return pat
    return None

def coleman_exporter(t):
    for pat in (f"coleman_t{t}_export.py", "smallt_t3_coleman.py" if t == 3 else ""):
        if pat and os.path.exists(os.path.join(HERE, pat)):
            return pat
    return None

def classify(t):
    sf = stoll_file(t)
    if t in PAIRS:
        r = analyse(t, *load(t))
        if r["promoted"]:
            status, why = "PROMOTED_SLICE", "ortho+gate+cond1+cond2+pi2 recomputed"
        else:
            fails = [k for k in ("ortho_mod", "cond1", "cond2_recomputed", "pi2_ok")
                     if not r[k]] + (["gate"] if r["gate_value"] == 0 else []) \
                    + (["claimed"] if r["cond2_claimed"] is not True else [])
            status = "REFUSED"
            why = "fails=%s ortho_vp=%d prec=%d" % (
                ",".join(fails), r["ortho_vp"],
                json.load(open(os.path.join(HERE, PAIRS[t][0])))["prec"])
        return dict(t=t, status=status, why=why, s=r["s"],
                    kernel_dim=r["kernel_dim"], gate="%s:%d" % (r["gate_kind"], r["gate_value"]),
                    grh=r["grh_header"], stoll=PAIRS[t][1], coleman=PAIRS[t][0])
    if t in BLOCKERS:
        return dict(t=t, status=BLOCKERS[t].split()[0], why=BLOCKERS[t],
                    s=None, kernel_dim=None, gate=None, grh=None,
                    stoll=sf, coleman=None)
    if sf:
        d = json.load(open(os.path.join(HERE, sf)))
        exp = coleman_exporter(t)
        return dict(t=t, status="AWAITING_COLEMAN",
                    why="cond2=%s landed, exporter=%s dispatch gated Sage smoke"
                        % (d.get("cond2"), exp or "OWED"),
                    s=d["sigma"]["s"], kernel_dim=None, gate=None,
                    grh=d.get("header", {}).get("grh"), stoll=sf, coleman=None)
    return dict(t=t, status="AWAITING_COND2", why="no stoll export, no named blocker",
                s=None, kernel_dim=None, gate=None, grh=None, stoll=None, coleman=None)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    rows = [classify(t) for t in SCOPE]
    if a.self_test:
        by = {r["t"]: r["status"] for r in rows}
        checks = {
            "scope_complete": sorted(by) == SCOPE,
            "promoted_exact": [t for t in SCOPE if by[t] == "PROMOTED_SLICE"] == [7, 8, 13],
            "t19_refused": by[19] == "REFUSED",
            "awaiting_coleman": [t for t in SCOPE if by[t] == "AWAITING_COLEMAN"]
                                == [5, 6, 10, 11, 12, 14],
            "t9_cond1_defect": by[9] == "COND1_DEFECT",
            "no_bare_promoted": all(r["why"] for r in rows),
        }
        # mutation: dropping a pair must change classification, not promote
        saved = PAIRS.pop(8)
        try:
            checks["mut_pair_drop"] = classify(8)["status"] != "PROMOTED_SLICE"
        finally:
            PAIRS[8] = saved
        ok = all(checks.values())
        print("RESULT true_ann_all selftest=%d checks=%s"
              % (ok, ",".join("%s:%d" % kv for kv in checks.items())))
        return 0 if ok else 1
    for r in rows:
        print("t=%-3d %-18s s=%s kernel_dim=%s gate=%s grh=%s %s"
              % (r["t"], r["status"], r["s"], r["kernel_dim"], r["gate"],
                 r["grh"], r["why"]))
    from collections import Counter
    c = Counter(r["status"] for r in rows)
    print("RESULT true_ann_all curves=%d promoted_slice=%d refused=%d "
          "awaiting_coleman=%d awaiting_cond2=%d cond1_defect=%d closes=0"
          % (len(rows), c["PROMOTED_SLICE"], c["REFUSED"],
             c["AWAITING_COLEMAN"], c["AWAITING_COND2"], c["COND1_DEFECT"]))
    print("ceiling: slice promotion modulo labelled theory fields + GRH "
          "ambient labels whole; closes no curve/leaf, nothing uploadable; "
          "next artefact = Coleman dispatch t10/t5/t6/t12/t11/t14 after "
          "Sage smoke PASS, then re-run this table")
    if a.json:
        print(json.dumps(rows, indent=1, default=str))
    return 0

if __name__ == "__main__":
    sys.exit(main())
