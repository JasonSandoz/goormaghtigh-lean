#!/usr/bin/env python3
"""lane129-9 mirror: closed_small_t finite slice + field audit checks.

Mirrors drafts/lane129_9_assembly.lean `finite_kill_small_t` exactly:
  forall k < 524, forall t in [3,4,5], exists p in PRIMES,
    forall r < p, (r*r+3) % p != (4 * geomMod (2004+4*k) p (2*t)) % p
where geomMod y p n = sum_{i<n} y^i mod p (append recursion in Lean;
closed form here, cross-checked against the recursion on samples).

Also: mutation checks (each must FAIL coverage, else the shard is
not load-bearing as stated) and a BridgeInputs field-list parse of
the canonical bridge at current head.
No Lean run. RESULT+EXIT printed.
"""
import re
import sys
from pathlib import Path

PRIMES = [11, 17, 23, 53, 67, 79, 83]
KMAX = 524          # y = 2004 + 4k, k < 524  <=>  2000 < y <= 4096, 4 | y
TS = [3, 4, 5]


def geom_mod_rec(y, p, n):
    """Lean geomMod, verbatim recursion."""
    if n == 0:
        return 0
    return (geom_mod_rec(y, p, n - 1) + pow(y, n - 1, p)) % p


def geom_mod(y, p, n):
    return sum(pow(y, i, p) for i in range(n)) % p


def killed(y, t, primes):
    for p in primes:
        sq = {(r * r + 3) % p for r in range(p)}
        if (4 * geom_mod(y, p, 2 * t)) % p not in sq:
            return p
    return None


def uncovered(kmax, ts, primes, y0=2004, step=4):
    return [(y0 + step * k, t)
            for k in range(kmax) for t in ts
            if killed(y0 + step * k, t, primes) is None]


def main():
    ok = True

    # geomMod recursion == closed form (sample, incl. shard corners)
    for y in (2004, 2836, 3652, 4096):
        for p in PRIMES:
            for t in TS:
                assert geom_mod_rec(y, p, 2 * t) == geom_mod(y, p, 2 * t)
    print("geomMod_rec_eq_closed_form=1 samples=84")

    # main coverage: exactly the Lean decide statement
    cases = [(2004 + 4 * k, t) for k in range(KMAX) for t in TS]
    unc = uncovered(KMAX, TS, PRIMES)
    used = {}
    for y, t in cases:
        p = killed(y, t, PRIMES)
        if p is not None:
            used[p] = used.get(p, 0) + 1
    print(f"cases={len(cases)} uncovered={len(unc)} "
          f"first_kill_counts={dict(sorted(used.items()))}")
    ok &= (len(unc) == 0)

    # domain arithmetic mirror: k<524 <=> 2000<y<=4096, 4|y, y=2004+4k
    ys = [2004 + 4 * k for k in range(KMAX)]
    assert ys[0] == 2004 and ys[-1] == 4096 and len(set(ys)) == KMAX
    assert all(2000 < y <= 4096 and y % 4 == 0 for y in ys)
    assert [y for y in range(2001, 4097) if y % 4 == 0] == ys
    print("domain_bijection=1 y_range=2004..4096_step4")

    # mutations: every one must leave uncovered cases (load-bearing)
    muts = {}
    for p in PRIMES:  # drop each prime
        muts[f"drop_p{p}"] = uncovered(KMAX, TS, [q for q in PRIMES if q != p])
    # bound headroom is real but capped: same primes cover k<604
    # (y<=4416); k<605 includes first uncovered (4420, t=4).  4096
    # kept as canonical bound (curve_B_small/log-split precedent,
    # cheaper decide); extension to 4416 not taken.
    assert uncovered(604, TS, PRIMES) == []
    print("bound_headroom k<604_y<=4416 uncovered=0 (not taken)")
    muts["kmax_605_incl_y4420"] = uncovered(605, TS, PRIMES)
    muts["t_add_6"] = uncovered(KMAX, [3, 4, 5, 6], PRIMES)
    muts["y0_2002_mod4_eq_2"] = uncovered(KMAX, TS, PRIMES, y0=2002)
    muts["step2_odd_y"] = uncovered(KMAX, TS, PRIMES, y0=2005, step=2)
    # wrong exponent: R_{2t-1} instead of R_{2t} (mirror-only variant)
    muts["exp_2t_minus_1"] = [
        (y, t) for y, t in cases
        if all((4 * geom_mod(y, p, 2 * t - 1)) % p
               in {(r * r + 3) % p for r in range(p)} for p in PRIMES)]
    # wrong constant: r^2+1 instead of r^2+3
    muts["const_1_not_3"] = [
        (y, t) for y, t in cases
        if all((4 * geom_mod(y, p, 2 * t)) % p
               in {(r * r + 1) % p for r in range(p)} for p in PRIMES)]
    for name, u in muts.items():
        print(f"mutation {name}: uncovered={len(u)}"
              + (f" first={u[0]}" if u else ""))
        ok &= (len(u) > 0)
    print(f"mutations={len(muts)} all_fail_coverage="
          f"{int(all(len(u) > 0 for u in muts.values()))}")

    # BridgeInputs field list at current head (canonical bridge parse)
    bridge = Path(__file__).with_name("..").resolve() / \
        "h2_spectral_bridge_full.lean"
    text = bridge.read_text()
    m = re.search(r"structure BridgeInputs where\n(.*?)\n\n/-!", text, re.S)
    assert m, "BridgeInputs block not found"
    fields = re.findall(r"^  ([a-zA-Z0-9_]+) :", m.group(1), re.M)
    print(f"bridge_fields={fields} count={len(fields)}")
    ok &= fields == ["hg", "closed_small_assembly", "pronic_large_t",
                      "closed_small_t", "curve_A", "curve_B"]

    # shard statement binding: Lean file carries same constants
    lean = Path(__file__).with_suffix(".lean").read_text()
    for token in ("k < 524", "[3, 4, 5]", "[11, 17, 23, 53, 67, 79, 83]",
                  "2004 + 4 * k", "decide +kernel",
                  "closed_small_t_shrunk", "4096 < s.y",
                  "s.y % 12 = 0 ∨ s.y % 12 = 8"):
        present = token in lean
        print(f"lean_token {token!r} present={int(present)}")
        ok &= present
    assert "sorry" not in lean and "admit" not in lean
    print("lean_sorry_admit=0")

    print(f"RESULT lane129_9_assembly mirror_ok={int(ok)} cases={len(cases)} "
          f"uncovered={len(unc)} primes={PRIMES} fields=6 closes=0 "
          f"delta_paid=t9_only promotions=0")
    print(f"EXIT:{0 if ok else 1}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
