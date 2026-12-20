# Wall 1 C19 Selmer pipeline — exact computation design

Date: 2026-12-19. Swarm agent 1/10, disjoint scope (this file
only). No Lean, no git, no heavy CAS. Light exact computation
only: SymPy 1.12 factor degrees mod p (seconds, script in §9).
Design only; no Selmer matrix computed yet. Uncommitted until
walls done (STATUS.md). Adapts `drafts/wall1_c7_selmer_pipeline.md`
throughout; only deltas and C19 numbers are re-derived here.

## 0. Inputs, provenance, targets

- Curve/model (N0, as C7): `X^2 = f(y)`, `f = 1+4y+...+4y^37`,
  genus `g = 18`, `theta = 1/z`, `K = Q[z]/(g38)`,
  `g38 = z^37 + 4(z^36+...+1)`, `delta(D0) = -z`, `N(-z) = 4`
  (`drafts/wall1_fake_selmer_reconstruction.md` §§1-2,7).
- Field: degree 37, signature `(1,18)`, unit rank 18,
  `disc(g38) = 2^72*433*467*22259*393611657377*P51`,
  `P51 = 362510470041896853815854444840444253302767198698173`
  (`drafts/wall1_c19_field_data.md`). PARI nfinit (292ms,
  `drafts/pari_20261219_c19_bnfinit.log`): index `262144 = 2^18`,
  field disc `2^36*433*467*22259*393611657377*P51`. So 2 does
  ramify; the field-data draft's open 2-adic question is settled.
- Class group: `bnfinit` 112.9s gives `clgp = [1,[],[]]`,
  18 fundamental units, regulator `7.529...e26`
  (same log). **GRH-conditional** (bnfinit default GRH-rigorous,
  STATUS.md:199; `bnfcertify` not run for C19 and not assumed
  feasible). Every conclusion using `h_K = 1` below inherits the
  GRH label. It is never absorbed into an unconditional claim.
- Targets: brief fake dim **6** (unverified, not in repo),
  Exact-3 threshold `dim Sel <= t-3 = 16`. If `h_K = 1` (GRH)
  then `Cl_S[2] = 0`, `ker psi = 0`, fake = true, and the
  pipeline must produce `dim Sel = 6 <= 16`, slack 10 — the
  whole ker-psi budget. A computed dim `<= 16` with GRH label
  is the deliverable; dim exactly 6 additionally confirms the
  brief normalisation. Height bound `log y < 36` (checked,
  STATUS.md) is irrelevant to this pipeline.
- Normalisation pinned as C7: S-unit ambient, D0 counted,
  torsion not subtracted (reconstruction N0-N6).

## 1. The S set and splitting types

    S_fin = {2, 3, 433, 467, 22259, 393611657377, P51}
    S     = S_fin + {inf}

2 and the five odd disc primes are the ramified/bad primes
(`disc(f) = disc(g38)/4^36`, odd part as above); 3 is the
safety/anchor prime as in C7 (`N(-1-z) = 3`, model disc -3),
not bad. Minimal-S cross-check drops 3 (§6).

Splitting types `(e,f)`, computed this session (SymPy factor
degrees mod p; odd index part is 1 so mod-p types at odd p are
prime-ideal types; at 2 by Newton polygon: coefficients
`v2 = 2` below degree 37, single segment `(0,2)-(37,0)`,
slope `-2/37`, gcd 1, so irreducible over Q2, totally ramified):

    p              #comp  (e,f) list
    2                  1  (37,1)
    3                  3  (1,1),(1,18),(1,18)
    433                7  (2,1),(1,1),(1,2),(1,2),(1,3),(1,8),(1,19)
    467                5  (2,1),(1,3),(1,4),(1,11),(1,17)
    22259              6  (2,1),(1,1),(1,1),(1,2),(1,3),(1,28)
    393611657377       6  (2,1),(1,1),(1,2),(1,2),(1,13),(1,17)
    P51                5  (2,1),(1,1),(1,2),(1,4),(1,28)

Each odd ramified prime has exactly one `e=2,f=1` prime, as
disc exponent 1 forces. Degree checks: each row sums
`sum e*f = 37`. `idealprimedec` in the run must reproduce this
table exactly; mismatch = stop (wrong polynomial or S order).

    |S_K| = 1+3+7+5+6+6+5 = 33
    dim U   = r1 + r2 = 19
    dim U_S = 19 + 33 = 52
    dim K(S,2) = dim U_S + dim Cl_S[2] = 52   (GRH: Cl_K = 1)

## 2. Ambient basis (52 generators, pinned order)

As C7 §2: principal generators of S-primes, not `bnfsunit`
output. Existence of each `pi_P` with `(pi_P) = P` uses
`h_K = 1`, hence GRH-conditional; `bnfisprincipal` exponent
vector `e` must be zero for all 33, a checkable assertion
that fails loudly if the GRH class data is wrong in a way
that matters here.

    a0       = -1                       (torsion)
    a1..a18  = fundamental units u1..u18 (bnf.fu, GRH-cond.)
    a19      = pi_{P2} := z^19/2        (pinned explicit:
                                          v_{P2}(z)=2, v_{P2}(2)=37,
                                          so v=38-37=1; odd primes
                                          see neither z nor 2;
                                          (a19) = P2 exactly)
    a20      = pi_{3,1} := -1-z         (pinned; N=3, f=1 prime
                                          above 3)
    a21..a52 = generators of remaining 32 S-primes, grouped by
               rational prime in S_fin order, within prime by
               idealprimedec order, skipping the two pinned

Valuation triangularity gives independence of the 33
S-generators mod units/squares exactly as C7; unit part
independence is Dirichlet + certified-shape unit data, here
GRH-conditional. Cross-checks as C7: `bnfsunit` S-class group
must be trivial, `bnfunits`/`bnfisunit` decompositions agree;
disagreement = stop, do not export. Export each `ai` as
37 rationals, power basis `1,z,...,z^36`, `[num,den]` decimal
strings (P51-scale coefficients overflow JSON numbers).

Cost warning vs C7: `bnfisprincipal` at P51 and at
393611657377, and unit decomposition in rank 18 with regulator
`7.5e26`, are the expected bottlenecks. Time each stage
(`gettime()`), checkpoint generators to disk as produced, one
heavy CAS job at a time (agents.md).

## 3. D0 coordinates

Identical algebra to C7 §3: `(z) = P2^2`, so

    -z / a19^2 = -z / (z^19/2)^2 = -4/z^37
               = 1/(1+z+...+z^36) =: u_D0,   N(u_D0) = 1

using `z^37 = -4(1+...+z^36)`. Decompose via `bnfisunit`,
reduce exponents mod 2:

    d0 = (torsion bit, u-exponents mod 2, 0,...,0) in F2^52

Assertions: `d0 != 0`; `d0` in kernel of stacked matrix (§6).
Unlike C7, `d0` does **not** span the kernel: expected kernel
dim is 6, so `d0` is one anchor vector among six, and the
export carries a full 6-vector kernel basis with `d0` pinned
as its first column (extend by F2 row reduction; record the
extension pivots). If the computed kernel does not contain
`d0`, it is a pipeline bug, never a mathematical outcome.

## 4. Norm matrix (8 x 52)

Rows: sign, then `v_p mod 2` for the seven `S_fin` primes.
Every `p` has an `f=1` component (table §1; at 467 it is the
ramified prime itself), so `N(pi_P) = +-p^f` gives a unit
entry in each valuation row: expected rank 8, norm kernel in
ambient dim 44. Sign row = local condition at inf, not
double-counted (C7 §4).

## 5. Local conditions

Dimension table (theory B2a, as C7 §5; computation must
reproduce ranks). Odd v: `dim K_v*/sq = 2*#comp`, norm
surjective (f=1 component, or odd-f components at 467),
`dim ker N_v = 2*#comp - 2`, `dim Im delta_v = #comp - 1`
(maximal isotropic). v=2: one component degree 37 totally
ramified, `dim K_2*/sq = 37+2 = 39`, norm to `Q_2*/sq`
(dim 3) surjective (odd degree), `dim ker = 36`,
`dim Im = 18`.

    v              #comp  dim ker N_v  dim Im = rows
    2                  1          36             18
    3                  3           4              2
    433                7          12              6
    467                5           8              4
    22259              6          10              5
    393611657377       6          10              5
    P51                5           8              4
    inf                1           0              0 (in norm)
    total local rows = 44

Pairing functionals exactly as C7 §5.1: row for
`beta in Im delta_v` is `(1 - prod_{P|v} nfhilbert(nf,ai,beta,P))/2`.
Pre-registered verifications (isotropy of D0, D0 against all
betas, global reciprocity over S, one outside-prime symbol
check) carry over verbatim. New cost: `nfhilbert` at P51 /
393611657377 components — 44 betas x 52 generators, but only
components above the beta's own v; time a single call at P51
before committing to the full grid, and cache symbols.

Beta generation as C7 §5.2, targets = row counts above:
`beta_{y0} = y0 - theta`, `f(y0)` a `Q_v`-square, smooth.
Deltas from C7:

- v=2 target span **18** (vs 6): even integer `y0` gives
  `f(y0) = 1 mod 8` as before, but spanning an 18-dim Im
  from rational points is the main search risk of this
  pipeline. Plan: even `y0` in a wide range first, measure
  span growth; then rational `y0 = a/2^k` (infinity disk);
  fallback divisor classes from conjugate pairs over
  quadratic extensions of Q2, flagged as extra theory.
  Record span dim vs search bound; a plateau below 18 is a
  diagnosis input (§8), not a result.
- Odd bad v: double root of g38 mod p is
  `z = -111/38 mod p` (from `(z-1)g38 = z^38+3z^37-4`,
  derivative `z^36(38z+111)`; same formula gives C7's -4 mod
  17), so avoid `y0 = -38/111 mod p`. Compute the residue in
  the script per p, do not hardcode. Targets 6/4/5/5/4 at
  433/467/22259/393611657377/P51: integer `y0` with
  `legendre(f(y0),p)=1`, `p` not dividing `f(y0)`; at P51
  `f(y0)` Legendre is one powmod with 51-digit modulus,
  cheap. Witnesses exported per beta as C7.
- Isotropy check per v as C7; failure = stop and diagnose.

## 6. Stacked matrix and expected outcome

    M = [ norm        8 x 52 ]
        [ loc v=2    18 x 52 ]
        [ loc v=3     2 x 52 ]
        [ loc 433     6 x 52 ]
        [ loc 467     4 x 52 ]
        [ loc 22259   5 x 52 ]
        [ loc 393..   5 x 52 ]
        [ loc P51     4 x 52 ]
    M : 52 x 52 over F2.
    Expected (brief fake 6, GRH h_K=1): rank 46, ker dim 6.

Acceptance criteria, in order of strength:
(i) `d0 in ker M`, `d0 != 0` — pipeline sanity, unconditional
    on the brief;
(ii) `dim ker M <= 16` — Exact-3 threshold met, GRH-labelled
    (via h_K=1 identifying fake=true and ambient completeness);
(iii) `dim ker M = 6` — brief fake dim confirmed in this
    normalisation.
Export the 6-dim left kernel of M as sanity artefact (C7 had
1 dependency; here 52-46=6 expected, Poitou-Tate/reciprocity
shape — identify, do not just count).

Minimal-S cross-check (drop 3): delete a20 and the two other
above-3 generator columns, norm row v3, local rows v=3:
`49 x 49` matrix (49 columns; rows: norm 7 + local 42),
expected rank 43, ker dim 6,
kernel = restriction of primary kernel. Both runs must agree.

## 7. PARI script skeleton (main agent runs, serialized)

Function names verified in C7 pipeline §7; same unverified
shapes (`nfmodpr`, `bnfisunit` order, `bnfsunit` counts,
`nfhilbert` convention) need the C7 toy tests first — run C7
pipeline before C19 so conventions are pinned on the cheap,
certified case.

```gp
\\ c19_selmer.gp — timeout 3600 gp -q c19_selmer.gp > log 2>&1
default(parisize, 4000000000);
g = x^37 + 4*sum(i=0,36,x^i);
nf = nfinit(g);
print("disc=", nf.disc, " index=", nf.index, " sign=", nf.sign);
\\ assert index=262144, sign=[1,18] (pari log 2026-12-19)
bnf = bnfinit(g);              \\ ~113s observed; GRH-conditional
print("clgp=", bnf.clgp, " fu=", #bnf.fu);
\\ NO bnfcertify assumption; if attempted, separate timed run,
\\ result changes GRH label only, pipeline unchanged.
P51 = 362510470041896853815854444840444253302767198698173;
Sfin = [2,3,433,467,22259,393611657377,P51];
SK = concat([idealprimedec(nf,p) | p <- Sfin]);
print("SK types=", [[pr.p,pr.e,pr.f] | pr <- SK]); \\ expect sec.1
\\ ambient: -1, bnf.fu, x^19/2, -1-x, bnfisprincipal rest;
\\ assert e=0 all 33; assert idealfactor(pi)=single S-prime;
\\ checkpoint generators to file as produced (P51 cost).
\\ D0: uD0 = -4/x^37; print(bnfisunit(bnf, uD0));
\\ norm matrix 8x52; betas per v (targets 18,2,6,4,5,5,4);
\\ pairing rows via nfhilbert, cached; stack M; F2 rank/ker;
\\ minimal-S rerun; write export (sec.8); print all ranks, d0.
quit;
```

Every stage `gettime()`-timed and printed; script ends
`quit;`, under `timeout`, log tee'd (agents.md).

## 8. Export format and failure diagnosis

Export `drafts/c19_selmer_export.json` + gp log, mirroring
C7 §8 with t=19 parameters: `SelmerBridgeCert`/`F2KernelCert`
at fakeDim=6 (or computed dim, recorded as computed, not
forced to 6), kerPsiDim=0, selmerDim=computed, ambientDim=52,
matrix 52x52 with row labels
`[norm_sign, norm_2, norm_3, norm_433, norm_467, norm_22259,
norm_393611657377, norm_P51, loc2_1..18, loc3_1..2,
loc433_1..6, loc467_1..4, loc22259_1..5, loc393_1..5,
locP51_1..4]`, kernelBasis 52x6 (d0 first column),
basisLeftInv 6x52, projComplement 52x52, three F2KernelCert
identities verified in Python before Lean. Provenance flags:
field EXACT (nfinit), class/units/ambient-principality
**GRH-CONDITIONAL** (bnfinit, no bnfcertify), norm EXACT,
beta witnesses EXACT, pairing rows THEORY-BRIDGE-B2a,
selmer_dim_eq THEORY-BRIDGE-B2b + GRH, rank THEORY-BRIDGE-B3.
Normalisation declaration verbatim (agents.md). Lean finite
checks: lengths, three matrix identities, `6+0 <= 16`.

Diagnosis (pre-registered):
- `d0 = 0` or `d0 not in ker M`: unit decomposition, basis
  order, pairing sign — pipeline bug, stop (as C7).
- `dim ker M` in 7..16: threshold still met; brief fake 6
  wrong or normalisation shift (reconstruction §7), or beta
  span short at some v (check per-v span vs targets first,
  esp. v=2 target 18). Do not round down to 6.
- `dim ker M > 16`: missing local conditions / short beta
  span, or GRH class data wrong (ambient incomplete:
  `Cl_S[2] != 0` would mean true Sel larger than fake, so a
  large fake dim cannot be blamed on h_K alone — recheck
  rows before touching class data).
- `dim ker M < 6` (incl. d0-only): over-constrained rows —
  beta not in Im (isotropy should have caught), pairing
  formula error, or brief dim wrong downward. Threshold
  still met if d0 in ker and dim>=1; report as computed.
- `bnfisprincipal e != 0` for some P: contradicts GRH h_K=1
  or SK matching wrong; print types, rematch; if real, the
  ambient basis design fails and ker psi reopens — escalate,
  do not patch silently.
- Minimal-S vs primary kernel disagree: 3-adic rows or
  above-3 generators wrong.

## 9. Reproduction of §1 splitting types

```python
import sympy as sp
z = sp.symbols('z'); g = z**37 + 4*sum(z**i for i in range(37))
for p in [3,433,467,22259,393611657377,
          362510470041896853815854444840444253302767198698173]:
    fl = sp.factor_list(g, modulus=p)
    print(p, sorted([(sp.degree(f),e) for f,e in fl[1]]))
# (degree, exponent) = (f, e) at odd p, index prime to p.
```

## Friction footer

- Slowed down: C19 field-data draft predates the PARI run, so
  its "2 ramification unknown / bnfinit infeasible" assessment
  had to be reconciled against the nfinit/bnfinit log
  (index 2^18, disc 2^36*odd, clgp trivial GRH-cond. in 113s)
  before dimensions could be pinned.
- Guessed: beta span at v=2 reaching 18 from rational points
  (flagged main search risk, fallback specified); nfhilbert
  grid cost at P51 (timing probe specified); that brief
  fake 6 is in this normalisation (acceptance criteria split
  so pipeline is useful even if it is not). Splitting types
  and dimension arithmetic are computed/shown, not guessed.
- Rule that would help: when a CAS log supersedes a draft's
  feasibility assessment, main agent adds a one-line
  superseded-by pointer at the top of the old draft, so swarm
  agents do not re-derive settled facts from stale prose.
