# t=18 export queue — schema-v2 (v3) exporter, exact constants, s=11 cond1 hazard

Date: 2026-12-20. Swarm25 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t18_pipeline.md` (math spec),
`drafts/branchA_t17_t18_export.md` §1 (pinned constants/norm
tests, symbolic in c3 — now resolved, §1 below),
`drafts/branchA_t18_t19_field_data.md` (field data),
`drafts/pari_20261219_t18_selmer_fast1.log` (landed v1 run),
`drafts/t18_selmer_fast.gp` (v1 script as executed),
`drafts/t17_export_queue.md` (queue-sheet template),
`drafts/make_exporter.py` header,
`drafts/cond1_hazard_screen.md` (s=11 hazard, §0),
`drafts/cond2_rollout_remaining.md` §§0–2 (queue position: t18
is order 9/last, after t10→t9→t11→t12→t14→t15*→t16*→t17*),
`drafts/grh_delta_rest.md` + `drafts/grh_slack_next.md` (GRH
state). At writing, `drafts/t18_selmer_fast_v3.{gp,json}`, any
`pari_20261220_t18*` log, and any t18 certify log are absent —
this sheet is the missing queue spec, zero-prep when its slot
comes. **This export is the first real cond1 measurement at
t18; the v1 `cond1=1` is void (§0).**

## 0. Why a re-export, and the s=11 hazard

Landed v1 (`drafts/t18_selmer_fast.gp`, log above):
`RESULT t18_selmer rank=37 kerDim=11 sigma_rank=37/37 cond1=1
g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- **s=11 hazard (the headline).** Sigma called as
  `sigStageFast(gens, 48, 18, dec[1][1], 19,
  matrix(48,1,i,j,d0[i]), d0, [1])` (gp line 1047) — kernel
  basis = `<d0>` only, **not** the full 11-dim kernel. Its
  `cond1=1` asserts exactly σ(d0)≠0 and is not the canonical
  cond1 (ker σ ⊆ <d0> inside ker M, s=11); the other 10 kernel
  directions have never been paired against anything. Do not
  quote v1 cond1 downstream. t18 is rank 1 in
  `cond1_hazard_screen.md` §2: s=11 is the largest unmeasured
  kernel in the family, lowest localDim/s ratio (37/11 = 3.4),
  slack only 4. Since that screen, the t12 canary it recommended
  has landed and passed at full s=7 (v3 RESULT cond1=1,
  `drafts/pari_20261220_t12_selmer_v3.log`), and t11 passed at
  s=4 — so the largest measured pass is now s=7, still well
  short of 11, and the one observed failure remains t9 at s=4
  (clgp order 2; t18 clgp is trivial but GRH-conditional, so
  the t9 predictor is absent only under GRH). No failure is
  predicted; exposure is the point. This re-measurement can
  genuinely fail (t9 precedent: identical M/ker/d0, s=1
  cond1=1 → s=4 cond1=0) — §4 gate 7 pre-registers that
  outcome as material, not a rerun trigger. Do not staff
  halving/cond2 (2046 exclusions at s=11, last on every axis),
  generator search, or Coleman spend downstream of t18 until
  this export's RESULT carries cond1 at s=11.
- **Norm-test audit — resolved light this session, one real
  defect found, harmless in v1, must not be pinned.** As
  executed (gp line 696) the iso-fallback norm tests were
  `[[-1,2,5],[-1,3],[2,179],[2,891571],
  [2,246392311046971547],[2,12692574480911494768673177]]`.
  The last set is **wrong**: 2 is a square mod
  12692574480911494768673177 (Legendre rechecked light:
  (2/p)=(-1/p)=+1, (3/p)=-1), so `{2,p}` spans only `<p>` in
  Q_v^*/sq, not the whole group — exactly the hand-copy error
  the export sheet §2 plan warned against (it prescribed
  `{3,p}`). The v=3 set as executed `{-1,3}` differs from the
  plan's `{2,3}` but is fine: (-1/3)=-1, so it spans. All
  other odd sets check out: 2 is nonsquare mod 3, 179, 891571,
  246392311046971547. **Impact on v1: none.** Norm tests are
  consumed only by iso completion, and v1 reached every target
  on true rows (isoUsed=0, depUsed=0), so the defective set
  was never evaluated and kerDim=11 is not inflated by it —
  the hazard screen's inflated-kernel worry for t18 is
  retired by this audit. But generation must pin the
  **corrected** set (§1/§2), not the as-executed one: if the
  v3 run ever needs iso at the last place, the defective set
  would silently under-constrain the iso rows (constraint
  rank 1/2) in the direction that voids cond2. Any v3 iso
  place must show its constraint-rank assert passing (3/3 at
  v=2, 2/2 at odd v) before ker is quoted even as
  kerDimUpper.
- No iso/dep contamination to retire: true rows reached
  `17/17, 2/2, 5/5, 9/9, 3/3, 5/5` (v=2 via beta 3 +
  quadpair 4 + quad d=5 accepted 4 + quad d=-1 accepted 1 +
  divpoly m3 accepted 8 + divpoly m4 accepted 1), isoUsed=0.
  Unlike t16/t17 there is no star gate; kerDimUpper = kerDim.
  If v3 unexpectedly needs iso rows, that is drift vs v1 —
  §4 gate 5 routes it, and the corrected norm tests above are
  what make the fallback sound.
- c3 resolved by v1 (was symbolic in the export sheet):
  3 splits as 3 primes, types `[[8,1],[9,1],[9,2]]` (wild,
  e=8/9/9), so amb=48, targets `[17,2,5,9,3,5]`, rest=29.
  No `-1-z` pin as executed (export sheet left it unpinned
  until c3 landed); gens[20..48] = bnfisprincipal in
  idealprimedec order (log principal labels 19..47 are the
  stale `18+k` print vs actual `gens[19+k]`). Do not add a
  pin in the queue run — it would change gens order vs the
  kerDim=11 provenance for no contract gain, and the
  generator template has no pin slot.
- Stale header/prints (`norm matrix 5x18`, `ambient basis
  a0..a17`, `M 18x18` comment, `x^13/2 not uniformiser` vs
  actual x^18/2), no disc/index/sign/clgp asserts beyond
  prints, no minimalS / modelBadPrimes export, DEBUG rows in
  the log.
- Gate-0 subfield check (deg 35 = 5×7 composite, genuinely
  open per export sheet §3) was never run before v1 and is
  still owed — but it gates quotient/Coleman/certify spend,
  not this re-export, whose kerDim=11 is already measured.
  Queue it as its own light serial job (`nfsubfields` on
  `nfinit(g36)`; never `polgalois` at deg 35); do not fold
  it into the exporter run.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10–t12 v3 are the proof), and its
header forbids hand-patching generated files. The norm-test
correction enters through the generator's normtest argument
(§2), which is the sanctioned route.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=18, branch A, genus 17, n=36, deg 35, threshold t-3 = 15
    g = x^35 + 4*sum(i=0,34,x^i);  fcurve(y) = 1 + 4*sum(i=1,35,y^i)
    Sfin = [2, 3, 179, 891571, 246392311046971547,
            12692574480911494768673177]   (NV=6)
    targets = [17, 2, 5, 9, 3, 5]   local rows 41, norm rows 7
    amb = 48, M 48x48, |S_K| = 30 (1+3+6+10+4+6), unit dim 18
    norm tests (CORRECTED, §0 — last set differs from v1
    as-executed; Legendre rechecked light this session):
      [[-1, 2, 5], [-1, 3], [2, 179], [2, 891571],
       [2, 246392311046971547], [3, 12692574480911494768673177]]
      (v=2 set spans Q_2^*/sq; each odd set = {nonsquare unit,
       p}: -1 nonsquare mod 3, 2 nonsquare mod 179/891571/
       246392311046971547, 3 nonsquare mod
       12692574480911494768673177 where 2 and -1 are squares)
    fastDims = [37, 6, 12, 20, 8, 12];  sigma localDim 37 = 2t+1
    pi2 = x^18/2 at gens[19] (piIdx=19); idealstar exp 71 = 2*35+1,
      bid2.cyc length 36, all even (v1 log: 36 twos)
    gens: [1]=-1, [2..18]=bnf.fu (fu=17), [19]=pi2,
      [20..48]=bnfisprincipal of rest=29 S-primes above
      3/179/891571/246392311046971547/12692574480911494768673177
      in idealprimedec order (v1 log principal labels 19..47
      are the stale 18+k print, §0); NO -1-z pin (§0)
    uD0 = 1/sum(i=0,34,x^i); d0 in F2^48 (v1-measured):
      d0 = [1,1,1,1,1,1,0,0,0,1, 0×38]
      bnfisunit(uD0) = [-1,-5,3,1,1,0,0,0,1,0,0,0,0,0,0,0,0,1]~
        (len 18)
    fieldDisc = -142997468586341842155743820156932888813287064522772721790703872598067711574016
              = -2^34 * 3^34 * 179 * 891571
                * 246392311046971547
                * 12692574480911494768673177
      (factorisation rechecked light this session; negative,
      sign [1,17]); index 131072 = 2^17; 3 ramifies wildly
      (3^34 in disc — no anchor, minimalS null below)
    dec types (e,f), v1-measured, idealprimedec order as logged:
      2:        [[35,1]]
      3:        [[8,1],[9,1],[9,2]]
      179:      [[1,1],[2,1],[1,1],[1,1],[1,10],[1,20]]
      891571:   [[2,1],[1,1],[1,1],[1,1],[1,1],[1,2],[1,2],
                 [1,3],[1,4],[1,18]]
      246...547: [[2,1],[1,1],[1,16],[1,16]]
      126...177: [[1,1],[1,1],[1,1],[2,1],[1,12],[1,18]]
    modelBadPrimes = [2, 3, 179, 891571, 246392311046971547,
                      12692574480911494768673177]
      (disc primes = Sfin exactly; no anchor prime in S);
      omittedModelBadPrimes = []
    minimalS = null expected: 3 is ramified (valuation of
      disc at 3 is 34 ≠ 0), so the generator's 3-anchor drop
      does not fire (same null shape as t9/t12; contrast
      t11/t14/t16/t17 non-null). A non-null minimalS here is
      a generator/verifier mismatch, STOP.
    expectedKerDim = 11 (exported, never asserted in GP);
      slack = 15-11 = 4; kerDimUpper = kerDim + isoUsed = 11
      expected (isoUsed=0, no star)

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=17=t-1, rows=7+41=48=amb,
amb = t+1+sum_{odd}(targets+1) = 19+(3+6+10+4+6) = 48. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t18_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 11` from the v1
measurement; certify flags deliberately absent = mode 0 / GRH
(§5). Norm tests are the **corrected** sets (§0/§1) — the last
set `[3, 12692574480911494768673177]`, not v1's `[2, ...]`.

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 18 48 \
  '[2, 3, 179, 891571, 246392311046971547, 12692574480911494768673177]' \
  '[17, 2, 5, 9, 3, 5]' \
  '[[-1, 2, 5], [-1, 3], [2, 179], [2, 891571], [2, 246392311046971547], [3, 12692574480911494768673177]]' \
  drafts/t18_selmer_fast_v3.gp --schema2 --branch A --expected-ker 11
```

Norm-audit recheck + stale-constant audit on the generated
file before queueing CAS (t10 v3 header rule; expect zero hits
outside friction/history comments, and every hit explained in
the launch note):

```
python3 -c "
for a,p in [(-1,3),(2,179),(2,891571),(2,246392311046971547),
            (3,12692574480911494768673177)]:
    assert pow(a,(p-1)//2,p)==p-1, (a,p)
assert pow(2,(12692574480911494768673177-1)//2,
           12692574480911494768673177)==1  # v1 defect, §0
print('norm-audit Legendre OK: corrected sets span, v1 last set did not')"
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|t12_selmer|t14_selmer|t15_selmer|t16_selmer|t17_selmer|3253|346501|58665747109|3405562174779838581949267|35742965420537345919218091786679028107|amb=26|amb=28|amb=31|amb=39|amb=47|targets=\[10|targets=\[7|targets=\[11|targets=\[13|targets=\[14|targets=\[16|x\^11/2|x\^13/2|x\^14/2|x\^16/2|x\^17/2|\[2,12692574480911494768673177\]' \
  drafts/t18_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS|kerDimUpper' \
  drafts/t18_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 19,
                                # normTest exactly as §1 (corrected last set, §0)
sha256sum drafts/t18_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps wrap negative (gettime), so no honest v1
wall exists; largest positive blocks: field+bnfinit 135.8s,
fast places 702.7s total (gram2 37 b's ≈ 1.5–2.8s each; setup
v=126...177 403.1s — the single most expensive odd place in
the queue — v=246...547 141.7s, v=891571 116.3s), local v=2
block 288.7s (quad/quadpair/divpoly search to true span
17/17), odd places seconds each after spot-checks. Positive
blocks sum ≈ 1.13×10^3s. Cap 1800s as pre-registered in
export sheet §§2/4 (deg 35/amb 48, log10|d_K|≈77.2): hitting
it = silent gate failure, diagnose from stage heartbeat, do
not extend silently (longer caps are a Jason
machine-commitment decision). Queue position is order 9/last
(cond2 sheet §2) on cost grounds, but the hazard screen §4
argues the opposite for cond1 information: if the main agent
pulls any late export forward, this is the one — do not let
cond2/Coleman spend accumulate on the assumption s=11 passes
while its cond1 stays unmeasured.

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t18_selmer_fast_v3.gp \
  > drafts/pari_20261220_t18_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t18_selmer_fast_v3.gp drafts/t18_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=11 / isoUsed=0 provenance).
If the run slips past 2026-12-20, rename the log date, nothing
else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=-142997468586341842155743820156932888813287064522772721790703872598067711574016
   index=131072 sign=[1, 17]`; `clgp=[1, [], []] fu_count=17
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget
   15-fake, ambient redesign — pipeline §2; never enlarge S.
   A nontrivial clgp 2-part also arms the t9 cond1 predictor,
   §0 — report before quoting cond1 either way).
2. dec types exactly as §1 (logged order); `|SK|=30`;
   bnfsunit S-classgroup `[1, [], []]`; `rest=29`; every
   principal gen `eexp=[]` (nonzero = h_K≠1 or matching bug —
   STOP).
3. fast places dims `[37,6,12,20,8,12]`, nfhilbert_calls 0 at
   v=2 (gram2NormImage only; nfhilbert at P2 banned),
   spot-checks OK at 3/179/891571/246...547/126...177.
   coordGens ranks `[37,6,12,20,8,12]` expected (v1-measured,
   full at every place — no ambientCandRank deficit as at
   t11/t17).
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted. (d0 in ker
   M_true is automatic; no separate check owed.)
5. Norm matrix rank 7 (reported); beta/true-row spans
   `17/17, 2/2, 5/5, 9/9, 3/3, 5/5` with isotropy asserts
   passing; **`isoUsed=0 depUsed=0` expected** (v1 reached
   every target on true rows). Deviations route as:
   isoUsed>0 = drift vs v1, report loudly, kerDimUpper =
   11+isoUsed replaces bare kerDim in every quote, and each
   iso place must show the corrected norm test set (§1) with
   constraint rank 3/3 (v=2) / 2/2 (odd) — constraint rank
   short, or the defective `[2, 126...177]` set appearing in
   the log, = STOP-diagnose before quoting anything
   (generation drift vs §2 first suspect); depUsed>0 =
   report, kerDimUpper arithmetic must be rechecked against
   rank with iso rows deleted, not kerDim+isoUsed by formula
   alone.
6. `M rank=37 kerDim=11 threshold=15 slack=4 kerDimUpper=11`;
   gate `PASS_threshold`; `minimalS` null (§1);
   `modelBadPrimes=[2, 3, 179, 891571, 246392311046971547,
   12692574480911494768673177] omittedModelBadPrimes=[]`
   (nonempty = STOP, 269 rule).
7. Sigma wrt **full kernel basis s=11**: `sigmaFast
   rankAug=37/37 ... kerSigmaDim=0 cond1=1 g0ok=1`, sigma
   matrix 37×11 (verifier sigmaCols=11=kerDim). This is the
   first real cond1 measurement for t18 and the largest-s
   measurement in the family (§0). cond1=0 or rankAug<37 is
   a material result, not a rerun trigger — report, do not
   tweak constants to chase it (t9 precedent: cond1
   genuinely failed; route then is enlarged-Γ generator with
   δ-image in ker Σ, or Coleman true-Ann p=5 four-disk per
   pipeline §5, and cond2 halving at s=11 is not staffed on
   a failed cond1). A cond1=0 also needs the t9-style
   adjudication (basis/test-row/exporter artefacts ruled
   out, raw-nfhilbert pair-check) before being believed.
8. Final line exactly of the form:
   `RESULT t18_selmer schemaVersion=2 rank=37 kerDim=11
   threshold=15 slack=4 kerDimUpper=11 gate=PASS_threshold
   Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
   sigma_rank=37/37 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1, [], []] json=drafts/t18_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered, pipeline §4): ker=16
MARGINAL (unit bound t-2=16 sharp; enlarged-S audit → rank
g-1 Coleman → Stoll → sieve → 4-descent, decide with data) /
ker≥17 STOP-diagnose (contradicts unit bound 16) — but either
contradicts the v1 measurement, so first suspect is
port/generator drift: diff constants vs §1 and rerun C7/t8
calibration if shared code changed before quoting anything.
Span short after true-row+iso = STOP, name the place; do not
widen S or candidate families ad hoc. kerDimUpper>15 with
kerDim≤15 (isoUsed≥5) would void the threshold bound —
report as material, iso replacement becomes critical-path.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 18 \
  --expect-primes 2,3,179,891571,246392311046971547,12692574480911494768673177 \
  drafts/t18_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t18 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units
  and quadpair/divpoly witness certificates
  exporter-asserted (t10–t12 v3 pattern; no iso warning —
  isoUsed=0), plus the sigmaCols=11=kerDim note. Any error,
  or a warning not in that family, = not accepted.
- GRH state on record: certify **unattempted** at t18 (no
  certify log exists; grh_delta_rest §2) — not an expiry like
  t9–t12, but no attempt is queued either: log10|d_K|≈77.2,
  the largest disc in the t14–t18/C19 set, far past the
  mapped cliff (success ≤25.9 t8, expiry ≥30.7 t9 @900s) and
  larger than C13 (45.7), which failed full + quotient
  @3600s. clgp trivial / fu=17 / kerDim=11 / cond1 are all
  GRH-conditional. Export must carry `certifyMode=0
  certifyResult=0`, flag `GRH-CONDITIONAL (bnfinit
  uncertified; certify owed)`, fakeDim=selmerDim=rankBound=11
  only under that flag (kerPsiDim=0 via Cl_S[2]=0,
  THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind full or quotient
  certify is off the table (grh_slack_next §2: no t14–t18/C19
  quotient attempts; longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with slack=4 (grh_delta_rest
  order t15 > t14 > t16 > C19 > t17 > t18 — last, worst
  ratio in the set; GS scenario d≤10 vs slack 4 closes
  nothing); σ/cond2 route needs δ=0 or a per-field
  missing-directions argument — slack alone does not close
  it. If a certify result ever lands separately, merge only
  via regeneration with `--certify-result N --certify-log
  PATH` (result without log pointer is refused by the
  generator; never hand-upgrade the JSON/label).
- Claim wording, fixed in advance: "t18 schema-v2 export
  kerDim=11 (isoUsed=0, kerDimUpper=11, threshold 15, slack
  4), sigma 37/37, cond1=1 wrt full ker s=11, verifier PASS
  — **GRH-conditional** (certifyMode=0; certify unattempted,
  past cliff); export alone closes nothing." If cond1=0,
  wording is the t9 form: ker bound PASS_threshold stands
  (GRH-conditional), Stoll cond1 does not, kerSigmaDim and
  ker Σ basis quoted, adjudication owed. Downstream cond2
  halving (order 9/last, excl. 2^11-2=2046, e=35/T=80 per
  cond2 sheet) is staffed only on an accepted JSON with
  cond1=1 at s=11, then diag pricing in its own sheet.
  Coleman p=5 four-disk (pipeline §5) likewise stays gated
  on MW span/Stoll + gate-0 subfields, not on this export
  alone.

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS quotable-cond1 list
gains t18 s=11 GRH-conditional, or records a cond1 failure
t9-style), record script+JSON sha256 and the exact RESULT
line, mark v1 log/cond1 superseded by v3, record the norm-test
audit as closed (defect found in as-executed set, never
consumed, corrected set pinned — §0), keep everything
uncommitted pending Jason approval. Queue position is order 9
(t10→t9→t11→t12→t14→t15*→t16*→t17*→t18, cond2 sheet §2):
this sheet makes that slot zero-prep; pulling it forward for
cond1 information (§3) is a main-agent call, but do not staff
t18 halving on an unaccepted JSON or on the void v1 cond1.
Gate-0 subfield check (§0) remains separately owed.

## Friction footer

- Slowed by: the norm-test flag was stated three ways with
  three different contents — export sheet plan `{3,p}` at the
  last prime, as-executed gp `[2,p]` (the defect), hazard
  screen "audit owed, assume worst case" — and only a light
  Legendre recheck plus tracing which code path consumes the
  sets (iso only, never ran) could adjudicate that kerDim=11
  was clean while the pinned set still had to change; c3 was
  symbolic in the export sheet and had to be resolved from
  the v1 log (amb/targets/rest all c3-dependent); v1 stage
  clock wraps negative, so no honest wall exists to price the
  cap from; gate-0 subfield check silently never ran before
  v1. Hazard state had also moved since the screen (t11/t12
  canaries landed) with no sheet recording the updated
  largest-measured-s.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker, disc factorisation and Legendre classes
  recomputed light, minimalS null derived from generator
  drop logic at ramified 3); 1800s cap is the export sheet's
  pre-registered budget, verifier-warning family is
  t10–t12-v3-pattern expectation, both labelled; cond1 wrt
  full ker s=11 is genuinely unmeasured until this run, and
  is the family's largest exposure.
- Rule that would help: every landed RESULT line should state
  sigma kernel-basis dim s, isoUsed/kerDimUpper, and JSON path
  (or their absence) in the same line, so a <d0>-only cond1,
  a bare iso-shrunk kerDim, and a missing export cannot
  masquerade as a finished curve (same rule as t11–t17
  queues — t18 is where s is largest, so the void cond1 hid
  the most); norm-test sets should be Legendre-asserted at
  generation time in make_exporter.py (each odd set's unit
  entry nonsquare mod p, checked in Python before any CAS
  slot), not hand-copied per curve — the t15/t18 defects
  would both have failed at generation; export sheets should
  pin constants from the as-executed script+log once a v1
  exists, flagging every deliberate deviation (here: one
  norm-test set) with its audit, instead of leaving plan vs
  executed to be re-adjudicated per queue sheet.
