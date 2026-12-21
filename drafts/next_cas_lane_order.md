# Next CAS lane order after C19 prod — t5 N=1400 diag → Coleman t8 p3 → t10 v3 export (swarm16 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no
heavy CAS run by author; nothing committed/pushed/submitted.
Executor: main agent only, one heavy CAS job at a time.
Sources: `drafts/status_2217.md` (01:49 PST update),
`drafts/halving_c19_diag_v6_n500_20261220.log` +
`halving_c19_prod_v6_n200_20261220.log`,
`drafts/t5_diag_reprice.md`, `drafts/t10_export_prep_audit.md`,
`drafts/branchA_t9t10_export_queue.md`,
`drafts/coleman_t8_p3_exec.md`, `drafts/coleman_t6_real_row_exec.md`.
H2 remains **open**; nothing here is a closure claim.

## 0. Gate: C19 prod must land first, and its outcome can preempt

State at drafting: C19 toy/calib PASS; **diag** N=500
`cond2=1 depth=1 |Y|=4 stable=1 constancy=mod8 GRH=1 isoUsed=1`,
EXIT:0, Lmax=93, elapsed 719.5s (diag label only, not prod).
Prod N=200 (cap 3600s, `--gp-timeout 900`, T=84, budget 116)
running, no RESULT/EXIT yet. Do not double-queue the slot;
do not quote diag N=500 as the prod row.

- **Prod PASS** (RESULT `cond2=1 … N=200/210 stable=1
  constancy=mod8 calib=1 GRH=1 isoUsed=1` + EXIT:0 + Q-verifier
  ok=1, sha256 pinned): proceed to §2 order as written.
  Quotable form, all labels in one sentence: "C19 prod cond2=1,
  N=200, GRH-conditional ambient, isoUsed=1, kerDim=6 /
  kerDimUpper=7, Q-verifier ok=1" — never bare, never at
  C13 isoUsed=0 strength, never unconditional.
- **Prod EXIT:4 / EXIT:124 / constancy split / verifier fail:**
  C19 diagnosis preempts §2. A guard refusal at N=200 after a
  clean diag Lmax=93 (budget 116) would contradict the diag
  measurement itself, so the next slot is a repricing/diagnosis
  decision from the prod log's hidden loss (extraction rule:
  `t5_diag_reprice.md` §4), not a silent N bump and not a new
  lane started on top of an unexplained contradiction.
  Cap expiry = record + diagnose; longer caps are Jason's
  machine-commitment decision.
- Memory gate before **every** slot below: the C19 prod log
  header shows MemAvailable ≈450 MB under load. Confirm
  `free -h` sane and no other heavy GP/Sage/Lean job live
  before each launch; never launch into swap.

## 1. Pricing comparison (why this order)

| lane | cap (outer / inner) | expected cost | label strength | what one slot buys | readiness |
|---|---|---|---|---|---|
| **t5 diag N=1400** | 900s / `--gp-timeout 300` | seconds–minutes (three failed rungs each ran in seconds; t6 N=600 diag ≈47s; t8 N=1400 diag ≈5min at g=7) | **unconditional** curve (v3 certify=1, s=2=kerDim, verifier PASS); diag label until prod | measures whole-tree Lmax in one rung → prices prod by formula; or falsifies t6-shape forecast | fully priced, exact command in `t5_diag_reprice.md` §4; output absent |
| **Coleman t8 p3** | 1800s (prec 10 / guard 15 / internal-guard 8) + 60s self-tests + 60s validator | unknown, cap is ceiling not estimate | **unconditional** ambient (kerDim 3/5, bnfcertify=1); Stage-1 only | first real named Coleman row on any Branch A curve — a named estimate move in status_2217; independent of halving lane | exporter `coleman_t8_export_fix.py` exists; exact sheet `coleman_t8_p3_exec.md`; output absent. (t6 p5 is **not** ready: exporter unwritten — light swarm work, §3) |
| **t10 v3 Selmer export** | 1800s + verifier (light) | unknown; landed t10 run has no elapsed on record | **GRH-conditional** (certifyMode=0/result=0; certify log has no result; t9–t12 certify EXIT:124 @900s) | schema-v2 full-basis JSON (s=2=kerDim) — prerequisite only; cond2 still needs a separately priced halving diag+prod after it | audit GO exactly as queued (`t10_export_prep_audit.md`), 3 pre-registered notes; `.gp`/`.json` absent |

Ordering logic: cheapest + unconditional + fully priced first
(t5); then the one-slot unconditional result on the independent
route (Coleman t8); then the GRH-conditional prerequisite whose
payoff is two further slots away (t10 export → halving diag →
halving prod). Reversing Coleman/t10 would spend the slot on a
GRH-labelled input file while a ready unconditional row export
waits; reversing t5/Coleman would risk the 1800s ceiling before
a near-free measurement that also decides whether a t5 prod
slot should jump the queue (§2, slot 1b).

## 2. The order

### Slot 1 — t5 diagnostic N=1400 (cap 900s)

Exact command, pins, and gates: `t5_diag_reprice.md` §4,
verbatim. Summary of the non-negotiables: preflight
`t=5 s=2 kerDim=2 kerSigmaDim=0 rankSigma=2
sigmaD0_nonzero=1 … N=1400 floor=28` or stop before tree;
output `stoll_q_t5_diag_v6_n1400_export.json` absent beforehand,
no `--force`, no `--allow-partition-union`; disk pin
`y≡0 mod 4`, reps 4,8,12,16,20,24,28,32, scope is the
closed-small slice only. Pricing basis on the record:
hidden loss ≥616 (rep32 d1) + 2×216 remaining-depth increments
+ T=28 + ~300 headroom ⇒ N=1400, budget 1372. Toy/calib do not
rerun unless driver/Selmer sha differs from the reprice pins —
if either differs, stop: the sheet is repriced.

- **PASS** (RESULT `cond2=1 … N=1400/1410 stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0` + EXIT:0):
  label **diag** in every quote, never prod. Record
  Lmax = max NODE loss over both stability trees.
  **Slot 1b then jumps ahead of Coleman/t10:** t5 prod at
  `Nprod = ceil10(Lmax + 28 + 15)` (forecast ~900–1100;
  formula, not forecast, is queued), cap 900s /
  `--gp-timeout 300`, fresh tree, export
  `drafts/stoll_q_t5_export.json` (absent at drafting; refuse
  overwrite), Q-verifier in the same slot. Rationale: a priced
  unconditional cond2 row one cheap slot away outranks both
  remaining lanes. Quotable form on prod PASS + verifier ok=1,
  all labels one sentence: "t5 prod cond2=1, N=<Nprod>,
  unconditional ambient (v3 certify=1), isoUsed=0, Q-verifier
  ok=1, second kernel vector still UNIDENTIFIED; cond2 alone
  closes nothing." Quote `GRH=unknown` exactly as the driver
  prints it; unconditionality comes from the v3 certify, not
  the RESULT tag.
- **EXIT:4:** extract hidden loss per reprice §4 (max of
  embedded deg_w=4 `loss_from_N=`, `1400 − abs_prec` for
  negative-abs_prec leading coeff; never NODE max alone, never
  a deg_w<4 rejected-candidate loss). Record failing rep/depth,
  stop, reprice — no automatic rerun, no +60 ladder. A second
  EXIT:4 at N=1400 falsifies the depth-4 forecast; that is a
  finding to report, and Coleman (slot 2) proceeds while t5
  repricing is swarm work.
- **EXIT:124 / missing RESULT / constancy split:** record +
  diagnose; never export truncated Y, never widen tolerance or
  trust floor. Coleman proceeds; t5 does not retry on inertia.

### Slot 2 — Coleman t8 p3 real row (cap 1800s)

Exact commands/gates: `coleman_t8_p3_exec.md`, verbatim.
Non-negotiables: exporter `coleman_t8_export_fix.py` only
(not `sage_coleman_general_script.py`, not Branch B JSON
shape); precisions explicit `--prec 10 --guard-prec 15
--internal-guard 8`; output
`drafts/coleman_t8_p3_logD0_export_v2.json` absent beforehand,
no `--force`; sage-env python pinned; self-tests (60s each)
EXIT:0 before the Sage run or it becomes a code-fix slot.
Decide the stale `selmer.log_pointer` line **before** launch
(patch to `pari_20261220_t8_selmer_v3.log` in the launch turn,
or record the correction in the run-log header — never
hand-edit the exported JSON). Gate is α₀-unit / corrected c_e
Newton polygon, **never j0**. Schema string must read
`coleman_d0/v2` by eye/grep; validator PASS alone does not
prove it.

- **PASS:** quotable form: "t8 Stage-1 D0 row, α₀-unit gate
  PASS on known-pair disks, unconditional Selmer ambient
  (kerDim 3/5), prec 10/guard 15 stable" — Stage-1,
  necessary-not-sufficient; never "t8 closed", never true-Ann
  until membership + Lean EXIT:0. Record `elapsed` to price
  later Coleman exports (t6 p5, t12, …).
- **Gate fail / all-rows-zero with guards green:** definitive
  for this prime/row shape — record verbatim, route per exec
  sheet; do not switch prime or widen disks in-slot.
- **EXIT:124:** record + diagnose; extension is Jason's
  decision. t10 (slot 3) proceeds; Coleman retry needs a
  repriced sheet stating what changed.

### Slot 3 — t10 v3 Selmer export + verifier (cap 1800s)

Exact commands/gates: `branchA_t9t10_export_queue.md` §1–§2
as audited GO in `t10_export_prep_audit.md` (read its §4
pre-registered notes into the run record: verifier warnings
= **3** — GRH-CONDITIONAL, quadpair/divpoly exporter-asserted,
fieldDisc-cofactor — not 2; generated header run-line
prescribes stale 900s + landed log name and must not be
followed or edited; stale-constant grep judged by context).
Generation (light, §3) may precede the slot; the PARI run may
not overlap another heavy job. Non-negotiables: certify mode 0
(no `--certify-*` flags, no in-script certify), verify
**without `--canonical`**, with `--require-no-omitted`;
refuse-to-overwrite on `t10_selmer_fast_v3.{gp,json}` and the
new log names; halt before any t9 slot on failure.

- **PASS:** expected `rank=37 kerDim=2 threshold=7 slack=5
  kerDimUpper=2 gate=PASS_threshold sigma 21/21 cond1=1
  certifyMode=0 certifyResult=0 isoUsed=0 depUsed=0
  clgp=[1, [], []]`, `omittedModelBadPrimes=[]`,
  `bnfsunit … S-classgroup=[1, [], []]` present, verifier PASS
  with exactly the 3 pre-registered warnings. Quotable form,
  GRH in the same sentence every time: "t10 v3 full-basis
  export, s=2=kerDim, cond1=1, verifier PASS,
  **GRH-conditional** (certifyMode=0/result=0)" — verifier PASS
  never upgrades the label; no `GRH=1` token exists in v2
  output, do not expect or invent one.
- **What slot 3 does not queue:** t10 halving is **not**
  auto-queued by an export PASS. Its diag N must be priced
  from t10's own anchors (genus interpolation is void — t5
  g=4 loses more than t6 g=5 at every node), as its own
  pre-registered sheet; likewise t9 export (queue §3) is a
  separate slot decision after t10 lands, not a bundle.
- **FAIL** (RESULT/JSON mismatch vs landed values, nonempty
  omitted, missing/nontrivial bnfsunit, verifier errors, any
  CERTIFIED in output flags): stop, diagnose, no t9 slot, no
  certify rerun, no cap extension.

## 3. Light work that may run in parallel (swarm, no CAS slot)

- t10/t9 exporter generation + §1 pre-run audits (Python only;
  refuse-to-overwrite re-check at generation time).
- Coleman t6 p5 exporter `coleman_t6_export.py` writing +
  self-test per `coleman_t6_real_row_exec.md` §1 (validator-
  native v1 c0 shape + additive v2 metadata, schema collision
  decided there — do not patch the validator mid-slot). Its
  CAS slot (probe 300s + production 1800s) is queued only
  after slot 2 lands and prices the lane; endpoint P* call is
  expected, not yet observed.
- t5 prod sheet pre-drafting with `Nprod` left as the formula
  (fill from measured Lmax only), so slot 1b can launch on
  integration without a drafting gap.
- Docs fold-in for C19 diag/prod + whichever slot lands
  (STATUS/plan/OBLIGATIONS/agents.md, same turn as the result,
  main agent). Status_2217 already flags fold-in owed.

## 4. Standing rules for all three slots

One heavy CAS at a time, main agent only; Lean checks
serialized main only and never concurrent with a CAS slot;
pre-flight `free -h` + output-absent + sha256 pins in every
log header; `timeout` cap + RESULT/EXIT recorded verbatim;
verifier inside the slot before any PASS wording; diag/prod,
GRH, isoUsed, and Stage-1 labels travel with every quote in
the same sentence; cap expiry = record + diagnose, never
silently extend (longer = Jason decision); nothing
committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: the three candidate lanes live in three sheets of
  different vintages, and the Coleman sheet of record
  (`coleman_trueann_next.md`) still says "no t6/t8 cond2 PASS
  exists / halving STOPPED" — true when written, superseded
  since. Ordering from it alone would misprice Coleman as
  blocked behind halving diagnosis. Rule: lane-order sheets
  cite the status sheet's date in §0 and re-verify each lane's
  readiness (exporter exists? output absent? audit GO?) on
  disk, not from the lane's own exec sheet.
- Guessed: Coleman t8 and t10 wall times (caps are ceilings;
  no elapsed on record for either shape) and the t5 prod
  Nprod forecast (~900–1100). The order is built to survive
  both guesses being wrong: t5 first because it is cheap under
  any outcome, Coleman before t10 on label strength and
  one-slot payoff, not on expected minutes.
- Rule: when a cheap diagnostic prices an unconditional prod
  row by formula, pre-register the prod slot as "jumps the
  queue on diag PASS" in the same sheet that orders the diag —
  otherwise the priced row waits behind lanes ordered before
  its price was known, and the diag's information value decays.
