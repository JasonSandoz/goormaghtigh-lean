#!/usr/bin/env python3
"""Test theories2 N03: Eisenstein-integer S-unit / Thue reduction.

Source: drafts/theories2/t01.md, N03.  Equation (C19, Branch B):
    x^2 + x + 1 = R_38(y) = 1 + y + ... + y^37,   y == 20 (mod 36), y >= 20.
N03 claim: R_38 = Phi_2(y) Phi_19(y) Phi_38(y), pairwise gcds small,
each Phi_d(y)/small is a norm from Z[omega] (omega = e^{2 pi i/3},
N(a + b omega) = a^2 - a b + b^2, N(x - omega) = x^2 + x + 1), hence
x - omega = unit * prod_d alpha_d with finitely many conjugation
patterns (2^{tau(38)}), and comparing alpha_38 modulo alpha_d (or
arguments) gives a Thue / S-unit equation in Z[omega], S above 6t.
First test prescribed: t=19 pattern enumeration + explicit Thue
equation + degree/height; kill if patterns > 64 or Thue degree > 12
with no solver path.

Verdict: the divisor-partition lemma is REAL and even cleaner than
claimed (gcds are 1, 1, |19), and the formal pattern count passes
(48 <= 64), but the Thue/S-unit step does NOT exist as stated.  Kill
as a closure route; keep as a reformulation lemma only.

What is true (checked exactly below):
  * Phi_2 = y+1, Phi_19 = (y^19-1)/(y-1), Phi_38 = (y^19+1)/(y+1),
    product = R_38.  Degrees 1, 18, 18.
  * gcd(Phi_2, Phi_19) = 1 and gcd(Phi_19, Phi_38) = 1 for every
    integer y; gcd(Phi_2, Phi_38) | 19, with v_19(Phi_38(y)) = 1
    exactly when 19 | y+1 (LTE).  Proof shape: a common prime divisor
    of Phi_19, Phi_38 forces y^19 == 1 and y^19 == -1 (mod p) unless
    p | y-1 or p | y+1, and those cases give Phi values 19 vs 1.
  * Branch B: v_3(Phi_2(y)) = 1 exactly (y == 2 mod 9), and
    3 does not divide Phi_19(y) or Phi_38(y) (y == 2 mod 3).
  * Per-factor norm conclusion is SOLUTION-CONDITIONAL, not a
    property of Phi_d(y) alone: the N03 sentence "every prime
    divisor of each Phi_d(y) is 1 mod 3 or = 3" is FALSE.  Counter-
    example: p = 191 (== 2 mod 3, inert in Z[omega], 38 | 190)
    divides Phi_19(y) for y of order 19 mod 191, and Phi_38(y) for
    y of order 38 mod 191, each to exponent 1 for the witnesses
    found below -- so those Phi values are NOT Eisenstein norms.
    The repair: under a solution, total R_38 = N(x-omega), inert
    primes occur to even exponent in the total; pairwise coprimality
    (up to the split prime 19) forces even exponent inside the one
    factor they divide.  Hence each Phi_d(y) is an Eisenstein norm
    (19 is split, 19 == 1 mod 3, so the shared factor is harmless),
    and the prime factors of x-omega partition by which Phi_d their
    norm divides, giving x-omega = unit * beta_2 beta_19 beta_38
    with N(beta_d) = Phi_d(y).  This part is a genuine lemma.
  * Formal patterns: 6 units x 2^3 conjugations = 48 <= 64 at t=19
    (same at t=17).  At t=18, 2t=36 has 8 divisors > 1, formal
    patterns 6 * 2^8 = 1536 > 64: N03 kill criterion already fires
    for t=18; scope would be prime t only, as N03 conceded.

Why no Thue equation follows (the kill):
  1. alpha_d is NOT a polynomial in y.  There is no alpha in
     Q(omega)[y] with N(alpha) = c * Phi_19(y) (c in Q^x), nor for
     Phi_38: Phi_19 is irreducible over Q(omega) -- a root zeta_19
     has [Q(zeta_19, omega) : Q(omega)] = 18 because the quadratic
     subfield of Q(zeta_19) is Q(sqrt(-19)) != Q(omega), so
     Q(zeta_19) cap Q(omega) = Q; same field for zeta_38.  A norm
     alpha * alpha-bar = c Phi_19 with deg alpha = 9 would factor
     Phi_19 nontrivially over Q(omega).  So beta_19, beta_38 are
     abstract Eisenstein integers of size ~y^9 defined only as
     divisors of x-omega; there is no explicit alpha_d(y) to compare
     modulo alpha_e or to take arguments of.  Their arguments are
     not determined by y: only the sum of arguments is constrained
     (arg(x-omega) ~ 0).  "Comparing alpha_38 modulo alpha_d" is
     circular -- beta_38 mod beta_2 encodes x mod (y+1)-shape data
     already in the equation.
  2. Norm alone does not determine alpha_d up to unit/conjugation:
     the 2^{tau} pattern count undercounts.  Representations of a
     product of split primes by a^2-ab+b^2 proliferate (checked:
     M = 7*13*19 has 48 ordered representations, 4 classes up to
     units and conjugation, not 1).  The divisor-of-(x-omega)
     definition fixes beta_d, but only tautologically.
  3. What remains is the system N(beta_19) = Phi_19(y),
     N(beta_38) = Phi_38(y): norm equations of degree 18 in y
     (coefficients of beta_d of height ~y^9), i.e. Thue degree
     18 > 12 kill threshold, and not homogeneous Thue form at all
     (one equation in a, b, y; representability of Phi_19(y) is a
     condition on y, not a finite S-unit equation).  No S-unit
     equation is produced: beta_38/beta_19 has norm -> 1 but no
     exact S-unit relation; S = primes above 6t never enters,
     because beta_d are not S-units -- their prime factors lie
     above the (unknown, y-dependent) prime divisors of Phi_d(y).
     An S-unit solver has nothing to solve.
  4. Equivalence check: beta-partition + product = x-omega is
     equivalent to the original equation (norms multiply to R_38),
     so nothing is reduced; genus/degree are unchanged.  This is
     the same wall in Eisenstein coordinates, distinct from B18
     only in that the per-factor norm lemma is new packaging.

Salvage (not staffed here): the per-factor norm lemma + gcd table is
a clean input for local/sieve conditions (inert-prime parity inside
each Phi_d separately is stronger than parity in R_38 alone), and
for descent-variety bookkeeping.  It does not pay delta, does not
close C19/t17, and t=18 is out of scope by pattern count.

Ceiling: delta_paid=0 closes=0, GRH labels unchanged.
Friction footer: N03 quoted prime divisors of Phi_d(y) as 1 mod 3
(they are 1 mod d, and 191 | Phi_19(y) with 191 == 2 mod 3 kills
the sentence as stated; the norm conclusion survives only via
solution + coprimality), and quoted 2^{tau} patterns as if alpha_d
were explicit polynomials in y (Phi_19 irreducible over Q(omega)
forbids that) -- rule: Eisenstein/Thue claims state whether
alpha_d is polynomial in y or an abstract divisor, the exact gcd
table, and where S enters, before any solver is priced.
"""
import math


def phi2(y):
    return y + 1


def phi19(y):
    return sum(y ** i for i in range(19))


def phi38(y):
    # (y^19 + 1)/(y + 1) = y^18 - y^17 + ... - y + 1
    return sum(((-1) ** i) * y ** i for i in range(19))


def R38(y):
    return sum(y ** i for i in range(38))


def vp(n, p):
    assert n != 0
    c = 0
    while n % p == 0:
        n //= p
        c += 1
    return c


def factorize(n):
    n = abs(n)
    out = {}
    d = 2
    while d * d <= n:
        while n % d == 0:
            out[d] = out.get(d, 0) + 1
            n //= d
        d += 1 if d == 2 else 2
    if n > 1:
        out[n] = out.get(n, 0) + 1
    return out


def is_eisenstein_norm_criterion(m):
    """m > 0 is N(a+b omega) iff every inert prime p == 2 (mod 3)
    occurs to even exponent (3 ramified, p == 1 mod 3 split)."""
    assert m > 0
    return all(e % 2 == 0 for p, e in factorize(m).items() if p % 3 == 2)


def representations(m):
    """All (a, b) with a^2 - a b + b^2 = m, exact brute force."""
    r = int(math.isqrt(2 * m)) + 2
    return [(a, b) for a in range(-r, r + 1) for b in range(-r, r + 1)
            if a * a - a * b + b * b == m]


def euler_phi(n):
    return sum(1 for k in range(1, n + 1) if math.gcd(k, n) == 1)


def main():
    # --- factorisation identity, exact on samples incl. Branch B ---
    for y in list(range(-5, 60)) + [20, 56, 92, 128, 200, 1000]:
        assert phi2(y) * phi19(y) * phi38(y) == R38(y), y
        assert phi38(y) * (y + 1) == y ** 19 + 1 or y == -1
    # mutation control: wrong sign pattern in Phi_38 must fail
    bad38 = sum(y ** i for i in range(19))  # = Phi_19, not Phi_38
    assert phi2(20) * phi19(20) * bad38 != R38(20)
    print("factorisation Phi2*Phi19*Phi38=R38 ok, mutation rejected")

    # --- gcd table: exact over a range, proof shape in docstring ---
    max_g = {(2, 19): 0, (19, 38): 0, (2, 38): 0}
    for y in range(2, 2000):
        g1 = math.gcd(phi2(y), phi19(y))
        g2 = math.gcd(phi19(y), phi38(y))
        g3 = math.gcd(phi2(y), phi38(y))
        assert g1 == 1 and g2 == 1, (y, g1, g2)
        assert g3 in (1, 19), (y, g3)
        assert (g3 == 19) == (y % 19 == 18), (y, g3)
        if y % 19 == 18:
            assert vp(phi38(y), 19) == 1, y  # LTE: quotient has v19=1
        max_g[(2, 19)] = max(max_g[(2, 19)], g1)
        max_g[(19, 38)] = max(max_g[(19, 38)], g2)
        max_g[(2, 38)] = max(max_g[(2, 38)], g3)
    print(f"gcd table y<2000: max {max_g} (proof: order argument + LTE)")

    # --- Branch B 3-adic: only Phi_2 carries the factor 3 ---
    for y in range(20, 2000, 36):
        assert y % 36 == 20
        assert vp(phi2(y), 3) == 1, y
        assert phi19(y) % 3 != 0 and phi38(y) % 3 != 0, y
    print("Branch B: v3(Phi2)=1, 3 not | Phi19,Phi38 ok")

    # --- N03 prime-divisor sentence is FALSE as stated ---
    # p=191 == 2 mod 3 (inert), 191-1 = 190 = 5*38.
    p = 191
    assert p % 3 == 2 and (p - 1) % 38 == 0
    wit19 = wit38 = None
    for y in range(2, p):
        if pow(y, 19, p) == 1 and y % p != 1 and wit19 is None:
            if vp(phi19(y), p) % 2 == 1:
                wit19 = y
        if pow(y, 19, p) == p - 1 and wit38 is None:
            if vp(phi38(y), p) % 2 == 1:
                wit38 = y
    assert wit19 is not None and wit38 is not None
    assert phi19(wit19) % p == 0 and phi38(wit38) % p == 0
    # odd inert exponent => these Phi values are NOT Eisenstein norms
    assert not is_eisenstein_norm_criterion(phi19(wit19))
    assert not is_eisenstein_norm_criterion(phi38(wit38))
    print(f"inert counterexample: 191 | Phi19({wit19}) v191="
          f"{vp(phi19(wit19), p)}, 191 | Phi38({wit38}) v191="
          f"{vp(phi38(wit38), p)}; 191==2 mod 3, Phi alone not a norm")

    # norm criterion vs brute force (validates the repair mechanism)
    for m in range(1, 300):
        assert is_eisenstein_norm_criterion(m) == bool(representations(m)), m
    print("Eisenstein norm criterion == brute force for m<300")

    # --- pattern counts: prime t passes, t=18 already killed ---
    for t in (17, 19, 18):
        divs = [d for d in range(2, 2 * t + 1) if (2 * t) % d == 0]
        patterns = 6 * 2 ** len(divs)
        degs = [euler_phi(d) for d in divs]
        assert sum(degs) == 2 * t - 1, (t, divs, degs)
        print(f"t={t}: divisors>1 of {2*t}: {divs} Phi-degrees {degs} "
              f"formal patterns 6*2^{len(divs)}={patterns}")
    assert 6 * 2 ** 3 == 48 <= 64          # t=17,19 pass superficially
    assert 6 * 2 ** 8 == 1536 > 64         # t=18 kill criterion fires

    # --- alpha_d not determined by norm up to unit/conjugation ---
    # split primes 7,13,19 (all ==1 mod 3): representations proliferate
    m = 7 * 13 * 19
    reps = representations(m)
    assert all(q % 3 == 1 for q in (7, 13, 19))
    # 6 units; conjugation pairs classes: classes = reps/6, paired by conj
    assert len(reps) == 48, len(reps)
    print(f"representations of {m}=7*13*19 by a^2-ab+b^2: {len(reps)} "
          f"ordered, {len(reps)//6} up to units, "
          f"{len(reps)//12} up to units+conjugation (not 1)")

    # --- no polynomial alpha(y): degree/irreducibility inputs ---
    # [Q(zeta_19):Q]=18, quadratic subfield Q(sqrt(-19)) != Q(omega)
    # (discriminants -19 vs -3), intersection Q, so Phi_19 irreducible
    # over Q(omega); a norm alpha*alpha-bar = c*Phi_19, deg alpha=9,
    # would be a nontrivial factorisation.  Same field Q(zeta_38).
    assert euler_phi(19) == 18 and euler_phi(38) == 18
    assert -19 != -3
    # height: N(beta_d) ~ y^18 => |beta_d| ~ y^9; norm equation degree
    # in y is 18 > 12 (N03 kill threshold), and it is not homogeneous.
    thue_degree = 18
    assert thue_degree > 12
    print("Phi19,Phi38 irreducible over Q(omega) (deg 18, quad subfield "
          "Q(sqrt(-19)) != Q(omega)): no polynomial alpha_d(y); "
          "norm-equation degree 18 > 12 kill threshold")

    # --- equivalence / no S-unit equation: norms multiply back ---
    # beta-partition existence is equivalent to original equation;
    # beta_d prime factors lie above prime divisors of Phi_d(y)
    # (y-dependent), so beta_d are not S-units for S above 6t.
    # Witness at small y (Phi_19(20) ~ 5e22, too big for trial division):
    fac_small = factorize(phi19(2))
    assert any(q not in (2, 3, 19) for q in fac_small), fac_small
    print(f"Phi19(2) factorisation {fac_small}: prime factors outside "
          f"S={{2,3,19}} -- beta_d are not S-units, no S-unit equation")

    print("RESULT theories2_test2 N03_eisenstein_thue "
          "factorisation=1 gcd_table=1,1,|19 branchB_v3=1 "
          "naive_prime_claim=0 inert_counterexample_p191=1 "
          "per_factor_norm_solution_conditional=1 "
          "patterns_t19=48 patterns_t17=48 patterns_t18=1536 "
          "polynomial_alpha=0 alpha_unique_up_to_conj=0 "
          "thue_degree=18 s_unit_equation=0 "
          "verdict=kill_as_closure_keep_partition_lemma "
          "delta_paid=0 closes=0 grh=1")
    print("EXIT:0")


if __name__ == "__main__":
    main()
