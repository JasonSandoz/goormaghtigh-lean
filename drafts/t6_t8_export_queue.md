# t6/t8 schema-v2 export queue — serialized commands, caps, C19 ordering

Date: 2026-12-19 (H2 swarm9 4/10). Disjoint scope: this file only.
No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted. Sources, verbatim where quoted:
`drafts/t6_exporter_spec.md`, `drafts/t8_exporter_spec.md`,
`drafts/branchA_cond2_rollout.md` §1/§4 (t6 pilot, then t8),
C19 state from `drafts/status_2217.md` +
`drafts/pari_20261219_c19_selmer_export2.log` at writing time.
Executor for every step below: **main agent only**, one heavy
CAS job at a time. This file queues work; it does not run it.

## 0. Ordering vs the C19 heavy CAS slot (decision)

State at writing (2026-12-20T07:52Z relaunch): the C19 Selmer
exporter `drafts/c19_exporter_port.gp` is **running** under
`timeout 1800`, log `drafts/pari_20261219_c19_selmer_export2.log`,
after the first attempt
(`drafts/pari_20261219_c19_selmer_export.log`, started
07:31:27Z) ended with no RESULT/EXIT, no gp process, no JSON.
No `drafts/t6_selmer_fast_v2.*` or `drafts/t8_selmer_fast_v2.*`
exists yet; neither export has been generated or run.

Queue order, fixed:

1. **Slot 0 — C19 exporter (already running): do not preempt,
   kill, or parallelise.** No t6/t8 `gp` starts while any C19
   gp process is alive, whatever its log tail says. Light prep
   (§1: generation + grep audits + `.gp` sha256) may run while
   C19 occupies the slot — it is Python/grep, no CAS — so the
   heavy slot is never idle waiting on generation.
2. **Slot 1 — t6 export** (cap 1800s, §2), then its light
   verifier (§2) immediately, before any other heavy job.
3. **Slot 2 — t8 export** (cap 900s, §3), then its light
   verifier (§3) immediately.
4. Only then the next heavy slot (C19 cond2 halving per
   `drafts/c19_halving_runbook.md`, or t6 halving per rollout
   §4 — main agent's call, recorded, not silent).

Why t6/t8 exports jump ahead of C19 halving (but not ahead of
the running C19 exporter): both are unconditional pilots
(`bnfcertify=1` merged by log pointer, no in-script certify)
with landed stages of ~21s (t6 v=2+v=3) and well under a
minute total (t8); expected combined heavy time is minutes
against caps that are hang-guards, not predictions. C19
halving is the longer, unpriced slot (pre-registered
N=230/240, `isoUsed=1` label carried, GRH-conditional ker6),
so inserting the two pilot exports first costs it ~nothing
and lands the Branch A JSON→verifier chain the rollout
orders first (t6 pilot settles disk/constancy shape, t8 is
the clean second PASS). Swapping C19 halving ahead of t6/t8
is allowed only as an explicit main-agent/Jason decision
recorded in the status sheet — never by drift.

Branch on C19's terminal state (all three must be checked:
EXIT line in log, RESULT line, JSON presence; GP exits 0 on
syntax error, so EXIT:0 alone proves nothing):

- **C19 EXIT:0 + RESULT + JSON present:** run C19's own
  prescribed light verifier (per its export plan, not this
  file), record verdict, then proceed to Slot 1. No C19 claim
  of any kind before that verifier verdict.
- **C19 EXIT:124 (cap expiry) / no RESULT / no JSON:** Slot 1
  (t6) starts as soon as the gp process is confirmed gone.
  C19 diagnosis proceeds light, in parallel swarm scopes.
  **No blind third relaunch and no cap extension** — the
  first attempt already died once without RESULT, so a second
  failure needs a root cause (stage reached, memory/stack,
  where it stopped vs the first attempt's v=2 span 17/18 →
  iso-completion point) before any rerun is queued; a longer
  cap is a Jason machine-commitment decision.
- **C19 partial JSON but no RESULT:** treat as failure. Do
  not consume, verify-as-pass, or hand-repair the partial
  JSON; quarantine it by renaming only on main agent's
  recorded instruction, then proceed to Slot 1 once the
  process is gone.

Same failure discipline inside this queue: if t6 acceptance
(§2) fails, **halt before Slot 2** and diagnose — a generator/
template regression would hit t8 too. t8 may proceed past a
t6 failure only if the cause is proven t6-local (e.g. the
`depUsed=1` reserve fill, §2) and main records that finding.
If a slot hits its cap (EXIT:124), do not start the next
slot until the process is confirmed gone and the stage
reached is recorded; expiry = record + diagnose, never
silently extend either cap.

## 1. Light prep (main agent; may overlap C19 Slot 0)

Refuse-to-overwrite first, for both curves: if any of
`drafts/t6_selmer_fast_v2.gp`, `drafts/t6_selmer_fast_v2.json`,
`drafts/t8_selmer_fast_v2.gp`, `drafts/t8_selmer_fast_v2.json`
already exists, stop and reconcile — never regenerate over a
landed export, and never generate onto the landed
`drafts/t{6,8}_selmer_fast.gp` (provenance/template anchors).

Generate t6 (exact command, `t6_exporter_spec.md` §1):

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 6 16 '[2, 3, 47, 8995391]' \
  '[5, 2, 2, 2]' '[[-1, 2, 5], [-1, 3], [5, 47], [11, 8995391]]' \
  drafts/t6_selmer_fast_v2.gp --schema2 --certify-mode 2 \
  --certify-result 1 \
  --certify-log drafts/pari_20261219_t6_certify.log \
  --branch A --expected-ker 3
```

Generate t8 (exact command, `t8_exporter_spec.md` §2):

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 8 28 \
  '[2,3,107,6357811,7446626992967]' '[7,5,3,3,4]' \
  '[[-1,2,5],[-1,3],[2,107],[2,6357811],[5,7446626992967]]' \
  drafts/t8_selmer_fast_v2.gp \
  --schema2 --branch A --expected-ker 3 \
  --certify-mode 2 --certify-result 1 \
  --certify-log drafts/pari_20261219_t8_certify.log
```

Generation failing on any schema-v2 precondition (square M,
`amb = t+1 + Σ_odd(targets+1)`, `targets[0]=t-1`, certify
result-without-log) = stop and diagnose; never force dims,
never hand-patch the generated `.gp`. Certify is merged by
log pointer only at both t (mode 2 + result 1 = CERTIFIED,
full `bnfcertify`, class+units; no `bnfcertify` call is
emitted, so neither slot can hang on certify). Never rerun
certify in-script to "refresh" provenance.

Stale-constant audits before queueing either heavy slot:

```sh
# t6: 8995391 hits are correct; 17/a17/x^13/c7 hits are not
grep -nE 'c7_selmer|17|a0\.\.a17|x\^13|expected 7|8995391' \
  drafts/t6_selmer_fast_v2.gp | head
# t8: no c7_selmer, no GRH=1 RESULT token; Sfin/targets/
# norm-tests as generated, degree 15, pi2=x^8/2 at gens[9],
# idealstar exponent 31, cyc length 16 (28/17/22 are correct
# t8 values, not stale leftovers)
grep -nE 'c7_selmer|GRH=1' drafts/t8_selmer_fast_v2.gp | head
sha256sum drafts/t6_selmer_fast_v2.gp drafts/t8_selmer_fast_v2.gp
```

Record both `.gp` sha256s and confirm each header regen
command matches the generation command above verbatim.
Definitions-load parse check (strip `main();`/`quit;`, load,
expect clean) is optional light prep if the slot allows;
missing RESULT in §2/§3 remains the failure signal either way.

## 2. Slot 1 — t6 export (heavy, cap 1800s) + verifier (light)

Cap note: 1800s per `t6_exporter_spec.md` §4 / rollout §1.4;
the generated header prints `timeout 900` — the rollout cap
supersedes it. Hang-guard only (landed stages ~21s).

```sh
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t6_selmer_fast_v2.gp \
  > drafts/pari_20261219_t6_selmer_v2.log 2>&1; echo EXIT:$?
grep -E 'RESULT|certifyMode|modelBadPrimes|minimalS' \
  drafts/pari_20261219_t6_selmer_v2.log
python3 drafts/generic_selmer_verifier.py --canonical \
  --expect-t 6 --expect-primes 2,3,47,8995391 \
  drafts/t6_selmer_fast_v2.json; echo EXIT:$?
sha256sum drafts/t6_selmer_fast_v2.gp drafts/t6_selmer_fast_v2.json
```

Acceptance — all required before Slot 2 / any t6 halving:

1. `EXIT:0` **and** a `RESULT t6_selmer schemaVersion=2 …`
   line **and** `drafts/t6_selmer_fast_v2.json` present and
   nonempty.
2. RESULT tokens match the landed run
   (`pari_20261219_t6_selmer_fast2.log`): `rank=13 kerDim=3
   threshold=3 slack=0 kerDimUpper=3 gate=PASS_threshold
   Md0ok=1 certOk=1 certifyMode=2 certifyResult=1
   sigma_rank=13/13 cond1=1 g0ok=1 isoUsed=0 depUsed=1
   clgp=[1, [], []]` (`kerEqD0=0` expected; cond1 is
   verifier-recomputed, σ wrt ⟨d0⟩). Any mismatch = report +
   diagnose; never hand-edit JSON or generated `.gp`.
3. Verifier `--canonical` PASS (EXIT:0), including
   `omittedModelBadPrimes=[]` (expected: disc primes
   `{2,3,47,8995391}` = S), `expectedKerDim=kerDim=3`,
   `minimalS=null` accepted (3 ramified), kernelCert identity
   flags all 1. Nonempty omitted list = STOP, 269-style audit.
4. `depUsed` handling: `depUsed=1, isoUsed=0` expected — one
   globally-dependent reserve true row at v=3 (quadpair
   witness `[3, "quadpair", 2, 1, 1]`), flag not blocker;
   quote bare `kerDim=3` (= threshold, slack 0). If rerun
   reaches span with `depUsed=0` while `kerDim=3, isoUsed=0,
   cond1=1` hold, report the search-order difference and
   take the new JSON as sole source of truth — do not edit
   it back. If `isoUsed>0` appears, STOP: trust level
   changes (quote `kerDimUpper`, B2a justification owed) and
   it contradicts the landed run.
5. Record both sha256s in the halving log; from then on the
   JSON is the sole source of truth for t6 test elements/σ.

## 3. Slot 2 — t8 export (heavy, cap 900s) + verifier (light)

Cap note: 900s per `t8_exporter_spec.md` §3 — deliberately
tighter than rollout §1.4's generic 1800s/curve, because the
landed t8 run totalled well under a minute (fast places
~2.8s, v=2 local ~26.5s). The tighter, curve-specific cap
governs; do not "harmonise" it up to 1800s without recording
why. Log name `_v2` is distinct from landed `_fast1` — never
overwrite the landed log.

```sh
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
  gp -q drafts/t8_selmer_fast_v2.gp \
  > drafts/pari_20261219_t8_selmer_v2.log 2>&1; echo EXIT:$?
sha256sum drafts/t8_selmer_fast_v2.gp \
          drafts/t8_selmer_fast_v2.json
python3 drafts/generic_selmer_verifier.py --canonical \
  --expect-t 8 \
  --expect-primes 2,3,107,6357811,7446626992967 \
  drafts/t8_selmer_fast_v2.json \
  > drafts/t8_v2_verify.log 2>&1; echo VERIFY_EXIT:$?
```

`--canonical` is required, not optional (threshold=t-3,
`expectedKerDim=kerDim`, certifyMode=2/certifyResult=1,
`omittedModelBadPrimes=[]` — exactly the unconditional
claim); a PASS only without `--canonical` is a FAIL of this
queue, labelled as such.

Acceptance — all required before any t8 halving:

1. `EXIT:0` **and** RESULT line present **and** JSON present.
2. RESULT reproduces landed values
   (`pari_20261219_t8_selmer_fast1.log`): `rank=25 kerDim=3
   sigma_rank=17/17 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1,[],[]]`, certify tokens mode=2 result=1 (quote
   exact token spelling verbatim). Basis/witness drift is
   acceptable only if every value matches; the JSON then
   becomes sole source of truth for testCoeffs/testLabels/σ.
   `kerDim != 3` or `cond1 != 1` = exporter regression: diff
   generated vs landed script stages, do not re-quote landed
   values as if exported.
3. Verifier `--canonical` PASS (`VERIFY_EXIT:0`).
   Quadpair-witness warnings are expected (v=2/v=3 quad
   pairs) and do not block — quote the warning count, never
   suppress it.
4. JSON fields: `schemaVersion=2, t=8, branch="A", genus=7,
   degree=15, threshold=5, expectedKerDim=kerDim=fakeDim=3,
   kerPsiDim=0, selmerDim=3, rankBound=3, ambientDim=28,
   localRows=22`, descentPrimes `[2,3,107,6357811,
   7446626992967]`, `omittedModelBadPrimes=[]` (expected:
   disc primes `{2,107,6357811,7446626992967}` ⊆ S, 3 a pure
   anchor; nonempty = STOP, audit before quoting),
   `betaSpanDims {2:7,3:5,107:3,6357811:3,7446626992967:4}`,
   `isoUsed=depUsed=0, kerDimUpper=3, slack=2`, `Md0ok` true,
   `provenance.certifyMode=2, certifyResult=1,
   certifyLog=drafts/pari_20261219_t8_certify.log`, flags say
   CERTIFIED (full, external log), never GRH-CONDITIONAL.
   (Provenance caveat carried from the spec: the t8 certify
   log is old-format, "certify 1" with no mode token; the
   full-mode reading rests on the status/rollout record. If
   an auditor rejects that, fix = fresh capped
   `certify_one.gp` MODE=full rerun + regeneration pointing
   at the new log, never editing flags.)
5. `minimalS` block present with computed ker exported
   (drop-3 cross-check; expected ker 3 — if it differs,
   report both, never average or pick the smaller).

## 4. Bookkeeping on completion (same turn, main agent)

- Update STATUS/OBLIGATIONS (and plan/README/agents.md if
  materially affected) with both RESULT lines verbatim,
  sha256s (`.gp` + `.json`, both curves), verifier verdicts,
  and the C19 branch taken in §0.
- Labels, same sentence as any claim: "t6 Selmer
  unconditional (bnfcertify=1), kerDim=3 = threshold=3,
  slack 0, depUsed=1 flagged, isoUsed=0" and "t8 Selmer
  unconditional (bnfcertify=1), kerDim=3 < threshold=5,
  slack 2, isoUsed=depUsed=0". "Unconditional" means no GRH,
  not no theory bridges (rankBound still carries
  THEORY-BRIDGE-B3 / pairing rows B2a); neither export
  closes its curve, Branch A, or H2 — cond2 halving /
  true-annihilator promotion and Lean wiring remain.
- Unlocks, in rollout order: t6 halving slot (JSON →
  verifier → toy+calibration → halving; disk X_A
  y≡0 mod 4, never inherit Branch B y≡4 mod 8), then t8
  same chain; t8 JSON is also the missing pointer target
  for Coleman t8 p=3 Stage-1 export provenance.
- Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: three documents state overlapping caps/order —
  rollout §1.4 says 1800s/curve generically, t6 spec keeps
  1800s (overriding its generated `timeout 900` header), t8
  spec tightens to 900s; and C19's exporter died once with
  no RESULT/EXIT before relaunch, so "C19 first" vs "pilots
  first" had to be decided against a live, possibly-doomed
  slot rather than a clean queue.
- Rule: curve-specific spec cap governs over the generic
  rollout cap (tighter wins, discrepancy noted in the queue,
  never silently harmonised); a running heavy slot is never
  preempted or parallelised, but cheap unconditional pilot
  exports queue ahead of the next unpriced halving slot, and
  a twice-failed exporter needs a root cause before a third
  attempt — cap extensions and blind relaunches are Jason
  decisions, recorded, not defaults.
