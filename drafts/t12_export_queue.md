# t=12 export queue — schema-v2 (v3) exporter, exact constants/gates

Date: 2026-12-20. Swarm20 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t12_pipeline.md` (math spec),
`drafts/branchA_t12_t14_export.md` §1 (pinned constants/norm
tests), `drafts/pari_20261219_t12_selmer_fast1.log` (landed v1
run), `drafts/t12_selmer_fast.gp` (v1 script as executed),
`drafts/t10_selmer_fast_v3.gp` + `drafts/pari_20261220_t10_selmer_v3.log`
(worked schema-v2 example), `drafts/make_exporter.py` header,
`drafts/cond2_rollout_remaining.md` §§1-3 (queue position: t12
is order 4, after t10→t9→t11), `drafts/grh_slack_next.md` (GRH
state). At writing, `drafts/t12_selmer_fast_v3.{gp,json}` and
any `pari_20261220_t12*` log are absent — this sheet is the
missing queue spec, zero-prep when its slot comes.

## 0. Why a re-export (v1 landed, not quotable as schema-v2)

Landed v1 (`drafts/t12_selmer_fast.gp`, log above):
`RESULT t12_selmer rank=32 kerDim=7 sigma_rank=25/25 cond1=1
g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- Sigma called as `sigStageFast(gens, 39, 12, dec[1][1], 13,
  matrix(39,1,i,j,d0[i]), d0, [1])` — kernel basis = `<d0>` only,
  **not** the full 7-dim kernel. Its `cond1=1` is therefore not
  the canonical cond1 (ker σ ⊆ <d0> inside ker M, s=7) and must
  be re-earned by the v3 run; do not quote v1 cond1 downstream.
  (OBLIGATIONS.md already restricts quotable full-basis cond1
  to C19/t4/t5/t6/t8/t10; t12 is not in that list.)
- Stale header (C7 spec/S_fin/expected M 18x18), stale prints
  (`norm matrix 5x18` comment, `ambient basis a0..a17` comment,
  principal-gen label `12+k` vs actual `gens[13+k]`), no
  disc/index/sign/clgp asserts beyond prints, no minimalS /
  modelBadPrimes export, DEBUG rows in the log.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=12, branch A, genus 11, n=24, deg 23, threshold t-3 = 9
    g = x^23 + 4*sum(i=0,22,x^i);  fcurve(y) = 1 + 4*sum(i=1,23,y^i)
    P = 30156950740058633
    Sfin = [2, 3, 131, 1093, 1677323, 30156950740058633]  (NV=6)
    targets = [11, 4, 4, 5, 2, 6]   local rows 32, norm rows 7
    amb = 39, M 39x39, |S_K| = 27 (1+5+5+6+3+7), unit dim 12
    norm tests = [[-1,2,5], [-1,3], [2,131], [2,1093],
                  [2,1677323], [3,30156950740058633]]
      (as executed in v1 gp line 696 and t8/t10 template;
       export sheet §2 writes v3 as [2,3] — same square class,
       -1 ≡ 2 mod 3 nonsquare, but generation below pins the
       v1/template form so the iso fallback is bit-identical.
       Legendre rechecked light this session: 2 nonsquare mod
       131/1093/1677323, 3 nonsquare mod P, 2 square mod P —
       hence [3,P] at vP, never [2,P].)
    fastDims = [25, 10, 10, 12, 6, 14];  sigma localDim 25 = 2t+1
    pi2 = x^12/2 at gens[13] (piIdx=13); idealstar exp 47 = 2*23+1,
      bid2.cyc length 24, all even (v1 log: 24 twos)
    gens: [1]=-1, [2..12]=bnf.fu (fu=11), [13]=pi2,
      [14..39]=bnfisprincipal of rest=26 S-primes above
      3/131/1093/1677323/P in idealprimedec order (v1 log
      principal labels 13..38 are the stale 12+k print, §0);
      NO -1-z pin (v1 as executed — N(-1-z)=3 slot above 3 was
      never identified/pinned; do not add a pin in the queue
      run, it would change gens order vs the kerDim=7
      provenance for no contract gain)
    uD0 = 1/sum(i=0,22,x^i); d0 in F2^39 (v1-measured):
      d0 = [1,1,0,0,0,1,0,1,0,0,1,0, 0×27]
      bnfisunit(uD0) = [-1,0,0,0,1,0,1,0,0,1,0,1]~ (len 12)
    fieldDisc = -2859857208793113001143831148670056952575819776
              = -2^22 * 3^23 * 131 * 1093 * 1677323 * P
      (product rechecked light this session); index 2048;
      sign [1,11]
    dec types (e,f), v1-measured, idealprimedec order as logged
    (pipeline §2 order differs at 131/P — logged order wins):
      2:        [[23,1]]
      3:        [[2,1],[3,1],[3,2],[3,2],[3,2]]   (wild, e=3=p)
      131:      [[1,1],[2,1],[1,2],[1,4],[1,14]]
      1093:     [[1,1],[2,1],[1,2],[1,3],[1,7],[1,8]]
      1677323:  [[2,1],[1,5],[1,16]]
      P:        [[1,1],[1,1],[2,1],[1,2],[1,3],[1,7],[1,7]]
    modelBadPrimes = Sfin (every disc prime ramified/in S);
      omittedModelBadPrimes = []
    minimalS = null, REQUIRED: 3 is ramified (v3(disc)=23), not
      an unramified anchor; generator emits null exactly when
      valuation(nf.disc,3)!=0 and verifier requires presence
      iff 3 unramified anchor — a non-null minimalS here is a
      generator/verifier mismatch, STOP. (Contrast t11 size 21;
      same null shape as t9 in cond2 sheet.)
    expectedKerDim = 7 (exported, never asserted in GP);
      slack = 9-7 = 2; kerDimUpper = kerDim + isoUsed = 7 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=11=t-1, rows=7+32=39=amb,
amb = t+1+sum_{odd}(targets+1) = 13+(5+5+6+3+7) = 39. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t12_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 7` from the v1 measurement;
certify flags deliberately absent = mode 0 / GRH (§5).

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 12 39 \
  '[2, 3, 131, 1093, 1677323, 30156950740058633]' \
  '[11, 4, 4, 5, 2, 6]' \
  '[[-1, 2, 5], [-1, 3], [2, 131], [2, 1093], [2, 1677323], [3, 30156950740058633]]' \
  drafts/t12_selmer_fast_v3.gp --schema2 --branch A --expected-ker 7
```

Stale-constant audit on the generated file before queueing CAS
(t10 v3 header rule; expect zero hits outside friction/history
comments, and every hit explained in the launch note):

```
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|3253|346501|58665747109|17594986063|1933|13128136722805800971319222468217|amb=26|amb=28|targets=\[10|targets=\[7|x\^11/2|x\^10/2' \
  drafts/t12_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS' \
  drafts/t12_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 13
sha256sum drafts/t12_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps are unreliable (negative ms from gettime
wrap: `stage D0 ms=-18134`, local v=3/v=131 negative), so no
honest v1 wall exists; largest positive blocks: fast places
17.8s total (gram2 25 b's ≈ 0.2-0.3s each, setup v=P 3.7s),
local v=2 block 107.5s (quad/quadpair/divpoly search to span
11/11), odd places seconds each after spot-checks. Cap 1800s
as pre-registered in export sheet §4 (deg 23/amb 39, wild v=3
rows untemplated): hitting it = silent gate failure, diagnose
from stage heartbeat, do not extend silently. Do not shrink
to t11's 900s on the strength of the broken v1 clock.

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t12_selmer_fast_v3.gp \
  > drafts/pari_20261220_t12_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t12_selmer_fast_v3.gp drafts/t12_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=7 provenance). If the run
slips past 2026-12-20, rename the log date, nothing else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=-2859857208793113001143831148670056952575819776
   index=2048 sign=[1, 11]`; `clgp=[1, [], []] fu_count=11
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget
   9-fake, ambient redesign — pipeline §2; never enlarge S).
2. dec types exactly as §1 (logged order); `|SK|=27`;
   bnfsunit S-classgroup `[1, [], []]`; `rest=26`; every
   principal gen `eexp=[]` (nonzero = h_K≠1 or matching bug —
   STOP).
3. fast places dims `[25,10,10,12,6,14]`, nfhilbert_calls 0 at
   v=2 (gram2NormImage only; nfhilbert at P2 banned),
   spot-checks OK at 3/131/1093/1677323/P — the v=3 spot-check
   is load-bearing (wild ramification, no Branch B template;
   export sheet §3): v=3 spot-check failure or span short
   isolated to v=3 ⇒ diagnose there first, not global
   normalisation. coordGens ranks `[25,10,10,12,6,14]`
   expected (v1-measured).
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted.
5. Norm matrix rank 7 (reported); beta spans `11/11, 4/4, 4/4,
   5/5, 2/2, 6/6` with isotropy asserts passing; `isoUsed=0
   depUsed=0` expected (v1: true rows sufficed everywhere;
   v=2 needed quadpair+divpoly, v=3 quadpair+divpoly —
   classify cap 20000, cubic nonsquare family from the start,
   per export sheet §3). isoUsed>0 ⇒ ker quotable only as
   kerDimUpper bound, ALGEBRAIC-B2a flag, gate becomes
   PASS_threshold_iso_upper.
6. `M rank=32 kerDim=7 threshold=9 slack=2 kerDimUpper=7`;
   `minimalS` null in JSON and no `minimalS size=` log line
   (§1); `modelBadPrimes=[2, 3, 131, 1093, 1677323,
   30156950740058633] omittedModelBadPrimes=[]` (nonempty =
   STOP, 269 rule).
7. Sigma wrt **full kernel basis s=7**: `sigmaFast rankAug=25/25
   ... kerSigmaDim=0 cond1=1 g0ok=1`. This is the first real
   cond1 measurement for t12 (§0); cond1=0 or rankAug<25 is a
   material result, not a rerun trigger — report, do not tweak
   constants to chase it.
8. Final line exactly of the form:
   `RESULT t12_selmer schemaVersion=2 rank=32 kerDim=7
   threshold=9 slack=2 kerDimUpper=7 gate=PASS_threshold
   Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
   sigma_rank=25/25 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1, [], []] json=drafts/t12_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered, pipeline §4): ker=10 MARGINAL
(unit bound t-2=10 sharp, zero-slack exhausted; enlarged-S
audit → rank g-1 Coleman → Stoll → sieve → 4-descent, decide
with data) / ker≥11 STOP-diagnose (contradicts unit bound 10;
v=3 rows prime suspect) — but either contradicts the v1
measurement, so first suspect is port/generator drift: diff
constants vs §1 and rerun C7/t8 calibration if shared code
changed before quoting anything. Span short after true-row+iso
= STOP, name the place; do not widen S or candidate families
ad hoc.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 12 \
  --expect-primes 2,3,131,1093,1677323,30156950740058633 \
  drafts/t12_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t12 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units
  and quadpair/divpoly witness certificates
  exporter-asserted (t10 v3 pattern: 3 warnings), plus the
  sigmaCols=7=kerDim note. Any error, or a warning not in
  that family, = not accepted.
- GRH state on record: full `bnfcertify` EXIT:124 @900s
  (`drafts/pari_20261219_t12_certify.log`, stageless:
  START + clgp/fu only; t9–t12 all expired, cliff past t8);
  clgp trivial / fu=11 / kerDim=7 / cond1 are all
  GRH-conditional. Export must carry `certifyMode=0
  certifyResult=0`, flag `GRH-CONDITIONAL (bnfinit
  uncertified; certify owed)`, fakeDim=selmerDim=rankBound=7
  only under that flag (kerPsiDim=0 via Cl_S[2]=0,
  THEORY-BRIDGE-B2b).
- No certify rerun queued here: t12 |d_K| log10≈45.5 ≈ C13
  size, and C13 failed full+quotient @3600s (grh_slack_next
  §0); blind longer/full or quotient certify is off the table
  (longer caps are a Jason machine-commitment decision, never
  a silent extension). GRH removal route is δ≤slack with
  slack=2 for the rank-bound claim — the tightest slack among
  the clean remaining curves, so t12 is late in that queue
  (grh sheet: t10/t14 before t11 before t9/t12); σ/cond2
  route needs δ=0 or a per-field missing-directions argument
  — slack alone does not close it. If a certify result ever
  lands separately, merge only via regeneration with
  `--certify-result N --certify-log PATH` (result without log
  pointer is refused by the generator; never hand-upgrade the
  JSON/label).
- Claim wording, fixed in advance: "t12 schema-v2 export
  kerDim=7 (threshold 9, slack 2), sigma 25/25, cond1=1 wrt
  full ker s=7, isoUsed=0, verifier PASS — **GRH-conditional**
  (certifyMode=0; full certify EXIT:124 @900s on record);
  export alone closes nothing." Downstream cond2 halving
  (order 4, excl. 2^7-2=126, e=23/T=56 per cond2 sheet) is
  priced from this JSON in its own sheet, not auto-queued
  by export PASS. Coleman p=5 Exact-3 (pipeline §5) likewise
  stays gated on MW span/Stoll, not on this export alone.

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS row 48 quotable-
cond1 list gains t12 s=7 GRH-conditional only), record
script+JSON sha256 and the exact RESULT line, mark v1
log/cond1 superseded by v3, keep everything uncommitted
pending Jason approval. Queue position is order 4
(t10→t9→t11→t12, cond2 sheet §1): this sheet makes that slot
zero-prep, but do not jump t12 ahead of t9/t11 exports on
Coleman-cheapness grounds (export sheet §0: Selmer is the
gate), and do not staff t12 halving on an unaccepted JSON.

## Friction footer

- Slowed by: three sources disagreed in small ways that each
  needed adjudication — norm test at v=3 ([2,3] sheet vs
  [-1,3] as-executed/template), dec order at 131/P (pipeline
  vs logged idealprimedec), principal-gen labels (12+k print
  vs gens[13+k]); plus v1 stage clock wraps negative, so no
  honest wall time exists to price the cap from.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker, disc product and Legendre classes recomputed
  light); 1800s cap is the export sheet's pre-registered
  budget, verifier-warning family is t10-v3-pattern
  expectation, both labelled; cond1 wrt full ker s=7 is
  genuinely unmeasured until this run.
- Rule that would help: every landed RESULT line should
  state sigma kernel-basis dim s and JSON path (or their
  absence) in the same line, so a <d0>-only cond1 and a
  missing export cannot masquerade as a finished curve
  (same rule as t11 queue — t12 is the second curve where it
  would have caught the defect at landing); export sheets
  should pin norm tests/dec order from the as-executed
  script+log, not from the pre-run pipeline, once a v1 exists.
