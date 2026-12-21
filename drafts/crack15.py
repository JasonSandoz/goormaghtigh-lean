#!/usr/bin/env python3
"""Moonshot crack15: general cyclotomic orbit divisors.

Context (repo state 2026-12-21): H2 open, ~83/57% judgement.  Walls:
delta_class (GRH-conditional ambient; BDDF deficits 18-29 at
t17/t18/C19) and Coleman true-annihilator.  crack4 found cyclotomic
orbit divisors D_d=(Phi_d(y),v) in J_t(Q) only for the three families
where v is binomial (A: d|2t-1, v=1; B: d|2t-3, v=2y+1; C: d|2t, 3|d,
v=2y^{d/3}+1), and crack13 computed their Selmer coords: known span
dim 3/5 at t17, 9/11 at t18, 3/6 at C19 (calibration t7 1/1, t8 3/3,
C13 2/2).  crack13's extended search only tried v=a*y^k+b.

NEW CLAIM TESTED: general v exists beyond the binomial families.
For a primitive m-th root of unity zeta, the Galois orbit of a point
(zeta, sqrt(f_t(zeta))) is a rational divisor class
D_m = sum_{a in (Z/m)^*} (zeta^a, v(zeta^a)) - phi(m)*inf
iff f_t(zeta) is a square in Q(zeta_m), where
f_t(y)=4*R_{2t}(y)-3=1+4(y+...+y^{2t-1}).  Since full cycles sum to
zero, f_t(zeta)=F_r(zeta) with r=2t mod m, F_0=-3,
F_r=1+4(z+...+z^{r-1}) for r>=1.  Necessary condition: the norm
N(F_r(zeta))=resultant(Phi_m,F_r) is a perfect square in Z (cheap
exact filter, m<=600); survivors are decided by PARI nfeltissquare
in Q(zeta_m), giving v explicitly.  Also searched, same norm filter:
shifted orbits y=zeta_m+c (c in +-1,+-2,+-3) and scaled orbits
y=c*zeta_m (c in +-2,+-3), m<=240, phi(m)<=60.  Every hit is then
verified in exact rational arithmetic (u | v^2-f_t, u the minimal
polynomial of the orbit) and its Selmer coords computed by crack13's
local square-class functionals: delta(D)=(-1)^phi*u^*(z) mod squares
(phi even; u^* reciprocal polynomial), resp. -z*u^*(z) (phi odd),
from delta=prod(y_i-1/z) in K^*/squares, K=Q[z]/(g_{2t}).

PRE-REGISTERED KILL CRITERION: kill crack15 as a closure route if
(K1) calibration fails (new divisor at t7/t8/C13 inconsistent or
outside the saturated known span, or exact u|v^2-f_t verification
fails -- method/convention invalid); or (K2) span{D0,orbit,new}
dim < kerDim at every target t17/t18/C19 -- known span still does
not saturate.  A span gain short of saturation is recorded as
progress on known Gamma, not closure: coords see only the
J(Q)/2J(Q) image in the GRH-conditional computed kernel;
independence in J(Q) tensor Q, saturation, cond2, Coleman logs and
delta_class remain owed either way.  delta_paid=0 closes=0 unless
span=kerDim at a target AND the parent wires saturation/cond2.

Controls: D0 coords recovered per slice (crack13 Slice machinery);
mutation delta->delta+1 on a new divisor must not reproduce its
consistent coords; norm-square-but-nonsquare survivors are counted
(filter is necessary, not sufficient).  GP is function-wrapped,
stdin closed, RESULT asserted; GP exit code alone is never trusted.
No git, no Lean, no heavy slot.
"""
import importlib.util
import os
import shutil
import subprocess
import sys
import tempfile
import time
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location(
    "crack13", os.path.join(HERE, "crack13.py"))
c13 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c13)

TS = (7, 8, 13, 17, 18, 19)
TARGETS = (17, 18, 19)
PURE_MMAX = 600
AFFINE_MMAX = 240
AFFINE_PHIMAX = 60
SHIFTS = (-3, -2, -1, 1, 2, 3)
SCALES = (-3, -2, 2, 3)


def find_gp():
    gp = shutil.which("gp")
    if gp:
        return gp
    cand = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
    return cand if os.path.exists(cand) else None


GP_SCRIPT = r"""
default(parisizemax,200000000);
check(t,kind,c,m,F)={
  my(Phi=polcyclo(m),N,y=0);
  N=polresultant(Phi,F);
  if(!issquare(N),return(0));
  if(eulerphi(m)>72,
    print("NORMONLY ",t," ",kind," ",c," ",m," ",eulerphi(m));
    return(0));
  my(K=nfinit(Phi));
  if(nfeltissquare(K,Mod(F,Phi),&y),
    print("HIT ",t," ",kind," ",c," ",m," ",eulerphi(m)," ",
          Vecrev(lift(nfbasistoalg(K,y)))),
    print("NORMONLY ",t," ",kind," ",c," ",m," ",eulerphi(m)));
  return(0);
};
main()={
  my(ts=[7,8,13,17,18,19]);
  for(ti=1,#ts,
    my(t=ts[ti]);
    for(m=3,600,
      my(r=(2*t)%m,F);
      F=if(r==0,-3,1+4*sum(i=1,r-1,x^i));
      check(t,"pure",0,m,F);
    );
    for(ci=1,6,
      my(c=[-3,-2,-1,1,2,3][ci],
         F=1+4*sum(i=1,2*t-1,(x+c)^i));
      for(m=3,240,
        if(eulerphi(m)<=60,check(t,"shift",c,m,F));
      );
    );
    for(ci=1,4,
      my(c=[-3,-2,2,3][ci],
         F=1+4*sum(i=1,2*t-1,(c*x)^i));
      for(m=3,240,
        if(eulerphi(m)<=60,check(t,"scale",c,m,F));
      );
    );
  );
  print("RESULT crack15_gp done=1");
};
main(); quit;
"""


def run_gp():
    gp = find_gp()
    assert gp, "gp binary not found (PATH or sage env)"
    with tempfile.NamedTemporaryFile(
            "w", suffix=".gp", delete=False) as fh:
        fh.write(GP_SCRIPT)
        path = fh.name
    try:
        t0 = time.time()
        proc = subprocess.run(
            [gp, "-q", path], stdin=subprocess.DEVNULL,
            capture_output=True, text=True, timeout=900)
        elapsed = time.time() - t0
    finally:
        os.unlink(path)
    out = proc.stdout
    assert "RESULT crack15_gp done=1" in out, (
        "GP RESULT missing; stdout tail=%r stderr tail=%r"
        % (out[-2000:], proc.stderr[-2000:]))
    hits, normonly = [], []
    for line in out.splitlines():
        parts = line.split()
        if not parts:
            continue
        if parts[0] == "HIT":
            # HIT t kind c m phi [coeffs...]
            coeffs = line[line.index("[") + 1:line.rindex("]")]
            sqrt_coeffs = [Fraction(s.strip())
                           for s in coeffs.split(",") if s.strip()]
            hits.append({
                "t": int(parts[1]), "kind": parts[2],
                "c": int(parts[3]), "m": int(parts[4]),
                "phi": int(parts[5]), "sqrt": sqrt_coeffs})
        elif parts[0] == "NORMONLY":
            normonly.append((int(parts[1]), parts[2], int(parts[3]),
                             int(parts[4]), int(parts[5])))
    print(f"gp_elapsed={elapsed:.1f}s hits={len(hits)} "
          f"norm_square_nonsquare={len(normonly)}")
    return hits, normonly


# ---------- exact polynomial helpers (coeffs low -> high, Fractions) ----
def poly_mul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return out


def poly_shift(a, c):
    """a(y-c) given a(x): substitute x=y-c.  Coeffs Fractions."""
    out = [Fraction(0)]
    power = [Fraction(1)]          # (y-c)^k
    for coeff in a:
        if len(out) < len(power):
            out += [Fraction(0)] * (len(power) - len(out))
        for i, p in enumerate(power):
            out[i] += coeff * p
        power = poly_mul(power, [Fraction(-c), Fraction(1)])
    return out


def orbit_uv(hit):
    """(u,v) Mumford pair for the orbit divisor, exact Fractions.
    u monic integer polynomial; v^2 = f_t mod u to be verified."""
    m, c, kind = hit["m"], hit["c"], hit["kind"]
    phi_m = [Fraction(x) for x in c13.cyclotomic(m)]
    sqrt_poly = hit["sqrt"][:]     # V(x), V(zeta)^2 = f_t(orbit point)
    if kind == "pure":
        u, v = phi_m, sqrt_poly
    elif kind == "shift":
        # y = zeta + c  =>  zeta = y - c
        u = poly_shift(phi_m, c)
        v = poly_shift(sqrt_poly, c)
    elif kind == "scale":
        # y = c*zeta  =>  zeta = y/c ; u = c^phi Phi_m(y/c)
        phi = hit["phi"]
        # c^phi*Phi_m(y/c) has coeffs coeff_i*c^{phi-i}; make monic:
        u = [phi_m[i] * Fraction(c) ** (phi - i) for i in range(len(phi_m))]
        u = [x / u[-1] for x in u]
        v = [sqrt_poly[i] / Fraction(c) ** i
             for i in range(len(sqrt_poly))]
    else:
        raise ValueError(kind)
    return u, v


def verify_uv(t, u, v):
    f = [Fraction(x) for x in c13.f_coeffs(t)]
    diff = poly_mul(v, v)
    if len(diff) < len(f):
        diff += [Fraction(0)] * (len(f) - len(diff))
    diff = [diff[i] - (f[i] if i < len(f) else Fraction(0))
            for i in range(len(diff))]
    _, rem = c13.poly_divmod(diff, u)
    return all(x == 0 for x in rem)


def delta_of_u(u):
    """delta(D) mod squares from u: (-1)^phi u^*(z) (phi even),
    -z*u^*(z) (phi odd), u^* reciprocal polynomial."""
    phi = len(u) - 1
    ustar = list(reversed(u))
    if phi % 2 == 0:
        return ustar
    return [Fraction(0)] + [-x for x in ustar]


def main():
    hits, normonly = run_gp()
    by_t = {t: [h for h in hits if h["t"] == t] for t in TS}
    summary = {}
    calib_ok = True
    new_names = {}
    for t in TS:
        sl = c13.Slice(t)
        d0_sol, rank, bad, _ = sl.coords_of_delta([0, -1])
        assert d0_sol is not None and bad == 0 and rank == sl.ker, t
        coords = [("D0", d0_sol)]
        known_u = set()
        for dv in c13.orbit_divisors(t):
            sol, _, bad_i, _ = sl.coords_of_delta(dv["delta"])
            assert sol is not None and bad_i == 0, (t, dv["d"])
            coords.append((f"D{dv['d']}", sol))
            known_u.add(tuple(c13.cyclotomic(dv["d"])))
        span_before = c13.f2_rank([c for _, c in coords])

        seen_u = set()
        fresh = []
        for hit in by_t[t]:
            u, v = orbit_uv(hit)
            assert u[-1] == 1 and all(x.denominator == 1 for x in u), hit
            ok = verify_uv(t, u, v)
            if not ok:
                calib_ok = False
                print(f"t={t} VERIFY_FAIL {hit['kind']} c={hit['c']} "
                      f"m={hit['m']}")
                continue
            u_key = tuple(int(x) for x in u)
            if u_key in seen_u:
                continue
            seen_u.add(u_key)
            delta = delta_of_u(u)
            sol, rnk, bad_i, neq = sl.coords_of_delta(delta)
            name = (f"D{hit['m']}" if hit["kind"] == "pure"
                    else f"D{hit['m']}{hit['kind']}{hit['c']:+d}")
            is_new_u = u_key not in known_u
            print(f"t={t} hit {hit['kind']} c={hit['c']} m={hit['m']} "
                  f"phi={hit['phi']} v_coeffs="
                  f"{[str(x) for x in v]} coords={sol} rank={rnk} "
                  f"inconsistent={bad_i} equations={neq} "
                  f"new_u={int(is_new_u)}")
            if sol is None or bad_i:
                calib_ok = False
                continue
            if is_new_u:
                fresh.append((name, sol, delta))
                coords.append((name, sol))
        span_after = c13.f2_rank([c for _, c in coords])
        indep, cur = [], []
        for name, c in coords:
            if c13.f2_rank(cur + [c]) > c13.f2_rank(cur):
                indep.append(name)
                cur.append(c)
        new_names[t] = [n for n, _, _ in fresh]
        print(f"t={t} span_before={span_before} span_after={span_after} "
              f"kerDim={sl.ker} independent={indep} "
              f"new_divisors={new_names[t]}")
        if t in (7, 8, 13) and span_after != span_before:
            calib_ok = False
        # mutation control on first fresh divisor, else D0
        base_delta = fresh[0][2] if fresh else [Fraction(0), Fraction(-1)]
        mut = list(base_delta)
        mut[0] += 1
        msol, _, mbad, _ = sl.coords_of_delta(mut)
        orig = fresh[0][1] if fresh else d0_sol
        mut_detected = (msol is None) or (mbad > 0) or (msol != orig)
        print(f"t={t} mutation delta+1 detected={int(mut_detected)} "
              f"mut_inconsistent={mbad}")
        calib_ok = calib_ok and mut_detected
        summary[t] = (span_before, span_after, sl.ker)

    saturated = [t for t in TARGETS if summary[t][1] == summary[t][2]]
    gains = {t: summary[t][1] - summary[t][0] for t in TARGETS}
    kill = (not calib_ok) or (not saturated)
    print("RESULT crack15 "
          f"calibration_ok={int(calib_ok)} "
          + " ".join(f"t{t}_span={summary[t][0]}->{summary[t][1]}"
                     f"/{summary[t][2]}" for t in TARGETS)
          + f" span_gains={gains} saturated_targets={saturated} "
          f"new_divisors={ {t: new_names[t] for t in TS if new_names[t]} } "
          f"pure_mmax={PURE_MMAX} affine_mmax={AFFINE_MMAX} "
          f"kill_as_closure={int(kill)} delta_paid=0 closes=0 grh=1")
    print("Friction footer: crack4/crack13 searched orbit divisors only "
          "with binomial v=a*y^k+b, so the general-v cyclotomic orbit "
          "at C19 (m=14, v=-(1+2y^2+2y^4)) was invisible; the norm "
          "resultant(Phi_m,F_r) being a perfect square is the cheap "
          "exact filter that makes m<=600 searchable, and nfeltissquare "
          "survivors still need exact u|v^2-f_t verification in Python "
          "because GP sqrt coefficients are basis-dependent. Rule: "
          "orbit-divisor searches state the v-shape searched (binomial "
          "vs general), the norm-filter range, and dedupe by u (shifted "
          "orbits reparametrise known divisors, e.g. zeta_6-1=zeta_3); "
          "a span gain in the GRH-conditional kernel is not rank, "
          "saturation, or delta payment.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
