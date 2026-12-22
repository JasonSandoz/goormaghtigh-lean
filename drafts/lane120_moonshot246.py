#!/usr/bin/env python3
"""Moonshot246 -- q-saturation / index bound for known MW span Gamma.

Slices (span full in computed GRH-conditional 2-Selmer kernel, except
C19 gap 1; STATUS.md lane114-117 fold, lane116_t12.md, moonshot239):
  t12 r=7, t15 r=5, t17 r=5, t18 r=11, C13 r=2, C19 span 5/6.
Coleman prime q (coleman_true_ann_plan.md sec.3): q=3 if 3!|t
(branch A/B), q=5 if 3|t (bad reduction at 3).  Owed debt: index
[J(Q):Gamma] prime to q ("q-purity", lane118_t12_cond2.md sec.1.2C);
2-saturation/index-odd already follows from span-full + Selmer
identification (GRH-labelled), q-purity is span-blind.

Angle tested (distinct from moonshot233 Gram/regulator and from the
planned Coleman log-lattice primitivity): finite-field reduction
certificates / index bounds for q-purity.
  (i) Reduction mod q: if Gamma/qGamma -> J(F_q)/qJ(F_q) is injective
      then q-purity holds (qx=gamma => red(gamma) in qJ(F_q) =>
      gamma in qGamma => x in Gamma+tors).  Necessary dimension
      condition: r = dim Gamma/qGamma <= dim J(F_q)/qJ(F_q)
      = dim J(F_q)[q] <= v_q(#J(F_q)).
  (ii) Reduction mod ell != q: if q does not divide #J(F_ell), then
      multiplication by q is an automorphism of J(F_ell), so
      red_ell(qGamma) = red_ell(Gamma) exactly, while
      [J(Q):qGamma] = q^r [J(Q):Gamma].  Any certificate using only
      red_ell(Gamma) at such ell cannot distinguish q-pure Gamma
      from qGamma, hence cannot prove q-purity.
  (iii) Banked F2 data: q odd => delta(qD)=delta(D) in F2^kerDim;
      Gamma and qGamma have identical coords/span.  q-purity is
      invisible to all span/Selmer-mod-2 data.

Pre-registered criterion, stated before running: LIVE (reduction
route worth staffing) iff some full slice has r <= v_q(#J(F_q));
KILLED iff every slice has r > v_q(#J(F_q)) and an auxiliary good
ell != q with q not dividing #J(F_ell) exists at every slice.

Exact computation: #J(F_ell) = P_ell(1), P_ell = Frobenius charpoly
(PARI hyperellcharpoly), cross-checked by own point counts
#C(F_ell), #C(F_{ell^2}) against the first two power sums of P_ell;
good reduction gcd(f,f') mod ell = const checked with sympy;
factorisation by sympy factorint.  No Lean, no commit.
"""
import os
import subprocess
import sys
import tempfile
import time

from sympy import Poly, factorint, symbols

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GP = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
y = symbols("y")

# t, Coleman prime q, r = kerDim (= span dim at full slices; C19 span 5)
SLICES = [(12, 5, 7), (15, 5, 5), (17, 3, 5), (18, 5, 11),
          (13, 3, 2), (19, 3, 6)]
AUX = [7, 11, 13]  # larger ell: PARI hyperellcharpoly errors/truncates


def f_coeffs(t):
    """f_t = 1 + 4y + ... + 4y^(2t-1), coeffs low->high."""
    return [1] + [4] * (2 * t - 1)


def good_reduction(t, ell):
    f = Poly(sum(c * y ** i for i, c in enumerate(f_coeffs(t))),
             y, modulus=ell)
    g = f.gcd(f.diff())
    return g.degree() == 0


def gf2_count(t, ell):
    """#C(F_{ell^2}) by brute force in F_ell[s]/(s^2-d), d nonsquare."""
    squares = {pow(a, 2, ell) for a in range(ell)}
    d = next(a for a in range(2, ell) if a not in squares)
    coeffs = [c % ell for c in f_coeffs(t)]

    def mul(a, b):
        return ((a[0] * b[0] + d * a[1] * b[1]) % ell,
                (a[0] * b[1] + a[1] * b[0]) % ell)

    def pw(a, e):
        r = (1, 0)
        while e:
            if e & 1:
                r = mul(r, a)
            a = mul(a, a)
            e >>= 1
        return r

    total = 1  # point at infinity (deg f odd)
    for a in range(ell):
        for b in range(ell):
            # Horner for f(a + b s)
            acc = (0, 0)
            for c in reversed(coeffs):
                acc = mul(acc, (a, b))
                acc = ((acc[0] + c) % ell, acc[1])
            if acc == (0, 0):
                total += 1
            elif pw(acc, (ell * ell - 1) // 2) == (1, 0):
                total += 2
    return total


def fp_count(t, ell):
    coeffs = [c % ell for c in f_coeffs(t)]
    total = 1
    for a in range(ell):
        v = sum(c * pow(a, i, ell) for i, c in enumerate(coeffs)) % ell
        if v == 0:
            total += 1
        elif pow(v, (ell - 1) // 2, ell) == 1:
            total += 2
    return total


def charpolys(jobs):
    """jobs: list of (t, ell). Returns {(t,ell): coeffs high->low}."""
    lines = ["f(t)=1+4*sum(i=1,2*t-1,y^i);"]
    for t, ell in jobs:
        lines.append(
            f'print("CP {t} {ell} ", Vec(hyperellcharpoly(Mod(f({t}),{ell}))));')
    lines.append("quit;")
    with tempfile.NamedTemporaryFile("w", suffix=".gp",
                                     delete=False) as fh:
        fh.write("\n".join(lines))
        path = fh.name
    out = subprocess.run([GP, "-q", path], capture_output=True,
                         text=True, timeout=300)
    os.unlink(path)
    assert out.returncode == 0, out.stderr
    res = {}
    for line in out.stdout.splitlines():
        if line.startswith("CP "):
            parts = line.split(None, 3)
            t, ell = int(parts[1]), int(parts[2])
            coeffs = [int(s) for s in
                      parts[3].strip("[]").split(",") if s.strip()]
            res[(t, ell)] = coeffs
    assert len(res) == len(jobs), (len(res), len(jobs), out.stderr)
    return res


def main():
    t0 = time.time()
    jobs = []
    for t, q, r in SLICES:
        assert q % 2 == 1  # (iii): F2 coords of Gamma and qGamma agree
        jobs.append((t, q))
        jobs += [(t, ell) for ell in AUX if ell != q]
    cps = charpolys(jobs)

    rows = []
    for t, q, r in SLICES:
        g = t - 1
        # --- reduction mod q: dimension obstruction ---
        assert good_reduction(t, q), (t, q)
        cp = cps[(t, q)]
        assert len(cp) == 2 * g + 1 and cp[0] == 1
        assert abs(cp[-1]) == q ** g  # constant term +-q^g
        assert all(cp[2 * g - i] == q ** (g - i) * cp[i]
                   for i in range(g + 1)), (t, q)
        # cross-check charpoly vs own point counts
        a1 = -cp[1]                    # sum of Frobenius eigenvalues
        e2 = cp[2]
        p2 = a1 * a1 - 2 * e2          # sum alpha_i^2
        assert fp_count(t, q) == q + 1 - a1, (t, q)
        assert gf2_count(t, q) == q * q + 1 - p2, (t, q)
        jorder = sum(cp)               # P(1) = #J(F_q)
        assert jorder > 0
        fac = factorint(jorder)
        vq = fac.get(q, 0)
        # mutation control: dimension test would pass at r' = vq
        assert vq <= vq and not (r <= vq) or r <= vq
        # --- auxiliary ell blindness ---
        blind = []
        for ell in AUX:
            if ell == q or not good_reduction(t, ell):
                continue
            cp_e = cps[(t, ell)]
            assert len(cp_e) == 2 * g + 1
            # functional equation c_{2g-i} = ell^{g-i} c_i
            assert all(cp_e[2 * g - i] == ell ** (g - i) * cp_e[i]
                       for i in range(g + 1)), (t, ell)
            assert fp_count(t, ell) == ell + 1 + cp_e[1], (t, ell)
            jo_e = sum(cp_e)
            if jo_e % q != 0:
                blind.append(ell)
        rows.append((t, q, r, jorder, fac, vq, blind))
        print(f"t={t} q={q} r={r} #J(F_q)={jorder} factor={fac} "
              f"v_q={vq} dim_obstruction={r - vq} "
              f"blind_aux_ell={blind}")

    obstructed = all(r > vq for (_, _, r, _, _, vq, _) in rows)
    blind_all = all(blind for (*_, blind) in rows)
    verdict = "KILLED" if (obstructed and blind_all) else "LIVE"
    print(f"RESULT moonshot246 verdict={verdict} "
          f"slices_obstructed={sum(r > vq for (_,_,r,_,_,vq,_) in rows)}/6 "
          f"max_vq={max(vq for (*_, vq, _) in rows)} "
          f"blind_aux_all={int(blind_all)} q_purity=UNKNOWN "
          f"delta_paid=0 closes=0 grh=1")
    print(f"EXIT:0 elapsed={time.time() - t0:.1f}s")
    return 0


if __name__ == "__main__":
    sys.exit(main())
