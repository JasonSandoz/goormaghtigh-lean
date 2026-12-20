# C13 generator search — Mumford divisor sieve design

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Light sympy only (§4 sieve-prime
counts, <10 s). Design only: no generator is claimed found, no
rank is claimed. Uncommitted until both walls finished.
Context: `drafts/mw_generators_rank_gt1.md` §§1,3,6,7 (finite-index
target, export schema), `drafts/wall1_c13_selmer_pipeline.md`
(S set, ambient 45, d0, expected ker dim 3),
`drafts/wall1_c13_field_data.md`, `drafts/c13_selmer_export.gp`
(script drafted, not yet run; bnfcertify C13 still owns CAS).

## 0. Headline

1. **Target is 2 extra independent classes, or 0.** Expected
   `s = dim Sel^(2) = 3`, `D0` gives rank `r >= 1`, `J(Q)[2] = 0`.
   Cassels–Tate: `dim Sha[2] = s - r` with alternating
   nondegenerate pairing on `Sha[2]` (mod divisible part), so
   `s - r` is even and `r in {1, 3}`. Either rank 1 (D0 alone is
   finite index; Coleman rows from D0 log suffice, no search
   needed) or rank 3 (need exactly 2 more independent classes;
   then `Sha[2] = 0` and `H = <D0, D1, D2>` is finite index).
   There is no "find 1 and stop" outcome: 1 extra class proves
   `r >= 2`, hence `r = 3` by the parity statement above
   (labelled theory), but `<D0, D1>` is still infinite index and
   its annihilator rows would be false data for C1
   (`mw_generators_rank_gt1.md` §1).
   Correction to that file §3.3: with `ker(CT) = im(J(Q)/2J(Q))`
   of dimension `r`, `rank(CT matrix) = s - r`, not `r`. At
   `s = 3`: CT rank 2 means `r = 1` (search unnecessary), CT
   rank 0 means `r = 3` (search must succeed eventually).
   Also CT is **not** the product of local Hilbert symbols
   `(alpha, beta)_v` over `v in S` — that product is 1 by
   reciprocity for Selmer classes. Computing CT needs Fisher's
   local-symbol formulas with divisor choices, or Magma. It is a
   timeboxed gate (§7 G1), not a cheap F2 computation.
2. **Search object:** monic Mumford `u in Z[y]`, `2 <= d = deg u
   <= 12 = g`, coefficient height `H = max |c_i|`, `c_0 != 0`,
   such that `delta(D) = (-1)^d u(theta)` (theta a root of
   `f`, §1) lies in a target Selmer coset (§2) and `v^2 = f
   mod u` is solvable. Sieve first by Legendre conditions at
   auxiliary primes (§4): each condition halves the box, ~4
   conditions checked per candidate on average via a target-mask
   decision tree, exact verification only for survivors (§5).
   Height-first staging (§6): `H = 1` all `d` is 0.8M candidates;
   `H = 2` all `d` is 305M; beyond that `d` must be capped.
   A compiled sieve (gcc present) is required; Python loops are
   2–3 orders too slow at `H = 2`.
3. **Honest expectation:** generator height is unknown and
   unbounded by anything in repo (unit regulator of K is
   `1.98e13`; MW regulator unknown). Failure at budget `H`
   proves nothing about Sha. The search is a heuristic with
   pre-registered budgets and an escalation gate (CT/Fisher,
   S-unit lattice stage, Magma/Jason decision), never a
   completeness claim.

## 1. Model, descent map, normalisation (pinned)

Curve `C13: X^2 = f(y)`, `f = 1 + 4y + ... + 4y^25`, genus 12.
`theta = 1/z`, `z` root of `g26 = z^25 + 4(z^24+...+1)`,
`K = Q[z]/(g26) = Q[theta]/(f)`, degree 25, signature (1,12).
Known rational points: `inf`, `(X,y) = (1,0), (-1,0)` only
(`f(0) = 1`, `f(-1) = -3` not a square). `D0 = [(1,0) - inf]`,
`delta(D0) = -theta = -z mod squares` (pipeline §3; note
`-theta` and `-z` differ by `z^2`, a square).

For a reduced divisor `D = sum P_j - d*inf`, Mumford pair
`(u, v)`, `u` monic degree `d`, roots `y_j = y(P_j)`,
`v(y_j) = X_j`, `u | v^2 - f`:

    delta(D) = prod_j (y_j - theta) = (-1)^d u(theta)   in K*/K*2
    N(delta(D)) = prod_j f(y_j) / 4^d = Res(f, u) / 4^d

(second identity: `Res(f,u) = 4^d prod_k u(theta_k)` over the
25 conjugates, and `N((-1)^d) = (-1)^d` since deg K is odd;
check `d = 1, u = y`: `N(-theta) = N(-z) = 4`? No:
`N(z) = -4`, `N(-z) = 4`, and `f(0)/4 = 1/4`. Discrepancy is
the square factor: `delta(D0) = -theta` exactly, while `-z =
-theta * z^2`; norms differ by `N(z)^2 = 16`, `4 = 16 * 1/4`.
Exact representative matters for §5 coords, square class does
not. Pin: export uses `delta = (-1)^d u(theta)`; calibration
test §5.3 must reproduce exported `d0` coords from `u = y`.)

`mw_generators_rank_gt1.md` §3.2 writes `delta(D) = -u(z)`;
that is the `d = 1` case in the reciprocal variable. General
form in `z`: with `U(z) = z^d u(1/z)` (reciprocal polynomial,
`U(0) = 1`), `u(theta) = U(z)/z^d`, so
`delta(D) = (-1)^d U(z)/z^d`, and mod squares
`delta(D) = (-1)^d z^d U(z)`. The exact form `(-1)^d U(z)/z^d`
is what §5 feeds to PARI. Do not mix the two in one script.

Restrictions that lose nothing for coset-finding:
- `c_0 = u(0) != 0`: if `u(0) = 0` then `D = +-D0 + D'` with
  `deg D' = d-1` and `delta(D) = d0 * delta(D')`; `D'` represents
  the same coset mod `<d0>` at smaller degree. Search coset
  representatives, not all classes.
- `d >= 2`: `d = 1` is rational-point search (§6 stage A),
  `d = 0` is the identity. `d <= 12`: reduced representatives.
- `u in Z[y]` first (integral divisor); rational coefficients
  with common denominator `m` are stage D (§6). A generator
  whose every reduced representative has denominators is missed
  until stage D; record this in every RESULT line.
- Repeated roots allowed by sieve; exact stage decides
  (`u | v^2 - f` with multiplicity is the correct condition).

## 2. Targets: six coset representatives

Input: `drafts/c13_selmer_export.json` when it lands (kernel
basis 45 x k, one column `d0`; expected `k = 3`). Let the other
basis columns be `alpha2, alpha3` (ambient F2 coords). Targets:

    T = {alpha2, alpha3, alpha2+alpha3} x {0, d0}     (6 classes)

First generator: any `D` with `delta(D)` coords in `T`.
Second: any `D` with coords outside `span{d0, delta(D1)}`
(4 classes remain). Exact-verify **all** survivors of a stage
before rerunning: one stage may contain both generators.
If `k != 3` (pipeline §6 allows 4..10): targets become all
kernel classes outside `span{d0}` resp. outside span of found;
needed count `k - 1`; CT parity argument adjusts to
`r = s mod 2` step 2. Script must read `k` from export, not
hardcode 3, and refuse to run if `d0` column is unidentified.

Consistency checks on export before searching (stop if fail):
- `d0 != 0`, `M d0 = 0` (pipeline assertions, re-verify in
  driver from JSON, cheap F2).
- Coord of `a13 = z^13/2` (the `P2` generator, `v_{P2}(a13)=1`)
  is 0 in every kernel column: `v_{P2}(delta(D)) = -2d` is even
  (§1, `U(0)=1` so `U(z)` is a `P2`-unit, `v_{P2}(z)=2`), and
  local condition at 2 forces
  even valuation for every Selmer class. A nonzero coord means
  basis/order mismatch in export, not a search target.
- 269 audit outcome recorded (pipeline §1.1): sieve (§4) uses
  only the alpha **elements** in `K*/K*2`, so enlarged-S vs
  tasked-S changes coords (§5) but not sieve target bits, as
  long as alpha representatives are the same square classes.
  If audit is still open, search may proceed but export of
  found generators stays labelled pending-audit.

Alpha element evaluation without huge integers: alpha coords
`b in F2^45`, alpha `= prod a_i^{b_i}` with `a_i` ambient
generators (coeffs exported as [num,den] string pairs, power
basis in `z`). For sieve prime `ell` (§4) evaluate each
`a_i` mod `ell` at `z = r^{-1}` from coeffs mod `ell`
(denominators inverted mod `ell`; choose `ell` dividing no
denominator), then `alpha_lambda = prod a_i(r^{-1})^{b_i} mod
ell`. Never form alpha exactly: coeffs at the `1.4e14` prime
generator are large and 45-fold products are pointless.

## 3. Why not test coords first

`mw_generators_rank_gt1.md` §3.2 orders tests "(i) F2 coords,
cheap kill; (ii) v-existence". For C13 (i) is not cheap per
candidate: coords of `u(theta)` require ideal factorisation of
`(delta)` in degree-25 K plus `bnfisunit` decomposition
(regulator `1.98e13`) — PARI seconds-scale, against a box of
`10^8`. The sieve in §4 is the cheap kill; coords are exact
stage (§5) for survivors only. Likewise norm-square test
`Res(f,u)` a square: resultant per candidate is too expensive
in the inner loop; it is implied for true generators and
checked exactly for survivors.

## 4. Legendre sieve at auxiliary primes

Choose auxiliary prime `ell notin S_fin u {269}`, `ell` odd,
`f mod ell` has a root `r` (then `r != 0` since `f(0)=1`;
`r` simple since `ell ∤ disc(f)`), and `ell` divides no
denominator of any ambient generator coeff. Prime ideal
`lambda | ell` with `theta = r mod lambda`, residue field
`F_ell`. Alpha is an S-unit, hence a unit at lambda, and
`alpha_lambda != 0 mod ell` by the denominator condition.
If `delta(D) = alpha` in `K*/K*2` then `delta(D)/alpha` is a
square in `K`, so at lambda either `v_lambda(u(theta)) >= 2`
(in particular `u(r) = 0 mod ell`, inconclusive) or

    legendre(u(r), ell) = legendre((-1)^d * alpha_lambda, ell).

Sieve rule per condition `(ell, r)`: compute `u(r) mod ell`
(Horner, `d` steps, intermediates `< ell*r + H`); if `0`, mask
unchanged (unknown — treating it as failure would falsely
reject a true generator with probability `~sum 1/ell` over
conditions, 10–20% at the sizes below); else intersect target
mask with precomputed mask of targets whose prescribed sign
matches. Prune when mask empty. Expected conditions checked
per candidate: target count 6 halves per condition in
expectation, so ~3–4 Horner evaluations, independent of total
condition count `k`. False-survivor expectation
`~ 6N / 2^k * prod(1 + 1/ell)` for box size `N`; take
`k = 64` (expected false survivors `< 10^-10` at `N = 3e8`;
extra conditions cost nothing except on near-survivors).

Availability (computed this session, sympy `factor_list` mod p,
`f` as §1): roots of `f mod ell` are sparse — Galois/Frobenius
average 1 root per prime, many primes none. Primes `< 1000`,
`ell != 269`, with at least one root: 109 primes, 172 root
conditions total. First: 7,13,17,19,23(x3),31,37,41,43,47,59,
61,67,71(x2),73(x2),79,97,101,109,131(x3),139,151,157,163,
167(x2),173(x2),179,181,191(x5),199. `k = 64` conditions are
available below `ell = 1000` with room to spare after
denominator exclusions; order conditions by decreasing `ell`
(smaller unknown-pass probability `1/ell` first; benchmark
may override). Prescribed sign depends on `d` parity only
through `legendre(-1, ell)`; store base sign per
(target, condition), adjust in sieve by `d` parity.

Optional stronger conditions at S primes, if export coords
give them: at each ramified odd `p in S_fin` the `e=2,f=1`
prime `P` has `theta = r0 mod P`, `r0` inverse of double root
`z0` (pipeline §1: `z0 = -20698, -134709501, -398870247,
5416976360521` mod the four ramified primes). Prescribed
`v_P(delta)` parity is alpha's coord of that prime's ambient
generator. Parity 1 forces `u(r0) = 0 mod p`: one Horner
evaluation mod `p` (128-bit mults at `p = 1.4e14`) with pass
probability `1/p` — put such conditions first, they can kill
the box in one evaluation. Parity 0 gives only
`u(r0) != 0 or v_P >= 2`: treat `u(r0)=0` as unknown-pass,
weak filter, include after auxiliary conditions. Same at the
`f=1` prime above 3. Which case occurs is unknown until
export lands; `d0` has parity 0 at all odd S primes
(`(z) = P2^2`), other alphas unconstrained a priori. Script
must branch on export data, not assume either case.
At `P2`: no condition (valuation always even, §2 check).

## 5. Exact verification of survivors

Survivors expected: true generators plus ~0 false. Per
survivor `(d, coeffs, target mask)`, in order:

1. **v-existence.** Factor `u` over Q (PARI `polfactor`).
   For each irreducible factor `u_i`: `f mod u_i` must be a
   square in stem field `Q[y]/(u_i)`; construct `v_i` with
   `v_i^2 = f mod u_i`, CRT to `v mod u`, `deg v < d`.
   Verify `u | v^2 - f` exactly in Python fractions — this
   identity is the certificate, independent of how `v` was
   found. PARI square-test in number field (`nfissquare`?)
   is **unverified API**: toy-test on `u = y` (`f mod y = 1`,
   `v = 1`) and `u = y^2` (`v = 1 + 2y`, §5.3) before trusting;
   fallback Sage hyperelliptic Jacobian arithmetic once Sage
   install lands, or solve `v` coefficients via factor-wise
   Hensel from roots mod auxiliary primes. Repeated-factor
   `u`: CRT over prime powers, derivative condition included
   automatically by exact divisibility check.
2. **Delta coords.** GP stage: `delta = (-1)^d * U(z)/z^d`
   as element of K (polmod in `z`), `idealfactor` of principal
   ideal `(delta)`: assert every prime outside `S_K` has even
   exponent (else survivor is not S-unit class: sieve false
   positive or alpha mismatch — record, discard); S-prime
   exponent parities give coords on `a13..a44`; divide out
   S-generators to a unit, `bnfisunit` gives torsion + unit
   coords `a0..a12` mod 2. Compare 45-bit vector against
   target mask and independence vs `d0` and previously found.
   Cost per survivor: ideal factorisation in degree 25 —
   seconds-scale worst case, irrelevant at survivor counts.
   `bnfisunit` exponent order `[units..., torsion]` per
   C13 export script toy tests; re-assert shape in GP stage.
3. **Calibration (run before any search stage).**
   `u = y`: `v = 1`, coords must equal exported `d0`.
   `u = y^2`: `v = 1+2y` (`(1+2y)^2 = 1+4y mod y^2 = f mod y^2`),
   class `2D0` or `0`, coords must be 0. `u = y(y-2)`:
   coords must equal `d0 + delta([P_2 - inf])` if `f(2)` were
   a square — it is not assumed; use only as coords-code test
   if v-stage passes, else skip. Sieve self-test: plant
   arbitrary `u0` in box, set target signs from `u0` itself,
   sieve must return `u0` (tests mask/Horner/sign plumbing
   without Selmer input).
4. **Export** per `mw_generators_rank_gt1.md` §6 schema:
   `mumford_u`, `mumford_v` coeff lists, `descent_coords_F2`,
   `found_by: "mumford-sieve H=.. d=.. m=.. stage=.."`,
   sieve condition list hash, Selmer export hash,
   `finite_index_cert` updated only when count reaches `s`,
   `index_p_part` for `p = 3` stays `UNKNOWN` (saturation is
   separate, mw §4; 2-saturation is free at count `s`).
   Generator found is exact data (u, v, divisibility, coords
   recomputed from export basis); only its interpretation as
   finite-index basis inherits Wall 1 flags (bnfcertify,
   B2a/B2b, 269 audit).

## 6. Enumeration stages and budgets

Box sizes `(2H+1)^d` (c0 != 0 removes fraction `1/(2H+1)`,
ignored): H=1: d=12 → 531441, sum d=2..12 ≈ 0.8M.
H=2: d=12 → 244M, sum ≈ 305M. H=3: d=10 → 282M, d=11 →
2.0B, d=12 → 13.8B (excluded). H=5: d=8 → 214M. H=10:
d=6 → 85M, d=7 → 1.8B (excluded). H=20: d=5 → 116M.
H=50: d=4 → 104M. H=100: d=3 → 8.1M; d=2, H=7000 → 196M.

Height-first staging (find small-height generator early
whatever its degree; each stage cumulative box ≤ ~3e8):

    stage A  d=1 point search: y=a/b, height <= 1e6,
             f(a/b) square via modular sieve on numerator;
             expected none beyond y=0; hours cap, exact
             record of bound searched (mw §3.1).
    stage B1 H=1, d=2..12            (~0.8M, seconds)
    stage B2 H=2, d=2..12            (~305M)
    stage C1 H=3, d=2..10            (~330M)
    stage C2 H=5, d=3..8; H=10, d=3..6; H=20, d=3..5;
             H=50, d=3..4; H=200, d=2..3; H=7000, d=2
             (each <= ~2e8; d=2..3 large-H covers quadratic/
             cubic points of moderate height)
    stage D  denominators m=2..8: u = U/m, U integer leading
             coeff m, |coeffs of U| <= H*m, gcd(m, all coeffs
             of U) = 1 (unique representation), H=1,2,
             d capped so cumulative box <= 3e8 per m.
             Sieve sign adjusts: legendre(U(r)) prescribed =
             legendre(m) * legendre((-1)^d alpha_lambda),
             ell ∤ m required. Exact stage unchanged (u
             rational, v rational, divisibility over Q).
    stage E  (only if B–D exhausted and CT/Magma unavailable)
             S-unit exponent search: w = alpha * s^2, s in
             S-unit group, exponents of 12 fundamental units
             in [-1,1] (3^12 = 531k) x S-prime exponents mod 2
             fixed by target coords; test w in span{1,theta,
             ..,theta^d} with leading coeff +-1 via modular
             coords mod auxiliary ell (Gray-code update of
             w mod ell in F_ell[theta]/(f), O(25^2) per step
             naive — needs C and benchmarking; E=2 is 244M
             steps, likely infeasible). Heuristic, completeness
             only in exponent box. Design detail owed before
             staffing; do not improvise in driver.

Throughput unknown until benchmark: inner loop per candidate
~3–4 Horner evaluations (d steps each, mod-ell division per
step, Legendre table lookup). At d~8 that is ~30 divisions;
305M candidates is plausibly minutes to tens of minutes
single-thread C, hours in numpy batches, infeasible in pure
Python loops. **Benchmark gate:** stage B1 plus synthetic
1e7-candidate box first, measure candidates/sec, then set
stage budgets from measurement, total search wall budget
pre-registered by main agent (suggest <= 2h for B2+C1
combined before escalation review). Resource discipline:
1 thread, `nice -n 10`, while bnfcertify/Lean own the machine
(4 CPUs, 7.8 GiB; agents.md one heavy job at a time — sieve
is CPU-heavy and counts); up to 4 threads only when machine
idle and main agent approves, splitting by `c_{d-1}` value
into per-thread survivor files, deterministic merge.
Checkpoint per (stage, d, c_{d-1} chunk): survivors JSONL
append + progress line (candidates done, rate, ETA from
measured rate only). Resume must not re-scan or skip chunks;
chunk id in every survivor record.

Kill/escalation criteria, pre-registered:
- 2 independent generators found: stop, export §5.4, Coleman
  genCount=3 pipeline proceeds (mw §7 step 3).
- 1 found: continue stages (rank 3 known modulo labelled CT
  parity; second generator still required). Raise budget
  priority: existence is now certain, height is the only issue.
- B–D exhausted, none found: evidence for `r = 1` or large
  height, **not** proof. Escalate: CT via Fisher formulas or
  Magma access decision (Jason), stage E design, or Stoll
  bypass gate `dim ker sigma` (mw §5) — in that order.
  Do not export annihilator rows from `<D0>` alone unless
  `r = 1` is certified by CT/Magma, and do not claim Sha.

## 7. Script shape (future files, not created here)

Driver `drafts/c13_gen_search.py` (Python + generated C):
- Args: `--selmer-json --stage {A,B1,B2,C1,C2,D,E}
  --H --dmax --m --threads 1 --out survivors.jsonl
  --checkpoint file --self-test --benchmark`.
- Prep (Python): parse/validate export (§2 checks), build
  targets, choose sieve conditions (§4: factor `f mod ell`
  via sympy for ell < 1000, denominator exclusions, alpha
  evaluations mod ell, S-prime parity conditions from coords),
  emit C source with embedded tables (ell, r, legendre table
  or Euler criterion for large p, target masks per d parity),
  compile `gcc -O3`, run chunks, collect survivors.
- C sieve: odometer over coeffs in [-H,H]^d, c0 != 0;
  per candidate mask decision tree (§4); survivor output
  coeffs + mask + chunk id. No allocation in inner loop;
  memory O(k + survivors).
- Exact stage: generated GP script (polfactor, idealfactor,
  bnfisunit; ends `quit;`, timeout, RESULT line) + Python
  fractions divisibility check; writes generator JSON (§5.4)
  or discard record with reason per survivor.
- Every run: provenance header (script sha256, Selmer export
  sha256, stage parameters, sieve conditions hash, tool
  versions), RESULT line with candidates scanned / survivors /
  generators found / budget status
  (`EXHAUSTED-BUDGET` is not `NONE-EXIST`), friction footer.
  Self-test (§5.3) must pass in same run before search stages;
  `--benchmark` reports candidates/sec on synthetic box.

Gates in order: G0 Selmer export lands + §2 checks pass.
G1 timeboxed CT attempt (Fisher/Magma) — if `r = 1` certified,
search cancelled, Coleman proceeds with D0 only; if `r = 3`
certified, search budget priority raised. G2 self-test +
benchmark. G3 stages B1, B2. G4 exact-verify, independence.
G5 stages C, D as budget allows. G6 escalation review (§6).
C19 analogue (5 extra classes, d <= 18, box `(2H+1)^18`:
H=1 alone 387M) does not start until C13 cost/height outcome
measured (mw §7 step 5); C13 H=2 box is the scaling datum.

## 8. Sources

- Repo: `drafts/mw_generators_rank_gt1.md` §§1–7 (finite-index
  target, saturation, Stoll bypass, export schema; CT rank
  correction §0.1 above), `drafts/wall1_c13_selmer_pipeline.md`
  §§1–6 (S, splitting, ambient, d0, 269), 
  `drafts/wall1_c13_field_data.md` (field, regulator context),
  `drafts/rank_lower_bound_c7.md` (D0 non-square, J[2]=0).
- Fisher, Cassels–Tate pairing / visualisation for
  hyperelliptic 2-descent (CT computation route, G1);
  Stoll, Chabauty without the Mordell-Weil group (bypass,
  mw §5). Magma `TwoDescent`/`RankBounds` as escalation.
- Light computation this session: sympy 1.12, `factor_list`
  of `f mod ell` for ell < 1000 (109 primes with roots, 172
  conditions; §4), box-size arithmetic (§6). No CAS search run.

## Friction footer

- Slowed by: normalisation sign/variable confusion inherited
  from mw §3.2 (`-u(z)` vs `(-1)^d u(theta)` vs reciprocal
  form) — §1 pins all three and the calibration test, but a
  brief stating delta formula in the export's own variable
  would have saved the derivation. CT statement in mw §3.3
  (`r = rank of pairing`) is backwards at s=3 and its
  "nfhilbert machinery" computability is wrong (reciprocity
  kills the naive product); §0.1 corrects both, main agent
  should patch mw file at integration.
- Guessed: expected `s = 3` (brief fake dim, export not yet
  run), generator height within H<=2 box (no evidence either
  way), sieve throughput (benchmark gate G2 exists precisely
  because candidates/sec is unmeasured), PARI `nfissquare`
  API existence (toy-test mandated §5.1), S-prime parity
  pattern of unknown alphas (§4 branches on export data).
- Rule that would help: search-design briefs state target
  count derivation (s, r range, CT parity) and height budget
  up front, and pipeline exports include alpha element
  evaluations or denominator data needed by downstream sieve
  design; here both had to be reconstructed from mw/pipeline
  drafts, and denominator exclusions cannot be finalised
  until export coeffs exist.
