#!/usr/bin/env python3
"""Enlarged-Gamma Stoll cond2 at C13 (t=13) and t15, via orbit divisors.

Context (2026-12-21): orbit_coords.py computed Selmer kernel coordinates
for the cyclotomic orbit divisors D_d (u = Phi_d; families A: d | 2t-1,
v = 1; B: d | 2t-3, v = 2y+1; C: d | 2t, 3 | d, v = 2y^(d/3)+1) on
C_t: X^2 = f_t(y) = 4*R_{2t}(y)-3.  Known span (D0 + orbit divisors)
is FULL at C13 (span 2 = kerDim 2) and t15 (span 5 = kerDim 5), where
previously Gamma = <D0> only was staffed.  t15 cond2 halving is
unlanded (subset diag EXIT:4 at the N=6200 ceiling, no prod/verifier);
C13 cond2 already landed via q_computed halving (verifier PASS).

Claim checked here (finite F2, exact): with Gamma_enlarged generated
by D0 and the orbit divisors D_d, cond2 is VACUOUS at both slices,
tag im_eq_pi2Gamma_enlarged, q not computed.  Reason, in the repo's
pairing coordinates (cond2_vacuity_screen.md section 1, generalised
from Gamma = <D0> to any Gamma): cond2 is
    q(i(X) + Gamma) cap im(sigma) subset pi2(Gamma),
where pi2(Gamma) is represented as sigma(span of Gamma generator
coordinates in F2^kerDim).  If the generator coordinates span all of
F2^kerDim then pi2(Gamma) = im(sigma) as sets, so the inclusion holds
for every q-set Y, computed or not.  Cond1 (ker sigma subset span of
Gamma coords) is likewise checked; here kerSigmaDim = 0 at both
slices, so cond1 is automatic even before enlargement.

This script recomputes everything it uses, per slice, from the pinned
Selmer export (sha256 asserted): exact orbit-divisor identity
Phi_d | v^2 - f_t over Z for every family; delta(D_d) coordinates via
orbit_coords' local square-class log at the dyadic prime plus the
exported pairing matrix (no CAS, no nfhilbert); D0 calibration
(delta(D0) = -z reproduces d0Coords and sigmaD0); relation checks
sum_A coords = sum_B coords = d0Coords (div(X-1), div(X-2y-1));
sigmaMatrix == P * kernelBasis; ker(Aamb) subset ker(P) (pairing
vector well-defined); coordinate uniqueness (ambiguity dim 0).
Then it enumerates pi2(Gamma_enlarged) and im(sigma) as explicit sets
(4 elements at C13, 32 at t15) and asserts equality, enumerates the
old pi2(<D0>) for contrast (2 elements; 2 resp. 30 im-sigma elements
previously had to be excluded from Y by halving), and runs mutation
controls: dropping one basis generator, or zeroing one basis
coordinate vector, must break span-fullness and pi2 = im(sigma).

Ceiling, whole: this discharges the finite cond2 inclusion relative
to the exported sigma / computed (fake) Selmer kernel, with labels:
GRH-conditional ambient at both slices (certifyResult = 0; delta_class
owed -- if the true Selmer group exceeds the computed kernel, span
fullness in the computed kernel does not by itself give rank
equality), isoUsed = 0 both, C13 omitted model-bad prime [269]
completeness debt stands, t15 omittedModelBadPrimes = [].  It does
not compute q, does not prove Coleman true-annihilator vanishing
(logs of the enlarged generators / true-Ann assembly still owed;
Mumford reduction owed where phi(d) > g), is Stage-1/not true-Ann,
and no Lean bridge row is emitted here.  delta_paid = 0, closes = 0,
H2 open.  Consequence if labels accepted: t15 cond2 no longer needs
the halving fork (N ceiling / prod cap decisions are moot for cond2);
C13 gains an independent vacuity route beside its landed q_computed
row.

Friction footer: cond2 was staffed as a halving computation at t15
because Gamma was quoted as <D0> from rational points only; orbit
divisors enlarge Gamma to full span and make cond2 vacuous.  Rule:
before pricing any cond2 halving slot, recompute known span including
orbit divisors and run the vacuity screen pi2(Gamma) =? im(sigma)
for the enlarged Gamma; halving is owed only where span is not full
(or ker sigma is not inside the span).
"""
import hashlib
import itertools
import os
import sys
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))
import orbit_coords as oc  # noqa: E402

EXPORT_SHA256 = {
    13: 'b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e',
    15: 'ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3',
}
SLICES = (13, 15)


def span_set(vecs, dim):
    out = set()
    for mask in range(1 << len(vecs)):
        v = [0] * dim
        for i, g in enumerate(vecs):
            if mask >> i & 1:
                v = [a ^ b for a, b in zip(v, g)]
        out.add(tuple(v))
    return out


def nullspace(mat, ncol):
    sol = oc.f2_solve(mat, [0] * len(mat))
    assert sol is not None
    return [tuple(v) for v in sol[1]]


def slice_check(t):
    raw = open(oc.EXPORTS[t], 'rb').read()
    sha = hashlib.sha256(raw).hexdigest()
    assert sha == EXPORT_SHA256[t], (t, sha)
    e = oc.load_export(t)
    n = 2 * t - 1
    genus = t - 1
    ring = oc.LocalRing(t)
    sigma = e['stollSigma']
    kernel_basis = e.get('kernelBasis') or e['kernelCert']['kernelBasis']
    ker_dim = len(kernel_basis[0])
    assert ker_dim == e['kerDim'] == e['kerDimUpper'], t
    assert e['isoUsed'] == 0, t
    cert = e['provenance'].get('certifyResult')
    assert cert == 0, (t, cert)  # GRH-conditional label, pinned
    d0_coords = e.get('d0Coords') or sigma['d0Coords']
    ambient = [oc.coeffs_from_export_row(r)
               for r in e['ambientGeneratorCoeffs']]
    amb_dim = len(ambient)
    pair_mat = sigma['sigmaPairingMatrix']
    sigma_mat = sigma['sigmaMatrix']
    assert oc.mat_mul(pair_mat, kernel_basis) == sigma_mat, t

    amb_coords = [ring.coords_of_poly(g) for g in ambient]
    local_dim = n + 2
    aamb = [[amb_coords[j][i] for j in range(amb_dim)]
            for i in range(local_dim)]
    sol0 = oc.f2_solve(aamb, [0] * local_dim)
    assert sol0 is not None
    for null_vec in sol0[1]:
        assert oc.mat_vec(pair_mat, null_vec) == [0] * len(pair_mat), t

    def coords_of_delta(beta_coeffs):
        local = ring.coords_of_poly(beta_coeffs)
        sol = oc.f2_solve(aamb, local)
        assert sol is not None, (t, 'delta not in ambient local span')
        pairing = oc.mat_vec(pair_mat, sol[0])
        sol_c = oc.f2_solve(sigma_mat, pairing)
        assert sol_c is not None, (t, 'delta not in exported kernel span')
        return sol_c[0], sol_c[1], pairing, local

    # D0 calibration
    d0_c, d0_amb, d0_pairing, d0_local = coords_of_delta([0, -1])
    assert d0_pairing == sigma['sigmaD0'], t
    assert not d0_amb and d0_c == d0_coords, (t, d0_c, d0_coords)

    # Orbit divisors: exact identity + coordinates (unique)
    fams_by_d = oc.orbit_families(t)
    coords = {}
    for d, fams in sorted(fams_by_d.items()):
        for fam in fams:
            oc.verify_orbit_divisor(t, d, fam)
        phi = len(oc.cyclo(d)) - 1
        assert phi % 2 == 0, (t, d, phi)
        c, amb, pairing, local = coords_of_delta(oc.cyclo(d)[::-1])
        assert not amb, (t, d, 'coords not unique')
        coords[d] = c
        print(f"t={t} d={d} fams={''.join(fams)} phi={phi} genus={genus} "
              f"coords={c} pairing_weight={sum(pairing)}")

    # Relations A/B in coordinates
    for label in ('A', 'B'):
        ds = [d for d, f in fams_by_d.items() if label in f]
        s = [0] * ker_dim
        for d in ds:
            s = [x ^ y for x, y in zip(s, coords[d])]
        assert s == d0_coords, (t, label, s, d0_coords)

    # Enlarged Gamma generators and a basis subset
    gens = [('D0', d0_coords)] + [(f'D{d}', coords[d])
                                  for d in sorted(coords)]
    basis = []
    for name, c in gens:
        if oc.f2_rank([b[1] for b in basis] + [c]) > len(basis):
            basis.append((name, c))
    span_dim = oc.f2_rank([c for _, c in gens])
    assert span_dim == ker_dim, (t, span_dim, ker_dim)
    assert len(basis) == ker_dim, t

    # Sigma rank / ker sigma / cond1 enlarged
    sigma_cols = [[sigma_mat[i][j] for i in range(len(sigma_mat))]
                  for j in range(ker_dim)]
    rank_sigma = oc.f2_rank(sigma_cols)
    ker_sigma = nullspace(sigma_mat, ker_dim)
    assert rank_sigma == ker_dim and not ker_sigma, (t, rank_sigma)
    assert sigma['kerSigmaDim'] == 0, t
    gamma_span = span_set([c for _, c in gens], ker_dim)
    assert gamma_span == set(itertools.product((0, 1), repeat=ker_dim)), t
    cond1_enlarged = all(k in gamma_span for k in ker_sigma)
    assert cond1_enlarged, t

    # pi2(Gamma_enlarged) vs im(sigma), enumerated as sets
    pi2_enlarged = {tuple(oc.mat_vec(sigma_mat, list(c)))
                    for c in gamma_span}
    im_sigma = {tuple(oc.mat_vec(sigma_mat, list(c)))
                for c in itertools.product((0, 1), repeat=ker_dim)}
    assert pi2_enlarged == im_sigma, t
    assert len(pi2_enlarged) == 2 ** ker_dim, t

    # Old Gamma = <D0> contrast
    pi2_old = {tuple([0] * len(sigma_mat)), tuple(sigma['sigmaD0'])}
    extra_old = len(im_sigma - pi2_old)
    assert extra_old == 2 ** ker_dim - 2, t

    # Mutation controls: basis is load-bearing
    for i in range(len(basis)):
        reduced = [c for j, (_, c) in enumerate(basis) if j != i]
        assert oc.f2_rank(reduced) == ker_dim - 1, (t, i)
        pi2_red = {tuple(oc.mat_vec(sigma_mat, list(c)))
                   for c in span_set(reduced, ker_dim)}
        assert pi2_red < im_sigma, (t, i)
        zeroed = [c if j != i else [0] * ker_dim
                  for j, (_, c) in enumerate(basis)]
        assert oc.f2_rank(zeroed) == ker_dim - 1, (t, i)
    mutations = 2 * len(basis)

    omitted = e.get('omittedModelBadPrimes')
    print(f"t={t} branch={e['branch']} kerDim={ker_dim} "
          f"span_enlarged={span_dim} basis={[b[0] for b in basis]} "
          f"rank_sigma={rank_sigma} kerSigmaDim=0 cond1_enlarged=1 "
          f"|pi2_enlarged|={len(pi2_enlarged)} |im_sigma|={len(im_sigma)} "
          f"pi2_eq_im_sigma=1 cond2_vacuous=1 q_computed=0 "
          f"extra_old_Gamma_D0={extra_old} mutations_rejected={mutations} "
          f"isoUsed=0 certifyResult=0 GRH=1 omittedModelBadPrimes={omitted} "
          f"export_sha256={sha[:12]}")
    return dict(t=t, ker=ker_dim, span=span_dim, basis=[b[0] for b in basis],
                extra_old=extra_old, mutations=mutations, omitted=omitted)


def main():
    res = [slice_check(t) for t in SLICES]
    # J[2](Q) = 0 sanity (f_t no rational root), as in orbit_coords
    for t in SLICES:
        for y in [Fraction(1), Fraction(-1), Fraction(1, 2),
                  Fraction(-1, 2), Fraction(1, 4), Fraction(-1, 4)]:
            assert 1 + 4 * sum(y ** i for i in range(1, 2 * t)) != 0
    by_t = {r['t']: r for r in res}
    print("RESULT orbit_cond2 "
          f"C13_ker={by_t[13]['ker']} C13_span={by_t[13]['span']} "
          f"C13_basis={','.join(by_t[13]['basis'])} "
          f"t15_ker={by_t[15]['ker']} t15_span={by_t[15]['span']} "
          f"t15_basis={','.join(by_t[15]['basis'])} "
          "cond1_enlarged=1,1 cond2_vacuous_enlarged=1,1 "
          "tag=im_eq_pi2Gamma_enlarged q_computed=0 halving_needed=0 "
          f"extra_old={by_t[13]['extra_old']},{by_t[15]['extra_old']} "
          f"mutations_rejected={sum(r['mutations'] for r in res)} "
          "isoUsed=0,0 certifyResult=0,0 GRH=1,1 "
          "c13_omitted269_debt=1 t15_omitted_none=1 "
          "stage1_not_true_ann=1 delta_paid=0 closes=0")
    print("Friction footer: t15 cond2 halving (EXIT:4 at N=6200 ceiling) "
          "was staffed under Gamma=<D0>; orbit divisors enlarge Gamma to "
          "full span at C13/t15 and cond2 is vacuous there. Rule: run "
          "the enlarged-Gamma vacuity screen pi2(Gamma)=?im(sigma) "
          "before pricing any cond2 halving slot.")
    return 0


if __name__ == '__main__':
    sys.exit(main())
