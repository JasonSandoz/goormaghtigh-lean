# Fast local rows for Selmer export — no `nfhilbert` per candidate

Date: 2026-12-19. FOCUS H2 swarm 2/10, disjoint scope: this file
only. No Lean, no git, no heavy CAS run. Design spec for the four
exporters (`c7/c13/c19_selmer_export.gp`, `selmer_export_general.gp`);
nothing here changes the exported matrix, only how its local rows are
computed. Companion: `drafts/idealstar_crosscheck_patch.md` (σ
coordinates at 𝔓₂), `drafts/sigma_export_patch.md`.

## 0. Problem

Current local-row stage (`selmer_export_general.gp:129-130,443-471`,
same shape in per-t scripts):

```
pairing(alpha,beta,prs) = prod(i, nfhilbert(nf,alpha,beta,prs[i]));
rowfor(beta,prs) = vector(ambientDim, j, (1-pairing(gens[j],beta,prs))/2);
```

For each rational candidate `y0` (bound `SELMER_CAND_MAX`, default
2000) it forms `beta = y0 - 1/z`, computes a full ambient-length row
(`ambientDim × #prs` `nfhilbert` calls), plus isotropy pairings
against already-selected betas — and discards the row unless it
increases the span. Worst case at C19 (ambient 52, up to ~7 primes
above a place): order 2000 × 52 × #prs ≈ 10⁵–10⁶ `nfhilbert` calls
per place, at deg 37, some at primes above P51-scale rational
primes where `nfhilbert` cost is unmeasured. This is the named
beta-stage cost risk in every Branch A/B pipeline draft. Almost all
of that work is redundant: the pairing is bilinear and factors
through a small finite F₂-space.

## 1. Key factorisation

Fix a finite place `v ∈ S`, `prs` = primes of K above `v`. The row
functional is

```
row_v(beta) : a ↦ Σ_{𝔭|v} (a, beta)_𝔭   (additive F₂ notation)
```

i.e. the Cassels pairing of `beta` against ambient generators,
summed over `𝔭|v`. Both arguments enter only through their classes
in the finite F₂-vector space

```
V_v = Π_{𝔭|v} K_𝔭^*/K_𝔭^*2,   dim V_v = Σ_{𝔭|v} (2 + [K_𝔭:Q_v]-ish)
```

precisely `dim K_𝔭^*/squares = 2` for odd 𝔭 with residue char ≠ 2
(uniformiser parity + unit Legendre), and `= [K_𝔭:Q₂] + 2` at
𝔭|2 (for our totally ramified 𝔓₂: `2t+1`, matching
`localDim 2t+1` in the σ block). So:

- Choose F₂-coordinates `coord_v : K^* → V_v` once per place.
- The Hilbert pairing on `V_v` is a fixed symmetric F₂-matrix `H_v`
  (block-diagonal over 𝔭|v), computed **once per place**.
- `row_v(beta)_j = coord_v(gens[j])ᵀ · H_v · coord_v(beta)` —
  pure F₂ linear algebra thereafter.
- Isotropy `pairing(beta,beta')=1` and span-increase tests are the
  same dot product in coordinate space; no row is materialised for
  a rejected candidate.

`nfhilbert` is then called only to build `H_v`: `dim V_v`² calls per
place, on fixed basis representatives — e.g. C19 at v=2:
`39² = 1521` calls once (vs per-candidate), odd places `≤ (2·#prs)²`
each, trivial. Everything per-candidate becomes one coordinate
computation of `beta`, which is cheap by either route in §2.

This is the same trick the σ stage already half-uses (pairing matrix
over a candidate pool, `sigma_export_patch.md`); the local-row stage
just never got it because rows were computed candidate-by-candidate
inside the search loop.

## 2. Coordinate computation, by place type

### 2.1 Odd v (all v ∈ S, v ≠ 2): explicit, no structure computation

For odd 𝔭, `K_𝔭^*/squares ≅ F₂²` via
`(v_𝔭(a) mod 2, Legendre(unit part))`. PARI primitives, all cheap
even at P51-scale 𝔭 (no `idealstar` modulus, no discrete log in a
large group — the Legendre symbol is one norm + one powering in
F_p):

```
coord_odd(a, pr):                       \\ pr odd prime ideal
  e = idealval(nf, a, pr)               \\ valuation
  u = a / pi^e                          \\ pi = uniformiser, fixed per pr
  r = nfmodpr(nf, u, pr)                \\ residue class in k_pr
  leg = kronecker(norm(r), p)           \\ norm k_pr -> F_p, then Legendre
  return [e % 2, (1-leg)/2]
```

Notes / traps:

- Uniformiser `pi` per 𝔭: take `idealgen`-style generator once
  (e.g. from `idealprimedec` data / `pr[2]`-type element with
  `idealval = 1`, asserted at setup). Changing `pi` by a unit
  changes coordinates by a fixed F₂-linear automorphism; `H_v`
  computed in the same coordinates absorbs it. What matters is
  consistency within the run, and the exported provenance (§4)
  naming the choice.
- `norm(r)`: norm from residue field `k_𝔭 = F_{p^f}` to F_p.
  Legendre of the unit part in `k_𝔭^*/squares` equals
  `kronecker(N(u), p)` since `N(u)^{(p-1)/2} = u^{(p^f-1)/2}`.
  Do **not** use `kronecker` on a lift of `r` to Z — wrong when
  f > 1 (the C13 269-audit primes and split large primes are
  exactly where f > 1 occurs).
- `a` may be fractional (ambient gens include S-unit generators
  with denominators; `beta = y0 - 1/z`). `idealval` handles
  fractional ideals/elements; ensure `a` is passed as polmod, not
  lifted to a polynomial with rational coefficients that `nfmodpr`
  then misreads. Assert `idealval(nf, u, pr) == 0` before `nfmodpr`
  in debug/toy runs; drop assert in production only after C7
  calibration passes.
- Basis representatives for `H_v`: `[pi, unit_nonsquare]` where
  `unit_nonsquare` is any element with coord `[0,1]` — find by
  testing small integral-basis elements / `1 + pi^k` candidates at
  setup, assert coord. Then `H_𝔭` is 2×2 from 3 `nfhilbert` calls
  (symmetry: assert `H[1,2]==H[2,1]`, diagonal from
  `(a,a)=(a,-1)` — compute, don't assume).

### 2.2 v = 2 (totally ramified 𝔓₂): `idealstar` coordinates

Reuse the σ cross-check machinery verbatim
(`idealstar_crosscheck_patch.md` §2): `bid = idealstar(nf,
𝔓₂^{2e+1}, 2, 2)`, `coord2(a)` = valuation parity + `ideallog` of
unit part mod 2, dim `2t+1`. It is already designed, toy-verified
at t=3, and gated C7-first for structure cost. Two changes of use:

1. It stops being only a cross-check: with `H_2` built from
   `nfhilbert` on the `bid.gen` representatives
   (`(2t+1)²` calls once: C7 225, C13 729, C19 1521), local rows
   at v=2 — the place with the largest beta target, `t-1` — are
   dot products. The σ block and the v=2 local rows then share
   one coordinate system, and `ker Σ` vs local-row consistency
   becomes a free internal check instead of two mechanisms to
   reconcile.
2. Timing gate from the cross-check patch still applies
   (structure cost unmeasured at deg 25/37, no internal timeout).
   Fallback if `idealstar` is slow at C13/C19: keep current
   per-candidate `nfhilbert` **only at v=2**, fast path at odd v.
   That fallback is still a large win (odd places are where
   P51-scale primes live) and must be a flag, not a code fork:
   `LOCAL_ROWS_FAST=0/1/2` (0 = legacy everywhere, 1 = odd fast
   only, 2 = all fast), default per curve set from C7 log.

   Alternative v=2 coordinates without `idealstar`, if structure
   cost bites: explicit basis of `K₂^*/squares` via
   `{π} ∪ {1 + π^k}`-type generators and coordinates via
   logarithm series / successive approximation mod `𝔓₂^{2e+1}`.
   More code, more sign/branch traps; only build if the C7/C13
   timing gate actually fails. Do not pre-build.

### 2.3 What does not work / do not substitute

- **Global reciprocity shortcut**: `Σ_{𝔭|v} (a,beta)_𝔭 =
  Σ_{w∉{v}} …` trades one place for all others; ambient gens are
  S-units so most terms vanish, but the remaining places are
  exactly S — no saving, and it entangles the norm row. Skip.
- **Caching `nfhilbert` results by candidate**: candidates are
  distinct `y0`; cache hit rate ~0. The redundancy is bilinear,
  not literal.
- **`bnfisprincipal`-based local coordinates**: wrong tool, that
  cost belongs to ambient construction, untouched here.

## 3. Restructured stage (drop-in)

Per place `v`, replacing the candidate loop body:

```
setup_v:  coords_gens[j] = coord_v(gens[j])        \\ ambientDim coords, once
          H_v            = pairing matrix on coord basis (nfhilbert, once)
          G_v            = matrix with rows coords_gens[j]^T H_v   \\ F2
search:   for y0 in candidates:
            beta = y0 - 1/z
            c = coord_v(beta)                       \\ cheap, §2
            if c in span{coord_v(beta_i)} + ker-functional... : skip
            \\ span test in V_v / annihilator, dim <= 2t+1, not ambientDim
            if isotropy dot products c^T H_v c_i == 0 for all i
               and row = G_v * c increases row span:
                   select beta, append row, record witness y0
```

Span-increase test: maintain selected coordinate vectors; a
candidate matters iff `G_v·c` is outside the current row span —
equivalently `c` outside `span{c_i} + ker G_v`. Precompute a basis
of `ker G_v` once (F₂ nullspace, small) and test membership in
coordinate space. This also fixes a latent inefficiency: currently
isotropy is asserted for every candidate that increases span,
including ones later found dependent in row space; coordinate
tests are free, so assert isotropy for **every** candidate with
`beta` in the image — a stronger self-check at lower cost.
(Isotropy failure = beta not in Im δ_v or pairing/coordinate bug;
keep it an assertion, same as now.)

Candidate generation unchanged (`y0` rational scan, `norm(beta) =
f(y0)/4` assert kept — it is cheap and catches model drift).
Early termination unchanged: stop at beta target
(`t-1` at v=2, `#prs-1` at odd v). If the scan exhausts
`SELMER_CAND_MAX` short of target, error message unchanged.

Complexity, C19 worst place (v=2, ambient 52, target 18):
legacy ≈ candidates × 52 `nfhilbert` (deg 37) + isotropy;
fast = 1521 `nfhilbert` once + 52 `coord2` + per-candidate one
`ideallog`. Odd place above P51: legacy candidates × 52 × #prs
`nfhilbert` at huge prime; fast = ≤ (2#prs)² `nfhilbert` once +
per-candidate `idealval`/`nfmodpr`/norm-Legendre.

## 4. Export / verifier impact

- `kernelCert.localMatrix`, `localWitnesses`, `betaSpanDims`:
  **byte-identical in shape and values** if coordinates are right.
  This is a computation-path change, not a schema change; schema
  v2 consumers and the Lean instantiation template are untouched.
- Add provenance block (additive, verifier ignores unknown fields
  or is taught them in same patch):
  `"localRowsFast": {"mode": 0|1|2, "H": {v: H_v}, "coordDims":
  {v: dim}, "uniformisers": "asserted val 1", "nfhilbertCalls":
  count}`. Exporting `H_v` lets the verifier check
  `row = G_v · coord(beta)` only if coords of gens/betas are also
  exported — optional; cheaper verifier check is the existing one
  (matrix rank, d0 ∈ ker, span dims). Recommend exporting `H_v` +
  gens coords + selected beta coords anyway: ~52×39 bits at C19,
  negligible, and it makes the fast path auditable without
  rerunning PARI. Verifier then recomputes every local row by dot
  product and compares to `localMatrix` — a real check of the new
  code path, in Python, in milliseconds.
- RESULT tokens: add `localfast=<mode>` and per-place stage timing
  already exists (`stage("local v=...")`); keep both, so C7 log
  prices legacy vs fast directly if run in mode 1 first.

## 5. Validation gates (in order, none skippable)

1. **Toy t=3** (general exporter, known ker 1): modes 0/1/2 give
   identical `localMatrix` (diff JSON), `H_v` symmetric, isotropy
   asserts pass. Light GP, minutes.
2. **C7 calibration run**: mode 2 if `idealstar` timing gate
   passes, else mode 1. Assert: ker dim 1, d0 ∈ ker, beta spans
   6 / targets at odd v, σ rank 15 — i.e. every existing gate,
   unchanged. Additionally spot-check 3 selected rows against
   legacy `rowfor(beta,prs)` computed inline for those betas only
   (ambient × #prs `nfhilbert`, once) — direct equality, not just
   same kernel. This is the one place legacy code stays, behind a
   `LOCAL_ROWS_SPOTCHECK=1` flag, removed after C13.
3. **C13**: mode from C7 timing; 269-audit stage consumes rows the
   same way (beta rows at 269 are one more odd place — fast path
   applies, f>1 Legendre trap in §2.1 is live there; spot-check
   one 269 row). ker 3 target / σ rank 27 gates unchanged.
4. **C19**: same; P51 place is the payoff case — log per-place
   timing to confirm the beta stage is no longer the risk.

Failure handling: any gate mismatch ⇒ revert that curve to mode 0
for the production export, keep fast-path output as diagnostic,
log in STATUS same turn. Never ship a matrix whose rows came from
a path that failed its spot-check, and never silently mix modes
within a place.

## 6. Implementation order

1. Odd-place coordinates + `H_v` + restructured loop in
   `selmer_export_general.gp` behind `LOCAL_ROWS_FAST` (env,
   default 0 until toy gate passes).
2. Toy t=3 three-mode diff.
3. Port to c7 script (or run C7 via general script if that is the
   queue decision), C7 calibration + spot-check.
4. v=2 via existing idealstar block; flip defaults per timing.
5. Verifier: recompute rows from exported `H_v`/coords.
6. C13/C19 scripts get the identical block (copy, not re-derive —
   per agents.md adapted-imports rule, first green verbatim).

Estimated saving: beta stage from unmeasured 10⁵–10⁶ `nfhilbert`
calls at deg 25/37 to ~10³ once + cheap coordinates; the remaining
export cost is `bnfinit`/ambient/`bnfsunit`, which is measured and
small. This removes `nfhilbert`-at-large-prime from the risk
register for local rows (σ candidate pool still has its own
pairing matrix — same factorisation applies there if it ever
dominates; not in this scope).

## Friction footer

- Trouble: local-row stage recomputes a bilinear pairing
  candidate-by-candidate; every pipeline draft since C7 has
  carried "nfhilbert cost at large prime unmeasured" as a risk
  instead of factoring through `V_v`. The σ stage got the
  pairing-matrix treatment, the beta stage didn't — same
  mechanism, applied in one place only.
- Rule: any stage computing pairings of many candidates against a
  fixed set must state the finite F₂-space the pairing factors
  through, its dimension, and the once-only cost of the pairing
  matrix, before per-candidate call counts are quoted as a risk.
  Coordinate choices (uniformiser, residue norm) are stated in
  the brief/export provenance, with the f>1 Legendre trap named.
- Expected effect: beta-stage cost becomes measured-and-small at
  C7 calibration; C13/C19/Branch A pipeline drafts drop the
  nfhilbert risk line; spot-check gate catches coordinate bugs at
  C7 (ker 1, cheap) rather than C19.
