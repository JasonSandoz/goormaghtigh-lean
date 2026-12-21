# t=16 export queue — schema-v2 (v3) exporter, exact constants, iso gate

Date: 2026-12-20. Swarm24 8/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t16_pipeline.md` (math spec),
`drafts/branchA_t15_t16_export.md` §1 (pinned constants, planned
norm tests), `drafts/pari_20261219_t16_selmer_fast1.log` (landed
v1 run), `drafts/t16_selmer_fast.gp` (v1 script as executed),
`drafts/iso_row_replacement_plan.md` (iso gate),
`drafts/t15_export_queue.md` (queue-sheet template),
`drafts/make_exporter.py` header,
`drafts/cond2_rollout_remaining.md` §§0–2 (queue position: t16*
is order 7, after t10→t9→t11→t12→t14→t15*; `*` = iso trust
gate), `drafts/grh_delta_rest.md` §§2–4 (GRH state). At writing,
`drafts/t16_selmer_fast_v3.{gp,json}`, any `pari_20261220_t16*`
log, and any t16 certify log are absent — this sheet is the
missing queue spec, zero-prep when its slot comes. **The export
does not discharge the iso gate** (§0): it produces the JSON
that makes the gate auditable (iso witnesses, kerDimUpper,
pairing pool); halving results stay untrusted until the iso
rows are replaced or B2a-justified.

## 0. Why a re-export, and the iso gate (star gate)

Landed v1 (`drafts/t16_selmer_fast.gp`, log above):
`RESULT t16_selmer rank=53 kerDim=3 sigma_rank=33/33 cond1=1
g0ok=1 isoUsed=2 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume; iso witnesses
  exist only as log lines, no pairing pool exported).
- Sigma called as `sigStageFast(gens, 56, 16, dec[1][1], 17,
  matrix(56,1,i,j,d0[i]), d0, [1])` (gp line 1047) — kernel
  basis = `<d0>` only, **not** the full 3-dim kernel. Its
  `cond1=1` is therefore not the canonical cond1 (ker σ ⊆ <d0>
  inside ker M, s=3) and must be re-earned by the v3 run; do
  not quote v1 cond1 downstream (t9 v3 precedent: this
  re-measurement can genuinely fail, cond1=0).
- **Iso gate (the `t16*` star).** True rows at v=2 reached
  only span 13/15 (point 3 + quadpair 2 + divpoly m=3: 5,
  m=4: 3; quad families saturated, m=5/6 skipped on the Hensel
  cert cap, reserve=0, classify cap not hit); the last 2 rows
  are iso-completion (`iso vi=1 pool rank=33/33 npool=102`,
  norm test set `{-1,2,5}`, constraint rank 3/3 — the correct
  spanning set for Q_2^*/sq). Every odd place reached target
  on certified true rows; no odd-place iso. Iso rows are
  ALGEBRAIC-B2a: in some maximal isotropic of ker N_2
  containing the true rows, not proved in Im δ_2, never
  witnesses. Consequences, fixed in advance:
  - Quote **kerDimUpper = kerDim + isoUsed = 5** (honest slack
    13−5 = 8), never bare kerDim=3 at exactness strength.
    Dropping the iso rows can only enlarge ker M, so
    dim Sel ≤ 5 ≤ threshold 13 is safe for threshold
    consumers; exactness consumers (parity/CT, generator
    search, cond2 halving trust) may not use s=3.
  - Gate token must be `PASS_threshold_iso_upper`, never
    `PASS_threshold`, while isoUsed>0.
  - The v3 export **does not** discharge the star. Discharge
    is replacement (iso plan Route A: exact square cert for
    the uncertifiedIndependent divpoly candidates, v1 counts
    m3:81, m4:39, only 2 independent rows needed; Route B
    pool widening only if A fails; Route C B2a justification
    not staffed without a named extra local condition) or a
    B2a justification accepted by main. Until then t16 halving
    *results* are untrusted even though kerDimUpper is far
    under threshold (cond2 sheet §2.1: iso rows shrink the
    exported kernel below true Selmer — the direction that
    voids cond2). If the gate is unmet when t16's turn comes,
    defer behind the next unstarred curve; gate work is
    parallel swarm scope, not CAS-lane blocking.
  - If the v3 run lands isoUsed=0 (true-row search is not
    guaranteed to repeat v1 exactly), that *does* discharge
    the star and kerDim is exact — record the span provenance
    proving it; if isoUsed>2 or iso appears at an odd place,
    STOP and reprice (contradicts v1; suspect port drift
    first, §4).
- **Norm-test audit (secondary, same shape as t15*).** As
  executed (gp line 696): `normTest = [[-1,2,5],[-1,3],[3,7],
  [2,101],[2,107],[2,8651143],[2,P46]]`. Planned (export sheet
  §1, Legendre rechecked light this session):
  `[[-1,2,5],[2,3],[3,7],[2,101],[2,107],[3,8651143],[5,P46]]`.
  The as-executed `2` is a quadratic **residue** at 8651143 and
  at P46 ((2/p)=+1 both), where planned 3 and 5 are nonsquares
  ((3/8651143)=(5/P46)=−1; also (2/101)=(2/107)=(3/7)=−1, and
  (−1/3)=(2/3)=−1, same square class at v=3). Non-contamination
  of v1: `normTest` is read only inside `isoComplete`, and
  the only iso call was at v=2 with the correct `{-1,2,5}`
  (log `iso vi=1 norm test set=[-1, 2, 5]`, constraint rank
  3/3); the wrong odd entries were never evaluated into any
  row of M. But a v3 run needing iso at 8651143/P46 would
  silently inherit the defect. **Gate: generate v3 with the
  planned/corrected norm tests (§2 command), never the
  as-executed set; verify by grep + Legendre recheck before
  queueing CAS (§2); any odd-place iso in the v3 log must show
  `iso norm constraint rank=2/2` and triggers the STOP above.**
- No `-1-z` pin as executed: pipeline/export sheet planned
  `pi_{3,1}=-1-z` at gens[18], rest=38; v1 has no pin,
  `rest=39` (all S-primes except P2), gens[18..56] =
  bnfisprincipal in idealprimedec order (log principal labels
  17..55 are the stale `16+k` print vs actual `gens[17+k]`).
  Do not add the pin in the queue run — it would change gens
  order vs the kerDim=3/isoUsed=2 provenance for no contract
  gain, and the generator template has no pin slot.
- Stale header/prints (C7-era `ambient basis a0..a17`,
  `norm matrix 5x18`, `norm rank expected 7` vs measured 8,
  `x^13/2 not uniformiser` vs actual x^16/2), no disc/index/
  sign/clgp asserts beyond prints, no minimalS / modelBadPrimes
  export, DEBUG rows in the log.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files. The norm-test correction
enters through the generator's normtest argument (§2), which is
the one place a constant change vs v1 is intended and required.
Note the generator computes `kerDimUpper = kerDim + isoUsed`
arithmetically, not by re-ranking M with iso rows deleted (iso
plan §1 preferred the computed version); the verifier enforces
the arithmetic form, so quote 5 as an upper bound, not as a
measured kerDimNoIsoRows.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=16, branch A, genus 15, n=32, deg 31, threshold t-3 = 13
    g = x^31 + 4*sum(i=0,30,x^i);  fcurve(y) = 1 + 4*sum(i=1,31,y^i)
    P46 = 3093114177462977494686107993820441047204845537
    Sfin = [2, 3, 7, 101, 107, 8651143, P46]   (NV=7; 3 is the
      unramified anchor, the rest model-bad)
    targets = [15, 7, 6, 5, 2, 4, 9]   local rows 48, norm rows 8
    amb = 56, M 56x56, |S_K| = 40 (1+8+7+6+3+5+10), unit dim 16
    norm tests (CORRECTED, §0 gate) =
      [[-1,2,5], [2,3], [3,7], [2,101], [2,107], [3,8651143],
       [5,3093114177462977494686107993820441047204845537]]
      (Legendre of 2nd entry: 2,3,2,2,3,5 nonsquare mod
       3,7,101,107,8651143,P46 resp., rechecked light this
       session; as-executed v1 entries [2,8651143] and [2,P46]
       are residues and WRONG, §0 — the only intentional
       constant change vs v1. At v=3, [2,3] vs v1 [-1,3] is
       the same square class. v=2 set {-1,2,5} unchanged and
       is the set the landed iso rows actually used.)
    fastDims = [33, 16, 14, 12, 6, 10, 20];  sigma localDim 33 = 2t+1
    pi2 = x^16/2 at gens[17] (piIdx=17); idealstar exp 63 = 2*31+1,
      bid2.cyc length 32, all even (v1 log: 32 twos)
    gens: [1]=-1, [2..16]=bnf.fu (fu=15), [17]=pi2,
      [18..56]=bnfisprincipal of rest=39 S-primes above
      3/7/101/107/8651143/P46 in idealprimedec order
      (v1 log principal labels 17..55 are the stale 16+k
      print, §0); NO -1-z pin (§0)
    uD0 = 1/sum(i=0,30,x^i); d0 in F2^56 (v1-measured):
      d0 = [0,1,0,0,1,1,0,1,1,0, 0×46]
      bnfisunit(uD0) = [-1,0,0,-1,-1,2,-1,-1,0,0,0,0,0,0,0,0]~
      (len 16)
    fieldDisc = -2173564357329844639464365295593288168704001206491035615968746274816
              = -2^30 * 7 * 101 * 107 * 8651143 * P46
      (product rechecked light this session; negative,
      sign [1,15]); index 32768 = 2^15; 3 unramified
      (3 ∤ disc — anchor, minimalS non-null below)
    dec types (e,f), v1-measured, idealprimedec order as logged:
      2:       [[31,1]]
      3:       [[1,1],[1,2],[1,2],[1,2],[1,4],[1,4],[1,8],[1,8]]
      7:       [[2,1],[1,3],[1,3],[1,4],[1,4],[1,5],[1,10]]
      101:     [[1,1],[2,1],[1,3],[1,7],[1,8],[1,10]]
      107:     [[2,1],[1,12],[1,17]]
      8651143: [[2,1],[1,3],[1,4],[1,7],[1,15]]
      P46:     [[1,1],[1,1],[1,1],[1,1],[1,1],[2,1],[1,1],
                [1,3],[1,6],[1,14]]
    modelBadPrimes = [2, 7, 101, 107, 8651143, P46]  (disc
      primes; 3 is in S as anchor only, not model-bad);
      omittedModelBadPrimes = []
    minimalS = {size 48, rank 45, kerDim 3} expected: 3 is an
      unramified anchor, generator drops the 8 above-3 columns
      (gens[18..25]) + v=3 norm row + 7 v=3 local rows;
      verifier requires minimalS.kerDim = kerDim. A null
      minimalS here is a generator/verifier mismatch, STOP.
      Caveat: Mmin retains the 2 iso rows, so minimalS kerDim=3
      inherits the iso upper-bound status — it is a shape
      cross-check, not exactness evidence (§0).
    expectedKerDim = 3 (exported, never asserted in GP);
      nominal slack = 13-3 = 10, honest slack = 13-5 = 8;
      kerDimUpper = kerDim + isoUsed = 5 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=15=t-1, rows=8+48=56=amb,
amb = t+1+sum_{odd}(targets+1) = 17+(8+7+6+3+5+10) = 56. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t16_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 3` from the v1 measurement
(the with-iso kerDim; kerDimUpper=5 is derived in-script, §0);
certify flags deliberately absent = mode 0 / GRH (§5). The
normtest argument is the **corrected** set (§0 gate) — diff it
character-for-character against §1 before running.

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 16 56 \
  '[2, 3, 7, 101, 107, 8651143, 3093114177462977494686107993820441047204845537]' \
  '[15, 7, 6, 5, 2, 4, 9]' \
  '[[-1, 2, 5], [2, 3], [3, 7], [2, 101], [2, 107], [3, 8651143], [5, 3093114177462977494686107993820441047204845537]]' \
  drafts/t16_selmer_fast_v3.gp --schema2 --branch A --expected-ker 3
```

Norm-audit + stale-constant audit on the generated file before
queueing CAS (expect zero hits outside friction/history
comments, and every hit explained in the launch note). The
first grep is the gate: it must show the corrected set and
must NOT show any as-executed residue entry:

```
grep -n 'normTest =' drafts/t16_selmer_fast_v3.gp
# MUST read [[-1,2,5],[2,3],[3,7],[2,101],[2,107],[3,8651143],
#            [5,3093114177462977494686107993820441047204845537]]
grep -nE '\[2, ?8651143\]|\[2, ?3093114177462977494686107993820441047204845537\]|\[-1, ?3\]' \
  drafts/t16_selmer_fast_v3.gp   # MUST be empty (v1 wrong entries)
python3 -c "
P=3093114177462977494686107993820441047204845537
for a,p in [(2,3),(3,7),(2,101),(2,107),(3,8651143),(5,P)]:
    assert pow(a,(p-1)//2,p)==p-1, (a,p)
print('norm-audit Legendre OK: all second entries nonsquare')"
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|t12_selmer|t14_selmer|t15_selmer|3253|346501|58665747109|3559559|338336653|amb=26|amb=28|amb=38|amb=39|amb=47|targets=\[10|targets=\[7|targets=\[11|targets=\[13|targets=\[14|x\^11/2|x\^13/2|x\^14/2|x\^15/2' \
  drafts/t16_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS|kerDimUpper' \
  drafts/t16_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 17
sha256sum drafts/t16_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps partially wrap negative (gettime), but the
large positive blocks are usable: field 18.9s, fast places
258.6s total (gram2 33 b's ≈ 0.8–1.5s each, setup v=2 37.6s,
odd setups dominated by P46 182.8s, next 8651143 20.6s),
local v=2 block 258.2s (quad/divpoly search to true span
13/15 + iso completion), odd places seconds each after
spot-checks (v=3 quadpair+divpoly, v=7 quadpair). Cap 1800s
(cond2 sheet §2.1 export cap; deg 31/amb 56, landed stages
minutes-scale): hitting it = silent gate failure, diagnose
from stage heartbeat, do not extend silently. Do **not** fold
iso replacement (Route A cert strengthening) into this slot —
export first, replacement is its own pre-registered slot (§0).

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t16_selmer_fast_v3.gp \
  > drafts/pari_20261220_t16_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t16_selmer_fast_v3.gp drafts/t16_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=3 / isoUsed=2 provenance and
the norm-audit non-contamination evidence, §0). If the run
slips past 2026-12-20, rename the log date, nothing else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=-2173564357329844639464365295593288168704001206491035615968746274816
   index=32768 sign=[1, 15]`; `clgp=[1, [], []] fu_count=15
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget,
   ambient redesign; never enlarge S).
2. dec types exactly as §1 (logged order); `|SK|=40`;
   bnfsunit S-classgroup `[1, [], []]`; `rest=39`; every
   principal gen `eexp=[]` (nonzero = h_K≠1 or matching bug —
   STOP).
3. fast places dims `[33,16,14,12,6,10,20]`, nfhilbert_calls
   0 at v=2 (gram2NormImage only; nfhilbert at P2 banned),
   spot-checks OK at 3/7/101/107/8651143/P46. coordGens ranks
   `[33,16,14,12,6,10,20]` expected (v1-measured).
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted.
5. Norm matrix rank 8; beta spans `15/15, 7/7, 6/6, 5/5, 2/2,
   4/4, 9/9` with isotropy asserts passing. **Iso gate
   evidence, required verbatim in the log:** true-row span at
   v=2 stated before completion (v1: 13/15, depUsed=0), then
   `iso vi=1 pool rank=33/33`, `iso vi=1 norm test
   set=[-1, 2, 5]`, `iso norm constraint rank=3/3`,
   `iso-completed v=2 to 15, isoUsed=2`; no `iso vi=` line
   for any odd place. Deviations route as §0: isoUsed=0 with
   true span 15/15 = star discharged, record provenance;
   isoUsed=1 = improved kerDimUpper=4, star still open;
   isoUsed>2 or any odd-place iso = STOP/reprice (odd iso
   additionally requires `iso norm constraint rank=2/2` with
   the corrected norm tests before anything is quoted).
6. `M rank=53 kerDim=3 threshold=13 slack=10 kerDimUpper=5`
   with gate `PASS_threshold_iso_upper` (slack token is
   nominal; honest slack 8 is the quotable figure, §0/§1);
   `minimalS size=48 rank=45 kerDim=3` (§1, iso caveat);
   `modelBadPrimes=[2, 7, 101, 107, 8651143, P46]
   omittedModelBadPrimes=[]` (nonempty = STOP, 269 rule).
   JSON must carry iso witnesses family `"iso"` (count =
   isoUsed) plus `pairingPool`/`isoPoolLabels` — absent pool
   = export does not make the gate auditable, not accepted.
7. Sigma wrt **full kernel basis s=3**: `sigmaFast
   rankAug=33/33 ... kerSigmaDim=0 cond1=1 g0ok=1`. This is
   the first real cond1 measurement for t16 (§0); cond1=0 or
   rankAug<33 is a material result, not a rerun trigger —
   report, do not tweak constants to chase it (t9 precedent).
   Note cond1 here is wrt ker M *with* iso rows; if iso rows
   are later replaced, ker basis changes and cond1/halving
   inputs must be re-exported, not patched.
8. Final line exactly of the form:
   `RESULT t16_selmer schemaVersion=2 rank=53 kerDim=3
   threshold=13 slack=10 kerDimUpper=5
   gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
   certifyMode=0 certifyResult=0 sigma_rank=33/33 cond1=1
   g0ok=1 isoUsed=2 depUsed=0 clgp=[1, [], []]
   json=drafts/t16_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered): kerDimUpper ≥14 STOP-diagnose
(contradicts unit bound t−2=14 at kerDimUpper=14 marginal /
≥15 impossible; prime suspect v=2 beta span or P46 coord) —
but any ker/iso deviation from v1 first suspects port/generator
drift: diff constants vs §1 (norm tests excepted, §0) and rerun
C7/t8 calibration if shared code changed before quoting
anything. Span short after true-row+iso = STOP, name the place;
do not widen S or candidate families ad hoc in this slot
(Route A/B widening is the separate iso slot, §0). Coleman
p=3 lead gates (pipeline §4) are downstream of MW span/Stoll,
not of this export alone.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 16 \
  --expect-primes 2,3,7,101,107,8651143,3093114177462977494686107993820441047204845537 \
  drafts/t16_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t16 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units,
  quadpair/divpoly witness certificates exporter-asserted,
  **and the ALGEBRAIC-B2a iso warning (quote kerDimUpper=5,
  not bare kerDim)** (t10 v3 pattern plus iso family), plus
  the sigmaCols=3=kerDim note. Any error, a missing iso
  warning while isoUsed=2, or a warning not in that family =
  not accepted. Verifier PASS does not discharge the iso star
  (§0) — record both in the landing note.
- GRH state on record: certify **unattempted** at t16 (no
  certify log exists; grh_delta_rest §2) — log10|d_K|≈66.3,
  well past the mapped cliff (success ≤25.9 t8, expiry ≥30.7
  t9 @900s) and larger than C13 (45.7), which failed full +
  quotient @3600s. clgp trivial / fu=15 / kerDim=3 /
  kerDimUpper=5 / cond1 are all GRH-conditional. Export must
  carry `certifyMode=0 certifyResult=0`, flag
  `GRH-CONDITIONAL (bnfinit uncertified; certify owed)`,
  fakeDim=selmerDim=rankBound=3 only under that flag *and*
  the iso flag (exactness consumers use ≤5; kerPsiDim=0 via
  Cl_S[2]=0, THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind full or quotient
  certify is off the table (grh_delta_rest §4: no t14–t18/C19
  certify attempts on spec; longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with **honest slack 8** (not
  nominal 10) for the rank-bound claim — t16 is third in the
  grh_delta_rest consumption order (t15 > t14 > t16; GS
  scenario d≤10 vs honest 8 closes nothing); σ/cond2 route
  needs δ=0 or a per-field missing-directions argument —
  slack alone does not close it. If a certify result ever
  lands separately, merge only via regeneration with
  `--certify-result N --certify-log PATH` (result without log
  pointer is refused by the generator; never hand-upgrade the
  JSON/label).
- Claim wording, fixed in advance: "t16 schema-v2 export
  kerDim=3 with isoUsed=2 at v=2 (ALGEBRAIC-B2a;
  **kerDimUpper=5**, threshold 13, honest slack 8), sigma
  33/33, cond1=1 wrt full ker s=3, norm tests corrected/
  audited ([3,8651143],[5,P46] nonsquare; v1 residue entries
  never evaluated, iso only at v=2 with {-1,2,5}), verifier
  PASS — **GRH-conditional** (certifyMode=0; certify
  unattempted, past cliff); iso star still open, export alone
  closes nothing." Downstream cond2 halving (order 7, excl.
  2^3−2=6 nominal, e=31/T=72 per cond2 sheet) is priced from
  this JSON in its own sheet, not auto-queued by export PASS,
  and its results are not trusted until the iso star is
  discharged (§0) — if replacement changes ker, halving must
  be re-priced on the re-export, never on s=3 by inertia.

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS quotable-cond1 list
gains t16 s=3 GRH-conditional + isoUsed=2 only, or records a
cond1 failure t9-style; cond2 sheet `t16*` star stays open
unless §4 gate 5 shows isoUsed=0, in which case cite the
true-span provenance), record script+JSON sha256 and the exact
RESULT line, mark v1 log/cond1 superseded by v3 (v1
kerDim=3/isoUsed=2 provenance and norm-audit non-contamination
argument retained), keep everything uncommitted pending Jason
approval. Queue position is order 7 (t10→t9→t11→t12→t14→t15*→
t16*, cond2 sheet §2): this sheet makes that slot zero-prep,
but do not jump t16 ahead of the t15 export, and do not staff
t16 halving on an unaccepted JSON. Iso replacement (Route A)
may be staffed in parallel swarm/CAS scope ahead of t16's
halving turn — it is the star discharge, not part of this
export slot.

## Friction footer

- Slowed by: the iso gate needed adjudication across three
  sources — v1 log span provenance (true 13/15 at v=2, iso
  only there, constraint rank 3/3) vs iso plan (upper-bound
  decision, Route A candidate counts) vs cond2 sheet's
  one-line star — plus a second, unflagged defect found only
  by diffing as-executed vs planned norm tests: residue `2`
  at 8651143 and P46 (t15/t18 pattern, but t16 was not on the
  norm-audit list because its star was iso); proving
  non-contamination required tracing `normTest` to its sole
  call site inside `isoComplete` and confirming the only iso
  call was v=2; the planned `-1-z` pin silently never landed
  in v1 (rest=39, not 38), so gens order had to be pinned
  from the log, not the plan.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker/iso; disc product and all Legendre classes,
  planned and as-executed, recomputed light this session;
  minimalS 48/45/3 derived from generator drop logic);
  1800s cap is the cond2 sheet's pre-registered export
  budget, verifier-warning family is t10-v3-pattern + iso
  warning expectation, both labelled; cond1 wrt full ker s=3
  is genuinely unmeasured until this run, and whether v3
  true-row search repeats isoUsed=2 is not guaranteed.
- Rule that would help: generation commands must carry a
  machine-checked Legendre assert for **every** norm-test
  second entry (the §2 python one-liner) in the queue sheet
  itself, for every curve — t16 shows the residue-entry defect
  is not confined to curves already flagged for norm audit,
  and an iso-starred curve can carry both defects at once;
  every landed RESULT line should state sigma kernel-basis
  dim s, isoUsed with its place(s), kerDimUpper, and JSON
  path (or their absence) in the same line, so a <d0>-only
  cond1, a bare iso-shrunk kerDim, and a missing export
  cannot masquerade as a finished curve; export sheets should
  pin norm tests/dec order/gens pins from the as-executed
  script+log once a v1 exists, **except** where the audit
  shows the as-executed constant is wrong, in which case the
  correction and its non-contamination proof belong in §0 of
  the queue sheet, not in a footnote.
