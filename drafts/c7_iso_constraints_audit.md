# C7 iso-completion constraint audit — are norm rows {-1,2,5} correct?

Date: 2026-12-19. Swarm 2/10, disjoint scope: this file only.
No Lean/git/heavy CAS run. Light Python Legendre check only.
Uncommitted until both walls finished (Jason).

## Verdict

**Correct at v=2, wrong (under-constrained by exactly one row) at
every odd place.** The exporter applies the v=2 norm set at all
places: `isoCompleteCore(..., [19, 21, 22], ...)`
(`drafts/c7_selmer_export.gp:559`, normIdx fixed comment :489-490),
and `isoComplete(vi, ...)` is invoked for any place whose point
span falls short (:736). Odd-place iso rows have already been used
in practice (`iso-completed v=3 to 2, isoUsed=5` in
`drafts/pari_20261219_c7_selmer_fast8.log` / `fast9.log`), so this
is not a latent-only bug.

## Why

The norm constraint on a beta class is `N_{K_v/Q_v}(beta)` a square
in `Q_v^*/sq`, tested via
`(beta, c)_{K_v} = (N beta, c)_{Q_v}` for `c` ranging over a
spanning set of `Q_v^*/sq` (pairing nondegenerate, so orthogonality
to a spanning set ⟺ `N beta` square).

- **v=2:** `Q_2^*/sq` has dim 3 and `{-1, 2, 5}` is a basis
  (valuation parity from 2; unit classes -1 ≡ 7, 5 mod 8 generate
  `(Z/8)^*/sq`). Three independent constraints, cutting
  `dim V_2 = 15` to `dim ker N_2 = 12`. Correct as designed
  (`drafts/c7_export_v2_patch.md` §3, which scoped Patch B to v=2).
- **Odd v:** `Q_v^*/sq` has dim 2, basis `{u_v, v}` (nonsquare
  unit, uniformizer). But -1, 2, 5 are all **units** at odd v, so
  their classes span at most the 1-dim unit subgroup. The three
  constraint rows collapse to at most one independent row, and it
  is the wrong one to keep alone:
  - orthogonality to a nonsquare unit `c` detects only
    `v_v(N beta)` even (since `(v, c)_v = -1`);
  - detecting the unit part of `N beta` requires `c = v`
    (uniformizer), which is absent.
  So iso betas at odd v are only constrained to have `N beta` of
  even valuation; its unit square class is free. Solution space
  is 1 dim larger than `ker N_v` (dim 5 vs 4 at v=3,17; 7 vs 6
  at P), and the greedy completion can pick a beta outside
  `ker N_v`, hence outside `Im delta_v`. Such a row need not
  vanish on true Selmer classes: it can shrink `ker M` below the
  true Selmer dimension — the dangerous direction (false s=1).
  Greedy might accidentally land in `ker N_v`, but nothing
  asserts it.

Per-place Legendre check (which of -1,2,5 is the nonsquare unit;
in each case exactly the valuation-parity row survives):

    v=3:               (-1,2,5) -> (-1,-1,-1)  all nonsquare
    v=17:              (-1,2,5) -> (+1,+1,-1)  only 5
    v=P=30337082355658157: (-1,2,5) -> (+1,-1,-1)  2 and 5

So no odd place is fully unconstrained, but each misses exactly
the unit-part row. Note the patch design itself stated the right
odd-v set (`{g_v, v}`, `c7_export_v2_patch.md` §3 item 4); the
implementation generalised the v=2 set instead. (Its alternative
`{-1}` there is also insufficient alone, same reason.)

Self-pairing is not affected: `(beta,beta) = (beta,-1)`, and -1
is in the set at every place, so the exporter's self-pairing
assert passing gives no evidence the norm constraints are complete.

## Fix (exact, minimal)

Per-place norm test set, passed to `isoCompleteCore` in place of
fixed `[19,21,22]`:

    v=2:  {-1, 2, 5}
    v=3:  {-1, 3}        (any one of -1,2,5 plus 3)
    v=17: {5, 17}
    v=P:  {2, P}         (or {5, P})

Cleanest implementation: pass norm **coords**, not pool indices —
`normCoords = [coordFast(vi, Mod(c,g)) for c in testset]` and
constraint row `vector(npool, i, pairC2(G, candCoord[i], nc))`,
mirroring the existing-beta isotropy rows. This avoids adding
`Mod(p,g)` to the pool and shifting pool indices/labels, and makes
the per-place set explicit at the call site. Keep the
norm-orthogonality assert, over the same coord list.

Pre-registered acceptance after fix: constraint-row rank per place
= 3 (v=2) / 2 (odd) printed in log; iso beta coords satisfy both
rows; spans 6/2/2/3 unchanged. Any export produced with odd-place
iso rows under the old set (fast8/fast9 lineage) must not be cited
for kerDim/s=1 even if a later stage passes — rerun required.
(The fast9 rank-14 failure is a separate row-dependence issue;
under-constrained odd rows do not explain dependent rows, they
risk the opposite error.)

Verifier gap: `drafts/c7_selmer_export_verifier.py` checks only
`isotropyChecks` booleans for iso rows; it does not recompute norm
orthogonality from exported pool exponents. Add: recompute
`(beta, c)` for c in the per-place test set above from
`pairingPool` + exponents, assert 0 — this catches exactly this
bug class from the JSON alone.

## Friction footer

- Trouble: a place-specific constant set ({-1,2,5} = Q_2^*/sq
  basis) was hoisted to a place-independent `normIdx` when Patch B
  was generalised from v=2 to all places; the design doc had the
  correct odd-v set in a parenthetical that implementation dropped.
- Rule: local-condition constraint sets are stated per place with
  the spanning claim (`dim Q_v^*/sq` + basis) in the brief/code
  comment; any `normIdx`-style fixed index list across places is
  a review flag. Exporter asserts constraint-row rank per place
  (3 at v=2, 2 at odd v) before iso completion, not just pool rank.
- Expected effect: odd-place iso rows provably in `ker N_v`;
  verifier recomputation makes the property checkable from JSON.
