#!/usr/bin/env python3
"""Coleman promotions queue: ordered next actions, scanned from disk.

Promotion = Stage-1 Coleman export (gate row, alpha0-unit Branch A /
A(2) Branch B, never j0) + Stoll cond1/cond2, recomputed by
true_ann_intersection.py; verdict slice-true-Ann modulo labelled
theory fields, closes no curve alone. This script only queues:
it scans drafts/ for Coleman exports, cond2 (stoll_q) exports and
exporter scripts, classifies each curve, and prints the queue in
the agreed order. It runs no CAS/Lean and dispatches nothing;
dispatch is parent's slot (kind=sage, --ref R1.H2, RESULT+JSON+
validator+mutation acceptance, missing RESULT = failure).

Order: t8 promotion (certify-backed) -> Coleman exports t10, t5, t6,
t12, t14, t11 (p3 if 3∤t else p5 multi-disk, same row all disks) ->
promotions as exports land -> C13 (GRH+[269] labels) -> C19
(re-export prec12/guard20 first, ortho_vp9<prec10 refusal) ->
t15-t18/t9 gated on cond2 (t15 N decision, t16/t17 iso v4, t18 diag,
t9 cond1=0 enlarged Gamma). Labels travel whole; GRH-conditional
except t5/t6/t8/C7 certify-backed.

Usage: coleman_promotions_queue.py [--self-test]
RESULT line always; missing RESULT = failure.
"""
import os, sys

HERE = os.path.dirname(os.path.abspath(__file__))

# t: (branch, p, coleman_export or None, exporter_script or None,
#     stoll_export or None, labels, gate_note)
CURVES = [
    (8,  "A", 3, "coleman_t8_p3_logD0_export_v2.json", "coleman_t8_export_fix.py",
     "stoll_q_t8_export.json", "certify-backed", "promote-first"),
    (10, "A", 3, None, "coleman_t10_export.py", "stoll_q_t10_export.json",
     "GRH", "export-next"),
    (5,  "A", 5, None, "coleman_t5_export.py", "stoll_q_t5_export.json",
     "certify-backed", "p5-multi-disk"),
    (6,  "A", 5, None, "coleman_t6_export.py", "stoll_q_t6_export.json",
     "certify-backed,zero-slack,dep1", "p5-multi-disk"),
    (12, "A", 5, None, "coleman_t12_export.py", "stoll_q_t12_export.json",
     "GRH", "p5-multi-disk"),
    (14, "A", 3, None, "coleman_t14_export.py", "stoll_q_t14_export.json",
     "GRH", "export"),
    (11, "A", 3, None, "coleman_t11_export.py", "stoll_q_t11_export.json",
     "GRH", "export"),
    (7,  "B", 3, "coleman_t7_p3_logD0_export.json", None,
     "stoll_q_c7_export.json", "certify-backed", "validation-only"),
    (13, "B", 3, "coleman_t13_p3_logD0_export.json", None,
     "stoll_q_c13_export.json", "GRH+[269]", "promote-label-gated"),
    (19, "B", 3, "coleman_t19_p3_logD0_export.json", "coleman_c19_reexport.py",
     "stoll_q_c19_export.json", "GRH,iso1,kerUpper7", "reexport-prec12-first"),
    (15, "A", 5, None, None, None, "GRH,s5", "cond2-blocked-N-decision"),
    (16, "A", 3, None, None, None, "GRH,iso2", "cond2-blocked-iso-v4"),
    (17, "A", 3, None, None, None, "GRH,iso2", "cond2-blocked-iso-v4"),
    (18, "A", 3, None, None, None, "GRH,s11", "cond2-blocked-diag"),
    (9,  "A", 5, None, None, None, "GRH,cond1=0", "enlarged-Gamma-first"),
]

def classify(row, exists):
    t, br, p, cexp, script, stoll, labels, note = row
    has_c = bool(cexp and exists(cexp))
    has_s = bool(stoll and exists(stoll))
    has_script = bool(script and exists(script))
    if note.startswith("cond2-blocked") or note.startswith("enlarged"):
        state = "BLOCKED"
    elif has_c and has_s and t == 19:
        state = "REEXPORT"          # ortho refusal: old export not promotable
    elif has_c and has_s:
        state = "PROMOTE_READY"
    elif has_script and has_s:
        state = "EXPORT_READY"      # gated on Sage smoke PASS
    elif has_c or has_s:
        state = "HALF_LANDED"
    else:
        state = "BLOCKED"
    return dict(t=t, branch=br, p=p, coleman=has_c, cond2=has_s,
                script=has_script, labels=labels, note=note, state=state)

def queue(exists):
    return [classify(r, exists) for r in CURVES]

def main():
    if "--self-test" in sys.argv:
        # mutations: nothing exists -> no PROMOTE/EXPORT ready;
        # everything exists -> t8 ready, t19 still REEXPORT, blocked stay
        none_q = queue(lambda f: False)
        all_q = queue(lambda f: True)
        checks = {
            "none_no_ready": all(q["state"] not in
                                 ("PROMOTE_READY", "EXPORT_READY")
                                 for q in none_q),
            "all_t8_promote": all_q[0]["state"] == "PROMOTE_READY",
            "all_t19_reexport": all_q[9]["state"] == "REEXPORT",
            "blocked_stay": all(q["state"] == "BLOCKED" for q in all_q[10:]),
            "order_t8_first": all_q[0]["t"] == 8 and all_q[1]["t"] == 10,
        }
        ok = all(checks.values())
        print("RESULT coleman_promotions_queue self_test=%d checks=%s"
              % (ok, ",".join("%s:%d" % kv for kv in checks.items())))
        return 0 if ok else 1
    qs = queue(lambda f: os.path.exists(os.path.join(HERE, f)))
    for i, q in enumerate(qs, 1):
        print("%2d. t%-3d %s p=%d %-14s coleman=%d cond2=%d script=%d "
              "labels=%s note=%s" % (i, q["t"], q["branch"], q["p"],
              q["state"], q["coleman"], q["cond2"], q["script"],
              q["labels"], q["note"]))
    from collections import Counter
    c = Counter(q["state"] for q in qs)
    nxt = next((q for q in qs if q["state"] in
                ("PROMOTE_READY", "EXPORT_READY")), None)
    print("RESULT coleman_promotions_queue curves=%d promote_ready=%d "
          "export_ready=%d reexport=%d blocked=%d next_t=%s "
          "gate=sage_smoke_first closes=none"
          % (len(qs), c["PROMOTE_READY"], c["EXPORT_READY"],
             c["REEXPORT"], c["BLOCKED"], nxt["t"] if nxt else "none"))
    return 0

if __name__ == "__main__":
    sys.exit(main())
