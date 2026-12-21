# t=11 launch audit — `drafts/t11_export_queue.md` exact commands/gates

Date: 2026-12-20. Swarm21 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; nothing
committed/pushed/submitted without Jason approval. Audited
against: `drafts/make_exporter.py` (header + arg parser +
header/tail generation), `drafts/generic_selmer_verifier.py`
(arg parser + canonical rule), landed
`drafts/t10_selmer_fast_v3.gp` / `drafts/pari_20261220_t10_selmer_v3.log`
/ `drafts/t10_v3_verify.log` / `drafts/t9_v3_verify.log` (worked
schema-v2 pattern), `drafts/pari_20261219_t11_selmer_fast1.log`
(v1), `drafts/pari_20261219_t11_certify.log`,
`drafts/cond2_rollout_remaining.md` §§2-3, `agents.md` brief
checklist items 5-6. State at audit: `drafts/t11_selmer_fast_v3.gp`,
`.json`, and `drafts/pari_20261220_t11_selmer_v3.log` all absent;
wrappers `/usr/bin/timeout`, `/usr/bin/python3`,
`/usr/bin/sha256sum`, `/usr/bin/grep`, and
`~/miniforge3/envs/sage/bin/gp` all present/executable
(`/usr/bin/time` absent, correctly unused).

## 0. Verdict

Constants, generation command, acceptance gates, and GRH
discipline in the queue sheet are **correct** (§1). The launch
mechanics are **not yet copy-paste ready**: 3 blockers and
5 fixes below, all in command wrapping/logging, none in the
math. With §3's corrected sequence the launch is zero-prep.
Do not launch from the queue sheet's §3/§5 commands verbatim,
and never from the generated file's header (blocker B1).

## 1. Verified correct (no change)

- Generation command (§2 of queue): positional order
  `t amb Sjson targetsjson normtestjson out` + `--schema2
  --branch A --expected-ker 4` matches `make_exporter.py`
  parser exactly; absent certify flags = certMode 0 /
  certResult 0 / GRH-CONDITIONAL by construction; branch label
  `A` passes the charset assert; generator's own asserts
  (S sorted, S[0]=2, targets[0]=10=t-1, rows 5+21=26=amb,
  amb=12+(5+5+4)=26) all pass on the pinned constants, so a
  typo fails at generation, before any CAS slot. Generator
  reads `drafts/t8_selmer_fast.gp` by relative path — the
  queue's `cd ~/workspace/goormaghtigh-lean` is load-bearing,
  keep it. Bare `python3` is safe here (stdlib only:
  pathlib/re/sys/json; no sage import, so no PATH prepend
  needed for generation).
- Constants (§1 of queue) vs v1 log, line by line: disc
  26609386295324692476130814361404399681536
  (= 2^20·1933·13128136722805800971319222468217, rechecked
  arithmetically), index 1024, sign [1,10], clgp=[1,[],[]],
  fu=10, dec types, |S_K|=15, rest=14, fast dims [23,10,10,8],
  coordGens ranks [22,10,10,8] (v=2 fast dim 23 with coord
  rank 22 is the v1 measurement, not a typo), d0 (26 entries,
  as pinned), bnfisunit(uD0) len 11, norm rank 5, spans
  10/10, 4/4, 4/4, 3/3, isoUsed=depUsed=0, M rank 22,
  kerDim 4. Norm tests match `branchA_t10_t11_export.md` §2
  (v3 {2,3}, v1933 {2,1933}, vP29 {5,P29}).
- v1 defect diagnosis (§0 of queue) confirmed at the call
  site: `drafts/t11_selmer_fast.gp:1047` passes
  `matrix(26,1,i,j,d0[i])` and `[1]` — kernel basis `<d0>`
  only, s=1. v1 `cond1=1` is not canonical; v3 must re-earn
  it at s=4. Generated tail passes full `kerBasis` +
  `d0coordsSig` (t10 v3 line 1071 pattern), so the fix is
  indeed regeneration, not hand-patching.
- minimalS expectation size 21 / rank 17 / kerDim 4:
  generator drops the 5 columns `11+j` for sprimes above 3
  (gens[13..17]) and the norm_3 + 4 local-v3 rows; 26-5=21
  both ways, kerDim preserved = 4 ⇒ rank 17. Correct, and
  derived from actual gens order as the queue claims.
- modelBadPrimes = [2, 1933, P29], omitted = []: tail
  computes `factor(abs(poldisc(g)))` unit-row-dropped;
  disc factorisation above makes this the only possible
  output if the field is right. Gate 6 STOP on nonempty
  omitted is correct (269 rule).
- RESULT gate (§4.8 of queue) matches the generated tail
  token-for-token (t10 v3 RESULT line with t11 numbers:
  rank=22, threshold=8, slack=4, sigma_rank=23/23 — the
  `/23` is `__SIGDIM__`=2t+1 substituted, certOk=1 is the
  kernelCert identity flags, kerEqD0=0 forced by kerDim=4).
  Missing RESULT = failure even on EXIT:0: correct, GP
  exits 0 on syntax error.
- Verifier invocation shape (§5 of queue): `--expect-t 11
  --expect-primes 2,3,1933,13128136722805800971319222468217`
  matches the verifier parser; omitting `--canonical` is
  correct and required (canonical demands certifyMode=2 +
  certifyResult=1, verifier line 492-494; t11 has neither,
  and the certify log on record is START + clgp/fu only,
  EXIT:124 @900s per queue/memory). GRH claim wording and
  no-certify-rerun discipline stand as written.
- 900s cap: v1 local v=2 stage 75152ms + fast places 6951ms
  + field 865ms ≈ 83s of positive stage time (other stage
  clocks negative from gettime wrap, ignore). 900s is >10x
  headroom; hitting it is a hang diagnosis, not a budget
  extension. Correct as a silent-failure guard.

## 2. Blockers / fixes (launch mechanics only)

**B1. Generated header commands are traps; queue must say so.**
`make_exporter.py` bakes two stale lines into every generated
file (visible in t10 v3 header lines 17-24): the verify line
includes `--canonical` (wrong for t11, §5 of queue), and the
Run line redirects to `drafts/pari_20261219_t11_selmer_fast1.log`
— **the v1 provenance log**. Anyone copy-pasting the header
overwrites the expectedKerDim=4 evidence and manufactures a
canonical verifier failure. Queue §2/§3 never warn against
the header. Fix: one explicit sentence in the launch note —
header Run/verify lines superseded, use §3 below only
(t10 launch sheet audit note 2 did this; t11 queue dropped it).

**B2. Verifier command saves no log.** Queue §5 prints to
stdout only. Per agents.md, a verifier PASS with no saved log
file is unverified, and the verifier log path must be named
up front. Also no timeout (hang guard) and no sha256s in the
record. Fix: §3 Step 4 (timeout 300, sha256s + VERIFY_EXIT
into `drafts/t11_v3_verify.log`, t10 pattern).

**B3. Run command violates the wrapper/heartbeat rules.**
Queue §3: `PATH=... timeout 900 gp -q ...; echo EXIT:$?`.
Agents.md brief checklist 5-6 requires: exact gp path
(`~/miniforge3/envs/sage/bin/gp`, never bare `gp`), every
wrapper `test -x`-checked before queueing, required free
memory stated as a number and logged, background START with
`pid=` + flushed heartbeat ≤60s + trap-written EXIT in the
log. Queue §3 has bare `gp`/`timeout`, "free memory
(parisize 4e9)" with no number, EXIT echoed outside the log
(cron dead-pid check then finds no EXIT), and no pid/heartbeat
if backgrounded. Fix: §3 Steps 1+3. (Stage prints inside GP
are progress, not a heartbeat: local v=2 is one ~75s stage
with no print until it ends, and a hang there is exactly the
failure the heartbeat exists to distinguish.)

**F1. No absence guards; generation/run overwrite silently.**
Queue pre-flight says "log name unused" in prose, but no
command checks it. Generation overwrites an existing
`t11_selmer_fast_v3.gp`; the GP tail `rm -f`s and rewrites
the JSON; `>` truncates an existing log. A second launch
(or a launch after a partial first) destroys the first
artefacts without a word. Fix: `test ! -e` guards in §3
Step 1 for .gp/.json/log/verify-log, re-checked at run time
(state above is audit-time only).

**F2. Definitions-load check has no exact command.** Queue §2
says "main() stripped per repo convention" — there is no
copy-paste command, and the generated file's structure
(definitions, then `main() = {...};` then final two lines
`main();` / `quit;`) makes the strip well-defined but
unstated. A syntax error must not burn the CAS slot, and GP
exits 0 on syntax error, so the check needs a marker grep,
not an exit code. Fix: §3 Step 2 exact command
(`head -n -2` + DEFS_OK marker; note it still allocates
parisize 4e9, so it runs after the memory pre-flight, and
it is a light load, not the heavy slot).

**F3. Stale-grep expectations mis-stated; key pins missing.**
Queue §2 grep will **not** return zero hits on a correct
file: the header legitimately contains `t8_selmer`
(template provenance + regen command) and the body contains
`c7_` comment references (`c7_fast_exporter_code.md`,
`c7_iso_constraints_audit.md` in t10 v3). "Zero hits outside
friction/history comments, every hit explained" covers this
only if the launcher knows the expected hit list in advance;
as written it invites either a false alarm or a waved-through
real hit. Also the second grep is too loose to pin what
matters: `sigStageFast\(gens` hits the definition as well as
the call, `certModeV` hits ~6 lines. Fix: expected-hit list
+ exact-string pins in §3 Step 2, esp.
`sig = sigStageFast(gens, 26, 11, dec[1][1], 12, kerBasis, d0, d0coordsSig);`
(full kerBasis, piIdx 12 — the whole point of the re-export)
and `certModeV = 0; certResultV = 0;`.

**F4. Verifier warning family under-specified.** Queue §5
accepts warnings "naming GRH-conditional class/units and
quadpair/divpoly witness certificates (t10 v3 pattern:
3 warnings)" and rejects "a warning not in that family".
But t10's 3 warnings were those two **plus** `fieldDisc has
a large cofactor not resolved against S by trial division`
(t10_v3_verify.log) — t9 got only 2, no cofactor warning.
t11's disc has the 29-digit P29 in S, so the cofactor
warning may or may not fire; as written, if it fires the
gate rejects a good export, and if the launcher expects
exactly 3 and gets 2, same confusion. Fix: accept 2-3
warnings from the named three families {GRH class/units,
quadpair/divpoly exporter-asserted, fieldDisc cofactor};
any error or fourth family = not accepted. Also pin the
verifier notes, which the queue omits: `certify flag:
GRH-CONDITIONAL (mode=0, result=0)`, `stollSigma
sigmaCols=4 kerDim=4 s=4` (the s=kerDim preflight agents.md
requires travelling with every cond1 quote), `t=11
ambientDim=26 rank(M)=22 kerDim=4 threshold=8`.

**F5. Two provenance nits.** (a) Principal-gen print labels
are off by one vs gens indices: generated code stores
`gens[12+k]` (13..26) but prints `principal gen 11+k`
(12..25, as in the v1 log). Gate 2's `eexp=[]` check is
unaffected, but nobody should map a printed label to a gens
index without the +1. (b) Record sha256 of
`drafts/make_exporter.py` and template
`drafts/t8_selmer_fast.gp` at generation: the JSON embeds
only the generated script's sha, so generator/template drift
between generation and a later regeneration is otherwise
invisible. §3 Step 2 records all three.

Non-issues checked and cleared: classify cap 20000 and
divpoly m≤4-at-2 families in gate 5 are already in the
template (t10 v3 lines 746/779/813), no hand-patch needed;
`isoUsed>0` ⇒ PASS_threshold_iso_upper + kerDimUpper-only
quoting matches the generated gate logic; ker=9 MARGINAL /
ker≥10 STOP-diagnose routing is consistent with the unit
bound and the v1 measurement; cond2 halving not auto-queued
on export PASS (order 3, excl. 14, e=21/T=52) matches
cond2 sheet §2 row t11.

## 3. Corrected exact launch sequence (main agent only)

Supersedes queue §2-§3/§5 commands; queue §1 constants,
§4 gates, §5 GRH discipline, §6 bookkeeping unchanged.
Header Run/verify lines in the generated .gp are stale
(B1) — never copy them.

Step 1 — pre-flight (wrappers, absence, memory):

```
cd ~/workspace/goormaghtigh-lean
for b in /home/hatch/miniforge3/envs/sage/bin/gp /usr/bin/timeout \
    /usr/bin/python3 /usr/bin/sha256sum /usr/bin/grep /usr/bin/free; do
  test -x "$b" && echo "OK $b" || echo "MISSING $b"; done
for f in drafts/t11_selmer_fast_v3.gp drafts/t11_selmer_fast_v3.json \
    drafts/pari_20261220_t11_selmer_v3.log drafts/t11_v3_verify.log; do
  test ! -e "$f" && echo "ABSENT $f" || echo "PRESENT-STOP $f"; done
/usr/bin/free -h   # require MemAvailable >= 6 GiB (parisize 4e9
                   # + bnfinit/fast-place workspace); else defer
# confirm no other heavy CAS/Lean running before proceeding
```

Step 2 — generate + audit + definitions-load (light):

```
/usr/bin/python3 drafts/make_exporter.py 11 26 \
  '[2, 3, 1933, 13128136722805800971319222468217]' \
  '[10, 4, 4, 3]' \
  '[[-1, 2, 5], [2, 3], [2, 1933], [5, 13128136722805800971319222468217]]' \
  drafts/t11_selmer_fast_v3.gp --schema2 --branch A --expected-ker 4
/usr/bin/sha256sum drafts/t11_selmer_fast_v3.gp \
  drafts/make_exporter.py drafts/t8_selmer_fast.gp
# stale audit: expected hits ONLY in header/comments --
# t8_selmer (template provenance + regen line), c7_ comment
# refs; any hit in code, or of 3253/346501/58665747109/
# 17594986063/amb=39/amb=28/targets=[9/targets=[7/expected 7/
# x^13/2/x^10/2 anywhere, = STOP
/usr/bin/grep -nE 'c7_|C7|t8_selmer|t10_selmer|3253|346501|58665747109|17594986063|amb=39|amb=28|targets=\[9|targets=\[7|expected 7|x\^13/2|x\^10/2' \
  drafts/t11_selmer_fast_v3.gp
# exact pins (each exactly one hit, eyeball vs queue §1):
/usr/bin/grep -nF 'Sfin = [2,3,1933,13128136722805800971319222468217];' drafts/t11_selmer_fast_v3.gp
/usr/bin/grep -nF 'targets = [10,4,4,3];' drafts/t11_selmer_fast_v3.gp
/usr/bin/grep -nF 'sig = sigStageFast(gens, 26, 11, dec[1][1], 12, kerBasis, d0, d0coordsSig);' drafts/t11_selmer_fast_v3.gp
/usr/bin/grep -nF 'certModeV = 0; certResultV = 0;' drafts/t11_selmer_fast_v3.gp
/usr/bin/grep -nE 'normTest = \[\[-1,2,5\],\[2,3\],\[2,1933\],\[5,13128136722805800971319222468217\]\]' drafts/t11_selmer_fast_v3.gp
# definitions-load (main();/quit; stripped, marker-checked;
# GP exits 0 on syntax error so EXIT alone proves nothing):
{ head -n -2 drafts/t11_selmer_fast_v3.gp; \
  echo 'print("DEFS_OK"); quit;'; } | \
  /usr/bin/timeout 120 /home/hatch/miniforge3/envs/sage/bin/gp -q \
  > /tmp/t11_defs_check.log 2>&1; echo DEFS_EXIT:$?
/usr/bin/grep -c DEFS_OK /tmp/t11_defs_check.log   # must be 1
```

Step 3 — run (serialised, one heavy CAS; START/pid/heartbeat/
trap-EXIT in the log itself):

```
cd ~/workspace/goormaghtigh-lean
{ echo "START t11_selmer_v3 $(date -Is) pid=$$ cap=900s"; \
  /usr/bin/free -h; \
  /usr/bin/sha256sum drafts/t11_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t11_selmer_v3.log 2>&1
( while sleep 60; do echo "HEARTBEAT $(date -Is) stage=see-above" \
    >> drafts/pari_20261220_t11_selmer_v3.log; done ) &
HB=$!
/usr/bin/timeout 900 /home/hatch/miniforge3/envs/sage/bin/gp -q \
  drafts/t11_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t11_selmer_v3.log 2>&1
EXIT=$?; kill $HB 2>/dev/null
echo "EXIT:$EXIT" >> drafts/pari_20261220_t11_selmer_v3.log
echo EXIT:$EXIT
/usr/bin/grep -E '^RESULT t11_selmer' \
  drafts/pari_20261220_t11_selmer_v3.log   # missing = FAIL any EXIT
/usr/bin/sha256sum drafts/t11_selmer_fast_v3.gp \
  drafts/t11_selmer_fast_v3.json
```

(If run in background instead: same log discipline, pid= is
the gp/timeout pid, EXIT written by trap including signals;
dead pid + no EXIT = dead, live pid + log mtime stale >120s
= hung, per agents.md.)

Step 4 — verifier (no --canonical; log is part of the
deliverable):

```
{ /usr/bin/sha256sum drafts/t11_selmer_fast_v3.gp \
    drafts/t11_selmer_fast_v3.json; \
  /usr/bin/timeout 300 /usr/bin/python3 \
    drafts/generic_selmer_verifier.py --expect-t 11 \
    --expect-primes 2,3,1933,13128136722805800971319222468217 \
    drafts/t11_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t11_v3_verify.log 2>&1
cat drafts/t11_v3_verify.log
```

Acceptance = queue §4 gates 1-8 unchanged, plus: verifier
PASS (0 errors, VERIFY_EXIT:0) with 2-3 warnings only from
{GRH class/units, quadpair/divpoly exporter-asserted,
fieldDisc cofactor} and notes `sigmaCols=4 kerDim=4 s=4`,
`ambientDim=26 rank(M)=22`, certify mode=0/result=0 (F4);
principal-gen labels read as gens index −1 (F5a). Claim
wording exactly as queue §5 (GRH-conditional, export alone
closes nothing); bookkeeping per queue §6, uncommitted
pending Jason approval.

## Friction footer

- Slowed by: the queue sheet is math-complete but its
  commands predate the t10 launch-sheet hardening
  (absolute wrappers, absence guards, verifier log,
  heartbeat) — every blocker here was already solved once
  in `drafts/t10_v3_launch_sheet.md` and silently dropped
  when the t11/t12 queue sheets were written from the older
  template; the generated-header trap (B1) is invisible
  until you read make_exporter.py's header generation, not
  the queue sheet.
- Guessed: MemAvailable ≥6 GiB floor (parisize 4e9 +
  workspace; t10 sheet used ≥1 GiB for a larger curve, which
  looks optimistic — main agent to confirm against machine
  state at launch); whether the fieldDisc cofactor warning
  fires for t11 (hence the 2-3 range, F4); heartbeat stage
  label is nominal since GP stage prints are the real
  progress signal. Nothing numeric about the curve guessed.
- Rule that would help: queue sheets should be generated
  from the last landed launch sheet's command skeleton
  (wrappers/guards/logs/heartbeat) with only constants
  swapped, and every queue sheet should carry the one-line
  "generated header Run/verify lines are stale, never copy"
  warning until make_exporter.py stops baking a
  `--canonical` verify line and a `pari_20261219_..._fast1`
  log name into GRH exports.
