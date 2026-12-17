"""Demo 1 -- Sign-lock quotient prune on a (synthetic) Pell orbit.

Pattern (the Dual-Number Sign Lock shape): in Z[sqrt(D)]/(D) the radical
squares to 0 -- a dual-number ring (Z/D)[delta]/(delta^2) -- so for
alpha_k = alpha_0 * eps^k, eps = T + W*sqrt(D), N(eps)=+1:

    U_k = Re(alpha_k)  ==  u_0 * T^k   (mod D)

Hence U_k == 2 (mod D) forces the cheap quotient condition
u_0 * T^k == 2 (mod D), checkable with one modular pow, before any exact
big-integer orbit computation. Here D = t^2-1, T = t, W = 1 (so
T^2 - D*W^2 = 1 exactly), u_0 in {2, D-2, 3, 5, 7, 11}, v_0 = 1.
These are SYNTHETIC classes illustrating the prune shape, not the actual
H2 Pell classes (norm condition N(alpha_0)=3y+1 is not imposed).

Three methods, identical survivor sets asserted:
  A exact-per-candidate : exact pair power (big ints, size O(k)) per (class,k)
  B quotient+exact      : quotient check first, exact only for survivors
  C modular recurrence  : step the pair mod D (honest baseline -- for a
                          purely modular target this is cheapest of all;
                          the quotient's value is class-level kill / parity
                          lock without stepping, and pruning when the exact
                          check is not modular, e.g. U_k = 2*y^t exactly)
"""
from __future__ import annotations

from common import timed

K = 800
CLASSES = []
for _t in range(4, 14):
    _D = _t * _t - 1
    for _u0 in (2, _D - 2, 3, 5, 7, 11):
        CLASSES.append((_D, _t, 1, _u0, 1))  # D, T, W, u0, v0


def pair_pow(u0, v0, T, W, D, k):
    """Exact (U,V) with U+V*sqrt(D) = (u0+v0*sqrt(D))*(T+W*sqrt(D))^k."""
    ru, rv = 1, 0
    bu, bv = T, W
    while k:
        if k & 1:
            ru, rv = ru * bu + rv * bv * D, ru * bv + rv * bu
        k >>= 1
        if k:
            bu, bv = bu * bu + bv * bv * D, 2 * bu * bv
    return u0 * ru + v0 * rv * D, u0 * rv + v0 * ru


def method_exact():
    out, exact_checks = [], 0
    for D, T, W, u0, v0 in CLASSES:
        for k in range(K):
            exact_checks += 1
            if pair_pow(u0, v0, T, W, D, k)[0] % D == 2:
                out.append((D, u0, k))
    return out, exact_checks


def method_quotient():
    out, exact_checks, quotient_checks = [], 0, 0
    for D, T, W, u0, v0 in CLASSES:
        for k in range(K):
            quotient_checks += 1
            if u0 * pow(T, k, D) % D != 2:
                continue  # pruned in the quotient ring, no exact work
            exact_checks += 1
            if pair_pow(u0, v0, T, W, D, k)[0] % D == 2:
                out.append((D, u0, k))
    return out, exact_checks, quotient_checks


def method_mod_recurrence():
    out = []
    for D, T, W, u0, v0 in CLASSES:
        U, V = u0 % D, v0 % D
        for k in range(K):
            if U == 2:
                out.append((D, u0, k))
            U, V = (U * T + V * W * D) % D, (U * W + V * T) % D
    return out


def run():
    (exact_out, exact_n), t_exact = timed(method_exact, repeats=3)
    (quot_out, quot_exact_n, quot_n), t_quot = timed(method_quotient, repeats=3)
    mod_out, t_mod = timed(method_mod_recurrence, repeats=3)
    assert exact_out == quot_out == mod_out, "survivor sets differ!"
    candidates = len(CLASSES) * K
    killed_classes = sum(
        1 for D, T, W, u0, v0 in CLASSES
        if all(u0 * pow(T, k, D) % D != 2 for k in (0, 1)))
    # T^2 == 1 (mod D), so k=0,1 decide the whole class: parity lock/kill.
    result = {
        "demo": "1_signlock_pell_orbit",
        "classes": len(CLASSES), "K_per_class": K, "candidates": candidates,
        "survivors": len(exact_out),
        "classes_killed_by_quotient_at_k01": killed_classes,
        "exact_checks_A": exact_n, "exact_checks_B_quotient": quot_exact_n,
        "exact_checks_pruned_pct": round(100 * (1 - quot_exact_n / exact_n), 2),
        "median_s_A_exact": round(t_exact, 4),
        "median_s_B_quotient": round(t_quot, 4),
        "median_s_C_mod_recurrence": round(t_mod, 4),
        "speedup_B_vs_A": round(t_exact / t_quot, 2),
        "note": "C (modular recurrence) is fastest for a purely modular "
                "target; quotient wins vs per-candidate exact verification "
                "and kills whole classes from k=0,1 alone.",
    }
    print(f"[1] Pell-orbit sign-lock prune: {candidates} candidates "
          f"({len(CLASSES)} synthetic classes x K={K}), survivors={len(exact_out)}, "
          f"classes killed at k=0,1: {killed_classes}/{len(CLASSES)}")
    print(f"    exact checks {exact_n} -> {quot_exact_n} "
          f"({result['exact_checks_pruned_pct']}% pruned); "
          f"A exact {t_exact*1e3:.1f} ms, B quotient {t_quot*1e3:.1f} ms "
          f"({result['speedup_B_vs_A']}x), C mod-recurrence {t_mod*1e3:.1f} ms "
          f"(fastest -- honest baseline)")
    return result


if __name__ == "__main__":
    run()
