# t = 18 Branch A: height bound? Sweep feasibility?

Date: 2026-12-19. Scope: light Python only, from the constants in
`drafts/spectral_branchA_p3_audit.md`. Question: `F(18) < 0`, but
does the spectral inequality still give *some* finite `y` bound at
`t = 18` on Branch A (`y ≡ 0 (mod 12)`, slice `y > 2000`) that a
direct sweep could close, the way `t = 20` (`y ≤ 1.7×10⁶`) and
`t = 21` (`y ≤ 1.3×10⁴`) now can?

**Verdict: no. There is no height bound at t = 18 from this
inequality at any constant level — current, Branch-A, exact, or
q-re-optimised — so a sweep cannot close t = 18. It is not a
matter of the bound being too large; the inequality is vacuous in
the `y` direction.** Selmer/Coleman (deg-35 field, p = 5) remains
the only route, per `drafts/branchA_t18_pipeline.md`. A sweep is
still cheap as a sanity/MW-sieve-input exercise (§4), but it
proves nothing about `y` above whatever cap is chosen.

## 1. The arithmetic

Master inequality, written as in the audit §5:

```
F(t)·L ≤ C,   L = log y,
F(t) = (S₊ − 2/3)·t − 7/6 − R/(2t−1),
S₊ = 0.73639967,  R = 3.40306633   (q = 7/4)
```

Recomputed: `F(18) = −0.00870307`. Hence the inequality at
`t = 18` is

```
−0.00870307 · log y ≤ C,
```

which holds for **every** `y ≥ 1` whenever `C ≥ 0`. Slack at the
slice boundary `y = 2000` (`L ≈ 7.601`), and it only grows with
`y`:

| constant level | C | slack `C − F(18)·log 2000` |
|---|---|---|
| current unified | 2.35 | 2.416 |
| Branch A `202/100` (audit §4) | 2.02 | 2.086 |
| exact `C_A(18)` (audit §4) | 1.781 | 1.847 |

Dividing by a negative `F` flips the inequality into a *lower*
bound on `L` (`L ≥ −C/0.0087`, negative, contentless). There is
no rearrangement giving `y ≤` anything. This is the qualitative
difference from `t = 20, 21`: there `F > 0`, so `L ≤ C/F` is a
genuine cap and shrinking `C` shrinks the cap. At `t = 18`
shrinking `C` does literally nothing — even `C = 0` would not
exclude a single `y`. Only a coefficient change (slope `S₊`, or
the `7/6 + R/35` cost coefficient) can move `t = 18`, and the
audit §6 q-scan already shows `max_q F(18) ≈ −0.00820` at
`q ≈ 1.736` (numeric scan): q-re-optimisation does not cross
zero either.

## 2. How far from a bound is t = 18?

Coefficient deficit: `0.00870307` per unit `log y`, i.e.
`0.00048350` per unit `t`. Slope needed just for `F(18) = 0`:

```
S ≥ 2/3 + (7/6 + R/35)/18 = 0.73688317,
```

i.e. `ΔS ≥ +0.00048` (+0.066%) over `S₊ = 0.73639967` — and
`F = 0` still gives no bound (`0·L ≤ C`). A *usable* bound needs
`F` substantially positive. With `C = 2.02`, the slope
improvement required for a sweepable cap:

| target cap | need `F(18) ≥` | need `S ≥` | `ΔS` |
|---|---|---|---|
| `y ≤ 10⁴` | 0.2193 | 0.74907 | +1.72% |
| `y ≤ 10⁶` | 0.1462 | 0.74501 | +1.17% |
| `y ≤ 10⁷` | 0.1253 | 0.74385 | +1.01% |
| `y ≤ 10⁹` | 0.0975 | 0.74230 | +0.80% |
| `y ≤ 10¹²` | 0.0731 | 0.74094 | +0.62% |

For scale, hypothetical small positive `F` values give caps
`y ≤ 10^877` (`F = 0.001`), `10^88` (`F = 0.01`), `10^18`
(`F = 0.05`) at `C = 2.02`. So even a future coefficient
improvement that barely crosses zero at `t = 18` would not make
a sweep viable; it would need to overshoot by roughly the full
`t = 20` margin (`F(20) = 0.14074`) before the cap enters
sweep range. No such improvement is on the table: the audit §3
item 6 / §6 analysis shows the `N`/`D` cost coefficients are
pinned by the squarefree worst case and the `p = 3` depth is
already coefficient-exact.

## 3. Contrast with t = 20 / 21 (why those sweeps work)

`t = 20`: `F = +0.14074`, cap `y ≤ 1.7×10⁶` at `C = 2.02`.
`t = 21`: `F = +0.21472`, cap `y ≤ 1.3×10⁴`. Both caps are
finite *because* `F > 0`; the Branch-A constant merely shrinks
them into comfortable sweep range. `t = 18` sits on the other
side of the sign change (with `t = 17`, `F = −0.08433`, worse).
The sign change between `t = 18` and `t = 19` is the whole
story; there is no "quiet bypass" for `t = 18` analogous to
avoiding C70 / deg-41 bnfinit at `t = 20/21`.

## 4. Sweep mechanics at t = 18 (for sanity checks only)

If a finite-range sweep is wanted anyway (e.g. as MW-sieve
input or a no-small-solutions sanity check), it is cheap — it
just cannot close the curve:

- Candidates: `y ≡ 0 (mod 12)`, density `1/12`. Note the
  `q ≡ 2 (mod 3)` sieve is weaker at `t = 18` than at `t = 20`:
  `R₃₆(y) = x²+x+1` mod 5 allows `y ≡ 0, 1 (mod 5)` (not just
  `y ≡ 0`, so no `y ≡ 0 (mod 60)` forcing), mod 11 allows
  `y ∈ {0,1,3,4,5,6,9}`. Sieving by all primes `q ≤ 53`
  (necessary conditions `R₃₆(y) mod q ∈ {x²+x+1 mod q}`,
  CRT density) leaves density `≈ 1.42×10⁻⁴` (≈1 in 7,025):
  ~142 survivors to `10⁶`, ~14k to `10⁸`, ~142k to `10⁹`.
- Direct test per survivor: `4·R₃₆(y) − 3` a perfect square
  (`X = 2x+1`). Measured (light Python, this session):
  3.4 µs/candidate at `y ~ 10⁴`, 4.6 µs at `10⁶`, 8.0 µs at
  `10⁹`, 8.8 µs at `10¹²` (operand ~35·log₂y bits). Even
  unsieved, `y ≡ 0 (mod 12)` to `10⁸` is 8.3M candidates —
  under a minute of square tests; the sieve-array marking, not
  the square tests, is the cost at large caps, and Python
  marking caps practical range around `10⁸–10⁹` without a
  segmented/compiled sieve.
- None of this bounds `y`. Any statement of the form "t = 18
  checked to `y ≤ Y`" must be labelled a finite-range check,
  never a closure step, and must not be wired into assembly as
  a `curve_A` discharge for `t = 18`.

## 5. Recommendation

1. Do not schedule a t = 18 sweep as a closure step; there is
   no cap to sweep to. Keep t = 18 on the Selmer + Coleman
   p = 5 pipeline (deg-35 field; gates in
   `branchA_t18_pipeline.md`).
2. The cheap Branch-A constant `202/100` is still worth landing
   for `t = 19/20/21` caps (audit §7) — just do not expect it
   to say anything at `t = 18`.
3. If a coefficient-level improvement ever appears (new shape,
   stronger local theorem, sharper `N`/`D` costs), re-evaluate
   against the §2 table: below `ΔS ≈ +0.6%` it still does not
   produce a sweepable t = 18 cap, whatever it does for the
   tail bound.

## Friction footer

- Slowed by: nothing much — the audit's `F(t)·L ≤ C` form makes
  the answer one sign check. The only trap was the analogy with
  `t = 20/21`: "height bound + sweep" language transfers only
  when `F(t) > 0`, and the brief's phrasing ("F18 negative but
  height bound?") invited hunting for a bound that the sign
  already rules out.
- Guessed: sieve survivor counts are CRT-density expectations
  (exact for the combined modulus, approximate at finite caps);
  per-candidate timings are single-machine Python measurements,
  order-of-magnitude only. `max_q F(18)` quoted from the audit's
  numeric scan, not re-derived.
- Rule that would help: sweep/finite-check briefs state `F(t)`
  and its sign up front (same rule the audit proposed); `F(t) ≤ 0`
  ⇒ no cap exists and sweep-as-closure is out of scope before
  any candidate counting begins.
