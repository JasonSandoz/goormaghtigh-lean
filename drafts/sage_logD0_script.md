# Ready script: Sage log-D0 + A(2) gate, t=13 (g=12), p=3

Date: 2026-12-19. Swarm 5/10, disjoint scope: this file only.
No Lean/git/heavy CAS run by author; `--self-test` below is
pure Python and was run light. Uncommitted (both-walls rule).

Standalone script (extract between SCRIPT-BEGIN/END to
`drafts/sage_logD0_t13.py`). It does Stage 1 only: Coleman
log of `D0=[(0,0)-inf]`, primitive kernel rows (dim 23),
`A_full(2) mod 3` + `A_hol(2) mod 3` screen, saturation
guards. No endpoint/P* integral (S-centred gate needs none).
Pass = necessary-not-sufficient (true Ann intersection is
Stage 2); all-zero + guards green = definitive gate failure.
Notation pins: `g_t=4R_{2t}-3=W^2`, `W=2x+1`, basis
`omega_i=y^i dy/W`, `i<2g`, `A_full=sum_{i<2g} a_i 2^i`,
`A_hol=sum_{i<g} a_i 2^i`; root `r_13=448697 mod 3^12`,
`g_13'(r) mod 9 = 7` (asserted in-script, not trusted).

Run (serialized CAS slot, one heavy job at a time):

```
python3 drafts/sage_logD0_t13.py --self-test
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  ~/miniforge3/envs/sage/bin/python drafts/sage_logD0_t13.py \
  --t 13 --prec 10 --guard 8 \
  --out drafts/coleman_t13_p3_logD0_export.json \
  > drafts/sage_20261219_t13_logD0_prec10.log 2>&1; echo EXIT:$?
```

Prec-15 confirm only on pass/ambiguity, same command with
`--prec 15` and `prec15` in log/out names; require same
kernel_dim, row_span_rank_mod3, A(2) pass pattern.
Acceptance: exit 0, kernel_dim=23, ortho_mod_ok, root
asserts, gate_row named in JSON (cite path:gate_row, never
bare row index). Timeout = recorded result, no silent rerun.

```python
# SCRIPT-BEGIN
#!/usr/bin/env python3
"""Sage log-D0 + primitive-row A(2) gate screen (Stage 1).

Curve C_t: x^2+x = f_t(y), f_t = y+...+y^(2t-1), W=2x+1,
W^2 = g_t(y) = 4 f_t(y)+1, genus g=t-1, p=3, Branch B endgame
disk y=2 mod 3. Computes Coleman log of D0=[(0,0)-inf] via
conjugate pair (0,-1)->(0,0) halved, primitive annihilator
kernel rows, A_full(2)/A_hol(2) mod 3 screen. No endpoint
integral. Sage traps pinned: change_ring base-change first,
monic model u=4X, W=4^t V, variable "x", 2g basis,
omega_i = 2*4^(i+1-t) * Sage basis_i.
Credit: Gemini (Google) Neon High, theorem guidance.
"""
import argparse, json, sys, time
from fractions import Fraction

ROOTS = {7: 55487, 13: 448697, 19: 467336}      # mod 3^12
GPRIME_MOD9 = {7: 1, 13: 7, 19: 4}

def g_val(t, y, mod):
    return (4 * sum(pow(y, i, mod) for i in range(1, 2 * t)) + 1) % mod

def g_deriv(t, y, mod):
    return (4 * sum(i * pow(y, i - 1, mod)
                    for i in range(1, 2 * t))) % mod

def hensel_root(t, digits=12):
    r, mod = 2, 3
    assert g_val(t, r, 3) == 0
    for _ in range(1, digits):
        mod *= 3
        r = next(c for c in (r + j * (mod // 3) for j in range(3))
                 if g_val(t, c, mod) == 0)
    assert g_val(t, r, mod) == 0
    assert g_deriv(t, r, 3) != 0
    return r

def monic_coeffs(t):
    d = 2 * t - 1
    return [Fraction(1, 4 ** (d + 1))] + \
           [Fraction(4) ** (i - d) for i in range(1, d + 1)]

def omega_factor(t, i):
    return Fraction(2) * Fraction(4) ** (i + 1 - t)

def a2_screen(rows, g):
    out = []
    for a in rows:
        out.append({
            "A_full_mod3": sum(a[i] * 2 ** i
                               for i in range(2 * g)) % 3,
            "A_hol_mod3": sum(a[i] * 2 ** i
                              for i in range(g)) % 3,
            "primitive_ok": any(c % 3 != 0 for c in a)})
    return out

def rank_mod3(rows):
    rows = [[c % 3 for c in r] for r in rows if any(c % 3 for c in r)]
    rank = 0
    if not rows:
        return 0
    for col in range(len(rows[0])):
        piv = next((i for i in range(rank, len(rows))
                    if rows[i][col] % 3), None)
        if piv is None:
            continue
        rows[rank], rows[piv] = rows[piv], rows[rank]
        inv = 1 if rows[rank][col] % 3 == 1 else 2
        rows[rank] = [(c * inv) % 3 for c in rows[rank]]
        for i in range(len(rows)):
            if i != rank and rows[i][col] % 3:
                f = rows[i][col] % 3
                rows[i] = [(rows[i][j] - f * rows[rank][j]) % 3
                           for j in range(len(rows[0]))]
        rank += 1
    return rank

def find_minor(rows, ncols, mod):
    for i in range(len(rows)):
        for j in range(i + 1, len(rows)):
            for a in range(ncols):
                for b in range(a + 1, ncols):
                    d = rows[i][a] * rows[j][b] - rows[i][b] * rows[j][a]
                    if d % 3 != 0:
                        return {"rows": [i, j], "cols": [a, b],
                                "det_mod": d % mod}
    return None

def self_test():
    for t in (7, 13, 19):
        r = hensel_root(t)
        assert r == ROOTS[t], (t, r)
        assert g_deriv(t, r, 9) == GPRIME_MOD9[t], t
        coeffs = monic_coeffs(t)
        assert coeffs[-1] == 1 and len(coeffs) == 2 * t
        for (u, v) in ((0, 0), (0, -1)):
            X, V = Fraction(u, 4), Fraction(2 * v + 1, 4 ** t)
            assert V * V == sum(coeffs[i] * X ** i
                                for i in range(len(coeffs)))
        for i in range(2 * (t - 1)):
            fr = omega_factor(t, i)
            assert fr.numerator % 3 and fr.denominator % 3
    toy = a2_screen([[1] + [0] * 23, [0, 1] + [0] * 22,
                     [3] + [0] * 23], 12)
    assert [d["A_full_mod3"] for d in toy] == [1, 2, 0]
    assert [d["primitive_ok"] for d in toy] == [True, True, False]
    assert rank_mod3([[1, 0], [0, 1], [1, 1]]) == 2
    assert find_minor([[1, 0], [0, 1]], 2, 9)["det_mod"] == 1
    print("self-test: roots, monic model, omega units, "
          "A(2) screen, rank, minor all OK")
    print("RESULT exit=0 self_test=1")
    return 0

def padic_to_int_mod(a, prec):
    if a.valuation() < 0:
        return None
    try:
        return int(a.lift()) % (3 ** prec)
    except Exception:
        return int(a) % (3 ** prec)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--t", type=int, default=13)
    ap.add_argument("--prec", type=int, default=10)
    ap.add_argument("--guard", type=int, default=8)
    ap.add_argument("--out", default=None)
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    t_start = time.time()
    if args.self_test:
        return self_test()
    t, p = args.t, 3
    g, nbasis = t - 1, 2 * (t - 1)
    prec_int = args.prec + args.guard
    r = hensel_root(t)
    if t in ROOTS:
        assert r == ROOTS[t] and g_deriv(t, r, 9) == GPRIME_MOD9[t]
    print(f"t={t} genus={g} p=3 root_mod_3_12={r} "
          f"gprime_mod9={g_deriv(t, r, 9)} prec={args.prec}")
    try:
        from sage.all import (HyperellipticCurve, Matrix,
                              PolynomialRing, QQ, Qp)
        from sage.version import version as sage_version
    except ImportError as e:
        print(f"Sage missing: {e} (env bin/ on PATH? gap?)")
        print("RESULT exit=2 sage=missing")
        return 2
    print("sage_version:", sage_version)
    R = PolynomialRing(QQ, "x")
    x = R.gen()
    coeffs = monic_coeffs(t)
    f_monic = sum(QQ(c.numerator) / QQ(c.denominator) * x ** i
                  for i, c in enumerate(coeffs))
    H = HyperellipticCurve(f_monic)
    assert H.genus() == g and f_monic.is_monic()
    K = Qp(p, prec_int)
    HK = H.change_ring(K)
    def sage_point(u, v):
        return HK(K(u) / 4, K(2 * v + 1) / K(4) ** t)
    try:
        raw = list(HK.coleman_integrals_on_basis(
            sage_point(0, -1), sage_point(0, 0)))
    except Exception as e:
        print(f"coleman failed: {type(e).__name__}: {e}")
        print("RESULT exit=1 gate=coleman_endpoint")
        return 1
    assert len(raw) == nbasis
    row = [K(omega_factor(t, i).numerator)
           / K(omega_factor(t, i).denominator) * raw[i] / 2
           for i in range(nbasis)]
    vals = [a.valuation() for a in row]
    print("log D0 valuations:", vals)
    if all(v >= prec_int - 1 for v in vals):
        print("RESULT exit=1 gate=log_zero")
        return 1
    mv = min(vals)
    log_row = [a / (p ** mv) for a in row]
    M = Matrix(K, 1, nbasis, log_row)
    rows = []
    for vec in M.right_kernel().basis():
        mvr = min(a.valuation() for a in vec)
        vec = [a / (p ** mvr) for a in vec]
        rows.append([padic_to_int_mod(a, args.prec) for a in vec])
    mod = p ** args.prec
    log_mod = [padic_to_int_mod(a, args.prec) for a in log_row]
    screen = a2_screen([[c or 0 for c in r_] for r_ in rows], g)
    gate_idx = next((i for i, d in enumerate(screen)
                     if d["A_full_mod3"] != 0), -1)
    result = {
        "t": t, "p": p, "genus": g, "nbasis": nbasis,
        "prec": args.prec, "guard": args.guard,
        "sage_version": str(sage_version),
        "basis": "omega_i=y^i dy/W i=0..2g-1; factor 2*4^(i+1-t)",
        "root_mod_3_12": r, "gprime_mod9": g_deriv(t, r, 9),
        "log_matrix_mod": [log_mod],
        "log_valuations": [[int(v) for v in vals]],
        "log_scaling_exponents": [int(mv)],
        "kernel_dim": len(rows),
        "annihilator_rows_mod": rows,
        "a2_screen": screen,
        "A_full_pass_rows": sum(d["A_full_mod3"] != 0
                                for d in screen),
        "A_hol_pass_rows": sum(d["A_hol_mod3"] != 0
                               for d in screen),
        "A_full_functional_zero_on_kernel_mod3":
            all(d["A_full_mod3"] == 0 for d in screen),
        "gate_row": ({"index": gate_idx,
                      "coeffs_mod": rows[gate_idx],
                      **screen[gate_idx]}
                     if gate_idx >= 0 else None),
        "row_span_rank_mod3": rank_mod3(
            [[c or 0 for c in r_] for r_ in rows]),
        "minor": find_minor([[c or 0 for c in r_] for r_ in rows],
                            nbasis, mod),
        "ortho_mod_ok": all(
            sum(r_[i] * log_mod[i] for i in range(nbasis)) % mod == 0
            for r_ in rows
            if all(c is not None for c in r_ + log_mod)),
        "provenance": "Stage-1 D0-only screen; pass is "
                      "necessary-not-sufficient pending true-Ann "
                      "intersection; saturation NOT certified",
    }
    out = args.out or f"drafts/coleman_t{t}_p3_logD0_export.json"
    with open(out, "w") as fh:
        json.dump(result, fh, indent=2)
    print("wrote", out)
    print(f"RESULT exit=0 t={t} p=3 log_only=1 "
          f"kernel_dim={len(rows)} "
          f"A_full_pass_rows={result['A_full_pass_rows']} "
          f"A_hol_pass_rows={result['A_hol_pass_rows']} "
          f"gate_row={gate_idx} prec={args.prec} "
          f"elapsed={time.time() - t_start:.2f}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
# SCRIPT-END
```

## Friction footer

- Trouble: plan existed (`sage_logD0_t13_t19_plan.md`) but
  no runnable artifact; general script's only full mode pays
  for and crashes in the P* endpoint the gate never consumes.
- Rule: gate screens ship as standalone log-only scripts
  with root/A(2) asserts in `--self-test`, RESULT on every
  exit path, saturation guards exported — before CAS queueing.
- Guessed: prec 10 / timeout 1800 extrapolated from C7, no
  g=12 timing anchor; stated as cap with recorded expiry.
