# Lane132-8 — saturation244 + fake-Selmer combined rank bound, all slices

Verdict: **combined bound computed; neither saturation244 nor the
fake-Selmer sieve shrinks any rank interval.** H2 OPEN, `closes=0`,
`delta_paid` t9 only, promotions=0. Scope only
`drafts/lane132_8_sat.{py,md}`; no commit, no Lean.
Script EXIT:0 (exports read directly; orbit-span floor rerun
`drafts/orbit_coords.py` EXIT:0).

## The bound (and what each ingredient actually buys)

For every slice, with `a` = known divisor span dim in the computed
2-Selmer kernel, `s=kerDim`, `upper=kerDim+isoUsed`:

```
a <= r <= upper     modulo GRH/certify + delta_class identification
```

Upper: `0 -> J(Q)/2J(Q) -> Sel^(2) -> Sha[2] -> 0`, `J(Q)[2]=0`
(odd-degree model), exports `fakeDim=s, kerPsiDim=0` — GRH-conditional
where certify=0, so quote `upper`, never bare `s`, at iso slices
(t16: `[1,5]`, not `[1,3]`; t17/C19 iso discharged, upper=s).
Lower: delta-image independence of known divisors (orbit local span;
enlarged bases at t12/t17/t18/C19), unconditional as independence.

- **Saturation244** (basis-Γ, Coleman ℓ): Z-independence of the basis
  and, **only when `a=upper`** (rank exact, finite index, Sha[2]=0
  modulo ID), index prime to `2ℓ`. When `a<upper` it is primitivity
  of the known sublattice only — no conclusion about missing
  directions, Sha[2], or full-Γ index.
- **Fake-Selmer sieve** (BS two-cover, moonshot265/lane131_9):
  restricts **point** coordinates, never rank. Control, both sieved
  slices: `ceil(log2 #survivors) < a` (C19: 1<5, survivors {0,d0}/64;
  t12: 4<7, survivors 14/128), so an `r <= log2 survivors` reading is
  refuted by the known independent divisors themselves (divisor
  coords sieve-killed 30/32 at C19 — points ≠ divisors).

## All slices

| slice | g | a | s | upper | r∈ | exact | ℓ | sat | sieve surv | index ⊥ | GRH |
|---|---:|---:|---:|---:|---|---|---:|---|---|---|---:|
| t3 | 2 | 1 | 1 | 1 | [1,1] | yes | 5 | – | – | 2 | 0 |
| t4 | 3 | 1 | 1 | 1 | [1,1] | yes | 3 | – | – | 2 | 0 |
| t5 | 4 | 2 | 2 | 2 | [2,2] | yes | 3 | sat3/5=1 | – | 2,3 | 0 |
| t6 | 5 | 3 | 3 | 3 | [3,3] | yes | 5 | – | – | 2 | 0 |
| C7 | 6 | 1 | 1 | 1 | [1,1] | yes | 3 | – | – | 2 | 0 |
| t8 | 7 | 3 | 3 | 3 | [3,3] | yes | 3 | sat3=1 | – | 2,3 | 0 |
| t9 | 8 | 4 | 4 | 4 | [4,4] | yes | 5 | – | – | 2 | 0 |
| t10 | 9 | 1 | 2 | 2 | [1,2] | no | 3 | – | – | – | 1 |
| t11 | 10 | 3 | 4 | 4 | [3,4] | no | 3 | – | – | – | 1 |
| t12 | 11 | 7 | 7 | 7 | [7,7] | yes | 5 | sat5/3=1 | 14/128 | 2,5 | 1 |
| C13 | 12 | 2 | 2 | 2 | [2,2] | yes | 3 | sat3/5=1 | – | 2,3 | 1 |
| t14 | 13 | 4 | 6 | 6 | [4,6] | no | 3 | – | – | – | 1 |
| t15 | 14 | 5 | 5 | 5 | [5,5] | yes | 5 | sat5/3=1 | – | 2,5 | 1 |
| t16 | 15 | 1 | 3 | 5 | [1,5] | no | 3 | – | – | – | 1 |
| t17 | 16 | 5 | 5 | 5 | [5,5] | yes | 3 | sat3=1 | – | 2,3 | 1 |
| t18 | 17 | 11 | 11 | 11 | [11,11] | yes | 5 | sat5/3=1 | – | 2,5 | 1 |
| C19 | 18 | 5 | 6 | 6 | [5,6] | no | 3 | known5 sat3=1 | 2/64 | – | 1 |

`a` provenance: orbit span (orbit_coords RESULT t3..t19:
1,1,2,3,1,3,4,1,3,5,2,4,5,1,3,9,3) enlarged at t12→7 (moonshot239
Φ₁₄+mumford_deg4), t17→5, t18→11, C19→5; t9 local span 4/4 (kernel
coords defective, enlarged Γ=⟨D0,D1⟩). Saturation: moonshot244 +
solve121_sat (t18) + lane126_6 (t8, C13 2nd method) + lane127_6 (t5);
t15 Lean shard still UNCHECKED (exit143×2, lane131_6) — CAS sat only.
Exact-rank 12/17 modulo ID; non-exact t10/t11/t14/t16/C19.
`r<g` at all 17 slices even at `upper` (min margin g−upper=1 at t3):
Chabauty range was never the binding constraint; primitivity/index
and point-coord exclusion are what sat/sieve buy.

## Corrections / consequences

1. **t12 span label**: lane131_9/lane132_10 "known span 5/7, missing
   10/96" is the pre-moonshot239 orbit-only span. Enlarged span is
   7/7, r=7 exact modulo GRH ID, sat5 index prime to 10. The sieve
   survivors 14/128 stand as a point-coord restriction; the
   "missing coset" interpretation does not.
2. **C19 dichotomy unchanged by combining**: r=5 (known Γ full-rank,
   sat3 ⇒ index prime to 3, Sha[2] dim 1) or r=6 (missing generator,
   Sha[2]=0). Sieve {0,d0} + known-5 sat3 are consistent with both
   and distinguish neither; Coleman log-span need (6 if r=6) is
   untouched. Consumption must be via point-coord sieve (R3/R5),
   not via a rank improvement — there is none.
3. **Cheapest saturation244 extensions**: exact-rank but sat-untested
   t3 (ℓ5), t4 (ℓ3), t6 (ℓ5), C7 (ℓ3), t9 (ℓ5, basis must be named
   first — enlarged Γ). Each would give index prime to 2ℓ at a
   certify-unconditional slice; none moves closes/delta/promotions.
4. Non-exact slices t10/t11/t14 have no enlarged-span record on file
   (orbit `a` only) and no sieve run; a sieve there would restrict
   point coords only, per control above — do not staff it as a
   rank-bound lane.

Real vs prep: real = interval/exactness/index ledger all slices +
sieve-rank fallacy control + t12 label correction. Prep = extension
queue in (3). No slice closes.

```
RESULT lane132_8_sat slices=17 exact_rank=12/17 nonexact=t10[1,2],t11[3,4],t14[4,6],t16[1,5],C19[5,6] interval_shrunk_by_sat_or_sieve=0 sieve_rank_bound=KILLED_control sat_index_prime_to_2ell=t5,t8,t12,C13,t15,t17,t18 sat_untested_exact=t3,t4,t6,C7,t9 chabauty_r_lt_g=all17 t12_span_label_corrected=7/7_not_5/7 delta_paid=t9_only closes=0 promotions=0 EXIT:0
```

## Friction footer
- Trouble: C7 export is older schema (literal `json` prefix, no
  kerDim/isoUsed/genus keys) and t9 certify status in its export is
  superseded (delta STRONG paid later); loader handles both, but a
  naive all-exports table would crash or mislabel GRH at t9/C7.
  Rule: slice tables read superseding export per slice (t17 v4,
  C19 solve121) and state certify provenance, never export-default.
- Trouble: three different "spans" circulate for t12 (orbit 5/7,
  enlarged 7/7, sieve ker-e 5/7) and lane131_9/132_10 quoted the
  stale one as current. Rule: span quotes name the generating set
  (orbit-only vs enlarged basis), per orbit_coords friction rule.
- Guessed: t10/t11/t14 enlarged span = orbit span (no enlarged
  record found by grep; absence of record, not proof of absence);
  Coleman ℓ at t3/t4/C7 by 3∤t⇒3 / 3|t⇒5 rule, not a banked table row.
