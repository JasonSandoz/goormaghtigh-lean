#!/usr/bin/env python3
"""Generate h2_trackB_closed.lean closing ALL Track B bases 2 <= y <= 60 on H2."""
import math

def r_of(a): return 1 if a % 2 == 0 else 0
def s_of(a): return (a * (3 * a - 2)) // 4
def root0(a): return (a + 2) // 2
def poly_a(a, c): return c * c - r_of(a) * c + s_of(a)
def poly_deriv_a(a, c): return 2 * c - r_of(a)
def qmul(r, s, x, y): return (x[0]*y[0] - s*x[1]*y[1], x[0]*y[1] + x[1]*y[0] + r*x[1]*y[1])
def qconj(r, x): return (x[0] + r*x[1], -x[1])
def qnorm(r, s, x): return x[0]*x[0] + r*x[0]*x[1] + s*x[1]*x[1]
def qpow(r, s, x, n):
    res, base = (1, 0), x
    while n > 0:
         if n & 1: res = qmul(r, s, res, base)
         base = qmul(r, s, base, base)
         n >>= 1
    return res
def phi(c, x): return x[0] + c * x[1]
def alpha_elt(a): return qconj(r_of(a), (root0(a), -1))

def hensel_lift(a, d, n):
    c, mod = root0(a) % d, d
    for _ in range(1, n):
         q = poly_a(a, c) // mod
         inv = pow(poly_deriv_a(a, c), -1, d)
         c = (c - mod * ((q * inv) % d)) % (mod * d)
         mod *= d
    return c

def gauss_reduce_full(a, N, C):
    r, s = r_of(a), s_of(a)
    val = poly_a(a, C)
    assert val % N == 0
    a0, b0, c0 = N, r - 2 * C, val // N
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
         return a0, None, tau0
    mu = qconj(r, tau0)
    xi_num = qmul(r, s, mu, sigma0)
    assert xi_num[0] % N == 0 and xi_num[1] == N
    CJ = (-xi_num[0] // N) % a0
    tau2_num = qmul(r, s, mu, (-C, 1))
    assert tau2_num[0] % N == 0 and tau2_num[1] % N == 0
    tau2 = (tau2_num[0] // N, tau2_num[1] // N)
    assert poly_a(a, CJ) % a0 == 0
    assert qnorm(r, s, mu) == N * a0
    assert phi(CJ, mu) % a0 == 0
    assert qmul(r, s, mu, (-C, 1)) == (N * tau2[0], N * tau2[1])
    assert phi(CJ, tau2) % a0 == 0
    return a0, (a0, CJ, mu, tau2), tau0

def find_order_and_gen(a, A):
    for k in range(1, 200):
         Ck = hensel_lift(a, A, k)
         a0, _, tau0 = gauss_reduce_full(a, A**k, Ck)
         if a0 == 1:
             return k, Ck, tau0
    raise RuntimeError(f"Order not found for y={a}, A={A}")

def emit_ruleA_split_lemma(y, A, B, tag):
    d, Cd, psi0 = find_order_and_gen(y, A)
    assert d % 8 != 0
    Ad = A ** d
    q_poly = poly_a(y, Cd) // Ad
    q_congr = (Cd - root0(y)) // A
    q_mem = phi(Cd, psi0) // Ad
    assert q_poly * Ad == poly_a(y, Cd)
    assert q_congr * A == Cd - root0(y)
    assert q_mem * Ad == phi(Cd, psi0)
    assert qnorm(r_of(y), s_of(y), psi0) == Ad
    lines = []
    for orient in ("pos", "neg"):
         fn = f"h2_split_{tag}_{orient}"
         hA_ty = f"({A} : ℤ) ^ (2 * t) ∣ phi CA (gammaElt {y} x)" if orient == "pos" else f"({A} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CA) (gammaElt {y} x)"
         hB_ty = f"({B} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CB) (gammaElt {y} x)" if orient == "pos" else f"({B} : ℤ) ^ (2 * t) ∣ phi CB (gammaElt {y} x)"
         call = "h2_ruleA_kill_pos" if orient == "pos" else "h2_ruleA_kill_neg"
         lines.append(f"""private theorem {fn} {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : {hA_ty}) (hB : {hB_ty}) : False :=
  {call} (y := {y}) (A := {A}) (B := {B}) (d := {d})
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩) (Cd := {Cd})
    hCAp hCAc hCBp hCBc hA hB
    ⟨{q_poly}, by norm_num [polyA, rOf, sOf]⟩
    ⟨{q_congr}, by norm_num [root0, alphaBar]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨{q_mem}, by norm_num [phi]⟩ """)
    return "\n".join(lines)

def emit_ruleB_gcd_split_lemma(y, A, B, tag):
    d, C8m, psi0 = find_order_and_gen(y, A)
    assert d % 8 == 0
    m = d // 8
    C_R = y // 2
    C_4m = hensel_lift(y, A, 4 * m)
    M1, M2 = y - 1, A ** (4 * m)
    inv = pow(M1, -1, M2)
    C_comb = (C_R + M1 * (((C_4m - C_R) * inv) % M2)) % (M1 * M2)
    a0, _, eta0 = gauss_reduce_full(y, M1 * M2, C_comb)
    assert a0 == 1
    r, s = r_of(y), s_of(y)
    ae = alpha_elt(y)
    Psi_num = qmul(r, s, eta0, qpow(r, s, ae, m))
    Psi = (Psi_num[0] // (A**(2*m)), Psi_num[1] // (A**(2*m)))
    Phi_num = qmul(r, s, psi0, qpow(r, s, ae, 2*m))
    Phi = (Phi_num[0] // (A**(4*m)), Phi_num[1] // (A**(4*m)))
    g = math.gcd(abs(Psi[1]), abs(Phi[1]))
    assert g >= 2
    # Strict divisors of m
    strict_divs = [div for div in range(1, m) if m % div == 0]
    np_lemmas = []
    for div in strict_divs:
         exp = 8 * div
         Ce = hensel_lift(y, A, exp)
         a0_np, np_data, _ = gauss_reduce_full(y, A**exp, Ce)
         assert a0_np >= 2
         JN, CJ, mu, tau2 = np_data
         q_poly_e = poly_a(y, Ce) // (A**exp)
         q_congr_e = (Ce - root0(y)) // A
         q_CJ = poly_a(y, CJ) // JN
         q_mu_mem = phi(CJ, mu) // JN
         q_tau2_mem = phi(CJ, tau2) // JN
         np_lemmas.append((exp, Ce, JN, CJ, mu, tau2, q_poly_e, q_congr_e, q_CJ, q_mu_mem, q_tau2_mem))

    lines = []
    # Emit non-principality helper for each strict divisor
    for exp, Ce, JN, CJ, mu, tau2, qpe, qce, q_CJ, q_mu_mem, q_tau2_mem in np_lemmas:
         lines.append(f"""private theorem h2_np_{tag}_{exp} :
    ¬ (modIdeal {y} ({A} ^ {exp}) (pow_pos (by omega : 0 < {A}) {exp}) {Ce}
      (by exact_mod_cast (⟨{qpe}, by norm_num [polyA, rOf, sOf]⟩ : ({A} : ℤ) ^ {exp} ∣ polyA {y} {Ce}))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := {y}) (KN := {A} ^ {exp}) (JN := {JN}) (CJ := {CJ})
    (by omega) (pow_pos (by omega : 0 < {A}) {exp}) (by omega) (by norm_num)
    (by exact_mod_cast (⟨{qpe}, by norm_num [polyA, rOf, sOf]⟩ : ({A} : ℤ) ^ {exp} ∣ polyA {y} {Ce}))
    ⟨{q_CJ}, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨{mu[0]}, {mu[1]}⟩) (τ2 := ⟨{tau2[0]}, {tau2[1]}⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨{q_mu_mem}, by norm_num [phi]⟩
    (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨{q_tau2_mem}, by norm_num [phi]⟩ """)

    q_C4m_poly = poly_a(y, C_4m) // (A ** (4 * m))
    q_C4m_congr = (C_4m - root0(y)) // A
    q_eta0_R = phi(C_R, eta0) // M1
    q_eta0_A = phi(C_4m, eta0) // M2
    q_C8m_poly = poly_a(y, C8m) // (A ** (8 * m))
    q_C8m_congr = (C8m - root0(y)) // A
    q_psi0_A = phi(C8m, psi0) // (A ** (8 * m))

    mod_2m = 2 * m
    strict_conds = " ∨ ".join(f"Nat.gcd (8 * t) {d} = {exp}" for exp, *_ in np_lemmas)
    lines.append(f"""private theorem h2_split_{tag}_core {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    {{γ : QuadElt}} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf {y}) (sOf {y}) γ = (({y} : ℤ) - 1) * ({y} : ℤ) ^ (2 * t))
    (hR : (({y} : ℤ) - 1) ∣ phi (({y} / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CB) γ) : False := by
  by_cases hbez : Nat.gcd (8 * t) {d} ∣ 4 * t
  · exact h2_bezout_kill_core (y := {y}) (A := {A}) (B := {B}) (d := {d})
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hbez hsol
       (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩) (Cd := {C8m})
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨{q_C8m_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8m_congr}, by norm_num [root0, alphaBar]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
  · by_cases hodd : t % {mod_2m} = {m}
    · set ℓ := t / {mod_2m}
      have ht_eq : t = {m} * (2 * ℓ + 1) := by omega
      obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := {y}) (A := {A}) (B := {B}) (m := {m}) (ℓ := ℓ)
        (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
        (η0 := ⟨{eta0[0]}, {eta0[1]}⟩) (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩)
        (Ψ := ⟨{Psi[0]}, {Psi[1]}⟩) (Φ := ⟨{Phi[0]}, {Phi[1]}⟩)
        (C4m := {C_4m}) (C8m := {C8m})
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨{q_C4m_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C4m_congr}, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_eta0_R}, by norm_num [phi]⟩ ⟨{q_eta0_A}, by norm_num [phi]⟩
        ⟨{q_C8m_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8m_congr}, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
        (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide, show alphaElt {y} = ⟨{ae[0]}, {ae[1]}⟩ by decide]; decide +kernel)
        (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide, show alphaElt {y} = ⟨{ae[0]}, {ae[1]}⟩ by decide]; decide +kernel)
      exact ruleB_gcd_kill (a := {y}) (ℓ := ℓ) (by omega) (g := {g}) (by omega)
        ⟨{Psi[1] // g}, by norm_num⟩ ⟨{Phi[1] // g}, by norm_num⟩ hγy hζN hγ_eq
    · have hcase : {strict_conds} := by
        have hrem : Nat.gcd (8 * t) {d} = Nat.gcd (8 * (t % {mod_2m})) {d} := by
          have hdiv : t = {mod_2m} * (t / {mod_2m}) + t % {mod_2m} := (Nat.div_add_mod t {mod_2m}).symm
          conv_lhs => rw [hdiv, show 8 * ({mod_2m} * (t / {mod_2m}) + t % {mod_2m})
            = 8 * (t % {mod_2m}) + (2 * (t / {mod_2m})) * {d} by omega]
          exact Nat.gcd_add_mul_right_left _ _ _
        have hbez' : ¬ (Nat.gcd (8 * (t % {mod_2m})) {d} ∣ 4 * (t % {mod_2m})) := by
          intro h; apply hbez
          have hdiv : t = {mod_2m} * (t / {mod_2m}) + t % {mod_2m} := (Nat.div_add_mod t {mod_2m}).symm
          rw [hrem]
          conv_rhs => rw [hdiv, show 4 * ({mod_2m} * (t / {mod_2m}) + t % {mod_2m})
            = {d} * (t / {mod_2m}) + 4 * (t % {mod_2m}) by omega]
          exact dvd_add (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) _) h
        rw [hrem]
        set rem := t % {mod_2m}
        have hrem_lt : rem < {mod_2m} := Nat.mod_lt t (by omega)
        interval_cases rem <;> simp_all""")
    if len(np_lemmas) == 1:
         exp, Ce, _, _, _, _, qpe, qce, _, _, _ = np_lemmas[0]
         lines.append(f"""      exact h2_gcd_nonprincipal_kill_core (y := {y}) (A := {A}) (B := {B}) (d := {d}) (g := {exp})
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩) (Cd := {C8m}) (Cg := {Ce})
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨{q_C8m_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8m_congr}, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
        ⟨{qpe}, by norm_num [polyA, rOf, sOf]⟩ ⟨{qce}, by norm_num [root0, alphaBar]⟩ h2_np_{tag}_{exp}""")
    else:
         lines.append(f"      rcases hcase with {' | '.join(f'h{i}' for i in range(len(np_lemmas)))}")
         for i, (exp, Ce, _, _, _, _, qpe, qce, _, _, _) in enumerate(np_lemmas):
             lines.append(f"""      · exact h2_gcd_nonprincipal_kill_core (y := {y}) (A := {A}) (B := {B}) (d := {d}) (g := {exp})
          (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h{i}
          (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩) (Cd := {C8m}) (Cg := {Ce})
          hN hR hCAp hCAc hCBp hCBc hA hB
          ⟨{q_C8m_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8m_congr}, by norm_num [root0, alphaBar]⟩
          (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
          ⟨{qpe}, by norm_num [polyA, rOf, sOf]⟩ ⟨{qce}, by norm_num [root0, alphaBar]⟩ h2_np_{tag}_{exp}""")

    # Pos and Neg wrappers
    lines.append(f"""
private theorem h2_split_{tag}_pos {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi CA (gammaElt {y} x))
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CB) (gammaElt {y} x)) : False :=
  h2_split_{tag}_core ht hsol (Or.inl (gammaElt_y {y} x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt {y} x; have hy1 := gammaElt_y {y} x
       rw [show rOf {y} = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_{tag}_neg {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CA) (gammaElt {y} x))
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi CB (gammaElt {y} x)) : False :=
  h2_split_{tag}_core ht hsol (γ := QuadElt.conj (rOf {y}) (gammaElt {y} x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt {y} x; have hy1 := gammaElt_y {y} x
       rw [show rOf {y} = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf {y} - conjRoot {y} CB = CB by dsimp [conjRoot]; ring]; exact hB) """)
    return "\n".join(lines)

def emit_ruleB_pronic_split_lemma(y, A, B, p, rad, tag):
    d, C8, psi0 = find_order_and_gen(y, A)
    assert d == 8
    C_R = y // 2
    C_4 = hensel_lift(y, A, 4)
    M1, M2 = y - 1, A ** 4
    inv = pow(M1, -1, M2)
    C_comb = (C_R + M1 * (((C_4 - C_R) * inv) % M2)) % (M1 * M2)
    a0, _, eta0 = gauss_reduce_full(y, M1 * M2, C_comb)
    assert a0 == 1
    r, s = r_of(y), s_of(y)
    ae = alpha_elt(y)
    Psi_num = qmul(r, s, eta0, ae)
    Psi = (Psi_num[0] // (A**2), Psi_num[1] // (A**2))
    if Psi[1] == -1:
         eta0 = (-eta0[0], -eta0[1])
         Psi = (-Psi[0], -Psi[1])
    assert Psi[1] == 1
    Phi_num = qmul(r, s, psi0, qpow(r, s, ae, 2))
    Phi = (Phi_num[0] // (A**4), Phi_num[1] // (A**4))
    Phi_r = qpow(r, s, Phi, rad)
    if (Phi_r[0] - 1) % (p*p) != 0:
         psi0 = (-psi0[0], -psi0[1])
         Phi = (-Phi[0], -Phi[1])
         Phi_r = qpow(r, s, Phi, rad)
    assert (Phi_r[0] - 1) % (p*p) == 0 and Phi_r[1] % (p*p) == 0
    Delta = ((Phi_r[0] - 1) // (p*p), Phi_r[1] // (p*p))
    assert qmul(r, s, Psi, Delta)[1] % p != 0

    q_C4_poly = poly_a(y, C_4) // (A ** 4)
    q_C4_congr = (C_4 - root0(y)) // A
    q_eta0_R = phi(C_R, eta0) // M1
    q_eta0_A = phi(C_4, eta0) // M2
    q_C8_poly = poly_a(y, C8) // (A ** 8)
    q_C8_congr = (C8 - root0(y)) // A
    q_psi0_A = phi(C8, psi0) // (A ** 8)

    return f"""private theorem h2_split_{tag}_core {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    {{γ : QuadElt}} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf {y}) (sOf {y}) γ = (({y} : ℤ) - 1) * ({y} : ℤ) ^ (2 * t))
    (hR : (({y} : ℤ) - 1) ∣ phi (({y} / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := Nat.gcd_eq_right ⟨2 * k, by omega⟩
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := {y}) (A := {A}) (B := {B}) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩) (Cd := {C8})
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨{q_C8_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8_congr}, by norm_num [root0, alphaBar]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := {y}) (A := {A}) (B := {B}) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨{eta0[0]}, {eta0[1]}⟩) (ψ0 := ⟨{psi0[0]}, {psi0[1]}⟩)
       (Ψ := ⟨{Psi[0]}, {Psi[1]}⟩) (Φ := ⟨{Phi[0]}, {Phi[1]}⟩)
       (C4m := {C_4}) (C8m := {C8})
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨{q_C4_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C4_congr}, by norm_num [root0, alphaBar]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_eta0_R}, by norm_num [phi]⟩ ⟨{q_eta0_A}, by norm_num [phi]⟩
       ⟨{q_C8_poly}, by norm_num [polyA, rOf, sOf]⟩ ⟨{q_C8_congr}, by norm_num [root0, alphaBar]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨{q_psi0_A}, by norm_num [phi]⟩
       (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide, show alphaElt {y} = ⟨{ae[0]}, {ae[1]}⟩ by decide]; decide +kernel)
       (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide, show alphaElt {y} = ⟨{ae[0]}, {ae[1]}⟩ by decide]; decide +kernel)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := units (by omega : 3 ≤ {y}) ζ hζN
    have hy_pm : (QuadElt.mul (rOf {y}) (sOf {y}) ⟨{Psi[0]}, {Psi[1]}⟩
         (powElt (rOf {y}) (sOf {y}) ⟨{Phi[0]}, {Phi[1]}⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf {y}) (sOf {y}) ⟨{Psi[0]}, {Psi[1]}⟩
         (powElt (rOf {y}) (sOf {y}) ⟨{Phi[0]}, {Phi[1]}⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf {y}) (sOf {y}) ⟨{Psi[0]}, {Psi[1]}⟩
             (powElt (rOf {y}) (sOf {y}) ⟨{Phi[0]}, {Phi[1]}⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf {y}) (s := sOf {y}) (p := {p}) (rad := {rad})
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨{Psi[0]}, {Psi[1]}⟩) (Φ := ⟨{Phi[0]}, {Phi[1]}⟩) (Δ := ⟨{Delta[0]}, {Delta[1]}⟩)
       rfl
       (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide]; decide +kernel)
       (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf {y}) (s := sOf {y}) (p := {p}) (rad := {rad}) (by omega)
         (by rw [show rOf {y} = 1 by decide, show sOf {y} = {s} by decide]; decide +kernel)
         (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_{tag}_pos {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi CA (gammaElt {y} x))
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CB) (gammaElt {y} x)) : False :=
  h2_split_{tag}_core ht hsol (Or.inl (gammaElt_y {y} x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt {y} x; have hy1 := gammaElt_y {y} x
       rw [show rOf {y} = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_{tag}_neg {{x t : ℕ}} (ht : 2 ≤ t)
    (hsol : (({y} : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * ({y} : ℤ) + 1) = 4 * ({y} : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : ({A} : ℤ) ^ (2 * t) ∣ polyA {y} CA) (hCAc : ({A} : ℤ) ∣ CA - root0 {y})
    (hCBp : ({B} : ℤ) ^ (2 * t) ∣ polyA {y} CB) (hCBc : ({B} : ℤ) ∣ CB - root0 {y})
    (hA : ({A} : ℤ) ^ (2 * t) ∣ phi (conjRoot {y} CA) (gammaElt {y} x))
    (hB : ({B} : ℤ) ^ (2 * t) ∣ phi CB (gammaElt {y} x)) : False :=
  h2_split_{tag}_core ht hsol (γ := QuadElt.conj (rOf {y}) (gammaElt {y} x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt {y} x; have hy1 := gammaElt_y {y} x
       rw [show rOf {y} = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf {y} - conjRoot {y} CB = CB by dsimp [conjRoot]; ring]; exact hB) """

def main():
    out = ["""import Mathlib
import quad_ideal_bridge
import hensel_split
import h2_free_kills
import h2_trackB_engine
import h2_trackB_ruleB
import h2_trackB_helpers

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Complete Track B Closure (`2 ≤ y ≤ 60`)

Auto-generated by `gen_h2_trackB_certs.py`. Zero `sorry`, zero `nlinarith`, standard axioms only. -/

namespace GoormaghtighH2TrackBClosed

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2Helpers """]

    # 1. Emit all 9 Rule A split lemmas
    for y, A, B, tag in [
         (18, 2, 9, "18_2"), (24, 3, 8, "24_3"), (36, 4, 9, "36_4"),
         (38, 2, 19, "38_2"), (42, 2, 21, "42_2"), (48, 3, 16, "48_3"),
         (60, 4, 15, "60_4"), (60, 3, 20, "60_3"), (60, 5, 12, "60_5"),
    ]:
         out.append(emit_ruleA_split_lemma(y, A, B, tag))

    # 2. Emit all 4 Rule B GCD split lemmas
    for y, A, B, tag in [
         (30, 2, 15, "30_2"), (30, 3, 10, "30_3"),
         (42, 3, 14, "42_3"), (54, 2, 27, "54_2"),
    ]:
         out.append(emit_ruleB_gcd_split_lemma(y, A, B, tag))

    # 3. Emit all 6 Rule B Pronic split lemmas
    for y, A, B, p, rad, tag in [
         (6, 2, 3, 5, 5, "6_2"), (12, 3, 4, 7, 21, "12_3"),
         (20, 4, 5, 3, 3, "20_4"), (30, 5, 6, 11, 55, "30_5"),
         (42, 7, 6, 13, 39, "42_7"), (56, 7, 8, 5, 5, "56_7"),
    ]:
         out.append(emit_ruleB_pronic_split_lemma(y, A, B, p, rad, tag))

    # 4. Master theorem `h2_trackB_closed` for all 2 <= y <= 60
    out.append("""
/-- **Complete H2 Track B Closure (`2 ≤ y ≤ 60`, all even `n = 2t ≥
4`)**:
    `x^2 + x + 1 = repunit y (2 * t)` has NO solutions for any `2 ≤ y ≤ 60` and `t ≥ 2`. -/
theorem h2_trackB_closed {x y t : ℕ} (hy2 : 2 ≤ y) (hy60 : y ≤ 60) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have heven := h2_even_y hy2 hsol
  have hmod3 := h2_not_mod_three_eq_one hy2 hsol
  have hq := h2_quad_eq hy2 hsol
  have hy_cases : y = 2 ∨ y = 6 ∨ y = 8 ∨ y = 12 ∨ y = 14 ∨ y = 18 ∨ y = 20 ∨ y = 24 ∨
       y = 26 ∨ y = 30 ∨ y = 32 ∨ y = 36 ∨ y = 38 ∨ y = 42 ∨ y = 44 ∨ y = 48 ∨
       y = 50 ∨ y = 54 ∨ y = 56 ∨ y = 60 := by
    obtain ⟨k, rfl⟩ := heven; omega
  rcases hy_cases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
       rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact h2_prime_power_impossible (p := 2) (e := 1) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_6_2_pos ht hq) (h2_split_6_2_neg ht hq)
  · exact h2_prime_power_impossible (p := 2) (e := 3) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_12_3_pos ht hq) (h2_split_12_3_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 5) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_18_2_pos ht hq) (h2_split_18_2_neg ht hq)
  · exact h2_split_two_primes (p1 := 2) (e1 := 2) (p2 := 5) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_20_4_pos ht hq) (h2_split_20_4_neg ht hq)
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_24_3_pos ht hq) (h2_split_24_3_neg ht hq)
  · have hodd_t := h2_odd_t_of_mod_three_eq_two (by omega) (by norm_num) hsol
    exact h2_nine_not_dvd_factor (by omega) hsol
       (dvd_trans (by decide : 9 ∣ 26 + 1) (by
         obtain ⟨k, rfl⟩ := hodd_t
         have : ∀ n : ℕ, 26 + 1 ∣ 26 ^ (2 * n + 1) + 1 := by
           intro n; induction n with
           | zero => simp
           | succ n ih =>
             have hadd : 26 ^ (2 * (n + 1) + 1) + 1 + (26 ^ 2 - 1) = 26 ^ 2 * (26 ^ (2 * n + 1) + 1) := by
               rw [show 2 * (n + 1) + 1 = 2 + (2 * n + 1) by omega, pow_add]; omega
             exact (Nat.dvd_add_left (by decide : 27 ∣ 26 ^ 2 - 1)).mp
               (hadd ▸ dvd_mul_of_dvd_right ih _)
         exact this k))
  · exact h2_split_three_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (p3 := 5) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_30_2_pos ht hq) (h2_split_30_2_neg ht hq)
       (h2_split_30_3_pos ht hq) (h2_split_30_3_neg ht hq)
       (h2_split_30_5_pos ht hq) (h2_split_30_5_neg ht hq)
  · exact h2_prime_power_impossible (p := 2) (e := 5) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 2) (e1 := 2) (p2 := 3) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_36_4_pos ht hq) (h2_split_36_4_neg ht hq)
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 19) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_38_2_pos ht hq) (h2_split_38_2_neg ht hq)
  · exact h2_split_three_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (p3 := 7) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_42_2_pos ht hq) (h2_split_42_2_neg ht hq)
       (h2_split_42_3_pos ht hq) (h2_split_42_3_neg ht hq)
       (h2_split_42_7_pos ht hq) (h2_split_42_7_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 5) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 4) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_48_3_pos ht hq) (h2_split_48_3_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 17) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_54_2_pos ht hq) (h2_split_54_2_neg ht hq)
  · exact h2_split_two_primes (p1 := 7) (e1 := 1) (p2 := 2) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_56_7_pos ht hq) (h2_split_56_7_neg ht hq)
  · exact h2_split_three_primes (p1 := 2) (e1 := 2) (p2 := 3) (e2 := 1) (p3 := 5) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_60_4_pos ht hq) (h2_split_60_4_neg ht hq)
       (h2_split_60_3_pos ht hq) (h2_split_60_3_neg ht hq)
       (h2_split_60_5_pos ht hq) (h2_split_60_5_neg ht hq)

#print axioms h2_trackB_closed

end GoormaghtighH2TrackBClosed """)

    with open("h2_trackB_closed.lean", "w") as f:
         f.write("\n".join(out))
    print("Wrote h2_trackB_closed.lean successfully (all 19 splits verified).")

if __name__ == "__main__":
    main()
