# Docs fold-in EXEC — ready-to-apply patches, freeze 2026-12-19 23:52 PST

Swarm9 10/10. This file is the only edit. No Lean, no git, no heavy
CAS, nothing committed/pushed/submitted. Applier: main agent, one md
pass, bottom-up per file (or by quoted anchor; anchors govern over
line numbers). Supersedes `drafts/docs_foldin_plan.md` wherever §0
below says the plan is stale; otherwise that plan's claim discipline
and hunk structure are carried forward into the paste blocks here.

## 0. Freeze point and what changed since the plan (plan = stale there)

- **Freeze:** `drafts/status_2217.md` title state **2026-12-19
  23:52 PST** + the two logs named below. Live docs still at
  ~13:05 PST: STATUS 433 lines, plan 163, README 202, OBLIGATIONS
  194 (verified at exec time; line numbers below are that state).
- **Plan §0/§1/§2.1/§2.3/§2.4/§2.5/§3/§4/§5-P3 are STALE** on three
  points; do not apply the plan's paste blocks verbatim:
  1. **t4/t5 are now unconditional** (plan: "not verifier-backed").
     Schema-v2, `-1` sentinel dropped: t4
     `modelBadPrimes=[2, 23, 282809]`, t5
     `modelBadPrimes=[2, 16739804569]`, both
     `omittedModelBadPrimes=[]`; RESULT + certifyMode=2/
     certifyResult=1 + verifier `PASS (0 errors, 1 warnings)`,
     `VERIFY_EXIT:0` (`drafts/pari_20261219_t{4,5}_selmer_v2.log`,
     `drafts/t{4,5}_v2_verify.log`). The 1 warning each is the
     standing quadpair square-in-extension audit note — recorded,
     not a PASS blocker. t5 second kernel vector still
     UNIDENTIFIED (never label d3). Small-t remaining: t3 only.
  2. **Cond2 Lean bridge v3 EXIT:0** (plan §0 trap: only EXIT:1
     existed; plan §1 forbade any cond2-Lean-checked wording).
     `drafts/check_20261219_cond2_bridge_v3.log`:
     `drafts/h2_stoll_cond2_bridge.lean`, `elapsed_seconds: 1`,
     `EXIT:0`, head `14cc796`, Lean 4.34.1/Mathlib `d13f23b7`.
     v1 (`check_20261219_cond2_bridge.log`, EXIT:1) and v2
     (`..._v2.log`, EXIT:1) are superseded failures: one root
     cause, `OfNat ℕ 0` absent Prelude-only/no-imports breaking
     `allCoeffs`, every `decide` touching it stuck. Fix in file:
     `Nat.zero`/`Nat.succ` constructor patterns + `decide +kernel`,
     statements unchanged, no imports, no `native_decide`.
     **Allowed wording:** "standalone C7/C13 cond1+cond2 finite
     layer Lean-checked EXIT:0, 1s (`cond2_c7_im_eq_pi2Gamma`,
     `cond2_c13`, shape/cond1/ker/σ(D0)/enumeration theorems),
     pending audit". **Forbidden:** "cond2 wired into `curve_B`",
     "C7/C13 closed", "axioms clean" (v3 log has no `#print
     axioms` lines — do not borrow the bridge-wiring log's), and
     dropping the audit caveat: the file header's PENDING GATES
     (independent `stoll_q_verifier.py` PASS on landed exports on
     record; C13 Selmer verifier adjudication — status sheet says
     PASS post f-truncation fix, header predates that, reconcile
     in audit) plus S1a/S1c identification, S1b at C13, and C13
     GRH=1 all remain outside the checked file. C7 Y set is
     validation-only and deliberately not transcribed.
  3. **C19 exporter died and was relaunched** (plan: "exporter
     owed / no JSON yet", queue item 1 = t4 fix). First run
     `drafts/pari_20261219_c19_selmer_export.log`: START
     2026-12-20T07:31:27Z (23:31 PST), cap1800, schemaVersion=2,
     progressed through `iso-completed v=2 to 18, isoUsed=1` /
     `place v=2 span=18/18`, then **ended with no RESULT and no
     EXIT, no gp process, no `drafts/c19_selmer_export.json`** —
     a dead run, not a pass, not an expiry (no EXIT:124 either).
     Relaunched: `drafts/pari_20261219_c19_selmer_export2.log`,
     START 2026-12-20T07:52:21Z (23:52 PST), cap1800; at freeze
     only `disc ok` / `index=262144` in log. **Allowed:** "C19
     exporter relaunched, running, no RESULT/JSON yet; occupies
     the one heavy-CAS slot". **Forbidden:** quoting the dead
     run's `isoUsed=1`/span lines as landed evidence (relaunch
     must re-establish them in its RESULT + verifier PASS), any
     C19 cond2 wording, launching a second heavy CAS.
- **Estimate:** ~73% unconditional / ~43% LTS-submittable
  (judgement, swarm8 reassessment in status_2217; plan's ~72%/~42%
  is stale). No new estimate at 23:52: cond2-v3 EXIT:0 and the
  C19 death/relaunch roughly offset pending audit/landing; do
  not invent a percentage for them.
- Everything else in plan §1 stands: H2/Branch A/Branch B OPEN, no
  LTS submission; C13 cond2 PASS N=170 GRH=1 (N=130 EXIT:4 was the
  trust floor working); C7 cond2 vacuous, N=90/100 validation
  only GRH=0; all Selmer matrices computed σ full rank cond1=1
  kerDim ≤ threshold; Coleman validators self-test PASS, **no
  real Coleman row yet**; GateCert3 finite EXIT:0, shape/vanishes
  remain; EXIT:124 = expiry, caps not silently extended; head
  `14cc796`, post-head work uncommitted, nothing
  committed/pushed/submitted without Jason approval (that commit's
  approval was for that commit).
- **Post-freeze trap, renewed:** anything in drafts/ newer than
  23:52 PST (C19 relaunch RESULT, cond2 audit verdict, swarm9
  outputs) is a separate dated delta, never silently merged into
  this fold-in. If the C19 relaunch lands before applying, either
  re-freeze or apply as-is + one dated delta line with its log.

## 1. Stale-line inventory (live surfaces; dated history exempt)

STATUS.md — REPLACE: L13–23 State (45%/28%, "neither tested on a
real curve yet"), L24 Head `1c3418e`, L27–46 Last verified checks,
L47–57 Open obligations ("none run on a real curve"), L58–70 Next
action (bnfcertify-C13-running queue; "leave all current work
UNCOMMITTED until the two walls are finished" L66). KEEP verbatim:
L1–12, L25–26 pins, L71–76 (append §2.6 sentence), L78–433 dated
updates (history; L91/L142 `1c3418e`, L414 "No matrix…", L430
"both walls" are history, superseded by new top + §2.7 section
saying so — do not edit them).

plan.md — REPLACE: L3–4 head/status, L24–30 pronic item tail,
L45–53 bridge-wiring item, L61–76 landscape (L64 "closed modulo
assembly wiring", L75 45%/28%), L78–135 order of attack wholesale
(L94 "No matrix on a real curve yet; s=1 not computed", L134 "both
walls"), L137–147/L149–155 additions. KEEP: L9–23 [x] items,
L32/L61 provenance headings' `1c3418e`, L157–163 overnight history.

README.md — REPLACE: L99–102 head, L123–129 ("no Coleman or Selmer
data instantiated yet", "C7 Selmer export attempted, failed",
"No matrix yet" L129), L130–133 t20/21 ("closed modulo assembly
wiring" as sole caveat), L139–146 open remainder ("Uncommitted
until both walls finished" L145–146, "zero-slack Selmer ker main
risk"), L166–168 landscape sentence; QUALIFY L116–118 t22 (keep
"not yet wired into bridge dispatch"); ADD layout + conventions
lines (§4). KEEP L148 heading provenance.

OBLIGATIONS.md — ANNOTATE, close nothing: header after L13; rows
13, 16, 19, 20, 24, 38, 48, 50, 52; L178 completeness qualifier;
L180–194 headline critical-path bullet; APPEND §11 annex (§5).
KEEP extraction provenance L8 `1c3418e` verbatim.

## 2. STATUS.md patches (apply bottom-up: 2.7 → 2.1)

### 2.1 REPLACE L13–23 — anchor `- **State:** OPEN. Spectral tail unconditional (hg proved);` … `on a real curve yet.`

```markdown
- **State:** OPEN (2026-12-19 23:52 PST; folded in from
  `drafts/status_2217.md`, which supersedes all earlier sheets and
  the dated updates below). Spectral tail unconditional (hg proved);
  bridge wiring Lean-checked as assembled (below). All Selmer
  matrices computed: σ full rank, cond1=1, kerDim at/under threshold
  on every curve (Branch B C7=1, C13=2, C19=6; Branch A t6=3, t8=3,
  t9=4, t10=2, t11=4, t12=7, t14=6, t15=5, t16=3, t17=5, t18=11;
  t19 reuses C19). Unconditional curves exactly t4 (ker1), t5 (ker2),
  C7 (ker1), t6 (ker3), t8 (ker3) — bnfcertify=1 each, t4/t5 also
  schema-v2 verifier-PASS; C13/C19/t9–t18 GRH-conditional. First
  real cond2 row landed: C13 PASS at N=170, verifier ok, GRH=1;
  C7 cond2 vacuous; standalone C7/C13 cond1+cond2 finite layer
  Lean-checked EXIT:0 pending audit (below), not wired into
  curve_B. C19 Selmer exporter died without RESULT/JSON and was
  relaunched 23:52 PST, running, no RESULT yet. No real Coleman
  row yet; small-t t3 open; curve_A/curve_B theory fields, cond2
  rollout, GRH removal and LTS packaging remain. BHV hypothesis as
  quantified is FALSE (Q=0); pronic BHV Q≠0 repair ready, not
  applied. No Left-to-Solve submission. Estimate 2026-12-19
  (judgement, not measured): ~73% unconditional / ~43%
  LTS-submittable. Caps: cond2 audit + rollout scaling past t=13
  unpriced, C19 exporter/verifier + isoUsed=1, no Coleman row,
  GRH removal untouched, LTS theory fields B1/B2/C1/C2.
```

### 2.2 REPLACE L24 — anchor `- **Head:** \`1c3418e\` on origin, plus uncommitted work listed below.`

```markdown
- **Head:** `14cc796` (committed+pushed 2026-12-19 21:51 PST on
  Jason's instruction for that commit), plus uncommitted post-head
  work (`h2_spectral_bridge_full.lean` modified vs head; drafts/).
  Nothing further committed/pushed/submitted without Jason approval.
```

Keep L25–26 pins verbatim.

### 2.3 REPLACE L27–46 — anchor `- **Last verified checks (in-repo logs):**` … `to be rewritten.`

```markdown
- **Last verified checks (in-repo logs):**
  Bridge wiring `h2_spectral_bridge_full.lean` EXIT:0, 84s,
  axioms clean (`drafts/check_20261219_bridge_wiring.log`; olean
  sha256 pins `drafts/check_20261219_bridge_wiring_oleans.log`):
  t≤21 and t=20 (y<1.8×10^6) / t=21 (y<12800) height-bound wiring
  checked as assembled; only unused-`ring` linter warnings
  (:3124, :3209). Does not close H2 (theory fields below).
  `h2_spectral_hg_full.lean` EXIT:0 (`h2_spectral_hg_check.log`):
  `hg_proved`, `t_le_22_unconditional`, `t_le_21_unconditional`,
  standard axioms; tail unconditional on 4∣y, y>2000,
  y%12∈{0,8}, t≥6; t=22 eliminated (finite certs EXIT:0).
  t20/t21 finite certificate EXIT:0, 101s. GateCert3 finite part
  EXIT:0 (`drafts/check_20261219_gatecert3_v3.log`); shape/vanishes
  theory remains. Selmer RESULT lines in
  `drafts/pari_20261219_*_selmer_fast*.log` (all σ full rank,
  cond1=1); C13 finite data verifier-PASS post f-truncation fix,
  still GRH-conditional, omitted prime [269] justification owed.
  t4/t5 schema-v2 verifier-PASS, VERIFY_EXIT:0, certify mode=2
  result=1 (`drafts/t{4,5}_v2_verify.log`) — both unconditional;
  one quadpair square-in-extension audit warning each, recorded.
  Cond2: C13 PASS N=170/180, Q-verifier ok, GRH=1
  (`drafts/stoll_q_c13_20261219_n170.log`,
  `drafts/stoll_q_c13_export.json`); N=130 EXIT:4 trust-floor
  refusal was the guard working. C7 cond2 vacuous; N=90/100
  validation PASS, GRH=0 (pipeline pricing only). Standalone
  cond2 finite layer `drafts/h2_stoll_cond2_bridge.lean`
  EXIT:0, 1s (`drafts/check_20261219_cond2_bridge_v3.log`;
  v1/v2 EXIT:1 superseded, Prelude-only OfNat root cause):
  shape/cond1/ker/cond2_c7_im_eq_pi2Gamma/cond2_c13 checked by
  decide +kernel, no imports; pending audit, not wired into
  curve_B, S1a/S1c/S1b + C13 GRH remain. Fast GP Hilbert helper
  calibrated at C13: EXIT:0, 38.1s. Coleman validators self-test
  PASS (t8 p3, t6 p5); no real Coleman row exported.
  C19 exporter first run ended no RESULT/EXIT, no JSON
  (`drafts/pari_20261219_c19_selmer_export.log`); relaunched
  cap1800 23:52 PST (`drafts/pari_20261219_c19_selmer_export2.log`),
  running, no RESULT yet — dead-run progress lines are not
  evidence. Certify expiries (EXIT:124, no RESULT = expiry, not
  success): C13 full+quotient @3600s; t9–t12 full, t9
  quotient+diag @900s. Caps are not silently extended.
```

(Dropped deliberately, as in plan: 75-file check-queue
reported-not-verified claim; keep only if labelled reported.)

### 2.4 REPLACE L47–57 — anchor `- **Open obligations:** see \`OBLIGATIONS.md\` (86 rows extracted` … `do not cite BHV as discharging pronic.`

```markdown
- **Open obligations:** see `OBLIGATIONS.md` (86 extracted rows +
  post-23:52 evidence annex; rows 87–160 still drafted, unmerged —
  see annex numbering note). Critical path: C19 exporter relaunch
  landing + verifier PASS (isoUsed=1 re-established in-log), then
  cond2 rollout (C19 pre-registered N=230/240; Branch A t6/t8
  unconditional, t9–t18 as GRH allows; [269] justification owed)
  + cond2 finite-layer audit/wiring; real Coleman row (t6 p5 /
  t8 p3); small-t t3; GateCert3 shape/vanishes + pronic BHV
  repair apply/check + assembly wiring (curve_A t≤19, t20/21
  dispatch); GRH removal t9–t18/C13/C19 via δ≤slack through
  `drafts/certify_one.gp` only; LTS packaging (theory fields
  B1/B2/C1/C2; R3 keep H1–H4). Stage-1 Branch B gate rows are
  necessary-not-sufficient; P₀ gate is α₀-unit / c_e Newton
  polygon (j0 criterion insufficient). Iso rows C19 (1), t16 (2),
  t17 (2) are not critical-path (kerDimUpper well under
  thresholds).
```

### 2.5 REPLACE L58–70 — anchor `- **Next action:** serial CAS queue` … `Mumford sieve is the generator route.`

```markdown
- **Next action:** 1 C19 exporter relaunch (cap1800, one heavy
  CAS slot occupied — launch no other heavy CAS) → on RESULT
  require generic verifier `--canonical` PASS in-log, then C19
  cond2 halving N=230/240 per `drafts/c19_halving_runbook.md`;
  in parallel (no CAS) audit cond2 finite layer EXIT:0 gates
  before any curve_B wiring (C7 tag stays `im_eq_pi2Gamma`; C13
  must not shrink curve_B unconditionally while GRH=1).
  2 cond2 rollout Branch A t6/t8 then t9–t18 per runbooks +
  Lean transcription per `drafts/lean_cond2_wiring_plan.md`.
  3 real Coleman row. 4 bridge docs fold-in (this pass) +
  unused-`ring` cleanup on a serialized pass. 5 small-t t3.
  6 GateCert3 theory → pronic repair → assembly. 7 GRH removal
  δ≤slack. 8 LTS packaging. One heavy CAS at a time; Lean checks
  serialized, main agent only; no Magma licence — Stoll σ +
  parity + Mumford sieve is the generator route. Nothing
  committed/pushed/submitted without Jason approval.
```

### 2.6 APPEND to Claim discipline (after L76 sentence)

"No run counts without a RESULT line + named artifact in the same
log — EXIT:0 alone is never quoted as PASS, a dead run with no
RESULT/EXIT is not evidence, and exporter logs end with the
verifier verdict. A verifier/cond2 PASS never upgrades GRH."

### 2.7 APPEND at EOF (after L433)

New section `## Update 2026-12-19 23:52 PST (fold-in of
drafts/status_2217.md)` containing, in order: (a) supersession
line — this section + rewritten top supersede status_2150/2217
and every dated section above where they conflict; (b) landed
facts not already in top, each with log: halve() 13/13 + Stoll
(5.1) c=4; fast-helper 38.1s calib superseding old-helper
EXIT:124 cost picture; C13 toy PASS; C7 validation; C13 N=170 +
N=130 EXIT:4 ladder; C13 verifier f-truncation adjudication
(verifier bug, no exporter fix owed); t4/t5 v1 schema FAIL →
v2 syntax-error EXIT:0-no-RESULT FAIL → verifier FAIL on `-1` →
sentinel dropped, v2 PASS both unconditional, slack-0
ker=threshold, t5 second kernel vector UNIDENTIFIED; cond2
bridge v1/v2 EXIT:1 (OfNat root cause) → v3 EXIT:0 1s pending
audit; C19 exporter death (no RESULT/EXIT/JSON) + relaunch
cap1800 running; Coleman t6 validator details (p=5, corrected
gate only, j0 rejected); swarm7/8 planning outputs
(c19_halving_runbook, lean_cond2_wiring_plan,
coleman_c13_row_plan, gatecert3_theory_next, grh_c13_c19_next,
branchB_cond2_summary, branchA_cond2_rollout, make_exporter.py);
bridge-wiring review C1–C5 as applied-edit record; estimate
73/43 with moved/caps; (c) friction footers carried from
status_2217 (swarm8+7+6 rules) — copy, do not paraphrase away.

## 3. plan.md patches (bottom-up)

- **L149–155 Conventions:** keep; ADD RESULT+verifier/dead-run
  rule (§2.6) and one-live-status-sheet rule (cite agents.md).
- **L137–147 Not investing:** keep; ADD longer certify caps as
  GRH-removal route past t8 (δ≤slack instead; cap extension is a
  Jason decision); old slow Hilbert helper (fast helper only);
  j0-criterion P₀ gate (insufficient); sentinel encodings (`-1`)
  in schema-v2 exports without a verifier fixture pin.
- **L78–135 Order of attack REPLACE wholesale** with §2.5 queue
  1–8 as numbered [ ] items, each naming its runbook/plan draft
  (c19_halving_runbook, lean_cond2_wiring_plan,
  coleman_c13_row_plan, gatecert3_theory_next, grh_c13_c19_next,
  t3_small_curve_pipeline, branchB_cond2_summary,
  branchA_cond2_rollout). Item 1 must read C19-relaunch-first +
  cond2 audit in parallel, **not** t4 fix (done). Keep from old
  item 6: R3 last slot, single-file embedding infeasible as-is,
  Jason approval before submission; commit wording per §0.
- **L61–76 Landscape REPLACE:** Branch A t6–t18 Selmer done (ker
  table §2.1), t19 via C19, t20/21 height+sweep+wiring checked,
  t22 eliminated; Branch B C7 unconditional + cond2 vacuous +
  finite layer checked, C13 ker2 verifier-passed + cond2 PASS +
  finite layer checked, all GRH-conditional where GRH=1, C19
  ker6 GRH + exporter relaunched running; small-t t4/t5
  unconditional, t3 open; hardest remaining = cond2 rollout
  scaling + Coleman row + GRH removal; estimate ~73%/~43%
  judgement 2026-12-19.
- **L45–53 Bridge item REPLACE:** split into [x] "bridge wiring
  Lean-checked as assembled EXIT:0 84s axioms clean, t≤21 +
  t20/21 height bounds wired (log + olean pins); unused-`ring`
  cleanup :3124/:3209 owed, non-blocking" + [x] "standalone
  C7/C13 cond2 finite layer EXIT:0 1s pending audit, not wired
  into curve_B" and [ ] "remaining assembly: curve_A t≤19 /
  curve_B theory fields, t20/21 dispatch, pronic orientation,
  closed_small assembly — no H2 closure wording until theory
  fields land". No t22-dispatch/closed_small-discharged claim
  unless main verifies in the checked file.
- **§ Done L9–30:** keep [x] items; pronic item stays [ ], tail →
  "Q≠0 repair ready in `drafts/pronic_bhv_repair_ready.md`, not
  yet applied or Lean-checked". ADD [x] items, each naming its
  log (no log, no [x]): all Selmer matrices (ker table,
  unconditional t4/t5/C7/t6/t8 vs GRH split); C13 cond2 PASS
  N=170 GRH=1 + C7 vacuous/validation + cond2 finite layer
  EXIT:0 pending audit; halve() + fast helper 38.1s; Coleman
  validators t6/t8 self-test PASS; GateCert3 finite EXIT:0.
  Do **not** add a C19-exporter [x] — it is running, no RESULT.
- **L3–4 REPLACE:** head `14cc796` + uncommitted post-head work;
  state 2026-12-19 23:52 PST per STATUS.md; estimate ~73%/~43%.

## 4. README.md patches (bottom-up; no claim stronger than STATUS)

- **L194–202 Conventions:** keep; ADD "GRH-conditional
  computations and verifier PASSes are labelled as such and never
  absorbed into unconditional claims."
- **L172–192 Layout:** ADD "`drafts/status_2217.md` folded into
  STATUS.md 2026-12-19 23:52 PST and marked superseded; drafts/
  holds the Selmer/cond2 exports + verifier logs STATUS.md
  cites." Keep h2_plan.md stale warning.
- **L166–168 landscape sentence:** update to §3 landscape
  (t20/21 wiring checked; Branch A remainder is theory/cond2/GRH,
  not missing matrices; small-t t3 only).
- **L139–146 Open remainder REPLACE:** cond2 rollout (C19
  exporter relaunched running, then halving; Branch A), cond2
  audit/wiring, real Coleman row, t3, GateCert3 theory, pronic
  repair/assembly, GRH removal δ≤slack, LTS theory fields
  B1/B2/C1/C2. Keep final bold "**R1.H2 is not closed.**" and §0
  commit wording; delete "Uncommitted until both walls finished"
  and "zero-slack Selmer ker main risk".
- **L130–133 t20/21 REPLACE:** height bounds + finite sweep +
  bridge wiring checked EXIT:0 84s axioms clean; still not H2
  closure — curve theory fields/assembly dispatch remain.
- **L123–129 REPLACE:** bridges checked; all Selmer matrices
  computed (σ full rank, cond1=1, kerDim ≤ threshold; pointer to
  STATUS.md table); unconditional exactly t4/t5/C7/t6/t8;
  C13/C19/t9–t18 GRH-conditional; C13 cond2 PASS N=170 GRH=1,
  C7 cond2 vacuous, standalone cond2 finite layer Lean-checked
  EXIT:0 pending audit not wired into curve_B; C19 exporter
  relaunched running, no RESULT yet; Coleman validators PASS, no
  real row yet. "No matrix yet" etc. must not survive (§1).
- **L99–102 REPLACE:** head `14cc796` + uncommitted post-head
  work, state 2026-12-19 23:52 PST, pins unchanged.

## 5. OBLIGATIONS.md patches (finite data landed ≠ row discharged)

- **NEW §11 at EOF** "Post-23:52 evidence annex (provisional
  P-ids; not labelled Lean hypotheses yet)", each item owner role
  + evidence link + status OPEN unless stated:
  - P1 cond2 rollout+audit: audit v3 EXIT:0 header gates
    (stoll_q verifier record; C13 verifier adjudication vs
    header) before curve_B wiring; C19 exporter relaunch
    (cap1800, no JSON yet, dead first run not evidence,
    isoUsed=1 to re-establish, N=230/240 pre-registered, fast
    helper only), Branch A t6/t8 then t9–t18; per-curve N from
    measured loss, explicit disk config, Q-verifier ok in-log;
    Lean transcription per lean_cond2_wiring_plan (C7 tag
    `im_eq_pi2Gamma`, C13 GRH guard on curve_B).
  - P2 C13 audit debts: omitted prime [269]; exporter-asserted
    square-in-extension warnings; THEORY-BRIDGE-B2a/B2b/B3
    pairing-row provenance; driver↔verifier plumbing
    (c13_q_verify.md).
  - P3 t4/t5 verifier gate: **DISCHARGED as finite gate**
    (v2 PASS both, logs §0.1; quadpair warning recorded; t5
    second kernel vector UNIDENTIFIED). Keep P-id retired in
    place, do not reuse; Lean transcription/theory still owed
    under rows 16/38.
  - P4 real Coleman row: t6 p5 vs coleman_t6_validator.py, t8
    p3; corrected gate only, j0 rejected; c0 recomputation debt.
  - P5 small-t t3 pipeline (pre-registered cap, CAS slot after
    C19 exporter).
  - P6 GateCert3 shape/vanishes; pronic BHV repair apply+check;
    assembly curve_A t≤19 + t20/21 dispatch.
  - P7 GRH removal t9–t18/C13/C19 via δ≤slack, certify_one.gp
    only, toy rung first; certify cliff t8→t9; cap extensions
    are Jason decisions. Iso rows C19/t16/t17 not critical-path.
  - P8 LTS packaging: theory fields B1/B2/C1/C2, R3 keep H1–H4,
    spectral labelled leaf; nothing submitted without approval.
- **§10 headline L180–194:** replace critical-path bullet:
  genuinely open = rows 16, 19–23, 24, 30–42, 45–50 (with §11
  annotations), 54, 57, 59, 77, 79–80, 82, 84, 86; add
  "finite-data-complete but theory/GRH/audit-gated: Selmer all
  curves, C13 cond2 (GRH), cond2 finite layer (audit), t4/t5
  (finite gate discharged, transcription owed)". Keep
  vacuous/superseded bullets verbatim.
- **L178:** append "(extraction-time; re-grep owed at `14cc796`
  + drafts before claiming completeness)".
- **Row 52:** annotate bridge-wiring EXIT:0 as dispatch evidence,
  skeleton still DRAFT. **Row 50:** OPEN per t; annotate cond2
  route (C7 vacuous, C13 PASS GRH=1, finite layer EXIT:0 pending
  audit, rollout owed), Coleman validators PASS no real row,
  Stage-1 necessary-not-sufficient, P₀ α₀-unit/c_e polygon.
  **Row 48:** OPEN per t; per-curve split (computed all, ker
  table, unconditional t4/t5/C7/t6/t8, rest GRH, transcription
  owed); delete "Wall 1 for C13/C19" as whole status.
  **Row 38:** OPEN; annotate "kerDim=1=threshold, σ 9/9, cond1=1,
  certify cert=1, schema-v2 verifier PASS — t4 finite data
  unconditional (P3); Lean transcription owed". Rows 36–37,
  39–42: pointer to P3 only; do not annotate t5 into t4/n8 rows.
  **Rows 30–35:** unchanged OPEN (t3 open).
  **Row 24:** OPEN-PUBLISHED; annotate Q≠0 repair ready, not
  applied/checked; pronic19 needs no BHV.
  **Row 20 curve_B:** OPEN; annotate "C7 unconditional, cond2
  vacuous; C13 ker2 verifier-passed + cond2 PASS N=170, both
  GRH-conditional; cond2 finite layer EXIT:0 pending audit, not
  wired; C19 ker6 GRH, exporter relaunched running no
  RESULT/JSON, isoUsed=1 to re-establish".
  **Row 19 curve_A:** OPEN; status tail → "t=20/21 height bounds
  + finite sweep + bridge wiring checked EXIT:0 84s; t=22 slice
  DISCHARGED-ELSEWHERE; OPEN for t∈{6..19} theory fields/cond2/
  GRH (rows 47–50, §11)".
  **Row 16:** OPEN; annotate "t4/t5 finite gate discharged (P3),
  t3 open (P5), transcription owed".
  **Row 13:** keep DISCHARGED-ELSEWHERE; annotate bridge-wiring
  check as assembly evidence; no upgrade unless main confirms
  `hg_proved` wired in checked bridge copy. Rows 14–15, 17–18,
  21–23, 47, 49, 51: keep statuses (bridge/cond2 checks do not
  discharge closed_small/curve_B_small on this evidence).
- **Header after L13 APPEND:** "Evidence annex §11 added
  2026-12-19 23:52 PST at head `14cc796` + uncommitted work,
  folded from `drafts/status_2217.md`. Rows 87–160 remain drafted
  in `drafts/obligations_wall_rows.md`, unmerged; annex P-ids are
  provisional to avoid number collision — do not renumber until
  merge adjudicated."

## 6. Application order and verification (no Lean/CAS)

1. Re-check freeze (§0 post-freeze trap): C19 relaunch RESULT or
   cond2 audit verdict landing first = re-freeze or dated delta.
2. STATUS bottom-up (§2.7→2.1), then plan, README, OBLIGATIONS
   (each bottom-up). Only after all four agree, mark
   `drafts/status_2217.md` superseded in place (one banner line);
   do not delete or stack a new sheet.
3. Grep — zero hits in **live** sections (dated STATUS history /
   provenance headings exempt, verify by eye): `45%`, `28%`,
   `72%`, `42%`, `No matrix`, `none run on a real curve`,
   `neither tested on a real curve`, `s=1 not`,
   `not verifier-backed unconditional`, `model-bad -1` as live
   blocker, `cond2 Lean bridge EXIT:1` as current state,
   `leave all current work UNCOMMITTED`, `both walls finished`,
   `no Coleman or Selmer data`, `closed modulo assembly wiring`
   (sole t20/21 caveat), live-head ``Head `1c3418e` ``.
   Present in live sections: `14cc796`, `73%`, `43%`, `N=170`,
   `GRH=1` next to C13 cond2, `t4`/`t5` unconditional with
   verifier logs, `cond2_bridge_v3` + `pending audit`,
   `relaunched` + `no RESULT` next to C19 exporter,
   `no real Coleman row`, `EXIT:0, 84s` (bridge).
4. Cross-check kerDim table, unconditional list (t4/t5/C7/t6/t8
   only), queue order identical in STATUS/plan/README;
   OBLIGATIONS never stronger than STATUS.
5. Nothing committed/pushed/submitted; report as uncommitted md
   changes awaiting Jason approval.

## Friction footer

- Trouble: the plan froze at 23:25 and was stale within the hour
  on exactly its load-bearing claims (t4/t5 gate, cond2 EXIT:1
  trap, C19 exporter state, 72/42 estimate), and status_2217's
  23:52 title now contradicts its own body (cond2 EXIT:1 / C19
  running / queue item 1) — applying either document verbatim
  would have published false live claims. The cond2 file header
  likewise predates the C13 verifier PASS it lists as pending.
- Rule: fold-in exec files state freeze timestamp + a delta table
  against the plan they supersede, and status-sheet title/body/
  queue are updated in the same in-place edit — a title-only
  update is a stale-claim generator. Header PENDING GATES get
  dated verdict lines when gates clear, not silent staleness.
- Expected effect: applier never has to adjudicate which of
  plan/sheet/header is lying mid-pass, and dead-run/failed-check
  logs cannot be laundered into progress by proximity to a
  fold-in.
