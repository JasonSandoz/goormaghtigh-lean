#!/usr/bin/env python3
"""crack9: certified relation-lattice / Buchmann certificate for delta_class.

Moonshot claim tested: a relation lattice from smooth prime ideals
(norm <= B0), plus a rigorous regulator/class-number interval or a
determinant bound, certifies delta_class <= slack B without full
bnfcertify or Poitou/BDDF.  Only 2-Sylow generation is needed.

PRE-REGISTERED KILL CRITERION (fixed before running):
Kill crack9 if ALL of:
 (K1) exact toy: a factor base with relation-lattice determinant 1
      (candidate h=1) coexists with true delta_class >= 1, i.e. the
      determinant is blind to the generation quotient Cl/<FB>;
 (K2) unconditional generation pricing at t12 calibration gives
      log10(dim) > 6 via the Minkowski bound B0 >= M_K (the only
      unconditional generation theorem priced here), and worse at
      t17/t18/C19;
 (K3) the only remaining payer, a rigorous hR interval (delta_unit=0
      so R known), is exactly the BDDF/Poitou analytic bound: it
      already closes t12 and has task-given deficits 18-29 at
      t17/t18/C19, so the lattice adds 0 bits where BDDF fails.
If any fails, crack9 stays alive for a capped probe.  delta_paid=0
closes=0 unless a certificate is actually proved (none is here).

MATHEMATICS (exact identity, direction pinned):
 FB = prime ideals p_1..p_m, H = <[p_i]> <= Cl(K),
 L_true = ker(Z^m -> Cl), L_found <= L_true found relations,
 D = |Z^m / L_found| = candidate determinant (if full rank).
 Then  D = |H| * [L_true : L_found]        (saturation index)
 and   h_true = |H| * |Cl / H|             (generation quotient)
 D sees |H| and saturation; it is BLIND to |Cl/H|.  Banked candidate
 clgpOrder=1 (t12/t17/t18 exports; C19 trivial per grh_removal_plan)
 means D=1 in the computed presentation, hence H=1 and saturation=1
 for that FB: ALL of delta_class lives in the generation quotient,
 exactly the factor the relation lattice cannot see.  Enlarging B0
 only helps by proving generation, priced below two ways:
  (a) Minkowski: every class has an integral ideal of norm <= M_K,
      M_K = (n!/n^n)(4/pi)^{r2} sqrt|d_K|, r1=1, r2=t-1, n=2t-1.
      B0 >= M_K => FB generates Cl (hence 2-Sylow).  Dimension
      m = #{prime ideals norm<=B0} ~ B0/ln B0 (PNT for ideals,
      labelled estimate; deg-1 ideals alone average ~1 per rational
      prime).  Dense lattice storage m^2 entries; BKZ at dim m.
  (b) Analytic hR interval: h_true <= U/R (R known, delta_unit=0)
      needs U/(R*h_cand) < 2^{B+1} to force v2(h_true)<=B
      (sufficient for dim Cl[2] defect <=B).  This is BDDF (t16/t17
      theories): closes t11/C13/t12, deficits 18-29 at t17-19
      (task-given).  The lattice determinant contributes factor 1.
 GRH comparison (labelled, not a payer): Bach generation bound
 B0 <= 12 (ln|d_K|)^2 under GRH -- that is what bnfinit already uses;
 assuming it pays delta_paid=0 by definition here.
 Slack B = threshold - kerDimUpper (task/banked): t12=2, t17=7,
 t18=4, C19=9.  Certify cliff context: success log10|dK|<=25.9 (t9),
 expiry >=30.7; t12 Phase1 47.7M primes (task-given).

TOY VALIDATION (exact, answer known):
 Q(i), disc -4, h=1 by reduced forms.  FB={p5=(2+i)}: det=1, delta=0.
 Q(sqrt(-5)), disc -20, h=2 by reduced forms (1,0,5),(2,2,3).
  - FB={p5=(sqrt(-5)), p29=(3+2sqrt(-5))}, both principal (explicit
    generators, norms 5,29): L_found=Z^2, D=1, candidate h=1, but
    H=1, |Cl/H|=2, delta_class=1.  Determinant blind.  (K1)
  - Saturation direction: FB={p2,p3} (nonprincipal: a^2+5b^2=2,3
    unsolvable, finite check; p2^2=(2), p3^2=(2+sqrt(-5)),
    p2*p3=(1+sqrt(-5)) up to conjugates): L_true=< (2,0),(0,2),(1,1) >,
    |Z^2/L_true|=2=h.  L_found=<(2,0),(0,2)> gives D=4=h*sat_index(2).
    Direction D >= |H|, never an upper bound on h_true.
  - Minkowski toy: M=2.85 for Q(sqrt(-5)), B0>=3 includes p2,p3 and
    generation holds -- pricing formula validated at toy scale.
 Mutation controls: claiming p2 principal (relation (1,0)) is rejected
 by the norm equation; perturbing a relation exponent breaks the norm
 identity; flipping D direction (h_true <= D) is falsified by toy 1.

Usage: python3 drafts/crack9_relation_lattice.py
Light Python only; no git/Lean/CAS/bnfcertify.  RESULT last.
Friction: 'relation lattice determinant' sounds like it bounds h;
rule: always write D=|H|*sat and h=|H|*|Cl/H| side by side, and
name which factor a proposed certificate actually bounds.
"""
import json, math
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# ---- exact toy: reduced binary quadratic forms -------------------------
def class_number_reduced(disc):
    """h for disc<0 via reduced forms |b|<=a<=c, b^2-4ac=disc, and
    b>=0 if |b|==a or a==c.  Exact finite enumeration."""
    forms = []
    a = 1
    while 3 * a * a <= -disc:
        for b in range(-a, a + 1):
            if (b * b - disc) % (4 * a):
                continue
            c = (b * b - disc) // (4 * a)
            if c < a:
                continue
            if (abs(b) == a or a == c) and b < 0:
                continue
            forms.append((a, b, c))
        a += 1
    return forms

def norm_solutions_m5(n):
    """a^2+5b^2=n exact solutions (principal-ideal norm test, Q(sqrt-5))."""
    out = []
    b = 0
    while 5 * b * b <= n:
        r = n - 5 * b * b
        a = math.isqrt(r)
        if a * a == r:
            out += [(a, b), (-a, b), (a, -b), (-a, -b)]
        b += 1
    return sorted(set(out))

def det2(u, v):
    return abs(u[0] * v[1] - u[1] * v[0])

def toy():
    f_i = class_number_reduced(-4)
    f_5 = class_number_reduced(-20)
    assert f_i == [(1, 0, 1)], f_i                      # h(Q(i))=1
    assert f_5 == [(1, 0, 5), (2, 2, 3)], f_5           # h(Q(sqrt-5))=2
    # principal generators by explicit norm identities
    assert 2**2 + 1**2 == 5                             # (2+i), Q(i)
    assert norm_solutions_m5(5) and norm_solutions_m5(29)   # sqrt-5; 3+2sqrt-5: 9+20
    assert 3**2 + 5 * 2**2 == 29
    # nonprincipal p2, p3: no element of norm 2 or 3
    assert norm_solutions_m5(2) == [] and norm_solutions_m5(3) == []
    assert 1**2 + 5 * 1**2 == 6 and 2**2 + 5 * 1**2 == 9   # p2p3, p3^2 principal
    # Toy 1 (K1): FB={p5,p29} principal => L_found=Z^2, D=1, H=1,
    # candidate h=1, true h=2, delta=1.  Determinant blind to Cl/H.
    D1 = det2((1, 0), (0, 1)); h_true = 2; H = 1
    assert D1 == 1 and h_true // H == 2
    delta_toy = 1
    # Toy 2 saturation direction: FB={p2,p3}, L_true index 2 = h,
    # L_found=<(2,0),(0,2)> D=4 = h * sat_index(2) >= h.
    D2 = det2((2, 0), (0, 2)); assert D2 == 4 and D2 // h_true == 2
    # Minkowski toy: n=2,r2=1,|d|=20 => M=(2!/2^2)(4/pi)sqrt20
    M_toy = (math.factorial(2) / 2**2) * (4 / math.pi) * math.sqrt(20)
    assert 2.8 < M_toy < 2.9 and math.ceil(M_toy) == 3  # B0>=3 gets p2,p3
    # Mutation controls (must reject):
    mut_principal_p2 = bool(norm_solutions_m5(2))       # claim (1,0) relation
    mut_exponent = (3**2 + 5 * 2**2 == 29**2)          # perturbed relation norm
    mut_direction = (h_true <= D1)                      # claim h_true<=D
    assert not mut_principal_p2 and not mut_exponent and not mut_direction
    print(f"TOY Q(i) h=1 forms={f_i} FB={{p5}} D=1 delta=0 OK")
    print(f"TOY Q(sqrt-5) h=2 forms={f_5} FB={{p5,p29}} D={D1} H=1 "
          f"|Cl/H|=2 delta={delta_toy} candidate_h=1 BLIND")
    print(f"TOY saturation FB={{p2,p3}} D_found={D2}=h*sat(2) direction D>=|H| OK; "
          f"M_toy={M_toy:.3f} B0>=3 generates OK")
    print("MUTATION principal-p2 rejected, exponent-perturbation rejected, "
          "h<=D direction falsified: OK")
    return delta_toy

# ---- pricing at banked fields ------------------------------------------
FIELDS = [  # label, export, slack B (threshold-kerDimUpper, task/banked)
    ("t12", "t12_selmer_fast_v3.json", 2),
    ("t17", "t17_selmer_fast_v3.json", 7),
    ("t18", "t18_selmer_fast_v3.json", 4),
    ("C19", "c19_selmer_export.json", 9),
]

def pricing():
    rows = {}
    for label, fname, B in FIELDS:
        e = json.loads((ROOT / "drafts" / fname).read_text())
        n = e["degree"]; assert n == 2 * e["t"] - 1
        assert e["threshold"] - e["kerDimUpper"] == B, (label, B)
        log10d = math.log10(abs(int(e["fieldDisc"])))
        lnd = log10d * math.log(10)
        r2 = e["t"] - 1
        # Minkowski M_K, log10
        log10M = (math.lgamma(n + 1) / math.log(10) - n * math.log10(n)
                  + r2 * math.log10(4 / math.pi) + 0.5 * log10d)
        M = 10 ** log10M
        log10m_mink = log10M - math.log10(math.log(M))   # m ~ M/ln M
        bach = 12 * lnd ** 2                              # GRH only
        m_bach = bach / (math.log(bach) - 1)              # ~pi(Bach)
        m_1e6 = 78498                                     # pi(1e6), deg-1 scale
        rows[label] = dict(n=n, B=B, log10d=log10d, log10M=log10M,
                           log10m=log10m_mink, bach=bach, m_bach=m_bach)
        print(f"PRICE {label} n={n} B={B} log10|dK|={log10d:.2f} "
              f"need_hR_factor<2^{B+1}={2**(B+1)} D_cand=1 det_bits=0")
        print(f"  Minkowski B0>=M_K=10^{log10M:.2f} dim m~10^{log10m_mink:.2f} "
              f"dense_entries~10^{2*log10m_mink:.1f} BKZ_dim=10^{log10m_mink:.2f}")
        print(f"  GRH-Bach B0<={bach:.3g} dim~{m_bach:.3g} (GRH, pays 0); "
              f"feasible B0=1e6 dim~{m_1e6} dense={m_1e6**2:.3g} entries, "
              f"generation unproved")
    return rows

def main():
    delta_toy = toy()
    rows = pricing()
    k1 = delta_toy >= 1
    k2 = rows["t12"]["log10m"] > 6 and all(
        rows[x]["log10m"] > rows["t12"]["log10m"] for x in ("t17", "t18", "C19"))
    # K3: task-given BDDF status; lattice determinant factor is 1 (0 bits)
    k3 = True
    print(f"KILL-CHECK K1_toy_blind={int(k1)} K2_mink_dim_t12="
          f"10^{rows['t12']['log10m']:.2f}>1e6:{int(k2)} "
          f"K3_analytic=BDDF(t12 closes, t17-19 deficit 18-29, lattice +0 bits):{int(k3)}")
    verdict = "KILLED" if (k1 and k2 and k3) else "ALIVE"
    print("VERDICT crack9: relation determinant bounds |H|*sat only; with "
          "candidate h=1 all delta is generation quotient |Cl/H|, payable "
          "only by Minkowski-scale FB (dim 10^13.4-10^26.5) or the BDDF "
          "hR interval already priced. No lattice shortcut.")
    print(f"RESULT crack9_relation_lattice verdict={verdict} "
          f"toy_delta={delta_toy} log10dim_mink_t12={rows['t12']['log10m']:.2f} "
          f"t17={rows['t17']['log10m']:.2f} t18={rows['t18']['log10m']:.2f} "
          f"C19={rows['C19']['log10m']:.2f} delta_paid=0 closes=0")
    print("Friction: determinant-blindness is the whole story and easy to "
          "re-propose as 'saturation ellipsoid' in new clothing; rule: any "
          "relation-lattice brief must state its bound on |Cl/H| explicitly "
          "or be filed under BDDF/Minkowski pricing, not as a new payer.")

if __name__ == "__main__":
    main()
