# δ_unit Legendre calibration — results (Step 1)

Date: 2026-12-19 ~23:52 PST (swarm9 3/10). Scope honoured: no Lean,
no git, no heavy CAS, nothing committed/pushed; only this file
written. One light pure-Python run, cap 120s:

```
timeout 120 python3 drafts/delta_unit_legendre.py
```

stdout only (no log file created, per single-file scope); wall
~10.3s, python 3.12.3, `Pmax=500`, fields `t4,t5,C7`. Final lines
verbatim:

```
RESULT delta_unit_legendre calibration PASS positive=t4:4/4,t5:5/5,C7:7/7 controls=exact Pmax=500 delta_unit=0 on certified fields (unit half only; delta_class untouched)
EXIT:0
```

Plan/companion: `drafts/delta_unit_bound_plan.md` §3–§4 Step 1.
This is calibration on already-certified δ = 0 fields, **not** a
production result at C13/C19/t9+ and not a GRH-label change
anywhere.

## 1. Provenance (asserted in-script before any row)

All three fields passed: `a_0 = -1`, exact norms `±1`,
`fu = t-1`, computed/certified `clgpOrder = 1`,
`disc(g) = fieldDisc * index^2` (`disc_g_ok=1`).

| field | t | deg | index | source of `a_0..a_{t-1}` | norms | S_fin | odd exclusions ≤500 |
|---|---:|---:|---:|---|---|---|---|
| t4 | 4 | 7 | 8 | `drafts/t4_selmer_fast_v2.json` | [-1,-1,1,1] | [2,3,23,282809] | [3,23] |
| t5 | 5 | 9 | 16 | JSON line in `drafts/pari_20261219_t5_selmer_fast1.log` | [-1,1,1,-1,1] | [2,3,16739804569] | [3] |
| C7 | 7 | 13 | 64 | `drafts/c7_selmer_export.json` + disc/index from `drafts/pari_20261219_c7_selmer.log` | [-1,-1,-1,-1,-1,-1,1] | [2,3,17,30337082355658157] | [3,17] |

fieldDisc: t4 `-416294848`, t5 `4285389969664`,
C7 `2112431718589188788224`.

## 2. Ranks and controls — all exact

`dunit_hi = t - rank` is the bound the φ-matrix would give
(§3). Controls formed exactly over ℚ (polynomial powers mod g),
same prime budget `Pmax=500` as positive. Deficient controls
(square/drop) necessarily scan to `scanned_to=499`; full-rank
controls stop early. `pmax_used` = largest prime in a kept row.

| field | positive | square-one | drop-one | square-two | cube-one | cube-all |
|---|---|---|---|---|---|---|
| t4 (t=4) | **4** (exp 4, p≤11) | 3 (exp 3, dunit_hi 1) | 3 (exp 3, hi 1) | 2 (exp 2, hi 2) | 4 (exp 4, hi 0) | 4 (exp 4, hi 0) |
| t5 (t=5) | **5** (exp 5, p≤29) | 4 (exp 4, hi 1) | 4 (exp 4, hi 1) | 3 (exp 3, hi 2) | 5 (exp 5, hi 0) | 5 (exp 5, hi 0) |
| C7 (t=7) | **7** (exp 7, p≤13) | 6 (exp 6, hi 1) | 6 (exp 6, hi 1) | 5 (exp 5, hi 2) | 7 (exp 7, hi 0) | 7 (exp 7, hi 0) |

Every stage line `status=ok`; kept rows re-verified in-script
(`h | g mod p`, `h` irreducible by `x^(p^i)` gcd tests, symbols
recomputed, F₂ rank = rows kept). Reading:

- Positive full rank at very small primes (p ≤ 11/29/13, far
  under the pre-registered 500) on all three certified fields.
- Negative controls detected with exactly the forced kernel
  dimension (hi = 1, 1, 2): φ is not vacuously full-rank.
- Odd-index controls (cube-one, cube-all) unchanged at full
  rank: φ measures the **2-part** defect δ_unit, not unit index.
  A test flagging cubes would have been an index test.

Positive certificate rows (the evidence; a verifier recomputes
symbols from `g` and the coefficients alone — prime search is
untrusted, kept rows are the certificate). `h` ascending coeffs
mod p, `bits` = symbol vector over `a_0..a_{t-1}` (1 ⇔ symbol −1):

```
t4: p=5  h=[4,3,1]               bits=0101
    p=7  h=[4,1]                 bits=1010
    p=7  h=[1,6,3,2,4,0,1]       bits=0110
    p=11 h=[2,1]                 bits=1110
t5: p=7  h=[4,3,0,6,5,1]         bits=10010
    p=13 h=[5,1,1]               bits=00010
    p=17 h=[4,1]                 bits=00011
    p=19 h=[7,1]                 bits=11000
    p=29 h=[25,1]                bits=00100
C7: p=7  h=[4,1]                 bits=1101010
    p=7  h=[6,1,1]               bits=0001110
    p=7  h=[1,1,3,3,1]           bits=0110001
    p=7  h=[6,1,5,3,1,3,1]       bits=0101011
    p=13 h=[4,1]                 bits=0011111
    p=13 h=[12,1,5,1]            bits=0010011
    p=13 h=[12,2,1,1]            bits=0010111
```

## 3. δ_unit bound implication — what this does and does not pay

Method (plan §1): for `K = ℚ[z]/(g)`, `g = z^(2t-1) + 4(z^(2t-2)
+ … + 1)`, signature `(1, t-1)`, computed units `a_0=-1,
a_1..a_{t-1}`, φ = Legendre symbols at odd prime ideals where
every `a_i` is a local unit. A combination square in `U_true`
has symbol +1 everywhere, so
`ker(computed → U_true/U_true²) ⊆ ker φ`; domain and target
both have dimension `t` (Dirichlet + torsion `{±1}`), hence

```
δ_unit ≤ t − rank(φ),   rank(φ) = t  ⇒  δ_unit = 0.
```

Implications, stated at the strength actually earned:

1. **Step 1 acceptance met exactly** (plan §4: t4 rank 4, t5
   rank 5, C7 rank 7, controls `t-1/t-1/t-2/t/t`). The φ
   implementation — Dedekind rows at `p ∤ index`, `p ∉ S_fin`,
   `p ∤` coefficient denominators; symbol by powmod in
   `F_p[z]/(h)`; greedy rank-increasing rows; in-script
   re-verification — is validated on three known-δ=0 fields.
2. On t4/t5/C7 themselves this re-derives `δ_unit = 0`
   (hi = 0) by an elementary route independent of
   `bnfcertify`. No new label: they were already certified
   δ = 0 (both halves).
3. **Unit half only.** δ_class is untouched everywhere. No
   field's GRH label moves on this result: at C13 δ_class is
   still unbounded on record (slack 8), at C19 likewise
   (honest slack 9), and the σ/Stoll route still needs
   δ = 0 total or cond1/cond2 immunity, not δ ≤ slack.
   Quote shape remains e.g. "C13 cond2=q_computed, GRH open,
   slack 8, δ_class unbounded, δ_unit not yet run".
4. Calibration is **not complete** per plan: t6/t8 (Step 2)
   still owed — their unit coefficients are not exported, and
   certify-on-record (flag-1 bnf) vs exporter (flag-0)
   generator identity needs the t4 toy decision first. A C13
   φ run before Step 2 is legitimate as a computation (its
   kept rows are self-verifying evidence), but plan-grade
   "calibration complete, production trusted" wording waits
   for all five fields.
5. Partial rank still pays at production fields:
   `δ_unit ≤ t − rank`; rank < t is an upper bound only,
   never evidence δ_unit > 0 (kernel combinations are
   candidate squares, plan §5 stall protocol).

## 4. Next C13 computation — exact specification

Not run here (single-file scope; script's field set is
hard-coded `t4/t5/C7`). Next agent/main slot, in order:

**(a) Loader addition to `drafts/delta_unit_legendre.py`**
(separate scope from this file): add field `C13`, `t=13`,
`deg=25`, `index=1101824 = 2^12·269`, coefficients
`ambientGeneratorCoeffs[0..12]` from
`drafts/c13_selmer_export.json` (45 ambient generators total;
each of `a_0..a_12` a length-25 ascending `[num, den]` list;
`normalisation` states `a_0=-1, a_1..a_12=bnf.fu`). That JSON
has `fieldDisc=5131276625031220962583755683685140497929601024`,
`index=1101824`, `descentPrimes=[2,3,538073,1167482317,
3456875449,140841385373621]`, `kerDim=kerDimUpper=2`,
`threshold=10` (slack 8), but **no** `fuCount`/`clgpOrder`
keys — do not reuse the calibration `provenance_asserts`
unchanged. C13 provenance asserts instead: `a_0 = -1` vector;
exact norms of `a_0..a_12` all `±1`; `disc(g) = fieldDisc ·
index²` exact; 13 generators of length 25. Record computed
clgp trivial / `#fu=12` as GRH-conditional provenance only
(export `provenance.certifyMode=0`, full+quotient certify
`EXIT:124 @3600s`) — the φ bound itself needs neither.

**(b) Positive run only first** (controls at deg 25 scanning
the full budget are the expensive part and are not needed to
read the bound; run them afterwards only if a control check
at C13 is wanted, same `Pmax`, separately capped):
primes ascending, exclude `p=2`, `p | index` (i.e. `p=269`),
`p ∈ S_fin` (within budget: `p=3`), `p |` any coefficient
denominator of `a_0..a_12` (denominators present:
`{1,2,269,538}`, so again `p=269`); greedy rank-increasing
rows; stop at rank 13 or `p > Pmax`. Pre-registered per plan
§4 Step 4: `Pmax=2000`, cap 300s wall, log
`drafts/delta_unit_legendre_c13_20261219.log` with
START/stage/`row` certificate lines/RESULT/EXIT (missing
RESULT = failure even on EXIT:0), certificate rows also as
JSON beside the log. Command shape once the loader lands:

```
timeout 300 python3 drafts/delta_unit_legendre.py \
    --fields C13 --pmax 2000 \
    > drafts/delta_unit_legendre_c13_20261219.log 2>&1
```

(with a positive-only flag added in the same loader patch, or
controls explicitly accepted in the cap — decide in that
patch, not silently at run time.)

**(c) Report exactly** (plan §4):
`RESULT delta_unit C13 rank=<r> t=13 dunit_hi=<13-r> rows=<n>
pmax_used=<p> GRH_class=open slack=8`.
Expected `r=13 ⇒ δ_unit = 0`, leaving δ_class ≤ 8 as C13's
sole GRH debt on the rank-bound route. Arithmetic if rank
stalls: rank-bound closure needs `δ_unit^hi ≤ 8 − δ_class^hi`,
i.e. `r ≥ 5 + δ_class^hi`; in particular if δ_class ≤ 8 is
all that lands, only `r=13` closes. Stall (`r<13` at
`Pmax=2000`) ⇒ bound `δ_unit ≤ 13−r` only; then plan §5:
one pre-registered `Pmax` extension, then direct square
tests `X² − a` on kernel combinations in the main CAS slot —
never a certify rerun, never a silent cap extension.

**(d) Identification debt, parallel not blocking:** unit-only
δ_unit equals the ambient S-unit defect only given
S-generator valuation exactness (plan §4 Step 3: nf-only,
cap 300s, `drafts/pari_20261219_c13_sgen_valuations.log`,
`idealval` matrix of `a_13..a_44` a permutation matrix,
`a_0..a_12` valuation 0 at all 32 S primes). If that stalls,
fallback is φ on all 45 ambient columns,
`δ_S-unit ≤ 45 − rank`. Until (d) or the fallback lands,
quote C13 as "δ_unit (units) ≤ 13−r; S-unit identification
owed", with δ_class status, slack 8, and route in the same
sentence. Theory debts for the bridge remain plan §1
(i)–(iv): Dirichlet dimension, Dedekind at `p ∤ index`,
S-valuation exactness, ambient injection B1/B2a.

## Friction footer

- Trouble: calibration coefficients exist in three shapes
  (clean JSON t4, log-embedded JSON t5, `json`-prefixed JSON
  C7, C7 disc/index only in its Selmer log), and C13's export
  drops `fuCount`/`clgpOrder` entirely — a loader assuming one
  schema either crashes or silently calibrates/produces on
  different generators than the exporter used; separately,
  "δ_unit = 0" is quotable-sounding while δ_class remains
  unbounded at exactly C13/C19 where payoff is wanted, and a
  stdout-only run leaves no log unless its certificate rows
  are transcribed.
- Rule: per-field loader named with its source, provenance
  asserts (`a_0=-1`, norms `±1`, `disc(g)=fieldDisc·index²`,
  fu/clgp where the source actually carries them) before any
  row; evidence is the `(p, h, bits)` certificate rows,
  re-verified in-script and reproduced in the results file
  when no log is persisted; controls exact over ℚ at the
  same `Pmax`, any miss = FAIL + stop; every δ_unit claim
  travels with δ_class status, honest slack, and route.
- Expected effect: φ is now validated (or would have been
  killed cheaply in pure Python) before any C13 production
  run; the C13 run is a small loader patch + one capped
  positive run whose rows any verifier can recompute from
  `g` and `a_0..a_12` alone, isolating δ_class ≤ 8 as the
  remaining C13 GRH debt if rank 13 lands.
