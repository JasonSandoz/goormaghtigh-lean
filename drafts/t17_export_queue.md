# t=17 export queue — schema-v2 (v3) exporter, exact constants, iso gate

Date: 2026-12-20. Swarm24 10/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t17_pipeline.md` (math spec),
`drafts/branchA_t17_t18_export.md` §1 (pinned constants/norm
tests), `drafts/branchA_t16_t17_field_data.md` (field data),
`drafts/pari_20261219_t17_selmer_fast1.log` (landed v1 run),
`drafts/t17_selmer_fast.gp` (v1 script as executed),
`drafts/t14_export_queue.md` + `drafts/t15_export_queue.md`
(queue-sheet templates), `drafts/make_exporter.py` header,
`drafts/iso_row_replacement_plan.md` (iso gate),
`drafts/cond2_rollout_remaining.md` §§0–2 (queue position: t17*
is order 8, after t10→t9→t11→t12→t14→t15*→t16*; `*` = iso
trust gate), `drafts/grh_delta_rest.md` + `drafts/grh_slack_next.md`
(GRH state). At writing, `drafts/t17_selmer_fast_v3.{gp,json}`,
any `pari_20261220_t17*` log, and any t17 certify log are absent —
this sheet is the missing queue spec, zero-prep when its slot
comes. **The export does not discharge the iso star** (§0).

## 0. Why a re-export, and the iso gate (star gate)

Landed v1 (`drafts/t17_selmer_fast.gp`, log above):
`RESULT t17_selmer rank=26 kerDim=5 sigma_rank=35/35 cond1=1
g0ok=1 isoUsed=2 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- Sigma called as `sigStageFast(gens, 31, 17, dec[1][1], 18,
  matrix(31,1,i,j,d0[i]), d0, [1])` (gp tail) — kernel basis =
  `<d0>` only, **not** the full 5-dim kernel. Its `cond1=1` is
  therefore not the canonical cond1 (ker σ ⊆ <d0> inside ker M,
  s=5) and must be re-earned by the v3 run; do not quote v1
  cond1 downstream (t9 v3 precedent: this re-measurement can
  genuinely fail, cond1=0).
- **Iso gate (the `t17*` star).** True rows reached only
  `14/16` at v=2 (quad accepted 5, divpoly m3/m4 accepted
  5+2; reserve=0, classify cap not hit); the last 2 rows are
  iso-completion: `iso vi=1 pool rank=35/35 npool=77`,
  `iso vi=1 norm test set=[-1, 2, 5]`,
  `iso norm constraint rank=3/3`, `isoUsed=2`. All other places
  reached target on true rows (`2/2, 5/5, 3/3`), depUsed=0.
  Iso rows are ALGEBRAIC-B2a: in some maximal isotropic of
  ker N_2 containing the true rows, not proved in Im δ_2,
  never witnesses (`iso_row_replacement_plan.md` §0). They can
  shrink the exported kernel below true Selmer — the direction
  that voids cond2 — so **halving results are not trusted until
  the 2 rows are replaced by certified true rows or
  B2a-justified**, even though the bound is far under threshold.
- Why the threshold bound is nonetheless safe, and what the
  export must carry: dropping iso rows can only enlarge the
  kernel, so `kerDimUpper = kerDim + isoUsed = 7 ≤ 14`
  (honest slack 7; bare slack 9 must never be quoted alone).
  Replacement is not on the threshold critical path; it is
  staffed only by a named exactness consumer (cond2 trust,
  parity/CT, generator search at exact s). Pre-scoped route if
  staffed: Route A exact square cert for the
  `uncertifiedIndependent` divpoly candidates (m3: 27, m4: 36
  in v1 log), not quad widening (quad saturates:
  certpass 610+355, accepted 5) and not Route C dimension
  argument (`iso_row_replacement_plan.md` §2). That is a
  separate slot/brief; **do not fold replacement into this
  export run, and do not widen candidate families ad hoc if
  the v3 true span again lands 14/16 — that is the expected
  outcome, isoUsed=2.**
- Norm tests: as executed (gp line 696)
  `[[-1,2,5],[-1,3],[2,3405562174779838581949267],
  [2,35742965420537345919218091786679028107]]`, identical to
  the export sheet §2 plan. The v=2 set `{-1,2,5}` is the
  correct spanning set for Q_2^*/sq and its constraint rank
  3/3 was asserted and passed in v1 — the only place iso
  actually ran. Odd-place sets were never evaluated (no odd
  iso in v1); Legendre rechecked light this session:
  (2/P25)=(2/P38)=(-1/3)=-1, so each odd set spans Q_v^*/sq
  with p. No t15-style norm-audit defect at t17; generation
  pins the as-executed set bit-identically (§2), and any v3
  iso place must show its constraint-rank assert passing
  (3/3 at v=2, 2/2 at odd v) before ker is quoted even as
  kerDimUpper.
- No `-1-z` pin: pipeline §3 / export sheet §1 planned
  `a19=-1-z` pinning the (1,1) prime above 3, rest=12; as
  executed there is no pin, `rest=13` (all odd dec primes),
  gens[19..31] = bnfisprincipal in idealprimedec order (log
  principal labels 18..30 are the stale `17+k` print vs actual
  `gens[18+k]`). Do not add the pin in the queue run — it
  would change gens order vs the kerDim=5 provenance for no
  contract gain, and the generator template has no pin slot.
- Stale header (C7 spec/S_fin/expected M 18x18), stale prints
  (`norm matrix 5x18`, `ambient basis a0..a17`,
  `norm rank expected 7` vs measured rank 5, `x^13/2 not
  uniformiser` vs actual x^17/2, `M 18x18` comment), no
  disc/index/sign/clgp asserts beyond prints, no minimalS /
  modelBadPrimes export, DEBUG rows in the log.
- Gate-0 subfield check (pipeline §1, deg 33 composite, S33
  deduction) was never run before v1 and is still owed — but
  it gates quotient/Coleman/certify spend, not this re-export,
  whose kerDim=5/kerDimUpper=7 is already measured. Queue it
  as its own light serial job (`nfsubfields` on `nfinit(g34)`;
  never `polgalois` at deg 33); do not fold it into the
  exporter run.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=17, branch A, genus 16, n=34, deg 33, threshold t-3 = 14
    g = x^33 + 4*sum(i=0,32,x^i);  fcurve(y) = 1 + 4*sum(i=1,33,y^i)
    Sfin = [2, 3, 3405562174779838581949267,
            35742965420537345919218091786679028107]   (NV=4)
      P25 = 3405562174779838581949267
      P38 = 35742965420537345919218091786679028107
    targets = [16, 2, 5, 3]   local rows 26, norm rows 5
    amb = 31, M 31x31, |S_K| = 14 (1+3+6+4), unit dim 17
    norm tests = [[-1, 2, 5], [-1, 3],
                  [2, 3405562174779838581949267],
                  [2, 35742965420537345919218091786679028107]]
      (as executed in v1 gp line 696 = export sheet §2 plan;
       Legendre rechecked light this session: -1,2,2 nonsquare
       mod 3,P25,P38 resp.; v=2 set spans Q_2^*/sq, constraint
       rank 3/3 asserted in v1 log, §0)
    fastDims = [35, 6, 12, 8];  sigma localDim 35 = 2t+1
    pi2 = x^17/2 at gens[18] (piIdx=18); idealstar exp 67 = 2*33+1,
      bid2.cyc length 34, all even (v1 log: 34 twos)
    gens: [1]=-1, [2..17]=bnf.fu (fu=16), [18]=pi2,
      [19..31]=bnfisprincipal of rest=13 S-primes above
      3/P25/P38 in idealprimedec order (v1 log principal labels
      18..30 are the stale 17+k print, §0); NO -1-z pin (§0)
    uD0 = 1/sum(i=0,32,x^i); d0 in F2^31 (v1-measured):
      d0 = [0,1,1,0,1, 0×26]
      bnfisunit(uD0) = [-3,-1,2,1,0,0,0,0,0,0,0,0,0,0,0,0,0]~
        (len 17)
    fieldDisc = 522804426171686496410312700728379592700970956723329740339655048035303424
              = 2^32 * 3405562174779838581949267
                * 35742965420537345919218091786679028107
      (product rechecked light this session); index 65536;
      sign [1,16]; 3 unramified (3 ∤ disc)
    dec types (e,f), v1-measured, idealprimedec order as logged
    (pipeline §2 order differs at P25 — logged order wins):
      2:   [[33,1]]
      3:   [[1,1],[1,16],[1,16]]
      P25: [[1,1],[1,1],[2,1],[1,9],[1,9],[1,11]]
      P38: [[2,1],[1,6],[1,8],[1,17]]
    modelBadPrimes = [2, 3405562174779838581949267,
                      35742965420537345919218091786679028107]
      (disc primes; 3 is in S as anchor only, not model-bad);
      omittedModelBadPrimes = []
    minimalS = {size 28, rank 23, kerDim 5} expected: 3 is an
      unramified anchor, generator drops the 3 above-3 columns
      (gens[19..21]) + v=3 norm row + 2 v=3 local rows;
      verifier requires minimalS.kerDim = kerDim. A null
      minimalS here is a generator/verifier mismatch, STOP.
      (Contrast t12 null; same non-null shape as t11/t14. The
      2 iso rows at v=2 survive into minimalS, so its kerDim
      inherits the ALGEBRAIC-B2a flag — minimalS is not an
      iso-free cross-check.)
    expectedKerDim = 5 (exported, never asserted in GP);
      slack = 14-5 = 9 bare, honest slack = 14-7 = 7;
      kerDimUpper = kerDim + isoUsed = 7 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=16=t-1, rows=5+26=31=amb,
amb = t+1+sum_{odd}(targets+1) = 18+(3+6+4) = 31. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t17_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 5` from the v1 measurement
(bare kerDim, iso rows included — kerDimUpper=7 is derived by
exporter/verifier from isoUsed, never passed in); certify flags
deliberately absent = mode 0 / GRH (§5).

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 17 31 \
  '[2, 3, 3405562174779838581949267, 35742965420537345919218091786679028107]' \
  '[16, 2, 5, 3]' \
  '[[-1, 2, 5], [-1, 3], [2, 3405562174779838581949267], [2, 35742965420537345919218091786679028107]]' \
  drafts/t17_selmer_fast_v3.gp --schema2 --branch A --expected-ker 5
```

Stale-constant audit on the generated file before queueing CAS
(t10 v3 header rule; expect zero hits outside friction/history
comments, and every hit explained in the launch note):

```
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|t12_selmer|t14_selmer|t15_selmer|3253|346501|58665747109|17594986063|1933|13128136722805800971319222468217|30156950740058633|amb=26|amb=28|amb=39|amb=47|targets=\[10|targets=\[7|targets=\[11|targets=\[13|x\^11/2|x\^10/2|x\^12/2|x\^14/2' \
  drafts/t17_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS' \
  drafts/t17_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 18,
                                # normTest exactly as §1 (iso gate, §0)
sha256sum drafts/t17_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps are unreliable (negative ms from gettime
wrap: `stage D0 ms=-183474`, local v=3 negative), so no honest
v1 wall exists; largest positive blocks: field+bnfinit 93.0s,
fast places 166.8s total (gram2 35 b's ≈ 1.1–2.2s each, setup
v=P38 119.6s — the single most expensive odd place in the
queue), local v=2 block 210.1s (quad/quadpair/divpoly search
to true span 14/16 + iso completion), odd places seconds each
after spot-checks. Cap 1800s as pre-registered in export sheet
§4 (deg 33/amb 31, root disc ~149): hitting it = silent gate
failure, diagnose from stage heartbeat, do not extend silently.
Do not pre-emptively widen the v=2 candidate families to chase
isoUsed=0 in this slot (§0: replacement is Route A, separate
brief; a longer true-row search here burns the serial lane for
a non-critical-path exactness gain).

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t17_selmer_fast_v3.gp \
  > drafts/pari_20261220_t17_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t17_selmer_fast_v3.gp drafts/t17_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=5 / isoUsed=2 provenance).
If the run slips past 2026-12-20, rename the log date, nothing
else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=522804426171686496410312700728379592700970956723329740339655048035303424
   index=65536 sign=[1, 16]`; `clgp=[1, [], []] fu_count=16
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget
   14-fake, ambient redesign — pipeline §2; never enlarge S).
2. dec types exactly as §1 (logged order); `|SK|=14`;
   bnfsunit S-classgroup `[1, [], []]`; `rest=13`; every
   principal gen `eexp=[]` (nonzero = h_K≠1 or matching bug —
   STOP).
3. fast places dims `[35,6,12,8]`, nfhilbert_calls 0 at v=2
   (gram2NormImage only; nfhilbert at P2 banned), spot-checks
   OK at 3/P25/P38. coordGens ranks `[29,6,12,8]` expected
   (v1-measured; note v=2 coord rank 29 < fastDim 35 — ambient
   gens do not span V_2, pool extras close it in iso, gate 5).
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted. (d0 in ker
   M_true is automatic; no separate check owed.)
5. Norm matrix rank 5 (reported; v1 stale print said
   "expected 7"); beta spans `16/16, 2/2, 5/5, 3/3` with
   isotropy asserts passing; **`isoUsed=2 depUsed=0`
   expected, both iso rows at v=2 only**, with the v1 iso
   signature reproduced in substance: true-row span `14/16`
   before completion, `iso vi=1 pool rank=35/35`,
   `iso vi=1 norm test set=[-1, 2, 5]`,
   `iso norm constraint rank=3/3`. Deviations route as:
   isoUsed=0 (true rows unexpectedly close 16/16) = material
   good news, star discharged pending verifier, report loudly,
   do not assume; isoUsed>2, or any iso row at an odd place,
   or constraint rank <3/3 (v=2) / <2/2 (odd) = STOP-diagnose
   before quoting anything (pool/norm-test drift vs §1 first
   suspect); depUsed>0 = report, kerDimUpper arithmetic must
   be rechecked against rank with iso rows deleted, not
   kerDim+isoUsed by formula alone.
6. `M rank=26 kerDim=5 threshold=14 slack=9 kerDimUpper=7`;
   gate `PASS_threshold_iso_upper` (not bare PASS_threshold —
   isoUsed>0); `minimalS size=28 rank=23 kerDim=5` (§1, B2a
   flag inherited);
   `modelBadPrimes=[2, 3405562174779838581949267,
   35742965420537345919218091786679028107]
   omittedModelBadPrimes=[]` (nonempty = STOP, 269 rule).
7. Sigma wrt **full kernel basis s=5**: `sigmaFast rankAug=35/35
   ... kerSigmaDim=0 cond1=1 g0ok=1`. This is the first real
   cond1 measurement for t17 (§0); sigma itself never reads
   M's local rows, so iso rows do not contaminate it — but
   cond1 is a statement inside ker M (iso-shrunk), so its
   downstream use inherits the star until replacement.
   cond1=0 or rankAug<35 is a material result, not a rerun
   trigger — report, do not tweak constants to chase it (t9
   precedent: cond1 genuinely failed).
8. Final line exactly of the form:
   `RESULT t17_selmer schemaVersion=2 rank=26 kerDim=5
   threshold=14 slack=9 kerDimUpper=7
   gate=PASS_threshold_iso_upper Md0ok=1 kerEqD0=0 certOk=1
   certifyMode=0 certifyResult=0 sigma_rank=35/35 cond1=1
   g0ok=1 isoUsed=2 depUsed=0 clgp=[1, [], []]
   json=drafts/t17_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered, pipeline §4): ker=15 MARGINAL
(unit bound t-2=15 sharp; enlarged-S audit → rank g-1 Coleman
→ Stoll → sieve → 4-descent, decide with data) / ker≥16
STOP-diagnose (contradicts unit bound 15) — but either
contradicts the v1 measurement, so first suspect is
port/generator drift: diff constants vs §1 and rerun C7/t8
calibration if shared code changed before quoting anything.
Span short after true-row+iso = STOP, name the place; do not
widen S or candidate families ad hoc. kerDimUpper>14 with
kerDim≤14 (isoUsed≥10) would void the threshold bound —
report as material, replacement becomes critical-path.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 17 \
  --expect-primes 2,3,3405562174779838581949267,35742965420537345919218091786679028107 \
  drafts/t17_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t17 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units,
  quadpair/divpoly witness certificates exporter-asserted,
  **and the ALGEBRAIC-B2a iso warning (2 iso witnesses, quote
  kerDimUpper=7 not bare kerDim)** (t10 v3 pattern + iso
  family), plus the sigmaCols=5=kerDim note. Verifier must
  confirm isoUsed = iso witness count = 2, iso witnesses carry
  poolExponents/poolLabels + maximal-isotropic certificate
  text, and provenance flags carry ALGEBRAIC-B2a. Any error,
  or a warning not in that family, = not accepted. A verifier
  PASS does **not** discharge the iso star — it certifies the
  bookkeeping, not Im δ_2 membership.
- GRH state on record: certify **unattempted** at t17 (no
  certify log exists; grh_delta_rest §2) — not an expiry like
  t9–t12, but no attempt is queued either: log10|d_K|≈71.7,
  largest disc of the clean-amb rows, root disc ~149, far past
  the mapped cliff (success ≤25.9 t8, expiry ≥30.7 t9 @900s)
  and larger than C13 (45.7), which failed full + quotient
  @3600s. clgp trivial / fu=16 / kerDim=5 / cond1 are all
  GRH-conditional. Export must carry `certifyMode=0
  certifyResult=0`, flag `GRH-CONDITIONAL (bnfinit
  uncertified; certify owed)`, fakeDim=selmerDim=rankBound=5
  only under that flag **and** the B2a flag (honest bound 7;
  kerPsiDim=0 via Cl_S[2]=0, THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind full or quotient
  certify is off the table (grh_slack_next §2: no t14–t18/C19
  quotient attempts; longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with honest slack=7 for the
  rank-bound claim (grh_delta_rest order t15 > t14 > t16 >
  C19 > t17 — fifth, dominated by t15 at same honest slack,
  larger disc; GS scenario d≤9–10 vs slack 7 closes nothing);
  σ/cond2 route needs δ=0 or a per-field missing-directions
  argument — slack alone does not close it, and iso
  replacement is owed before cond2 trust regardless of δ.
  If a certify result ever lands separately, merge only via
  regeneration with `--certify-result N --certify-log PATH`
  (result without log pointer is refused by the generator;
  never hand-upgrade the JSON/label).
- Claim wording, fixed in advance: "t17 schema-v2 export
  kerDim=5 (isoUsed=2 at v=2, ALGEBRAIC-B2a; kerDimUpper=7,
  threshold 14, honest slack 7), sigma 35/35, cond1=1 wrt
  full ker s=5, verifier PASS — **GRH-conditional**
  (certifyMode=0; certify unattempted, past cliff); export
  alone closes nothing, iso star still open." Never bare
  "kerDim=5" at isoUsed=0 strength in STATUS/plan/parity/
  generator briefs (s ≤ 7 until replaced). Downstream cond2
  halving (order 8*, excl. 2^5-2=30 at bare s — 2^7-2=126 if
  priced at kerDimUpper, e=33/T=76 per cond2 sheet) is
  **not staffed on this export alone**: iso replacement
  (Route A, §0) or B2a justification first, then diag pricing
  in its own sheet. Coleman p=3 two-disk 3∤a0 gate (pipeline
  §5) likewise stays gated on MW span/Stoll + gate-0
  subfields, not on this export alone. Lean F2KernelCert:
  omit iso rows (cert proves kerDimUpper bound) preferred
  over labelled-B2a inclusion (`iso_row_replacement_plan.md`
  §3).

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS quotable-cond1 list
gains t17 s=5 GRH-conditional + isoUsed=2/kerDimUpper=7 only,
or records a cond1 failure t9-style), record script+JSON
sha256 and the exact RESULT line, mark v1 log/cond1 superseded
by v3, keep the `t17*` star explicitly open (export ≠
replacement), keep everything uncommitted pending Jason
approval. Queue position is order 8 (t10→t9→t11→t12→t14→
t15*→t16*→t17*, cond2 sheet §2): this sheet makes that slot
zero-prep, but do not jump t17 ahead of the t16 export, defer
behind t18 if the iso gate work is staffed first and unmet,
and do not staff t17 halving on an unaccepted JSON or before
iso replacement. Gate-0 subfield check (§0) remains separately
owed.

## Friction footer

- Slowed by: three sources disagreed in small ways that each
  needed adjudication — `-1-z` pin + rest count (12 planned vs
  13 as executed, principal-gen labels off by one), dec order
  at P25 (pipeline vs logged idealprimedec), slack quoted two
  ways (9 bare in cond2/grh sheets vs 7 honest — both correct,
  only one quotable); plus v1 stage clock wraps negative, so
  no honest wall time exists to price the cap from; gate-0
  subfield check silently never ran before v1. Iso state was
  split across three sheets (replacement plan, cond2 rollout,
  grh slack) with no single queue spec tying it to the export
  acceptance gates.
- Guessed: nothing numeric — constants from export sheet §1
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker/iso signature, disc product and Legendre classes
  recomputed light, minimalS 28/23/5 derived from generator
  drop logic); 1800s cap is the export sheet's pre-registered
  budget, verifier-warning family is t10-v3-pattern + B2a
  expectation, both labelled; cond1 wrt full ker s=5 and
  v3 isoUsed=2 repeat are genuinely unmeasured until this run.
- Rule that would help: every landed RESULT line should state
  sigma kernel-basis dim s, isoUsed/kerDimUpper, and JSON path
  (or their absence) in the same line, so a <d0>-only cond1,
  a bare iso-shrunk kerDim, and a missing export cannot
  masquerade as a finished curve (same rule as t11/t12/t14
  queues — t17 is the first where all three defects coincide);
  export sheets should pin norm tests/dec order/gens pins from
  the as-executed script+log, not from the pre-run pipeline,
  once a v1 exists; a starred trust gate needs its discharge
  condition stated in the queue sheet itself, or export PASS
  will be misread as star discharge.
