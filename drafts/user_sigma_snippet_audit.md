# User sigma snippet audit — `idealstar` alternative vs `nfhilbert`

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Light GP toys at t=3 only
(PARI/gp 2.15.4, each <1s). Audits the user-supplied
`stoll_sigma_matrix` / `x_minus_T` snippet and its two
double-check suggestions against the repo design
(`drafts/stoll_bypass_design.md` §3, `drafts/sigma_export_patch.md`).

Repo conventions (the snippet mixes two models, see F2):
`K = Q[z]/(g_{2t})`, `g_{2t} = z^{2t-1} + 4(z^{2t-2}+...+1)`,
`theta = 1/z` a root of `f_t`, `delta(D0) = -theta = -1/z
= -z mod squares`, `N(z) = -4`, 2 totally ramified,
`e = 2t-1`, uniformizer `pi_2 = z^t/2` (`v(z)=2`, `v(2)=e`,
so `v(pi_2)=1`). Stoll condition (1) needs
`Sigma = sigmaPairingMatrix * kernelBasis`, i.e. the
localisation map `sigma : Sel_fake -> K_2*/K_2*2`
(dim `2t+1`: C7 15, C13 27, C19 39) in *some* coordinates,
plus `ker Sigma subseteq <d0Coords>`. It does not need a
recomputation of the Selmer group.

## 0. Headline

1. **The snippet as written computes neither sigma nor
   Selmer.** Its rows are one sign row plus one valuation-
   parity row per `factorpadic` factor at each bad prime.
   Unit characters are declared (`unit_row`) and never
   computed. Kernel of that matrix is "even valuation at
   bad primes + positive sign", which is not
   `Sel^(2)` (Selmer classes are in `Im delta_v subseteq
   ker N_v` at bad `v`, not local squares there) and not
   `ker sigma` (which is a statement at `v=2` only, in
   full `K_2*/K_2*2` coordinates). Do not paste it in.
2. **The `idealstar` suggestion is genuinely good, with
   three corrections** (§2, toy-verified): modulus is
   `P_2^{2e+1}` for the prime *ideal* `P_2` (not `(2)^{2e+1}`);
   `cycmod=2` does **not** quotient by squares in PARI
   2.15.4 — take `ideallog(...) % 2` manually; and
   `ideallog` must only ever be fed the unit part
   `alpha/pi_2^{v(alpha)}`, never raw `alpha`
   (representation-dependent silent garbage, toy F9).
   With those, idealstar coordinates at t=3 give rank
   7/7 on the sigma-patch candidate pool and satisfy G0
   (`coord(-z) = coord(4-1/z)`), at ~70x lower marginal
   cost than `nfhilbert` at deg 5.
3. **Recommendation: keep `nfhilbert` pairing as primary**
   (already spec'd in `sigma_export_patch.md`, gamma
   spanning certificate, gamma exported for halving),
   **add idealstar coordinates as an independent
   cross-check block** in the same export, gated on a C7
   timing run for the `idealstar` structure computation
   at deg 13 / modulus `P_2^{27}` before promising
   C13/C19 (`P_2^{51}` / `P_2^{75}`, structure cost
   unmeasured). Agreement gate: `ker Sigma_idealstar =
   ker Sigma_hilbert`, `sigmaD0` zero/nonzero agreement,
   both ranks full. That checks the *implementation* of
   B2a coordinates two independent ways; the theory
   identification stays labelled either way.

## 1. Snippet flaws, in severity order

- **F1 (fatal, math): wrong matrix.** See headline 1.
  Local square-class coordinates at a place `P|p` need
  `dim K_P*/K_P*2 = [K_P:Q_p] + 1` rows (p odd) or
  `[K_P:Q_2] + 2` rows (p=2) — at `P_2` that is `2t+1`
  rows, snippet gives 1 valuation row. And rows at *all*
  bad primes plus sign, with kernel read as candidate
  Selmer, conflates three different objects: ambient
  `U_S` coordinates, Selmer local conditions
  (`Im delta_v`, computed in the exporters via beta
  pairing rows), and sigma at 2. `S` and `pts` inputs
  are unused; `M_norm`/`M_loc`/`img_pts` in the header
  are never produced; no norm row is computed despite
  the header claiming `N(u) in (Q*)^2` is imposed
  (exporters already have a norm matrix; sign row is
  not a norm row, and on the norm-square subspace sign
  is redundant since signature is `(1,t-1)`).
- **F2 (fatal, model conflation):** header says
  `K = Q(theta)`, `f = 4R_{2t}-3`, theta in `(-4,-3)`,
  uniformizer `theta^{(d+1)/2}/2`. In repo terms
  `(-4,-3)` contains the real root of `g_{2t}` (z-model;
  t=3: `z = -3.016...`), while `theta = 1/z = -0.331...`
  is the real root of `f_t`. And `v(theta) = -2`, so
  `theta^t/2` has valuation `-2t-e`, not 1; the
  uniformizer is `z^t/2`. `x_minus_T(K,0)` returns
  `Mod(-x, K.pol)`: that is `-theta` only if `K.pol`
  is `f_t`, and `-z` if `K.pol = g_{2t}` — same square
  class, different element, and every downstream
  valuation/coordinate computation cares which.
  Normalisation must be pinned to the repo declaration
  before any of this code is adapted (G0 exists exactly
  to catch this).
- **F3 (fatal, D0 check):** "append the row for `D_0`
  and check `matrank(concat(M_loc, v_D0))`" is not a
  meaningful test. `v_D0` must be a coordinate/pairing
  *vector* of `sigma(d0)` in the same coordinates as
  the columns of `Sigma`, not the element `-theta`
  appended to an F2 matrix; and `D_0 notin 2J(Q_2)` is
  `sigmaD0 != 0`, while condition (1) is
  `ker Sigma subseteq <d0Coords>` — neither is a rank
  increase of `M_loc` by a row (that tests whether a
  functional is outside the row space, the dual
  question). Repo design already records `sigmaD0`
  zero/nonzero with no gate on it (either is
  consistent; cond1 handles both).
- **F4 (does not run):** verbatim snippet fails to load
  in gp 2.15.4: `nfeltmod(K, gens[j])` is missing its
  third argument (error at load, function never
  defined), and `K.deg` is not a valid component for
  nf/bnf structures (`poldegree(K.pol)`; `K.pol` is
  valid). `nf_list` is computed and unused.
  `nfinit(f)` is recomputed inside the sign-row loop
  for every generator.
- **F5 (valuation row wrong in general):**
  `valuation(norm(gj), p) % 2` for a `factorpadic`
  factor of residue degree `f_i` computes
  `f_i * v_{P_i}(gj) mod 2`, which is identically 0
  when `f_i` is even — information loss at any bad
  prime with an even-degree component. Correct
  primitive is `idealval(nf, gj, P_i) % 2` with
  `P_i` from `idealprimedec`. (At `P_2`, `f=1`, so the
  t=3 toy row `[0,0,0,1]` happened to match true
  valuation parity — the one place it cannot fail.)
- **F6 (element shapes):** `lift(gens[j])` +
  `subst(..., Mod(x,fi))` assumes every ambient
  generator is a polmod in the power basis. Exporter
  ambient bases include `bnfisprincipal` generators
  (integral-basis coordinate columns in some scripts)
  and pinned elements like `z^t/2`, `-1-z`; shapes
  differ per script (sigma patch §3 table). Any
  adapted code must normalise via `Mod(elt, g)` after
  shape conversion and assert, as `sigStage` does.
- **F7 (precision discussion moot/mis-scaled):** units
  mod `4*pi_2` is the right idea — `v(4*pi_2) = 2e+1`,
  quotient `O_K/P_2^{2e+1}`, and `1 + m^{2e+1}` are
  local squares (Hensel, derivative valuation `e`;
  stoll §2). But "precision `>= 2e+4` in 2-adic digits"
  conflates `P_2`-adic exponent with 2-adic digits
  (factor `e` apart), and `factorpadic(f,2,16)` fixed
  precision is not the binding issue: with no unit
  character computed at all, no precision choice makes
  the snippet detect unit squares.
- **F8 (`idealstar` call as suggested):**
  `idealstar(K, p^(2e+1), 2)` — third argument is
  `flag` (2 = explicit generators), so `cycmod` is
  omitted; and if `p` is the rational prime 2 then
  `(2)^{2e+1} = P_2^{e(2e+1)}`, a far deeper modulus
  than intended (structure cost blow-up; coordinates
  would still separate squares in principle, since
  `1+P_2^{e(2e+1)}` are squares, but nothing is gained).
  Correct call: `idealstar(nf, idealpow(nf,P2,2*e+1), 2, 2)`
  with `P2 = idealprimedec(nf,2)[1]`, `e = P2.e`
  asserted `= 2t-1`, `P2.f = 1` asserted.
- **F9 (`ideallog` representation trap, toy-verified):**
  `ideallog` on a non-unit errors for `z` but silently
  returns a vector for `1/pi_2`, `1/z`, `4-1/z`
  (fraction representatives get reduced somehow);
  raw `ideallog(1/pi_2) % 2 != 0` even though the unit
  part of `1/pi_2` is 1. So raw-alpha logs are
  representation-dependent garbage. Always strip:
  `v = idealval(nf,alpha,P2)`, assert
  `idealval(nf, alpha/pi_2^v, P2) == 0`, log only that.
  Denominators coprime to `P_2` are fine
  (`ideallog(1/3)%2 = ideallog(3)%2` at t=3, verified;
  negation is invisible mod 2).

## 2. Toy t=3: idealstar coordinates done correctly

`g = x^5+4(x^4+x^3+x^2+x+1)`, `nf=nfinit(g)`, disc 89424,
signature `(1,2)`, `P_2` unique above 2, `e=5`, `f=1`,
`pi_2 = z^3/2`, `v(pi_2)=1`, `v(z)=2`.
`bid = idealstar(nf, P_2^{11}, 2, 2)`:

- `bid.cyc = [16,4,2,2,2,2]`, order 1024
  `= |(O_K/P_2^{11})*|`. ** `cycmod` has no effect:**
  flag-0 structure identical for cycmod absent/1/2/3/4
  (order 1024, same cyc). PARI's "modulo cycmod-th
  powers" does not produce `(O/P^{2e+1})*/squares`
  (which has order `2^6`). Coordinates are therefore
  `ideallog(nf,u,bid) % 2`, 6 bits, plus valuation
  parity = 7 bits `= 2t+1`. Well-definedness needs
  every `bid.cyc` component even (true here; residue
  field `F_2` so no odd torsion expected in general —
  assert it in code, do not assume).
- Modulus exponent scan: `#cyc` grows 0,1,1,2,2,3,3,4,4,5,6
  for `k=1..11` and stabilises at 6 components for
  `k=12,13` (orders keep growing). `k = 2e+1 = 11` is
  exactly where the component count reaches `2t`;
  smaller `k` under-separates unit square classes.
  This is the finite shadow of `1+m^{2e+1} subseteq
  K_2*2` and is the right exponent, for the stated
  reason.
- Sanity values: `log(1) = 0`, `log(1+pi_2^{11}) = 0`,
  `log(-1)%2 = [0,0,1,1,0,1]`,
  `log(1+pi_2^{10})%2 = [0,0,0,0,0,1]` (deepest unit
  direction detected, as it must be: `1+pi_2^{10}` is
  not a local square, `1+pi_2^{11}` is).
- G0: unit-part logs of `-z` (v=2) and `4-1/z` (v=-2)
  both `[0,0,1,0,1,1]`, valuation parities both even,
  so `coord(-z) = coord(4-1/z)`. Matches nfhilbert
  pairvec equality on the same pool.
- Rank: coordinates of the sigma-patch candidate pool
  (ambient `[-1,fu1,fu2,pi_2]`, `-1,z,2`, `1+pi_2^k`
  k=1..12, `1+z^k` k=1..6; 25 elements) form a
  `7 x 25` F2 matrix of rank 7. Same pool, nfhilbert
  pairing matrix rank 7. Two coordinate systems, same
  separation on the pool.
- Cost at deg 5: idealstar structure sub-10ms
  (below `gettime` resolution here), 1000 `ideallog`
  = 7ms, 1000 `nfhilbert` at `P_2` = 505ms. Marginal
  per-element cost strongly favours idealstar;
  structure cost at deg 13/25/37 with modulus norm
  `2^{27}/2^{51}/2^{75}` is the unmeasured risk and
  the reason for the C7 timing gate. (Sigma patch
  worst case C19 is ~28k nfhilbert calls; at t=3 rates
  that is ~15s, at deg 37 unknown — stage timing in
  the exporters will price both.)

Corrected coordinate function (function-wrapped per
sigma patch §5; `nf`, `g` globals as in `sigStage`):

```gp
\\ coord2(alpha) in F2^(2t+1): [v mod 2; ideallog(unit part) mod 2]
\\ bid from idealstar(nf, P2^(2e+1), 2, 2); pi2 uniformizer, v=1.
coord2(alpha, P2, pi2, bid) = {
  my(v = idealval(nf, alpha, P2), u = alpha / pi2^v, lg);
  if(idealval(nf, u, P2) != 0, error("coord2: unit part not a unit"));
  lg = ideallog(nf, u, bid) % 2;
  concat([v % 2], Vec(lg));
};
\\ Pre-asserts at bid construction:
\\   P2.e == 2*t-1 && P2.f == 1 && idealval(nf,pi2,P2) == 1
\\   #bid.cyc == 2*t && all components even
\\ Gates after computing coords on ambient + pool:
\\   rank(coord matrix on pool) == 2*t+1
\\   coord2(-z) == coord2(4-1/z) == coord2 of d0 representative
```

## 3. idealstar vs nfhilbert for the export

| | nfhilbert pairing (current spec) | idealstar coordinates |
|---|---|---|
| Object | rows gamma, entry `(1-(gamma,a_i))/2` | columns coord(alpha), direct |
| Spanning cert | augmented rank `2t+1` (gamma pool) | `#bid.cyc = 2t`, all even, + pool rank |
| Pool uncertainty | gamma pool might not span (export `complete:false`) | none for coordinates; structure computation might be slow |
| Marginal cost | ~0.5ms/call deg 5, up to ~28k calls C19 | ~0.007ms/log deg 5, amb logs total |
| Structure cost | none | unmeasured deg>=13, modulus `2^{2e+1}` norm |
| Halving (cond2) reuse | gamma exported, pairing vectors for Y | Y classes need global reps + coord2; same approximation issue, no gamma |
| Verifier | linear algebra recomputed; symbols labelled B2a | linear algebra recomputed; logs labelled B2a; optional reconstruction check `u = prod bid.gen_i^{log_i} mod P_2^{2e+1}` if bid.gen + modulus HNF exported (Python quotient-ring arithmetic, extra work) |
| Failure mode | incomplete gamma pool | idealstar time/memory; ideallog representation trap F9 if unstripped |

Both need the same labelled theory bridge (coordinates
really are `K_2*/K_2*2`, i.e. coord(alpha)=0 iff alpha
local square: for idealstar this is `1+m^{2e+1}`
squares + component count; for nfhilbert, Hilbert
nondegeneracy + gamma spanning). Neither is
Python-recomputable from first principles at export
sizes; both export matrices the verifier checks
linear-algebraically. Hence cross-check, not replace:
agreement of `ker Sigma` between two unrelated PARI
mechanisms is strong implementation evidence, and
disagreement localises the bug before cond1 is trusted
at C13 (the real gate).

Export additions if adopted (per curve, inside
`stollSigma` block): `idealstarCoords` (`(2t+1) x amb`),
`idealstarSigma` (`= idealstarCoords * kernelBasis`),
`idealstarCyc`, `idealstarModulusExp = 2e+1`,
`bidGenCoeffs` (integral-basis coords of `bid.gen`,
flag=2 makes them explicit; note last generator may
be a rational integer, t=3 gens end in `5`),
`coordD0`, `coordMinusZ`, `coord4MinusTheta`,
`kerAgreement : bool` (verifier-recomputed from the
two Sigma matrices, not trusted). RESULT tokens:
`idealstar_ms=`, `ker_agree=`. Timing gate order:
C7 export run measures idealstar at deg 13; only then
decide C13/C19 inclusion. If idealstar structure is
slow at C7, drop the cross-check and keep nfhilbert
only — cond1 does not depend on it.

## 4. What to tell the user / patch disposition

- Snippet: not usable as-is (F1–F6); the valuation-row
  idea is already subsumed by exporter norm/local rows,
  and sigma needs full local coordinates, not rows at
  all bad primes.
- `idealstar` suggestion: adopted in corrected form
  (§2) as cross-check, pending C7 timing. The two
  double-checks they raised were the right instincts
  (modulus `P_2^{2e+1}` / `4*pi_2` is correct;
  D0-vs-`2J(Q_2)` is `sigmaD0 != 0`) but both stated
  forms needed correction (F3, F8, F9).
- No exporter files edited here (disjoint scope);
  main agent to fold §2 block + §3 export fields into
  `sigma_export_patch.md` application step, or spawn
  that as its own swarm slot. Nothing committed.

## Friction footer

- Slowed by: snippet's model conflation (F2) — every
  quantity (root interval, uniformizer, `x_minus_T`)
  is correct in one of the two models and wrong in
  the other, so each had to be checked against repo
  normalisation individually; and PARI `cycmod`
  semantics, which do not do what the name suggests
  (only visible by running the toy scan).
- Guessed: idealstar structure cost at deg 13/25/37
  (C7 timing gate specified instead of extrapolated);
  all-even `bid.cyc` in general (assert specified);
  nfhilbert per-call cost scaling with degree.
- Rule that would help: user/external code snippets
  entering the pipeline get a load-and-toy-run audit
  (verbatim load, t=3 toy, model/normalisation check
  against the declaration) before any paste-in, and
  PARI function suggestions state argument positions
  (`flag` vs `cycmod`) plus one toy output — both
  traps here (F4, F8) are invisible from the signature
  alone.
