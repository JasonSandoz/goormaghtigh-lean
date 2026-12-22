# swarm113 — exact next main dispatch order (NOT dispatched)

Date: 2026-12-21. Light lane only: NO git/Lean/GHA/CAS run here, no
dispatch; this file is the only write. Sources (only):
`drafts/swarm112_dispatch_queue2.md`,
`drafts/swarm112_t14_gha_shard0.md`,
`drafts/swarm112_c19_R1_gp_slot2.md`.
H2 OPEN; delta_paid=0, closes=0 throughout. Caps frozen everywhere;
no cap raise / R3 / B0 raise without Jason. `timeout_minutes` is
headroom only, never a cap extension.

## What the two newer sheets change vs queue2

- **t14 (queue2 #4, was "venue decision"): venue now decided.**
  Next t14 dispatch is exactly ONE GHA kind=python calibration slot
  on a new distinct wrapper target
  `drafts/bddf_t14_verify_shard0.py` (verbatim template in
  `swarm112_t14_gha_shard0.md`), `progress_every=10` (not patched
  default 1000), inner 900 / timeout_minutes 30. Wrapper does NOT
  exist yet — main creates it. Expected branch B (EXIT:124, priced
  by last PROGRESS `ms_per_rec`); completion needs ≤63.5 ms/rec vs
  observed local 2202–5044 ms/rec loaded (~0.5–1.5 s/rec corrected
  guess, not quotable). Serial local full fold (>7373 s lower
  bound) and shards 1..31 remain NOT to be dispatched.
- **C19 R1 gp (queue2 #5, was "not dispatch-ready, no script, no
  cap"): script + cap now pinned.** Target
  `drafts/swarm112_c19_R1_gp_calib2.gp` (verbatim gp block in
  `swarm112_c19_R1_gp_slot2.md`; v1 target must NOT be dispatched),
  kind=gp, inner 1800 / timeout_minutes 60, parisize=2000000000.
  Target file does NOT exist yet — main creates it byte-identical.
  Gate discharge = timing+export only; T1 still needs sieve
  controls (i)–(iii) + exact κ counts. Do not dispatch T1 on
  timing alone.
- **Order unchanged from queue2** (value/cost): enlarged bridge >
  t16 bundle > bridge 8-field > t14 shard0 > C19 gp calib2 > phi.
  Concurrency group is per kind+target and all six items have
  distinct kind+target, so items 1–5 parallelise against each
  other (phi's 12 also parallelise per target); the order below is
  the sequence main works the preconditions/dispatches in, and the
  priority if slots are scarce — not a serialisation requirement.
  Same-target re-dispatch queues, it does not replace: exactly one
  dispatch per item, `gh run list` dedupe check before each.

## Global preconditions (every item, main-held, before its dispatch)

1. Commit state is UNKNOWN for every item (no lane ran git). GHA
   checks out the ref, not the working tree: verify the sha256
   pinned below (where one exists), commit/push within Jason's
   standing H2 approval scope, record the pushed head sha.
   Uncommitted bytes = stale/wrong-sha green. STOP on any sha
   mismatch; do not dispatch and reprice.
2. `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` on every
   command (wrong-ref runs are vacuous). Never copy a snippet
   lacking it.
3. Acceptance is the artefact bundle, never run colour: download
   `heavy-slot-log`, bank `slot.log` fresh-dated in drafts/, quote
   head sha (= pushed head), `EXIT:0`, `elapsed_seconds`, peak RSS.
   kind=lean emits no `RESULT` of its own — acceptance triple is
   EXIT+RSS+head. kind=python/gp: missing RESULT = failure even at
   EXIT:0. Any head/target mismatch = void dispatch, discard.
4. No same-shape retry on red/OOM/timeout; no cap raise in-lane.
   Expiry is a finding; reprice from the banked artefact.

## Dispatch order

### 1. Enlarged bridge Lean (t18+t15+C13) — 1 slot, kind=lean

- Target: `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
- sha256 (pinned): `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
  (5,968 lines, 81 theorems/80 defs, imports=0, sorry/admit/axiom_decl=0,
  generator `--check` byte-identical EXIT:0)
- State: verifier/binding PASS all three slices (t18 span 11/11,
  pi2=im=2048, mutations 136/136; t15 span 5/5, pi2=im=32,
  mutations 33/33; C13 span 2/2, pi2=im=4, mutations 37/37,
  omitted269=1). Tag `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1,
  q_computed=0 — never bare "cond2=1"; not quotable until Lean
  EXIT:0 + axioms.
- Caps: inner 1800 / timeout_minutes 60 / oai=false. NOTE: 1800/60
  is enlarged-bridge precedent, NOT a frozen cap pinned in
  preflight — main confirms at dispatch; confirming is not a raise.
- Preconditions: sha verify + commit/push + record head (global);
  bank the three verifier/binding .log/.json pairs with the slot
  artefact; axioms harness owed AFTER EXIT:0 (file has no
  `#print axioms`; 4 new t18 theorems minimum, t15/C13 slice
  theorems too, all 81 if cheap; each ⊆ {propext,
  Classical.choice, Quot.sound}).
- Fallback pre-registered: OOM/timeout ⇒ split per-theorem/per-row
  (phi precedent), do not retry same shape.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
# expect afa12638…d7e, STOP otherwise; commit/push, record head
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

On EXIT:0 + axioms: t18/t15/C13 finite layers quotable jointly with
their verifier RESULTs; retire t18 halving fork for cond2. Until
then no headline move.

### 2. t16 v4 bundle — 1 slot, kind=python

- Target: `drafts/t16_v4_dispatch.py`, args `--run-slot`
- sha256: exporter pin `12b96c51…7979` is recorded TRUNCATED in
  queue2 — full sha is not in the three source sheets; main gets
  it from `--print` and matches against committed bytes. Do not
  quote the truncated form as a pin.
- State: Branch A, GRH-conditional, v3 rank53, kerDim=3,
  kerDimUpper=5 (quote upper while isoUsed=2), threshold13,
  cond1=1, sigma_rank=33/33, cond2 iso-gated, δ_class unbounded.
  No v4 RESULT+JSON+verifier bundle landed — that is what this
  slot buys. Bare kind=gp rerun buys only a partial; do not
  substitute.
- Caps (frozen): toy 120 s + exporter 900 s + verifier/mutation
  300 s; inner 1200 / timeout_minutes 60 (install headroom only;
  slot apt-installs pari-gp, version ≠ Sage-env 2.17.4, printed
  in-slot). exactTests ≤120, factorpadic prec40 fixed, p=2 only
  on Hensel failure. Fresh dated log; never overwrite v3
  baseline/JSON.
- Precondition: `python3 drafts/t16_v4_dispatch.py --print` pin
  check first (exporter/verifier/v3-JSON pins vs committed bytes
  on the ref); pin drift = STOP and reprice, do not dispatch.

```bash
cd ~/workspace/goormaghtigh-lean
python3 drafts/t16_v4_dispatch.py --print   # pin check first, STOP on drift
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t16_v4_dispatch.py \
  -f args="--run-slot" \
  -f inner_timeout_seconds=1200 -f timeout_minutes=60
```

Acceptance bundle (all same slot): toy RESULT + exporter RESULT +
export JSON sha256 + verifier PASS on new JSON + mutation rejected.
Reject/stop-and-report if: toy fails; RESULT missing at any stage;
cond1/sigma_rank/clgp drift vs v3 (cond1=1, sigma 33/33,
clgp=[1,[],[]]); kerDim>5; exactTests>120; verifier FAIL; mutation
accepted; any pin drift. Tiers: full (exactCertAccepted≥2,
isoUsed=0) ⇒ bare kerDim quotable as exact s (GRH label rides),
cond2 halving unlocks as separate own-Lmax-priced slot (stale
N=7670 banned; prod cap is Jason's with Lmax in hand); partial
(isoUsed=1) ⇒ quote upper bound, gate closed, reprice, no
auto-rerun; none (isoUsed=2) ⇒ result not failure, Route C / new
cert design priced fresh, never a cap raise. Even full PASS:
δ_class, Coleman true-Ann, Lean wiring, LTS fields owed; closes=0.

### 3. Bridge 8-field (steps 6+7) — 1 slot, kind=lean, oai=true

- Target: `h2_spectral_bridge_full.lean`
- sha256 (pinned): `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  (`BridgeInputs` :3103, 8 fields; steps 6+7 APPLIED, Lean EXIT
  unknown both; banked bridge logs 0/70)
- Caps (frozen): inner 3600 / timeout_minutes 180 / oai=true.
- Preconditions: (a) FIRST `gh run list` check for an existing
  bridge-target run to bank instead of duplicating (step-7 gate
  required step-6 green folded; none in drafts — waived/stacked or
  unbanked artefact, UNKNOWN); (b) sha verify + commit/push +
  record head (global). t20/t22 oleans present locally,
  committed-status per draft sheet only — if uncommitted, slot
  fails at import = venue gap, not proof failure. Step 4 (8→7,
  out-sha `4e3ea054…17b1c4c`, truncated in source) must NOT stack
  before this green; kill-olean venue owed separately.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance: bank `slot.log`+`oai.log` as
`drafts/banked_20261221_bridge_<runid>.log` (+oai sibling), 7×
`OAI <m> EXIT:0`, sha256 OK ×7, target EXIT:0, elapsed/RSS/head,
fields=8 covering steps 6+7; axioms scratch for
`prime_factor_of_rawSol`/`exists_prime_two_mod_three`/`not_mod12_four`
⊆ {propext, Classical.choice, Quot.sound}; docs 10→8 same turn (main).

### 4. t14 shard0 GHA calibration — 1 slot, kind=python (NEW shape)

- Target: `drafts/bddf_t14_verify_shard0.py` — DOES NOT EXIST YET.
  Main creates it verbatim from `swarm112_t14_gha_shard0.md`
  (thin wrapper: `load_export()` then
  `verify_logs([Path("drafts/banked_t14_shard0/slot.log")],
  5000000, progress_every=10)`; no args). Distinct target is
  load-bearing: concurrency group `heavy-slot-python-<target>`
  excludes args, so targeting `drafts/bddf_t14_shards.py` would
  queue/serialise. sha256: none exists until created — main
  records sha256 + pushed head before dispatch; do not invent one.
- Caps (frozen): inner 900 / timeout_minutes 30 / oai=false,
  args empty, env empty; B0=5000000, A=B_taper=32.5,
  ceiling=45.9673. No cap/B0/plateau change in-lane.
- Preconditions (all on the dispatched ref): patched
  `drafts/bddf_t14_shards.py` (`--progress-every` flag),
  `drafts/bddf_t14_verify_shard0.py` verbatim,
  `drafts/banked_t14_shard0/slot.log` (producer RESULT shard=0
  lo=0 hi=156250 paired=14165 skipped=0 B0=5000000, EXIT:0).
  Exactly one dispatch; no parallel shard slots; no in-lane retry.
  Labels frozen: delta_paid=0, poitou_owed=1, grh=1; no margin
  quotable from this slot or any partial.

```bash
cd ~/workspace/goormaghtigh-lean
# create drafts/bddf_t14_verify_shard0.py verbatim from swarm112_t14_gha_shard0.md
sha256sum drafts/bddf_t14_verify_shard0.py drafts/bddf_t14_shards.py \
  drafts/banked_t14_shard0/slot.log   # record all three; commit/push, record head
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= \
  -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
```

Record run id; bank artefact `slot.log` verbatim (suggested
`drafts/banked_t14_verify_shard0/slot.log`). Common acceptance
head: kind python, target as above, args empty, head = dispatched
head, `PROGRESS parse … recs_so_far=14165`, then
`PROGRESS verify_start logs=1 records=14165 dupes_dropped=0`.
Branches (pre-registered, full text in source sheet):
A complete pass (EXIT:0, verified=14165 rejected=0 pass=1) ⇒ only
then price shards 1..31 as distinct wrappers, predicted wall_K ≤720 s
each, else chunk/reprice; B timeout priced (EXIT:124 + ≥1 verify
PROGRESS with ms_per_rec — likely) ⇒ STOP, dispatch nothing
further, raise no cap, parent reprices (optimise vs sub-shard
chunk ≤⌊720000/x⌋ records vs Jason cap decision); C
rejected/unverified >0 ⇒ STOP, diagnose that record first; D void
(head/target/args mismatch, missing PROGRESS, EXIT:0 without exact
branch-A RESULT) ⇒ discard as evidence, parent decides fresh
single dispatch. No branch moves delta_paid/poitou_owed/grh or
closes anything; Stage 2 (W_S scorer) gated on 32/32 verified.

### 5. C19 R1 gp calibration v2 — 1 slot, kind=gp (NEW, script pinned)

- Target: `drafts/swarm112_c19_R1_gp_calib2.gp` — DOES NOT EXIST
  YET. Main creates it byte-identical from the gp block in
  `swarm112_c19_R1_gp_slot2.md`. v1 target must NOT be dispatched
  (timing only, strands the sieve half). sha256: none exists until
  created — main records sha256 + pushed head BEFORE dispatch.
- Caps (frozen): inner 1800 / timeout_minutes 60 / oai=false,
  parisize=2000000000, one session, no sharding. Sample: 32 f=1
  prime ideals, 4 bins × 8, p∈[1000,2000], ≤4 f≥2 labelled F2
  never pooled. Kill line: mean >1.40 s/call (T2 step 2 >2
  core-hours). Ceilings: GRH=1, isoUsed=1, kerDimUpper=7,
  delta_paid=0, closes=0; calibration/prep, no (B_max,H) absence
  claim.
- Preconditions: create target verbatim + sha/head recorded
  (global); `gh run list` dedupe check (duplicate = second paid
  slot). Named untested risks (no local gp): complex `polroots`
  on deg-37 g, `bnf.fu` shape, `nfbasistoalg` on units,
  post-`bnfinit` precision raise, `my()`-bound `logvec` closure,
  `subst(a,x,reps[j])` — failure of any is a spec bug (fix
  offline, new spec), not a gate verdict.

```bash
cd ~/workspace/goormaghtigh-lean
# create drafts/swarm112_c19_R1_gp_calib2.gp byte-identical from swarm112_c19_R1_gp_slot2.md
sha256sum drafts/swarm112_c19_R1_gp_calib2.gp   # record; commit/push, record head
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=gp \
  -f target=drafts/swarm112_c19_R1_gp_calib2.gp \
  -f inner_timeout_seconds=1800 \
  -f timeout_minutes=60 \
  -f oai=false
```

Acceptance: artefact bundle, RESULT+EXIT in slot.log, head/sha
binding, RSS from `/usr/bin/time -v`; 19 ROOT + 18 UNITLOG + n
LOGVEC + n COEFF lines, `export_ms` present, RESULT
`gate=DISCHARGED_timing_plus_export`; in-slot asserts clgp[1]==1,
#fu==18, #res[1]==0, |N(α)|=NP exactly, UNITLOG sum <1e-30,
LOGVEC sum vs log NP <1e-20. Post-hoc: mean excl/incl first,
median/p90/max, per-bin means, export ms/vector, COEFF
bytes/vector, root-permutation match vs K1a (bijection, max match
<1e-20; unmatched ordering ⇒ export void, K-sieve-bug stop).
Gate discharged = timing+export ONLY; T1 still needs sieve
controls (i)–(iii) + exact κ counts; sieve is Fincke–Pohst, not
Babai. Failure: timeout/OOM ⇒ bank partial CALL/LOGVEC, no
same-shape retry, no cap raise; ABORT class/norm/logsum ⇒
escalate/stop, no tier runs; FAIL n<20 ⇒ new spec.

### 6. phi t10 split — 12 slots (or 1), kind=lean

- Targets: `drafts/phi_t10_split/{common,row0..row9,assembly}.lean`
  (12 import-free files, manifest 12/12 OK; banked green in repo
  0/12). Assembly fix2 sha256 (pinned):
  `ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`
  (608 lines, never run; prior shas known-RED). Per-file shas for
  common/rows are in `MANIFEST.sha256`, not in the source sheets —
  main verifies via `sha256sum -c`, does not transcribe.
- Caps (frozen, per target): inner 600 / timeout_minutes 30 /
  oai=false. Do not raise 600 s without Jason; do not retry same
  shape on red.
- Preconditions: (a) commit state UNKNOWN — fix2 assembly +
  regenerated MANIFEST committed/pushed, manifest verified;
  (b) external-artefact check decides 12 vs 1: dispatch set is 12
  unless main first folds external green artefacts (run
  id/EXIT/RSS/head/file sha per target) into drafts/, in which
  case assembly only. Cheap-first internal order: common, row2,
  row3, row6, row9, row0, row1, row7, row8, row5, row4, assembly
  (row4 = memory-risk deg-17). One dispatch per target; brace
  form is NOT a valid single target. Ceiling: finite layer only,
  closes=0.

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum -c drafts/phi_t10_split/MANIFEST.sha256   # expect 12/12 OK, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=drafts/phi_t10_split/assembly.lean \
  -f inner_timeout_seconds=600 \
  -f timeout_minutes=30 \
  -f oai=false
# repeat with target=drafts/phi_t10_split/{common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4}.lean
# (one dispatch each; brace form is NOT a valid single target)
```

On 12/12 EXIT:0: axioms scratch owed (`#print axioms` incl.
`row_ok_4`); until then wording is "φ t10 split fix2 emitted,
manifest 12/12 OK, 0/12 banked green in repo, Lean slots owed" —
never "phi split checked".

## Not in this order (gated, do not pad)

Bridge step 4 (8→7; gated on #3 green + kill-olean venue), t16
cond2 halving (gated on #2 full PASS + Jason prod cap), t14 shards
1..31 / full fold / W_S scorer (gated on #4 branch A), C19 R1
T1/T2 (gated on #5 + sieve controls (i)–(iii) + κ counts), t17
enlarged (x4=1 generator + iso discharge owed), C19 enlarged
(index 2, infeasible), saturation/Coleman fusion, delta_class
formalisation.

## Sha / cap summary (for main's dispatch log)

| # | Target | sha256 | Caps (frozen) |
|---|--------|--------|---------------|
| 1 | drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean | afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e | inner1800/min60/oai=false (precedent, main confirms) |
| 2 | drafts/t16_v4_dispatch.py | exporter 12b96c51…7979 TRUNCATED in source; full via --print | toy120+exporter900+verifier300, inner1200/min60 |
| 3 | h2_spectral_bridge_full.lean | 0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a | inner3600/min180/oai=true |
| 4 | drafts/bddf_t14_verify_shard0.py | NOT CREATED — record at creation | inner900/min30/oai=false, B0=5000000 |
| 5 | drafts/swarm112_c19_R1_gp_calib2.gp | NOT CREATED — record at creation | inner1800/min60/oai=false, parisize=2e9 |
| 6 | drafts/phi_t10_split/*.lean (12) | assembly ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1; rest via MANIFEST | inner600/min30/oai=false each |

RESULT swarm113_dispatch_next items=6 order=enlarged_bridge_t18t15c13,t16_bundle,bridge_8field,t14_shard0_gha_wrapper,c19_R1_gp_calib2,phi_12or1 slots=1,1,1,1,1,12or1 parallel=distinct_kind_target_all t14_change=venue_decided_wrapper_progress10_inner900_expected_branchB c19_change=script_and_cap_pinned_inner1800_target_not_created sha_pinned_full=items1,3,6assembly sha_truncated_in_source=t16_exporter sha_absent_until_created=items4,5 commit_state=unknown_all dedupe_check=every_item cap_unpinned=enlarged_bridge_precedent_only caps_frozen=1 dispatched=0 git_run=0 lean_run=0 gha_run=0 cas_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: queue2 was already stale on 2 of 6 items when read —
  t14's "venue decision" and C19's "no script, no cap" were both
  resolved by sibling sheets in the same swarm. Rule (repeat,
  still biting): before dispatching from any queue sheet, grep
  drafts/ for newer sheets naming its items; a queue is a snapshot,
  not a state.
- Slowed by: sha discipline is uneven across source sheets — full
  sha for items 1/3/6-assembly, truncated for t16 exporter and
  bridge step-4 out-sha, absent (target uncreated) for items 4/5.
  Rule: every dispatch-ready sheet pins full sha256 + committed
  head or explicitly `committed=0`/`target_created=0`; truncated
  shas must be labelled truncated so nobody quotes them as pins.
- Measure: this sheet is superseded the moment main banks the
  first slot.log from items 1–5; next dispatch sheet is written
  from banked EXIT/RSS/head lines, not by re-issuing this order.
