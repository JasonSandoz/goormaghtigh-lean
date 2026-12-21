# R4b fold card — apply when GHA run 50850919084 completes (swarm3 9/10)

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch run by author.
This card folds the already-dispatched slot; it launches nothing.

## Slot being folded (state quotable whole)

R4b = t9 certify diag, authorised Jason 2026-12-21 08:15 PST
defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`
(`drafts/defaults_launch.md`, card `drafts/t9_r4b_launch_exact.md`).
Dispatched on GitHub Actions (parallel per-target venue, superseding
the card's local main-held/gate-B launch form — record that
supersession in the fold, do not quote gate B as having passed):
run **50850919084**, `kind=gp target=drafts/certify_one.gp`,
`env="T=9 MODE=diag"`, `inner_timeout_seconds=600` (cap600 frozen),
job timeout 30m = headroom only. Script pin
`drafts/certify_one.gp` sha256 `ed07a4fe…49df8`.
t9 labels travel with every number: GRH-conditional, kerDim=4,
threshold 6, slack B=2 (tightest with t12), cond1=0 /
kerSigmaDim=1 (paircheck PASS run 50848701579,
`v_all_plus=1 d0_pattern_ok=1 calls=38` — defect genuine,
enlarged-Γ repair owed regardless), δ_unit=0, δ_class≤2 owed,
certify full+quotient EXIT:124 @900s, diag EXIT:124 @600s prior.
Diagnostic only: pays no field alone, changes no GRH label by
itself except the cert=1 branch below. R4d held until this fold
reports; R4c/e unauthorised; cap never auto-extends/escalates.
H2 OPEN; leaf R1.H2.R1.H1 (Branch A) first; nothing solved,
nothing uploadable to Left to Solve from this slot.

Prior-expiry baseline (the repeat must be read against it):
`drafts/pari_20261219_t9_diag.log` sha256 `82e6bf41…f7d23d`,
PHASE 1 [CLASS GROUP], last `passing p = 12502027 / 47685028`
(26.2%, 818 passing lines), EXIT:124 @cap600, debug/stage prints
already present. Differing discipline bought by this slot: known
memory (runner ~15 GiB, balloon=0), peak RSS, passing-p rate
re-measured without local contention, pre-registered linear
Phase-1 extrapolation (~2,290s at the old rate).

## Fold procedure (main, same turn the run completes)

1. `gh run view 50850919084 --json status,conclusion,headSha` —
   record head sha; conclusion alone is never acceptance.
2. Download artifact: `gh run download 50850919084 -n heavy-slot-log
   -D /tmp/r4b50850919084`; parse `slot.log` (plus copied
   `drafts/*.log` if present). No artifact / no `EXIT:` line =
   inconclusive killed run, record as such, no rerun without a
   changed-shape reason stated first.
3. Grep bundle, all required:
   `grep -E "env:|START|stage|PHASE|RESULT|EXIT:|Maximum resident|elapsed" slot.log`
   plus `grep "passing p" slot.log | tail -1; grep -c "passing p" slot.log`
   plus apt GP version from the install step (≠ local Sage-env
   2.17.4; quote the version that actually ran) and head sha.
   Verify START t=9 mode=diag, `stage asserts_pass exp_clgp=2
   exp_fu=8`, `stage certify_start`. ABORT line (clgp/fu mismatch)
   = finding, quote verbatim, stop — do not reinterpret.
4. Recompute: rate = last passing p / 47,685,028; Phase-1 linear
   extrapolation = 600 / rate seconds; compare vs 2026-12-19
   (12,502,027, 26.2%, ~2,290s). Peak RSS from
   `Maximum resident set size`.
5. Save the log into the repo as the export (no JSON exists for
   certify; log is the export): fresh name
   `drafts/pari_20261221_t9_certify_diag_gha.log`, never overwrite
   the 2026-12-19 expiry log; record its sha256 in the fold.
6. Docs fold same turn, labels whole: STATUS.md top fold,
   plan.md, README.md, OBLIGATIONS.md (t9 δ_class row),
   `drafts/status_2217.md` (one live sheet, supersede in place),
   agents.md only if a friction rule changes (footer below).
   Commit/push only within Jason's standing approval scope;
   report the hash.

## Acceptance branches (pre-registered, pick exactly one)

- **A. `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8` + EXIT:0:**
  t9 δ_class half paid (class + units certified), GRH label
  shrinks for t9 only; cond1 defect and enlarged-Γ repair
  untouched; slack B=2 then fully absorbed for t9. Next: t9
  enlarged-Γ search slot, δ order moves to t12 (B=2).
- **B. EXIT:124 expiry (expected):** t9 stays GRH-conditional.
  Fold rate/RSS/extrapolation as pricing evidence only. R4d
  (longer run) is priced by the extrapolation, not authorised by
  it: if extrapolated Phase-1 alone exceeds a plausible cap,
  say so and do not propose a blind longer run; any longer cap
  is a Jason decision with the numbers attached. No in-slot or
  same-turn cap escalation.
- **C. EXIT:0 with missing RESULT, or GP syntax errors:** failure
  (GP exits 0 on syntax error — paircheck precedent run
  50846501482). Record verbatim, fix shape (per-row assignments /
  definitions-load toy RESULT) before any redispatch; slot bought
  nothing, do not quote rate/RSS from a void run.
- **D. cert=0 / ABORT / asserts fail:** finding, quote verbatim,
  t9 labels unchanged, route to audit before any new slot.

In every branch: RESULT alone is not done — acceptance is
RESULT/EXIT + saved log+sha + verifier greps/rate recompute in
the same fold. Missing RESULT = failure except branch B expiry,
where EXIT:124 + last passing-p line is the artefact.

## What this fold does not do

Does not close t9, Branch A leaf R1.H2.R1.H1, or H2; does not
repair cond1; does not authorise R4c/R4d/R4e, longer certify caps,
or R6 (deferred); does not move the ~81%/~55% judgement estimate
by itself unless branch A lands (then say what moved, both
denominators, labelled estimate).

## Friction footer

- Trouble: R4b spent four swarms (78–81) as readiness sheets
  behind a local gate that could not pass under the memory
  balloon, while the card's launch form (local, gate B, Sage GP)
  was silently superseded by the GHA dispatch (runner memory,
  apt GP, env/inner-timeout inputs) — a fold quoting the card
  verbatim would claim a gate pass and a GP version that never
  happened.
- Rule: every fold card names the venue that actually ran, the
  discipline superseded, and the provenance fields to quote from
  the artefact (head sha, tool version, cap mechanism); prep
  sheets expire when the slot dispatches — next artefact must be
  the gate log fold, not another readiness sheet.
- Expected effect: folds stay honest under venue changes, and
  capped slots stop accumulating paper instead of evidence.
