# Moonshot 233 — Néron–Tate height pairing / regulator determinant for saturation, independence, missing-generator height box

Verdict: **KILLED as a standalone route** (proved by exact lattice
indistinguishability; test `drafts/moonshot233.py`, EXIT:0). Not progress:
H2 OPEN, closes=0, C19 span 5/6 (gap `c5+c6=1`), t12 span 5/7 (gap 2),
saturation owed, Coleman promotions=0, delta_paid=0. No commit, no local
Lean, no GHA/heavy.

## Duplicate check (1–229, pivot stated)

Scanned all 229 `drafts/*moonshot*.md` present at run time (incl. parallel
lanes past 229) for `regulator|néron|height pairing|canonical height|height
matrix|mordell–weil lattice`: 20 files hit, all asides or different
mechanisms. Nearest neighbours, and the pivot from each:

- **43** lattice sieving/CVP on the height/Coleman-log lattice as a
  *producer* of the missing generator — killed (wrong coset). This lane
  does not sieve; it asks whether the Gram/regulator determinant itself
  *certifies* saturation or *bounds* the missing height.
- **91** Gross–Zagier height certifying independence of a Heegner point
  (rank-1 machine, killed). **98** Morse theory on the Néron–Tate height
  function. **23** dynamical canonical height. **4/13** Vieta/Grover
  (height terms incidental). None tests regulator-determinant ⇒
  saturation / searchable box. Distinct, and dead for a cleaner reason
  than any of them.

## The moonshot

`C_t: X^2 = f_t(y)`, `f_t = 4R_{2t}(y) − 3`, genus `g = t−1`, `J_t = Jac`.
Known subgroup `Γ` = orbit divisors (+ crack20 at C19), F₂-span 5/6 at
C19, 5/7 at t12. Hope: compute the Néron–Tate Gram matrix
`G_ij = ⟨D_i, D_j⟩` of the known generators and use `det G` (the
regulator of `Γ`) to (a) prove independence, (b) prove saturation
(index prime to 3, the Coleman-primitivity debt), or (c) bound the
canonical height of the missing generator, turning the Mumford search
into a finite searchable box.

Exact basis check in the test (all `u | v² − f_t` verified symbolically):
C19 `D0 (deg1), D5 (Φ₅, v=2y+1), D7 (Φ₇, v=2y+1), D14 (Φ₁₄,
v=1+2y²+2y⁴)`, crack20 `u=y⁷−y⁶−1` (v banked, not recomputed);
t12 `D0, D3, D6, D7, D12`. All `max|coeff u| = 1` — the known generators
are as small as Mumford data gets, so any height story starts favourable.
It still dies:

## Kill 1 — independence: already owned, strictly stronger, by F₂

`det G ≠ 0 ⟺` generators independent. The banked δ-coordinates already
give F₂-independence in `Sel⁽²⁾`, which implies independence *and*
(conditional on the Selmer identification) 2-saturation. A Gram
determinant would re-prove a weaker statement at genus-11/18
local-height cost. Zero new information.

## Kill 2 — saturation: Gram(Γ) provably cannot see the index

`Reg(Γ) = i²·Reg(J(Q))` where `i = [J(Q):Γ]`. The pairing matrix of `Γ`
determines the left side only; `i` and `Reg(J(Q))` are not separately
determined. Exact indistinguishability (test §3a, r=6): `Γ = Z⁶`,
Gram `= I₆`, `det = 1` in both worlds —

| world | ambient `L` | index | Reg(L) | Reg(Γ)=i²Reg(L) | F₂ span | 3-saturated |
|---|---|---|---|---|---|---|
| A | `Z⁶` | 1 | 1 | 1 | full | yes |
| B | `(1/3)Z ⊕ Z⁵` | 3 | 1/9 | 1 | full (`e₁=3f₁≡f₁ mod 2L`) | **no** |

Same Gram matrix, same determinant, same mod-2 span, opposite
3-saturation. By linear isometry the same holds for the actual Gram
matrix of the orbit generators, whatever its entries are. So *no
function of the height pairing of Γ* — computed to any precision, by
any CAS — can prove the index prime to 3. Threshold form of the only
possible rescue: exclude `3 | i` needs a **lower** bound
`Reg(J(Q)) > Reg(Γ)/9`; exclude a single `D = 3E` needs a Lehmer-type
minimum-height bound `μ > ĥ(D)/9`. Neither bound is in the repo, and
explicit Lehmer/David/Rémond bounds at genus 18 are far too weak to
reach `ĥ(D)/9` for generators this small. The live route to
3-primitivity remains local (Coleman log primitivity / 3-descent),
exactly the owed lane — heights do not shortcut it.

## Kill 3 — missing height: unbounded given everything known

Schur complement: `ĥ_⊥(missing) = Reg(full)/Reg(known)`. Bounding it
needs an **upper** bound on `Reg(full)` — the opposite inequality to
Kill 2. Exact family (test §3b): known `Γ₅ = Z⁵×{0}`, Gram `I₅`,
det 1, rank of ambient fixed at 6 (= kerDim input), mod-2 coords fixed,
ambient `L_M = Z⁵ ⊕ MZ`: minimal height outside `span_Q(Γ₅)` is exactly
`M² = 1, 100, 10⁴, 10⁶, 10¹²` for `M = 1, 10, 100, 1000, 10⁶`. Identical
known Gram, identical rank/Selmer data, missing height arbitrary. Hence
no searchable box is a function of the known height pairing; a box
must import an upper regulator bound, i.e. via BSD
`Reg ~ L⁽ʳ⁾(1)·|Sha|·∏c_p/(Ω·|tors|²)` — Sha and the L-derivative at
genus 18 are precisely the unknowns (the gap *is* `s − r`), or an
effective Mordell–Weil bound (Masser–Wüstholz/Rémond) whose explicit
constants would give a box vastly larger than searchable: even the
full Mumford box `deg ≤ 18, |coeff| ≤ 2` has volume `5¹⁸ = 3.81×10¹²`
(`|coeff| ≤ 3`: `7¹⁸ = 1.63×10¹⁵`; t12 `deg ≤ 11, |coeff| ≤ 3`:
`7¹¹ = 1.98×10⁹`), against ~1.52×10⁹ candidates actually tested in the
banked C19 deg17 sparse search (lane116). A height bound only helps if
it lands at sparse-box scale, which no effective bound does.

## Kill 4 — even computing G is unstaffed tooling

No `sage`/`gp`/`magma` on this machine (test asserts `None` ×3), no
Magma licence, and canonical heights at genus 11/18 need local heights
at all bad places plus the archimedean theta/period computation — no
such code in repo. So the route is: build a new CAS project to compute
a matrix which Kills 1–3 prove cannot decide any of its three targets.

## Salvage / revisit condition

Regulator as *consistency check only*, after the fact: if Coleman
mod-3 primitivity or a 3-descent lands saturation, or if a BSD-grade
regulator bound is ever imported as a labelled obligation, `det G`
becomes a cross-check. Do not staff height-pairing computation before
one of those inputs exists.

```
RESULT moonshot233 verdict=KILLED_standalone gram_of_Gamma_cannot_decide_3saturation=1 missing_height_unbounded_given_known_gram=1 independence_already_F2=1 rescue_needs=external_regulator_bound(BSD_or_Lehmer_or_effectiveMW)_not_in_repo C19_span=5/6 t12_span=5/7 saturation_owed=1 coleman_promotions=0 delta_paid=0 closes=0 EXIT:0
```

## Friction footer
- Slowed by: one sympy API name (`n_cyclotomic_poly` → `cyclotomic_poly`),
  fixed and re-run; backgrounded `orbit_coords.py` (~24s) only for basis
  confirmation — basis lists were already in swarm112/crack104h.
- Guessed: nothing; crack20 `v` explicitly not recomputed (banked),
  Lehmer-bound weakness stated qualitatively, not with a fabricated
  constant — the indistinguishability proof needs no bound value.
- Rule that would help: moonshot briefs naming a *certificate* mechanism
  should state which unknown it must separate (here: index vs Reg(J));
  one-line separation check kills this class before any CAS pricing.
