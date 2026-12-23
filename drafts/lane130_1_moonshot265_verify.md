# lane130-1 — MOONSHOT265 independent verification: LIVE (verified), closes=0

**Verdict first: claim CONFIRMED.** p=7 kills 32/32 missing C19 coset
`c5+c6=1` (indices 4,5), recomputed by a different code path
(`drafts/lane130_1_moonshot265_verify.py`, 42 checks, EXIT:0, ~4s).
**closes=0, delta_paid=0, BridgeInputs fields unchanged (6),
Coleman promotions=0, span still 5/6, % impact 0** (~86%/~60%
judgement unchanged). This is real math progress of a narrow kind:
no rational point lies in the missing coset (modulo the GRH kernel
identification below); it is **not** a sixth generator and does not
close the C19 gap as currently consumed. No git/commit/push/local
Lean; only `drafts/lane130_1_moonshot265_verify.{md,py}` written.

## Independent recompute (different path from lane129)

lane129 (`drafts/lane129_moonshot265.py`, log EXIT:0): beta built
mod p, norms by determinant-of-multiplication, resultant cross-check
p≤7 only. Here: beta_j built **exactly over Q** (Fraction poly mul
mod g; max numerator 16 digits), F2 algebra by int bitmasks, norms
**resultant-primary** `Res(g_i, beta_j mod g_i)`, factorisation
re-proved (product=g mod7, own Rabin irreducibility, own
gcd(g,g')=1 mod7), mu_7 cross-checked by brute points mod 49.

Exact numbers, all matching lane129 log lines 1–2:

- C19: X²=f(y)=1+4y+…+4y³⁷, genus 18, g(z)=z³⁷+4Σ_{i<37}zⁱ=z³⁷f(1/z)
  (reciprocal checked coefficientwise). S=[2,3,433,467,22259,
  393611657377, 362510470041896853815854444840444253302767198698173],
  7∉S, ambient denominators {1,2}, g separable mod7 (unramified, e=1).
- g mod7 factor degrees [1,2,16,18]; factors (low→high):
  [4,1], [5,5,1], [3,0,3,6,2,3,2,4,4,1,2,4,1,2,3,6,1],
  [1,5,1,6,6,1,6,4,1,4,4,2,4,1,0,4,3,3,1].
- Lambda_7 columns exactly lane129's:
  [[0,0,0,0],[0,1,1,0],[0,1,1,0],[0,1,1,0],[0,0,1,1],[0,0,1,1]];
  all Res(g_i,beta_j)≠0 mod7 (beta_j unit above 7).
- mu_7 finite = {(0,0,0,0),(0,1,1,0),(1,1,0,0)}; with infinity
  over-approx +(1,0,0,0) (s=1 spurious: f~4y³⁷ forces unit square,
  so over-approx only makes kill harder). f(y) mod7, y=0..6:
  [1,2,2,6,3,0,4] — finite disks y≡0,6 (square), y≡5 Weierstrass.
  Mod-49 brute: 29 y with X²=f(y) mod49, vectors exactly mu finite.
- Missing-coset Lambda values {(0,0,1,1),(0,1,0,1)}, disjoint from
  mu_7: **32/32 killed at p=7 alone**. Known coset killed 0/32.
- **Separator is unique and one-component:** w=[0,0,0,1] (deg-18
  factor). Lambda_7(c)[deg18] = c5+c6 for all 64 c (beta_j deg18
  norms mod7 = [4,1,4,1,5,5], Legendre bits [0,0,0,0,1,1]);
  mu_7 deg18-component always 0 (infinity: s·(18 mod2)=0).
  Kill is robust to the Weierstrass f′(5) bit (flipping it still
  32/32) and to single Lambda-entry/sign flips (redundancy: comp2
  separates the c4=1 half) — see mutations.
- Calibration Lambda_p(d0Coords)=mu_p(0), d0Coords=[1,0,1,0,0,0],
  verified independently at p=5,7,11,13,17,19,23 (lane129: 44/44
  p≤200 by its path). Missing killed at those p: 8,32,8,8,20,12,0.

Trap found in *my* first path, not lane129's: sympy
`resultant(modulus=p)` is wrong when beta's leading coeff vanishes
mod p (degree drop; p=11 calibration failed). Fix: reduce mod the
monic factor first. Any reuse of resultant norms must do this.

## Provenance / ceilings (what exactly is excluded)

- Export read by lane129 `drafts/c19_selmer_export.json`:
  kerDim=6, kerDimUpper=7, isoUsed=1, kerDimNoIsoRows=6,
  certifyMode=0, GRH-CONDITIONAL (bnfcertify never run at C19).
  Superseded by solve121 (`drafts/solve121_c19iso.md`, STATUS.md
  lane123 fold): iso DISCHARGED, GHA 51168049992 RESULT+EXIT:0,
  isoUsed 1→0, kerDimUpper 6=kerDim, s=6 exact GRH=1, cap120.
  Verified here: solve121 export's kernelBasis, ambientGeneratorCoeffs
  and d0Coords are **identical** to the old export, so beta/Lambda
  are unchanged; independently, rank(localMatrix)=46 and rank
  without iso row loc2_18 is also 46, so the kernel basis was never
  affected by the iso completion. lane129 docstring "isoUsed=0
  after solve121" is correct in substance.
- Known span 5/6 = ker L: KNOWN coords (hardcoded in lane129,
  provenance crack33.py:59 D0+orbit+D14+crack20) re-checked here
  only for rank 5, all L=0, d0∈span — generator-coord provenance
  itself not re-derived in this lane.
- Excluded: a rational point P whose delta(P)=y−θ equals beta_c
  mod squares in K* for c in the missing coset. That equality
  presupposes delta(P) lies in the ambient S-unit span with coords
  c — i.e. the GRH-conditional kernel identification
  (ambient completeness / delta_class). A point whose true Selmer
  class had a component outside the exported kernel is **not**
  addressed. Hence delta_paid=0 (delta_class still owed at C19;
  paid at t9 only), GRH=1 throughout.
- Does **not** close the C19 gap as consumed: no sixth generator,
  span 5/6, cond1-at-Gamma still fails by dimension (5<6),
  saturation UNKNOWN, Coleman log-span rank still 5/6 needed 6,
  promotions=0. What it buys, if a consumption theorem is proved:
  point coords lie in ker L = known span, i.e.
  [P−∞] ∈ Γ+2J(Q) modulo GRH kernel ID + J(Q)/2J(Q)→Selmer
  injectivity, so a sieve consuming Γ+2J(Q) cosets (image
  Γ_ℓ+2J(F_ℓ), computable without the sixth generator) could in
  principle replace cond1-at-Gamma at C19. That re-pointing is a
  theory audit owed, not asserted by lane129 or here.

## Mutations (expect failure; all in verify script)

| mutation | result |
|---|---|
| prime 7→5 | kills 8/32 ✓ breaks |
| coset → known c5+c6=0 | kills 0/32 ✓ breaks (0, d0 survive) |
| functional → c4+c5=1 (idx3,4) | kills 16/32 ✓ breaks |
| flip kb[6][4], rebuild beta_4 over Q | kills 24/32 ✓ breaks |
| flip sign of 1st nonzero coeff of amb[6] | kills 24/32 ✓ breaks |
| flip lam[4][2]+lam[4][3] (col4→0) | kills 16/32 ✓ breaks |
| flip single lam entry / beta_4 sign / f coeff 4→1 at y³⁷ | still 32/32 (insensitive; f-flip changes mu, recorded) |

## Lean consumption draft (if integrator re-points C19)

Single-component statement suffices; no need for full mu_7:

```
-- g18 := deg-18 factor of g mod 7, coeffs low->high
--   [1,5,1,6,6,1,6,4,1,4,4,2,4,1,0,4,3,3,1]  (irreducible over F7)
theorem c19_fakeSelmer_p7 (c : Fin 6 -> ZMod 2) (P : C19 Q)
    (hP : delta P = beta c * (square in K)) : c 4 + c 5 = 0
-- proof rows owed:
-- R1 g mod7 = (z+4)(z^2+5z+5)(deg16)(g18), g18 irreducible (decide/Rabin)
-- R2 norm_{F7[z]/(g18)} (beta_j mod7) = [4,1,4,1,5,5]_j  (explicit beta
--    polys emitted from export; Legendre bits [0,0,0,0,1,1])
-- R3 bridge: delta(P)=beta_c mod squares  [GRH/delta_class field, owed]
-- R4 local: Legendre_7 Norm_g18(delta P) = 0 for P in C19(Q7), cases
--    v7(y)>=0 (y mod7 in {0,5,6} since f=[1,2,2,6,3,0,4]; y=5 disk:
--    norm unit, residue from resultant formula), v7(y)<0 (deg18 even
--    => component 0; v7(y) even since beta_c unit above 7)
-- R5 consumption: cond2/sieve re-pointed at Gamma+2J(Q) cosets [theory, owed]
```
R1/R2/R4 are finite F7 computations (decide-able in principle);
R3/R5 are the real debts. No existing BridgeInputs field is
discharged by this; fields stay 6.

RESULT lane130_1_moonshot265_verify verdict=LIVE_CONFIRMED
p7_killed=32/32 lam_cols_match=1 calib_d0=7primes separator=deg18_only
span=5/6->5/6 delta_paid=0 closes=0 fields=6 promotions=0 grh=1
isoUsed_solve121=0 kerDimUpper=6 EXIT:0

## Friction footer
- Slowed: resultant(modulus=p) degree-drop trap at p=11 (my path);
  STATUS.md supersession chain needed to resolve isoUsed=1 vs 0
  (old export vs solve121 export) — KB/amb identity check settles it.
- Guessed: nothing numeric; KNOWN generator coords taken on
  crack33 provenance, not re-derived.
- Rule that would help: norm-via-resultant helpers must reduce mod
  the monic factor before resultant; and sieve scripts should read
  the solve121 export (isoUsed=0) not the superseded one, to avoid
  re-litigating bookkeeping. Measure: next C19 script's RESULT
  quotes isoUsed=0 from its input file directly.
