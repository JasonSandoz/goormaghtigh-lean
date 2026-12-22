# swarm117 lane24 — STATUS fold draft (main applies; NOT applied here)

HEAD `acb792a` on `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
This file is the only write in this lane: no STATUS/README/plan/
OBLIGATIONS/Lean/GHA/git edit, nothing dispatched, caps frozen.
Sources: landed swarm117 sheets t17 (`swarm117_t17_gap.md`,
`swarm117_t17_routeb_spec.md`), C19 (`swarm117_c19_gap.md`,
`swarm117_c19_pilot_spec.md`), t12 (`swarm117_t12_pins_gap.md`),
Poitou (`swarm117_poitou_lemma.md`, `swarm117_poitou_fetch_list.md`),
Q1 (`swarm117_q1_t18_repin.md`, `swarm117_q1_scratch_check.md`),
Q2 (`swarm117_q2_repin.md`, `swarm117_q2_truncation_amended.md`),
Q3 (`swarm117_q3_repin.md`), Coleman
(`swarm117_coleman_labels.md`, `swarm117_coleman_obligations.md`),
delta (`swarm117_delta_next.md`), moonshot1
(`swarm117_moonshot1.md`); plus same-head t14/phi prep sheets
noted in §4 so main does not fold them twice. Every RESULT below
is quoted from its sheet; this lane ran no CAS/Lean/GHA of its own.

## 1. Paste-ready headline (supersedes STATUS 12:15 where it conflicts)

**As of 2026-12-21 (swarm117 fold draft at `acb792a`; supersedes
the 12:15 headline's span figures and next-step list where they
conflict, all other labels/ceilings stand). H2 OPEN ~84%
unconditional / ~58% LTS-submittable (judgement, UNCHANGED from
12:15 — see §2). Nothing solved, nothing uploadable, closes=0,
delta_paid=0, Coleman promotions=0. Corrected orbit spans,
ceilings whole: t17 5/5 in the computed kernel, iso discharge
owed (`isoUsed=2`, quote `kerDimUpper=7`, never bare `kerDim=5`,
GRH=1); t18 11/11 (crack24 chain banked, enlarged-Γ cond2
vacuous at tag `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1,
`q_computed=0`, Lean slot still owed); t12 5/7, gap 2, no closing
generator in artefacts (the claimed 6/7 sixth record is
rejected/missing, GRH=1); C19 5/6, gap 1, no closing generator
in artefacts (unique missing functional `c5+c6=1`,
`isoUsed=1`, `kerDimUpper=7`, GRH=1). Span is not saturation,
cond2, Coleman, or delta at any slice. Poitou: the one owed
lemma is M1, explicit-formula `P ≤ A`, WEAK `delta ≤ B` only,
never STRONG/de-conditioning; live fetch list is now BDF08
journal pp.1188–1197 visual read only (Miller/Hughes/preprint
closed as fetch targets), P1–P6 ratification absent, so
t10/t11/t12/C13 numeric closes stay blocked, `poitou_owed=1`.
Q1/Q2/Q3 re-pinned at `acb792a`, none dispatched: Q1 t18 scratch
absent (build+commit scratch only, ~1.16 MB; source+harness
already committed), Q2 8-field bridge owed amended-truncation
preregistration at this head, Q3 phi t10 manifest 12/12 intact,
banked 0/12. Coleman t8: exact 11 label texts + OBLIGATIONS
rows drafted as proposals, main adoption pending,
`labels_missing=11`, `true_ann=0`, `lean_fused_ready=0`.
Delta t14–t18/C19: no new payment; t14 is the only near field
(32/32 shards banked, verifier owed), t15–C19 margins negative
at frozen B0, B0/cap raise is Jason's. Moonshot1 (square sieve /
delta-method square detection) KILLED, exponent 1/2 vs required
<0. Decisions owed: t17 Route B exact-test cap 120→400 (one
slot, Jason/main); C19 pilot dispatch (caps frozen 300 s/lane,
main); Coleman label adopt/edit/STOP per label (main); Poitou
P1–P6 ratify/override (main) + journal fetch; any B0/cap raise
(Jason); R3 held last, R6 deferred. No cap/N extended by this
fold.**

## 2. Why % is unchanged

No swarm117 sheet closes a leaf, pays delta, promotes Coleman,
banks a Lean check, or dispatches a slot: every sheet ends
`closes=0, delta_paid=0` (Coleman `promotions=0`; Q1/Q2/Q3
`dispatched=0, lean_run=0`). The span corrections are
bookkeeping corrections to already-banked artefacts (crack30 at
t17, crack24 at t18) plus one downgrade (t12 6/7→5/7), each
still under GRH=1 and, at t17/C19, iso ceilings; t18's 11/11
still owes its Lean+axioms slot and delta/saturation/Coleman.
Prep that removes ambiguity (Poitou fetch list narrowed to one
journal read, Q-repins, Coleman paste-ready texts, delta
pricing) de-risks the next steps but is not math progress toward
a close, so moving either % on it would be padding. Main may
re-judge only when a gated item actually lands (Route B
discharge, Q1/Q2/Q3 green, Poitou M1 discharged, t14 verifier
pass, Coleman adoption+emission).

## 3. Corrected spans — evidence and ceilings

| Slice | STATUS 12:15 / brief | Corrected | Evidence (sheet RESULT, EXIT:0 unless noted) | Ceiling / still owed |
|---|---|---|---|---|
| t17 | 4/5, "one more generator" | **5/5 computed kernel, iso-owed** | crack30 two x4=1 hits, each 4/5→5/5; swarm112 audit hits 3/3, mutations 6/6; lane recheck rem=0 2/2, ranks 4,5,5; diag run 50900521298 `verdict=genuine_routeA_closed exactCertAccepted=0/70 control=7/7` | `isoUsed=2, kerDimUpper=7` (true s may be 7, up to 2 more classes post-discharge); no cond2 row quotable; sigma/pi2 recompute, saturation, Coleman logs, delta owed; GRH=1 |
| t18 | 10/11 | **11/11** | crack24 hit c11=1, 10/11→11/11; enlarged recompute pi2 1024→2048=im_sigma, mutations 64/64; independent verifier span 11/11, mutations 136/136, lean_binding=1 | tag `im_eq_pi2Gamma_enlarged` only, GRH=1, Stage-1, `q_computed=0, isoUsed=0, kerDimUpper=11`; Q1 Lean+axioms slot owed; delta/saturation/Coleman S1a/S1c owed. Never bare "t18 cond2=1" |
| t12 | 6/7 (claimed sixth record) | **5/7, gap 2** | `span=5/7 gap=2 closing_generator_in_artefacts=none sixth_record=missing_6over7_rejected hits_needed=2_distinct_e_types screen=e=(c4,c3xor_c5)` | Two distinct e-type hits needed; pins (a)–(c) exact amendments sheeted, dispatchable only after C0–C8/M1/M5 + pins + segment-only ratification; GRH=1, delta_paid=0 |
| C19 | 5/6 | **5/6 (stands)** | `closing_generator_in_artefacts=0 base_rank=5 annihilator_unique=c5plusc6`; only raising hits in crack corpus are crack30 at t17, C19 cells hits=0; light CAS base_rank 5, annihilator masks [0,48] | `isoUsed=1, kerDimUpper=7`, GRH=1; crack73 unquotable (104,607,360), crack74/84/92 headerless; even a raising hit owes iso+saturation+Coleman+delta |

Do-not-quote list for main's fold: t17 "4/5 / one generator
short" (stale brief premise), bare t17 `kerDim=5`, t18 "10/11"
and bare "t18 cond2=1", t12 "6/7", C19 any raising hit, Poitou
STRONG/de-conditioning language for M1, Coleman label texts
without "proposal, main adoption pending".

## 4. Lane-by-lane fold notes

- **t17 Route B** (`swarm117_t17_routeb_spec.md`): sole remaining
  iso path now Route A is genuinely closed. One GHA slot,
  `drafts/t17_v4_dispatch.py --run-routeb-slot`, correct ref
  only, pool baseline 70 → m5 (972) → m6 (2916), stop at v=2
  span 16/16; acceptance `routeb_discharged` only, kill
  `routeb_exhausted_lt2` only. Gate: exact-test cap 120→400,
  Jason/main decision, not authorised by defaults
  `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`. Best case retires the 2
  owed v=2 rows and unlocks staffing t17 cond2; closes no leaf.
- **C19** (`swarm117_c19_gap.md`, `swarm117_c19_pilot_spec.md`):
  gap is a genuine missing generator, not bookkeeping (modulo
  unquotable pieces). Dead, do not re-queue: old queue ranks
  1/2/3/5, deg13–16 w7|3| (~2.81B), (12,9)|3|, w5–6|3|, w7|2|.
  Dispatch-ready 7-lane spec, caps frozen 300 s/lane: deg17
  w7|3| pilot 4 lanes (box 2,110,524,416, deferred 68%),
  (16,8)|2| c0>0 2 lanes (210,038,400), crack73 rerun 1 lane;
  deg18 gated. Mandatory re-grep by (deg,w,profile,piece)+exact
  count at launch; raising iff `c5+c6=1`.
- **t12** (`swarm117_t12_pins_gap.md`): pins (a) M1b lane base,
  (b) M1b non-segment list, (c) M3 non-segment list given as
  exact amendments with fold map/grep gates; export sha256
  `b5efe3fd…fb01`. No producer dispatch until the pin/ratification
  conditions in the RESULT line are met.
- **Poitou** (`swarm117_poitou_lemma.md`,
  `swarm117_poitou_fetch_list.md`): owed lemma is M1
  explicit-formula `P ≤ A`, not the bridge; rows t10 B=5,
  t11 B=4, t12 B=2, C13 B=8, margins +9.545/+3.777/+2.184/+8.647,
  WEAK only. Correction: do not re-fetch Miller (closed,
  swarm110, method precedent only), Hughes (closed, swarm109),
  or the preprint (closed modulo journal); AMS 403 retry and
  document-host OCR (p.1187 ceiling) ruled out. Live list:
  BDF08 journal pp.1188–1197 visual — eq3 F regularity, Thm 5.1
  eq16, eq18–21/eq21 visual, Poitou bib entry. P1–P6 (+ journal
  A/B, Prop-vs-data) ratification absent; lane 2
  (`PoitouLinkage.lean`) blocked until main ratifies/overrides
  each. `poitou_owed=1, delta_paid=0, grh=1`.
- **Q1 t18** (`swarm117_q1_t18_repin.md`,
  `swarm117_q1_scratch_check.md`): source 81-file (sha256
  `afa12638…d7e`, 81 theorems) and axioms harness (`c0ef26ec…`)
  now committed at `acb792a`; commit owed shrinks to scratch
  only. Scratch recipe verified in-memory: cp+sed lines 93–173,
  predicted scratch 1,161,963 B / 6,049 lines, sha256
  `badac5ae…32a`, 81 unique theorems/prints, name sets equal;
  scratch not written, absent on disk. Dedupe: 0 runs at
  `acb792a`. Retired 77-file/scratch (`de60d0e1…`/`a8e75ebe…`)
  must not be dispatched (one-infix name trap). Main: build
  scratch, hash-check, path-scoped commit, one lean slot
  (1800/60, oai=false).
- **Q2 assembly** (`swarm117_q2_repin.md`,
  `swarm117_q2_truncation_amended.md`): target/imports/workflow
  unchanged 850d710→acb792a, fields=8, dedupe clean (newest run
  50900521298 at 850d710, 0 in flight, 0 banked bridge logs).
  Owed by main pre-dispatch: preregister amended truncation rule
  P1–P7 at head `acb792a` (amended draft sha `fb9648f2…`,
  draft-only, applied=0) + fresh head dedupe/sha recheck.
  Acceptance conjunctive: target EXIT:0 + 7×OAI EXIT:0/sha +
  RSS/head, bank both logs; caps inner3600/job180 frozen;
  same-shape retry/cap raise is a Jason flag.
- **Q3 phi t10** (`swarm117_q3_repin.md`): manifest 12/12 OK
  (sha256 `eae67f51…42a6b`), banked 0/12, dispatch set 12
  cheap-first (common,row2,row3,row6,row9,row0,row1,row7,row8,
  row5,row4,assembly), kind=lean inner600/timeout30 oai=false,
  correct ref; dedupe last-100 active=0. Prior monolith shape
  stays do-not-retry. Same-head `swarm117_phi_post12.md` sheets
  post-12/12 banking/axioms/mutations (stale scratch
  `phi_axioms_scratch.lean` do-not-dispatch) — fold once, after
  the 12 actually bank.
- **Coleman t8** (`swarm117_coleman_labels.md`,
  `swarm117_coleman_obligations.md`): paste-ready 11 label texts
  for `gen_t8_promotion.py:150-164` (10 verbatim from swarm110,
  L1 coordinate fix applied: desk `[(0,0)-∞]`, not `(y,W)`
  `[(0,1)-∞]`) + proposed OBLIGATIONS §12 rows 87–97, both
  proposals only, NOT applied. Main owes per-label
  adopt/edit/STOP (edit-both-or-neither across gen file +
  ledger); after adoption, selftest/header updates, fused
  emission, serialized Lean, axioms, mutations in order.
  Ceiling even after clean flip: `true_ann=0`, promotions=0,
  t8 not closed.
- **Delta** (`swarm117_delta_next.md`): t14 ceil 45.9673,
  W_actual 45.8967 excl. S (−0.0706), +2.9419 incl. S odd
  (expected), 32/32 shards banked, verifier=0 — cheapest next is
  1 shard0 verify slot cap900, wrapper missing (same-head
  `swarm117_t14_wrapper_check.md`/`swarm117_t14_main_sequence.md`: wrapper
  16 lines sha256 `a1c6ecf8…`, compile OK, not on disk; commit
  gap = wrapper + shard0 log only; branch A EXIT:0 verified
  14165/rejected 0 → price 31, B EXIT:124 → stop/reprice,
  C rejected>0 → stop/diagnose, D gate fail → void, no
  auto-retry). t15 margin −3.76 (B0 frozen 3e6), t16 −9.23
  (6e6), t17 −22.1, t18 −32.7, C19 −34.4 at frozen/default B0;
  next bounded steps priced per field (envelope/slope cap900),
  t18/C19 defer. B0 or cap raise = Jason. `delta_paid=0`.
- **Moonshot1** (`swarm117_moonshot1.md`): square sieve /
  DFI delta-method square detection KILLED — no local
  obstruction (density ~1/pair), Weil-bound exponent 1/2
  independent of d vs required <0, height bound does not rescue
  (C19 `e^{35.45}` still permits ~5×10⁷). New mechanism, now
  dead; do not re-propose. `delta_paid=0, closes=0`.

## 5. Next queue (main-held, in dependency order)

1. Jason/main: t17 Route B cap 120→400 yes/no → one slot.
2. Main: Q1 scratch build+commit+dispatch; Q2 preregister
   P1–P7 at `acb792a` then dispatch; Q3 dispatch 12 cheap-first.
   (Serialized locally; GHA parallel per kind+target, correct
   ref, RESULT+EXIT in slot.log required.)
3. Main: Poitou P1–P6 ratify/override + BDF08 journal
   pp.1188–1197 fetch → M1 discharge (unlocks t10/t11/t12/C13
   WEAK rows together; still not STRONG).
4. Main: t14 wrapper+shard0-log commit → 1 verify slot cap900.
5. Main: Coleman per-label adopt/edit/STOP → emission chain.
6. C19 7-lane pilot (re-grep gate first); t12 only after pins/
   ratification. Delta t15 envelope cap900 checkpoint-first if
   slots free; t16 low priority; t17 slope at most 1; t18/C19
   deferred. R3 held last, R6 deferred, caps frozen throughout.

RESULT swarm117_status_fold_draft head=acb792a pct_unconditional=84 pct_LTS=58 pct_unchanged=1 spans=t17_5over5_computed_iso_owed_kerDimUpper7,t18_11over11,t12_5over7_gap2,C19_5over6_gap1 poitou=M1_WEAK_only_fetch_journal_pp1188-1197_P1P6_absent q1=scratch_absent_commit_scratch_only q2=preregister_P1P7_owed q3=manifest12of12_banked0of12 coleman=labels11_proposal_adoption_pending_promotions0 delta=t14_verifier_owed_rest_negative_frozenB0 moonshot1=killed decisions=t17_cap120to400_Jason_main,C19_pilot_main,coleman_adopt_main,poitou_P1P6_main,B0_cap_Jason closes=0 delta_paid=0 dispatched=0 lean_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: STATUS 12:15 span line ("gap 1 on all hard slices",
  t17 4/5, t18 10/11) was already stale against banked
  crack30/crack24 artefacts, and swarm117 briefs inherited the
  stale premise — two lanes spent their opening re-deriving that
  the generator hunt was moot. Rule: any brief quoting a span
  must cite the RESULT line it came from (crack/audit sheet +
  EXIT), and a fold lane checks spans against the newest
  crack/audit RESULTs before copying STATUS. Measure: next
  swarm briefs carry span citations; zero lanes open with
  "brief premise stale".
- Trouble: t12 travelled as 6/7 on a sixth record that does not
  exist in artefacts — a span claim with no RESULT behind it
  survived multiple folds. Rule: span numerators are quotable
  only with a banked RESULT+EXIT naming the raising hit(s);
  otherwise quote the last RESULT-backed span and flag the
  claim as rejected/missing in the same line (as §3 does).
  Measure: grep STATUS fold for span fractions lacking a
  RESULT cite = 0.
- Trouble: swarm117 produced 17+ sheets at one head with
  overlapping scope (two Poitou, two Coleman, two Q1, plus
  t14/phi sheets outside the named fold list), so "integrate
  landed sheets" required dedupe judgement the brief did not
  price. Rule: fold brief lists exact sheet filenames, and
  same-head sheets outside the list are folded in one line
  each (done in §4) rather than silently dropped or
  double-counted. Measure: fold draft names every
  `drafts/swarm117_*.md` present at lane start exactly once.
- Guessed: % unchanged (judgement call, justified in §2, main
  may override); next-queue ordering across independent lanes.
  Measured: sheet RESULT lines and verdicts quoted above, HEAD
  `acb792a`, STATUS 12:15 headline text. Not verified: any
  sheet's underlying CAS/Lean claims beyond its own RESULT.
  Sheets landing during/after this lane (not integrated, main
  folds next): `swarm117_apply_ready_index.md`,
  `swarm117_c19_pilot_review.md`,
  `swarm117_coleman_obligations_review.md`,
  `swarm117_moonshot3.md`, `swarm117_poitou_ratify_draft.md`,
  `swarm117_q2_truncation_review.md`,
  `swarm117_t12_dispatch_spec.md`.
