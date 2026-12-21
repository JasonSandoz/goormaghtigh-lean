# v7 loss columns t6/t8 vs v6 — gate-4 repricing inputs (swarm34 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS run
by author; nothing committed/pushed/submitted. Extraction (light
grep/python aggregation of NODE lines) from existing logs only:

- t6 v7: `drafts/halving_t6_prod_v7_n610_retry_20261220.log`
  (RESULT cond2=1 depth=4 |Y|=4 N=610/620 stable=1 calib=1
  GRH=unknown, EXIT:0). The earlier
  `halving_t6_prod_v7_n610_20261220.log` EXIT:4 (halve_fn return
  unpack bug) is superseded, no loss data quoted from it.
- t8 v7: `drafts/halving_t8_prod_v7_n1280_20261220.log`
  (RESULT cond2=1 depth=4 |Y|=4 N=1280/1290 stable=1 calib=1
  GRH=unknown, EXIT:0).
- v6 baselines: `halving_t6_prod_v6_n610_20261220.log`,
  `halving_t8_prod_v6_n1280_20261220.log` (both EXIT:0, same
  RESULT shape). t6/t8 unconditional via bnfcertify, not via the
  GRH=unknown tag in these logs.
- Exports `stoll_q_t{6,8}_v7_regression_export.json` vs
  `stoll_q_t{6,8}_export.json`: top-level Y, Y_per_representative,
  cond2, depth, sigma, calibration identical; only header
  (driver hash/version) and tree cert fields differ. So the loss
  comparison below is on identical trees/Y, as gate 2/3 require.

## 1. Column definitions (as extracted)

All losses are NODE `loss_from_N = max(0, N_ctx - min_abs_prec)`,
pooled over both stability trees (N and N+10; maxima identical in
both, attained at rep32 depth3/4 root/D0/D0/D0[/D0]):

- `L_half` = max over `stage=halve role=half`.
- `L_Q+D0` = max over `stage=pairing coset=D0` (the Q+D0 class;
  at non-terminal depths this is also the next halve input).
- `L_pairing` = max over `stage=pairing` both cosets (calibration
  losses ≤1, never binding).
- `L_cert` — **two quantities are logged and they differ; gate 4
  must say which one it prices:**
  - `L_cert_wit = N_ctx - witness_min_abs_prec` (min over
    u,v,s,k_s,k_ws; the quantity `stoll_halving_v7.py` comments
    call "logged … for N pricing as L_cert").
  - `L_cert_res = N_ctx - residual_min_abs_prec` (the actual
    acceptance criterion: every cert residual needs
    abs_prec ≥ T). Note the verify NODE line's own
    `loss_from_N` field is the *half's* loss, not the residual's —
    reading it as L_cert understates t8 by 4 bits.
  Recommendation: price gate 4 with `L_cert_res` (conservative,
  matches the fail-closed predicate); keep `L_cert_wit` as the
  diagnostic for witness-division cost. Both are tabled so main
  can reprice either way without re-extracting.

## 2. Headline columns

| curve | T | N pair | L_half | L_Q+D0 | L_pairing | L_cert_wit | L_cert_res | v6 L_double (void for v7) |
|---|---|---|---|---|---|---|---|---|
| t6 | 32 | 610/620 | 503 | **508** | **508** | 458 | 503 | 567 |
| t8 | 40 | 1280/1290 | 1036 | **1044** | **1044** | 887 | 1040 | 1225 |

Binding node in every column: rep32, path root/D0/D0/D0
(halve/verify depth3, pairing depth4). Verify lines: 30 per log
(15/tree), all `method=stoll51-cert-v1`, zero `stage=double`
lines (v6: 30/38 double lines). Min residual abs_prec 107 (t6,
T=32) / 240 (t8, T=40); min witness abs_prec 152 / 393 — cert
acceptance held with wide margin at v6-priced N (gate-3 material).

v7 vs v6: L_half, L_Q+D0, L_pairing are **bit-identical** to v6
at every rep (table §3) — v7 changed acceptance only, not the
halving/pairing arithmetic. The only deleted column is the
double: 567→(cert res 503) at t6, 1225→1040 at t8. Cert cost
relative to half: L_cert_res − L_half = 0 (t6), +4 (t8);
L_cert_wit − L_half = −45 (t6), −149 (t8) — witness division by
g_t (leading coeff 4) is *not* the binding cert cost; residual
formation is, and it tracks L_half within 4 bits on both curves.
Q→Q+D0 addition increment at the binding node: +5 (t6), +8 (t8).

## 3. Per-rep maxima (v7; v6 identical except L_double column)

t6 (T=32, N=610):

| rep | L_half | L_Q+D0 = L_pairing | L_cert_wit | L_cert_res | v6 L_double |
|---|---|---|---|---|---|
| 4/12/20/28 | 16 | 21 | 13 | 16 | 18 |
| 8/24 | 129 | 134 | 84 | 129 | 193 |
| 16 | 289 | 294 | 244 | 289 | 353 |
| 32 | 503 | 508 | 458 | 503 | 567 |

t8 (T=40, N=1280):

| rep | L_half | L_Q+D0 = L_pairing | L_cert_wit | L_cert_res | v6 L_double |
|---|---|---|---|---|---|
| 4/12/20/28 | 18 | 27 | 15 | 18 | 20 |
| 8 | 287 | 295 | 152 | 290 | 461 |
| 24 | 339 | 347 | 176 | 344 | 543 |
| 16 | 685 | 693 | 508 | 691 | 904 |
| 32 | 1036 | 1044 | 887 | 1040 | 1225 |

(L_pairing = L_Q+D0 at every rep on both curves: the D0 coset is
always the worse pairing class, so the two gate-4 columns are
redundant here — keep both, other curves may split them, cf. t10
partial log where pairing D0 179 ≫ half 96 at depth1.)

## 4. Gate-4 repricing inputs

Formula (STATUS/spec §7.4): `N ≥ T + max(L_half, L_Q+D0,
L_pairing, L_cert)`, guard 10 on top per t11 sheet convention
`ceil10(T + max + guard)`:

| curve | max column | bare N ≥ | with guard, ceil10 | current N | slack vs current | v6-priced bare (T+L_double) |
|---|---|---|---|---|---|---|
| t6 | 508 (Q+D0/pairing) | 540 | 550 | 610 | 60–70 | 599 |
| t8 | 1044 (Q+D0/pairing) | 1084 | 1094→1100 | 1280 | 180–196 | 1265 |

Either L_cert definition gives the same max here (pairing binds;
L_cert_res is within 5/4 bits of binding — on a curve where the
Q+D0 increment is smaller, L_cert_res could bind, so it must stay
in the formula). These are *inputs*, not a repricing decision:
t6/t8 are already closed at current N, gate 4 says reprice from
a fresh diag, and whether these prod-N regression logs count as
that diag (they are full trees at priced N, losses N-independent
in shape) is main's call. No N for any other curve follows from
this sheet — in particular no t11 number (stop-and-report stands,
GRH-conditional label travels); the transferable facts for
t9–t18/C13/C19 pricing are only: (i) L_cert_res ≈ L_half + 0..4
and L_cert_wit ≪ L_half on both measured curves, so a v7 diag
sized to clear L_half/L_pairing by a small margin should also
clear cert acceptance; (ii) deleting the double removes
59 bits (t6) / 181 bits (t8) of binding loss vs v6 pricing
(L_double 567/1225 → pairing-bound 508/1044) —
the saving grows with conditioning, it is not a constant.

## Friction footer

- Slowed: `L_cert` is ambiguous in the sources — code comments
  name witness loss, the acceptance predicate prices residual
  loss, and the verify NODE `loss_from_N` field is neither (it
  repeats the half's loss). Extracting one number without
  flagging this would have silently underpriced t8 cert by
  4 bits (residual) or 153 bits (witness vs residual gap).
- Guessed: pooling both stability trees is safe (maxima equal);
  L_Q+D0 defined as pairing-coset-D0 max following the t11/t5
  sheets' "input (Q+D0)" usage — no source defines the gate-4
  columns operationally, so §1 states the extraction rule
  explicitly for main to ratify or correct.
- Rule: gate-4 formula should be amended in STATUS/spec to
  `L_cert := N - residual_min_abs_prec` (witness logged as
  diagnostic), and the verify NODE line should log
  `residual_loss_from_N` directly so future extractions don't
  recompute it from ctx N.
