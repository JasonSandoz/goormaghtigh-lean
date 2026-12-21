# t10 v3 Selmer export — launch sheet (next slot after Coleman t8 p3)

Date: 2026-12-20 (H2 swarm18 8/10). Scope: this file only.
No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted. Executor: **main agent only**, one
heavy CAS job at a time, foreground (do not background this
slot; if backgrounding becomes necessary, stop and re-sheet
with `pid=` + ≤60s flushed heartbeat + trap-written EXIT per
agents.md brief checklist §6 — none of that is in the commands
below because they are foreground-only).

Sources, not re-derived: `drafts/branchA_t9t10_export_queue.md`
§0–§2, §4 (constants, commands, acceptance),
`drafts/t10_export_prep_audit.md` (GO verdict + 3
pre-registered notes, folded in below), lane order
`drafts/next_cas_lane_order.md` §2 slot 3.

## 0. Why this is next, and the label that travels with it

Predecessor landed: Coleman t8 p3 export
`drafts/coleman_t8_p3_export_20261220.log` RESULT
`exit=0 schema=coleman_d0/v2 t=8 p=3 gate=alpha0_hol_mod3=1
kernel_dim=13 alpha0_pass_rows=1 prec=10 guard_prec=15
stable=1 ortho=1 elapsed=29.08`, `EXIT:0`; validator
`drafts/coleman_t8_p3_validate_20261220.log` PASS
(`PASS_ALPHA0_UNIT`, FULL_STAGE1_EXPORT shape, Stage-1 only,
not true-Ann), `EXIT:0`. That frees the CAS lane for this
slot; it does not change anything about t10's labels.

**t10 is GRH-CONDITIONAL, in every claim, same sentence.**
`bnfinit` uncertified; certify log
`drafts/pari_20261219_t10_certify.log` has START +
`clgp 1 fu 9` only, no result (t9–t12 full certify
EXIT:124 @900s). Non-negotiable consequences:

- Generate certify **mode 0** (default): no `--certify-mode`,
  no `--certify-result/--certify-log`, no in-script certify.
  There is no certify result to merge; inventing one is a
  hand-upgrade. No certify rerun, no cap extension in this
  slot (Jason machine-commitment decision; GRH removal goes
  via δ≤slack, not bigger certify).
- Verify **without `--canonical`** (it requires
  certifyMode=2/certifyResult=1 and fails this export by
  construction); `--require-no-omitted` instead, keeping
  `omittedModelBadPrimes=[]` an error (269 rule). A verifier
  PASS is a GRH-conditional PASS; it never upgrades the label.
- This is the **first** schema-v2/full-basis t10 export
  (sigma on full kernel basis, s=kerDim=2), named `_v3` to
  match t4/t5/t6/t8 v3. Never create a `_v2` (<d0>-only
  sigma, cond1 vacuous) for t10.
- Claim form pinned: Branch A, t=10, genus 9, degree 19,
  amb=39, S=[2,3,3253,346501,17594986063,58665747109],
  targets=[9,5,3,8,3,4] (11+(6+4+9+4+5)=39 ✓),
  threshold=7=t−3, expected slack 5, sigma localDim 21,
  expected kerDim=2, isoUsed=depUsed=0 (no
  isoUsed/kerDimUpper inflation: kerDimUpper=kerDim=2),
  certify status none (mode 0/result 0/log null), Stage-1
  vs true-Ann does not arise here (this is the Selmer
  ambient export, not a Coleman row). Landed values to
  reproduce: `rank=37 kerDim=2 sigma_rank=21/21 cond1=1
  g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]`
  (`drafts/pari_20261219_t10_selmer_fast1.log`). Note the
  landed `GRH=1` token is replaced by
  certifyMode/certifyResult in schema v2 — do not expect
  or invent `GRH=1`.

## 1. PATH pins (verified `test -x` on this machine, 2026-12-20)

The queue/audit commands are reproduced token-for-token
except bare `python3`/`gp`/`timeout` are pinned absolute
(agents.md brief checklist §5). Pinning is the only
deviation; every flag, constant, and argument is verbatim.

| role | pin | status |
|---|---|---|
| GP | `/home/hatch/miniforge3/envs/sage/bin/gp` (never bare PATH `gp`) | OK |
| timeout | `/usr/bin/timeout` | OK |
| python (generator + verifier) | `/usr/bin/python3` (what queue `python3` resolves to; sage-env python was the Coleman pin, not this slot's) | OK |
| sha256sum / grep / cat / free | `/usr/bin/sha256sum`, `/usr/bin/grep`, `/usr/bin/cat`, `/usr/bin/free` | OK |
| `/usr/bin/time` | **does not exist here (EXIT:127, swarm16) — never use it**, no RSS wrapper is queued for this slot | MISSING |

## 2. Step 0 — preflight (light; all must pass before generation)

Refuse-to-overwrite: at drafting,
`drafts/t10_selmer_fast_v3.{gp,json}`,
`drafts/pari_20261220_t10_selmer_v3.log`, and
`drafts/t10_v3_verify.log` were all absent; re-check at run
time. If any exists, stop and reconcile — never regenerate
over a landed export, never generate onto the landed
`drafts/t10_selmer_fast.gp` (provenance anchor), never
overwrite `drafts/pari_20261219_t10_selmer_fast1.log`.
Log names assume a 2026-12-20 run; if run later, re-date
the two log filenames everywhere below, never reuse landed
log names.

Memory gate (new in this sheet, conservative): the
generated script inherits `default(parisize, 4000000000)`
(t6/t8 v3 witness) and no t10 peak-RSS number is on record.
Require MemAvailable ≥ 1 GiB in `free -h` and no other
heavy GP/Sage/Lean job live before Step 3; below that,
defer the slot — never launch into swap. (At drafting,
MemAvailable was ~304 MiB under swarm load: that state
would defer.)

```sh
cd ~/workspace/goormaghtigh-lean
for b in /home/hatch/miniforge3/envs/sage/bin/gp /usr/bin/timeout \
    /usr/bin/python3 /usr/bin/sha256sum /usr/bin/grep /usr/bin/cat \
    /usr/bin/free; do test -x "$b" && echo "OK $b" || echo "MISSING $b"; done
ls drafts/t10_selmer_fast_v3.gp drafts/t10_selmer_fast_v3.json \
  drafts/pari_20261220_t10_selmer_v3.log drafts/t10_v3_verify.log
# expect: 4x "No such file or directory"; any file listed = STOP
/usr/bin/free -h
```

## 3. Step 1 — generate exporter (light Python, no CAS slot)

Exact command (audit §1 GO; positional order
`t amb Sjson targetsjson normtestjson out`):

```sh
cd ~/workspace/goormaghtigh-lean
/usr/bin/python3 drafts/make_exporter.py 10 39 \
  '[2, 3, 3253, 346501, 17594986063, 58665747109]' \
  '[9, 5, 3, 8, 3, 4]' \
  '[[-1, 2, 5], [-1, 3], [2, 3253], [2, 346501], [3, 17594986063], [2, 58665747109]]' \
  drafts/t10_selmer_fast_v3.gp --schema2 --branch A --expected-ker 2
```

Generation failing on any schema-v2 precondition (square M,
`amb = t+1 + Σ_{v≠2}(targets+1)`, `targets[0]=t-1=9`) =
stop and diagnose; port the JSON tail from
`c13_selmer_export.gp` by hand rather than forcing
dimensions. Never hand-patch the generated `.gp`
(regeneration overwrites); fix `make_exporter.py` instead.
JSON path is derived `.gp`→`.json` =
`drafts/t10_selmer_fast_v3.json`.

## 4. Step 2 — pre-run audits (light, before the heavy slot)

Per-file greps (audit note 3: `head -n 30` across both
files can truncate; here t10 only, but keep the habit):

```sh
cd ~/workspace/goormaghtigh-lean
# header regen command must match Step 1 token-for-token (its
# two-line \-continuation split is expected, t8 v3 witness);
# sigma line must read exactly:
# "Sigma wrt Bmat=full kernel basis (s=kerDim); cond1 canonical."
# JSON path must be the _v3 path; no certify flags anywhere
/usr/bin/grep -nE 'make_exporter|full kernel basis|certifyMode|GRH-CONDITIONAL' \
  drafts/t10_selmer_fast_v3.gp
# stale-constant audit, judged BY CONTEXT (audit note 3):
# bare 107 matches any digit string containing it, and
# CERTIFIED legitimately appears in generated code (certFlag
# if-branch strings, template comments) even at mode 0.
# Fail only on: t8 primes 107/6357811/7446626992967 as
# S/norm/gram constants, c7_selmer as script identity, or
# CERTIFIED in the printed certFlag= line / JSON flags.
/usr/bin/grep -nE 'c7_selmer|107|6357811|7446626992967' \
  drafts/t10_selmer_fast_v3.gp
/usr/bin/sha256sum drafts/t10_selmer_fast_v3.gp
```

Record the `.gp` sha256. Two generated-header lines are
wrong for t10 and must be **noted, not followed, not
edited** (audit note 2 + queue §1): the verify line
suggests `--canonical` (forbidden here, §0 governs), and
the Run line prescribes `timeout 900` redirecting to the
landed `drafts/pari_20261219_t10_selmer_fast1.log` — Step 3
below (1800s, new log, append) governs instead.

## 5. Step 3 — heavy slot: t10 v3 export (cap 1800s, foreground)

Cap 1800s is a hang-guard, not a prediction (landed t10
stages were minutes-scale, v=2 local ~80s; no total elapsed
on record). Expiry EXIT:124 = record stage reached +
diagnose, never silently extend, and confirm the gp
process is gone before any next slot. Missing RESULT =
failure regardless of EXIT:0 (GP exits 0 on syntax error).

```sh
cd ~/workspace/goormaghtigh-lean
{ echo "START t10 v3 GRH export cap1800 $(date -u +%FT%TZ)"; \
  /usr/bin/free -h; \
  /usr/bin/sha256sum drafts/t10_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t10_selmer_v3.log
/usr/bin/timeout 1800 /home/hatch/miniforge3/envs/sage/bin/gp \
  -q drafts/t10_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t10_selmer_v3.log 2>&1; echo EXIT:$? \
  >> drafts/pari_20261220_t10_selmer_v3.log
/usr/bin/grep -E 'RESULT|certifyMode|modelBadPrimes|minimalS|bnfsunit' \
  drafts/pari_20261220_t10_selmer_v3.log
```

## 6. Step 4 — verifier (light, same slot, before any PASS wording)

Exact command (audit §2 GO; `--canonical` and
`--allow-over-threshold` correctly absent — ker 2 ≤ 7;
`--require-no-omitted` is implemented though missing from
the verifier's usage docstring: queue is right, docstring
is stale, do not "fix" the command). The 300s timeout is
this sheet's hang-guard addition; VERIFY_EXIT:124 = FAIL.

```sh
cd ~/workspace/goormaghtigh-lean
{ /usr/bin/sha256sum drafts/t10_selmer_fast_v3.gp \
    drafts/t10_selmer_fast_v3.json; \
  /usr/bin/timeout 300 /usr/bin/python3 \
    drafts/generic_selmer_verifier.py --require-no-omitted \
    --expect-t 10 \
    --expect-primes 2,3,3253,346501,17594986063,58665747109 \
    drafts/t10_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t10_v3_verify.log 2>&1
/usr/bin/cat drafts/t10_v3_verify.log
```

A verifier PASS with no saved log file is unverified —
`drafts/t10_v3_verify.log` is part of the deliverable.

## 7. Acceptance gates — ALL required

1. `EXIT:0` **and** RESULT line present **and**
   `drafts/t10_selmer_fast_v3.json` present and nonempty.
   EXIT:0 alone proves nothing.
2. RESULT exactly (token order as generated):
   `RESULT t10_selmer schemaVersion=2 rank=37 kerDim=2 threshold=7 slack=5 kerDimUpper=2 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0 sigma_rank=21/21 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t10_selmer_fast_v3.json`
   Any numeric mismatch vs the landed log = stop, diagnose,
   quote nothing new; never hand-edit JSON or generated
   `.gp`. (`--expected-ker 2` is exported, never asserted
   in GP; the verifier checks kerDim=expectedKerDim
   always-on, so ker≠2 fails verification loudly while the
   export still exists for diagnosis. Intended.)
3. Log lines: `certifyMode=0 certifyResult=0
   certFlag=GRH-CONDITIONAL …`;
   `modelBadPrimes=[2, 3253, 346501, 17594986063, 58665747109] omittedModelBadPrimes=[]`
   (3 is a pure anchor, not a disc prime; nonempty omitted
   = STOP, 269-style audit);
   `minimalS size=33 rank=31 kerDim=2` (drop-3 cross-check;
   differing ker = report both, never pick the smaller);
   spans 9/9, 5/5, 3/3, 8/8, 3/3, 4/4; and
   `bnfsunit res5 S-classgroup=[1, [], []]` — the evidence
   behind exported `fakeDim=selmerDim=kerDim=2,
   kerPsiDim=0` (Cl_S[2]=0, GRH-conditional,
   THEORY-BRIDGE-B2b; the verifier only checks the identity
   as exported). Absent or nontrivial = identity unbacked:
   STOP before quoting selmerDim/rankBound.
4. Verifier PASS (`VERIFY_EXIT:0`, 0 errors) with notes
   `certify flag: GRH-CONDITIONAL (mode=0, result=0)`,
   `t=10 ambientDim=39 rank(M)=37 kerDim=2 threshold=7`,
   `stollSigma sigmaCols=2 kerDim=2 s=2` (preflight
   s = sigmaCols = kerDim; stale t6/t8 v3 verify logs
   predate this note, its absence there is not a
   counter-witness). A fourth note `witness families: ...`
   will also appear (landed spans suggest point=22,
   quadpair=4, divpoly=6) — record it, do not gate on the
   split. **Expected warnings = exactly 3** (audit note 1,
   superseding queue §0's list of 2): GRH-CONDITIONAL
   class/units; quadpair/divpoly square-in-extension
   exporter-asserted; and `fieldDisc has a large cofactor
   not resolved against S by trial division...`
   (deterministic: verifier trial-divides only to 1e6,
   leaving 17594986063·58665747109; same warning in landed
   `t8_v3_verify.log`; benign here because ramified support
   is pinned by modelBadPrimes/omitted=[] + CAS log).
   Record all three as pre-registered; any other warning
   is named in the fold-in, not waved through, and the
   three are not failures.
5. JSON fields: `schemaVersion=2, t=10, branch="A",
   genus=9, degree=19, threshold=7,
   expectedKerDim=kerDim=fakeDim=2, kerPsiDim=0,
   selmerDim=2, rankBound=2, ambientDim=39, localRows=39,
   clgpOrder=1, clgpCyc=[], fuCount=9, isoUsed=depUsed=0,
   kerDimUpper=2, slack=5`,
   `provenance.certifyMode=0, certifyResult=0,
   certifyLog=null`, flags contain GRH-CONDITIONAL and no
   CERTIFIED outside it (verifier strips GRH-CONDITIONAL
   then rejects any residual CERTIFIED). Provenance fields
   non-null and `imSigmaBasis` in RREF (dry-run rule,
   agents.md §6) — a defect first found downstream is a
   missed check here.
6. Record `.gp` + `.json` sha256s (Steps 2/4 logs carry
   them); from then on the JSON is the sole source of truth
   for t10 test elements/σ (halving echoes it verbatim,
   never re-selects).

## 8. Failure routing and what PASS does not queue

- Any gate fails: **halt before any t9 slot** and diagnose
  — a generator/template regression would hit t9 too. t9
  proceeds past a t10 failure only if the cause is proven
  t10-local and main records that finding. Quote nothing
  new; landed RESULT-line values stand with their GRH
  labels; no blind rerun (second attempt needs a named
  root cause); cap extensions and certify reruns are Jason
  decisions, recorded, not defaults.
- PASS quotable form, GRH in the same sentence every time:
  "t10 Selmer GRH-conditional (certifyMode=0, certify
  expired/no result), kerDim=2 < threshold=7, slack 5,
  s=2 full-basis sigma, cond1=1, isoUsed=depUsed=0,
  verifier PASS (--require-no-omitted, not --canonical)".
  This export closes neither t10, Branch A, nor H2: cond2
  halving, Coleman true-annihilator, GRH removal, and Lean
  wiring remain.
- PASS does **not** auto-queue t10 halving (its diag N must
  be priced from t10's own anchors as its own
  pre-registered sheet; genus interpolation is void) nor
  the t9 export (queue §3, separate slot decision after t10
  lands, not a bundle).
- Bookkeeping same turn (main agent): fold RESULT line
  verbatim, sha256s, verifier verdict + warning count (3,
  pre-registered), and the two generated-header
  discrepancies into STATUS/OBLIGATIONS (plan/README/
  agents.md if materially affected); mark this sheet
  superseded in place once folded. Nothing
  committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: the queue command as written uses bare
  `python3`/`gp` (PATH-dependent; agents.md §5 requires the
  exact gp pin) and states no required-free-memory number
  despite the generated script's 4 GB parisize and no t10
  RSS on record; at drafting MemAvailable (~304 MiB under
  swarm load) was below any sane launch threshold, so a
  copy-paste launch at that moment would have run into
  swap. Also no python RSS wrapper exists in drafts/ to
  name per agents.md §5, and `/usr/bin/time` is absent.
- Guessed: the ≥1 GiB MemAvailable gate and the verifier's
  300s guard are this sheet's conservative additions, not
  source-sheet numbers — both labelled as such in place;
  nothing numeric about t10 itself was guessed (all
  constants/gates copied from queue + audit).
- Rule: launch sheets derived from a queue sheet state
  every deviation from the queued command in one place
  (here: absolute PATH pins, memory gate, verifier guard,
  foreground-only) and label each as pin vs new gate, so
  the executor never has to diff two sheets mid-slot to
  learn which command is authoritative. (Amends agents.md
  brief checklist §5–§6; merge at integration.)
