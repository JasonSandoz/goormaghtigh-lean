# Round 7 — Adversarial Skeptic: H2/H3 exclusions

Dr. Ruth Varga. Job: kill weak claims, find duplication, check novelty.
No Lean checks run. Files read in full: `lab/tree/R1.lean` (64),
`R1.H2.R1.lean` (927), `R1.H2.R2.lean` (148), `R1.H3.R1.lean` (231),
`proofs-R1.H2.R2.H1.lean` (46), `research-record.md` (550), `agent.txt` (247).

**Notation (desk, used throughout unless stated).** H2: `repunit x 3 =
repunit y n`, `n` even, so `y < x`, `y` even. H3: `repunit x m =
repunit y n`, `m,n ≥ 4`; in `R1.H3.R1` ordered `x < y`, hence `n < m`.
Literature (Bennett et al.) uses the opposite convention: `R_m(x) =
R_n(y)`, `m > n > 2`, `y > x`, i.e. their `n` is the *short* length and
their `y` the *large* base. Every literature statement below is
translated; untranslated transcriptions of "(3,6)"-type claims are how
this round will fool itself.

## Verdict up front

1. **H2 is already deep on main.** `R1.H2.R1` is not a parity split; it
   is 927 lines ending in two heavily constrained leaves (below). A
   naive H2 attack redoes essentially the whole elementary package.
2. **H3 is shallow on main** (231 lines: ordering, parity, coprimality,
   growth, `(y+1)` divisibility). There is real room for a divisor/
   mod-4 package there — but it is mathematically standard, and several
   attractive H3 sub-families are already closed in print by heavy
   machinery.
3. **Neither H2 nor H3 is closed in print, and no infinite sub-family
   of H2 is.** Yuan/He are odd-length only. The even-length length-3
   case is open from `n = 10` on (`n = 4` elementary on main; `n = 6, 8`
   closed in print by Bennett–Garbuz–Marten, not in Lean).
4. **Gap-two buys almost nothing**: a density-zero exclusion in one H3
   leaf (even–even), a trivial mod-4 corollary in H2, and the odd–odd
   case — the one that would matter for H3's general leaf — is not
   proved anywhere accessible to us.
5. Odds: full solve <0.1%, H2 closure <0.5%, H3 closure <0.5%, useful
   partial this round 40–60% (details §5).

---

## 1. Duplication audit

### 1.1 What `R1.H2.R1.lean` already proves (do not redo)

Header summary ll.6–37 is accurate against the code. Lemma inventory:

- Repunit API: `repunit_succ` l.85, `repunit_add` l.89,
  `repunit_three` l.97, `repunit_succ'` l.102,
  **`repunit_two_mul` l.109** (`repunit y (t+t) = (y+1) * repunit (y^2) t`),
  **`repunit_mul` l.117** (`repunit b (d*k) = repunit b d * repunit (b^d) k`
  — the general `d ∣ n` divisibility, in equality form),
  **`repunit_double` l.125** (`repunit y (t+t) = repunit y t * (y^t+1)`),
  `repunit_mod_of_one` l.130, `geom_identity` l.137.
- Mod-3 package: `three_dvd_iff` l.144, `not_nine_dvd` l.151
  (`9 ∤ x^2+x+1`), `odd_x2x1` l.158, **`prime_dvd_x2x1` l.166**
  (every prime `p ∣ x^2+x+1` is `3` or `≡1 mod 3`),
  `dvd_x2x1_mod_three` l.203 (every divisor prime to 3 is `≡1 mod 3`).
- `cube_contra` l.223, **`no_four` l.236** (`n = 4` impossible, the
  pronics/cube-squeeze argument), `not_square` l.272 (`y-1` is not a
  square, via `(2y^t)^2 - (y-1)(2x+1)^2 = 3y+1`), **`cube_split` l.300**
  (`y = ab`, coprime, `a^3 ∣ x-y`, `b^3 ∣ x+y+1`).
- Cyclotomic/Jacobi package ll.343–747: `repunit_four_mul_mod` l.343,
  `repunit_mod_sq_add_one` l.358 (`y^2+1 ∣ N` when `t` even, assembled
  ll.817–822), `jacobi_seventeen` l.380 + `jacobi_residues` l.420
  (`t` odd ⇒ `y mod 17 ∈ {0,2,3,4,5,6,8,12,13}`), `jacobi_transfer`
  l.432, `repunit_mod_phi3` l.457, `repunit_mod_phi6` l.477,
  `jacobi_thirteen` l.498 / `residues_thirteen` l.531 (`t≡1 mod 3` ⇒
  `y mod 13 ∈ {0,2,3,4,6,7,12}`), `jacobi_twentyone` l.514 /
  `residues_seven` l.541 (`y mod 7 ∈ {0,2,5,6}`), `jacobi_transfer'`
  l.556, `repunit_mod_phi6'` l.577, `repunit_mod_phi12` l.600,
  `jacobi_fiftyseven` l.629 / `residues_nineteen` l.682 (`t≡2 mod 3`,
  `3∣y` ⇒ `y mod 19 ∈ {0,5,6,8,9,12,13,14,15,17}`), `jacobi_241` l.651
  (`t≡1 mod 6` ⇒ `J(4y+1|241) ≠ -1`), `seven_of_two_mod_three` l.701.
- `main` ll.748–925 derives, before splitting: `y` even (ll.756–761);
  both factorizations and `y+1 ∣ N` (ll.763–765); `y ≢ 1 mod 3`
  (ll.767–770); `N = (y^2+y+1) + y^3 * repunit y (n-3)` (ll.772–779);
  `y < x` (ll.781–788); `n ≥ 6` via `no_four` (ll.790–794);
  `x(x+1) ≡ y+y^2 (mod y^3)` (ll.796–802);
  `(x-y)(x+y+1) = y^3 * repunit y (n-3)` + cube split (ll.804–810);
  `N ≡ n (mod y-1)` (ll.812–815); the Jacobi conclusions (ll.823–828).

The two open leaves (ll.49–60, 70–81) are therefore:

- **H2.R1.H1**: `y ≡ 0 mod 6`, `t ≥ 3` (`n ≥ 6`), `y < x`, `x ≢ 1 mod 3`,
  all prime factors of `N` `≡1 mod 3`, cube split, `x(x+1) ≡ y+y^2
  (mod y^3)`, `N ≡ 2t (mod y-1)`, `y^2+1 ∣ N` if `t` even, and the
  mod-17/7/13/19/241 Jacobi restrictions by `t mod 6` class.
- **H2.R1.H2**: `y ≡ 2 mod 18`, `y ≥ 20`, `t ≡ 1 mod 6`, **every
  divisor `d ∣ t` has `d ≡ 1 mod 6`** (ll.893–910, via `repunit_mul`),
  hence `t ≥ 7`, `n ≡ 2 mod 12`, `n ≥ 14`; `x ≡ 1 mod 3`, `y-1` not a
  square, `3 ∥ N` exactly, cube split, and unconditional mod-17/13/7/241
  restrictions.

Consequences a naive attack will miss: in branch H2, `n ∈ {6,8,10,12}`
is *already* excluded in Lean; in branch H1 it is not. Any "new"
exclusion must be checked against both leaves separately.

Also on main: the competing reduction `R1.H2.R2` (148 lines) proves
`y` even, `y ≠ 2` for all even `n ≥ 4` (`elim_base_two_even` l.74, the
`(2^{k+1}-(2x+1))(2^{k+1}+(2x+1)) = 7` argument), `y < x`,
`y ∣ x(x+1)` (ll.106–146), and splits `n = 4` vs `n ≥ 6`; the `n = 4`
leaf is proved in `proofs-R1.H2.R2.H1.lean` (cube factors, ll.12–46).
**Do not attack `R1.H2.R2.H2`**: it is the same theorem as H2 with
strictly weaker hypotheses than the `R1.H2.R1` leaves. Work that only
reaches R2 strength is duplicated work with extra steps. (Note
`y ∣ x(x+1)` is in R2 but not stated in R1's leaves; it is a trivial
corollary of `N ≡ 1+y (mod y^2)`-type expansion — recovering it inside
R1 is bookkeeping, not a result.)

### 1.2 What `R1.H3.R1.lean` already proves

Much less. Inventory: strict monotonicity in base l.34, monotonicity
in digits l.42, geometric identity `(y-1) * repunit y n + 1 = y^n`
l.47, `repunit y n = 1 + y * repunit y (n-1)` l.61, coprimality
`(repunit y n).Coprime y` l.71, growth `y^(n-1) < repunit y n` l.82
and `repunit y n < y^n` l.93, parity mod 2 for even/odd base
ll.100–118, **`(y+1) ∣ repunit y (2k)` l.120**. `main_ordered`
ll.161–222: ordering `x < y ⇒ n < m`, cross identity
`(y-1)(x^m-1) = (x-1)(y^n-1)` (ll.173–180), `N` coprime to `x*y`
(ll.181–183), growth bounds (ll.184–187), parity forcing, three leaves:

- **H3.R1.H1** (even repunit, ll.135–141): `x,y` odd, `m,n` even,
  `4 ≤ n < m`, `6 ≤ m`, `(x+1) ∣ N`, `(y+1) ∣ N`, cross identity.
  Note: it does *not* carry the coprimality or growth bounds.
- **H3.R1.H2** (Mersenne, ll.144–149): `2^m - 1 = repunit y n`,
  `3 ≤ y`, `4 ≤ n < m`, `Odd y → Odd n`, cross identity.
- **H3.R1.H3** (general odd, ll.152–159): `3 ≤ x < y`, `4 ≤ n < m`,
  `Odd x → Odd m`, `Odd y → Odd n`, coprimality, growth, cross identity.

Absent from H3 file (grep-verified): general `d ∣ n` divisibility,
factorization equalities/cofactors, any mod-4 statement, any
Jacobi/quadratic-residue obstruction, any prime-divisor congruence,
any cube/power split, gap conditions. That absence is the round's
only real estate — and it is standard mathematics, so "absent from
the file" must not be reported as "new".

### 1.3 Coordinator candidate ideas vs. the files

| Candidate | H2 (`R1.H2.R1`) | H3 (`R1.H3.R1`) | Verdict |
|---|---|---|---|
| `d ∣ n` divisibility `R_d(y) ∣ R_n(y)` | **Present**: `repunit_mul` l.117 (equality form); used ll.896–898 to force every `d ∣ t` to be `≡1 mod 6` in branch H2 | Absent (only even case via l.120) | Duplicate in H2; trivial-to-add in H3, zero novelty |
| `(1+y) ∣ R_n(y)`, `n` even | **Present**: `repunit_two_mul` l.109, `hdy1` l.765; drives `y ≢ 1 mod 3` | **Present**: `add_one_dvd_repunit_even` l.120, applied to both bases ll.205–208 | Fully duplicate |
| Even-length factorization | **Present, both forms**: `(y+1)·R_t(y^2)` l.109 and `R_t(y)·(y^t+1)` l.125, assembled ll.763–764 | Divisibility only; cofactor not named | Duplicate in H2; naming the H3 cofactor is bookkeeping |
| Mod-4 / QR obstructions | QR **present and deep**: Jacobi ll.380–747, residues mod 17/13/7/19/241, `y^2+1 ∣ N`, `y-1` non-square l.272. Plain `y mod 4`/`x mod 4` not a leaf hypothesis, but it is a one-line corollary (`R_{2t}(y) ≡ 1` or `3 mod 4` according as `y ≡ 0` or `2 mod 4`; `x^2+x+1 mod 4` then fixes `x mod 4` to two classes) | **Absent**: only mod 2 (ll.100–118). Mod-4 synchronization is genuinely not in the file (see §4) | Duplicate in H2; absent-but-weak in H3. Finite-modulus density cuts cannot close a leaf (record, Round 1 dead ends) |
| Composite-length reduction | Divisor constraints **present** (branch H2: all `d ∣ t` are `≡1 mod 6`, ll.893–910; `t` even ⇒ `y^2+1 ∣ N`). Branch H1 has no divisor-of-`t` restriction because `R_d(y^2) ≡ 1 mod 3` gives nothing there | Absent beyond even | "Reduction to prime length" is **false** (§4.3); divisor constraints duplicate in H2 |
| Gap-two (`x-y=2` / `y-x=2`) | Absent (grep: no gap statement in any tree file) | Absent | Not duplicate, but see §3: in H2 it is a trivial mod-4 corollary; in H3 it touches one leaf at density zero |

One more duplication trap: the lab's own scratch (`chunk1.lean` API,
`runge2.lean`, `pell1.lean`) re-proves repunit API that `R1.H2.R1`
ll.85–137 already has. Porting lab lemmas into an H2/H3 submission
without checking ll.85–137 first will duplicate.

## 2. Novelty / literature: what is already closed in print

**H2 as a whole: open.** Yuan 2005 (J. Number Theory 112, 20–25)
settles length 3 vs *odd* length only; He 2009 (Glasnik Mat. 44(1),
1–6, local copy `lab/he-2009-glasnik-44-1-1-6.txt`) Theorem 1 is
explicitly "with `n` odd" and its proof (Pell equation in
`y^((n-1)/2)`) does not survive `n` even. Le's gcd lemma (He Lemma 4)
is parity-free — exceptional solution, `x > y > 1`, `n > 3` ⇒
`gcd(x,y) > 1` and `y ∤ x` — so it *would* apply to H2 and would add
`gcd(x,y) > 1`, which is in neither H2 leaf. But Le 2002's proof is
still unobtained (record, Rounds 6–8) and there is no Pell
contradiction waiting on the even side; citing "Yuan" for any even-`n`
claim is a fatal error, and citing Le without its proof is a named
hypothesis, not a result.

Closed H2 sub-families in print (all heavy, none Lean-usable):

- `n = 4`: elementary, already on main (`no_four` l.236). Closed
  everywhere; remove from all lists.
- **`n = 6` and `n = 8`: closed in print** by Bennett–Garbuz–Marten,
  *Goormaghtigh's equation: small parameters*, Publ. Math. Debrecen 96
  (2020), 91–110, Theorem 4(6): `(n,m) ∈ {(3,6),(3,8)}` in their
  (short,long) notation = desk length-3 vs even length 6 or 8. Proof:
  Diophantine approximation + computation (their §5). In Lean, branch
  H2.R1.H2 already excludes `n = 6,8` (via `n ≥ 14`); branch H2.R1.H1
  (`y ≡ 0 mod 6`, `t = 3,4`) does **not**. So "prove `n = 6`" is
  literature-duplicate and formalization-infeasible by their route;
  an elementary Lean proof would be new but see §4.1 for why the
  squeeze cannot do it (genus 2 and 3 hyperelliptic curves
  `X^2 = 4R_6(y)-3`, `X^2 = 4R_8(y)-3`).
- `n ≥ 10` even: **open in print**, as far as this search found. The
  two Bennett et al. machines both miss it exactly: Bennett–Gherga–
  Krešo, *An old and new approach to Goormaghtigh's equation*, Trans.
  Amer. Math. Soc. 373 (2020), 5707–5745, Theorem 2 solves short
  length `n ∈ {3,4,5}` *subject to* `gcd(m-1,n-1) > 1`; for short
  length 3 that condition is `gcd(m-1,2) > 1`, i.e. `m` odd — Yuan's
  parity again. H2 is precisely the complementary case `gcd = 1`.
  Bennett–Garbuz–Marten Theorem 4(5) (`gcd(m-1,n-1) > 1`, long length
  `≤ 50`) likewise never touches H2; Theorem 4(4) (consecutive lengths,
  short `≤ 17`) touches only `(3,4)`. Their Theorem 3 (large base
  `≤ 10^5`, i.e. desk H2 `x ≤ 10^5`) and Grantham's prime search to
  `10^700` are bounds, not closures, and not formalizable here.
- Ljunggren does not close any of H2: Nagell–Ljunggren squares say
  `R_n(y)` a square only for `(y,n) = (7,4), (3,5)`; in H2,
  `N = x^2+x+1` is strictly between `x^2` and `(x+1)^2`, never a
  square, so the theorem is vacuous here. Bugeaud–Mihăilescu-type
  perfect-power restrictions are likewise about `N` being a perfect
  power, which H2 never forces. Anyone proposing "apply Ljunggren to
  H2" has confused the equation's shape.

**H3 sub-families closed in print** (desk lengths `(short,long)`,
`4 ≤ short < long`; all heavy):

- Consecutive lengths `(k,k+1)`, `4 ≤ k ≤ 17`: Bennett–Garbuz–Marten
  Thm 4(4). In particular `(4,5), (5,6), …, (17,18)` are
  literature-closed. A round target of "(4,5) by squeeze" duplicates
  print (and the squeeze fails anyway, §4.1).
- `gcd(long-1, short-1) > 1` and `long ≤ 50`: BGM Thm 4(5).
- Short length 4, `long ≡ 1 mod 3` (i.e. `(4,7), (4,10), (4,13), …`),
  all `long`: Bennett–Gherga–Krešo Thm 2 (`gcd(m-1,3) > 1`).
- Short length 5, `long` odd (`(5,7), (5,9), (5,11), …`), all `long`:
  BGK Thm 2 (`gcd(m-1,4) > 1`). Note `(5,6)` is consecutive-closed
  above; `(5,8), (5,10), …` (long even) remain open.
- `(long-1)/(short-1) = 3` exactly (`(4,10), (5,13), (6,16), …`): no
  solutions, BGM Theorem 6 (extending Karanicoloff's ratio-2 result;
  ratio 2 with short `≥ 4` means `(4,7), (5,9), …`, also closed).
- Large base `≤ 10^5`: BGM Thm 3. Fixed bases: He–Togbé bound lengths
  by `O((log y)^2 log log y)` and at most one solution per base pair —
  a bound, not a closure, and Baker-type (linear forms in logarithms),
  not Mathlib material. Nesterenko–Shorey / Bugeaud–Shorey give
  effective bounds when `gcd(m-1,n-1)` is large relative to the ratio;
  again bounds, again deep.
- Finiteness of H3 (or H2, or the whole conjecture) is **open
  unconditionally**; BGM p.1: "the number of such solutions is not
  known to be finite, even if one fixes one of the variables".
  Davenport–Lewis–Schinzel gives finiteness per *fixed length pair*
  (Siegel), ineffective in general. Any round claim of the form
  "finiteness, hence finite check" without fixing both lengths is
  false; with both lengths fixed it is a genus-`≥1` curve problem,
  not a check.

Sources: BGM PDF (local `lab/bennett-garbuz-marten-2020-…pdf`;
https://www.math.ubc.ca/~bennett/BeGaMa-PMD-2020.pdf), BGK
(https://www.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf), Grantham
(https://arxiv.org/html/2410.03677v3), He 2009 local text, Yuan via
He Thm 1 and R1 header ll.10–13. Novelty claim discipline: a Lean
proof of a print-closed case is "Lean-new, literature-known" and must
be reported as such; it earns desk credit only if it closes/splits a
leaf, which `(3,6)`-type results do not (leaf quantifies over all
even `n`).

## 3. Gap-two audit (jangojangojango)

Source: `agent.txt` notes 2026-12-03T16:25 (gap-two), 16:29 (genus),
16:36 (tube). These are PLAN notes: "written proofs, not Lean
submissions". The even–even case is claimed Lean-verified by the
author (`GoormaghtighSquareGap.noGapTwoEvenEven`, SHA-256 given) but
the source is **not in the workspace and was not found on the web**;
we cannot verify it and must not cite it as proved. The odd–odd case
is deferred to desk note #1109295, which is not in `agent.txt` and
was not found by web search. **As far as accessible evidence goes,
odd–odd gap-two is unproved.**

Reconstruction (their notation: `x > y > 1`, `R_M(x) = R_N(y)`,
`x = y+2`; hence `M < N` and `x,y` same parity):

- *`y` even* (so `x` even): sound and trivial. For even base `z ≥ 2`
  and length `≥ 2`, `R(z) ≡ 1 mod 4` if `z ≡ 0 mod 4` and `≡ 3 mod 4`
  if `z ≡ 2 mod 4` (higher terms divisible by 4). `x = y+2` flips the
  class, so the repunits differ mod 4 regardless of lengths.
- *`y` odd*: both repunits have parity = length parity, so `M,N` same
  parity. *Even–even*: write `y = 2t+1`, `U = x^{M/2}`, `V = y^{N/2}`.
  From `(y-1)(U^2-1) = (x-1)(V^2-1)` with `y-1 = 2t`, `x-1 = 2t+2`:
  `F(U,V) := tU^2 - (t+1)V^2 = -1`. The map
  `(U,V) ↦ ((2t+1)U - 2(t+1)V, (2t+1)V - 2tU)` preserves `F`
  (determinant 1; multiplication by the unit `(√(t+1)-√t)^2` in the
  associated quadratic form). I checked the descent steps the note
  omits: for `V > 1`, `F = -1` gives `V < U < V + V/(2t)`, hence the
  new second coordinate `V'` satisfies `0 < V' < V`; positivity of
  `U'` needs an argument (it fails at the base pair `(1,1)`, where
  `U' = -1`), but it holds for `V > 1`: `U' ≤ 0` would force
  `(t+1)V^2 ≤ (2t+1)^2`, i.e. `V^2 ≤ 4t` up to a unit, while
  `V^2 - 1 = t(U^2-V^2)` with `U ≥ V+1` forces `V > 2t`,
  contradiction. So descent terminates at `V = 1`, forcing `U = 1`.
  Mod `y = 2t+1`: `U' ≡ -V`, `V' ≡ U`, so "divisible by `y`" swaps
  coordinates each step; initially `y ∣ V`, `y ∤ U` (`gcd(y,y+2)=1`),
  so exactly one coordinate is divisible at every step — contradicting
  termination at `(1,1)`. **Even–even descent is sound** (modulo the
  positivity step above, which the note does not state). The stated
  generalization (gap `d ∣ y-1`, even lengths, `gcd` condition
  propagating a divisor of `2t+1`) is the same mechanism and equally
  narrow.
- *Odd–odd*: no proof available to us. The norm trick dies here:
  the equation becomes `t·x^M - (t+1)·y^N = -1` with `M,N` odd `≥ 3`,
  and the unit-descent transform does not preserve being an `M`-th /
  `N`-th power. Elementary congruences give only restrictions
  (e.g. `y ∣ 2^{M-1}-1` from mod `y`; mod 4 forces `M ≡ 1` or
  `N ≡ 1 mod 4` according as `y ≡ 3` or `1 mod 4`), no contradiction.
  Treat "gap two is impossible in every parity" as **one-third proved
  (even bases, trivial), one-third sound-but-unsubmitted (even–even),
  one-third missing (odd–odd)**.

**What formalizing it buys, leaf by leaf:**

- H2 leaves: gap-two means `x = y+2` with `y` even, lengths `3` vs
  even. This is the trivial mod-4 case above — *not* the descent.
  Formalizing jangojangojango's descent buys literally nothing in H2;
  the mod-4 corollary is a few lines and excludes a density-zero slice
  (`x-y=2` against leaves that already force `y ≥ 6`/`20` and strong
  congruence conditions; note `x = y+2` is already incompatible with
  branch H2's `y ≡ 2 mod 18`, `x ≡ 1 mod 3`? `y≡2 mod 3 ⇒ x≡1 mod 3`:
  compatible. With cube split `a^3 ∣ x-y = 2`, so `a = 1`; `b^3 ∣
  x+y+1 = 2y+3` with `b ∣ y`: possible a priori. So mod 4 is the
  actual killer, and it is not in the leaf hypotheses.)
- H3.R1.H1 (even branch, `x,y` odd, `m,n` even): gap `y-x=2` is
  exactly even–even. The descent would exclude it. Density zero;
  closes no leaf; splits no leaf (the leaf has no gap hypothesis to
  discharge).
- H3.R1.H2 (Mersenne, `x=2`): gap-two means `y=4`; killed by mod 4
  (`R_n(4) ≡ 1`, `2^m-1 ≡ 3 mod 4`). Trivial corollary of §4.4.
- H3.R1.H3 (general odd): gap-two with both bases odd and lengths odd
  is the missing odd–odd case; both bases even is mod-4-trivial.
  So the descent does **not** touch the hard part of this leaf.

Tube and genus notes, briefly: the genus formula
`2g = (A-1)(B-1) - (gcd(A,B)-1)`, `A=m-1`, `B=n-1`, is (by the author's
own note) a complement to Davenport–Lewis–Schinzel, i.e. classical
fixed-pair finiteness; it excludes no leaf and its Lean cost
(Riemann–Hurwitz for the fiber-product curve) is enormous. The tube
exclusions rest on He–Togbé and Nesterenko–Shorey bounds — deep,
unformalized, and they exclude neighborhoods of rational-power
curves, not leaves. Neither is a round target. Quoting any of the
three notes as established results in our record would repeat the
unverified-input creep the record already warns against.

## 4. Attacks on the round's likely targets

### 4.1 Fixed even-`n` squeeze (H2 `n=6,8,10,…`; H3 fixed pairs)

Strongest objection: **the squeeze is parity-blocked, and that is the
whole difficulty.** Runge squeezing worked for length 3 vs odd length
because `(2x+1)^2 = 4R_{2k+1}(y) - 3` is a polynomial of even degree
`2k` with a polynomial square root approximation. For H2, `n = 2t`:
`(2x+1)^2 = 4R_{2t}(y) - 3` has degree `2t-1`, odd; `x ≈ y^{t-1/2}`,
and the curve `X^2 = 4R_{2t}(y)-3` is hyperelliptic of genus `t-1`
(`n=6`: genus 2; `n=8`: genus 3; `n=10`: genus 4). There is no
polynomial squeeze; integral points on genus-`≥2` curves are
Chabauty/Baker territory — exactly how BGM closed `(3,6),(3,8)`, and
why `(3,10)` is open. Same for H3 fixed pairs: genus
`g` with `2g = (m-2)(n-2) - (gcd(m-1,n-1)-1)` (e.g. `(4,6)`: `g=4`);
Runge's method needs `gcd(m-1,n-1) > 1`-type structure to get an
effective elementary bound, which is the BGK/BGM hypothesis, not a
squeeze. Evidence that would answer this: an explicit factorization
of `4R_{2t}(y)-3` or of `R_{2t}(y)` into near-coprime factors each of
which is forced to be a square/norm with linked parameters (see
§4.3), or a Chabauty computation — neither is a Lean sprint. A
"uniform squeeze for even `n`" claim should be rejected on sight
unless it explains where the half-integer exponent went.

### 4.2 Zsigmondy / primitive prime divisors

Strongest objection: **the conclusion is too weak by orders of
magnitude, and the strong part is already in the file.** A primitive
prime `p ∣ y^n-1` (`ord_y(p) = n`, exceptions `(y,n)=(2,6)` and
`n=2` cases) satisfies `p ≡ 1 mod n`. In H2, `p ∣ x^2+x+1` forces
`p = 3` or `p ≡ 1 mod 3` — already `prime_dvd_x2x1` l.166 — so
Zsigmondy adds only `lcm(n,3) ∣ p-1`, i.e. `p ≥ lcm(n,3)+1`, against
`N ≈ y^{n-1}`. No size contradiction is possible: the primitive part
`Φ_n(y) ≈ y^{φ(n)}` with `φ(n) < n-1` fits comfortably inside `N`.
In H3, primitive primes on both sides give `m ∣ p-1`,
`ord_y(p) ∣ n` etc. — divisibility relations with no contradiction
(the two orders live in the same `p-1` and simply coexist). The
Jacobi obstructions already on main (mod 17/13/7/19/241) are strictly
stronger finite-modulus information than `p ≡ 1 mod n`. Evidence that
would answer this: a proof that the *whole primitive part* `Φ_n(y)`
(not one prime) must divide a smaller quantity, or must itself be
`≡1 mod 3` in every factor with a size bound `Φ_n(y) > x^2+x+1` in
some range — the latter is asymptotically false for fixed `n` as
`y→∞` and for `n→∞` at fixed `y` needs `φ(n)` vs `n` bookkeeping
that fails for prime `n` (`φ(n)=n-1`, `Φ_n(y) = R_n(y)` exactly).
Formalization cost is also real: the record (Round 1) grep-verified
Zsigmondy absent from Mathlib; a web search this round surfaced a
TauCeti file (`TauCeti/NumberTheory/PrimitivePrimeDivisors/
Zsigmondy.lean`), but whether it is importable in the submission
pin is unverified — do not budget around it until someone checks the
import. Payoff ≪ cost, as Round 1 already concluded.

### 4.3 Composite-length reduction

Strongest objection: **the reduction is false; only divisor
constraints exist, and H2 already has them.** `R_{dk}(y) = R_d(y) ·
R_k(y^d)` exhibits a divisor, not a smaller Goormaghtigh pair: the
cofactor `R_k(y^d) > 1`, and the other side (length 3, prime) does
not split to match. There is no implication from `R_3(x) = R_6(y)` to
any length-3-vs-length-3 or prime-length equation. What composite
length actually gives is: every `R_d(y)` (`d ∣ n`) divides `N`, hence
inherits `N`'s prime-divisor restrictions — in H2 branch H2 this is
already harvested to `d ∣ t ⇒ d ≡ 1 mod 6` (ll.893–910); in branch H1
mod 3 gives nothing (`R_d(y^2) ≡ 1 mod 3` when `3 ∣ y`), and a new
idea would need a modulus where `R_d(y^2)` is constrained *and*
`x^2+x+1` is restricted — that is precisely the Jacobi package's job,
already done for `d`-classes mod 6. The near-coprime factorization
`N = (y+1)·R_t(y^2)` with `gcd(y+1, R_t(y^2)) ∣ t` (since
`y ≡ -1 ⇒ R_t(y^2) ≡ R_t(1) = t`) is *not* stated in the file and is
the one genuinely addable structural fact here — but be honest about
its force: `N = x^2+x+1` is a norm from Eisenstein integers, not a
square, so near-coprime factors are each norms (representable as
`a^2-ab+b^2`) with no contradiction; extracting one requires a Thue
equation / Eisenstein descent linking the representations, which is
a research step, not a lemma. Evidence that would answer this: a
worked Eisenstein-integer argument showing `y+1` being a norm with
the specific cofactor `R_t(y^2)` forces a smaller solution or a
congruence beyond mod 17/13/7/19/241. In H3, composite-length divisor
constraints are absent from the file and cheap to add, but they
constrain density, not existence.

### 4.4 Mersenne branch (H3.R1.H2: `2^m - 1 = R_n(y)`, `4 ≤ n < m`)

Strongest objection: **every classical theorem with "Mersenne" or
"repunit" in the name is about a different equation.**
Ramanujan–Nagell is `2^m - 7 = x^2` (length-3/base-2 shape, already
used in H1's `y=2` leaf and inside H2's `not_square`); Catalan/
Mihăilescu needs a perfect power on one side (`R_n(y)` is not one);
Ljunggren needs `R_n(y)` to be a perfect power (it isn't forced to
be). Zsigmondy on both sides gives `p ≡ 1 mod m`, `p ∣ R_n(y)` and
`q ≡ 1 mod n`, `q ∣ 2^m-1`, i.e. order relations `ord_y(p) ∣ n`,
`ord_2(q) ∣ m` — compatible, no contradiction, and `m ≈ n log_2 y`
makes size arguments vacuous. What *is* available cheaply and absent
from the file: mod-4. `2^m-1 ≡ 3 mod 4` (`m ≥ 2`); even `y` gives
`R_n(y) ≡ 1 mod 4` if `y ≡ 0 mod 4`, `≡ 3 mod 4` if `y ≡ 2 mod 4`
(`n ≥ 2`). Hence **even `y` must satisfy `y ≡ 2 mod 4`** — in
particular `y = 4` (the gap-two case) and all `y ≡ 0 mod 4` are
excluded. Similarly mod-4 synchronization in H3.R1.H1 (`x,y` odd,
`m,n` even): base `≡3 mod 4` with even length gives `N ≡ 0 mod 4`;
base `≡1 mod 4` gives `N ≡ length mod 4 ∈ {0,2}`; so if either side
is `≡2 mod 4` then both bases are `≡1 mod 4` and both lengths
`≡2 mod 4`. These are real, absent, Lean-cheap — and they are
density cuts. Evidence that would make the Mersenne branch move: an
order argument forcing `m ∣ n` or `n ∣ m` (no such argument is known
to me; the orders are of different bases modulo different primes), or
an LTE/valuation argument at a prime dividing both `2^d-1` (`d ∣ m`)
and `R_n(y)` with controlled multiplicity. Absent that, this leaf is
as open as the conjecture: it contains e.g. lengths `(n,m) = (4,6)`
with `y` odd/even unconstrained beyond the above, a genus-4 curve.

## 5. Odds (this round, H2/H3 exclusions only)

- **Full solve: <0.1%.** Unchanged. Finiteness is open; both leaves
  contain print-open cases (`(3,10)` in H2; `(4,6)`, `(5,8)` in H3).
- **H2 closure: <0.5%.** Would require solving length-3 vs even
  length `≥ 10`, open in print, where the two Bennett machines
  provably do not apply (`gcd(m-1,2)=1`) and the squeeze is
  genus-blocked. No elementary route is known; claiming one needs
  the §4.1 evidence first.
- **H3 closure: <0.5%.** Contains print-open length pairs and the
  Mersenne branch; closure is at least as hard as H2.
- **Useful partial: 40–60%**, where "useful" = a new reduction/
  exclusion that (a) is not already in the tree files per §1.3,
  (b) is not merely a print-closed case restated, and (c) plausibly
  earns desk credit as a split or a strengthened leaf. Candidates
  that meet (a)–(b): H3 divisor package (`d ∣ n` constraints +
  near-coprime factor gcds), H3 mod-4 synchronization + Mersenne
  `y ≢ 0 mod 4`, H2 factor-gcd `gcd(y+1, R_t(y^2)) ∣ t` added to both
  leaves, gap-two even–even as an H3.R1.H1 side exclusion. A merely
  formalizable trivial partial (mod-4 alone, API porting) is 70%+
  likely but desk value near zero — do not let the round report it
  as the 40–60% outcome. Fixed-`n` H2 exclusion for `n = 10`: <5%.
  Formalizing BGM `(3,6)/(3,8)`: <2% (their proof is not
  formalizable in a round; an elementary replacement would be a
  research result). Zsigmondy-based exclusion: <5% (§4.2).

## 6. Skeptic's instructions to the round

1. Check every proposed lemma against §1.1–1.3 line numbers before
   writing it. In H2, the burden of proof of non-duplication is on
   the proposer.
2. Translate every literature claim into desk notation and state
   `gcd(long-1, short-1)`; if it is `1` for H2, the Bennett machines
   do not apply and must not be cited as progress.
3. Do not cite Yuan/He for even lengths, Ljunggren for non-powers,
   jangojangojango's odd–odd or tube/genus notes as proved, or the
   claimed even–even Lean verification (source unavailable).
4. Report print-closed cases (`(3,6)`, `(3,8)`, consecutive lengths
   `≤ 18`, `(4, 1 mod 3)`, `(5, odd)`, ratio 2 and 3) as
   literature-known if touched at all.
5. The honest best outcome this round is a strengthened H3 reduction
   (divisors + mod 4 + factor gcds) and/or H2 factor-gcd enrichment
   of the existing leaves. That is worth doing. It is not a step
   toward closure in any quantified sense, and the report should
   say so.
