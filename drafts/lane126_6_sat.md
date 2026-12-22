# Lane126-6 — saturation244 audit/extend: C13 second-method CONFIRMED, t8 extension sat3=1

Verdict: **genuine; extension landed.** H2 OPEN, `closes=0`,
`delta_paid` t9 only (0 from this lane). Scope only
`drafts/lane126_6_sat.{py,md,log}`; no commit/push, no local Lean,
no Magma, caps frozen. Run:
`~/miniforge3/envs/sage/bin/python -u drafts/lane126_6_sat.py`,
EXIT:0, RESULT in log.

Claim under audit: Coleman-ℓ saturation full-span 5/5
(C13/t12/t15/t17/t18, moonshot244 + solve121_sat t18 11/11) incl.
C19 known-5 sat3 5/5. This lane independently recomputes **one**
slice (C13) by a second method and extends to the next untested
full-span slice (**t8**). The other four full-span slices and C19
known-5 are NOT rechecked here and still rest on moonshot244/
solve121_sat + lane122 verify (which imported moonshot244 Cantor).

## Second method (C13, s=2, Coleman ℓ=3, Γ=⟨D0,D5⟩)

- Jacobian arithmetic is **Sage's** hyperelliptic Jacobian
  (targeted imports; `sage.all` broken, missing `gap`), not
  moonshot244's own Cantor code — that module is not imported.
- Formulation is basis-free direct divisibility, not just coords:
  per prime, `a_i=m·γ̄_i`, `m=#J(F_p)/3^k`, `H=A_3` generated from
  random F_p points + F_{p²} conjugate-pair divisors and certified
  `|H|=3^k`; every nonzero `e∈F_3²` is tested for
  `Σe_i a_i ∈ 3H`. Coset coords/rank computed alongside.
- Caveat whole: Sage `zeta_function` calls PARI
  `hyperellcharpoly` internally, so `N=#J(F_p)` is the same engine
  as moonshot244's `gp_N`. Cross-checked here by direct `#X(F_p)`
  point count vs L-coefficient and `N·R=0` in Sage arithmetic for
  random R at every counted prime. Arithmetic + formulation are
  independent; N engine is not.
- Result: p=7 (k=1, N=13322040702, coords [(1,),(0,)] — banked
  [(2,),(0,)], same vanishing pattern: D5 coord 0, D0 nonzero;
  direct kernel {(0,0),(0,1),(0,2)}), p=19 (k=2,
  N=2420780754234096, coords [(0,2),(2,1)] vs banked [(0,1),(2,1)],
  GL-equivalent basis change). Rank 2/2, direct kernel
  intersection {(0,0)}. **C13 sat3=1 confirmed**: Γ∩3J(Q)=3Γ for
  basis-only Γ=⟨D0,D5⟩, unconditional (no Selmer/GRH input to
  saturation itself; finite-index identification keeps its labels).
  Coords are basis-of-H/3H dependent and vary with generation
  order; rank/kernel pattern is the invariant.

## Extension (t8, s=3, Coleman ℓ=3, Γ=⟨D0,D3,D5⟩)

t8 was full-span (kerDim=3, orbit span 3, gap 0 — re-asserted
in-script from exported Selmer coords via mumford_gap Slice(8),
label only) but never saturation-tested in moonshot244 (which
staffed only C13/t12/t15/t17/t18). Basis kernel coords
D0=[1,0,1], D3=[1,0,0], D5=[1,1,0], F₂-rank 3. Exact
`u | v²−f_8` over Z per generator asserted in-script.

Scan p=3..37 (skips recorded, never counted: 3,5 u_nonsep;
7,17,23,29,31 ℓ∤N/k-cap/genfail token): counted rows
p=11 (k=2, coords [(1,),(1,),(0,)]), p=13 (k=2, all-zero row,
harmless), p=19 (k=4, [(1,),(1,),(2,)]), p=37 (k=1,
[(0,),(1,),(1,)]). Rank 3/3, direct kernel intersection
{(0,0,0)}. **t8 sat3=1**: ⟨D0,D3,D5⟩ is 3-saturated,
Z-independent; Coleman-ℓ primitivity at t8 drops the saturation
conditional for this basis-only Γ. Ceiling whole: transfer to an
enlarged Γ with non-orbit generators is not claimed (same ceiling
as moonshot244); orbit relations D13=−3D0, D0+D3+D5+D15=0 would
make all-orbit Γ equal this subgroup, but those relations are
cited, not re-proved here. No slice closes; cond2/Coleman
assembly/delta_class/Lean transcription all remain.

## Mutations (3/3 detected)

- M1: C13 D5→3·D5: rank drops 2/2→1/2, kernel intersection gains
  (0,1),(0,2) — detected.
- M2: single-entry flips of t8 coord rows vs direct 3H-membership
  kernel: genuine rows match direct kernel; 8/30 flips change the
  predicted kernel and are detected (flips in redundant rows, e.g.
  the p=13 zero row, legitimately need not change it — reported,
  not hidden).
- M3: C13 D5 v=1→2: exact division `u | v²−f_13` fails — detected.
- Controls in-script per prime: coord(ℓa₀)=0,
  coord(a₀+a₁)=coord(a₀)+coord(a₁), `N·R=0`, point-count vs L.

```
RESULT lane126_6_sat C13:s2,coleman_ell3,sat3=1(rank2/2,primes[7, 19],sage_second_method=1) t8:s3,coleman_ell3,sat3=1(rank3/3,primes[11, 13, 19, 37],extension=1) mutations=3/3_detected delta_paid=0 closes=0
EXIT:0
```

Parent fold candidates: saturation ledger add t8 sat3=1
(basis D0/D3/D5, primes 11/19/37 essential, 13 zero row);
C13 row annotate "second-method Sage-arithmetic confirmed
(N engine still PARI)"; next untested full-span slices in the
same sense: t6 (ℓ=5), C7/t4/t5/t9-family — each needs its basis
records named before staffing.

## Friction footer

- Trouble: `sage.all` import dies on missing `gap` binary (known,
  solve121); targeted imports
  (`sage.schemes.hyperelliptic_curves.constructor` etc.) work and
  give a genuinely independent Jacobian arithmetic. Rule: Sage
  lanes smoke-test targeted imports, never `sage.all`.
- Trouble: first H-closure implementation seeded the coset with H
  itself, so generation silently never adjoined (all primes
  skipped, rank 0 — caught by the C13 expectation, not by a false
  positive). Rule: generation-failure=skip saved the verdict;
  assert counted primes nonempty for fixed-prime slices.
- Trouble: point-count sign (`#X=p+1+c₁`, not `p+1−c₁`) and
  coord-basis nondeterminism across runs (Sage RNG in
  GF(p²).random_element; now seeded). Rule: bank kernel pattern /
  rank as invariant, coords only with basis provenance.
- Guessed: nothing in verdicts; "next slice" interpreted as next
  untested full-span slice (t8) — brief did not name it.
