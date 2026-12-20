# C13 Selmer exporter: port C7 fast rows + true local rows

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Design/apply plan for
`drafts/c13_selmer_export.gp` (652 lines, legacy per-candidate
`nfhilbert`); main agent applies + runs serialized. Nothing
committed (Jason: uncommitted until both walls finished).

## 0. Why, and what C7 proved (measured, not extrapolated)

C7 fast16 (`drafts/pari_20261219_c7_selmer_fast16.log`) is the
calibration PASS the whole port copies:

    RESULT c7_selmer PASS rank=17 kerDim=1 sigma_rank=15/15
    cond1=1 g0ok=1 fast=1 fast_calls=175 isoUsed=0 depUsed=0

- Fast places: v=2 dim 15 setup 9.4 s / 121 `nfhilbert` calls
  (Gram calibration once); odd places 50–262 ms, 3 calls per
  prime component. Total 175 calls, ~60 s wall including field,
  certify, true-row search. Legacy path: 1800 s timeout at
  v=2 span 2/6.
- Point betas alone span only 3/6 at v=2 and 0/2 at v=3
  (disk filtration: beta varies by a deep unit factor on each
  disk, span-neutral widening — `c7_beta_more_families.md`).
  Iso-completion met span targets but added only 2/5 global
  rank (M rank 14, ker 4) because iso rows are in *some*
  maximal isotropic of ker N_v, not proved in Im delta_v
  (`c7_rank14_audit.md`, `c7_row5_row13.md`: norm+point rows
  rank 12, unique dependence = reciprocity for beta0=-1/z).
- True rows closed it: quad pairs (d=5, d=-1) + one divisor
  poly at v=2, quad pair + divisor poly at v=3, all with
  square certificates, accepted by **global** rank increase,
  `isoUsed=0 depUsed=0`, M rank 17, ker = <d0>, sigma
  rankAug 15/15, cond1=1, g0ok=1. Two apply-time lessons are
  load-bearing below: classify cap 2000 was too small (cap hit
  at span 5/6, rank 16; cap 20000 reached span 6/6 first
  divpoly), and the JSON writer crashed on empty kerSigma
  (`concat([])` domain error) *after* all mathematics passed.

C13 is the same shape at t=13: deg 25, genus 12, ambient 45,
targets 12/8/5/5/3/5, expected rank 42, ker 3 (brief,
unverified), Exact-3 threshold ker <= 10. The legacy C13
exporter would pay per-candidate `nfhilbert` at a degree-25
totally ramified P2 (e=25) and at p=140841385373621; do not
run it as-is. Port first, run once.

## 1. C13 numbers (pinned; from `wall1_c13_selmer_pipeline.md`)

    K = Q[z]/(g26), g26 = z^25 + 4(z^24+...+1), sign (1,12)
    S_fin = {2, 3, 538073, 1167482317, 3456875449,
             140841385373621}   (+ inf in norm sign row)
    splitting (e,f): 2:(25,1)  3:(1,1),(1,3)x8
      538073:(2,1),(1,1)x3,(1,5),(1,15)
      1167482317:(2,1),(1,1)x2,(1,2),(1,3),(1,16)
      3456875449:(2,1),(1,2),(1,4),(1,17)
      140841385373621:(2,1),(1,1)x2,(1,3),(1,6),(1,12)
    |S_K| = 1+9+6+6+4+6 = 32, ambient dim = 13+32 = 45
    norm rows 7 (sign + 6 valuations), expected rank 7
    local targets (dim Im delta_v): 12, 8, 5, 5, 3, 5 = 38
    stacked M 45x45, expected rank 42, ker 3, d0 in ker
    fast dims dim K_v*/sq: v=2: 27 (=2t+1); odd: 18,12,12,8,12
    sigma localDim 27, rankAug gate 27/27, pi2 = z^13/2 (a13)
    index 1101824 = 2^12*269; 269 model-bad, unramified, not in S
    h_K=1 GRH-CONDITIONAL (bnfinit 1.1 s, clgp trivial;
      full bnfcertify EXIT:124 at 3600 s 2026-12-19, do not rerun;
      quotient bnfcertify(bnf,1) one attempt AFTER export)

Acceptance is ker <= 10 with all rows certified, **not**
ker = 3 exactly: 3 is a brief claim with no repo provenance
(C7's brief s=1 turned out right only after true rows; the
assert must not encode the brief). Rank/ker are reported
measurements; internal-consistency asserts (d0 in ker, Md0=0
checked *before* any rank assert, isotropy, norm identity)
are hard stops.

## 2. What ports verbatim, what changes (C7 -> C13 literals)

Copy from `drafts/c7_selmer_export.gp` (1126 lines) by fence
extraction + anchor asserts, never hand-transcription
(apply-time misalignment and a paren-short witjson block both
passed DEFS_OK at C7; verify anchor positions + paren balance,
not just definitions-load). Literal substitutions:

| C7 literal | C13 form | Where |
|---|---|---|
| `g` deg 13, `fcurve` sum to 13 | g26 deg 25, sum to 25 | header/field |
| `vector(4)` fast arrays | `vector(#Sfin)` = 6, allocated in `run_variant` | FAST globals |
| `fastDim=[15,6,6,8]` | `[27,18,12,12,8,12]`, computed `2t+1` / `2*#dec[vi]` | setupFastPlaces |
| `18` ambient in rowFast/iso pool | `amb` (=45; 45+c enlarged-S) | rowFast, isoComplete |
| `targets=[6,2,2,3]` | `[12,8,5,5,3,5]`, computed `t-1` / `#dec[vi]-1` | local loop |
| `pi2elt=Mod(x^7/2,g)` | `Mod(x^13/2,g)` (= a13, valuation-1 assert) | Block B |
| `idealpow(nf,P2fast,27)` | exponent `2e+1 = 51`, literal integer, not `P2fast.e` in-expression (parse trap) | Block B |
| `#bid2.cyc != 14` | `!= 26` (=2t), all entries even | Block B |
| norm test sets per place | v=2 `{-1,2,5}`; odd `{u_v, v}` u_v nonsquare unit mod v, computed per place, constraint-rank assert 3 / 2 | isoComplete |
| `sigStageFast(...,18,7,...,8,...)` | `(gens, amb, 13, dec[1][1], 14, B, d0, d0coords)` — piIdx 14 (a13 zero-based a13 is gens[14] 1-based; assert valuation, don't trust the index) | sigma call |
| classify cap 20000 | keep 20000 (C7 cap-2000 failure); log cap hits | trueRowSearch |
| witjson / RESULT tokens | add quadpair/divpoly branches *before* point branch; RESULT appends `fast= fast_calls= isoUsed= depUsed=` | export |

Already general, copy verbatim: `coord2`, `coordOdd`,
`coordFast`, `pairCoord`, `gramFromReps`, `oddPrimeSetup`
(with §3 search), `betaFromCoeffs`, `quadDs`, `squareInQuad`,
`henselSquareCert`, `rowCode`, `assertTrueBeta`,
`trueRowSearch`, `isoCompleteCore`, `sigStageFast` (bundle
indices identical to legacy `sigStage`, `sigJson` untouched),
spot-check block, isotropy asserts in coord form.

C13 exporter structure differs from C7 in one load-bearing
way: it is built around `run_variant(Sfin,label)` (primary +
269 enlarged-S + minimal-S variants, mask-row F2 arithmetic,
`gen_betas` legacy search). Port **inside** `run_variant`:
fast setup after ambient basis per variant (dec/gens differ
per variant), local loop replaces `gen_betas` call, sigma on
final variant only (as now). Mask rows vs C7 list rows: pick
one representation at the local-loop boundary — convert
`rowFast` list output to mask via existing `mask` helpers;
do not port C7's list-based `rankrows` alongside. Global-rank
acceptance in `trueRowSearch` needs norm rows + previous
places' rows as masks: pass `globalRows0` in mask form.

## 3. Fast-place setup at deg 25: budget before launch

Call-count formula (agents.md: finite space, call count,
measured per-call price, before launch):

- v=2 Gram: reps dim 27, symmetric pairs 27*28/2 = 378
  `nfhilbert` calls at P2 (C7: 121 at dim 15, 9.4 s, ~78 ms
  per call at deg 13 e=13). Deg-25 e=25 per-call price is
  **unmeasured**; budget 378 calls x (0.1–1 s) = 40–380 s.
  This is the single largest cost in the run. Pre-flight:
  time 5 Gram calls at P2 in a light script before booking
  the slot; if >2 s/call (>13 min Gram), stop and redesign
  (e.g. Gram via ideallog coordinates + known pairing on
  reps, spot-checked) rather than launching and hoping.
- `idealstar(nf, P2^51, 2, 2)` structure: 10 ms at deg 13;
  unmeasured at deg 25. Build it early (right after `nfinit`,
  before `bnfinit`) so a hang costs nothing and the log shows
  `fast idealstar structure_ms=` first. No catchable GP
  timeout exists; placement is the protection.
- Odd places: 3 `nfhilbert` per prime component (2x2 Gram),
  components 9+6+6+4+6 = 31, so 93 calls, at primes up to
  1.4e14. C7 odd setup total 384 ms at p up to 3e16, deg 13;
  deg 25 maybe seconds. Not the bottleneck.
- Spot-checks: first accepted beta per place, 3 row entries
  vs direct `nfhilbert`, `FASTCALLS += #prs` per entry:
  <= 6 places x 3 x 9 = 162 calls worst case (v=3, 9 comps).
  Keep spot-check ON for this first C13 run (it is the only
  end-to-end check that coord/Gram = pairing at deg 25);
  v=3 point rows were identically zero at C7 and had no
  spot-check line — here spot-check the first *true* row at
  any place with no accepted point row.
- Sigma: zero `nfhilbert` in fast mode (Gram dot products);
  legacy sigma at deg 25 would be ~27^2 calls at P2 — the
  port is what makes sigma affordable at all.
- `coordOdd` unit coordinate via `kronecker(lift(norm(r)),p)`
  is correct for even f (norm exponent (p^f-1)/(p-1) times
  (p-1)/2 = (p^f-1)/2) — do not "fix" it. The C7 failure was
  the nonsquare *search family*: integers and `1+a*x^i` are
  degenerate at even f. Port the verified family
  `1+a*x+b*x^2`, a,b in 0..10, which found a nonsquare at
  every C7 odd component (f up to 10). C13 has f=15,16,17
  components: pre-register the widening ladder
  (a,b in 0..10 -> 0..30 -> add `c*x^3` term) with a hard
  error naming (p,e,f) if exhausted; never widen silently
  mid-run. Toy-check the family against C13 splitting types
  is impossible without the field — the ladder + error is
  the plan.
- Candidate square filter: delete any `valuation(fy,p)!=0`
  filter (kills infinity disk; C7 span 2/6 root cause) and
  use the rational-unit `issquareQp` (even valuation + unit
  part). At odd v compute `f(y0) mod v` only for the Legendre
  test (deg-25 f(y0) is astronomically large for |y0|>=2);
  export square certificate as (y0, f(y0) mod v, Legendre),
  exact f(y0) only for small y0. Avoid y0 congruent to the
  bad values z0^{-1} mod v at ramified v (double roots in
  pipeline §1).

## 4. True-row search at C13 targets (the span question)

Point families will not reach targets — assume C7 behaviour
scales: v=2 point span a small fraction of 12, some odd
places possibly 0. Plan the search as primary, not fallback:

Order per place: point loop (cheap, coordFast only) ->
`trueRowSearch` (Family Q then C, global-rank acceptance,
reserve/depUsed logged) -> iso-completion same-run fallback
only (flag downgrade ALGEBRAIC-B2a, rows not B2a witnesses;
`isoUsed>0` in RESULT means ker is not citable as Selmer dim
without further argument — C7 iso rows added 2/5 rank and
could in principle also over-constrain at odd places if norm
test sets are wrong, hence per-place sets + rank assert §2).

Family parameters, generalised from C7 (f deg 25 now):

- **Family Q (quad pairs)** at every place: P=(y-a)^2-d*b^2,
  d over nonsquare classes (v=2: [5,-1,-5,2,10,-2,-10];
  odd v: `quadDs(p)=[u,p,u*p]`, u least nonsquare unit),
  a,b denominator 4 at v=2, denominator p at odd v — at
  p=1.4e14 denominator-p rationals make U,V huge; use integer
  a,b shells at large p instead (certificate is
  `squareInQuad` idealstar/ideallog in Q(sqrt(d)) at the
  prime above v, exact at any p; norm-square pre-filter
  `issquareQp(U^2-d*V^2, p)` first, coordFast only on
  cert-pass). Beta = (-1)^m P(theta), m=2, sign pinned;
  norm identity N(beta)=Norm_A(f mod P)/4^m asserted on
  every accepted row (`assertTrueBeta`).
- **Family C (divisor polys)**: monic integer P, m=3,4 at
  v=2 (Hensel cert s-search 8^m <= 4096 trials), m<=6 at
  v=3 (3^6=729). **At large odd p the Hensel s-search is
  p^m trials — impossible.** Family C at p>=538073 needs a
  different certificate or none: options in order
  (i) rely on Family Q only at large p (targets there are
  5/5/3/5, smallest; point rows at C7's large prime reached
  3/3 unaided); (ii) P with R=f mod P an exact square
  polynomial over Q (certificate trivial, search is the
  problem); (iii) square test in A_v via factorisation of P
  mod p + residue-field Legendre per factor (implementable:
  R square in Q_p[y]/(P) iff valuation/Legendre conditions
  per irreducible factor, P separable mod p) — specify and
  toy-validate before use, do not improvise in the run.
  Default plan: (i), with (iii) as the named escalation if a
  large-p place stalls below target with abundant Q certpass.
- Budgets: classify cap 20000 per place (C7 lesson), radius
  shells logged per (place,d): tried/normpass/certpass/
  zerocoord/accepted/reserve, exactly as C7 fast14/15 logs.
  Stop rules pre-registered: cap hit or abundant certpass
  with no global-rank increase => Im restriction rank <
  target at that place is a *measurement* — report span,
  global rank increment, and ker as-is; do not iso-fill
  phantom rows to reach a brief number, and do not launch a
  second family-search slot without a new family idea.
- Pre-registered rank accounting (report, don't assert):
  norm 7; local increments sum to 35 if ker=3 (38 rows, 3
  Poitou-Tate/reciprocity dependencies — budget exactly
  which places carry them only after seeing cumranks; C7's
  single dependence was reciprocity for beta0, identified
  from row labels). Log block cumranks + row provenance
  (point/quad/div/iso, witness) incrementally: span without
  global rank increment is not progress (C7 friction rule).

## 5. 269 audit, variants, GRH labelling (unchanged obligations)

- 269: model-bad (disc(f) divisible by 269^2), unramified,
  not in S. Existing exporter already designs the audit:
  beta rows at 269 evaluated on ker M (must vanish if local
  condition redundant), enlarged-S variant auto-runs on
  failure (ambient 45+c, norm rows 8, local rows at 269
  c-1, expected ker unchanged). Fast port must not break
  this: 269 place setup is odd-fast (components from
  `idealprimedec(nf,269)`, c unknown until run; splitting
  not derivable mod 269 since 269 | index). Both variants
  must agree on ker dim and d0; disagreement = stop, report.
- Minimal-S (no 3) cross-check: ambient 36, ker must agree.
  C7 minimal-S rank was logged; keep the stage.
- GRH: every exported class/unit claim labelled
  GRH-CONDITIONAL until quotient certify. Order of slots:
  (1) fast C13 export (this plan), (2) verifier, (3) quotient
  `bnfcertify(bnf,1)` one attempt capped 3600 s — upgrades
  class-group label only, units uncertified; full certify
  is not re-run (EXIT:124 on record; longer is a Jason-level
  machine commitment). `C13_CERTIFY_MODE/RESULT` env plumbing
  already in exporter; RESULT must carry the label, no
  silent upgrade. If bnfisprincipal exponent vector e != 0
  for any S-prime generator: stop and diagnose (h_K != 1 or
  GRH data wrong) — a real possibility at C13, not a bug
  to patch around.
- bnfsunit cross-check (`C13_BNFSUNIT=1` default): S-class
  group trivial assert stays; it is also a GRH-conditional
  computation, label as such in log/STATUS.

## 6. Export, verifier, JSON traps

- Empty-vector guards: C13 `jvec/jmat/jstrvec` (lines
  139-142) are the *unguarded* versions that crashed C7
  after PASS mathematics. Port the guarded forms
  (`if(#v==0,"[]",...)`, 0-row matrix) for every JSON
  writer including sigJ* (already guarded in C13) and
  witjson branches. Self-test the writer on empty kerSigma
  shape before the run (kerSigmaDim=0 is the expected C13
  outcome if cond1 holds — the crash case is the success
  case).
- Additive export block `localRowsFast` keyed by prime
  string: gram, coordGens, betaCoords per place; verifier
  recomputes every local row by F2 dot product and checks
  isotropy + norm orthogonality from JSON (not exporter
  booleans). Witness family tags point/quadpair/divpoly/iso
  with square-cert data; cert itself exporter-asserted,
  row verifier-recomputed — flag text says exactly that,
  no silent upgrade. Verifier updated *before* the run's
  PASS is citable (C7 T3e lesson).
- RESULT line: append `fast=1 fast_calls=<n> isoUsed=<n>
  depUsed=<n>`; existing tokens unchanged. Missing RESULT =
  failure regardless of EXIT (GP exits 0 on syntax error).
  `total_ms` gettime arithmetic was negative at C7 (per-call
  reset); fix stage timing or drop the token, don't export
  nonsense.
- Definitions-load check (main stripped, Sage-env GP,
  `PATH=$HOME/miniforge3/envs/sage/bin:$PATH`) + anchor/paren
  verification after apply, before booking the CAS slot.
  GP traps: one-line function signatures, no `polgcd`,
  `idealpow` not `pr^k`, blocks inside `main`/`run_variant`
  braces, `p**negative` is float (Sage lesson, same family).

## 7. Run protocol and gates (one serialized CAS slot)

Pre-flight (main agent, same turn as launch): free memory,
sha256 of exporter, env (`C13_OUT`, `C13_CERTIFY_MODE=0` for
export run, `C13_BNFSUNIT=1`), PATH, timeout 3600, log
`drafts/pari_20261219_c13_selmer_fast1.log`, verifier in same
slot. Light pre-flight timings first (§3): idealstar
structure + 5 Gram calls at P2; abort/redesign thresholds
stated there.

Gates, in order, all logged:
1. Field/disc/index/sign asserts; clgp trivial, 12 units
   (GRH-labelled); ambient 45, valuation matrix triangular.
2. Fast setup: dims [27,18,12,12,8,12], pool/coord ranks
   full per place, nonsquare search success per component.
3. Norm rank 7. Md0=0 asserted before rank reporting.
4. Per place: point span, true-row span + global cumrank,
   isoUsed/depUsed; targets 12/8/5/5/3/5 or measured shortfall
   with stop-rule classification (§4).
5. M rank/ker reported; success = ker <= 10, isoUsed=0,
   d0 in ker, spot-checks pass. ker=3 expected, not asserted.
6. Sigma rankAug 27/27, cond1, g0ok reported (cond1 failure
   is a measurement routing to generator search, not a crash).
7. 269 audit + enlarged/minimal variants agree on ker/d0.
8. JSON written, verifier PASS, RESULT line complete;
   STATUS.md updated same turn with RESULT/EXIT, GRH label,
   isoUsed/depUsed, and next slot (quotient certify).

Failure routing: Gram/idealstar too slow -> §3 redesign, no
legacy fallback run; span stall with abundant certpass ->
restate expected local rank, escalate Family C cert (iii)
only with toy validation; ker > 10 with isoUsed=0 -> genuine
Selmer measurement, route to ker-psi/generator analysis,
do not re-run with wider families hoping for a smaller ker
(rows only shrink ker if certified; uncertified rows are
never accepted).

## Friction footer

Trouble (from C7, priced into this plan): per-candidate
`nfhilbert` burned three runs (1800 s timeout) before
coord+Gram; point-family widening resampled two disks while
FAIL text pointed at range size; iso-completion met spans
while adding 2/5 global rank and was briefly quotable as
progress; classify cap 2000 and unguarded `concat([])` each
failed a run *after* the mathematics was essentially done;
brief dimension s=1 was encoded as a hard assert before it
was a measurement.
Rules applied here: budget = call-count formula x measured
per-call price at target degree/ramification before launch,
with abort thresholds; local rows count only with named
Im-membership certificate + norm identity asserted +
global-rank acceptance, span always reported with cumrank;
per-place norm test sets with constraint-rank assert (fixed
cross-place sets are a review flag); search families state
the square-class region they can reach and pre-registered
widening/stop rules; JSON writers empty-guarded and
self-tested on the success shape; expected dimensions are
provenance-labelled reports, internal consistency is asserted.
