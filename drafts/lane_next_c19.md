# lane_next — C19 gap1: (16,8)|2| c0=-1 unbanked piece KILLED, box whole exhausted

**Verdict: KILLED for this piece; H2 OPEN, closes=0, span 5/6
unchanged, gap c5+c6=1 still missing, isoUsed=0,
kerDim=kerDimUpper=6, GRH=1, delta_paid=0.** Real negative
progress only: the last unbanked hole in the (16,8)|2| box is
now banked dead, so that whole box is exhausted. No generator
found; nothing closes. Script `drafts/lane_next_c19.py`
sha256
`63b593c5eafda40b715a1d3e3bed4667ad4a24336c69873ebbabd23e8fa6e43d`,
logs `drafts/lane_next_c19_{a,b}.log`, combined
`drafts/lane_next_c19.log` sha256
`01d8ee57ec0403d2d67e9b9b88674f523b7677fa27f5f3483db423a013dabdf0`.
Caps frozen (`timeout 300`/half), no Magma/R3/cap raise, no
local Lean, no commit/push. Scope only `drafts/lane_next_c19.*`.

## Why this producer (beyond exhausted deg17 / v-first)

Exhausted, not repeated: deg17 w7|3| 72/72 hits=0; v-first
unions moonshot239/241, solve121 (47,576), lane123_5
(52,434) all raising=0; solve121_moon structured-u KILLED.
Within u-first height-2 (the only hit-producing height at
C19), (16,8)|2| box = 420,076,800 was dead except one piece:
c0=-2 crack60 105,431,040 hits=0, c0>0 lane122+122b
210,038,400 hits=0, but c0=-1 (104,607,360) was executed as
crack73 with no RESULT/EXIT on disk — unquotable, the only
executed-but-unbanked piece that could have hidden a raising
hit (swarm116_crack73_unquotable, swarm121 audit). No sign
symmetry transfers the other pieces. This lane reruns exactly
that piece; it is not a repeat of any banked territory.

## Execution (exact)

Monic u deg16, weight8, lower coeffs in {-2,-1,0,1,2}, c0=-1,
some |c_i|=2: 6,435 supports × 16,256 = 104,607,360, run as
two support halves a=0..3217 (52,311,808) and b=3218..6434
(52,295,552), `timeout 300` each, both EXIT:0 (120.3s/106.3s).
Machinery crack36 imported unedited via lane122_c19b pattern:
root screen, norm-QR screen, exact Norm+square,
reconstruct_v_exact, own u|v^2-f19 asserted per hit, raising
iff c5+c6=1 against base span 5/6. Every hit would also be
exact-verified independently in-script (sympy
rem(v^2-f19,u)==0 + full Slice kernel coords); hits=0, so
that check is vacuous here — controls are the load-bearing
verification: partition_exact=1, known_hits_survive=1
(D14/crack20/C25 calibration through both screens),
sparse_eq_brute=1, asserted in both halves. (Imported banner
still prints stale isoUsed=1/kerDimUpper=7; RESULT lines use
discharged isoUsed=0/kerDimUpper=6 per solve121_c19iso.)

```
RESULT lane_next_c19 c19_deg16_w8_abs2 piece=c0neg1_a supports=3218/6435 support_range=0..3217 tested=52311808 hits=0 raising_hits=0 root_survivors=5921 norm_survivors=5 exact_norm_pass=0 ramified_square=0 ramified_other=0 kill=1 t19_span=5/6->5/6 isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=120.3s
RESULT lane_next_c19 c19_deg16_w8_abs2 piece=c0neg1_b supports=3217/6435 support_range=3218..6434 tested=52295552 hits=0 raising_hits=0 root_survivors=5977 norm_survivors=4 exact_norm_pass=0 ramified_square=0 ramified_other=0 kill=1 t19_span=5/6->5/6 isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=106.3s
```

## Accounting / ceiling

52,311,808 + 52,295,552 = 104,607,360 (c0=-1, this lane);
104,607,360 + 105,431,040 (c0=-2) + 210,038,400 (c0>0) =
420,076,800 = whole (16,8)|2| box, now exhausted hits=0 /
raising_hits=0 in every piece. Kill applies to exactly this
piece as c5+c6=1 producer (and, by the accounting above,
completes the box); it proves nothing about (17,8)|2|
746,803,200 — lane122 queued that only on a hit here/in
c0>0, no hit occurred, so it remains unqueued by that rule —
nor deg18 w7|3| (gated), nor the priced v-first extensions
(1+2w ternary deg10 118,098; dense height-2 deg6; a=11,13 /
a=5,7,9 arms, lane123_5). Span 5/6, saturation/Coleman/
delta_class debts unchanged.

RESULT lane_next_c19 c19_deg16_w8_abs2 piece=c0neg1 tested=104607360 hits=0 raising_hits=0 kill=1_piece box16_8_abs2_whole=420076800_exhausted span=5/6->5/6 gap=c5+c6=1 isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer
- Slowed by: territory state scattered across crack73 /
  swarm116 / lane122 / lane123_5 notes with stale isoUsed
  labels in imported banners; confirming c0=-1 was still
  unbanked needed grep across all of them, not one ledger.
- Guessed: hit prior low (judgement, no density model);
  counts/partition/controls all asserted in-run; exact-hit
  verification vacuous at hits=0, stated as such.
- Rule that would help: one canonical C19 territory ledger
  (box → pieces → RESULT+EXIT) updated per lane, so
  "unbanked hole" is a lookup; and crack36/crack33 banners
  should not print isoUsed/kerDimUpper at all (stale by
  construction after discharge).
