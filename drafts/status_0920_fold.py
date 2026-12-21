#!/usr/bin/env python3
"""Fold the 2026-12-21 ~09:20 PST status into STATUS.md.

Scope: this script only. Dry-run by default; --apply writes STATUS.md
atomically; --self-test exercises dry-run/apply/refusal on a /tmp copy.
No git, no Lean, no heavy CAS. Acceptance for every GHA run named in
the block remains EXIT + RESULT in the artefact slot.log; a missing
RESULT is a failure even at EXIT:0 / workflow success.
"""
import argparse
import hashlib
import os
import sys
import tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATUS = os.path.join(REPO, "STATUS.md")
ANCHOR = "**As of 2026-12-21 ~09:11 PST"
MARKER = "status_0920_fold"

BLOCK = """**As of 2026-12-21 ~09:20 PST (execution fold,
`drafts/status_0920_fold.py`; head `6f1106b` pushed on
R1.H2; supersedes the 09:11 headline where it
conflicts, all labels/ceilings below otherwise stand).
H2 OPEN ~81% unconditional / ~55% LTS-submittable
(judgement, unchanged). Nothing solved, nothing
uploadable. Jason 09:11 PST "Ok so do it" executed:
t9 bnfcertify cap1800 dispatched 50854840015
(R4C_AUTHORIZED=1, GP cap frozen 1800) and t12 diag
cap600 50854910017, both still in progress at fold,
no RESULT yet, do not fold as progress. Jason
09:18 PST pasted a BDDF delta_class design (lead to
verify, not settled fact): unconditional
Belabas-Diaz y Diaz-Friedman / Poitou-Odlyzko
explicit-formula route, forbidden degree
d_t=2^(B_t+1), Track A t9 certify, Track B BDDF
t12 then t10/11/C13/14/15/16, R6 fallback t17-19;
audit/step0/t12 prime-reduction scripts landed
(`drafts/bddf_audit.py`, `bddf_step0.py`,
`bddf_t12_prime_reduction.py`), exact constants
owed, delta_paid=0. Table discrepancy flagged:
pasted B uses kerDim at iso curves (t16 B=10,
t17 B=9); honest kerDimUpper B stands (t16/C13=8,
t15/t17=7, C19=9) until audit resolves. Poitou
explicit formula is not in Mathlib: BDDF Lean
consumption needs formalisation or one isolated
analytic lemma (Jason D4), never silently an axiom
in an LTS file. Landed since 09:11, ceilings whole:
(1) Sage smoke PASS 50854685859 EXIT:0
kernel_dim=13 alpha0_pass_rows=1 Sage 10.10,
byte-identical t8 export; Coleman dispatched
parallel t10/t5/t6/t12/t11/t14/C19: t10
50855146595 and t12 50855166975 success (RESULT
fold owed), t5/t6 failed c0-unit impossible
(c0 functional 0 mod 5), fixed to Newton-polygon
gate PASS_ALPHA0_C0_POLYGON_V1, redispatched
50856229496/50856235692; t11/t14/C19 outcomes fold
owed, Stage-1 only, true_ann=0. (2) t9 box A-int
EXHAUSTED scanned=2000001 survivors=1 (D0)
target=0; stage B EXHAUSTED scanned=6161972
survivors=2 target_hits=2 exact=1; survivor records
first lost to artefact .jsonl glob (correction, not
progress), script now prints SURVIVOR lines, rerun
50855564578 success; T1 record/gate scripts landed,
cond1 repair only on exact-verifier RESULT +
enlarged-Gamma gate pass=1, GRH label whole.
Off-target witness u=y^2-y+1 v=2y-1 exact identity
verified, coords (1,0,0,0), unresolved counting
2<=B9=2, delta_class not proved. (3) Theory B2/C2
fixed (Pi-module import, excess ring) and rechecks
50855103096/50855108386 success, statement-only, no
instance. t17 v4 verifier landed self-test PASS;
t16/t17 v4 dispatchers gated on verifier bundle,
isoUsed=2, GRH-conditional. true_ann_all: promoted
slice 3 (t7 validation, t8 certify, t13 GRH+[269]),
t19 refused ortho, awaiting Coleman 6, cond2 6,
t9 cond1 defect 1, closes=0. Pronic topo still
failing module imports (quad LinearCombination,
small_bases Ring added; 50855570104 failure fold
owed), elaboration only. Next: fold certify/diag/
Coleman/pronic artefact EXIT+RESULT, BDDF step0
exact B0 calibration + audit verdict, t9 T1 gate +
4-coset cond2, Coleman promotions, cond2
t18->t16/t17, t15 decision, assembly 6->7->4,
LTS theory, R3 held last. Status every 5 min.
No Lean/git/heavy run for this fold.**

"""


def fold(text):
    if MARKER in text:
        raise SystemExit("refuse: 09:20 fold already present")
    if text.count(ANCHOR) != 1:
        raise SystemExit("refuse: 09:11 anchor count != 1")
    return text.replace(ANCHOR, BLOCK + ANCHOR, 1)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    src = open(STATUS).read()
    if args.self_test:
        out = fold(src)
        assert out.count(MARKER) == 1 and len(out) > len(src)
        try:
            fold(out)
            raise AssertionError("re-fold not refused")
        except SystemExit:
            pass
        with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False) as f:
            f.write(out)
            tmp = f.name
        assert open(tmp).read() == out
        os.unlink(tmp)
        print("RESULT status_0920_fold self_test=1 dry_run_clean=1 "
              "refold_refused=1 lean_checked=0")
        return 0
    out = fold(src)
    if args.apply:
        tmp = STATUS + ".tmp0920"
        with open(tmp, "w") as f:
            f.write(out)
        os.replace(tmp, STATUS)
    print("RESULT status_0920_fold apply=%d in_sha256=%s out_sha256=%s "
          "bytes=%d->%d lean_checked=0" % (
              int(args.apply),
              hashlib.sha256(src.encode()).hexdigest()[:12],
              hashlib.sha256(out.encode()).hexdigest()[:12],
              len(src), len(out)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer: pasted designs arrive with kerDim-based slack at iso
# curves and survivor records were lost to an artefact glob; both would
# silently inflate progress if folded verbatim. Rule: fold names leads
# as leads, honest kerDimUpper B, corrections as corrections, and
# in-progress runs as no-RESULT; measure next fold by artefact RESULTs.
