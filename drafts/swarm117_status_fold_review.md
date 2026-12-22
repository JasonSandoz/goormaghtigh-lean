# swarm117 lane37 — review of STATUS fold draft vs landed sheets (incl. 7 late)

Scope: audit `drafts/swarm117_status_fold_draft.md` (lane24, HEAD
`acb792a`) against all landed `drafts/swarm117_*.md` at review
time: 27 files = 19 sheets the fold integrated + the fold itself
+ the 7 late sheets its friction footer names as not integrated
(`swarm117_apply_ready_index.md`, `swarm117_c19_pilot_review.md`,
`swarm117_coleman_obligations_review.md`, `swarm117_moonshot3.md`,
`swarm117_poitou_ratify_draft.md`, `swarm117_q2_truncation_review.md`,
`swarm117_t12_dispatch_spec.md`). This file is the only write;
no STATUS/README/plan/OBLIGATIONS/Lean/GHA/git edit, nothing
dispatched, caps frozen. Every verdict below is quoted from its
sheet's RESULT/verdict; this lane ran no CAS/Lean/GHA of its own.

## Verdict

**Fold draft is NOT apply-ready as-is; apply-ready after the
exact amendments A1–A9 below (all mechanical fold-text edits, no
new decision smuggled in).** The load-bearing claims stand
unchanged: % 84/58 judgement unchanged, spans t17 5/5-computed/
iso-owed, t18 11/11, t12 5/7 gap 2, C19 5/6 gap 1, closes=0,
no new delta payment, Coleman promotions=0. No late sheet closes
a leaf, pays delta, promotes Coleman, banks a Lean check, or
dispatches a slot (all seven end `closes=0, delta_paid=0` or
equivalent; moonshot3 KILLED), so §2's "% unchanged" argument
survives the late sheets verbatim — extend its sheet list, do
not re-judge. What the late sheets change is readiness wording:
two items the fold presents as simply dispatchable/adoptable
(C19 pilot, Coleman obligations) have review holes/fixes, one
blocked item now has a paste-ready line (Poitou), one owed text
is now verified exact (Q2), t12 now has a full dispatch spec
with its own ratification list, and a second moonshot is dead.

## A. Exact fold amendments (apply all before folding)

### A1. Census / source list (fold header + friction footer)

Replace the header source paragraph's tail and the friction
footer's "Sheets landing during/after this lane (not integrated…)"
list with: 27 `drafts/swarm117_*.md` landed at fold time (19
integrated by lane24 + fold draft + 7 late sheets, now
integrated by this review); name the 7 late sheets in the source
list. The friction bullet "swarm117 produced 17+ sheets" →
"27 sheets"; its measure ("names every `drafts/swarm117_*.md`
present at lane start exactly once") is met only with A1 applied.
Do not quote `swarm117_apply_ready_index.md`'s census
(`sheets=21`, snapshot ~16:47 PST): it excludes itself and the
fold draft, predates 5 of the 7 late sheets, and its
`dead=moonshot1` is stale (A7). Re-`ls` before acting, per that
sheet's own warning.

### A2. Headline `delta_paid=0` must be qualified (regression risk)

Fold §1/RESULT say bare `delta_paid=0`. STATUS 12:15 (which §1
supersedes only "where they conflict") records t9 delta PAID
STRONG, `delta_class(t9)=0<=B=2, grh=0`, paid STRONG 1/11
(also `swarm117_poitou_ratify_draft.md` header). Bare
`delta_paid=0` in a superseding headline reads as un-paying t9.
Amend every headline/RESULT occurrence to
`delta_paid_new=0 (t9 STRONG stands, 1/11)`; per-lane
`delta_paid=0` quotes inside §4 may stand as sheet quotes.

### A3. C19 pilot: not plain "dispatch (main)" — review holes first

Fold §1 decisions + §4 C19 + §5 item 6 present the 7-lane pilot
as dispatch-ready subject to re-grep. `swarm117_c19_pilot_review.md`
(lane28) verdict: counts all exact vs gap note, caps
`timeout 300` frozen/no raise, but gates G0–G4 are imported
(not in gap note) with three holes and two deviations. Amend
§4 C19 and §5 item 6 to add, as pre-dispatch main acts:
(1) number the intended mass-queue concurrency (pilot
green/inconclusive boundary is otherwise judgement at bank
time); (2) attach a consequence to half-skew >1.5× or drop it;
(3) define "persistent amber = red" (how many amber rounds
before quarter-split); (4) give every gate-created follow-on
lane (extended-pilot amber, quarter, G4 corner) an explicit
`timeout 300` — currently only implied; (5) explicitly accept
or revert the two deviations: c0>0 lanes exclusive-sequential
(split only after EXIT:124) vs gap note's split-under-contention,
and R1 crack73 rerun before C1/C2 vs gap rank 3; (6) add
`isoUsed=1, kerDimUpper=7` to spec §0.3 header ceiling + RESULT
template. Also fold the schedule the fold omitted: pilot 4
parallel under contention, then R1/C1/C2 sequential-exclusive
(spec RESULT `schedule=pilot_parallel_contention_then_R1_C1_C2_sequential_exclusive`).
Span/ceiling unchanged: 5/6, `c5+c6=1`, `isoUsed=1`,
`kerDimUpper=7`, GRH=1 — review confirms, no §3 change.

### A4. Coleman: obligations rows are NOT apply-ready as drafted

Fold §1/§4/§5 say "exact 11 label texts + OBLIGATIONS rows
drafted as proposals, main adoption pending" and queue
"per-label adopt/edit/STOP → emission chain".
`swarm117_coleman_obligations_review.md` (lane25) verdict:
**not apply-ready as-is; apply-ready after 6 exact fixes**
(mechanical, no renumbering, no ceiling change). Amend §4
Coleman + §5 item 5 to insert the 6 fixes between adoption and
paste: (1) row 91 Status lead `OPEN-PUBLISHED —` (Stoll Thm 2.1
precedent rows 73/76); `OPEN as record` (93/96/97) only if fix 2
taken, else `OPEN — record:`; (2) header scope: amend
OBLIGATIONS header in the same edit to admit disposition/
decision records (recommended) or drop 96–97 + retype 93 —
not silent scope creep; (3) cite-by-key: gen keys
`fused_field_name_statement`/`p0_gate_field_name`
(`gen_t8_promotion.py:158-164`) ≠ row keys
`annihilator_vanishes_of_stoll_t8`/`p0_gate_t8` — rename gen
keys or add gen key per row, plus `:150-164` anchor in §12
intro; (4) same edit updates §10 open-row list (add 87–97) +
dated delta line, or notes §12 headline-exempt; (5) reword
"discharged" inside rows 93/95 Obligation cells ("finite side
satisfied…; row remains OPEN" / "finite gate discharged;
disposition OPEN"); (6) fill `<date>` with adoption date and
decide rKnown (add row 98 DRAFT or record deferral in §12
intro). Minor: align row 94 "rows 87–93, 95" vs "87–92 (and 95
finite side)"; normalise Type to `hypothesis (Coleman)`.
Ceilings verified by review, fold §4 stands: numbering 87–97
after contiguous 1–86, no DISCHARGED claim, edit-both-or-neither
89↔93, 91↔94, 92↔95/97, `labels_missing=11, true_ann=0,
lean_fused_ready=0`, promotions=0. Note the review audited
format/ceilings only, not label mathematics — fold must not
upgrade it to a math audit.

### A5. Poitou: ratification is now one paste; journal A/B is main's

Fold §1/§4/§5 say "P1–P6 ratification absent… ratify/override
(main) + journal fetch", lane 2 blocked until main
ratifies/overrides each. `swarm117_poitou_ratify_draft.md`
(lane22) supersedes the form, not the state: paste-ready
recommended line exists (P1 separate `PoitouLinkage`, P2
`cert.B=B`, P3 `d=2^(B+1)` chosen, P4 S_fin rational/ClS/cComp0/
ordinary Nat, P5 absNorm ideal-identity Tier-2 statement, P6
route_b conditional eq3; journal A visual pp.1188–1197 pending;
shape Prop existential), overrides by token-replace-plus-list.
Amend §1 decisions + §4 Poitou + §5 item 3: (a) decision owed
is "paste recommended line verbatim into STATUS + lane-2 brief,
or override tokens" — lane 2 statement-only unblocks on paste,
journal fetch A runs parallel and gates only journal-verified
citation/final P6, not lane-2 statement work; (b) add alt
`journal: B_waiver_by_main` (main's risk, never Jason's; Jason
owes nothing on P1–P6/journal/shape) and alt
`shape: data_witnessData_bundled`, each with its consequence
(preprint-provenance wording / elaboration risk); (c) until A
lands, eq. numbers/forms are preprint-provenance (2005-12-05,
journal spot-checked pp.1185–1187 only). M1 WEAK-only, margins,
fetch list, Miller/Hughes closed: fold stands verbatim.

### A6. Q2: truncation text verified PASS-exact; add P8/EOF caveats

Fold §4 Q2/§5 item 2: "preregister amended truncation rule
P1–P7 at head `acb792a` (amended draft sha `fb9648f2…`,
draft-only, applied=0)". `swarm117_q2_truncation_review.md`
(lane27): verdict PASS-exact, re-derived programmatically —
P1–P7 FIND count=1 each sequentially, patched text byte-identical
to draft §2, 164 lines, diff +55/−23. Amend: (a) disambiguate
shas — draft file sha256 `2b8e2d9c…` (327 lines), §2 canonical
amended text sha256 `fb9648f2…` (164 lines), source
`18f1a117…` (132 lines, still unamended); §1 ledger block =
canonical except head line filled `acb792abf…`, run_id sole
placeholder; (b) applying §2 wholesale ≡ P1–P7 patches, no
separate patch application; (c) record P8 taken/not-taken in
ledger either way (P8 excluded; if taken, 170 lines, sha256
`f220dc04…`); (d) EOF-newline sensitivity: §2 sha assumes one
trailing newline (missing it hashes `d1eb2609…`, same 164
lines — check before re-deriving); (e) head-freshness recheck
in dispatch turn stands (fold already has it). Caps/acceptance/
Jason flag unchanged.

### A7. Moonshots: add moonshot3 KILLED; moonshot2 absent

Fold §1/§4 cover moonshot1 only. Add one line each place:
moonshot3 (`swarm117_moonshot3.md`, Bombieri–Pila/Heath–Brown
determinant method) KILLED — naive exponent 1/2 vs required <0,
any determinant bound `C_t·Y^θ`, θ>0, cannot prove
finiteness/emptiness, height bound does not rescue (C19 stress
θ=0.051 still permits ~6.2), `p`-adic variant collapses to
Chabauty; novel, do not re-propose, zero progress. Note
`swarm117_moonshot2.md` does not exist at HEAD (per moonshot3
novelty check) so no numbering gap is owed an explanation in
STATUS. RESULT token: `moonshot1=killed,moonshot3=killed`.

### A8. t12: fold the dispatch spec (queue, R1–R6, ceilings)

Fold §4 t12 covers pins (a)–(c) only; §5 item 6 "t12 only after
pins/ratification". `swarm117_t12_dispatch_spec.md` (lane15)
now governs dispatch. Amend §4 t12 + §5: queue 9 slots in order
P1 176,904; P2 45,900; P3a 71,524; P3b-neg 153,433; P3b-pos
153,433 (P3b always sign-sharded, rate trigger deleted);
P4a–d 240/240/240/239 v; cap 300 s/slot frozen, PARI timeout
120 s, `block_size=8192`, subset cap 200,000/v,
`auto_resume=0, auto_retry=0`, P5 not dispatched. Pre-dispatch:
C0–C8+M1–M5+pins (a)–(c) fold + C8 checklist in header + grep
gates + segment-only ratification R1–R6 recorded per header
(R1 P4 segment counters, R2 P1–P3 lane-base counters, R3 field
exhaustiveness, R4 dedup/banking, R5 census, R6 hard-kill
merge) — R1–R6 is the one main sign-off dispatch waits on.
Ceilings to carry: span 5/7 gap 2, two distinct e-types needed
(one type ⇒ 6/7 gap 1, no lane stops at first hit/type),
payoff = enlarged-Γ cond2 vacuity/S1b retirement only (t12
cond2 already GRH-conditional), priority below t17/t18 hunts,
torsion gates quoting only, side bucket never banks, verifier
before any span quote, `kerDim=kerDimUpper=7, isoUsed=0`,
GRH=1. Flag the one cross-sheet conflict for main: spec says
P5 pricing is a main-agent call after the outcome matrix;
apply-ready index C3 lists "t12 P5" under Jason — fold must
pick one owner (recommend spec's wording, P5 launch still
needs fresh pricing either way) and not quote both.

### A9. Next queue + decisions: reconcile with apply-ready index

Fold §5 orders Jason t17 first, then Q1/Q2/Q3, Poitou, t14,
Coleman, C19/t12/delta. `swarm117_apply_ready_index.md`
(lane26) classifies A1–A6 apply-ready now (Q3, Q1, Q2, t14,
C19, delta t15/t16/t17), B1–B3 blocked-main (Poitou, Coleman,
t12 R1–R6), C1 phi post-12 event, C2 t17 cap Jason, C3/C4
Jason caps/retries/downstream. Amend §5 to the A/B/C
classification (it is the better dependency order: Jason's t17
cap does not gate A-items), with these corrections so the index
is not folded stale: A5 C19 demoted to "apply-ready after A3
holes/deviations owned"; B2 Coleman gains A4's 6 fixes; B1
Poitou governing sheet is now the ratify draft (A5); A3 Q2
classification is the index's own guess (paste = routine vs
decision) — main confirms or moves A3 to B; dead list gains
moonshot3 (A7). Amend §1 decisions-owed to add index C3/C4
items the fold omitted: any cap/B0 raise or same-shape retry
(Q1/Q2/Q3 OOM/timeout/truncation, delta cap>900/re-shard), C19
mass-queue after pilot timing, Tier-1 named-theory fields as
LTS basis, Poitou step 10i vs 10ii, R3 held — all Jason,
none authorised by defaults `1:R4b 2:defer 3:B+C 4:B+D
5:hold-R3`. Also add t17 non-acceptance outcomes the fold §4
omits: `routeb_truncated_cap` (kill not triggered, cap>400 =
fresh Jason ask), `routeb_partial1` (`isoUsed=1,
kerDimUpper=6`, no auto second tranche), `routeb_incomplete`
(finding, not evidence) — cap400 leaves 330 tests, m6 likely
truncates, so STATUS must not imply discharge-or-kill is
exhaustive.

## B. Verified, no amendment (fold quotes check out)

- §3 spans/evidence/ceilings vs t17 gap+routeb, Q1 repin
  (crack24 11/11 chain), t12 pins (5/7, sixth record rejected),
  C19 gap (5/6, `c5+c6`, crack73 unquotable 104,607,360):
  RESULT lines match fold quotes, incl. diag run 50900521298
  `verdict=genuine_routeA_closed exactCertAccepted=0/70
  control=7/7`, t17 `isoUsed=2, kerDimUpper=7`, t18 tag
  `im_eq_pi2Gamma_enlarged`/`q_computed=0`/Stage-1/GRH=1.
  Do-not-quote list stands; add to it: Coleman rows 87–97
  without "proposal + 6 fixes" (A4), C19 pilot "green" without
  numbered concurrency (A3), Poitou journal citation without
  preprint provenance until A lands (A5).
- Q1 (scratch absent, 1,161,963 B/6,049 lines, sha `badac5ae…`,
  source `afa12638…`/harness `c0ef26ec…` committed, retired
  77-file trap), Q3 (manifest 12/12 `eae67f51…`, banked 0/12,
  cheap-first order, phi_post12 fold-once-after-banking),
  delta (t14 32/32 verifier owed, wrapper 16 lines `a1c6ecf8…`
  not on disk, branches A–D, t15–C19 margins negative at frozen
  B0), Coleman labels (11 texts, L1 desk `[(0,0)-∞]` fix),
  moonshot1 kill: all match sheet RESULTs; late sheets do not
  touch them except as noted in A4/A6/A9.
- % unchanged (§2) and "no cap/N extended by this fold": stand.

## C. Amended RESULT line for main's fold

```text
RESULT swarm117_status_fold_review verdict=apply_after_A1_A9 pct_unconditional=84 pct_LTS=58 pct_unchanged=1 spans_unchanged=t17_5over5_iso_owed,t18_11over11,t12_5over7_gap2,C19_5over6_gap1 amendments=A1_census27,A2_delta_paid_new0_t9_STRONG_stands,A3_c19_pilot_3holes_2deviations_followon_cap300,A4_coleman_obligations_6fixes_not_apply_ready_as_is,A5_poitou_paste_ready_line_journalAB_main,A6_q2_PASS_exact_P8_EOF,A7_moonshot3_killed,A8_t12_dispatch9_R1R6_P5_owner_conflict,A9_queue_ABC_C3C4_decisions_t17_nonacceptance_outcomes closes=0 delta_paid_new=0 dispatched=0 lean_run=0 git_write=0 EXIT:0
```

## Friction footer

- Trouble: the fold draft was already stale on arrival by 7
  sheets, and the apply-ready index (itself a late sheet) was
  stale within its own snapshot (21 sheets, `dead=moonshot1`,
  B2/A5 pre-review) — three layers of "current state" at one
  HEAD, each correct at writing. Rule: fold/index sheets carry
  snapshot time + sheet count + exact filename census (A1), and
  main re-`ls drafts/swarm117_*.md` and diffs against the census
  before applying any of them; a census mismatch voids
  readiness wording, not span/ceiling quotes. Measure: zero
  folds applied with census ≠ on-disk count.
- Trouble: readiness adjectives ("dispatch-ready", "paste-ready",
  "apply-ready") travelled without their review state — C19
  pilot and Coleman obligations both needed a second lane to
  find holes/fixes the first lane's RESULT did not flag. Rule:
  a spec/proposal sheet's RESULT carries `reviewed=0` until a
  review lane lands, and fold drafts quote readiness only with
  the review verdict attached. Measure: grep STATUS fold for
  "ready" without a review-sheet cite = 0.
- Guessed: A8 P5-owner recommendation (spec over index) and A9
  adopting A/B/C queue order are judgement calls for main;
  A3/A4/A5/A6/A7 are transcriptions of late-sheet verdicts.
  Measured: all 27 sheets' RESULT/verdict lines, fold §1–§5
  against them, STATUS 12:15 t9 headline. Not verified: any
  sheet's underlying CAS/Lean claims beyond its own RESULT;
  label mathematics (A4) and gate thresholds G0–G4 provenance
  (A3) remain as their review sheets left them.
