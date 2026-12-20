# Branch A t=6 / t=9 Selmer export: exact port from t8_selmer_fast.gp

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS run. Base template:
`drafts/t8_selmer_fast.gp` (t=8 PASS: rank 25, kerDim 3,
sigma 17/17, cond1=1, isoUsed=0, clgp trivial GRH).
Sources: `drafts/branchA_t6_field_data.md`,
`drafts/branchA_t6_pipeline.md`, `drafts/branchA_t9_pipeline.md`.
Nothing committed (Jason: uncommitted until both walls finish).

## 0. Headline asymmetry

- **t=9 is fully concrete**: every dimension below is a number.
  Port is a literal substitution, run-ready after defs-load.
- **t=6 is exact only as formulas in c3** = #primes above 3.
  3 | index (96 = 2^5*3), Dedekind invalid at 3, decomposition
  unknown until `idealprimedec(nf,3)` in the pre-flight. Any
  sheet quoting a numeric t=6 ambient/targets today is guessing.
  The exporter must therefore compute amb/targets from `dec`
  at runtime (formulas in §2), not hardcode them — this is the
  one structural deviation from the t8 template, and it is
  also the right shape for t=12/15/18 (3 | t, ramified 3).

## 1. Shared normalisation (unchanged from t8)

Model X^2 = 4 f_t(y)+1, X = 2x+1, f_t = y+...+y^(2t-1);
K = Q[z]/(g_{2t}), g_{2t} = z^(2t-1) + 4 sum_{i=0}^{2t-2} z^i,
theta = 1/z, delta(D0) = -z, N(-z)=4, N(-1-z)=3, N(-3-z)=1.
Ambient S-unit, D0 counted, torsion not subtracted.
S_fin = all disc prime divisors (269 lesson); 3 is ramified/bad
at both t, so no separate anchor prime. No minimal-S variant.
Fast path mandatory: `gram2NormImage(deg)` at v=2 (nfhilbert
at P2 banned, C13 EXIT:124 lesson), true quad/divisor rows with
global-rank acceptance, iso-completion flagged fallback only,
classify cap 20000, cubic nonsquare family
1+a x+b x^2+c x^3 from the start (C19 f=18 lesson).
Ker is reported, never asserted; thresholds pre-registered §4.

## 2. t=6 (deg 11, genus 5, threshold ker <= 3, zero slack)

Field: g12 = x^11 + 4 sum_{i=0}^{10} x^i; sign (1,5), fu = 5;
disc(g12) = -2^20 * 3^11 * 47 * 8995391 (exact, factored);
index 96, d_K = -2^10 * 3^9 * 47 * 8995391 (SymPy, PARI to
confirm). h_K unknown — prose h_K=1 UNVERIFIED.

    S_fin = [2, 3, 47, 8995391]            (NV = 4)
    dec types: 2: (11,1) x1
               3: c3 primes, (e,f) UNKNOWN (pre-flight)
               47: (2,1),(1,1),(1,8)       x3
               8995391: (2,1),(1,2),(1,7)  x3
    |S_K|  = 7 + c3
    amb    = 6 + |S_K| = 13 + c3           (est. 14-16)
    norm rows = 5 (sign + 4 valuations), expected rank 5
    targets = [5, c3-1, 2, 2]   (v2: t-1; odd v: c_v - 1)
    local rows = 8 + c3;  M square (13+c3) x (13+c3)
    fastDim = [13, 2*c3, 6, 6]  (v2: deg+2; odd: 2*c_v)
    sigma gate = 13/13, pi2 = z^6/2 at gens[7]
    idealstar exponent 2*11+1 = 23, cyc length 12
    fcurve sum i=1..11; uD0 = 1/sum_{i=0}^{10} x^i
    norm test sets (iso fallback): [[-1,2,5],[-1,3],[5,47],
      [11,8995391]]  (least nonsquare units computed:
      (5/47)=-1, (11/8995391)=-1; re-assert constraint rank
      3 at v=2, 2 at odd v in code, per C7 audit)

Runtime-derivation requirement (deviation from t8 literals):
amb, targets, fastDim, vector lengths, M size, RESULT tokens
all computed from `#dec[vi]` after S decomposition prints.
Pre-flight gate before ambient basis: print dec types at 3,
c3, amb, targets; assert sum e_i f_i = 11 above 3 and
sum f_i v_i(-1-z) = 1. -1-z pinned as single-prime generator
only if some prime above 3 has f=1 and v=1 there; else all
6+c3 non-P2 slots via bnfisprincipal. Record either way.

clgp gate: t8 template asserts `bnf.clgp[1]==1` — DELETE that
assert for t=6 (and t=9). If clgp nontrivial: continue as
fake-dim measurement, print Cl[2] rank, budget 3 - fake for
ker psi; at zero slack fake >= 3 with Cl[2] != 0 is likely
fatal to Exact-3 at t=6 (fallback §4). bnfcertify: quotient
first, separate capped slot; |d_K| ~ 8.5e15 makes full
certify plausible here (unlike C13) — still not in exporter.

## 3. t=9 (deg 17, genus 8, threshold ker <= 6)

Field: g18 = x^17 + 4 sum_{i=0}^{16} x^i; sign (1,8), fu = 8;
index 256 = 2^8 (3 not in index, Dedekind applies at 3);
|d_K| ~ 4.4e30. h_K unknown, GRH label mandatory.

    S_fin = [2, 3, 71, 131, 9311, 32939, 548201]   (NV = 7)
    dec types: 2: (17,1)                              x1
               3: (8,1),(9,1)                         x2
               71: (2,1),(1,2),(1,6),(1,7)            x4
               131: (2,1),(1,1),(1,2),(1,3),(1,4),(1,5) x6
               9311: (2,1),(1,1),(1,4),(1,10)         x4
               32939: (2,1),(1,15)                    x2
               548201: (2,1),(1,1),(1,3),(1,11)       x4
    |S_K| = 23;  amb = 9 + 23 = 32
    norm rows = 8, expected rank 8 (f=1 prime above every odd v)
    targets = [8, 1, 3, 5, 3, 1, 3]     local rows = 24
    M = 32 x 32
    fastDim = [19, 4, 8, 12, 8, 4, 8]
    sigma gate = 19/19, pi2 = z^9/2 at gens[10]
    idealstar exponent 2*17+1 = 35, cyc length 18
    fcurve sum i=1..17; uD0 = 1/sum_{i=0}^{16} x^i
    gens: a0=-1, a1..a8 fu, a9=pi2 (gens[10] 1-based),
      remaining 22 slots bnfisprincipal in dec order;
      -1-z IS a single-prime generator above 3 (both f=1,
      v1+v2=1): pin to the v=1 slot PARI decides, assert
      unit valuation vector, drop one bnfisprincipal call.
    norm test sets: [[-1,2,5],[2,3],[7,71],[2,131],
      [7,9311],[2,32939],[3,548201]]
      (least nonsquare units computed: (2/3)=(2/131)=
      (2/32939)=-1, (7/71)=(7/9311)=-1, (3/548201)=-1;
      constraint-rank asserts as t=6)

Literal map t8 -> t9 (all other code identical):
deg 15->17, amb 28->32, NV 5->7, fu 7->8, pi2 z^8/2->z^9/2
gens[9]->gens[10], idealstar 31->35, cyc 16->18,
Sfin as above, SK concat 7 blocks, rest vi=2..7 (22 gens),
uD0 sum 0..14 -> 0..16, normrows 6x28 -> 8x32,
targets [7,5,3,3,4] -> [8,1,3,5,3,1,3], allrows 22->24,
M 28->32, sigStageFast(gens,32,9,...,10,...), sigma /19,
RESULT t9_selmer ... GRH=1 clgp=..., clgp assert deleted.
Budget by t8/C13 interpolation: gram2NormImage(17) seconds,
odd places 3 nfhilbert/prime component (~66 calls), true-row
search dominant; timeout 1800, heartbeat per place.

## 4. Pre-registered outcomes (report, never assert)

    t=6: ker <= 3 PASS (rank >= 10+c3); ker = 4 MARGINAL
      (unit bound t-2 sharp; enlarged-S audit, rank-4=g-1
      Coleman, MW sieve, 4-descent in that order);
      ker >= 5 STOP (diagnose v=3 rows first — no template).
    t=9: ker <= 6 PASS (rank >= 26); ker = 7 MARGINAL
      (enlarged-S audit first); ker >= 8 STOP.
    Both: d0 not in ker = pipeline bug, stop. isoUsed > 0
      downgrades affected rows to ALGEBRAIC-B2a in RESULT;
      depUsed, clgp, GRH flag in RESULT tokens. JSON export
      empty-guarded + verifier same slot (C7 crash lesson);
      kernel basis exported even if ker > 1 (generator lift).

v=3 warning both curves: square test on f_t(y0) is genuinely
3-adic (mod-3 shadow (z-1)^2(z+1)^3(z^2+1)^3 at t=6,
(z-1)^8(z+1)^9 at t=9), not Legendre — exporter issquareQp
path already does this; do not shortcut. t=9 v=3 target is
1 row, cheapest ramified-3 test in the family: run t=9
before t=6 if only one slot, since t=6 dims are c3-symbolic
and its v=3 target could be 0 (c3=1) or worse.

## Friction footer

- Trouble: t=6 pipeline dims are symbolic in c3 while the t8
  template hardcodes every length; a literal port would bake
  in a guessed c3 and fail (or worse, silently mis-size M).
  Also t8 carries `assert(bnf.clgp[1]==1)` from its trivial
  class group — copied verbatim it would abort t=6/t=9 on
  exactly the unknown the run is meant to measure.
- Rule: exporter briefs state which dims are runtime-derived
  from `dec` vs literal, and template asserts that encode a
  previous curve's outcome (clgp trivial, ker value, span
  success) are deleted or demoted to printed gates on port;
  only internal-consistency asserts (valuation triangularity,
  d0 in ker, constraint rank, norm identity) survive a port.
