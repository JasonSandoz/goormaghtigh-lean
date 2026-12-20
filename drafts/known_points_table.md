# Known rational points per t — verified table (2026-12-19)

FOCUS H2 swarm, disjoint scope: this file only. No Lean, no git,
no heavy CAS (light exact Python search only). Uncommitted until
walls finished. Resolves the flagged assumption in
`drafts/coleman_alt_prime_3divt.md` §2/friction and
`drafts/coleman_p5_bridge_draft.lean.txt` header ("known points
only (0,0),(0,-1),∞ — ASSUMED, recheck per t").

## 0. Headline

- For **every t = 3..21** the verified known rational points are
  exactly the same three, in `(y,x)` order: **`(0,0)`, `(0,-1)`,
  `∞`**. No extra rational point was found in the searches of §3
  (rational `y = a/b`, `|a| ≤ 500`, `b ≤ 50`; integer
  `|y| ≤ 10000`), for any t.
- This is a **known-points** table, not a completeness theorem:
  proving there are no others with integer `y ≥ 2` is the H2
  closure target itself, and full rational completeness is
  stronger. Wording in consumers must stay "known", never "all",
  until the relevant curve is closed.
- **Gate-type assignment is not load-bearing for correctness.**
  If an unknown rational point sat in a disk assigned the
  `v_p(c0) = 0` gate, the annihilator series would vanish at a
  point with `p | u`, forcing `c0 ≡ 0 (mod p)` (integral
  coefficients) — so a passing `c0` gate itself excludes any
  rational point in that disk, known or not. Likewise a passing
  `c1`-unit gate on a known-point disk proves the centre is the
  unique rational point there. The table predicts which gate to
  expect; the gates, once passed, do the proving.
- One repo claim is **false** and must not be used:
  `drafts/coleman_c7_data_spec.md` §1 lists `(y,x) = (2,90)` on
  C7. Check: `90²+90+1 = 8191 = R_13(2)`, but C7 needs
  `R_14(2) = 16383`. `(2,90)` is the odd-length Goormaghtigh
  solution; it lies on no `C_t` (would need `2t = 13`).
  Similarly `31 = R_5(2) = R_3(5)` gives no point on any `C_t`.
  Both known Goormaghtigh numbers have odd repunit length, so
  neither yields a known point here — consistent with H2.

## 1. Model and coordinate conventions (pinned)

Desk model, `(y,x)` order used in this file and in the disk
tables of the Coleman drafts:

    C_t : x^2 + x = f_t(y),   f_t(y) = y + y^2 + ... + y^(2t-1)
    equivalently  x^2 + x + 1 = R_{2t}(y),  genus g = t-1.

Sage/descent model with `X = 2x+1`, `(X,y)` order in several
drafts — do not mix orders on import:

    X^2 = 1 + 4y + 4y^2 + ... + 4y^(2t-1).

Known points in each convention:

| point | (y,x) desk | (x,y) | (X,y) Sage | class |
|---|---|---|---|---|
| P   | (0,0)  | (0,0)  | (1,0)  | D0 = [P − ∞] |
| P⁻  | (0,-1) | (-1,0) | (-1,0) | [P⁻ − ∞] = −D0 |
| ∞   | ∞      | ∞      | ∞      | Weierstrass |

`[P⁻ − ∞] = −D0` because `P + P⁻ − 2∞ = div(y)` (hyperelliptic
involution `x ↦ −1−x` swaps P, P⁻). Hence any annihilator row
killing `log D0` also kills `log [P⁻−∞]`, and `c0 = 0` at both
known affine centres for such rows — the basis of the `c1` gate
on both known-point disks.

t=3 transformed model (`drafts/t3_small_curve_pipeline.md`):
`u = 4y`, `v = 16(2x+1)` sends P, P⁻ to `(u,v) = (0,16)`,
`(0,-16)`, i.e. `(0,3)`, `(0,10)` mod 13. Verified by
substitution this session.

## 2. Analytic verifications (all t, no search needed)

- **P, P⁻ on curve:** `f_t(0) = 0 = 0²+0 = (−1)²+(−1)`. ✓
- **∞:** odd degree `2t−1` in the X-model ⇒ one point at
  infinity, rational Weierstrass point. ✓
- **No other rational Weierstrass point:** affine Weierstrass
  points are roots of `1+4y+...+4y^(2t-1)`. Newton polygon at 2:
  coefficient valuations `(0,0)`, then `2` at every higher
  degree; lower hull is the single segment `(0,0)–(2t−1,2)`,
  slope `2/(2t−1)`, `gcd(2t−1,2)=1` ⇒ polynomial irreducible
  over Q₂, hence over Q, for every t. So no rational root, no
  point with `X = 0` (i.e. `x = −1/2`), and the descent field
  `K = Q[z]/(g_{2t})` is indeed a field of degree `2t−1`. ✓
- **`x ∈ {0,−1}` ⇒ `y = 0` over Q:** `f_t(y) = 0` with `y ≠ 0`
  gives `1 + y + ... + y^(2t-2) = 0`, i.e.
  `(y^(2t-1)−1)/(y−1) = 0`, so `y^(2t-1) = 1`, `y = 1` over Q,
  contradiction (value at `y=1` is `2t−1 ≠ 0`). ✓
- **`y = 1` never a point:** `x²+x = 2t−1` needs discriminant
  `8t−3` a square, but `8t−3 ≡ 5 (mod 8)` and squares are
  `0,1,4 (mod 8)`. ✓ (All t, including t where `2t−1` itself
  looks promising.)
- **`y = −1` never a point:** `f_t(−1) = −1`, `x²+x = −1` has
  discriminant `−3`. In X-model `X² = −3`. ✓
- **`(2,90)` / 31 / 8191:** excluded in §0 by direct values. ✓

## 3. Search evidence (exact Python, this session)

Method: `y = a/b` reduced, `b > 0`. In the X-model
`X² = N / b^(2t-1)` with
`N = b^(2t-1) + 4·Σ_{i=1}^{2t-1} a^i b^(2t-1-i)`;
since the exponent is odd, this is a rational square iff
`N·b ≥ 0` is an integer square (`math.isqrt` exact check).
No floating point, no CAS.

- Rational search: `|a| ≤ 500`, `1 ≤ b ≤ 50`, `gcd(a,b)=1`,
  every `t = 3..21`. **Result: only `y = 0` (giving P, P⁻),
  every t.** Runtime 15s total.
- Integer search: `|y| ≤ 10000`, every `t = 3..22` (t=22
  included as a cross-check; its Branch A slice is already
  eliminated by `h2_t22_finite` + y≤4096 extension).
  **Result: only `y = 0`, every t.** Runtime 5s.
- This subsumes the t=8 draft's `|y| < 200` desk search and
  extends it to rational `y` and all t. It is evidence for
  gate-type prediction and generator-search expectations
  (known points give only D0, rank ≥ 1 witness), **not** a
  proof of completeness at any t.

Reproduce: loop the displayed `N·b` square test over the stated
ranges; expected output per t is the single pair `(a,b) = (0,1)`.

## 4. Per-t table

Known points are `(0,0), (0,-1), ∞` in `(y,x)` order for every
row. "Extra found" is the §3 search outcome. `#C(F_p)` includes
∞ (exact enumeration this session, agrees with
`coleman_alt_prime_3divt.md` §1 at p=5 for 3|t and with the
Exact-3 counts at p=2). Coleman prime column is the current
design assignment, for gate-type lookup only.

| t | g | branch | known points (y,x) | extra found (§3) | #C(F2) | #C(F3) | #C(F5) | Coleman design |
|---|---|---|---|---|---|---|---|---|
| 3 | 2 | small-t | (0,0), (0,-1), ∞ | none | 3 | 5 | 7 | p13 |
| 4 | 3 | small-t | (0,0), (0,-1), ∞ | none | 3 | 4 | 5 | p2 Exact-3 |
| 5 | 4 | small-t | (0,0), (0,-1), ∞ | none | 3 | 6 | 5 | p2 Exact-3 |
| 6 | 5 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 4 | p5 (3\|t) |
| 7 | 6 | A+B | (0,0), (0,-1), ∞ | none | 3 | 4 | 5 | p2 / p3-B |
| 8 | 7 | A | (0,0), (0,-1), ∞ | none | 3 | 6 | 5 | p3-A |
| 9 | 8 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 7 | p5 (3\|t) |
| 10 | 9 | A | (0,0), (0,-1), ∞ | none | 3 | 4 | 3 | p3-A |
| 11 | 10 | A | (0,0), (0,-1), ∞ | none | 3 | 6 | 6 | p3-A |
| 12 | 11 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 3 | p5 (3\|t) |
| 13 | 12 | A+B | (0,0), (0,-1), ∞ | none | 3 | 4 | 7 | p2 / p3-B |
| 14 | 13 | A | (0,0), (0,-1), ∞ | none | 3 | 6 | 5 | p3-A |
| 15 | 14 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 5 | p5 (3\|t) |
| 16 | 15 | A | (0,0), (0,-1), ∞ | none | 3 | 4 | 4 | p3-A |
| 17 | 16 | A | (0,0), (0,-1), ∞ | none | 3 | 6 | 5 | p3-A |
| 18 | 17 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 5 | p5 (3\|t) |
| 19 | 18 | A+B | (0,0), (0,-1), ∞ | none | 3 | 4 | 7 | p2 / p3-B |
| 20 | 19 | A | (0,0), (0,-1), ∞ | none | 3 | 6 | 3 | p3-A |
| 21 | 20 | A | (0,0), (0,-1), ∞ | none | 3 | 5 | 6 | p5 (3\|t) |

Branch key: A = `y%12=0` slice, t=6..21 (t=7,13,19 curves
shared with B); B = `y%36=20`, t∈{7,13,19}; small-t = Zone 3
t∈{3,4,5}. Curve closure at a given t closes both slices.

## 5. Reductions and gate types (consumers)

Reductions of the known affine points, `(y,x)` order — these
are the only disks where `c0 = 0` is expected for D0-annihilating
rows, hence the only `c1`-gate (known-point) disks:

| prime | P=(0,0) disk | P⁻=(0,-1) disk | other affine disks |
|---|---|---|---|
| 2 | (0,0) | (0,1) | none — #C(F2)=3 all t (Exact-3) |
| 3 | (0,0) | (0,2) | per §4 counts; Branch B endgame disk y≡2 mod 9 is not a known-point disk (c0 gate); 3\|t is bad reduction, no p=3 design |
| 5 | (0,0) | (0,4) | per `coleman_alt_prime_3divt.md` §1 table (3\|t); all c0 gate |
| 13 (t=3) | (u,v)=(0,3) | (u,v)=(0,10) | #C3(F13)=16, rest c0 gate / sieve |

Consumer updates this table licenses (main agent, at
integration — not edited here, disjoint scope):

- `coleman_alt_prime_3divt.md` §2 and
  `coleman_p5_bridge_draft.lean.txt` header: replace
  "ASSUMED, recheck per t" with a pointer here; gate types as
  assigned stand for t=6,9,12,15,18,21.
- `coleman_c7_data_spec.md` §1: **delete `(2,90)`** (§0);
  its "verification point" use is void. Any export sanity check
  `F_α((2,90)) = 0` would be checking a non-point.
- `c13_generator_search_design.md` §1 "only" → "known"
  (completeness unproved); same for any "only" phrasing in
  `rank_lower_bound_c7.md` / `wall1_fake_selmer_reconstruction.md`
  if read as completeness rather than known-points list.
- Generator search (C13/C19, Branch A rank>1): known points
  supply exactly one class D0 (P⁻ gives −D0, ∞ gives 0) at
  every t; no second known class exists to shortcut the
  Mumford/descent search. Search bounds above are the current
  evidence; a found extra point at any t would change rank
  lower bound and gate types and must be recorded here first.

## 6. What is NOT claimed

- No completeness at any t; no rank value; no Selmer/Coleman
  data. Search bounds are finite and stated; rational points of
  larger height are not excluded by §3.
- `#C(F_p)` counts are disk counts for gate bookkeeping, not
  reduction-quality claims (good/bad reduction per prime is in
  the Coleman design drafts; p=2,3 bad/ramified cases included
  above only for disk identification).

## Friction footer

- Slowed by: three coordinate conventions across drafts
  (`(y,x)`, `(x,y)`, `(X,y)`) and one false known point
  (`(2,90)` on C7) that survived into a data spec; verifying
  "known points" required first deciding that completeness is
  the closure target, so the deliverable is known + search
  bounds + gate consequences, not an "all points" claim.
- Guessed: nothing in the table (all entries computed or proved
  in §2–§4); search bounds chosen to subsume prior `|y|<200`
  desk search within light-Python budget.
- Rule that would help: every Coleman/Selmer brief states model
  + coordinate order + known-points pointer to this file, and
  any claimed known point ships with its substitution check
  (values of both sides), since `(2,90)` fails that one-line
  test. Add to agents.md at integration.
