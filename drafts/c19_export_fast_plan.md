# C19 Selmer exporter: port C13 fast rows + true local rows

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Design/apply plan for
`drafts/c19_selmer_export.gp` (504 lines, legacy per-candidate
`nfhilbert`); main agent applies + runs serialized. Nothing
committed (Jason: uncommitted until both walls finished).
Source of truth for C19 numbers: `wall1_c19_selmer_pipeline.md`;
this file only ports the now-proven C7/C13 fast machinery onto
them and reprices every stage at deg 37.

## 0. Why, and what C7/C13 proved (measured, not extrapolated)

C7 fast16 PASS (rank 17, kerDim 1, sigma 15/15, cond1=1,
isoUsed=0, verifier PASS) and C13 fast3
(`pari_20261219_c13_selmer_fast3.log`):

    RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27
    cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1

Lessons that are load-bearing at C19, in order of cost paid:

- **v=2 Gram must never use `nfhilbert`.** C13 fast1 timed out
  EXIT:124 at 3600 s inside `setupFastPlaces` v=2 Gram
  (378 `nfhilbert` calls, e=25); a single timed call at P2 was
  still running when killed after >7 min. The replacement,
  `gram2NormImage(e)` (norm-image annihilator,
  `c13_v2_gram_fast.md`, toy-validated exact vs nfhilbert Gram
  at C7), built the C13 v=2 Gram in 31.4 s with **0**
  nfhilbert calls. At C19 e=37 the nfhilbert Gram would be
  39*40/2 = 780 calls — not a budget, a non-starter. Port
  `gram2NormImage` verbatim; it is already e-parametrised.
- Odd-place coord+Gram is cheap and scales: C13 odd setup
  3.2–9.4 s/place, 93 nfhilbert total, dims to 18, p to
  1.4e14. C19 has 32 odd components at p to P51 (~3.6e50);
  budget §3, spot-checks retained.
- Point betas do not reach targets (disk filtration; C7 v=2
  3/6, v=3 0/2). True rows (quad pairs + divisor polys,
  square certificates, **global**-rank acceptance) closed
  both C7 and C13 with isoUsed=0 depUsed=0. At C13 v=2
  needed divpoly m=3 and m=4 (6 accepted at m=4); v=3
  needed m=3,4,5. Plan C19 search as primary (§4), iso only
  as flagged same-run fallback.
- Brief dimensions are reports, not asserts: C13 brief ker 3,
  measured ker 2. C19 brief fake 6 gets the same treatment;
  acceptance is ker <= 16 (Exact-3 threshold t-3) with
  certified rows, d0 in ker, isoUsed=0.
- Classify cap 20000 (cap 2000 stopped C7 one row short);
  JSON writers empty-guarded (`concat([])` crashed C7 after
  PASS mathematics; empty kerSigma is the success shape).

## 1. C19 numbers (pinned; from `wall1_c19_selmer_pipeline.md`)

    K = Q[z]/(g38), g38 = z^37 + 4(z^36+...+1), sign (1,18)
    f = 1 + 4y + ... + 4y^37, genus 18, delta(D0) = -z
    S_fin = {2, 3, 433, 467, 22259, 393611657377, P51}
    P51 = 362510470041896853815854444840444253302767198698173
    splitting (e,f): 2:(37,1)  3:(1,1),(1,18)x2
      433:(2,1),(1,1),(1,2)x2,(1,3),(1,8),(1,19)
      467:(2,1),(1,3),(1,4),(1,11),(1,17)
      22259:(2,1),(1,1)x2,(1,2),(1,3),(1,28)
      393611657377:(2,1),(1,1),(1,2)x2,(1,13),(1,17)
      P51:(2,1),(1,1),(1,2),(1,4),(1,28)
    |S_K| = 1+3+7+5+6+6+5 = 33, ambient dim = 19+33 = 52
    norm rows 8 (sign + 7 valuations), expected rank 8
    local targets (dim Im delta_v): 18,2,6,4,5,5,4 = 44
    stacked M 52x52, expected rank 46, ker 6 (brief, unverified)
    fast dims dim K_v*/sq: v=2: 39 (=2t+1); odd: 6,14,10,12,12,10
    sigma localDim 39, rankAug gate 39/39, pi2 = z^19/2
    index 262144 = 2^18 (odd index part 1: no 269-style
      model-bad unramified prime; no enlarged-S variant owed)
    disc(g38) = 2^72*433*467*22259*393611657377*P51,
      field disc 2^36 * odd part
    h_K=1 GRH-CONDITIONAL (bnfinit 112.9 s, clgp trivial,
      18 units, regulator 7.529e26; bnfcertify never run,
      full certify not a plan at deg 37; quotient
      bnfcertify(bnf,1) one attempt capped 3600 s AFTER
      export, upgrades class-group label only)

Ambient pinned order (1-based `gens[1..52]`; pipeline §2
zero-based a0..a51 — its "a21..a52" label is one past the end,
do not copy it): gens[1]=-1, gens[2..19]=bnf.fu[1..18],
gens[20]=pi2=z^19/2, gens[21]=-1-z (f=1 prime above 3),
gens[22..52]=bnfisprincipal generators of the remaining 31
S-primes in S_fin/idealprimedec order. Every
`bnfisprincipal` exponent vector must be zero (GRH h_K=1
check); nonzero = stop and diagnose, never patch around.
D0: uD0 = 1/(1+z+...+z^36), -z = uD0 * pi2^2 asserted in
code before `bnfisunit` decomposition (C13 log shows the
identity print; make it an assert here), d0 in F2^52 with
support in first 19 coords.

Acceptance, strongest first: (i) d0 != 0, Md0=0 asserted
*before* any rank reporting; (ii) ker <= 16, isoUsed=0,
all rows certified — Exact-3 threshold met, GRH-labelled;
(iii) ker = 6 confirms brief. Sigma cond1/g0ok reported,
not asserted (cond1 failure routes to generator search).
Left-kernel dim = 52-rank reported with row provenance
(reciprocity dependencies identified from labels, C7/C13
precedent), not just counted.

## 2. What ports verbatim, what changes (C13 fast -> C19)

Base file is `drafts/c13_selmer_fast.gp` (1054 lines, the
fast3 PASS lineage), **not** the legacy
`c19_selmer_export.gp`: parametrise the C13 script by the
table below and write `drafts/c19_selmer_fast.gp`, keeping
the legacy file untouched as reference. Copy by fence
extraction + anchor asserts, verify anchor positions and
paren balance, not just definitions-load (C7 apply lessons).

| C13 literal | C19 form | Where |
|---|---|---|
| g deg 25, `fcurve` sum to 25 | g38 deg 37, sum to 37 | header/field |
| Sfin 6 primes | `[2,3,433,467,22259,393611657377,P51]` (7) | field |
| fast arrays `vector(6)` | `vector(#Sfin)` = 7 | FAST globals |
| fastDim `[27,18,12,12,8,12]` | `[39,6,14,10,12,12,10]`, computed `2t+1` / `2*#dec[vi]` | setupFastPlaces |
| amb 45 | 52 | rowFast, iso pool, M |
| targets `[12,8,5,5,3,5]` | `[18,2,6,4,5,5,4]`, computed `t-1` / `#dec[vi]-1` | local loop |
| pi2elt `Mod(x^13/2,g)`, gens[14] | `Mod(x^19/2,g)`, gens[20], valuation-1 assert | Block B, ambient |
| `idealpow(nf,P2fast,51)` | exponent `2e+1 = 75`, literal integer | Block B |
| `#bid2.cyc != 26` | `!= 38` (=2t), all entries even | Block B |
| `gram2NormImage(25)` | `gram2NormImage(37)`; basis rank 39, per-b image rank 38 asserted | setupFastPlaces vi=1 |
| norm rows 7 | 8 (sign + 7 valuations), rank-8 assert | norm matrix |
| norm test sets | v=2 `{-1,2,5}`; odd `{u_v,v}`, u_v least nonsquare unit: 3->2, 433->5, 467->2, 22259->2, 393611657377->5, P51->2 (computed, §9); constraint-rank assert 3 / 2 per place | isoComplete |
| sigma `(gens,45,13,...,14,...)` | `(gens, 52, 19, dec[1][1], 20, B, d0, d0coords)` | sigma call |
| disc/index/sign asserts | disc `2^36*433*467*22259*393611657377*P51`, index 262144, sign [1,18], 18 units | field |
| RESULT `c13_selmer ... GRH=1` | `c19_selmer rank= kerDim= sigma_rank=/39 cond1= g0ok= isoUsed= depUsed= GRH=1` | export |

Already general, copy verbatim from C13 fast: `coord2`,
`coordOdd`, `coordFast`, `pairCoord`, `gram2NormImage`,
`normGens2`, `oddPrimeSetup` (with §3 search), `rowFast`,
`betaFromCoeffs`, `quadDs`, `squareInQuad`,
`henselSquareCert`, `rowCode`, `assertTrueBeta`,
`trueRowSearch`, `isoCompleteCore`, `isoComplete`,
`sigStageFast`, spot-check block (odd places only — v=2
spot-check would call nfhilbert at P2; C13 already gates
`FAST_SPOT && vi > 1`, keep), isotropy asserts, empty-
guarded JSON writers.

Structural deltas vs C13: no 269 audit / enlarged-S variant
(odd index part 1); minimal-S cross-check (drop 3) kept:
delete gens[21] and the two other above-3 generator columns,
norm row v3, local v=3 rows -> 49 columns, rows norm 7 +
local 42, expected rank 43 ker 6, kernel = restriction of
primary. Both must agree on ker dim and d0.

## 3. Fast-place setup at deg 37: budget before launch

Call-count formula x measured price, per stage (agents.md).
Prices measured at C13 fast3; deg-37 extrapolation flagged.

- Field: nfinit sub-second (292 ms logged); bnfinit 112.9 s
  measured — the largest single fixed cost. `idealstar`
  structure built right after nfinit, before bnfinit, so a
  hang costs ~nothing (10 ms deg 13, 244 ms deg 25 logged;
  deg 37 unmeasured, expect <2 s; log line first).
- Ambient: 31 `bnfisprincipal` calls, incl. P51 and
  393611657377 components; C13's 31 principal gens completed
  in seconds total, but deg 37 / regulator 7.5e26 is
  unmeasured. Checkpoint generators to disk as produced,
  per-generator ms print (C13 log format), so a stall
  localises to one prime. `bnfisunit(uD0)` in rank 18
  likewise timed separately.
- v=2 Gram: `gram2NormImage(37)`, zero nfhilbert. Work:
  39 basis elements b, each ~76 norm generators
  (2e+2 at C13: ng=52), so ~2964 `coord2`/`ideallog`
  evaluations vs C13's 27*52=1404 in 31.4 s. Budget
  60–180 s; per-b ms print with stop/redesign threshold:
  if b idx=1 exceeds ~120 s, stop (truncate coords mod
  P2^75 / reduce norm-gen list) rather than booking a
  second timeout. Gates: basis coord rank 39, every b
  image rank 38, ker dim 1, Gram symmetric rank 39.
- Odd places: 3 nfhilbert per component x 32 components =
  96 calls (C13: 93 calls, odd setup total ~32 s). Largest
  p is P51 (~3.6e50) at deg 37 — per-call price unmeasured
  there; C7 odd setup was 384 ms total at p to 3e16 deg 13,
  C13 ~5–9 s/place at p to 1.4e14 deg 25. Budget minutes,
  per-place ms + FASTCALLS prints; if one place exceeds
  ~300 s, stop and redesign that place's Gram (norm-image
  annihilator generalises to odd components) instead of
  letting the slot burn.
- Spot-checks: first accepted beta per odd place, 3 row
  entries vs direct nfhilbert: <= 6 places x 3 x 7 = 126
  calls worst case (433, 7 comps). Keep ON (only end-to-end
  coord/Gram = pairing check at deg 37); spot-check first
  *true* row at any place with no accepted point row
  (C7 v=3 lesson). No v=2 spot-check (nfhilbert at P2).
- Sigma: zero nfhilbert in fast mode; localDim 39.
- `coordOdd` norm-Legendre is correct for even f — do not
  "fix" it. Nonsquare search family `1+a*x+b*x^2`,
  a,b in 0..10, verified at C7 (f<=10) and C13 (f<=17);
  C19 has f=18,19,28 components. Pre-registered ladder:
  0..10 -> 0..30 -> add `c*x^3` term, hard error naming
  (p,e,f) if exhausted; never widen silently mid-run.
- Candidate square filter: no `valuation(fy,p)!=0` filter
  (kills infinity disk); rational-unit `issquareQp`. At odd
  v, Legendre test on `f(y0) mod v` only (deg-37 f(y0)
  astronomically large for |y0|>=2; at P51 one powmod with
  51-digit modulus). Avoid y0 = -38/111 mod v at ramified
  odd v (double root, pipeline §5); compute residue in
  script per p, do not hardcode.

## 4. True-row search at C19 targets (the span question)

Assume C7/C13 behaviour scales: point span a small fraction
of target at v=2 (target 18, largest yet), some odd places
possibly 0 (v=3 target 2 with f=18 components — C7 v=3
point rows were identically zero). Order per place: point
loop -> `trueRowSearch` (Family Q then C, global-rank
acceptance, reserve/depUsed logged) -> iso-completion
same-run fallback only, flag ALGEBRAIC-B2a, `isoUsed>0`
means ker not citable as Selmer dim without further
argument.

- Family Q at every place: P=(y-a)^2-d*b^2, d over
  nonsquare classes (v=2: [5,-1,-5,2,10,-2,-10]; odd v:
  `quadDs(p)=[u,p,u*p]`), a,b denominator 4 at v=2,
  integer shells at large odd p (denominator-p rationals
  explode U,V). Certificate `squareInQuad` exact at any p;
  norm-square pre-filter first, coordFast only on cert-pass.
  Beta = (-1)^m P(theta), m=2, sign pinned, norm identity
  asserted per accepted row.
- Family C: monic integer P, m=3,4 at v=2 (Hensel cert
  8^m <= 4096 trials; C13 v=2 closed at m=4), m<=6 at v=3
  (3^6=729; C13 v=3 closed at m=5 — allow m=6 here from
  the start, target is only 2 but components are f=18).
  At p>=433 Hensel s-search is p^m — impossible; default
  Family Q only at odd bad places (targets 6/4/5/5/4;
  C13 large-p places reached target on point rows alone,
  C7 large prime 3/3). Escalation if a large-p place stalls
  with abundant Q certpass: factorisation-based square cert
  in Q_p[y]/(P) (per-factor valuation/Legendre, P separable
  mod p), specified + toy-validated before use, never
  improvised in the run.
- Budgets: classify cap 20000 per place; radius shells
  logged per (place,d,m): tried/normpass/certpass/
  zerocoord/accepted/reserve (C13 fast3 log format).
  coordFast at deg 37 is the per-candidate cost driver
  (ideallog at v=2, nfmodpr at odd v); C13 true-row search
  fit inside a 442 s total run — budget C19 search at
  ~2–3x that and log per-place wall time so the next
  curve's budget is measured, not guessed.
- Stop rules: cap hit or abundant certpass with no
  global-rank increase => Im restriction rank < target is
  a measurement; report span + cumrank + ker as-is, do not
  iso-fill phantom rows to reach brief 6, no second
  family-search slot without a new family idea.
- Rank accounting (report, don't assert): norm 8; local
  increments sum to 38 if ker=6 (44 rows, 6 dependencies).
  Log block cumranks + row provenance (point/quad/div/iso,
  witness) incrementally; span without cumrank is not
  progress.

## 5. GRH labelling and slot order (unchanged obligations)

Every class/unit/principality claim GRH-CONDITIONAL until
quotient certify; RESULT carries `GRH=1`, no silent upgrade.
Slot order: (1) this fast export, (2) verifier, (3) quotient
`bnfcertify(bnf,1)` one attempt capped 3600 s after export
(class-group label only; units uncertified; full certify
never — deg 37, and C13 full certify EXIT:124 on record).
`bnfsunit` S-class trivial assert stays, GRH-labelled.
269-style audit not owed (odd index 1); minimal-S agreement
is the cross-check instead.

## 6. Export, verifier, JSON traps

- Empty-guarded writers ported from C13 fast (jvec/jmat/
  sigJ*/witjson); self-test on empty kerSigma shape before
  the run — cond1 success is exactly that shape.
- Export `drafts/c19_selmer_fast_export.json`: matrix 52x52
  with row labels `[norm_sign, norm_2, norm_3, norm_433,
  norm_467, norm_22259, norm_393611657377, norm_P51,
  loc2_1..18, loc3_1..2, loc433_1..6, loc467_1..4,
  loc22259_1..5, loc393_1..5, locP51_1..4]`, kernelBasis
  52x(kerDim) with d0 first column, basisLeftInv, ambient
  generator coeffs as [num,den] decimal strings (P51-scale
  coefficients overflow JSON numbers), additive
  `localRowsFast` block keyed by prime string (gram,
  coordGens, betaCoords) so the verifier recomputes every
  local row by F2 dot product and checks isotropy + norm
  orthogonality from JSON, not exporter booleans. Witness
  tags point/quadpair/divpoly/iso; square cert
  exporter-asserted, row verifier-recomputed — flag text
  says exactly that. Verifier updated before PASS is
  citable (C7 T3e lesson); strip any JSON header line
  before feeding the verifier (C7 verifier EXIT:2 lesson)
  or fix the writer to emit pure JSON — prefer the latter.
- RESULT line complete or the run failed, regardless of
  EXIT (GP exits 0 on syntax error). Fix stage timing
  (gettime per-call reset gave negative total_ms at C7/C13)
  or drop the token; do not export nonsense.
- Definitions-load check (main stripped, Sage-env GP,
  `PATH=$HOME/miniforge3/envs/sage/bin:$PATH`) + anchor/paren
  verification after apply, before booking the CAS slot.
  GP traps: one-line signatures, no `polgcd`, `idealpow`
  not `pr^k`, no blocks inside main braces, `p**negative`
  is float.

## 7. Run protocol and gates (one serialized CAS slot)

Pre-flight same turn as launch: free memory, sha256 of
`c19_selmer_fast.gp`, PATH, timeout 3600, log
`drafts/pari_20261219_c19_selmer_fast1.log`, verifier in
same slot. No separate Gram timing probe needed at v=2
(norm-image method already priced, §3 stop threshold
in-run); odd-place per-place ms prints are the probe.

Gates, in order, all logged:
1. idealstar structure line; field disc/index/sign asserts;
   bnfinit clgp trivial, 18 units (GRH-labelled).
2. Ambient 52, per-generator ms, exponent vectors zero,
   valuation triangularity, bnfsunit S-class trivial.
3. Fast setup dims [39,6,14,10,12,12,10]; v=2 Gram gates
   (basis 39 / image 38 / symmetric rank 39, 0 nfhilbert);
   odd coord ranks full, nonsquare search success.
4. Norm rank 8. Md0=0 before rank reporting.
5. Per place point span, true-row span + cumrank,
   isoUsed/depUsed; targets 18/2/6/4/5/5/4 or measured
   shortfall with stop-rule classification.
6. M rank/ker reported; success ker <= 16, isoUsed=0,
   d0 in ker, spot-checks pass. ker=6 expected, not asserted.
7. Sigma rankAug 39/39, cond1, g0ok reported.
8. Minimal-S agrees on ker/d0. JSON written, verifier
   PASS, RESULT complete; STATUS.md updated same turn with
   RESULT/EXIT, GRH label, isoUsed/depUsed, next slot
   (quotient certify).

Failure routing: v=2 Gram slow -> §3 truncation redesign,
never nfhilbert fallback; odd place slow -> norm-image
Gram for that place; span stall with abundant certpass ->
restate local rank, escalate Family C cert only with toy
validation; ker > 16 with isoUsed=0 -> genuine Selmer
measurement, route to ker-psi/generator analysis (threshold
failure is data, cf. C13 ker 2 vs brief 3 in the other
direction); `bnfisprincipal e != 0` -> GRH class data
wrong, escalate, ambient design reopens.

## 8. Reproduction of norm-test units (§2)

```python
for p in [3,433,467,22259,393611657377,
          362510470041896853815854444840444253302767198698173]:
    u = 2
    while pow(u,(p-1)//2,p) != p-1: u += 1
    print(p, u)   # 2 5 2 2 5 2
```

## Friction footer

Trouble priced into this plan: C13 fast1 burned a 3600 s
slot on an unmeasured per-call nfhilbert price at e=25
(single call >7 min when killed) because the C13 plan's
pre-flight timing probe was skipped at launch; C7 burned
three runs on per-candidate nfhilbert, point-family
widening on two disks, iso rows adding 2/5 rank, classify
cap and empty-concat crashes after the mathematics passed;
brief dims encoded as asserts (C13 ker measured 2 vs brief
3); pipeline §2 ambient labels run one past the end
(a21..a52 for 31 generators).
Rules applied here: budget = call-count x measured price
at target degree/ramification before launch, with in-run
stop thresholds and per-stage heartbeat prints so a timeout
returns localisation, not silence; v=2 Gram only via
norm-image annihilator with rank gates, nfhilbert at P2
banned outright; local rows count only with named
Im-membership certificate + norm identity + global-rank
acceptance, span always with cumrank; per-place norm test
sets computed and constraint-rank asserted; expected dims
are provenance-labelled reports, internal consistency
asserted; generator index labels derived from count
arithmetic in the plan, not copied from prose.
