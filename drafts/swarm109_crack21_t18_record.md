# swarm109 — crack21 t18 (u, v, coords) records; deg-15 coords adjudicated

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA; one light Python
recomputation (EXIT:0, ~3.5s) reusing `drafts/crack19.py:
reconstruct_v_exact` (PARI sqrt per factor + CRT, as in crack21) and
`drafts/mumford_gap.py:Slice` / `drafts/orbit_coords.py` for coords,
plus an independent exact long-division check written for this sheet.
H2 OPEN; `delta_paid=0`, `closes=0`. This sheet discharges artefact
owed #2 of `drafts/swarm108_t18_c19_enlarged_feasibility.md` §4
(t18 crack21 (u,v) record + deg-15 coords mismatch). It does not
close t18, does not give cond2 at t18, and does not change the span:
**t18 span stays 10/11, gap 1, enlarged-Γ vacuity still infeasible.**

Curve: `X^2 = f_18(y)`, `f_18 = 4*R_36(y) - 3 = 1 + 4*(y + ... + y^35)`
(coeffs low→high `[1] + [4]*35`, deg 35, genus 17), per
`mumford_gap.f_coeffs(18)`. Selmer export pinned:
`drafts/t18_selmer_fast_v3.json`, sha256
`4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850`;
kerDim=11, kerDimUpper=11, isoUsed=0 (GRH-conditional computed kernel;
certify still owed at t18 — swarm108 §5 ceilings stand whole).
All coefficient lists below are low→high. `v` is given up to sign
(`(u, -v)` is the involuted divisor; kernel coords depend on `u` only
via `delta = (-1)^m rev_u(z) * (z if m odd)`, `Slice.beta_of_u`).

## 1. Machine-checkable records

```json
{
  "slice": "t18", "t": 18, "kerDim": 11,
  "selmer_export": "drafts/t18_selmer_fast_v3.json",
  "selmer_sha256": "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850",
  "f_coeffs_low_to_high": "1 + 4*(y+...+y^35)",
  "base_span_orbit_plus_D0": 9,
  "hits": [
    {
      "label": "crack21_t18_deg14",
      "u": [1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1],
      "v": [-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2],
      "coords": [1,0,0,1,0,1,1,1,0,1,0],
      "header_coords": [1,0,0,1,0,1,1,1,0,1,0],
      "header_coords_match": true,
      "q_v2_minus_f_over_u": [0,-4,4,0,4,8,4,0,0,-4,8,0,4,-4,-8,-4,0,0,0,-4,-4,-4],
      "w_f_mod_u": [13,4,-20,-4,-4,16,28,-4,4,8,24,20,-4,-20],
      "norm_f_mod_u": 933267001237561, "norm_sqrt": 30549419,
      "u_factorisation": "irreducible deg 14",
      "local_coords": [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,0,1,0,0,1,0,0,1,0,0,1,1,1,1,0],
      "rank_base_plus_hit": 10
    },
    {
      "label": "crack21_t18_deg15",
      "u": [-1,1,0,1,-1,0,0,-1,1,-1,1,0,1,1,0,1],
      "v": [-1,0,-4,0,-2,4,-2,0,-2,0,0,-2,0,-2,2],
      "coords": [0,1,0,0,0,1,1,1,0,1,0],
      "header_coords": [0,1,0,0,1,0,1,0,0,0,0],
      "header_coords_match": false,
      "q_v2_minus_f_over_u": [0,4,0,4,-8,0,-12,12,-4,8,-12,4,-4,4,-8,-4,0,4,0,-4,-4],
      "w_f_mod_u": [37,-76,12,4,120,-28,-52,-4,-32,72,-32,16,-24,32,72],
      "norm_f_mod_u": 122171941197109772721, "norm_sqrt": 11053141689,
      "u_factorisation": "(y^2+y+1)*(y^13-y^12+y^11+y^10-2y^9+2y^8-y^7-y^2+2y-1)",
      "local_coords": [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,0,0,1,1,0,0,0,1,0,0,1,1,0,0],
      "rank_base_plus_hit": 10,
      "rank_base_plus_header_coords": 9
    }
  ],
  "rank_base_plus_both_recomputed": 10,
  "xor_coords_deg14_deg15_recomputed": [1,1,0,1,0,0,0,0,0,0,0],
  "xor_recomputed_in_base_span": true,
  "xor_coords_deg14_deg15_header": [1,1,0,1,1,1,0,1,0,1,0],
  "xor_header_in_base_span": false,
  "span_enlarged": "10/11", "gap": 1,
  "closing_test_c11": [0, 0]
}
```

Both `v` have integer coefficients (denominators all 1), `deg v =
deg u - 1`, `u` monic and separable (`gcd(u, u') = 1`, checked), so
each `(u, v)` is a genuine Mumford pair, not merely a norm-square
filter pass. The deg-15 `u` is reducible (`Phi_3` times an irreducible
deg-13 factor, sympy `factor_list`); separability still holds and the
CRT reconstruction in `reconstruct_v_exact` is exactly the path that
produced `v`.

## 2. Exact checks performed (all EXIT:0)

1. **Exact division, independent of the reconstruction path.**
   For each hit, `v^2 - f_18` was formed over `Q` (Fractions) and
   divided by the monic `u` by hand-written long division:
   remainder is the zero vector of length `deg u` in both cases,
   with quotient `q` as recorded above, i.e. `v^2 - f_18 = u * q`
   exactly over `Z`. This is the certificate `u | v^2 - f_18`;
   it can be re-checked from §1 alone with integer arithmetic
   (convolve `u*q`, compare against `v^2 - f_18`), no CAS needed.
2. **Norm corroboration.** `Norm(f_18 mod u)` recomputed
   (`mumford_gap.norm_in_algebra` on `w = f_18 mod u`, recorded
   above): deg14 `933267001237561 = 30549419^2`, deg15
   `122171941197109772721 = 11053141689^2` — matching swarm108 §2.
   (Filter only; item 1 is the certificate.)
3. **Coords recomputed, not transcribed.** `Slice(18)` (D0 calibration
   asserted inside `Slice`; base orbit+D0 span re-derived as 9,
   kerDim 11), then `coords_of_beta(beta_of_u(u))` per hit gives the
   `coords` and `local_coords` in §1. `sigma(coords)` was also
   computed from the export `sigmaMatrix` for both the recomputed
   and header vectors (they differ at deg15, as they must if the
   coords differ; sigma is injective here since kerSigmaDim=0).
4. **Span arithmetic.** `f2_rank(base + [coords]) = 10` for each hit
   separately; `f2_rank(base + both) = 10`; xor of the two recomputed
   coords vectors lies in the base span. So each hit raises 9→10 and
   they give the same new direction mod base — exactly crack21's
   stated classification. Last coord `c11 = 0` for both, so neither
   meets swarm108's closing test (`c11 = 1`); gap 1 stands.

## 3. Adjudication of the deg-15 mismatch

**Verdict: the crack21 header coords `[0,1,0,0,1,0,1,0,0,0,0]` are a
transcription error; the recomputed `[0,1,0,0,0,1,1,1,0,1,0]` is
correct. The header `u` is correct.** Three independent reasons:

- The header `u` is a genuine hit: exact `v` exists (§2.1) and the
  norm is a square (§2.2). So the error is not in `u`.
- The header coords vector lies **inside the base span**
  (`rank(base + [header]) = 9 = rank(base)`). If it were the true
  coords, the deg-15 hit would not raise the span at all —
  contradicting crack21's own run classification, which was computed
  in-code from the `kernel` variable (`new_local > span` ⇒ raising),
  not from the docstring. The docstring is the only place the wrong
  vector appears; it is a hand transcription of run output.
- The recomputed coords satisfy every stated property of the hit:
  raises 9→10 alone, same new direction mod base as deg14
  (xor in base span), combined span 10. The header vector fails the
  "same new direction" property too (xor with deg14 coords is not in
  the base span, §1). The deg-14 header coords, by contrast, match
  recomputation exactly, so this is a single-vector transcription
  slip, not a coords-convention drift.

Consequence: quote deg15 coords only as `[0,1,0,0,0,1,1,1,0,1,0]`.
Nothing downstream changes: span 10/11 and gap 1 were already
correctly stated in swarm108 (deg14 alone raises, coords verified),
and no artefact is known to have consumed the wrong deg-15 vector
(it raised nothing beyond deg14 under either vector, since even the
wrong vector lies in base+deg14). `drafts/crack21.py`'s docstring
still carries the wrong vector; fixing it is a separate edit outside
this sheet's write scope — flagged here, not done.

## 4. Ceilings

Coords/span are relative to the GRH-conditional computed kernel
(certify owed at t18, `delta_paid=0`); isoUsed=0 / kerDimUpper=11 so
no C19-style kernel-deficiency caveat, but GRH removal is untouched.
These records discharge only the (u,v,coords) artefact debt: still
owed before any t18 enlarged-Γ row are a closing generator with
`c11 = 1`, the orbit-cond2 verifier artefact for t18, generator
registry spec pins, and Coleman/saturation lanes (swarm108 §4 items
1, 3, 4, 5). No q computed, no cond2 claim of any sign at t18,
`closes=0`, H2 OPEN.

RESULT swarm109_crack21_t18_record deg14_v=[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2] deg15_v=[-1,0,-4,0,-2,4,-2,0,-2,0,0,-2,0,-2,2] exact_division_u_divides_v2_minus_f18=1,1 deg14_coords_match_header=1 deg15_coords=[0,1,0,0,0,1,1,1,0,1,0] deg15_header_coords_wrong=1 header_in_base_span=1 span=10/11 gap=1 closing_c11=0,0 delta_paid=0 closes=0 EXIT:0

Friction footer: the mismatch survived because crack21's hits were
recorded as header prose (u + coords, no v), so no artefact on disk
could be re-divided or re-coordinatised without rerunning machinery
— and the one vector that was wrong was precisely the one no
downstream number depended on, so nothing tripped over it. The
recovery itself was cheap (~3.5s) once attempted: `reconstruct_v_exact`
+ `Slice` already existed. Smallest fixing rule (swarm108's, now
instantiated for t18): every span-raising hit lands as a JSON
(u, v, q, coords) record with `v^2 - f = u*q` checkable by integer
convolution alone, in the same commit/sheet that first quotes its
span; header docstrings cite the record, never restate coords.
Measure: next feasibility sheet verifies span from records alone,
zero header-transcription mismatches; crack21 docstring correction
is the first test of whether the rule gets applied retroactively.
