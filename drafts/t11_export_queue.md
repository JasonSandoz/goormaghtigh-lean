# t=11 export queue — schema-v2 (v3) exporter, exact constants/gates

Date: 2026-12-20. Swarm19 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t10_t11_export.md` §1 (pinned constants),
`drafts/branchA_t11_pipeline.md` (math spec),
`drafts/pari_20261219_t11_selmer_fast1.log` (landed v1 run),
`drafts/t10_selmer_fast_v3.gp` + `drafts/pari_20261220_t10_selmer_v3.log`
(worked schema-v2 example), `drafts/make_exporter.py` header,
`drafts/cond2_rollout_remaining.md` §§1-3 (queue position: t11 is
order 3 / clean fallback after t10→t9; this sheet is the missing
queue spec it flags), `drafts/grh_slack_next.md` (GRH state).

## 0. Why a re-export (v1 landed, not quotable as schema-v2)

Landed v1 (`drafts/t11_selmer_fast.gp`, log above):
`RESULT t11_selmer rank=22 kerDim=4 sigma_rank=23/23 cond1=1
g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- Sigma called as `sigStageFast(gens, 26, 11, dec[1][1], 12,
  matrix(26,1,i,j,d0[i]), d0, [1])` — kernel basis = `<d0>` only,
  **not** the full 4-dim kernel. Its `cond1=1` is therefore not
  the canonical cond1 (ker σ ⊆ <d0> inside ker M, s=4) and must
  be re-earned by the v3 run; do not quote v1 cond1 downstream.
- Stale header (C7 spec/S_fin/expected M), stale prints
  (`norm rank expected 7`, actual rank 5; `x^13/2 not uniformiser`
  error string, actual pi2=x^11/2), no disc/index/sign/clgp
  asserts, no minimal-S cross-check, no modelBadPrimes export.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=11, branch A, genus 10, n=22, deg 21, threshold t-3 = 8
    g = x^21 + 4*sum(i=0,20,x^i);  fcurve(y) = 1 + 4*sum(i=1,21,y^i)
    P29 = 13128136722805800971319222468217
    Sfin = [2, 3, 1933, 13128136722805800971319222468217]   (NV=4)
    targets = [10, 4, 4, 3]        local rows 21, norm rows 5
    amb = 26, M 26x26, |S_K| = 15 (1+5+5+4), unit dim 11
    norm tests = [[-1,2,5], [2,3], [2,1933],
                  [5,13128136722805800971319222468217]]
      (v3: 2 nonsquare; v1933: 2 nonsquare; vP29: 2,3 squares,
       5 nonsquare — branchA_t10_t11_export.md §2, computed there)
    fastDims = [23, 10, 10, 8];  sigma localDim 23 = 2t+1
    pi2 = x^11/2 at gens[12] (piIdx=12); idealstar exp 43 = 2*21+1,
      bid2.cyc length 22, all even (v1 log: 22 twos)
    gens: [1]=-1, [2..11]=bnf.fu (fu=10), [12]=pi2,
      [13..26]=bnfisprincipal of rest=14 S-primes above 3/1933/P29
      in idealprimedec order; NO -1-z pin (v1 as executed; minimal-S
      deletion must be derived from actual gens order — the v3
      generator does this via sprimes[j].p==3, never by stale
      pipeline indices a12..a16)
    uD0 = 1/sum(i=0,20,x^i); d0 in F2^26 (v1-measured):
      d0 = [1,1,1,0,1,0,0,0,0,0,0, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
      bnfisunit(uD0) = [-1,-3,2,-1,0,0,0,0,0,0,1]~ (len 11)
    fieldDisc = 26609386295324692476130814361404399681536
              = 2^20 * 1933 * P29;  index 1024;  sign [1,10]
    dec types (e,f), v1-measured, idealprimedec order:
      2:    [[21,1]]
      3:    [[1,1],[1,5],[1,5],[1,5],[1,5]]
      1933: [[2,1],[1,1],[1,2],[1,4],[1,12]]
      P29:  [[1,1],[2,1],[1,5],[1,13]]   (order as logged)
    modelBadPrimes = [2, 1933, P29]; omittedModelBadPrimes = []
    minimalS (drop 3-anchor): size 21, expected rank 17, kerDim 4
    expectedKerDim = 4 (exported, never asserted in GP);
      slack = 8-4 = 4; kerDimUpper = kerDim + isoUsed = 4 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=10=t-1, rows=5+21=26=amb,
amb = t+1+sum_{odd}(targets+1) = 12+(5+5+4) = 26. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t11_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 4` from the v1 measurement;
certify flags deliberately absent = mode 0 / GRH (§5).

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 11 26 \
  '[2, 3, 1933, 13128136722805800971319222468217]' \
  '[10, 4, 4, 3]' \
  '[[-1, 2, 5], [2, 3], [2, 1933], [5, 13128136722805800971319222468217]]' \
  drafts/t11_selmer_fast_v3.gp --schema2 --branch A --expected-ker 4
```

Stale-constant audit on the generated file before queueing CAS
(t10 v3 header rule; expect zero hits outside friction/history
comments, and every hit explained in the launch note):

```
grep -nE 'c7_|C7|t8_selmer|t10_selmer|3253|346501|58665747109|17594986063|amb=39|amb=28|targets=\[9|targets=\[7|expected 7|x\^13/2|x\^10/2' \
  drafts/t11_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold' \
  drafts/t11_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 12
sha256sum drafts/t11_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 wall was ~75s in the v=2 local stage, everything else
seconds (fast places 7.0s total; odd places ≤1.3s setup each;
gram2 23 b's ≈ 3.6s). Cap 900s as t10 v3: hitting it =
silent gate failure, diagnose from stage heartbeat, do not
extend silently.

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
  gp -q drafts/t11_selmer_fast_v3.gp \
  > drafts/pari_20261220_t11_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t11_selmer_fast_v3.gp drafts/t11_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=4 provenance).

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=26609386295324692476130814361404399681536 index=1024
   sign=[1, 10]`; `clgp=[1, [], []] fu_count=10 tu=[2, -1]`;
   `certifyMode=0: GRH-CONDITIONAL, certify skipped`.
   Any mismatch = STOP (wrong field / clgp nontrivial branch:
   record Cl[2], fake-dim + ker-psi budget 8-fake, ambient
   redesign — branchA_t10_t11_export.md §2; never enlarge S).
2. dec types exactly as §1; `|SK|=15`; bnfsunit S-classgroup
   `[1, [], []]`; `rest=14`; every principal gen `eexp=[]`
   (nonzero = h_K≠1 or matching bug — STOP).
3. fast places dims `[23,10,10,8]`, nfhilbert_calls 0 at v=2
   (gram2NormImage only; nfhilbert at P2 banned), spot-checks
   OK at 3/1933/P29; coordGens ranks `[22,10,10,8]` expected.
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted.
5. Norm matrix rank 5 (reported); beta spans `10/10, 4/4, 4/4,
   3/3` with isotropy asserts passing; `isoUsed=0 depUsed=0`
   expected (v1: true rows sufficed everywhere; v=2 needed
   quadpair+divpoly families — classify cap 20000, cubic
   nonsquare family from the start, per export sheet §3).
   isoUsed>0 ⇒ ker quotable only as kerDimUpper bound,
   ALGEBRAIC-B2a flag, gate becomes PASS_threshold_iso_upper.
6. `M rank=22 kerDim=4 threshold=8 slack=4 kerDimUpper=4`;
   `minimalS size=21 rank=17 kerDim=4`;
   `modelBadPrimes=[2, 1933, 13128136722805800971319222468217]
   omittedModelBadPrimes=[]` (nonempty = STOP, 269 rule).
7. Sigma wrt **full kernel basis s=4**: `sigmaFast rankAug=23/23
   ... kerSigmaDim=0 cond1=1 g0ok=1`. This is the first real
   cond1 measurement for t11 (§0); cond1=0 or rankAug<23 is a
   material result, not a rerun trigger — report, do not tweak
   constants to chase it.
8. Final line exactly of the form:
   `RESULT t11_selmer schemaVersion=2 rank=22 kerDim=4
   threshold=8 slack=4 kerDimUpper=4 gate=PASS_threshold
   Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
   sigma_rank=23/23 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1, [], []] json=drafts/t11_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered): ker=9 MARGINAL / ker≥10
STOP-diagnose (contradicts unit bound 9) per pipeline §5 —
but either contradicts the v1 measurement, so first suspect
is port/generator drift: diff constants vs §1 and rerun
C7/t8 calibration if shared code changed before quoting
anything. Span short after true-row+iso = STOP, name the
place; do not widen S or candidate families ad hoc.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 11 \
  --expect-primes 2,3,1933,13128136722805800971319222468217 \
  drafts/t11_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t11 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units
  and quadpair/divpoly witness certificates
  exporter-asserted (t10 v3 pattern: 3 warnings). Any error,
  or a warning not in that family, = not accepted.
- GRH state on record: full `bnfcertify` EXIT:124 @900s
  (`drafts/pari_20261219_t11_certify.log`, stageless:
  START + clgp/fu only); clgp trivial / fu=10 / kerDim=4 /
  cond1 are all GRH-conditional. Export must carry
  `certifyMode=0 certifyResult=0`, flag
  `GRH-CONDITIONAL (bnfinit uncertified; certify owed)`,
  fakeDim=selmerDim=rankBound=4 only under that flag
  (kerPsiDim=0 via Cl_S[2]=0, THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind longer/full or quotient
  certify is off the table (grh_slack_next.md §§0-1: cliff
  mapped, t9 diag first, longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with slack=4 for the
  rank-bound claim; σ/cond2 route needs δ=0 or a per-field
  missing-directions argument — slack alone does not close
  it. If a certify result ever lands separately, merge only
  via regeneration with `--certify-result N --certify-log
  PATH` (result without log pointer is refused by the
  generator; never hand-upgrade the JSON/label).
- Claim wording, fixed in advance: "t11 schema-v2 export
  kerDim=4 (threshold 8, slack 4), sigma 23/23, cond1=1 wrt
  full ker s=4, isoUsed=0, verifier PASS — **GRH-conditional**
  (certifyMode=0; full certify EXIT:124 @900s on record);
  export alone closes nothing." Downstream cond2 halving
  (order 3, excl. 2^4-2=14, e=21/T=52 per cond2 sheet) is
  priced from this JSON in its own sheet, not auto-queued
  by export PASS.

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material), record script+JSON sha256 and
the exact RESULT line, mark v1 log/cond1 superseded by v3,
keep everything uncommitted pending Jason approval. If t9's
export shape fails first, t11 is the pre-registered clean
fallback (cond2 sheet §3) — this sheet makes that fallback
zero-prep; do not staff t11 halving on an unaccepted JSON.

## Friction footer

- Slowed by: v1 t11 run looked complete (RESULT PASS-shaped)
  until the sigma call site showed kernel basis = <d0> only
  and no JSON existed — acceptance had to be rebuilt from
  the t10 v3 contract rather than the t11 pipeline, whose
  launch mechanics (general exporter, SELMER_THRESHOLD
  two-phase) are stale.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker); 900s cap and verifier-warning family are
  t10-v3-pattern budgets/expectations, labelled as such;
  cond1 wrt full ker is genuinely unmeasured until this run.
- Rule that would help: every landed RESULT line should
  state sigma kernel-basis dim s and JSON path (or their
  absence) in the same line, so a <d0>-only cond1 and a
  missing export cannot masquerade as a finished curve;
  queue sheets for remaining curves should be written when
  their constants are pinned, not when they reach order 3.
