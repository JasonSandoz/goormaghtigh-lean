# t=15 export queue — schema-v2 (v3) exporter, exact constants/commands, GRH + norm-audit gate

Date: 2026-12-20. Swarm23 10/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run by this agent; commands below
are for the main agent's serialised CAS lane (one heavy CAS at a
time). Nothing committed/pushed/submitted without Jason approval.
Inputs: `drafts/branchA_t15_pipeline.md` (math spec),
`drafts/branchA_t15_t16_export.md` §2 (pinned constants, planned
norm tests), `drafts/pari_20261219_t15_selmer_fast1.log` (landed
v1 run), `drafts/t15_selmer_fast.gp` (v1 script as executed),
`drafts/t14_export_queue.md` (queue-sheet template),
`drafts/make_exporter.py` header,
`drafts/cond2_rollout_remaining.md` §§0–2 (queue position: t15*
is order 6, after t10→t9→t11→t12→t14; `*` = norm-audit trust
gate), `drafts/grh_delta_rest.md` §§2–4 + `drafts/grh_slack_next.md`
(GRH state). At writing, `drafts/t15_selmer_fast_v3.{gp,json}`,
any `pari_20261220_t15*` log, and any t15 certify log are absent —
this sheet is the missing queue spec, zero-prep when its slot
comes, **provided the §0 norm-audit gate is applied at
generation** (it is a generation-input correction, not extra CAS).

## 0. Why a re-export, and the norm-audit gate (star gate)

Landed v1 (`drafts/t15_selmer_fast.gp`, log above):
`RESULT t15_selmer rank=33 kerDim=5 sigma_rank=31/31 cond1=1
g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]`.
Defects vs current contract, all visible in the file/log:

- No JSON written at all (no schema-v2 artefact for verifier /
  cond2 halving / Lean instantiation to consume).
- Sigma called as `sigStageFast(gens, 38, 15, dec[1][1], 16,
  matrix(38,1,i,j,d0[i]), d0, [1])` (gp line 1047) — kernel
  basis = `<d0>` only, **not** the full 5-dim kernel. Its
  `cond1=1` is therefore not the canonical cond1 (ker σ ⊆ <d0>
  inside ker M, s=5) and must be re-earned by the v3 run; do
  not quote v1 cond1 downstream (t9 v3 precedent: this
  re-measurement can genuinely fail, cond1=0).
- **Norm-test audit (the `t15*` star).** As executed (gp line
  696): `normTest = [[-1,2,5],[-1,3],[2,3559559],
  [2,338336653],[2,43188611737],[2,3606249139079]]`.
  Planned (export sheet §2, Legendre computed there and
  rechecked light this session):
  `[[-1,2,5],[2,3],[11,3559559],[2,338336653],
  [5,43188611737],[11,3606249139079]]`.
  The as-executed `2` is a quadratic **residue** at three of
  the four large primes — Legendre (2/p)=+1 for
  p=3559559, 43188611737, 3606249139079 — where the planned
  11, 5, 11 are nonsquares ((a/p)=-1 each; also (2/338336653)
  =-1 as executed/planned, and (-1/3)=(2/3)=-1, same square
  class at v=3). A residue in the second slot does not span
  `Q_v^*/sq` together with `p`, so the iso-completion norm
  constraints at those three places would have been wrong
  (constraint rank < 2, which `isoCompleteCore` in fact
  asserts and would have errored on) **had iso-completion
  ever run there**.
- Why v1 M/kerDim=5 is nonetheless uncontaminated, and why
  the gate is still owed before halving trusts im σ:
  `normTest` is read only inside `isoComplete` (gp lines
  696–700); the v1 log shows every place reaching full span
  by true rows (`14/14, 3/3, 3/3, 4/4, 4/4, 3/3`),
  `isoUsed=0 depUsed=0`, and no `iso vi=` line at all — the
  wrong constants were never evaluated into any row of M.
  But the v3 JSON is what cond2 halving will consume, and a
  v3 run that *does* need iso-completion at one of those
  places (span shortfall is not guaranteed to repeat v1
  exactly) would silently inherit the defect if generated
  from the as-executed set. **Gate: generate v3 with the
  planned/corrected norm tests (§2 command), never the
  as-executed set; verify by grep + Legendre recheck before
  queueing CAS (§2); if the v3 run lands isoUsed>0 at any
  place, the norm-constraint-rank assert (3 at v=2, 2 at odd
  v) must appear in the log and pass, and ker is quotable
  only as kerDimUpper with the ALGEBRAIC-B2a flag.** Only
  then is the `t15*` star discharged; until the v3 JSON
  lands, every t15 claim carries "norm-audit owed" alongside
  GRH-conditional (cond2 sheet §2).
- Stale header/prints (C7-era `ambient basis a0..a17`,
  `norm matrix 5x18`, `stacked matrix M 18x18`,
  `x^13/2 not uniformiser` vs actual x^15/2, principal-gen
  labels `15+k` vs actual `gens[16+k]`), no disc/index/sign/
  clgp asserts beyond prints, no minimalS / modelBadPrimes
  export, DEBUG rows in the log. Note v1 already settled the
  pipeline's symbolic blocker: c3=4 (dec at 3 below), so all
  dims here are literal; do not re-symbolise.
- No `-1-z` pin, correctly: 3 is ramified (v3(disc)=28), its
  support above 3 was unknown pre-probe; as executed there is
  no pin, `rest=22` (all S-primes except P2), gens[17..38] =
  bnfisprincipal in idealprimedec order. Do not add a pin in
  the queue run — it would change gens order vs the
  kerDim=5 provenance for no contract gain, and the generator
  template has no pin slot.

Fix is regeneration, not hand-patching: `make_exporter.py`
parametrises exactly these (t10 v3 is the proof), and its header
forbids hand-patching generated files. The norm-audit correction
enters through the generator's normtest argument (§2), which is
the one place a constant change vs v1 is intended and required.

## 1. Pinned constants (exact; do not re-derive in-script)

    t=15, branch A, genus 14, n=30, deg 29, threshold t-3 = 12
    g = x^29 + 4*sum(i=0,28,x^i);  fcurve(y) = 1 + 4*sum(i=1,29,y^i)
    Sfin = [2, 3, 3559559, 338336653, 43188611737,
            3606249139079]   (NV=6; all model-bad, no anchor)
    targets = [14, 3, 3, 4, 4, 3]   local rows 31, norm rows 7
    amb = 38, M 38x38, |S_K| = 23 (1+4+4+5+5+4), unit dim 15
    norm tests (CORRECTED, §0 gate) =
      [[-1,2,5], [2,3], [11,3559559], [2,338336653],
       [5,43188611737], [11,3606249139079]]
      (Legendre of 2nd entry: 2,11,2,5,11 nonsquare mod
       3,3559559,338336653,43188611737,3606249139079 resp.,
       rechecked light this session; as-executed v1 set with
       2,2,2 at the three large primes is WRONG, §0 — the
       only intentional constant change vs v1. At v=3, [2,3]
       vs v1 [-1,3] is the same square class.)
    fastDims = [31, 8, 8, 10, 10, 8];  sigma localDim 31 = 2t+1
    pi2 = x^15/2 at gens[16] (piIdx=16); idealstar exp 59 = 2*29+1,
      bid2.cyc length 30, all even (v1 log: 30 twos)
    gens: [1]=-1, [2..15]=bnf.fu (fu=14), [16]=pi2,
      [17..38]=bnfisprincipal of rest=22 S-primes above
      3/3559559/338336653/43188611737/3606249139079
      in idealprimedec order (v1 log principal labels 16..37
      are the stale 15+k print, §0); NO -1-z pin (§0)
    uD0 = 1/sum(i=0,28,x^i); d0 in F2^38 (v1-measured):
      d0 = [0,0,0,1,1,1,0,1,1,1,0,0,1,1,1, 0×23]
      bnfisunit(uD0) = [-2,0,1,1,-1,-2,-1,-1,1,0,0,1,1,1,0]~
      (len 15)
    fieldDisc = 1151874665166850397284804676934979125587060634946942361665536
              = 2^28 * 3^28 * 3559559 * 338336653
                * 43188611737 * 3606249139079
      (product rechecked light this session; positive,
      sign [1,14]); index 49152 = 2^14*3; 3 ramified,
      v3(disc)=28, 3 | index (Dedekind inapplicable at 3 —
      dec below is measured, not derived)
    dec types (e,f), v1-measured, idealprimedec order as logged:
      2:             [[29,1]]
      3:             [[2,1],[3,1],[3,4],[3,4]]        (c3=4)
      3559559:       [[2,1],[1,9],[1,9],[1,9]]
      338336653:     [[1,1],[2,1],[1,1],[1,2],[1,23]]
      43188611737:   [[2,1],[1,2],[1,4],[1,4],[1,17]]
      3606249139079: [[2,1],[1,2],[1,7],[1,18]]
    modelBadPrimes = [2, 3, 3559559, 338336653, 43188611737,
                      3606249139079]  (= Sfin; every disc prime
      in S, no omission to justify); omittedModelBadPrimes = []
    minimalS = null, REQUIRED: 3 is ramified (v3(disc)=28),
      not an unramified anchor; generator emits null exactly
      when valuation(nf.disc,3)!=0 and verifier requires
      presence iff 3 unramified anchor — a non-null minimalS
      here is a generator/verifier mismatch, STOP. (Same null
      shape as t9/t12; contrast t11/t14 non-null. No minimal-S
      cross-check exists at t15, pipeline §1.)
    expectedKerDim = 5 (exported, never asserted in GP);
      slack = 12-5 = 7; kerDimUpper = kerDim + isoUsed = 5 expected

Generator preconditions check by arithmetic (fail loudly at
generation, before any CAS slot): S sorted, S[0]=2,
targets[0]=14=t-1, rows=7+31=38=amb,
amb = t+1+sum_{odd}(targets+1) = 16+(4+4+5+5+4) = 38. ✓

## 2. Generation command (light; main agent or swarm, not CAS)

Run from repo root. This creates `drafts/t15_selmer_fast_v3.gp`
only; do not hand-patch it afterwards (fix make_exporter.py and
regenerate if wrong). `--expected-ker 5` from the v1 measurement;
certify flags deliberately absent = mode 0 / GRH (§5). The
normtest argument is the **corrected** set (§0 gate) — this is
the discharge of the norm audit, so diff it character-for-
character against §1 before running.

```
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 15 38 \
  '[2, 3, 3559559, 338336653, 43188611737, 3606249139079]' \
  '[14, 3, 3, 4, 4, 3]' \
  '[[-1, 2, 5], [2, 3], [11, 3559559], [2, 338336653], [5, 43188611737], [11, 3606249139079]]' \
  drafts/t15_selmer_fast_v3.gp --schema2 --branch A --expected-ker 5
```

Norm-audit + stale-constant audit on the generated file before
queueing CAS (expect zero hits outside friction/history
comments, and every hit explained in the launch note). The
first grep is the gate: it must show the corrected set and
must NOT show any as-executed residue entry:

```
grep -n 'normTest =' drafts/t15_selmer_fast_v3.gp
# MUST read [[-1,2,5],[2,3],[11,3559559],[2,338336653],
#            [5,43188611737],[11,3606249139079]] (spacing may vary)
grep -nE '\[2, ?3559559\]|\[2, ?43188611737\]|\[2, ?3606249139079\]|\[-1, ?3\]' \
  drafts/t15_selmer_fast_v3.gp   # MUST be empty (v1 wrong entries)
python3 -c "
for a,p in [(2,3),(11,3559559),(2,338336653),(5,43188611737),(11,3606249139079)]:
    assert pow(a,(p-1)//2,p)==p-1, (a,p)
print('norm-audit Legendre OK: all second entries nonsquare')"
grep -nE 'c7_|C7|t8_selmer|t10_selmer|t11_selmer|t12_selmer|t14_selmer|3253|346501|58665747109|17594986063|1933|48779677|1659235422904441|amb=26|amb=28|amb=39|amb=47|targets=\[10|targets=\[7|targets=\[11|targets=\[13|x\^11/2|x\^10/2|x\^12/2|x\^14/2' \
  drafts/t15_selmer_fast_v3.gp
grep -nE 'Sfin =|targets =|normTest =|sigStageFast\(gens|certModeV|expectedKerDim|threshold|minimalS' \
  drafts/t15_selmer_fast_v3.gp   # eyeball vs §1, esp. sigma wrt full kerBasis, piIdx 16
sha256sum drafts/t15_selmer_fast_v3.gp
```

Definitions-load check (main() stripped) per repo convention
before the heavy slot; a syntax error must not burn the slot
(GP exits 0 on syntax error — RESULT line is the acceptance
signal, never EXIT alone).

## 3. Run command (main agent only, serialised, one heavy CAS)

v1 stage timestamps are unreliable (negative ms from gettime
wrap: `stage D0 ms=-57716`, local v=3/v=3559559 negative), so
no honest v1 wall exists; largest positive blocks: field 9.6s,
fast places 56.1s total (gram2 31 b's ≈ 0.85–1.9s each, setup
v=2 39.3s), local v=2 block 187.6s (quad/quadpair/divpoly
search to span 14/14; divpoly m=4 needed), odd places seconds
each after spot-checks (v=3 needed quadpair d=2). Cap 1800s
(cond2 sheet §2.1 export cap; deg 29/amb 38, landed stages
minutes-scale): hitting it = silent gate failure, diagnose
from stage heartbeat, do not extend silently.

```
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t15_selmer_fast_v3.gp \
  > drafts/pari_20261220_t15_selmer_v3.log 2>&1; echo EXIT:$?
sha256sum drafts/t15_selmer_fast_v3.gp drafts/t15_selmer_fast_v3.json
```

Pre-flight: free memory (parisize 4e9 in-script), no other
heavy CAS/Lean running, log name unused (never overwrite the
v1 log — it is the expectedKerDim=5 provenance and the
norm-audit non-contamination evidence, §0). If the run slips
past 2026-12-20, rename the log date, nothing else.

## 4. Acceptance gates (all must hold; ker reported, never asserted)

Log gates, in order:

1. `disc=1151874665166850397284804676934979125587060634946942361665536
   index=49152 sign=[1, 14]`; `clgp=[1, [], []] fu_count=14
   tu=[2, -1]`; `certifyMode=0: GRH-CONDITIONAL, certify
   skipped`. Any mismatch = STOP (wrong field / clgp
   nontrivial branch: record Cl[2], fake-dim + ker-psi budget
   12-fake, ambient redesign — pipeline §1; never enlarge S).
2. dec types exactly as §1 (logged order, c3=4 at v=3);
   `|SK|=23`; bnfsunit S-classgroup `[1, [], []]`; `rest=22`;
   every principal gen `eexp=[]` (nonzero = h_K≠1 or matching
   bug — STOP).
3. fast places dims `[31,8,8,10,10,8]`, nfhilbert_calls 0
   at v=2 (gram2NormImage only; nfhilbert at P2 banned),
   spot-checks OK at 3/3559559/338336653/43188611737/
   3606249139079. coordGens ranks `[31,8,8,10,10,8]` expected
   (v1-measured). v=3 is genuinely 3-adic (ramified): beta
   certificates there are the t6-inherited treatment, not a
   Legendre shortcut — a v=3 span failure is a named-place
   STOP, not a constants tweak.
4. d0 exactly as §1, `Md0` all-zero (`Md0ok=1`); d0=0 or
   Md0≠0 = pipeline bug, STOP, nothing quoted.
5. Norm matrix rank 7; beta spans `14/14, 3/3, 3/3, 4/4,
   4/4, 3/3` with isotropy asserts passing; `isoUsed=0
   depUsed=0` expected (v1: true rows sufficed everywhere;
   v=2 needed quadpair+divpoly m=3,4, v=3 quadpair —
   classify cap 20000, cubic nonsquare family from the
   start). isoUsed>0 ⇒ ker quotable only as kerDimUpper
   bound, ALGEBRAIC-B2a flag, gate becomes
   PASS_threshold_iso_upper, **and** the log must show
   `iso norm constraint rank=2/2` (odd v; 3/3 at v=2) at
   every iso place — that line passing with the corrected
   norm tests is part of discharging the §0 star; its
   absence or a rank shortfall = norm-audit gate NOT
   discharged, halving does not trust this JSON.
6. `M rank=33 kerDim=5 threshold=12 slack=7 kerDimUpper=5`;
   `minimalS` null in JSON and no `minimalS size=` log line
   (§1); `modelBadPrimes=[2, 3, 3559559, 338336653,
   43188611737, 3606249139079] omittedModelBadPrimes=[]`
   (nonempty = STOP, 269 rule).
7. Sigma wrt **full kernel basis s=5**: `sigmaFast rankAug=31/31
   ... kerSigmaDim=0 cond1=1 g0ok=1`. This is the first real
   cond1 measurement for t15 (§0); cond1=0 or rankAug<31 is a
   material result, not a rerun trigger — report, do not tweak
   constants to chase it (t9 precedent: cond1 genuinely failed).
8. Final line exactly of the form:
   `RESULT t15_selmer schemaVersion=2 rank=33 kerDim=5
   threshold=12 slack=7 kerDimUpper=5 gate=PASS_threshold
   Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
   sigma_rank=31/31 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   clgp=[1, [], []] json=drafts/t15_selmer_fast_v3.json`
   plus EXIT:0 and JSON present. Missing RESULT = failure
   even on EXIT:0. No `GRH=1` token exists in this shape —
   its absence is not an upgrade (§5).

Failure routing (pre-registered, pipeline §3): ker=13 MARGINAL
(unit bound t-2=13 sharp; enlarged-S audit → rank g-1=13
Coleman → Stoll → sieve → 4-descent, decide with data) /
ker≥14 STOP-diagnose (contradicts unit bound 13; prime suspect
v=3 beta span/pairing) — but either contradicts the v1
measurement, so first suspect is port/generator drift: diff
constants vs §1 (norm tests excepted, §0) and rerun C7/t8
calibration if shared code changed before quoting anything.
Span short after true-row+iso = STOP, name the place; do not
widen S or candidate families ad hoc. Coleman p=5 (p=11
backup) lead gates (pipeline §4) are downstream of MW
span/Stoll, not of this export alone.

## 5. Verifier + GRH discipline (no exceptions)

```
python3 drafts/generic_selmer_verifier.py --expect-t 15 \
  --expect-primes 2,3,3559559,338336653,43188611737,3606249139079 \
  drafts/t15_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

- **No `--canonical`**: canonical requires certifyMode=2 +
  certifyResult=1, which t15 does not have; running it as an
  acceptance gate would manufacture a failure, and dropping
  it is not an upgrade. Expected verifier outcome: PASS
  (0 errors) with warnings naming GRH-conditional class/units
  and quadpair/divpoly witness certificates
  exporter-asserted (t10 v3 pattern: 3 warnings), plus the
  sigmaCols=5=kerDim note. Any error, or a warning not in
  that family, = not accepted. Verifier PASS does not by
  itself discharge the norm-audit star — that is §2 grep +
  §4 gate 5; record both in the landing note.
- GRH state on record: certify **unattempted** at t15 (no
  certify log exists; grh_delta_rest §2) — not an expiry like
  t9–t12, but no attempt is queued either: log10|d_K|≈60.1,
  well past the mapped cliff (success ≤25.9 t8, expiry ≥30.7
  t9 @900s) and larger than C13 (45.7), which failed full +
  quotient @3600s. clgp trivial / fu=14 / kerDim=5 / cond1
  are all GRH-conditional. Export must carry `certifyMode=0
  certifyResult=0`, flag `GRH-CONDITIONAL (bnfinit
  uncertified; certify owed)`, fakeDim=selmerDim=rankBound=5
  only under that flag (kerPsiDim=0 via Cl_S[2]=0,
  THEORY-BRIDGE-B2b).
- No certify rerun queued here: blind full or quotient
  certify is off the table (grh_delta_rest §4: no t14–t18/C19
  certify attempts on spec; longer caps are a Jason
  machine-commitment decision, never a silent extension).
  GRH removal route is δ≤slack with slack=7 for the
  rank-bound claim — t15 is **first** in the grh_delta_rest
  consumption order (best budget-per-size: honest slack 7 at
  log10|d_K| 60.1, no iso debt; δ_class^hi+δ_unit^hi≤7, e.g.
  3+4; GS scenario d≤9 vs slack 7 closes nothing, off by 2
  even before its finiteness condition); σ/cond2 route needs
  δ=0 or a per-field missing-directions argument — slack
  alone does not close it. If a certify result ever lands
  separately, merge only via regeneration with
  `--certify-result N --certify-log PATH` (result without log
  pointer is refused by the generator; never hand-upgrade the
  JSON/label).
- Claim wording, fixed in advance: "t15 schema-v2 export
  kerDim=5 (threshold 12, slack 7), sigma 31/31, cond1=1 wrt
  full ker s=5, isoUsed=0, norm tests corrected/audited
  ([11,3559559],[5,43188611737],[11,3606249139079] nonsquare;
  v1 residue entries never evaluated, isoUsed=0), verifier
  PASS — **GRH-conditional** (certifyMode=0; certify
  unattempted, past cliff); export alone closes nothing."
  Until that lands, add "norm-audit owed" to every t15 claim.
  Downstream cond2 halving (order 6, excl. 2^5-2=30,
  e=29/T=68 per cond2 sheet) is priced from this JSON in its
  own sheet, not auto-queued by export PASS, and is not
  trusted until the star is discharged (§0/§4 gate 5).

## 6. Bookkeeping on landing

Same turn the log lands: update STATUS/OBLIGATIONS (and plan/
README/agents.md if material — OBLIGATIONS quotable-cond1 list
gains t15 s=5 GRH-conditional only, or records a cond1 failure
t9-style; cond2 sheet `t15*` star marked discharged only with
§2 grep output + §4 gate 5 evidence cited), record script+JSON
sha256 and the exact RESULT line, mark v1 log/cond1 superseded
by v3 (v1 kerDim=5 provenance and norm-audit non-contamination
argument retained), keep everything uncommitted pending Jason
approval. Queue position is order 6 (t10→t9→t11→t12→t14→t15*,
cond2 sheet §2): this sheet makes that slot zero-prep, but do
not jump t15 ahead of the t14 export, and do not staff t15
halving on an unaccepted or star-undischarged JSON. If the
norm-audit gate is unmet when t15's turn comes, defer t15
behind the next unstarred curve and do the gate work in
parallel swarm scope, not in the CAS lane (cond2 sheet §2.1).

## Friction footer

- Slowed by: the norm-audit star needed adjudication across
  three sources — planned norm tests (export sheet §2) vs
  as-executed set (gp line 696, residue `2` at three large
  primes) vs cond2 sheet's one-line flag ("wrong
  least-nonsquare entries, span full") — plus proving
  non-contamination required tracing `normTest` to its sole
  call site inside `isoComplete` and confirming no `iso vi=`
  line / isoUsed=0 in the v1 log; v1 stage clock wraps
  negative, so no honest wall time exists to price the cap
  from; pipeline dims were symbolic in c3 until the v1 log
  settled c3=4.
- Guessed: nothing numeric — constants from export sheet §2
  cross-checked against v1 log measurements (disc/dec/d0/
  spans/ker; disc product and all Legendre classes, planned
  and as-executed, recomputed light this session; minimalS
  null derived from generator drop logic + v3(disc)=28);
  1800s cap is the cond2 sheet's pre-registered export
  budget, verifier-warning family is t10-v3-pattern
  expectation, both labelled; cond1 wrt full ker s=5 is
  genuinely unmeasured until this run.
- Rule that would help: generation commands must carry a
  machine-checked Legendre assert for every norm-test second
  entry (the §2 python one-liner) in the queue sheet itself,
  so a hand-copied residue entry (t15/t18 pattern) cannot
  reach a generated exporter; every landed RESULT line
  should state sigma kernel-basis dim s and JSON path (or
  their absence) in the same line, so a <d0>-only cond1 and
  a missing export cannot masquerade as a finished curve
  (same rule as t11/t12/t14 queues — t15 is the fourth curve
  where it would have caught the defect at landing); export
  sheets should pin norm tests/dec order/gens pins from the
  as-executed script+log once a v1 exists, **except** where
  the audit shows the as-executed constant is wrong, in
  which case the correction and its non-contamination proof
  belong in §0 of the queue sheet, not in a footnote.
