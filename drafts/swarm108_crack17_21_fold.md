# swarm108 crack17–21 + mumford_gap fold (light audit, 2026-12-21)

Scope: read-only audit of `drafts/crack17.py` … `crack21.py`, `drafts/mumford_gap.py`.
No git/Lean/GHA/heavy CAS run; nothing re-executed except two pure-`Fraction`
exact-division checks (below). Memory at audit ~168 MiB available, so no
`orbit_coords`/`mumford_gap` import (sympy) was attempted: kernel coords and
span ranks are audited as claims, not recomputed.

Headline: known span in the GRH-conditional computed 2-Selmer kernel at the
three hard slices moved **t17 3/5 → 4/5, t18 9/11 → 10/11, C19 4/6 → 5/6**
(gap 2/2/2 → 1/1/1), via ternary Mumford `u` hits. Every file's own ceiling
is `delta_paid=0, closes=0, GRH labels whole`: span in a GRH-conditional
kernel is not independence in `J(Q)⊗Q`, not saturation, not cond2, not
Coleman, not delta_class. Nothing here closes a slice.

## Per file: RESULT/EXIT on record, span before/after, ceiling

"On record" = preserved in repo files (docstring/log/md). Grep of
`drafts/*.md`, top-level `*.md`, `drafts/*.log` found **no** mention of
crack17–21 or mumford_gap: results for crack17/18/19 and mumford_gap exist,
if at all, only in swarm reports outside the repo. Only crack20/21 embed
their Result in the docstring.

| file | RESULT/EXIT on record | span before → after (t17/t18/C19) | ceiling |
|---|---|---|---|
| mumford_gap.py | none in repo (no embedded Result, no log) | orbit-only 3/5, 9/11, **3/6** (gap 2/2/3, pre-D14) → no recorded change | delta_paid=0 closes=0 GRH whole (docstring + RESULT format) |
| crack17.py | none in repo | 3/5, 9/11, 4/6 → unchanged by design (Coleman logs, no new divisor) | delta_paid=0 closes=0 grh=1, candidate annihilator only |
| crack18.py | none in repo (`__pycache__/crack18…pyc` 19:58 only) | 3/5, 9/11, 4/6 → no recorded gain; crack19/20 context still quotes these bases | delta_paid=0 closes=0 grh=1 |
| crack19.py | no RESULT line in repo (`__pycache__` 20:04); gap 2→1 at C19 claimed in swarm report | 3/5, 9/11, 4/6 → claimed C19 **5/6**; t17/t18 unchanged per crack20/21 bases | delta_paid=0 closes=0 grh_labels_whole=1 |
| crack20.py | **Result 2026-12-21 (EXIT:0, 80.5s)** embedded in docstring | 3/5, 9/11, 4/6 → C19 **5/6** (gap 2→1); t17/t18 no raising hit | delta_paid=0 closes=0 grh=1 |
| crack21.py | **Result 2026-12-21 (EXIT:0, 81.6s)** embedded in docstring | 3/5, 9/11, 5/6 → t17 **4/5**, t18 **10/11**, C19 5/6 (gap 1/1/1) | delta_paid=0 closes=0 grh=1 |

### mumford_gap.py (v-first + deg2/3/4/5 boxes, 8 gap slices)
- Search as coded: v-first factorisation (sparse `c·y^k+d`, quadratics
  coeffs ∈[-1,1], linears ∈[-3,3]); deg2 box |a|,|b|≤200; deg3 box ≤16;
  deg4 box ≤8; deg5 box ≤3 (`BOX2..5 = 200/16/8/3`). Hits scored by
  local-coordinate span vs orbit span; exact division asserted.
- **Diff-claim discrepancy:** crack19's docstring summarises this as
  "degree-2 box |a|,|b|<=120, degree-3 box |coeffs|<=8 and degree-4 box
  |coeffs|<=5" — stale/understated vs the code (200/16/8, plus deg5≤3).
  Code is the stronger claim; quote code boxes.
- Verified: machinery is load-bearing — crack19/20/21 import its `Slice`,
  `remainder_mod_monic`, `norm_in_algebra`, and their EXIT:0 runs assert
  base spans 3/5, 9/11, 4/6 (5/6 in crack21) through it. Claimed only:
  that its own boxes produced no span-raising hit (no RESULT preserved;
  inferred from later bases quoting orbit+D14 only, which does not strictly
  exclude an un-adjoined mumford hit at t10–t16).

### crack17.py (Sage MW Coleman logs of orbit generators, trace)
- Design: K1 t7/p3 log(D0) valuations vs banked export; K2 t8 trace
  log(D3), mod-3 log rank 2/2, annihilator gate a0=1; K3 t17/p7 prec-3
  log(D0) feasibility (reported, not asserted). Exit 0 iff K1∧K2.
- Verified: nothing — no outcome on record, so K1/K2/K3 status is unknown
  from repo files. Claimed in-docstring only: `algorithm='teichmuller'`
  silently gave wrong D3 trace valuations vs default Frobenius (friction
  note, presumably from a run whose RESULT was not preserved).
- Ceiling even on full success: known-span log matrix / candidate
  annihilator only; vanishing on the gap quotient = saturation +
  delta_class. Span unchanged. **Action owed: preserve/re-run RESULT** —
  this is the only Coleman-log route for the new crack19–21 generators,
  and its feasibility is currently unrecorded.

### crack18.py (small-v factorisation, non-cyclotomic u)
- Search: dense v deg≤4, half-integer v=w/2 deg≤3, sparse trinomial
  k≤8, at t17/18/19 (+t7 calibration, span must stay 1/1); PARI factor,
  exact remainder + mutation control, bases asserted 3/5, 9/11, 4/6.
- Verified: nothing on record. No contradiction with later hits: crack20's
  C19 hit has v deg 6 with coeffs to −34, crack21's t17 hit v deg 15 —
  both outside crack18's v boxes, so a crack18 no-hit is consistent.
- Claimed only: any no-hit/gain outcome. If it ran EXIT:0, its RESULT
  (new_u counts, span_after) needs preserving; until then "small-v box
  exhausted" is an unrecorded claim.

### crack19.py (ternary u deg 5..12 exhaustive) — gap 2→1 claim
- Claim (swarm report, not in repo): C19 gap 2→1. Audit: **consistent and
  in fact entailed** — crack20's C19 hit `u=y^7−y^6−1` is ternary deg 7,
  c0=−1, squarely inside crack19's stated exhaustive space, and crack20
  (EXIT:0) scores it raising 4→5 with coords [1,1,1,1,1,1]. So if crack19
  ran to completion with a sound screen, it necessarily found this class;
  crack20 is a rediscovery (its own friction note admits the overlap).
  Attribution of the C19 gain to crack19 vs crack20 is bookkeeping, not
  mathematics — but only crack20's RESULT is preserved.
- Screen soundness as coded: norm-QR mod p (10 primes 101..149) is a
  necessary condition; survivors get exact norm + square test, separability
  check, PARI `nfeltissquare`+`nfbasistoalg` v-reconstruction with CRT,
  exact division asserted, calibration orbit u recovered non-raising,
  mutation f17+2y norm 683 nonsquare. No unsound filter spotted.
- Verified by me: exact division for the C19 hit (below). Not verified:
  crack19's own tested/hits/raising counts, t17/t18 absence (only implied
  by crack20/21 bases and crack21's deg13–16 hits being the t17/t18 gain).

### crack20.py (sparse u to genus) — EXIT:0, 80.5s on record
- Spaces: trinomial a,b∈[-8,8]\{0}; quadrinomial coeffs ∈[-3,3]\{0};
  sparse ternary deg≥13 exactly 4 nonzero lower coeffs; deg 5..g.
- Result: C19 hit above, span 4→5/6, sigma rank enlarged 5; t17/t18 no
  raising hit (t18 Phi_9 calibration recovered, 5 hits all in span).
- Verified by me: `u | v^2 − f_19` exact over Q for
  u=[−1,0,0,0,0,0,−1,1], v=[−29,−24,−18,−14,−10,−8,−34] (pure Fraction
  remainder = 0). Claimed only: kernel coords [1,1,1,1,1,1], span/sigma
  ranks (need orbit_coords; not recomputed under memory cap), irreducibility
  of u, t17/t18 absence counts.

### crack21.py (ternary u deg 13..16 exhaustive, MITM screen) — EXIT:0, 81.6s
- 42,515,280 candidates/t, 127,545,840 total; simple-bad-root MITM screen
  (18 primes 101..191) → crack19 norm screen → exact norm → v-reconstruction
  → exact division → span vs augmented base (orbit+D14+crack20 at C19,
  asserted 3/5, 9/11, 5/6). Self-tests: MITM vs brute force deg6, Phi_9 and
  crack20-u survival, batch-det vs exact norm, mutation 683.
- Result: t17 hit deg16 u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1],
  coords [1,1,0,0,1], span 3→4/5, sigma rank 4; t18 20 hits, 2 raising
  (deg14, deg15 u given, same new direction), span 9→10/11, sigma rank 10;
  C19 no ternary hit deg13..16, stays 5/6. All hard slices gap exactly 1.
- Verified by me: `u | v^2 − f_17` exact for the t17 hit with
  v=[3,2,−2,−2,0,0,−2,−2,2,4,0,−4,0,2,−2,−4]. **Not verifiable from
  record:** t18 raising hits — docstring gives u and coords but no v, so
  exact division cannot be checked without re-running reconstruction.
  Claimed only: all coords/ranks, hit counts, C19 absence.
- Screen audit: simple-root refinement is correctly stated (plain root
  avoidance invalid, v may have denominators; multiple bad roots allowed,
  superset allowance loses no hit). No unsound filter spotted.

## Verified vs claimed, whole
- Verified independently here: exact Mumford division for crack20 C19 and
  crack21 t17 hits; internal consistency of span arithmetic and of the
  crack19⊃crack20-hit overlap; mumford_gap box sizes from code.
- Claimed (EXIT:0 embedded, not recomputed): crack20/21 coords, span and
  sigma ranks, absence counts, t18 hits. Claimed (no repo record at all):
  mumford_gap, crack17, crack18 outcomes; crack19 RESULT counts.
- Standing caveats on every span number: ambient kernel is
  GRH-conditional; mumford_gap notes isoUsed t17=2, t19=1, so kerDimUpper
  gaps are larger there — "gap 1" is vs computed kerDim, not a proved
  rank bound. Saturation (gap→0) would still owe independence, enlarged
  cond2, Coleman true-annihilator, delta_class.

## Cheapest next search
1. **Ternary deg 17 (t18) and deg 17–18 (C19)** — the only unsearched
   ternary degrees ≤g (t17 ternary is now exhaustive deg5..16, deg<5
   covered by mumford boxes). Reuse crack21 MITM verbatim with
   `DEGREES=[17]`/`[17,18]`, bases updated to 10/11 and 5/6 with crack21
   hit coords adjoined; candidate counts 2·3^16≈86M (t18),
   2·3^16+2·3^17≈258M (C19), same ~1e-4 screen survival — order of the
   crack21 81.6s run, light. This is the cheapest possible gap 1→0 test.
2. Before that, near-free bookkeeping: re-run scoring-only reconstruction
   for crack21's two t18 u to record v (makes the t18 gain independently
   checkable), and preserve RESULT lines for mumford_gap/crack17/18/19
   (re-run or recover from swarm reports) — crack17's K1–K3 outcome gates
   Coleman logs for all new generators.
3. If ternary deg17/18 is empty: next box is |coeff|=2 sparse/dense
   deg≥13 (t17 first, since its ternary space is closed), or enlarged
   quadrinomial coefficients — strictly more expensive per candidate than
   (1), and absence there is still not a height bound.

Friction footer: three of six files (mumford_gap, crack17, crack18) plus
crack19's RESULT left no outcome in the repo — docstring-embedded Results
(crack20/21) are the only auditable record, and crack21 still omits v for
its t18 hits. Rule: every swarm script run ends with its RESULT/EXIT line
pasted into its own docstring (u **and** v for every raising hit), and
sibling-search overlap is checked before novelty is quoted (crack20 hit ⊂
crack19 space; crack19's mumford_gap box summary was stale vs code).
Span claims must state (degree, coefficient) box, base adjoined, and
GRH/isoUsed caveat — "gap 1" alone overclaims.
