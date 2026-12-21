# swarm83 3/10 — STATUS top-fold v2 (draft, NOT applied)

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Single STATUS top-fold draft adjudicating the contradictions in
`drafts/swarm82_status_check.md` §3 (2026-12-21 ~08:55 PST).
Main agent alone applies §2 to STATUS.md (anchor: above STATUS.md:8,
the 08:15 defaults fold) and propagates per §3 same turn.
Sources: swarm82_status_check (full), STATUS.md:1-160,
swarm80_status_fold, build_status_fold_0855, gate_status_fold_exec,
swarm81_void_lean_slot / swarm81_t3_kill / swarm81_serial_rule
(heads), apply_delta_results_fold. Swarm83 siblings runs2/
bank_ledger were skeletons ("FOLD: pending") at writing — in-flight
states below are as-of swarm82 and MUST be re-read at apply minute.

## 1. Adjudication of swarm82 §3 contradictions (verdicts)

Evidence hierarchy applied throughout: GHA step timings / banked
RESULT+EXIT+verifier in one slot > sheet assertion; a sheet with
root-cause proof > a sheet with shorthand; fact-of-regime ≠
rule-change (only Jason/main-on-record changes a rule).

| # | Contradiction | Verdict for the fold | Why |
|---|---|---|---|
| 3.1 | 50847253259: VOID-failed-unknown (swarm81_void) vs φ t10 in flight, timeout 120m (build/gate/apply_phi/next_gha) | **VOID wins as state; identity UNRESOLVED.** Fold as VOID failed lean slot, target unknown, 0 artifacts, Run slot failed ~277s, Upload skipped. φ t10 stays Lean-UNCHECKED, check owed whole. The φ-in-flight wording is **not folded** unless main produces the dispatcher one-liner (kind/target/head/cap) before applying — then swap in clause 2-alt (§2 note) and fold it as φ-attempt-failed-inconclusive instead. Either way: no same-shape retry, no OOM/syntax/slow inference; 50845845193 SIGTERM 143 likewise inconclusive. | swarm81_void re-checked `gh` step timings 16:52Z; the four φ sheets assert identity with no dispatcher record cited — exactly the failure swarm82 friction names. Assertion without record cannot outrank timings. |
| 3.2 | t3 G2: "NOT unlocked, main adjudicates retroactive vs re-dispatch" (swarm81_t3_kill) vs "G2 unblocked, not run" (gate sheet) | **swarm81_t3_kill is adjudication of record.** Fold false-kill root cause + corrected bar; G2 gate = **NOT unlocked** until main records retroactive acceptance (recommended by kill sheet) or corrected re-dispatch. "Unblocked" wording is superseded, not folded. No re-dispatch authorised by this fold. | Kill sheet proves root cause (poly disc 1430784=2^8·3^5·23 vs field d_K=89424=2^4·3^5·23, ratio 16=4²=index², basis {1,z,z²,z³/2,z⁴/2}; 89424 pre-existing in user_sigma_snippet_audit). Gate sheet is shorthand with no bar. Folding "unblocked" first breaks pre-registration. |
| 3.3 | Parallelism: 3 concurrent = breach, restore one-at-a-time (swarm80/81 serial_rule) vs per-target parallel = landed intended regime (build/next_gha/gate) | **Split fact from rule, fold both.** Fact: GHA concurrency is per kind+target since `832c958`; distinct targets DO run parallel on separate runners; the 16:40Z triple overlap happened under that regime. Rule: agents.md/STATUS one-heavy-at-a-time + Lean-serialized-main-only was never amended on the record, and no Jason instruction changing it is quoted in any sheet — so the fold does **not** declare parallel the rule. It records: GHA lane operates per-target-parallel in fact; local lane unchanged (gate B, one heavy, Lean serialized main-only); main/Jason must either amend agents.md to bless per-target GHA parallelism (with dispatch log) or restore single-slot dispatch — until then every dispatch carries a same-minute dispatcher one-liner and parallel dispatches are flagged, not silently normalised. 16:40Z concurrency is recorded as regime-fact under an unamended rule, neither retro-blessed nor scored breach in STATUS. | Both camps describe the same mechanism; they differ on legitimacy, which no draft can settle. Folding either legitimacy claim alone would bake an unmade decision into STATUS (swarm82 §4.1). |
| 3.4 | Three competing fold vehicles, none applied (swarm80_status_fold, build_status_fold_0855, gate_status_fold_exec + apply_* cards) | **This sheet is the single vehicle; the other three are superseded as fold vehicles** (their evidence is absorbed below with labels; per-slot apply_* cards remain acceptance checklists, not fold text). Main supersedes the three in place on applying §2 (one-line header each) so no fourth live vehicle remains quotable. swarm80's queue-discipline/one-slot wording is superseded by §1-3.3; its per-lane verdicts not restated below stand as audit record, not STATUS text. | swarm82 §3.4/§4.9: stacking vehicles is the friction. One paste-ready block (§2) + supersede-in-place ends it. |

Non-contradictions folded as swarm82 states them (no adjudication
needed): headline H2 OPEN ~81%/~55% judgement unchanged, δ_class
unbounded, GRH labels unchanged; venue local→GHA + balloon; heads
churned (re-measure at apply, do not quote sheet heads as current);
t15 N ceiling delegated "Your choice" → main set 6200 cap1800 frozen
(delegation quoted, superseding STATUS:57-61 "still owed"); t9
paircheck PASS-shaped but **unbanked** (swarm81 checklist V1 open);
δ t16 Slot V PASS pays-nothing; δ t15 RESULT missing — blank in §2,
never inferred; void/refused ledger; defaults unpropagated to
plan/README/OBLIGATIONS/agents (0/4).

## 2. Exact STATUS top-fold text (paste-ready; fill [brackets] at apply minute)

```markdown
**As of 2026-12-21 (venue/run fold v2, swarm83 3/10,
`drafts/swarm83_status_fold_v2.md`, adjudicating
`drafts/swarm82_status_check.md` §3; supersedes the 08:15 defaults
fold's operational wording where restated below — venue, gates,
launch order, N-ceiling-owed, paircheck-owed, one-heavy wording —
and supersedes fold vehicles `swarm80_status_fold.md`,
`build_status_fold_0855.md`, `gate_status_fold_exec.md` as fold
text; supersedes no checked result: bridge69/t8-finite EXIT:0,
defaults picks `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`, δ_class
unbounded everywhere, GRH labels unchanged all stand. HEAD
re-measured at fold: [main: fill sha + tree state; sheet heads
68807b0→832c958→cabb6b7→482f1c8 are history, not current; name the
approval basis for each landed push]. Nothing is
committed/pushed/submitted without Jason's fresh approval for
that specific action.) H2 OPEN, estimate unchanged ~81%
unconditional / ~55% LTS-submittable (judgement, not
measurement) — no run below pays a field, curve, or GRH label.**
Venue: heavy work now runs on GitHub Actions `heavy-slot.yml`
(runner 15GiB/~14GiB avail, Lean v4.34.1/Mathlib d13f23b7, apt
pari-gp ≠ local Sage GP 2.17.4, provenance in log); local VM
balloon 6,443,824 kB, effective ~1.8GiB, local gate B
(MemAvailable ≥1024 MiB + SwapFree ≥512 MiB, never lowered
in-slot) fails routinely and remains the local gate. The 08:15
fold's local ≥2GiB gates for φ t10/paircheck and local launch
order are superseded for the GHA lane; local Lean-serialized-
main-only stands. Concurrency fact: GHA group is per
kind+target (`832c958`), distinct targets run parallel, same
target serialises. Concurrency rule: agents.md one-heavy /
serialized-Lean text is unamended and no Jason change to it is
on record — parallel GHA dispatch is therefore flagged regime-
fact, not blessed rule, until main/Jason amend agents.md (with
dispatch log) or restore single-slot dispatch; every dispatch
records a same-minute one-liner (run id/kind/target/head/cap)
and no sheet quotes a run's target/state without it or `gh`
step timings. Sequencing per Jason: one reduction at a time,
R1.H2.R1 leaf H1 = Branch A (y≡0 mod 6) first, then Branch B
(y≡2 mod 18), R2, R3 held; solved leaf → package → LTS; bare
"H1" banned (R1.H1 Yuan / R3-internal H1 differ). t15 N ceiling:
delegated by Jason ("Your choice"), set by main at 6200,
cap1800 frozen — supersedes "still owed, must not be invented"
above; EXIT:4 authorises no rerun/higher N.
Landed (acceptance = RESULT+EXIT+verifier same slot; labels
whole): smoke lean `h2_valuation_kill.lean` 50845431550 EXIT:0,
peak RSS 2.03GB. t9 paircheck PASS-shaped 50848701579 (gp,
`t9_paircheck_ready.gp`, head `832c958…`, EXIT:0, 3s)
`RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1
calls=38`, vsigns all +1, dsigns −1 at j=12,13,17,19; labels:
v3, GRH-conditional, kerDim 4/threshold 6/slack 2,
kerDimUpper=4, s=4=kerDim, cond1=0/kerSigmaDim=1, isoUsed=0,
depUsed=0, clgp order 2, verifier PASS — pays σ pairing values
only: cond1=0 genuine, no cond1→1, no GRH drop, no
halving/cond2, % unchanged. NOT yet banked: swarm81_paircheck_
fold checklist open (V1 main confirms `832c958` contains fix
`1a789ab`, script sha vs pin, fresh-dated slot.log); until
banked, "paircheck owed" lines below are superseded-by-this-
paragraph, not deleted. t3 probe 50848709075 (gp, head
`832c958…`, EXIT:0) `RESULT t3_field_probe disc=89424
disc_ok=0 clgp_order=1 fu_count=2 n2=1 n3=2 n23=2` is a FALSE
KILL (adjudication of record `swarm81_t3_kill.md`): bar
conflated polynomial disc 1430784=2^8·3^5·23 (Lean `discr_g`)
with field disc d_K=89424=2^4·3^5·23 (PARI `nf.disc`), ratio
16=4²=index² for basis {1,z,z²,z³/2,z⁴/2}; probe printed the
expected value. Corrected bar: disc_ok tests 89424. G2 gate
NOT unlocked until main records retroactive acceptance
(recommended) vs corrected re-dispatch; "G2 unblocked"
wording elsewhere is superseded. Labels: bnfinit
GRH-rigorous until certify (certify=1 cite =
pari_20261219_t3_certify_toy2.log only); t3 = rank-1 + p13
Coleman, not Exact-3, threshold 0, slack −1. δ Slot V t16
PASS 50851319589 EXIT:0 `RESULT t16_valuations rankV=40
kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1` — s=0
identification as pre-registered, pays nothing toward
δ_class; t16 GRH-conditional, kerDim=3/kerDimUpper=5,
isoUsed=2, δ_unit=0, δ_class unbounded, honest B=8. δ t15
Slot V 50851564083 success 35s, RESULT [main: copy verbatim
from artefact before applying — do not infer]; ceiling =
pre-registered (0,2)-shave kill, B=7, δ_class unbounded.
Void/refused ledger (none evidence about its target, none
same-shape retry): 50847253259 VOID failed lean slot (Run slot
failed ~277s, Upload skipped, 0 artifacts, target unknown —
φ-in-flight claims for this id in build/gate/apply_phi sheets
are NOT folded absent a dispatcher record; φ t10 split
remains Lean-UNCHECKED, check owed whole on GHA);
50846501482 paircheck GP syntax error, no RESULT, EXIT:0 =
failure; 50846493139 t3 cancelled (old concurrency group);
50845845193 φ exit 143 SIGTERM inconclusive, not OOM/syntax;
50850933151 δ t16 first dispatch refused rc99 (missing
`--main-agent-held`), not gate failure.
In flight at swarm82 writing [main: re-read states at apply
minute, incl. swarm83 runs2/bank_ledger]: R4b t9 diag
50850919084 (gp certify_one, `T=9 MODE=diag`, cap600 frozen,
diagnostic only, R4d held, no auto-escalate); t15 B diag
50850926820 (N=6200, toy/calib/tree 600/600/1800, reps 16,32,
export DISCARD; GRH-conditional/Stage-1/s=kerDim=5/isoUsed=0;
EXIT:4 = precision exhaustion, EXIT:0 prices prod Np only);
δ t10 Slot V 50851706711 cap300 pending, B=5; assembly kill
lean check dispatched/pending. Caps frozen, no in-slot
escalation, missing RESULT = failure even on EXIT:0.
Unchanged, restated so silence is not movement: promotions/
true-Ann/Coleman-closed still 0, R3 held, δ_class unbounded
everywhere, GRH labels unchanged, bridge69/t8-finite stand.
**Next:** bank paircheck (V1+sha+slot.log) then strike the
five "paircheck owed/≥2GiB" lines; record t3 retroactive-
accept vs re-dispatch and G2 state; settle GHA parallelism
rule in agents.md or restore single-slot; φ t10 Lean check
dispatched fresh on GHA with dispatcher one-liner (not a
retry of 50847253259's unknown shape); fold in-flight results
same turn they land. **H2 remains OPEN.**
```

Clause 2-alt (ONLY if main produces dispatcher record proving
50847253259 was φ t10 before applying): replace the
50847253259 ledger sentence with: "50847253259 φ t10 lean
attempt failed inconclusive (Run slot failed ~277s, Upload
skipped, 0 artifacts, dispatcher record [cite]); φ t10 remains
Lean-UNCHECKED, no same-shape retry, no OOM/syntax inference."
Do not fold both clauses.

## 3. Apply checklist (main only, same turn; not STATUS text)

1. Fill brackets: re-measured HEAD/tree + push approval bases;
   δ t15 RESULT verbatim from artefact; in-flight states
   re-read (swarm83 runs2/bank_ledger + `gh`), incl. any
   R4b/t15B/δt10/assembly landings since swarm82 — if landed,
   move to Landed with RESULT+EXIT+verifier, never leave stale
   "in flight".
2. Decide/record before applying: dispatcher record for
   50847253259 (else default VOID clause stands); t3
   retroactive-accept vs re-dispatch (else G2 stays locked as
   folded); parallelism rule amendment vs single-slot restore
   (else flagged-fact wording stands). Folding with defaults
   is valid; folding the opposite claims without the record
   is not.
3. Insert §2 above STATUS.md:8; do not edit defaults/08:14
   fold bodies (supersession is by reference, as prior folds).
4. Propagate same turn to plan.md/README.md/OBLIGATIONS.md/
   agents.md (currently 0/4 carry even 08:15 defaults):
   defaults picks, venue, N=6200 delegation, paircheck state,
   t3 corrected bar/G2, δ rows, parallelism fact-vs-rule,
   plan head (kill `14cc796`-as-head). Grep stale phrases —
   "paircheck owed", "N ceiling owed", bare "H1", dropped
   GRH/Stage-1/iso labels — fix hits in same edit.
5. Supersede in place: swarm80_status_fold, build_status_
   fold_0855, gate_status_fold_exec (one-line header → this
   sheet); stale queue sheets swarm79_queue §0 identity
   assumption, r1h1_gha_queue. Apply_* cards stay as
   acceptance checklists only.
6. Do NOT: quote sheet heads as current; infer t15 RESULT;
   fold "G2 unblocked" / "φ in flight (50847253259)" /
   "parallel is the rule" without the §3.2 records; move %;
   drop any GRH/Stage-1/isoUsed/s=kerDim label; commit/push/
   submit on this draft's authority.

## Friction footer

- Trouble: adjudication was possible only as conditional
  defaults because the deciding records (dispatcher one-liner,
  t3 acceptance, rule amendment) live in chat/main, not repo —
  three of four contradictions are record-absence, not evidence
  conflict. Smallest fixing rule (adopt swarm81_serial_rule +
  swarm82): dispatch/acceptance/rule-change each write their
  one-liner to a named repo log same minute; a fold sheet may
  then adjudicate outright instead of drafting clause-alts.
  Measure: next status fold contains zero bracketed main-fill
  items except HEAD/RESULT-verbatim.
- Trouble: in-flight table stales within one swarm (siblings
  runs2/bank_ledger pending at writing), so any paste-ready
  fold is born with a re-read step. Rule: fold text carries
  run ids+caps+ceilings (durable) and states only as
  "at writing [re-read]" — adopted in §2; measure = zero
  stale-state corrections after apply.
- Guessed: nothing. All run ids/RESULTs/labels quoted from
  swarm82_status_check and named sheets; author ran no
  gh/git/Lean/heavy; t15 RESULT and current HEAD deliberately
  left blank rather than inferred.

FOLD: swarm83 3/10 STATUS top-fold v2 draft (not applied) adjudicates swarm82 §3 — 50847253259 folds as VOID-unknown-target (φ t10 UNCHECKED owed, φ-in-flight unproven absent dispatcher record, clause-alt supplied), t3 false-kill disc 89424≠1430784 with G2 NOT unlocked pending main retroactive-accept record ("unblocked" superseded), GHA per-target parallelism folded as fact under unamended one-heavy rule (legitimacy = main/Jason decision, dispatch one-liner required), swarm80/build0855/gate_exec superseded as vehicles by this single paste-ready fold (venue GHA+balloon, N=6200 delegation, paircheck PASS-shaped-unbanked labels whole, δ t16 PASS pays-nothing, t15 RESULT blank-verbatim, void ledger, in-flight R4b/t15B/δt10/assembly re-read at apply, H2 OPEN ~81%/~55% δ_class unbounded GRH unchanged) + same-turn propagation to plan/README/OBLIGATIONS/agents.
