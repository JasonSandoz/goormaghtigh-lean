#!/usr/bin/env python3
"""Recompute true-annihilator promotion from whatever artefacts are on disk.

Why this exists: true_ann_intersection.PAIRS is a hardcoded snapshot
(t7/t8/t13/t19).  As Coleman Stage-1 exports land from GHA Sage slots
(t10/t5/t6/t12/t11/t14, C19 re-export, t3 p13), promotion must be
recomputed from the landed bytes, never by editing a pair table by
hand and never by exporter existence.  This script auto-discovers

  Coleman: drafts/coleman_t{T}_p{P}_logD0_export*.json
           (canonical non-_gha preferred; then highest prec, then name)
  Stoll:   drafts/stoll_q_t{T}_export.json | stoll_q_c{T}_export.json
           (diag/regression exports are NOT production halves, ignored)

for T in 3..19 and, where both halves exist, runs
true_ann_intersection.analyse() (imported, never copied): ortho mod
p^prec + gate != 0 + cond1 + cond2 recomputed + pi2 + claimed cond2.
Statuses: PROMOTED_SLICE / REFUSED (fails named) / AWAITING_COLEMAN /
AWAITING_COND2 / COND1_DEFECT (t9, kerSigmaDim=1 genuine) /
AWAITING_BOTH.  Every row prints sha256 of both artefacts used, so a
verdict is bound to bytes; a stale sibling export cannot silently
stand in.  Gate status string from v2 exports (alpha0-unit /
polygon) is reported verbatim; analyse()'s gate functional is
alpha0 mod p for v2 (polygon rows also have alpha0=1) and A(2) mod 3
for legacy Branch B -- a polygon export whose alpha0 is not a unit
would REFUSE here, correctly, until analyse() learns that shape.

Ceiling whole: slice-true-Ann modulo labelled theory fields + GRH
ambient labels per curve; closes no curve/leaf, nothing uploadable.
Missing RESULT = failure.

Usage: true_ann_recompute.py [--t T] [--self-test] [--json]
"""
import argparse, copy, glob, hashlib, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from true_ann_intersection import analyse

HERE = os.path.dirname(os.path.abspath(__file__))
SCOPE = list(range(3, 20))  # Branch A 3..18 + C19; t7 counted once
COND1_DEFECT = {9: "kerSigmaDim=1 cond1=0 paircheck PASS, enlarged-Gamma D1 owed"}

def sha(path):
    return hashlib.sha256(open(path, "rb").read()).hexdigest()

def discover_coleman(t):
    cands = []
    for path in glob.glob(os.path.join(
            HERE, "coleman_t%d_p*_logD0_export*.json" % t)):
        name = os.path.basename(path)
        m = re.match(r"coleman_t%d_p(\d+)_logD0_export(.*)\.json$" % t, name)
        if not m:
            continue
        try:
            d = json.load(open(path))
        except Exception:
            continue
        if d.get("t") != t:
            continue  # filename/content mismatch: never pair on name alone
        canonical = 0 if m.group(2) in ("", "_v2") else 1
        cands.append((canonical, -int(d.get("prec", 0)), name, path, d))
    if not cands:
        return None
    cands.sort()
    return cands[0][3], cands[0][4]

def discover_stoll(t):
    for pat in ("stoll_q_t%d_export.json" % t, "stoll_q_c%d_export.json" % t):
        path = os.path.join(HERE, pat)
        if os.path.exists(path):
            d = json.load(open(path))
            if d.get("header", {}).get("t") == t:
                return path, d
    return None

def classify(t):
    col, sto = discover_coleman(t), discover_stoll(t)
    row = dict(t=t, coleman=os.path.basename(col[0]) if col else None,
               coleman_sha=sha(col[0])[:12] if col else None,
               stoll=os.path.basename(sto[0]) if sto else None,
               stoll_sha=sha(sto[0])[:12] if sto else None,
               status=None, why="", s=None, kernel_dim=None, gate=None,
               grh=None)
    if col and sto:
        r = analyse(t, col[1], sto[1])
        row.update(s=r["s"], kernel_dim=r["kernel_dim"],
                   gate="%s:%d" % (r["gate_kind"], r["gate_value"]),
                   gate_status=col[1].get("gate_status"),
                   grh=r["grh_header"], ortho_vp=r["ortho_vp"],
                   prec=col[1].get("prec"))
        if r["promoted"]:
            row["status"] = "PROMOTED_SLICE"
            row["why"] = "ortho+gate+cond1+cond2+pi2 recomputed from landed bytes"
        else:
            fails = [k for k in ("ortho_mod", "cond1", "cond2_recomputed",
                                 "pi2_ok") if not r[k]] \
                + (["gate"] if r["gate_value"] == 0 else []) \
                + (["claimed"] if r["cond2_claimed"] is not True else [])
            row["status"] = "REFUSED"
            row["why"] = "fails=%s ortho_vp=%d prec=%s" % (
                ",".join(fails), r["ortho_vp"], row["prec"])
    elif t in COND1_DEFECT and not sto:
        row["status"] = "COND1_DEFECT"; row["why"] = COND1_DEFECT[t]
    elif sto and not col:
        row["status"] = "AWAITING_COLEMAN"
        row["why"] = "cond2=%s landed, no Coleman export on disk" % sto[1].get("cond2")
        row["s"] = sto[1]["sigma"]["s"]
        row["grh"] = sto[1].get("header", {}).get("grh")
    elif col and not sto:
        row["status"] = "AWAITING_COND2"
        row["why"] = "Coleman export landed, no production stoll export"
        row["kernel_dim"] = col[1].get("kernel_dim")
    else:
        row["status"] = "AWAITING_BOTH"; row["why"] = "neither half on disk"
    return row

def self_test():
    rows = {t: classify(t) for t in SCOPE}
    checks = {}
    checks["scope_complete"] = sorted(rows) == SCOPE
    # Ground truth on current disk: t7/t8/t13 promoted, t19 refused.
    # If new exports land these sets change -- that is the point; the
    # check then fails loudly and must be re-pinned from the table,
    # never loosened silently.
    checks["promoted_exact"] = [t for t in SCOPE
                                if rows[t]["status"] == "PROMOTED_SLICE"] == [7, 8, 13]
    checks["t19_refused"] = rows[19]["status"] == "REFUSED"
    checks["awaiting_coleman"] = [t for t in SCOPE
                                  if rows[t]["status"] == "AWAITING_COLEMAN"] \
        == [5, 6, 10, 11, 12, 14]
    checks["sha_bound"] = all(rows[t]["coleman_sha"] and rows[t]["stoll_sha"]
                              for t in (7, 8, 13, 19))
    # Mutations on landed t8 bytes must kill promotion.
    col, sto = discover_coleman(8), discover_stoll(8)
    m = copy.deepcopy(col[1]); m["named_gate_row"]["alpha_full"][0] = 3
    checks["mut_gate"] = not analyse(8, m, sto[1])["promoted"]
    m2 = copy.deepcopy(sto[1]); m2["cond2"] = False
    checks["mut_claimed"] = not analyse(8, col[1], m2)["promoted"]
    m3 = copy.deepcopy(col[1]); m3["kernel_basis_full_mod"][0][-1] += 1
    checks["mut_ortho"] = not analyse(8, m3, sto[1])["ortho_mod"]
    # Discovery must ignore diag stoll exports and mismatched t.
    checks["diag_ignored"] = discover_stoll(15) is None
    ok = all(checks.values())
    print("RESULT true_ann_recompute selftest=%d checks=%s"
          % (ok, ",".join("%s:%d" % kv for kv in checks.items())))
    return 0 if ok else 1

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=None)
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return self_test()
    ts = [a.t] if a.t else SCOPE
    rows = [classify(t) for t in ts]
    for r in rows:
        print("t=%-3d %-18s s=%s kernel_dim=%s gate=%s grh=%s "
              "coleman=%s@%s stoll=%s@%s %s"
              % (r["t"], r["status"], r["s"], r["kernel_dim"], r["gate"],
                 r["grh"], r["coleman"], r["coleman_sha"],
                 r["stoll"], r["stoll_sha"], r["why"]))
    from collections import Counter
    c = Counter(r["status"] for r in rows)
    print("RESULT true_ann_recompute curves=%d promoted_slice=%d refused=%d "
          "awaiting_coleman=%d awaiting_cond2=%d cond1_defect=%d "
          "awaiting_both=%d closes=0"
          % (len(rows), c["PROMOTED_SLICE"], c["REFUSED"],
             c["AWAITING_COLEMAN"], c["AWAITING_COND2"],
             c["COND1_DEFECT"], c["AWAITING_BOTH"]))
    print("ceiling: slice promotion modulo labelled theory fields + GRH "
          "ambient labels whole; closes no curve/leaf, nothing uploadable; "
          "re-run after each Coleman export lands, verdict bound to sha")
    if a.json:
        print(json.dumps(rows, indent=1, default=str))
    return 0

if __name__ == "__main__":
    sys.exit(main())
