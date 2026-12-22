# lane118-1 — INDEPENDENT t12 7/7 verification: LIVE (7/7 confirmed)

Verdict: **LIVE** — the moonshot239 t12 claim is confirmed exactly:
known orbit+D0 span **5/7 → 7/7** inside the computed
**GRH-conditional** kernel (kerDim=7). All 40 claimed raising
factors verify. Script `drafts/lane118_t12_verify.py`, log
`drafts/lane118_t12_verify.log`, 26 PASS / 0 FAIL, EXIT:0, 2.5s.
Repo head was `40163f3` at run time (moved to `f764d4b` by the
coordinator afterwards; this lane touched none of its files). No commit,
no push, no local Lean, no other files written.

**Ceiling, whole:** span-full is inside the computed kernel only.
The t12 export (`drafts/t12_selmer_fast_v3.json`) has
`kerDim=7, kerDimUpper=7, isoUsed=0, certifyResult=0` — the kernel
identification is GRH-conditional (uncertified bnfinit), so this is
**not** unconditional closure. Saturation of the enlarged Γ,
enlarged-Γ cond2 row, Coleman fusion and delta_class at t12 remain
owed. `delta_paid=0`, `closes=0`, H2 open. Nothing here changes
those counters.

## Independence of the path

Not a rerun of `moonshot239.py`; its FastLocal/annihilator-functional
scoring is not reused. Reimplemented from definitions in the verify
script: generic rational polynomial division/gcd, cyclotomics via
Möbius product, bitmask F2 linear algebra, and the P2 local
square-class log — K=Q[z]/(g), g=z²³+4·Σ_{i<23}zⁱ, π=z¹²/2,
R2 basis {zⁱ, i<12} ∪ {πzⁱ, i<11}, A=R2/8R2 with the basis
multiplication table derived once from exact rational products in K
(not orbit_coords' recursive `_mono` table), filtration inverses
precomputed once. δ(D_u)=(−1)^m·u(θ), θ=1/z, i.e. β=rev(u) (m even)
or β=−z·rev(u) (m odd). Only repo data consumed: the 40 claimed
(u,v,coords,φ) rows parsed from `drafts/moonshot239.log` and the
exported ambient generators / pairing matrix P (25×39) / sigma
matrix (25×7). Canonical definition located at
`drafts/mumford_gap.py` `Slice.coords_of_beta`/`beta_of_u` +
`drafts/orbit_coords.py` `LocalRing`, and cross-checked against
`Slice(12)` itself at the end (bytecode writing disabled):
D0/orbit/span agree, all 40 hits' local+kernel coords agree 40/40.

Well-definedness asserted in-run: sigma = P·kernelBasis exactly;
ker(Aamb) (dim 14) ⊆ ker(P), so pairing vectors are well-defined;
sigma column rank 7, so kernel coords are unique when they exist.
Local-log self-tests: basis reps {1+πⁱ, i odd<46} and {5} recover
their coords, deterministic unit squares and (1+z)² have zero coords.

## Results

(a) **Divisibility 40/40.** Every claimed u is monic, u(0)≠0,
deg v < deg u, and u | v²−f over Z by own rational division
(integer quotient, remainder exactly 0), f=1+4y+…+4y²³.
v mod u equals the claimed v and (v mod u)²≡f (mod u), 40/40.
gcd(u,u′)=gcd(u,f)=gcd(u,v)=1, 40/40 (separable Mumford pairs).
40 distinct u; degrees sorted
[4,6,11,12,13,13,14×5,15×5,16×16,17×4,18].

(b) **Base recomputed.** D0 (β=−z): coords `[0,0,0,1,0,1,0]`,
pairing vector equals exported `sigmaD0`. Orbit d∈{3,6,7,12,21,23,24}
(families A:23, B:3/7/21, C:3/6/12/24; Φ_d|v²−f exact, 8 family
checks; relations sum_A=sum_B=D0 in coords):

| d | coords |
|---|---|
| 3 | `[0,1,0,0,0,0,1]` |
| 6 | `[1,0,0,0,0,0,0]` |
| 7 | `[1,0,1,1,0,1,1]` |
| 12 | `[0,1,0,0,0,0,0]` |
| 21 | `[1,1,1,0,0,0,0]` |
| 23 | `[0,0,0,1,0,1,0]` (= D0) |
| 24 | `[0,0,1,0,0,0,0]` |

Base (D0+orbit, 8 vectors) rank **5** in kernel coords and in local
coords. Annihilator space of the base is exactly
span{`[0,0,0,0,1,0,0]`, `[0,0,0,1,0,1,0]`} (nullspace recomputed,
both annihilate every base vector) — claimed basis confirmed.

(c) **Full kernel coords, all 40.** Independent coords equal claimed
coords **40/40**; φ=(φ₁,φ₂) equals claimed φ **40/40**, with
(1,0)×10 and (1,1)×30 (no (0,1); the two types span F2², which is
what fills the gap). Two smallest by degree (next degree is 11):

| u | v | coords | φ |
|---|---|---|---|
| `[1,2,2,1,1]` (deg 4) | `[-5,-4,6,14]` | `[0,1,0,0,1,0,0]` | (1,0) |
| `[1,-1,1,-1,1,-1,1]` (deg 6, Φ₁₄) | `[-1,0,-2,0,-2]` | `[1,0,0,0,1,1,1]` | (1,1) |

(d) **Span ranks over F2:** base 5/7; base+deg4 hit 6/7;
base+deg6 hit 6/7; base+both smallest **7/7**; base+all 40 **7/7**
(local-coordinate span also 7).

(e) **Mutation controls all fail as required:** v₀+1, u₀+1 and u₁+1
each break u|v²−f for 40/40 hits; β·(1+π) changes local coords
40/40; β·(1+z)² leaves local coords unchanged 40/40 (square
invariance); bit0-flipped annihilator `[1,0,0,0,1,0,0]` does not
annihilate the base.

```
RESULT lane118_t12_verify verdict=LIVE hits=40 divides=40/40 v_mod_u=40/40 coords=40/40 phi=40/40 phi10=10 phi11=30 base_rank=5/7 base_plus_2smallest=7/7 base_plus_all40=7/7 kerDim=7 kerDimUpper=7 isoUsed=0 certifyResult=0 grh_conditional=1 delta_paid=0 closes=0 failures=[]
EXIT:0 elapsed=2.5s
```

Parent fold (coordinator's, not done here): t12 span 5/7→7/7 may now
be recorded as independently verified (GRH-conditional kernel);
generator bank should include at least the deg-4 and Φ₁₄ hits above.
Still owed at t12: saturation, enlarged-Γ cond2, Coleman fusion,
delta_class. C19 untouched by this lane.

## Friction footer

- Slowed by: first prototype multiplied in A via exact Fraction
  arithmetic per operation (timed out >10s before ambient coords);
  deriving the R2/8R2 basis table once from exact K products +
  precomputing filtration inverses brought the full 40-hit verify
  to 2.5s. One self-test length bug (unit coords are e+1=24 long,
  not e) caused a first-run EXIT:1 with all claim checks passing;
  fixed and rerun clean.
- Guessed: nothing load-bearing; every claimed number (40 coords,
  40 φ, annihilators, base rank, smallest hits) was recomputed and
  compared, plus canonical `Slice` cross-check 40/40.
- Rule that would help: independent-verify lanes should state the
  local-log dimension bookkeeping (local e+2=25, unit e+1=24)
  up front, and derive A-arithmetic tables from exact K arithmetic
  rather than per-operation Fractions.
