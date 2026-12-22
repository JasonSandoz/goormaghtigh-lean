# Moonshot246 — q-saturation / index bound for known MW span Γ

Verdict: **KILLED** as a standalone closure route (exact test
`drafts/lane120_moonshot246.py`, log `drafts/lane120_moonshot246.log`,
EXIT:0, 49.4s). Not progress: H2 OPEN, spans unchanged (t12 7/7,
t15 5/5, t17 5/5, t18 11/11, C13 2/2, C19 5/6 gap 1), q-purity
still UNKNOWN at every slice, `delta_paid=0, closes=0, GRH=1`.
No commit, no local Lean; only `drafts/lane120_moonshot246.{py,log}`
and this file written.

## Distinctness

Not moonshot233 (Gram/regulator determinant cannot see index;
rescue needs external regulator bound) and not the planned Coleman
log-lattice primitivity (lane118_t12_cond2 §1.2C). This lane tests
finite-field reduction certificates / index bounds for the owed
debt: index `[J(Q):Γ]` prime to the Coleman prime q (q=3 if 3∤t,
q=5 if 3|t, bad reduction at 3; coleman_true_ann_plan §3).
2-saturation (index odd) already follows from span-full + Selmer
identification, GRH-labelled; q-purity is the span-blind part.
Grep of `drafts/moonshot2*.md`/`lane11*.md` for
`J(F_q)|reduction mod q|hyperellcharpoly`: no hits.

## Three blindness facts (structural)

1. **Banked F₂ data**: q odd ⇒ δ(qD)=δ(D) in F₂^kerDim. Γ and qΓ
   have identical coords/span, indices differ by q^r. No span,
   Selmer-mod-2, or cond2-vacuity data can see q-purity.
2. **Reduction mod ℓ≠q**: if q∤#J(F_ℓ), multiplication by q is an
   automorphism of J(F_ℓ), so red_ℓ(qΓ)=red_ℓ(Γ) exactly. Any
   certificate using only red_ℓ(Γ) at such ℓ cannot distinguish
   q-pure Γ from qΓ. (The naive "q∤[J(F_ℓ):red Γ] ⇒ q-pure" is
   false in general: Γ=Z vs qΓ=qZ in Z, ℓ≠q.)
3. **Reduction mod q** is the only finite-field test that can work
   in principle: Γ/qΓ → J(F_q)/qJ(F_q) injective ⇒ q-purity
   (qx=γ ⇒ red γ∈qJ(F_q) ⇒ γ∈qΓ ⇒ x∈Γ+tors). Necessary dimension
   condition: r ≤ dim J(F_q)/qJ(F_q) = dim J(F_q)[q] ≤ v_q(#J(F_q)).

Pre-registered criterion (in script docstring, before running):
LIVE iff some full slice has r ≤ v_q(#J(F_q)); KILLED iff every
slice has r > v_q(#J(F_q)) and a blind auxiliary ℓ exists everywhere.

## Exact computation

`#J(F_ell)=P_ell(1)`, P_ell = Frobenius charpoly (PARI
`hyperellcharpoly`), cross-checked in-run by own point counts
#C(F_ell), #C(F_{ell²}) against the first two power sums of P_ell,
functional equation c_{2g−i}=ell^{g−i}c_i asserted for every
charpoly used, good reduction gcd(f,f′) mod ell = const (sympy),
factorisation by `factorint`. Mutation control: dimension test
passes at r′=v_q, so it discriminates.

```
t=12 q=5 r=7  #J(F_q)=42361572     =2^2*3*11*61*5261        v_q=0 blind_aux=[7,13]
t=15 q=5 r=5  #J(F_q)=5476562435   =5*47*877*26573          v_q=1 blind_aux=[7,11,13]
t=17 q=3 r=5  #J(F_q)=89350304     =2^5*89*137*229          v_q=0 blind_aux=[7,13]
t=18 q=5 r=11 #J(F_q)=753482121592 =2^3*19*331*14976191     v_q=0 blind_aux=[7,11,13]
t=13 q=3 r=2  #J(F_q)=529152       =2^8*3*13*53             v_q=1 blind_aux=[11,13]
t=19 q=3 r=6  #J(F_q)=343770288    =2^4*3*283*25307         v_q=1 blind_aux=[7,11,13]
RESULT moonshot246 verdict=KILLED slices_obstructed=6/6 max_vq=1 blind_aux_all=1 q_purity=UNKNOWN delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=49.4s
```

v_q(#J(F_q)) ≤ 1 at **every** slice while r ≥ 2 (C19: span 5 > 1
already, before the missing generator). So Γ/qΓ → J(F_q)/qJ(F_q)
has kernel of dimension ≥ r−v_q (1 at C13, up to 11 at t18):
reduction mod q provably cannot certify q-purity anywhere, and
blind auxiliary ℓ∈{7,11,13} exist at every slice. Even the
smallest slice C13 (r=2) fails by one dimension.

## What remains / salvage

- q-purity can only come from genuinely q-adic or global input:
  Coleman log-lattice primitivity at q (already planned, lane118
  §1.2C; inconclusive if local index is divisible by q), q-descent
  (pricing only: J[q] Galois representation in GL_{2g}(F_q),
  g≥11, no Magma — not staffable), or regulator/BSD index bound
  (moonshot233: Gram alone cannot, rescue needs external bound).
- Even a q-purity certificate would not close any slice:
  delta_class/GRH and Coleman true-Ann remain owed everywhere.
  Saturation/index work should not be staffed ahead of Coleman
  fusion; record `index_q_part: UNKNOWN` (lane118 R5 default).
- Salvage: exact #J(F_q) table + factorisations above (also gives
  J(F_q) q-part ≤ q¹, so J(Q)_tors q-part injects into a group of
  order ≤ q at the Coleman prime — torsion pinning is cheap here);
  do not re-propose reduction-mod-ℓ saturation tests at any ℓ.

## Friction footer

- Slowed by: PARI `hyperellcharpoly` at auxiliary ℓ∈{17,19,23},
  genus ≥11 silently truncates/errors (34/42 charpolys returned,
  functional equation violated, e.g. duplicated trailing
  coefficients) — first run EXIT:1, nothing banked. Restricting
  aux ℓ to {7,11,13} + asserting the functional equation and
  point-count cross-checks on every charpoly fixed it; 49.4s total,
  dominated by PARI at ℓ=13.
- Guessed: nothing load-bearing; r/span/q per slice are pinned
  from STATUS/lane116_t12/coleman_true_ann_plan in the docstring,
  everything else asserted in-run. q-descent infeasibility is
  pricing, labelled as such, not an exact kill.
- Rule that would help: never trust `hyperellcharpoly` output
  without the functional-equation + #C(F_ell) cross-check in the
  same run; and state the r ≤ v_q(#J(F_q)) dimension screen in
  any future saturation brief before pricing a reduction test.
