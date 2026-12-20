# Pronic u-order kills — Lean design (no full class group)

Date: 2026-12-19. Focus H2. Design only: no Lean run, no git, no
heavy CAS. Input: `drafts/pronic_orientation_generator.py` (134
patterns classified; 88 u-order patterns = 44 splits, 38 k-split,
8 collapse-survivor patterns). This doc designs the missing Lean
lemma for the 88. It does **not** claim the certificates exist yet:
the generator exports orders and reduced-norm witnesses, not
Lean-checkable equivalence chains (see §5, the real export work).

## 0. Headline: do not formalise `Cl(O_y)`

The kill needs one element `u` in an abelian group, one element `e`
of order 2, the equation `u^(2t) = e`, and two finite certificates
about `u`. It does not need: the class group as a type, finiteness,
class numbers, reduced forms, or `Mathlib` `ClassGroup` (which is
for Dedekind domains; `O_y` is a quadratic order, disc
`D = -(y-1)(3y+1)`, not obviously maximal — importing that machinery
would first require proving maximality or passing to the maximal
order and tracking conductor, all irrelevant here).

Instead: an equivalence relation on the repo's existing
`IdealCert`/`modIdeal` (`quad_ideal_bridge.lean:375`,
`hensel_split_full.lean:529`), i.e. a two-generator fragment of the
class group, with every group law proved only for the ideals that
actually occur (norms coprime to the derivative at the root, so
`isPrincipal_of_mem_and_norm`, `hensel_lift`, `crt_lift` apply).

## 1. The exact statement consumed

Per split `A*B = y`, `gcd(A,B)=1`, `A,B > 1`, `{A,B} ≠ {k,k+1}`,
`y = k(k+1) ∈ pronic19`, on an H2 solution with `t % 2520 = 1`
(assembly) and mixed orientation (pos on `A`-primes, neg on
`B`-primes; conjugate pattern swaps, `u ↦ u⁻¹`, same order):

```
γ norm = (y-1)·y^(2t),   A^(2t) ∣ phi CA γ,   B^(2t) ∣ phi (conjRoot y CB) γ,
(y-1) ∣ phi (y/2) γ        (collapse-core inputs hN, hR, hA_mem, hB_mem)
```

Conclusion wanted: `False`, **provided** the split is not one of the
4 collapse survivors `(y,A) ∈ {(380,5),(552,8),(600,8),(1892,11)}`.
For survivors this design must instead export `m ∣ t` (see §2) and
hand off to `h2_ruleB_collapse_core` + `ruleB_gcd_kill`; do not
let the u-order lemma silently assume them away — state it as:

```lean
theorem pronic_u_order_kill {y A B t : ℕ} (hy : y = A * B) ...
    (ht : t % 2520 = 1) (hγ : ...) (hcert : UOrderCert y A B) :
    False
-- where UOrderCert carries N and the §4 certificates, and is
-- *unprovable* for the 4 survivors and the k-split (by design:
-- their N = 4m, m ∤ 2520, resp. N = 4, pass every check in §2).
```

## 2. Abstract group lemma (pure, prove first, no ideals)

```lean
theorem u_order_abstract {G : Type*} [CommGroup G] {u e : G} {t N : ℕ}
    (he2 : e ^ 2 = 1) (he1 : e ≠ 1) (huN : u ^ N = 1)
    (hmin : ∀ p ∈ ({2,3,5,7} : Finset ℕ), p ∣ N → u ^ (N / p) ≠ 1)
    (ht : t % 2520 = 1) (heq : u ^ (2 * t) = e) :
    v2 N = 2 ∧ Nat.Coprime (N / 4) 2520 ∧ (N / 4) ∣ t
```

Proof sketch (orderOf arithmetic only): `orderOf u ∣ N` and
`orderOf (u^(2t)) = 2`, `t` odd ⇒ `v2 (orderOf u) = 2`;
`u^(N/2) ≠ 1` (if `2 ∣ N`; if `2 ∤ N` then `v2 N = 0 ≠ 2` already
contradicts via `orderOf u ∣ N` odd vs `v2 = 2`) ⇒
`v2 (orderOf u) = v2 N`, hence `v2 N = 2`. For odd `p ∣ 2520`,
`p ∣ N` ⇒ `u^(N/p) ≠ 1` ⇒ `p ∣ orderOf u`; but
`orderOf u ∣ 4t` (from `u^(2t) = e`, `e^2 = 1`) and
`gcd(t,2520) = 1` ⇒ `p ∤ orderOf u`, contradiction. So
`gcd(N/4, 2520) = 1`, and `orderOf u = 4 * odd`, `odd ∣ t`, plus
minimality at `p = 2` only gives `N/4 ∣ t` after noting every prime
power dividing `N/4` either divides `2520` (excluded) or … — careful:
`hmin` only at `p ∈ {2,3,5,7}` does **not** prove `N/4 ∣ t` in
general (e.g. `N = 4·11²`, `u` of order `44`, `t = 11·2520+1`:
all hypotheses hold, `121 ∤ t`). Two options, pick per consumer:

- **Kill-only form** (44 splits): conclusion
  `v2 N = 2 ∧ Nat.Coprime (N/4) 2520`. The certificate then just
  exhibits `N` violating it. No `N/4 ∣ t` needed. **Recommended.**
- **Survivor form** (4 splits): add `hmin` at *every* prime
  `p ∣ N` (there `N = 4m`, `m ∈ {13,19,23,43}` prime, so one extra
  certificate `u^4 ≠ 1`) to get `orderOf u = N`, hence `m ∣ t`.
  The generator already computes minimality witnesses for all
  `p ∣ ord_u`; exporting the extra one for survivors is free.

Note the exponent relation consumed is exactly `u^(2t) = e`,
`t` odd, `gcd(t,2520)=1`. Without `t % 2520 = 1` both the odd-part
kills and `m ∣ t` disappear (generator friction footer, restated
because it is load-bearing for the certificate shape).

## 3. Realising `u, e` without a class group type

Define, for `IdealCert`s in `O_y` (`r = rOf y = 1`, `s = sOf y`):

```lean
def IdealCert.ClassEq (𝔍 𝔎 : IdealCert r s) : Prop :=
  ∃ μ ν : QuadElt, μ ≠ 0 ∧ ν ≠ 0 ∧
    QuadElt.norm r s μ * 𝔎.N = QuadElt.norm r s ν * 𝔍.N ∧
    (∀ α, 𝔍.mem α → ∃ τ, 𝔎.mem τ ∧ mul μ α = mul ν τ) ∧
    (∀ τ, 𝔎.mem τ → ∃ α, 𝔍.mem α ∧ mul μ α = mul ν τ)
```

This is `nonprincipal_of_cert`'s `hsub` made symmetric; that theorem
is then: `ClassEq 𝔍 𝔎 → 1 < 𝔎.N → 4𝔎.N < |D| → ¬ 𝔍.IsPrincipal`
(reprove or refactor — check whether one-way `hsub` suffices for
transitivity; it does not obviously, hence symmetric form).

Lemmas needed, **only** for `modIdeal`s whose root derivative is
coprime to the norm (true for all roots below: derivative at
`root0 y` is `y+1`, coprime to `y`; at `y/2` coprime to `y-1`):

1. `ClassEq` refl/symm/trans (multiply witnesses; norm equation by
   `norm_mul`; cancellation needs `QuadElt` integral domain —
   `mul` assoc/comm exist, cancellation from norm positivity
   `norm_pos_of_ne_zero`, disc < 0).
2. Product: `modIdeal N₁ C₁ ~ modIdeal N₂ C₂` product is
   `modIdeal (N₁N₂) C` when `C ≡ C₁ (mod N₁)`, `C ≡ C₂ (mod N₂)`,
   `gcd(N₁,N₂)=1` (`crt_lift`), and powers
   `(modIdeal N C)^n ~ modIdeal (N^n) Cₙ` (`hensel_lift`).
   Membership of product = both `phi` conditions
   (`dvd_phi_mul_left/right` already in hensel file).
3. Principal criterion: `ClassEq 𝔍 (modIdeal 1 _ _)` ↔
   `𝔍.IsPrincipal` (via `isPrincipal_of_mem_and_norm` one way;
   generator element the other).
4. Conjugate: `conj (modIdeal N C) ~ modIdeal N (conjRoot y C)`,
   and `𝔍 * conj 𝔍 ~ principal (N)` (element `⟨N,0⟩`).

Then set, with `C_mix` the CRT root (`≡ root0 y mod A`,
`≡ conjRoot y (root0 y) mod B`):

```
u := class of modIdeal y C_mix          -- J_A · conj(J_B), norm y
e := class of modIdeal (y-1) (y/2)      -- I_{y-1}
```

Work in the quotient of the *submonoid generated by these two
classes and their conjugates* — or, cheaper, never form the group:
state §2 with `G` := that quotient, or restate §2 as three
`ClassEq`/`¬IsPrincipal` implications and inline the orderOf
argument at the level of exponents `P(n) := (modIdeal (y^n) Cₙ).IsPrincipal`.
**Decision for main agent:** quotient type is cleaner to prove §2
once; `P(n)` predicate avoids quotient plumbing but re-proves
Bezout exponent arithmetic (`P(m) → P(n) → P(m-n)` needs the
conjugate/divide-by-`y^n` integrality, which is exactly lemma 4).
Estimate quotient route shorter. Either way §2's hypotheses become:

- `huN`: `(modIdeal (y^N) C_N).IsPrincipal` — certificate §4(i).
- `hmin p`: `¬ (modIdeal (y^(N/p)) C_{N/p}).IsPrincipal` — §4(ii).
- `heq`: from γ. `γ ∈ modIdeal ((y-1)·y^(2t)) C_γ` (CRT of the
  three `phi` conditions; norms `y-1, A^(2t), B^(2t)` pairwise
  coprime) and `norm γ = (y-1)y^(2t)`, so by
  `isPrincipal_of_mem_and_norm` that ideal is principal, i.e.
  `e · u^(2t) = 1` in the quotient; `e⁻¹ = e` by `he2` below gives
  `u^(2t) = e`. Watch the sign/inverse convention once, here:
  generator's `e = [I_{y-1}]`, `e·u^(2t) = 1`, `u^(2t) = e` since
  `e² = 1`. Pin it in the lemma statement, not in prose.
- `he2, he1`: from general-k `η0, ψ0` (draft
  `pronic_general_k_bridge.lean.txt`, unchecked, hensel-rename
  blocked): `η0` norm `(y-1)k⁴` with `phi` conditions ⇒
  `e · c_k⁴ = 1` where `c_k = class of modIdeal k (root0 y)`;
  `ψ0` norm `k⁸` ⇒ `c_k⁸ = 1`; hence `e² = c_k⁻⁸ = 1`. And
  `e ≠ 1`: `modIdeal (y-1) (y/2)` nonprincipal by
  `nonprincipal_of_cert` with `𝔍 = 𝔌`, `μ = ν = 1`
  (`1 < y-1`, `4(y-1) < (y-1)(3y+1)` for `y ≥ 72`). No order-8
  computation for `c_k` is needed beyond `ψ0` — do not import the
  generator's `ord(c_k) = 8` as a hypothesis.

## 4. Certificates per split (what the generator must export)

For each of the 44 kill splits, with `N = ord_u` from
`EXPECTED_ORD_U` (max 480 at `y=1260`; regression table is the
spec, PARI-cross-checked 2026-12-19):

(i) **Principal power** `u^N = 1`: a `ClassEq` chain
    `modIdeal (y^N) C_N ~ 𝔎₁ ~ … ~ modIdeal 1 _`, each step
    `(μᵢ, νᵢ, 𝔎ᵢ.N, 𝔎ᵢ root)` with `μᵢ, νᵢ` small `QuadElt`s.
    Do **not** export a single generator `ξ`, `norm ξ = y^N`:
    coefficients are ~`y^(N/2)` (at `N=480`, ~1400 digits) and
    `norm_num` on that is the collapse-certificate cost problem
    again. Reduction steps keep integers at reduced-ideal scale
    (`norm ≤ |D|/4 ≈ 2.7·10⁶` at `y=1980`).
(ii) **Nonprincipal powers** `u^(N/p) ≠ 1` for
    `p ∈ {2,3,5,7} ∩ prime divisors of N` only (kill form §2):
    chain to a reduced `𝔎`, `1 < 𝔎.N`, `4𝔎.N < |D|`, then
    `nonprincipal_of_cert`. The generator's current
    `ordU_minimality_witness_norms` (reduced norm `> 1`) is the
    *target* of the chain, not the chain.
(iii) Survivor splits additionally: chain for `u^4 ≠ 1`
    (`p = m` minimality) if the `m ∣ t` export is wanted here
    rather than from collapse certificates.

Chain generation: the Python `reduce_ideal` already computes
`J = (v₁)·I⁻¹` steps; export must record, per step, the element
pair `(μ,ν)` realising it in `ClassEq` form and the intermediate
ideal as `(N, C)` with `C` a root mod `N` — **open check**: reduced
representatives from form reduction are ideals of norm `a₀` with
some root `C mod a₀`; confirm `a₀ ∣ polyA y C` and derivative
coprimality, or `modIdeal` cannot name them and `IdealCert` needs a
general `(N, C)` constructor without the coprime hypothesis
(membership `N ∣ phi C α` still works; only
`isPrincipal_of_mem_and_norm` needs coprimality, and only at the
final principal step). Also the conjugation trap from the generator
footer: reduction inverts the class; exported chain must conjugate
back or every `u^(N/p)` witness is secretly `u^(-N/p)` (same
nonprincipality, wrong `ClassEq` direction — will fail Lean check,
not silently pass, provided step norm equations are checked).

## 5. Export format + generated Lean shape

Generator `--json` extension, one record per split:

```json
{"y":1260,"A":...,"B":...,"N":480,
 "principal_chain":[{"mu":[x,y],"nu":[x,y],"N":...,"C":...}, ...],
 "nonprincipal":{"2":[...chain...], "3":[...], "5":[...]}}
```

Python verifier (same script, `--verify-chains`): recompute each
step's norm equation and `phi` congruences exactly; assert final
norms; assert `N` against `EXPECTED_ORD_U`. Lean side: one
generated file per base (19 files, or one file, decide by check
time), each split a `UOrderCert` literal; step checks by
`decide`/`norm_num` on small ints only. Forbidden-token scan
(no `native_decide`); kernel `decide` cost is per-step integer
arithmetic at ≤10⁷ scale — measure on the largest split
(`y=1260, N=480`) first, serialized, before generating all 44.
Chain length unknown until export exists; if chains are long
(>~50 steps/split), compress by composing consecutive steps in
Python while keeping `μ,ν` coefficients below a stated bound
(e.g. `< 10⁹`), and report the bound in the file header.

## 6. Order of work / gates

1. §2 abstract lemma (kill form) — standalone, minimal imports
   (`Mathlib.GroupTheory.OrderOfElement` or equiv; check exact
   module, import only what's needed).
2. `ClassEq` + lemmas 1–4 (§3), quotient or `P(n)` decision.
3. `heq/he2/he1` from γ, η0, ψ0 (blocked on general-k bridge
   check + hensel rename, already queued).
4. Generator chain export + verifier; **gate**: one split
   (`y=72`, `N=4` k-split-adjacent sanity, then a real kill split)
   end-to-end in Lean before mass generation.
5. Generated certs, serialized checks smallest-first; wire into
   orientation dispatch (`pronic_bridge_design.md` §2) replacing
   the 88 pattern slots; survivors and k-split unchanged.

Risks: chain export is new Python work (reduction steps currently
discarded); reduced-ideal naming (§4 open check); `ClassEq`
transitivity witness growth in Lean proof (not certificates);
quotient-type plumbing. None is mathematical — the mathematics is
already computed and PARI-cross-checked; this is certificate
transport, same category as Selmer/Coleman exports.

## Friction footer

- Slowed by: three names for the same object across drafts
  (`u = c_A/c_B`, mixed ideal `J_A·conj(J_B)`, `modIdeal y C_mix`)
  and the `e·u^(2t)=1` vs `u^(2t)=e` sign convention; §3 pins both,
  briefs should state which representative a certificate uses.
- Guessed: chain lengths and Lean `decide` cost (no chain export
  exists yet); quotient-vs-`P(n)` cost comparison; reduced ideals
  nameable as `modIdeal a₀ C` with coprime derivative.
- Rule that would help: certificate-generator briefs state the
  exact Lean predicate each exported field discharges
  (`IsPrincipal` / `¬IsPrincipal` / `ClassEq` step), so generators
  export chains, not just orders and witness norms — the current
  generator's output is one transport layer short of Lean-ready,
  discovered only at design time.
