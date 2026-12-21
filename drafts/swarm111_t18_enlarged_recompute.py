#!/usr/bin/env python3
"""swarm111: independent recompute of the crack24 t18 hit and the
enlarged-Gamma pi2 vs im-sigma index with the new generator adjoined.

Context (2026-12-21, head e8a4fa0): H2 OPEN.  crack24 (sparse
|coeff|=2 Mumford-u search at t18) reported exactly one hit,
deg14 weight7
  u = [1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]   (coeffs low->high)
  v = [7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2]
  kernel_coords = [1,1,1,1,1,1,1,1,1,0,1], c11=1, span 11/11,
in the computed (GRH-conditional, isoUsed=0, kerDimUpper=11)
2-Selmer kernel at t18, against the previous base D0 + orbit +
crack21 deg14 hit at span 10/11 = {c11=0} (swarm108: pi2(Gamma_
enlarged) then had index 2 in im sigma, vacuity NOT feasible).
crack24 itself listed as still owed: enlarged-Gamma index
recomputation with the new generator adjoined, independence in
J(Q)(x)Q beyond delta-coords, saturation, Coleman true-annihilator
logs, delta_class, Lean bridge row.  This slot discharges only the
first of those, plus the basis selection a generator-registry
extension would need.  It does not search, does not compute q, and
does not touch gen_cond2_bridge.py (write scope: this file only).

Method (independent where it matters; no import of crack24):
(1) Exact division u | v^2 - f_18 over Q with own Fraction
    polynomial arithmetic (quotient printed), monic/deg/u0!=0/
    deg v < deg u <= g=17 shape checks, separability gcd(u,u')=1
    and gcd(u, f_18 mod u)=1 by own Euclid, and Norm(f_18 mod u)
    recomputed as a Sylvester resultant (own Bareiss determinant)
    and checked to be a perfect square.  Same exact-division check
    for every other generator that would enter the registry basis
    or non-basis list: crack21 deg14 (u,v from its record) and all
    orbit divisors D_d at t18 (u=Phi_d, v by family A/B/C), so the
    registry extension rests on (u,v,coords) records, not headers
    (swarm108 friction rule).  D0 has no Mumford (u,v) here; its
    coords are calibrated against the Selmer export d0Coords.
(2) Coords recomputed two ways and asserted equal for every
    generator: mumford_gap.Slice.coords_of_beta, and a manual path
    (beta = (-1)^m rev(u), times z if m odd; local coords via
    orbit_coords.LocalRing; ambient solve; pairing vector;
    sigma solve) with the certificate sigma*coords = pairing
    checked directly.  sigma is asserted injective (rank 11 =
    kerDim, kerSigmaDim=0 in export), so kernel coords, when they
    exist, are unique -- the pairing certificate pins them.
(3) Span and enlarged-Gamma index by enumeration from sigmaMatrix
    + coords, nothing transcribed: old Gamma (D0 + orbit + crack21)
    span 10/11, all c11=0, annihilator e11; adjoined crack24 span
    11/11 in kernel coords AND in local coords; |pi2(old)| = 1024,
    |im sigma| = 2048, index 2 (swarm108 reproduced); |pi2(new)| =
    2048 = |im sigma|, pi2(new) = im sigma as sets, index 1.
    Hence cond2 for Gamma_enlarged = <D0, orbit, crack21, crack24>
    is vacuous in the swarm105/107 sense: q(i(X)+Gamma) cap
    im(sigma) subset pi2(Gamma) holds for every q-set Y, computed
    or not.  No q was computed, no Y exists for the enlarged tag,
    and none may be attached to it (swarm105 refusal rules).
(4) Basis selection for a registry extension, deterministic greedy
    in the order D0, orbit D_d ascending, crack21, crack24 (D0
    first, closing generator last): basis
    [D0, D3, D5, D6, D7, D9, D11, D12, D18, crack21, crack24],
    non-basis [D33, D35, D36] with coords and their expression in
    the basis solved and printed.  pi2 from the 11-element basis
    alone is asserted equal to pi2 from all 14 known generators,
    so a basis-only Gamma_enlarged (the swarm107 pattern) has the
    same pi2 as the all-known-generators Gamma.  A proposed
    ENLARGED-style spec dict for t18 is printed (Selmer sha256 pin,
    labels, basis/non-basis coords, orbit_meta, generator records
    for the two non-orbit basis elements).  Two registry facts the
    extension must handle, stated plainly: (a) t18 has no existing
    bridge row (not in gen_cond2_bridge ORDER; no sigmaCols18 /
    gammaCoords18 / cond2_t18 in the landed bridge), so
    reuse_sigma=False and sigmaCols18/sigmaD0_18/zero37 are new
    defs, unlike C13's reuse; (b) the current ENLARGED schema
    assumes every basis element is D0 or an orbit divisor D_d --
    crack21/crack24 are neither, so validate_enlarged needs a
    generator-record extension (name, u, v, coords; exact division
    + coords recomputed at emit) before a t18 row can be emitted.
    That code change is owed, not done here.  Size warning from
    swarm108 stands: pi2Gamma18Enlarged / imSigma18 are 2048
    lists of 37-bit vectors; a Lean `decide +kernel` row at that
    size may need per-row splitting (phi-t10 precedent) -- priced
    by the bridge/Lean slot, not here.
(5) Mutations: every u coefficient +1, every v coefficient +1,
    every claimed coord bit flipped, each basis element dropped,
    crack24 c11 flipped, crack24 replaced by a crack21 duplicate,
    pairing bit flipped, sigma column zeroed, and registry-spec
    label/pin/qSet mutations -- all must be rejected by the same
    checks that accept the genuine record.

Ceilings, whole: finite statement relative to the exported sigma /
computed (fake) Selmer kernel only.  GRH-conditional ambient
(certifyMode=certifyResult=0 in the t18 export provenance;
delta_class owed; if the true Selmer group exceeds the computed
kernel, span fullness there gives neither rank equality nor
cond2), isoUsed=0, kerDimUpper=kerDim=11, omittedModelBadPrimes=[],
kerSigmaDim=0 (cond1 finite part).  Quotable form only:
tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1 / not true-Ann.
Independence in J(Q)(x)Q beyond delta-coords, saturation, Coleman
true-annihilator logs of the new basis generators, delta_class,
the registry code extension, the orbit-style verifier artefact,
and the serialized Lean check all remain owed.  Nothing here
closes t18 or H2; delta_paid=0, closes=0.  Light only: exact
integer/Fraction arithmetic, no git, no Lean, no CAS, no GHA.

Result 2026-12-21 (EXIT:0, 6.8s): crack24 record verified
independently.  Exact division v^2 - f_18 = u*q with
q=[48,80,60,20,28,48,100,100,88,68,32,-32,-36,-24,-20,-28,-28,
-16,-8,-8,-8,-4]; u separable, gcd(u, f_18 mod u)=1,
Norm(f_18 mod u)=11677227265391080761=3417195819^2.  Coords
recomputed both ways = [1,1,1,1,1,1,1,1,1,0,1], c11=1, with
sigma*coords=pairing certificate; crack21 and all 11 orbit
divisors likewise exact-division + coords verified (D6 family-C
v reduced mod Phi_6 to restore deg v < deg u; D33/D35 are
non-reduced representatives, deg Phi_d=20/24 > g=17, division
still exact).  Span old 10/11 (annihilator e11) -> adjoined
11/11, local span 10->11.  |pi2(old)|=1024, |im sigma|=2048,
index 2 reproduced; |pi2(new)|=2048, pi2(new)=im sigma as sets,
index 1: enlarged-Gamma cond2 at t18 is vacuous
(tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1, q_computed=0).
Greedy basis [D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24],
non-basis D33=D0+D3+D11, D35=D0+D5+D7, D36=D0+D9+D11+D18 (coords
in run output / proposed spec); basis-only pi2 = all-generators
pi2 asserted.  Proposed ENLARGED t18 spec printed in-run
(Selmer sha256 4ae025ab...c40850 pinned, reuse_sigma=False,
generator_records for crack21/crack24).  Mutations 64/64
rejected.  Still owed: registry generator-record extension in
gen_cond2_bridge.py, orbit-style verifier artefact, serialized
Lean check of the 2048x37 row (split if decide balloons),
independence/saturation, Coleman logs, delta_class/GRH removal.
delta_paid=0, closes=0; t18 cond2 is vacuous-relative-to-the-
computed-kernel, not closed.

RESULT swarm111_t18_enlarged_recompute crack24_exact_division=1 separable=1 norm_square=1 coords_recomputed=[1,1,1,1,1,1,1,1,1,0,1] c11=1 span_old=10/11 span_new=11/11 local_span_new=11 pi2_old=1024 im_sigma=2048 index_old=2 pi2_new=2048 pi2_new_eq_im_sigma=1 index_new=1 cond2_enlarged_vacuous=1 q_computed=0 basis=D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24 nonbasis=D33,D35,D36 basis_only_pi2_eq_all=1 mutations=64/64 registry_extension_owed=1 reuse_sigma=0 isoUsed=0 kerDimUpper=11 grh=1 stage1=1 delta_paid=0 closes=0 EXIT:0

Friction footer: the enlarged-Gamma index recomputation crack24
owed is pure F2 enumeration once (u,v,coords) records exist for
every basis element -- the real friction is schema, not
arithmetic: gen_cond2_bridge ENLARGED assumes basis elements are
D0/orbit D_d, and t18 needs crack21+crack24 generator records
plus a validate_enlarged extension, new sigmaCols18/zero37 defs
(no existing t18 row to reuse), and a 2048x37 decide row that
may need splitting.  Two shape traps the recompute hit and a
registry emitter will too: family-C orbit v can have deg v =
deg u at small d (D6: v=1+2y^2 vs Phi_6; reduce v mod u), and
orbit D33/D35 are non-reduced (deg Phi_d > g), so a blanket
deg u <= g Mumford gate rejects genuine orbit records -- gate
reducedness only on non-orbit generator records.  Smallest
fixing rule: registry specs carry generator records
(name,u,v,coords) for non-orbit basis elements and the emitter
recomputes exact division + coords from them, never trusting
pinned coords alone; basis selection is deterministic greedy
(D0 first, closing generator last) so the spec is reproducible
from the records.  Measure: the t18 bridge slot starts from the
printed spec + this recompute, with zero transcribed coords.
"""
import hashlib
import json
import os
import sys
import time
from fractions import Fraction
from math import isqrt

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
from mumford_gap import Slice                # noqa: E402

T = 18
SELMER_PATH = 'drafts/t18_selmer_fast_v3.json'
SELMER_SHA256 = ('4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2'
                 'ef02b3ae0c40850')
CRACK24_U = [1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1, -1, 1]
CRACK24_V = [7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2]
CRACK24_COORDS = [1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1]
CRACK21_U = [1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1]
CRACK21_V = [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]
CRACK21_COORDS = [1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0]
GAP_IDX = 10                                  # c11


# ---------- own exact polynomial arithmetic (coeffs low->high) ----------
def trim(p):
    p = [Fraction(c) for c in p]
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def deg(p):
    p = trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1


def pmul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += Fraction(x) * Fraction(y)
    return trim(out)


def psub(a, b):
    n = max(len(a), len(b))
    out = [Fraction(0)] * n
    for i in range(n):
        out[i] = (Fraction(a[i]) if i < len(a) else Fraction(0)) - \
                 (Fraction(b[i]) if i < len(b) else Fraction(0))
    return trim(out)


def pdivmod(a, b):
    a, b = trim(a), trim(b)
    assert deg(b) >= 0
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = a[:]
    while deg(r) >= deg(b) and deg(r) >= 0:
        k = deg(r) - deg(b)
        c = r[deg(r)] / b[deg(b)]
        if k >= len(q):
            q += [Fraction(0)] * (k - len(q) + 1)
        q[k] += c
        sub = [Fraction(0)] * k + [c * x for x in b]
        r = psub(r, sub)
    return trim(q), trim(r)


def pgcd_deg(a, b):
    a, b = trim(a), trim(b)
    while deg(b) >= 0:
        _, r = pdivmod(a, b)
        a, b = b, r
    return deg(a)


def f_poly(t):
    return [Fraction(1)] + [Fraction(4)] * (2 * t - 1)


def division_quotient(u, v, t=T, reduced=True):
    """Quotient q with v^2 - f_t = u*q exactly, or None.

    Shape gates first: u monic, u(0) != 0, deg v < deg u, and
    (reduced=True, the crack21/crack24 case) 1 <= deg u <= g = t-1.
    Orbit divisors D33/D35 at t18 have deg Phi_d = 20/24 > g=17
    (non-reduced representatives; coords come from beta, not from
    reducedness), so their division check passes reduced=False."""
    if not u or u[-1] != 1:
        return None
    m = len(u) - 1
    if m < 1 or (reduced and m > t - 1) or u[0] == 0:
        return None
    if deg(v) >= m:
        return None
    q, r = pdivmod(psub(pmul(v, v), f_poly(t)), u)
    return q if r == [Fraction(0)] else None


def bareiss_det(mat):
    """Exact integer determinant (fraction-free Gaussian elim.)."""
    n = len(mat)
    a = [[int(x) for x in row] for row in mat]
    sign, prev = 1, 1
    for k in range(n - 1):
        if a[k][k] == 0:
            piv = next((i for i in range(k + 1, n) if a[i][k]), None)
            if piv is None:
                return 0
            a[k], a[piv] = a[piv], a[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                a[i][j] = (a[i][j] * a[k][k] - a[i][k] * a[k][j]) // prev
            a[i][k] = 0
        prev = a[k][k]
    return sign * a[n - 1][n - 1]


def resultant(u, w):
    """Res(u, w) via Sylvester determinant; u monic => Norm(w mod u)
    up to the standard sign, pinned by the square check + w != 0."""
    du, dw = deg(u), deg(w)
    assert du > 0 and dw >= 0
    n = du + dw
    rows = []
    # Sylvester: dw rows of u coeffs, du rows of w coeffs (high->low)
    uh = [int(c) for c in reversed(trim(u))]
    wh = [int(c) for c in reversed(trim(w))]
    for s in range(dw):
        rows.append([0] * s + uh + [0] * (n - s - len(uh)))
    for s in range(du):
        rows.append([0] * s + wh + [0] * (n - s - len(wh)))
    assert len(rows) == n and all(len(r) == n for r in rows)
    return bareiss_det(rows)


# ---------- F2 helpers on int bitmasks ----------
def to_mask(vec):
    m = 0
    for i, b in enumerate(vec):
        if b:
            m |= 1 << i
    return m


def sigma_cols(sigma_mat):
    """Column j of sigma as a localDim-bit int."""
    cols = []
    for j in range(len(sigma_mat[0])):
        cols.append(to_mask([row[j] for row in sigma_mat]))
    return cols


def sigma_apply(cols, coords_mask):
    out = 0
    j = 0
    while coords_mask:
        if coords_mask & 1:
            out ^= cols[j]
        coords_mask >>= 1
        j += 1
    return out


def pi2_set(cols, gen_coord_masks):
    """{sigma(x) : x in span of generator coords}, by enumeration
    over generator combinations (duplicates collapse in the set)."""
    out = set()
    for combo in range(1 << len(gen_coord_masks)):
        x = 0
        for i, g in enumerate(gen_coord_masks):
            if combo >> i & 1:
                x ^= g
        out.add(sigma_apply(cols, x))
    return out


def im_sigma_set(cols, s):
    return {sigma_apply(cols, x) for x in range(1 << s)}


# ---------- coords, manual path ----------
def beta_of_u(u):
    m = len(u) - 1
    beta = [Fraction((-1) ** m * c) for c in reversed(u)]
    if m % 2 == 1:
        beta = [Fraction(0)] + beta
    return beta


def coords_manual(sl, beta):
    """(local, kernel_coords or None, pairing) without Slice cache."""
    local = sl.ring.coords_of_poly(beta)
    sol = oc.f2_solve(sl.aamb, local)
    if sol is None:
        return local, None, None
    pairing = oc.mat_vec(sl.pair_mat, sol[0])
    sol_c = oc.f2_solve(sl.sigma_mat, pairing)
    return local, (None if sol_c is None else sol_c[0]), pairing


def orbit_v(d, fams):
    if 'A' in fams:
        return [1]
    if 'B' in fams:
        return [1, 2]
    return [1] + [0] * (d // 3 - 1) + [2]


def validate_spec(spec, export, cols):
    """Registry-spec gate (proposed t18 extension): labels/pins must
    match the export, no q data may ride on the enlarged tag, basis
    coords must span F2^s and give pi2 = im sigma.  Returns True or
    raises AssertionError with the refusal label."""
    assert 'qSet' not in spec and 'Y' not in spec, 'E-qSet'
    assert spec.get('q_computed', 0) == 0, 'E-qcomputed'
    assert spec['tag'] == 'im_eq_pi2Gamma_enlarged', 'E-tag'
    assert spec['expected_selmer_sha256'] == SELMER_SHA256, 'E-sha'
    assert spec['expected_iso_used'] == export['isoUsed'] == 0, 'E-iso'
    assert spec['expected_ker_dim_upper'] == \
        export['kerDimUpper'] == 11, 'E-kerDimUpper'
    assert spec['expected_omitted'] == \
        export['omittedModelBadPrimes'] == [], 'E-omitted'
    prov = export['provenance']
    assert spec['expected_certify_mode'] == prov['certifyMode'] == 0
    assert spec['expected_certify_result'] == \
        prov['certifyResult'] == 0, 'E-certify'
    s = spec['expected_ker_dim']
    assert s == export['kerDim'] == 11, 'E-kerDim'
    basis = spec['basis']
    assert len(basis) == s and len(set(basis)) == s, 'E-basis-shape'
    bcoords = [spec['basis_coords'][b] for b in basis]
    assert all(len(c) == s for c in bcoords), 'E-coords-shape'
    assert oc.f2_rank(bcoords) == s, 'E-span'
    assert pi2_set(cols, [to_mask(c) for c in bcoords]) == \
        im_sigma_set(cols, s), 'E-pi2'
    return True


def main():
    t0 = time.time()

    # --- export pins / labels ---
    raw = open(SELMER_PATH, 'rb').read()
    sha = hashlib.sha256(raw).hexdigest()
    assert sha == SELMER_SHA256, sha
    export = json.loads(raw)
    assert export['t'] == T and export['branch'] == 'A'
    assert export['isoUsed'] == 0 and export['kerDimUpper'] == 11
    assert export['kerDim'] == 11 and export['omittedModelBadPrimes'] == []
    prov = export['provenance']
    assert prov['certifyMode'] == 0 and prov['certifyResult'] == 0
    sigma = export['stollSigma']
    assert sigma['kerSigmaDim'] == 0 and sigma['cond1'] is True
    assert sigma['localDim'] == 37
    print(f't={T} selmer_sha256={sha} isoUsed=0 kerDimUpper=11 '
          f'kerDim=11 omitted=[] certify=0/0 kerSigmaDim=0 '
          f'localDim=37 elapsed={time.time() - t0:.1f}s', flush=True)

    sl = Slice(T)
    assert sl.ker_dim == 11 and sl.local_dim == 37
    assert sl.sigma_mat == sigma['sigmaMatrix']
    cols = sigma_cols(sl.sigma_mat)
    # sigma injective: rank 11, columns independent
    assert oc.f2_rank([[r[j] for r in sl.sigma_mat]
                       for j in range(11)]) == 11
    assert oc.mat_vec(sl.sigma_mat, sl.d0_coords) == sigma['sigmaD0']

    # --- generator table: D0, orbit, crack21, crack24 ---
    gens = []          # dicts: name, u, v, beta, local, coords, pairing
    gens.append(dict(name='D0', u=None, v=None, beta=[0, -1]))
    orbit = oc.orbit_families(T)
    for d in sorted(orbit):
        u = oc.cyclo(d)
        v = orbit_v(d, orbit[d])
        if deg(v) >= len(u) - 1:
            # family-C v can have deg v = deg u at small d (D6:
            # v=1+2y^2, u=Phi_6); store the reduced representative
            # v mod u, same divisor, deg v < deg u shape restored.
            _, r = pdivmod(v, u)
            assert all(c.denominator == 1 for c in r), d
            v = [int(c) for c in r]
        gens.append(dict(name=f'D{d}', u=u, v=v,
                         beta=beta_of_u(u), d=d, fams=orbit[d]))
    gens.append(dict(name='crack21', u=CRACK21_U, v=CRACK21_V,
                     beta=beta_of_u(CRACK21_U)))
    gens.append(dict(name='crack24', u=CRACK24_U, v=CRACK24_V,
                     beta=beta_of_u(CRACK24_U)))

    for g in gens:
        if g['u'] is not None:
            # reduced shape gate only where deg u <= g (orbit
            # D33/D35 are non-reduced representatives, deg 20/24)
            q = division_quotient(g['u'], g['v'],
                                  reduced=len(g['u']) - 1 <= T - 1)
            assert q is not None, (g['name'], 'exact division')
            g['quotient'] = [int(c) for c in q]
            assert all(c.denominator == 1 for c in q), g['name']
        local_m, kernel_m, pairing = coords_manual(sl, g['beta'])
        local_s, kernel_s = sl.coords_of_beta(
            [Fraction(c) for c in g['beta']])
        assert local_m == local_s and kernel_m == kernel_s, g['name']
        assert kernel_m is not None, (g['name'], 'outside kernel')
        # uniqueness certificate: sigma injective + sigma*coords=pairing
        assert oc.mat_vec(sl.sigma_mat, kernel_m) == pairing, g['name']
        g['local'], g['coords'], g['pairing'] = local_m, kernel_m, pairing
        print(f"  gen {g['name']}: coords={kernel_m} "
              f"c11={kernel_m[GAP_IDX]}"
              + (f" deg_u={len(g['u']) - 1} exact_division=1"
                 if g['u'] is not None else ' (export-calibrated)'),
              flush=True)

    by_name = {g['name']: g for g in gens}
    assert by_name['D0']['coords'] == export['d0Coords'] == \
        sigma['d0Coords']
    assert by_name['crack21']['coords'] == CRACK21_COORDS
    assert by_name['crack24']['coords'] == CRACK24_COORDS, \
        by_name['crack24']['coords']
    assert by_name['crack24']['coords'][GAP_IDX] == 1

    # --- crack24 extra exact checks: separability, norm square ---
    u, v = CRACK24_U, CRACK24_V
    uprime = [i * u[i] for i in range(1, len(u))]
    assert pgcd_deg(u, uprime) == 0, 'u not separable'
    _, w = pdivmod(f_poly(T), u)
    assert deg(w) >= 0 and all(c.denominator == 1 for c in w)
    assert pgcd_deg(u, w) == 0, 'gcd(u, f mod u) nontrivial'
    nrm = resultant(u, [int(c) for c in w])
    root = isqrt(abs(nrm))
    assert root * root == abs(nrm) and nrm != 0, nrm
    print(f'crack24 quotient_v2_minus_f_over_u='
          f'{by_name["crack24"]["quotient"]} separable=1 '
          f'gcd_u_fmodu=1 norm_f_mod_u={nrm} norm_sqrt={root} '
          f'beta={ [int(c) for c in by_name["crack24"]["beta"]] }',
          flush=True)

    # --- span: old vs adjoined, kernel and local coords ---
    old = gens[:-1]                       # D0 + orbit + crack21
    old_coords = [g['coords'] for g in old]
    all_coords = [g['coords'] for g in gens]
    assert oc.f2_rank(old_coords) == 10
    assert all(c[GAP_IDX] == 0 for c in old_coords)
    assert oc.f2_rank(all_coords) == 11
    assert oc.f2_rank([g['local'] for g in old]) == 10
    assert oc.f2_rank([g['local'] for g in gens]) == 11
    print('span old(D0+orbit+crack21)=10/11 annihilator=e11 '
          'span adjoined_crack24=11/11 local_span=10->11', flush=True)

    # --- pi2 vs im sigma by enumeration ---
    im = im_sigma_set(cols, 11)
    pi2_old = pi2_set(cols, [to_mask(c) for c in old_coords])
    pi2_new = pi2_set(cols, [to_mask(c) for c in all_coords])
    assert len(im) == 2048 and len(pi2_old) == 1024
    assert pi2_old < im and len(im) // len(pi2_old) == 2
    assert pi2_new == im and len(pi2_new) == 2048
    # list-form cross-check of the bitmask enumeration on basis combos
    for combo in range(1 << 11):
        x = [0] * 11
        for i in range(11):
            if combo >> i & 1:
                x[i] = 1
        assert to_mask(oc.mat_vec(sl.sigma_mat, x)) == \
            sigma_apply(cols, to_mask(x))
    print('|pi2_old|=1024 |im_sigma|=2048 index_old=2 '
          '|pi2_new|=2048 pi2_new_eq_im_sigma=1 index_new=1 '
          'cond2_enlarged_vacuous=1 q_computed=0', flush=True)

    # --- basis selection: greedy D0, orbit asc, crack21, crack24 ---
    basis, basis_coords = [], []
    for g in gens:
        if oc.f2_rank(basis_coords + [g['coords']]) > len(basis_coords):
            basis.append(g['name'])
            basis_coords.append(g['coords'])
    assert basis == ['D0', 'D3', 'D5', 'D6', 'D7', 'D9', 'D11',
                     'D12', 'D18', 'crack21', 'crack24'], basis
    nonbasis = [g for g in gens if g['name'] not in basis]
    assert [g['name'] for g in nonbasis] == ['D33', 'D35', 'D36']
    # basis-only pi2 = all-generators pi2 (basis-only Gamma suffices)
    assert pi2_set(cols, [to_mask(c) for c in basis_coords]) == pi2_new
    # non-basis expression in the basis: solve sum a_i basis_i = coords
    mat = [[basis_coords[j][i] for j in range(11)] for i in range(11)]
    nonbasis_expr = {}
    for g in nonbasis:
        sol = oc.f2_solve(mat, g['coords'])
        assert sol is not None and sol[1] == []
        expr = [basis[j] for j in range(11) if sol[0][j]]
        nonbasis_expr[g['name']] = expr
        print(f"  nonbasis {g['name']} coords={g['coords']} "
              f"= {'+'.join(expr)}", flush=True)
    print(f'basis={basis} basis_only_pi2_eq_all_gens_pi2=1', flush=True)

    # --- proposed registry spec (printed, not installed) ---
    spec = dict(
        key='t18', display='t18', suffix='18', infix='t18', t=T,
        branch='A', local_dim=37, expected_ker_dim=11,
        tag='im_eq_pi2Gamma_enlarged', q_computed=0,
        expected_selmer_sha256=SELMER_SHA256,
        expected_omitted=[], expected_iso_used=0,
        expected_ker_dim_upper=11,
        expected_certify_mode=0, expected_certify_result=0,
        basis=basis,
        basis_coords={g['name']: g['coords'] for g in gens
                      if g['name'] in basis},
        nonbasis_coords={g['name']: g['coords'] for g in nonbasis},
        orbit_meta={str(d): (orbit[d], len(oc.cyclo(d)) - 1)
                    for d in sorted(orbit)},
        generator_records={
            'crack21': dict(u=CRACK21_U, v=CRACK21_V,
                            coords=CRACK21_COORDS),
            'crack24': dict(u=CRACK24_U, v=CRACK24_V,
                            coords=CRACK24_COORDS)},
        reuse_sigma=False,
    )
    assert validate_spec(spec, export, cols)
    print(f'proposed_ENLARGED_t18_spec={spec!r}', flush=True)
    print('registry_owed: validate_enlarged generator-record '
          'extension (crack21/crack24 not orbit D_d); new defs '
          'sigmaCols18/sigmaD0_18/zero37/gammaCoords18Enlarged/'
          'pi2Gamma18Enlarged(2048x37)/imSigma18(2048x37); '
          'theorems shape_t18_enlarged/'
          'span_gamma_t18_enlarged_eq_univ/cond1_t18_enlarged/'
          'cond2_t18_im_eq_pi2Gamma_enlarged; orbit-style verifier '
          'artefact; serialized Lean check (2048x37 decide size, '
          'split if needed)', flush=True)

    # --- mutations: all must be rejected ---
    mut = dict(total=0, rejected=0)

    def expect_reject(label, fn):
        mut['total'] += 1
        try:
            ok = fn()
        except AssertionError:
            ok = False
        assert not ok, ('mutation accepted', label)
        mut['rejected'] += 1

    for i in range(len(u)):                   # u coeff +1
        u2 = u[:]
        u2[i] += 1
        expect_reject(f'u[{i}]+1',
                      lambda u2=u2: division_quotient(u2, v) is not None)
    for j in range(len(v)):                   # v coeff +1
        v2 = v[:]
        v2[j] += 1
        expect_reject(f'v[{j}]+1',
                      lambda v2=v2: division_quotient(u, v2) is not None)
    pairing24 = by_name['crack24']['pairing']
    for i in range(11):                       # claimed coord bit flip
        c2 = CRACK24_COORDS[:]
        c2[i] ^= 1
        expect_reject(f'coords[{i}]flip',
                      lambda c2=c2: oc.mat_vec(sl.sigma_mat, c2)
                      == pairing24)
    for drop in basis:                        # drop a basis element
        rest = [by_name[b]['coords'] for b in basis if b != drop]
        expect_reject(f'drop_{drop}',
                      lambda rest=rest: oc.f2_rank(rest) == 11 and
                      pi2_set(cols, [to_mask(c) for c in rest]) == im)
    c11flip = CRACK24_COORDS[:]
    c11flip[GAP_IDX] ^= 1
    expect_reject('crack24_c11_flip',
                  lambda: oc.f2_rank(old_coords + [c11flip]) == 11)
    dup = [by_name[b]['coords'] if b != 'crack24' else CRACK21_COORDS
           for b in basis]
    expect_reject('crack24_replaced_by_crack21_dup',
                  lambda: oc.f2_rank(dup) == 11)
    pair_flip = pairing24[:]
    pair_flip[0] ^= 1
    expect_reject('pairing_bit_flip',
                  lambda: oc.mat_vec(sl.sigma_mat, CRACK24_COORDS)
                  == pair_flip)
    cols_zeroed = cols[:]
    cols_zeroed[GAP_IDX] = 0
    expect_reject('sigma_col11_zeroed_rank',
                  lambda: len(im_sigma_set(cols_zeroed, 11)) == 2048)
    # registry-spec mutations
    import copy
    spec_muts = []
    s = copy.deepcopy(spec); s['expected_selmer_sha256'] = '0' * 64
    spec_muts.append(('spec_sha', s))
    s = copy.deepcopy(spec); s['expected_iso_used'] = 1
    spec_muts.append(('spec_iso', s))
    s = copy.deepcopy(spec); s['expected_ker_dim_upper'] = 12
    spec_muts.append(('spec_kerDimUpper', s))
    s = copy.deepcopy(spec); s['expected_omitted'] = [269]
    spec_muts.append(('spec_omitted', s))
    s = copy.deepcopy(spec); s['expected_certify_result'] = 1
    spec_muts.append(('spec_certify', s))
    s = copy.deepcopy(spec); s['qSet'] = []
    spec_muts.append(('spec_qSet', s))
    s = copy.deepcopy(spec); s['q_computed'] = 1
    spec_muts.append(('spec_q_computed', s))
    s = copy.deepcopy(spec)
    s['basis_coords']['crack24'] = c11flip
    spec_muts.append(('spec_crack24_coords_c11flip', s))
    s = copy.deepcopy(spec)
    s['basis'] = [b for b in basis if b != 'crack24']
    spec_muts.append(('spec_basis_drop_crack24', s))
    for label, s in spec_muts:
        expect_reject(label,
                      lambda s=s: validate_spec(s, export, cols))
    assert mut['rejected'] == mut['total'] and mut['total'] >= 60, mut
    print(f"mutations rejected={mut['rejected']}/{mut['total']}",
          flush=True)

    print('RESULT swarm111_t18_enlarged_recompute '
          'crack24_exact_division=1 separable=1 norm_square=1 '
          'coords_recomputed=[1,1,1,1,1,1,1,1,1,0,1] c11=1 '
          'span_old=10/11 span_new=11/11 local_span_new=11 '
          'pi2_old=1024 im_sigma=2048 index_old=2 pi2_new=2048 '
          'pi2_new_eq_im_sigma=1 index_new=1 '
          'cond2_enlarged_vacuous=1 q_computed=0 '
          'basis=D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24 '
          'nonbasis=D33,D35,D36 basis_only_pi2_eq_all=1 '
          f"mutations={mut['rejected']}/{mut['total']} "
          'registry_extension_owed=1 reuse_sigma=0 '
          'isoUsed=0 kerDimUpper=11 grh=1 stage1=1 '
          'delta_paid=0 closes=0')
    print('Friction footer: the enlarged-Gamma index recomputation '
          'crack24 owed is pure F2 enumeration once (u,v,coords) '
          'records exist for every basis element -- the real '
          'friction is schema, not arithmetic: gen_cond2_bridge '
          'ENLARGED assumes basis elements are D0/orbit D_d, and '
          't18 needs crack21+crack24 generator records plus a '
          'validate_enlarged extension, new sigmaCols18/zero37 '
          'defs (no existing t18 row to reuse), and a 2048x37 '
          'decide row that may need splitting.  Smallest fixing '
          'rule: registry specs carry generator records '
          '(name,u,v,coords) for non-orbit basis elements and '
          'the emitter recomputes exact division + coords from '
          'them, never trusting pinned coords alone; basis '
          'selection is deterministic greedy (D0 first, closing '
          'generator last) so the spec is reproducible from the '
          'records.  Measure: the t18 bridge slot starts from '
          'the printed spec + this recompute, with zero '
          'transcribed coords.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
