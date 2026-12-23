# lane132-9 — Adversarial audit of fake-Selmer claim: NO FLAW downstream of GRH kernel ID

**Verdict first: no counterexample/flaw found in the sieve itself.**
Claim audited: moonshot265 (p=7 kills 32/32 C19 missing coset
`c4^c5=1`, lane129/lane130_1) + lane131_9 (combined p≤200 survivors
exactly `{0,d0}`, greedy cover `[17,109,7,19,41]`). Independent audit
`drafts/lane132_9_audit.py` (log EXIT:0, ~8s) reproduces both, with
mu_p completeness now brute-verified including Weierstrass disks
(previously formula-only — see finding F1). **closes=0, delta_paid=0,
span 5/6, GRH=1, certifyMode=0.** The one load-bearing presupposition
remains exactly the labelled ceiling: delta(P) has coords in the
exported kernel (ambient S-unit completeness / delta_class at C19).
Everything downstream of that identification survived attack.
No commit/push/Lean/GHA; only `drafts/lane132_9_audit.{py,md,log}`.

## Attacks run, all failed to break the claim

1. **Export integrity.** `localMatrix(52×52)·KB=0`, rank KB=6,
   rank localMatrix=46=52−6 (KB spans full kernel of the exported
   local conditions), `basisLeftInv·KB=I`, `KB·d0Coords=d0` ambient.
2. **Exact beta norms (new check).** beta_j built exactly over Q;
   `Norm(beta_j)` by Bareiss determinant of multiplication: every
   norm is positive and **exactly S-smooth** (non-S remainder 1, not
   merely up to squares) — necessary condition for beta_j∈K(S,2)
   holds with no slack. `Norm(beta_d0)=1` exactly, matching
   delta(y=0)=−z. (Norm S-smoothness is necessary, not sufficient,
   for S-unit; stated as such.)
3. **Lambda by third path.** Determinant-of-multiplication norms in
   `F_p[z]/(fac)` (no resultant), beta reduced from exact-Q beta:
   Lambda_7 columns reproduce lane130_1 exactly, 32/32 kill;
   greedy primes separable, beta_j unit above p, d0 calibration
   holds at 17/109/7/19/41 (41,109 previously single-path only).
4. **mu completeness by brute p-adic points.** Finite disks (f(a)
   square ⇒ Hensel lift, all component norms units), Weierstrass
   disks (y=a+pt mod p³, f(y) square mod p³, linear-component norm
   via Hensel-lifted root z0 of g mod p⁵, valuation parity checked:
   odd-valuation count 0 at all five primes), infinity disk
   (v_p(y) odd impossible; v=−2k forces Legendre(u)=1 since
   f~4y³⁷, so exact infinity vec is 0 and the parity over-approx is
   spurious-but-safe; survivors identical with exact mu).
   `mu_brute = mu_claimed` exactly at all greedy primes
   (|mu|=9,35,3,5,2 for p=17,109,7,19,41). Greedy-5 alone:
   survivors `{0,d0}` (masks [0,5]).
5. **Known-point falsifier search.** Integer-y points |y|≤50: only
   y=0. No known point outside {0,d0} to falsify.

## Mutation tests (what calibration does/doesn't pin)

- d0Coords=[1,0,1,0,0,0]: d0 calibration never touches beta_4/beta_5,
  the separator columns. Despite that, **no single Lambda_7 bit flip
  silently breaks the kill** (16 flips preserve calib+kill, rest
  break calib): separator is duplicated, deg16 and deg18 components
  both equal c4+c5 on all 64 coords.
- 2-bit flips preserving calib but breaking kill exist (42; e.g.
  col1 bits 0,3 → kill 24/32) and column replacements
  col4:=col_j (j≠4,5) give kill 16/32 with calib intact. So calib
  alone does not pin Lambda; the pin is the exact-beta/det-norm
  recomputation + kernel/norm checks in (1)–(3), which agree across
  three code paths (lane129 mod-p, lane130_1 exact-Q resultant,
  here exact-Q determinant).
- KB single-entry flips in cols 4,5: 20/52 each break kill to <32
  (calib intact), **but 0/104 remain in kernel of localMatrix** —
  kernel check catches all single-entry KB corruption. Residual
  risk is exporter-level (localMatrix/ambient themselves wrong),
  which collapses to the same GRH kernel-identification ceiling:
  sieve needs only that true delta classes lie in span(beta_j);
  extra/wrong local rows matter only through that span.
- mu enlargement by one missing-coset Lambda value rescues exactly
  half the coset (kill 16/32): mu completeness is load-bearing and
  is the part brute force in (4) now covers.
- Sign convention (delta→−delta, flip odd-degree mu comps): kill
  preserved but calib breaks — caught. Reciprocal-basis beta
  (coeffs read in theta=1/z): beta non-unit at p=7, calib breaks —
  caught. Weierstrass f′-bit flip / vec drop at any greedy prime:
  survivors stay {0,d0} (drop at p=7,41 removes d0's vec, kill
  unaffected) — f′ formula not load-bearing for the conclusion.
- Factor irreducibility is **not** load-bearing: if a factor split
  further, computed Lambda/mu are projections of the true ones, and
  disjoint projections still exclude. (Sympy factorisation trusted
  only for the partition, not irreducibility.)

## Finding F1 (method flaw in prior brute checks, claim unaffected)

`Norm_i(z(yz−1)) = fac0·rev_i(y)` is the component norm **only mod p**.
In a Weierstrass disk the linear component vanishes mod p and the
mod-p polynomial gives wrong valuation/unit part (p=7, y=5:
r=84, v7=1 odd; true v7(y−a′)=2 even). lane131_9's mod-p² brute
excluded Weierstrass disks and took that vec from the f′ formula;
lane130_1's mod-49 brute likewise. The f′ vec is correct (verified
here via Hensel-lifted z0 norms from actual p-adic lifts, and
flip-robust per mutations), but prior "brute-verified mu" wording
overstated coverage by exactly the Weierstrass vecs. Any future
brute mu check must Hensel-lift the linear factor root, not evaluate
fac0·rev_i(y) mod p^k.

## Residual ceilings (unchanged, not flaws in the sieve)

- GRH kernel identification / delta_class at C19 (certifyMode=0):
  a point whose delta class lies outside span(beta_j) is unaddressed.
  This is the sole presupposition; STATUS/README already label it
  ("LIVE narrow, GRH-presupposed"). Lane131 fold headline
  "survivors exactly {0,d0} p<=200 LIVE" omits the qualifier in that
  clause — wording only, qualifier present in lane131_9 body.
- Known-span = ker L provenance (crack33 coords) not re-derived;
  survivors={0,d0} does not depend on it, only the "missing coset"
  label does.
- t12 analogue (14/128 survivors) not audited here.

RESULT lane132_9_audit verdict=NO_FLAW_downstream_of_GRH_kernel_ID
greedy5_survivors={0,d0} p7_kill=32/32 mu_brute_eq_claimed=5/5
norm_beta_S_smooth_exact=6/6 norm_beta_d0=1 kb_flips_in_kernel=0/104
single_bit_silent_breaks=0 weierstrass_brute=F1_fixed closes=0
delta_paid=0 span=5/6 grh=1 EXIT:0

## Friction footer
- Slowed: my first brute mu reproduced the F1 trap (odd-valuation
  artefacts in Weierstrass disks) before the Hensel-lift fix; also
  initially asserted a calibration blind spot that single-bit
  mutation enumeration refuted (separator duplication).
- Guessed: nothing numeric; localMatrix/ambient exporter correctness
  and crack33 known-span provenance taken as labelled ceilings, not
  re-derived.
- Rule that would help: brute local-image checks must state which
  disks they cover and Hensel-lift factor roots for any component
  vanishing mod p; "brute-verified mu" without disk coverage is not
  a completeness claim. Measure: next sieve sheet's mu check lists
  finite/Weierstrass/infinity coverage separately.
