# Wave-12 audit — external K-structure claims

Date 2026-12-19. No Lean, no commit/push. Worktree `R1_H2_R1_H2`.
Computation: `drafts/h2_wave12_audit_kstruct.py` / `.out`
(EXIT:0, ~16 s, cypari2/PARI; `poldisc`/`nfdisc`/`factor`/
`idealprimedec`/`isprime`, `bnfcertify` only for the small cubic
counterexample). Cross-checked against `drafts/h2_c13_kerpsi.md`,
`drafts/h2_c19_kerpsi.md`, `drafts/h2_c13_pt_detector.md`,
`drafts/h2_c19_pt_star.md`, `drafts/h2_c19_pt_audit.md`,
`drafts/h2_alt_descent.md`, `STATUS.md`, `dead_end.md`, `h2_plan.md`.

Caveat on scope: the external text itself is not in the worktree; the
claims audited are those in the task summary (disc formula; index
prime 269 at C₁₃; ramified 433, 467, 22259 at C₁₉; unfactored
cofactors / genus / `Cl[2]=0`; cyclotomic/palindromic stalled;
`q ≡ 1 (mod 6t)` sieve `p ≤ 43` "half open"). Where a phrase is
ambiguous, both readings are audited and the ambiguity is flagged —
do not quote a verdict for a stronger statement than the one tested.

Notation: `n = 2t−1`, `g_t(z) = z^n + 4(z^{n−1}+…+1)`,
`K = ℚ[z]/(g_t)`, `C_t : X² = f_t(y)`, `f_t(y) = 1 + 4(y+…+y^n)`
(the reciprocal polynomial of `g_t`). Branch-B curves `t = 7, 13, 19`.

## 0. Verdict table

| # | Claim | Verdict |
|---|-------|---------|
| 1 | Closed-form discriminant | **TRUE** for `disc(g_t)` (formula §1, proved + PARI `t=2..30`). **Already known** in substance (`h2_plan.md` Thm1: closed-form `disc(g_{2t})`, `v₂ disc = 4t−4`, `v₂(d_K) = 2t−2`). **FALSE if stated for `disc_K`** without dividing by `index²`. |
| 2 | Index prime 269 (C₁₃) | **TRUE, already known/used.** `269² ‖ disc(g₁₃)`, `269 ∤ disc_K`, `[O_K:ℤ[z]] = 2¹²·269`, 269 unramified, splitting `(e,f) = (1,2),(1,23)`. It is the exceptional local prime of the Selmer/PT drafts, not a new ramified prime. |
| 3 | Ramified 433, 467, 22259 (C₁₉) | **TRUE but incomplete, already known.** Full ramified set is `{2, 433, 467, 22259, 393611657377, 362510470041896853815854444840444253302767198698173}`. Omitting the last two (or 2) breaks any genus/Selmer argument built on the list. |
| 4 | Unfactored cofactors kill genus `Cl[2]=0` | **FALSE as an implication; premise false in-repo.** The cofactors are fully factored here (§2, primality rechecked). Genus part `= 0` is true and already known both curves, but genus-trivial ⇏ `Cl_K[2]=0` (certified cubic counterexample, §3; kerψ NO-GO). If read as "unfactored cofactors *obstruct* a genus proof": true in the abstract, but moot — factorisation is in hand, and even with it `Cl_K[2]=0` / `ker ψ = 0` stays GRH-labelled. |
| 5 | Cyclotomic/palindromic stalled | **Consistent with known NO-GO; the structure itself is absent.** Neither `f_t` nor `g_t` is palindromic; `K` is not a cyclotomic subfield (signature `(1,t−1)`, `g_t` irreducible, no subfields at C₁₃, `Gal = S₃₇` at C₁₉). "Stalled" is the expected, already-recorded outcome (`h2_alt_descent.md` §4.6, `dead_end.md` Jacobian cyclotomic factorisation), not a near-miss. |
| 6 | `q ≡ 1 (mod 6t)` sieve, `p ≤ 43`, half open | **Congruence TRUE with exceptions (§5); "half open" not reproducible as stated.** Under a solution, prime divisors `q ≠ t` of `Φ_t(y)Φ_{2t}(y)` satisfy `q ≡ 1 (mod 6t)`. A `p ≤ 43` local sieve thins to density `0.028% / 0.079% / 0.190%` (t=7/13/19) — not half — but every `p` leaves surviving residues, so CRT classes survive: sieve cannot close. Already-known local-sieve ceiling. No new closure. |

Net: **nothing here moves STATUS.** The true parts are already in
the drafts (disc/269/ramified/genus/q-congruence ingredients); the
only potentially load-bearing inference — genus/cofactors ⇒
`Cl_K[2]=0` — is false, and the GRH `ker ψ = 0` label, mode-(B)
wall, and leaf-OPEN state stand exactly as in `STATUS.md`.

## 1. Disc formula — true for `disc(g_t)`, not for `disc_K`

Claim tested (the standard closed form; any external variant must
agree with this to be correct):

```
disc(g_t) = (-1)^(t-1) · 2^(4t-4) · (4·(2t)^(2t) + 3^(2t)·(2t-1)^(2t-1)) / (8t-3)^2
```

Proof sketch (elementary, no PARI): `(z−1)g_t(z) = h(z) :=
z^{2t} + 3z^{2t−1} − 4`, `g_t(1) = 8t−3`. For a root `α` of `g_t`,
`g_t'(α) = h'(α)/(α−1)`, `h'(z) = z^{n−1}((n+1)z+3n)`, `n = 2t−1`.
`∏α = −4`, `∏(α−1) = −(4n+1)`, and evaluating `g_t` at
`−3n/(n+1)` via `h/(z−1)` gives
`∏((n+1)α+3n) = −(4(n+1)^{n+1} + 3^{n+1}n^n)/(4n+1)`. Hence
`Res(g_t,g_t') = 4^{n−1}(4(n+1)^{n+1}+3^{n+1}n^n)/(4n+1)²` and
`disc(g_t) = (−1)^{n(n−1)/2} Res = (−1)^{t−1} Res`. ∎
Script §1 verifies exact equality with PARI `poldisc` for `t = 2..30`
(including integrality: `(8t−3)²` always divides the bracket;
`8t−3 = 53, 101, 149` at `t = 7, 13, 19`, all prime, none dividing
the final discriminant).

Consequences already recorded (`h2_plan.md` Thm1, labelled
unverified there; now verified): `v₂(disc g_t) = 4t−4` (bracket odd),
and with the index below `v₂(disc_K) = 2t−2`. **Warning:** the
formula is for the polynomial discriminant. `disc_K =
disc(g_t)/[O_K:ℤ[z]]²`; quoting the bracket as `disc_K` overstates
it by `2^{2t−2}` (and by `269²` at C₁₃) and would invent ramification
at 269.

## 2. Index prime 269 (C₁₃); ramified primes (C₁₉); cofactors

PARI recomputation (script §2–3; `Σef = deg` asserted throughout,
`(e,f)` lists identical to the kerψ drafts, including the C₁₉ huge
prime, which `h2_c19_kerpsi.md` cited rather than recomputed):

```
t=7 : disc(g) = 2^24 · 17 · 30337082355658157
      disc_K  = 2^12 · 17 · 30337082355658157,        index = 2^6
t=13: disc(g) = 2^48 · 269^2 · 538073 · 1167482317 · 3456875449
                     · 140841385373621
      disc_K  = 2^24 · 538073 · 1167482317 · 3456875449
                     · 140841385373621,               index = 2^12 · 269
t=19: disc(g) = 2^72 · 433 · 467 · 22259 · 393611657377
                     · 362510470041896853815854444840444253302767198698173
      disc_K  = 2^36 · 433 · 467 · 22259 · 393611657377
                     · 362510470041896853815854444840444253302767198698698173,
                                                        index = 2^18
```

All prime factors PARI-`isprime`-checked in-script. In particular
the "cofactors" `bracket/(8t−3)²` are **fully factored** at all
three curves — there is no unfactored cofactor in-repo. (If the
external computation left one unfactored, that is a gap in that
computation, repaired by the factorisations above, which were
already in `h2_c13_kerpsi.md` §1 / `h2_c19_kerpsi.md` §1.)

- **269 (C₁₃): true, known.** `269² ‖ disc(g₁₃)` exactly, `269 ∤
  disc_K`: an index prime, unramified, `(e,f) = (1,2), (1,23)`.
  This is precisely why Dedekind factorisation fails at 269, why
  the fake-Selmer basis contains `π_{269,1}`, why `L_{269} =
  span[1,0,0,0] ≠ U_{269}`, and why the PT detector needs the
  `b₁(β) = 0` condition (`h2_c13_pt_detector.md` §3/§5;
  `h2_c13_kerpsi.md` §3 excludes `p ∣ 2·269`). C₁₉/C₇ have no odd
  index prime (`h2_c19_pt_star.md` §1: "no 269-type prime" — the
  reason a plain unit detector works there). Any external claim
  treating 269 as ramified, or as new, is wrong.
- **433, 467, 22259 (C₁₉): true, known, incomplete.** Each divides
  `disc_K` to the first power, with exactly one `e=2` prime above
  it: `433:[(2,1),(1,1),(1,2),(1,2),(1,3),(1,8),(1,19)]`,
  `467:[(2,1),(1,3),(1,4),(1,11),(1,17)]`,
  `22259:[(1,1),(2,1),(1,1),(1,2),(1,3),(1,28)]`. But the full
  ramified set also contains `2` (totally ramified, `e=37`),
  `393611657377`, and the 53-digit prime above — six primes total
  (`h2_c19_kerpsi.md` §2, `h2_c19_pt_audit.md` §3). A genus or
  local-conditions argument using only the three small primes is
  invalid; the two large ones are exactly the "bad primes" at which
  `L_p = U_p` had to be checked in the Selmer/PT drafts.

## 3. Genus vs `Cl_K[2]=0` — the false inference

What is true (recomputed, script §3; `h2_c13_kerpsi.md` §2,
`h2_c19_kerpsi.md` §2): every ramified prime has an `e`-odd prime
above it (odd ramified `p`: an `e=1` prime; `p=2`: `e=25` resp.
`37`), so no nontrivial rational `d` gives an everywhere-unramified
`K(√d)/K`, and the norm condition `N(d) = d^{2t−1}` a square forces
`d` a square anyway. **Genus part of `ker ψ` is 0, both curves.**
No subfields at C₁₃ (`nfsubfields` degrees `[1,25]`, recomputed);
`Gal(g₁₉) = S₃₇` (kerψ draft).

What does **not** follow: `Cl_K[2] = 0`, `dim ker ψ ≤ 7/10`, or the
annihilator pattern. For non-Galois `K/ℚ` general `Cl_K[2]` classes
are not genus classes. Certified counterexample (script §4,
recomputed; already in `h2_c19_kerpsi.md` §2):

```
h = x^3+4x^2-4x+9,  disc = -6571 (prime: one ramified prime, genus trivial),
Cl = [2,2] (bnfcertify = 1),  dim Cl[2] = 2.
```

So even a complete ramified-prime list + genus vanishing — which we
have — leaves `Cl_K[2]` untouched. This is the quantified NO-GO of
both kerψ drafts (missing generation bound: Minkowski
`2.27×10¹⁴`/`2.12×10²⁸` vs GRH Bach/Grenié–Molteni; relation,
saturation, analytic routes all dead-ended in `dead_end.md`).
PT detectors close mode (A) (`Φ(Sel⁽²⁾) = Φ(F)`) but explicitly do
not bound `dim Cl_K[2]` (`dim Sel⁽²⁾ = 6 + dim Cl_K[2]` at C₁₉;
mode (B) untouched). **Do not let any genus/cofactor claim remove
the GRH `ker ψ = 0` label.**

## 4. Cyclotomic / palindromic — structure absent, stall expected

- **Not palindromic.** `g_t` coefficients (low→high) are
  `[4,…,4,1]`, `f_t` coefficients `[1,4,…,4]`; each is the
  reciprocal of the other, neither is palindromic (script §5).
  There is no `y ↦ 1/y` involution of `C_t` from this. The real
  structure is the trinomial `(z−1)g_t(z) = z^{2t} + 3z^{2t−1} − 4`
  (used in §1), which is also not palindromic.
- **Not cyclotomic.** Signature `(1,12)` / `(1,18)` is neither
  totally real nor CM, so `K` is not a subfield of a cyclotomic
  field; `g_t` is irreducible (script §3), `f_t = 4R_{2t}(y) − 3`
  irreducible for `t = 6..22` (`dead_end.md`: Jacobian cyclotomic
  factorisation dead end). The cyclotomic factorisation that does
  exist, `R_{2t}(y) = (y+1)Φ_t(y)Φ_{2t}(y)`, leads to the
  Eisenstein-norm / `ℚ(ζ_{3t})` S-unit equation of
  `h2_alt_descent.md` §4.6 — NO-GO as closure (degree 24/36 unit
  equation, infeasible, no Lean path; BHT is the wrong shape:
  fixed exponent, variable base).

So "cyclotomic/palindromic stalled" is **true as a status report
and already known**; it is not evidence that a small fix unstalls
it. Do not allocate waves to palindromic-involution or
cyclotomic-unit-equation routes on this basis.

## 5. `q ≡ 1 (mod 6t)` and the `p ≤ 43` sieve

**Congruence: true, with the exceptions that matter.** Let `t ∈
{7,13,19}` (prime, `t ≡ 1 (mod 6)`), `y ≡ 2 (mod 18)`, and suppose
`x²+x+1 = R_{2t}(y) = (y+1)Φ_t(y)Φ_{2t}(y)`. For a prime
`q ∣ Φ_t(y)` or `q ∣ Φ_{2t}(y)` with `q ≠ t`: `ord_q(y) ∈ {t, 2t}`,
so `2t ∣ q−1` (script §6 checks the unconditional `q ≡ 1 (mod 2t)`
part on examples). Also `q ∣ x²+x+1` gives `q = 3` or
`q ≡ 1 (mod 3)` (leaf preload, README theory), and `3 ∤
Φ_t(y)Φ_{2t}(y)` for `y ≡ 2 (mod 3)`, `t ≡ 1 (mod 6)`
(`Φ_t(y) ≡ Φ_{2t}(y) ≡ 1 (mod 3)`). Hence **`q ≡ 1 (mod 6t)`**.
Exceptions/caveats: (i) `q = t` is genuinely possible a priori
(`y ≡ 1 (mod t)` gives `t ∣ Φ_t(y)`; `t ≡ 1 (mod 3)` so the
Eisenstein condition does not exclude it) — the congruence is
false without `q ≠ t`; (ii) it applies to the `Φ_tΦ_{2t}` part
only, not to prime divisors of `y+1` (which are `3`, exactly once,
or `≡ 1 (mod 3)`); (iii) without the equation, only `q ≡ 1
(mod 2t)` holds — the mod-3 third comes from `x²+x+1`, i.e. this
is the standard primitive-divisor/Zsigmondy ingredient already in
the preloads/spectral tail (`h2_alt_descent.md` §4.6), not a new
filter. First such primes: `43, 127, 211` (t=7); `79, 157, 313`
(t=13); `229, 457, 571` (t=19).

**Sieve `p ≤ 43` "half open": not reproducible as stated; both
canonical readings fail to close anything.**

(a) *Divisor sieve.* Primes `p ≤ 43` that can divide
`Φ_t(y)Φ_{2t}(y)` with `p ≠ t` need `t ∣ p−1`: none for `t=13,19`;
`p ∈ {29, 43}` for `t=7`, and under a solution `p=29` is excluded
by `q ≡ 1 (mod 42)` while `p=43` is allowed. So at C₁₃/C₁₉ the
`p ≤ 43` divisor sieve is vacuous beyond `p = t` — it cannot be
"half" of anything; the content is just `q ≥ 79` resp. `q ≥ 229`.

(b) *Local (QR) sieve on `C_t`.* Counting `y mod p` with `f_t(y)` a
quadratic residue or `0`, `5 ≤ p ≤ 43` (script §7): surviving
density `2.84×10⁻⁴` (t=7), `7.90×10⁻⁴` (t=13), `1.90×10⁻³`
(t=19) — i.e. `0.028% / 0.079% / 0.190%`, **not half**. Per prime
the surviving fraction is `0.28–0.76` ("about half each" is the
only sense in which "half" is defensible), but cumulatively the
sieve is strong yet **positive-density**: every count is `> 0`, so
CRT residue classes survive all `p ≤ 43` simultaneously and there
are infinitely many candidate `y` classes. A finite local sieve
therefore cannot close any `C_t` — the already-recorded ceiling
(`drafts/repo_scan_B.md`: CRT ceiling + local-image dichotomy,
pure local sieves cannot close; leaf Jacobi sets mod 7/13/17/241
are thinning inputs only). Closing needs Chabauty/Selmer (the
existing route), not more sieve primes.

## 6. Bottom line for the coordinator

1. Accept as **true + already known**: disc formula (for `g_t`),
   269 index prime, C₁₉ ramified primes (full list of six), genus
   part `= 0`, `q ≡ 1 (mod 6t)` for `q ≠ t` under a solution.
2. Reject: any `disc_K` version of the formula without `index²`;
   269 as ramified/new; the three-prime C₁₉ ramified list as
   complete; genus/cofactors ⇒ `Cl_K[2]=0` / `ker ψ = 0` /
   GRH removal; palindromic/cyclotomic structure in `K`;
   `p ≤ 43` sieve as half-closing or as a closure route.
3. No STATUS/OBLIGATIONS change is warranted by these claims.
   Leaf OPEN, GRH `ker ψ = 0` (mode-B) label stands, two-wall
   blocker unchanged. Suggested `dead_end.md` addition (coordinator's
   call, not made here): "external K-structure/genus/sieve claims
   audited wave12 (`drafts/h2_wave12_audit_kstruct.md`): true parts
   already in kerψ/PT drafts; genus ⇏ Cl[2]=0; local sieve positive
   density; do not retry."
