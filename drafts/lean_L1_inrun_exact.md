# Lean L1 in-run exact — main-held step after t12 retry2 (MAIN ONLY)

H2 swarm38 9/10. Author: **no Lean, no git, no CAS, no code edit;
nothing committed/pushed/submitted.** This file is the only file
created. It does not re-specify the L1 patch: it pins **when and
how main executes** the already-queued L1 slot — as a foreground,
main-held, in-run step sequenced immediately after the t12 diag
retry2 finishes, in the same main run, with computed memory gates.

Authority: `drafts/lean_L1_queue_exact.md` for files, pins, stage
order, exact commands/caps, and claim ceilings (itself under
`drafts/bridge_patch_exec_plan.md` >
`drafts/bridge_patch_staged_exec.md` Stages 0–7). This sheet adds
only sequencing + execution mode + memory gates. On any command
conflict the queue sheet wins; on scheduling/mode/memory this
sheet wins. If any pin below differs at run time, stop and
re-queue — do not improvise around it.

## Why in-run, why after t12 retry2

Detached execution has now died twice at parent run end on this
exact sequence: t12 diag attempt1 (pid 857206,
`drafts/halving_t12_diag_v7_n5700_20261220.log`, no RESULT, no
EXIT) and retry1 (pid 858373,
`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`, last write
2026-12-20T12:10:29Z, no RESULT, no EXIT). Retry2 was therefore
relaunched main-held in-run: START 2026-12-20T12:11:32Z in
`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`,
GRH-conditional diag-not-prod, cap 1800, gp-timeout 600, avail
337Mi at START. L1 inherits the same lesson: **no `setsid`, no
`nohup`, no `&`, no cron handoff, no backgrounded Lean.** Every L1
stage runs in the foreground of the main run that starts it. A
queued/backgrounded L1 is not a running L1; if the main run ends
before L1 starts, L1 did not happen and is re-queued next run,
never assumed to be progressing.

## Sequence (hard order, one heavy job at a time)

1. **t12 retry2 completes first.** Gate: both a `RESULT` line and
   an `EXIT` line present in
   `drafts/halving_t12_diag_v7_n5700_retry2_20261220.log` (missing
   RESULT = failure regardless of EXIT), and no `gp` process live.
   L1 never overlaps the CAS slot — avail was only 337Mi at retry2
   START, so overlap is a memory failure, not just a rule breach.
   Whatever retry2's RESULT is, it does not change L1's inputs
   (t12 is not an L1 curve); it only releases the slot. If retry2
   dies a third time (dead pid, no EXIT), that is reported and
   re-priced same turn — L1 still waits for the slot to be
   genuinely free, it does not jump the queue into a live CAS.
2. **Swarm38 quiesced.** All swarm38 agents integrated or closed;
   no swarm agent holds RAM against the Lean slot (agents.md Lean
   memory-preflight rule: quiesce the swarm before every Lean
   check). At authoring, avail was 231Mi with swarm38 live —
   below the gate in §Memory gates, i.e. correctly deferred.
3. **Memory gate passes** (below), computed, not asserted.
4. **L1 Stages 0–7 foreground, in order, one stage at a time**
   per `drafts/bridge_patch_staged_exec.md` via
   `drafts/lean_L1_queue_exact.md`. Do not paste the whole staged
   sheet at once; gate before proceeding at each stage. Stages
   1–3 sole-writer generator patch; Stage 6 is the single
   serialized Lean slot (main only, one Lean process at a time,
   no other Lean/GP/Sage/lake live).
5. **If the main run must end mid-L1:** stop only at a stage
   boundary, record the completed stage + current shas of
   `drafts/gen_cond2_bridge.py` and
   `drafts/h2_stoll_cond2_bridge.lean` in the run report, and
   resume next run by re-running Stage 0 preflight against the
   recorded state. Never leave a stage running detached, and
   never resume mid-stage on assumed state.

State at authoring (verified by sha/grep, no Lean run): patch not
yet landed — `drafts/gen_cond2_bridge.py` sha256
`230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c`,
`ORDER = ["c7", "c13", "t6", "t8"]` (line 91);
`drafts/h2_stoll_cond2_bridge.lean` sha256
`2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
26 `^theorem` lines; no t5c19 check log exists yet (absent at
authoring check). Emit-input and refusal-test sha pins: the table
in `drafts/lean_L1_queue_exact.md` §Exact files — cited, not
re-copied, so the pins cannot drift between two sheets.

## Memory gates (computed verdict, defer below threshold)

`reqFree=300Mi` for every L1 heavy step. Basis: this is the
import-free generated bridge file, not a Mathlib build — the
identical file class checked green in 10s at avail 313Mi
(`drafts/check_20261220_cond2_bridge_t6t8.log`, EXIT:0), and 300Mi
is the standing CAS reqFree, so one threshold governs both slots
in this sequence. The ~1.3GiB figure in agents.md was a
Mathlib-plus-swarm context and does not apply here; the
quiesce-the-swarm half of that rule does.

Gate before Stage 5 emit, before Stage 6a, before 6b, and before
each 6c mutation. The verdict is computed from the same
MemAvailable figure it logs (the swarm36 counterexample — PASS
printed over avail 277Mi < reqFree 300Mi — is exactly what this
snippet makes impossible):

```sh
cd ~/workspace/goormaghtigh-lean
pgrep -ax 'gp|lean|lake|sage' && echo "STOP: heavy job live"
avail_mi=$(( $(awk '/^MemAvailable:/{print $2}' /proc/meminfo) / 1024 ))
if [ "$avail_mi" -ge 300 ]; then gate=PASS; else gate=FAIL; fi
echo "START L1 reqFree=300Mi avail=${avail_mi}Mi memGate=$gate"
free -h
[ "$gate" = PASS ] || echo "DEFER L1: avail below reqFree, do not launch"
```

On FAIL: defer, do not launch, do not lower reqFree to fit the
moment. Wait for swarm/CAS RAM to release and re-measure; a
check started under memory pressure proves nothing. Integration
spot-checks the arithmetic (`avail >= 300` iff PASS), not just
the token.

## Exact commands and caps (from `drafts/lean_L1_queue_exact.md`)

Stages 0–4 run verbatim from `drafts/bridge_patch_staged_exec.md`
(preflight pins/backups; generator patch Stages 1–3 with
`ORDER = ["c7","c13","t6","t8","t5","c19","t4"]`,
`CERTIFY_BACKED = {"t5","t6","t8"}`; Stage 4 test matrix in
`/tmp` only — regression byte-identical first, then 33/7, 33/7,
combined 40 theorems / warnings=8, both diag exports refuse).
`--allow-synthetic` / `--allow-y-missing-pi2` banned at every
stage; never pass `--t4-selmer`; never hand-edit the generated
`.lean` or any JSON. Stage 5 only after the whole matrix is
green.

Stage 5 emit + check (foreground, exact):

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # pre-emit 2f5b94d1...231
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "GEN_EXIT:$?"    # require 0, RESULT order C7 C13 t6 t8 t5 C19, warnings=8
python3 drafts/gen_cond2_bridge.py --check \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"  # require RESULT check PASS byte-identical, exit 0
grep -cE '^theorem' drafts/h2_stoll_cond2_bridge.lean   # require 40
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
diff /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean drafts/h2_stoll_cond2_bridge.lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # record: binds Stage 6
```

Stage 6 Lean (main only, serialized, foreground; plain `lean`
4.34.1 on the import-free file — no lake build, no Mathlib
import, not `./h2_check.sh`; `timeout 600` per invocation is
headroom, not a budget — t6t8 precedent 10s). Memory gate above
immediately before each of 6a/6b/6c:

```sh
cd ~/workspace/goormaghtigh-lean
# (a) finite-layer check
{ echo "file: drafts/h2_stoll_cond2_bridge.lean"
  date -u +%FT%TZ; sha256sum drafts/h2_stoll_cond2_bridge.lean
  lean --version; free -h
  start=$(date +%s); timeout 600 lean drafts/h2_stoll_cond2_bridge.lean
  echo "EXIT:$?"; echo "elapsed_seconds: $(( $(date +%s) - start ))"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_bridge_t5c19.log
# GATE 6a: log EXIT:0 and sha = Stage 5 recorded sha
```

```sh
# (b) axiom gate over all 40: concatenated /tmp copy, repo file untouched
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_t5c19_axiom_check.lean
for thm in shape_c7 shape_c13 shape_t6 shape_t8 shape_t5 shape_c19 \
           cond1_c7 cond1_c13 cond1_t6 cond1_t8 cond1_t5 cond1_c19 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           ker_sigma_t6_trivial ker_sigma_t8_trivial \
           ker_sigma_t5_trivial ker_sigma_c19_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq sigmaD0_t6_eq sigmaD0_t8_eq \
           sigmaD0_t5_eq sigmaD0_c19_eq \
           cond2_c7_im_eq_pi2Gamma cond2_c13 cond2_c13_columns_excluded \
           im_sigma_c13_enumeration cond2_t6 cond2_t6_excluded \
           im_sigma_t6_enumeration cond2_t8 cond2_t8_excluded \
           im_sigma_t8_enumeration cond2_t5 cond2_t5_excluded \
           im_sigma_t5_enumeration cond2_c19 cond2_c19_excluded \
           im_sigma_c19_enumeration; do
  echo "#print axioms GoormaghtighH2StollCond2.$thm" \
    >> /tmp/cond2_t5c19_axiom_check.lean
done
{ sha256sum drafts/h2_stoll_cond2_bridge.lean
  timeout 600 lean /tmp/cond2_t5c19_axiom_check.lean; echo "EXIT:$?"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_t5c19_axioms.log
grep -nE 'sorryAx|ofReduceBool|Classical.choice|Quot.sound' \
  drafts/check_$(date +%Y%m%d)_cond2_t5c19_axioms.log
# GATE 6b: EXIT:0, grep empty, axioms subset of {propext}
```

Axiom expectations: all 40 "does not depend on any axioms"
except `cond2_*` / `cond2_*_excluded` /
`cond2_c13_columns_excluded` may depend on `propext` only (quote
as-is, never round to "no axioms"); any axiom on
shape/ker/sigmaD0/enumeration theorems = stop, no claim.

(c) Mutations, same slot, `/tmp` copies only, record both EXITs
per curve, require `MUT_EXIT:1` each, memory gate before each:
flip one `true` in `sigmaCols5` ⇒ `ker_sigma_t5_trivial` or
`sigmaD0_t5_eq` fails; append col₁ (`[false,false,false,false,
false,false,false,false,true,false,false]`) to `qSet5` ⇒
`cond2_t5` fails; flip one `true` in `sigmaCols19` ⇒
`ker_sigma_c19_trivial` or `sigmaD0_c19_eq` fails; append a
non-π₂(Γ) im-σ element (first element named in
`cond2_c19_excluded`; record the vector used) to `qSet19` ⇒
`cond2_c19` fails. Template per mutation: `cp` bridge to
`/tmp/cond2_t5c19_mutation.lean`, apply ONE mutation,
`timeout 600 lean /tmp/cond2_t5c19_mutation.lean;
echo "MUT_EXIT:$?"`.

Stage 7 docs (STATUS/plan/README/OBLIGATIONS/agents.md) only
after Stage 6 green, claim ceilings exactly as
`drafts/lean_L1_queue_exact.md` §Claim ceilings: t5 and C19
quoted separately with their labels (t5 zone3/`closed_small_t`
slice only, unconditional via certify; C19 modulo GRH +
ALGEBRAIC-B2a iso row, kerDimUpper=7, never bare kerDim=6);
neither curve closed; cond2 PASS alone closes no curve and no
slice; t4 vacuity recorded, not in bridge.

## Done / stop conditions

**L1 done iff:** t12 retry2 RESULT+EXIT landed and slot free +
swarm quiesced + memory gate PASS at each gated step + Stage 4
matrix green + Stage 5 GEN/CHECK exit 0 (40/8) + 6a EXIT:0 at
Stage 5 sha + 6b axioms clean + 4 mutations EXIT:1, all
foreground in-run. Lean EXIT≠0/timeout/axiom red flag: keep
emitted file + logs, diagnose elaboration vs data, fix via
generator change + re-emit + re-check (Stages 4–6 re-run) —
never hand-edits, `native_decide`, or tactic swaps; do not
silently revert.

Stop, do not work around: any sha/RESULT drift vs the queue
sheet; diag-for-prod substitution; regression not
byte-identical; counts ≠ 33/7, 33/7, 40/8; generator REFUSE
(report the exact line; provenance refusals are human
adjudication, not transcription fixes); t4 section in the
bridge; memory gate FAIL (defer, never launch); any temptation
to detach/background a stage to survive run end (stop at a
stage boundary and record state instead). Commit/push/submit:
Jason approval first, always.

## Friction footer

- Slowed by: the brief's WRITE FIRST collided with "exact
  command/cap from `drafts/lean_L1_queue_exact.md`" — the queue
  sheet had to be read before a non-empty skeleton could pin
  anything exact, so this file was written in one pass after
  reading, not skeleton-first. Also `reqFree` for Lean is stated
  nowhere: the queue sheet only says `free -h`, and agents.md
  gives a 1.3GiB swarm-era figure that would permanently defer
  this import-free check at current avail (~231–337Mi).
- Guessed: `reqFree=300Mi` (standing CAS threshold + the 313Mi
  / 10s / EXIT:0 t6t8 precedent on the same file class);
  re-gating before each of 6a/6b/each mutation rather than once
  per slot; stage-boundary stop-and-record as the only legal
  run-end behaviour.
- Rule that would help: every queue sheet states, at creation,
  its execution mode (in-run foreground vs detached setsid),
  its numeric `reqFree`, and what it is sequenced after — so
  the next sheet cites those three fields instead of
  reconstructing them from death logs and precedents.
