# swarm116 C19 non-monic a=2 lane A — exact minimal-edit spec

Read-only audit 2026-12-21; this note is the only write. No script
edit/execution/git/Lean/GHA/CAS by author. Implements §4 of
`swarm116_c19_a2_laneA_verify.md` against
`drafts/crack99_nonmonic_a2.py` as read (493 lines,
sha256 `5a9d52b8692ef43157bcb8822660eecc847d28f0eb51fea612ed2f117f397397`;
if the hash differs at dispatch, re-anchor hunks by the quoted
strings, do not apply line numbers blind). Specs:
`swarm116_c19_nonmonic_a2_spec.md`,
`swarm116_nonmonic_controls_spec.md`. Edit that one file in place;
do not fork, do not touch dependencies
(`orbit_coords/crack19/crack33/mumford_gap.py`). Ceilings whole:
span 5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7, GRH=1,
delta_paid=0, closes=0. Nothing here closes C19/H2 either way.

## 0. Hunk map (apply in order; anchors are pre-edit)

| hunk | anchor | change |
|---|---|---|
| H1 | docstring ll.2,21–27,55–82 | retitle lane A; lane-B RESULT preserved verbatim; lane-A placeholder |
| H2 | l.96 import | add `norm_in_algebra, is_square_int` |
| H3 | ll.104–107 constants | prime literals, per-degree counts, banked-lane-B citation |
| H4 | `root_screen_rows` l.157, `norm_screen` l.186 | optional `primes=` parameter (defaults unchanged) |
| H5 | after `is_square_fraction` l.245 | helpers `beta_poly`, `res_frac`, `exact_divides` |
| H6 | `main` cells ll.268–286 | lane-A cells + optional single-cell argv + count asserts |
| H7 | controls ll.288–352 | wholesale replacement (§3 code) |
| H8 | search loop ll.354–457 | guard, survivor stop, dense branch deleted, ramified/hit classification + hit record |
| H9 | ll.458–493 | RESULT/friction replacement (§5 template) |

Unchanged: `assignments`, `root_screen_sparse`, `brute_pass`,
`det_fraction`, `norm_fraction`, `is_square_fraction`,
`sqrt_numeric`, screen/exact machinery, seed `20261221`.

## 1. H1–H5 (small hunks, exact)

H1: line 2 `lane B` → `lane A (lane B banked below)`. Replace
ll.21–27 (cells executed…deferred) with lane A
`A: m=13..18, w=1..6, 79,488,304`, order m↑ then w↑, single-cell
argv form, uncovered shapes unchanged. Keep ll.55–82 (lane-B
result + RESULT) **byte-verbatim**, prefixed by one line
`Banked lane B (do not overwrite):`. Append after it, still in
docstring: `Lane A result: NOT YET RUN at edit time — main
appends the lane-A RESULT here after the run; kill_K2a quotable
only folded with banked lane B above.` Post-run main replaces
that placeholder with the actual RESULT + elapsed; never edits
the lane-B block.

H2: `from mumford_gap import remainder_mod_monic, mul_mod_monic`
→ add `, norm_in_algebra, is_square_int`.

H3: after `TIME_BUDGET = 270.0` add

```python
ROOT_PRIMES_LITERAL = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41,
    43, 47, 53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES_LITERAL = [101, 103, 107, 109, 113, 127, 131, 137,
    139, 149]
LANE_A_PER_DEGREE = {13: 3741026, 14: 5971630, 15: 9157682,
    16: 13577438, 17: 19558530, 18: 27481998}
BANKED_LANE_B_KILL = 1  # header RESULT: tested=49831520
# hits=0 unresolved=0 deferred=[] kill_laneB_cells_as_producer=1
```

H4: `def root_screen_rows(m, coeffs, lc=2, primes=ROOT_PRIMES):`
with loop `for p in primes:`; `def norm_screen(m, coeffs,
primes=NORM_PRIMES):` likewise. Search call sites unchanged;
controls pass one-prime lists (per-prime booleans, controls §1.2/1.3
literal, closing the conjunction-only deviation).

H5 helpers (after `is_square_fraction`):

```python
def beta_poly(U, a):
    """(-1)^m * a * z^m * revU(z), integer coeff list."""
    m = len(U) - 1
    return [0] * m + [(-1) ** m * a * c for c in reversed(U)]

def res_frac(a, b):
    """Exact resultant over Q as Fraction (sympy PRS)."""
    from sympy import Poly, symbols, resultant
    y = symbols('y')
    r = resultant(Poly(sum(c * y ** i for i, c in enumerate(a)),
                       y, domain='QQ'),
                  Poly(sum(c * y ** i for i, c in enumerate(b)),
                       y, domain='QQ'), y)
    return Fraction(int(r.p), int(r.q))

def exact_divides(U, v):
    """U | v^2 - f_19 over Q, U possibly non-monic."""
    sq = [Fraction(0)] * (2 * len(v) - 1)
    for i, x in enumerate(v):
        for j, z in enumerate(v):
            sq[i + j] += Fraction(x) * Fraction(z)
    f = [1] + [4] * 37
    diff = sq + [Fraction(0)] * max(0, len(f) - len(sq))
    for i, c in enumerate(f):
        diff[i] -= c
    return all(x == 0 for x in crack19.poly_mod_frac(diff, U))
```

(`crack19.poly_mod_frac` divides by general leading coeff;
`crack33.poly_mod_monic` must not be used on `U`.)

## 2. H6 — cells, argv, counts (replaces ll.268–286)

```python
    single = None
    if len(sys.argv) == 3:
        single = (int(sys.argv[1]), int(sys.argv[2]))
        assert 13 <= single[0] <= 18 and 1 <= single[1] <= 6, single
    elif len(sys.argv) != 1:
        print('usage: crack99_nonmonic_a2.py [m w]  '
              '13<=m<=18 1<=w<=6'); return 2
    cells = [('A', m, w, box_count(m, w))
             for m in range(13, 19) for w in range(1, 7)]
    assert sum(c[3] for c in cells) == 79488304
    for m, tot_m in LANE_A_PER_DEGREE.items():
        assert sum(c[3] for c in cells if c[1] == m) == tot_m, m
    if single:
        cells = [c for c in cells if (c[1], c[2]) == single]
    total = sum(c[3] for c in cells)
    print(f'price laneA={total} single_cell={single} '
          f'interpreter={sys.executable} '
          f'python={sys.version.split()[0]}', flush=True)
```

Delete
the C0/C/B construction, `lane_a` assert and its print. Controls
run identically in single-cell mode (K2c per invocation);
single-cell RESULT can never claim kill (H9).

## 3. H7 — controls replacement (ll.288–352, wholesale)

Assert messages carry the `CONTROLn` tag; any failure = traceback,
nonzero exit, no RESULT (gating identical to controls-spec §0
FAIL line). Print one `CONTROL n PASS …` line per control.
`sl, base_local, base_kernel = crack33.build_base(T)` and
`cfg = crack33.SLICES[T]` stay before this block.

```python
    # CONTROL 1: planted scaled knowns
    planted = [  # name, U=2u, v, expected kernel coords or None=D0
        ('D14', [2, -2, 2, -2, 2, -2, 2], [1, 0, 2, 0, 2],
         [1, 1, 0, 1, 0, 0]),
        ('crack20', [-2, 0, 0, 0, 0, 0, -2, 2],
         [-29, -24, -18, -14, -10, -8, -34], [1, 1, 1, 1, 1, 1]),
        ('D0', [0, 2], [1], None)]
    mutation_pairs = []
    for name, U, v_tab, coords in planted:
        m, lower = len(U) - 1, U[:-1]
        assert not (U[0] != 0 and any(c % 2 for c in lower)), \
            ('CONTROL1 disjoint', name)
        row = np.array([lower], dtype=np.int8)
        assert all(len(root_screen_rows(m, row, lc=2, primes=[p])) == 1
                   for p in ROOT_PRIMES), ('CONTROL1 root', name)
        assert all(len(norm_screen(m, row, primes=[p])) == 1
                   for p in NORM_PRIMES), ('CONTROL1 norm', name)
        u = [Fraction(c, 2) for c in lower] + [Fraction(1)]
        assert exact_divides(U, v_tab), ('CONTROL1 tab-v', name)
        wpoly = [Fraction(x) for x in remainder_mod_monic(T, u)]
        vs = sqrt_numeric(u, wpoly)
        assert vs and all(exact_divides(U, v) and
                          crack33.verify_hit(T, u, v) for v in vs), \
            ('CONTROL1 exact-recovery', name, vs)
        expect = sl.d0_coords if coords is None else coords
        _, kernel = sl.coords_of_beta(beta_poly(U, 2))
        _, kernel_u = sl.coords_of_beta(sl.beta_of_u(u))
        assert kernel == kernel_u == expect, \
            ('CONTROL1 coords', name, kernel, kernel_u, expect)
        assert cfg['gap'](kernel) == 0, ('CONTROL1 gap', name)
        beta_mut = [0] * m + [(-1) ** m * c
                              for c in reversed(U)]  # a dropped
        assert beta_poly(U, 2) == [2 * c for c in beta_mut], \
            ('CONTROL3a mutation-shape', name)
        _, kernel_mut = sl.coords_of_beta(beta_mut)
        mutation_pairs.append((name, kernel, kernel_mut))
    print('CONTROL 1 PASS planted=3 root=24/24 norm=10/10 '
          'exact_v_recovered=1 coords=D14[1,1,0,1,0,0]'
          'crack20[1,1,1,1,1,1]D0=d0_coords gap=0', flush=True)
    # CONTROL 2: a-generality, beta literal (screens NOT run)
    U3 = [3, -3, 3, -3, 3, -3, 3]
    assert beta_poly(U3, 3) == [0, 0, 0, 0, 0, 0,
                                9, -9, 9, -9, 9, -9, 9], 'CONTROL2 beta'
    _, kernel3 = sl.coords_of_beta(beta_poly(U3, 3))
    assert kernel3 == [1, 1, 0, 1, 0, 0], ('CONTROL2 coords', kernel3)
    assert exact_divides(U3, [1, 0, 2, 0, 2]), 'CONTROL2 division'
    print('CONTROL 2 PASS a3_beta_literal=1 coords_D14=1', flush=True)
    # CONTROL 3: mutations
    assert any(k != km for _, k, km in mutation_pairs), \
        ('CONTROL3a insensitive', mutation_pairs)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(19, u11); w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 13573979, 'CONTROL3b norm'
    assert is_square_int(13573979) is None, 'CONTROL3b nonsquare'
    print(f'CONTROL 3 PASS mutation_pairs={mutation_pairs} '
          f'phi11_norm=13573979_nonsquare=1', flush=True)
```

Note `remainder_mod_monic(19, …)`, not 17 (t=17 gives norm 683,
crack33's copy; 13573979 is the t=19 value, crack32/34).

```python
    # CONTROL 4a: root screen vs brute, lane-A extremes included
    def draw(m, w):
        A8 = assignments(w)
        pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                replace=False))
        row = np.zeros(m, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert row[0] != 0 and int((row != 0).sum()) == w \
            and any(int(c) % 2 for c in row), ('CONTROL4 in-box', row)
        return row
    brute_passes = 0
    for m, w in ((13, 6), (18, 6), (12, 8), (5, 4)):
        for _ in range(30):
            row = draw(m, w)
            expect = brute_pass(row)
            brute_passes += expect
            got = len(root_screen_rows(m, row[None, :], lc=2)) == 1
            assert expect == got, ('CONTROL4a', m, w, row)
    # CONTROL 4b/4c: batch det vs exact norm; Res identities.
    # Same 50 draws for 4b and 4c; rng consumed 4a then 4b only.
    draws_4b = [(12, draw(12, 8)) for _ in range(25)] + \
               [(18, draw(18, 6)) for _ in range(25)]
    for m in (12, 18):
        rows = np.array([r for mm, r in draws_4b if mm == m],
                        dtype=np.int8)
        for p in (101, 103):
            scaled = (rows.astype(np.int64) * pow(2, -1, p)) % p
            got = crack19.batch_norm_mod_p(T, scaled, p)
            for row, g in zip(rows, got):
                u = [Fraction(int(c), 2) for c in row] + [Fraction(1)]
                exact = norm_fraction(
                    [Fraction(x) for x in remainder_mod_monic(T, u)], u)
                assert int(g) == (exact.numerator *
                    pow(exact.denominator, -1, p)) % p, \
                    ('CONTROL4b det', m, p, row)
    for m, row in draws_4b:
        U = [int(c) for c in row] + [2]
        u = [Fraction(c, 2) for c in U[:-1]] + [Fraction(1)]
        exact = norm_fraction(
            [Fraction(x) for x in remainder_mod_monic(T, u)], u)
        res_Uf = res_frac(U, [1] + [4] * 37)
        assert res_Uf.denominator == 1, ('CONTROL4c Res int', U)
        assert exact == res_Uf / 2 ** 37 == res_frac(u, [1] + [4] * 37), \
            ('CONTROL4c Norm=Res/2^37', U)
        assert is_square_fraction(exact) == (
            res_Uf * 2 >= 0 and
            is_square_int(int(res_Uf * 2)) is not None), \
            ('CONTROL4c square-iff', U)
    print(f'CONTROL 4 PASS root_vs_brute=120 brute_passes='
          f'{brute_passes} det_vs_exact=100 '
          f'norm_eq_Res_over_2p37=50 square_iff_Res_times2=50',
          flush=True)
    # CONTROL 5: Res(u,f)=Res(u,v)^2, u monic (NOT U);
    # |Res(u,v)|=2^m deliberately NOT asserted on knowns.
    res_print = []
    for name, U, v_tab, _ in planted[:2]:
        u = [c // 2 for c in U]
        r_uv = res_frac(u, v_tab)
        assert res_frac(u, [1] + [4] * 37) == r_uv ** 2, \
            ('CONTROL5', name)
        res_print.append((name, str(r_uv), len(U) - 1))
    print(f'CONTROL 5 PASS Res_u_f_eq_Res_u_v_sq=1 {res_print}',
          flush=True)
    # CONTROL 6: counts (asserted in H6 + per-cell seen==expect)
    print(f'CONTROL 6 PASS laneA_total=79488304 '
          f'per_degree={LANE_A_PER_DEGREE} single={single}',
          flush=True)
    # CONTROL 7: base, labels, exhaustive raising equivalence
    assert ROOT_PRIMES == ROOT_PRIMES_LITERAL, 'CONTROL7 root primes'
    assert NORM_PRIMES == NORM_PRIMES_LITERAL, 'CONTROL7 norm primes'
    assert 2 not in ROOT_PRIMES and 2 not in NORM_PRIMES
    assert sl.ker_dim == 6 and sl.export.get('isoUsed') == 1, \
        'CONTROL7 kerDim/isoUsed K0'
    assert sl.export.get('kerDimUpper') == 7, 'CONTROL7 kerDimUpper K0'
    assert (sl.export.get('provenance') or {}).get(
        'certifyResult') == 0, 'CONTROL7 certifyResult K0 (grh label)'
    assert oc.f2_rank(base_kernel) == oc.f2_rank(base_local) == 5
    assert all(cfg['gap'](c) == 0 for c in base_kernel)
    for mask in range(64):
        c = [(mask >> i) & 1 for i in range(6)]
        assert (oc.f2_rank(base_kernel + [c]) == 6) == \
            (cfg['gap'](c) == 1), ('CONTROL7 exhaustive64', c)
    print('CONTROL 7 PASS rank5_local_eq_kernel=1 gap0_base=1 '
          'exhaustive64_raising_iff_gap1=1 primes_literal=1 '
          'kerDimUpper=7 isoUsed=1 certifyResult=0', flush=True)
```

Deliberate deviation, do not "fix": `brute_pass` mirrors the
screen's retention rule (retain if any multiple bad root, even
with a simple bad root elsewhere — a safe superset). Controls
spec §4a's per-root brute is stricter and can false-fail a
correct superset screen; the control's job is screen≡brute as
implemented. `brute_passes` printed for main to judge branch
coverage. Likewise D0 coords asserted against `sl.d0_coords`,
never transcribed.

## 4. H8 — search loop changes (ll.354–457)

1. Guard (replaces ll.361–368 `if rate and label == 'B'` block;
   delete `rate` variable): before each cell,

```python
        if tot['tested'] >= 1000000:
            rate = tot['tested'] / max(time.time() - search_t0, 1e-9)
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((label, m, w, expect))
                print(f'  DEFER {label} m={m} w={w} count={expect} '
                      f'projected={proj:.0f}s', flush=True)
                continue
```

   with `search_t0 = time.time()` set just before the loop
   (rate = cumulative search rate; projection charges control
   time via `t0`, conservative). Per-cell defer-and-continue:
   smaller later cells may still run; accounting stays exact,
   kill requires `deferred=[]`. Arming note: tested before
   (13,6) is 547,682 <1M so that cell is unarmed by design;
   every m≥14 cell and (18,6)=24,950,016 is armed.
2. Delete the `w is None` dense branch (ll.370–379); keep the
   sparse branch and `assert seen == expect` verbatim.
3. Survivor reserve, after `tot` update per cell:

```python
        if tot['root'] > 100000 and not survivor_stop:
            survivor_stop = 1
            rest = cells[ci + 1:]
            deferred.extend(rest)
            print(f'  STOP root_survivors={tot["root"]}>100000 '
                  f'deferred_rest={rest}', flush=True)
            # finish exact stage for this cell, then break
```

   Loop header becomes `for ci, (label, m, w, expect) in
   enumerate(cells):`; `break` after the cell's exact
   stage/print if `survivor_stop`.
   `survivor_stop = 0` initialised with `executed, deferred`.
4. Ramified classification (ll.417–426): replace
   `assert kernel is None or cfg['gap'](kernel) == 0;
   ramified_square += 1` with

```python
                    _, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                    if kernel is not None and cfg['gap'](kernel) == 0:
                        ramified_square += 1
                    else:  # unclassified/raising square: blocks kill
                        ramified.append((m, lower))
                        print(f'    RAMIFIED_UNCLASSIFIED m={m} '
                              f'U_lower={lower} kernel={kernel}',
                              flush=True)
```

5. Hit record (ll.434–446): `hit` becomes a dict; add
   factorisation, `Res(u,v)`, independent coords:

```python
                U = lower + [2]
                from sympy import Poly, symbols, factor_list
                y = symbols('y')
                fac = factor_list(Poly(
                    sum(c * y ** i for i, c in enumerate(U)),
                    y).as_expr())[1]
                _, kernel2 = sl.coords_of_beta(beta_poly(U, 2))
                assert kernel2 == kernel, ('hit coords2', U,
                                           kernel, kernel2)
                hit = dict(m=m, U=U, v=v, kernel=kernel, gap=g,
                           new_span=new_span,
                           res_uv=str(res_frac(u, v)),
                           factorisation=str(fac))
```

   (Move the existing sympy import at l.411 to cover both uses;
   `kernel=None` hits: `kernel2` must also be `None` by the
   assert, counted in H9, block kill.) Hit print line gains
   `factorisation={fac} Res_u_v={hit["res_uv"]} coords2={kernel2}`;
   `raising`/`combined` read `h['kernel']`/`h['gap']`. A hit is
   quotable only with its full hit line, never RESULT counts
   alone; `|Res(u,v)|` vs `2^m` checked against K1a box by main
   if a hit lands (spec §3), not asserted in-slot.

Not added, deliberately: local-obstruction stage (verify gap 7).
Exact-norm passer with failed recognition ⇒ UNRESOLVED ⇒ kill
blocked (safe direction); adding Hensel/local stage is a new
script decision for main if lane A strands on unresolved>0.

## 5. H9 — RESULT contract (replaces ll.458–493)

```python
    deferred_count = sum(c[3] for c in deferred)
    assert tot['tested'] + deferred_count == total, \
        (tot['tested'], deferred_count, total)
    kernel_none_hits = sum(1 for h in hits if h['kernel'] is None)
    combined = oc.f2_rank(base_kernel + [h['kernel'] for h in hits
                                         if h['kernel'] is not None])
    kill_laneA = 1 if (not single and not raising and not deferred
                       and not unresolved and not ramified
                       and not kernel_none_hits
                       and not survivor_stop) else 0
    kill_K2a = kill_laneA and BANKED_LANE_B_KILL
```

RESULT line, exactly these fields in order:
`RESULT crack99_nonmonic_a2 c19_laneA=1 single_cell={single}
executed_cells={len(executed)} deferred={deferred}
deferred_count={deferred_count} tested={tot['tested']}
root_survivors={tot['root']} norm_survivors={tot['norm']}
exact_norm_pass={tot['norm_pass']} hits={len(hits)}
raising_hits={len(raising)} kernel_none_hits={kernel_none_hits}
unresolved={len(unresolved)} ramified_square={ramified_square}
ramified_other={len(ramified)} survivor_stop={survivor_stop}
t19_span_kernel_classified=5/6->{combined}/6
kill_laneA={kill_laneA} kill_K2a_claimed={kill_K2a}
banked_laneB_kill=1 delta_paid=0 closes=0 grh=1 isoUsed=1
kerDimUpper=7` then friction footer (lane A executed/deferred
named, K2a folded-only, p=2 excluded, controls 1–7 in-slot,
unresolved/ramified/kernel-None block kill, raising hit still
iso+saturation+Coleman+delta_class gated, only this file edited)
and `EXIT:0 elapsed=…`. Missing RESULT = failure. Deferred or
unresolved ⇒ K2b partial, remainder named with counts, no
"essentially searched" language. Raising hit ⇒ span 6/6 in
computed kernel only; labels unchanged.

## 6. Dispatch + acceptance

Invocation (main pins interpreter = lane B's; script prints it):
from repo root, one light lane, caps frozen 300s hard/270s guard:

```
timeout 300 python3 drafts/crack99_nonmonic_a2.py; echo EXIT:$?
# deferred-cell rerun only: ... crack99_nonmonic_a2.py <m> <w>
```

Preflight by implementer: `python3 -m py_compile
drafts/crack99_nonmonic_a2.py` (syntax only), confirm header
lane-B RESULT untouched (`git diff` shows no change inside that
block), then the single run. Control failure ⇒ fix + rerun from
zero (K2c), counts discarded. No cap raise, no second lane, no
a≥3/w≥7 extension on this spec.

Gap closure map (verify §3): 1→CONTROL2 beta literal; 2→CONTROL1
exact recovery + D0 `d0_coords`; 3→CONTROL3b t=19 Φ₁₁;
4→CONTROL4 (13,6)/(18,6) + Res identities + hit record;
5→CONTROL7 kerDimUpper/certifyResult asserts + exhaustive 64 +
prime literals; 6→H8.4/H9 kill blocks ramified_other +
kernel-None; 7→deferred deliberately, unresolved blocks;
8→H8.1 cumulative armed guard + H8.3 survivor stop.
Projected 70–227s (lane-B rate/spec slow end, judgement);
controls add sympy resultants (50× deg≤18 vs deg37) inside the
guard's elapsed charge — if controls alone approach the guard,
that is a stop-and-reprice signal, not a cap raise.

RESULT swarm116_a2_laneA_edit_spec audit_only=1 executed=0 script=drafts/crack99_nonmonic_a2.py base_sha256=5a9d52b8 hunks=H1_header_preserve_laneB_RESULT,H2_import,H3_literals,H4_primes_param,H5_beta_res_exactdiv_helpers,H6_laneA_cells_argv_counts,H7_controls1_7_replacement,H8_guard_survivor_ramified_hitrecord,H9_RESULT_kill_contract controls_closed=a3_beta_literal,planted_exact_v,D0_coords,Phi11_t19_norm13573979,brute_13_6_18_6,Res_identities,kerDimUpper_certify_asserts,exhaustive64,prime_literals kill_blocks=deferred,unresolved,ramified_other,kernelNone_hit,survivor_stop,single_cell local_obstruction=deferred_safe_direction dispatch=1_light_lane_timeout300_guard270_single_cell_argv K2a=folded_with_banked_laneB_only span=5/6 delta_paid=0 closes=0 grh=1 isoUsed=1 kerDimUpper=7 EXIT:0

## Friction footer

- Slowed by: two silent traps in source material — Φ₁₁ norm
  13573979 is t=19 while the nearest copyable code (crack33)
  computes t=17/683, and controls-spec §4a brute is stricter
  than the screen's superset retention, so a literal
  implementation false-fails. Both pinned above with reasons.
  Rule: a control spec must state the slice t beside every
  pinned constant and whether brute mirrors or strengthens the
  screen; measure: next controls spec checked for both at
  write time.
- Guessed: sympy resultant cost in CONTROL4 (50 draws) and
  planted `sqrt_numeric` recovery — both judgement from shapes,
  no run exists; lane-A runtime projection inherited.
- Rule that would help: deferred-lane scripts should carry the
  argv cell selector from birth (verify friction), so the
  follow-up lane is an invocation, not an edit spec; measure:
  next deferred lane names its rerun command in its RESULT.
