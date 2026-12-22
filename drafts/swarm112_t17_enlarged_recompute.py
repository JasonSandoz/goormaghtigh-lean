#!/usr/bin/env python3
"""swarm112: independent recompute of the crack30 t17 hit and the
enlarged-Gamma pi2 vs im-sigma index with the new generator adjoined.

Context (2026-12-21, head 850d710): H2 OPEN.  crack30 (coeff-2
Mumford u deg5..12 weight5..8) reported HIT at t17, span 4/5 -> 5/5
in the computed (GRH-conditional ambient, isoUsed=2, kerDimUpper=7)
2-Selmer kernel, against the previous base D0 + orbit + crack21
deg16 hit at span 4/5 = {x4=0} (x4 = coord index 3; swarm108:
pi2(Gamma_enlarged) then had index 2 in im sigma, vacuity NOT
feasible, and the iso gate blocks quoting even a full-span result).
crack30 hits, all exact u | v^2-f_17 asserted there: raising
deg8 u=[1,-1,-2,1,2,0,-1,0,1], v=[5,-4,-10,10,16,0,-8,-6],
coords [1,1,1,1,0]; raising deg12
u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1],
v=[-9,-6,-8,6,4,10,4,8,-4,-6,-10,-2], coords [1,0,1,1,1];
non-raising deg12 u=[2,2,1,1,1,0,-1,-1,0,1,0,0,1],
v=[1,-2,-4,0,4,4,4,4,4,0,-4,-4], coords [1,1,1,0,1].
This slot mirrors swarm111_t18_enlarged_recompute.py: it discharges
only the enlarged-Gamma index recomputation crack30 owed, plus the
basis selection a generator-registry extension would need.  It does
not search, does not compute q, and does not touch
gen_cond2_bridge.py (write scope: this file only).

Method (independent where it matters; no import of crack30):
(1) Exact division u | v^2 - f_17 over Q with own Fraction
    polynomial arithmetic (quotient printed for the closing
    generator), monic/deg/u0!=0/deg v < deg u <= g=16 shape checks,
    separability gcd(u,u')=1 and gcd(u, f_17 mod u)=1 by own Euclid,
    and Norm(f_17 mod u) recomputed as a Sylvester resultant (own
    Bareiss determinant) and checked to be a perfect square.  Same
    exact-division check for every other generator that would enter
    the registry basis or non-basis list: crack21 deg16 and both
    other crack30 hits (u,v from their records) and all orbit
    divisors D_d at t17 (u=Phi_d, v by family A/B), so the registry
    extension rests on (u,v,coords) records, not headers (swarm108
    friction rule).  D0 has no Mumford (u,v) here; its coords are
    calibrated against the Selmer export d0Coords.
(2) Coords recomputed two ways and asserted equal for every
    generator: mumford_gap.Slice.coords_of_beta, and a manual path
    (beta = (-1)^m rev(u), times z if m odd; local coords via
    orbit_coords.LocalRing; ambient solve; pairing vector;
    sigma solve) with the certificate sigma*coords = pairing
    checked directly.  sigma is asserted injective (rank 5 =
    kerDim, kerSigmaDim=0 in export), so kernel coords, when they
    exist, are unique -- the pairing certificate pins them.
(3) Span and enlarged-Gamma index by enumeration from sigmaMatrix
    + coords, nothing transcribed: old Gamma (D0 + orbit + crack21)
    span 4/5, all x4=0, annihilator e4; adjoined crack30 deg8 span
    5/5 in kernel coords AND in local coords; |pi2(old)| = 16,
    |im sigma| = 32, index 2 (swarm108 reproduced); |pi2(new)| =
    32 = |im sigma|, pi2(new) = im sigma as sets, index 1.
    Hence cond2 for Gamma_enlarged = <D0, orbit, crack21, crack30>
    is vacuous RELATIVE TO THE COMPUTED KERNEL in the swarm105/107
    sense: q(i(X)+Gamma) cap im(sigma) subset pi2(Gamma) holds for
    every q-set Y, computed or not.  No q was computed, no Y exists
    for the enlarged tag, and none may be attached to it (swarm105
    refusal rules).  BUT the iso ceiling (below) means this is NOT
    quotable and NOT installable as a bridge row today.
(4) Basis selection for a registry extension, deterministic greedy
    in the order D0, orbit D_d ascending, crack21, crack30 deg8
    (closing generator), then the two remaining crack30 hits:
    basis [D0, D3, D11, crack21_deg16, crack30_deg8], non-basis
    [D31, D33, crack30b_deg12, crack30c_deg12] with coords and
    their expression in the basis solved and printed.  pi2 from
    the 5-element basis alone is asserted equal to pi2 from all 9
    known generators, so a basis-only Gamma_enlarged (the swarm107
    pattern) has the same pi2 as the all-known-generators Gamma.
    A proposed ENLARGED-style spec dict for t17 is printed (Selmer
    sha256 pin, labels incl. expected_iso_used=2 /
    expected_ker_dim_upper=7, kind-tagged generators in the current
    gen_cond2_bridge schema, basis/non-basis coords, orbit_meta,
    mumford_meta records for the four non-orbit generators).
    Registry facts the extension must handle, stated plainly:
    (a) t17 has no existing bridge row (ENLARGED_ORDER =
    [c13, t15, t18] at head 850d710; no sigmaCols17 / gammaCoords17
    / cond2_t17 in the landed bridge), so reuse_sigma=False and
    sigmaCols17/sigmaD0_17/zero35 are new defs; the lists are
    small (32 x 35-bit), no decide-size concern.  (b) The current
    ENLARGED schema already supports kind="mumford" generators
    (t18 row), so no schema extension is owed for crack21/crack30
    records.  (c) BLOCKER: validate_enlarged's label gate requires
    isoUsed=0 (and kerDimUpper=kerDim on the swarm108/orbit_cond2
    pattern); t17 export has isoUsed=2, kerDimUpper=7 != kerDim=5,
    so the spec is arithmetically valid but installable=0 until
    iso discharge (Route A) produces an isoUsed=0 re-export --
    which will have a new sha256 and may have different kerDim /
    coords, so this spec must be re-pinned and the recompute
    re-run then, not installed as-is.  This script asserts that
    refusal explicitly (validate_installable must reject).
(5) Mutations: every closing-generator u coefficient +1, every v
    coefficient +1, every claimed coord bit flipped, each basis
    element dropped, crack30 x4 flipped, crack30 replaced by a
    crack21 duplicate, pairing bit flipped, sigma column zeroed,
    every basis/non-basis coord bit flipped in the spec, and
    registry-spec label/pin/qSet/iso/kerDimUpper/installable
    mutations -- all must be rejected by the same checks that
    accept the genuine record.  In particular spec iso 2->0 and
    kerDimUpper 7->5 (laundering the iso ceiling into the spec)
    must be rejected against the export.

Ceilings, whole: finite statement relative to the exported sigma /
computed (fake) Selmer kernel only.  isoUsed=2, kerDimUpper=7 !=
kerDim=5: the true Selmer kernel could be larger (up to 7), in
which case full span in the computed 5-dim kernel gives neither
rank equality nor pi2 = im(sigma_true) nor cond2; iso discharge +
isoUsed=0 re-export + re-pin/recompute owed before any quotable
row.  GRH-conditional ambient (certifyMode=certifyResult=0 in the
t17 export provenance; delta_class owed), depUsed=0,
omittedModelBadPrimes=[], kerSigmaDim=0 (cond1 finite part).
Quotable form only: tag=im_eq_pi2Gamma_enlarged_relative_
computed_kernel, GRH=1, isoUsed=2, quotable=0, installable=0,
Stage-1 / not true-Ann.  Independence in J(Q)(x)Q beyond
delta-coords, saturation, Coleman true-annihilator logs of the new
basis generators, delta_class, the iso discharge, the orbit-style
verifier artefact, and the serialized Lean check all remain owed.
Nothing here closes t17 or H2; delta_paid=0, closes=0.  Light
only: exact integer/Fraction arithmetic, no git, no Lean, no CAS,
no GHA.

Result 2026-12-21 (EXIT:0, 3.6s): crack30 record verified
independently.  Exact division v^2 - f_17 = u*q with
q=[24,-20,-60,52,80,-48,-100,-80,-16,48,56,32,8,-20,-32,-20,
-12,0,8,4,0,-4,-8,-8,-4,-4]; u separable, gcd(u, f_17 mod u)=1,
Norm(f_17 mod u)=25375368535609=5037397^2.  Coords recomputed
both ways = [1,1,1,1,0], x4=1, with sigma*coords=pairing
certificate; crack21 deg16, both other crack30 hits and all 4
orbit divisors likewise exact-division + coords verified (D31/
D33 non-reduced representatives, deg Phi_d=30/20 > g=16, division
still exact; D31 coords = D0 coords).  Span old 4/5 (annihilator
e4) -> adjoined 5/5, local span 4->5.  |pi2(old)|=16,
|im sigma|=32, index 2 reproduced; |pi2(new)|=32, pi2(new)=
im sigma as sets, index 1: enlarged-Gamma cond2 at t17 is
vacuous RELATIVE TO THE COMPUTED KERNEL ONLY
(tag=im_eq_pi2Gamma_enlarged_relative_computed_kernel, GRH=1,
isoUsed=2, kerDimUpper=7, q_computed=0, quotable=0,
installable=0).  Greedy basis [D0,D3,D11,crack21_deg16,
crack30_deg8], non-basis D31=D0, D33=D0+D3+D11,
crack30b_deg12=D3+crack21_deg16+crack30_deg8,
crack30c_deg12=D0+D3+crack21_deg16 (coords in run output /
proposed spec); basis-only pi2 = all-generators pi2 asserted.
Proposed ENLARGED t17 spec printed in-run (Selmer sha256
7c4f7f18...8808769 pinned, expected_iso_used=2,
expected_ker_dim_upper=7, reuse_sigma=False, kind-tagged
generators + mumford_meta for crack21/crack30 x3) and the
install gate asserted to REFUSE it today (E-install-iso).
Mutations 94/94 rejected, incl. spec iso 2->0 / kerDimUpper
7->5 / installable 0->1 laundering.  Still owed: iso discharge
+ isoUsed=0 re-export + re-pin/recompute (new sha256, kerDim/
coords may move), orbit-style verifier artefact, serialized
Lean check of the 32x35 row, independence/saturation, Coleman
logs, delta_class/GRH removal.  delta_paid=0, closes=0; t17
cond2 is vacuous-relative-to-the-computed-kernel, not closed,
not quotable, not installable.

RESULT swarm112_t17_enlarged_recompute crack30_exact_division=1 separable=1 norm_square=1 coords_recomputed=[1,1,1,1,0] x4=1 span_old=4/5 span_new=5/5 local_span_new=5 pi2_old=16 im_sigma=32 index_old=2 pi2_new=32 pi2_new_eq_im_sigma=1 index_new=1 cond2_enlarged_vacuous_relative_computed_kernel=1 q_computed=0 quotable=0 installable=0 basis=D0,D3,D11,crack21_deg16,crack30_deg8 nonbasis=D31,D33,crack30b_deg12,crack30c_deg12 basis_only_pi2_eq_all=1 mutations=94/94 registry_blocked_iso=1 reuse_sigma=0 isoUsed=2 depUsed=0 kerDimUpper=7 kerDim=5 grh=1 stage1=1 delta_paid=0 closes=0 EXIT:0

Friction footer: mirroring swarm111 (t18) made the arithmetic
nearly free (3.6s, 94 mutations) -- the real friction at t17 is
the ceiling, not the index: span 5/5 + index 1 reads like the
t18/C13/t15 vacuity wins, but isoUsed=2/kerDimUpper=7 means
the computed kernel itself may be a proper subspace of the true
one, so the same numbers are unquotable and the spec
uninstallable until iso discharge re-exports at isoUsed=0 (new
sha256; kerDim/coords may move, so the spec must be re-pinned
and this recompute re-run, never installed as-is).  Smallest
fixing rule: every enlarged-Gamma recompute carries TWO gates --
arithmetic validity (pins match export exactly, iso/upper
included, laundering mutations rejected) and installability
(isoUsed=0 and kerDimUpper=kerDim, asserted to refuse when it
must) -- and RESULT lines at iso-gated slices say
vacuous_relative_computed_kernel + quotable=0/installable=0,
never bare cond2_enlarged_vacuous.  Secondary trap, same as
t18: orbit D31/D33 are non-reduced (deg Phi_d > g), so gate
reducedness only on mumford generator records.  Measure: the
iso-discharge slot re-runs this file against the new export
with only pins/labels changed; zero transcribed coords.
"""
import copy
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

T = 17
SELMER_PATH = 'drafts/t17_selmer_fast_v3.json'
SELMER_SHA256 = ('7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601d'
                 'da063ae1268808769')
CRACK21_U = [1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1]
CRACK21_V = [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4]
CRACK21_COORDS = [1, 1, 0, 0, 1]
CRACK30_U = [1, -1, -2, 1, 2, 0, -1, 0, 1]          # deg8, closing
CRACK30_V = [5, -4, -10, 10, 16, 0, -8, -6]
CRACK30_COORDS = [1, 1, 1, 1, 0]
CRACK30B_U = [1, 1, 2, 0, 0, -2, -1, -2, 0, 0, 2, 1, 1]   # deg12 raising
CRACK30B_V = [-9, -6, -8, 6, 4, 10, 4, 8, -4, -6, -10, -2]
CRACK30B_COORDS = [1, 0, 1, 1, 1]
CRACK30C_U = [2, 2, 1, 1, 1, 0, -1, -1, 0, 1, 0, 0, 1]    # deg12 non-raising
CRACK30C_V = [1, -2, -4, 0, 4, 4, 4, 4, 4, 0, -4, -4]
CRACK30C_COORDS = [1, 1, 1, 0, 1]
GAP_IDX = 3                                   # x4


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
    (reduced=True, the crack21/crack30 case) 1 <= deg u <= g = t-1.
    Orbit divisors D31/D33 at t17 have deg Phi_d = 30/20 > g=16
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


def validate_spec(spec, export, cols, pinned_coords):
    """Registry-spec arithmetic gate (proposed t17 spec): labels/pins
    must match the export exactly -- including isoUsed=2 and
    kerDimUpper=7, never laundered to 0/5 -- no q data may ride on
    the enlarged tag, basis/non-basis coords must equal the
    recomputed pins, basis coords must span F2^s and give
    pi2 = im sigma.  Returns True or raises AssertionError with
    the refusal label.  This gate does NOT make the spec
    installable; see validate_installable."""
    assert 'qSet' not in spec and 'Y' not in spec, 'E-qSet'
    assert spec.get('q_computed', 0) == 0, 'E-qcomputed'
    assert spec['tag'] == 'im_eq_pi2Gamma_enlarged', 'E-tag'
    assert spec['expected_selmer_sha256'] == SELMER_SHA256, 'E-sha'
    assert spec['expected_iso_used'] == export['isoUsed'] == 2, 'E-iso'
    assert spec['expected_dep_used'] == export['depUsed'] == 0, 'E-dep'
    assert spec['expected_ker_dim_upper'] == \
        export['kerDimUpper'] == 7, 'E-kerDimUpper'
    assert spec['expected_omitted'] == \
        export['omittedModelBadPrimes'] == [], 'E-omitted'
    prov = export['provenance']
    assert spec['expected_certify_mode'] == prov['certifyMode'] == 0
    assert spec['expected_certify_result'] == \
        prov['certifyResult'] == 0, 'E-certify'
    assert spec['installable'] == 0, 'E-installable-laundered'
    s = spec['expected_ker_dim']
    assert s == export['kerDim'] == 5, 'E-kerDim'
    basis = spec['basis']
    assert len(basis) == s and len(set(basis)) == s, 'E-basis-shape'
    assert [g['name'] for g in spec['generators']] == basis, \
        'E-generators-basis'
    assert all(g['kind'] in ('D0', 'orbit', 'mumford')
               for g in spec['generators']), 'E-generator-kind'
    assert all(g['name'] in spec['mumford_meta']
               for g in spec['generators']
               if g['kind'] == 'mumford'), 'E-mumford-meta'
    for name, coords in list(spec['basis_coords'].items()) + \
            list(spec['nonbasis_coords'].items()):
        assert coords == pinned_coords[name], ('E-coords-pin', name)
    bcoords = [spec['basis_coords'][b] for b in basis]
    assert all(len(c) == s for c in bcoords), 'E-coords-shape'
    assert oc.f2_rank(bcoords) == s, 'E-span'
    assert pi2_set(cols, [to_mask(c) for c in bcoords]) == \
        im_sigma_set(cols, s), 'E-pi2'
    return True


def validate_installable(spec, export):
    """Bridge-install gate: an enlarged row may be installed only
    on an isoUsed=0 export with kerDimUpper = kerDim (the
    validate_enlarged label gate / swarm108 pattern).  At t17
    today this MUST refuse: isoUsed=2, kerDimUpper=7 != kerDim=5.
    After iso discharge the re-export has a new sha256 (and
    possibly new kerDim/coords), so the spec must be re-pinned
    and this recompute re-run -- never installed as-is."""
    assert spec['expected_iso_used'] == export['isoUsed'] == 0, \
        'E-install-iso'
    assert spec['expected_ker_dim_upper'] == \
        export['kerDimUpper'] == export['kerDim'], 'E-install-upper'
    assert spec['installable'] == 1, 'E-install-flag'
    return True


def main():
    t0 = time.time()

    # --- export pins / labels ---
    raw = open(SELMER_PATH, 'rb').read()
    sha = hashlib.sha256(raw).hexdigest()
    assert sha == SELMER_SHA256, sha
    export = json.loads(raw)
    assert export['t'] == T and export['branch'] == 'A'
    assert export['isoUsed'] == 2 and export['depUsed'] == 0
    assert export['kerDimUpper'] == 7 and export['kerDim'] == 5
    assert export['omittedModelBadPrimes'] == []
    prov = export['provenance']
    assert prov['certifyMode'] == 0 and prov['certifyResult'] == 0
    sigma = export['stollSigma']
    assert sigma['kerSigmaDim'] == 0 and sigma['cond1'] is True
    assert sigma['localDim'] == 35
    print(f't={T} selmer_sha256={sha} isoUsed=2 depUsed=0 '
          f'kerDimUpper=7 kerDim=5 omitted=[] certify=0/0 '
          f'kerSigmaDim=0 localDim=35 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    sl = Slice(T)
    assert sl.ker_dim == 5 and sl.local_dim == 35
    assert sl.sigma_mat == sigma['sigmaMatrix']
    cols = sigma_cols(sl.sigma_mat)
    # sigma injective: rank 5, columns independent
    assert oc.f2_rank([[r[j] for r in sl.sigma_mat]
                       for j in range(5)]) == 5
    assert oc.mat_vec(sl.sigma_mat, sl.d0_coords) == sigma['sigmaD0']

    # --- generator table: D0, orbit, crack21, crack30 x3 ---
    gens = []          # dicts: name, u, v, beta, local, coords, pairing
    gens.append(dict(name='D0', u=None, v=None, beta=[0, -1],
                     kind='D0'))
    orbit = oc.orbit_families(T)
    for d in sorted(orbit):
        u = oc.cyclo(d)
        v = orbit_v(d, orbit[d])
        if deg(v) >= len(u) - 1:
            # family-C v can have deg v = deg u at small d;
            # store the reduced representative v mod u.
            _, r = pdivmod(v, u)
            assert all(c.denominator == 1 for c in r), d
            v = [int(c) for c in r]
        gens.append(dict(name=f'D{d}', u=u, v=v,
                         beta=beta_of_u(u), d=d, fams=orbit[d],
                         kind='orbit'))
    gens.append(dict(name='crack21_deg16', u=CRACK21_U, v=CRACK21_V,
                     beta=beta_of_u(CRACK21_U), kind='mumford'))
    gens.append(dict(name='crack30_deg8', u=CRACK30_U, v=CRACK30_V,
                     beta=beta_of_u(CRACK30_U), kind='mumford'))
    gens.append(dict(name='crack30b_deg12', u=CRACK30B_U,
                     v=CRACK30B_V, beta=beta_of_u(CRACK30B_U),
                     kind='mumford'))
    gens.append(dict(name='crack30c_deg12', u=CRACK30C_U,
                     v=CRACK30C_V, beta=beta_of_u(CRACK30C_U),
                     kind='mumford'))

    for g in gens:
        if g['u'] is not None:
            # reduced shape gate only where deg u <= g (orbit
            # D31/D33 are non-reduced representatives, deg 30/20)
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
              f"x4={kernel_m[GAP_IDX]}"
              + (f" deg_u={len(g['u']) - 1} exact_division=1"
                 if g['u'] is not None else ' (export-calibrated)'),
              flush=True)

    by_name = {g['name']: g for g in gens}
    assert by_name['D0']['coords'] == export['d0Coords'] == \
        sigma['d0Coords']
    assert by_name['crack21_deg16']['coords'] == CRACK21_COORDS
    assert by_name['crack30_deg8']['coords'] == CRACK30_COORDS, \
        by_name['crack30_deg8']['coords']
    assert by_name['crack30_deg8']['coords'][GAP_IDX] == 1
    assert by_name['crack30b_deg12']['coords'] == CRACK30B_COORDS
    assert by_name['crack30b_deg12']['coords'][GAP_IDX] == 1
    assert by_name['crack30c_deg12']['coords'] == CRACK30C_COORDS
    assert by_name['crack30c_deg12']['coords'][GAP_IDX] == 0

    # --- crack30 deg8 extra exact checks: separability, norm square ---
    u, v = CRACK30_U, CRACK30_V
    uprime = [i * u[i] for i in range(1, len(u))]
    assert pgcd_deg(u, uprime) == 0, 'u not separable'
    _, w = pdivmod(f_poly(T), u)
    assert deg(w) >= 0 and all(c.denominator == 1 for c in w)
    assert pgcd_deg(u, w) == 0, 'gcd(u, f mod u) nontrivial'
    nrm = resultant(u, [int(c) for c in w])
    root = isqrt(abs(nrm))
    assert root * root == abs(nrm) and nrm != 0, nrm
    print(f'crack30_deg8 quotient_v2_minus_f_over_u='
          f'{by_name["crack30_deg8"]["quotient"]} separable=1 '
          f'gcd_u_fmodu=1 norm_f_mod_u={nrm} norm_sqrt={root} '
          f'beta={ [int(c) for c in by_name["crack30_deg8"]["beta"]] }',
          flush=True)

    # --- span: old vs adjoined, kernel and local coords ---
    # old = D0 + orbit + crack21 (gens up to crack21_deg16)
    old = gens[:6]
    assert [g['name'] for g in old] == \
        ['D0', 'D3', 'D11', 'D31', 'D33', 'crack21_deg16']
    adjoined = old + [by_name['crack30_deg8']]
    old_coords = [g['coords'] for g in old]
    adj_coords = [g['coords'] for g in adjoined]
    all_coords = [g['coords'] for g in gens]
    assert oc.f2_rank(old_coords) == 4
    assert all(c[GAP_IDX] == 0 for c in old_coords)
    assert oc.f2_rank(adj_coords) == 5
    assert oc.f2_rank(all_coords) == 5
    assert oc.f2_rank([g['local'] for g in old]) == 4
    assert oc.f2_rank([g['local'] for g in adjoined]) == 5
    assert oc.f2_rank([g['local'] for g in gens]) == 5
    print('span old(D0+orbit+crack21)=4/5 annihilator=e4 '
          'span adjoined_crack30_deg8=5/5 local_span=4->5',
          flush=True)

    # --- pi2 vs im sigma by enumeration ---
    im = im_sigma_set(cols, 5)
    pi2_old = pi2_set(cols, [to_mask(c) for c in old_coords])
    pi2_new = pi2_set(cols, [to_mask(c) for c in adj_coords])
    pi2_all = pi2_set(cols, [to_mask(c) for c in all_coords])
    assert len(im) == 32 and len(pi2_old) == 16
    assert pi2_old < im and len(im) // len(pi2_old) == 2
    assert pi2_new == im and len(pi2_new) == 32
    assert pi2_all == im
    # list-form cross-check of the bitmask enumeration on all combos
    for combo in range(1 << 5):
        x = [0] * 5
        for i in range(5):
            if combo >> i & 1:
                x[i] = 1
        assert to_mask(oc.mat_vec(sl.sigma_mat, x)) == \
            sigma_apply(cols, to_mask(x))
    print('|pi2_old|=16 |im_sigma|=32 index_old=2 '
          '|pi2_new|=32 pi2_new_eq_im_sigma=1 index_new=1 '
          'cond2_enlarged_vacuous_relative_computed_kernel=1 '
          'q_computed=0 quotable=0 installable=0 isoUsed=2',
          flush=True)

    # --- basis selection: greedy D0, orbit asc, crack21, crack30 ---
    basis, basis_coords = [], []
    for g in gens:
        if oc.f2_rank(basis_coords + [g['coords']]) > len(basis_coords):
            basis.append(g['name'])
            basis_coords.append(g['coords'])
    assert basis == ['D0', 'D3', 'D11', 'crack21_deg16',
                     'crack30_deg8'], basis
    nonbasis = [g for g in gens if g['name'] not in basis]
    assert [g['name'] for g in nonbasis] == \
        ['D31', 'D33', 'crack30b_deg12', 'crack30c_deg12']
    # basis-only pi2 = all-generators pi2 (basis-only Gamma suffices)
    assert pi2_set(cols, [to_mask(c) for c in basis_coords]) == pi2_all
    # non-basis expression in the basis: solve sum a_i basis_i = coords
    mat = [[basis_coords[j][i] for j in range(5)] for i in range(5)]
    nonbasis_expr = {}
    for g in nonbasis:
        sol = oc.f2_solve(mat, g['coords'])
        assert sol is not None and sol[1] == []
        expr = [basis[j] for j in range(5) if sol[0][j]]
        nonbasis_expr[g['name']] = expr
        print(f"  nonbasis {g['name']} coords={g['coords']} "
              f"= {'+'.join(expr) if expr else '0'}", flush=True)
    print(f'basis={basis} basis_only_pi2_eq_all_gens_pi2=1', flush=True)

    # --- proposed registry spec (printed, NOT installed: iso gate) ---
    pinned_coords = {g['name']: g['coords'] for g in gens}
    spec = dict(
        key='t17', display='t17', suffix='17', infix='t17', t=T,
        branch='A', local_dim=35, expected_ker_dim=5,
        tag='im_eq_pi2Gamma_enlarged', q_computed=0,
        expected_selmer_sha256=SELMER_SHA256,
        expected_omitted=[], expected_iso_used=2,
        expected_dep_used=0, expected_ker_dim_upper=7,
        expected_certify_mode=0, expected_certify_result=0,
        installable=0,
        blocked_reason='isoUsed=2 kerDimUpper=7!=kerDim=5; iso '
                       'discharge + isoUsed=0 re-export + re-pin/'
                       'recompute owed',
        basis=basis,
        generators=[dict(name=g['name'], kind=g['kind'],
                         **(dict(d=g['d']) if g['kind'] == 'orbit'
                            else dict(degree=len(g['u']) - 1)
                            if g['kind'] == 'mumford' else {}))
                    for g in gens if g['name'] in basis],
        basis_coords={g['name']: g['coords'] for g in gens
                      if g['name'] in basis},
        nonbasis_coords={g['name']: g['coords'] for g in nonbasis},
        orbit_meta={str(d): (orbit[d], len(oc.cyclo(d)) - 1)
                    for d in sorted(orbit)},
        mumford_meta={g['name']: dict(
            degree=len(g['u']) - 1, basis=g['name'] in basis,
            u=g['u'], v=g['v'], coords=g['coords'])
            for g in gens if g['kind'] == 'mumford'},
        reuse_sigma=False,
    )
    assert validate_spec(spec, export, cols, pinned_coords)
    # install gate must refuse today (iso ceiling, whole)
    try:
        validate_installable(spec, export)
        raise SystemExit('install gate wrongly accepted isoUsed=2 spec')
    except AssertionError as e:
        print(f'install_gate_refusal={e} installable=0', flush=True)
    print(f'proposed_ENLARGED_t17_spec_BLOCKED_iso={spec!r}',
          flush=True)
    print('registry_owed: iso discharge (Route A) + isoUsed=0 '
          're-export, then re-pin sha256/kerDim/coords and re-run '
          'this recompute before any ENLARGED t17 row; new defs '
          'sigmaCols17/sigmaD0_17/zero35/gammaCoords17Enlarged/'
          'pi2Gamma17Enlarged(32x35)/imSigma17(32x35); theorems '
          'shape_t17_enlarged/span_gamma_t17_enlarged_eq_univ/'
          'cond1_t17_enlarged/cond2_t17_im_eq_pi2Gamma_enlarged; '
          'orbit-style verifier artefact; serialized Lean check '
          '(32x35, small)', flush=True)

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
    # other mumford records: u0 +1 must break exact division
    for name in ('crack21_deg16', 'crack30b_deg12', 'crack30c_deg12'):
        g = by_name[name]
        u2 = g['u'][:]
        u2[0] += 1
        expect_reject(f'{name}_u0+1',
                      lambda u2=u2, g=g:
                      division_quotient(u2, g['v']) is not None)
    pairing30 = by_name['crack30_deg8']['pairing']
    for i in range(5):                        # claimed coord bit flip
        c2 = CRACK30_COORDS[:]
        c2[i] ^= 1
        expect_reject(f'coords[{i}]flip',
                      lambda c2=c2: oc.mat_vec(sl.sigma_mat, c2)
                      == pairing30)
    for drop in basis:                        # drop a basis element
        rest = [by_name[b]['coords'] for b in basis if b != drop]
        expect_reject(f'drop_{drop}',
                      lambda rest=rest: oc.f2_rank(rest) == 5 and
                      pi2_set(cols, [to_mask(c) for c in rest]) == im)
    x4flip = CRACK30_COORDS[:]
    x4flip[GAP_IDX] ^= 1
    expect_reject('crack30_x4_flip',
                  lambda: oc.f2_rank(old_coords + [x4flip]) == 5)
    dup = [by_name[b]['coords'] if b != 'crack30_deg8'
           else CRACK21_COORDS for b in basis]
    expect_reject('crack30_replaced_by_crack21_dup',
                  lambda: oc.f2_rank(dup) == 5)
    pair_flip = pairing30[:]
    pair_flip[0] ^= 1
    expect_reject('pairing_bit_flip',
                  lambda: oc.mat_vec(sl.sigma_mat, CRACK30_COORDS)
                  == pair_flip)
    cols_zeroed = cols[:]
    cols_zeroed[GAP_IDX] = 0
    expect_reject('sigma_col_x4_zeroed_rank',
                  lambda: len(im_sigma_set(cols_zeroed, 5)) == 32)
    # registry-spec mutations
    spec_muts = []
    s = copy.deepcopy(spec); s['expected_selmer_sha256'] = '0' * 64
    spec_muts.append(('spec_sha', s))
    s = copy.deepcopy(spec); s['expected_iso_used'] = 0
    spec_muts.append(('spec_iso_laundered_2to0', s))
    s = copy.deepcopy(spec); s['expected_iso_used'] = 1
    spec_muts.append(('spec_iso_1', s))
    s = copy.deepcopy(spec); s['expected_dep_used'] = 1
    spec_muts.append(('spec_dep', s))
    s = copy.deepcopy(spec); s['expected_ker_dim_upper'] = 5
    spec_muts.append(('spec_kerDimUpper_laundered_7to5', s))
    s = copy.deepcopy(spec); s['expected_ker_dim_upper'] = 8
    spec_muts.append(('spec_kerDimUpper_8', s))
    s = copy.deepcopy(spec); s['expected_omitted'] = [269]
    spec_muts.append(('spec_omitted', s))
    s = copy.deepcopy(spec); s['expected_certify_result'] = 1
    spec_muts.append(('spec_certify', s))
    s = copy.deepcopy(spec); s['qSet'] = []
    spec_muts.append(('spec_qSet', s))
    s = copy.deepcopy(spec); s['q_computed'] = 1
    spec_muts.append(('spec_q_computed', s))
    s = copy.deepcopy(spec); s['installable'] = 1
    spec_muts.append(('spec_installable_laundered', s))
    s = copy.deepcopy(spec)
    s['basis_coords']['crack30_deg8'] = x4flip
    spec_muts.append(('spec_crack30_coords_x4flip', s))
    s = copy.deepcopy(spec)
    s['basis'] = [b for b in basis if b != 'crack30_deg8']
    s['generators'] = [g for g in s['generators']
                       if g['name'] != 'crack30_deg8']
    spec_muts.append(('spec_basis_drop_crack30', s))
    for label, s in spec_muts:
        expect_reject(label,
                      lambda s=s: validate_spec(s, export, cols,
                                                pinned_coords))
    # every basis/non-basis coord bit flip in the spec (pin gate)
    for section in ('basis_coords', 'nonbasis_coords'):
        for name in list(spec[section]):
            for i in range(5):
                s = copy.deepcopy(spec)
                s[section][name] = spec[section][name][:]
                s[section][name][i] ^= 1
                expect_reject(f'spec_{section}_{name}[{i}]flip',
                              lambda s=s: validate_spec(
                                  s, export, cols, pinned_coords))
    # install gate: laundered spec/export combos must still refuse
    s = copy.deepcopy(spec)
    s['expected_iso_used'] = 0
    s['expected_ker_dim_upper'] = 5
    s['installable'] = 1
    expect_reject('install_laundered_spec_vs_real_export',
                  lambda: validate_installable(s, export))
    expect_reject('install_genuine_spec_today',
                  lambda: validate_installable(spec, export))
    assert mut['rejected'] == mut['total'] and mut['total'] >= 60, mut
    print(f"mutations rejected={mut['rejected']}/{mut['total']}",
          flush=True)

    print('RESULT swarm112_t17_enlarged_recompute '
          'crack30_exact_division=1 separable=1 norm_square=1 '
          'coords_recomputed=[1,1,1,1,0] x4=1 '
          'span_old=4/5 span_new=5/5 local_span_new=5 '
          'pi2_old=16 im_sigma=32 index_old=2 pi2_new=32 '
          'pi2_new_eq_im_sigma=1 index_new=1 '
          'cond2_enlarged_vacuous_relative_computed_kernel=1 '
          'q_computed=0 quotable=0 installable=0 '
          'basis=D0,D3,D11,crack21_deg16,crack30_deg8 '
          'nonbasis=D31,D33,crack30b_deg12,crack30c_deg12 '
          'basis_only_pi2_eq_all=1 '
          f"mutations={mut['rejected']}/{mut['total']} "
          'registry_blocked_iso=1 reuse_sigma=0 '
          'isoUsed=2 depUsed=0 kerDimUpper=7 kerDim=5 grh=1 '
          'stage1=1 delta_paid=0 closes=0')
    print('Friction footer: mirroring swarm111 (t18) made the '
          'arithmetic nearly free -- the real friction at t17 is '
          'the ceiling, not the index: span 5/5 + index 1 reads '
          'like the t18/C13/t15 vacuity wins, but isoUsed=2/'
          'kerDimUpper=7 means the computed kernel itself may be '
          'a proper subspace of the true one, so the same numbers '
          'are unquotable and the spec uninstallable until iso '
          'discharge re-exports at isoUsed=0 (new sha256; kerDim/'
          'coords may move, so re-pin + re-run, never install '
          'as-is).  Smallest fixing rule: every enlarged-Gamma '
          'recompute carries TWO gates -- arithmetic validity '
          '(pins match export exactly, iso/upper included, '
          'laundering mutations rejected) and installability '
          '(isoUsed=0 and kerDimUpper=kerDim, asserted to refuse '
          'when it must) -- and RESULT lines at iso-gated slices '
          'say vacuous_relative_computed_kernel + quotable=0/'
          'installable=0, never bare cond2_enlarged_vacuous.  '
          'Measure: the iso-discharge slot re-runs this file '
          'against the new export with only pins/labels changed; '
          'zero transcribed coords.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
