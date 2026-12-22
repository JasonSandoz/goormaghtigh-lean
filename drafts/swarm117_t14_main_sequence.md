# swarm117 lane21 — t14 shard0 verifier: exact main commit/dispatch/banking sequence

For main only. This lane wrote this sheet and nothing else: no wrapper
created, no dispatch, no Lean, no git write. Source:
`drafts/swarm117_t14_wrapper_check.md` (HEAD `acb792a`, commit gap =
wrapper + shard0 log only) + branch criteria in
`drafts/swarm116_bddf_t14_verifier_wrapper_spec.md`.
Labels whole: `delta_paid=0 poitou_owed=1 grh=1 closes=0`.
Caps frozen: inner 900 / timeout_minutes 30 / B0=5000000 /
A=B_taper=32.5 / ceiling=45.9673. Exactly one dispatch; no retry
in-lane; no shards 1..31 until branch read; producer shards never
re-dispatched; cap raise / re-shard = Jason decision.

## 0. Preflight (abort on any mismatch; do not improvise)

```bash
cd ~/workspace/goormaghtigh-lean
git branch --show-current   # Goormaghtigh.goormaghtigh_conjecture.R1.H2
git rev-parse HEAD          # acb792abf7a683c12f85bda88d98048f481df59e
git status --porcelain -- drafts/bddf_t14_verify_shard0.py \
  drafts/banked_t14_shard0/ drafts/banked_t14_verify_shard0/ \
  drafts/bddf_t14_shards.py drafts/bddf_plateau.py \
  drafts/bddf_prime_witness.py drafts/t14_selmer_fast_v3.json
# expect exactly: ?? drafts/banked_t14_shard0/
sha256sum drafts/bddf_t14_shards.py drafts/banked_t14_shard0/slot.log
# 9aac97cb…4701 (verifier) / f4c33b43…ede0 (shard0 log, 8147629 B)
grep -c '^PAIRED ' drafts/banked_t14_shard0/slot.log   # 14165
tail -2 drafts/banked_t14_shard0/slot.log
# RESULT bddf_t14_pairing_gp shard=0 … paired=14165 … B0=5000000 … + EXIT:0
```

If HEAD has moved past `acb792a`: re-verify the four tracked-clean
preconditions (verifier/imports/export shas above) at the new head
before proceeding; the wrapper sha and branch criteria are unchanged.
Do not add the other 31 untracked `banked_t14_shard*/` dirs — not a
precondition for shard0 calibration.

## 1. Create wrapper by programmatic extraction (never retype)

```bash
python3 - <<'EOF'
import re, hashlib, pathlib
spec = pathlib.Path("drafts/swarm116_bddf_t14_verifier_wrapper_spec.md").read_text()
fences = re.findall(r"```python\n(.*?)```", spec, re.S)
assert len(fences) == 1, len(fences)
data = fences[0].encode()
assert len(data.splitlines()) == 16 and len(data) == 544, (len(data.splitlines()), len(data))
assert hashlib.sha256(data).hexdigest() == \
  "a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e"
compile(data, "bddf_t14_verify_shard0.py", "exec")
pathlib.Path("drafts/bddf_t14_verify_shard0.py").write_bytes(data)
print("wrapper ok 16 lines 544 bytes sha a1c6ecf8…962e")
EOF
sha256sum drafts/bddf_t14_verify_shard0.py   # a1c6ecf8…962e, else stop, delete, re-extract
```

## 2. Commit + push exactly the two gap files

```bash
git add drafts/bddf_t14_verify_shard0.py drafts/banked_t14_shard0/slot.log
git diff --cached --name-only   # exactly those two paths, nothing else
git diff --cached --stat        # wrapper 16 lines; slot.log 8.1 MB binary-ish text
git commit -m "t14 BDDF shard0 verifier wrapper + banked shard0 log for cap900 calibration (delta_paid=0 grh=1)"
git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
DISPATCHED_HEAD=$(git rev-parse HEAD); echo "$DISPATCHED_HEAD"
git ls-remote origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
# remote sha MUST equal $DISPATCHED_HEAD before dispatch; record it —
# slot.log head: is checked against it in §4. Dispatching before the
# push lands (or without the log) = branch-D void, calibration burnt.
```

## 3. Dedupe, then exactly one dispatch

```bash
gh run list --workflow heavy-slot.yml --branch Goormaghtigh.goormaghtigh_conjecture.R1.H2 --limit 20
# no in-flight/queued python run for target drafts/bddf_t14_verify_shard0.py
# (list does not show inputs: if any recent python run is ambiguous,
#  inspect it before dispatching — a duplicate is a second paid slot)
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
sleep 10
gh run list --workflow heavy-slot.yml --branch Goormaghtigh.goormaghtigh_conjecture.R1.H2 --limit 5
# record RUN_ID of the new run; verify its headSha == $DISPATCHED_HEAD
gh run watch <RUN_ID> --exit-status || true   # EXIT:124 (branch B) is expected, not a failure to retry
```

## 4. Bank artifact verbatim, then read branch from slot.log only

```bash
mkdir -p drafts/banked_t14_verify_shard0
gh run download <RUN_ID> -n heavy-slot-log -D drafts/banked_t14_verify_shard0/
# serial download only (parallel gh run download has truncated before);
# artifact slot.log lands at drafts/banked_t14_verify_shard0/slot.log —
# if nested under slot-out/, move it verbatim, byte-identical, no edits
head -5 drafts/banked_t14_verify_shard0/slot.log
grep -E '^PROGRESS (parse|verify_start|verify) ' drafts/banked_t14_verify_shard0/slot.log | tail -5
grep -E '^RESULT |^REJECTED |^UNVERIFIED |^elapsed_seconds:|^EXIT:' drafts/banked_t14_verify_shard0/slot.log
sha256sum drafts/banked_t14_verify_shard0/slot.log   # record with branch letter
```

Common gate (any failure = D, void): header `kind: python`,
`target: drafts/bddf_t14_verify_shard0.py`, `args:` empty,
`head: $DISPATCHED_HEAD`; `PROGRESS parse file=1/1 recs_so_far=14165`;
`PROGRESS verify_start logs=1 records=14165 dupes_dropped=0`.
Read in precedence D-common → C → A → B, never from gh status alone.

### Branch A — complete pass (acceptance)
Common gate + `EXIT:0` + exactly one RESULT, field-exact except `<w>`:
`RESULT bddf_t14_shards_verify logs=1 records=14165 dupes_dropped=0
verified=14165 rejected=0 unverified=0 W_paired_plateau=<w> A=32.5
B_taper=32.5 ceiling=45.9673 B0=5000000 pass=1 W_S_and_scorer_owed=1
delta_paid=0 grh=1`. Rate = last `PROGRESS verify` ms_per_rec
(done=14160), cross-check `elapsed_seconds`/14165. Then, and only
then, price shards 1..31: distinct wrappers
`drafts/bddf_t14_verify_shard<K>.py` (only shardK docstring + log path
changed), kind=python cap900/30 parallel, predicted wall_K =
records_K × ms_per_rec ≤ 720s for every K else chunk/reprice.
Shard0 W alone is not a margin; fold needs 32/32 pass=1 rejected=0
then W_S scorer; `delta_paid` stays 0.

### Branch B — timeout, priced (expected; successful calibration)
Common gate + `EXIT:124`, no verifier RESULT, ≥1 `PROGRESS verify
done=<d>/14165 verified=<v> rejected=<r> unverified=<u> elapsed_s=<t>
ms_per_rec=<x> eta_s=<y>` with v+r+u=d and r=u=0 on every line.
Completion needed ≤63.5 ms/rec, so B is the pre-registered likely
outcome. Record exact GHA rate x (last line), shard0 need
14165·x/1000 s, fold aggregate 348145·x/1000 s CPU. STOP: dispatch
nothing further, raise no cap; main reprices (verifier optimisation
vs sub-shard chunking ≤ floor(720000/x) records/slot vs Jason cap
decision). No partial W, no margin, no verified-fraction claim
beyond v/d.

### Branch C — rejection/failure (overrides A/B)
Any of: `EXIT:1` with pass=0 RESULT; rejected>0 or unverified>0 in
RESULT or any PROGRESS line; any `REJECTED p=…` / `UNVERIFIED p=…`
line — including before an EXIT:124 (that is C, not B). STOP, no
fold dispatch, diagnose that record first; quote rate only with the
rejection attached. Bare EXIT:1 with no RESULT/PROGRESS (traceback
in load_export/import) is D, not C.

### Branch D — void (guard)
Common-gate failure, EXIT:2/REFUSE, EXIT:124 with zero verify
PROGRESS, EXIT:0 without exact branch-A RESULT, or traceback before
verify_start. Discard as evidence (not a rate/pass/rejection); fix
ref/wrapper; main decides on a fresh single dispatch — no automatic
retry.

## 5. Bank the read (same turn as branch letter)

```bash
git add drafts/banked_t14_verify_shard0/slot.log
git diff --cached --name-only   # banked log (+ md updates below) only
# update STATUS/plan/README/OBLIGATIONS/agents.md per repo rule with:
# RUN_ID, dispatched head, branch letter, ms_per_rec or <w>, log sha,
# labels delta_paid=0 poitou_owed=1 grh=1 closes=0 unchanged
git commit -m "bank t14 shard0 verifier calibration slot.log: branch <A|B|C|D> run <RUN_ID> (delta_paid=0 grh=1)"
git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
```

No branch moves `delta_paid/poitou_owed/grh`, closes any curve/leaf,
or makes anything uploadable. Next t14 artefact after this sequence
is the banked calibration log + branch letter; 0 further
wrapper/spec/check sheets until it lands.

RESULT swarm117_t14_main_sequence head=acb792a gap=wrapper_plus_shard0_log_only wrapper_sha256=a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e sequence=preflight_extract_hashcheck_commit2files_push_verify_remote_dedupe_1dispatch_kind_python_cap900_min30_oai_false_watch_download_serial_bank branch_A=EXIT0_pass1_verified14165_rejected0_then_price31_pred_le720s branch_B=EXIT124_PROGRESS_rate_r_u_0_expected_stop_reprice branch_C=rejected_or_unverified_gt0_overrides_AB_stop_diagnose branch_D=common_gate_fail_void_no_auto_retry delta_paid=0 poitou_owed=1 grh=1 closes=0 wrapper_created=0 dispatched=0 git_write=0
EXIT:0

## Friction footer

- Trouble: this is the third sheet (swarm116 spec, swarm117 check,
  this sequence) describing one 16-line file + one dispatch; each
  re-derives shas/branches the previous already fixed. Rule (already
  in swarm117 check, restated as the acceptance test for main): the
  next t14 artefact is the wrapper at sha `a1c6ecf8…962e` committed
  with the shard0 log + one banked calibration slot.log with branch
  letter — main executes §0–§5 verbatim instead of commissioning a
  fourth sheet.
- Trouble: the two failure modes that burn the single calibration
  are both ordering errors, not math: dispatch before push lands /
  without the untracked 8.1 MB log (branch D), and duplicate dispatch
  because `gh run list` hides workflow inputs. Rule: sequence cards
  put the remote-head equality check and the dedupe inspection as
  hard gates immediately before the dispatch command, as in §2–§3,
  not as prose caveats elsewhere.
- Measure: if main runs §0–§5 as written, transcription risk is
  zero (programmatic extraction + sha assert), commit scope is
  exactly 2 files then 1 banked log, and branch is read from
  slot.log evidence in D→C→A→B precedence; any deviation (retype,
  extra files, cap change, retry) is a new decision, not this lane.
