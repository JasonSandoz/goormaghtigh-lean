# Round 8 — PI gate/duplication map: gap-two, Jay H2 filters, fencepost k=3, Jacobi extensions

Ada Lindqvist, Principal Investigator. No Lean checks run, no Lean/record edits.
Read: `research-record.md` (662 ll.), `jay-h3-fencepost-and-h2-filters.md` (51),
`h2mod5.lean` (126), `fencepost.lean` theorem statements (379),
`lab/tree/R1.H2.R1.lean` (927), `lab/round7-pi.md` (278),
`lab/round7-skeptic.md`, `lab/round7-computational.md`.
Independent arithmetic spot-checks by me (python, exact fractions/Jacobi):
divisor classification of `R_3`, all six `C_k` values, Jacobi transform
identities, k=3 fencepost candidates. Those are sanity checks, not proofs.

**Headline, honest:** nothing in this queue closes or splits a desk leaf.
Full solve <1%, H2 closure <0.5%, H3 closure <0.5% (record Round 7 odds;
skeptic ll.433–440). Two items are worth checks (Jacobi 257/65537 as one
generic lemma; gap-two even–even descent), one is a zero-leaf-value bundle
to do only with leftover checks (Jay filters — every leaf consequence is
already in `R1.H2.R1`), and one is a no-go this round (fencepost k=3 is
not clean and is literature-closed).

## 0. Orientation master table (the round's main error source)

`R_L(b) = repunit b L = ∑ i<L, b^i` everywhere below.

| Source | Equation | Length-3 / short side | Long side |
|---|---|---|---|
| Desk H2 (`R1.H2.R1.lean:49-81`) | `R_3(x) = R_{2t}(y)` | base `x` (large) | base `y` (small, even), length `2t` |
| Jay filters (`jay-…filters.md:41-51`) | `R_m(x_J) = R_3(y_J)` | base `y_J = x` | base `x_J = y`, length `m = 2t` |
| `h2mod5.lean:44-56,74,100` | `R_3(x) = R_n(y)` | desk orientation | desk orientation |
| `fencepost.lean:330,369` | `R_{d+1}(y) ≠ R_{2d+1}(x)`, `R_n(y) ≠ R_{2n-1}(x)` | base `y`, length `n` | base `x`, length `2n-1` |
| Skeptic gap-two (`round7-skeptic.md:255-256`) | `R_M(x_S) = R_N(y_S)`, `x_S = y_S+2` | base `y_S` = desk H3 small base | base `x_S = y_S+2`, `M < N` |

**Jay-filter translation rule:** every conclusion about Jay's `x` is a
conclusion about desk `y` (the even-length base), never desk `x`.
`2∣m ⇒ 2∣x_J` means desk `y` even. Anyone formalizing "6∣x" in desk
variables has proved a false-looking statement about the wrong base
(desk `x` in branch H2.R1.H2 satisfies `x%3=1`, so `6∤x` there).

Desk H2 leaves (for duplication checks below), `R1.H2.R1.lean:49-81`:
branch A/H1: `y%6=0, t≥3, y<x, x%3≠1`, prime factors of `x²+x+1` all
`≡1 mod 3`, cube-split, Jacobi mod 17/7/13/19/241 by `t` class;
branch B/H2: `y%18=2, y≥20, t%6=1`, every `d∣t` has `d%6=1`, `x%3=1`,
`9∤x²+x+1`, `y-1` non-square, Jacobi 17/13/7/241 unconditional.
Already in file: factorizations `repunit_two_mul` l.109, `repunit_mul`
l.117, `repunit_double` l.125; `three_dvd_iff` l.144, `not_nine_dvd`
l.151, `prime_dvd_x2x1` l.166, `dvd_x2x1_mod_three` l.203, `no_four`
l.236, `not_square` l.272, `cube_split` l.300, Jacobi ll.343–747
incl. reusable `jacobi_transfer` l.432. `h2mod5.lean` already has
`repunit_dvd_of_dvd` l.37, `succ_dvd_repunit_three` l.44
(`2∣n ⇒ y+1 ∣ R_3(x)`, desk), `repunit_three_dvd` l.53, mod-5
exclusions ll.74,100. `fencepost.lean` has only ratio-2
(`fencepost` l.330, `fencepost_n` l.369). Grep: no `257/65537/205/341/
3277/5461`, no gap-two statement, in `lab/tree/`, `fencepost.lean`,
`h2mod5.lean`, `chunk1.lean`, `runge2.lean`, `pell1.lean`, `abc2.lean`.

## 1. Priority and check allocation (total ≤ 8)

| Priority | Item | Checks | Verdict |
|---|---|---:|---|
| 1 | Jacobi generic even-`a` lemma ⇒ 257 + 65537 | 2 | GO. Cheapest real H2-leaf refinement; pattern exists in R1 |
| 2 | Gap-two even–even descent | 3 | GO. Genuine infinite H3 fragment, not duplicated; descent risk |
| 3 | Jay H2 filters, desk orientation, standalone bundle | 1 | CONDITIONAL. Zero new leaf content; only if checks remain |
| 4 | Fencepost k=3 / general `(n,k(n-1)+1)` | 0 | NO-GO this round. Not clean; literature-closed (ratio 3) |
| — | Reserve: repair/axiom-confirm for items 1–2 only | 2 | Released only against a diagnosed error list |
| | **Total** | **8** | |

Sequence: Jacobi first (quick, de-risks budget), gap-two second,
filters last and first to cut. Reserve must not drift into k=3 or into
205/341/3277/5461 without a fresh gate decision. Per Jay's standing
rule, every "proved" report needs independent log grep for
`error`/`sorry`, line counts, and `#print axioms` = standard three.

## 2. Item 4 (do first): Computational Jacobi extensions — derivation CORRECT, formalize 257/65537 only

### Audit of the derivation (`round7-computational.md` §3.1, ll.73–102)

Claim: `k∣2(t-1) ⇒ J(4y+1 ∣ C_k) ≠ -1`, `C_k = 4^{φ(k)}Φ_k(-1/4)`,
in desk H2 `R_3(x)=R_{2t}(y)`, `(2x+1)² = 4R_{2t}(y)-3`.
I re-derived each step; it is correct:

1. `Φ_k(y) ∣ R_k(y) ∣ R_{2t-2}(y)` (needs `k≥2`, `k∣2t-2`), and
   `R_{2t}(y) = R_2(y) + y²R_{2t-2}(y)`, so `(2x+1)² ≡ 4(y+1)-3 =
   4y+1 (mod Φ_k(y))`. ✔ (Computational's `Φ_k(y)∣R_{2t}-R_2` is the
   same statement.)
2. `Φ_k(y)` odd positive for even `y≥2` in all six cases (explicit
   polynomials below; parity is `decide`-able per case, positivity
   elementary). Square numerator ⇒ `J(4y+1∣Φ_k(y)) ∈ {0,1}`, never
   `-1`, coprime or not. ✔
3. Reciprocity (`4y+1≡1 mod 4`) + square multiplier `4^{φ(k)}` +
   `4^{φ(k)}Φ_k(y) ≡ C_k (mod 4y+1)` (polynomial identity:
   `F(z)-F(-1)` divisible by `z+1` for `z=4y`). ✔ This is exactly
   R1's `jacobi_transfer` mechanism (l.432), except R1 hard-codes
   multiplier `16`; here the multiplier is `(2^{φ(k)})²`, so the
   transfer lemma must be generalized to an arbitrary square
   multiplier coprime to `4y+1` (~30 lines adaptation; `J(s²∣4y+1)=1`
   needs `gcd(s,4y+1)=1`, free for `s` a power of 2).
4. Values verified by exact computation: `C_8=257`, `C_16=65537`,
   `C_5=205=5·41`, `C_10=341=11·31`, `C_7=3277=29·113`,
   `C_14=5461=43·127`; subclass triggers verified:
   `t≡1(4)⇒8∣2(t-1)`, `t≡1(8)⇒16∣2(t-1)`, `t≡1(5)⇒5,10∣2(t-1)`,
   `t≡1(7)⇒7,14∣2(t-1)`. Jacobi transform identity
   `J(4y+1∣Φ_k(y)) = J(4y+1∣C_k)` verified for even `y<200`, all six.
   Caveat from Computational §3.1 stands: when `3∣C_k` (branch B,
   `k=6,18,…`) the symbol can be `0` and give nothing — none of the
   six moduli here is divisible by 3, so no such loss. Also
   Computational §3.4: within this programme `k∣2(t-1)` is the whole
   story; do not hunt for more linear conditions.

### The clean packaging: one generic even-`a` lemma gets 257 and 65537

Do not formalize `Φ_8, Φ_16` separately. For even `a≥2`, modulus
`m = y^a+1` (odd, `y` even), `t≡1 (mod a)` so `2t = 2as+2`:
`R_{2a}(y) = R_a(y)(y^a+1)`, hence `R_{2t}(y) ≡ y+1 (mod y^a+1)`;
multiplier `(2^a)²=4^a`; `4^a(y^a+1) - (4^a+1) = (4y)^a-1 ≡ 0
(mod 4y+1)` iff `a` even. Conclusion `J(4y+1 ∣ 4^a+1) ≠ -1`.
Instances: `a=2` recovers R1's 17 (duplicate, sanity only);
**`a=4`: `t≡1(4) ⇒ J(4y+1∣257)≠-1`**; **`a=8`: `t≡1(8) ⇒
J(4y+1∣65537)≠-1`**; `a=6` gives `4097=17·241`, already implied by
R1's 17+241 — do not claim as new. I verified the transform for
`a=2,4,6,8,10`, even `y<200`, zero mismatches.

Exact theorem (desk orientation, scratch):
```
theorem jacobi_four_pow_add_one {x y t a : ℕ} (hy : Even y) (ha : Even a)
    (ha2 : 2 ≤ a) (ht : t % a = 1) (h : repunit x 3 = repunit y (2*t)) :
    jacobiSym (4*y+1) (4^a+1) ≠ -1
```
plus corollaries at `a=4,8` stated with `t%4=1` / `t%8=1`.
Cost estimate: generalized transfer (~50 ll. copied/adapted from
R1 ll.432–455 — scratch cannot import `lab/tree` file, it imports
`OMAReductions.…`), `R_{2as+2} ≡ y+1 (mod y^a+1)` induction in the
style of R1 ll.358–378 / `h2mod5` API, main assembly: ~120–180 lines.
Odds clean within 2 checks: ~80% (pattern exists; risk is
`jacobiSym` API name drift, cf. record toolchain warning).

Value, honestly: real leaf refinement in the same shape as R1's 241
hypothesis. Branch A `t≡1(4)` allowed-density drops to 0.2657
(Computational §3.2); branch B `t≡1(6)∧t≡1(4)` (e.g. `t=13`) also
gains. But thinning provably cannot close H2: CRT/Hensel witness for
every fixed `t` and modulus (Computational §4.3, ll.193–224; record
l.621). Report as density refinement, never as progress toward closure
in a quantified sense.

### Deferred: 205/341 (t≡1 mod 5), 3277/5461 (t≡1 mod 7)

Derivations equally correct (`Φ_5=R_5(y)`, `Φ_10=(y^5+1)/(y+1)`,
`Φ_7=R_7(y)`, `Φ_14=Φ_7(-y)`; `y^5≡±1`, `y^7≡±1` mod respective
moduli), and `t≡1(5)` notably hits `t=6`, in the `t≡0(6)` class R1
leaves untouched (density 1.0000, Computational §2). But each needs
its own polynomial-modulus induction (~40–60 ll. each) for the same
thinning-only payoff and more leaf-hypothesis bloat. **Defer.**
Revisit only after the generic transfer lands clean, at ≤1 check per
modulus pair, and only if the desk wants `t≡1(5)`/`t≡1(7)` subclasses.

**Stop/go:** GO for generic lemma, 2 checks. STOP if check 1 shows
`jacobiSym` reciprocity/`sq_one'` names have drifted beyond a
rename-level fix, or if anyone proposes expanding `y%257`/`y%65537`
residue Finsets (129 / 32768 residues — keep `jacobiSym ≠ -1` form
exactly like R1's 241). No residue-set expansion, no general-`k`
quantified leaf hypothesis (bloat, Computational §7(iv)).

## 3. Item 1: gap-two even–even — GO, 3 checks, descent is the whole risk

### Exact statement and leaf contact

"Even–even" = both **lengths** even, bases odd, bases differ by 2
(skeptic §3, ll.243–321; record ll.608–611, 655). Desk H3 orientation
(small base first, matching `R1.H3.R1.H1` even branch):
```
theorem gap_two_even_even {a m n : ℕ} (ha : 3 ≤ a) (haodd : Odd a)
    (hm : Even m) (hn : Even n) (hm2 : 2 ≤ m) (hn2 : 2 ≤ n) :
    repunit a m ≠ repunit (a+2) n
```
Skeptic's variables map as `y_S=a, x_S=a+2, N=m, M=n`. Note `m,n≥2`
(not just H3's `≥4`) is what the descent needs (`a ∣ a^{m/2}` needs
`m/2≥1`); `a≥3` odd excludes the degenerate `t=0`. Do not state it
with bases even (that case is mod-4 trivial, different proof) and do
not claim odd–odd (unproved, LTE absent from Mathlib; skeptic
ll.253, 286–294; record l.655).

Duplication: absent from every tree file (skeptic l.145, grep-verified
by me), absent from all checked scratch chunks; fencepost lengths
have opposite parity (`n` vs `2n-1`) so no overlap; chunk1/runge2 are
length-3-vs-odd; abc2/pell1 conditional/different shape. The claimed
author Lean verification (`noGapTwoEvenEven`) is **not in the
workspace and must not be cited** (skeptic ll.247–253). Literature:
plan notes only, no print source found — claim "not in tree files /
not found in print", not "new theorem" without qualification.
Leaf value: density-zero slice of `R1.H3.R1.H1` only; closes/splits
no leaf (skeptic ll.303–306). It is still the queue's only
unconditional infinite-family exclusion besides Jacobi thinning, and
the descent is reusable technique. Computational §6: no equality in
539,973 gap-two pairs (sanity only).

### Proof skeleton to formalize (audited by skeptic, gaps named)

`a=2t+1`, `U=a^{m/2}`, `V=(a+2)^{n/2}`. Cross identity gives
`tV²-(t+1)U²=-1`. Descent transform (desk variables):
`(U,V) ↦ (U',V') = ((2t+1)U-2tV, (2t+1)V-2(t+1)U)`, preserving the
equation; mod `a=2t+1`: `U'≡V`, `V'≡-U`, so "exactly one of `U,V`
divisible by `a`" swaps each step. Initially `a∣U`, `a∤V`
(`gcd(a,a+2)=1`, `a` odd). Termination at `(1,1)` (neither divisible)
contradicts the invariant. Load-bearing inequalities for `U>1`:
`U<V<U+U/(2t)` (from the equation), giving `0<U'<U`; and `V'>0`,
which is **not** formal — skeptic ll.268–277 supplies the argument
(`V'≤0` forces `(t+1)U²≤(2t+1)²`, but `U²-1=t(V²-U²)` with
`V≥U+1` forces `U>2t`, contradiction). Formalize as a standalone
generalized descent lemma over ℤ/ℕ (strong induction on `U`):
equation + positivity + exactly-one-divisible ⇒ False. That lemma,
not the repunit wrapper, is ~70% of the work. Estimate ~250 lines
(record l.655), odds clean within 3 checks ~60–70%.

**Stop/go:** GO, 3 checks, hard cap. Pre-write the descent lemma
statement + positivity proof on paper before check 1. STOP (bank the
partial, do not borrow reserve beyond 1 check) if after 2 checks the
errors are in the inequality/positivity core rather than API/elaboration
slips. STOP absolutely at odd–odd, at the `d∣y-1` generalization, and
at tube/genus add-ons (skeptic ll.318–321). Optional only-if-free:
even-base gap-two mod-4 corollary (~20 ll., same file, no extra
check) — cut it before cutting anything else.

## 4. Item 2: Jay H2 divisibility filters — mathematics CORRECT, leaf content ZERO, 1 conditional check

### Verification (Jay notation `R_m(x_J)=R_3(y_J)`, `jay-…filters.md:41-51`)

Divisor classification: `D∣R_3(y_J) ⇒ D%3=1 ∨ D%9=3` (prime factors
of `y²+y+1` are 3 or `≡1 mod 3`; `9∤`; so `v_3(D)≤1` and the
3-free part `≡1 mod 3`). I brute-checked `y<500`, all divisors, no
exception. Then, using `d∣m ⇒ R_d(x_J)∣R_m(x_J)=R_3(y_J)`:
`2∣m`: `x_J+1∣R_3(y_J)` odd ⇒ `2∣x_J`; `x_J≡1(3)` would give divisor
`≡2(3)`, impossible; `x_J≡8(9)` gives `9∣R_3`, impossible. ✔
`4∣m`: `x_J²+1∣R_4(x_J)∣R_3(y_J)`; `3∤x_J⇒x_J²+1≡2(3)` impossible,
so `3∣x_J`, with `2∣x_J` gives `6∣x_J`. ✔
`6∣m`: `x_J≡1(3)` excluded above; `x_J≡2(3)` gives
`3∣x_J+1` and `3∣x_J⁴+x_J²+1`, so `9∣R_6(x_J)∣R_3(y_J)`,
contradiction; hence `3∣x_J`, `6∣x_J`. ✔
`9∣m`: `x_J≡1(3)` gives `3∣R_3(x_J)`, `3∣R_3(x_J³)`, so
`9∣R_9(x_J)∣R_3(y_J)`, contradiction; hence `x_J≠1(3)`. ✔
All four correct. None closes `x_J≡0(6)` (Jay's own caveat, l.51).

### Duplication: every desk-leaf consequence is already in R1

Translate (`x_J=y` desk, `m=2t`):

| Filter (desk form) | Branch A `y%6=0` | Branch B `y%18=2, t%6=1, ∀d∣t d%6=1` |
|---|---|---|
| `2∣n ⇒ Even y ∧ y%3≠1 ∧ y%9≠8` | implied (`y%9∈{0,3,6}`) | implied (`y%9=2`) |
| `4∣n` (i.e. `t` even) `⇒ 6∣y` | already `y%6=0` | vacuous (`t` odd) |
| `6∣n` (i.e. `3∣t`) `⇒ 6∣y` | already `y%6=0` | vacuous (`3∤t`) |
| `9∣n` (i.e. `9∣t`) `⇒ y%3≠1` | implied | vacuous (`9∤t`) |

Ingredients also present: `succ_dvd_repunit_three` (`h2mod5.lean:44`)
is the `2∣m` divisibility in desk form; `repunit_dvd_of_dvd` l.37 is
the general step; divisor classification is a few-line corollary of
R1 `prime_dvd_x2x1` l.166 + `dvd_x2x1_mod_three` l.203 +
`not_nine_dvd` l.151 (not stated as one lemma in R1 — the only
packaging novelty). So: **no leaf strengthening, no new hypothesis
for either branch.** The one non-H2 use is `9∣n ⇒ y%3≠1` for odd `n`
(H1 side, `9∣n`, `n≥27` past Runge range) — narrowing only, H1 gate
is still Le; do not sell it as H1 progress.

### If formalized: exact desk-orientation bundle, 1 check, last priority

```
theorem h2_filter_two   (h : repunit x 3 = repunit y n) (hn : 2 ∣ n) :
    Even y ∧ y % 3 ≠ 1 ∧ y % 9 ≠ 8
theorem h2_filter_four  (h : repunit x 3 = repunit y n) (hn : 4 ∣ n) : 6 ∣ y
theorem h2_filter_six   (h : repunit x 3 = repunit y n) (hn : 6 ∣ n) : 6 ∣ y
theorem h2_filter_nine  (h : repunit x 3 = repunit y n) (hn : 9 ∣ n) : y % 3 ≠ 1
```
(Standalone, no `2≤y` needed; proof via divisor classification +
`repunit_dvd_of_dvd` + `ZMod 9`/`decide` residue checks, ~60–100 ll.
appended to an `h2mod5`-style file.) Value is Jay-requested
completeness and orientation insurance, honestly labelled
corollary-of-R1. **Stop/go:** GO only with a leftover check after
items 1–2; STOP/cut first under any budget pressure; never spend
reserve here; never state in Jay variables in a desk-facing file.

## 5. Item 3: fencepost generalization `(n, k(n-1)+1)`, k=3 — NO-GO this round

Exact would-be statement: `R_n(y) ≠ R_{3n-2}(x)` for `n≥4`, `x,y≥2`
(family `(4,10),(5,13),(6,16),…`; `n=3` is `(3,7)`, already case37).
Duplication: not in tree/scratch (fencepost.lean is ratio-2 only,
ll.330,369), but **literature-closed**: ratio
`(long-1)/(short-1)=3` no-solutions is Bennett–Garbuz–Marten Thm 6
(skeptic ll.205–208), as ratio-2 was Karanicoloff/BGM — so even a
clean proof is "Lean-new, literature-known", density-zero length-ratio
slice across H3 leaves, closes nothing.

Not clean — my fencepost test: the k=2 fences
`x²+(x-1)/d < y < x²+x/d` (`d=n-1`, fencepost.lean ll.344–367)
generalize naively to `y₁=x³+x²/d`, but `R_{d+1}(y₁) > R_{3d+1}(x)`
**fails for every tested `d=2..12, x=2..8`** (exact fractions):
matching the `x^{3d-2}` coefficient forces a second term,
center `y_c = x³ + x²/d + ((d+1)/(2d²))x`, root offset from `y_c`
is `O(1)` (≈ -0.06…-0.13 in tests), and the trap interval
`(y_c-1/d, y_c+1/d)` contains an integer in 3938 of the tested
`(d,x)` with `d<200, x<500` — so the k=2 `omega` closure has no
k=3 analogue at this width. The real mechanism is Jay's Laurent
p-adic valuation (`jay-…filters.md:31-33`: `v_p(denom c_j)` strictly
increasing), i.e. a Runge-coefficient-style chunk with padic
valuation API, plausibly 300+ lines and a design round of its own.
Odds of clean k=3 within 2 checks: <25%. **Allocate 0.**
Future go criteria (all required): Proof Architect design with exact
Laurent coefficients `c_j` for k=3, named Mathlib `padicValNat` API,
line estimate ≤300, and Jay explicitly accepting literature-known
status. Until then, any k≥3 fencepost claim should be rejected at
the gate unless it explains where the `αx` term and the integer in
the trap interval went.

## 6. Risks / discipline reminders

- Thinning ≠ closure (Jacobi, filters, mod-5): CRT witness
  (Computational §4.3) caps every congruence item in this queue.
- Literature-known ≠ Lean-new ≠ desk-valuable: gap-two (no print
  source found, density-zero), Jacobi 257 (Lebesgue-style, R1 already
  has the package shape), k=3 (print-closed) must be reported in
  exactly those terms.
- Unverified-input creep: jangojangojango odd–odd/tube/genus and the
  claimed gap-two Lean source stay uncited (skeptic §6).
- Toolchain drift scratch vs submission pin remains owed on any
  chunk promoted beyond scratch (record, Rounds 6–8 risks).

**Bottom line:** spend 2 on Jacobi generic even-`a` (257+65537),
3 on gap-two even–even, 1 conditional on Jay filters in desk
orientation, 0 on fencepost k=3, hold 2 reserve for diagnosed
repairs to the first two. Expected yield: one H2 density refinement
+ one H3 infinite-fragment exclusion, both honestly labelled;
no leaf closure is on offer in this queue.
