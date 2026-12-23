# lane132-7 assembly — can fake-Selmer discharge a BridgeInputs field? NO; curve_B is the only candidate, now pinned on all 3 slices

**Verdict first: no field discharged, fields stay 5, closes=0.**
Fake-Selmer (Bruin–Stoll local-image sieve, moonshot265/lane131_9
shape) cannot by itself discharge any of the 5 `BridgeInputs`
fields (`h2_spectral_bridge_full.lean:3107`, parsed in-script:
`hg, pronic_large_t, closed_small_t, curve_A, curve_B`).
New computation this lane: **C13 point coords are pinned to
{0, d0} by the single prime p=13** (scan p≤200, 44 usable,
calibration Λ_p(d0)=μ_p(y=0) asserted 44/44; coords [1,0] killed
at p∈{13,23,73}, [0,1] at p∈{13,19,23,131,191}; greedy cover
=[13]). With C7 pinned by dimension and C19 pinned by lane131_9,
**all three curve_B slices (t=7,13,19) now have point coords in
{0,d0}** — modulo kernel identification. That reduces curve_B
consumption to two cosets {0,D0}+2J(Q) per slice and bypasses
the C19 sixth generator / cond1-dimension / saturation for
*point* exclusion, but three owed layers (below) block
discharge. Verify: `drafts/lane132_7_assembly.py` → `.log`
EXIT:0, 2.0s. No commit/push/local Lean/GHA; caps frozen.

## Per-field answer

| field | slices | fake-Selmer status | discharge? |
|---|---|---|---|
| `hg` | — (spectral) | inapplicable, no finite curve/kernel | NO (discharged upstream elsewhere; wiring owed, not fake-Selmer) |
| `pronic_large_t` | t≥2521, pronic y | inapplicable, infinite family, no Selmer kernel | NO |
| `closed_small_t` | t=3,4,5, y>2000, 4∣y | no pinning computed at t3/4/5; same ceiling below even if pinned | NO |
| `curve_A` | t=6..19 (14), y%12=0 | curve-level pinning only t=7,13,19; t12 survivors 14/128 at p≤200 (10 missing, lane131_9); other 10 slices unscanned/unpinned | NO — 11/14 slices unpinned |
| `curve_B` | t=7,13,19, y%12=8, log y≥8.2 | **all 3 pinned to {0,d0}** (below) | NO yet — closest; 3 owed layers |

Pinning is curve-level (point coords on C_t), so t=7,13,19
pinning also serves those curve_A slices; it does not shrink
either field's t-range in Lean until consumption lands.

## curve_B pinning evidence (all modulo kernel ID)

- **C7**: kerDim=1, kernelBasis column = d0 ambient vector
  (asserted), so coords = {0,1} = {0,d0} by dimension, no sieve
  needed. Export certify: field/units/class CERTIFIED
  (bnfcertify=1), kerPsiDim=0 — no GRH for the kernel here.
- **C13** (new): kerDim=2, d0=[1,1], span full 2/2 — the two
  killed coords are known-span *divisor* coords, killed as
  *point* coords (point/divisor distinction, lane131_9 §D; no
  contradiction with span). p=13 alone kills both; μ infinity
  over-approx {0,parity} (conservative). Ambient denominators
  {1,2,269,538}: β mod p valid since no usable p≤200 divides
  them (script skips denominator primes; none occurred).
  certifyMode=0 ⇒ GRH-conditional kernel.
- **C19**: survivors exactly {0,d0}, 2/64, greedy primes
  [17,109,7,19,41] (lane131_9, cited from its log RESULT, not
  rerun); span still 5/6, missing coset 0/32 survive.
  certifyMode=0 ⇒ GRH-conditional kernel.

## Why pinning ≠ discharge (the three owed layers)

1. **Coords ≠ point (consumption).** Coords in {0,d0} means
   [P−∞] ∈ {0,D0} + 2J(Q) (δ injective mod 2J), not
   P ∈ {∞, (0,0)}. A slice point (y%12=8, log y≥8.2) is
   neither known point, but a 2J(Q)-translate is not excluded
   by coords alone. Unrestricted auxiliary primes can *never*
   kill {0,d0} — they are represented by known rational points
   (calibration controls survive every p, asserted) — so more
   p-scanning is a dead end for the final step. Owed, either:
   (a) MW/Stoll sieve on the two cosets 2J(Q), D0+2J(Q)
   against slice disks in J(F_ℓ), or (b) slice-local
   fake-Selmer images at v=2,3 (y%12=8 disks; cf.
   `bruin_stoll_fake_selmer.md` §1 slice construction, Branch B
   endgame disk at 3) showing ρ_v(0), ρ_v(d0) ∉ μ_v(slice).
   Neither computed; Coleman promotions=0. This is strictly
   smaller than the Γ+2J(Q) consumption (32 cosets at C19 →
   2), which is the real gain.
2. **Kernel identification / δ_class + GRH.** Pinning is inside
   the exported kernel. δ_class paid at t9 only; C13/C19
   kernels GRH-conditional (certifyMode=0), a point with Selmer
   component outside the exported kernel is unaddressed. C7
   kernel is certify-unconditional, but B1/B2a theory
   identification (ambient exhaustiveness, local ID) is still
   owed there too (STATUS: certify does not discharge B2a rows).
3. **Lean wiring.** Finite core exists only for the C19 missing
   coset (lane131_3, statement-only R3/R5 bridge, unchecked);
   no C13 p=13 certificate, no C7 dimension row, no consumption
   theorem, no RawSol→point-coords wiring. `BridgeInputs`
   unchanged, fields=5 checked-quotable, 5 owed.

## Priced next step (coordinator)

Cheapest discharge path for curve_B, in order: (i) slice-local
images μ_2, μ_3 for y%12=8 at t=7,13,19 vs classes 0,d0 — if
either prime excludes both classes at each t, consumption is a
finite local computation, no MW sieve/Coleman needed for
curve_B; (ii) else MW sieve on {0,D0}+2J(Q) cosets; (iii) in
parallel δ_class/GRH payment at C13/C19 (existing queue) and
Lean finite certificates (C13 p=13 is a 4-coord decide-shaped
core, smaller than lane131_3). Until (consumption + kernel-ID +
Lean) all land: quote "curve_B point coords pinned to {0,d0}
on t=7,13,19 modulo kernel ID (GRH at 13,19); field NOT
discharged, fields=5, closes=0" — never "curve_B closed".

RESULT lane132_7 fields=5 curveB_pinned_7_13_19=[True,True,True]
c13_survivors=2/4 c13_greedy=[13] field_discharged=none
closest=curve_B closes=0 delta_paid=t9only grh_C13_C19=1 fails=0
EXIT:0

## Friction footer
- Trouble: first run failed twice on export-shape assumptions —
  field regex `[a-z_]+` missed `curve_A/curve_B` (capitals), and
  C13 ambient denominators are {1,2,269,538}, not {1,2} as at
  C19/t12 (269 = the omitted-prime denominator). Both caught by
  asserts before any number was quoted; fix = denominator-prime
  skip in scan, regex `[A-Za-z_]+`.
- Rule: sieve scripts must read ambient denominators from the
  export and skip/count primes dividing them, never assert
  {1,2} from a previous slice; field/slice inventories parsed
  from the Lean source, not transcribed. Measure: next slice
  scan runs first-try with skipped-counter showing any
  denominator prime; a silent β-mod-p at p∣denominator = failure.
