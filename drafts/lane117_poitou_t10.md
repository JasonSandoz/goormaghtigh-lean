# lane117 — first concrete BDDFCertData literal (t10) + frozen-ceiling defect

Verdict: H2 open, closes=0, delta_paid=0 (Lean unchecked), poitou_owed=1,
grh=1. Head `b314a9f`. Scope `drafts/lane117_poitou*` only; no git, no
local Lean, no dispatch (target not on ref).

## Produced

1. `drafts/lane117_poitou_t10.lean` (7145 lines, sha256
   `39df3501df0d635821f2d9017242b07f26fc0106c05cdeab058a11ea4d179a26`):
   lane116 file byte-verbatim as prefix + first concrete
   `BDDFCertData` literal in-repo, `Lane117PoitouT10.certT10`:
   n=19, r1=1, d=64, B=5, logDKUpper=81705625/1000000, M=131,
   g i = min (i+1) (min (131-i) 55), h=1/2, logTerms=8, and 5934
   witnesses aggregated by p (m=1, principal, alphaNorm=p, mult =
   ideal count, mult sum 9442) from the 9442 PAIRED records of
   `drafts/banked_20261221_t10pairing_50874508993.log` (sha256
   `4b6fb508...06671a`, GHA 50874508993; alphas exact-verified
   swarm98, margin scored swarm97). fieldDisc
   -305001524786371789870011466344300544 from
   `drafts/t10_selmer_fast_v3.json` (sha256 `339fa5af...ccdaf`).
   Plus `correctedCeilingUpper` def, witness-validity/row `decide`
   examples, and `#eval` checker invocation (no margin `decide`
   asserted — see below). sorry/admit=0.
2. `drafts/lane117_poitou_t10_verify.py` + `.log` (EXIT:0, ~29s):
   sha-pins 4 sources, parses the Lean literal, checks every field
   and witness against banked data (9442 distinct (p,r), p prime,
   p∉S, g(r)≡0 mod p, validity), and replicates the frozen checker
   definitions exactly over `Fraction` (floats display-only).

## Exact findings (verifier-proved)

- certWeightLower (m=1 only) = 32.252653… exactly; R0=177485,
  poleTerm=46585/29504=1.578938…, archUpper=0.133078….
- **Frozen checker cannot pass honestly at t10:**
  poitouCeilingUpper = logDKUpper + pole + arch = 83.417641…,
  gap ceiling−weight = 51.164988…, so `checkBDDFMargin certT10`
  is exactly False. The frozen ceiling omits the analytic term
  −n(γ+log 4π)−r1 (≈−60.056) present in linkage `aPin` and every
  Python scorer ceiling. Shifting logDKUpper instead would falsify
  linkage field r1 (log|discK| ≤ logDKUpper); not done.
- Corrected ceiling (term restored, γ+log(4π) ≥ 3108/1000):
  23.365641…, exact margin **+8.887011…**; p≤20000 subset
  (1389 entries) margin +3.274905… exact. Consistent with swarm97
  all-m float margin +9.544615 (m≥2 terms and plateau-vs-step f
  account for the difference; dropped terms are ≥0).
- logDKUpper ≥ logNatUpper(|disc|,12) exactly, bracket width <1e-5;
  soundness of logNatUpper as a log bound is LogSound L3.5, owed.
- Exact certWeightLower has a 304,792-digit denominator: kernel
  `decide` (and likely `#eval`) on the Rat foldl as designed is
  not viable at 5934 witnesses. Checker needs a fixed-point /
  scaled-integer redesign (e.g. floor each term to a 2^-20 grid,
  sum in ℤ) before any in-slot margin proof, subset or not.

## Missing / owed (precise)

1. Frozen-ceiling fix decision (main/Jason): amend PoitouBDDFCert
   ceiling to subtract n·C + r1 with C a rational γ+log(4π) lower
   bound field; restate r4. Until then hC has no honest witness at
   any slice with log|D_K| ≫ weight — cert_literal=1 but
   checkBDDFMargin=0 by construction.
2. Formalise γ+log(4π) ≥ 3108/1000 and logNat soundness
   (LogSound L3.4/L3.5); fDom for the step f vs plateau fAnalytic.
3. Fixed-point checker redesign + kernel-cost test; witnessData/w5
   Lean terms from the (p,r,alpha) records (aggregation map is in
   the verifier); m≥2 terms barred by w5 as stated, not needed.
4. Linkage fields (22 non-trivial), m1 journal waiver-vs-fetch:
   unchanged. delta_paid stays 0 until all of the above land and
   are Lean-checked.

## Dispatch: NOT-RUN (target not on ref b314a9f)

After an approved commit/push of lane117 files:

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane117_poitou_t10.lean \
  -f inner_timeout_seconds=1800 -f timeout_minutes=120
```

Acceptance: slot.log EXIT:0; #eval lines show checkBDDFMargin=false,
witnesses.length=5934, mult sum=9442 (false is the expected,
verifier-proved value — a true would contradict the exact verifier).
Risk: #eval of checkBDDFMargin evaluates the full Rat foldl and may
hit the inner timeout; if so, that itself prices the fixed-point
redesign. The decide examples are small.

RESULT lane117_poitou_t10 cert_literal=1 entries=5934 mult_sum=9442 W_m1=32.252653 frozen_ceiling=83.417641 frozen_gap=-51.164988 checkBDDFMargin=0 corrected_ceiling=23.365641 corrected_margin=+8.887011 subset20000_margin=+3.274905 lean_checked=0 dispatch=NOT-RUN_target_not_on_ref_b314a9f delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction

- Lane116 framed the next step as "emit literal + prove
  checkBDDFMargin = true"; the frozen ceiling definition makes
  that impossible honestly — nobody had evaluated the checker
  definitions against a real slice's numbers. Rule: before
  freezing a checker, run its exact rational arithmetic in Python
  on one real slice and record ceiling/weight/gap in the freeze
  sheet; a definition-only freeze hid a 51-unit sign-scale defect
  through lane114–116.
- Exact-Rat foldl checker also hides a 304,792-digit denominator
  at production witness counts; kernel-cost was flagged as
  "untested" but the denominator digit count is a one-line Python
  check that prices it immediately. Rule: cert/checker sheets
  carry exact numerator/denominator digit counts alongside margins.
