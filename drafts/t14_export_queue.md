# t=14 export queue — schema-v2 (v3) exporter, exact constants/gates

Date: 2026-12-20. Swarm22 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t14_pipeline.md` (math spec),
`drafts/branchA_t12_t14_export.md` §§1–2 (pinned constants/norm
tests), `drafts/pari_20261219_t14_selmer_fast1.log` (landed v1
run), `drafts/t14_selmer_fast.gp` (v1 script as executed),
`drafts/t12_export_queue.md` (queue-sheet template),
`drafts/make_exporter.py` header,
`drafts/cond2_rollout_remaining.md` §§0–2 (queue position: t14
is order 5, after t10→t9→t11→t12),
`drafts/grh_slack_next.md` + `drafts/grh_delta_rest.md` §2 (GRH
state). At writing, `drafts/t14_selmer_fast_v3.{gp,json}`, any
`pari_20261220_t14*` log, and any t14 certify log are absent —
this sheet is the missing queue spec, zero-prep when its slot
comes.

## 0. Why a re-export (v1 landed, not quotable as schema-v2)

Landed v1 (`drafts/t14_selmer_fast.gp`, log above):
`RESULT t14_selmer rank=41 kerDim=6 sigma_rank=29/29 cond1=1
g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- Sigma called as `sigStageFast(gens, 47, 14, dec[1][1], 15,
  matrix(47,1,i,j,d0[i]), d0, [1])` (gp line 1047) — kernel
  basis = `<d0>` only, **not** the full 6-dim kernel. Its
  `cond1=1` is therefore not the canonical cond1 (ker σ ⊆ <d0>
  inside ker M, s=6) and must be re-earned by the v3 run; do
  not quote v1 cond1 downstream. (OBLIGATIONS.md row 48
  quotable full-basis cond1 list does not include t14; t9 v3
  shows this re-measurement can genuinely fail, cond1=0.)
- No `-1-z` pin: pipeline §3 / export sheet §2 planned
  `pi_{3,1}=-1-z` at gens[16], rest=31; as executed there is
  no pin, `rest=32` (all odd dec primes), gens[16..47] =
  bnfisprincipal in idealprimedec order (log principal labels
  15..46 are the stale `14+k` print vs actual `gens[15+k]`).
  Do not add the pin in the queue run — it would change gens
  order vs the kerDim=6 provenance for no contract gain, and
  the generator template has no pin slot.
- Stale header (C7 spec/S_fin/expected M 18x18), stale prints
  (`norm matrix 5x18`, `ambient basis a0..a17`,
  `norm rank expected 7` vs measured rank 8, `x^13/2 not
  uniformiser` vs actual x^14/2), no disc/index/sign/clgp
  asserts beyond prints, no minimalS / modelBadPrimes export,
  DEBUG rows in the log.
- Gate-0 subfield check (pipeline §1, deg 27 composite) was
  never run before v1 and is still owed — but it gates
  quotient/Coleman/certify spend, not this re-export, whose
  kerDim=6 is already measured. Queue it as its own light
  serial job (`nfsubfields`/`polgalois(g28)`); do not fold it
  into the exporter run.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=14, branch A, genus 13, n=28, deg 27, threshold t-3 = 11
    g = x^27 + 4*sum(i=0,26,x^i);  fcurve(y) = 1 + 4*sum(i=1,27,y^i)
    Sfin = [2, 3, 487, 48779677, 172948729,
            125247914016097, 1659235422904441]   (NV=7)
    targets = [13, 5, 3, 4, 5, 2, 7]   local rows 39, norm rows 8
    amb = 47, M 47x47, |S_K| = 33 (1+6+4+5+6+3+8), unit dim 14
    norm tests = [[-1,2,5], [-1,3], [3,487], [2,48779677],
                  [11,172948729], [5,125247914016097],
                  [11,1659235422904441]]
      (as executed in v1 gp line 696; export sheet §2 writes
       v3 as [2,3] — same square class, -1 ≡ 2 mod 3 nonsquare,
       but generation below pins the v1/template form so the
       iso fallback is bit-identical. Legendre rechecked light
       this session: 2,3,2,11,5,11 nonsquare mod
       3,487,48779677,172948729,125247914016097,
       1659235422904441 resp.)
    fastDims = [29, 12, 8, 10, 12, 6, 16];  sigma localDim 29 = 2t+1
    pi2 = x^14/2 at gens[15] (piIdx=15); idealstar exp 55 = 2*27+1,
      bid2.cyc length 28, all even (v1 log: 28 twos)
    gens: [1]=-1, [2..14]=bnf.fu (fu=13), [15]=pi2,
      [16..47]=bnfisprincipal of rest=32 S-primes above
      3/487/48779677/172948729/125247914016097/1659235422904441
      in idealprimedec order (v1 log principal labels 15..46
      are the stale 14+k print, §0); NO -1-z pin (§0)
    uD0 = 1/sum(i=0,26,x^i); d0 in F2^47 (v1-measured):
      d0 = [0,0,0,1,1, 0×42]
      bnfisunit(uD0) = [-2,0,3,1,0,0,0,0,0,0,0,0,0,0]~ (len 14)
    fieldDisc = -57298553166803016815253723774659174284994319231943180288
              = -2^26 * 487 * 48779677 * 172948729
                * 125247914016097 * 1659235422904441
      (product rechecked light this session); index 8192;
      sign [1,13]; 3 unramified (3 ∤ disc)
    dec types (e,f), v1-measured, idealprimedec order as logged
    (pipeline §2 order differs at 487/1659235422904441 —
    logged order wins):
      2:                [[27,1]]
      3:                [[1,1],[1,2],[1,6],[1,6],[1,6],[1,6]]
      487:              [[1,1],[2,1],[1,2],[1,22]]
      48779677:         [[2,1],[1,1],[1,3],[1,9],[1,12]]
      172948729:        [[2,1],[1,1],[1,1],[1,4],[1,4],[1,15]]
      125247914016097:  [[2,1],[1,2],[1,23]]
      1659235422904441: [[1,1],[2,1],[1,1],[1,2],[1,3],[1,5],
                         [1,6],[1,7]]
    modelBadPrimes = [2, 487, 48779677, 172948729,
                      125247914016097, 1659235422904441]
      (disc primes; 3 is in S as anchor only, not model-bad);
      omittedModelBadPrimes = []
    minimalS = {size 41, rank 35, kerDim 6} expected: 3 is an
      unramified anchor, generator drops the 6 above-3 columns
      (gens[16..21]) + v=3 norm row + 5 v=3 local rows;
      verifier requires minimalS.kerDim = kerDim. A null
      minimalS here is a generator/verifier mismatch, STOP.
      (Contrast t12 null; same non-null shape as t11 size 21.)
    expectedKerDim = 6 (exported, never asserted in GP);
      slack = 11-6 = 5; kerDimUpper = kerDim + isoUsed = 6 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=13=t-1, rows=8+39=47=amb,
amb = t+1+sum_{odd}(targets+1) = 15+(6+4+5+6+3+8) = 47. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t14_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 6` from the v1 measurement;
certify flags deliberately absent = mode 0 / GRH (§5).

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 14 47 \
  '[2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]' \
  '[13, 5, 3, 4, 5, 2, 7]' \
  '[[-1, 2, 5], [-1, 3], [3, 487], [2, 48779677], [11, 172948729], [5, 125247914016097], [11, 1659235422904441]]' \
  drafts/t14_selmer_fast_v3.gp --schema2 --branch A --expected-ker 6
```

Stale-constant audit on the generated file before queueing CAS
(t10 v3 header rule; expect zero hits outside friction/history
comments, and every hit explained in the launch note):

```
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|t12_selmer|3253|346501|58665747109|17594986063|1933|13128136722805800971319222468217|30156950740058633|amb=26|amb=28|amb=39|targets=\[10|targets=\[7|targets=\[11|x\^11/2|x\^10/2|x\^12/2' \
  drafts/t14_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS' \
  drafts/t14_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 15
sha256sum drafts/t14_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps are unreliable (negative ms from gettime
wrap: `stage D0 ms=-40912`, local v=3/v=487 negative), so no
honest v1 wall exists; largest positive blocks: field 9.4s,
fast places 39.6s total (gram2 29 b's ≈ 0.44–0.78s each, setup
v=1659235422904441 8.2s), local v=2 block 184.6s (quad/quadpair/
divpoly search to span 13/13), odd places seconds each after
spot-checks. Cap 1800s as pre-registered in export sheet §4
(deg 27/amb 47): hitting it = silent gate failure, diagnose
from stage heartbeat, do not extend silently.

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t14_selmer_fast_v3.gp \
  > drafts/pari_20261220_t14_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t14_selmer_fast_v3.gp drafts/t14_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=6 provenance). If the run
slips past 2026-12-20, rename the log date, nothing else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=-57298553166803016815253723774659174284994319231943180288
   index=8192 sign=[1, 13]`; `clgp=[1, [], []] fu_count=13
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget
   11-fake, ambient redesign — pipeline §2; never enlarge S).
2. dec types exactly as §1 (logged order); `|SK|=33`;
   bnfsunit S-classgroup `[1, [], []]`; `rest=32`; every
   principal gen `eexp=[]` (nonzero = h_K≠1 or matching bug —
   STOP).
3. fast places dims `[29,12,8,10,12,6,16]`, nfhilbert_calls 0
   at v=2 (gram2NormImage only; nfhilbert at P2 banned),
   spot-checks OK at 3/487/48779677/172948729/125247914016097/
   1659235422904441. coordGens ranks `[29,12,8,10,12,6,16]`
   expected (v1-measured).
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted.
5. Norm matrix rank 8 (reported; v1 stale print said
   "expected 7"); beta spans `13/13, 5/5, 3/3, 4/4, 5/5, 2/2,
   7/7` with isotropy asserts passing; `isoUsed=0 depUsed=0`
   expected (v1: true rows sufficed everywhere; v=2 needed
   quadpair+divpoly, v=3 quadpair+divpoly — classify cap
   20000, cubic nonsquare family from the start, per export
   sheet §3). isoUsed>0 ⇒ ker quotable only as kerDimUpper
   bound, ALGEBRAIC-B2a flag, gate becomes
   PASS_threshold_iso_upper.
6. `M rank=41 kerDim=6 threshold=11 slack=5 kerDimUpper=6`;
   `minimalS size=41 rank=35 kerDim=6` (§1);
   `modelBadPrimes=[2, 487, 48779677, 172948729,
   125247914016097, 1659235422904441] omittedModelBadPrimes=[]`
   (nonempty = STOP, 269 rule).
7. Sigma wrt **full kernel basis s=6**: `sigmaFast rankAug=29/29
   ... kerSigmaDim=0 cond1=1 g0ok=1`. This is the first real
   cond1 measurement for t14 (§0); cond1=0 or rankAug<29 is a
   material result, not a rerun trigger — report, do not tweak
   constants to chase it (t9 precedent: cond1 genuinely failed).
8. Final line exactly of the form:
   `RESULT t14_selmer schemaVersion=2 rank=41 kerDim=6
   threshold=11 slack=5 kerDimUpper=6 gate=PASS_threshold
   Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
   sigma_rank=29/29 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1, [], []] json=drafts/t14_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered, pipeline §4): ker=12 MARGINAL
(unit bound t-2=12 sharp; enlarged-S audit → rank g-1 Coleman
→ Stoll → sieve → 4-descent, decide with data) / ker≥13
STOP-diagnose (contradicts unit bound 12) — but either
contradicts the v1 measurement, so first suspect is
port/generator drift: diff constants vs §1 and rerun C7/t8
calibration if shared code changed before quoting anything.
Span short after true-row+iso = STOP, name the place; do not
widen S or candidate families ad hoc.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 14 \
  --expect-primes 2,3,487,48779677,172948729,125247914016097,1659235422904441 \
  drafts/t14_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t14 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units
  and quadpair/divpoly witness certificates
  exporter-asserted (t10 v3 pattern: 3 warnings), plus the
  sigmaCols=6=kerDim note. Any error, or a warning not in
  that family, = not accepted.
- GRH state on record: certify **unattempted** at t14 (no
  certify log exists; grh_delta_rest §2) — not an expiry like
  t9–t12, but no attempt is queued either: log10|d_K|≈55.8,
  well past the mapped cliff (success ≤25.9 t8, expiry ≥30.7
  t9 @900s) and larger than C13 (45.7), which failed full +
  quotient @3600s. clgp trivial / fu=13 / kerDim=6 / cond1
  are all GRH-conditional. Export must carry `certifyMode=0
  certifyResult=0`, flag `GRH-CONDITIONAL (bnfinit
  uncertified; certify owed)`, fakeDim=selmerDim=rankBound=6
  only under that flag (kerPsiDim=0 via Cl_S[2]=0,
  THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind full or quotient
  certify is off the table (grh_slack_next §2: no t14–t18/C19
  quotient attempts; longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with slack=5 for the
  rank-bound claim (grh_delta_rest order t15 > t14 — smallest
  field in the set, so cheapest place to run a new δ method;
  GS scenario d≤9 vs slack 5 closes nothing); σ/cond2 route
  needs δ=0 or a per-field missing-directions argument —
  slack alone does not close it. If a certify result ever
  lands separately, merge only via regeneration with
  `--certify-result N --certify-log PATH` (result without log
  pointer is refused by the generator; never hand-upgrade the
  JSON/label).
- Claim wording, fixed in advance: "t14 schema-v2 export
  kerDim=6 (threshold 11, slack 5), sigma 29/29, cond1=1 wrt
  full ker s=6, isoUsed=0, verifier PASS — **GRH-conditional**
  (certifyMode=0; certify unattempted, past cliff);
  export alone closes nothing." Downstream cond2 halving
  (order 5, excl. 2^6-2=62, e=27/T=64 per cond2 sheet) is
  priced from this JSON in its own sheet, not auto-queued
  by export PASS. Coleman p=3 two-disk 3∤a0 gate (pipeline
  §5) likewise stays gated on MW span/Stoll + gate-0
  subfields, not on this export alone.

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS row 48 quotable-
cond1 list gains t14 s=6 GRH-conditional only, or records a
cond1 failure t9-style), record script+JSON sha256 and the
exact RESULT line, mark v1 log/cond1 superseded by v3, keep
everything uncommitted pending Jason approval. Queue position
is order 5 (t10→t9→t11→t12→t14, cond2 sheet §2): this sheet
makes that slot zero-prep, but do not jump t14 ahead of the
t12 export, and do not staff t14 halving on an unaccepted
JSON. Gate-0 subfield check (§0) remains separately owed.

## Friction footer

- Slowed by: three sources disagreed in small ways that each
  needed adjudication — norm test at v=3 ([2,3] sheet vs
  [-1,3] as-executed/template), dec order at
  487/1659235422904441 (pipeline vs logged idealprimedec),
  `-1-z` pin + rest count (31 planned vs 32 as executed, with
  principal-gen labels off by one); plus v1 stage clock wraps
  negative, so no honest wall time exists to price the cap
  from; gate-0 subfield check silently never ran before v1.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker, disc product and Legendre classes recomputed
  light, minimalS 41/35/6 derived from generator drop logic);
  1800s cap is the export sheet's pre-registered budget,
  verifier-warning family is t10-v3-pattern expectation, both
  labelled; cond1 wrt full ker s=6 is genuinely unmeasured
  until this run.
- Rule that would help: every landed RESULT line should
  state sigma kernel-basis dim s and JSON path (or their
  absence) in the same line, so a <d0>-only cond1 and a
  missing export cannot masquerade as a finished curve
  (same rule as t11/t12 queues — t14 is the third curve where
  it would have caught the defect at landing); export sheets
  should pin norm tests/dec order/gens pins from the
  as-executed script+log, not from the pre-run pipeline, once
  a v1 exists; a pre-registered gate-0 check needs a named
  owner/log or it evaporates when the main run jumps it.
