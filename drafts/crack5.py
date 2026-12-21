#!/usr/bin/env python3
"""Moonshot crack5: root-number / 2-parity shaving (theories2 N14).

Curve C_t: X^2 = f_t(y) = 4*R_{2t}(y)-3 = 1+4y+...+4y^{2t-1}, genus g=t-1.
Claim tested: DDMM 2-parity (dim Sel^(2)(J_t) mod 2 determined by global
root number W(J_t), W = (-1)^{dim Sel}) can shave delta_class, because
kerDim parity is known from exports (t17 ker5, t18 ker11, C19 ker6) and
a parity mismatch would force delta_class odd, a match in a slack-2 case
could in principle pin delta_class in {0,2} vs {1}.

Method (exact, light):
  disc(f_t) = (-1)^{t-1} 2^{4t-4} A_t/(8t-3)^2,
  A_t = 4(2t)^{2t} + 3^{2t}(2t-1)^{2t-1}   (verified vs sympy, t<=8).
  Good reduction at 2 (X=2u+1 gives u^2+u = y+...+y^{2t-2} mod 2, smooth
  affine; one point at infinity), so eps_2 = +1. eps_inf = (-1)^g.
  Odd bad p | A_t/(8t-3)^2, p != 3 or 3 not | t: f mod p has a double
  root r (checked: gcd(f,f') degree 1 for every such p, t<=12), node
  split iff f''(r)/2 is a square mod p, eps_p = -legendre(f''(r)/2, p)
  (det(-Frob) on the 1-dim toric character group).
  Closed form: double root r = -2t/(3(2t-1)) mod p (from h=(y-1)f,
  h'=8t y^{2t-1}-3), and f''(r)/2 = 27(2t-1)^3/(4t(8t-3)), so
  eps_p = -(C_t/p), C_t = 3t(2t-1)(8t-3)  (verified per p, t<=12).
  Hence, away from p=3 when 3|t (big cluster, eps_3 not computed here),
  W(J_t) = eps_inf * (-1)^{omega(A'_t)} * Jacobi(C_t, A'_t) * [eps_3],
  A'_t = odd part of disc with 3s removed. Jacobi is computable without
  factoring; (-1)^{omega} is Liouville parity of a 63/51/72-digit integer
  at t=17,18,19 (3s removed at t18) and is NOT determined by A'_t mod anything small.

Validation: W computed prime-by-prime matches (-1)^{kerDim} at every
3-not-|-t slice t=4,5,7,8,10,11 (kerDim 1,2,1,3,2,4; t<=8 certified
delta=0, t10/t11 GRH-conditional exports). At 3|t (t=3,6,9,12) the
inferred eps_3 needed for parity match is +1,-1,-1,-1 respectively;
eps_3 cluster computation owed, not asserted.

Verdict: parity mechanism is real and validated, but at t17/t18/C19 it
is exactly as hard as factoring A'_t (63/51/72 digits; trial division
to 10^6 + capped Pollard rho below leaves 63/43/63-digit cofactors) plus eps_3
at t18. Even if W were known, parity only forces delta_class parity:
slacks are 7/4/9, so no slice closes from parity alone. Kill as a
closure route; keep as a consistency check if A'_t ever factors (ECM/GNFS
heavy slot) and as eps_3 cluster test at 3|t.
delta_paid=0 closes=0 grh=1 (kerDim inputs GRH-conditional at t>=10).

Friction footer: first prototype used f constant -3 instead of +1
(4*R-3 = 1+4y+...), giving gcd degree 0 at every bad prime and a
plausible-looking W; caught only because known point (0,+-1) forces
f(0)=1. Rule: hyperelliptic model claims state f(0) / known-point
substitution check before any discriminant or root-number computation.
Second friction: sympy factorint on A'_13 ran >2 min with no output;
factorisation attempts must be capped and report cofactor digits,
never run unbounded in a light test.
"""
import math
import random
import sympy as sp

KER = {3:1,4:1,5:2,6:3,7:1,8:3,9:4,10:2,11:4,12:7,13:2,14:6,
       15:5,16:3,17:5,18:11,19:6}  # export kerDim; GRH-cond. t>=10 ex. t9

def trim(a):
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a

def pdivmod(a, b, p):
    a = [x % p for x in a]; trim(a)
    q = [0] * max(1, len(a) - len(b) + 1)
    inv = pow(b[-1] % p, -1, p)
    while len(a) >= len(b) and any(a):
        k = len(a) - len(b); c = a[-1] * inv % p; q[k] = c
        for i in range(len(b)):
            a[i+k] = (a[i+k] - c * b[i]) % p
        trim(a)
    return trim(q), trim(a)

def pgcd(a, b, p):
    a = trim([x % p for x in a]); b = trim([x % p for x in b])
    while any(b):
        _, r = pdivmod(a, b, p); a, b = b, r
    inv = pow(a[-1], -1, p)
    return [x * inv % p for x in a]

def peval(a, x, p):
    s = 0
    for c in reversed(a):
        s = (s * x + c) % p
    return s

def leg(a, p):
    a %= p
    return 0 if a == 0 else (1 if pow(a, (p-1)//2, p) == 1 else -1)

def coeffs(t):
    f = [1] + [4] * (2*t - 1)                    # 1+4y+...+4y^{2t-1}
    fp = [4*i for i in range(1, 2*t)]
    fpp = [4*i*(i-1) for i in range(2, 2*t)]
    assert peval(f, 0, 10**9+7) == 1            # known points (0,+-1)
    return f, fp, fpp

def disc_odd(t):
    A = 4*(2*t)**(2*t) + 3**(2*t) * (2*t-1)**(2*t-1)
    assert A % (8*t-3)**2 == 0
    return A // (8*t-3)**2

def main():
    y = sp.symbols('y')
    # disc closed form vs sympy, t<=8
    for t in range(3, 9):
        fexpr = 4*sum(y**i for i in range(2*t)) - 3
        d = int(sp.discriminant(fexpr, y))
        formula = (-1)**(t-1) * 2**(4*t-4) * disc_odd(t)
        assert d == formula, (t, d, formula)
    print("disc_formula_ok t=3..8")

    match, eps3_inferred = [], {}
    for t in range(3, 13):
        odd = disc_odd(t)
        fac = sp.factorint(odd)
        f, fp, fpp = coeffs(t)
        C = 3*t*(2*t-1)*(8*t-3)
        prod, bad3 = (-1)**(t-1), False
        for p, e in fac.items():
            if p == 3 and t % 3 == 0:
                bad3 = True
                continue
            g = pgcd(f, fp, p)
            assert len(g) - 1 == 1, (t, p, len(g)-1)   # single double root
            r = (-g[0]) % p
            assert r == (-2*t * pow(3*(2*t-1), -1, p)) % p, (t, p)
            eps_p = -leg(peval(fpp, r, p) * pow(2, -1, p), p)
            assert eps_p == -leg(C, p), (t, p)          # closed form
            assert e == 1, (t, p, e)                    # squarefree away 3
            prod *= eps_p
        pred = (-1)**KER[t]
        if bad3:
            eps3_inferred[t] = pred * prod   # eps_3 needed for parity match
            print(f"t={t} W_without_eps3={prod} ker={KER[t]} "
                  f"eps3_needed={eps3_inferred[t]}")
        else:
            ok = int(prod == pred)
            match.append(ok)
            print(f"t={t} W={prod} ker={KER[t]} parity_match={ok}")
    assert all(match) and len(match) == 6

    # t=13..19: Jacobi part exact; omega parity = factoring barrier.
    # Capped trial division + Pollard rho on t=17,18,19 cofactors.
    rng = random.Random(5)
    for t in range(13, 20):
        odd = disc_odd(t)
        o, e3 = odd, 0
        while o % 3 == 0:
            o //= 3; e3 += 1
        C = 3*t*(2*t-1)*(8*t-3)
        assert math.gcd(o, C) == 1
        jac = int(sp.jacobi_symbol(C, o))
        base = (-1)**(t-1) * jac
        # W = base * (-1)^omega(o) * (eps_3 if 3|t else 1); ker parity:
        need = (-1)**KER[t] * base
        print(f"t={t} digits_A'={len(str(o))} e3={e3} jacobi={jac} "
              f"W=({base})*(-1)^omega" + ("*eps3" if t % 3 == 0 else "") +
              f" ker={KER[t]} required_(-1)^omega"
              + ("*eps3" if t % 3 == 0 else "") + f"={need}")
        if t >= 17:
            n, found = o, []
            for p in sp.primerange(2, 10**6):
                while n % p == 0:
                    found.append(int(p)); n //= p
            # capped Pollard rho
            steps = 0
            while n > 1 and steps < 200000 and not sp.isprime(n):
                x = rng.randrange(n); c = rng.randrange(1, n); x0 = x; d = 1
                while d == 1 and steps < 200000:
                    x = (x*x + c) % n
                    x0 = (x0*x0 + c) % n; x0 = (x0*x0 + c) % n
                    d = math.gcd(abs(x - x0), n); steps += 1
                if d in (1, n):
                    break
                found.append(d); n //= d
            print(f"  factor_attempt small_factors={found} "
                  f"cofactor_digits={len(str(n))} cofactor_isprime="
                  f"{bool(sp.isprime(n)) if n > 1 else '-'} rho_steps={steps}")

    print("RESULT crack5 root_number_parity validated_t4_5_7_8_10_11=1 "
          f"eps3_inferred={eps3_inferred} jacobi_t17_t18_c19=-1,-1,-1 "
          "omega_parity_blocked_by_factoring=1 "
          "parity_alone_closes=0 slacks_t17_t18_c19=7,4,9 "
          "delta_paid=0 closes=0 grh=1")
    print("EXIT:0")

if __name__ == "__main__":
    main()
