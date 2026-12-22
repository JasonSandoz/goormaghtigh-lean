#!/usr/bin/env python3
"""Moonshot249 -- mod-ell isogeny-character (1-dim quotient of J_t[ell])
descent screen, ell in {3,5}.

Idea (not in 244 ell-saturation of Gamma, 245 rational v=a/b,
246 q-saturation/index, 247 Richelot pair-partition 2-isogeny,
248 audit): if J_t[ell] has a Galois-stable 1-dimensional
quotient (equivalently, by Weil-pairing duality, a rational
ell-isogeny character / 1-dim subspace), then Frobenius at every
good prime p has an eigenvalue in F_ell^*.  The Frobenius
charpoly on the ell-adic Tate module is the reciprocal of
L_p(T)=det(1-T*Frob_p) (PARI hyperellcharpoly), so an F_ell
eigenvalue exists iff L_p mod ell has a root in F_ell^* (root a
<-> eigenvalue a^-1; a=0 impossible for p != ell since constant
term is p^g).  One good p with no F_ell root kills every
1-dim-quotient / ell-isogeny-character descent at that slice.

Pre-registered criterion: slices t in {12,13,15,17,18,19}
(C19 = t19), ell in {3,5}, good primes p <= 31, p != ell.
LIVE iff some (t,ell) has an F_ell root at every good p <= 31
(candidate character, worth a character-identification lane);
KILLED iff every (t,ell) has a witness p <= 31 with no root.
Kill scope: 1-dim quotients of J_t[ell] only; higher-dim
subrepresentations / other isogenies not excluded.

Cross-checks in-run: (a) own point count #C_t(F_p) equals
p+1+c1 where c1 = coeff of T in L_p (sign pinned by the count,
asserted per (t,p)); (b) constant term = p^g; (c) functional
equation c_{2g-i} = p^{g-i} c_i for all i; (d) synthetic
positive: L=(1-T)(1-pT) has root 1 mod ell; synthetic negative
checked by brute force on random polys vs root scan.
No Lean, no Magma. TMPDIR pinned to workspace (lane121 friction).
"""
import os
import random
import subprocess
import sys
import time

os.environ.setdefault("TMPDIR", os.path.expanduser("~/workspace"))
GP = os.path.expanduser("~/miniforge3/envs/sage/bin/gp")
SLICES = [12, 13, 15, 17, 18, 19]
ELLS = [3, 5]
PMAX = 31


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def gp_charpolys(t, pmax):
    """{p: coeff list low->high} for good p<=pmax, one GP process."""
    script = (
        "default(parisize, 268435456);\n"
        f"t={t}; f=1+4*sum(i=1,2*t-1,y^i);\n"
        f"forprime(p=3,{pmax},"
        " my(fm=Mod(f,p));"
        " if(poldegree(gcd(fm,deriv(fm)))>0, print(p,\" BAD\"); next);"
        " my(L=hyperellcharpoly(fm)); print(p,\" \",Vec(L)));\n"
        "quit;\n")
    out = subprocess.run([GP, "-q"], input=script, capture_output=True,
                         text=True, timeout=600)
    res = {}
    for line in out.stdout.splitlines():
        line = line.strip()
        if not line:
            continue
        head, _, rest = line.partition(" ")
        p = int(head)
        if rest.strip() == "BAD":
            res[p] = None
        else:
            coeffs = [int(x) for x in rest.strip().strip("[]").split(",")]
            res[p] = coeffs
    assert res, (t, out.stdout, out.stderr)
    return res


def point_count(t, p):
    """#C_t(F_p) by brute force, incl. point at infinity (deg odd)."""
    squares = {}
    for x in range(p):
        squares.setdefault(x * x % p, 0)
        squares[x * x % p] += 1
    total = 1  # infinity
    for y in range(p):
        fy = (1 + 4 * sum(pow(y, i, p) for i in range(1, 2 * t))) % p
        total += squares.get(fy, 0)
    return total


def roots_mod(coeffs, ell):
    return [a for a in range(ell)
            if sum(c * a ** i for i, c in enumerate(coeffs)) % ell == 0]


def main():
    t0 = time.time()
    # synthetic controls
    assert roots_mod([1, -6, 5], 3) == [1, 2]      # (1-T)(1-5T) mod 3
    rng = random.Random(249)
    for _ in range(200):
        ell = rng.choice(ELLS)
        coeffs = [rng.randrange(50) for _ in range(9)]
        brute = [a for a in range(ell)
                 if sum(c * pow(a, i, ell) for i, c in enumerate(coeffs)) % ell == 0]
        assert roots_mod(coeffs, ell) == brute
    print("controls=PASS")

    live = []
    witnesses = {}
    for t in SLICES:
        g = t - 1
        polys = gp_charpolys(t, PMAX)
        for p in primes_upto(PMAX):
            if p < 3 or p not in polys:
                continue
            coeffs = polys[p]
            if coeffs is None:
                print(f"t={t} p={p} BAD")
                continue
            assert len(coeffs) == 2 * g + 1 and coeffs[0] == 1, (t, p)
            assert coeffs[-1] == p ** g, (t, p, "constant")
            for i in range(2 * g + 1):  # functional equation
                assert coeffs[2 * g - i] == p ** (g - i) * coeffs[i] if i <= g \
                    else True, (t, p, i)
            npc = point_count(t, p)
            assert npc == p + 1 + coeffs[1], (t, p, npc, coeffs[1])
            print(f"t={t} p={p} #C={npc} c1={coeffs[1]} "
                  + " ".join(f"roots_mod{ell}={roots_mod(coeffs, ell)}"
                             for ell in ELLS if p != ell))
        for ell in ELLS:
            wit = None
            for p in sorted(polys):
                if p == ell or polys[p] is None:
                    continue
                if not roots_mod(polys[p], ell):
                    wit = p
                    break
            witnesses[(t, ell)] = wit
            if wit is None:
                live.append((t, ell))
            print(f"t={t} ell={ell} witness_no_root_p={wit}")
    verdict = "LIVE" if live else "KILLED"
    print(f"RESULT moonshot249 verdict={verdict} live={live} "
          f"witnesses={ {f't{t}_ell{e}': w for (t, e), w in witnesses.items()} } "
          f"slices={SLICES} ells={ELLS} pmax={PMAX} "
          f"delta_paid=0 closes=0 secs={time.time()-t0:.1f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
