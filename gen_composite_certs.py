#!/usr/bin/env python3
"""
Exact O_a = Z[omega_a] certificate generator for all 19 composite bases in [6, 39]
(21 non-aligned splits) + Track B stitch (3 <= a <= 39, odd M >= 5).

Run:  python3 gen_composite_certs.py
Out:  composite_certs.lean  (and prints summary table to stdout)
"""
import math

# --- Exact O_a = Z[omega_a] arithmetic (matches quad_ideal_bridge.lean) ---

def r_of(a):
    return 1 if a % 2 == 0 else 0

def s_of(a):
    return (a * (3 * a - 2)) // 4 if a % 2 == 0 else ((a - 1) * (3 * a + 1)) // 4

def root0(a):
    return (a + 2) // 2 if a % 2 == 0 else (a + 1) // 2

def poly_a(a, c):
    return c * c - r_of(a) * c + s_of(a)

def poly_deriv_a(a, c):
    return 2 * c - r_of(a)

def qmul(r, s, x, y):
    return (x[0] * y[0] - s * x[1] * y[1],
            x[0] * y[1] + x[1] * y[0] + r * x[1] * y[1])

def qconj(r, x):
    return (x[0] + r * x[1], -x[1])

def qnorm(r, s, x):
    return x[0] * x[0] + r * x[0] * x[1] + s * x[1] * x[1]

def qpow(r, s, x, n):
    res = (1, 0)
    for _ in range(n):
        res = qmul(r, s, res, x)
    return res

def phi(c, x):
    return x[0] + c * x[1]

def gamma1(a):
    return ((a - 2) // 2, 1) if a % 2 == 0 else ((a - 1) // 2, 1)

def alpha_elt(a):
    r = r_of(a)
    return qconj(r, (root0(a), -1))

def factorize(n):
    out = []
    d = 2
    while d * d <= n:
        if n % d == 0:
            e = 0
            while n % d == 0:
                n //= d
                e += 1
            out.append((d, e))
        d += 1
    if n > 1:
        out.append((n, 1))
    return out

def hensel_lift(a, d, n):
    """Exact Hensel lift C in [0, d^n) with d^n | polyA(a, C) and d | C - root0(a)."""
    c = root0(a) % d
    mod = d
    for _ in range(1, n):
        val = poly_a(a, c)
        assert val % mod == 0
        q = val // mod
        deriv = poly_deriv_a(a, c)
        inv = pow(deriv, -1, d)
        c = (c - mod * ((q * inv) % d)) % (mod * d)
        mod *= d
    assert poly_a(a, c) % (d ** n) == 0
    assert (c - root0(a)) % d == 0
    return c

def gauss_reduce_mod_ideal(a, N, C):
    """
    Gauss-reduce modIdeal(a, N, C) with basis (N, 0) and (-C, 1).
    Returns:
      - ('principal', psi0) if reduced norm a0 == 1
      - ('nonprincipal', J_N, CJ, mu, tau2) if 1 < a0 < |disc|/4
    """
    r, s = r_of(a), s_of(a)
    val = poly_a(a, C)
    assert val % N == 0
    a0, b0, c0 = N, r - 2 * C, val // N
    disc = -(a - 1) * (3 * a + 1)
    assert b0 * b0 - 4 * a0 * c0 == disc

    # Columns of U in SL_2(Z): tau0 = col1, sigma0 = col2
    col1 = [1, 0]
    col2 = [0, 1]
    while True:
        if a0 > c0 or (a0 == c0 and b0 < 0):
            a0, b0, c0 = c0, -b0, a0
            col1, col2 = [-col2[0], -col2[1]], [col1[0], col1[1]]
        elif b0 <= -a0 or b0 > a0:
            q = (a0 - b0) // (2 * a0)
            c0 = a0 * q * q + b0 * q + c0
            b0 = b0 + 2 * a0 * q
            col2 = [col2[0] + q * col1[0], col2[1] + q * col1[1]]
        else:
            break

    assert col1[0] * col2[1] - col1[1] * col2[0] == 1
    tau0 = (col1[0] * N - col1[1] * C, col1[1])
    sigma0 = (col2[0] * N - col2[1] * C, col2[1])
    assert qnorm(r, s, tau0) == N * a0
    assert phi(C, tau0) % N == 0

    if a0 == 1:
        return ('principal', tau0)

    assert 1 < a0 and 4 * a0 < -disc
    mu = qconj(r, tau0)
    xi_num = qmul(r, s, mu, sigma0)
    assert xi_num[0] % N == 0 and xi_num[1] == N
    CJ = (-xi_num[0] // N) % a0
    tau2_num = qmul(r, s, mu, (-C, 1))
    assert tau2_num[0] % N == 0 and tau2_num[1] % N == 0
    tau2 = (tau2_num[0] // N, tau2_num[1] // N)

    # Self-verify all 6 Lean obligations of nonprincipal_modIdeal_of_reduced
    assert poly_a(a, CJ) % a0 == 0
    assert qnorm(r, s, mu) == N * a0
    assert phi(CJ, mu) % a0 == 0
    assert qmul(r, s, mu, (-C, 1)) == (N * tau2[0], N * tau2[1])
    assert phi(CJ, tau2) % a0 == 0
    return ('nonprincipal', a0, CJ, mu, tau2)

def analyze_split(a, A):
    """Find exact order t = ord(A^2) in Cl(O_a) and emit Rule A or Rule B cert."""
    r, s = r_of(a), s_of(a)
    t = 1
    while True:
        Ct = hensel_lift(a, A, 2 * t)
        res = gauss_reduce_mod_ideal(a, A ** (2 * t), Ct)
        if res[0] == 'principal':
            psi0 = res[1]
            break
        t += 1
        assert t <= 200, f"Order too large for a={a}, A={A}"

    assert qnorm(r, s, psi0) == A ** (2 * t)
    assert phi(Ct, psi0) % (A ** (2 * t)) == 0

    if t % 2 == 0:
        half = t // 2
        Cs = hensel_lift(a, A, 2 * half)
        red = gauss_reduce_mod_ideal(a, A ** (2 * half), Cs)
        assert red[0] == 'nonprincipal'
        _, JN, CJ, mu, tau2 = red
        return {
            'rule': 'A', 'a': a, 'A': A, 't': t, 's': half,
            'Ct': Ct, 'psi0': psi0, 'Cs': Cs,
            'JN': JN, 'CJ': CJ, 'mu': mu, 'tau2': tau2
        }
    else:
        t0 = (t - 1) // 2
        Psi_num = qmul(r, s, qmul(r, s, psi0, qconj(r, gamma1(a))),
                       qpow(r, s, alpha_elt(a), t0))
        At = A ** t
        assert Psi_num[0] % At == 0 and Psi_num[1] % At == 0
        Psi = (Psi_num[0] // At, Psi_num[1] // At)

        Phi_num = qmul(r, s, qmul(r, s, psi0, psi0),
                       qpow(r, s, alpha_elt(a), t))
        A2t = A ** (2 * t)
        assert Phi_num[0] % A2t == 0 and Phi_num[1] % A2t == 0
        Phi = (Phi_num[0] // A2t, Phi_num[1] // A2t)

        g = math.gcd(abs(Psi[1]), abs(Phi[1]))
        q_certs = []
        for q, eq in factorize(t):
            sq = t // q
            Csq = hensel_lift(a, A, 2 * sq)
            red = gauss_reduce_mod_ideal(a, A ** (2 * sq), Csq)
            assert red[0] == 'nonprincipal'
            _, JN, CJ, mu, tau2 = red
            q_certs.append({
                'q': q, 'eq': eq, 's': sq, 'Cs': Csq,
                'JN': JN, 'CJ': CJ, 'mu': mu, 'tau2': tau2
            })
        return {
            'rule': 'B', 'a': a, 'A': A, 't': t, 't0': t0,
            'Ct': Ct, 'psi0': psi0, 'Psi': Psi, 'Phi': Phi, 'g': g,
            'q_certs': q_certs
        }

def emit_dvd_poly(a, mod_expr, C):
    val = poly_a(a, C)
    # mod_expr is an int value; emit exact witness quotient
    return val

def lean_qe(pt):
    return f"⟨{pt[0]}, {pt[1]}⟩"

def emit_two_prime_theorem(a, p1, e1, p2, e2, cert):
    r, s = r_of(a), s_of(a)
    r0 = root0(a)
    A = p1 ** e1
    lines = []
    lines.append(f"theorem base_{a}_impossible {{b k : ℕ}} (hk : 2 ≤ k)")
    lines.append(f"    (hsol : (({a} : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * {a} + 1)")
    lines.append(f"        = 4 * ({a} : ℤ) ^ (2 * k + 1)) : False := by")
    lines.append(f"  have hr : rOf {a} = {r} := by decide")
    lines.append(f"  have hs : sOf {a} = {s} := by decide")
    lines.append(f"  have hroot : root0 {a} = {r0} := by decide")

    if cert['rule'] == 'A':
        half = cert['s']
        Ct, Cs, JN, CJ = cert['Ct'], cert['Cs'], cert['JN'], cert['CJ']
        psi0, mu, tau2 = cert['psi0'], cert['mu'], cert['tau2']
        A2t, A2s = A ** (2 * cert['t']), A ** (2 * half)
        lines.append(f"  refine two_prime_ruleA_impossible (a := {a}) (p1 := {p1}) (e1 := {e1})")
        lines.append(f"    (p2 := {p2}) (e2 := {e2}) (s := {half}) (JN := {JN})")
        lines.append(f"    (Ct := {Ct}) (Cs := {Cs}) (CJ := {CJ})")
        lines.append(f"    (ψ0 := {lean_qe(psi0)}) (μ := {lean_qe(mu)}) (τ2 := {lean_qe(tau2)})")
        lines.append(f"    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)")
        lines.append(f"    (by decide) (by norm_num) (by omega) (by omega) (by omega)")
        lines.append(f"    ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"    ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
        lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
        lines.append(f"    ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"    ⟨{poly_a(a, Cs) // A2s}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"    ⟨{(Cs - r0) // A}, by rw [hroot]; norm_num⟩")
        lines.append(f"    ⟨{poly_a(a, CJ) // JN}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
        lines.append(f"    ⟨{phi(CJ, mu) // JN}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
        lines.append(f"    ⟨{phi(CJ, tau2) // JN}, by dsimp [phi] <;> norm_num⟩ hsol")
    else:
        assert cert['g'] >= 2, f"Rule B split a={a}, A={A} has g=1; needs Mat2 stride!"
        t, t0 = cert['t'], cert['t0']
        Ct, psi0, Psi, Phi, g = cert['Ct'], cert['psi0'], cert['Psi'], cert['Phi'], cert['g']
        A2t = A ** (2 * t)
        qcs = cert['q_certs']
        assert len(qcs) in (1, 2), f"Unexpected >2 prime factors of t={t} at a={a}"
        g1 = gamma1(a)
        aE = alpha_elt(a)
        lines.append(f"  have hg1 : gamma1 {a} = {lean_qe(g1)} := by decide")
        lines.append(f"  have haE : alphaElt {a} = {lean_qe(aE)} := by decide")
        if len(qcs) == 1:
            qc = qcs[0]
            A2s = A ** (2 * qc['s'])
            lines.append(f"  refine two_prime_ruleB_prime_impossible (a := {a}) (p1 := {p1}) (e1 := {e1})")
            lines.append(f"    (p2 := {p2}) (e2 := {e2}) (t0 := {t0}) (q := {qc['q']}) (eq := {qc['eq']})")
            lines.append(f"    (s := {qc['s']}) (JN := {qc['JN']})")
            lines.append(f"    (Ct := {Ct}) (Cs := {qc['Cs']}) (CJ := {qc['CJ']}) (g := {g})")
            lines.append(f"    (ψ0 := {lean_qe(psi0)}) (Ψ := {lean_qe(Psi)}) (Φ := {lean_qe(Phi)})")
            lines.append(f"    (μ := {lean_qe(qc['mu'])}) (τ2 := {lean_qe(qc['tau2'])})")
            lines.append(f"    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)")
            lines.append(f"    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by norm_num)")
            lines.append(f"    (by omega) (by omega)")
            lines.append(f"    ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"    ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, qc['Cs']) // A2s}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    ⟨{(qc['Cs'] - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, qc['CJ']) // qc['JN']}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"    ⟨{phi(qc['CJ'], qc['mu']) // qc['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
            lines.append(f"    ⟨{phi(qc['CJ'], qc['tau2']) // qc['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])")
            lines.append(f"    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])")
            lines.append(f"    (by omega) ⟨{Psi[1] // g}, by norm_num⟩ ⟨{Phi[1] // g}, by norm_num⟩ hsol")
        else:
            q1, q2 = qcs[0], qcs[1]
            A2s1, A2s2 = A ** (2 * q1['s']), A ** (2 * q2['s'])
            lines.append(f"  refine two_prime_ruleB_two_primes_impossible (a := {a}) (p1 := {p1}) (e1 := {e1})")
            lines.append(f"    (p2 := {p2}) (e2 := {e2}) (t0 := {t0})")
            lines.append(f"    (q1 := {q1['q']}) (eq1 := {q1['eq']}) (s1 := {q1['s']}) (JN1 := {q1['JN']})")
            lines.append(f"    (q2 := {q2['q']}) (eq2 := {q2['eq']}) (s2 := {q2['s']}) (JN2 := {q2['JN']})")
            lines.append(f"    (Ct := {Ct}) (Cs1 := {q1['Cs']}) (CJ1 := {q1['CJ']})")
            lines.append(f"    (Cs2 := {q2['Cs']}) (CJ2 := {q2['CJ']}) (g := {g})")
            lines.append(f"    (ψ0 := {lean_qe(psi0)}) (Ψ := {lean_qe(Psi)}) (Φ := {lean_qe(Phi)})")
            lines.append(f"    (μ1 := {lean_qe(q1['mu'])}) (τ12 := {lean_qe(q1['tau2'])})")
            lines.append(f"    (μ2 := {lean_qe(q2['mu'])}) (τ22 := {lean_qe(q2['tau2'])})")
            lines.append(f"    (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)")
            lines.append(f"    (by decide) (by norm_num) (by norm_num) (by omega) (by norm_num) (by omega)")
            lines.append(f"    (by decide) (by norm_num) (by norm_num) (by norm_num)")
            lines.append(f"    (by omega) (by omega) (by omega) (by omega)")
            lines.append(f"    ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"    ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, q1['Cs']) // A2s1}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    ⟨{(q1['Cs'] - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, q1['CJ']) // q1['JN']}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"    ⟨{phi(q1['CJ'], q1['mu']) // q1['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
            lines.append(f"    ⟨{phi(q1['CJ'], q1['tau2']) // q1['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, q2['Cs']) // A2s2}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    ⟨{(q2['Cs'] - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"    ⟨{poly_a(a, q2['CJ']) // q2['JN']}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"    ⟨{phi(q2['CJ'], q2['mu']) // q2['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
            lines.append(f"    ⟨{phi(q2['CJ'], q2['tau2']) // q2['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])")
            lines.append(f"    (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])")
            lines.append(f"    (by omega) ⟨{Psi[1] // g}, by norm_num⟩ ⟨{Phi[1] // g}, by norm_num⟩ hsol")
    return "\n".join(lines)

def emit_split_kill_callback(a, A, B, cert, orient):
    """Emit a single pos/neg kill callback body for a = 30."""
    r0 = root0(a)
    lines = ["    intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm"]
    if cert['rule'] == 'A':
        half = cert['s']
        Ct, Cs, JN, CJ = cert['Ct'], cert['Cs'], cert['JN'], cert['CJ']
        psi0, mu, tau2 = cert['psi0'], cert['mu'], cert['tau2']
        A2t, A2s = A ** (2 * cert['t']), A ** (2 * half)
        fn = "ruleA_kill_pos" if orient == "pos" else "ruleA_kill_neg"
        lines.append(f"    have hnp : ¬ (modIdeal {a} ({A} ^ (2 * {half})) (pow_pos (by omega : 0 < {A}) _) {Cs}")
        lines.append(f"        (by exact_mod_cast (⟨{poly_a(a, Cs) // A2s}, by rw [polyA, hr, hs]; norm_num⟩ : ({A} : ℤ) ^ (2 * {half}) ∣ polyA {a} {Cs}))).IsPrincipal :=")
        lines.append(f"      nonprincipal_modIdeal_of_reduced (a := {a}) (KN := {A} ^ (2 * {half})) (JN := {JN}) (CK := {Cs}) (CJ := {CJ})")
        lines.append(f"        (μ := {lean_qe(mu)}) (τ2 := {lean_qe(tau2)}) (by omega) _ (by omega) (by omega)")
        lines.append(f"        (by exact_mod_cast (⟨{poly_a(a, Cs) // A2s}, by rw [polyA, hr, hs]; norm_num⟩ : ({A} : ℤ) ^ (2 * {half}) ∣ polyA {a} {Cs}))")
        lines.append(f"        ⟨{poly_a(a, CJ) // JN}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"        (by rw [hr, hs]; norm_num [QuadElt.norm])")
        lines.append(f"        ⟨{phi(CJ, mu) // JN}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
        lines.append(f"        ⟨{phi(CJ, tau2) // JN}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"    exact {fn} (a := {a}) (A := {A}) (B := {B}) (s := {half})")
        lines.append(f"      (by omega) (by norm_num) (by decide) (by omega) (by omega) hsol")
        lines.append(f"      hCA_p hCA_c hCB_p hCB_c hAm hBm (ψ0 := {lean_qe(psi0)}) (Ct := {Ct}) (Cs := {Cs})")
        lines.append(f"      ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"      ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
        lines.append(f"      (by rw [hr, hs]; norm_num [QuadElt.norm])")
        lines.append(f"      ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"      ⟨{poly_a(a, Cs) // A2s}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"      ⟨{(Cs - r0) // A}, by rw [hroot]; norm_num⟩ hnp")
    else:
        assert cert['g'] >= 2, f"a=30, A={A} Rule B has g=1; needs Mat2 stride!"
        t, t0 = cert['t'], cert['t0']
        Ct, psi0, Psi, Phi, g = cert['Ct'], cert['psi0'], cert['Psi'], cert['Phi'], cert['g']
        A2t = A ** (2 * t)
        rho_fn = "exists_rho_of_sol_pos" if orient == "pos" else "exists_rho_of_sol_neg"
        kill_fn = "ruleB_kill_pos" if orient == "pos" else "ruleB_kill_neg"
        lines.append(f"    obtain ⟨CA', ρ, hCA'_p, hCA'_c, hρ_n, hρ_m⟩ :=")
        lines.append(f"      {rho_fn} (a := {a}) (A := {A}) (B := {B}) (by omega) (by norm_num) (by decide) hsol")
        lines.append(f"        hCA_p hCA_c hCB_p hCB_c hAm hBm")
        qcs = cert['q_certs']
        for idx, qc in enumerate(qcs):
            A2s = A ** (2 * qc['s'])
            lines.append(f"    have hnp{idx} : ¬ (modIdeal {a} ({A} ^ (2 * {qc['s']})) (pow_pos (by omega : 0 < {A}) _) {qc['Cs']}")
            lines.append(f"        (by exact_mod_cast (⟨{poly_a(a, qc['Cs']) // A2s}, by rw [polyA, hr, hs]; norm_num⟩ : ({A} : ℤ) ^ (2 * {qc['s']}) ∣ polyA {a} {qc['Cs']}))).IsPrincipal :=")
            lines.append(f"      nonprincipal_modIdeal_of_reduced (a := {a}) (KN := {A} ^ (2 * {qc['s']})) (JN := {qc['JN']}) (CK := {qc['Cs']}) (CJ := {qc['CJ']})")
            lines.append(f"        (μ := {lean_qe(qc['mu'])}) (τ2 := {lean_qe(qc['tau2'])}) (by omega) _ (by omega) (by omega)")
            lines.append(f"        (by exact_mod_cast (⟨{poly_a(a, qc['Cs']) // A2s}, by rw [polyA, hr, hs]; norm_num⟩ : ({A} : ℤ) ^ (2 * {qc['s']}) ∣ polyA {a} {qc['Cs']}))")
            lines.append(f"        ⟨{poly_a(a, qc['CJ']) // qc['JN']}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"        (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"        ⟨{phi(qc['CJ'], qc['mu']) // qc['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"        (by rw [hr, hs]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])")
            lines.append(f"        ⟨{phi(qc['CJ'], qc['tau2']) // qc['JN']}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"    have hq{idx} : {qc['q']} ^ {qc['eq']} ∣ 2 * k + 1 :=")
            lines.append(f"      order_prime_pow_dvd (a := {a}) (A := {A}) (t := {t}) (q := {qc['q']}) (e := {qc['eq']}) (s := {qc['s']})")
            lines.append(f"        (by decide) (by omega) (by omega) (by omega) (by norm_num) (by norm_num) (by decide)")
            lines.append(f"        hCA'_p hCA'_c hρ_n hρ_m (ψ0 := {lean_qe(psi0)}) (Ct := {Ct}) (Cs := {qc['Cs']})")
            lines.append(f"        ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"        ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
            lines.append(f"        (by rw [hr, hs]; norm_num [QuadElt.norm])")
            lines.append(f"        ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
            lines.append(f"        ⟨{poly_a(a, qc['Cs']) // A2s}, by rw [polyA, hr, hs]; norm_num⟩")
            lines.append(f"        ⟨{(qc['Cs'] - r0) // A}, by rw [hroot]; norm_num⟩ hnp{idx}")
        if len(qcs) == 1:
            lines.append(f"    have ht_dvd : 2 * {t0} + 1 ∣ 2 * k + 1 := by simpa using hq0")
        else:
            lines.append(f"    have ht_dvd : 2 * {t0} + 1 ∣ 2 * k + 1 := by")
            lines.append(f"      have h := (by decide : Nat.Coprime ({qcs[0]['q']} ^ {qcs[0]['eq']}) ({qcs[1]['q']} ^ {qcs[1]['eq']})).mul_dvd_of_dvd_of_dvd hq0 hq1")
            lines.append(f"      simpa using h")
        lines.append(f"    exact {kill_fn} (a := {a}) (A := {A}) (B := {B}) (t0 := {t0})")
        lines.append(f"      (by omega) (by norm_num) (by decide) ht_dvd hsol")
        lines.append(f"      hCA_p hCA_c hCB_p hCB_c hAm hBm")
        lines.append(f"      (ψ0 := {lean_qe(psi0)}) (Ψ := {lean_qe(Psi)}) (Φ := {lean_qe(Phi)}) (Ct := {Ct}) (g := {g})")
        lines.append(f"      ⟨{poly_a(a, Ct) // A2t}, by rw [polyA, hr, hs]; norm_num⟩")
        lines.append(f"      ⟨{(Ct - r0) // A}, by rw [hroot]; norm_num⟩")
        lines.append(f"      (by rw [hr, hs]; norm_num [QuadElt.norm])")
        lines.append(f"      ⟨{phi(Ct, psi0) // A2t}, by dsimp [phi] <;> norm_num⟩")
        lines.append(f"      (by rw [hr, hs, hg1, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.conj, QuadElt.smul])")
        lines.append(f"      (by rw [hr, hs, haE]; apply QuadElt.ext <;> norm_num [powElt, QuadElt.mul, QuadElt.smul])")
        lines.append(f"      (by omega) ⟨{Psi[1] // g}, by norm_num⟩ ⟨{Phi[1] // g}, by norm_num⟩")
    return "\n".join(lines)

def main():
    header = """import Mathlib
import quad_ideal_bridge
import hensel_split
import qadic_aligned
import composite_helpers

/-!
# Auto-generated Track B certificates for all 19 composite bases in [6, 39]
# + complete Track B closure (`3 ≤ a ≤ 39`, odd `M = 2k + 1 ≥ 5`).
-/

namespace GoormaghtighTrackB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighQAdic
open GoormaghtighCompositeHelpers
"""
    blocks = [header]
    prime_powers = []
    composites = []

    print(f"{'a':>3} | {'split (A, B)':>12} | {'Rule':>4} | {'t_A':>3} | {'JN / q_certs':>18} | {'g (Rule B)':>10}")
    print("-" * 66)

    for a in range(3, 40):
        facs = factorize(a)
        if len(facs) == 1:
            prime_powers.append((a, facs[0][0], facs[0][1]))
        elif len(facs) == 2:
            composites.append(a)
            # Pick smaller prime power as A to minimize A^(2t)
            (p1, e1), (p2, e2) = sorted(facs, key=lambda pe: pe[0] ** pe[1])
            A, B = p1 ** e1, p2 ** e2
            cert = analyze_split(a, A)
            if cert['rule'] == 'A':
                print(f"{a:>3} | {f'({A},{B})':>12} | {'A':>4} | {cert['t']:>3} | {f'JN={cert["JN"]}':>18} | {'-':>10}")
            else:
                qinfo = ",".join(f"q={qc['q']}^{qc['eq']}(J={qc['JN']})" for qc in cert['q_certs'])
                flag = "  <-- NEEDS MAT2!" if cert['g'] < 2 else ""
                print(f"{a:>3} | {f'({A},{B})':>12} | {'B':>4} | {cert['t']:>3} | {qinfo:>18} | {cert['g']:>10}{flag}")
            blocks.append(emit_two_prime_theorem(a, p1, e1, p2, e2, cert))
        else:
            assert a == 30 and facs == [(2, 1), (3, 1), (5, 1)]
            composites.append(a)
            certs30 = [(2, 15, analyze_split(30, 2)),
                       (3, 10, analyze_split(30, 3)),
                       (5,  6, analyze_split(30, 5))]
            for A, B, cert in certs30:
                if cert['rule'] == 'A':
                    print(f"{a:>3} | {f'({A},{B})':>12} | {'A':>4} | {cert['t']:>3} | {f'JN={cert["JN"]}':>18} | {'-':>10}")
                else:
                    qinfo = ",".join(f"q={qc['q']}^{qc['eq']}(J={qc['JN']})" for qc in cert['q_certs'])
                    flag = "  <-- NEEDS MAT2!" if cert['g'] < 2 else ""
                    print(f"{a:>3} | {f'({A},{B})':>12} | {'B':>4} | {cert['t']:>3} | {qinfo:>18} | {cert['g']:>10}{flag}")
            lines = [
                "theorem base_30_impossible {b k : ℕ} (hk : 2 ≤ k)",
                "    (hsol : ((30 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 30 + 1)",
                "        = 4 * (30 : ℤ) ^ (2 * k + 1)) : False := by",
                f"  have hr : rOf 30 = {r_of(30)} := by decide",
                f"  have hs : sOf 30 = {s_of(30)} := by decide",
                f"  have hroot : root0 30 = {root0(30)} := by decide",
                f"  have hg1 : gamma1 30 = {lean_qe(gamma1(30))} := by decide",
                f"  have haE : alphaElt 30 = {lean_qe(alpha_elt(30))} := by decide",
                "  refine three_prime_aligned_of_kill (a := 30) (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1)",
                "    (p3 := 5) (e3 := 1) (by omega) hk (by norm_num) (by omega) (by norm_num) (by omega)",
                "    (by norm_num) (by omega) (by decide) (by decide) (by decide) (by norm_num) hsol",
                "    ?_ ?_ ?_ ?_ ?_ ?_"
            ]
            for A, B, cert in certs30:
                lines.append("  ·\n" + emit_split_kill_callback(30, A, B, cert, "pos"))
                lines.append("  ·\n" + emit_split_kill_callback(30, A, B, cert, "neg"))
            blocks.append("\n".join(lines))

    # Track B master stitch: 3 <= a <= 39, k >= 2
    stitch = [
        "/-- Complete unconditional Track B closure: no H1 solution for `3 ≤ a ≤ 39`, odd `M ≥ 5`. -/",
        "theorem trackB_closed {a b k : ℕ} (ha3 : 3 ≤ a) (ha39 : a ≤ 39) (hk : 2 ≤ k)",
        "    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)",
        "        = 4 * (a : ℤ) ^ (2 * k + 1)) : False := by",
        "  interval_cases a"
    ]
    pp_map = {a: (p, e) for a, p, e in prime_powers}
    for a in range(3, 40):
        if a in pp_map:
            p, e = pp_map[a]
            stitch.append(
                f"  · exact prime_power_impossible (a := {a}) (p := {p}) (e := {e}) "
                f"(by omega) hk (by norm_num) (by omega) (by norm_num) hsol"
            )
        else:
            stitch.append(f"  · exact base_{a}_impossible hk hsol")
    stitch.append("")
    stitch.append("#print axioms trackB_closed")
    stitch.append("")
    stitch.append("end GoormaghtighTrackB")
    blocks.append("\n".join(stitch))

    with open("composite_certs.lean", "w") as f:
        f.write("\n\n".join(blocks) + "\n")
    print("\nWrote composite_certs.lean cleanly.")

if __name__ == "__main__":
    main()
