# Lean L1 queue — staged t5 + C19 cond2 bridge extension (MAIN ONLY, serialized)

H2 swarm36 10/10. Author: **no Lean, no git, no CAS, no code edit;
nothing committed/pushed/submitted.** This file is the only file
created. It is the exact queue sheet for the next serialized Lean
slot (L1): the combined t5 + C19 extension of
`drafts/h2_stoll_cond2_bridge.lean` via `drafts/gen_cond2_bridge.py`.

Authority order: `drafts/bridge_patch_exec_plan.md` >
`drafts/bridge_patch_staged_exec.md` (copy-paste stage blocks,
Stages 0–7) > queue sheets (`drafts/t5_bridge_queue.md`,
`drafts/c19_bridge_queue.md`, audit
`drafts/bridge_t5c19_patch_audit.md`: combined **40 theorems /
warnings=8**, both diag exports must refuse). This sheet does not
re-derive the patch; it pins the exact files, order, and check
commands so main can run L1 without hunting. If any pin below
differs at run time, this sheet is stale — stop and re-queue, do
not improvise around it.

**Serialization rule (hard):** L1 is one slot, main agent only.
Stages 1–3 are sole-writer edits to the generator (no parallel
edits to it); Stage 6 is the single Lean slot — swarm quiesced,
no other Lean/GP/Sage/lake live, one Lean process at a time.
`--allow-synthetic` / `--allow-y-missing-pi2` banned at every
stage. Nothing committed/pushed/submitted without Jason approval.

## State at authoring (verified by sha/grep, no Lean run)

Patch **not yet landed**: `ORDER = ["c7", "c13", "t6", "t8"]`
(`drafts/gen_cond2_bridge.py:91`), bridge has **26** `^theorem`
lines, no `drafts/check_*t5c19*` log exists. All pins below match
`drafts/bridge_patch_staged_exec.md` Stage 0 exactly.

## Exact files

Edited/emitted (only these two, in this order):

| file | pre-L1 sha256 | role |
|---|---|---|
| `drafts/gen_cond2_bridge.py` | `230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c` | sole-writer patch, Stages 1–3 |
| `drafts/h2_stoll_cond2_bridge.lean` | `2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231` | generated, 26 → 40 theorems, Stage 5 emit only; never hand-edit |

Emit inputs (10, exact paths + sha256; any drift = stop):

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
ad1953c9cd7b59e1e12754d9119eeae7089595783298a2e47bf3efcde761262a  drafts/stoll_q_t5_diag_v6_n1400_export.json   # diag: must REFUSE, never bridge input
5c3c14f29c4c4930111b5ddf6e5b10c799fcbcd3aa552f387b27c9ebd5469c29  drafts/stoll_q_c19_diag_v6_n500_export.json   # diag: must REFUSE, never bridge input
```

Evidence logs pinned by Stage 0 greps (RESULT lines verified at
authoring; missing RESULT = failure regardless of EXIT):

- `drafts/halving_t5_prod_v6_n900_20261220.log` —
  `RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 |Y|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`
- `drafts/halving_c19_prod_v6_n200_20261220.log` —
  `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`
- `drafts/stoll_q_t5_verify.log`, `drafts/stoll_q_c19_verify.log` —
  verifier `ok=1` both (t=5 rankSigma=2; t=19 rankSigma=6).
  C19 export sha `362d96ad…542a2` recorded explicitly; its verify
  log omits the sha line.

Outputs L1 creates: the two edited files above, `/tmp` stage
artifacts/backups (staged exec Stages 0/4/6), and exactly two new
repo logs: `drafts/check_$(date +%Y%m%d)_cond2_bridge_t5c19.log`
and `drafts/check_$(date +%Y%m%d)_cond2_t5c19_axioms.log`.
Docs (STATUS/plan/README/OBLIGATIONS/agents.md) only at Stage 7,
only after Stage 6 green.

## Queue order (one stage at a time; gate before proceeding)

Run `drafts/bridge_patch_staged_exec.md` Stages 0–7 verbatim, in
order. Do not paste the whole sheet at once. Summary of gates:

0. **Preflight** (light): no `gp|lean|lake|sage` live; all sha
   pins above `OK`; both prod RESULT greps hit; both verify
   `ok=1`; `ORDER` is the 4-curve form; theorems=26; backups to
   `/tmp/gen_cond2_bridge_pre_t5c19.py` +
   `/tmp/h2_stoll_cond2_bridge_pre_t5c19.lean`.
1–3. **Patch generator only** (sole writer): `ORDER =
   ["c7","c13","t6","t8","t5","c19","t4"]`;
   `CERTIFY_BACKED = {"t5","t6","t8"}` (t4 deliberately absent);
   Findings A/B/C gates; dynamic gates 4 (t5) / 5 (C19) in ORDER
   order. Gate-3 stale fix **excluded** (separate slot). Bridge
   sha still `2f5b94d1…231` after Stage 3 (nothing emitted yet).
   Rollback = restore `/tmp` generator backup, never hand-edit
   the `.lean` or any JSON.
4. **Test matrix** (`/tmp` outputs only), regression first:
   canonical 4-curve emit byte-identical (`2f5b94d1…231`) and
   `--check` PASS before any staged positive; then t5-only
   33 theorems/warnings=7, C19-only 33/7, combined **40/8**,
   RESULT tails `t5(s=2,|Y|=4,d0Coords=[0, 1])` /
   `C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0])` in ORDER order;
   selmer-only positives t5/C19/t4 (exit 0, nothing emitted);
   all refusals exit=1 with sentinel `--out` unchanged — both
   diag exports, t4 q-refuse (alone + with CANON),
   selmer-mandatory t5/C19, plus the mutated-input matrix
   (exec plan Stage 4 item 4; re-pin `selmer_json_sha256` on
   mutated Selmer so the gate under test is what fires).
   **Stage 5 only after the whole matrix is green.**
5. **Real emit + `--check`** (exact command below): exit 0,
   RESULT order `C7 C13 t6 t8 t5 C19`, warnings=8, 40 theorems,
   diff vs pre-image = header + zero11/zero39 + t5/C19 sections
   + cond2 paras + 14 new theorems + one `allCoeffs` doc line;
   existing C7/C13/t6/t8 blocks byte-identical. Record new
   bridge sha — it binds Stage 6. Do **not** pass `--t4-selmer`.
6. **Lean check + axioms + mutations** (exact commands below,
   same serialized slot, in order a/b/c).
7. **Docs + claim wording** (Stage 6 green only; ceilings below).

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

## Exact Stage 6 Lean check commands (MAIN ONLY, serialized)

Plain `lean` 4.34.1 on the import-free generated file; no lake
build, no Mathlib import, **not** `./h2_check.sh` (that wrapper
builds OAI oleans this file does not need). One Lean at a time;
`timeout 600` is headroom, not a budget (t6t8 check: 10s,
`drafts/check_20261220_cond2_bridge_t6t8.log`, EXIT:0).

```sh
cd ~/workspace/goormaghtigh-lean
pgrep -ax 'gp|lean|lake|sage' && echo "STOP: heavy job live"
free -h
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
per curve, require `MUT_EXIT:1` each: flip one `true` in
`sigmaCols5` ⇒ `ker_sigma_t5_trivial` or `sigmaD0_t5_eq` fails;
append col₁ (`[false,false,false,false,false,false,false,false,
true,false,false]`) to `qSet5` ⇒ `cond2_t5` fails; flip one
`true` in `sigmaCols19` ⇒ `ker_sigma_c19_trivial` or
`sigmaD0_c19_eq` fails; append a non-π₂(Γ) im-σ element (first
element named in `cond2_c19_excluded`; record the vector used)
to `qSet19` ⇒ `cond2_c19` fails. Template per mutation:
`cp` bridge to `/tmp/cond2_t5c19_mutation.lean`, apply ONE
mutation, `timeout 600 lean /tmp/cond2_t5c19_mutation.lean;
echo "MUT_EXIT:$?"`.

**L1 done iff:** Stage 4 matrix green + Stage 5 GEN/CHECK exit 0
(40/8) + 6a EXIT:0 at Stage 5 sha + 6b axioms clean + 4 mutations
EXIT:1. Lean EXIT≠0/timeout/axiom red flag: keep emitted file +
logs, diagnose elaboration vs data, fix via generator change +
re-emit + re-check (Stages 4–6 re-run) — never hand-edits,
`native_decide`, or tactic swaps; do not silently revert.

## Claim ceilings (Stage 7 wording; do not exceed)

Quote each curve's labelled sentence **separately** (audit §4):
t5 as zone3/`closed_small_t` slice only (y>2000, 4∣y), second
kernel vector UNIDENTIFIED, unconditional via certify 2/1 (driver
GRH=unknown), isoUsed=depUsed=0, quadpair warning carried; C19
modulo GRH + ALGEBRAIC-B2a iso row, kerDimUpper=7 quoted, never
bare kerDim=6, never at C13 strength. Neither curve closed;
cond2 PASS alone closes no curve and no slice; S1a/S1b/S1c +
Coleman remain labelled; t4 vacuity recorded, not in bridge.
Gate-3 stale-header fix and t4 selmer-only vacuity emit are
separate follow-up slots, not L1.

## Stop conditions (do not work around)

- Any sha/RESULT drift above, diag-for-prod substitution, C19
  export sha ≠ `362d96ad…542a2`: stop, re-queue.
- Regression not byte-identical; counts ≠ 33/7, 33/7, 40/8;
  `--check` drift; existing-block churn: stop before Lean.
- Generator REFUSE (A1–A6): report the exact line. Provenance
  refusals (iso/dep/kerDimUpper/certify/N_pair drift) are status
  changes for human adjudication/re-pinning, not transcription
  details to patch around silently.
- t4 section in the bridge, or any claim beyond the ceilings:
  stop-the-line.
- Commit/push/submit: Jason approval first, always.

## Friction footer

- Slowed by: "L1" is not defined anywhere in the repo (grep for
  `lean_L1`/`L1 queue` hits nothing), so the slot identity had
  to be inferred as the next serialized Lean slot = staged
  t5+C19 extension; also re-verifying every pin (13 shas, ORDER,
  theorem count, 4 RESULT lines) against disk rather than
  trusting the staged sheet, since a stale queue sheet is worse
  than none.
- Guessed: L1 = this t5+C19 bridge slot (the only staged,
  check-ready Lean extension with exact commands already
  specified); plain `lean` not `./h2_check.sh`, per staged exec
  Stage 6 (import-free file); log names follow the staged
  `check_$(date +%Y%m%d)_cond2_bridge_t5c19.log` convention.
- Rule that would help: name Lean slots in the staged sheet
  itself (e.g. "Stage 6 = L1") when the slot is created, so a
  queue sheet can cite the slot instead of reconstructing it;
  and keep one canonical pin table (file + sha) that queue
  sheets link to rather than each re-copying 13 hashes that can
  drift independently.
