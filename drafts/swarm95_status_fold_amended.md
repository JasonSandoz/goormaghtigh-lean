# swarm95 — amended STATUS headline fold (paste-ready, NOT applied)

Scope ONLY this file. NO Lean/git/heavy/GHA dispatch/downloads by
author; STATUS.md not edited. This supersedes
`drafts/swarm94_status_fold.md` as the paste source: it applies the
amendments in `drafts/swarm95_integration_checklist.md` §1 (t12
shard-0 correction, run 50859032362 EXIT:0, 16/16) and folds in the
B1 EXIT:0 / C1 EXIT:1 / t18-diag EXIT:4 outcomes the swarm94 fold
omitted, ceilings whole. Main applies §1 verbatim at the top of
`STATUS.md`, above the 2026-12-21 ~09:11 PST fold, filling only the
bracketed time/head/in-flight fields at apply minute, after
re-verifying every pin/absence below — a mismatch is
STOP/re-derive, never stack a second apply. All % are judgement
estimates, not measurements. H2 OPEN; nothing solved, nothing
uploadable, nothing below closes a curve/leaf by itself.

## 1. Exact STATUS headline block (paste-ready)

```markdown
**As of 2026-12-21 [main: fill time PST] (headline fold,
`drafts/swarm95_status_fold_amended.md`, amending
`drafts/swarm94_status_fold.md` per
`drafts/swarm95_integration_checklist.md` §1; head [main: fill sha +
pushed/unpushed state at apply minute]; supersedes the
09:11 PST headline/%/next-step state where it conflicts,
all labels/ceilings below otherwise stand). H2 OPEN
~84% unconditional / ~55% LTS-submittable (judgement,
band ~82–85 / ~53–57; was ~81% / ~55% at 09:11).
Nothing solved, nothing uploadable. The +3 unconditional
is solely the pre-registered t9 cert=1 trigger taken at
its low end; LTS is unmoved because no packaging
artefact landed with it, and the t12 shard-0 landing
below moves no % (delta_paid=0, unscored — do not
re-price on it). Landed since 09:11, ceilings
whole: (1) t9 CERTIFIED — run 50854840015, cap1800,
EXIT:0, elapsed 1050s, slot.log sha256 `ead2820f…bc5b24`,
`RESULT t9_certify mode=diag cert=1 clgp=2 fu=8
total_ms=1050520`, monitor `verdict=CERTIFIED pct=99.98
delta_paid=1 grh=0 closes=none`. Hence bnfcertify=1 at
t9, GRH removed for t9 class group/units only,
delta_class(t9)=0 ≤ B=2 (delta_unit=0 already); tightest
remaining B=2 field is t12 alone. cert=1 closes no
curve/leaf: t9 cond1=0 under Γ=⟨D0⟩ is unchanged
(s=4=kerDim, threshold 6, slack 2, kerSigmaDim=1,
ker σ=⟨v⟩, v=T1=(1,0,1,1), σ(d0)≠0, paircheck PASS),
enlarged Γ=⟨D0,D1⟩ repair is still pending bind RESULT
+ registry update, enlarged-Γ cond2 diag not run
(`diag_lmax=null`, `prod_N=null`), saturation UNKNOWN,
Stage-1/halving ≠ true-Ann, B2a/B2b theory labels
travel; do not quote "t9 unconditional" without that
scope. Stale standing `GRH=1` output labels in t9
bind/registry/config/driver templates must be patched
to cert=1/delta_class=0 before those runs (historical
provenance `GRH=1` inside the survivor RESULT/record
stays verbatim). (2) t12 full bnfcertify is infeasible,
do not re-dispatch or cap-escalate: diag cap600 run
50854910017 EXIT:124 at Phase-1 p=5044021 /
943925415577302 = 0.00053% (~1e8 s extrapolated), no
cert line, delta_class(t12)≤B=2 OPEN, grh=1,
delta_paid=0. BDDF is the only live t12 route:
B0=2e6, shards 0–15 all landed EXIT:0 (16/16) covering
(0,2000000] contiguous, Σprimes=148929,
Σcandidates=Σreduced=148992, Σskipped=0,
`delta_paid=0 grh=1`; shard 0 (0,125000] is run
50859032362, target `drafts/bddf_t12_prod_shard0.gp`,
EXIT:0, `RESULT bddf_t12_production_gp shard=0 lo=0
hi=125000 primes=11730 candidates=11635 reduced=11635
skipped=0 elapsed_ms=37279 delta_paid=0 grh=1` — do NOT
dispatch shard 0 again (the cap900 sketch in earlier
sheets is superseded; it would duplicate 50859032362).
REDUCED alpha records are not yet banked in-tree
(no shard slot.logs banked yet), alpha witnesses
unverified, S_fin prime 1677323 handling is via the
certified scorer only (never hand-sum, scorer-only),
reduced=candidates is forced under asserted/GRH-
conditional clgp=1 and is not principality evidence,
REDUCED alphas unscored. Nothing is scored: no
`RESULT bddf_certified_scorer t=12` exists. Next t12
artefact is 16 banked slot.logs + scorer RESULT only
(shard 0 = 50859032362; shards 1–15 = 50859041304,
50859100746, 50859109588, 50859116416, 50859123149,
50859131135, 50859137698, 50859145843, 50859153137,
50859050440, 50859057753, 50859065622, 50859074393,
50859083047, 50859092293; no shard dispatch); margin>0
would close only the numeric WEAK gate (Poitou Lean
lemma + quotient/H_known accounting still owed,
delta_paid stays 0 until they land, cond2 rows not
de-conditioned), margin≤0 is a priced B0/shape
decision for Jason/main, never silent escalation.
(3) t9 BDDF pairing landed and exact-verified — run
50860145612, EXIT:0, elapsed 9s, banked
`drafts/banked_20261221_t9pairing_50860145612.log`
sha256 `a6efe19d…aff92d`,
`RESULT bddf_t9_pairing_gp candidates=5144 paired0=2572
paired1=2572 skipped=0 B0=50000 delta_paid=0 grh=1`;
independent verifier rc=0:
`RESULT bddf_t9_pairing_verify records=5144
dupes_dropped=0 verified=5144 verified_e0=2572
verified_e1=2572 rejected=0 unverified=0
W_paired_plateau=25.4619 A=6.125 B_taper=13.375
B0=50000 pass=1 scorer_paired_extension_owed=1
delta_paid=0 grh=1`. Numeric margin by scorer-function
arithmetic (NOT a scorer RESULT; scorer does not yet
parse PAIRED): +8.146320 at density-opt, +2.075417
excluding all S weight. Ceiling whole: pairing pays
no delta by itself (`delta_paid=0` as emitted; its
`grh=1` standing label is superseded for the t9 field
by cert=1 above, but the BDDF gate artefact still
owes the scorer PAIRED extension RESULT, Poitou/
explicit-formula Lean lemma, and quotient/H_known
accounting); closes no curve/leaf. (4) Theory/diag
outcomes, none in flight/unknown: B1 run 50854335906
slot.log EXIT:0 at a8ca981 (1760 B, sha256
`c5187f38…dac0a`, banking owed) — B1 statement CHECKED
(statement only, zero instances), discharge still owed
everywhere (B1-weak needs delta_class≤B, B1-strong only
at certify curves modulo B2a-rows), pays zero math debt;
C1 run 50854345325 slot.log EXIT:1 at a8ca981 (8474 B,
sha256 `e7dda817…3b8`, banking owed) — C1 statement
FAILED/UNCHECKED, root cause 0 `import` lines, never
quote C1 as checked; fix owed before any consumer cites
it (main preflights exact minimal Mathlib import —
untested, not diff-ready — edits
`drafts/theory_c1_coleman.lean`, redispatches lean slot,
banks new EXIT+sha), discharge (true-Ann etc.) separate
later debt; t18 subset-diag run 50853836543 at e5bc2e9
(reps 16,32, N=7500 band-top, cap1800 frozen) toy+calib
RESULT pass EXIT:0, tree no RESULT, FAIL halve rep16
depth0 root (deg_w 0..16 inconsistent, deg_w=17
CantorError), EXIT:4, elapsed 1005s, export absent, no
cond2 claim (slot.log 21,582 B, sha256 `fda65230…eadc`,
banking owed); deepest rep16 depth3 / rep32 depth4, max
loss_from_N 3626 — that is not a landed full-diag Lmax,
precision-exhaustion vs real obstruction undecided by
the log, N>7500 rerun is Jason's call (outside
authorised 6500–7500 band), and no t18 prod dispatch is
authorised by any wrapper fix. Remaining delta
debt after t9: t12 B=2 (tightest), t11/t18 B=4,
t10/t14 B=5, t15/t17 B=7, t16/C13 B=8, C19 B=9 — all
delta_class unbounded, GRH-conditional, delta_paid=0,
delta_unit=0, Slot V pays nothing; certify dead/
infeasible everywhere except unattempted t10 quotient
(Jason D2 decision); BDDF production live only at t12,
all other fields pricing-only, feasibility unclaimed.
Ranked remainder: delta_class≤slack t12+ → Coleman
true-annihilator template (t8 Gate1 first, α₀-unit/
c_e Newton gate, j0 banned; promotions still 0, Tier C
0/5 landed) + replication → cond2/defects (t15
EXIT:4 at N=6200 ceiling, Jason decision; t18 diag
EXIT:4 above + prod cap decision; t16/t17 isoUsed=2;
t9 enlarged-Γ bind+diag) → assembly fields 6→7→4 /
pronic topo / φ t10 check / t3 / C19 ortho → Branch B
→ R2 → R3 held last → LTS packaging (theory
B1-checked-statement-only/B2/C1-failed-statement/C2,
axioms-clean leaves, lint, labelled-debt removal; this
is the ~29-point 84→55 gap CAS landings do not touch).
In flight at fold: [main: fill agents + GHA runs with
ages, or "none verified in flight" — never infer from
sheets]. Jason decisions owed: t15 ceiling (default
defer+structural; no N>6200 without his word); D2 t10
quotient certify cap900 dispatch/hold/refuse (silence
= no dispatch); t18 prod cap + any N>7500 rerun;
per-unit pushes (silence = nothing pushed); R3
spend/submit held; cap raises generally remain Jason's,
caps frozen. Status every 5 min per Jason 09:01 PST.
No Lean/git/heavy run for this fold.**
```

## 2. Apply checklist (main only, same turn)

1. Fill brackets from live state at apply minute (time, head
   sha + pushed/unpushed, in-flight agents/GHA with ages).
   Do not copy heads/run states from this draft or swarm93/94
   sheets as current. Do not paste `drafts/swarm94_status_fold.md`
   §1 as-is — its shard-0 clauses are superseded by §1 above.
2. Absences/presences re-checked at apply minute (amended per
   checklist §1): shard-0 RESULT present as quoted (50859032362
   EXIT:0, 16/16); still no `RESULT bddf_certified_scorer t=12`
   and no `RESULT t9_d1_bind pass=1`. If either landed in the
   interval, amend that clause with its RESULT+EXIT+sha instead
   of folding the absence. Likewise if B1/C1/t18-diag slot.logs
   have been banked since audit, replace "banking owed" with the
   banked names + sha256 pins (B1 `c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a`,
   C1 `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`,
   t18 diag `fda65230e4880018e0c12b4ed22aa096930ffc04369cafc2c8050ba1d234eadc`);
   scoring is by slot.log EXIT, never workflow conclusion.
3. Propagate same turn, labels/ceilings whole: plan.md / README /
   OBLIGATIONS.md headline % 81→84 (LTS 55 unchanged),
   t9 cert=1/delta_class=0 scope, t12 16/16 shards EXIT:0
   delta_paid=0 grh=1 scorer owed, pairing verified-but-unpaid
   ceiling, B1 statement-checked/discharge-owed, C1
   failed-statement/unchecked, t18 diag EXIT:4/no-cond2-claim.
   Strike stale t9 GRH-conditional standing labels and stale
   cond1=1 shorthand wherever the fold touches them; keep
   historical provenance labels verbatim.
4. % discipline: 84/55 judgement stands; shard-0 landing, B1
   statement check, and the C1/t18-diag failures move no %.
   No further % move without a pre-registered trigger artefact
   (t8 Coleman promotion EXIT:0 + axioms clean; δ bound at t12;
   cond2 t18/t16/t17 landing) or a named new gate
   RESULT+EXIT+sha. Analogy from t9 cert=1 to any unlanded field
   moves nothing — t12's own diag refutes the analogy by ~5
   orders of magnitude.
5. Next artefacts, in order: bank 16 t12 shard slot.logs (shard 0
   = 50859032362; shards 1–15 per §1 list; slot.log only + sha256
   each, delete bundles; **no shard dispatch**) + scorer RESULT
   (`python3 drafts/bddf_certified_scorer.py --t12-log <16 banked logs>`,
   missing RESULT = failure, read margin/closes_numeric honestly);
   bank B1/C1/t18-diag slot.logs at their sha pins; t9 label
   patch → light bind → registry → enlarged-Γ diag; scorer
   PAIRED extension on the banked pairing log; Coleman Tier C
   landing (t12/t5 first). Sheets re-deriving any of the above
   state are not progress.
6. Acceptance greps after fold: `grep -n '50859032362' STATUS.md`
   ≥1 hit with EXIT:0; `grep -n '148929' STATUS.md` ≥1;
   shard-0-absence wording = 0 hits in the new headline/
   propagation (older superseded folds below may retain history —
   check hits are not in the head block);
   `grep -n '84% unconditional' STATUS.md` in head block;
   `grep -n '50854335906\|50854345325\|50853836543' STATUS.md`
   all present with EXIT:0/EXIT:1/EXIT:4 respectively; scorer
   margin quoted only after `RESULT bddf_certified_scorer t=12`
   exists in a banked scorer log.

FOLD: STATUS headline draft (amended, paste-ready) ready for main
to apply above the 09:11 fold — H2 OPEN ~84% unconditional /
~55% LTS (judgement, band 82–85/53–57, +3 solely pre-registered
t9 cert=1 50854840015 EXIT:0 delta_class(t9)=0≤B=2 GRH off for t9
class group/units only, closes nothing, cond1=0/bind/diag still
owed; LTS unmoved, no packaging artefact); t12 full certify
infeasible (50854910017 EXIT:124, 0.00053% Phase 1), BDDF shards
0–15 EXIT:0 16/16 (shard 0 = 50859032362 EXIT:0, Σprimes=148929,
Σcandidates=Σreduced=148992) delta_paid=0 grh=1, witnesses/
banked slot.logs/scorer owed, WEAK ceiling whole, no shard
dispatch; t9 pairing 50860145612 EXIT:0 exact-verified 5144/5144
margin +8.15 by arithmetic but delta_paid=0, scorer PAIRED
extension + Poitou + quotient accounting owed; B1 50854335906
EXIT:0 statement-checked/discharge-owed, C1 50854345325 EXIT:1
failed-statement/unchecked (0 imports), t18 diag 50853836543
EXIT:4 no cond2 claim, N>7500 Jason's call; ranked remainder
δ t12+ → Coleman → cond2 → assembly → Branch B → R2 → R3 held →
LTS packaging; Jason owes t15 ceiling, D2 cap900, t18 prod cap/
N>7500, per-unit pushes, R3. Trouble: the swarm94 fold was drafted
in parallel with the shard-0 correction and B1/C1/t18-diag sheets,
so pasting it unamended would have minted a false shard-0-absence
headline, quoted a duplicate-dispatch next step, and left three
landed outcomes reading as in flight/unknown. Rule: every swarm's
fold draft is amended by the integration checklist before apply —
stale lines listed by line number, absences re-checked at apply
minute, sibling outcomes folded with ceilings whole; main never
pastes a fold draft unamended. Measure: STATUS head quotes 84/55
+ cert=1 + shard0=50859032362 EXIT:0 16/16 + B1/C1/t18-diag EXITs
before the next 5-min report; duplicate shard dispatches = 0;
intervening headline re-derivation sheets = 0.

Friction footer:
- Trouble: this amendment exists only because swarm94's 10 parallel
  sheets could not see each other — 10/10 (fold) predated 1/10
  (shard-0 correction), 3/10 (B1/C1), and 4/10 (t18 diag) in
  effect, so a whole replacement slot was spent re-issuing the
  fold rather than applying it; STATUS still quotes the pre-cert
  headline meanwhile.
- Smallest fixing rule: fold slot runs last (or fold drafts carry
  an explicit "absences/outcomes re-checked at apply minute" list
  and main amends before pasting, per the swarm95 checklist
  shape); a fold that needs a replacement slot counts as a swarm
  scheduling defect, not new progress.
- Measure: next swarm's fold needs ≤1 stale line found at
  integration and zero replacement fold slots; STATUS head moves
  the same turn a trigger artefact lands.
