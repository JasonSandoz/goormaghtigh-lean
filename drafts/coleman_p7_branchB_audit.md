# Coleman p = 7 audit — Branch B (t ∈ {7,13,19})

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light Sage 10.10 probe at
t = 7 only (prec 12, ~30 s); exact sympy enumeration for disk
counts. All integral values HEURISTIC until exported with
provenance/guard precision. Uncommitted until both walls
finished (Jason).

Prompt: user suggestion that p = 7 avoids the y ≡ −1
Weierstrass disk (g_t(−1) = −3, (−3/7) = +1) and the
v3(1/3) = −1 penalty. Verdict: **the y ≡ −1 observation is
correct but does not buy a Branch B route.** p = 7 loses the
single-disk slice restriction, multiplies the disk count, still
contains a ramified residue disk, and at t = 7 every unknown
disk fails the unit-c0 lead gate exactly as p = 3 did.

## 1. What is true in the suggestion

- Desk model `x^2 + x = f_t(y)`, `f_t = y + ... + y^(2t-1)`,
  `X = 2x+1`, `X^2 = g_t(y) = 4 f_t(y) + 1`, genus `g = t−1`.
- `f_t(−1) = −1` for all t (pairs cancel, last term −1), so
  `g_t(−1) = −3`. At p = 7, `−3 ≡ 4` is a square, so the
  residue points over y ≡ −1 are `(y,x) ≡ (6,2), (6,4) mod 7`
  with `X ≡ ∓2`, units: **non-Weierstrass, non-ramified**.
  Correct as stated. (At p = 3, `g_t(−1) = −3 ≡ 0`, ramified —
  but note the Branch B endgame disk at p = 3 is over
  y ≡ 2, not y ≡ −1; the y ≡ −1 disk never occurs there.
  The p = 3 obstruction is the endgame disk itself:
  `X = 2x+1 ≡ 0 mod 3` at `(2,1)`, see
  `drafts/coleman_ramified_disk_route.md`.)
- Good reduction at 7 for t = 7,13,19: `gcd(g_t, g_t')` degree
  0 mod 7 (sympy exact, this session). BBK hypotheses hold
  (odd p, good reduction, odd-degree model after the scaled
  monic substitution `u = y/4`, `V = (2x+1)/4^t`, denominators
  powers of 4, units at 7; basis conversion
  `∫ω_i = 2^{2i−2t+3} · (Sage value)_i`, `ω_i = y^i dy/(2x+1)`,
  unit factor at 7).

## 2. The slice restriction evaporates at p = 7

Branch B is `y ≡ 20 (mod 36)`. Mod 3 this pins `y ≡ 2 (mod 9)`
— one disk. Mod 7 it pins nothing: `y = 20 + 36k ≡ 6 + k
(mod 7)` runs over **all** residues. So p = 7 is a genuine
multi-disk Chabauty problem over every affine F7-disk, plus ∞:

| t | affine F7-disks (y,x) | #C(F7) |
|---|---|---|
| 7 | (0,0) (0,6) (1,2) (1,4) (2,1) (2,5) (5,3) (6,2) (6,4) | 10 |
| 13 | (0,0) (0,6) (2,1) (2,5) (5,3) (6,2) (6,4) | 8 |
| 19 | (0,0) (0,6) (1,1) (1,5) (2,1) (2,5) (5,3) (6,2) (6,4) | 10 |

(exact enumeration, this session). Known rational points are
only `(0,0), (0,−1), ∞` (known-points table), so 5–7 unknown
affine disks per t each need a lead gate, vs one disk at p = 3.
CRT compatibility: every mod-7^k subdisk class is compatible
with `y ≡ 20 (mod 36)`, so refinement at 7 can never be
closed by the slice congruence — unlike p = 3, where
subdisk classes mod 27/81 interact with mod 36 (surviving
class y ≡ 164 mod 324).

## 3. Ramified disk still present

`(y,x) ≡ (5,3) mod 7` occurs for all three t, with
`X = 2x+1 ≡ 0 mod 7`: a ramified residue disk, same structural
problem as p = 3 endgame. `f_t'(5) mod 7 = 2,3,4` (t=7,13,19),
units, so the residue point is smooth, `v = x − 3` is a local
parameter, and a Q7 Weierstrass point `W = (r,0)`, `r ≡ 5
mod 7`, exists by Hensel iff `v7(g_t(5)) ≥ 1` with unit
derivative — `g_t(5) ≡ 0 mod 7` by the point count, so the
split route `∫ = tiny(W,Q) − coleman(W,P0)` from the p = 3
ramified-disk doc should transfer. But direct Sage
`coleman_integrals_on_basis(P0, Q)`, Q in this disk, fails:
t = 7 probe raised `PrecisionError` (both algorithms not
separately tested; do not assume Teichmüller rescues it —
at p = 3 it did not). So p = 7 does not avoid ramified-disk
machinery; it relocates it to a disk the slice cannot exclude.

## 4. Lead gates at t = 7 (probe, rank-1 annihilator)

Setup mirrors the p = 3 probe: scaled monic model, base change
`HK = H.change_ring(Qp(7,12))`, `P0 = (0,0)`, conjugate
`(0,−1)`, `logD = ∫_{P0}^{conj} ω` holomorphic valuations
`[−1,1,−1,−1,−1,−1]` (bridge coords; denominators are real —
the ω-basis is not 7-integral against this log, or the log
itself has 7-denominators; either way primitive rows must be
built integrally, see friction footer). Primitive integral
annihilator rows `a^(i) = e_i − (logD_i/logD_0) e_0`, i = 1..5
(integral since `v7(logD_0) = −1` is minimal), row valuations
`[2,0,∞..]`, `[0,∞..0]` ×4.

- **Known disks (0,0), (0,−1): gate passes.** `a_0` valuations
  `[2,0,0,0,0]`: rows i ≥ 2 have `a_0` a 7-adic unit, and
  `c1 = A(0)/(2x+1) = ±a_0`, so the known-disk a0-unit gate
  (p = 5 bridge shape) is satisfied at t = 7, rank 1.
- **Unknown disks: unit-c0 gate FAILS everywhere tested.**
  Centres: y = y0 exact, x Hensel-lifted (X unit disks).
  `c = ∫_{P0}^{Q} ω`, primitive-row `v7(c0)`:

  | disk | c valuations | row v7(c0) |
  |---|---|---|
  | (1,2), (1,4) | [−1,1,−1,−1,−1,−1] | [1,2,1,2,1] |
  | (2,1), (2,5) | [−1,2,−1,−1,−1,−1] / [−1,1,−1,−1,−1,−1] | [1,1,1,1,1] |
  | (6,2), (6,4) | [−1,1,−1,−1,−1,−1] | [1,2,1,1,1] |
  | (5,3) ramified | direct integral fails | untested |

  Every row has `v7(c0) ≥ 1`. Recentring within a disk shifts
  c0 by a tiny integral of valuation ≥ 1, so `v7(c0) = 1` is a
  disk invariant here, not a centre artefact: **no centre
  choice makes c0 a unit.** Same failure shape as p = 3 at P*
  (`v3(c0) ∈ {1,2}`), now on 6 disks instead of 1.
- Caveat: rank-1 annihilator (D0 only) is the t = 7 input;
  for t = 13/19 the annihilator is smaller (rank up to
  3/6 expected, Wall 1 input) and gates only get harder.
  t = 13/19 probes not run: the combined t = 7,13,19 script
  exceeded 6 min wall (genus 12/18 integral cost, buffered
  output hid progress — killed, t = 7 rerun unbuffered ~30 s).
  Scaling data point for the benchmark queue, not a gate result.

## 5. What continuation would look like (and why p = 3 stays primary)

Per unknown disk, `v7(c0) = 1` with (generically) unit linear
coefficient gives a Newton-polygon zero at `v7(y − y0) = 1`:
exactly one subdisk mod 49 can contain a zero of that row's
series, the other 6 subdisks are excluded by dominance
(`c0` term v = 1 vs linear term v ≥ 2 off the critical class;
higher terms need the tail bound from the bridge cert shape).
Iterating recentres on the critical class — this is Hensel
iteration toward a Q7 zero of F_α, which may exist without a
rational point. Termination needs either (a) a second row
whose critical class differs (joint refinement — plausible
with 5 rows at t = 7, unlikely to survive rank 6 at t = 19
with 12 rows but 7 disks), or (b) MW sieve at auxiliary
primes to kill the surviving class, or (c) the p = 3 route
closing first. None of this is cheaper than p = 3 subdisk
refinement, where the slice congruence does real work
(y ≡ 164 mod 324 surviving class) and there is one disk.

**Recommendation:** do not staff p = 7 Branch B as primary or
fallback. Keep it as (i) MW-sieve auxiliary prime candidate
(good reduction, small point count at t = 13: #C(F7) = 8),
(ii) cross-check if p = 3 refinement stalls at a surviving
class that a mod-7 condition could kill jointly with mod 36.
Branch A remark in the prompt is already the standing design:
y ≡ 0 disk is non-Weierstrass at every odd p (`g_t(0) = 1`),
p = 3 for 3∤t, p = 5 for 3∣t (checked bridges); p = 7 adds
nothing there either (y ≡ 0 mod 12 pins nothing mod 7).

## 6. Gates if anyone revives p = 7

1. Ramified disk (5,3): W-split integral, c0 valuations,
   all t. Kill criterion: `v7(c0) ≥ 1` there too ⇒ 7 unknown
   disks all refinement-only, stop.
2. Joint-refinement test at t = 7: critical classes mod 49
   for all 5 rows × 6 disks; empty intersection per disk
   would revive it as a t = 7-only route.
3. t = 13/19 logD + c0 probe with per-t timeout and
   unbuffered logging; rank input from Wall 1, not D0-only,
   before any gate claim.
4. Lean delta: multi-disk bridge at p = 7 is the p = 5 bridge
   shape with 9–10 disks and a ramified-disk parameter —
   strictly more cert surface than p = 3 single-disk.

## Friction footer

- Slowed by: annihilator row scaling. Sage `right_kernel`
  over Q7 returns non-primitive rows (a0 valuations 9,7,7,7);
  first probe reported row `v7(c0) = 1` uniformly, which was
  a scaling artefact until primitive integral rows were built
  by hand. `Matrix(Zp(...)).right_kernel()` is
  NotImplemented (echelon over non-exact rings), so integral
  kernel lattice construction is manual: pivot on a
  minimal-valuation logD entry. Also `logD` itself has
  v7 = −1 entries — exports must state whether rows annihilate
  logD or 7·logD, or primitivity claims are meaningless.
- Guessed: Teichmüller behaviour on the (5,3) disk (only
  default algorithm's PrecisionError observed); W-split
  transfer (Hensel conditions checked arithmetically, integral
  not run); t = 13/19 gate behaviour (not probed, cost).
- Rule that would help: Coleman briefs state (a) slice
  congruence mod p explicitly — "switching primes" proposals
  must first check whether the slice still pins a disk;
  (b) primitive-row construction method and log scaling, since
  c0 valuations are meaningless without them; (c) per-t Sage
  timeout + unbuffered output, genus ≥ 12 integrals are
  minutes-scale and buffered logs hide which t is running.
