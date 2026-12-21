# C19 Lmax discrepancy — diag 93 vs prod 91: Newton-sqrt tracked-precision rounding, no claim impact

Date: 2026-12-20 (PST). Scope: this file only (H2 swarm17 7/10).
No Lean, no git, no heavy CAS, nothing committed/pushed/submitted.
Sources: `drafts/halving_c19_diag_v6_n500_20261220.log`,
`drafts/halving_c19_prod_v6_n200_20261220.log`,
`drafts/stoll_q_c19_diag_v6_n500_export.json`,
`drafts/stoll_q_c19_export.json`, `drafts/stoll_q_c19_verify.log`,
`drafts/stoll_halving.py` (v6, sha256 `82e9b5ec…e7bd` in both logs),
`drafts/c19_halving_reprice.md` §3.2. One light isolated replay of
`_alpha_z` + `_sqrt_in_K2` + `_convert_z_to_Y` from the exported
root-D0 `a` coefficients (~10–13 s per N, no GP/pairing) to localise
the delta; no tree was rerun.

## 0. Verdict

**The 93-vs-91 gap is tracked-precision rounding in the K₂ square
root inside `halve()`, not a bits discrepancy, not `guard`
rounding, and not a defect in either run. It does not weaken the
C19 production cond2 finite-layer claim at its verbatim strength**
("cond2=1 modulo GRH ambient + ALGEBRAIC-B2a iso row at v=2 (true
span 17/18, kerDimUpper=7) + B2a/S1a pairing identification", prod
quoted, never diag). What it does kill is the pricing-sheet
invariant "loss is N-independent, a changed Lmax = stop"
(`c19_halving_reprice.md` §3.2 P1 gate; also
`stoll_halving.py` header line 48): that invariant is false as
stated — t6/t8 equality was a landing-bucket coincidence — and
future sheets should gate on per-run `min_abs_prec ≥ T` plus
vector stability, not on Lmax equality. Quote prod `LMAX 91`,
diag `LMAX 93` (pricing only); never quote 93 for prod.

## 1. What is identical, what differs

Both runs: same driver/helper/Selmer hashes, reps [4,12,20,28],
`guard=10`, floor `T=84`, depth 1, `|Y|=4`, `cond2=1`,
`stable=1`, `constancy=mod8`, `calib=1`, `GRH=1`, `isoUsed=1`,
`EXIT:0`, 94 NODEs. Export diff (all 16 tree nodes):

- **Pairing vectors identical at every node**, `Y` identical,
  σ identical, calibration identical, acceptance all-true in both,
  `divisible`/`terminal` flags identical.
- **Coefficient valuations identical everywhere.** Depth-1
  coefficient units agree modulo the prod precision. (Only
  exception in the whole export: two root `b` coefficients differ
  in their top claimed bit only — agreement to prec−1 — a
  Hensel-lift boundary artefact at the root, upstream of and
  unrelated to the Lmax gap; root pairing vectors still agree.)
- **The only systematic difference is tracked `abs_prec`:**
  292 depth-1 coefficients carry exactly 2 more bits of loss in
  diag than prod; 36 coefficients (root nodes + exact leading
  coefficients at `cap=N+32`) carry identical loss. No coefficient
  differs by any other amount. A uniform +2 shift with identical
  valuations is the signature of a single scalar precision cap
  early in `halve()` propagating downstream, not of divergent
  arithmetic.

Node losses (`loss_from_N`, diag N=500 / prod N=200; the N+10
stability pass in each log reproduces the same losses, 510→93,
210→91):

| stage | diag | prod | Δ |
|---|---|---|---|
| root coset 0 / D0 pairing | 0 / 1 | 0 / 1 | 0 |
| halve: half (deg_a=18) | 22 | 20 | 2 |
| double(half) | 71 | 69 | 2 |
| depth-1 coset 0 (= half) | 22 | 20 | 2 |
| depth-1 coset D0 (= half+D0) | **93** | **91** | 2 |

Downstream increments are identical in both runs: half→double
+49, half→half+D0 +71, (5.1)-solve/CRT/create on top of `s` +8
(see §2). The entire discrepancy is present already in the half
and merely carried through. `min_abs_prec` at the worst node:
diag 407 (=500−93), prod 109 (=200−91); both far above `T=84`.

## 2. Mechanism: `_sqrt_in_K2` Newton termination

Isolated replay from the exported root-D0 `a` (deg 2) at each N:

| N | alpha_abs | s_z min_abs_prec (loss) | s_Y min_abs_prec (loss) |
|---|---|---|---|
| 200 | 201 | 186 (14) | 188 (**12**) |
| 210 | 211 | 196 (14) | 198 (12) |
| 500 | 501 | 484 (16) | 486 (**14**) |
| 510 | 511 | 494 (16) | 496 (14) |

`alpha` valuations and `alpha_abs = N+1` are identical in shape at
both N; `s` valuations identical; only `s`'s tracked `abs_prec`
differs, by exactly the observed 2 bits, before the (5.1) system
is even set up. Half loss = s_Y loss + 8 in both runs (12+8=20,
14+8=22), closing the accounting.

Why: `_sqrt_in_K2` (`stoll_halving.py` ~line 1395) Newton-iterates
`s -= err/(2s)` in K₂ (e=37) until the error valuation reaches
`target_v = e*(alpha_abs+2) + 2k`, then returns `s` **without**
adding a further delta. The tracked coefficient precision of the
returned `s` is whatever the last applied delta conferred, which
depends on where the quadratically-doubling error-valuation
sequence lands relative to `target_v` — a sawtooth function of N.
At N=200/210 the landing leaves `s` 13 bits below `alpha_abs`
(s_Y min_abs 188 vs 201); at N=500/510 it leaves 15 bits
(486 vs 501). Same true square root, same valuations, same bits
to prod precision — different *certified* precision bookkeeping.
Loss is therefore only **locally** N-stable (stable under the
+10 stability pass here) and drifts by a few bits over hundreds
of bits of N. Corroboration on disk: t5 diag N=1400 `LMAX 854`
vs prod N=900 `LMAX 851` — same phenomenon, Δ=3, same direction.
t6 (567 at 600/610) and t8 (1225 at 1400/1280) equality is the
exception that misled the pricing sheets, not the rule.

**Not `guard` rounding:** `guard=10` in both runs; `zero_thresh
= N−guard` (490 vs 190) and `cap = N+32` shift exactly with N.
No `pp_trim`/`_pp_strip_uncertain_trailing` degree decision
differs — polynomial lengths and valuations are identical at
every stage — so the guard-scale degree machinery is not
implicated. If "guard rounding" is meant loosely as
"guard-bit bookkeeping", then yes, but precisely it is Newton
termination overshoot in the sqrt, upstream of all guard-scale
decisions. There is no rounding of any input parameter.

## 3. Claim impact: none, with margin to spare

1. **The trust criterion is per-run and absolute, not relative
   to diag.** `assert_trustworthy` requires `min_abs_prec ≥ T=84`
   before any pairing vector is consumed and for every half and
   double(half) (doubling also verified mod 2^T). Prod worst node
   is 109 = T+25. Even if prod were charged the diag loss of 93,
   its worst node would sit at 107 = T+23. The 2-bit delta is
   an order of magnitude inside the margin; the pricing formula
   `Np = ceil10(99+93) = 200` already bought T + Lmax_diag + 23.
2. **Direction is benign.** Prod loss is *smaller* — prod claims
   2 more trustworthy bits than diag pricing assumed, and §1
   shows those bits agree with the diag computation modulo prod
   precision, with identical pairing vectors at N=200, 210, 500,
   510. Cross-N vector agreement at four precisions is stronger
   evidence for the bits than Lmax equality would have been.
3. **Worst-case reading still safe.** Suppose one distrusted the
   prod tracked precision entirely and believed the "true" loss
   is 93 at every N (i.e. prod overclaims by 2): worst-node
   trustworthy bits fall 109→107, still ≥ T+23, pairing vectors
   unchanged (they match diag at 407 trustworthy bits), verifier
   `ok=1 VERIFY_EXIT:0` unaffected (it checks the export's
   internal consistency, σ, and cond2 logic, not Lmax). No gate
   in the acceptance block references Lmax.
4. **What would have been a stop:** prod Lmax exceeding diag by
   enough to push `min_abs_prec` toward T (here, Δ > +23), a
   pairing-vector flip at any node, or a depth/|Y| change. None
   occurred. The reprice sheet's "changed Lmax = stop" gate was
   a proxy for these; the proxy fired, the underlying quantities
   are all green. (OBLIGATIONS already records the discharge
   superseding that gate; this file is the mechanism analysis
   behind that supersession.)

Residual caveats are exactly the pre-existing ones, unchanged by
this discrepancy: GRH-conditional ambient, isoUsed=1 /
kerDimUpper=7 (never bare kerDim), S1a/S1b/S1c pairing
identification and Coleman/theory/Lean wiring still open. The
Lmax gap neither adds to nor subtracts from any of them.

## 4. Rule fix for future pricing sheets (agents.md loop input)

Replace "NODE Lmax at prod equals diag Lmax (loss is
N-independent; a changed Lmax = stop)" with:

- Gate on: prod `min_abs_prec ≥ T` at every consumed node
  (in-run asserted), pairing vectors/Y/depth identical between
  diag, prod, and prod+10, verifier `ok=1`.
- Record prod Lmax verbatim; expect |Lmax_prod − Lmax_diag| of a
  few bits (observed 2 at C19, 3 at t5, 0 at t6/t8) from sqrt
  Newton landing. Investigate only if Lmax_prod − Lmax_diag
  eats the pricing margin (i.e. worst-node `min_abs_prec`
  approaches T) or vectors/depth move.
- Keep the +15 margin in `Np = ceil10(T + Lmax_diag + 15)`: it
  is precisely what absorbs this sawtooth. Do not "optimise" it
  away on N-independence grounds, and do not cite
  `stoll_halving.py` header line 48 ("measured Cantor loss is
  N-independent") without the locally-stable/sawtooth qualifier.
- When a diag is run far above prod N (500 vs 200 here), expect
  the larger Δ; a diag closer to the expected prod N would
  measure Lmax in the same landing bucket, at the cost of less
  headroom if depth surprises. Current diag-first sizing stands.

## Friction footer

- Friction: the "loss is N-independent / changed Lmax = stop"
  invariant was asserted in three places (driver header, reprice
  sheet, runbook) on the strength of t6/t8 equality at small
  diag→prod N gaps (10 and 120), then fired spuriously at C19's
  300-bit gap and needed a dated supersession in OBLIGATIONS
  before the mechanism was understood. Smallest fixing rule: §4
  above — gate on `min_abs_prec ≥ T` + vector identity, treat
  Lmax as a measurement with few-bit sawtooth, keep margin.
  Apply in the next pricing sheet (t9/t10 export queue and any
  Branch-A cond2 sheet); measure by whether the next diag→prod
  pair passes without a supersession note.
- Friction: localising the delta required replaying
  `_sqrt_in_K2` in isolation (~10 s/N) because NODE logs only
  report loss from the half onward; a one-line `s` min_abs_prec
  log inside `halve()` would have made this a log-read instead.
  Candidate driver instrumentation for the next v-bump — not
  worth a re-hash/reprice cycle on its own.
- No other friction: export JSONs carried everything needed for
  the coefficient-level diff (vals/abs_prec/units per node).
