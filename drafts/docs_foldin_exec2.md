# Docs fold-in EXEC2 — delta patches over docs_foldin_exec.md, freeze 2026-12-20 00:32 PST

Swarm10 10/10. This file is the only edit. No Lean, no git, no heavy
CAS, nothing committed/pushed/submitted. Applier: main agent, one md
pass. **How to apply:** apply `drafts/docs_foldin_exec.md` (exec1)
exactly as written EXCEPT where a § below names an exec1 hunk as
SUPERSEDED — there, use the exec2 paste block / instruction instead.
Exec1 hunks not named here stand verbatim (incl. STATUS 2.2 head,
2.6 claim discipline, plan/README/OBLIGATIONS structure). Live docs
still STATUS 433 / plan 163 / README 202 / OBLIGATIONS 194 lines, so
exec1 anchors/line numbers still govern. Source of truth for the
delta: `drafts/status_2217.md` as updated in place 2026-12-20
00:22 PST (swarm10) + logs named in §0 (t8 v3 / halving logs landed
00:28–00:31 PST, after that title; folded here, not into the sheet).

## 0. What changed since exec1 (exec1 stale exactly here)

1. **C19 exporter LANDED (exec1 §0.3/§2.1/§2.3/§2.4/§2.5/§3/§4/§5-P1
   "relaunched, running, no RESULT/JSON" is STALE).**
   `drafts/pari_20261219_c19_selmer_export2.log`:
   `RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1
   g0ok=1 isoUsed=1 depUsed=0 GRH=1` + `EXIT:0`; sigma full-basis
   s=6=kerDim, so this cond1 is the real one.
   `drafts/c19_verify.log`: ambientDim=52 rank(M)=46 kerDim=6
   threshold=16, witnesses point=27 quadpair=2 divpoly=14 iso=1,
   `PASS (0 errors, 4 warnings)`, `VERIFY_EXIT:0`, JSON sha256
   `af8a7938…c3286`. Warnings carried verbatim, not blockers:
   GRH-CONDITIONAL class/units (certify mode=0/result=0; kerDim=6
   stays GRH-conditional — verifier PASS never upgrades GRH);
   fieldDisc large cofactor unresolved vs S; 2 quadpair + 14
   divpoly square-in-extension exporter-asserted (verifier: shape
   + norm-square + bounded Hensel only); 1 iso witness — quote
   **kerDimUpper=kerDim+isoUsed=7**, never bare kerDim=6 at
   isoUsed=0 strength. First run still died (no RESULT/EXIT/JSON);
   export2 re-established isoUsed=1 in-log, satisfying exec1's gate.
   Next C19 step: cond2 halving N=230/240 per
   `drafts/c19_halving_runbook.md` when assigned the heavy-CAS
   slot — not yet run, **no C19 cond2 claim**.
2. **t6/t8 verifier PASS, certified — but exec1-era σ/cond1 wording
   for t4/t5/t6/t8 v2 is VOID (material correction).** The v2
   exporters computed σ wrt Bmat=⟨d0⟩ only, s=1 (t6 header
   `drafts/t6_selmer_fast_v2.gp:16`; sigmaMatrix 13×1 t6 / 17×1 t8
   for kerDim=3; same in t4/t5, t5 kerDim=2; only t4 kerDim=1 even
   matches s=1). Their `cond1=1`/`sigma_rank` are NOT cond1 for
   the full kernel and no halving off v2 is cond2-ready. What
   stands from v2: kerDim/threshold/slack, rank(M), certify=1,
   verifier PASS — ker bounds + unconditional status unaffected.
   **Fix landed for t6/t8 (v3, full kerBasis s=3):**
   - t6 `drafts/pari_20261220_t6_selmer_v3.log`: RESULT rank=13
     kerDim=3 threshold=3 slack=0 kerDimUpper=3
     gate=PASS_threshold certifyMode=2 certifyResult=1
     sigma_rank=13/13 cond1=1 isoUsed=0 depUsed=1 + `EXIT:0`;
     `drafts/t6_v3_verify.log`: CERTIFIED (mode=2, result=1),
     ambientDim=16, `PASS (0 errors, 1 warnings)`,
     `VERIFY_EXIT:0` (3 quadpair exporter-asserted warning);
     sigmaMatrix 13×3, d0Coords=[1,1,0], kerSigmaDim=0.
     Zero slack (kerDim=threshold), depUsed=1 carried labelled.
   - t8 `drafts/pari_20261220_t8_selmer_v3.log`: RESULT rank=25
     kerDim=3 threshold=5 slack=2 kerDimUpper=3 certifyMode=2
     certifyResult=1 sigma_rank=17/17 cond1=1 isoUsed=0 depUsed=0
     + `EXIT:0`; `drafts/t8_v3_verify.log`: CERTIFIED,
     ambientDim=28, `PASS (0 errors, 2 warnings)`,
     `VERIFY_EXIT:0` (fieldDisc cofactor; 6 quadpair
     exporter-asserted); sigmaMatrix 17×3, d0Coords=[1,0,1],
     kerSigmaDim=0.
   So genuine full-basis cond1 now quotable for **t6/t8 (v3) and
   C19**; still NOT for t5 (v2 s=1, re-export owed) and t4 only
   trivially (kerDim=1, re-export for uniformity owed). Unconditional
   curves unchanged: t4/t5/C7/t6/t8 (ker bound + certify).
   Verifier/make_exporter now assert sigmaCols=kerDim; old t6/t8
   v2 FAIL that check intended — do not cite v2 logs as current.
3. **Branch A cond2 halving: NO row landed; guards exhausted.**
   t6 v3 (`drafts/halving_t6_v3_20261220.log`): EXIT:4 at
   N=100/140/180 (Mumford-invariant guard; at N=180 precision
   exhaustion, loss 149 — C7/C13 pricing underpriced t6 ~2×).
   t8 v3 (`drafts/halving_t8_v3_20261220.log`): EXIT:4 at
   N=120/160/200, same guard. EXIT:4 = guard working, not a
   cond2 PASS/FAIL on the mathematics; ladder stopped for
   per-curve repricing from measured loss — do not widen
   tolerance, do not silently extend caps/N. Earlier t6 toy
   attempts (`drafts/halving_t6_toy_20261220.log` EXIT:2 missing
   --N, EXIT:4 gp-not-found) are superseded noise, cite nothing.
4. **Cond2 bridge v3: audit + axioms LANDED (exec1 "pending audit /
   axioms not quotable" is STALE).** `drafts/cond2_v3_audit.md`:
   EXIT:0/1s non-vacuous as a finite Bool-data check (12 theorems,
   `decide +kernel`, no sorry/native_decide/axiom) BUT proves
   statements about the transcribed lists only — not Stoll
   cond1/cond2 for the actual C7/C13 curves; list identification,
   S1a/S1c, S1b+GRH (C13), header pending verifier gates remain
   outside; `cond1_c7` as stated is tautological (content is
   `ker_sigma_c7_trivial` + `cond2_c7_im_eq_pi2Gamma`); closes
   neither C7 nor C13, not wired into curve_B.
   `drafts/check_20261219_cond2_axioms.log` (file sha256
   `f557a615…ebbc5`, matching audit pin): `EXIT:0`, 1.074s; 10/12
   theorems depend on no axioms, `cond2_c13` +
   `cond2_c13_columns_excluded` on `[propext]` only — no
   sorryAx/Classical.choice/Quot.sound. **Allowed:** "standalone
   C7/C13 finite layer Lean-checked EXIT:0, audited, axioms clean
   (10 none, 2 propext-only), finite Bool-data ceiling".
   **Forbidden:** cond2-in-Lean-for-curves, curve_B shrink,
   C7/C13 closed, estimate-up from it. C13 stays GRH=1.
5. **Estimate held:** ~73% unconditional / ~43% LTS-submittable
   (judgement, swarm10; exec1 number stands, rationale updated:
   C19 PASS + t6/t8 v3 + cond2 audit/axioms offset by s=1 blocker
   + halving guard exhaustion; Branch A cond2 landed nowhere).
   Everything else in exec1 §0 stands.

## 1. STATUS.md — exec2 replacements for exec1 §2.1, §2.3, §2.4, §2.5, §2.7

Apply bottom-up as exec1 §2, with these blocks substituted.

### 1.1 REPLACE exec1 §2.1 block (State, L13–23)

```markdown
- **State:** OPEN (2026-12-20 00:32 PST; folded in from
  `drafts/status_2217.md` swarm10 update, superseding all earlier
  sheets and the dated updates below). Spectral tail unconditional
  (hg proved); bridge wiring Lean-checked as assembled (below).
  All Selmer matrices computed, kerDim at/under threshold on every
  curve (Branch B C7=1, C13=2, C19=6 with kerDimUpper=7,
  isoUsed=1; Branch A t6=3, t8=3, t9=4, t10=2, t11=4, t12=7,
  t14=6, t15=5, t16=3, t17=5, t18=11; t19 reuses C19).
  Unconditional curves exactly t4 (ker1), t5 (ker2), C7 (ker1),
  t6 (ker3), t8 (ker3) — bnfcertify=1 each, schema-v2/v3
  verifier-PASS ker bounds; C13/C19/t9–t18 GRH-conditional.
  Full-basis (s=kerDim) σ/cond1 quotable only where exported so:
  C19 (s=6), t6/t8 v3 (s=3); t4/t5/t6/t8 v2 σ was ⟨d0⟩-only s=1,
  its cond1 void (t5/t4 re-export owed). Cond2: C13 PASS N=170
  GRH=1; C7 vacuous; C19 halving not yet run; Branch A t6/t8
  halving guard-exhausted EXIT:4, repricing owed — no Branch A
  cond2 row yet. Standalone C7/C13 cond2 finite layer
  Lean-checked EXIT:0, audited, axioms clean, finite-data ceiling
  only, not wired into curve_B. No real Coleman row yet; small-t
  t3 open; curve_A/curve_B theory fields, cond2 rollout, GRH
  removal and LTS packaging remain. BHV hypothesis as quantified
  is FALSE (Q=0); pronic BHV Q≠0 repair ready, not applied. No
  Left-to-Solve submission. Estimate 2026-12-20 (judgement, not
  measured): ~73% unconditional / ~43% LTS-submittable, held.
  Caps: Branch A cond2 repricing + rollout scaling past t=13
  unpriced, C19 cond2 unrun, no Coleman row, GRH removal
  untouched, LTS theory fields B1/B2/C1/C2.
```

### 1.2 REPLACE exec1 §2.3 block (Last verified checks, L27–46)

Exec1 block stands through the GateCert3 sentence; replace from
"Selmer RESULT lines" to the end with:

```markdown
  Selmer RESULT lines in `drafts/pari_20261219_*_selmer_fast*.log`
  and the export logs below; kerDim ≤ threshold everywhere.
  C19 export2 RESULT rank=46 kerDim=6 sigma_rank=39/39 cond1=1
  isoUsed=1 GRH=1, EXIT:0 (`drafts/pari_20261219_c19_selmer_export2.log`),
  verifier PASS (0 errors, 4 warnings), VERIFY_EXIT:0
  (`drafts/c19_verify.log`): GRH-conditional, kerDimUpper=7;
  warnings (fieldDisc cofactor, quadpair/divpoly
  exporter-asserted, iso) carried. First C19 run died no
  RESULT/EXIT/JSON — not evidence. t6/t8 v3 full-basis exports
  RESULT + EXIT:0, certify mode=2 result=1, verifier PASS
  VERIFY_EXIT:0 (`drafts/pari_20261220_t{6,8}_selmer_v3.log`,
  `drafts/t{6,8}_v3_verify.log`): t6 ker3=threshold slack0
  depUsed=1, 1 quadpair warning; t8 ker3 threshold5 slack2,
  2 warnings. t4/t5 v2 verifier-PASS ker bounds unconditional
  (`drafts/t{4,5}_v2_verify.log`); t4/t5/t6/t8 v2 σ was
  ⟨d0⟩-only s=1 — v2 cond1/sigma_rank void, never quote; quote
  s alongside kerDim, sigmaCols must equal kerDim. C13 finite
  data verifier-PASS post f-truncation fix, GRH-conditional,
  omitted prime [269] justification owed. Cond2: C13 PASS
  N=170/180, Q-verifier ok, GRH=1; N=130 EXIT:4 trust floor
  working. C7 cond2 vacuous, N=90/100 validation GRH=0. Branch A
  halving t6 N=100/140/180 and t8 N=120/160/200 all EXIT:4
  guard/precision (`drafts/halving_t{6,8}_v3_20261220.log`) —
  no cond2 row, repricing owed, tolerance/caps not widened.
  Standalone cond2 finite layer `drafts/h2_stoll_cond2_bridge.lean`
  EXIT:0 1s (`drafts/check_20261219_cond2_bridge_v3.log`, v1/v2
  EXIT:1 superseded), audited (`drafts/cond2_v3_audit.md`),
  axioms EXIT:0 (`drafts/check_20261219_cond2_axioms.log`: 10/12
  no axioms, cond2_c13 pair propext-only); finite Bool-data
  ceiling, not wired into curve_B, S1a/S1c/S1b + C13 GRH remain.
  Fast GP Hilbert helper calibrated at C13 EXIT:0 38.1s. Coleman
  validators self-test PASS (t8 p3, t6 p5); no real Coleman row.
  Certify expiries EXIT:124 (expiry, not success): C13
  full+quotient @3600s; t9–t12 full, t9 quotient+diag @900s.
  Caps are not silently extended.
```

### 1.3 REPLACE exec1 §2.4 block (Open obligations, L47–57)

```markdown
- **Open obligations:** see `OBLIGATIONS.md` (86 extracted rows +
  evidence annex; rows 87–160 still drafted, unmerged).
  Critical path: Branch A cond2 repricing from measured halving
  loss (t6 loss 149 @N=180) then t6/t8 cond2, t9–t18 as GRH
  allows; C19 cond2 halving N=230/240 (isoUsed=1,
  kerDimUpper=7 labels carried); t5 (and t4 uniformity)
  full-basis re-export before any cond1/cond2 quote; cond2
  finite-layer identification/wiring gates (audit ceiling:
  transcribed lists only); real Coleman row (t6 p5 / t8 p3);
  small-t t3; GateCert3 shape/vanishes + pronic BHV repair +
  assembly wiring; GRH removal t9–t18/C13/C19 via δ≤slack
  through `drafts/certify_one.gp` only; LTS packaging (theory
  fields B1/B2/C1/C2; R3 keep H1–H4). [269] justification owed.
  Stage-1 Branch B gate rows necessary-not-sufficient; P₀ gate
  is α₀-unit / c_e Newton polygon (j0 insufficient). Iso rows
  C19 (1), t16 (2), t17 (2) not critical-path (kerDimUpper well
  under thresholds).
```

### 1.4 REPLACE exec1 §2.5 block (Next action, L58–70)

```markdown
- **Next action:** 1 reprice Branch A halving per curve from
  measured loss, rerun t6 then t8 cond2 (one heavy CAS at a
  time; EXIT:4 ladder exhaustion = stop and reprice, never
  widen tolerance); C19 cond2 halving N=230/240 in its slot.
  2 t5/t4 full-basis re-export + verifier (sigmaCols=kerDim
  asserted). 3 cond2 rollout t9–t18 + Lean transcription per
  `drafts/lean_cond2_wiring_plan.md` (C7 tag `im_eq_pi2Gamma`;
  C13 must not shrink curve_B unconditionally while GRH=1).
  4 real Coleman row. 5 small-t t3. 6 GateCert3 theory → pronic
  repair → assembly. 7 GRH removal δ≤slack. 8 LTS packaging.
  Lean checks serialized, main agent only; no Magma licence —
  Stoll σ + parity + Mumford sieve is the generator route.
  Nothing committed/pushed/submitted without Jason approval.
```

### 1.5 Exec1 §2.6 stands; ADD one sentence after it

"σ/cond1 is quoted only with its basis width s, and only when
s=kerDim (full kerBasis, d0Coords in that basis); an s=1 ⟨d0⟩-only
σ is never cond1, however green its RESULT/verifier lines look."

### 1.6 REPLACE exec1 §2.7 (EOF update section)

Same structure, retitle `## Update 2026-12-20 00:32 PST (fold-in of
drafts/status_2217.md swarm10)`, supersession line covering
status_2150/2217 + exec1 freeze, and item (b) must include, in
order: exec1 §2.7(b) landed facts **with** C19 death→export2
RESULT+verifier PASS (4 warnings, kerDimUpper=7, GRH=1) replacing
"relaunch running"; t4/t5 v2 PASS **with s=1 void-σ correction**;
t6/t8 v2 PASS ker bounds → s=1 blocker → v3 full-basis PASS
(s=3, hashes/logs §0.2) → halving EXIT:4 ladders + repricing;
cond2 bridge v1/v2 EXIT:1 → v3 EXIT:0 → audit ceiling + axioms
log (10 none / 2 propext); verifier sigmaCols=kerDim assertion
(old v2 now FAIL intended); estimate held 73/43 with §0.5
rationale. Item (c): carry swarm10+9+8 friction footers from
status_2217 verbatim, do not paraphrase away.

## 2. plan.md — exec2 amendments to exec1 §3

- L3–4: state **2026-12-20 00:32 PST**, estimate ~73%/~43% held.
- Done [x] additions: replace exec1 "C13 cond2 … finite layer
  EXIT:0 pending audit" item with "…finite layer EXIT:0 audited +
  axioms clean (finite-data ceiling)"; ADD [x] "C19 export2
  RESULT + verifier PASS GRH=1 isoUsed=1 kerDimUpper=7 (logs
  §0.1)" and [x] "t6/t8 v3 full-basis s=3 exports verifier-PASS
  certified (logs §0.2)". Do NOT add any Branch A/C19 cond2 [x],
  and do not add t4/t5 cond1 [x] (s=1 void; ker-bound [x] only).
- Landscape L61–76: Branch B C19 = ker6/kerDimUpper7 GRH,
  export+verifier PASS, cond2 unrun; Branch A t6/t8 = certified
  ker bounds + v3 cond1, cond2 guard-exhausted repricing owed;
  hardest remaining = cond2 repricing/rollout + Coleman + GRH.
- Order of attack: item 1 = halving repricing → t6/t8 cond2 +
  C19 halving slot (not C19 exporter, not cond2 audit — both
  done); item 2 = t5/t4 full-basis re-export; rest per §1.4.
- Not-investing ADD: halving off s<kerDim exports; widening
  halving tolerance / extending N ladder past guard exhaustion
  without repricing. Conventions ADD §1.5 σ-width sentence.

## 3. README.md — exec2 amendments to exec1 §4

- L99–102: state 2026-12-20 00:32 PST. Layout line: status_2217
  folded in 2026-12-20 00:32 PST.
- L123–129 block: replace "C19 exporter relaunched running, no
  RESULT yet" with "C19 export2 verifier-PASS, GRH-conditional,
  kerDimUpper=7, cond2 halving not yet run"; replace "cond2
  finite layer … pending audit" with "audited, axioms clean,
  finite-data ceiling only"; ADD "t6/t8 full-basis v3 exports
  verifier-PASS; Branch A cond2 halving guard-exhausted,
  repricing owed, no cond2 row yet; t4/t5 v2 σ was ⟨d0⟩-only,
  cond1 not quotable". No claim stronger than STATUS §1.1.
- Open remainder L139–146: cond2 repricing/rollout first (t6/t8,
  C19 halving, t9–t18), t5/t4 re-export, then exec1 list minus
  "C19 exporter relaunched". Keep "**R1.H2 is not closed.**"

## 4. OBLIGATIONS.md — exec2 amendments to exec1 §5

- Header annex date → 2026-12-20 00:32 PST; §11 title
  "Post-00:32 evidence annex".
- P1 REPLACE: cond2 rollout+audit → audit DISCHARGED at
  finite-data ceiling (identification/S1a/S1c/S1b/GRH gates OPEN);
  C19 exporter DISCHARGED as finite gate (export2 PASS, 4 warnings
  recorded, kerDimUpper=7), C19 cond2 halving N=230/240 OPEN;
  Branch A t6/t8 v3 full-basis exports DISCHARGED as finite gate,
  halving OPEN guard-exhausted (EXIT:4 ladders §0.3, repricing
  owed); t5/t4 full-basis re-export OPEN; t9–t18 rollout OPEN.
  Keep P-id in place, annotate sub-gates, close no row wholesale.
- P3 (t4/t5): finite ker-bound gate DISCHARGED stands; ADD
  "σ/cond1 from v2 void (s=1); full-basis re-export owed under
  P1 before cond1/cond2 quotes; t5 second kernel vector still
  UNIDENTIFIED".
- Row 20 curve_B: replace C19 tail with "C19 ker6/kerDimUpper7
  export2 verifier-PASS GRH=1, cond2 halving unrun; cond2 finite
  layer audited + axioms clean, finite-data ceiling, not wired".
  Row 19 curve_A / Row 48 / Row 50: annotate t6/t8 v3 s=3 cond1
  quotable, halving EXIT:4 repricing, t5/t4 σ void; Row 50 cond2
  route updated likewise. §10 headline: finite-data-complete list
  += "C19 export (GRH), t6/t8 v3 (halving-gated)"; delete
  "cond2 finite layer (audit)" → "(identification-gated)".
- P2/P4–P8 stand as exec1.

## 5. Application order and verification (no Lean/CAS)

1. Re-freeze check: any halving PASS / t5 re-export / C19 cond2
   landing after 00:32 PST = dated delta, never silently merged.
2. STATUS (§1 blocks in exec1 §2 slots, bottom-up), plan, README,
   OBLIGATIONS; then mark status_2217 superseded in place.
3. Grep zero hits in live sections (dated history exempt):
   exec1 §6 list **plus** `relaunched, running`, `no RESULT yet`
   (C19), `pending audit` (cond2 layer), `sigma_rank` quoted for
   t4/t5 v2, `cond1=1` next to t5, bare `kerDim=6` for C19
   without kerDimUpper=7 nearby, `cond2-ready` for Branch A.
   Present: `kerDimUpper=7`, `s=3` (t6/t8), `EXIT:4` halving
   ladders, `propext` axioms line, `73%`/`43%`, `00:32 PST`.
4. Cross-check: unconditional list t4/t5/C7/t6/t8 only; cond1
   quotable set {C7, C13, C19, t6-v3, t8-v3} identical in all
   four docs; OBLIGATIONS never stronger than STATUS.
5. Nothing committed/pushed/submitted; report uncommitted md
   changes awaiting Jason approval.

## Friction footer

- Trouble: exec1 froze 23:52 and was stale within 40 minutes on
  its load-bearing claims again (C19 running → landed PASS;
  cond2 pending-audit → audited+axioms; t6/t8 absent → v2 PASS →
  s=1 σ void → v3 PASS → halving EXIT:4), and the v2 RESULT/
  verifier PASS actively laundered a ⟨d0⟩-only σ as cond1=1 —
  green lines, wrong width, quoted for three status cycles.
- Rule: fold-ins are delta files against a named freeze with a
  superseded-hunk table (this file's shape), never re-issued
  wholesale; and every σ/cond1 quote carries s with
  sigmaCols=kerDim asserted by the verifier, so width errors
  FAIL loudly instead of passing silently.
- Expected effect: applier applies one base + one delta with no
  adjudication, dead/void/guard-exhausted runs stay labelled as
  such, and no future ⟨d0⟩-only σ can masquerade as cond1.
