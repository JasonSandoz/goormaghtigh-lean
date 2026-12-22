# swarm121 t12 gap2 — next producer/audit step (caps frozen)

Date: 2026-12-22. Audit only: no Lean/GHA/git/CAS run by this lane;
this file is the only write. H2 OPEN, `delta_paid=0`, `closes=0`,
GRH=1 at t12. Caps frozen throughout (300s/lane; PARI 120s;
subset cap 200,000; no P5, no cap raise proposed).

## Verdict first

**Verified span is 5/7, gap 2. Nothing has moved since swarm117:
no producer has run, no hit record exists, and the cheapest next
step is not a new search design — it is main's R1–R10 sign-off
(zero compute), then one fold/grep audit, then the smallest
norm-screen producer (P2) as a single capped pilot.** Two
independent raising hits of distinct `e`-types are required for
7/7; one hit only reaches 6/7. Payoff ceiling unchanged:
enlarged-Γ cond2 vacuity / S1b retirement only (t12 cond2 already
landed GRH-conditional); this does not close t12, delta_class,
Coleman, 3-saturation, or H2, and stays below C19/t17 gap work.

## Verified span evidence (what is actually on disk)

- Pinned export `drafts/t12_selmer_fast_v3.json`, sha256
  `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`:
  t=12, Branch A, g=11, e=23, kerDim=kerDimUpper=7, isoUsed=0,
  omittedModelBadPrimes=[], certifyResult=0 (GRH=1)
  (`swarm116_t12_D0_recompute.md`, EXIT:0, <1s recompute).
- Orbit+D0 coords recomputed from that export (not transcribed):
  basis {D0,D3,D6,D7,D12} with coords D0=`[0,0,0,1,0,1,0]`,
  D3=`[0,1,0,0,0,0,1]`, D6=`[1,0,0,0,0,0,0]`,
  D7=`[1,0,1,1,0,1,1]`, D12=`[0,1,0,0,0,0,0]`; non-basis
  D21=D0+D3+D7, D23=D0, D24=D0+D3+D6+D7+D12. All basis φ≤6≤g, so
  no Mumford-reduction debt in the base basis. Calibrations:
  D0 vs exported `d0Coords`/`sigmaD0`, relations A/B, drop-each-
  basis-gen mutations 5/5 (span 5→4).
- Annihilator (dim 2): `w1=[0,0,0,0,1,0,0]`,
  `w2=[0,0,0,1,0,1,0]`. Screening test verbatim:
  `e(c)=(c[4], c[3]^c[5])`; raising iff `e(c)≠(0,0)`, types
  `(1,0),(0,1),(1,1)`; 7/7 needs two verified hits of distinct
  nonzero types.
- **6/7 rejected, not merely unverified:** it traces only to
  swarm110's flagged brief transcription; grep found no sixth-
  generator `(u,v,coords)` record, no `HIT t=12`, no P1–P4
  RESULT, and `mumford_gap.py`'s own header says gap 2
  (swarm116 D0; re-confirmed swarm117 pins_gap, export re-hashed).
  Stale echo to ignore: `swarm118_assembly_audit.md:45` still
  says "gap-1 t12" — superseded by D0/pins_gap; do not quote it.
- `mumford_gap` boxes-run at t12 is **not on record** (no banked
  RESULT log; constants BOX2=200/BOX3=16/BOX4=8/BOX5=3 vs
  crack19 header's 120/8/5/no-deg5). Producer cells below are
  disjoint from the larger reading, so this does not block them;
  it only forbids quoting deg≤5 dense boxes as searched.

## Where dispatch actually stands

Producer design is done and reviewed; execution is not started:
specs `swarm116_t12_P1_script_spec.md`, `swarm116_t12_P2P3_spec.md`,
`swarm116_t12_P4_spec.md`, exclusion table, corrections C0–C8,
minor pins M1–M5 + pins (a)–(c), dispatch spec
`swarm117_t12_dispatch_spec.md`, sign-off package
`swarm117_t12_signoff_package.md` (signed=0, applied=0,
dispatched=0). No P1–P4 producer script exists in `drafts/`
(only specs; `crack19.py`/`crack20.py`/`mumford_gap.py` are the
machinery precedents). swarm118/120 status folds still list
"t12 P1–P4 ratification (main)" as blocked-on-main. Denominators
(frozen): P1 ternary m=6..11 = 176,904; P2 sparse = ≤47,320;
P3a box-2 m=6,7 = 75,000; P3b box-2 m=8 = 312,500 (2 sign shards
of 153,433 counted); P4 v-first = 2,017 factorisations. P5
(m=9, 1,562,500) queue-only, not proposed here.

## Cheapest next step (in order; stop at first gate that fails)

1. **Main sign-off, zero compute (the actual blocker).** Sign
   R1–R10 in `swarm117_t12_signoff_package.md` §Sign line,
   explicitly accepting or declining the two priced exceptions:
   E1 backstop-450 occupancy (wrapper kill, zero extra counted
   work) and E2 peak-10 verifier slot; drop-in alternates
   pure-A R9 / V2 R10 exist if declined, no redraft needed.
   H1/H2 fold clauses and §D nits ride in the same sign-off.
   Recommendation: accept as written — it is the reviewed text
   (G1–G5 PASS) and declining buys only occupancy/concurrency
   purity at the cost of the unbounded-in-flight / verifier-queue
   consequences priced in §B. This is a main decision, not Jason's
   (no cap raise, no R3).
2. **One fold/grep audit lane (paper + grep, no CAS).** Apply
   consequential edits (ratify fixes 1–5 + f5_fixed edits 1–8 +
   H1/H2 + nits) to dispatch spec §5/§1/§2/§4/§6 and RESULT
   token; verify C0–C8 + M1–M5 + pins (a)–(c) folded, dispatch
   §1 grep gates pass, C8 checklist present. Acceptance: a
   one-page `fold_ok=1` RESULT naming each grep and its hit
   count; any miss returns to main, not worked around in-lane.
   This is cheaper than writing any producer against unratified
   semantics and is the pre-dispatch gate §1 already requires.
3. **Single producer pilot: P2 only, cap 300s.** Write
   `drafts/t12_P2_sparse.py` from the P2P3 spec (crack20 norm-
   screen machinery retargeted; ≤47,320 candidates — smallest
   norm-screen denominator, ~3.7× smaller than P1; P4's 2,017
   are factorisations with the heaviest census/segment surface,
   so not cheapest to implement correctly). Header records
   ratification, export sha256, basis coords, `e(c)` screen,
   C8 checklist. Calibration: Φ₇ quadrinomial-profile recovered
   non-raising. Stop rules verbatim: no stop at first hit/type;
   stop only on two candidate distinct `e`-types (each spawning
   the R10 independent verifier, hard 300s, inputs `u,v,
   candidate_ref`,sha256 only) or denominator exhausted /
   300s start-deadline. Null kills only the P2 sparse cell —
   quote as such, never as absence. Hit ⇒ verifier-confirmed
   only counts; one confirmed type = 6/7 gap 1 (then P1 is the
   priced second-hit continuation), two distinct = 7/7 span-full
   (then enlarged-Γ registry/Lean row, serialized check).
4. **Only if P2 null:** P1 (176,904, crack19 verbatim) next,
   then P3a; P3b/P4/P5 stay queued until a measured screen rate
   from P2/P1 justifies staffing them. Do not parallel-launch
   all 8 lanes: payoff is S1b retirement, and a P2 pilot prices
   the screen rate that P3b sharding depends on.

Explicitly not proposed: re-deriving span (settled), new producer
spaces, P5, cap raises, mumford_gap re-run (disjoint but lower
value than P2), or quoting any span above 5/7 before a
verifier-confirmed hit record exists.

RESULT swarm121_t12_gap2_next span=5/7 gap=2 sixth_record=missing_6over7_rejected basis=D0,D3,D6,D7,D12 screen=e=(c4,c3xor_c5) hits_needed=2_distinct_e_types export_sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 producers_run=0 producer_scripts_on_disk=0 blocker=main_R1_R10_signoff_E1_E2 next=signoff_then_fold_grep_audit_then_P2_pilot47320_cap300 P5=not_proposed payoff=S1b_retirement_only isoUsed=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: state is spread over swarm116 (D0, gap_next, three
  producer specs) + swarm117 (pins_gap, dispatch, signoff) with
  swarm118 still echoing rejected "gap-1 t12"; confirming
  "nothing ran" required grep for HIT/RESULT records plus a
  script-existence check, not one status line.
- Guessed: P2-before-P1 ordering is judgement from denominators
  (47,320 vs 176,904) and crack20 precedent, not a measured t12
  screen rate — hence pilot-then-price rather than full launch;
  accept-E1/E2 recommendation is judgement, main may decline
  via the priced alternates without invalidating steps 2–3
  except for the R9/R10 wording variants.
- Rule that would help: status folds must not carry span
  fractions without the D0 citation (script + basis + w + sha256);
  the rejected 6/7/gap-1 has now survived into swarm110,
  swarm116's title, swarm117's brief, and swarm118 — fourth
  recurrence of the same provenance failure.
