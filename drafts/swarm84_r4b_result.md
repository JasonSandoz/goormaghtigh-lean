# swarm84 1/10 — R4b run 50850919084 result: EXIT:124 expiry, rate 2.97× baseline

Scope: ONLY this file. NO Lean/git/heavy/dispatch by author; light
`gh` only (run view, `--log-failed`, artifact download to /tmp).
Sources: `gh run view 50850919084` + artifact `heavy-slot-log/slot.log`
(76,404 B, 2,393 lines, sha256
`be18dcd2f9d0af87b387891a158c707885aab80ee8bf546e0ec881d5ccd89da5`,
author-parsed in /tmp, NOT banked into repo — main banks it as
`drafts/pari_20261221_t9_certify_diag_gha.log` per fold card step 5)
+ pre-registration in `drafts/apply_r4b_fold_card.md`,
`drafts/swarm80_r4b_card_fix.md` §e, `drafts/swarm82_r4b_state.md`.

## Verdict (pre-registered branch B)

**EXIT:124 cap600 expiry — yes, exactly the 124 branch. No RESULT
line. t9 stays GRH-conditional; no label moves.** But the pricing
evidence is materially different from baseline: passing-p reached
**77.87% of bound in 600s vs 26.22% on 2026-12-19 (2.97×)**, so the
Phase-1 linear floor drops from ~2,289s to **~771s** — a longer cap
is now priced as plausible for Phase 1, not killed. Any such cap
(R4d) remains a Jason decision; this run authorises nothing.

## Run identity / EXIT / RESULT (verbatim bundle)

- Run 50850919084, workflow `heavy-slot`, `workflow_dispatch`,
  status `completed`, conclusion `failure` (the failure IS the
  expiry: step "Run slot" `##[error]Process completed with exit
  code 124`; all other steps success, Lean install skipped).
- Created 2026-12-21T16:51:45Z, job 156947422439, "Run slot"
  16:52:17Z→17:02:17Z, headSha
  `cabb6b7ec360a5edcad04c4a0f61c72a7b12637a`, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- slot.log header: `kind: gp`, `target: drafts/certify_one.gp`,
  `env: T=9`, `env: MODE=diag`, runner Mem 15Gi total / 13Gi
  available. Inner command `timeout 600 gp -q drafts/certify_one.gp`
  (cap600 frozen, as dispatched).
- Stage lines, all present, no ABORT:
  `START certify t=9 mode=diag gp=[2, 17, 3]` (apt GP **2.17.3**,
  not local Sage-env 2.17.4 — quote 2.17.3 for this run);
  `stage bnfinit_done bnfinit_ms=130 clgp=2 fu=8`;
  `stage asserts_pass exp_clgp=2 exp_fu=8 elapsed_ms=130`;
  `stage certify_start mode=diag elapsed_ms=130`;
  `PHASE 1 [CLASS GROUP]: are all primes good ?`
- **RESULT: absent** (grep: no `RESULT` line anywhere in slot.log).
  Under branch B that is the expected expiry shape, not branch C
  failure (C requires EXIT:0 + missing RESULT). No `cert=` value
  exists; do not quote cert=0 — cert is unmeasured, run killed
  mid-Phase-1.
- Tail: `elapsed_seconds: 600`, `EXIT:124` (exactly one EXIT line),
  `/usr/bin/time -v`: User 599.92s, System 0.04s, 99% CPU,
  **Maximum resident set size 25,832 kB (~25 MiB)**.
- Script pin gap: slot.log records no script sha256. Local
  `drafts/certify_one.gp` sha256 author-recomputed =
  `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
  (matches card pin), but author did not verify the file at GHA
  head `cabb6b7…` (no-git scope) — main confirms on fold if the
  pin claim is quoted.

## Passing-p rate vs baseline (same denominator, pre-registered form)

Rate := last `passing p` value / 47,685,028 (bound), per fold card
step 4. Note the numerator is a prime value, not a count; line
count quoted alongside.

| run | last passing p | rate | passing lines | Phase-1 linear floor 600/rate |
|---|---|---|---|---|
| 2026-12-19 local diag (baseline, `pari_20261219_t9_diag.log` sha `82e6bf41…f7d23d`, EXIT:124 @600) | 12,502,027 | 26.22% | 818 | ~2,289s |
| **50850919084 GHA diag (this run, EXIT:124 @600)** | **37,131,307** | **77.87%** | **2,267** | **~771s** |

- Author-recomputed: 37,131,307/47,685,028 = 77.8679%;
  12,502,027/47,685,028 = 26.2179%; ratio **2.970×** (+51.65 pp);
  remaining Phase-1 bound 10,553,721 (22.13%), i.e. ~171s more at
  this run's linear rate to finish Phase 1 alone.
- Reading vs the card's pre-registered fork ("again ~12.5M ⇒
  ~2,290s floor pricing/killing a longer blind run; materially
  different rate ⇒ memory contention was the story"): rate IS
  materially different. What differed: venue (GHA runner, 13Gi
  available, balloon=0 vs balloon-held local VM), GP 2.17.3 apt vs
  2.17.4 Sage-env, CPU unknown. Peak RSS ~25 MiB in this run says
  the computation itself is not memory-hungry at this stage, so
  "contention" should be quoted as CPU/venue contention, not RSS
  pressure, unless main has contrary evidence. Do not attribute
  the 2.97× to any single factor — venue, GP build, and CPU all
  changed at once.
- Linear floor caveats (pricing floor, not prediction): passing-p
  spacing/cost need not be uniform to the bound, and Phase 1 is
  not the whole `bnfcertify` — post-Phase-1 work (units etc.) is
  unmeasured for t9 at any cap. ~771s prices Phase 1 only; a cap
  ask must carry headroom above it for the unmeasured tail, and
  the fold card's branch-B rule stands: extrapolation prices R4d,
  never authorises it, no same-turn escalation.

## Cert reading (pre-registered, swarm80 §e form)

- `diag` = full `bnfcertify(bnf)` + debug (`certify_one.gp:6`);
  had it returned `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8`
  + EXIT:0 with verifier bundle, main would fold t9 δ=0 (class +
  units) same turn, t9 quoted GRH-labelled until that fold lands,
  cond1 defect untouched either way. **That branch did not occur.**
- Occurred: branch B expiry. Recorded timeout; t9 stays
  GRH-conditional; rate/RSS above are the artefact; R4d was held
  until R4b reports — it has now reported, so the R4d cap decision
  is Jason's with these numbers attached (Phase-1 floor ~771s on
  GHA venue vs ~2,289s local-baseline pricing; tail unmeasured).
  R4c/e remain unauthorised; cap600 was not extended in-slot.
- Superseded wording warning: `apply_r4b_fold_card.md` branch A
  ("δ_class half paid") and the un-fixed launch card still carry
  the pre-§e reading; quote §e (δ=0 on cert=1, label moves only on
  main's fold), not branch A's wording, in any STATUS fold.

## Labels travelling with every number above

t9: GRH-conditional, kerDim=4, threshold 6, slack B=2 (tightest
with t12), s=4=kerDim, cond1=0 / kerSigmaDim=1 (paircheck PASS run
50848701579; defect genuine, enlarged-Γ repair owed regardless,
untouched by this slot), isoUsed=0, depUsed=0, δ_unit=0,
δ_class≤2 owed, certify status: none (full+quotient EXIT:124 @900s
prior; diag EXIT:124 @600s prior and now again on GHA). Diagnostic
only: pays no field, closes neither t9 nor Branch A leaf
R1.H2.R1.H1 nor H2, moves no % estimate by itself. Nothing
committed/pushed/submitted by author.

## Main fold checklist (from fold card, updated with actuals)

1. Bank slot.log as `drafts/pari_20261221_t9_certify_diag_gha.log`
   (sha256 `be18dcd2…89da5` above; artifact also carries ~200 copied
   `drafts/*.log` — bank slot.log only, do not re-bank the copies).
2. Fold STATUS → plan → README → OBLIGATIONS (t9 δ_class row) →
   status sheet, labels whole, branch B + 77.87%/2.97×/~771s floor.
3. Put R4d cap ask to Jason priced as above; no dispatch before.
4. Local R4b card: now fallback-only/void for this slot (GHA ran
   it); swarm80 a–e fixes still unapplied on-card — record
   "fallback-only, unapplied" so no swarm re-audits a sixth time,
   and do not launch the local duplicate.

FOLD: R4b run 50850919084 completed/failure = pre-registered branch B EXIT:124 cap600 expiry (elapsed 600s, no RESULT, cert unmeasured, asserts clgp=2/fu=8 pass, GP 2.17.3, head cabb6b7, peak RSS 25,832 kB); passing p 37,131,307/47,685,028 = 77.87% (2,267 lines) vs 2026-12-19 baseline 12,502,027 = 26.22% — 2.97×, Phase-1 linear floor ~771s vs ~2,289s, so venue/CPU contention was the story and a longer GHA cap is priced plausible for Phase 1 (tail unmeasured); t9 stays GRH-conditional (kerDim=4/threshold 6/slack B=2, s=4=kerDim, cond1=0/kerSigmaDim=1, δ_class≤2 owed), R4d cap now Jason's decision, nothing authorised by this run.

## Friction footer

- Trouble: acceptance needed the artifact, not the step log —
  `--log-failed` shows only `tail -50` of slot.log, and the
  artifact bundles slot.log with ~200 copied `drafts/*.log` files
  (workflow `cp drafts/*.log slot-out/`), so a careless download
  looks like 200 new logs and the real bundle (START/stage/RESULT
  greps, passing count) is one file among them. Slot.log also
  omits the script sha256 the local card would have logged, so
  the pin is unverifiable from the artefact alone.
- Rule: heavy-slot workflow uploads ONLY slot.log (+ named
  exports), never `drafts/*.log` copies; slot header echoes
  `script_sha256` and tool version before the run (GP version was
  recoverable here only from the script's own START line). Fold
  sheets state "bank slot.log only" with its sha256, as above.
- Expected effect: acceptance bundle is one file, pin/version
  provenance travels with it, no phantom-log re-banking.
- Guessed: nothing in EXIT/RESULT/rate/RSS (author-parsed from
  artifact + `gh` JSON); cause of the 2.97× explicitly not
  attributed (venue/GP/CPU confounded); script-at-head pin
  unverified (no-git scope), flagged above.
