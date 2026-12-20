# Port fast local rows to `selmer_export_general.gp`

Date: 2026-12-19. FOCUS H2 swarm 4/10, disjoint scope: this file
only. No Lean, no git, no heavy CAS run. This is the exact port
spec for taking the coord+Gram fast path now living in
`drafts/c7_selmer_export.gp` (Blocks A–F of
`drafts/c7_fast_exporter_code.md`, design
`drafts/selmer_local_rows_fast.md`) into
`drafts/selmer_export_general.gp`, so Branch A / Zone-3 runs
(t = 4,5,6,8,9,10,11,12,14,15,16,17,18; t = 20/21 are closed by
height+sweep and must not be queued) do not pay per-candidate
`nfhilbert`. Nothing here changes the exported matrix values or
schema v2 shape; it changes how local rows and the σ pairing are
computed, plus additive provenance.

## 0. Evidence the port is worth doing (C7, measured)

From `drafts/pari_20261219_c7_selmer_fast3.log` / `fast4.log`
(fast path applied to the per-t C7 script):

- `idealstar` structure at 𝔓₂: **10 ms**, `cyc` = fourteen 2's.
- Fast place setup: v=2 dim 15, 9.9 s, 121 `nfhilbert` calls
  (Gram calibration); v=3 dim 6, 66 ms; v=17 dim 6, 71 ms;
  v=P (30337082355658157) dim 8, 299 ms. Total 151 calls,
  ~10 s, vs legacy beta stage that timed out at 1800 s still at
  v=2 span 2/6 (per-candidate `nfhilbert`, minutes per candidate
  at deg 13 ramified 𝔓₂).
- Spot-check v=2 against legacy `nfhilbert` rows: OK.
- **But:** beta span at v=2 still stalls at **3/6** even with the
  widened candidate families (`RESULT c7_selmer FAIL beta span
  short`). Fast rows make the search cheap; they do not make the
  span reach target. Candidate-family/span mathematics is a
  separate open problem (see §6) and this port must not be sold
  as closing it. What the port buys: every future run reaches
  the span question in seconds instead of timing out inside
  `nfhilbert`, and σ pairing becomes free.

## 1. What generalises, what is C7-hardcoded

Copy Blocks A–F from the C7 script, replacing every hardcoded
constant:

| C7 literal | General form | Where |
|---|---|---|
| `vector(4)` fast arrays | allocated in `main` as `vector(#Sfin)` after S is known; helpers only index them | FAST globals |
| `fastDim = [15,6,6,8]` | `fastDim[1] = 2t+1`; odd `fastDim[vi] = 2*#dec[vi]` | `setupFastPlaces` |
| `18` in `rowFast`/`fastCoordGens` | `ambientDim` | `rowFast`, setup |
| `for(vi=1,4,...)` | `for(vi=1,#Sfin,...)`; `vi==1` is v=2 (S sorted, asserted `Sfin[1]==2`) | setup, local loop |
| `pi2elt = Mod(x^7/2,g)` | `Mod(x^t/2, g)`, valuation-1 assert kept | Block B |
| `idealpow(nf,P2fast,27)` | exponent `2*deg+1 = 4t-1` (e = deg = 2t−1, modulus 𝔓₂^{2e+1}); write the literal integer computed from `t`, **not** `P2fast.e` in-expression (parse trap recorded in C7 code doc) | Block B |
| `#bid2.cyc != 14`, sum over 14 | `#bid2.cyc != 2t`, all entries even | Block B |
| `#reps != 15` | `#reps != 2t+1` | setup v=2 |
| `targets = [6,2,2,3]` | already general: `targets[vi] = if(Sfin[vi]==2, t-1, #dec[vi]-1)` (general line 435) — keep | local loop |
| `gram2/gram3/gram17/gramP`, `betaCoords2/...` JSON keys | keyed objects by prime string: `"gram":{"2":...,"3":...}`, same for `coordGens`, `betaCoords` (§5) | `fastJson` |
| `FAST = 1` literal | env `SELMER_FAST` (§2) | globals |
| `gens[8]` = π₂, piIdx literal | already general: `sigStage(..., dec[1][1], t+1, ...)` (line 554); `sigStageFast` takes same args | σ call |

Already general in the C7 fast code, copy verbatim: `coord2`,
`coordOdd`, `coordFast`, `pairCoord`, `gramFromReps`,
`oddPrimeSetup` (with §4 search widening), `sigStageFast`
(bundle indices 1..19 identical to `sigStage`, so `sigJson`
untouched), spot-check block, isotropy asserts in coord form.

One efficiency fix while porting: C7 local loop computes
`cbeta = coordFast(vi,beta)` and then `rowFast(vi,beta)`
recomputes the same coordinates. Port as
`rowFastCoord(vi, cbeta)` taking the cached vector; keep
`rowFast(vi,beta)` only as a one-line wrapper if wanted.

## 2. Mode flag (env, not literal)

```
SELMER_FAST       0 = legacy nfhilbert everywhere
                  1 = fast odd places only, legacy v=2 rows + legacy sigma
                  2 = fast everywhere incl. sigma (default after toy gate)
SELMER_FAST_SPOT  1 = spot-check first selected beta per place
                  against legacy nfhilbert (default 1 until t=8 pilot
                  passes, then default 0; never remove the code path)
```

Mode 1 exists for exactly one contingency: `idealstar` structure
cost unmeasured at deg up to 35 (t=18; deg 41 t=21 is closed, do
not queue). Structure is built early (Block B, right after
`nf = nfinit(g)`, before `bnfinit`) so a hang costs ~nothing and
the log shows `fast idealstar structure_ms=` before any expensive
stage; there is no catchable GP timeout, so this placement is
load-bearing, not cosmetic. If structure_ms at some t is
minutes-scale, that t runs mode 1 and the fact is logged in
STATUS same turn; odd places (where large-prime `nfhilbert`
lives) stay fast either way. Never silently mix modes within a
place; mode is exported (§5) and in RESULT tokens.

Header env documentation in the general script gains both flags;
friction footer gains the port note. `SELMER_CAND_MAX` interaction:
candidate count no longer multiplies `nfhilbert` cost in fast
mode, only `coordFast` cost (one `ideallog` at v=2,
`idealval`/`nfmodpr`/norm-Legendre at odd v) — raising
`SELMER_CAND_MAX` becomes cheap and is the first lever on span
shortfall, before any redesign.

## 3. Anchors in `selmer_export_general.gp` (620 lines, current)

Apply by fence extraction + anchor asserts (rule from C7 apply),
never hand-transcription. Insert/replace:

1. **Helpers (Block A)** after `sigJson` definition ends
   (~line 292), before `main() = {` (line 294). Globals
   `FAST/FAST_SPOT/FASTCALLS/bid2/pi2elt/P2fast` declared here;
   per-place arrays (`fastDim/fastG/fastCoordGens/fastMs/
   fastBetaCoords/oddPi`) declared as `0` here and allocated
   `vector(#Sfin)` in main once S is fixed (helpers must not
   assume #Sfin at definition time).
2. **Block B** immediately after `nf = nfinit(g);` in main
   (field section, before `bnf = bnfinit(g)`): if `FAST==2`,
   build `P2fast = idealprimedec(nf,2)[1]`, `pi2elt`,
   `bid2 = idealstar(...)`, cyc shape assert, structure_ms
   print. Note: general script computes `dec` later from S;
   Block B must not depend on `dec`/`Sfin` — `idealprimedec(nf,2)`
   standalone is fine, and setup later asserts
   `dec[1][1] == P2fast`-equivalent (same prime: e=deg, f=1,
   asserted already at line ~368).
3. **Block C** after `stage("ambient basis");` (~line 402):
   allocate per-place arrays, `setupFastPlaces()` honouring
   mode (mode 1: skip vi=1), `stage("fast places")`.
   Setup needs `gens` (ambient basis) for `fastCoordGens` —
   hence after ambient basis, not with Block B.
4. **Local loop replacement** lines 434–471
   (`targets` … end of `for(vi...)`): fast branch computes
   `cbeta`/`row` by dot product, isotropy by `pairCoord`,
   spot-check first selected beta per place (3 row entries vs
   legacy, `FASTCALLS += #prs` per entry); legacy branch is
   the current body verbatim. Witness recording, labels,
   `spandims`, stage prints unchanged. `fastBetaCoords[vi]`
   filled from selected betas' coords (dim × span matrix;
   empty-span places export `[]`, guard the `jmat` 0-row case).
5. **σ call** line 554: `sig = if(FAST==2, sigStageFast(...),
   sigStage(...))` with identical argument list
   `(gens, ambientDim, t, dec[1][1], t+1, B, d0, d0coords)`.
6. **JSON**: add `"localRowsFast": fastJson()` sibling after
   `"stollSigma"` (~line 609); provenance flags string gains
   `; local rows fast mode <m>, Gram calibrated by nfhilbert on
   reps, extended by bilinearity` (mode 0: omit block or export
   `{"mode":0}` — pick `{"mode":0}`, verifier-friendly).
7. **RESULT line**: append ` fast=<mode> fast_calls=<FASTCALLS>`
   tokens; existing tokens unchanged (parsers key on them).

Definitions-load check after applying (strip `main();`/`quit;`,
load, expect clean) before any CAS slot is booked — GP exits 0
on syntax error, missing RESULT is the signal.

## 4. Mandatory companion fixes (same patch, all modes)

These bugs are in the general script today and the fast path
exposes them; porting without them re-imports known failures:

1. **Valuation filter kills the infinity disk** (line 450):
   `if(valuation(fy,p)!=0, next)` discards every fractional
   candidate with v_p(f(y0)) ≠ 0 — exactly the y0 = a/4, a/16
   families that carry the missing v=2 span directions at C7.
   Delete the filter; `issquareQp(fy,p)` (even valuation + unit
   square class) is the sole gate, all places.
2. **`issquareQp` wrong on rational unit part** (lines 120–127):
   `u%8==1` and `kronecker(u,p)` assume u integral. Replace with
   the C7 fixed form verbatim:
   p=2: `((numerator(u)%8)*lift(Mod(denominator(u),8)^-1))%8==1`;
   odd: `kronecker(numerator(u)*denominator(u),p)==1`.
   Toy-test on rational inputs before production (square-filter
   toy rule). Witness `squareCertificate` JSON text updates to
   "even valuation and unit square class (issquareQp)" — current
   text claims valuation 0, which becomes false.
3. **Candidate families at v=2** (lines 133–139): current
   general `candidates(2)` is integers + k/2, k/4 only — the
   thin even-integer disk that stalls span at 2–3. Port C7
   families verbatim: E (even integers, d0 anchor), U
   (2/(2k+1), 2(2k+1) twists), I4 ((8k+5)/4 infinity disk),
   I16 ((8k+1)/16 with odd-denominator twists), then the
   a/b, a/(4b) sweep as backstop. Odd-p candidates unchanged.
   Per-family span prints: log family tag on each accepted beta
   (`v=2 fam=I4 beta y0=... span=n/target`) so a short family
   is visible in the log, and FAIL message names families
   searched. (C7 evidence: E+U+I4 reached 3/6; whether I16 /
   a/b backstop closes 6/6 is exactly what cheap fast search
   now lets us measure — record per-family span as data.)
4. **`oddPrimeSetup` nonsquare search widening**: C7 search
   `1+a*x+b*x^2`, a,b ≤ 10 worked at p=3,17,P but is not
   guaranteed at larger f (Branch A split primes, f up to
   deg). Deterministic widening, in order, asserting
   `coordOdd == [0,1]`: (i) `1+a*x+b*x^2` a,b ≤ 10;
   (ii) basis monomials `1+x^i`, `2+x^i`, i < deg;
   (iii) `1+sum(i=1,deg-1, ((a*i*i+a+i)%p)*x^i)`, a ≤ 200.
   Failure after (iii) is a loud error naming p, e, f — never
   a silent fallback. Note `coordOdd` itself is correct for
   even f: Legendre in k_𝔭 via `kronecker(lift(norm(r)),p)`
   since `N(u)^{(p-1)/2} = u^{(p^f-1)/2}`; do not "fix" it to
   a Z-lift kronecker (wrong for f>1) and do not use
   `r^((p^f-1)/2)` comparisons against 1 as the coord (equal
   information, slower, sign conventions differ).

## 5. Export / verifier impact

- `kernelCert.localMatrix`, `localWitnesses`, `betaSpanDims`,
  `stollSigma`: shape and values unchanged if coords are right.
  Schema v2 consumers and Lean instantiation untouched.
- New additive block, keyed by prime (general S is not
  [2,3,17,P]):
  ```
  "localRowsFast": {"mode": m, "coordDims": [...per Sfin order...],
    "setupMs": [...], "nfhilbertCalls": FASTCALLS,
    "gram": {"<p>": G_v, ...},
    "coordGens": {"<p>": dim x ambientDim, ...},
    "betaCoords": {"<p>": dim x span, ...},
    "flags": "coords+Gram THEORY-BRIDGE-B2a; Gram calibrated by
      nfhilbert on reps, extended by bilinearity; rows
      verifier-recomputable from gram+coordGens+betaCoords"}
  ```
  Mode 1: v=2 entries absent/`null`, stated in flags. Mode 0:
  `{"mode":0}` only.
- `drafts/generic_selmer_verifier.py` gains (same patch series,
  before first fast production export is cited): if
  `localRowsFast.mode > 0`, recompute every local row as
  `coordGens[p]^T · gram[p] · betaCoords[p][:,k]` over F2 and
  compare against `localMatrix` local rows in label order;
  check Gram symmetry, coordDims formula (2t+1 at 2,
  2·#dec at odd — verifier recomputes #dec from betaSpanDims
  targets: odd target = #dec−1), isotropy
  `betaCoords^T G betaCoords = 0`. Mismatch = verifier FAIL,
  export not citable. This makes the fast path auditable in
  Python without rerunning PARI.

## 6. Budget (state before launch, per CAS budget rule)

`nfhilbert` calls, fast mode 2, once per run:

- v=2 Gram: upper triangle of (2t+1)² ≈ 2t² calls at 𝔓₂
  (t=8: 145; t=18: 703) + 1 symmetry spot-check.
- Odd places: 3 calls per prime above v (2×2 Gram upper
  triangle), Σ over S odd primes — tens of calls.
- Spot-checks: ≤ 3·#prs per place, once.
- σ stage: **zero** (coords only; legacy was up to
  ~(ambient+6t)² calls at 𝔓₂, the second timeout risk).

Per-call price at 𝔓₂ measured at C7: Gram 121 calls / 9.9 s
≈ 80 ms/call at deg 13. Extrapolation to deg 35 (t=18) is
unmeasured — first t≥14 run logs `setup_ms` per place and that
number, not this spec, prices later runs. Per-candidate cost
after setup: one `coordFast` (ideallog at v=2; idealval +
nfmodpr + norm-Legendre at odd v) + F2 dot products — candidate
scan is no longer the risk stage. Remaining export cost:
`bnfinit`/ambient/`bnfsunit`/certify-mode, already measured
and small at C7 scale.

Explicitly not bought by this port: beta span reaching target
(C7 stalls 3/6 fast; span mathematics — candidate families,
slice restriction Σ₃, maximal-isotropic completion Patch B —
is separate work), class-group certification, Coleman input.
A fast run that FAILs span in 30 s is a success of this port
and data for that work; a legacy run that times out is neither.

## 7. Validation gates (in order, none skippable)

1. **Definitions-load** clean after apply (§3).
2. **Toy t=3 three-mode diff**: `SELMER_T=3 SELMER_THRESHOLD=1
   SELMER_EXPECTED_KER=1` (threshold default t−3=0 cannot pass
   at t=3 — header already warns; do not "fix" by weakening
   the assert), modes 0/1/2: identical `localMatrix`,
   `stollSigma` matrices, kerDim 1; Gram symmetric; isotropy
   asserts pass; verifier recomputes rows from fast block.
   Light GP, minutes. Any diff stops the port.
3. **C7 via general script** (`SELMER_T=7`, S default must
   reproduce [2,3,17,P] — assert in log, else pass `SELMER_S`
   explicitly and record why): mode 2 + spot-check; compare
   against per-t C7 fast log stage-for-stage (setup dims
   15/6/6/8, calls ≈151+spot, span behaviour identical —
   including FAIL at 3/6 if that is still the state; identical
   failure is a pass for the port, different failure is not).
4. **t=4/t=5 exploratory** (Zone-3, zero-slack): mode 2,
   spot-check on; ker vs threshold t−3 recorded either way.
5. **t=8 Branch A pilot**: mode 2, spot-check on; this is the
   first production consumer. Gates: spans = targets
   (7 at v=2, #dec−1 odd), ker ≤ 5 threshold, σ rankAug
   17/17, cond1/g0ok exported, verifier PASS incl. fast-block
   recomputation. Only after t=8 may `SELMER_FAST_SPOT`
   default flip to 0.
6. Later t in CAS-queue order; per-place `setup_ms` logged
   every run; mode-1 fallback per §2 if idealstar structure
   blows up at some deg — recorded, not silent.

Failure handling: any gate mismatch ⇒ that t reverts to mode 0
for production export, fast output kept as diagnostic, STATUS
same turn. Never ship a matrix from a path that failed its
spot-check; never mix modes within a place.

## Friction footer

- Trouble: fast path was built and measured inside the per-t C7
  script, while every future run (Branch A t=8 pilot first)
  goes through the general exporter, which still has
  per-candidate `nfhilbert`, the valuation filter that kills
  the infinity disk, the rational-unit `issquareQp` bug, and
  thin v=2 candidates — four known defects waiting to be
  re-hit at larger degree, where each is more expensive.
  C7-hardcoded constants (4 places, dim 15, exponent 27,
  gram2/3/17/P keys) made the fast code look non-portable when
  every one is a formula in t/#Sfin/#dec.
- Rule: a speed/correctness fix proven in a per-t script is
  ported to the general exporter in the same swarm, with a
  literal→formula table for every hardcoded constant and the
  companion bug fixes named as mandatory, not optional;
  validation is toy three-mode diff → calibration t identical
  behaviour (including identical failure) → first production
  t, spot-check on until that passes. Budget stated as
  call-count formula × measured per-call price before launch.
- Expected effect: Branch A/Zone-3 Selmer runs price in
  seconds-to-minutes of setup + cheap scan; span shortfall
  becomes measurable data per family instead of a timeout;
  σ pairing cost disappears from the risk register.
