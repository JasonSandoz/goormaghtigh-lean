# C₁₉ PT audit — PASS: star GO and ψ≡0 are compatible (different test spaces)

Date: 2026-12-19. No Lean, no `bnfinit` (`nfinit` only). Single target
R1.H2.R1.H2, curve `C₁₉`. Audits `h2_c19_pt_star.md/.py/.out` (GO,
`Φ(Sel⁽²⁾)=Φ(F)`) against `h2_c19_pt_detector.md` (NO-GO for fake-Selmer
test classes, `ψ≡0`). Computation: `drafts/h2_c19_pt_audit.py`, output
`drafts/h2_c19_pt_audit.out` (**EXIT:0, 96.6 s**, cypari2/PARI 2.17.2).

## 0. Verdict

**PASS.** Every load-bearing number in the star note was recomputed by a
different code path (§1) and agrees exactly: `Φ(L₂)` rank 18, `λ₀`
combo/levels, `β=fu1` a unit, Hilbert matrix `H` rank 39, product
formula, `pair(L₂,units)` rank 12 with left kernel `=F`, and the direct
leg certificate `(λ₀,β)₂=−1`. The reciprocity logic (§3) is correct
modulo the labelled inputs in §5, so

```
(★) e₀ ∉ Φ(Sel⁽²⁾),   in fact Φ(Sel⁽²⁾) = Φ(F)  (dim 6),   U_true = U_F (dim 12),
```

stands as claimed (mode A closed). There is **no contradiction** with
`ψ≡0`: the detector note's test space `F` and the star note's test
space (units) see different quotients (§4). `ψ≡0`,
`dim Sel⁽²⁾ = 6 + dim Cl_K[2]`, its GRH label, and mode B
(Φ-injectivity on the MW image) are all untouched; extra Selmer classes
are strict modulo `F`. The one correction stands: detector §4's "PT
imposes no restriction on `Φ(ξ)` beyond `ξ₂∈L₂`" is false once unit
test classes are allowed — it is true only for `F`-test classes.

## 1. Independent code paths (vs star script)

| object | star | audit |
|---|---|---|
| `Φ,a_j,F,U,c*` | embedded rows, asserted vs `.out` | **parsed** from `h2_vann_mod2_c19.out`, nothing embedded; F₂ on int bitmasks |
| `β=fu1` unit | PARI integral + norm | **exact**: `Res(g,2β)=2³⁷` by Sylvester/Bareiss in pure Python ⇒ `Nβ=1`; `π²=z³⁸/4 mod g ∈ ℤ[z]` ⇒ `π` integral, `β=−(z+3)π−z−1` integral (PARI `idealfactor(β)` empty only as cross-check) |
| `vec2` | mod-8 π-coefficient ring | **π-adic filtration** on exact `K` elements: `i=v_{𝔭₂}(u−1)`; odd `i` records level `i`, divide by `1+πⁱ`; even `i<74` divide by square `(1+π^{i/2})²`; `i=74` records/divides (representative reduced mod 8 in integral basis between steps, change in `8·O_{K,𝔭₂}`, `v≥111>74`) |
| `H` at 2 | hand tame-symbol formula, basis units+π+small | odd symbols from **PARI `nfhilbert`**; enlarged candidate pool (`2−zᵏ,3±zᵏ,a+bz`, `|a|,|b|≤6`, `Φ_n`, `n≤90`), basis order π + units reversed. Honesty note: greedy-by-`|norm|` selected the **same** 19 small elements as star, so `H`-equality checks `nfhilbert`-vs-tame and filtration-vs-mod-8 `vec2`, not basis-choice independence — that is supplied by the next two rows |
| `pair(L₂,units)` | via `H` + `vec2` | **also directly, no `H`, no `vec2`**: `α_j=a_j^*(z)` is global, `u` a unit, reciprocity gives `(α_j,u)₂` from `nfhilbert(α_j,u,𝔭)`, `𝔭∣α_j` odd, + sign at ∞; each `nfhilbert` cross-checked against tame `v_𝔭(α_j)·leg_𝔭(u)` |
| direct leg cert. | `leg_𝔭(β)` via `nfmodpr` | **pure mod-`p` arithmetic** at the root `r` of `g mod p` defining `𝔭=(p,z−r)`: `β(r)` Legendre symbol (compared to `nfmodpr` value) |

## 2. Recomputed values (`.out` §§1–6, all asserted)

- **Φ/λ₀.** Convention pinned: `⊕_j combo_j Φ(L₂[j])` equals transcript
  `Φ(F)` for all 6 fake classes (so no transpose ambiguity). Rank
  `Φ(L₂)=18`, `Φ(F)=6`, transcript `U` rank 12, `U=Φ(F)^⊥`, `c*∈U`,
  `c₀=c₁₇=1,c₁=0`. Bad reps `∉Φ(F)`; combos `e₀:[0,3,4,8,11,14,15,16,17]`,
  `e₀+e₁:[0,1,2,4,9,13,17]`, `e₁₇:[0,1,3,5,6,8,10,13,14,15,17]`,
  `e₁+e₁₇:[0,2,5,6,9,10,11,16,17]` — as star. `λ₀` vec2 levels
  `{39,41,43,47,53,57,59,61,69,71}`; `λ[e₁₇]` pure level 73.
- **β/units.** `β=−½z²⁰−³⁄₂z¹⁹−z−1`, `Nβ=1` exact (above), `β>0` at the
  real place (`nfeltsign=[1]`; also `Nβ>0` + signature `(1,18)`, verified
  `nf.sign=[1,18]`, `polsturm(g)=1`). All `{-1,fu1,…,fu18}` integral,
  norm `±1`, `idealfactor` empty. `vec2(β)=010000000000000000010001000101101000000`.
  Unit completeness is **not** used anywhere: a subset of units already
  forces the conclusion, since `α₂⊥` *every* unit (§3).
- **vec2.** Filtration coords match `c19_selmer.out` for all 19 units
  and all 18 `α_j=a_j^*(z)`; `rank L₂=18`; `F` vec2 = Selmer
  unit-product vec2 (all 6, each product norm `+1`), rank 6.
  `vec2(π),vec2(1+π),vec2(1+π⁷⁴)` unit vectors, `vec2(square)=0`,
  homomorphism spot checks pass.
- **H/product formula.** Unique prime above 2, `(e,f)=(37,1)`,
  `v(π)=1`, `Nπ=−2`. `M` (odd `nfhilbert`+∞) symmetric rank 39; `H`
  symmetric rank 39 and **entrywise equal to star `H`** parsed from
  star `.out`. `(a,a)=(a,−1)` on vec2 basis; projection formula
  `(x,b)_{K₂}=(Nx,b)_{ℚ₂}`, `b∈{2,−1,5,−5,3,−3}`. Product formula:
  120 seeded random global pairs (pool 63 incl. 24 extras not in basis),
  `e₂` from `H` vs odd `nfhilbert`+∞: **0 failures**. Tame spot checks
  (both units at odd `𝔭` ⇒ symbol `+1`): 36 pass.
- **pair(L₂,units).** H-route = direct `α_j`-reciprocity route =
  star matrix, entrywise (18×19). **Rank 12, left-kernel dim 6**,
  kernel combos as star; `F` combos lie in kernel and
  `rank(F combos + kernel)=6`, so spans are **equal**. `pair(F,units)=0`.
  `fu1` detects all four bad reps; single-unit detectors for `e₀`:
  `fu1,fu2,fu7,fu8,fu11,fu12,fu14,fu16,fu17` (as star).
- **Direct leg certificate.** Star's `X` (17 factors) has
  `vec2(X)=λ₀` by filtration vec2, `signneg(X)=1`. Odd support and
  `leg_𝔭(β)` by mod-`p` roots (`𝔭=(p,z−r)`, `g(r)≡0`, vanishing
  factors listed in `.out` §6):

  | p | r | v_𝔭(X) | β(r) mod p | leg |
  |---|---|---|---|---|
  | 3 | 2 | 3 | 1 | 0 |
  | 7 | 3 | 1 | 1 | 0 |
  | 19 | 15 | 1 | 1 | 0 |
  | 37 | 33 | 1 | 1 | 0 |
  | 73 | 69 | 1 | 1 | 0 |
  | 109 | 105 | 1 | 1 | 0 |
  | 113 | 69 | 1 | 73 | **1** |
  | 241 | 237 | 1 | 5 | 0 |
  | 401 | 329 | 1 | 129 | **1** |
  | 74209 | 769 | 1 | 4141 | **1** |

  Odd exponent sum `=1`, ∞ exponent `0` (`β>0`), so `(X,β)₂=−1` by
  reciprocity, i.e. `(λ₀,β)₂=−1` without `H`. (Three independent routes
  to this sign: `H`, direct `α_j` combo, `X` leg certificate.)

## 3. Reciprocity logic — verified

For `α∈Sel⁽²⁾` (descent representative, `Nα∈ℚ*²`, `α₂∈L₂`) and any
global unit `u`:

- **Odd places.** At every odd prime ideal `𝔭`, `α` is a unit class
  (even valuation, so locally unit × square) and `u` is a unit, hence
  tame symbol `(α,u)_𝔭=+1`. At good odd `p` this is the unramified
  condition; at the five odd bad primes
  `433, 467, 22259, 393611657377, 362510470041896853815854444840444253302767198698173`
  (parsed: disc and poldisc prime sets agree; `L_p=U_p: True` ×5 in
  `c19_selmer.out`) it is `α_p∈L_p=U_p`. Audit remark: the argument
  needs only the **inclusion** `L_p⊆U_p` (α unit class at odd `𝔭`),
  not equality — equality is stronger than load-bearing here.
- **Infinity.** Signature `(1,18)`, so `sign Nα = sign α_real`;
  `Nα` a rational square ⇒ `Nα>0` ⇒ `α>0` at the real place ⇒
  `(α,u)_∞=+1` for *every* unit `u` (no sign condition on `u` needed;
  for the `X` certificate the roles swap and `β>0` is used).
- **Place 2.** One prime `𝔭₂` above 2, so reciprocity
  `∏_v (α,u)_v=1` collapses to `(α₂,u)₂=+1`.

Hence `α₂⊥` all 19 explicit units; by rank-12/kernel-`F`,
`α₂` is in the `F`-span of `L₂` (vec2 coords, `L₂` rank 18 so combos
are unique), so `Φ(α)∈Φ(F)`. With labelled `F⊆Sel⁽²⁾`,
`Φ(Sel⁽²⁾)=Φ(F)`. For `(★)` alone even less is needed:
`(λ₀,β)₂=−1≠(α₂,β)₂` ⇒ `α₂≠λ₀` ⇒ `Φ(α)≠e₀` by Φ-injectivity on `L₂`.
No step uses class-group/unit-group completeness, `bnfinit`, or GRH.

## 4. Reconciliation with ψ≡0 (fake classes blind, units see)

The two notes test against different spaces, and the audit's dimension/
isotropy checks (`.out` §7) make the mechanism explicit:

```
dim units = 19,  dim units_norm (N=+1) = 18,  dim L₂ = 18,  dim F = 6,
rank(L₂+units_norm) = 30  ⇒  dim(L₂∩units_norm) = 6,
rank(L₂+units)      = 31  ⇒  dim(L₂∩units)      = 6,
F = L₂ ∩ units_norm = L₂ ∩ units,
pair(L₂,L₂) ≡ 0,   pair(units_norm,units_norm) ≡ 0,   pair(F,units) ≡ 0.
```

- **Fake test space `F` (dim 6)** lies *inside* `L₂`, and `L₂` is
  isotropic, so `(η,α₂)₂=0` for every `η∈F` and every Selmer `α`:
  `F`-detectors cannot see position inside `L₂` at all. What `F` does
  see perfectly is the quotient `Q_loc=V/(L₂+units_norm)` (dim 6,
  detector note), and reciprocity against `β` with `𝔞²=(β)` (even
  valuation everywhere, `η` a norm-+1 unit) forces `ψ≡0` there. That
  argument is correct and stands.
- **Unit test space (dim 19)** is mostly *outside* `L₂`
  (intersection exactly `F`), so it pairs nontrivially with `L₂/F`:
  rank `12 = dim L₂ − dim F`, kernel exactly `F`. Reciprocity against
  units (§3) therefore restricts `α₂` itself, not just its `Q_loc`
  class.
- Combined: `ψ≡0` says an extra class has `α₂∈L₂+units_norm` at the
  `Q_loc` level; star says `α₂∈F`-span. Hence every extra class is
  strict modulo `F` (`s=k` in detector notation),
  `dim Sel⁽²⁾=6+dim Cl_K[2]` with no bound on `dim Cl_K[2]` from PT.
  Mode A (bad level-2 class) is closed; mode B (saturation/MW
  Φ-injectivity), rank bounds, and the annihilator in `W` remain
  conditional exactly as star §7 states. Do not quote
  `dim Sel⁽²⁾=6` or rank bounds as unconditional.

## 5. Labelled inputs not reproved by this audit

1. Coleman `Φ(L₂)` matrix and Mumford `a_j` as `L₂` generators
   (transcript; audit pins conventions/ranks and vec2 agreement, not
   the Coleman computation itself).
2. Descent description `Sel⁽²⁾≅{α:Nα∈ℚ*², α_p∈L_p}`, `F⊆Sel⁽²⁾` with
   stated unit/L₂ combos, `dim Sel⁽²⁾=6+dim ker ψ` (kerpsi note).
3. Local conditions: `α` unit class at odd places (`L_p⊆U_p` at bad
   `p`, unramified at good `p`); `L_p=U_p` equality as parsed.
4. Hilbert reciprocity and tame-symbol formula as theorems
   (implementations validated: `nfhilbert` vs tame leg on every
   `α_j`/unit pair, product formula 120/120, projection formula).

## 6. Reproducibility

`~/workspace/tools/pari-venv/bin/python drafts/h2_c19_pt_audit.py` in
the branch worktree (EXIT:0, 96.6 s; output `drafts/h2_c19_pt_audit.out`).
Deterministic except seeded validations (`random.seed(7)` vec2 spot
checks, `random.seed(20261220)` product formula). Reads
`~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out`,
`~/workspace/tools/pari/c19_selmer.out`,
`~/workspace/tools/pari/c19_saturation_units.txt`, and star `.out`
(for entrywise `H`/matrix comparison only). No Lean run, no
`bnfinit`/`bnfcertify`, no push.
