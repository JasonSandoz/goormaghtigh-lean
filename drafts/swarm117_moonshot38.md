# swarm117 lane101 moonshot38 — Level-2 theta / Kummer embedding (Heisenberg–Schrödinger) for the missing span vector

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED** (as a search route; representation-only at t12). No Lean/GHA/git.

## Distinctness
Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117 moonshots 1–30 present in `drafts/` (square sieve, GA, Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL, Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL, quantum ×2, homotopy, model theory, tensor network, ML, SOS/Lasserre, Belyi, digit DP, dynamics, belief propagation, TMF, Khovanskii, ISD ×2, Boolean Fourier, compressed sensing). Grep: `theta group|heisenberg|clifford|spinor` = 0 hits in those files. This is Mumford's *theta* theory, not the Mumford (u,v) representation already in use.

## Idea
For C_t: x²+x+1 = R_{2t}(y) (deg 2t−1, genus g = t−1), J_t with symmetric theta divisor Θ. The level-2 theta group is the Heisenberg extension 1 → G_m → G(2Θ) → J_t[2] → 0; its Schrödinger representation is H⁰(J_t, 2Θ), dim 2^g, giving the Kummer embedding J_t/{±1} ↪ P^{2^g−1} cut out by Riemann theta relations, with Mumford duplication formulas. Hope: (i) the missing orbit-span vector (gap 1 at t12 6/7, t17 4/5, t18 10/11, C19 5/6) becomes a point of the Kummer variety whose theta coordinates are *linear-algebraic* (Heisenberg action = signed permutations / Walsh–Hadamard), so the Selmer/span condition is a finite Fourier condition rather than a Mumford-box search; (ii) duplication is a convolution, FFT-able in O(g·2^g), so arithmetic on coordinates is cheap even at g=18.

## Cheap test (exact counts, run this lane)
```
t=12 g=11 kerDim=7  theta_coords=2048    P^2047    dup_total=4.194e6   quadrics~2.097e6
t=17 g=16 kerDim=5  theta_coords=65536   P^65535   dup_total=4.295e9   quadrics~2.147e9
t=18 g=17 kerDim=11 theta_coords=131072  P^131071  dup_total=1.718e10  quadrics~8.590e9
t=19 g=18 kerDim=6  theta_coords=262144  P^262143  dup_total=6.872e10  quadrics~3.436e10
```
Storage is fine (≤2.1 MB/coordinate vector at 8 B); naive duplication/relations are not, though FFT rescues duplication alone.

## Why killed
1. **Circularity (fatal).** Theta coordinates are coordinates *of a divisor class one already has*. The embedding does not manufacture the missing generator: finding it becomes finding a rational point on the Kummer variety in P^{65535} (t17) defined by ~2.1×10⁹ Riemann quadrics — strictly worse than the current Mumford (u,v) box, where the unknown is one degree-≤g polynomial. The Heisenberg/Fourier structure acts on J_t[2] (already fully known via the Selmer matrices), not on the unknown MW class; it re-encodes the 2-torsion data, paying nothing toward span/saturation/delta_class.
2. **No cheap coordinate source.** Computing theta nullwerte needs a p-adic period matrix (g×g) plus the theta series sum over Z^g: truncation box (2B+1)^g is 3¹⁶ ≈ 4.3×10⁷ terms at the useless B=1 and 5¹⁶ ≈ 1.5×10¹¹ at B=2 for t17, with convergence at the small Coleman primes not controlled. Algebraic evaluation via H⁰(2Θ) sections requires an explicit symmetric Θ and trivialisation at the unknown class — again circular.
3. **Height/precision.** Even granted coordinates of known orbit divisors, recognising the missing class from theta values needs exact algebraic relations among 65536 coordinates; no height bound is available, so this cannot certify span membership (the actual owed gate), only numerics.
4. Sole live residue: t12 (2048 coords, 4.2×10⁶ duplication ops) could cross-check theta coordinates of *known* orbit divisors if a period matrix were on hand — a representation sanity check that closes no gap (t12 span is 6/7 regardless). Not worth a lane unless a period matrix falls out of Coleman work for free.

## Verdict
**KILLED** for t17/t18/C19 (circular + 10⁹–10¹⁰ relation count + Z^g theta-series cost); representation-only curiosity at t12. Closes = 0, no change to span gaps, saturation, or delta_class. Do not re-propose theta/Kummer/Heisenberg variants without a non-circular source of theta coordinates for the *unknown* class.

## Friction footer
- Friction: moonshot numbering in `drafts/` is non-contiguous (no 11/22/31–37 files present at HEAD), so distinctness was checked against files actually present plus theories/theories2/B1–B50 greps, not the nominal 1–37 list. Smallest fix: ledger lane (swarm116_moonshot_ledger.md pattern) updated per swarm so later lanes grep one file. Applied here by grepping titles + keywords directly.
- No Lean/GHA/git touched; only this file written.
