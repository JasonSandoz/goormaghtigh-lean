# C₁₃ ker ψ removal — NO-GO unconditional; strong partial certificates, GRH label stands

Date 2026-12-19. No Lean run. Single target R1.H2.R1.H2, branch-B curve t=13.
Computation: `drafts/h2_c13_kerpsi.py`, output `drafts/h2_c13_kerpsi.out`
(EXIT:0, 141.0 s, cypari2/PARI 2.17.2), explicit generators
`drafts/h2_c13_kerpsi_gens.txt`
(sha256 `835cff01e459dc6eff631817b656c0a335c995875dad296c7be0f1bdcde1db63`).
Inputs: `h2_c13_selmer.md`, `h2_c13_local_audit.md` (fake Selmer dim 3,
local computations PASS), `h2_c13_c19_dim_bounds.md` (quotient bound
retracted), `~/workspace/tools/pari/c13_certify2.md` (2-saturation,
bnfcertify ETA ~3000 yr — not restarted).

## 0. Verdict

**NO-GO** for unconditional `ker ψ = 0`, for `dim ker ψ ≤ 7`
(exact-3 threshold), and for the annihilator pattern, by every route
tried here: relation-matrix/factor-base principality, unit saturation
at many primes, genus theory, partial Minkowski sweep, analytic
`h/m`. The obstruction is exactly the missing **generation bound**
for `Cl_K`: Minkowski `2.2708×10¹⁴` unconditional vs Bach
`132935` / Grenié–Molteni `44422` under GRH
(`log|disc_K| = 105.251684`, ratio `1.708×10⁹`).

What is newly certified unconditionally (modulo PARI exact arithmetic
for norms/valuations/factorisations; `bnfinit` used only as proposer):

1. **Genus part of ker ψ is 0** (§2): no nontrivial genus quadratic
   extension `K(√d)/K` is unramified at all finite primes, and the
   norm condition kills rational `d` anyway. No subfields of `K`.
2. **Unit index dichotomy** (§3): `m = [O_K^* : ⟨-1,fu1..fu12⟩]` is
   divisible by **no prime ≤ 1009** (2-saturation rank 13/13
   recomputed; ℓ-saturation rank 12/12 for all 168 odd primes
   `ℓ ≤ 1009`, 2.2 s). Hence `m = 1` or every prime factor of `m`
   exceeds 1009 (in particular `m ≥ 1013`).
3. **Explicit principality sweep** (§4): all **4783 prime ideals
   above `p ≤ 10000`** are principal, each with a generator `α`
   verified integral, `|Nα| = NP`, `v_P(α) = 1`, hence `(α) = P`
   (104.9 s, 45.6 ideals/s, 0 failures). Generators for the 185
   prime ideals of norm `≤ 1000` are saved in the gens file.
   Consequently every ideal class has a Minkowski representative
   factoring as a principal part above `p ≤ 10000` times **at most 3
   prime factors above `p > 10000`** (counting multiplicity).
4. **Clean GRH certificate** (§4): the Belabas–Diaz y Diaz–Friedman
   GRH generation criterion already holds at `B = 1000`
   (LHS `16.8720` > RHS `13.5380`; it fails narrowly at `B = 667`:
   `14.0918 < 14.1108`), and all 185 factor-base prime ideals of
   norm `≤ 1000` are explicitly principal. So **under GRH,
   `Cl_K = 1`, `ker ψ = 0`, `dim Sel⁽²⁾ = 3`** with a small explicit
   certificate — no need for the full Bach bound 132935.
5. **Analytic dichotomy (numeric, not rigorous)** (§5): Euler
   product `A(X) → Res ζ_K` gives `h/m = 1.000471` at `X = 10⁶`.
   Combined with (2): either `m = 1` (and numerically `h = 1`), or
   `m ≥ 1013` with all prime factors `> 1009` and numerically
   `h ≈ m ≥ 1013`, despite all prime ideals above `p ≤ 10000`
   being principal. Excluding the second alternative is precisely
   an effective-Chebotarev / generation-bound problem whose
   unconditional explicit forms are polynomial in `|disc|` with
   large exponents (§5), vastly beyond `p ≤ 10000`.

The GRH label therefore stays, narrowed as before to `ker ψ = 0`
(implied by `Cl_K[2] = 0`, implied by GRH `h_K = 1`). Do not quote
`dim Sel⁽²⁾ ≤ 10`, `rank ≤ 10`, or the annihilator pattern as
unconditional for C₁₃.

## 1. Setup

`C₁₃ : X² = 1 + 4(y+…+y²⁵)`, genus 12, `K = ℚ[z]/(g)`,
`g = z²⁵ + 4(z²⁴+…+1)`, signature `(1,12)`,
`disc_K = 2²⁴·538073·1167482317·3456875449·140841385373621`.
Fake (`S′`-unit) Selmer dim `3`, basis
`{-1·fu2, fu6·fu10·fu11, fu1·fu8·π₂₆₉,₁}`, unconditional modulo the
local audit. True Selmer:
`dim Sel⁽²⁾ = 3 + dim ker(ψ : Cl_K[2] → Q_loc)`, `dim Q_loc = 3`
(conditions, not classes — the retracted quotient bound).
Exact-3 threshold `dim Sel⁽²⁾ ≤ g−2 = 10` needs `dim ker ψ ≤ 7`;
the explicit annihilator pattern needs more (§6).

## 2. Genus theory: genus part vanishes, nothing more

Ramified primes and `(e,f)` lists (script §genus, `Σef = 25`
asserted): `2:[(25,1)]`;
`538073:[(1,1),(1,1),(2,1),(1,1),(1,5),(1,15)]`;
`1167482317:[(1,1),(2,1),(1,1),(1,2),(1,3),(1,16)]`;
`3456875449:[(2,1),(1,2),(1,4),(1,17)]`;
`140841385373621:[(1,1),(2,1),(1,1),(1,3),(1,6),(1,12)]`.
`nfsubfields` returns only `ℚ` and `K`: no intermediate-field descent.

For squarefree `d` with `K(√d)/K` unramified at odd primes:
`p | d` forces `p` ramified in `K`, and `v_P(d) = e_P·v_p(d)` even
for all `P|p`. Each odd ramified `p` has an `e_P = 1` prime, so no
odd ramified prime divides `d`; candidates reduce to
`d ∈ {1,-1,2,-2}` (enumerated in script). `d = ±2` has
`v_{P₂}(d) = 25`, odd, ramified at `P₂`. `d = -1`:
`vec2(-1)` has support at levels `{25,27,29,31}` (local-audit cert),
whereas unramified quadratic classes at `P₂` are only
`{0, 1+π⁵⁰}`; ramified at `P₂`. Hence no nontrivial genus
extension is everywhere unramified. Independently, a genus class in
`ker ψ` needs `N(d) = d²⁵` a rational square, forcing `d` a square.
**Genus/ambiguous part of `ker ψ` is 0** — but general
`Cl_K[2]` classes are not genus classes for non-Galois `K/ℚ`, so
this gives no bound on `dim ker ψ`. Dead end if pushed further.

## 3. Unit saturation at ℓ ≤ 1009: index dichotomy

Proposed units `fu1..fu12` verified integral, norms
`-1,-1,-1,-1,1,-1,1,-1,-1,-1,1,-1`; regulator of
`H = ⟨-1,fu1..fu12⟩` recomputed from the roots of `g`:
`R_H = 1.9837533727×10¹³` (matches `bnf.reg`).

- 2-saturation recomputed via degree-1 prime ideals `(p, z-a)`
  (`p ∤ 2·269`, Dedekind applies; unit lifts have integer
  coefficients): Legendre matrix on `(-1,fu1..fu12)` rank **13/13**,
  primes `(p,a) = (3,2),(7,3),(13,9),(17,13),(19,4),(23,17),
  (31,21),(37,5),(41,33),(43,30),(47,30),(67,8),(71,11)`.
  Hence `m = [O_K^*:H]` is odd (known; independently reproduced).
- ℓ-saturation for odd `ℓ`: if `ℓ | m`, some nontrivial combo
  `∏fu_i^{e_i}`, `e ≢ 0 (mod ℓ)`, is an `ℓ`-th power in `K^*`
  (torsion `-1 = (-1)^ℓ` absorbs the sign), so its residue symbols
  `x^{(p-1)/ℓ}` at degree-1 primes `p ≡ 1 (mod ℓ)` are all
  trivial. Script computes the symbol matrix over `F_ℓ` (discrete
  logs base `ζ = γ^{(p-1)/ℓ}`; per-ℓ row hashes in `.out`):
  **rank 12/12 for every odd prime `ℓ ≤ 1009`** (168 primes,
  ≤13 rows each, max `p` used 356761, total 2.2 s).

Hence `m` has no prime factor `≤ 1009`: **`m = 1` or `m ≥ 1013`
with all prime factors `> 1009`**. No upper bound on `m` follows:
generic regulator lower bounds are `O(1)`-scale against
`R_H ≈ 2×10¹³`, and extending ℓ-saturation only raises the
threshold (cost is tiny — ℓ ≤ 1009 took 2.2 s — but `m` could be a
prime above any feasible threshold). Saturation alone can never
close this; it must be paired with a generation/analytic bound,
which is where unconditionality fails (§5).

## 4. Relation matrix / factor base / partial Minkowski sweep

Explicit principality sweep (script §sweep): for every prime ideal
`P` above `p ≤ 10000` (4783 ideals), `bnfisprincipal` proposes `α`
and the script verifies `α` integral, `|Nα| = NP`, `v_P(α) = 1`;
then `(α) = P` exactly. **0 failures, 104.9 s.** In relation-matrix
language: the subgroup of `Cl_K` generated by these prime ideals is
trivial, with identity relation matrix given by the explicit
generators (185 of them, norm `≤ 1000`, saved with sha256 above).
What is missing is generation: nothing here shows these prime
ideals generate `Cl_K` unconditionally.

Structural consequence: a Minkowski representative `𝔞`,
`N𝔞 ≤ M = 2.2708×10¹⁴`, of any class is, modulo principal ideals,
a product of at most 3 prime ideals above `p > 10000`
(`10000⁴ = 10¹⁶ > M`). For `ker ψ` this allows `[P]`, `[PQ]`,
`[PQR]` with large primes satisfying the local conditions — many
a priori possibilities, no dimension bound. Pushing the sweep to
`√M = 1.5069×10⁷` (at most 1 large factor) would need
~4×10⁶ ideals at the measured 45.6 ideals/s with growing per-ideal
cost (≥25 h, likely much more) and still would not bound
`dim ker ψ`. Full Minkowski generation `p ≤ 2.27×10¹⁴` is the
`bnfcertify` problem (internal PARI test rate ~2.4×10³ prime-bound
units/s, ETA ~3000 yr; explicit-generator sweep is ~200× slower
per prime). **Do not restart either.**

GRH side, for contrast: Belabas–Diaz y Diaz–Friedman criterion
(as quoted in Biasse–Fieker, *Improved techniques…*,
https://msp.org/obs/2013/1-1/obs-v1-n1-p06-s.pdf):
`Σ_{(m,P):NP^m≤B} (log NP)/NP^{m/2} · (1 − log NP^m/log B)
> ½log|disc| − 1.9n − 0.785r₁ + (2.468n + 1.832r₁)/log B`
implies prime ideals of norm `≤ B` generate `Cl_K` under GRH.
Script evaluates: `B = 667` (140 ideals): `14.0918 < 14.1108`,
fails narrowly; **`B = 1000` (185 ideals): `16.8720 > 13.5380`,
holds**. With all 185 explicitly principal, GRH ⇒ `Cl_K = 1` ⇒
`ker ψ = 0`. This is the cleanest GRH certificate currently
available for C₁₃; it is still GRH-conditional. (Caveat: criterion
formula transcribed from the cited source; PARI's internal
`LIMC = 667` uses a Bach-constant variant.)

## 5. Analytic h/m: numeric dichotomy, no rigorous tail

`Res ζ_K = (2π)¹² h R_K / √|disc_K|` (`r₁=1, r₂=12, w=2`), and
`R_H = m·R_K`, so `h/m = Res·√|disc_K| / ((2π)¹² R_H)`.
Predicted `Res` if `h = m`: `1.0484153828`. Euler product
`A(X) = ∏_{p≤X} (1−1/p) ∏_{P|p} (1−NP⁻¹)⁻¹` (factorisation types
via `factormod`, ramified/index primes via `idealprimedec`):

| X | A(X) | h/m estimate |
|---|------|--------------|
| 10³ | 1.0405916498 | 0.992538 |
| 10⁴ | 1.0451471155 | 0.996883 |
| 10⁵ | 1.0504200697 | 1.001912 |
| 10⁶ | 1.0489092292 | 1.000471 |

Numerically `h/m ≈ 1.000`, consistent with `h = m = 1`. With §3:
either `m = 1`, or `m ≥ 1013` (all prime factors `> 1009`) and
numerically `h ≈ m ≥ 1013` — a large class group all of whose
prime ideals above `p ≤ 10000` are principal. Rigorously excluding
this needs an effective bound for the least nonprincipal prime
ideal / least prime in a Chebotarev class. Unconditional explicit
bounds are polynomial in the discriminant with large exponents:
Zaman `≪ D_L⁴⁰`, Thorner–Zaman
`≪ D_K⁶⁹⁴ Q⁵²¹ + D_K²³² Q³⁶⁷ [K:ℚ]^{290[K:ℚ]}`
(https://ar5iv.labs.arxiv.org/html/1604.01750), Ahn–Kwon
`≤ D_L^{12577}` — here `D_K ≈ 5.13×10⁴⁵`, so even the most
optimistic of these is astronomically beyond `p ≤ 10000`.
GRH bounds are `O(log²|disc|)` (Bach; Grenié–Molteni
`4.01 log²|disc| = 44422`, https://arxiv.org/abs/1607.02430v4),
which is exactly the conditional input. The Euler-product tail
above is **not** rigorously bounded in the script; do not quote
`h/m ≈ 1` as a proof step. (`lfuninit` for `ζ_K` overflows at this
conductor; not used.)

## 6. Annihilator pattern vs k = dim ker ψ

With `W` = mod-2 reduction of `V_ann ∩ ℤ₂¹²`,
`U_F = Φ(F)^⊥ ⊆ F₂¹²` (`dim U_F = 9`, explicit good-pattern
`c = [1,0,0,0,0,0,0,0,0,0,1,1] ∈ U_F` from `h2_vann_mod2.md`):
`W ⊆ U_true = Φ(Sel⁽²⁾)^⊥ ⊆ U_F`, `dim W ≥ 9 − k`.

| k | dim Sel | rank ≤ | dim V_ann ≥ | pattern |
|---|---------|--------|-------------|---------|
| 0 | 3 | 3 | 9 | **yes**: `W = U_F`, explicit `c ∈ W` |
| 1 | 4 | 4 | 8 | not implied |
| 3 | 6 | 6 | 6 | not implied |
| 7 | 10 | 10 | 2 | not implied (threshold only) |

For any `k ≥ 1`, `W` could a priori be e.g. `{c ∈ U_F : c₀ = 0}`
(dim 8), containing no good-pattern vector; the explicit `c` may
pair nontrivially with `Φ` of an extra Selmer class. So even a
hypothetical unconditional `dim ker ψ ≤ 7` (or `≤ 3`, `≤ 1`) would
**not** salvage the annihilator pattern. Salvage routes, none
currently available: `ker ψ = 0`; compute `Φ` on extra classes
(requires finding them, i.e. the class group); or a
multi-differential exact-3 argument using `dim V_ann ≥ 9 − k`
(not in the drafts). This corrects any reading of the task goal
"dim ker ψ small enough + pattern survives": smallness alone is
insufficient for the pattern at every `k ≥ 1`.

## 7. Obligations / dead ends / reproducibility

- **Obligation unchanged:** C₁₃ Selmer dim 3, rank ≤ 3, and
  `ann_exists` pattern stay labelled GRH-conditional, narrowed to
  `ker ψ = 0`. The §4 `B = 1000` Belabas certificate is the
  recommended GRH-side certificate to cite.
- **Dead ends (record):** (i) genus theory for `ker ψ` beyond the
  rational-`d` subspace — genus part is 0, general `Cl_K[2]`
  untouched; (ii) unit ℓ-saturation as a standalone closer — it
  only forces `m = 1` or `m` rough above the saturation bound;
  (iii) explicit-generator Minkowski sweep — 45.6 ideals/s at
  `p ≤ 10000`, full bound `2.27×10¹⁴` infeasible, and even
  `√M` sweep would not bound `dim ker ψ`; (iv) Euler-product
  `h/m` as proof — tail bound is the Chebotarev/generation gap.
- **What would close it:** a genuinely new global input bounding
  `Cl_K[2]`/`ker ψ` (e.g. a feasible unconditional generation
  bound — none known below Minkowski scale; cf. Magma class-group
  survey, https://arxiv.org/pdf/2510.05501: "no known
  unconditional bound for the norms of a set of generators"
  beyond Minkowski-type), or a different descent/Chabauty route
  avoiding `Cl_K[2]` entirely. Not a matter of more compute at
  feasible bounds.
- **Reproducibility:** `~/workspace/tools/pari-venv/bin/python
  drafts/h2_c13_kerpsi.py` (141 s; sweep dominates). PARI is used
  as proposer (`bnfinit`/`bnfisprincipal`) plus exact verifier
  (norms, valuations, integrality, `factormod`, symbol discrete
  logs); `vec2(-1)` imported from the local-audit certificate;
  Belabas criterion and Chebotarev bounds are cited external
  theorems, GRH-labelled where applicable. No Lean run, no
  `bnfcertify` restart, no push.
