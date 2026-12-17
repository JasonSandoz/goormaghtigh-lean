"""Demo 4 -- Modular-sieve quotient prune in Diophantine search.

Search: repunit squares R_M(a) = 1 + a + ... + a^(M-1) = square,
a in [2, A], M in [3, 12]. Quotient prune: if R_M(a) is a square then
R_M(a) mod q must be a quadratic residue mod q for every prime q.
R_M(a) mod q depends only on a mod q, so precompute tiny pass-tables
pass[q][M][a mod q] once; per candidate do table lookups (short-circuit)
and run the exact big-integer isqrt check only for survivors.

Methods, identical solution sets asserted:
  A brute exact   : pow + isqrt for every candidate
  B quotient sieve: table lookups first, exact only for survivors
  C naive sieve   : recompute R_M(a) mod q by looping per candidate
                    (included as an honest negative control: in pure
                    Python its per-candidate loop overhead can exceed
                    the C-implemented exact check it is trying to save;
                    the quotient only pays when the quotient check is
                    genuinely cheaper than the exact check)

Known solutions in range include R_5(3)=121=11^2 and R_4(7)=400=20^2.
This is a finite search, not a classification theorem.
"""
from __future__ import annotations

import math

from common import timed

A = 20000
MS = list(range(3, 13))
PRIMES = [7, 11, 13, 17, 19, 23]


def repunit(a, M):
    return (a ** M - 1) // (a - 1)


def exact_check(a, M):
    v = repunit(a, M)
    r = math.isqrt(v)
    return r if r * r == v else None


def brute():
    sols, exact = [], 0
    for a in range(2, A + 1):
        for M in MS:
            exact += 1
            v = (a ** M - 1) // (a - 1)
            r = math.isqrt(v)
            if r * r == v:
                sols.append((a, M, r))
    return sols, exact


def _pass_tables():
    """pass[q][M] = bytearray over a mod q: is R_M(a) a QR mod q?"""
    tables = {}
    for q in PRIMES:
        qr = {(i * i) % q for i in range(q)}
        tables[q] = {}
        for M in MS:
            tab = bytearray(q)
            for a in range(q):
                s, p = 1, a % q
                for _ in range(M - 1):
                    s += p
                    p = p * a % q
                tab[a] = (s % q) in qr
            tables[q][M] = tab
    return tables


TABLES = _pass_tables()


def sieve_table():
    # Unrolled table lookups with short-circuit (a generator/all() version
    # measured ~1.0x vs brute despite pruning 93.8% of exact checks --
    # per-candidate Python overhead is the whole game here).
    sols, exact = [], 0
    for M in MS:
        t7, t11, t13 = TABLES[7][M], TABLES[11][M], TABLES[13][M]
        t17, t19, t23 = TABLES[17][M], TABLES[19][M], TABLES[23][M]
        for a in range(2, A + 1):
            if (t7[a % 7] and t11[a % 11] and t13[a % 13]
                    and t17[a % 17] and t19[a % 19] and t23[a % 23]):
                exact += 1
                v = (a ** M - 1) // (a - 1)
                r = math.isqrt(v)
                if r * r == v:
                    sols.append((a, M, r))
    sols.sort()
    return sols, exact


def sieve_naive():
    qr = {q: {(i * i) % q for i in range(q)} for q in PRIMES}
    sols, exact = [], 0
    for a in range(2, A + 1):
        for M in MS:
            ok = True
            for q in PRIMES:
                s, p = 1, a % q
                for _ in range(M - 1):
                    s += p
                    p = p * a % q
                if s % q not in qr[q]:
                    ok = False
                    break
            if ok:
                exact += 1
                r = exact_check(a, M)
                if r is not None:
                    sols.append((a, M, r))
    return sols, exact


def run():
    (sols_a, exact_a), t_a = timed(brute, repeats=3)
    (sols_b, exact_b), t_b = timed(sieve_table, repeats=3)
    (sols_c, exact_c), t_c = timed(sieve_naive, repeats=1)
    assert sols_a == sols_b == sols_c, "solution sets differ!"
    candidates = (A - 1) * len(MS)
    result = {
        "demo": "4_modular_sieve_repunit_squares",
        "a_range": [2, A], "M_range": [MS[0], MS[-1]],
        "candidates": candidates, "primes": PRIMES,
        "solutions": [list(s) for s in sols_a],
        "exact_checks_brute": exact_a, "exact_checks_sieve": exact_b,
        "exact_checks_pruned_pct": round(100 * (1 - exact_b / exact_a), 2),
        "median_s_brute": round(t_a, 4),
        "median_s_sieve_table": round(t_b, 4),
        "s_naive_sieve_1run": round(t_c, 4),
        "speedup_table_vs_brute": round(t_a / t_b, 2),
        "note": "Naive per-candidate modular loop (C) is the negative "
                "control: quotient prune pays only if quotient check is "
                "cheaper than exact check in the same implementation tier.",
    }
    print(f"[4] Modular sieve, repunit squares a<={A}, M=3..12: "
          f"{candidates} candidates, solutions={sols_a}")
    print(f"    exact checks {exact_a} -> {exact_b} "
          f"({result['exact_checks_pruned_pct']}% pruned); "
          f"brute {t_a*1e3:.1f} ms, table-sieve {t_b*1e3:.1f} ms "
          f"({result['speedup_table_vs_brute']}x), "
          f"naive-sieve {t_c*1e3:.1f} ms (1 run)")
    return result


if __name__ == "__main__":
    run()
