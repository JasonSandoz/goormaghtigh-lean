#!/usr/bin/env python3
"""S-enlargement audit t17/t18/C19 (delta only).

External claim audited: enlarging S by q3|3 gains W3~1.77 (all m),
pole cost on d->d/2, net +1.61 C19 / +0.82 t17 / -1.02 t18.

FINDING 1 (double count): 3 is ALREADY in descentPrimes S_fin for
all three fields (asserted from landed exports below), and the
incl-S-odd margins of bddf_plateau_actual_t17_t19.py already
contain the ideals above 3.  S gains there: t17 1.77, t18 4.99,
C19 1.94 -- t17's 1.77 IS W3.  New gain from "enlarging at 3" = 0.
The external catch applies in full.

FINDING 2 (stacking ceiling): hypothetically enlarging S by small
primes q not in S, granting the external premise B->B-1 per added
prime (d halved, pole term doubles each time -- itself an
accounting assumption: enlarging S redefines Cl_S and the Selmer
ambient, B' is not automatic), net gain per prime is
W_q - pole, pole growing x2 per step.  Even granting it, max
cumulative net over k stacked smallest primes is computed below
and compared with actual incl-S deficits at B0=1e6
(t17 -18.35, t18 -28.62, C19 -26.35): stacking cannot close.

W_q computed exactly: ideals above q via GP factormod (index is a
2-power, Dedekind valid odd q; degree checksum sum f*e=n), weight
sum_m 4logQ/(Q^m+1) f(m logQ), f = plateau autocorr at the
actual-opt operating points of the t17_t19 run.  q=2 excluded
(already in S, ramified, counted by hand elsewhere as lb omission).

No git/Lean/heavy.  delta_paid=0, GRH whole.
Friction: S-enlargement proposals must check descentPrimes first;
3 in S at every t>=9 field here.  Rule: quote S_fin membership
+ whether incl-S margin already contains the prime, before pricing
any enlargement gain.
"""
import json, math, os, shutil, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "drafts"))
from bddf_plateau import f_plateau, int_f_inf  # noqa: E402

# t, export, n, B, d, A, Bt (actual-opt t17_t19 run), deficit incl-S @1e6
FIELDS = [
    (17, "t17_selmer_fast_v3.json", 33, 7, 256, 40.5, 71.5, 18.3527),
    (18, "t18_selmer_fast_v3.json", 35, 4, 32, 16.5, 36.5, 28.6218),
    (19, "c19_selmer_export.json", 37, 9, 1024, 71.5, 71.5, 26.3515),
]
CANDS = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47]


def gp_path():
    for c in [os.environ.get("GP"), shutil.which("gp"),
              str(Path.home() / "miniforge3/envs/sage/bin/gp")]:
        if c and Path(c).exists():
            return c
    raise SystemExit("RESULT delta_s_enlarge fail=no_gp delta_paid=0")


def ideals_above(n, q):
    prog = (f"main()={{my(g=x^{n}+4*sum(i=0,{n-1},x^i),"
            f"f=factormod(g,{q}));"
            "for(i=1,#f[,1],print(poldegree(f[i,1]),\"^\",f[i,2]))};\n"
            "main();\nquit;\n")
    out = subprocess.run([gp_path(), "-q"], input=prog,
                         capture_output=True, text=True).stdout
    pairs = []
    for line in out.splitlines():
        line = line.strip()
        if "^" in line:
            a, b = line.split("^")
            pairs.append((int(a), int(b)))
    assert sum(f * e for f, e in pairs) == n, (n, q, pairs)
    return pairs


def weight(pairs, q, A, Bt):
    tot = 0.0
    for fdeg, _e in pairs:
        Q = q ** fdeg
        lQ = fdeg * math.log(q)
        m = 1
        while True:
            term = 4 * lQ / (Q ** m + 1) * f_plateau(m * lQ, A, Bt)
            tot += term
            if term < 1e-12 or m > 60:
                break
            m += 1
    return tot


def main():
    rows = []
    for t, fname, n, B, d, A, Bt, deficit in FIELDS:
        e = json.loads((ROOT / "drafts" / fname).read_text())
        s_fin = e["descentPrimes"]
        assert 3 in s_fin, (t, s_fin)
        pole = 4 * int_f_inf(A, Bt) / d
        w = {}
        for q in CANDS:
            w[q] = weight(ideals_above(n, q), q, A, Bt)
        # stacking: smallest q not in S first, pole doubles per step
        # descending W = best-case subset order (upper bound on stacking)
        stack = sorted((q for q in CANDS if q not in s_fin),
                       key=lambda q: -w[q])
        cum, best, best_k, p = 0.0, 0.0, 0, pole
        for k, q in enumerate(stack, 1):
            cum += w[q] - p
            p *= 2
            if cum > best:
                best, best_k = cum, k
        print(f"t={t} B={B} d={d} A={A} Bt={Bt} pole={pole:.4f} "
              f"3_in_S=1 W3={w[3]:.4f} W3_already_counted=1 "
              f"new_gain_p3=0 deficit_inclS_1e6={deficit}")
        print("  W_q " + " ".join(f"{q}:{w[q]:.3f}" for q in CANDS))
        print(f"  stack_best_net={best:.4f} at k={best_k} "
              f"closes_deficit={int(best >= deficit)}")
        rows.append((t, w[3], best, deficit))
    ok = all(best < deficit for _, _, best, deficit in rows)
    print(f"RESULT delta_s_enlarge p3_already_in_S=3/3 new_gain_p3=0 "
          f"stack_closes_any={int(not ok)} delta_paid=0 grh=1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
