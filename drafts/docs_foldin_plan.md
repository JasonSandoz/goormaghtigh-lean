# Docs fold-in plan — status_2217 (23:25 PST) → STATUS / plan / README / OBLIGATIONS

Swarm8 10/10. Plan only: this file is the only edit. No Lean, no CAS,
no commit/push/submit. Applier is the main agent, in one md pass.

## 0. Freeze point, scope, and two traps

- **Source of truth for this fold-in:** `drafts/status_2217.md` as
  updated in place **2026-12-19 23:25 PST** (bridge-wiring check +
  C13 cond2 + t4-v2-verifier-FAIL state). It supersedes
  `drafts/status_2150.md` and all earlier sheets. Do not fold from
  memory, from STATUS.md's body, or from any earlier sheet.
- **Current live docs are stale at ~13:05 PST:** STATUS.md top
  (lines 13–70) still says head `1c3418e`, ~45%/~28%, "none run on a
  real curve", "leave UNCOMMITTED until the two walls are finished";
  last STATUS update section is `## Update 2026-12-19 13:05 PST`
  (line 383) ending at line 433. plan.md / README.md carry the same
  ~45% / "No matrix yet" / head-`1c3418e` claims. OBLIGATIONS.md is
  the extraction at `1c3418e` (line 8) with no post-13:05 evidence.
- **Post-freeze delta trap (check before applying):** material has
  landed after 23:25 that is *not* in status_2217 and must not be
  silently merged into this fold-in — e.g.
  `drafts/h2_stoll_cond2_bridge.lean` +
  `drafts/check_20261219_cond2_bridge.log` (**EXIT:1**, decide
  reduction stuck; a failed check, never a pass), and swarm8 drafts
  generally. Rule: apply this plan exactly as written for the 23:25
  state, then handle any post-23:25 result as a separate dated delta
  line in STATUS.md (with its own log), or re-freeze the sheet first.
  In particular nothing in the four docs may claim a cond2 Lean
  bridge is checked on the basis of that EXIT:1 log.
- **Anchor discipline:** line numbers below are as read at plan time
  (STATUS 433 lines, plan 163, README 202, OBLIGATIONS 194). Apply
  edits **bottom-up within each file** (highest line first) or by the
  quoted text anchor, never top-down by line number — earlier hunks
  shift later ones (same lesson as bridge-wiring review C5).
  Re-verify each quoted anchor still matches before replacing; if an
  anchor has moved, the quoted text, not the line number, governs.
- **History vs live claims:** dated update sections in STATUS.md
  (lines 78–433) are history and stay verbatim; they are superseded
  by the new top + new final section, which must say so. Live-claim
  surfaces (STATUS top, all of plan.md's landscape/order, README
  "What is closed", OBLIGATIONS statuses/headline) are corrected
  **in place** per agents.md Documentation rule — no stale live
  claim may survive next to its replacement.
- **agents.md is out of scope for this fold-in** (task scope is the
  four files). The rules status_2217 lists as already applied there
  (one-live-sheet, certify_one-only, δ/slack, iso-row kerDimUpper,
  Ann provenance, cond2 vacuity screen, RESULT+verifier) are cited,
  not re-litigated.

## 1. Claim discipline for every hunk (allowed / forbidden)

| Item | Allowed wording | Forbidden wording |
|---|---|---|
| H2 overall | "OPEN; not closed; no LTS submission" | any "closed/proved" for H2, Branch A, or Branch B as a whole |
| Bridge wiring | "Lean-checked as assembled: EXIT:0, 84s, axioms clean (`drafts/check_20261219_bridge_wiring.log`); t≤21 and t=20/21 height bounds wired" | "t=20/21/22 closed" without the curve_A/curve_B theory-field + assembly caveat; "bridge complete" |
| C13 cond2 | "cond2 PASS at N=170, Q-verifier ok, **GRH=1**" | "C13 unconditional / closed"; dropping GRH=1; quoting N=130 EXIT:4 as failure (it was the trust floor working) |
| C7 cond2 | "vacuous (im σ = π₂(Γ)); N=90/100 run is pipeline validation only, GRH=0" | presenting the validation export as the C7 gate |
| Selmer matrices | "all computed, σ full rank, cond1=1, kerDim ≤ threshold (RESULT lines in `drafts/pari_20261219_*_selmer_fast*.log`)" | "Selmer closed" for any curve whose theory fields / Lean transcription are still owed |
| Unconditional | exactly "C7 (ker1), t6 (ker3), t8 (ker3) — bnfcertify=1 each" | adding t4/t5 (verifier gate), C13/C19/t9–t18 (GRH) |
| t4 / t5 | "certify cert=1 in hand; **not verifier-backed unconditional** — t4 v2 verifier FAILs on model-bad −1, t5 schema-v2 owed" | "t4/t5 unconditional"; quoting t4 v2 EXIT:0/RESULT as a pass |
| Verifier PASS (C13) | "finite data verifier-passed post f-truncation fix; still GRH-conditional; [269] omission owed" | "verifier PASS ⇒ unconditional" (a verifier PASS never upgrades GRH) |
| Coleman | "validators self-test PASS (t8 p3, t6 p5); **no real Coleman row exported yet**" | "Coleman row/gate landed" |
| GateCert3 | "finite part EXIT:0; shape/vanishes theory remains" | "GateCert3 closed" |
| Certify expiries | "EXIT:124 = expiry, not success; caps not silently extended; longer runs are a Jason machine-time decision" | treating any EXIT:124 / missing RESULT as partial success |
| Estimate | "~72% unconditional / ~42% LTS-submittable (judgement, 23:25 PST)" with what moved/caps it | presenting as measured; keeping ~45%/~28% anywhere live |
| Commit state | "head `14cc796`; post-head work uncommitted; nothing committed/pushed/submitted without Jason approval (14cc796 approval was for that commit)" | "leave uncommitted until both walls finished" (superseded); any blanket push licence |

## 2. STATUS.md (433 lines)

### 2.1 REPLACE lines 13–23 (State bullet) — anchor `- **State:** OPEN. Spectral tail unconditional (hg proved);` … `on a real curve yet.`

Paste-ready replacement:

```markdown
- **State:** OPEN (2026-12-19 23:25 PST; folded in from
  `drafts/status_2217.md`, which supersedes all earlier sheets and
  the dated updates below). Spectral tail unconditional (hg proved);
  bridge wiring Lean-checked as assembled (below). All Selmer
  matrices computed: σ full rank, cond1=1, kerDim at/under threshold
  on every curve (Branch B C7=1, C13=2, C19=6; Branch A t6=3, t8=3,
  t9=4, t10=2, t11=4, t12=7, t14=6, t15=5, t16=3, t17=5, t18=11;
  t19 reuses C19). Unconditional curves exactly C7/t6/t8
  (bnfcertify=1 each); t4/t5 certify-passed but not yet
  verifier-backed (below); C13/C19/t9–t18 GRH-conditional. First
  real cond2 row landed: C13 PASS at N=170, verifier ok, GRH=1;
  C7 cond2 vacuous. No real Coleman row yet; small-t t3 open;
  curve_A/curve_B theory fields, cond2 rollout, GRH removal and
  LTS packaging remain. BHV hypothesis as quantified is FALSE
  (Q=0); pronic BHV Q≠0 repair ready, not applied. No
  Left-to-Solve submission. Estimate 2026-12-19 23:25 PST
  (judgement, not measured): ~72% unconditional / ~42%
  LTS-submittable. Caps: t4/t5 verifier gate, C19 exporter +
  isoUsed=1, cond2 scaling past t=13 unpriced, no Coleman row,
  GRH removal untouched, LTS theory fields B1/B2/C1/C2.
```

### 2.2 REPLACE line 24 (Head) — anchor `- **Head:** \`1c3418e\` on origin, plus uncommitted work listed below.`

```markdown
- **Head:** `14cc796` (committed+pushed 2026-12-19 21:51 PST on
  Jason's instruction for that commit), plus uncommitted post-head
  work (`h2_spectral_bridge_full.lean` modified vs head; drafts/).
  Nothing further committed/pushed/submitted without Jason approval.
```

Keep lines 25–26 (pins) verbatim.

### 2.3 REPLACE lines 27–46 (Last verified checks) — anchor `- **Last verified checks (in-repo logs):**` … `to be rewritten.`

Keep the hg / t22 / closed_small_52 facts, compressed; add bridge,
cond2, Selmer/verifier, GateCert3. Paste-ready:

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
  Cond2: C13 PASS N=170/180, Q-verifier ok, GRH=1
  (`drafts/stoll_q_c13_20261219_n170.log`,
  `drafts/stoll_q_c13_export.json`); N=130 EXIT:4 trust-floor
  refusal was the guard working. C7 cond2 vacuous; N=90/100
  validation PASS, GRH=0 (pipeline pricing only). Fast GP Hilbert
  helper calibrated at C13: EXIT:0, 38.1s. Coleman validators
  self-test PASS (t8 p3, t6 p5); no real Coleman row exported.
  t4 v2 Selmer RESULT + certify cert=1, but generic verifier
  FAILs on model-bad −1 (`modelBadPrimes=[-1, 2, 23, 282809]`);
  t5 schema-v2 re-export owed — t4/t5 not unconditional yet.
  Certify expiries (EXIT:124, no RESULT = expiry, not success):
  C13 full+quotient @3600s; t9–t12 full, t9 quotient+diag @900s.
  Caps are not silently extended.
```

(Dropped from the old bullet, deliberately: the 75-file check-queue
reported-not-verified claim and `h2_check_queue.md` note — if main
wants them kept, keep as one line labelled reported/not-in-repo;
do not let them read as verified.)

### 2.4 REPLACE lines 47–57 (Open obligations) — anchor `- **Open obligations:** see \`OBLIGATIONS.md\` (86 rows extracted` … `do not cite BHV as discharging pronic.`

```markdown
- **Open obligations:** see `OBLIGATIONS.md` (86 extracted rows +
  post-23:25 evidence annex; rows 87–160 still drafted, unmerged —
  see annex numbering note). Critical path: t4 model-bad −1 /
  t5 schema-v2 verifier gate; cond2 rollout (C19 exporter first,
  isoUsed=1, pre-registered N=230/240; then Branch A t6/t8
  unconditional, t9–t18 as GRH allows; [269] justification owed);
  real Coleman row (t6 p5 / t8 p3); small-t t3; GateCert3
  shape/vanishes + pronic BHV repair apply/check + assembly
  wiring (curve_A t≤19, t20/21 dispatch); GRH removal
  t9–t18/C13/C19 via δ≤slack through `drafts/certify_one.gp`
  only; LTS packaging (theory fields B1/B2/C1/C2; R3 keep H1–H4).
  Stage-1 Branch B gate rows are necessary-not-sufficient; P₀
  gate is α₀-unit / c_e Newton polygon (j0 criterion
  insufficient). Iso rows C19 (1), t16 (2), t17 (2) are not
  critical-path (kerDimUpper well under thresholds).
```

### 2.5 REPLACE lines 58–70 (Next action) — anchor `- **Next action:** serial CAS queue` … `Mumford sieve is the generator route.`

Use status_2217 "Next queue (in order)" 1–8, condensed, keeping
serialisation rules. Must delete both stale sentences: the
bnfcertify-C13-running queue and "leave all current work
UNCOMMITTED until the two walls are finished". Keep, verbatim in
substance: one heavy CAS at a time; Lean serialized main-only;
no Magma licence, Stoll σ + parity + Mumford sieve route; nothing
committed/pushed/submitted without Jason approval.

Order (do not reorder): 1 t4 −1 fix → t5 v2 (verifier
`--canonical` PASS exit 0 in-log) · 2 cond2 rollout per runbooks
(C19 exporter first) + Lean transcription per
`drafts/lean_cond2_wiring_plan.md` (standalone cert file first; C7
tag stays `im_eq_pi2Gamma`; C13 must not shrink curve_B
unconditionally while GRH=1) · 3 real Coleman row · 4 bridge docs
fold-in (this pass) + unused-`ring` cleanup on a serialized pass ·
5 small-t t3 · 6 GateCert3 theory → pronic repair → assembly ·
7 GRH removal δ≤slack · 8 LTS packaging.

### 2.6 KEEP lines 1–12, 71–76; APPEND one sentence to Claim discipline (line 76)

After `GRH-conditional computations are hypotheses, never absorbed.`
add: "No run counts without a RESULT line + named artifact in the
same log — EXIT:0 alone is never quoted as PASS, and exporter logs
end with the verifier verdict. A verifier/cond2 PASS never upgrades
GRH."

### 2.7 APPEND at end of file (after line 433, after the 13:05 section)

New section `## Update 2026-12-19 23:25 PST (fold-in of drafts/status_2217.md)`
containing, in order: (a) supersession line — this section + the
rewritten top supersede status_2150/2217-as-sheet and every dated
section above where they conflict; (b) the landed-since-13:05 facts
not already in the top, each with its log: halve() 13/13 + Stoll
(5.1) c=4 transcription; fast-helper 38.1s calib superseding
old-helper EXIT:124 cost picture; C13 toy PASS; C7 validation;
C13 N=170 + N=130 EXIT:4 ladder; C13 verifier f-truncation
adjudication (verifier bug, no exporter fix owed); t4/t5 Selmer +
certify RESULTs with slack-0 ker=threshold and the second t5
kernel vector UNIDENTIFIED (never label d3); t4 v2 syntax-error
attempt (EXIT:0, no RESULT = FAIL, superseded by RESULT +
verifier-FAIL-on-−1); Coleman t6 validator details (p=5, corrected
gate only, j0 rejected); swarm7 planning outputs list
(c19 runbook, lean_cond2_wiring_plan, coleman_c13_row_plan,
gatecert3_theory_next, grh_c13_c19_next, branchB_cond2_summary,
make_exporter.py); bridge-wiring review C1–C5 as the applied-edit
record; estimate 72/42 with moved/caps; (c) friction footer
carried from status_2217 (swarm7 + swarm6 rules) — copy, do not
paraphrase away the rule text.

Do **not** edit lines 78–433 themselves.

## 3. plan.md (163 lines)

- **Lines 3–4 REPLACE** — anchor `Status: **open, main effort.** Head \`1c3418e\``:
  head `14cc796` + uncommitted post-head work; state as of
  2026-12-19 23:25 PST per STATUS.md; estimate ~72%/~42%.
- **§ Done (lines 9–30):** keep existing [x] items; line 24–30
  pronic item stays [ ] but update to "Q≠0 repair ready in
  `drafts/pronic_bhv_repair_ready.md`, not yet applied or
  Lean-checked". ADD [x] items: all Selmer matrices computed
  (kerDim table as in §2.1, σ full rank, cond1=1) with
  unconditional/GRH/verifier-gate split; C13 cond2 PASS N=170
  GRH=1 + C7 cond2 vacuous/validation; halve() + fast helper
  (38.1s C13 calib); Coleman validators t6/t8 self-test PASS;
  GateCert3 finite EXIT:0. Each [x] names its log — no log, no [x].
- **§ Spectral tail / bridge (lines 32–59):** heading "(landed at
  523a568 + 1c3418e)" keep as provenance. **Lines 45–53 REPLACE**
  (anchor `- [ ] Wire checked pieces into bridge dispatch`): split
  into [x] "bridge wiring Lean-checked as assembled EXIT:0 84s
  axioms clean, t≤21 + t20/21 height bounds wired (log + olean
  pins); unused-`ring` cleanup :3124/:3209 owed, non-blocking"
  and [ ] "remaining assembly: curve_A t≤19 / curve_B theory
  fields, t20/21 dispatch, pronic orientation, closed_small
  assembly — no H2 closure wording until theory fields land".
  Do not claim t22 y≤4096 dispatch or closed_small discharged
  unless main verifies the field list in the checked file.
- **§ Remaining finite landscape (lines 61–76) REPLACE** anchors
  `Branch A $y\equiv0\pmod{12}$: $t\in\{6,\dots,19\}$ plus` and
  `Estimate ~45% unconditional / ~28% LTS (judgement, stale —`:
  Branch A t6–t18 Selmer done (ker table), t19 via C19, t20/21
  height+sweep+wiring checked, t22 eliminated; Branch B C7
  unconditional + cond2 vacuous, C13 ker2 verifier-passed +
  cond2 PASS both GRH-conditional, C19 ker6 GRH + exporter owed;
  small-t t4/t5 at verifier gate, t3 open; hardest remaining =
  cond2 rollout scaling + Coleman row + GRH removal (not
  "zero-slack ker / nfhilbert" — that bottleneck is solved);
  estimate ~72%/~42% judgement 23:25 PST.
- **Order of attack (lines 78–135) REPLACE wholesale** with the
  §2.5 queue 1–8 as numbered [ ] items, each with its runbook/
  plan draft named (c19_halving_runbook, lean_cond2_wiring_plan,
  coleman_c13_row_plan, gatecert3_theory_next, grh_c13_c19_next,
  t3_small_curve_pipeline, branchB_cond2_summary). Delete stale
  items 1–4 as written ("No matrix on a real curve yet; s=1 not
  computed", "t=8 pilot first", "t=4/5 zero-slack exports" as
  future work). Keep from old item 6: R3 last slot, single-file
  embedding infeasible as-is, Jason approval before submission —
  but replace "until both walls are finished" with the §1 commit
  wording.
- **§ Explicitly not investing in (137–147):** keep; ADD: longer
  certify caps as GRH-removal route past t8 (δ≤slack instead;
  cap extension is a Jason decision); re-running old slow Hilbert
  helper (fast helper only); j0-criterion P₀ gate (insufficient).
- **§ Conventions (149–155):** keep; ADD RESULT+verifier rule and
  one-live-status-sheet rule (cite agents.md).
- **§ Overnight history (157–163):** keep verbatim (dated history).

## 4. README.md (202 lines)

README is the public-facing summary: same facts, less detail, no
claim stronger than STATUS.md.

- **Lines 99–102 REPLACE** — anchor `Current state: \`STATUS.md\` (single source of truth);`:
  head `14cc796` + uncommitted post-head work, state 2026-12-19
  23:25 PST, pins unchanged.
- **Lines 123–129 REPLACE** — anchor `- Coleman/Selmer certificate bridges checked EXIT:0` …
  `idealstar-coordinate design ready. No matrix yet.`:
  bridges checked; **all Selmer matrices now computed** (σ full
  rank, cond1=1, kerDim ≤ threshold; table or pointer to
  STATUS.md); unconditional exactly C7/t6/t8; t4/t5 certify
  cert=1, verifier gate open (t4 −1 FAIL, t5 v2 owed); C13/C19/
  t9–t18 GRH-conditional; C13 cond2 PASS N=170 GRH=1, C7 cond2
  vacuous; Coleman validators PASS, no real row yet. The phrases
  "no Coleman or Selmer data instantiated yet", "C7 Selmer export
  attempted, failed", "No matrix yet" must not survive.
- **Lines 130–133 REPLACE** — anchor `- Branch A $t=20,21$: height bounds checked`:
  height bounds + finite sweep + **bridge wiring checked EXIT:0
  84s axioms clean**; still not H2 closure — curve theory fields /
  assembly dispatch remain. Delete "closed modulo assembly
  wiring" as the sole caveat (wiring check gate is discharged;
  name the actual remaining caveat).
- **Lines 116–118 (t22) QUALIFY, do not upgrade:** keep "not yet
  wired into bridge dispatch" unless main verifies otherwise in
  the checked bridge file; status_2217 does not claim t22 dispatch.
- **Lines 139–146 REPLACE** — anchor `Open remainder: branch A` …
  `both walls finished. **R1.H2 is not closed.**`:
  open remainder = cond2 rollout (C19 exporter first, Branch A),
  real Coleman row, t4/t5 verifier gate, t3, GateCert3 theory,
  pronic repair/assembly, GRH removal δ≤slack, LTS theory fields
  B1/B2/C1/C2. Keep final bold "**R1.H2 is not closed.**" and the
  §1 commit wording; delete "Uncommitted until both walls
  finished" and "zero-slack Selmer ker main risk" (ker computed;
  risk has moved).
- **§ Spectral tail (148–170):** keep hg facts; line 166–168
  landscape sentence update to match §3 landscape (t20/21 wiring
  checked; Branch A remainder is theory/cond2/GRH, not missing
  matrices). Heading "(hg discharged at 1c3418e)" keep.
- **§ Layout (172–192):** ADD one line: `drafts/status_2217.md`
  folded into STATUS.md 2026-12-19 23:25 PST and marked
  superseded; drafts/ holds the Selmer/cond2 exports + verifier
  logs STATUS.md cites. Keep h2_plan.md stale warning.
- **§ Conventions (194–202):** keep; ADD GRH/verifier sentence:
  "GRH-conditional computations and verifier PASSes are labelled
  as such and never absorbed into unconditional claims."

## 5. OBLIGATIONS.md (194 lines)

Governing principle: **finite data landed ≠ row discharged.** No
row closes in this fold-in except by evidence already named; most
rows get an evidence/status annotation and stay OPEN because Lean
transcription / theory fields are still owed. Closing a row still
requires its evidence link (header lines 3–6).

- **Header lines 8–13:** keep extraction provenance (`1c3418e`)
  verbatim; APPEND after line 13: "Evidence annex §11 added
  2026-12-19 23:25 PST at head `14cc796` + uncommitted work,
  folded from `drafts/status_2217.md`. Rows 87–160 remain drafted
  in `drafts/obligations_wall_rows.md`, unmerged; annex items use
  provisional P-ids to avoid number collision — do not renumber
  until the merge is adjudicated."
- **Row 13 (line 36, BridgeInputs.hg):** keep DISCHARGED-ELSEWHERE;
  annotate bridge-wiring check EXIT:0/axioms-clean as assembly
  evidence; do not upgrade to DISCHARGED unless main confirms
  `hg_proved` itself is wired in the checked bridge copy
  (status_2217 does not claim it).
- **Rows 14–15, 17–18, 21–23 (lines 37–46):** keep statuses;
  annotate row 19/20 only (below). In particular row 14
  closed_small and row 21 curve_B_small are **not** discharged by
  the bridge-wiring check on status_2217's evidence.
- **Row 16 (line 39, closed_small_t):** stays OPEN; annotate
  "t4/t5 finite data at verifier gate (P3), t3 open (P5)".
- **Row 19 (line 42, curve_A):** stays OPEN; replace status tail
  with "t=20/21 height bounds + finite sweep + bridge wiring
  checked EXIT:0 84s; t=22 slice DISCHARGED-ELSEWHERE; OPEN for
  t∈{6..19} theory fields / cond2 / GRH (rows 47–50, §11)".
- **Row 20 (line 43, curve_B):** stays OPEN; annotate "C7
  unconditional, cond2 vacuous; C13 ker2 verifier-passed + cond2
  PASS N=170, both GRH-conditional; C19 ker6 GRH, Selmer JSON /
  cond2 exporter owed, isoUsed=1".
- **Row 24 (line 52, BHV):** stays OPEN-PUBLISHED; annotate
  "Q≠0 repair ready `drafts/pronic_bhv_repair_ready.md`, not
  applied or Lean-checked; pronic19 route does not need BHV".
- **Rows 30–35 (t3 Chabauty):** unchanged OPEN (t3 still open).
  **Row 38 (line 78, t4 selmer_dim_eq_one):** stays OPEN;
  annotate "finite data: kerDim=1=threshold, σ 9/9, cond1=1,
  certify cert=1; generic verifier FAILs v2 export on model-bad
  −1 — not verifier-backed unconditional (P3)". Rows 36–37,
  39–42 unchanged except a pointer to P3 where t4 data is cited.
  Do not annotate t5 into rows 36–42 (that structure is t4/n8);
  t5 lives in §11 P3.
- **Row 48 (line 98, selmer_dim_le):** stays OPEN per t (no
  CurveHypotheses instance); replace status with the per-curve
  evidence split: computed all curves, kerDim table (§2.1),
  unconditional C7/t6/t8, t4/t5 verifier gate, rest GRH; Lean
  transcription owed. Delete "Wall 1 for C13/C19" as the whole
  status (Wall 1 matrices are computed; GRH + transcription are
  what remain).
- **Row 50 (line 100, chabauty):** stays OPEN per t; annotate
  "cond2 annihilator route: C7 vacuous, C13 PASS GRH=1, rollout
  owed; Coleman route: validators PASS, no real row; Stage-1
  rows necessary-not-sufficient; P₀ gate α₀-unit/c_e polygon".
- **Rows 47, 49, 51–52:** keep; row 52 annotate bridge-wiring
  check as dispatch evidence, skeleton itself still DRAFT.
- **§9 (lines 162–178):** keep, but line 178 "at `1c3418e`" must
  gain "(extraction-time; re-grep owed at `14cc796` + drafts
  before claiming completeness — new draft structures exist)".
  Do not silently extend the completeness claim to the new head.
- **§10 Headline (lines 180–194) REPLACE** the four bullets'
  critical-path line: genuinely open now = rows 16, 19–23, 24,
  30–42, 45–50 (with §11 evidence annotations), 54, 57, 59, 77,
  79–80, 82, 84, 86; add "finite-data-complete but
  theory/GRH/verifier-gated: Selmer all curves, C13 cond2 (GRH),
  t4/t5 (verifier)". Keep vacuous/superseded bullets verbatim.
- **NEW §11 after line 194** (end of file): "Post-23:25 evidence
  annex (provisional P-ids; not labelled Lean hypotheses yet)":
  - P1 cond2 rollout: C19 exporter (no Selmer JSON yet,
    isoUsed=1 never quoted at C13 isoUsed=0 strength, N=230/240
    pre-registered, fast helper only), Branch A t6/t8 then
    t9–t18; per-curve N from measured loss, explicit disk
    config, Q-verifier ok in-log; Lean transcription per
    lean_cond2_wiring_plan (standalone cert first, C7 tag
    `im_eq_pi2Gamma`, C13 GRH guard on curve_B).
  - P2 C13 audit debts: omitted prime [269] justification;
    exporter-asserted square-in-extension warnings;
    THEORY-BRIDGE-B2a/B2b/B3 pairing-row provenance; driver↔
    verifier plumbing (c13_q_verify.md) for Q exports.
  - P3 t4/t5 verifier gate: settle −1 model-bad encoding with a
    verifier-side fixture pin *before* the CAS slot; t5 schema-v2
    + JSON sibling; certify mode/result in-export; require
    `--canonical` PASS exit 0 in-log before unconditional wording.
  - P4 real Coleman row: t6 p5 vs coleman_t6_validator.py, t8 p3;
    corrected gate only, j0 keys rejected; c0 recomputation debt
    named.
  - P5 small-t t3 pipeline (pre-registered cap, CAS slot).
  - P6 GateCert3 shape/vanishes theory; pronic BHV repair
    apply+check; assembly wiring curve_A t≤19 + t20/21 dispatch.
  - P7 GRH removal t9–t18/C13/C19 via δ≤slack, certify_one.gp
    only, toy rung first; certify cliff t8→t9; cap extensions are
    Jason decisions. Iso rows C19/t16/t17 not critical-path.
  - P8 LTS packaging: theory fields B1/B2/C1/C2 blockers, R3 keep
    H1–H4, spectral labelled leaf; nothing submitted without
    Jason approval.
  Each P-item: owner role + evidence link + status OPEN. When a
  P-item becomes a labelled Lean hypothesis, it gets a real
  numbered row at merge time and the P-id is retired in place.

## 6. Application order and verification (no Lean/CAS)

1. Re-check freeze: any post-23:25 result (e.g. cond2-bridge
   EXIT:1 log) is logged as a separate delta, not merged (§0).
2. STATUS.md bottom-up: §2.7 append → 2.6 → 2.5 → 2.4 → 2.3 → 2.2
   → 2.1. Then plan.md, README.md, OBLIGATIONS.md (each bottom-up).
3. Only after all four agree: mark `drafts/status_2217.md`
   superseded **in place** (one banner line at top naming the
   fold-in date/sections). Do not delete it, do not stack a new
   sheet on it. (This banner edit is part of the main agent's
   fold-in pass, not of this plan.)
4. Grep verification — each must return **zero hits in live
   sections** (dated STATUS history / provenance headings exempt,
   verify by eye): `45%`, `28%`, `No matrix`, `none run on a real
   curve`, `s=1 not`, `leave all current work UNCOMMITTED`,
   `both walls finished`, `no Coleman or Selmer data`,
   `closed modulo assembly wiring` (as sole t20/21 caveat),
   `Head \`1c3418e\`` in STATUS/plan/README live heads.
   And each must be present: `14cc796`, `72%`, `42%`, `N=170`,
   `GRH=1` next to C13 cond2, `model-bad` next to t4,
   `not verifier-backed unconditional` (t4/t5),
   `no real Coleman row`, `EXIT:0, 84s` (bridge).
5. Cross-check the kerDim table, unconditional list (C7/t6/t8
   only), and queue order are identical in STATUS/plan/README;
   OBLIGATIONS statuses never stronger than STATUS wording (§1).
6. Nothing committed/pushed/submitted; report the fold-in as
   uncommitted md changes awaiting Jason approval.

## Friction footer

- Trouble: the four live docs lag the status sheet by ~10 hours
  and contradict it on head, estimate, and whether any Selmer
  matrix exists, so this plan had to reconstruct every live claim
  from anchors rather than patch a delta; additionally a
  post-freeze cond2-bridge EXIT:1 log already exists in drafts/,
  one careless grep away from being folded in as progress.
- Rule: fold-in plans (and the main-agent pass) state an explicit
  freeze timestamp and treat anything newer in drafts/ as a
  separate delta requiring its own RESULT/verdict line; live-doc
  stale-claim greps (§6.4) run at every fold-in, not just when a
  sheet is written.
- Expected effect: docs never again drift a full swarm-day behind
  the sheet, and failed post-freeze checks cannot be laundered
  into status by proximity to a fold-in.
