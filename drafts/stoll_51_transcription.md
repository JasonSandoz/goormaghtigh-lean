# Stoll Prop. 5.1 transcription — unblocking `HALVE-STOLL-5.1`

Date: 2026-12-19. H2 swarm2 1/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Nothing committed.
Blocker addressed: `drafts/stoll_halving.py` TODO `HALVE-STOLL-5.1`
(exact (5.1) form + constant `c` for `g_t`, leading coefficient 4,
non-monic).

## 0. Headline

1. **The exact formula is now pinned from the primary source**
   (§2 below). The repo did **not** contain it: every repo mention
   is the same one-line paraphrase
   `s^2 ≡ (-c)^{deg a}(a - a_1 f_1) (mod g_t)`, solve (5.1) for
   `(u,v,w)`, half `Q = [w,r]`, with `a_1, f_1, u, v, w, r`
   undefined and the false annotation "`c = 1`, `g_t` monic"
   (`drafts/stoll_bypass_design.md` §4.2,
   `drafts/cond2_halving_code_plan.md` §2.4,
   `drafts/stoll_cond2_c7_design.md` §3.2 — all three deliberately
   defer to the paper). No Stoll PDF is in the repo (only unrelated
   PDFs under `lab/`); the paper is present only as a URL
   (`stoll_bypass_design.md` §8, `mw_generators_rank_gt1.md` §5).
   This note transcribes §5 from that URL. **The three "`c = 1`,
   `g_t` monic" annotations are wrong and should be corrected
   wherever they are next touched** (out of this slot's scope).
2. **For our model `c = 4`, exactly** (§3): Stoll's `c` is the
   leading coefficient of his `f`, and his `f` is our `g_t`.
   So the factor is `(-4)^{deg a}`, not `(-1)^{deg a}`.
3. **But `c = 4` vs `c = 1` is square-equivalent, hence not a
   mathematical blocker if handled consistently** (§3.2):
   `(-4)^d = (-1)^d (2^d)^2`. Using `c = 1` rescales `s` by
   `2^{-d}` and `(u,v)` by `2^{-d}`, leaves `w, r`, and the half
   unchanged. It is a precision/bookkeeping hazard (dividing
   `u,v` by `2^d` over `Q_2`), not a correctness one — provided
   the code declares which normalisation it uses and never mixes
   an `s` computed under one with a system set up under the other
   *without* the rescaling. Recommendation: implement with the
   true `c = 4` so the code matches the paper verbatim.
4. **For actual tree nodes the system collapses** (§4): reduced
   Mumford `a` (`deg a ≤ g = t-1 < 2t-1 = deg g_t`) with `g_t`
   irreducible over `Q_2` forces `d = gcd(a, g_t) = 1`, so
   `a_1 = a`, `f_1 = g_t`, and the third congruence is vacuous.
   The remaining implementer work is: squarefree pre-reduction,
   `s` as a square root in `K_2 = Q_2[Y]/(g_t)`, the linear system
   (5.1) with minimal-degree monic `w`, the CRT for `r`, and the
   already-wired doubling verification. No formula is missing
   any more; what is missing is code + precision discipline.

## 1. Source pinpoint

- Michael Stoll, *Chabauty without the Mordell-Weil group*,
  dated 7 December 2017, **§5 "Halving points on odd hyperelliptic
  Jacobians"**, Proposition 5.1 with displayed equations (5.1),
  (5.2), (5.3), plus the descent-map formula and squarefree
  reduction in the paragraphs immediately before Prop. 5.1, and
  the `p`-adic precision warning immediately after its proof.
- URL (as recorded in `drafts/stoll_bypass_design.md` §8):
  `http://ftp.mathe2.uni-bayreuth.de/stoll/papers/ratpts-selmer-2016-12-07.pdf`
  (fetched and read for this note, 2026-12-19; §5 is the section
  following §4/Algorithm 4.1, before the §6 example).
- Transcription policy: formulas below are Stoll's, with his
  notation kept in §2 and then mapped to ours in §3. Prose is
  paraphrased. Two notation collisions in the original are
  flagged where they occur (the squarefree reduction reuses
  `a_1`; Prop. 5.1's `d_f, d_a` vs the earlier `d`).

## 2. Exact transcription (Stoll's notation)

Setup (§5, opening): `k` a field, `char k ≠ 2`; `C: y^2 = f(x)`,
`f ∈ k[x]` squarefree of odd degree `2g+1`; `J` the Jacobian.
Points of `J(k)` in Mumford form `[a,b] = [(a,b) - d∞]`,
`d = deg a`, `a` monic, `a | f - b^2`; `b` unique mod `a`
(normalise `deg b < d` for uniqueness, but Stoll explicitly
allows non-normalised `b` and even `deg a > g`).

**The constant.** "Let `c` be the leading coefficient of `f`."
That is the entire definition — `c` is not a free parameter and
not 1 unless `f` is monic.

**Descent map.** With `θ` a root of `f`, `L = (k[x]/(f))^*/squares`
(product over irreducible factors in general), `μ: J(k) → L`:

- if `gcd(a,f) = 1`: `μ([a,b]) = (-c)^{deg a} a(θ) · (L^*)^2`;
- in general, writing `d = gcd(a,f)` (monic), `a = d a_1`,
  `f = d f_1`:

```
μ([a,b]) = μ̃(a) := (-c)^{deg a} ( a(θ) - a_1(θ) f_1(θ) ) · (L^*)^2.
```

**Divisibility criterion.** `ker μ = 2J(k)`, so `[a,b] ∈ 2J(k)`
iff there exists `s ∈ k[x]` with

```
s(θ)^2 = (-c)^{deg a} ( a(θ) - a_1(θ) f_1(θ) ),
equivalently   s^2 ≡ (-c)^{deg a} (a - a_1 f_1)   (mod f).
```

**Squarefree reduction** (paragraph before Prop. 5.1; Stoll's
`a_1, a_2` here are *not* Prop. 5.1's `a_1` — renamed here
`a_sq, a_sf`): if `a = a_sq^2 · a_sf`, then `P = [a,b]` is
divisible by 2 iff `P_sf = [a_sf, b]` is, and every half of `P`
is `Q = Q_sq + Q_sf` with `Q_sq = [a_sq, b]` and `2 Q_sf = P_sf`.
Hence one may assume `a` squarefree.

**Proposition 5.1.** Let `a ∈ k[x]` be monic and squarefree,
`deg a ≤ 2g+1`. Let `d = gcd(a,f)`, `a = d a_1`, `f = d f_1`.
Suppose `b, s ∈ k[x]` satisfy

```
f ≡ b^2 (mod a)    and    (-c)^{deg a} (a - a_1 f_1) ≡ s^2 (mod f),
```

so `[a,b] ∈ 2J(k)`. For polynomials `u, v, w` consider

```
(5.1)    v d ≡ w s  (mod f_1),
         v d ≡ u b  (mod a_1),
         u f_1 ≡ w s  (mod d).
```

Then (5.1) has a nontrivial solution `(u,v,w)` with `w` monic and

```
(5.2)    deg u < deg(a)/2,
         deg v ≤ g + deg(a)/2 - deg(d),
         deg w ≤ g.
```

Every such solution satisfies

```
(5.3)    u^2 f_1 = d v^2 - (-c)^{deg a} a_1 w^2.
```

Now take `(u,v,w)` with **`w` of minimal degree** (then `w`
monic is unique: `w` determines the solution). Let
`d_1 = gcd(u,w)`; then `d_1 | f a_1` and `d_1 | v`. Write
`d_1 = d_f d_a` with `d_f = gcd(d_1, f)`, `d_a = gcd(d_1, a_1)`.
Set `w_1 = w/d_1`, `u_1 = u/d_1`, `v_1 = v/d_1`, and let
`r ∈ k[x]` satisfy

```
r u_1 ≡ -v_1 d   (mod w_1 d_a),      r ≡ 0   (mod d_f).
```

Then `Q = [w, r]` satisfies `2Q = P`. Halves from `s, s'` with
`s' ≢ ±s (mod f)` are distinct (so halves ↔ sign classes of `s`
mod `f`, i.e. ↔ `J(k)[2]`-translates, as expected).

**`p`-adic warning** (after the proof): over a `p`-adic field the
algorithm can hit precision problems when roots of `a` approach
roots of `f` (resultant nonzero but `p`-adically small), when the
half has a lower-degree divisor, or when points approach `∞`.
Remedies named: replace `(a,b)` by a non-reduced representation
(`deg a > g` allowed; via `f - b^2 = a·c'`, `[c' - 2hb - h^2 a,
-b - ha] = [a,b]` for any `h`), or work with Laurent series on a
residue disk and specialise. (Corollary 5.3/5.4 and Remark 5.2
give `μ(Q) = μ̃(a_sq) μ̃(w)` and variants; not needed for
`halve()` itself, useful as a cross-check of the half's pairing
vector.)

## 3. Mapping to our model; derivation of `c`

### 3.1 `c = 4`

Our curve (pinned in `drafts/stoll_halving.py` header):
`C_t: x^2 + x = f_t(y)`, `W = 2x+1`,

```
W^2 = g_t(Y),   g_t(Y) = 1 + 4Y + 4Y^2 + ... + 4Y^{2t-1},
genus g = t-1,  deg g_t = 2t-1 = 2g+1.
```

Stoll's `(x, y, f)` = our `(Y, W, g_t)`. His `c` = leading
coefficient of `g_t` = **4**. Hence, verbatim:

```
s^2 ≡ (-4)^{deg a} (a - a_1 f_1)   (mod g_t),
u^2 f_1 = d v^2 - (-4)^{deg a} a_1 w^2,
μ([a,b]) = (-4)^{deg a} (a(θ) - a_1(θ) f_1(θ))  in K_2^*/K_2^{*2},
```

with `d = gcd(a, g_t)`, `a = d a_1`, `g_t = d f_1`,
`θ` the root of `g_t` in `K_2 = Q_2[Y]/(g_t)` (single factor:
`g_t` irreducible over `Q_2`, totally ramified, `e = 2t-1` — the
Newton-polygon certificate the design docs already require in
the export). Note `g_t` is *not* monic and no rescaling to a
monic model is needed or wanted: Stoll's §5 is stated for
arbitrary `c ≠ 0`, and rescaling `Y` to force monicity would
move the disk, `θ`, and the Mumford data for no benefit.

Consistency with the repo's existing `μ`: the driver uses
`μ = (-1)^{deg a} a(θ)` (coprime case). Since
`(-4)^{deg a} = (-1)^{deg a} (2^{deg a})^2`, the two agree in
`K_2^*/K_2^{*2}`. The repo's pairing vectors are therefore
unaffected; only the polynomial-level `s, u, v` normalisation
sees the factor.

### 3.2 Square-equivalence of `c = 4` and `c = 1` (why the repo's
error was survivable, and its exact cost)

If `s_4^2 ≡ (-4)^d_a (a - a_1 f_1)` and
`s_1^2 ≡ (-1)^d_a (a - a_1 f_1)` (mod `g_t`, `d_a = deg a`),
then `s_4 = ± 2^{d_a} s_1` is a valid choice. Given a solution
`(u,v,w)` of (5.1) for `s_4`, `(2^{-d_a} u, 2^{-d_a} v, w)`
solves (5.1) for `s_1` (check: first and third congruences scale
on both sides; second is homogeneous in `(u,v)`), with the same
minimal monic `w`, same `d_1, d_f, d_a` up to units, and the same
`r` (the `r`-congruence is homogeneous in `(u_1, v_1)`). So the
half `Q = [w,r]` is identical. Conversely for `s_1 → s_4`.
**Costs of the `c = 1` normalisation over `Q_2`:** `u, v` acquire
denominators `2^{d_a}` (guard-bits loss `d_a ≤ g` bits, exactly
the kind of silent precision leak the driver's `Padic` accounting
exists to catch), and the code no longer matches the paper, so
every future reader re-derives this paragraph. Implement `c = 4`;
if a square root is naturally obtained for the `(-1)^{deg a}`
normalisation (e.g. from `μ` in `K_2`), multiply by `2^{deg a}`
to get Stoll's `s` before solving (5.1), and record that in the
export header.

### 3.3 What is *not* missing

Nothing in Prop. 5.1 is left unpinned: `a_1, f_1` (quotients by
`d = gcd(a, g_t)`), `u, v, w` (solution of (5.1) under (5.2),
`w` monic minimal-degree), `r` (CRT above), `c = 4`, the
squarefree pre-reduction, and the distinct-halves criterion.
Remaining unknowns are computational, not formulaic: computing
`s` (square root in the ramified degree-`2t-1` field `K_2` at
working precision), solving the linear system (5.1) over `Q_2`
at precision `2^N` with minimal-`w` search, and precision loss
control (Stoll's warning; per-node resultant `Res(a, g_t)`
valuation is the cheap diagnostic — see §5).

## 4. Specialisation to tree nodes (`d = 1`)

Nodes fed to `halve()` are reduced Mumford classes:
`a` monic, `deg a ≤ g = t-1`, `deg b < deg a`, `a | g_t - b^2`
over `Q_2`. Since `g_t` is irreducible over `Q_2` of degree
`2t-1 > t-1 ≥ deg a`, `gcd(a, g_t) = 1` unless `a = 1` (also
`d = 1`). So for every reduced node:

```
d = 1,  a_1 = a,  f_1 = g_t,
s^2 ≡ (-4)^{deg a} · a   (mod g_t)        [since a - a·g_t ≡ a]
(5.1)   v ≡ w s (mod g_t),   v ≡ u b (mod a),   (third vacuous)
(5.2)   deg u < deg(a)/2,  deg v ≤ g + deg(a)/2,  deg w ≤ g, w monic minimal
(5.3)   u^2 g_t = v^2 - (-4)^{deg a} a w^2
r:      d_1 = gcd(u,w), d_f = gcd(d_1, g_t), d_a = gcd(d_1, a),
        r u_1 ≡ -v_1 (mod w_1 d_a),  r ≡ 0 (mod d_f),  Q = [w, r].
```

Caveats that keep the general form necessary in code comments
(and possibly in code): (i) `a` need not be squarefree even when
reduced (e.g. `2D_0` below) — apply the §2 pre-reduction first,
which can produce a squarefree part of degree `< deg a`;
(ii) if Stoll's precision remedy (non-reduced `a`, `deg a > g`)
is ever used, `d ≠ 1` becomes possible and the full (5.1) is
needed; (iii) `deg u < deg(a)/2` means `u = 0` is forced only
for `deg a = 0`; `deg a ∈ {1,2}` allows constant `u ≠ 0`.

Uniqueness: `J(Q_2)[2] = 0` (same irreducibility), so `s` is
unique up to sign and the half is unique — matching the driver's
existing abort-on-two-halves discipline. Sign of `s` flips
`(u,v)` sign, leaves `Q` unchanged.

## 5. Worked C7 examples

`C_7`: `t = 7`, `g = 6`, `g_7(Y) = 1 + 4Y + ... + 4Y^{13}`,
`c = 4`, `D_0 = [Y, 1]`, disk `y ≡ 4 (mod 8)`,
`P_4 = (4, W_4)`, `W_4 = sqrt(g_7(4)) ∈ Q_2`, `g_7(4) ≡ 1 (mod 8)`.

### 5.1 The actual first validation node: `i(P_4) + D_0`

Mumford data (driver self-test): `a = Y(Y-4)`,
`b = 1 + ((W_4-1)/4) Y` (interpolating `b(0)=1`, `b(4)=W_4`).
Instantiation of §4:

- `deg a = 2`, `a` squarefree (roots `0, 4`), `d = gcd(a, g_7) = 1`
  because `g_7(0) = 1` and `g_7(4) ≡ 1 (mod 8)` is a `2`-adic unit;
  `a_1 = a`, `f_1 = g_7`. Resultant `Res(a, g_7) = g_7(0) g_7(4)`
  is a unit — Stoll's precision warning does not bite at this node.
- Divisibility: pairing vector is `0` (calibration), i.e.
  `μ = (-4)^2 a(θ) = 16 θ(θ-4)` is a square in `K_2^*`, i.e.
  `θ(θ-4)` is a square. Stoll's `s`: `s^2 ≡ 16 Y(Y-4) (mod g_7)`,
  e.g. `s = 4 s_0` with `s_0^2 ≡ Y(Y-4) (mod g_7)`, `s_0` the
  degree-`<13` representative of `sqrt(θ(θ-4)) ∈ K_2`.
  (With the repo's erroneous `c = 1` one would solve for `s_0`
  directly and must then rescale per §3.2.)
- System: `u` constant (`deg u < 1`), `deg v ≤ 7`, `w` monic,
  `deg w ≤ 6`, minimal degree, with
  `v ≡ w s (mod g_7)`, `v ≡ u b (mod Y(Y-4))`;
  identity `u^2 g_7 = v^2 - 16 Y(Y-4) w^2`.
- `u ≠ 0` here: `u = 0` would give `v^2 = 16 Y(Y-4) w^2`, i.e.
  `Y(Y-4)` a square in `Q_2[Y]`, impossible (distinct roots).
  Hence `d_1 = gcd(u,w) = 1`, `d_f = d_a = 1`, and `r` is simply
  `r u ≡ -v (mod w)`, `Q = [w, r]`, then reduce `r mod w` and
  verify `mumford_double(Q) = i(P_4) + D_0` mod `2^{N-guard}`
  (already wired in the driver). Computing `s_0, u, v, w, r`
  numerically is the `halve()` implementation itself — not
  claimed here, no CAS run in this slot.

### 5.2 Exact sanity checks (no `Q_2` computation)

- `P = 0`: `a = 1`, `b = 0`, `deg a = 0`, `d = 1`, `a_1 = 1`,
  `f_1 = g_7`, `s^2 ≡ (-4)^0 (1 - g_7) ≡ 1 (mod g_7)`, `s = 1`.
  (5.2): `u = 0` (`deg u < 0`), `deg v ≤ 6`, `w` monic minimal.
  (5.1): `v ≡ w (mod g_7)`, second/third vacuous. Minimal
  solution `w = 1`, `v = 1`, `u = 0`; `d_1 = 1`, `r` arbitrary
  mod `1`, `Q = [1, r] = 0`. ✓
- `P = 2D_0`: driver self-test gives `a = Y^2`, `b = 1 + 2Y`.
  `a` is **not** squarefree, so Prop. 5.1 does not apply
  directly — the §2 pre-reduction does: `a = a_sq^2 · a_sf` with
  `a_sq = Y`, `a_sf = 1`; `P_sf = [1, b] = 0`, half of `P_sf` is
  `0` by the previous bullet, so half of `P` is
  `Q_sq + 0 = [Y, 1] = D_0`. ✓ (This is the case a naive
  `halve()` that assumes squarefree `a` would silently mangle;
  the pre-reduction is mandatory, not optional.)
  Also `μ(2D_0) = (-4)^2 θ^2 = (4θ)^2`, a square, as required;
  note this example does not distinguish `c = 4` from `c = 1`
  (both give squares) — §5.1's `s = 4 s_0` is where the factor
  is visible.
- `D_0` itself (non-divisible control): `a = Y`, `d = 1`,
  `μ(D_0) = -4θ ≡ -θ (mod squares)`, matching the driver's
  `pairing_mu(D_0) = -z` (`θ = 1/z`, `-θ = -z/z^2`) and
  `σ(d_0) ≠ 0`; the would-be equation `s^2 ≡ -4Y (mod g_7)` has
  no solution in `Q_2[Y]`, correctly refusing to halve.

## 6. Implementation checklist for `halve()` (next slot)

1. Pre-reduce: factor `a = a_sq^2 a_sf` over `Q_2` at precision
   (repeated-factor detection is itself precision-sensitive;
   guard accounting applies), halve `[a_sf, b]`, add `[a_sq, b]`.
2. Compute `s`: square root of `(-4)^{deg a_sf} a_sf(θ)` in
   `K_2` (equivalently `2^{deg a_sf}` times sqrt of
   `(-1)^{deg a_sf} a_sf(θ)`), lifted to a polynomial mod `g_t`;
   divisibility (pairing vector `0`) guarantees existence;
   failure to find `s` at precision = abort with node data, never
   a guessed half.
3. Solve (5.1) as a linear system over `Q_2` at precision `2^N`:
   unknowns coefficients of `u, v, w` under (5.2), searching
   `deg w = 0, 1, ..., g` for the first degree admitting a
   solution with `w` monic (minimality is load-bearing for the
   `d_1` step); assert (5.3) at precision as an internal check.
4. `d_1, d_f, d_a, r` by the CRT in §2/§4; `Q = [w, r mod w]`
   (plus `[a_sq, b]` from step 1, Mumford-added).
5. Mandatory per-node `mumford_double(Q) == P` mod `2^{N-guard}`
   (already wired, no skip flag); log `Res(a, g_t)` valuation and
   guard bits consumed per node (Stoll precision warning).
6. Header/export must state: model `W^2 = g_t(Y)`, `c = 4`,
   `s` normalisation, squarefree pre-reduction applied or not.

## Friction footer

- Slowed by: the repo's three design docs all paraphrase the same
  one line and defer the formula to the paper, and two of them
  annotate it with the false "`c = 1`, `g_t` monic" — so the
  blocker looked like a missing constant when it was actually a
  missing page. The driver's header had already flagged the
  non-monicity correctly; the design docs had not caught up.
- Guessed: nothing in §2–§5.1 is guessed (transcribed/derived);
  `g_t` squarefree and irreducible over `Q_2` are taken from the
  repo's existing model/Newton-polygon claims, not re-verified
  here (no CAS in this slot). Page number of §5 not pinned
  (section + proposition + equation numbers are the pinpoint;
  the PDF text layer carries no folio at §5).
- Rule that would help: when a design doc defers a formula to a
  primary source, it should record the source's *definitions of
  every symbol in the deferred formula* (here: "`c` = leading
  coefficient of `f`") even if it does not transcribe the
  formula — that one clause would have prevented the `c = 1`
  error in three files and made this blocker a lookup instead of
  a transcription task. Corollary for `agents.md`: annotations
  like "`g_t` monic" about a pinned model should be checked
  against the model pin in code before being copied between
  design docs.
