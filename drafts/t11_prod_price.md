# t11 production price — Np=4030 from diag Lmax=3958, T=52; verifier gate first (swarm35 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
prices prod and states its gates; it does not authorise a run —
main/Jason do that, and §3 says not before the verifier gate.

## 0. Verdict

**Np = 4030, stability pair 4030/4040** (§2), priced from the
completed v7 diagnostic. **Do not launch prod yet**: the Q-verifier
currently rejects every v7 export on a stale v6 acceptance rule
(§3), so a prod tree at any N would land with `ok=0` and burn a
heavy slot to reproduce a known code mismatch. Order is:
(1) land the verifier cert-acceptance patch, (2) re-verify the
existing diag export (light, no CAS), (3) only then main/Jason
decide on the priced prod run. The diag itself is never relabelled
prod, whatever the verifier then says (§4).

Labels travelling with every t11 number: **GRH-conditional**
(certify EXIT:124 @900s on record; driver prints `GRH=1`),
Stage-1/halving, not true-Ann; t=11, s=kerDim=4, kerSigmaDim=0,
rankSigma=4, sigmaD0≠0, isoUsed=0, T=52, e=21, g=10,
reps 4,8,12,16,20,24,28,32, disk y≡0 mod 4, constancy mod4.

## 1. Diag status (measured, on record)

`drafts/halving_t11_diag_v7_n4200_20261220.log` (driver
`drafts/stoll_halving_v7.py` sha256
`5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
Selmer `drafts/t11_selmer_fast_v3.json` sha256
`dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28`,
both in the START header; toy/calib v7 EXIT:0 beforehand):

```
RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4 |Y|=4 N=4200/4210 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
```

Export `drafts/stoll_q_t11_diag_v7_n4200_export.json` (sha256
`cf035121300514f4bd88e1df6e02ffea0c21c27fc50d471e014a226f4a3d1541`):
acceptance block all true (N_stability, calibration, constancy,
depth_lt_cap, excluded_empty, newton_cert), `cond2_excluded_in_Y=[]`,
46 nodes = 16 root + 30 non-root, every non-root
`half_verified=true, half_verification="stoll51-cert-v1",
doubling_verified=false` (explicitly — no Cantor double was
computed), min `cert_residual_min_abs_prec=259` over the tree.

Loss table (max NODE `loss_from_N`, both stability trees, all
stages; identical at 4200 and 4210, as loss is N-independent):

| depth | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| Lmax | 259 | 2153 | 3377 | 3919 | **3958** |

By stage: pairing/pairing_result **3958** (binding), halve 3919,
verify (half_cert) 3919. Argmax: rep=32, depth=4,
path root/D0/D0/D0/D0, coset D0, `min_abs_prec=242` at N=4200
(252 at 4210). So the binding loss is now terminal pairing, not
halving and not cert verification — the v7 cert removed the
double amplifier exactly as `drafts/halving_verify_fix_spec.md`
intended, and `L_cert` (3919 via verify stage) is measured, no
longer the unlogged guess it was in the diag-pricing sheet.

Status wording until §3+§5 complete: "t11 v7 diag EXIT:0,
cond2=1 in RESULT, depth 4, |Y|=4, N=4200/4210 — diag-labelled,
GRH-conditional, verifier ok=0 on stale rule (§3), no prod/PASS
claim." The `cond2=1 tag=q_computed` in the RESULT line does not
override the diag label (`drafts/t11_v7_diag_decision.md` §4).

## 2. Prod price

Standing formula (t6/t8/C13/t5 precedent):
`Np = ceil10(T + Lmax + margin)`, margin 15 (t8/C13/t5; t6 used 11).

```
Np = ceil10(52 + 3958 + 15) = ceil10(4025) = 4030
stability pair 4030/4040 (guard 10)
```

Robustness: margin 11 gives ceil10(4021)=4030 too — the price does
not depend on the margin judgement within precedent range.
Headroom check: at N=4030 the binding node sits at
`min_abs_prec = 4030 − 3958 = 72`, i.e. 20 bits above the trust
floor T=52 (margin 15 + 5 from ceil10); at 4040, 82. Loss budget
4030−52=3978 ≥ Lmax 3958. Cert residuals: diag min 259 at N=4200;
if residual abs_prec shifts 1:1 with N (loss N-independence),
prod min ≈ 259−170 = 89 ≥ T=52 — a prediction to check in the
prod export (§5 gate 4), not a measured fact.

Note what prod buys: N drops only 4200→4030 (−4%), so prod is not
a compute saving. Its value is purely claim hygiene — a fresh tree
at the priced minimal N with the full acceptance bundle
(§5), matching how t6/t8 prod claims were earned. If main/Jason
judge diag + fixed verifier sufficient evidence for the queue,
skipping prod is a legitimate decision; relabelling the diag as
prod is not (§4).

## 3. Verifier gate (blocking; fix before any prod slot)

Current state, `drafts/stoll_q_t11_diag_v7_verify.log`:

```
FAIL node 16..45: non-root node not doubling-verified (...)
RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1 claimed=1 excluded=0 consistent=0 ok=0
VERIFY_EXIT:1
```

All 30 failures are the same stale rule: `drafts/stoll_q_verifier.py`
still requires `doubling_verified=true`, which v7 correctly never
emits. This is not t11-specific — the t6 and t10 v7 regression
exports fail identically (nodes 16–45, ok=0), on trees whose Y/depth/
cond2 match their v6 prod exports exactly. No N change, rerun, or
driver flag fixes it; do not "fix" it driver-side by emitting
`doubling_verified=true` (false provenance, spec §4.6).

Gate, per `drafts/halving_verify_fix_spec.md` §5 (spec'd, not yet
landed in the verifier): accept a non-root node iff legacy
`doubling_verified is True` **or** (`half_verified/halfVerified is
True` and `half_verification == "stoll51-cert-v1"` and
`cert_residual_min_abs_prec >= trust_floor` when present); reject
both-absent and reject `doubling_verified=true` combined with a
no-double cert method (contradictory provenance); error text names
both routes. Acceptance of the patch itself requires, in one light
slot (no CAS):

1. Re-verify this diag export → expect
   `RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
   VERIFY_EXIT:0, saved to a **new** log (never overwrite the ok=0
   log; it is the record of the stale rule). Any other FAIL line =
   stop, the mismatch is not (only) the known one.
2. Controls: t6/t8 (and t10 if quoted) v7 regression exports flip
   ok=0→ok=1 the same way; a v6 export still passes via the legacy
   route; planted `half_verified=false` and planted contradictory
   provenance both still reject (spec §6 test 11).
3. Scope honesty in every quote: the verifier checks claim shape,
   not halving arithmetic; full cert witnesses are not exported, so
   halve acceptance remains driver-trust (in-driver residual check
   mod 2^T) until independent residual recomputation exists. A
   verifier ok=1 must not be quoted as independent cert checking.

Only after 1–2 land does a prod run have an acceptance bundle to
complete; launching prod before then pre-registers a failed gate.

## 4. Diag vs prod (status discipline)

- Diag (done): overshoot N=4200 chosen to *measure* the loss
  table; diag-labelled forever, no PASS/cond2 claim, even after
  the verifier fix — the fix upgrades its verification status,
  not its rung.
- Prod (priced, not authorised): fresh whole tree at N=4030/4040,
  same driver/Selmer shas, same disk/reps/branch, caps unchanged
  (outer 1800s, `--gp-timeout 600`, depth-cap 40, memory gate
  reqFree=300Mi PASS in START header, one heavy CAS at a time).
  Invocation = the diag invocation with only N, output, log, and
  START header changed (main confirms CLI parity against the
  driver as-is; this sheet invents no flags). Output
  `drafts/stoll_q_t11_export.json`, log
  `drafts/halving_t11_prod_v7_n4030_<yyyymmdd>.log`, neither may
  pre-exist; no `--force`, no `--allow-partition-union`, no
  tolerance/trust-floor widening, no resume from diag.
- Sha drift voids the price: driver or Selmer sha differing from
  §1 at launch ⇒ toy/calib rerun + reprice decision, not a silent
  prod on new code. (Verifier sha will differ — that is §3, and
  it does not touch the tree.)
- No escalation ladder: prod EXIT:4/124, constancy split,
  stable=0, or missing RESULT = record + diagnose + stop; any
  further rung is a fresh main/Jason machine-commitment decision,
  never an in-slot N bump. Cap expiry likewise never silently
  extended.

## 5. Prod acceptance gates (all required; no single leg suffices)

1. Preflight: `t=11 s=4 kerDim=4 kerSigmaDim=0 rankSigma=4
   sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=4030
   floor=52 reps=[4, 8, 12, 16, 20, 24, 28, 32]`,
   `trust_floor T=52`, loss_budget 3978. Mismatch = stop.
2. RESULT exactly `stoll_q t=11 s=4 cond2=1 tag=q_computed
   depth=4 |Y|=4 N=4030/4040 stable=1 constancy=mod4 calib=1
   GRH=1 isoUsed=0` and EXIT:0. Missing RESULT = failure
   regardless of EXIT. `GRH≠1` = provenance break, stop.
3. Reproduction: depth/|Y|/Y identical to diag export; NODE Lmax
   = 3958 and per-depth table 259/2153/3377/3919/3958 reproduced
   (loss N-independence; any change = precision story broken,
   stop, quote neither run as prod until reconciled). Append
   Lmax + per-depth maxima to prod log tail before quoting.
4. Export acceptance all true, `cond2_excluded_in_Y=[]`, 30
   non-root nodes cert-verified as in §1, min
   `cert_residual_min_abs_prec >= 52` (predicted ≈89, §2).
5. Q-verifier (post-§3 patch) same slot, saved log:
   `RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1
   claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0.

Claim wording, only after all five: "t11 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=4030/4040 stable=1, constancy=mod4,
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/
halving not true-Ann, isoUsed=0, halve acceptance driver-trust
(cert witnesses unexported)." Never "t11/Branch A/H2 closed":
GRH removal, Coleman true-Ann assembly, theory-bridge fields,
and Lean instantiation remain separate gates. Fold-in on landing
(main): STATUS/plan/OBLIGATIONS/README/agents.md + cond2 queue
Gate-T11 line, diag log/export kept as provenance.

## 6. Unknowns (none may be guessed)

1. Whether the §3 patch flips the diag export to ok=1 with no
   further FAIL lines (expected; unmeasured until run).
2. Prod wall-clock at N=4030 under the 1800s cap (diag tree
   completed within cap at 4200; prod is a fresh tree, not a
   replay).
3. Prod cert-residual minimum (predicted ≈89; gate is ≥52).
4. Whether main/Jason want the prod rung at all once diag +
   fixed verifier exist (§2) — a claim-hygiene decision, not
   priced by this sheet.

## Friction

- Friction: the diag "succeeded" and "failed" simultaneously —
  RESULT cond2=1 EXIT:0 vs verifier ok=0 — and both are true,
  because driver and verifier disagree on what half-verification
  is. Quoting either line alone misleads in opposite directions.
  Rule candidate: a driver acceptance-method change is not landed
  until the verifier accepts the new method and one export has
  flipped ok=0→ok=1 under it; until then every v7 RESULT quote
  must carry "verifier ok=0 on stale rule" in the same sentence.
- Friction: prod pricing was asked as if N were the open
  question, but N is the easy part (one substitution, margin-
  robust); the binding gate is a verifier patch spec'd in
  swarm27 and still unlanded while v7 trees accumulate ok=0
  logs (t6, t10, t11). Rule candidate: pricing sheets name the
  blocking non-N gate in the verdict paragraph, and the cond2
  queue tracks verifier-patch state as a row, not a footnote.
- Guessed: margin 15 (inherited judgement; price insensitive to
  it here, §2); cert-residual prod minimum ≈89 (1:1 N-shift
  assumption); prod wall-clock. Everything else measured from
  the diag log/export quoted in §1.
