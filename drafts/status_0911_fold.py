#!/usr/bin/env python3
"""Fold the 2026-12-21 ~09:11 PST status into STATUS.md.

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
ANCHOR = "**As of 2026-12-21 ~09:09 PST"
MARKER = "status_0911_fold"

BLOCK = """**As of 2026-12-21 ~09:11 PST (execution fold,
`drafts/status_0911_fold.py`; head `78f404a` pushed on
R1.H2; supersedes the 09:09 headline where it
conflicts, all labels/ceilings below otherwise stand).
H2 OPEN ~81% unconditional / ~55% LTS-submittable
(judgement, unchanged). Nothing solved, nothing
uploadable. Jason 09:09 PST: explain one problem at a
time as an agent brief and design a fix in detail;
09:10 PST correction: the brief must be fully
self-contained (agent has no parent context, cannot
view files) — resent for Problem 1, delta_class/GRH,
with theorem, curves, descent, slack table, dead
routes, and constraints embedded; 09:11 PST: "Ok so
do it." No cap/N is silently extended by this fold;
the t9 certify cap1800 and t15 ceiling decisions stay
Jason's unless that instruction is read as covering
them by main. Landed since 09:09, ceilings whole:
(1) delta design `drafts/design_delta_class_fix.md`:
STRONG delta_class=0 vs WEAK <=B_t (rank-bound only,
never de-conditions cond2); honest B t9/t12=2,
t11/t18=4, t10/t14=5, t15/t17=7, t16/C13=8, C19=9;
Route 1 t9 bnfcertify diag cap1800 priced from R4b
(77.87% Phase 1 at cap600, ~771s Phase 1, Phase 2
unpriced), wrapper fail-closed pending authorisation;
t12 no live route, stated plainly; R2 Slot V is
identification-only, pays nothing (routes script
RESULT r2_paying_open=0 delta_paid=0). (2) t3 Selmer
JSON landed byte-identical from GHA 50853898897,
EXIT:0, kerDim=1/threshold=0 FAIL-by-design shape,
sha256 f963fb69...; t16 v4 exact-component exporter
toy PASS + verifier exact branch self-test PASS
(Hensel-skip fixture + mutations), t17 v4 exporter
toy PASS; both GRH-conditional, isoUsed=2, quote
kerDimUpper until a v4 slot returns RESULT+JSON+
verifier PASS. (3) Theory B2/C2 statement files
written, UNCHECKED, no instance constructed; Coleman
validator v2 PASS on t8 export (Stage-1, true_ann=0);
t8 promotion slice-true-Ann modulo theory only,
lean_fused_ready=0, labels_missing=11; C13 prime-269
audit PASS, completeness PT269/enlarged-S still owed,
[269]+GRH labels stay; assembly step6 apply script
dry-run/self-test PASS (fields 10->9, not applied);
lts_lint built, lint-only; t15 equilibrated-solve toy
PASS, no cond2 claim; t18 cond2 prod wrapper armed
but gated on diag pricing env, no invented N.
Corrections, not progress: Sage t8 smoke 50854319273
failed EXIT:2 refuse-overwrite on the landed export
path (not toolchain); default out moved to
`_gha.json`, redispatched 50854685859. t9 box run
50854096868 success was SELF-TEST ONLY (empty args),
no production box ran, no survivors; stages A-int
50854709033 and B 50854715969 dispatched with
explicit args, acceptance status=EXHAUSTED + exact
counts + survivor artefacts. Pronic topo 50854066306
failed unknown tactic linear_combination (missing
import); import added, tactic-import lint in
preflights, redispatched 50854757312. delta t12
probe gram-diag assert was false (Hilbert Gram
symmetric, not alternating; exact diagonal pinned),
fixed, GHA 50854555000 success 37s, RESULT fold owed.
Dispatched/in flight at fold: t16 v4 50854548692,
theory B2 50854562160, theory C2 50854571396, Sage
50854685859, t9 box stages above, pronic topo
50854757312, C7 calibration 50854327340, theory B1
50854335906, theory C1 50854345325, phi t10
50847253259, t18 diag 50853836543. Next: fold every
artefact EXIT+RESULT (missing RESULT = failure),
Sage PASS unlocks Coleman exporters parallel,
delta Route 1 execution per Jason 09:11, cond2
t18->t16/t17 iso, t15 decision, Coleman true-Ann
promotions, assembly 6->7->4, LTS B1/B2/C1/C2,
R3 held last. Status every 5 min per Jason 09:01.
No Lean/git/heavy run for this fold.**

"""


def fold(text):
    if MARKER in text:
        raise SystemExit("refuse: 09:11 fold already present")
    if text.count(ANCHOR) != 1:
        raise SystemExit("refuse: 09:09 anchor count != 1")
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
        print("RESULT status_0911_fold self_test=1 dry_run_clean=1 "
              "refold_refused=1 lean_checked=0")
        return 0
    out = fold(src)
    if args.apply:
        tmp = STATUS + ".tmp0911"
        with open(tmp, "w") as f:
            f.write(out)
        os.replace(tmp, STATUS)
    print("RESULT status_0911_fold apply=%d in_sha256=%s out_sha256=%s "
          "bytes=%d->%d lean_checked=0" % (
              int(args.apply),
              hashlib.sha256(src.encode()).hexdigest()[:12],
              hashlib.sha256(out.encode()).hexdigest()[:12],
              len(src), len(out)))
    return 0


if __name__ == "__main__":
    sys.exit(main())

# Friction footer: status folds kept being rewritten as prep sheets and
# GHA workflow success was twice misread as production progress (t9 box
# self-test, Sage refuse-overwrite). Rule: fold script is dry-run-first,
# marker-idempotent, anchor-count-asserted, and names corrections as
# corrections; measure next fold by artefact RESULTs folded, not sheets.
