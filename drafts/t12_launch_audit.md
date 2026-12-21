# t=12 launch audit — `drafts/t12_export_queue.md` launch readiness

Date: 2026-12-20. Swarm23 7/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; nothing
committed/pushed/submitted without Jason approval. Audited
against: `drafts/t12_export_queue.md` (queue), `drafts/make_exporter.py`
(parser/header/tail), `drafts/generic_selmer_verifier.py`,
`drafts/t12_selmer_fast.gp` + `drafts/pari_20261219_t12_selmer_fast1.log`
(v1), `drafts/pari_20261219_t12_certify.log`, landed
t10/t9/t11 v3 logs + verify logs, `drafts/t11_launch_audit.md`
(hardened launch pattern), `drafts/cond1_hazard_screen.md`,
`agents.md` brief checklist items 3/5/6. State at audit:
`drafts/t12_selmer_fast_v3.gp`, `.json`,
`drafts/pari_20261220_t12_selmer_v3.log`, `drafts/t12_v3_verify.log`
all absent; wrappers `/home/hatch/miniforge3/envs/sage/bin/gp`,
`/usr/bin/{timeout,python3,sha256sum,grep,free,head}` all
present/executable.

## 0. Verdict: GO, with corrected launch mechanics

Math/constants/gates/GRH discipline in the queue are correct
(§1). Queue position is now live: predecessors t10 (cond1=1,
s=2), t9 (cond1=0, s=4 — genuine failure, adjudicated), t11
(cond1=1, s=4) have all landed schema-v2 + verifier PASS, so
t12 is next in the order-4 slot, and per cond1 hazard screen
it is the large-s canary (s=7, slack 2, 6 untested directions;
second-highest hazard after t18). Its cond1 is **unmeasured**:
v1 `cond1=1` is the void ⟨d0⟩-only s=1 form and staffs no
halving/cond2/Coleman spend until the v3 s=7 measurement lands
(agents.md item 3). Launch mechanics need the same fixes as
t11 (B1–B3/F1–F5 there, none yet folded into this queue):
do not launch from queue §2/§3/§5 verbatim, and never from
the generated file's header. §3 below is the copy-paste
sequence; with it, launch is zero-prep, main-agent serialised
CAS lane only, one heavy CAS at a time.

## 1. Verified correct (no change)

- Generation command (queue §2): positional order + `--schema2
  --branch A --expected-ker 7` matches the parser; absent
  certify flags = certMode 0/result 0/GRH-CONDITIONAL by
  construction; generator asserts pass on pinned constants
  (S sorted, S[0]=2, targets[0]=11=t−1, rows 7+32=39=amb,
  amb=13+(5+5+6+3+7)=39 — rechecked arithmetically), so a
  typo fails at generation, before any CAS slot. Generator
  reads `drafts/t8_selmer_fast.gp` by relative path — the
  `cd` is load-bearing. Bare python3 would be safe (stdlib
  only) but §3 pins `/usr/bin/python3` anyway.
- Constants (queue §1) vs v1 log, line by line: disc
  −2859857208793113001143831148670056952575819776
  (= −2^22·3^23·131·1093·1677323·30156950740058633, product
  rechecked), index 2048, sign [1,11], clgp=[1,[],[]], fu=11,
  dec types as pinned (each Σe·f=23, counts 1/5/5/6/3/7,
  |S_K|=27, rest=26, all principal eexp=[]), fast dims and
  coordGens ranks [25,10,10,12,6,14], nfhilbert_calls=0 at
  v=2, spot-checks OK at 3/131/1093/1677323/P, d0 and
  bnfisunit(uD0) as pinned, norm rank 7, spans
  11/11,4/4,4/4,5/5,2/2,6/6, isoUsed=depUsed=0, M rank 32,
  kerDim 7. Norm tests match v1 gp line 696 exactly;
  Legendre rechecked: 2 nonsquare mod 131/1093/1677323,
  3 nonsquare and 2 square mod P, −1≡2 nonsquare mod 3 —
  so [-1,3] and [3,P] are right and [2,P] would be wrong.
- v1 defect confirmed at call site: `t12_selmer_fast.gp:1047`
  passes `matrix(39,1,i,j,d0[i])`, `[1]` (s=1). Generated
  tail passes full `kerBasis` + `d0coordsSig` at piIdx=13,
  so regeneration is the fix; no hand-patch, no −1−z pin.
- minimalS=null required: tail emits it iff
  `valuation(nf.disc,3)==0`; here v3(disc)=23, so null and
  no `minimalS size=` line. A non-null minimalS = STOP.
  modelBadPrimes=Sfin, omitted=[] is the only correct output
  (disc factorisation above); nonempty omitted = STOP.
- RESULT gate (queue §4.8) matches generated tail
  token-for-token (rank=32, threshold=9, slack=2,
  sigma_rank=25/25 with /25=2t+1, kerEqD0=0 forced by
  kerDim=7). Missing RESULT = failure even on EXIT:0.
  Note the RESULT line carries no `s=` token: quote cond1
  only together with the verifier note `sigmaCols=7
  kerDim=7 s=7` (agents.md item 3), never RESULT alone.
- Verifier shape (queue §5): `--expect-t 12 --expect-primes
  2,3,131,1093,1677323,30156950740058633`, no `--canonical`
  (requires certifyMode=2+result=1; t12 certify log is
  START + clgp/fu only, EXIT:124 @900s on record). Expected
  exactly 3 warnings: GRH class/units, quadpair/divpoly
  exporter-asserted, and fieldDisc cofactor — the last will
  fire here (trial division leaves 1677323·P unresolved
  composite, unlike t9/t11), so queue's "t10 pattern:
  3 warnings" is right but the third family must be named,
  else a correct export looks like a gate failure. Any
  error or fourth warning family = not accepted.
- 1800s cap stands: positive v1 stage blocks ≈ fast places
  17.8s + local v=2 107.5s + field 1.7s (other clocks wrap
  negative, ignore); cap is a hang guard >10x headroom, not
  a budget to extend silently. Failure routing (ker=10
  MARGINAL / ker≥11 STOP-diagnose / cond1=0 is a material
  result, not a rerun trigger) and GRH claim wording stand.
  Cond2 halving (excl. 126, e=23/T=56) is not auto-queued
  on export PASS, and is forbidden outright if cond1=0.

## 2. Blockers / fixes (launch mechanics only)

**B1. Generated header is a trap; queue must say so.**
`make_exporter.py` bakes into every generated file: a
`--canonical` verify line (wrong here, §1) and a Run line
redirecting to `drafts/pari_20261219_t12_selmer_fast1.log`
with cap 900 — i.e. copy-pasting it **overwrites the v1
provenance log** (the expectedKerDim=7 evidence) and
manufactures a canonical failure. Queue never warns. Use
§3 only.

**B2. Verifier command saves no log.** Queue §5 is stdout
only, no timeout, no sha256s. A PASS with no saved log is
unverified (agents.md item 6). Fix: §3 Step 4
(`drafts/t12_v3_verify.log`, timeout 300, sha256s +
VERIFY_EXIT inside).

**B3. Run command violates wrapper/heartbeat rules.**
Queue §3 has bare `gp`/`timeout`, "free memory (parisize
4e9)" with no number, EXIT echoed outside the log, no
START/pid/heartbeat. Agents.md items 5–6 require exact gp
path, `test -x` wrappers, numeric free-memory floor logged
in START header, pid + ≤60s heartbeat + trap EXIT in-log.
Fix: §3 Steps 1+3. (GP stage prints are not a heartbeat:
local v=2 is one ~107s stage.)

**F1. No absence guards.** Generation overwrites an existing
`.gp`, GP tail `rm -f`s the JSON, `>` truncates an existing
log. Fix: `test ! -e` guards in §3 Step 1, re-checked at
launch (audit-time absence above is not a launch guarantee).

**F2. Definitions-load check has no exact command.** Queue
§2 says "main() stripped per repo convention" with no
copy-paste form. Generated file ends `};`/`main();`/`quit;`,
so `head -n -2` + DEFS_OK marker is exact (§3 Step 2); GP
exits 0 on syntax error, so marker grep decides, not EXIT.
It allocates parisize 4e9 — run after memory pre-flight;
it is a light load, not the heavy slot.

**F3. Stale-grep expectations mis-stated; pins too loose.**
Queue §2 grep will not return zero hits on a correct file:
header legitimately contains `t8_selmer` (template
provenance + regen line) and body `c7_` comment refs.
Second grep (`sigStageFast\(gens`, `certModeV`) hits
definition + ~6 lines, pinning nothing. Fix: expected-hit
list + exact-string pins in §3 Step 2, esp.
`sig = sigStageFast(gens, 39, 12, dec[1][1], 13, kerBasis, d0, d0coordsSig);`
and `certModeV = 0; certResultV = 0;`.

**F4. Provenance nits.** (a) Principal-gen print labels are
gens index −1 (prints `12+k`=13..38, stored `gens[13+k]`=
14..39; generator preserves this) — gate eexp=[] unaffected,
but never map label→gens index without +1. (b) Record
sha256 of `make_exporter.py` + template `t8_selmer_fast.gp`
at generation; JSON embeds only the generated script's sha.
(c) Queue §6 bookkeeping: OBLIGATIONS row 48 already carries
t9/t11 v3 entries — landing edit adds t12 s=7
GRH-conditional (or cond1=0 failure) alongside, and marks
v1 cond1 superseded; status_2217/hazard-screen lines saying
t11/t12 cond1 unmeasured / "all cond1=1" are stale in
opposite directions, trust logs + verify logs.

## 3. Corrected exact launch sequence (main agent only)

Supersedes queue §2/§3/§5 commands; queue §1 constants,
§4 gates, §5 GRH discipline, §6 bookkeeping unchanged.
Generated header Run/verify lines are stale (B1) — never copy.

Step 1 — pre-flight (wrappers, absence, memory):

```
cd ~/workspace/goormaghtigh-lean
for b in /home/hatch/miniforge3/envs/sage/bin/gp /usr/bin/timeout \
    /usr/bin/python3 /usr/bin/sha256sum /usr/bin/grep /usr/bin/free \
    /usr/bin/head; do
  test -x "$b" && echo "OK $b" || echo "MISSING $b"; done
for f in drafts/t12_selmer_fast_v3.gp drafts/t12_selmer_fast_v3.json \
    drafts/pari_20261220_t12_selmer_v3.log drafts/t12_v3_verify.log; do
  test ! -e "$f" && echo "ABSENT $f" || echo "PRESENT-STOP $f"; done
/usr/bin/free -h   # require MemAvailable >= 6 GiB (parisize 4e9
                   # + bnfinit/fast-place workspace); else defer
# confirm no other heavy CAS/Lean running before proceeding
```

Step 2 — generate + audit + definitions-load (light):

```
/usr/bin/python3 drafts/make_exporter.py 12 39 \
  '[2, 3, 131, 1093, 1677323, 30156950740058633]' \
  '[11, 4, 4, 5, 2, 6]' \
  '[[-1, 2, 5], [-1, 3], [2, 131], [2, 1093], [2, 1677323], [3, 30156950740058633]]' \
  drafts/t12_selmer_fast_v3.gp --schema2 --branch A --expected-ker 7
/usr/bin/sha256sum drafts/t12_selmer_fast_v3.gp \
  drafts/make_exporter.py drafts/t8_selmer_fast.gp
# stale audit: expected hits ONLY in header/comments --
# t8_selmer (template provenance + regen line), c7_ comment
# refs; any hit in code, or of 3253/346501/58665747109/
# 17594986063/1933/amb=26/amb=28/targets=[10/targets=[7/
# x^11/2/x^10/2 anywhere, = STOP
/usr/bin/grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|3253|346501|58665747109|17594986063|1933|amb=26|amb=28|targets=\[10|targets=\[7|x\^11/2|x\^10/2' \
  drafts/t12_selmer_fast_v3.gp
# exact pins (each exactly one hit, eyeball vs queue §1):
/usr/bin/grep -nF 'Sfin = [2,3,131,1093,1677323,30156950740058633];' drafts/t12_selmer_fast_v3.gp
/usr/bin/grep -nF 'targets = [11,4,4,5,2,6];' drafts/t12_selmer_fast_v3.gp
/usr/bin/grep -nF 'sig = sigStageFast(gens, 39, 12, dec[1][1], 13, kerBasis, d0, d0coordsSig);' drafts/t12_selmer_fast_v3.gp
/usr/bin/grep -nF 'certModeV = 0; certResultV = 0;' drafts/t12_selmer_fast_v3.gp
/usr/bin/grep -nF 'my(normTest = [[-1,2,5],[-1,3],[2,131],[2,1093],[2,1677323],[3,30156950740058633]][vi],' drafts/t12_selmer_fast_v3.gp
# definitions-load (main();/quit; stripped, marker-checked):
{ /usr/bin/head -n -2 drafts/t12_selmer_fast_v3.gp; \
  echo 'print("DEFS_OK"); quit;'; } | \
  /usr/bin/timeout 120 /home/hatch/miniforge3/envs/sage/bin/gp -q \
  > /tmp/t12_defs_check.log 2>&1; echo DEFS_EXIT:$?
/usr/bin/grep -c DEFS_OK /tmp/t12_defs_check.log   # must be 1
```

Step 3 — run (serialised, one heavy CAS; START/pid/heartbeat/
EXIT in the log itself; if date slips past 2026-12-20 rename
log date only, and re-run Step 1 absence guards):

```
cd ~/workspace/goormaghtigh-lean
{ echo "START t12_selmer_v3 $(date -Is) pid=$$ cap=1800s"; \
  /usr/bin/free -h; \
  /usr/bin/sha256sum drafts/t12_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t12_selmer_v3.log 2>&1
( while sleep 60; do echo "HEARTBEAT $(date -Is) stage=see-above" \
    >> drafts/pari_20261220_t12_selmer_v3.log; done ) &
HB=$!
/usr/bin/timeout 1800 /home/hatch/miniforge3/envs/sage/bin/gp -q \
  drafts/t12_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t12_selmer_v3.log 2>&1
EXIT=$?; kill $HB 2>/dev/null
echo "EXIT:$EXIT" >> drafts/pari_20261220_t12_selmer_v3.log
echo EXIT:$EXIT
/usr/bin/grep -E '^RESULT t12_selmer' \
  drafts/pari_20261220_t12_selmer_v3.log   # missing = FAIL any EXIT
/usr/bin/sha256sum drafts/t12_selmer_fast_v3.gp \
  drafts/t12_selmer_fast_v3.json
```

(If backgrounded instead: same log discipline, pid= is the
gp/timeout pid, EXIT written by trap including signals;
dead pid + no EXIT = dead, live pid + mtime stale >120s =
hung, per agents.md.)

Step 4 — verifier (no --canonical; log is part of deliverable):

```
{ /usr/bin/sha256sum drafts/t12_selmer_fast_v3.gp \
    drafts/t12_selmer_fast_v3.json; \
  /usr/bin/timeout 300 /usr/bin/python3 \
    drafts/generic_selmer_verifier.py --expect-t 12 \
    --expect-primes 2,3,131,1093,1677323,30156950740058633 \
    drafts/t12_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t12_v3_verify.log 2>&1
cat drafts/t12_v3_verify.log
```

Acceptance = queue §4 gates 1–8 unchanged, plus verifier
PASS (0 errors, VERIFY_EXIT:0) with exactly the 3 warnings
{GRH class/units, quadpair/divpoly exporter-asserted,
fieldDisc cofactor} and notes `certify flag: GRH-CONDITIONAL
(mode=0, result=0)`, `stollSigma sigmaCols=7 kerDim=7 s=7`,
`t=12 ambientDim=39 rank(M)=32 kerDim=7 threshold=9`.
Either cond1 outcome is the deliverable: cond1=1 at s=7 is
the strongest large-s evidence yet (reprices t14/t18);
cond1=0 joins t9 as genuine failure — report verbatim,
staff no halving, do not tweak constants to chase it.
Claim wording exactly as queue §5 (GRH-conditional, export
alone closes nothing); bookkeeping per queue §6 + F4(c),
uncommitted pending Jason approval.

## Friction footer

- Slowed by: queue sheet predates the t10/t11 launch
  hardening, so every blocker was already solved once in
  `t11_launch_audit.md` and had to be re-derived against
  t12 constants; state also moved under the queue (t9
  cond1=0, t11 landed) making its queue-position and
  OBLIGATIONS wording stale within hours; verifier warning
  count needed reading `prime_divisors` cofactor logic to
  confirm the third warning fires for t12 but not t9/t11.
- Guessed: MemAvailable ≥6 GiB floor (parisize 4e9 +
  workspace, carried from t11 audit; main agent confirms
  against machine state at launch); heartbeat stage label
  nominal (GP stage prints are the real progress signal).
  Nothing numeric about the curve guessed; cond1 at s=7 is
  genuinely unmeasured until this run.
- Rule that would help: fold the §3 command skeleton
  (wrappers/guards/logs/heartbeat/header-trap warning) into
  `make_exporter.py`'s generated header itself — correct
  log name/date, no `--canonical` when certMode=0 — so
  queue sheets stop re-inheriting stale mechanics; until
  then, generate each queue sheet from the last landed
  launch audit with only constants swapped.
