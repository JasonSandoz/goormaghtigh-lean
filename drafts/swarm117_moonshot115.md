# swarm119 moonshot115 (swarm117 series) — Yang–Baxter / six-vertex Bethe ansatz for the missing generator

Verdict: **KILLED (cheap, structural + numeric).** No Lean/GHA/git run.
Pays nothing toward span/saturation/cond2/Coleman/delta_class. closes=0.

## Distinctness

`grep -i "yang-baxter|bethe ansatz|six-vertex"` over
`drafts/swarm117_moonshot*.md` (1–114) and `theories-h2.md` (B1–B50
series): **0 hits**. Nearest neighbours are different mechanisms:
moonshot71 chip-firing/sandpile (critical group, no R-matrix),
moonshot34 free probability (Frobenius operators), moonshot47
supersingular isogeny graph, moonshot56 Bost–Connes. None uses an
integrable transfer matrix, ice rule, or Bethe equations.

## The moonshot as stated

Hard slices are span gap-1 (STATUS 2026-12-21 ~12:15: t17 4/5,
t18 10/11, C19 5/6; one independent Mumford generator short at each).
Encode Mumford-box candidates `(u,v)`, `u | v^2 - f_t`, as arrow
configurations of a six-vertex model on an `L x L` lattice
(`L` ~ coefficient count): local weights `a,b,c` reward
coefficient patterns compatible with `u | v^2 - f_t`; the partition
function `Z = sum_config prod weights` concentrates (low
temperature / dominant transfer-matrix eigenvector) on valid
candidates. Integrability is the hoped-for free lunch: the
Yang–Baxter equation `R12 R13 R23 = R23 R13 R12` makes transfer
matrices commute, `[T(u), T(v)] = 0`, and the Bethe ansatz
diagonalises `T(u)` exactly via Bethe roots `{lambda_j}` solving
`prod_k sinh(lambda_j + eta/2)/sinh(lambda_j - eta/2) =
- prod_{k != j} sinh(lambda_j - lambda_k + eta)/sinh(lambda_j - lambda_k - eta)`.
Read the missing generator off the dominant Bethe state / roots,
bypassing box search and halving.

## Cheap test (run, python3/numpy, toy L=4,6,8)

Trigonometric six-vertex `R(u)`: `a=sin(u+eta), b=sin u, c=sin eta`,
`eta=0.7`; `T(u) = tr_aux prod_j R_aux,j(u)`, periodic.

```
YBE_residual = 1.388e-16                       (machinery is real)
L=4 dim=16  comm_residual=2.220e-16
  u=0.2/0.4/0.9 dom_eig=0.4593/0.9453/2.5991 support=6/16  magnetizations=[2] vec_min_on_support=0.9237
  half-filling sector dim=6  vec_min/max=0.9237 frac>0.5max=1.000 all_positive=True
  half-fill cos(u=.40,.41)=1.000000 cos(.40,.90)=1.000000
L=6 dim=64  comm_residual=1.110e-16
  support=20/64 magnetizations=[3] vec_min_on_support=0.7579
  half-filling sector dim=20 vec_min/max=0.7579 frac>0.5max=1.000 all_positive=True
L=8 dim=256 comm_residual=1.943e-16
  support=70/256 magnetizations=[4] vec_min_on_support=0.5330
  half-filling sector dim=70 vec_min/max=0.5330 frac>0.5max=1.000 all_positive=True
```

## Why it dies (three independent reasons)

1. **Perron–Frobenius positivity kills selection.** For any
   positive weights making `T` irreducible within a magnetization
   sector, the dominant eigenvector is *strictly positive on the
   whole sector* — numerically min/max = 0.92/0.76/0.53 at
   L=4/6/8, every entry > 0.5·max. Thresholding it returns the
   entire sector, not one sparse Mumford `u`. The dominant Bethe
   state is a delocalised superposition of *all* half-filling
   configurations; it contains no distinguished candidate to read
   off. Escaping PF needs signed/complex weights, which abandons
   the physical Bethe regime and leaves a generic eigenvector /
   partition-function problem (six-vertex counting is #P-hard in
   general) with no advantage over the existing box screens.
2. **Ice rule = wrong conservation law.** Six-vertex weights
   conserve magnetization (arrow flux), so `T` is block-diagonal
   by Hamming weight (support exactly one sector above). Nothing
   in Cantor composition / the Jacobian group law conserves
   coefficient Hamming weight of `u`; the missing generator is not
   confined to a weight sector, and forcing it into one is an
   extra unproved constraint that can exclude the very vector
   sought. Breaking the ice rule (eight-vertex / generic weights)
   breaks YBE integrability — the free lunch was the ice rule.
3. **No parameter freedom, no F2 map.** Commuting `T(u)` share
   eigenvectors (cos = 1.000000 across u above): spectral-parameter
   tuning produces zero new candidates; only the single anisotropy
   `eta` moves the state, a 1-real-parameter family asked to hit a
   discrete F2 Selmer vector. Bethe roots themselves solve a
   coupled polynomial system of size L/2 — the same difficulty
   class as the Mumford MQ system (moonshot12), re-encoded, with
   no homomorphism to `J_t[2]`/Selmer, no group-law compatibility,
   and no certificate a verifier could check short of re-running
   the search it was meant to replace.

Salvage: none live. A signed-weight variant is moonshot45
(annealing) / moonshot18 (ML ranking) in R-matrix costume; a
Bethe-root solver is moonshot12 (Gröbner/XL) with transcendental
coefficients. Do not staff.

## Friction footer

- Friction: first transfer-matrix build used arbitrary `(a,b,c)`
  triples, which do **not** commute (residual 4.6–77) — commutativity
  holds only inside a fixed-anisotropy spectral family; caught by
  checking `[T,T]` before interpreting eigenvectors. Rule: verify
  the integrability identity numerically before reading any
  eigenvector as a Bethe state.
- Friction: brute-force `T` construction at L=8 backgrounded
  (~73 s); toy sizes suffice for a PF/sector kill — cap L<=6 in
  future moonshot toys.
- Distinctness grep over 1–114 + theories-h2 done before filling;
  file written first as placeholder, then filled. No Lean/GHA/git.
