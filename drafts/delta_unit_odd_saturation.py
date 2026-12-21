#!/usr/bin/env python3
"""Odd-prime unit saturation for the delta (GRH) problem ONLY.

Context (2026-12-21, one-problem swarm: delta_class/GRH).  The
Legendre phi test (drafts/delta_unit_legendre.py) already proves
delta_unit = 0 at t9/t12 (rank t, dunit_hi = 0), i.e. 2 does not
divide [U_true : U_comp] for the computed unit lattice.  The BDDF /
Miller explicit-formula route to delta_class <= B (B = 2 at the
tight fields t9, t12) has an analytic-signature cross-check: if
8 | I_gen (a missing (Z/2)^3 unramified extension), the class
number formula residue bookkeeping forces I_rel * I_unit >= 8.
delta_unit = 0 kills the 2-part of I_unit; this script kills the
small odd part: it certifies ell-saturation of the computed units
for ell in {3, 5, 7}, i.e. ell does not divide [U_true : U_comp]
on the free part.  Together: I_unit has no prime factor <= 7, so
an I_unit >= 9 explanation of a putative delta_class > 2 would
need a prime factor >= 11 (or 3^2 with 3-saturation failing --
excluded here), sharpening the detection protocol.  This pays
NOTHING toward delta_class itself; GRH labels unchanged.

Method (ell-th power residue symbols, exact, no CAS trust):
U_true / U_true^ell has F_ell-dimension t-1 (Dirichlet rank t-1;
torsion {+-1} is ell-divisible for odd ell, so a_0 = -1 is
dropped).  For a prime ideal p above a rational prime p with
p not dividing index [O_K : Z[z]], p not in S_fin, p not dividing
coefficient denominators (Dedekind: p <-> irreducible factor h of
g mod p, residue field F_p[z]/(h), norm N = p^deg h), and
ell | N - 1, the symbol a -> a^((N-1)/ell) mod h lands in mu_ell.
A combination prod a_i^e_i (i = 1..t-1) that is an ell-th power
in U_true is an ell-th power in K, hence has symbol 1 at every
such p.  So ker(computed -> U_true/U_true^ell) is contained in
ker(symbol matrix over F_ell), and

    rank_Fell(symbols) = t-1  =>  ell-saturated:
    no nontrivial combination is an ell-th power,
    ell does not divide the free-part unit index.

Discrete logs in mu_ell: zeta = first deterministic small element
raised to (N-1)/ell with exact order ell; log by enumerating
zeta^0..zeta^(ell-1).  Kept (p, h, log-vector) rows are the
certificate and are re-verified in-script (h | g mod p, h
irreducible, symbols recomputed, F_ell rank).  Prime search is
untrusted; only kept rows are evidence.

Controls per field/ell, same prime budget, formed exactly over Q:
  positive    a_1..a_{t-1}          expected rank t-1
  ellpower-one a_1 replaced by a_1^ell  expected rank t-2
  square-one  a_1 replaced by a_1^2  expected rank t-1
    (2 invertible mod ell: an ell-saturation test must NOT flag
    squaring -- that is the delta_unit/2-part test's job)
Any control off expectation = FAIL + stop.

Fields default t9, t12 (tightest slack B = 2, delta_unit = 0
already).  Provenance (a_0 = -1, exact norms +-1,
disc(g) = fieldDisc * index^2, exclusions) is asserted by
delta_unit_legendre.provenance_asserts before any row; loaders
are that module's pinned per-field loaders, not re-implemented.

Acceptance: RESULT line with per-field/ell ranks; missing RESULT
= failure even on EXIT:0.  Rank < t-1 is a partial statement only
(kernel combinations are candidates, never proof ell | index).
"""

from __future__ import annotations

import argparse
import sys
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import delta_unit_legendre as dul  # noqa: E402


def mu_ell_generator(h: list[int], p: int, ell: int) -> list[int]:
    """Deterministic primitive ell-th root of unity in F_p[z]/(h)."""
    n_norm = p ** (len(h) - 1)
    assert (n_norm - 1) % ell == 0
    exp = (n_norm - 1) // ell
    # Small deterministic candidates: constants, then z + c, z^2 + c...
    cands: list[list[int]] = [[c] for c in range(2, min(p, 50))]
    cands += [[c, 1] for c in range(0, min(p, 50))]
    cands += [[c, 0, 1] for c in range(0, min(p, 20))]
    for cand in cands:
        base = dul.fp_mod(cand, h, p)
        if not base:
            continue
        zeta = dul.fp_powmod(base, exp, h, p)
        if zeta != [1] and dul.fp_powmod(zeta, ell, h, p) == [1]:
            return zeta
    raise ArithmeticError(f"no mu_{ell} generator found p={p} h={h}")


def symbol_log(coeffs: list[Fraction], h: list[int], p: int,
               ell: int, zeta_powers: list[list[int]]) -> int:
    """Discrete log base zeta of a^((N-1)/ell) mod h; raise on 0."""
    a_mod = dul.fp_trim(
        [c.numerator % p * pow(c.denominator, -1, p) % p
         for c in coeffs], p)
    r = dul.fp_mod(a_mod, h, p)
    if not r:
        raise ArithmeticError(
            f"a = 0 mod prime ideal above p={p}, h={h}: aborting")
    n_norm = p ** (len(h) - 1)
    s = dul.fp_powmod(r, (n_norm - 1) // ell, h, p)
    for k, zk in enumerate(zeta_powers):
        if s == zk:
            return k
    raise ArithmeticError(
        f"symbol at p={p} h={h} ell={ell} not in mu_ell: {s}")


def fell_rank(rows: list[tuple[int, ...]], ell: int) -> int:
    basis: dict[int, list[int]] = {}
    rank = 0
    for row in rows:
        v = [x % ell for x in row]
        while any(v):
            pivot = next(i for i, x in enumerate(v) if x)
            if pivot in basis:
                factor = v[pivot] * pow(basis[pivot][pivot], -1, ell) % ell
                v = [(x - factor * y) % ell
                     for x, y in zip(v, basis[pivot])]
            else:
                basis[pivot] = v
                rank += 1
                break
    return rank


class Row:
    def __init__(self, p: int, h: list[int], logs: tuple[int, ...]):
        self.p, self.h, self.logs = p, h, logs


def compute_rows(spec, gens, ell: int, pmax: int, target_rank=None):
    """Greedy rank-increasing symbol rows over F_ell."""
    denom_primes = dul.denom_prime_divisors(gens)
    g = spec.g_coeffs()
    rows: list[Row] = []
    rank = 0
    last_scanned = 0
    for p in dul.primes_upto(pmax):
        if dul.prime_excluded(spec, p, denom_primes):
            continue
        last_scanned = p
        g_mod = dul.fp_trim([c % p for c in g], p)
        for h in dul.fp_factor_distinct(g_mod, p):
            n_norm = p ** (len(h) - 1)
            if (n_norm - 1) % ell != 0:
                continue
            zeta = mu_ell_generator(h, p, ell)
            zeta_powers = [[1]]
            for _ in range(1, ell):
                zeta_powers.append(
                    dul.fp_mod(dul.fp_mul(zeta_powers[-1], zeta, p), h, p))
            logs = tuple(symbol_log(gen, h, p, ell, zeta_powers)
                         for gen in gens)
            if fell_rank([r.logs for r in rows] + [logs], ell) > rank:
                rank += 1
                rows.append(Row(p, h, logs))
                if rank == (target_rank or len(gens)):
                    return rows, last_scanned
    return rows, last_scanned


def verify_rows(spec, gens, ell: int, rows: list[Row]) -> int:
    g = spec.g_coeffs()
    denom_primes = dul.denom_prime_divisors(gens)
    for row in rows:
        assert not dul.prime_excluded(spec, row.p, denom_primes)
        g_mod = dul.fp_trim([c % row.p for c in g], row.p)
        assert dul.fp_mod(g_mod, row.h, row.p) == []
        assert dul.fp_is_irreducible(row.h, row.p)
        zeta = mu_ell_generator(row.h, row.p, ell)
        zeta_powers = [[1]]
        for _ in range(1, ell):
            zeta_powers.append(dul.fp_mod(
                dul.fp_mul(zeta_powers[-1], zeta, row.p), row.h, row.p))
        logs = tuple(symbol_log(gen, row.h, row.p, ell, zeta_powers)
                     for gen in gens)
        assert logs == row.logs, f"symbol mismatch p={row.p}"
    return fell_rank([r.logs for r in rows], ell)


def control_gens(spec, control: str, ell: int):
    a = spec.coeffs[1:]  # drop a_0 = -1 (ell-divisible torsion)
    if control == "positive":
        return a
    if control == "ellpower-one":
        return [dul.rat_pow_mod_g(spec, a[0], ell)] + a[1:]
    if control == "square-one":
        return [dul.rat_pow_mod_g(spec, a[0], 2)] + a[1:]
    raise ValueError(control)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--fields", nargs="+", default=["t9", "t12"],
                    choices=sorted(dul.FIELDS))
    ap.add_argument("--ells", nargs="+", type=int, default=[3, 5, 7])
    ap.add_argument("--pmax", type=int, default=2000)
    args = ap.parse_args(argv)
    print(f"START delta_unit_odd_saturation fields={args.fields} "
          f"ells={args.ells} pmax={args.pmax}", flush=True)
    failures: list[str] = []
    summary: list[str] = []
    for name in args.fields:
        spec = dul.FIELDS[name]
        spec.load()
        norms = dul.provenance_asserts(spec)
        print(f"stage provenance field={name} t={spec.t} deg={spec.deg} "
              f"index={spec.index} norms={ [int(n) for n in norms] } "
              f"slack={spec.slack} source={spec.source}", flush=True)
        for ell in args.ells:
            for control, expected in (
                    ("positive", spec.t - 1),
                    ("ellpower-one", spec.t - 2),
                    ("square-one", spec.t - 1)):
                gens = control_gens(spec, control, ell)
                # ellpower-one: column 0 symbol is identically 0, so
                # rank <= cols-1 a priori; stop at that ceiling
                # instead of scanning the whole budget to re-prove it.
                rows, scanned = compute_rows(
                    spec, gens, ell, args.pmax, target_rank=expected)
                if control == "ellpower-one":
                    assert all(r.logs[0] == 0 for r in rows)
                rank = verify_rows(spec, gens, ell, rows)
                pmax_used = max((r.p for r in rows), default=0)
                status = "ok" if rank == expected else "FAIL"
                if rank != expected:
                    failures.append(
                        f"{name} ell={ell} {control} rank={rank} "
                        f"expected={expected}")
                print(f"stage field={name} ell={ell} control={control} "
                      f"rank={rank} expected={expected} cols={len(gens)} "
                      f"rows_kept={len(rows)} pmax_used={pmax_used} "
                      f"scanned_to={scanned} status={status}", flush=True)
                if control == "positive":
                    for r in rows:
                        print(f"row field={name} ell={ell} p={r.p} "
                              f"h={r.h} logs={list(r.logs)}", flush=True)
                    summary.append(
                        f"{name}:ell{ell}={rank}/{spec.t - 1}")
    if failures:
        print(f"RESULT delta_unit_odd_saturation FAIL "
              f"failures=\"{'; '.join(failures)}\" delta_paid=0")
        print("EXIT:1")
        return 1
    print(f"RESULT delta_unit_odd_saturation PASS "
          f"{' '.join(summary)} saturated_ells={args.ells} "
          f"unit_index_no_prime_factor_le_7=1 delta_unit=0_already "
          f"delta_class=open delta_paid=0 GRH_class=open")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

# Friction footer
# - Trouble: delta_unit = 0 (2-part) is quotable as "units done"
#   while the BDDF analytic-signature argument also needs the odd
#   part of I_unit bounded; conversely an odd-saturation rank is
#   quotable as delta progress while delta_class is untouched.
# - Rule: every result names ell, field, rank/(t-1), and travels
#   with delta_class=open / delta_paid=0; square-one control must
#   stay full rank (odd test must not flag the 2-part), ellpower-one
#   must drop exactly one rank, else FAIL + stop.
# - Measure: next delta artefact is a gate log (certify/BDDF prime
#   reduction) citing I_unit prime factors > 7 as detection input,
#   0 new unit-saturation sheets.
