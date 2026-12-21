# t18 cond2 subset-diag — exact GHA dispatch card (build)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/dispatched by this agent.
Sequence: Jason 2026-12-21 one reduction at a time, first =
R1.H2.R1.H1 (Branch A); defaults go (1:R4b 2:defer 3:B+C
4:B+D 5:hold-R3). t18 leapfrogs iso-gated t16/t17, behind t15 B.
Source of truth: `drafts/r1h1_t15_t18_close.md` +
`drafts/finish_t15_t18.md`; latest RESULT lines win on conflict.

## State quotable whole (GRH-conditional, Stage-1 not true-Ann)

t18 v3 RESULT (`drafts/pari_20261220_t18_selmer_v3.log`, EXIT:0,
verifier `drafts/t18_v3_verify.log` VERIFY_EXIT:0):
rank=37, kerDim=11, threshold=15, slack=4, kerDimUpper=11,
cond1=1, isoUsed=0, depUsed=0, clgp trivial,
certifyMode=0/certifyResult=0 (GRH-conditional), s=11,
2046 cond2 exclusions, no cond2 claim exists.
δ_unit^hi=0; δ_class unbounded (rank needs ≤4, σ needs =0).
Selmer JSON `drafts/t18_selmer_fast_v3.json`
sha256 `4ae025ab…40850`; driver `drafts/stoll_halving_v7.py`
sha256 `5aacec3d…7f9` (re-verify at dispatch; drift = stop).
No spectral height fallback at t18 (F(18)<0): cond2 is on the
critical path, not optional.

## Dispatch (main only, after t15 B returns)

Venue: GitHub Actions `heavy-slot.yml`, kind=python,
target=`drafts/t18_b_gha_wrapper.py` (to be built by main from
`drafts/t15_b_gha_wrapper.py`, same fail-closed GHA-only gp
symlink discipline, no arguments accepted), timeout_minutes=60
(job headroom only, never an inner-cap extension). Parallel
per-target concurrency: may run alongside other targets, never
a second t18 diag. Local B+D mem gate does not block GHA
dispatch; caps/acceptance/labels unchanged.

Chain (inner GNU timeout per step, caps frozen):
toy cap600 → calib cap600 (only if toy EXIT:0) →
subset tree reps 16,32 cap1800, `--gp-timeout 600`,
export DISCARD, no Q-verifier, no cond2/constancy claim.
Full Branch A reps 4,8,12,16,20,24,28,32; subset 16,32 are
the v2=4,5 worst classes (singleton classes, C1 dedup not
invoked — UNSOUND standalone, audit 2026-12-21).

**N is not fixed in this card.** Band 6500–7500, re-fixed by
main from t15 B outcome (own-Lmax pricing only; cross-curve
anchoring dead, stale N=8660 banned). If t15 B EXIT:4/124
(censored), main records the N choice and its basis in the
wrapper header before dispatch; no N/cap raise in-slot, no
rerun at higher N on EXIT:4/124 without a fresh Jason decision.

## Acceptance (pre-registered)

Bundle same slot: slot.log with RESULT + EXIT + elapsed +
peak RSS + head sha, DISCARD export in artifact, labels whole
(GRH-conditional, s=11, isoUsed=0, kerDimUpper=11,
Stage-1-not-trueAnn) on every number quoted.
- EXIT:0: proves only measured subset Lmax and Y16/Y32
  agreement; prices prod Np=ceil10(80+Lmax_own+15). Prod cap
  (1800 vs longer) is a Jason decision with Lmax in hand.
  Not cond2, not constancy, closes no curve/revision.
- EXIT:4: precision exhaustion, censored Lmax bound only,
  never a cond2 failure. Stop-and-report.
- EXIT:124: inner-timeout wall, censored. Stop-and-report.
- Toy/calib failure or pin drift: stop, no tree dispatch.

## After diag

Prod (full reps, own-Lmax Np) → Q-verifier ok=1 same slot →
δ_class ≤4/=0 (R2/R4b, R6 deferred) → Coleman true-Ann
(α₀-unit/c_e gate, never j0) → Lean bridge wiring → LTS
fields. Cond2 PASS alone closes nothing.

## Friction footer

- Slowed by: t18 state spread across ≥4 sheets; N band
  inherited, not measured — card refuses to invent an N.
- Guessed: reps 16,32 worst-class transfer from t15 shape
  (Branch A precedent, unmeasured at t18); depth/|Y| unknown
  until run.
- Rule: diag cards state venue+gate precedence, frozen caps,
  and what EXIT:0 does *not* prove, in the card itself;
  next artefact for t18 is the diag slot.log, not a sheet.
