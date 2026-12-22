#!/usr/bin/env python3
"""lane117 t12 d10-ring diagnostic probe (copy of lane114 probe; NOT a P2/P4 dispatch; P2 sign-off gate intact, signed=0, gated cell NOT run).

Exact factor-level screen of the whole swarm116 P4 canonical v-cell at t12
(959 v: sparse-extended c*y^k+d, c in +-1..+-4, d in [-8,8], k<=11, minus
small cell c in +-1,+-2 / d in [-2,2]; plus cubic deg<=3 coeffs [-2,2];
canonicalised v~-v).  For each v, factor v^2-f12 exactly (sympy) and score
each distinct monic-normalised irreducible factor's LOCAL coords against the
orbit+D0 local span (dim 5).  Logic: coords of any squarefree subset divisor
u are the XOR of its factor coords (delta multiplicative), so if every factor
lies in the local span, every subset divisor does too -- that v is killed
with no subset enumeration.  If some factor is local-raising, enumerate that
v's qualifying subsets (deg 1..11, c0!=0, DP-counted, cap 200000) and score
kernel coords / e(c)=(c4, c3^c5) exactly as P4 spec section 2.5.
A raising subset is a CANDIDATE only (verified=0; R10 verifier + sign-off
still owed; no span number quoted).  Deadline 290s; incomplete prefix is
reported as such, never as a kill.  GRH=1, delta_paid=0, closes=0.
"""
import hashlib
import itertools
import os
import sys
import time
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, "drafts"))

import mumford_gap as mg          # noqa: E402  Slice, f_coeffs
import orbit_coords as oc         # noqa: E402  f2_rank
from sympy import Poly, symbols, factor_list  # noqa: E402

Y = symbols("y")
SHA = "b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01"
DEADLINE_S = 290.0


def trim(c):
    c = list(c)
    while len(c) > 1 and c[-1] == 0:
        c.pop()
    return tuple(c)


def canon(c):
    c = trim(c)
    if all(x == 0 for x in c):
        return (0,)
    top = next(x for x in reversed(c) if x != 0)
    return c if top > 0 else trim([-x for x in c])


def v_cell():
    def sparse_set(cs, ds):
        out = set()
        for c in cs:
            for d in ds:
                for k in range(0, 12):
                    coeff = [0] * (k + 1)
                    coeff[0] += d
                    coeff[k] += c
                    out.add(trim(coeff))
        return out
    # set difference (k=0 constants collapse), per P4 spec section 1
    sparse = (sparse_set((-4, -3, -2, -1, 1, 2, 3, 4), range(-8, 9))
              - sparse_set((-2, -1, 1, 2), range(-2, 3)))
    cubic = {trim(c) for c in itertools.product(range(-2, 3), repeat=4)}
    assert len(sparse) == 1292, len(sparse)
    assert len(cubic) == 625, len(cubic)
    assert not (sparse & cubic)
    cs, cc = {canon(c) for c in sparse}, {canon(c) for c in cubic}
    assert len(cs) == 646 and len(cc) == 313, (len(cs), len(cc))
    cell = sorted(cs | cc, key=lambda c: (len(c) - 1 if c != (0,) else 0, c))
    v_cell.cubic = sorted(cc, key=lambda c: (len(c) - 1 if c != (0,) else 0, c))
    v_cell.sparse = sorted(cs, key=lambda c: (len(c) - 1 if c != (0,) else 0, c))
    assert not (cs & cc)
    assert len(cell) == 959, len(cell)
    hist = {}
    for c in cell:
        deg = 0 if c == (0,) else len(c) - 1
        hist[deg] = hist.get(deg, 0) + 1
    assert hist == {0: 11, 1: 68, 2: 108, 3: 308,
                    **{k: 58 for k in range(4, 12)}}, hist
    # lane114 cell: canonical small sparse {c*y^k+d: c in +-1,+-2,
    # d in [-2,2], k=0..11} minus cubic canonical -- the part of
    # mumford_gap v_space(t=12) sparse component NOT in P4 959
    # (P4 sparse excluded small cell; cubic covers deg<=3 part).
    # Disjoint from 959; union completes sparse c<=4,d<=8,k<=11
    # plus cubic. 82 = 2 const {3,4} + 10 per deg 4..11.
    # (k=12 excluded: deg v<deg u<=11, and v^2-f deg would be 24;
    # first run asserted degree-sum 23 at idx82, EXIT:1, log kept.)
    small = set()
    for c in (-2, -1, 1, 2):
        for d in range(-2, 3):
            for k in range(0, 12):
                coeff = [0] * (k + 1)
                coeff[0] += d
                coeff[k] += c
                small.add(trim(coeff))
    v_cell.small_remainder = sorted(
        {canon(c) for c in small} - cc,
        key=lambda c: (len(c) - 1 if c != (0,) else 0, c))
    assert len(v_cell.small_remainder) == 82, len(v_cell.small_remainder)
    assert not (set(v_cell.small_remainder) & set(cell))
    shist = {}
    for c in v_cell.small_remainder:
        deg = 0 if c == (0,) else len(c) - 1
        shist[deg] = shist.get(deg, 0) + 1
    assert shist == {0: 2, **{k: 10 for k in range(4, 12)}}, shist
    # lane117: banked union 1208 = lane116 banked 1119 + d=+-9 ring 89.
    # CORRECTION to brief/lane116 pricing: d=+-10 ring priced 90 vs
    # banked1119 (new constants 13,14), but constant 13 was banked by
    # the d=+-9 ring, so vs banked1208 it is exactly 89 new
    # (1 new constant 14 + 8 per deg 1..11), disjoint asserted below.
    banked1041 = {canon(c) for c in sparse_set(
        (-4, -3, -2, -1, 1, 2, 3, 4), range(-8, 9))} | cc
    assert len(banked1041) == 1041, len(banked1041)
    quartic = {canon(c) for c in itertools.product(range(-1, 2), repeat=5)}
    assert len(quartic) == 122 and len(quartic - banked1041) == 78
    banked1119 = banked1041 | quartic
    assert len(banked1119) == 1119, len(banked1119)
    def canon_sparse(cs, ds):
        return {canon(c) for c in sparse_set(cs, ds)}
    d9_ring = canon_sparse((-4, -3, -2, -1, 1, 2, 3, 4), (-9, 9)) - banked1119
    assert len(d9_ring) == 89 and (13,) in d9_ring
    banked = banked1119 | d9_ring
    assert len(banked) == 1208, len(banked)
    # brief's 90 reproduced vs old banked, then corrected vs 1208
    assert len(canon_sparse((-4, -3, -2, -1, 1, 2, 3, 4), (-10, 10)) - banked1119) == 90
    pricing = {
        "c5_8_shell": len(canon_sparse(
            (-8, -7, -6, -5, 5, 6, 7, 8), range(-8, 9)) - banked),
        "d10_16_shell": len(canon_sparse(
            (-4, -3, -2, -1, 1, 2, 3, 4),
            list(range(-16, -9)) + list(range(10, 17))) - banked),
        "c5_ring": len(canon_sparse((-5, 5), range(-8, 9)) - banked),
        "d10_ring": len(canon_sparse(
            (-4, -3, -2, -1, 1, 2, 3, 4), (-10, 10)) - banked),
        "d11_ring_next": len(canon_sparse(
            (-4, -3, -2, -1, 1, 2, 3, 4), (-11, 11)) - banked),
        "cubic_pm3": len({canon(c) for c in itertools.product(
            range(-3, 4), repeat=4)} - banked),
        "quintic_ternary": len({canon(c) for c in itertools.product(
            range(-1, 2), repeat=6)} - banked),
    }
    assert pricing == {"c5_8_shell": 751, "d10_16_shell": 623,
                       "c5_ring": 187, "d10_ring": 89,
                       "d11_ring_next": 90, "cubic_pm3": 854,
                       "quintic_ternary": 240}, pricing
    assert min(pricing, key=pricing.get) == "d10_ring"
    print(f"PRICING {pricing} banked=1208 chosen=d10_ring89 "
          f"brief90_vs_banked1119_corrected=89_vs1208_const13_already_banked", flush=True)
    v_cell.d10_remainder = sorted(
        canon_sparse((-4, -3, -2, -1, 1, 2, 3, 4), (-10, 10)) - banked,
        key=lambda c: (len(c) - 1 if c != (0,) else 0, c))
    assert len(v_cell.d10_remainder) == 89
    assert not (set(v_cell.d10_remainder) & banked)
    assert (14,) in v_cell.d10_remainder and (13,) not in v_cell.d10_remainder
    dhist = {}
    for c in v_cell.d10_remainder:
        deg = 0 if c == (0,) else len(c) - 1
        dhist[deg] = dhist.get(deg, 0) + 1
    assert dhist == {0: 1, **{k: 8 for k in range(1, 12)}}, dhist
    return cell


def main():
    t0 = time.time()
    raw = open("drafts/t12_selmer_fast_v3.json", "rb").read()
    assert hashlib.sha256(raw).hexdigest() == SHA
    sl = mg.Slice(12)
    assert sl.ker_dim == 7 and sl.span_kernel == 5 and sl.span_local == 5
    base_local = [sl.d0_local] + sl.orbit_local
    assert oc.f2_rank(base_local) == 5
    # annihilator of local span: rows a with a.v=0 for all v in span.
    # factor local in span iff annihilator . local == 0 (exact, F2).
    # Gaussian elimination mod 2 for left nullspace of base_local (8x25)
    rows = [r[:] for r in base_local]
    piv, rr = [], 0
    for c in range(sl.local_dim):
        pvt = next((i for i in range(rr, len(rows)) if rows[i][c]), None)
        if pvt is None:
            continue
        rows[rr], rows[pvt] = rows[pvt], rows[rr]
        for i in range(len(rows)):
            if i != rr and rows[i][c]:
                rows[i] = [a ^ b for a, b in zip(rows[i], rows[rr])]
        piv.append(c); rr += 1
    assert rr == 5
    free = [c for c in range(sl.local_dim) if c not in piv]
    ann = []
    for fc in free:
        a = [0] * sl.local_dim; a[fc] = 1
        for i, pc in enumerate(piv):
            a[pc] = rows[i][fc]
        ann.append(a)
    assert len(ann) == sl.local_dim - 5
    for a in ann:
        for v in base_local:
            assert sum(x & y for x, y in zip(a, v)) % 2 == 0
    # named-gen calibration: kernel coords e=0 for D0 + orbit
    for c in [sl.d0_coords] + sl.orbit_kernel:
        assert (c[4], c[3] ^ c[5]) == (0, 0), c
    _full = v_cell()
    cell = v_cell.d10_remainder  # lane117 d=+-10 sparse ring
    assert len(cell) == 89
    f = Poly(sum(c * Y ** i for i, c in enumerate(mg.f_coeffs(12))), Y)
    tested = n_factor = n_local_raising_v = n_subset_scored = 0
    candidates = []          # (v_index, v, u_coeffs, coords, e)
    incomplete = []          # (v_index, reason)
    outside_ambient_subsets = 0
    n_ramified_v = 0
    ramified_v = []
    for idx, coeff in enumerate(cell):
        if time.time() - t0 > DEADLINE_S:
            incomplete.append((idx, "deadline_prefix_stop"))
            break
        v = sum(c * Y ** i for i, c in enumerate(coeff))
        content, facs = factor_list(Poly(v * v - f.as_expr(), Y))
        assert sum(e * p.degree() for p, e in facs) == 23
        monic = []
        rel = [0] * sl.local_dim
        raising_factor = False
        ramified_here = 0
        for p, e in facs:
            lc = int(p.LC())
            u = [Fraction(int(c), lc) for c in p.all_coeffs()[::-1]]
            n_factor += 1
            try:
                local = sl.ring.coords_of_poly(sl.beta_of_u(u))
                kernel = None
            except AssertionError:
                # alpha=0 in K: ramified factor (u | f12 up to scale);
                # coords undefined on this path, subsets containing it go
                # to the reject_ramified bucket (ruling-conditional).
                ramified_here += 1
                monic.append((u, e, None, None))
                continue
            if e % 2 == 1:
                rel = [a ^ b for a, b in zip(rel, local)]
            if any(sum(x & y for x, y in zip(a, local)) % 2 for a in ann):
                raising_factor = True
            monic.append((u, e, local, kernel))
        if ramified_here:
            n_ramified_v += 1
            ramified_v.append((idx, coeff, ramified_here))
        else:
            assert rel == [0] * sl.local_dim, (idx, coeff, "div(X-v) relation")
        tested += 1
        print(f"PROGRESS idx={idx} coeff={coeff} tested={tested}", flush=True)
        if not raising_factor:
            continue
        n_local_raising_v += 1
        # subset stage for this v only (P4 spec 2.3-2.5)
        qual = [(u, e) for (u, e, _l, _k) in monic if u[0] != 0 and _l is not None]
        # DP count of nonempty subsets with total deg 1..11
        dp = [0] * 12
        dp[0] = 1
        for u, _e in qual:
            du = len(u) - 1
            for s in range(11, du - 1, -1):
                dp[s] += dp[s - du]
        n_sub = sum(dp[1:])
        if n_sub > 200000:
            incomplete.append((idx, f"subset_cap_{n_sub}"))
            continue
        for r in range(1, len(qual) + 1):
            for combo in itertools.combinations(qual, r):
                deg = sum(len(u) - 1 for u, _ in combo)
                if deg < 1 or deg > 11:
                    continue
                # u = product of combo (exact Fractions, low->high)
                u = [Fraction(1)]
                for uu, _e in combo:
                    w = [Fraction(0)] * (len(u) + len(uu) - 1)
                    for i, a in enumerate(u):
                        for j, b in enumerate(uu):
                            w[i + j] += a * b
                    u = w
                n_subset_scored += 1
                try:
                    _local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                except AssertionError:
                    outside_ambient_subsets += 1
                    continue
                if kernel is None:
                    outside_ambient_subsets += 1
                    continue
                e = (kernel[4], kernel[3] ^ kernel[5])
                if e != (0, 0):
                    candidates.append((idx, coeff, tuple(u), tuple(kernel), e))
                    print("CANDIDATE verified=0", candidates[-1], flush=True)
    elapsed = time.time() - t0
    for cand in candidates:
        print("CANDIDATE verified=0", cand)
    span_recomputed = "not_run_no_hit"
    if candidates:
        # D0-inclusive exact F2 rank: orbit + D0 + candidate kernel
        # coords (deduped by e-type representative set, all cands).
        base_kernel = [sl.d0_coords] + sl.orbit_kernel
        assert oc.f2_rank(base_kernel) == 5
        assert all((c[4], c[3] ^ c[5]) == (0, 0) for c in base_kernel)
        span_recomputed = oc.f2_rank(
            base_kernel + [list(c[3]) for c in candidates])
        print(f"SPAN_RECOMPUTE D0_included=1 base=5 "
              f"with_candidates={span_recomputed}/7 "
              f"e_types={sorted({c[4] for c in candidates})} "
              f"verified=0", flush=True)
    complete = tested == 89 and not incomplete
    print(f"RESULT lane117_t12 cell=d10_ring89_disjoint_banked1208_brief90_corrected pricing_c5_8=751_d10_16=623_c5ring=187_d11ring_next_vs1208=90_cubicpm3=854_quintic_ternary=240 tested={tested} "
          f"factors={n_factor} local_raising_v={n_local_raising_v} "
          f"subsets_scored={n_subset_scored} "
          f"outside_ambient_subsets={outside_ambient_subsets} "
          f"raising_candidates={len(candidates)} "
          f"candidate_e_types={sorted({c[4] for c in candidates})} "
          f"ramified_v={ramified_v} incomplete={incomplete} complete={int(complete)} "
          f"span=5/7 gap=2 span_recomputed={span_recomputed} screen=e=(c4,c3xor_c5) sha256={SHA} "
          f"elapsed_s={elapsed:.1f} GRH=1 delta_paid=0 closes=0 EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
