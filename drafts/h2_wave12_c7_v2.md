# C₇ V2 — Coleman identification certificate decomposition

Date 2026-12-19. **No Lean run** (serialized coordinator queue;
staging/risks in draft footer). Draft:
`drafts/h2_wave12_c7_v2.lean.txt` (no `sorry`, no
`native_decide`; imports only `h2_c7_vanishes_cert` +
`h2_c7_log_tsum_cert`). Context: OBLIGATIONS rows 26/29/32,
`h2_c7_vanishes_design.md` (V1–V3), `h2_c7_v1_cert.md`
(V1 shrunk to one field, recheck owed), assembly v14
(`c7_vanishes_cert : C7VanishesCertExists c7L`, C7 atomic 5,
no GRH). This is the V2 analogue of the V1 shrink:
decomposition into named standard-theorem fields with all
finite/series content proved, **not a discharge**.

## 1. What V2 was hiding

V2 as stated: `c7Integral L x y = omegaEval L (logJ (pt x y))`
at integral points, `c7Integral L x y = (-1)^x·(diskIntegral
(c7DiskCoeffs (annA4 L)) y + centreConst L)`. Invisibly
packaged: (a) integral points lie in the two affine disks
(`y` even, centre `(0,0)` if `x` even, `(-1,0)` if `x` odd —
no `∞` disk); (b) the sign `(-1)^x` and odd centre `-L_ω`
(hyperelliptic involution); (c) centre constant `L_ω =
ω(L)` and its tie to `log D₀` (that tie is V1); (d) the
coefficient expansion of `ω = ω₀ + annA4 L·ω₄ + ω₅` on the
disk, i.e. `c7DiskCoeffs (annA4 L)` vs the basis
differentials; (e) convergence of the tiny-integral series
at `v₂(y) ≥ 1`, including integrality of `annA4 L`;
(f) the actual Coleman theorem. Items (a), (d), (e) are
finite/series algebra and are proved in the draft; (b) is
elementary algebraic geometry and becomes one named field;
(c) is separated so V1 and V2 are independent; only (f)
remains as Coleman content, in basis/even-disk form.

## 2. The decomposition

`C7V2Cert J` — abstract `J/D0/pt/logJ` as in the vanishes
cert, **no `L` parameter** (identification is independent
of the annihilator choice; that separation is part of the
gain). Four labelled fields:

| field | statement | source |
|---|---|---|
| V2a `pt_involution` | `pt (-1-x) y = -pt x y` at curve points | hyperelliptic involution `q + ιq ~ 2∞`, principal divisor of `y - y(q)`; standard AG, no Coleman content |
| V2b `log_tiny_zero/four/five` | `x` even ⇒ `logJ (pt x y) j = logJ D0 j + phiAff j y`, `j = 0,4,5` | Coleman integration on the `(0,0)` residue disk + log/Abel–Jacobi compatibility, basis differentials `ω_j = y^j dy/X`, exact tiny series `phiAff j y = ∑' n, h_n y^(n+j+1)/(n+j+1)` |

Deliberately absent, each checked against the derivation:
odd disk (V2a + even case, sign derived); centre `L_ω`
(centre is `logJ D0 j`; V1 ties it to `L j`, and
`centreConst L = omegaEval L L` is already checked);
components `1,2,3` (`ω` doesn't see them; centre-`L`
versions would be false at `Lcert`); normalisation
`pt 0 0 = D0` (V2b at `(0,0)` gives the three component
equalities since `phiAff j 0 = 0`; equality in `J` never
used); convergence hypothesis (proved, §3); `annA4`
integrality as a field (wiring hypothesis, discharged at
`c7L` from the unconditional shrunk log fields via
`annA4_valuation_of_shrunk`).

Why not split V2b further via an abstract Coleman integral
`colemanInt c x y` + pairing field `colemanInt c = ⟨c, log
pt⟩` + disk-expansion field? It adds a second abstract
function a supplier must define and match at the `∞`
basepoint, for the same total content; the basis/even-disk
expansion is the primitive statement a future Coleman
formalisation (or audited external computation) actually
supplies, exactly as `logJ (63•D0) j = tinyT j` is for V1.
Pairing for general `c` is stronger than needed and would
re-hide the annihilator combination that §3 now proves.

## 3. What the Lean draft proves

- `basisDiskCoeffs j m = h_{m-j}` (`m ≥ j`, else `0`):
  coefficients of `ω_j` on the `(0,0)` disk (`X = +H(y)`,
  `1/H = ∑ h_n y^n`, `hCoeff` checked upstream). Initial
  data and 2-integrality proved.
- `tinyIntegral d y = ∑' m, d_m y^(m+1)/(m+1)`, the
  generalised tiny integral. Needed because `diskIntegral`
  is normalised for `d₀ = 1` only — `diskIntegral
  (basisDiskCoeffs 4) y` would have leading term `y`, which
  is wrong for `ω₄`. `tinyIntegral_eq_diskIntegral`
  (`d₀ = 1`, split off `m = 0`) reconnects them.
- `tiny_summable`: integral `d`, `v₂(y) ≥ 1` ⇒ summable
  (term valuation `≥ (m+1) − v₂(m+1) ≥ (m+1)/2`; same
  nonarchimedean engine as `phiAff_summable`). Convergence
  is proved, not labelled.
- Linearity of `tinyIntegral` in `d`; coefficient identity
  `c7DiskCoeffs a = basis 0 + a·basis 4 + basis 5`
  pointwise (finite `by_cases` on `4 ≤ m`, `5 ≤ m`);
  `phiAff j = tinyIntegral (basisDiskCoeffs j)` (split off
  `j` zero terms). Hence `diskIntegral_c7_eq_phiAff`:
  `diskIntegral (c7DiskCoeffs a) y = phiAff 0 y + a·phiAff 4 y
  + phiAff 5 y` for integral `a`, even `y` (`y = 0` split
  off; else `v₂(y) ≥ 1` from checked
  `valuation_intCast_ge_one_of_even`). Integrality of `a`
  is load-bearing: for non-integral `a` the `tsum` defining
  `diskIntegral` need not equal the basis combination.
- `omegaEval_log_pt`: V2a+V2b ⇒ `ω(log [q-∞]) = (-1)^x·
  (diskIntegral (c7DiskCoeffs (annA4 L)) y + ω(log D₀))`,
  both parities (odd via involution partner `-1-x` even,
  curve equation by `ring`, log negates). Disk location
  `y` even is checked `even_y_of_curve`.
- `identification_of_v2` (+ `_shrunk` form): + V1
  components + `annA4 L` integral ⇒ V2 verbatim.
  `toVanishesCert`/`toVanishesCertExists`: + V3 at the same
  `D0/pt/logJ` ⇒ `C7VanishesCert J L` /
  `C7VanishesCertExists L`, the v14 slot.

## 4. Minimality / no hidden strength

Each labelled field is load-bearing at the abstract
interface: drop V2a and the odd disk is unconstrained
(countermodel: redefine `pt` on odd points, V2b untouched,
identification fails there — the sign is real content, now
named as involution rather than buried in a Coleman
field); drop any one of V2b `j = 0,4,5` and `ω` sees the
missing component (coefficients `1`, `annA4 L` — a unit at
`c7L` — `1`), so identification can fail with the other
two holding; drop V1 from the wiring and the centre is
`ω(log D₀) ≠ centreConst L` in general (V2 alone does not
know `L` — by design); drop `annA4` integrality and §3's
series identity is not available. Conversely V2a+V2b is
not stronger than V2 + known math: both are true standard
statements about the intended instantiation, and jointly
with V1 they are exactly the Coleman-expansion half of the
rank-1 Chabauty argument. No saturation, generator,
torsion, Sha, `∞`-disk, or GRH content enters.

## 5. Assembly integration / count

Supplier now provides, over one common `J/D0/pt/logJ`:
V1 (one field, `h2_c7_v1_cert`, at `Lcert63 = c7L`), V2
(this file, four fields, `L`-free), V3 (rank-one relation,
Selmer dim 1 unconditional); `annA4 c7L` integrality is
already unconditional in v14. Atomic count if adopted:
V2 `1 → 4`, C7 `5 → 8` (V1 3 + V2 4 + V3 1), leaf
`34 → 37`. Decomposition, not discharge — do not quote
either direction as Coleman progress. Leaf remains OPEN;
nothing here is Lean-green until the serialized check
(risks in draft footer: `tsum_add`/`tsum_mul_left` names,
`ErrGe`/`valuation_pow` forms in `tiny_summable`,
`sum_add_tsum_nat_add` tail identifications, beta-matching
in `tinyIntegral_add` rewrites, `phiAff_zero` simp,
parity/`map_neg` forms, existential constructor).

## 6. False variants to avoid

- V2b for all `x` without sign/centre flip: false on the
  odd disk. V2b with centre `L j`: merges V1 into V2 and
  double-counts it; with centre `L j` for `j = 1,2,3`:
  false at `Lcert` (vanishes design §3).
- `diskIntegral (basisDiskCoeffs j) y` as basis tiny
  integral for `j = 4,5`: wrong normalisation (leading
  term `y`); use `tinyIntegral`/`phiAff`.
- Truncated `phiAff`: identification false, same dead end
  as truncated `L`.
- Dropping `annA4 L` integrality from the wiring because
  "`diskIntegral` is defined anyway": the `tsum` value for
  a non-summable series is junk (`0` tail convention), and
  the basis identity can fail; at `c7L` integrality is
  free (unit), so there is no reason to.
- Replacing V2a+V2b by the single sign-included expansion
  `logJ (pt x y) j = (-1)^x·(logJ D0 j + phiAff j y)`:
  logically sufficient with V1, but re-hides the involution
  inside the Coleman field — the decomposition this file
  exists to make. Do not adopt.

## Dead-end entry draft (for `dead_end.md`)

> **2026-12-19 — C7 V2: sign/centre/coefficients/convergence
> are not Coleman content; do not re-merge them into the
> identification field.** V2 decomposes as involution
> `pt (-1-x) y = -pt x y` (elementary AG) + even-disk basis
> tiny expansion `logJ (pt x y) j = logJ D0 j + phiAff j y`
> (`j = 0,4,5`, the Coleman remainder), with disk location,
> coefficient identity `c7DiskCoeffs a = basis 0 + a·basis 4
> + basis 5`, summability, and linearity proved in
> `drafts/h2_wave12_c7_v2.lean.txt` (unchecked, no `sorry`).
> Centre must stay `logJ D0 j`, not `L j` (that tie is V1;
> `j = 1,2,3` centre-`L` is false at `Lcert`); basis tiny
> integrals are `phiAff j`/`tinyIntegral`, never
> `diskIntegral (basisDiskCoeffs j)` (wrong leading term
> for `j = 4,5`); `annA4 L` integrality is load-bearing for
> the series identity and free at `c7L`.
