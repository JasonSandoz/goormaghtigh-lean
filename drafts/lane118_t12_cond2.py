#!/usr/bin/env python3
"""lane118-2 t12 enlarged-Gamma cond2/saturation next-step checks.

Conditional artefact only: moonshot239's 7/7 claim is being verified
independently by lane118-1; this script recomputes the exact finite
data the IF-7/7 plan consumes (basis, coords, pi2=im sigma sizes,
mutations) so the plan's pins are not transcribed. It does not by
itself promote the claim: promotion = lane118-1 verdict + independent
verifier artefact (see lane118_t12_cond2.md).
No Lean, no git. Run: PYTHONDONTWRITEBYTECODE=1 python3 lane118_t12_cond2.py
"""
import hashlib
import itertools
import os
import sys
import time
from fractions import Fraction

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import orbit_coords as oc  # noqa: E402
from mumford_gap import Slice  # noqa: E402

SHA = "b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01"
# moonshot239 smallest raising hits (coeffs low->high)
HITS = [
    ("phi14_deg6", [1, -1, 1, -1, 1, -1, 1], [-1, 0, -2, 0, -2],
     [1, 0, 0, 0, 1, 1, 1], (1, 1)),
    ("mumford_deg4", [1, 2, 2, 1, 1], [-5, -4, 6, 14],
     [0, 1, 0, 0, 1, 0, 0], (1, 0)),
]
BASE_PIN = {  # swarm116_t12_P4_spec section 0
    "D0": [0, 0, 0, 1, 0, 1, 0], "D3": [0, 1, 0, 0, 0, 0, 1],
    "D6": [1, 0, 0, 0, 0, 0, 0], "D7": [1, 0, 1, 1, 0, 1, 1],
    "D12": [0, 1, 0, 0, 0, 0, 0], "D21": [1, 1, 1, 0, 0, 0, 0],
    "D23": [0, 0, 0, 1, 0, 1, 0], "D24": [0, 0, 1, 0, 0, 0, 0],
}


def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def poly_mod(a, u):
    """a mod u over Q, exact Fractions; u monic."""
    r = [Fraction(c) for c in a]
    du = len(u) - 1
    while len(trim(r)) - 1 >= du and trim(r) != [Fraction(0)]:
        r = trim(r)
        k = len(r) - 1 - du
        c = r[-1] / u[-1]
        for i in range(len(u)):
            r[k + i] -= c * u[i]
        r = trim(r)
    return trim(r)


def main():
    t0 = time.time()
    raw = open(os.path.join(HERE, "t12_selmer_fast_v3.json"), "rb").read()
    assert hashlib.sha256(raw).hexdigest() == SHA
    s = Slice(12)
    e = s.export
    sig = e["stollSigma"]
    assert (s.ker_dim, s.span_kernel, s.local_dim) == (7, 5, 25)
    assert e["isoUsed"] == 0 and e["depUsed"] == 0
    assert e["kerDimUpper"] == 7 and e["omittedModelBadPrimes"] == []
    assert e["provenance"]["certifyResult"] == 0  # GRH=1
    assert sig["kerSigmaDim"] == 0 and sig["localDim"] == 25
    print(f"export sha256 ok kerDim=7 kerDimUpper=7 isoUsed=0 depUsed=0 "
          f"omitted=[] certifyResult=0 GRH=1 localDim=25 kerSigmaDim=0 "
          f"sigmaPrime={sig['prime']}")

    # base coords vs P4 pins; orbit order = sorted orbit_families(12)
    ds = sorted(oc.orbit_families(12))
    base = {"D0": s.d0_coords}
    for d, c in zip(ds, s.orbit_kernel):
        base[f"D{d}"] = c
    assert base == BASE_PIN, base
    def esc(c):
        return (c[4], c[3] ^ c[5])
    assert all(esc(c) == (0, 0) for c in base.values())
    print(f"base orbit+D0 coords match P4 pins, all e=(0,0), "
          f"rank={oc.f2_rank(list(base.values()))}")

    f12 = [1] + [4] * 23
    hit_coords = {}
    for name, u, v, pin, epin in HITS:
        assert u[-1] == 1 and u[0] != 0 and len(u) - 1 <= 11
        v2 = [0] * (2 * len(v) - 1)
        for i, a in enumerate(v):
            for j, b in enumerate(v):
                v2[i + j] += a * b
        diff = [ (v2[i] if i < len(v2) else 0) - (f12[i] if i < len(f12) else 0)
                 for i in range(24)]
        rem = poly_mod(diff, u)
        assert rem == [Fraction(0)], (name, rem)  # u | v^2 - f12 exact
        vmod = poly_mod(v, u)
        assert len(vmod) - 1 < len(u) - 1
        local, kernel = s.coords_of_beta(s.beta_of_u([Fraction(c) for c in u]))
        assert kernel == pin, (name, kernel)
        assert esc(kernel) == epin
        hit_coords[name] = kernel
        print(f"{name} u={u} v={v} v_mod_u={[str(x) for x in vmod]} "
              f"u|v^2-f12 exact coords={kernel} e={epin}")
        # mutation: v constant +1 must break exact division
        vm = [v[0] + 1] + v[1:]
        v2m = [0] * (2 * len(vm) - 1)
        for i, a in enumerate(vm):
            for j, b in enumerate(vm):
                v2m[i + j] += a * b
        diffm = [(v2m[i] if i < len(v2m) else 0) -
                 (f12[i] if i < len(f12) else 0) for i in range(24)]
        assert poly_mod(diffm, u) != [Fraction(0)], name

    # basis-only enlarged Gamma: greedy base basis + 2 hits
    basis_names = ["D0", "D3", "D6", "D7", "D12"]
    basis = [base[n] for n in basis_names]
    assert oc.f2_rank(basis) == 5
    for name, _, _, _, _ in HITS:
        basis_names.append(name)
        basis.append(hit_coords[name])
    assert oc.f2_rank(basis) == 7
    # each hit load-bearing; dropping either -> rank 6
    assert oc.f2_rank(basis[:-1]) == 6
    assert oc.f2_rank(basis[:5] + [basis[6]]) == 6
    print(f"basis={basis_names} rank 5->7, each hit load-bearing")

    # pi2(Gamma_enlarged) vs im(sigma): sigmaMatrix is 25x7
    sigma = sig["sigmaMatrix"]
    assert len(sigma) == 25 and all(len(r) == 7 for r in sigma)
    def apply_sigma(c):
        return tuple(sum(sigma[i][j] * c[j] for j in range(7)) % 2
                     for i in range(25))
    im_sigma = {apply_sigma(list(c)) for c in itertools.product([0, 1], repeat=7)}
    pi2 = set()
    for bits in itertools.product([0, 1], repeat=7):
        c = [0] * 7
        for b, g in zip(bits, basis):
            if b:
                c = [x ^ y for x, y in zip(c, g)]
        pi2.add(apply_sigma(c))
    assert len(im_sigma) == 128 and len(pi2) == 128 and pi2 == im_sigma
    # span-6 pi2 (drop one hit) is index-2, must refuse as enlarged row
    pi2_6 = set()
    for bits in itertools.product([0, 1], repeat=6):
        c = [0] * 7
        for b, g in zip(bits, basis[:6]):
            if b:
                c = [x ^ y for x, y in zip(c, g)]
        pi2_6.add(apply_sigma(c))
    assert len(pi2_6) == 64 and pi2_6 != im_sigma
    # old pi2(<D0>) size 2
    assert len({apply_sigma([0]*7), apply_sigma(base["D0"])}) == 2
    print("pi2_enlarged=128 im_sigma=128 equal=1 pi2_span6=64 pi2_D0=2")

    print(f"RESULT lane118_t12_cond2 conditional_on_moonshot239=1 "
          f"kerDim=7 span_base=5 span_enlarged=7 basis=D0,D3,D6,D7,D12,"
          f"phi14_deg6,mumford_deg4 e_types=(1,1),(1,0) "
          f"pi2_eq_im_sigma=1 enum=128 localDim=25 kerSigmaDim=0 "
          f"isoUsed=0 GRH=1 cond2_tag_candidate=im_eq_pi2Gamma_enlarged "
          f"sat_2=free_given_selmer_id sat_3_or_5=UNKNOWN "
          f"delta_paid=0 closes=0 mutations=3")
    print(f"EXIT:0 elapsed={time.time()-t0:.1f}s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
