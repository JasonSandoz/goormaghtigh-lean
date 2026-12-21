# Bridge patch — staged execution commands (MAIN AGENT ONLY)

H2 swarm28 10/10. Author: **no Lean, no git, no heavy CAS, no code
edit; nothing committed/pushed/submitted.** This file is the only
file created. It converts `drafts/bridge_patch_exec_plan.md`
(swarm22, staging `drafts/bridge_t5c19_patch_audit.md`) into
copy-paste stage blocks for the combined t5 + C19 (+ t4
selmer-only) patch to `drafts/gen_cond2_bridge.py`. Where this
sheet and the exec plan disagree, **the exec plan wins**; where
either disagrees with a queue sheet, the audit wins (combined
counts 40 theorems / warnings=8; both diag exports must refuse).

**How to run:** one stage block at a time, in order, main agent
only. Do not paste the whole sheet at once. Each stage ends in a
gate: proceed only if the gate line prints / the stated values
match exactly. Any gate failure = stop at that stage, report the
exact output, do not work around it. Stages 1–3 are sole-writer
edits to the generator inside one light-Python slot (no parallel
edits to it); Stage 6 is the single serialized Lean slot (swarm
quiesced, no other Lean/GP/Sage live). `--allow-synthetic` /
`--allow-y-missing-pi2` are banned at every stage here.
Nothing is committed/pushed/submitted without Jason approval.

## Stage 0 — Preflight pins + backups (light; any drift = stop)

```sh
cd ~/workspace/goormaghtigh-lean
pgrep -ax 'gp|lean|lake|sage' && echo "STOP: heavy job live"
free -h
sha256sum -c - <<'EOF'
230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c  drafts/gen_cond2_bridge.py
2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231  drafts/h2_stoll_cond2_bridge.lean
ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6  drafts/stoll_q_t5_export.json
61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b  drafts/t5_selmer_fast_v3.json
362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2  drafts/stoll_q_c19_export.json
af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286  drafts/c19_selmer_export.json
5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818  drafts/t4_selmer_fast_v3.json
EOF
echo "SHA_EXIT:$?"   # require 0, every line OK
sha256sum drafts/stoll_q_c7_export.json drafts/stoll_q_c13_export.json \
  drafts/stoll_q_t6_export.json drafts/t6_selmer_fast_v3.json \
  drafts/stoll_q_t8_export.json drafts/t8_selmer_fast_v3.json
# require prefixes C7 b8e14a1b, C13 c2b3d040, t6 9a4964c4/b1567fed,
# t8 fca3a3c1/24c65626 (exec plan Stage 0)
grep -F 'RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 |Y|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0' \
  drafts/halving_t5_prod_v6_n900_20261220.log
grep -F 'RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1' \
  drafts/halving_c19_prod_v6_n200_20261220.log
grep -h RESULT drafts/stoll_q_t5_verify.log drafts/stoll_q_c19_verify.log
# require ok=1 in both verify RESULTs; record C19 export sha
# 362d96ad...542a2 explicitly (its verify log omits the sha line)
grep -n '^ORDER' drafts/gen_cond2_bridge.py
# require ORDER = ["c7","c13","t6","t8"]  (patch not yet landed)
grep -c '^theorem' drafts/h2_stoll_cond2_bridge.lean   # require 26
cp drafts/gen_cond2_bridge.py /tmp/gen_cond2_bridge_pre_t5c19.py
cp drafts/h2_stoll_cond2_bridge.lean /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean
sha256sum /tmp/gen_cond2_bridge_pre_t5c19.py \
  /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean
echo "STAGE0_GATE: proceed only if SHA_EXIT=0, both RESULT greps hit,"
echo "both verify ok=1, ORDER is the 4-curve form, theorems=26"
```

Missing RESULT = failure regardless of EXIT. Diag substituted for
prod, or any sha drift: stop, re-queue (audit §5).

## Stages 1–3 — Patch the generator (sole writer, one slot)

Apply exec plan Stages 1–3 exactly, in order, editing
`drafts/gen_cond2_bridge.py` only — no other file touched, no
emit yet. Checklist (detail in exec plan; do not re-derive):

- Stage 1: `ORDER = ["c7","c13","t6","t8","t5","c19","t4"]`;
  `CERTIFY_BACKED = {"t5","t6","t8"}` (t4 deliberately absent);
  complete t5/c19/t4 registry rows incl. all three `*_note`
  fields, `expected_n_pair` [900,910]/[200,210], certify
  expectations; one predicate per shared site (exec plan §Stage 1
  item 4) — t6/t8 cond2 para stays keyed on `{"t6","t8"}`.
- Stage 2: Findings A/B/C gates — provenance `expected_*`
  exact-int checks in `validate_selmer` (not `validate_q`);
  `expected_n_pair` gate in `validate_q`; strengthened
  explicit-`grh=false` triple; `--t4` refuse in `main` before
  the selmer-mandatory guard and any `validate_q` for t4.
- Stage 3: gates 4 (t5) and 5 (C19) dynamic, ORDER order;
  `.get`-gated frozen-inputs extras; `allCoeffs` doc by max s
  present. **Gate-3 stale fix excluded** — separate later slot.

Checkpoint commands after each of Stages 1, 2, 3 (parse only,
runs no generator code):

```sh
cd ~/workspace/goormaghtigh-lean
python3 -c "import ast; ast.parse(open('drafts/gen_cond2_bridge.py').read()); print('PARSE_OK')"
grep -n '^ORDER\|^CERTIFY_BACKED' drafts/gen_cond2_bridge.py
grep -n 'expected_n_pair\|expected_iso_used\|expected_ker_dim_upper' \
  drafts/gen_cond2_bridge.py
sha256sum drafts/h2_stoll_cond2_bridge.lean
# require still 2f5b94d1...231 (nothing emitted in Stages 1-3)
echo "STAGES1-3_GATE: PARSE_OK, ORDER 7 entries ending t5,c19,t4,"
echo "CERTIFY_BACKED present, bridge sha unchanged"
```

Rollback if Stages 1–4 fail (bridge still the 26-theorem file):
fix the generator, or restore and re-queue — never hand-edit the
`.lean` or any JSON to make a gate pass:

```sh
cp /tmp/gen_cond2_bridge_pre_t5c19.py drafts/gen_cond2_bridge.py
sha256sum drafts/gen_cond2_bridge.py   # require 230c9264...b8c
```

## Stage 4 — Test matrix (light Python, `/tmp` outputs only)

Run in this order; regression first. `CANON` is the current
4-curve input set:

```sh
cd ~/workspace/goormaghtigh-lean
CANON=(--c7 drafts/stoll_q_c7_export.json
       --c13 drafts/stoll_q_c13_export.json
       --t6 drafts/stoll_q_t6_export.json
       --t6-selmer drafts/t6_selmer_fast_v3.json
       --t8 drafts/stoll_q_t8_export.json
       --t8-selmer drafts/t8_selmer_fast_v3.json)
T5=(--t5 drafts/stoll_q_t5_export.json
    --t5-selmer drafts/t5_selmer_fast_v3.json)
C19=(--c19 drafts/stoll_q_c19_export.json
     --c19-selmer drafts/c19_selmer_export.json)

# 4.1 Regression: canonical emit byte-identical to current bridge
python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --out /tmp/bridge_regression.lean; echo "REG_EXIT:$?"
sha256sum /tmp/bridge_regression.lean
# require exit 0 and sha256 2f5b94d1...231; failure = stop here,
# do not proceed to staged positives on a churned base
python3 drafts/gen_cond2_bridge.py --check "${CANON[@]}" \
  --out drafts/h2_stoll_cond2_bridge.lean; echo "REG_CHECK_EXIT:$?"
# require RESULT check PASS byte-identical, exit 0

# 4.2 Staged positives (attribution: 33/7 each, 40/8 combined)
python3 drafts/gen_cond2_bridge.py "${CANON[@]}" "${T5[@]}" \
  --out /tmp/bridge_t5_only.lean; echo "T5_EXIT:$?"
grep -c '^theorem' /tmp/bridge_t5_only.lean   # require 33
python3 drafts/gen_cond2_bridge.py "${CANON[@]}" "${C19[@]}" \
  --out /tmp/bridge_c19_only.lean; echo "C19_EXIT:$?"
grep -c '^theorem' /tmp/bridge_c19_only.lean  # require 33
python3 drafts/gen_cond2_bridge.py "${CANON[@]}" "${T5[@]}" "${C19[@]}" \
  --out /tmp/bridge_combined.lean; echo "COMB_EXIT:$?"
grep -c '^theorem' /tmp/bridge_combined.lean  # require 40
grep -nE 'sorry|admit|native_decide|unsafe' /tmp/bridge_combined.lean
# require prose hits only; RESULT lines must show warnings=7,
# warnings=7, warnings=8 and tails t5(s=2,|Y|=4,d0Coords=[0, 1]) /
# C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0]) in ORDER order
diff /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean /tmp/bridge_combined.lean
# require churn = header + zero11/zero39 + t5/C19 sections +
# cond2 paras + 14 new theorems + one allCoeffs doc line only;
# existing C7/C13/t6/t8 blocks byte-identical and in place
echo "STAGE4_POS_GATE: 33/7, 33/7, 40/8, diff shape as above"
```

```sh
# 4.3 Selmer-only positives (exit 0, nothing emitted)
python3 drafts/gen_cond2_bridge.py --t5-selmer drafts/t5_selmer_fast_v3.json
echo "T5_SELMER_EXIT:$?"
# RESULT selmer-only t5 s=2 kerDim=2 localDim=11 d0Coords=[0, 1]
#   depUsed=0 isoUsed=0 certify=2/1 sha256=61e42358...54b gates=PASS emitted=nothing
python3 drafts/gen_cond2_bridge.py --c19-selmer drafts/c19_selmer_export.json
echo "C19_SELMER_EXIT:$?"
# RESULT selmer-only C19 s=6 kerDim=6 localDim=39 d0Coords=[1, 0, 1, 0, 0, 0]
#   depUsed=0 isoUsed=1 certify=0/0 sha256=af8a7938...3286 gates=PASS emitted=nothing
python3 drafts/gen_cond2_bridge.py --t4-selmer drafts/t4_selmer_fast_v3.json
echo "T4_SELMER_EXIT:$?"
# RESULT selmer-only t4 s=1 kerDim=1 localDim=9 d0Coords=[1]
#   depUsed=0 isoUsed=0 certify=2/1 sha256=5303c364...8818 gates=PASS emitted=nothing
```

```sh
# 4.4 Refusals that need no mutation (sentinel --out must survive)
expect_refuse() {
  name="$1"; shift
  printf 'sentinel\n' > /tmp/bridge_refuse_sentinel.lean
  before=$(sha256sum /tmp/bridge_refuse_sentinel.lean)
  "$@" > "/tmp/bridge_refuse_${name}.log" 2>&1; rc=$?
  after=$(sha256sum /tmp/bridge_refuse_sentinel.lean)
  echo "REFUSE_${name} exit=${rc} sentinel_unchanged=$([ "$before" = "$after" ] && echo 1 || echo 0)"
  grep -h 'REFUSE\|A1' "/tmp/bridge_refuse_${name}.log" | head -n 2
  # require exit=1 and sentinel_unchanged=1 for every case
}
# both diag exports refuse at expected_n_pair (Finding A) --
# a diag emitting is a stop-the-line patch bug
expect_refuse t5_diag python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --t5 drafts/stoll_q_t5_diag_v6_n1400_export.json \
  --t5-selmer drafts/t5_selmer_fast_v3.json \
  --out /tmp/bridge_refuse_sentinel.lean
expect_refuse c19_diag python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --c19 drafts/stoll_q_c19_diag_v6_n500_export.json \
  --c19-selmer drafts/c19_selmer_export.json \
  --out /tmp/bridge_refuse_sentinel.lean
# t4 q-refuse: alone and alongside CANON (selmer-only message)
expect_refuse t4_alone python3 drafts/gen_cond2_bridge.py \
  --t4 anything --out /tmp/bridge_refuse_sentinel.lean
expect_refuse t4_canon python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --t4 anything --t4-selmer drafts/t4_selmer_fast_v3.json \
  --out /tmp/bridge_refuse_sentinel.lean
# selmer-mandatory for both new curves
expect_refuse t5_noselmer python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --t5 drafts/stoll_q_t5_export.json \
  --out /tmp/bridge_refuse_sentinel.lean
expect_refuse c19_noselmer python3 drafts/gen_cond2_bridge.py "${CANON[@]}" \
  --c19 drafts/stoll_q_c19_export.json \
  --out /tmp/bridge_refuse_sentinel.lean
echo "STAGE4_REFUSE_GATE: all six exit=1, sentinel unchanged"
```

Mutated-input refusals (exec plan Stage 4 item 4) run under the
same harness discipline before Stage 5: unmutated pinned files by
original repo path; mutated-Selmer cases re-pin the q header
`selmer_json_sha256` to the mutated file's sha so the gate under
test is what fires; sentinel `--out` + exit 1 asserted per case.
Cases: t5 grh=true / grh=null+certifyMode=1 / grh key deleted /
branch `"A"` in either JSON / isoUsed=1 / depUsed=1 /
certifyResult=true / explicit grh=false+certifyMode=1; C19
grh=null **and** grh=false (relaxation-leak cross term) /
isoUsed=0 / isoUsed=true / depUsed=1 / kerDimUpper=6 /
kerDimNoIsoRows≠6 / certifyResult=1; drifted t4 Selmer
isoUsed=1 selmer-only; per curve sigmaMatrix bit-flip, Y
bit-flip into excluded element, Y truncated, swapped t5↔C19
Selmer; selmer-only drift t5 isoUsed=1, C19 kerDimUpper=6
(PASS must not print). Record every REFUSE line in the slot
report. **Stage 5 only after the whole matrix is green.**

## Stage 5 — Real emit + `--check` (same slot, Stage 4 green)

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
echo "GEN_EXIT:$?"
# require exit 0; RESULT order C7 C13 t6 t8 t5 C19, warnings=8;
# do NOT pass --t4-selmer in the emit command
python3 drafts/gen_cond2_bridge.py --check \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"   # require RESULT check PASS byte-identical, exit 0
grep -cE '^theorem' drafts/h2_stoll_cond2_bridge.lean   # require 40
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
diff /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean drafts/h2_stoll_cond2_bridge.lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # record: binds Stage 6
echo "STAGE5_GATE: GEN/CHECK exit 0, 40 theorems, diff = Stage 4.2 shape"
```

Counts ≠ 40/8, `--check` drift, or existing-block churn: stop
before Stage 6, never hand-merge. A branch=`zone3` refusal means
Stage 1 predicates were not applied — fix the generator, never
the JSON label.

## Stage 6 — Lean check + axioms + mutations (MAIN ONLY, serialized)

One Lean job at a time, ever; swarm quiesced, no other heavy
GP/Sage/Lean live. Plain `lean` 4.34.1, import-free file, no lake
build, no Mathlib import. Same slot, in order (a) check,
(b) axioms over all 40, (c) mutations on `/tmp` copies only.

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
echo "STAGE6A_GATE: log EXIT:0, sha = Stage 5 recorded sha"
```

```sh
# (b) axiom gate: concatenated copy in /tmp, repo file untouched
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
echo "STAGE6B_GATE: EXIT:0, grep empty, axioms subset of {propext}"
```

Axiom expectations: all 40 "does not depend on any axioms"
except `cond2_*`/`cond2_*_excluded`/`cond2_c13_columns_excluded`
may depend on `propext` only (quote as-is, never round to "no
axioms"); any axiom on shape/ker/sigmaD0/enumeration theorems =
stop, no claim. Timeout 600 is headroom, not a budget (t6t8
check took 10s).

(c) Mutation sanity, same slot, `/tmp` copies only, record both
EXITs per curve: flip one `true` in `sigmaCols5` ⇒
`ker_sigma_t5_trivial` or `sigmaD0_t5_eq` fails EXIT:1; append
col₁ (`[false,false,false,false,false,false,false,false,true,
false,false]`) to `qSet5` ⇒ `cond2_t5` fails. Flip one `true`
in `sigmaCols19` ⇒ `ker_sigma_c19_trivial` or `sigmaD0_c19_eq`
fails; append a non-π₂(Γ) im-σ element (first element named in
`cond2_c19_excluded`'s statement; record the vector used) to
`qSet19` ⇒ `cond2_c19` fails.

```sh
# template per mutation (edit the /tmp copy between cp and lean):
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_t5c19_mutation.lean
# ... apply ONE mutation above to /tmp/cond2_t5c19_mutation.lean ...
timeout 600 lean /tmp/cond2_t5c19_mutation.lean; echo "MUT_EXIT:$?"
# require MUT_EXIT:1 for each of the four mutations
echo "STAGE6_GATE: check EXIT:0 + axioms clean + 4 mutations EXIT:1"
```

Lean EXIT≠0/timeout/axiom red flag: keep emitted file + logs,
diagnose elaboration vs data, fix via generator change + re-emit
+ re-check (Stages 4–6 re-run) — never hand-edits,
`native_decide`, or tactic swaps; do not silently revert.

## Stage 7 — Docs + claim wording (main; Stage 6 green only)

Update STATUS/plan/README/OBLIGATIONS/agents.md per standing
rule, quoting each curve's labelled sentence **separately**
(audit §4): t5 as zone3/`closed_small_t` slice only (y>2000,
4∣y), second kernel vector UNIDENTIFIED, unconditional via
certify 2/1 (driver GRH=unknown), isoUsed=depUsed=0, quadpair
warning carried; C19 modulo GRH + ALGEBRAIC-B2a iso row,
kerDimUpper=7 quoted, never bare kerDim=6, never at C13
strength. Neither curve closed; cond2 PASS alone closes no
curve and no slice; S1a/S1b/S1c + Coleman remain labelled; t4
vacuity recorded, not in bridge. Gate-3 stale-header fix and the
t4 selmer-only vacuity emit path are separate follow-up slots.
**Nothing committed/pushed/submitted without Jason approval.**

## Stop conditions (do not work around)

- Any Stage 0 sha/RESULT drift, diag-for-prod substitution, C19
  export sha ≠ `362d96ad…542a2`: stop, re-queue.
- Regression not byte-identical; counts ≠ 33/7, 33/7, 40/8;
  `--check` drift; existing-block churn: stop before Lean.
- Generator REFUSE (A1–A6): report the exact line. Provenance
  refusals (iso/dep/kerDimUpper/certify/N_pair drift) are status
  changes for human adjudication/re-pinning, not transcription
  details to patch around silently.
- t4 section in the bridge, or any claim beyond the queues'
  ceilings: stop-the-line.
- Commit/push/submit: Jason approval first, always.

## Friction footer

- Slowed by: the exec plan already staged the work, but turning
  it into paste-ready blocks meant re-checking every command for
  exit-capture correctness (rc read immediately, tee/PIPESTATUS
  traps, sentinel survival on refusals) and deciding which
  refusals are command-ready as-is vs which need the
  mutated-input harness (re-pinned sha) that no sheet spells out
  as code.
- Guessed: `warnings=N` and the RESULT tails print in the
  generator RESULT line in the form the exec plan quotes (gate
  text says verify, not assume); `--check` accepts the flag
  before the curve inputs as in the plan's Stage 5; the
  `expect_refuse` helper shape is the attribution format main
  wants recorded per refusal.
- Rule that would help: an exec plan that will be run verbatim
  should ship its refusal/mutation harness as code (sentinel +
  re-pin helper) alongside the case list — the case list alone
  leaves the most error-prone part (mutating inputs without
  tripping the wrong gate) to be improvised in the slot.
