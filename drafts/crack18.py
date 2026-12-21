#!/usr/bin/env python3
"""crack18 -- small-v factorisation search for non-cyclotomic Mumford
divisors at t=17,18,19 (the remaining span gap is 2 at each target).

Moonshot: crack4/crack13/crack14/crack15/crack16 found rational divisor
classes only from cyclotomic u = Phi_d (families A/B/C, then general-v
cyclotomic screening, D14 at C19).  Known span in the computed 2-Selmer
kernel: t17 3/5, t18 9/11, C19 4/6 -- gap 2 everywhere.  If two more
independent rational divisor classes exist with small Mumford data, span
saturates, enlarged-Gamma cond2 goes vacuous (as at C13/t15, orbit_cond2),
and Coleman repricing starts from a full known span.

Dual search shape (not run before): instead of fixing u cyclotomic and
screening v, fix a SMALL v and factor v^2 - f_t over Z exactly (PARI
factor, batch).  Every irreducible factor u with 2 <= deg u <= g=t-1
gives a semi-reduced Mumford pair [u, v mod u] (u | v^2 - f_t by
construction), hence a rational divisor class; products of factors are
sums of classes, so irreducible factors suffice for span.  This sees
non-cyclotomic u that every Phi_d-shaped search is blind to.

Search space (exact, stated whole):
  A dense:      v deg<=4, coeff of y^4 in [-2,2], other coeffs in [-3,3]
                (12005 v per t; includes D14's v=1+2y^2+2y^4 at t19
                as positive control)
  B half-int:   v = w/2, w deg<=3 coeffs in [-4,4], w not all even
                (factor w^2 - 4 f_t; 5936 w per t)
  C sparse:     v = a y^k + b y^l + c, 1<=l<k<=8, a,b in [-3,3]\\{0},
                c in [-3,3]  (7056 v per t)
Targets t=17,18,19; calibration t=7 (A only, span must stay 1/1).
No git/heavy/Lean.  GP function-wrapped main(), stdin=DEVNULL, RESULT
asserted, delimiter-separated HIT lines (GP exit code never trusted).

Scoring: distinct u per t, monic-normalised, separable, exact remainder
check u | v^2 - f_t in Python (Fraction arithmetic), delta representative
rev(u)*(-z)^{deg u} (theta=1/z convention, c13_selmer_fast.gp:51-54;
D0: u=y -> -z), kernel coords via crack13 split-prime Legendre
functionals (imported Slice), baseline span from D0 + orbit divisors
(+D14 at t19) asserted 3/5, 9/11, 4/6 before any new class is scored.
Mutation control: delta+1 must be inconsistent.

Pre-registered kill criteria:
  K1 no u beyond known orbit/D14 u-set at any target -> kill as closure
     route at this box (box stated whole; larger box is a new claim).
  K2 new u exist but all coords lie in baseline span -> no span gain,
     bookkeeping only.
  Pass: span gain >=1 at a target; saturation (gap 2 -> 0) is the crack.
Ceiling whole regardless: coords are in the GRH-conditional computed
kernel; independence in J(Q) tensor Q, Gamma saturation, cond2/Coleman
wiring and delta_class remain owed.  delta_paid=0 unless saturation +
cond2 vacuity are both exhibited, and even then GRH labels stay.
"""
import itertools
import os
import subprocess
import sys
from fractions import Fraction

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "drafts"))
import crack13  # noqa: E402  (Slice, orbit_divisors, f2_rank, cyclotomic)

GP = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
TARGETS = (17, 18, 19)
CALIB = (7,)


def gp_script():
    """Batch factorisation.  HIT|t|denom|vcoeffs|ucoeffs|exp lines,
    coeffs low->high comma-separated; RESULT line with counts."""
    return r"""
hit(t, denom, v, fac) = {
  for(i=1, matsize(fac)[1],
    my(u = fac[i,1], du = poldegree(u));
    if(du >= 2 && du <= t-1,
      print1("HIT|", t, "|", denom, "|");
      for(j=0, poldegree(v), print1(polcoeff(v,j), if(j<poldegree(v), ",", "")));
      print1("|");
      for(j=0, du, print1(polcoeff(u,j), if(j<du, ",", "")));
      print("|", fac[i,2]);
    );
  );
};
main() = {
  my(total = 0);
  for(tt=1, 4,
    my(t = [7,17,18,19][tt], f = 1, cnt = 0);
    for(k=1, 2*t-1, f += 4*y^k);
    \\ A dense v deg<=4
    for(a=-2,2, for(b=-3,3, for(c=-3,3, for(d=-3,3, for(e=-3,3,
      my(v = a*y^4+b*y^3+c*y^2+d*y+e);
      cnt++; hit(t, 1, v, factor(v^2-f));
    )))));
    if(t > 7,
      \\ B half-integer v = w/2, w deg<=3 not all even
      for(a=-4,4, for(b=-4,4, for(c=-4,4, for(d=-4,4,
        if(a%2==0 && b%2==0 && c%2==0 && d%2==0, next);
        my(w = a*y^3+b*y^2+c*y+d);
        cnt++; hit(t, 2, w, factor(w^2-4*f));
      ))));
      \\ C sparse trinomial v = a y^k + b y^l + c
      for(k=2,8, for(l=1,k-1,
        for(a=-3,3, if(a==0, next);
          for(b=-3,3, if(b==0, next);
            for(c=-3,3,
              my(v = a*y^k + b*y^l + c);
              cnt++; hit(t, 1, v, factor(v^2-f));
            );
          );
        );
      ));
    );
    total += cnt;
    print("COUNT|", t, "|", cnt);
  );
  print("RESULT crack18_gp total=", total);
};
main(); quit;
"""


def parse_hits(out):
    hits = {}   # (t, u_tuple_monic) -> (denom, v_coeffs, exp)
    counts = {}
    for line in out.splitlines():
        if line.startswith("COUNT|"):
            _, t, cnt = line.split("|")
            counts[int(t)] = int(cnt)
        elif line.startswith("HIT|"):
            _, t, denom, vc, uc, exp = line.split("|")
            t, denom, exp = int(t), int(denom), int(exp)
            v = [int(x) for x in vc.split(",")]
            u = [Fraction(int(x)) for x in uc.split(",")]
            lead = u[-1]
            u = tuple(c / lead for c in u)          # monic normalise
            key = (t, u)
            if key not in hits:
                hits[key] = (denom, v, exp)
    return hits, counts


def poly_mod_frac(a, u):
    """Remainder of a modulo monic u, Fraction coeffs low->high."""
    a = list(a) + [Fraction(0)] * max(0, len(u) - 1 - len(a))
    du = len(u) - 1
    for k in range(len(a) - 1, du - 1, -1):
        coeff = a[k]
        if coeff:
            for i in range(du + 1):
                a[k - du + i] -= coeff * u[i]
    return a[:du]


def separable(u):
    """gcd(u, u') == 1 via exact Euclidean algorithm over Q."""
    def trim(p):
        p = list(p)
        while len(p) > 1 and p[-1] == 0:
            p.pop()
        return p
    a = trim(u)
    b = trim([Fraction(i) * u[i] for i in range(1, len(u))])
    while len(b) > 1 or b[0] != 0:
        # remainder of a modulo b (b not necessarily monic)
        r = list(a) + [Fraction(0)] * max(0, len(b) - len(a))
        db = len(b) - 1
        for k in range(len(r) - 1, db - 1, -1):
            coeff = r[k] / b[-1]
            if coeff:
                for i in range(db + 1):
                    r[k - db + i] -= coeff * b[i]
        a, b = b, trim(r[:db] if db else [Fraction(0)])
        if len(b) == 1 and b[0] == 0:
            break
    return len(a) == 1


def delta_of_u(u):
    """rev(u) * (-z)^{deg u}, coeffs low->high in z (Fraction)."""
    d = len(u) - 1
    rev = list(reversed(u))
    sign = Fraction(-1) if d % 2 else Fraction(1)
    out = [Fraction(0)] * d + [sign * c for c in rev]
    while len(out) > 1 and out[-1] == 0:
        out.pop()
    return out


def baseline(t, sl):
    """D0 + orbit divisors (+D14 at t19): (coords list, known u set)."""
    coords = []
    sol, rank, bad, _ = sl.coords_of_delta([0, -1])
    assert sol is not None and bad == 0 and rank == sl.ker, (t, "D0")
    coords.append(("D0", sol))
    known_u = {tuple(Fraction(c) for c in [0, 1])}   # u = y
    for dv in crack13.orbit_divisors(t):
        sol, _, bad, _ = sl.coords_of_delta(dv["delta"])
        assert sol is not None and bad == 0, (t, dv["d"])
        coords.append((f"D{dv['d']}", sol))
        known_u.add(tuple(Fraction(c) for c in crack13.cyclotomic(dv["d"])))
    if t == 19:
        u14 = tuple(Fraction(c) for c in crack13.cyclotomic(14))
        sol, _, bad, _ = sl.coords_of_delta(delta_of_u(list(u14)))
        assert sol is not None and bad == 0, (t, "D14")
        coords.append(("D14", sol))
        known_u.add(u14)
    return coords, known_u


def main():
    # self-tests: delta convention on D0 and D3 (palindromic control),
    # separable guard, exact remainder on planted D14 at t19.
    assert delta_of_u([Fraction(0), Fraction(1)]) == [0, -1]
    assert separable([Fraction(1), Fraction(1), Fraction(1)])
    assert not separable([Fraction(0), Fraction(0), Fraction(1)])  # y^2
    u14 = [Fraction(c) for c in crack13.cyclotomic(14)]
    v14 = [Fraction(1), 0, 2, 0, 2]
    f19 = [Fraction(c) for c in crack13.f_coeffs(19)]
    diff = [Fraction(0)] * max(9, len(f19))
    for i, a in enumerate(v14):
        for j, b in enumerate(v14):
            diff[i + j] += a * b
    for i, c in enumerate(f19):
        diff[i] -= c
    assert all(c == 0 for c in poly_mod_frac(diff, u14)), "D14 planted"
    print("self_test delta_convention=1 separable_guard=1 d14_planted=1")

    import tempfile
    with tempfile.NamedTemporaryFile("w", suffix=".gp", delete=False) as fh:
        fh.write(gp_script())
        gp_path = fh.name
    try:
        proc = subprocess.run([GP, "-q", gp_path], capture_output=True,
                              text=True, stdin=subprocess.DEVNULL, timeout=900)
    finally:
        os.unlink(gp_path)
    assert "RESULT crack18_gp" in proc.stdout, proc.stdout[-2000:] + proc.stderr[-500:]
    hits, counts = parse_hits(proc.stdout)
    print(f"gp_counts={counts} distinct_u_hits={len(hits)}")

    expected_span = {7: (1, 1), 17: (3, 5), 18: (9, 11), 19: (4, 6)}
    summary = {}
    calib_ok = True
    for t in CALIB + TARGETS:
        sl = crack13.Slice(t)
        coords, known_u = baseline(t, sl)
        base_span = crack13.f2_rank([c for _, c in coords])
        assert (base_span, sl.ker) == expected_span[t], (t, base_span, sl.ker)
        f = [Fraction(c) for c in crack13.f_coeffs(t)]
        new_u, scored = [], []
        for (tt, u), (denom, v, exp) in sorted(hits.items()):
            if tt != t or u in known_u:
                continue
            if not separable(list(u)):
                print(f"t={t} nonseparable_u_skipped deg={len(u)-1} u={list(u)}")
                continue
            # exact verification u | (v/denom)^2 - f_t
            vv = [Fraction(c, denom) for c in v]
            diff = [Fraction(0)] * max(2 * len(vv) - 1, len(f))
            for i, a in enumerate(vv):
                for j, b in enumerate(vv):
                    diff[i + j] += a * b
            for i, c in enumerate(f):
                diff[i] -= c
            rem = poly_mod_frac(diff, list(u))
            assert all(c == 0 for c in rem), (t, u, v, denom)
            delta = delta_of_u(list(u))
            sol, rank, bad, neq = sl.coords_of_delta(delta)
            # mutation control on first new u per t
            mut = delta[:]
            mut[0] += 1
            _, _, mut_bad, _ = sl.coords_of_delta(mut)
            new_u.append(u)
            scored.append((u, denom, v, exp, sol, bad, neq, mut_bad))
            print(f"t={t} NEW u_deg={len(u)-1} u={[str(c) for c in u]} "
                  f"v={v} denom={denom} exp={exp} coords={sol} "
                  f"inconsistent={bad} equations={neq} mutation_bad={mut_bad}")
        all_coords = [c for _, c in coords] + \
                     [s[4] for s in scored if s[4] is not None and s[5] == 0]
        span_after = crack13.f2_rank(all_coords)
        # positive control: D14 u must be among hits at t19
        d14_hit = None
        if t == 19:
            d14_hit = (19, tuple(Fraction(c)
                                 for c in crack13.cyclotomic(14))) in hits
            calib_ok = calib_ok and bool(d14_hit)
        if t == 7:
            calib_ok = calib_ok and span_after == 1
        summary[t] = dict(base=base_span, ker=sl.ker, new=len(new_u),
                          span_after=span_after, d14_hit=d14_hit)
        print(f"t={t} baseline_span={base_span}/{sl.ker} new_u={len(new_u)} "
              f"span_after={span_after}/{sl.ker} d14_hit={d14_hit}")

    saturated = [t for t in TARGETS
                 if summary[t]["span_after"] == summary[t]["ker"]]
    gain = [t for t in TARGETS
            if summary[t]["span_after"] > summary[t]["base"]]
    kill = int(not gain)
    print("RESULT crack18 "
          + " ".join(f"t{t}_span={summary[t]['base']}->{summary[t]['span_after']}"
                     f"/{summary[t]['ker']}_newu={summary[t]['new']}"
                     for t in TARGETS)
          + f" calib_ok={int(calib_ok)} span_gain={gain} "
          f"saturated={saturated} kill_as_closure={kill} "
          "delta_paid=0 closes=0 grh=1")
    print("Friction footer: orbit-divisor searches fixed u=Phi_d and "
          "screened v, so non-cyclotomic u was invisible by construction; "
          "dual small-v factorisation sees general u but only inside the "
          "stated v box (dense deg<=4 / half-integer deg<=3 / sparse "
          "trinomial k<=8) -- a no-hit result kills this box, not the "
          "existence of further generators, and span in the computed "
          "kernel is never independence/saturation/delta payment.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
