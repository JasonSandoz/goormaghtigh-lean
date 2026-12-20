# C19 generator search — Mumford divisor sieve design

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Light sympy only (§4 sieve-prime
counts, <30 s). Design only: no generator is claimed found, no
rank is claimed. Uncommitted until both walls finished.
Context: `drafts/c13_generator_search_design.md` (shared sieve
mechanics; this file is the C19 delta, not a copy),
`drafts/mw_generators_rank_gt1.md` §§1,3,4,6,7,
`drafts/cassels_tate_target.md` §§0–1,5 (parity target, CT
corrections), `drafts/stoll_bypass_design.md` §0 (parallel gate),
`drafts/wall1_c19_selmer_pipeline.md` (S set, ambient 52,
expected ker dim 6), `drafts/c19_selmer_export.gp` (drafted,
not yet run).

## 0. Headline

1. **Target is up to 5 extra independent classes; parity does
   not reduce the search count, only the uncertainty.**
   Expected `s = dim Sel^(2) = 6`, `D0` gives `r >= 1`,
   `J(Q)[2] = 0`. Cassels–Tate parity (labelled bridge CT2,
   `cassels_tate_target.md` §0.3): `s - r` even, so
   `r in {2,4,6}` — note `r = 1` is already excluded, unlike
   C13. Coleman rows need a finite-index `H`, i.e. `r`
   independent classes total. Outcomes by extra classes found
   `k` (beyond `D0`):
   - `k = 1`: `r >= 2`, no conclusion (`r` could be 2, 4, 6).
     `H = <D0,D1>` finite index iff `r = 2`, unknown.
   - `k = 3`: `r >= 4`, so `r in {4,6}`; done iff `r = 4`.
   - `k = 4`: `r >= 5`, hence `r = 6` by parity — but
     rank-5 `H` is still infinite index; **the 5th class is
     still required** for annihilator rows. Parity certifies
     existence, it does not supply the class.
   - `k = 5`: `r = 6`, `Sha[2] = 0`, `H` finite index, done
     unconditionally of CT2.
   So the search must be staffed for 5 classes unless CT
   (`rho = s - r`: `rho = 4` ⇒ `r = 2`, 1 extra suffices;
   `rho = 2` ⇒ `r = 4`, 3 extra) or Stoll collapses the
   target first. Conversely `k = 1` or `3` plus a CT value
   meeting it (`k + 1 = s - rho`) also closes. Never export
   rows from `H` of rank `< r` certified: C1 would be false
   (`mw_generators_rank_gt1.md` §1).
2. **Everything is GRH-conditional one level deeper than C13.**
   C19 `bnfinit` (112.9 s) gives trivial class group, 18 units,
   regulator `7.529...e26`, GRH-conditional; `bnfcertify` C19
   not run (C13 certify still owns the CAS queue, and C19 is
   degree 37 / rank 18 — do not assume it finishes). Hence
   fake = true, ambient completeness, unit basis, and the
   descent coordinates of any found generator all inherit the
   GRH label. A found `(u,v)` pair itself is exact data
   (§5); only its independence/finite-index interpretation
   is conditional. Export flags must say so verbatim.
3. **Box scaling is the binding constraint, worse than C13 in
   both dimensions.** Genus `g = 18`, Mumford degree `d <= 18`.
   `H = 1, d = 2..18` alone is 581M candidates (d = 18 term
   387M), already ~2x the C13 `H = 2` stage; `H = 2` is only
   affordable capped at `d <= 12` (305M, same box as C13).
   A generator whose reduced representative needs `d >= 13`
   and `H >= 2` is outside every affordable box in §6.
   Per-candidate cost also grows: 62 targets (§2) need ~6–7
   sieve conditions checked on average vs ~3–4 at C13, and
   Horner length up to 18 vs 12 — roughly 3x the modular
   divisions per candidate. **Do not start C19 search until
   C13 stage cost and found-height outcome are measured**
   (mw §7 step 5; C13 design §7 G3–G4). If C13 generators
   appear at `H <= 2`, C19 staging below is plausible; if
   C13 exhausts `H = 2` empty, C19 blind search is the wrong
   spend — CT/Stoll/Magma first (§7).

## 1. Model, descent map, normalisation (pinned, as C13 §1)

Curve `C19: X^2 = f(y)`, `f = 1 + 4y + ... + 4y^37`, genus 18.
`theta = 1/z`, `z` root of `g38 = z^37 + 4(z^36+...+1)`,
`K = Q[z]/(g38) = Q[theta]/(f)`, degree 37, signature (1,18),
unit rank 18. Field disc `2^36*433*467*22259*393611657377*P51`,
`P51 = 362510470041896853815854444840444253302767198698173`,
index `2^18` (pipeline §0; field-data draft's pre-PARI
feasibility assessment is superseded by the bnfinit log).
Known rational points: `inf`, `(X,y) = (1,0), (-1,0)` only
(`f(0) = 1`, `f(-1) = -3`). `D0 = [(1,0) - inf]`,
`delta(D0) = -theta = -z mod squares`.

Descent formula, exact representative, and reciprocal form
exactly as C13 design §1 with `d <= 18`, degree 37:
`delta(D) = (-1)^d u(theta) = (-1)^d U(z)/z^d`,
`U(z) = z^d u(1/z)`, `N(delta(D)) = Res(f,u)/4^d` up to the
square factor discussed there. Calibration `u = y` must
reproduce exported `d0`; `u = y^2`, `v = 1+2y` must give
coords 0. Do not re-derive or alter the convention per curve:
one driver, `t` a parameter (§7).

Restrictions as C13 §1: `c_0 = u(0) != 0` (coset reps mod
`<d0>`), `2 <= d <= 18`, `u in Z[y]` first, denominators
stage D. One C19-specific caution: reduced representatives
of a generic class have `d` near `g = 18` (image of `Sym^d`
is a proper subvariety for `d << g`), so low-`d` stages are
searching special classes only. This is a heuristic ordering
bet — small height *and* small degree — with no completeness
content; record it in every RESULT line. The `H = 1` stages
at `d = 17, 18` (§6) are the only stages touching generic
degree, which is why they are kept despite their size.

## 2. Targets: 62 classes, 31 cosets

Input: `drafts/c19_selmer_export.json` when it lands (kernel
basis 52 x k, `d0` first column; expected `k = 6`). Targets
for the first pass: **all** kernel classes outside
`{0, d0}` — 62 classes, 31 cosets mod `<d0>`. Searching all
cosets in one pass is essential at C19 prices: a single box
scan can in principle return up to 5 independent generators,
and no stage is ever re-scanned because the target set
shrank. Exact-verify all survivors of a stage before
deciding independence (§5); update span after each verified
generator, discard survivors landing in the updated span
(record, do not delete — they are height data).

Mask width: 62 targets fit one `uint64` mask, as at C13
(6 targets). If `k != 6`: targets `2^k - 2`; `k = 7` already
needs 126 bits (multiword mask, driver change — flag, do
not silently truncate); `k >= 8` means up to 7+ extra classes
needed and blind search should not start before CT/Stoll/
Magma review (§7), even though Exact-3 threshold `s <= 16`
may still pass. `k < 6` (incl. parity shift): recompute the
§0 outcome table from exported `k`, do not reuse `{2,4,6}`.
Script reads `k` from export, refuses unidentified `d0`.

Consistency checks on export before searching (stop if fail),
C19 indices: `d0 != 0`, `M d0 = 0` re-verified from JSON;
coord of `a19 = z^19/2` (the `P2` generator, pipeline §2)
is 0 in every kernel column (`v_{P2}(delta(D)) = -2d` even,
local condition at 2); ambient order `a0 = -1`,
`a1..a18` units, `a19 = z^19/2`, `a20 = -1-z`,
`a21..a51` remaining 31 S-prime generators
(52 total, `a0..a51`; pipeline §2 label `a21..a52` is
one past the end — export script GP `gens[1..52]` with
pinned `gens[20], gens[21]` is authoritative). Alpha elements
evaluated mod sieve prime `ell` from exported coeffs
(37 rationals per generator, `[num,den]` strings, P51-scale)
exactly as C13 §2 — never form alpha exactly; at regulator
`7.5e26` the unit generators' coefficients are the largest
objects in the pipeline and exact products are pointless.
Denominator exclusions for `ell` finalised only from the
landed export.

## 3. Why not test coords first (stronger than C13)

As C13 §3, with worse constants: coords of `u(theta)` need
ideal factorisation in degree-37 `K` plus `bnfisunit`
decomposition in rank 18 at regulator `7.5e26`. Even the
calibration decomposition (`u = y`) must be timed before
any stage budget is promised; if one coords computation is
minutes-scale, survivor handling (§5) needs its own budget
line and false-survivor count must be driven to ~0 by sieve
conditions (§4), not merely small. Norm-square resultant
test likewise exact-stage only.

## 4. Legendre sieve at auxiliary primes

Mechanism, sign rule, unknown-pass on `u(r) = 0 mod ell`,
target-mask decision tree: verbatim C13 §4. C19 deltas:

- Excluded primes: `S_fin = {2,3,433,467,22259,393611657377,
  P51}` (no model-bad omitted prime at C19 — index is a
  2-power, no 269 analogue; `omittedModelBadPrimes` must be
  empty in export, else stop and re-audit).
- Availability (computed this session, sympy `factor_list`
  of `f mod ell`, `ell < 1000`, `ell notin S_fin`): **103
  primes with at least one root, 170 root conditions.**
  First: 7,11,13,17(x2),19,29(x2),37,41(x2),43,47,53,73,79(x2),
  83,103,109(x3),113(x2),127,139(x2),149,157(x3),167,173(x2),
  179,181,191(x2),193,211,223(x2),227(x2),233(x2),241.
  Take `k_cond = 72` conditions (false-survivor expectation
  `62*N/2^72` negligible at `N ~ 6e8`; extra conditions cost
  only on near-survivors). Order by decreasing `ell` subject
  to denominator exclusions, benchmark may override.
- Expected conditions checked per candidate ~6–7 (mask 62
  halving), Horner `d` steps each. Inner loop is the C13
  loop with wider mask and longer Horner; no new code shape.
- S-prime parity conditions (C13 §4 optional block, C19
  values): five odd ramified primes, each one `e=2,f=1`
  prime; double root `z0 = -111/38 mod p`, so
  `theta = -38/111 mod p =: r0` (pipeline §5: avoid
  `y0 = -38/111` for betas; same residue here). Prescribed
  `v_P(delta)` parity = alpha's coord of that prime's
  ambient generator: parity 1 forces `u(r0) = 0 mod p`
  (pass probability `1/p`; at `p = 393611657377` or `P51`
  one 128-bit Horner evaluation can kill the box — put
  first); parity 0 is a weak unknown-pass filter, include
  after auxiliary conditions. Which case occurs per target
  is export data; with 62 targets the parity-1 case, if it
  occurs for most targets at a large `p`, is the single
  biggest possible speedup and also a correctness trap:
  pre-register that a stage returning zero survivors under
  a parity-1-first ordering is re-run on a small sub-box
  with the condition moved last, to exclude a sign/residue
  bug masquerading as exhaustion. At `P2`: no condition.
  At the `f=1` prime above 3 (`a20` coord): same parity
  logic with `theta` root mod that prime from export data.

## 5. Exact verification of survivors

As C13 §5, C19 constants:

1. **v-existence:** factor `u` over Q, square test of
   `f mod u_i` in stem fields of degree up to 18, CRT to
   `v`, exact certificate `u | v^2 - f` in Python fractions.
   PARI square-test API still unverified — toy tests
   `u = y` (`v = 1`), `u = y^2` (`v = 1+2y`) mandated before
   trusting, same as C13; Sage Jacobian arithmetic fallback
   once install lands. Repeated factors: prime-power CRT,
   exact divisibility decides.
2. **Delta coords:** GP stage, `delta = (-1)^d U(z)/z^d`,
   `idealfactor` in degree 37: assert even exponents outside
   `S_K` (33 S-primes), S-parities give coords `a19..a51`,
   divide out, `bnfisunit` gives `a0..a18` mod 2 (exponent
   order `[units..., torsion]`, re-assert shape). Compare
   52-bit vector against target mask and current span.
   Cost per survivor unknown and possibly the stage
   bottleneck (§3): time calibration first, batch survivors
   into one GP session (bnf data reload is 113 s-scale —
   never per survivor), checkpoint coords per survivor.
   All coords GRH-conditional via unit/ambient basis (§0.2).
3. **Calibration before any stage:** `u = y` → `d0`;
   `u = y^2` → 0; sieve self-test with planted `u0` and
   self-derived signs (C13 §5.3). Plus C19-specific:
   planted-target test with a 62-target mask to exercise
   mask plumbing at full width (C13's 6-target test does
   not cover high mask bits).
4. **Export** per mw §6 schema: `mumford_u/v`,
   `descent_coords_F2` (52-bit, basis order stated),
   `found_by` stage string, sieve-condition hash, Selmer
   export hash, GRH flag verbatim, `finite_index_cert`
   updated only at count `r` certified per §0 table,
   `index_p_part` p=3 `UNKNOWN` (3-saturation separate,
   mw §4; 2-saturation free only at count `s = 6`).
   `genCount` for Coleman = classes in `H` (up to 6);
   annihilator dim `>= 18 - 6 = 12`, rows needed `>= 2`
   with minor prime to 3 — row count is never the problem,
   span certification is.

## 6. Enumeration stages and budgets

Box sizes `(2H+1)^d`, `c_0 != 0` ignored: H=1: sum d=2..16
≈ 65M, d=17 → 129M, d=18 → 387M (sum 581M). H=2: sum
d=2..11 ≈ 61M, d=12 → 244M (sum 305M). H=3: sum d=2..9
≈ 47M, d=10 → 282M. H=5: sum d=2..8 ≈ 236M. H=10: sum
d=2..6 ≈ 90M. H=20: sum d=2..5 ≈ 119M. H=50: sum d=2..4
≈ 105M.

Staging (height-first within degree caps; each stage
≤ ~3e8, order revisable from C13 outcome — §7 gate):

    stage A   d=1 point search, y=a/b height <= 1e6,
              modular sieve; expected none beyond y=0.
              Record bound searched. (Cheap; do early,
              it is also a Coleman-disk sanity datum.)
    stage B1  H=1, d=2..16            (~65M)
    stage B2  H=1, d=17               (~129M)
    stage B3  H=1, d=18, chunked by c_17 value (~387M;
              split into >=2 checkpointed sub-stages)
    stage C1  H=2, d=2..11            (~61M)
    stage C2  H=2, d=12               (~244M)
    stage D1  H=3, d=2..9; H=5, d=2..7 (~47M + ~21M)
    stage D2  H=5, d=8; H=10, d=2..6; H=20, d=2..5;
              H=50, d=2..4; H=7000, d=2 (each <= ~2.2e8)
    stage E   denominators m=2..8 as C13 stage D, H=1,2,
              d capped per m to <=3e8 cumulative. Sieve
              sign factor legendre(m), ell ∤ m.
    stage F   S-unit exponent search: NOT staffed as
              designed at C13 (stage E there). At C19 the
              exponent box is 3^18 = 387M over fundamental
              units alone with O(37^2) modular update —
              infeasible naive, and regulator 7.5e26 makes
              the lattice side worse, not better. Requires
              LLL/lattice redesign or Magma S-unit solver;
              design owed before staffing, do not improvise.

Interleaving note: B-stages (generic degree, minimal
height) vs C/D-stages (special degree, larger height) is a
bet on generator shape with no repo evidence either way;
C13 found-height/degree is the only datum that can order
them. Default order above puts B first because `d` near 18
is generic (§1) — revisit at gate G2 with C13 data.

Throughput: unmeasured. Relative to C13 benchmark (when it
exists): ~3x divisions per candidate (§0.3), boxes ~2x, so
a C19 B1–B3 sweep is plausibly ~6x a C13 H=2 stage wall
time at equal thread count. **Benchmark gate:** B1 plus
synthetic 1e7 box first; budgets set from measured
candidates/sec only; total wall budget pre-registered by
main agent before B3 (the 387M stage) is authorised.
Resource discipline as C13 §6: 1 thread, `nice -n 10`,
while bnfcertify/Lean own the machine; up to 4 threads only
when idle with main-agent approval, split by leading
coefficient chunk, deterministic merge, checkpoint per
(stage, d, chunk) with survivors JSONL + progress line.
Exact-stage GP sessions (§5.2) are heavy CAS and queue
behind bnfcertify like everything else.

Kill/escalation criteria, pre-registered (count `k` = extra
independent classes verified):
- `k = 5`: stop, export, Coleman genCount=6 proceeds
  (subject to Sage genus-18 scaling + lead gate, separate
  gates; saturation p=3 UNKNOWN stated in C1 header).
- `k = 4`: `r = 6` known modulo CT2; continue stages —
  5th class existence certain, height is the only issue.
  Raise budget priority; also re-examine stage F redesign
  and Magma, since one specific coset remains (targets
  shrink to the 2 classes outside span — sieve mask
  rebuild is then worthwhile, conditions checked per
  candidate drop back to ~2).
- `k = 3` or `k = 1`: ambiguous `r` (§0); continue stages
  and escalate CT in parallel — `rho = 2` (resp. 4) would
  close immediately with current `H`.
- `k = 0..3` after B–E exhausted: evidence for small `r`
  or large height, **not** proof, no Sha claim. Escalate
  in order: Stoll gate outcome (§7), CT via Fisher/Magma
  (degree-74 extensions x 42 pairs — only if C13 CT
  succeeded, cassels §5 Gate 2), stage F redesign, Magma
  access decision (Jason). Do not export rows from
  rank-`<6` `H` without `r` certification meeting the count.

## 7. Script shape and gates

One parametrised driver for C13/C19 (future file, not
created here; extends C13 §7 shape): `--t {13,19}` selecting
curve, S set, ambient size, target construction; mask
`uint64` with `k <= 6` assertion (multiword = separate
change); C sieve generated with embedded tables (ell, r,
sign masks per d parity, S-parity conditions); exact stage
GP script batched per §5.2; provenance/RESULT/friction
discipline as C13 §7, plus GRH flag and `k`-outcome table
state in every RESULT line. Self-test (§5.3, incl. 62-bit
mask test) and `--benchmark` in same run before stages.

Gates in order:
- G0: C19 Selmer export lands + §2 checks pass; sigma
  matrix for Stoll added to exporter **before** it runs
  (stoll §0.3 — retrofitting reruns the CAS stage; at C19
  that stage includes 113 s bnfinit + P51 principal
  generators, so this is a real cost, not a formality).
- G1: Stoll condition (1) from sigma matrix: need
  `ker sigma ⊆ <d0>` inside 6-dim Selmer — a strong
  condition, plausibly false; compute before search spend.
  If Stoll passes end-to-end, generator search is cancelled
  (rows from `log D0` only, stoll §0.1).
- G2: C13 search outcome measured (cost, height, degree of
  any generators found; or exhaustion bound). Sets C19
  stage order and budget, or kills blind search (§0.3).
- G3: self-test + benchmark + calibration coords timing
  (§§3,5). G4: stages A, B1. G5: B2–E as budget allows,
  exact-verify per stage. G6: escalation review (§6).
- Parallel, not blocking search design: `bnfcertify` C19
  decision (removes GRH label if it ever finishes; search
  proceeds labelled meanwhile), Sage Coleman genus-18
  probe, Magma access question (Jason) — Magma
  `TwoDescent`/`RankBounds` at genus 18 is the known
  accelerator for exactly this step (mw §3.2) and its
  absence is the main reason this sieve exists.

## 8. Sources

- Repo: `drafts/c13_generator_search_design.md` (sieve
  mechanics, staging template, corrections to mw §3.3),
  `drafts/wall1_c19_selmer_pipeline.md` §§0–8 (S, splitting,
  ambient 52, d0, GRH status, regulator),
  `drafts/wall1_c19_field_data.md` (disc factorisation;
  feasibility section superseded by bnfinit log),
  `drafts/cassels_tate_target.md` §§0–1,5 (parity, CT
  target table, Gate 2), `drafts/stoll_bypass_design.md`
  §0 (Stoll replaces search, sigma export),
  `drafts/mw_generators_rank_gt1.md` §§1,3,4,6,7.
- Light computation this session: sympy 1.12, `factor_list`
  of `f mod ell` for `ell < 1000` (103 primes, 170
  conditions; §4), box-size arithmetic (§6). No CAS search
  run, no generator claimed.

## Friction footer

- Slowed by: target-count logic at `s = 6` is subtler than
  the C13 template suggests — parity excludes `r = 1` and
  certifies `r = 6` at `k = 4` without supplying the 5th
  class, so §0 needed the full outcome table rather than
  "find 5" or cassels §0.3's "4 forces r = 6" headline
  alone; briefs stating only the forcing count invite
  stopping one class early with infinite-index `H`.
- Guessed: expected `s = 6` (brief fake dim, export not yet
  run, GRH-conditional identification), generator
  height/degree within §6 boxes (no evidence; generic-degree
  argument §1 cuts against low-`d` stages), sieve throughput
  (benchmark gate G3), exact-stage coords cost at regulator
  7.5e26 (calibration timing mandated §3), S-prime parity
  pattern of the 62 targets (§4 branches on export data,
  with re-run guard), Stoll condition (1) outcome at s = 6.
- Rule that would help: search-design briefs state the
  full count-outcome table (classes found vs `r` certified
  vs finite-index) and the GRH/certify status of the field
  data up front; here both had to be reconstructed from
  cassels + pipeline drafts, and the `k = 4` trap is exactly
  the kind of error a one-line target statement produces.
