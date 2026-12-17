#!/usr/bin/env python3
"""Exact certificate dump for composite bases a in [6,39] in O_a = Z[omega_a].

Zero Lean checks.  All arithmetic is exact integer arithmetic.
Conventions (matching quad_ideal_bridge.lean):
  omega^2 = r*omega - s,  (r,s) = (1, a(3a-2)/4) if a even,
                                    (0, (a-1)(3a+1)/4) if a odd.
  Element (x,y) = x + y*omega.  Norm x^2 + r*x*y + s*y^2.
  modIdeal N C = { (x,y) : N | x + C*y }, where C^2 - r*C + s = 0 (mod N).
  c0 = floor(a/2)+1 is a root mod a^2 (f(c0)=a^2), f'(c0)=a+1.
  For a split a = A*B, gcd(A,B)=1, A,B>1, the A-ideal is
  Amathfrak = modIdeal A c0 (norm A); t_A = ord_{Cl(O_a)}(Amathfrak^2).
  One representative per complement pair {A,B} (conjugation swaps them):
  A = min(p^e, a/p^e) over prime powers p^e || a, giving 21 splits.
"""
import json, math
from math import gcd
from fractions import Fraction
from pathlib import Path

def is_prime_power(n):
    for p in range(2, n + 1):
        if n % p == 0:
            m = n
            while m % p == 0: m //= p
            return m == 1
    return False

def prime_power_parts(a):
    res, n, p = [], a, 2
    while p * p <= n:
        if n % p == 0:
            e = 0
            while n % p == 0: n //= p; e += 1
            res.append(p ** e)
        p += 1 if p == 2 else 2
    if n > 1: res.append(n)
    return res

def rs(a):
    return (1, a * (3 * a - 2) // 4) if a % 2 == 0 else (0, (a - 1) * (3 * a + 1) // 4)

def Q(a, v):
    r, s = rs(a); x, y = v
    return x * x + r * x * y + s * y * y

def B2(a, u, v):  # twice the bilinear form of Q
    r, s = rs(a)
    return 2 * u[0] * v[0] + r * (u[0] * v[1] + v[0] * u[1]) + 2 * s * u[1] * v[1]

def mul(a, u, v):
    r, s = rs(a)
    return (u[0] * v[0] - s * u[1] * v[1], u[0] * v[1] + u[1] * v[0] + r * u[1] * v[1])

def conj(a, u):
    r, _ = rs(a)
    return (u[0] + r * u[1], -u[1])

def hensel(a, A, n):
    """C with A^n | f(C), C = c0 (mod A), by Newton iteration (f'(c0)=a+1 coprime to A)."""
    r, s = rs(a); mod = A ** n; C = a // 2 + 1
    for _ in range(200):
        f = C * C - r * C + s
        if f % mod == 0: break
        C = (C - f * pow(2 * C - r, -1, mod)) % mod
    assert (C * C - r * C + s) % mod == 0
    return C

def gauss_reduce(a, b1, b2):
    """Gauss-reduced basis of a 2D lattice under Q; first vector is shortest."""
    for _ in range(100000):
        if Q(a, b2) < Q(a, b1): b1, b2 = b2, b1
        mu = math.floor(Fraction(B2(a, b1, b2), 2 * Q(a, b1)) + Fraction(1, 2))
        if mu == 0: break
        b2 = (b2[0] - mu * b1[0], b2[1] - mu * b1[1])
    if Q(a, b2) < Q(a, b1): b1, b2 = b2, b1
    assert Q(a, b1) <= Q(a, b2) and abs(B2(a, b1, b2)) <= Q(a, b1) + 1
    return b1, b2

def egcd_list(vals):
    g, coeffs = 0, []
    for v in vals:
        a1, b1, x0, x1, y0, y1 = g, abs(v), 1, 0, 0, 1
        while b1:
            q = a1 // b1
            a1, b1 = b1, a1 - q * b1
            x0, x1 = x1, x0 - q * x1
            y0, y1 = y1, y0 - q * y1
        coeffs = [c * x0 for c in coeffs] + [y0 if v >= 0 else -y0]
        g = a1
    return g, coeffs

def hnf_basis(vecs):
    vecs = [v for v in vecs if v != (0, 0)]
    f, coeffs = egcd_list([v[1] for v in vecs])
    assert f > 0
    x = sum(c * v[0] for c, v in zip(coeffs, vecs))
    det = 0
    for i in range(len(vecs)):
        for j in range(i):
            det = gcd(det, abs(vecs[i][0] * vecs[j][1] - vecs[j][0] * vecs[i][1]))
    assert det % f == 0
    d = det // f
    return [(d, 0), (x % d, f)]

def ideal_product(a, I, J):
    return hnf_basis([mul(a, u, v) for u in I for v in J])

def mod_ideal(N, C):
    return [(N, 0), (-C, 1)]

def conj_ideal(a, I):
    return hnf_basis([conj(a, u) for u in I])

def shortest(a, I):
    return gauss_reduce(a, I[0], I[1])[0]

def canon(v):
    """Sign-canonicalise: y>0, or y=0 and x>0."""
    return v if (v[1] > 0 or (v[1] == 0 and v[0] > 0)) else (-v[0], -v[1])

def reduce_form(aa, b, c):
    while True:
        k = -((-(b - aa)) // (2 * aa))  # b-2ak in (-a, a]
        if k != 0:
            b, c = b - 2 * aa * k, aa * k * k - b * k + c
        if aa > c or (aa == c and b < 0):
            aa, b, c = c, -b, aa
            continue
        assert abs(b) <= aa <= c and not ((abs(b) == aa or aa == c) and b < 0)
        return aa, b, c

def prime_factors(n):
    out, d = [], 2
    while d * d <= n:
        if n % d == 0:
            out.append(d)
            while n % d == 0: n //= d
        d += 1 if d == 2 else 2
    if n > 1: out.append(n)
    return out

def order_and_generator(a, A):
    """t = ord(Amathfrak^2); psi0 generator of Amathfrak^{2t} (shortest vector)."""
    smaller = []
    for t in range(1, 61):
        N = A ** (2 * t); C = hensel(a, A, 2 * t)
        b1, _ = gauss_reduce(a, (N, 0), (-C, 1))
        if Q(a, b1) == N:
            psi0 = canon(b1)
            assert (psi0[0] + C * psi0[1]) % N == 0 and Q(a, psi0) == N
            return t, C, psi0, smaller
        assert Q(a, b1) > N  # non-principal: min norm exceeds ideal norm
        smaller.append({"t": t, "ideal_norm": N, "min_element_norm": Q(a, b1)})
    raise RuntimeError(f"order not found a={a} A={A}")

def kq_certificate(a, A, t, q):
    """Kq = Amathfrak^{2t/q}, reduced Jq, mu, nu with mu*Kq subset nu*Jq, norm balance."""
    r, s = rs(a)
    Nk = A ** (2 * (t // q)); Ck = hensel(a, A, 2 * (t // q))
    form = (Nk, -(2 * Ck - r), (Ck * Ck - r * Ck + s) // Nk)
    Nj, bj, cj = reduce_form(*form)
    assert bj * bj - 4 * Nj * cj == r * r - 4 * s
    Cj = (r - bj) // 2
    assert (r - bj) % 2 == 0 and (Cj * Cj - r * Cj + s) % Nj == 0
    assert 1 < Nj and 4 * Nj < (a - 1) * (3 * a + 1)
    K, J = mod_ideal(Nk, Ck), mod_ideal(Nj, Cj)
    gamma = shortest(a, ideal_product(a, J, conj_ideal(a, K)))
    assert Q(a, gamma) == Nj * Nk  # J * conj(K) principal, same class
    mu, nu_int = gamma, Nk
    g = gcd(gcd(mu[0], mu[1]), nu_int)
    mu, nu_int = (mu[0] // g, mu[1] // g), nu_int // g
    mu = canon(mu)
    # verify mu*K subset nu*J on the Z-basis of K, and norm balance
    taus = []
    for beta in K:
        prod = mul(a, mu, beta)
        assert prod[0] % nu_int == 0 and prod[1] % nu_int == 0
        tau = (prod[0] // nu_int, prod[1] // nu_int)
        assert (tau[0] + Cj * tau[1]) % Nj == 0
        taus.append(tau)
    assert Q(a, mu) * Nk == nu_int * nu_int * Nj
    return {"q": q, "required": (q == 2 if t % 2 == 0 else True),
            "Kq": {"N": Nk, "C": Ck}, "form_Kq": form, "reduced_form": (Nj, bj, cj),
            "Jq": {"N": Nj, "C": Cj}, "mu": mu, "nu": (nu_int, 0),
            "basis_taus": taus}

def rule_b_data(a, A, t, psi0):
    """Phi = psi0 * conj(chi0), chi0 generator of Bmathfrak^{2t};
       Psi shortest vector of D * Amathfrak^t * conj(Bmathfrak)^t,
       D = modIdeal (a-1) cD the d-part ideal (gamma1 in D).
       Verified: Psi^2 = -(a-1)*Phi, norms, gcd(Psi.y, Phi.y) > 1."""
    B = a // A; r, s = rs(a)
    gamma1 = (a // 2 - 1, 1) if a % 2 == 0 else ((a - 1) // 2, 1)
    roots = [c for c in range(a - 1)
             if (c * c - r * c + s) % (a - 1) == 0 and (gamma1[0] + c) % (a - 1) == 0]
    assert len(roots) == 1, (a, roots)
    cD = roots[0]
    CA, CB = hensel(a, A, t), hensel(a, B, t)
    P = ideal_product(a, ideal_product(a, mod_ideal(a - 1, cD), mod_ideal(A ** t, CA)),
                      mod_ideal(B ** t, r - CB))
    Psi = canon(shortest(a, P))
    assert Q(a, Psi) == (a - 1) * a ** t
    assert (Psi[0] + cD * Psi[1]) % (a - 1) == 0
    assert (Psi[0] + CA * Psi[1]) % (A ** t) == 0
    assert (Psi[0] + (r - CB) * Psi[1]) % (B ** t) == 0
    sq = mul(a, Psi, Psi)
    assert sq[0] % (a - 1) == 0 and sq[1] % (a - 1) == 0
    Phi = (-sq[0] // (a - 1), -sq[1] // (a - 1))
    assert mul(a, Psi, Psi) == (-(a - 1) * Phi[0], -(a - 1) * Phi[1])
    assert Q(a, Phi) == a ** (2 * t)
    # cross-check Phi = +/- psi0 * conj(chi0)
    NB = B ** (2 * t); CB2 = hensel(a, B, 2 * t)
    chi0 = canon(gauss_reduce(a, (NB, 0), (-CB2, 1))[0])
    assert Q(a, chi0) == NB and (chi0[0] + CB2 * chi0[1]) % NB == 0
    prod = mul(a, psi0, conj(a, chi0))
    assert prod == Phi or prod == (-Phi[0], -Phi[1]), (a, prod, Phi)
    g = gcd(Psi[1], Phi[1])
    assert g > 1
    return {"B": B, "cD": cD, "chi0": chi0, "Psi": Psi, "Phi": Phi,
            "gcd_Psi_y_Phi_y": g, "trace_Phi": 2 * Phi[0] + r * Phi[1]}

def main():
    composites = [a for a in range(6, 40)
                  if not is_prime_power(a) and any(a % d == 0 for d in range(2, a))]
    assert len(composites) == 19
    splits = []
    for a in composites:
        reps = sorted({min(p, a // p) for p in prime_power_parts(a)})
        for A in reps:
            B = a // A
            assert gcd(A, B) == 1 and A > 1 and B > 1
            t, C2t, psi0, smaller = order_and_generator(a, A)
            certs = [kq_certificate(a, A, t, q) for q in prime_factors(t)]
            entry = {"a": a, "A": A, "B": B, "r": rs(a)[0], "s": rs(a)[1],
                     "disc": rs(a)[0] ** 2 - 4 * rs(a)[1],
                     "t_A": t, "rule": "A" if t % 2 == 0 else "B",
                     "psi0": psi0, "psi0_norm": A ** (2 * t), "C_2t": C2t,
                     "minimality": smaller, "certificates": certs}
            if t % 2 == 1:
                entry["rule_b"] = rule_b_data(a, A, t, psi0)
            splits.append(entry)
            print(a, A, B, "t", t, entry["rule"], "psi0", psi0,
                  [(c["q"], c["Jq"]["N"]) for c in certs],
                  ("gcd_y " + str(entry["rule_b"]["gcd_Psi_y_Phi_y"])) if t % 2 else "",
                  flush=True)
    assert len(splits) == 21
    out = {"convention": "element (x,y)=x+y*omega; modIdeal N C = {N | x+C*y}; "
                         "A = representative of complement pair {A,B}",
           "splits": splits}
    here = Path(__file__).parent
    (here / "composite-certs-dump.json").write_text(json.dumps(out, indent=1) + "\n")

    lines = []
    lines.append("# Composite-base certificates in $\\mathcal O_a$ (exact Python dump)\n")
    lines.append("Generated by `composite_certs.py` (exact integer arithmetic, zero Lean "
                 "checks). Conventions match `quad_ideal_bridge.lean`: element "
                 "$(x,y)=x+y\\omega_a$, $\\omega_a^2=r_a\\omega_a-s_a$, "
                 "$\\mathrm{modIdeal}\\ N\\ C=\\{(x,y):N\\mid x+Cy\\}$ with "
                 "$C^2-r_aC+s_a\\equiv0\\pmod N$. For a split $a=AB$, $\\gcd(A,B)=1$, "
                 "$\\mathfrak A=\\mathrm{modIdeal}\\ A\\ c_0$, $c_0=\\lfloor a/2\\rfloor+1$ "
                 "(root mod $a^2$, derivative $a+1$), "
                 "$t_A=\\mathrm{ord}_{\\mathrm{Cl}(\\mathcal O_a)}(\\mathfrak A^2)$, "
                 "$\\psi_0$ a generator of $\\mathfrak A^{2t_A}$ "
                 "($N(\\psi_0)=A^{2t_A}$, $\\psi_0\\in\\mathrm{modIdeal}\\ A^{2t_A}\\ C_{2t_A}$). "
                 "One representative per complement pair $\\{A,B\\}$ (conjugation swaps the "
                 "two orientations and $t_A=t_B$): $A=\\min(p^e,a/p^e)$. "
                 "19 composite non-prime-power bases in $[6,39]$, 21 splits "
                 "($a=30$ contributes $A\\in\\{2,3,5\\}$). Minimality of $t_A$ is "
                 "certified in the JSON: for every $t'<t_A$ the shortest element of "
                 "$\\mathfrak A^{2t'}$ has norm $>A^{2t'}$.\n")
    lines.append("For each prime $q\\mid t_A$: "
                 "$\\mathfrak K_q=\\mathfrak A^{2t_A/q}=\\mathrm{modIdeal}\\ N_K\\ C_K$, "
                 "$\\mathfrak J_q=\\mathrm{modIdeal}\\ N_J\\ C_J$ the Gauss-reduced ideal in "
                 "its class ($1<N_J<(a-1)(3a+1)/4$, primitive), and $\\mu,\\nu$ with "
                 "$\\mu\\mathfrak K_q\\subseteq\\nu\\mathfrak J_q$ (verified on a "
                 "$\\mathbb Z$-basis of $\\mathfrak K_q$; basis images $\\tau$ in JSON) and "
                 "$N(\\mu)N_K=N(\\nu)N_J$. Rule A ($t_A$ even) needs only $q=2$; "
                 "Rule B ($t_A$ odd) needs every $q\\mid t_A$ (marked required).\n")
    lines.append("Rule B splits also give $\\Psi,\\Phi$ with "
                 "$\\Psi^2=-(a-1)\\Phi$, $N(\\Psi)=(a-1)a^{t_A}$, $N(\\Phi)=a^{2t_A}$, "
                 "$\\Phi=\\pm\\psi_0\\overline{\\chi_0}$ ($\\chi_0$ generator of "
                 "$\\mathfrak B^{2t_A}$), and $g=\\gcd(\\Psi_y,\\Phi_y)>1$ in every case "
                 "so the $y$-coordinate kill applies with no "
                 "Mat2 stride witness needed.\n")
    lines.append("| $a$ | $A$ | $B$ | $t_A$ | rule | $\\psi_0$ | $q\\to N(\\mathfrak J_q)$ | $g$ |")
    lines.append("|---|---|---|---|---|---|---|---|")
    for e in splits:
        qs = ", ".join(f"{c['q']}\\to{c['Jq']['N']}" for c in e["certificates"])
        g = str(e["rule_b"]["gcd_Psi_y_Phi_y"]) if "rule_b" in e else "—"
        lines.append(f"| {e['a']} | {e['A']} | {e['B']} | {e['t_A']} | {e['rule']} | "
                     f"$({e['psi0'][0]},{e['psi0'][1]})$ | {qs} | {g} |")
    lines.append("")
    lines.append("## Per-split certificate data\n")
    for e in splits:
        lines.append(f"### $a={e['a']}$, $A={e['A']}$, $B={e['B']}$, "
                     f"$t_A={e['t_A']}$ (Rule {e['rule']}), "
                     f"$(r,s)=({e['r']},{e['s']})$, disc $={e['disc']}$\n")
        lines.append(f"- $\\psi_0=({e['psi0'][0]},{e['psi0'][1]})$, "
                     f"$N(\\psi_0)={e['psi0_norm']}=A^{{2t_A}}$, "
                     f"$C_{{2t_A}}={e['C_2t']}$.")
        for c in e["certificates"]:
            lines.append(f"- $q={c['q']}$"
                         f"{' (required)' if c['required'] else ''}: "
                         f"$\\mathfrak K_q=\\mathrm{{modIdeal}}\\ {c['Kq']['N']}\\ {c['Kq']['C']}$, "
                         f"reduced form ${c['reduced_form']}$, "
                         f"$\\mathfrak J_q=\\mathrm{{modIdeal}}\\ {c['Jq']['N']}\\ {c['Jq']['C']}$, "
                         f"$\\mu=({c['mu'][0]},{c['mu'][1]})$, "
                         f"$\\nu=({c['nu'][0]},{c['nu'][1]})$.")
        if "rule_b" in e:
            rb = e["rule_b"]
            lines.append(f"- Rule B: $c_D={rb['cD']}$, "
                         f"$\\chi_0=({rb['chi0'][0]},{rb['chi0'][1]})$, "
                         f"$\\Psi=({rb['Psi'][0]},{rb['Psi'][1]})$, "
                         f"$\\Phi=({rb['Phi'][0]},{rb['Phi'][1]})$, "
                         f"$\\mathrm{{Tr}}(\\Phi)={rb['trace_Phi']}$, "
                         f"$g=\\gcd(\\Psi_y,\\Phi_y)={rb['gcd_Psi_y_Phi_y']}>1$.")
        lines.append("")
    lines.append("All assertions in `composite_certs.py` passed: norms, membership "
                 "congruences, norm balance, basis inclusions, "
                 "$\\Psi^2=-(a-1)\\Phi$, and $t_A$ minimality. "
                 "Full machine-readable data (including $\\tau$ basis images and "
                 "minimality norms) in `composite-certs-dump.json`.")
    (here / "composite-certs-dump.md").write_text("\n".join(lines) + "\n")
    print("wrote", here / "composite-certs-dump.md", here / "composite-certs-dump.json")

if __name__ == "__main__":
    main()
