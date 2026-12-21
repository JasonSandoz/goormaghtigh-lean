#!/usr/bin/env python3
"""Batch Q: M16.1 mod-lambda^4 enumeration, frozen statement in
drafts/batchP_P17_cyclotomic.md section 3.

Ring Z[omega]/(9), omega^2+omega+1=0, elements (a,b)=a+b*omega mod 9.
For t in {6,8,9,12,16,18}, D_t={d>1:d|2t}, y0 in {0,12,24}:
  S(t,d,y0) = {a : a=2 mod 3, N(a)=Phi_d(y0) mod 9}
  x in Z/9, x mod 3 in {0,2}, x^2+x+1 = prod_d Phi_d(y0) mod 9
  U forced by (tau parity, x mod 3) per batchP section 2
  tuple (y0,(a_d),s,x) satisfying prod_d a_d^{s_d} = U*(x-omega) mod 9,
  a^{+1}=a, a^{-1}=conjugate(a).
Q kill: >=1 admissible tuple for every t  =>  M16.1 dead at lambda^4.
Light python only; DP over the 81-element ring (counts exact).
"""
import itertools

MOD = 9
TS = [6, 8, 9, 12, 16, 18]
Y0S = [0, 12, 24]

# --- Z[omega]/(9) arithmetic, (a,b) = a + b*omega, omega^2 = -1-omega ---
def mul(p, q):
    a, b = p; c, d = q
    return ((a * c - b * d) % MOD, (a * d + b * c - b * d) % MOD)

def conj(p):
    a, b = p
    return ((a - b) % MOD, (-b) % MOD)

def norm(p):
    a, b = p
    return (a * a - a * b + b * b) % MOD

ALL = [(a, b) for a in range(MOD) for b in range(MOD)]
UNITS = {  # mu_6
    "1": (1, 0), "-1": (8, 0), "omega": (0, 1), "-omega": (0, 8),
    "omega^2": (8, 8), "-omega^2": (1, 1),
}

def forced_U(tau, xmod3):
    """batchP_P17 section 2 table."""
    if xmod3 == 0:
        return "-omega^2" if tau % 2 == 0 else "omega^2"
    if xmod3 == 2:
        return "omega" if tau % 2 == 0 else "-omega"
    return None

# --- cyclotomic Phi_d(y) exact integer via x^d-1 = prod_{e|d} Phi_e ---
def poly_mul(p, q):
    r = [0] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            r[i + j] += a * b
    return r

def poly_div_exact(p, q):
    # p, q low->high, q monic; returns quotient low->high
    p = p[:]
    quot = [0] * (len(p) - len(q) + 1)
    for k in range(len(quot) - 1, -1, -1):
        coeff = p[k + len(q) - 1]  # q monic
        quot[k] = coeff
        for j in range(len(q)):
            p[k + j] -= coeff * q[j]
    assert all(c == 0 for c in p), "inexact polynomial division"
    return quot

PHI_POLY = {}
def phi_poly(d):
    if d not in PHI_POLY:
        num = [-1] + [0] * (d - 1) + [1]          # x^d - 1
        den = [1]
        for e in range(1, d):
            if d % e == 0:
                den = poly_mul(den, phi_poly(e))
        PHI_POLY[d] = poly_div_exact(num, den)
    return PHI_POLY[d]

def phi_val(d, y):
    return sum(c * y ** i for i, c in enumerate(phi_poly(d)))

def divisors_gt1(n):
    return [d for d in range(2, n + 1) if n % d == 0]

# --- DP counting of product values, with one example a-tuple per product ---
def dp_products(option_lists):
    """option_lists: per-d list of (factor_element, a_element).
    Returns dict product -> (count, example tuple of a_elements)."""
    dp = {(1, 0): (1, ())}
    for opts in option_lists:
        ndp = {}
        for prod, (cnt, ex) in dp.items():
            for factor, a in opts:
                np_ = mul(prod, factor)
                if np_ in ndp:
                    c0, e0 = ndp[np_]
                    ndp[np_] = (c0 + cnt, e0)
                else:
                    ndp[np_] = (cnt, ex + (a,))
        dp = ndp
    return dp

def analyse(t, primary=True):
    """Returns dict with per-y0 data. primary=False is mutation (i)."""
    D = divisors_gt1(2 * t)
    tau = len(D)
    out = {"t": t, "D": D, "tau": tau, "y0": {}}
    total = 0
    for y0 in Y0S:
        phis = {d: phi_val(d, y0) % MOD for d in D}
        prod_phi = 1
        for d in D:
            prod_phi = prod_phi * phis[d] % MOD
        S = {}
        for d in D:
            S[d] = [a for a in ALL
                    if norm(a) == phis[d]
                    and (not primary or (a[0] % 3 == 2 and a[1] % 3 == 0))]
        xs = [x for x in range(MOD)
              if x % 3 in (0, 2) and (x * x + x + 1) % MOD == prod_phi]
        # full DP over (a_d, s_d) choices
        opts = [[(a, a) for a in S[d]] + [(conj(a), a) for a in S[d]]
                for d in D]
        dp = dp_products(opts) if all(S[d] for d in D) else {}
        y0_total = 0
        targets = {}
        for x in xs:
            U = UNITS[forced_U(tau, x % 3)]
            target = mul(U, (x % MOD, MOD - 1))  # U*(x-omega)
            targets[x] = target
            y0_total += dp.get(target, (0, None))[0]
        # surviving (x, s) classes: DP restricted to each sign pattern
        classes = []
        for s in itertools.product([1, -1], repeat=tau):
            sopts = [[(a if si == 1 else conj(a), a) for a in S[d]]
                     for d, si in zip(D, s)]
            sdp = dp_products(sopts) if all(S[d] for d in D) else {}
            for x in xs:
                cnt, ex = sdp.get(targets[x], (0, None))
                if cnt:
                    classes.append((x, s, cnt, ex))
        assert sum(c[2] for c in classes) == y0_total, \
            "per-sign-class counts must sum to DP total"
        out["y0"][y0] = {"phis": phis, "prod_phi": prod_phi, "S": S,
                         "xs": xs, "targets": targets,
                         "total": y0_total, "classes": classes}
        total += y0_total
    out["total"] = total
    return out

def brute_total(t):
    """Independent brute force over (a_d,s_d) for cross-check (small t)."""
    D = divisors_gt1(2 * t); tau = len(D); total = 0
    for y0 in Y0S:
        phis = {d: phi_val(d, y0) % MOD for d in D}
        prod_phi = 1
        for d in D:
            prod_phi = prod_phi * phis[d] % MOD
        S = [[a for a in ALL if norm(a) == phis[d]
              and a[0] % 3 == 2 and a[1] % 3 == 0] for d in D]
        xs = [x for x in range(MOD)
              if x % 3 in (0, 2) and (x * x + x + 1) % MOD == prod_phi]
        # NOTE: targets for distinct x can coincide (U depends on x mod 3);
        # tuples are (y0,(a_d),s,x), so count per-x multiplicity.
        targets = [mul(UNITS[forced_U(tau, x % 3)], (x, MOD - 1))
                   for x in xs]
        for combo in itertools.product(*S):
            for s in itertools.product([1, -1], repeat=tau):
                p = (1, 0)
                for a, si in zip(combo, s):
                    p = mul(p, a if si == 1 else conj(a))
                total += sum(1 for tg in targets if p == tg)
    return total

def main():
    print("BatchQ lambda4: Z[omega]/(9), t in", TS, "y0 in", Y0S)
    # sanity: ring/unit/norm identities
    assert len(ALL) == 81 and len(set(UNITS.values())) == 6
    for name, u in UNITS.items():
        assert norm(u) == 1, name
        assert mul(u, conj(u)) == (1, 0), name
    for a in ALL:
        assert mul(a, conj(a)) == (norm(a), 0)
        assert norm(conj(a)) == norm(a)
    # sanity: Phi values, Phi_1(y)=y-1, Phi_2=y+1, Phi_3=y^2+y+1, Phi_6=y^2-y+1
    assert phi_val(1, 12) == 11 and phi_val(2, 12) == 13
    assert phi_val(3, 12) == 157 and phi_val(6, 12) == 133
    print("sanity ring/Phi: OK")

    # mutation (iii) setup + mod-3 forced-U table, derived independently:
    # find all U in mu_6 with 2^tau = U*(x-omega) (mod 3)
    print("mod3 forced-U table (derived by search over mu_6):")
    table_ok = True
    for tau_par in (0, 1):
        tau = 4 if tau_par == 0 else 5  # representative parity
        lhs = (pow(2, tau, 3), 0)
        for xmod3 in (0, 1, 2):
            hits = [name for name, u in UNITS.items()
                    if tuple(c % 3 for c in mul(u, (xmod3, MOD - 1))) == lhs]
            expect = forced_U(tau, xmod3)
            ok = (hits == [expect]) if expect else (hits == [])
            table_ok &= ok
            print(f"  tau_parity={'even' if tau_par==0 else 'odd'} "
                  f"x_mod3={xmod3} U_hits={hits} table={expect} ok={ok}")
    print(f"mutation(iii) mod3 table: {'OK' if table_ok else 'FAIL'}")

    results = {}
    for t in TS:
        r = analyse(t, primary=True)
        results[t] = r
        print(f"\nt={t} D={r['D']} tau={r['tau']} total_tuples={r['total']}")
        for y0 in Y0S:
            y = r["y0"][y0]
            surv_x = sorted({c[0] for c in y["classes"]})
            surv_s = {c[1] for c in y["classes"]}
            per_class = sorted({c[2] for c in y["classes"]})
            print(f"  y0={y0} Phi_d_mod9={[y['phis'][d] for d in r['D']]} "
                  f"prod={y['prod_phi']} |S|={[len(y['S'][d]) for d in r['D']]} "
                  f"admissible_x={y['xs']} targets="
                  f"{ {x: y['targets'][x] for x in y['xs']} } "
                  f"tuples={y['total']} "
                  f"surviving_(x,s)_classes={len(y['classes'])}/"
                  f"{len(y['xs']) * 2 ** r['tau']} surviving_x={surv_x} "
                  f"surviving_s={len(surv_s)}/{2 ** r['tau']} "
                  f"a_tuples_per_class={per_class}")
            if y["classes"]:
                x, s, cnt, ex = y["classes"][0]
                print(f"    first_class y0={y0} x={x} "
                      f"s={''.join('+' if v==1 else '-' for v in s)} "
                      f"a_tuples={cnt} example_a={list(ex)}")
        # mutation (i): drop primary condition
        r_drop = analyse(t, primary=False)
        print(f"  mutation(i) drop-primary total_tuples={r_drop['total']} "
              f"(per y0: {[r_drop['y0'][y0]['total'] for y0 in Y0S]})")
        r["drop_total"] = r_drop["total"]
        # mutation (ii): x=1 mod 3, any U in mu_6, norm condition kept
        mut2 = 0; x1_admissible = 0
        for y0 in Y0S:
            y = r["y0"][y0]
            x1 = [x for x in range(MOD) if x % 3 == 1
                  and (x * x + x + 1) % MOD == y["prod_phi"]]
            x1_admissible += len(x1)
            # no admissible x => zero tuples for every U; count explicitly:
            opts = [[(a, a) for a in y["S"][d]]
                    + [(conj(a), a) for a in y["S"][d]] for d in r["D"]]
            dp = dp_products(opts) if all(y["S"][d] for d in r["D"]) else {}
            for x in x1:
                for u in UNITS.values():
                    mut2 += dp.get(mul(u, (x, MOD - 1)), (0, None))[0]
        print(f"  mutation(ii) x=1mod3 admissible_x_count={x1_admissible} "
              f"tuples_any_U={mut2}")
        r["mut2"] = mut2; r["x1_admissible"] = x1_admissible
        # mutation (iii): every surviving example reduces mod 3 correctly
        red_ok = True
        for y0 in Y0S:
            for x, s, cnt, ex in r["y0"][y0]["classes"]:
                p = (1, 0)
                for a, si in zip(ex, s):
                    assert a[0] % 3 == 2 and a[1] % 3 == 0  # primary
                    p = mul(p, a if si == 1 else conj(a))
                lhs3 = tuple(c % 3 for c in p)
                rhs = mul(UNITS[forced_U(r["tau"], x % 3)], (x, MOD - 1))
                rhs3 = tuple(c % 3 for c in rhs)
                red_ok &= (lhs3 == (pow(2, r["tau"], 3), 0) and lhs3 == rhs3
                           and p == rhs)
        print(f"  mutation(iii) surviving-example mod3 reduction: "
              f"{'OK' if red_ok else 'FAIL'}")
        r["red_ok"] = red_ok

    # independent brute-force cross-check at t=8 (tau=4)
    b8 = brute_total(8)
    print(f"\nbrute-force cross-check t=8: brute={b8} dp={results[8]['total']} "
          f"{'OK' if b8 == results[8]['total'] else 'FAIL'}")

    controls_ok = (table_ok and b8 == results[8]["total"]
                   and all(results[t]["drop_total"] > 0 for t in TS)
                   and all(results[t]["mut2"] == 0
                           and results[t]["x1_admissible"] == 0 for t in TS)
                   and all(results[t]["red_ok"] for t in TS))
    every_t = all(results[t]["total"] >= 1 for t in TS)
    zero_ts = [t for t in TS if results[t]["total"] == 0]
    print(f"\ncontrols_ok={controls_ok} every_t_has_tuple={every_t} "
          f"zero_t={zero_ts}")
    print("totals:", {t: results[t]["total"] for t in TS})
    if not controls_ok:
        print("RESULT batchQ_lambda4=0 verdict=VOID_controls_failed "
              "delta_paid=0")
        print("EXIT=1")
        return 1
    if every_t:
        print("RESULT batchQ_lambda4=1 verdict=DEAD_m16_1_lambda4 "
              "every_t>=1_tuple delta_paid=0")
    else:
        print(f"RESULT batchQ_lambda4=1 verdict=SURVIVES_zero_at_t={zero_ts} "
              "delta_paid=0")
    print("EXIT=0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
