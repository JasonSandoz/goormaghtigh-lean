# R1.H2.R1.H2 final exhaustive blocker audit (Wave 5, 6/6) — after C19 star GO

Date: 2026-12-19. No Lean run (per task). Supersedes
`drafts/h2_blocker_synthesis.md` (Wave 4) where they differ; that
file's dead-end audit (§3) and cost analysis stand except §4.1,
now executed. Sources: `drafts/h2_c19_pt_star.md/.out` (EXIT:0),
`drafts/h2_c13_pt_detector.md`, `drafts/h2_c13_level4.md`,
`drafts/h2_c19_level4.md`, kerpsi notes, `h2_alt_descent.md`,
assembly v12 notes + wave-4 check logs, STATUS/OBLIGATIONS/dead_end
(STATUS itself is stale: still describes v11/12 and "C19 PT dead"
without the star correction — update owed, see §6).
Leaf OPEN. Nothing here discharges anything.

## 0. Verdict

**The C19 star GO removes the last asymmetry between C13 and C19
and closes failure mode (A) on both curves. It opens no new route
to unconditional closure.** After it, the remaining surface is
exactly two independent walls, and every known attack on either
is dead-ended, proved insufficient by a consistency model, or
infeasible at quantified scale:

- **Wall 1 (mathematics, C13/C19): mode (B) only.** Existence of a
  good-pattern annihilator of the *full* `J(ℚ)`, equivalently
  Φ-injectivity on the MW image `J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`,
  equivalently no primitive saturation generator
  `D ∈ J(ℚ)`, `ℓ(D) ∈ 4ℤ₂^g`, `ℓ(D)/4 ≡ e₀ (mod 2)` (or the other
  bad directions). This is `ker ψ = 0`-strength (C13) resp.
  `Cl_K[2] = 0`-strength (C19, label exact since `ψ ≡ 0`). No
  feasible unconditional substitute is known (§3).
- **Wall 2 (formalisation, all three curves):** Coleman
  identification + Selmer/descent bridge in Lean. Mathlib has no
  Jacobian, Coleman integration, or 2-descent. C7's mathematics is
  unconditional (`bnfcertify = 1`, dim Sel = 1, rank 1), so C7 is
  blocked *only* by Wall 2 plus finite supplier data (§2). C13/C19
  are blocked by both walls independently: removing GRH would not
  close them in Lean, and formalising Coleman theory would not
  remove GRH.

Assembly **v12 is checked clean wave-4** (0 errors, 0 `sorryAx`,
standard-3; `h2_r1h2_assembly_v12_check_wave4.log`), conditional
on **13** `RemainingInputs` fields (C7 4 + C13 5 + C19 4; the
12→13 is content-down packaging, v12 notes). C7 bridge, log-inf
cert, and vanishes cert also check clean wave-4 (superseding
wave-3 errors); **C7 root-data draft does not** (101 errors,
`h2_c7_root_data_check_wave4.log`) — see §2. The conditional
theorem is in good shape; blockers are entirely in supplying
fields.

## 1. What the star GO changed — and what it did not

`h2_c19_pt_star.md`: detector `β = fu1` (a plain unit,
`Nβ = 1`, `idealfactor(β)` empty), `(λ₀,β)₂ = −1` for
`λ₀ = Φ⁻¹(e₀)`, proved two ways (Hilbert matrix `H` rank 39 by
reciprocity, 120-pair product-formula validation 0 failures; and
an `H`-independent direct certificate). Strengthened:
`pair(L₂, units)` rank 12, left kernel = `F`-span, hence

```
Φ(Sel⁽²⁾) = Φ(F)  (dim 6),   U_true = Φ(Sel⁽²⁾)^⊥ = U_F  (dim 12),
dim Sel⁽²⁾ = 6 + dim Cl_K[2],  every extra class strict mod F
(dim ker(loc₂|_Sel) = dim Cl_K[2]).
```

Unconditional modulo labelled inputs only: Coleman `Φ(L₂)` matrix,
odd local conditions `L_p = U_p` at all five bad primes, descent
formalism. No class/unit completeness used; `bnfinit` not run.
All four bad reps detected by single units (`fu1,fu2,fu11,fu12`
detect all four). This corrects `h2_c19_pt_detector.md` §4
("every bad coset a priori attainable" — that used only
fake-Selmer test classes, proved blind `ψ ≡ 0`; the 19-dim unit
space is the right test space) and supersedes the bad-level-2
model in `h2_c19_level4.md` §5. `ψ ≡ 0` and
`dim Sel⁽²⁾ = 6 + dim Cl_K[2]` stand.

Consequences, precisely:

- **Mode (A)/(i) is dead on both curves.** No extra Selmer/MW
  class has `Φ(α) = e₀` (C13: β=fu7, `Φ(Sel)=Φ(F)` dim 3; C19:
  above). The good pattern survives in `Φ(Sel⁽²⁾)^⊥ = U_F` in
  full on both curves: explicit `c ∈ U_F` with `c₀` odd is now an
  unconditional (mod labelled Φ/local inputs) annihilator of the
  *Selmer* image.
- **Mode (B)/(ii) is untouched, both curves.** `W ⊆ U_true`
  may still be strict: a saturation generator has `Φ(δ(D)) = 0`,
  is invisible to every level-2 detector including the new unit
  detectors, and would force `c₀ = 0` for all `c ∈ W` while
  `Φ(Sel⁽²⁾) = Φ(F)`. The bad-saturation consistency models
  (level4 §5 both curves) already have `Φ(Sel)=Φ(F)` — they are
  *consistent with* the star result, not contradicted by it.
- **No dimension/rank bound improves.** `dim Sel⁽²⁾ = 6 +
  dim Cl_K[2]` (C19), `3 + dim ker ψ` (C13) stand; strictness of
  extras (`loc₂ = 0`) is new information about *where* extras
  live, not about *whether* they exist. In particular do not
  quote `dim Sel⁽²⁾ = 6`, rank bounds, or `c ∈ W` as
  unconditional.
- **Label narrowing is now available (bookkeeping, not
  discharge):** C13/C19 pattern-supplier fields can be restated
  as unconditional-mod-labelled-inputs existence in `U_true`;
  the GRH/`ker ψ=0` content concentrates entirely in the
  `integral_vanishes` fields, and within them entirely in
  mode (B) Φ-injectivity (plus Coleman identification, Wall 2).
  Recommended for v13 so the remaining hypothesis is stated at
  its true strength; field-count changes from this are not
  progress toward closure.

## 2. The 13 v12 fields, classified (post-star)

Jointness warning from synthesis stands: {coeff, pattern,
vanishes} is one existential package per curve; instantiating
the explicit `c ∈ U_F` does not discharge pattern fields (it
strengthens vanishes). Post-star, pattern existence in `U_true`
is unconditional mod labels; existence in `W` is mode (B).

| Fields | Class | Blocker |
|---|---|---|
| `c7_root` | Finite supplier data | Draft exists (`h2_c7_root_data.lean.txt`, data `.out` DONE) but wave-4 check has **101 errors** (type mismatches, rewrite failures, unknown `Algebra.algebraMap_int_eq`, noncomputable defs). Fixable formal work, no math blocker, no GRH. Until fixed+rechecked, C7 log pair is derived-from-field, not discharged. |
| `c7_inf_lin`, `c7_inf_cub` | Finite supplier data | Inf cert machinery checks clean wave-4; the data fields themselves (tLin/τ approximations, decay, 7 trace data) remain labelled supply. Formal only. |
| `c7_vanishes_cert` | Identification + annihilation (V1/V2/V3) | Vanishes cert shapes check clean wave-4. Content: V1 log `D₀` comps, V2 Coleman identification, V3 rank-one Selmer relation. Math unconditional (dim Sel=1); V1–V3 need Jacobian/Coleman/descent theory absent from Mathlib (Wall 2). Saturation/generator/torsion inputs proved unnecessary. |
| C13 `ann_coeff/integral/c0_ne_zero/c0_val` (4) | Pattern supplier, joint | Existence in `U_true` now unconditional mod Φ/local labels (PT detector); existence in `W` = mode (B). Weakened pattern is just `c₀` odd + integrality. |
| `c13_integral_vanishes_grh_ker_psi_eq_zero` | Identification + annihilation | **Both walls.** Identification formal (Wall 2); annihilation = mode (B) Φ-injectivity, `ker ψ=0`-strength (Wall 1). Mode (i) eliminated. |
| C19 `ann_coeff/c0_eq_one/integral` (3) | Pattern supplier, joint | As C13, now with star GO: existence in `U_true=U_F` unconditional mod labels; in `W` = mode (B), `Cl_K[2]=0`-strength, label sharp. |
| `c19_integral_vanishes_grh_ker_psi_eq_zero` | Identification + annihilation | **Both walls.** Mode (A) eliminated by star; mode (B) open, same tower as C13. No longer "strictly worse than C13" — parity. |

No field is blocked by anything else: spectral tail (`hg`
proved, `t≤22/21` unconditional), finite range, mod-4,
closed-small (spectral cutoff), disk coefficients (weakened),
affine expansions are discharged/checked.

## 3. Remaining walls in detail; dead ends (do not retry)

**Wall 1 — mode (B) / Φ-injectivity.** Equivalent forms:
`J(ℚ)∩2J(ℚ₂)=2J(ℚ)`; no liftable `α∈Sel⁽²⁾`, `α₂=0`, with
saturated log direction a bad rep; `e₀∉W^⊥`. Strictness from
the star (`extras ⊆ ker loc₂`) restates but does not weaken it:
a bad generator's class is exactly a strict liftable extra.
Every attack audited:

- `bnfcertify` / `Cl_K[2]=0` direct: Minkowski `2.27×10¹⁴`
  (C13, ETA ~3000 yr), `2.12×10²⁸` (C19). Dead.
- Relation saturation, genus theory, analytic `h/m`, Odlyzko:
  certify χ trivial on small primes / genus part 0 / unit-index
  bounds (`m=1` or prime factors `>1009` C13, `m≥103` C19);
  generation bound missing (Minkowski vs GRH Bach, ratio
  `1.7×10⁹`). No `ker ψ=0`, no `dim ker ψ≤7/10`. Dead at
  feasible scale (kerpsi notes).
- Threshold/rank bounds alone: even if proved, pattern does not
  follow (`W={c∈U_F:c₀=0}` counterexample at any `k≥1`).
- Known-point saturation, Cassels–Tate on `F`, more MW
  generators: consistency models both curves satisfy all
  computed data (detectors incl. star, `F`, CT, logs mod 8/32)
  with bad generator present. Lower-bound data cannot bound the
  quotient. Dead as closure; reconnaissance only.
- Fake-Selmer PT detectors: reciprocity blindness (`ψ≡0` C19;
  C13 analogue). Unit detectors (the star) are the correct
  level-2 test space and are now exhausted: they see exactly
  `Φ(Sel)`, and mode (B) has `Φ=0`. No further level-2 detector
  of any kind can touch mode (B) — this is now a theorem-shaped
  statement, not a search failure.
- Level-4 detector: dual 4-Selmer element; existence ⟺
  statement to prove; coefficient field ≥`K(i)` (deg 50/74,
  Minkowski `6.04×10³¹`/`2.77×10⁶¹`), no fake-4-Selmer algebra
  or quartic Hilbert symbol, unit group of `K(i)` unknown
  (explicit units give only embedded rank-18 subgroup at C19),
  expected reciprocity blindness for fake-ambient test classes,
  and level 4 misses level `2^k`, `k≥3` regardless — full
  Φ-injectivity is the whole tower. Specification only.
- Alternative Chabauty/descent: quadratic Chabauty (needs
  `r<g+ρ−1`, itself GRH-conditional; `ρ=1` expected), number-field
  Chabauty/twists, MW sieve (finite-index ⟺ exact rank, stronger
  than `ker ψ=0`), Selmer variety/Chabauty–Kim (no implementation
  at `g=12,18`, bad prime 2), BHT/primitive divisors (S-unit
  equation deg 24/36 infeasible), modular/Frey, odd-`ℓ`/isogeny
  (`Gal=S₂₅/S₃₇`, `End⁰(J)=ℚ` expected), analytic rank/BSD,
  multi-differential exact-3 (needs unproved `dim ker ψ` bound
  and dimension alone doesn't force pattern), composite-`t`
  pullback, Jacobian factorisation. All dead-ended
  (alt-descent §4, synthesis §3).

**Wall 2 — Coleman/descent formalisation.** Identification
halves of the three vanishes fields + V3 + descent formalism
inside C13/C19 vanishes + labelled Φ/local inputs behind both
PT detectors. Disk-series = tiny-integral is elementary/partly
done; core (`∫_∞^q ω = ω(log[q−∞])`, Jacobian group law,
`Sel⁽²⁾ ≅ {α∈K*/K*²:…}`, local conditions, `δ:J(ℚ)/2→Sel`)
has no Mathlib path. Curve-specific Mumford/Cantor Jacobian
moves the group-law label only, leaves log + descent.
Research-scale (months), not a swarm wave. Note the star
detector itself, if formalised, needs Hilbert reciprocity in
deg-37 `K` — also absent; its labelled inputs are cheaper to
keep labelled than to formalise, and formalising them buys
nothing toward mode (B).

**Finite supplier residue (not a wall):** `c7_root` fix
(101 wave-4 errors), `c7_inf_lin/cub` data supply, v13 label
narrowing (§1), STATUS/OBLIGATIONS/dead_end updates (§6),
repunit alignment to real upstream module (stub checked only).
Days-scale formal work; finishes everything finishable without
new theory or GRH.

## 4. Any new route opened by the star? Audited, none

Candidates specifically re-examined post-star:

1. **Strict extras + Cassels–Tate:** extras now known
   `loc₂=0`; a liftable strict extra is a Sha-type class, but
   there is no explicit extra class to pair, CT on `F` is
   provably blind to bad MW extras (they are CT-orthogonal to
   everything), and the consistency models already include
   strict extras + exact CT. No.
2. **Unit-detector method at level 4:** the reciprocity-built
   Hilbert matrix trick does not transplant — level-4 pairing
   is `J[4]` Tate pairing, not a Hilbert symbol in a known
   field; ambient is dual 4-Selmer in `K(i)` scale with unknown
   units and expected fake-ambient blindness; tower remains.
   Exploratory spec only, unchanged from synthesis §4.6. No.
3. **Rank bound from `Φ(Sel)=Φ(F)`:** gives
   `Φ(J(ℚ)/2)⊆Φ(F)` (dim 3/6) but `dim W^⊥=rank` with
   `Φ(J(ℚ)/2)⊆W^⊥` and possible strictness both sides; no
   upper bound on rank, no pattern. Inequalities point the
   wrong way (alt-descent §2). No.
4. **Other-prime Chabauty using strictness at 2:** annihilator
   must vanish on full `J(ℚ)`; information at 2 about Selmer
   image does not constrain `ℓ(D)` direction of a saturation
   generator, and odd-`p` MW sieve is dead-ended. No.
5. **Targeted liftable-class bound / Prym / generation bound:**
   liftability is a `Sel⁽⁴⁾` condition, not expressible in
   `K*/K*²`; `Gal=S₂₅/S₃₇` kills quotient hopes; unconditional
   generation bounds below Minkowski do not exist in the
   literature. Speculative, no formulation. This remains the
   honest statement of what Wall 1 requires absent GRH.

## 5. Ranked remaining work (only live items)

1. **C7 supplier finish** (GO, formal, days): fix `c7_root`
   101 errors + serialized recheck; supply `c7_inf_lin/cub`
   data. Payoff: C7 surface = V1–V3 only. Cheapest real
   progress; do first.
2. **v13 label narrowing** (GO, bookkeeping, hours): pattern
   fields restated unconditional-in-`U_true` (mod Φ/local
   labels, cited to PT/star notes); GRH content isolated in
   vanishes = identification + mode (B). Payoff: hypothesis at
   true strength, auditability. Not discharge; do not quote
   field-count change as progress.
3. **Wall 2 formalisation** (research-scale): Coleman log +
   descent. Payoff: with (1), closes C7 unconditionally in
   Lean; necessary not sufficient for C13/C19.
4. **Wall 1 new global input** (speculative/unbounded): only
   thing that breaks mode (B) absent GRH. No formulation known.
5. **Accept GRH-conditional theorem as deliverable** (zero
   cost, not closure): v12 conditional on 13 fields, hypotheses
   now minimal-honest after (2): C7 V1–V3 + supplier data;
   C13/C19 mode-(B) Φ-injectivity (`ker ψ=0`/`Cl_K[2]=0`
   strength) + identification. Per branch rules this does not
   count as proving R1.H2.R1.H2; no push/submission as such.

Not ranked (dead, §3): everything in synthesis §3 plus
level-2 detector searches of any kind for mode (B) (now
provably exhausted), `bnfcertify`, kerψ removal, QC, MW sieve,
CT/saturation/generator hunts as closure.

## 6. Record updates owed (coordinator)

- STATUS.md: v12/13 checked wave-4 supersedes v11/12; C7
  bridge/inf/vanishes wave-4 clean supersede wave-3 errors;
  `c7_root` 101 errors; C19 star GO (`Φ(Sel)=Φ(F)`, mode A
  dead, mode B only, parity with C13) supersedes "C19 PT
  detector dead" as the whole story (`ψ≡0` stands, fake-class
  blindness stands, unit detector succeeds).
- OBLIGATIONS.md row 24 / dead_end.md: add star GO; close
  "bad level-2 extra kills C19 pattern"; level4 §5 bad-level-2
  model superseded for mode A, bad-saturation model stands;
  do not retry fake-Selmer PT or saturation/CT for mode A.
- C13/C19 labels: narrow to mode-(B) Φ-injectivity in prose
  everywhere `ker ψ=0`/`Cl_K[2]=0` is quoted as the hypothesis
  (those remain sufficient, C19 sharp for dim, but pattern
  needs only Φ-injectivity).

## 7. Bottom line

Mode (A) is closed on both curves; the star was the last
executed GO and it succeeded. What remains is mode (B)
Φ-injectivity (GRH-strength, no feasible route, level-2
methods provably exhausted) and Coleman/descent formalisation
(research-scale), plus days-scale C7 supplier finish. Further
swarm waves on §3 routes will not change this; do not respawn
them. Closure requires either GRH (labelled, not closure per
branch rules), a new global input of `Cl_K[2]` strength, or
months-scale formalisation *plus* one of those for C13/C19.
