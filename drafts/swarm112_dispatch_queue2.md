# swarm112 dispatch queue v2 — updated, NOT dispatched

Date: 2026-12-21. Light lane only: NO dispatch, NO git/Lean/GHA/CAS
run in this task; this file is the only write. Supersedes
`drafts/swarm112_dispatch_queue.md` (3 items) by folding in:
t18 independent verifier PASS, t15 + C13 enlarged binding PASS,
t16 bundle slot, t14 fold reprice (shard0 calibration EXIT:124),
C19 R1 gp calibration gate, phi/bridge unchanged-but-rechecked.
Sources: `swarm112_t18_enlarged_independent_verify.log`,
`swarm112_t15_enlarged_binding_verify.log`,
`swarm112_c13_enlarged_binding_verify.log`, `swarm112_t16_next.md`,
`swarm112_t14_next.md`, `swarm112_t14_shard0_calib.md`,
`swarm112_c19_R1_T0.md`, `swarm112_c19_R1_ideal.md`,
`swarm112_phi_banking.md`, `swarm112_phi_next.md`,
`swarm112_bridge_banking.md`, `swarm112_assembly_next.md` (all drafts/).

## What changed since queue v1

- **t18 verifier: OWED → PASS.** Independent verifier (imports_producer=0,
  AST guard) RESULT EXIT:0: span 11/11, span_without_crack24=10,
  crack24_c11=1, mumford_exact=3/3, orbit_exact=11/11,
  coords_recomputed=15/15, pi2=im_sigma=2048, pi2_eq_im=1, cond1=1,
  lean_binding=1, mutations 136/136. Queue-v1 precondition (b) retired;
  quoting still gated on Lean EXIT:0 + axioms (verifier's own ceiling:
  GRH=1 Stage-1 q_computed=0 delta_paid=0 closes=0).
- **t15 binding: PASS.** Binding-only addendum over swarm105 math
  verifier, RESULT EXIT:0: span 5/5 basis D0,D3,D6,D9,D15, pi2=im=32,
  pi2_eq_im=1, lean_binding=1, mutations 33/33, same Lean file
  `afa12638…`. Quotable only jointly with swarm105 EXIT:0 + Lean
  EXIT:0 + axioms.
- **C13 binding: PASS.** Same shape, RESULT EXIT:0: span 2/2 basis
  D0,D5, pi2=im=4, pi2_eq_im=1, lean_binding=1, mutations 37/37,
  omitted269=1, same Lean file. Does not decide C13 primary/qSet row.
  Net effect: **one** Lean slot on `afa12638…` now carries the finite
  layer for t18 + t15 + C13 jointly — highest value/cost in queue.
- **t16 bundle: new item** (was not in v1). One kind=python slot.
- **t14 fold: repriced DOWN in readiness.** Shard0 calibration killed
  at 300 s ceiling, EXIT:124, no verifier RESULT; full serial fold
  lower bound >7373 s (>2.05 h) crosses the 2 h reprice trigger.
  Serial local full fold is explicitly NOT to be launched.
- **C19 R1 gp calibration: new item, NOT dispatch-ready** (no gp
  script/cap pinned; gate UNDISCHARGED, T1 not dispatchable).
- **phi / bridge: unchanged** — no new banked logs in drafts/ for
  either target since v1 (phi 0/12 banked, bridge 8-field EXIT unknown,
  banked bridge logs 0/70).

## Global preconditions (every item, main-held)

- **Commit state UNKNOWN for every item.** This lane ran no git; GHA
  checks out the ref, not the working tree — uncommitted bytes are
  invisible and a dispatch then checks stale bytes (vacuous/wrong-sha
  green). Before any dispatch: verify `sha256sum` of target matches
  the sha pinned below, commit/push within Jason's standing H2
  approval scope, record pushed head sha (slot.log prints
  head/target/EXIT/elapsed/RSS, not target sha256).
- `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2` mandatory on
  every command (wrong-ref runs are vacuous). Never copy a snippet
  lacking it.
- Acceptance is the artefact bundle, never run colour: download
  `heavy-slot-log`, bank `slot.log` fresh-dated in drafts/, quote head
  sha (= pushed head), `EXIT:0`, `elapsed_seconds`, peak RSS.
  kind=lean emits no `RESULT` line of its own — record EXIT+RSS+head
  as the acceptance triple; do not claim RESULT+EXIT literally.
  kind=python/gp items: missing RESULT = failure even at EXIT:0.
- Concurrency group is per kind+target: items below parallelise
  against each other (same-target slots serialize). Ordering is
  priority-if-slots-scarce, not serialisation. Caps frozen;
  `timeout_minutes` is headroom only, never a cap extension. No cap
  raise / R3 / B0 raise without Jason.

## Queue, ordered by value/cost

| # | Item | Slots | Ready? | Value | Cost/risk |
|---|------|-------|--------|-------|-----------|
| 1 | Enlarged bridge Lean (t18+t15+C13) | 1 | yes* | 3 slices' finite layer, all verifier/binding PASS | 1.16 MB kernel `decide`, OOM/timeout risk; cap unpinned |
| 2 | t16 v4 bundle | 1 | yes* | isoUsed 2→0 possible; unlocks cond2 halving pricing | kind=python 1200 s; outcome may be partial/none (still a result) |
| 3 | Bridge 8-field (steps 6+7) | 1 | yes* | gates step 4 (8→7) + docs 10→8; assembly critical path | oai=true, 3600 s cap; possible unbanked duplicate |
| 4 | t14 shard0 verifier completion | 1 | venue decision | exact ms/record → prices 348145-record fold; gates t14 δ margin | >300 s known, exact wall unknown; 900 s ceiling is parent call |
| 5 | C19 R1 gp calibration | 1 medium | **no** | discharges T1 gate (bnfisprincipal timing) | no script, no cap pinned; prep only, closes=0 |
| 6 | phi t10 split | 12 (or 1) | yes* | t10 φ finite layer only; δ_class/GRH unmoved, closes=0 | 12 slots × 600 s; assembly known-red twice |

\* "yes" = dispatch shape pinned; global commit/sha preconditions and
item-specific checks below still main-held. Nothing dispatched here.

### 1. Enlarged bridge — `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`

State: sha256
`afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`,
5,968 lines, 81 theorems/80 defs, imports=0, sorry/admit/axiom_decl=0,
generator `--check` byte-identical EXIT:0. Verifier/binding layer now
complete for all three slices in this file: t18 span 11/11 pi2=im=2048
mutations 136/136; t15 span 5/5 pi2=im=32 mutations 33/33; C13 span
2/2 pi2=im=4 mutations 37/37 (omitted269=1). Tag stays
`im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1, q_computed=0, delta_paid=0,
closes=0 — never bare "cond2=1" for any slice, not quotable as PASS
until Lean EXIT:0 + axioms.

Preconditions: (a) commit state UNKNOWN — verify sha + push (global);
(b) ~~independent verifier owed~~ DISCHARGED for t18/t15/C13 (logs
above; bank the three .log/.json pairs with the slot artefact);
(c) file has no `#print axioms` — axioms harness owed after EXIT:0,
4 new t18 theorems minimum, t15/C13 slice theorems too (all 81 if
cheap), each ⊆ {propext, Classical.choice, Quot.sound};
(d) cap NOT pinned in preflight — 1800/60 is enlarged-bridge
precedent (`drafts/swarm110_enlarged_axioms_prep.md`), main to
confirm, not a frozen cap inherited from the sheet.
Fallback pre-registered: OOM/timeout ⇒ split per-theorem/per-row
(phi precedent), do not retry same shape, caps frozen.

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
their verifier RESULTs; status update retiring t18 halving fork for
cond2, superseding swarm108 gap-1 headline. Until then no headline move.

### 2. t16 v4 bundle — `drafts/t16_v4_dispatch.py`

State: Branch A, GRH-conditional (certifyMode=0/certifyResult=0),
v3 rank53, kerDim=3, kerDimUpper=5 (quote upper; bare kerDim=3 is
not exact s while isoUsed=2 ALGEBRAIC-B2a), threshold13, cond1=1,
sigma_rank=33/33, cond2 iso-gated (no halving before discharge),
δ_unit^hi=0, δ_class unbounded. v4 exact-component ideallog cert
built, toy PASS + verifier self-test PASS, exporter pin sha256
`12b96c51…7979` in dispatcher; **no v4 RESULT+JSON+verifier bundle
landed** — that is the gap this slot buys. Bare kind=gp rerun
(50854548692 lesson) buys only a partial; do not substitute.

Caps (frozen): toy 120 s + exporter 900 s + verifier/mutation 300 s,
`inner_timeout_seconds=1200`, `timeout_minutes=60` (install headroom
only; slot apt-installs pari-gp, GP version ≠ Sage-env 2.17.4, printed
in-slot). exactTests ≤120, factorpadic prec40 fixed, p=2 only on
Hensel failure. No cap/N/prec extension, no widened tolerance, fresh
dated log, never overwrite v3 baseline/JSON.
Precondition: exporter/verifier/v3-JSON pins in dispatcher match
committed bytes on the ref (`--print` first); pin drift = STOP and
reprice, do not dispatch.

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
accepted; any pin drift. Tiers: full (exactCertAccepted≥2, isoUsed=0)
⇒ bare kerDim quotable as exact s (GRH label rides), cond2 halving
unlocks as separate own-Lmax-priced slot (stale N=7670 banned; prod
cap is Jason's with Lmax in hand); partial (isoUsed=1) ⇒ quote upper
bound, gate closed, reprice before any second slot, no auto-rerun;
none (isoUsed=2) ⇒ result not failure, Route C / new cert design
priced fresh, never a cap raise. Even full PASS: δ_class, Coleman
true-Ann, Lean wiring, LTS fields still owed; closes=0.

### 3. Bridge 8-field — `h2_spectral_bridge_full.lean`

State: sha256
`0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`,
`BridgeInputs` :3103, 8 fields (`hg`, `closed_small_assembly`,
`pronic_large_t`, `closed_mod4`, `closed_small_t`, `curve_A`,
`curve_B`, `curve_B_small`); steps 6+7 APPLIED, Lean EXIT unknown
both; banked bridge logs 0/70. t20/t22 oleans present locally,
committed-status per draft sheet only — if uncommitted, slot fails at
import = venue gap, not proof failure. Kill olean absent everywhere:
step 4 (8→7, out-sha `4e3ea054…17b1c4c`) additionally needs
kill-olean venue and must NOT stack before this green.

Preconditions: (a) FIRST `gh run list` check for an existing
bridge-target run to bank instead of duplicating (step-7 gate required
step-6 green folded; none in drafts — waived/stacked or unbanked
artefact, UNKNOWN); (b) commit state UNKNOWN — verify sha + push.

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

### 4. t14 fold — repriced; next dispatch is ONE shard, not the fold

State: kerDimUpper=6, cond2=1 GRH Stage-1, Coleman Stage-1 prec12
banked, promotions=0, δ_class ≤5 open, delta_paid=0, poitou_owed=1.
BDDF shards 32/32 banked EXIT:0, candidates=paired=348145, skipped=0,
elapsed 99–161 s/shard (cap900, realised far inside). Exact verifier
fold + W_S/ceiling scorer NOT done; margin not quotable.
Calibration (shard0, 14165 records, largest): killed at 300 s ceiling,
EXIT:124, no verifier RESULT (buffered stdout, no progress prints —
rejected count unknown, not zero). Per-record >21.18 ms ⇒ full fold
348145 records = 24.578× shard0 ⇒ serial local wall **>7373 s
(>2.05 h) strict lower bound**, crosses t14_next's ~2 h reprice
trigger even if shard0 finished at 300 s+ε. **Do NOT launch serial
local full fold; do NOT re-dispatch shards** (32/32 already EXIT:0).

Venue options, parent pricing (no cap raise, no B0=5,000,000 change):
1. **Recommended next: complete shard0 alone at the spec's original
   900 s calibration ceiling** (parent authorises; the 300 s bound
   that produced EXIT:124 was a lane override, not the spec) ⇒ exact
   ms/record, then fold venue is priced exactly, not by lower bound.
2. Per-shard parallel verify (32 slots): aggregate CPU same >2.05 h
   lower bound; wall >300 s (shard0 largest), exact wall unknown
   until one shard completes — spending 32 slots before option 1
   prices the unit cost is backwards.
3. Single GHA kind=python slot over banked logs: aggregate CPU
   >2.05 h-equivalent, wall set by in-slot parallelism; needs the
   32 slot.logs (~5.6–7.8 MB each) committed on the ref + head/target
   audit vs dispatched head first (any mismatch = wrong-ref shard,
   discard, campaign partial). Args-forwarding shape
   (`-f args="--verify-log …"`) is by t16 precedent only — main to
   verify against workflow before copying; NOT copy-paste-ready here.

Caps/labels frozen through fold: B0=5e6, shard cap900 spent,
calibration ceiling 900 s (option 1), delta_paid=0, poitou_owed=1,
GRH=1. Stage 2 (full fold + W_S scorer) gated on single-shard
pass=1, rejected=0 — not established for any shard yet. Kill criteria
unchanged from t14_next: rejected/unverified >0, excl-S positive,
W_S mismatch, head mismatch, incl-S ≤0 plateau (B0 raise = Jason).
Local form of option 1 (main-held, not run here):
`timeout 900 python3 drafts/bddf_t14_shards.py --verify-log drafts/banked_t14_shard0/slot.log`
— record wall + RESULT; extrapolated fold = shard0_time × 24.578.

### 5. C19 R1 gp calibration — NOT dispatch-ready

State: T0 exact-Python controls PASS (norm calibration B=2/29/43074,
planted recovery; control (iii) by reference only, sieve does not
exist yet); 20 odd prime ideals NP≤100, ≤79 ideals N≤100; exact ops
negligible. Defining measurement **NOT MEASURED**: no gp/PARI or Sage
on this host, `bnfisprincipal` per-prime-ideal timing unknown,
`bnfinit ≈113 s` recorded elsewhere not re-measured. Gate
UNDISCHARGED; **T1/T2 not dispatchable on this evidence**; pricing
stays conditional (T0+T1 = 1 medium slot, T2 = 1 medium sharded, then
R1 spend re-decision; theory ceiling ~6 light, 3 spent).
Ceilings: GRH=1, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0 —
calibration/prep, not math progress, no (B_max,H) absence claim.

Preconditions before this enters the dispatchable queue:
(a) gp script written + pinned (bnfinit once + `bnfisprincipal`
timing on ≥20 prime ideals, p∈[10³,2·10³] per ideal sheet, or
NP≤100 first if shard economics prefer; control (iii) wired in when
sieve lands); (b) cap pinned by main (medium slot; no number exists
in source sheets — do not invent one at dispatch); (c) script asserts
gp presence in first command (T0 friction rule); (d) commit/sha per
global. Acceptance when dispatched: RESULT+EXIT in slot.log with
per-ideal timing distribution + bnfinit wall, enough to price T1/T2
or kill via K1b (T2 step-2 extrapolated >2 core-hours / >10× ⇒
redesign, do not dispatch T2 as designed). No command given here
deliberately: a copy-paste block for an unwritten script is how
wrong-target slots happen.

### 6. phi t10 split — 12 files, `drafts/phi_t10_split/`

State: 12 import-free files (common, row0–row9, assembly), manifest
12/12 OK, assembly fix2 sha256
`ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1`
(608 lines, never run; prior shas known-RED: GHA 50896158696 EXIT:1
maxRecDepth pre-fix1, 50897891524 syntax fix1). **Banked green in
repo: 0/12** — common+rows UNKNOWN at current post-prefix shas (emit
table only, no slot.logs; rechecked this lane, no new banked phi
logs). Dispatch set is 12, not 1, unless main folds external green
artefacts (run id/EXIT/RSS/head/file sha per target) into drafts/
first. Ceiling: finite layer only, closes=0.

Preconditions: (a) commit state UNKNOWN — fix2 assembly + regenerated
MANIFEST committed/pushed, sha verified; (b) external-artefact check
above decides 12 vs 1 (assembly only). Cheap-first internal order:
common, row2, row3, row6, row9, row0, row1, row7, row8, row5, row4,
assembly (row4 = memory-risk deg-17). Caps frozen per target:
`inner_timeout_seconds=600`, `timeout_minutes=30`, `oai=false`.
One command per target, `target=` substituted; assembly verbatim:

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
`row_ok_4`); claim wording until then "φ t10 split fix2 emitted,
manifest 12/12 OK, 0/12 banked green in repo, Lean slots owed" —
never "phi split checked". Do not retry same shape on red, do not
raise 600 s cap without Jason.

## Not in this queue

Bridge step 4 (8→7, kill-olean venue owed, gated on item 3 green),
t16 cond2 halving (gated on item 2 full PASS + Jason prod cap),
t14 full fold (gated on item 4), C19 R1 T1/T2 (gated on item 5),
t17 enlarged (x4=1 generator + iso discharge owed), C19 enlarged
(index 2, infeasible), saturation/Coleman fusion, delta_class
formalisation — none dispatch-ready as a single heavy slot today;
do not pad the queue with them.

RESULT swarm112_dispatch_queue2 items=6 order=enlarged_bridge_t18t15c13,t16_bundle,bridge_8field,t14_shard0_calib,R1_gp_calib_not_ready,phi_12or1 slots=1,1,1,1,1medium,12or1 t18_verifier=PASS_136mut t15_binding=PASS_33mut c13_binding=PASS_37mut t16_caps=toy120+exporter900+verifier300_inner1200 t14_shard0=EXIT124_fullfold_lb_gt7373s R1_gate=UNDISCHARGED_no_gp_script_no_cap commit_state=unknown_all duplicate_check_owed=bridge external_artefact_check_owed=phi cap_unpinned=enlarged_bridge,R1 dispatched=0 lean_run=0 gha_run=0 git_run=0 cas_run=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: queue v1's t18 precondition ("verifier owed") was
  retired by three separate log files landing after it, and t14's
  readiness inverted (calibration EXIT:124) — a queue sheet goes
  stale within the swarm that wrote it. Rule: queue sheets carry a
  "superseded-by" check — before dispatching from any queue, grep
  drafts/ for newer RESULT logs naming its items (this lane did;
  phi/bridge genuinely unchanged, t18/t14 were not).
- Slowed by: two items (enlarged bridge, R1 gp) still lack a pinned
  cap in their source sheets, so the queue must flag rather than
  copy. Rule (repeat of v1, still unmet): dispatch_ready sheets pin
  cap + committed head sha or explicitly `committed=0`.
- Measure: next queue version is written only after at least one
  item's slot.log is banked; if items 1–3 dispatch, their banked
  EXIT/RSS/head lines replace three UNKNOWN flags at once.
