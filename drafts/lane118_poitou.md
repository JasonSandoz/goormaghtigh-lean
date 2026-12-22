# lane118-5 — Poitou ceiling defect fix + fixed-point checker redesign

**Verdict first: yes, the fix rescues the t10 margin — corrected
ceiling 23.365641 vs certWeightLower 32.252653, exact margin
+8.887011, fixed-point margin +8.884200 at scale 2^20 — and
`delta_paid` stays 0 until Lean consumption** (patched checker
Lean-checked in-slot, γ+log4π lower-bound lemma, logNat soundness,
linkage fields, m1 journal decision all still owed). H2 open,
closes=0, poitou_owed=1, grh=1. Head `40163f3`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Scope
`drafts/lane118_poitou_*` only; no git, no local Lean, no dispatch,
canonical files untouched.

## Artefacts

1. `drafts/lane118_poitou_patch.diff` (172 lines) — apply-ready
   patch against `drafts/PoitouBDDFCert.lean` +
   `drafts/PoitouLinkage.lean`; verified `git apply --check` clean
   on pristine copies in /tmp and result byte-matches the edited
   copies. Lean-UNCHECKED (no local Lean per brief).
2. `drafts/lane118_poitou_fixedpoint.py` + `.log` (EXIT:0, 68s) —
   prototype checker, sha-pins lane117 literal + PoitouBDDFCert,
   text-pins the defect and aPin, replicates frozen definitions
   exactly over `Fraction`, integer-only decision.

## The defect, pinned

`drafts/PoitouBDDFCert.lean:571-574` (copies at
`lane114_poitou.lean:590`, `lane116_poitou.lean:590`):

```lean
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1
```

It omits `−n(γ+log 4π) − r1`. That term is present in linkage
`aPin` (`PoitouLinkage.lean:246-252`, written `−1` at r1=1), in
BDF08 eq.(16)/(20) as read in `swarm110_bdf08_eq3.md`
(`−nγ −n log(4π) −r1`, primary-printed, journal spot-check still
owed), derived term-by-term from eq.(3) in
`swarm106_poitou_c0_pole.md` (c0=r1 via the sech integral,
−n log 8π + n log 2 = −n log 4π), and in every Python scorer
ceiling (e.g. `bddf_certified_scorer.py:139`,
`bddf_plateau_actual_t*.py`). So the Lean checker was the only
place in the repo with the wrong ceiling, too high by
`n·3.108 + r1` — 60.052 at t10, which is exactly lane117's
51.164988 frozen gap plus the 8.887011 corrected margin.
`checkBDDFMargin` was honestly unprovable at every slice, not
just t10; t10 is merely the first slice with a cert literal to
evaluate. Note the asymmetry: `PoitouBDDFHyp` with the frozen
ceiling was *easier* to discharge but its `hC` hypothesis was
uninhabitable; the fix makes the hypothesis the true analytic
shape and `hC` inhabitable. Shifting `logDKUpper` down instead
remains rejected (falsifies linkage field `r1`).

## Corrected ceiling (patch §1)

```lean
def gammaLog4piLower : ℚ := 3108 / 1000
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    - (cert.n : ℚ) * gammaLog4piLower
    - (cert.r1 : ℚ)
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1
```

Design choices, priced:

- **Hardcoded constant, no new cert field.** Precedent:
  `c_x_sinh_upper := 24675/10000` etc. (PoitouBDDFCert:415-418)
  already hardcode archimedean moment bounds with soundness owed
  downstream. A cert field would break the lane117 literal and
  every future constructor for zero gain — the constant is
  slice-independent. The lane117 `certT10` literal works
  unchanged; its local `correctedCeilingUpper` becomes the same
  formula as the patched `poitouCeilingUpper`.
- **Soundness direction.** γ+log(4π) = 3.1082399118… ≥ 3108/1000
  (numeric; formal lemma owed, see below). Subtracting
  `n·gammaLog4piLower` subtracts *less* than the true term, so
  the result is still an upper bound on analytic `A`. Slack
  `n·0.0002399118` ≤ 0.0089 even at C19 (n=37), negligible
  against margins ≥ 2.14. A tighter constant (e.g. 31082/10000)
  buys nothing and makes the owed lemma harder; not taken.
- **`−(cert.r1 : ℚ)`, and aPin `−1` → `−(cert.r1 : ℝ)`**
  (patch §3). BDF08/swarm106 constant is −r1 in general; aPin's
  −1 was the r1=1 specialisation. Linkage `k2` pins cert.r1=1,
  so no numeric change anywhere, but r4's discharge then matches
  aPin against the ceiling term-for-term instead of routing
  through k2. If main prefers zero aPin churn, dropping that
  hunk and discharging via k2 is equivalent at every slice.

## Fixed-point checker (patch §2)

Replaces only the margin clause of `checkBDDFMargin`; validity
clause and every downstream statement (`checkBDDFMargin_spec`,
`PoitouBDDFHyp`, `delta_class_le_of_bddf_cert`, linkage
`delta_class_le_of_linkage`, lane116 adapter) are unchanged in
statement. Only the spec proof changes.

```lean
def marginScale : ℤ := 1048576  -- 2^20
def certWeightLowerFP (cert : BDDFCertData) : ℤ :=
  cert.witnesses.foldl
    (fun acc w => acc + ⌊(marginScale : ℚ) * witnessTermLower cert w⌋) 0
def poitouCeilingUpperFP (cert : BDDFCertData) : ℤ :=
  ⌈(marginScale : ℚ) * poitouCeilingUpper cert⌉
-- checkBDDFMargin margin clause:
    && decide (poitouCeilingUpperFP cert < certWeightLowerFP cert)
```

- **Soundness, no floats, no sign assumptions:**
  `poitouCeilingUpper ≤ C_fp/S < W_fp/S ≤ certWeightLower`,
  from `Int.le_ceil` once and `Int.floor_le` termwise (foldl
  induction lemma `foldl_floor_le` in the patch). Strictness
  comes from the integer `<`. The patch carries the full spec
  proof; lemma names (`Int.floor_le`, `Int.le_ceil`,
  `mul_lt_mul_left`) are the standard Mathlib ones but the file
  is Lean-unchecked — first slot verifies.
- **Why it fixes the kernel-cost problem:** each witness term is
  floored to an integer *before* summation, so no cross-witness
  denominator forms. Prototype-measured at t10: max per-witness
  term numerator/denominator 194/197 digits (vs 304,792-digit
  exact-sum denominator, lane117); W_fp = 33,816,411,
  C_fp = 24,500,652, both < 2^26. Kernel `decide` still evaluates
  5934 rational terms (~200-digit ints) plus the validity `all`;
  cost is untested — the p≤20000 subset (1389 entries, fp margin
  +3.274245) is the priced first dispatch, full list second.
  For t12/t14/t16-scale witness counts (148991/348145/412437
  records) a single kernel `decide` is likely infeasible at any
  scale; the route there is subset certs (drop witnesses, terms
  are ≥0 in fact though the checker does not need it) or sharded
  chunk lemmas summed by linarith — cert-emission design, not a
  checker change.
- **Completeness loss, explicit:** floor loses < 1/S per witness,
  ceil gains < 1/S, so the check passes whenever exact margin
  `> (entries+1)/2^20`. t10: bound 0.005660, actual loss
  8.887011 − 8.884200 = 0.002811. Tightest slices, using record
  counts as upper bounds on aggregated entries: t12 loss ≤
  0.142089 vs margin 2.183851; t14 ≤ 0.332017 vs 2.1440; t16 ≤
  0.393331 vs 2.216737. Headroom ≥ 5× everywhere; 2^20 is enough,
  2^24 would also work and is not needed.

## Prototype results (exact, EXIT:0)

- t10 corrected: check **PASS**, margin_fp **+8.884200**,
  margin_exact +8.887011 (reproduces lane117), subset p≤20000
  PASS +3.274245.
- Mutation controls, all must-fail, **5/5 rejected**: old frozen
  ceiling (the defect), C=0 partial fix, logDKUpper +10,
  witnesses truncated p≤2000, mult collapsed to 1
  (9442→5934 ideals).
- Sensitivity datum, honestly recorded: n mutated 19→17 in the
  ceiling alone still passes (+2.668200) — the margin check does
  not pin n; linkage `k1` (cert.n = finrank) is that guard.
  Likewise an *unsound* larger C or a falsified-downward
  logDKUpper would pass the checker; those are guarded by the
  owed γ-lemma and linkage field `r1` respectively. The checker
  is arithmetic only, by design; do not quote a checker PASS as
  validating constants or discriminant bounds.

## Which slices are affected

The defect is in the shared definition, so every slice's future
cert was blocked; but **no banked margin moves**, because every
Python scorer already used the corrected ceiling. Banked margins
(corrected ceiling, S-inclusion as labelled) and the frozen-def
shift `n·(γ+log4π)+1` that the patch removes:

| slice | n | banked margin | frozen shift | corrected positive |
|---|---|---|---|---|
| t10 | 19 | +9.544615 excl-S all-m (cert m1 step +8.887011) | 60.057 | yes |
| t11 | 21 | +3.777349 excl-S | 66.273 | yes |
| t12 | 23 | +2.183851 incl-S_lb | 72.490 | yes |
| C13 | 25 | +8.647360 excl-S | 78.706 | yes |
| t14 | 27 | +2.1440 incl-S (excl-S −0.8646) | 84.922 | yes |
| t15 | 29 | +2.4883 incl-S | 91.139 | yes |
| t16 | 31 | +2.216737 incl-all-S | 97.355 | yes |
| t17 | 33 | −18.27 incl-all-S est ±1.5, B0=1e6 | 103.572 | **no** |
| t18 | 35 | −25.59 incl-all-S est ±1.5, B0=1e6 | 109.788 | **no** |
| C19 | 37 | −30.35 incl-all-S est ±1.5, B0=1e6 | 116.005 | **no** |

Sources: swarm105 (t10–C13), swarm120 (t14), lane114 (t15),
lane115/116 (t16), swarm129 (t17/t18/C19). Only t10 has a cert
literal, so only t10's margin is recomputed exactly here; the
rest are banked scorer margins whose W/ceiling shapes (plateau f,
all m, S accounting) differ from a future cert literal — a cert
margin will be somewhat smaller (t10: 9.544615 → 8.887011) and
must be re-earned per slice at emission. The fix does **not**
rescue t17/t18/C19: their ceilings were already corrected and
they are ~18–30 short at frozen B0.

## Owed after this patch (delta_paid stays 0)

1. Apply patch (main/Jason decision — it amends the frozen
   PoitouBDDFCert definition), regenerate/reconcile the lane116
   monolith copy, commit, dispatch Lean slot: patched
   PoitouBDDFCert + PoitouLinkage + lane117 t10 literal with
   `#eval checkBDDFMargin certT10` (expect `true` now; `false`
   would contradict the exact prototype) then kernel `decide`
   on the p≤20000 subset cert first, full 5934 second.
   Acceptance: slot.log RESULT+EXIT:0, axioms standard.
2. γ-lemma: `(3108/1000 : ℝ) ≤ Real.eulerMascheroniConstant +
   Real.log (4 * Real.pi)` — ingredient of r4, listed in the
   patched r4 comment. Route: Mathlib Euler–Mascheroni bounds
   (existence/strength at pin unverified here) + π > 3.14 +
   log bounds via LogSound machinery; if Mathlib's γ bound is
   too weak, 3108/1000 has 0.00024 slack to spend.
3. Unchanged: LogSound L3.4/L3.5 soundness, fDom, witnessData/w5,
   22 linkage fields, m1 journal waiver-vs-fetch, per-slice cert
   emission t11–t16. delta_paid=0 until Lean consumption lands.

RESULT lane118_poitou verdict=fix_rescues_t10_margin corrected_ceiling=23.365641 W=32.252653 margin_exact=+8.887011 margin_fp_2pow20=+8.884200 loss_bound=0.005660 subset20000_fp=+3.274245 mutations_rejected=5/5 old_ceiling_check=0 patch=drafts/lane118_poitou_patch.diff patch_applies_clean=1 lean_checked=0 slices_corrected_positive=t10,t11,t12,C13,t14,t15,t16 slices_still_negative=t17,t18,C19 banked_margins_moved=0 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: the same ceiling definition lives in three files
  (PoitouBDDFCert, lane114, lane116 monoliths) and only the
  canonical one is imported by PoitouLinkage; a patch to one
  copy silently leaves the checked adapter (lane116, EXIT:0
  lane117) proving theorems about the defective def. Rule: any
  PoitouBDDFCert edit lands with a grep for duplicate defs and a
  regeneration note for monolith copies in the same sheet.
- Trouble: prototype exact-sum cross-check (304,792-digit
  denominator) dominates the 68s runtime; the fp checker itself
  is the cheap part. Rule: prototype scripts that replicate a
  checker should time the checker and the cross-check separately,
  or the headline runtime misprices the Lean kernel cost it is
  meant to estimate. (Per-witness digit counts, recorded here,
  are the actual kernel-cost proxy.)
- Measure: main applies patch + dispatches subset decide slot;
  EXIT:0 with checkBDDFMargin=true on certT10 subset closes the
  ceiling-defect item; delta_paid remains 0 until linkage/m1.
