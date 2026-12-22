# lane126-3 — Coleman fusion: C13 gate harvest + L2 audit at C13

Verdict: **H2 OPEN, closes=0, promotions=0, true_ann=0.** C13
Route-A fused packaging is now Lean-checked (slot below); the next
promotion-gate step, the L2 basis-factor audit at C13 (owed at
every curve except t8, template §3), **passes finite/code audit**.
No label discharged, no promotion: L2 identification (Sage-basis
pin), L1/L3/S1a(GRH+[269])/S1b/S1c/shape all whole; logD5 Route B
still blocked (Sage same-disc, lane124_3). Scope: only
`drafts/lane126_3_coleman.*` written; no commit, no local Lean.

## 1. Harvest: C13 gate slot 51187575726

Run completed/success, head `a59798d43f4f…`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Artifact
`heavy-slot-log` (id 17602940148) exact member `slot.log` saved as
`drafts/lane126_3_coleman_slot51187575726.log` (2116 B, sha256
`31cc643c…3450b`): `kind: lean`,
`target: drafts/lane124_coleman_gate.lean` (sha256 `70b1f6ca…b29e`
pinned), head matches, elapsed 1s, **`EXIT:0`, no RESULT line**
(lean kind emits none — never quote one). Axioms 4/4 standard,
sorryAx=0: `ortho_gate_mod_3pow10_reps` none, `cond2_c13_finite`
none, `c13FusedCert_of_labels` [propext],
`no_slice_point13_of_labels` [propext, Classical.choice,
Quot.sound]. So lane124's `lean_checked=0 / slot owed` is stale:
C13 packaging (10 labelled inputs, shadow mod 3^8 only) is
checked; cert instances at discharged strength still 0.

## 2. Next gate step executed: L2 audit at C13 (34/34, mut 6/6)

`drafts/lane126_3_coleman.py` EXIT:0, deterministic rerun
byte-identical log; pins: export `8dd9c0dd…`, generator
`sage_logD0_t13.py` `7535bb0c…`, gate lean, slot log. Order per
template: shadows precomputed first, code lookup second, fourth
residue would STOP (none seen).

Precomputed (factor f_i = 2·4^(i−12), f_0=1/8388608, f_23=8388608,
ratio 4^23, all 3-units; gate e_0+19476·e_23, pivot L_23=2304,
true unit 256):

- plain shadow c=19476 (≡6354 mod 3^8, certified precision;
  scaling −2, never quote mod 3^10), plain dot 760·3^10 exactly;
- double-fold shadow 29385 (≡3141 mod 3^8), plain dot 37422 ≠ 0;
- inverse-fold shadow 27630 (≡1386 mod 3^8), plain dot 9234 ≠ 0.
- Shadows pairwise distinct already mod 3^8, so discrimination
  holds at certified precision, not just on reps.
- All 23 kernel rows: plain dots 23/23 = 0 mod 3^10;
  double-fold dots 0/23 vanish, inverse-fold dots 0/23 vanish.
- Derivation arithmetic: y=4X, W=4^13·V ⇒ ω_i = y^i dy/W =
  4^(i−12) X^i dX/V = 2·4^(i−12)·(X^i dX/(2V)). The Sage-basis
  pin `X^i dX/(2V)` remains labelled; a common factor-2 error
  cancels in the shadow ratio (checked), a per-index discrepancy
  would move it (mutation killed).

Code lookup (generator read as text, not run): `omega_factor`
defined once with formula `Fraction(2)*Fraction(4)**(i+1-t)`;
4 mentions total (def, self-test 3-unit assert, numerator,
denominator); the single application to log data folds the factor
exactly once into the row (`… * raw[i] / 2`, halving for D0);
kernel is plain `right_kernel` of the folded row; `ortho_mod_ok`
is the plain dot; export basis string matches. No `basis_factor`
field exists in the C13 export (legacy schema) — audit is against
generator+export jointly, unlike t8's in-export field.

Verdict: **L2 finite/code audit PASS at C13** — plain-dot
convention is the one the export satisfies and the factor is
folded once. This removes "L2 audit owed at C13" from the gate
list; it does not discharge L2 as a label (Sage-basis pin +
exact-lift remain theory), so promotions stay 0.

## 3. Lean shard (UNCHECKED, coordinator dispatch)

`drafts/lane126_3_coleman.lean` (78 lines, sha256 `209ab612…78c0`,
no imports, 8 theorems, `#print axioms` ×8): plain/double/inverse
shadow dots, mod-3^8 distinctness, 23 kernel plain dots = 0,
double-fold kernel dots all nonzero, shadow+1 mutation, pivot
unit. Risks: `decide +kernel` over 23×24 zip/foldl dot (same
shape family as banked shards, larger). Not dispatched: no-commit
lane, target not on ref. Coordinator: commit
`drafts/lane126_3_coleman.{py,md,log,lean}` +
`lane126_3_coleman_slot51187575726.log`, dedupe recent heavy-slot
runs for this target at pushed head, then

```
TMPDIR=~/workspace/gh_tmp gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane126_3_coleman.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60
```

Acceptance: slot.log target+head+`EXIT:0` (no RESULT), 8 axiom
lines standard-only, sorryAx=0. Even on PASS promotions=0.

Next after that: L2 audits at remaining curves (C7/C19/t6/…)
by same template, label discharge/LTS theory fields, logD5
Frobenius-orbit Coleman (research slot, lane124_3 spec unchanged).

## Real vs prep

Real: C13 gate slot harvested/bound (stale lean_checked=0
corrected); L2 audit at C13 executed and passed with mod-3^8
discrimination. Prep: Lean shard + dispatch card. No close.

```
RESULT lane126_3_coleman slot=51187575726_EXIT0_axioms4_standard_sorryAx0_noRESULT gate=c13_routeA L2_audit_c13=PASS_finite_code shadows=19476_29385_27630 mod3pow8=6354_3141_1386 kernel_plain=23of23 kernel_double=0of23 kernel_inverse=0of23 factor_folded_once=1 sage_basis_pin=LABELLED checks=34/34 mutations=6/6 lean_shard=UNCHECKED_sha209ab612 logD5=blocked_sage_disc promotions=0 true_ann=0 closes=0
EXIT:0
```

## Friction footer
- Trouble: artifact zip has 728 members incl. many `*_slot.log`;
  first extraction by suffix grabbed an 11MB banked pairing log.
  Rule: extract exact member `slot.log` only, verify size/target
  before quoting; never download-extract whole artifact (/tmp
  512M filled). Measure: corrected, exact log 2116 B pinned.
- Trouble: common-factor-2 identity first asserted against plain
  shadow; correct invariant is ratio f0/f23 (double shadow)
  unchanged. Rule: state which quantity is invariant before
  asserting cancellation. Caught by own EXIT:1, fixed, rerun 0.
- Guessed: Lean shard compiles. Not verified: Sage-basis pin,
  exact lift, label mathematics, logD5, GRH/[269].
