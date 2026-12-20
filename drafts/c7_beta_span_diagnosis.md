# C7 beta span 2/6 at v=2 — diagnosis (2026-12-19)

Run evidence: `drafts/pari_20261219_c7_selmer.log` — field/certify
fine (bnfcertify=1, d0 nonzero, norm rank 5), then
`v=2 beta y0=0 span=1/6`, `y0=2 span=2/6`, FAIL beta span short.
Target 6 = dim Im δ₂ (maximal isotropic in ker N₂, dim 12;
`drafts/wall1_c7_selmer_pipeline.md` §5). Verdict: **candidate
restriction bug, not mathematics.** The search never sees the
infinity disk.

## The bug: valuation filter kills every fractional candidate

`drafts/c7_selmer_export.gp` local loop:

```gp
if(valuation(fy,p)!=0, next);
if(!issquareQp(fy,p), next);
```

`candidates(2)` = even integers ±2k (k≤200), then ±k/2, ±k/4
(k≤60). Recomputed in exact Python (f(y)=1+4Σ₁¹³yⁱ):

- Even integers: f(y0)≡1 mod 8, v₂=0, Q₂-square. All 401 pass.
  These are the only candidates that ever reach `rowfor`.
- Fractional candidates: 15 of 240 have f(y0) a Q₂-square
  (y0 = 5/4, 13/4, 21/4, …, −3/4, −11/4, …; i.e. y0=u/4,
  u≡5 mod 8), **all with v₂(f(y0)) = −24**, so the
  `valuation!=0` filter discards every one. (k/2 candidates:
  v₂(f)=−11 odd, correctly not squares.)

So the pipeline §5.2 fallback ("rational y0=a/2^k, infinity disk,
if even integers span <6") was implemented in `candidates()` but
negated by the valuation filter, which §5.2 does not call for —
it only requires f(y0) a Q₂-square. v₂(f) even ≠ 0 is fine:
beta=y0−1/z still has norm f(y0)/4 (assert in code holds for any
rational y0), and the isotropy asserts guard Im membership.

## Why even integers alone span only 2

Q₂-points with y0∈Z₂ lie in the single disk y0≡0 mod 2
(y0 odd ⇒ f≡5 mod 8, not a square). There, with z the root of
g (2 totally ramified, e=13, v_P(z)=2 since N(z)=4, f=1):

beta = y0 − 1/z = −(1/z)(1 − y0·z),  v_P(y0·z) ≥ 13+2 = 15.

All such betas are −1/z times an element of 1+𝔓¹⁵. Deep in the
unit filtration, their classes in K₂*/squares (dim 15) vary in a
small subspace; observed pairing-row span 2 (y0=0 gives D0
direction, y0=2 one more, remaining 399 even candidates add
nothing). This is expected behaviour for one residue disk, not
a pairing-formula failure: isotropy asserts passed for the two
accepted betas, d0 and norm matrix are sane, and span 2 < 6 is
exactly the §5.2 pre-registered "extend to infinity disk" case.

The missing directions live on the other Q₂ component: the
infinity disk v₂(y0)=−2, u≡5 mod 8 (and deeper v₂(y0) even
negative, e.g. y0=1/16, v₂(f)=−50, square — not in current
candidate list). Points there have beta with v_P(beta)=
v_P(y0)=−26, a genuinely different square class region.

## Fix (exporter, before rerun)

1. Drop `if(valuation(fy,p)!=0, next);` — keep `issquareQp`
   (valuation parity + unit mod 8 already inside it). For odd p
   same change is safe: Legendre test in `issquareQp` currently
   assumes v=0 unit part; generalise to strip p^v first
   (v even required), mirroring the p=2 branch. Isotropy +
   norm asserts remain the guards; a beta not in Im fails loudly.
2. Reorder candidates at p=2: interleave fractional candidates
   early (or run even-disk first, then fractions) so span
   progress prints show both disks; extend fractions to
   ±k/16, k≤60, u≡5 mod 8 pattern at /4 already present.
3. Pre-register: expect span 6 reached using ≥1 fractional
   witness; if span still <6 with both disks, next fallback is
   §5.2 divisor classes from conjugate pairs over quadratic
   extensions of Q₂ (extra theory flag), not more even integers.
4. Verifier: witness certificate must accept v₂(f(y0)) even
   nonzero (record valuation + unit mod 8), not just v=0.

No change to target 6, matrix shape, or theory bridges. Rerun is
the same serialized CAS slot; field stage is ~4s, so iteration
is cheap.

## Friction footer

- Trouble: candidate list implemented the §5.2 fallback but a
  generic valuation filter silently negated it; FAIL message
  ("extend candidate search") pointed at range size, not at the
  filter, and 401 passing candidates masked that only one disk
  was searched.
- Rule: exporter candidate filters must be stated per disk/
  component with pass counts printed per candidate family
  (even / fractional / infinity) before span assertion; a
  filter that zeroes a whole family is a bug until justified in
  the pipeline doc. FAIL messages name families searched and
  counts passed, not just span shortfall.
- Expected effect: span-short failures diagnose themselves from
  the log; no repeat of searching one disk 400 times.
