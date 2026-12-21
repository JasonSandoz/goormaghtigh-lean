# Lean L1 after t15 — refreshed generator-patch exact steps (MAIN ONLY)

H2 swarm44 2/10. Author: **no Lean, no git, no CAS, no code edit;
nothing committed/pushed/submitted.** This file is the only file
created. Refresh of the L1 slot (combined t5 + C19 cond2 bridge
extension via `drafts/gen_cond2_bridge.py`) for execution **after
the t15 diag chain**, merging the two authority sheets:

- `drafts/lean_L1_queue_exact.md` — files, sha pins, stage order,
  exact Stage 5/6 commands/caps, claim ceilings (itself under
  `drafts/bridge_patch_exec_plan.md` >
  `drafts/bridge_patch_staged_exec.md` Stages 0–7).
- `drafts/lean_L1_inrun_exact.md` — sequencing, foreground
  main-held execution mode, computed memory gates.

On any command/pin conflict the queue sheet wins; on
scheduling/mode/memory the in-run sheet wins; this sheet wins
only on what changed since (predecessor is now t15, not t12
retry2). If any pin below differs at run time, stop and re-queue
— do not improvise around it.

## What changed since the authority sheets (verified at writing)

- **Predecessor slot is t15, not t12.** Ordering per
  `drafts/t15_diag_queue_exact.md` (citing
  `drafts/next_slots_after_t14diag.md` §2): t15 diag N=3460
  first, **then L1**, then t11 prod. At writing the t15 chain is
  live main-held: `drafts/halving_t15_toy_v7_20261220.log`,
  START 2026-12-20T14:11:34Z, toy/calib N=190, cap 600,
  gp-timeout 300, reqFree=300Mi, avail 321Mi at START,
  GRH-conditional, diag-not-prod. The chain after the toy is
  one diag tree N=3460 (pair 3460/3470, cap 1800, gp-timeout
  600) + Q-verifier, foreground, stop at first nonzero EXIT.
- **L1 inputs unchanged by t15.** t15 is not an L1 curve; its
  RESULT (whatever it is) only releases the serial slot. It
  adds no emit input, no theorem, no claim to L1, and L1 adds
  nothing to t15. Do not fold a t15 section into this patch.
- **Patch still not landed, pins re-verified by sha/grep at
  writing (no Lean run):**
  `drafts/gen_cond2_bridge.py` sha256
  `230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c`,
  `ORDER = ["c7", "c13", "t6", "t8"]` (line 91);
  `drafts/h2_stoll_cond2_bridge.lean` sha256
  `2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
  26 `^theorem` lines; no `drafts/check_*t5c19*` log exists yet.
  Identical to both authority sheets — no re-pin needed.

## Serialization + execution mode (hard)

L1 is **one slot, main agent only, foreground in-run**: no
`setsid`, no `nohup`, no `&`, no cron handoff, no backgrounded
Lean (detached execution died twice at parent run end on this
sequence — t12 diag attempt1/retry1, no RESULT, no EXIT). A
queued/backgrounded L1 is not a running L1; if the main run
ends before L1 starts, L1 did not happen and is re-queued next
run. Stages 1–3 are sole-writer generator edits; Stage 6 is the
single serialized Lean slot — swarm quiesced, no other
Lean/GP/Sage/lake live, one Lean process at a time, one heavy
job (CAS or Lean) at a time overall. `--allow-synthetic` /
`--allow-y-missing-pi2` banned at every stage; never pass
`--t4-selmer`; never hand-edit the generated `.lean` or any
JSON. Nothing committed/pushed/submitted without Jason approval.

**Import-minimal (hard):** Stage 6 is plain `lean` 4.34.1 on the
import-free generated bridge file — **no Mathlib import, no
`lake build`, not `./h2_check.sh`** (that wrapper builds OAI
oleans this file does not need). If any stage appears to need an
import added to the bridge, stop: that is a generator/design
change for a separate slot, never an in-slot fix. Import only
what is needed from Mathlib, never wholesale — here, nothing.

## Sequence (hard order)

1. **t15 chain completes first.** Gate: RESULT + EXIT lines in
   each t15 log of the chain (toy, diag, verifier; missing
   RESULT = failure regardless of EXIT) and no `gp` process
   live. L1 never overlaps the CAS slot. If the t15 chain dies
   (dead pid, no EXIT), report and re-price same turn — L1
   still waits for the slot to be genuinely free; it does not
   jump into a live CAS, and a t15 failure does not cancel L1
   (independent inputs), it only delays slot release.
2. **Swarm quiesced.** All swarm44 (or successor) agents
   integrated or closed; no swarm agent holds RAM against the
   Lean slot.
3. **Memory gate passes** (below), computed, not asserted.
4. **L1 Stages 0–7 foreground, in order, one stage at a time**
   per `drafts/bridge_patch_staged_exec.md`, gated before
   proceeding at each stage. Do not paste the whole staged
   sheet at once.
5. **Run must end mid-L1:** stop only at a stage boundary,
   record completed stage + current shas of
   `drafts/gen_cond2_bridge.py` and
   `drafts/h2_stoll_cond2_bridge.lean` in the run report, resume
   next run by re-running Stage 0 preflight against recorded
   state. Never leave a stage detached; never resume mid-stage
   on assumed state.

## Memory gates (computed verdict, defer below threshold)

`reqFree=300Mi` for every L1 heavy step. Basis: import-free
generated bridge file, not a Mathlib build — identical file
class checked green in 10s at avail 313Mi
(`drafts/check_20261220_cond2_bridge_t6t8.log`, EXIT:0); 300Mi
is also the standing CAS reqFree (t15 toy START avail was
321Mi), so one threshold governs both slots. The ~1.3GiB
agents.md figure was Mathlib-plus-swarm context and does not
apply; the quiesce-the-swarm half of that rule does.

Gate before Stage 5 emit, before 6a, before 6b, and before each
6c mutation. Verdict computed from the same MemAvailable figure
it logs (swarm36 counterexample — PASS printed over avail
277Mi < 300Mi — is what this makes impossible):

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
moment. Integration spot-checks the arithmetic
(`avail >= 300` iff PASS), not just the token.

## Exact files and pins (any drift = stop, re-queue)

Edited/emitted (only these two, in this order):

| file | pre-L1 sha256 | role |
|---|---|---|
| `drafts/gen_cond2_bridge.py` | `230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c` | sole-writer patch, Stages 1–3 |
| `drafts/h2_stoll_cond2_bridge.lean` | `2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231` | generated, 26 → 40 theorems, Stage 5 emit only; never hand-edit |

Emit inputs (10, exact paths + sha256):

```text
b8e14a1b2bda2cc58ced16288846b0c02fc3fd9bad7fb0cd7623e00752e656f3  drafts/stoll_q_c7_export.json
c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3  drafts/stoll_q_c13_export.json
9a4964c42f8fc78d2288681e4cfe5300e2f89d3cf92045d7b3608fb8802a3144  drafts/stoll_q_t6_export.json
b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6  drafts/t6_selmer_fast_v3.json
fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9  drafts/stoll_q_t8_export.json
24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781  drafts/t8_selmer_fast_v3.json
ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6  drafts/stoll_q_t5_export.json
61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b  drafts/t5_selmer_fast_v3.json
362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2  drafts/stoll_q_c19_export.json
af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286  drafts/c19_selmer_export.json
```

Selmer-only / refusal-test only (never in the emit command):

```text
5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818  drafts/t4_selmer_fast_v3.json
ad1953c9cd7b59e1e12754d9119eeae7089595783298a2e47bf3efcde761262a  drafts/stoll_q_t5_diag_v6_n1400_export.json   # diag: must REFUSE
5c3c14f29c4c4930111b5ddf6e5b10c799fcbcd3aa552f387b27c9ebd5469c29  drafts/stoll_q_c19_diag_v6_n500_export.json   # diag: must REFUSE
```

Evidence logs pinned by Stage 0 greps (missing RESULT =
failure regardless of EXIT):

- `drafts/halving_t5_prod_v6_n900_20261220.log` —
  `RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 |Y|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`
- `drafts/halving_c19_prod_v6_n200_20261220.log` —
  `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`
- `drafts/stoll_q_t5_verify.log`, `drafts/stoll_q_c19_verify.log`
  — verifier `ok=1` both (t=5 rankSigma=2; t=19 rankSigma=6).
  C19 export sha `362d96ad…542a2` recorded explicitly; its
  verify log omits the sha line.

Outputs L1 creates: the two edited files above, `/tmp` stage
artifacts/backups, and exactly two new repo logs:
`drafts/check_$(date +%Y%m%d)_cond2_bridge_t5c19.log` and
`drafts/check_$(date +%Y%m%d)_cond2_t5c19_axioms.log`. Docs
(STATUS/plan/README/OBLIGATIONS/agents.md) only at Stage 7,
only after Stage 6 green.

## Stage gates (run staged exec Stages 0–7 verbatim, in order)

0. **Preflight** (light): t15 chain done + slot free (Sequence
   §1); no `gp|lean|lake|sage` live; all sha pins above `OK`;
   both prod RESULT greps hit; both verify `ok=1`; `ORDER` is
   the 4-curve form; theorems=26; backups to
   `/tmp/gen_cond2_bridge_pre_t5c19.py` +
   `/tmp/h2_stoll_cond2_bridge_pre_t5c19.lean`.
1–3. **Patch generator only** (sole writer): `ORDER =
   ["c7","c13","t6","t8","t5","c19","t4"]`;
   `CERTIFY_BACKED = {"t5","t6","t8"}` (t4 deliberately
   absent); Findings A/B/C gates; dynamic gates 4 (t5) / 5
   (C19) in ORDER order. Gate-3 stale fix **excluded**
   (separate slot). Bridge sha still `2f5b94d1…231` after
   Stage 3 (nothing emitted yet). Rollback = restore `/tmp`
   generator backup, never hand-edit the `.lean` or any JSON.
4. **Test matrix** (`/tmp` outputs only), regression first:
   canonical 4-curve emit byte-identical (`2f5b94d1…231`) and
   `--check` PASS before any staged positive; then t5-only
   33 theorems/warnings=7, C19-only 33/7, combined **40/8**,
   RESULT tails `t5(s=2,|Y|=4,d0Coords=[0, 1])` /
   `C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0])` in ORDER
   order; selmer-only positives t5/C19/t4 (exit 0, nothing
   emitted); all refusals exit=1 with sentinel `--out`
   unchanged — both diag exports, t4 q-refuse (alone + with
   CANON), selmer-mandatory t5/C19, plus the mutated-input
   matrix (exec plan Stage 4 item 4; re-pin
   `selmer_json_sha256` on mutated Selmer so the gate under
   test is what fires). **Stage 5 only after the whole matrix
   is green.**
5. **Real emit + `--check`** (exact command below; memory gate
   first): exit 0, RESULT order `C7 C13 t6 t8 t5 C19`,
   warnings=8, 40 theorems, diff vs pre-image = header +
   zero11/zero39 + t5/C19 sections + cond2 paras + 14 new
   theorems + one `allCoeffs` doc line; existing
   C7/C13/t6/t8 blocks byte-identical. Record new bridge sha —
   it binds Stage 6. Do **not** pass `--t4-selmer`.
6. **Lean check + axioms + mutations** (exact commands below,
   same serialized slot, order a/b/c, memory gate before each).
7. **Docs + claim wording** (Stage 6 green only; ceilings
   below).

## Exact Stage 5 emit / check commands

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

## Exact Stage 6 Lean commands (MAIN ONLY, serialized, import-free)

Plain `lean` 4.34.1, `timeout 600` per invocation is headroom,
not a budget (t6t8 precedent 10s). Memory gate immediately
before each of 6a/6b/each 6c mutation.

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
`cond2_c13_columns_excluded` may depend on `propext` only
(quote as-is, never round to "no axioms"); any axiom on
shape/ker/sigmaD0/enumeration theorems = stop, no claim.

(c) Mutations, same slot, `/tmp` copies only, record both
EXITs per curve, require `MUT_EXIT:1` each, memory gate before
each: flip one `true` in `sigmaCols5` ⇒
`ker_sigma_t5_trivial` or `sigmaD0_t5_eq` fails; append col₁
(`[false,false,false,false,false,false,false,false,true,false,
false]`) to `qSet5` ⇒ `cond2_t5` fails; flip one `true` in
`sigmaCols19` ⇒ `ker_sigma_c19_trivial` or `sigmaD0_c19_eq`
fails; append a non-π₂(Γ) im-σ element (first element named
in `cond2_c19_excluded`; record the vector used) to `qSet19`
⇒ `cond2_c19` fails. Template per mutation: `cp` bridge to
`/tmp/cond2_t5c19_mutation.lean`, apply ONE mutation,
`timeout 600 lean /tmp/cond2_t5c19_mutation.lean;
echo "MUT_EXIT:$?"`.

## Claim ceilings (Stage 7 wording; do not exceed)

Quote each curve's labelled sentence **separately**: t5 as
zone3/`closed_small_t` slice only (y>2000, 4∣y), second kernel
vector UNIDENTIFIED, unconditional via certify 2/1 (driver
GRH=unknown), isoUsed=depUsed=0, quadpair warning carried;
C19 modulo GRH + ALGEBRAIC-B2a iso row, kerDimUpper=7 quoted,
never bare kerDim=6, never at C13 strength. Neither curve
closed; cond2 PASS alone closes no curve and no slice;
S1a/S1b/S1c + Coleman remain labelled; t4 vacuity recorded,
not in bridge; t15 diag (GRH-conditional, diag-not-prod) is
not an L1 result and is never quoted as one. Gate-3
stale-header fix and t4 selmer-only vacuity emit are separate
follow-up slots, not L1. Next slot after L1 per ordering:
t11 prod (priced separately, not authorised here).

## Done / stop conditions

**L1 done iff:** t15 chain RESULT+EXIT landed and slot free +
swarm quiesced + memory gate PASS at each gated step + Stage 4
matrix green + Stage 5 GEN/CHECK exit 0 (40/8) + 6a EXIT:0 at
Stage 5 sha + 6b axioms clean + 4 mutations EXIT:1, all
foreground in-run. Lean EXIT≠0/timeout/axiom red flag: keep
emitted file + logs, diagnose elaboration vs data, fix via
generator change + re-emit + re-check (Stages 4–6 re-run) —
never hand-edits, `native_decide`, tactic swaps, or added
imports; do not silently revert.

Stop, do not work around: any sha/RESULT drift above (incl.
C19 export sha ≠ `362d96ad…542a2`); diag-for-prod
substitution; regression not byte-identical; counts ≠ 33/7,
33/7, 40/8; `--check` drift; existing-block churn; generator
REFUSE (report exact line; provenance refusals are human
adjudication, not transcription fixes); t4 or t15 section in
the bridge; memory gate FAIL (defer, never launch); any
temptation to detach/background a stage to survive run end
(stop at a stage boundary and record state instead).
Commit/push/submit: Jason approval first, always.

## Friction footer

- Slowed by: "after t15" is ambiguous on its face — t15 toy
  START landed minutes before writing, so the predecessor
  state had to be read off the live toy log +
  `drafts/t15_diag_queue_exact.md` ordering line rather than
  the two named authority sheets (which sequence L1 after t12
  retry2); also re-verifying generator/bridge sha, ORDER, and
  theorem count against disk instead of trusting either sheet,
  since a refreshed sheet with stale pins is worse than none.
- Guessed: L1 waits for the **whole** t15 chain (toy + diag
  N=3460 + verifier), not just the toy, per the ordering
  "t15 diag first, then L1"; a t15 failure delays but does not
  cancel L1 (independent inputs); import-minimal = zero
  imports for this file, so any import need is a stop, not a
  fix. Pin table re-copied in full (not cited) so this sheet
  is executable standalone after t15 — accepting the drift
  risk the queue sheet's friction footer flagged.
- Rule that would help: one canonical slot-ordering line kept
  current in a single file (predecessor → slot → successor,
  with execution mode + reqFree per slot), so each refresh
  cites one line instead of reconstructing order from the
  newest queue sheet and a live log header.
