# H2 estimate re-judge 11 — 2026-12-20 (swarm35 7/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge10_20261220.md`
at **~81% unconditional (75–86%) / ~54% LTS-submittable
(48–59%)**, scored ~81.0/~54.0, which pre-registered (§4):
up "v7 prod-N rerun … Y/tree/pairing identical to v6 t6 export
(gate 2 closed, +~0.5)"; up "v7 first real diag tree (t11
re-run or t12) RESULT with Lmax not tracking N (+~1–1.5,
mechanism confirmed)"; down "v7 rerun EXIT:4 saturated
N-tracking (−~1.5, reversal clause still armed)"; down "a
second distinct prod-path interface bug (−~0.5, self-test
coverage itself in doubt)". This sheet prices exactly the
landings since: **v7 regressions t6/t8/t10 EXIT:0, t11 diag
EXIT:0 with Lmax=3958, and the verifier mismatch on all four
v7 exports**. No t9-rescue, iso discharge, GRH-removal,
Coleman, theory, or assembly landing is counted here.

## Headline

- **~82% unconditional** (range 77–87%), scored ~82.25.
- **~55% LTS-submittable** (range 49–60%), scored ~54.75.

Net +~1.25/+~0.75 on 81.0/54.0: +~0.5 gate-2 regressions
(§1.1) + ~1.25 t11 diag mechanism (§1.2) − ~0.5 verifier
mismatch (§1.3). LTS takes a smaller share of §1.2 and the
full §1.3 charge: the diag is diag-labelled/GRH-conditional
and none of the four v7 exports is verifier-consumable, so
LTS gains evidence, not rows. The −~1.5 saturated-reversal
clause does **not** fire — it is discharged for t11, the
curve it was armed on (§1.2). Floor +2/+1 (cap #2's decisive
conditioning test has now passed at its worst measured
curve); ceiling +1/+1 only (caps #1/#4/#5 untouched, and
§1.3 is a new named gate inside cap #5).

## 1. What moved

### 1.1 v7 regressions t6/t8/t10 EXIT:0 (+~0.5/+~0.5)

Landed, driver sha256
`5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`
(the patched pin, replacing rejudge10's EXIT:4 pin
`93922266…a74816`) in every log header:

- t6 retry N=610: `RESULT stoll_q t=6 s=3 cond2=1
  tag=q_computed depth=4 |Y|=4 N=610/620 stable=1
  constancy=mod4 calib=1 GRH=unknown isoUsed=0`, EXIT:0
  (`drafts/halving_t6_prod_v7_n610_retry_20261220.log`).
- t8 N=1280: same shape, `s=3 N=1280/1290 GRH=unknown`,
  EXIT:0 (`drafts/halving_t8_prod_v7_n1280_20261220.log`).
- t10 N=1340: `s=2 N=1340/1350 GRH=1`, EXIT:0
  (`drafts/halving_t10_prod_v7_n1340_20261220.log`) —
  disqualifying token in the same sentence: **GRH-conditional**
  (t6/t8 are unconditional via bnfcertify, not via their
  `GRH=unknown` tag).

Scored +0.5/+0.5, rejudge10 §4's pre-registered gate-2
tranche ("restoring the −0.25 with interest"), paid on the
t6 identical-Y/tree/pairing regression vs the v6 export
(`drafts/v7_loss_columns_t6t8.md`: Y, Y_per_representative,
cond2, depth, sigma, calibration identical at t6 and t8; only
header and tree cert fields differ). t8/t10 add breadth, not
separate tranches: three prod-N trees at one pin, zero
`stage=double` lines, cert acceptance
(`method=stoll51-cert-v1`) at every verify node, and the
deleted-double saving measured (binding loss 567→508 t6,
1225→1044 t8; `L_cert_res ≈ L_half + 0..4`). Against more:
these re-earn rows v6 already held — no new curve closes,
no new cond2 claim is minted, and §1.3 means the exports
are not yet independently verifier-PASS, so gate 2 is
closed as *driver regression*, not as *export acceptance*.

### 1.2 t11 diag EXIT:0, Lmax=3958 (+~1.25/+~0.75)

Landed: toy N=150 `pass=1` EXIT:0 and calib N=150
`calib=1` EXIT:0, then one diag tree
(`drafts/halving_t11_diag_v7_n4200_20261220.log`, START line
`GRH-conditional diag-not-prod`):
`RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4
|Y|=4 N=4200/4210 stable=1 constancy=mod4 calib=1 GRH=1
isoUsed=0`, **EXIT:0**. Disqualifying tokens in the same
sentence: **diag, not prod — no cond2 row, no PASS claim**
(per `drafts/t11_v7_diag_decision.md`), and
**GRH-conditional** (t11 certify EXIT:124 @900s on record).

Losses (both stability trees, identical `loss_from_N` at
N=4200 and N=4210 — absolute precision shifts +10, loss
invariant, which is the N-independence signature the
pre-registered tranche asked for): **Lmax=3958** at rep32
depth4 `root/D0/D0/D0/D0` pairing coset=D0
(`min_abs_prec=252` vs trust floor T=52, loss budget 4148,
headroom 190 bits); binding half loss 3919 (rep32 depth3,
`min_abs_prec=291`), cert residual min abs_prec 269 at that
node. This is the exact point v6 died: EXIT:4 at N=2100
(rep16 depth1) and at the one authorised escalation N=4200
(rep32 depth1, hidden loss ≥4194 saturated). Under v7 the
same N=4200 tree runs to depth 4 and the loss is *finite
and measured*, not censored: 3958 < 4148 budget with the
terminal pairing vector read, not zeroed by exhaustion.

Scored +1.25 unconditional, inside rejudge10 §4's
pre-registered +1–1.5, not at its top. For: mechanism
confirmed at its hardest measured curve — Cantor-double
amplification was the binding loss, cert acceptance costs
≈L_half, and a prod price now exists arithmetically
(N ≳ T+Lmax+guard ≈ 4020, i.e. the diag N=4200 already
clears it; repricing decision is main's, not this sheet's).
The saturated-reversal clause is discharged for t11: a
future EXIT:4 elsewhere would be a new curve's datum, not
this clause firing late. Cap #2's texture changes from
"mechanism untested at the failure point" to "rollout
volume + per-curve diag pricing". Against the full +1.5:
Lmax=3958 is still enormous conditioning (94% of N=4200
consumed; headroom 190 bits is thin against rep/depth
variation on unmeasured curves t12+), one diag at one N
pair does not bound losses at t14–t18/C13/C19, and the
veto-lift/prod decision has not been taken — this sheet
prices the measurement, not the decision. LTS +0.75 only:
diag-labelled, GRH-conditional, verifier-rejected (§1.3) —
it de-risks the LTS cond2 programme without adding a
consumable row.

### 1.3 Verifier mismatch on all four v7 exports (−~0.5/−~0.5)

Landed: `drafts/stoll_q_t{6,8,10}_v7_verify.log` and
`drafts/stoll_q_t11_diag_v7_verify.log` all read
`FAIL node 16…45: non-root node not doubling-verified (a
half that does not double back is never data)`,
`RESULT stoll_q_verifier … cond2=1 claimed=1 excluded=0
consistent=0 ok=0`, **VERIFY_EXIT:1** — at t6 (s=3), t8
(s=3), t10 (s=2), t11 diag (s=4) alike, 30 failing nodes
each, identical failure shape.

Scored −0.5/−0.5, rejudge10 §4's "second distinct
prod-path interface bug" tranche, with the mechanism named
precisely so it is not over-read: this is an
**exporter/verifier schema mismatch, not a math failure**.
v7 deliberately does not Cantor-double (that deletion is
the §1.2 win) and exports half-cert fields instead; the
verifier on disk still requires `doubling_verified` on
non-root nodes — i.e. the §5 verifier patch in
`drafts/halving_verify_fix_spec.md` (accept
`stoll51-cert-v1` certs, multiplication-only residuals) has
not landed or not been run at these pins. Nothing here
falsifies a half: driver-side cert residuals held with
margin (min residual abs_prec 107/240 at t6/t8 vs T=32/40;
269 at t11's binding node vs T=52), Y/pairing regress
identical to v6, and the verifier's own recomputation
agrees `cond2=1 claimed=1` before rejecting on the missing
doubling flag. What the −0.5 charges: (a) zero v7 exports
are independently verifier-PASS, so every v7 row currently
rests on driver-internal acceptance — exactly the
single-implementation trust LTS packaging cannot ship;
(b) the mismatch survived gate-1 17/17 plus three prod
regressions because no rung ran the verifier — the
regression ladder's definition of "closed" was missing its
last rung, same coverage lesson as rejudge10's EXIT:4;
(c) one more patch-and-rerun cycle (verifier §5 + re-verify
four exports) on cap #5's path before any v7 export is
LTS-consumable. Not −1 or worse: fail-closed again (no
false PASS was manufacturable), localised to one predicate,
and the fix is already spec'd. LTS takes the full −0.5 —
this gate is LTS-shaped even though the underlying
mathematics is not in doubt.

## 2. What did not move (explicit non-moves)

- t11 cond2 row / veto lift: still no prod run, still no
  PASS claim; diag EXIT:0 licenses a repricing/veto
  *decision*, it is not the decision. GRH label unchanged.
- Cond2 rollout t12–t18/C13/C19: no new tree; t11's
  Lmax=3958 prices t11 only — transferring it (or the
  t6/t8 double-deletion saving) to unmeasured curves
  without their own diags is not counted.
- t16/t17 iso discharge (withheld +0.25 each), t9 rescue,
  GRH removal past t8 (t18 slack=4 still binding), Coleman
  beyond t8, theory B1/B2/C1/C2 + S1*, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1: all
  untouched by this window.
- v6 cond2 rows keep their labels; v7 regressions re-earn
  t6/t8/t10, they do not upgrade them, and until §1.3 is
  patched the v6 exports remain the verifier-PASS artifacts.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** Softened in kind:
   mechanism confirmed at t11, gate-2 regressions closed;
   what remains is volume (per-curve diag → prod at
   t11–t18/C13/C19), the veto-lift decision, and thin
   headroom where conditioning is t11-scale.
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding; t11 diag changes no label. Unchanged.
5. **Theory + Coleman + LTS packaging, now incl. verifier
   §5 patch.** Caps LTS hardest — hence ~55%, not ~82%.
   §1.3 sits here: until the verifier accepts half-certs,
   the entire v7 cond2 surface is driver-asserted.

## 4. Next estimate moves (pre-registered)

Up: verifier §5 patch landing with all four v7 exports
re-verified ok=1 consistent=1 at pinned shas (+~0.5,
restoring §1.3); t11 prod run at repriced N EXIT:0 with
verifier PASS (first new v7 cond2 row, +~0.75–1, GRH label
attached); veto lift taken and t12 diag RESULT with finite
Lmax (+~0.5); t16/t17 iso discharge (+0.25 each); t9
pair-check B PASS (small), D1 hit (+~2–3); any δ≤slack GRH
removal at t9+; B1/B2/C1/C2 any one discharged. Down:
verifier patch revealing a cert residual actually failing
(not merely unrecognised) at any node (−~1.5, §1.2's
mechanism credit reopens); t11 prod EXIT:4 or constancy
split at repriced N (−~1); t12+ diag EXIT:4 saturated at
priced N (−~0.75, conditioning worse than t11 transfer
assumed); veto lift deferred across further swarms
(−~0.5); t16/t17 cond1=0 on re-reading (−~2–3 each); t9
exhaustion (−~2–3); δ>slack at t18 (−~1). Not moves: t11
diag re-quoted as cond2 row/prod/PASS or without
GRH-conditional/Lmax=3958; regressions re-quoted as new
rows; verifier FAIL re-quoted as cond2 failure or as
halves falsified; Lmax=3958 transferred to other curves'
N without their diags; pricing/spec sheets themselves.

## Friction footer

- Trouble: three pre-registered triggers fired at once and
  two share surface tokens with their opposites — t11
  `cond2=1 EXIT:0` that must not be quoted as a cond2 row
  (diag/GRH), and verifier `FAIL … ok=0` on all four
  exports that must not be quoted as cond2 failure
  (schema mismatch, `cond2=1 claimed=1` in the same line).
  Keying on RESULT/EXIT tokens alone would have scored
  either ~84/57 (diag as row, verifier ignored) or ~80/52
  (verifier as falsification). Held apart: labels and FAIL
  predicates are the priced content, tokens are routing.
- Trouble: Lmax=3958 invites both over- and under-reading
  — "loss still tracks N" (3958/4200) vs "mechanism
  confirmed". Decisive facts: loss identical across the
  4200/4210 stability pair, finite vs v6's censored ≥4194
  at the same N, terminal vector read at min_abs_prec=252
  > T=52. Scored inside, not at the top of, the
  pre-registered tranche for the thin 190-bit headroom.
- Guessed: −0.5 for the verifier mismatch (a reader
  treating it as already-spec'd bookkeeping charges −0.25
  and headlines 82/55 anyway; a reader treating
  driver-only acceptance as soundness risk charges −0.75
  and headlines 82/54 — LTS headline is the judgement);
  LTS share of §1.2 (+0.75 of +1.25); floor +2/+1.
- Rule: kept from rejudge3–10 — prior number + counted
  scope + pre-registered triggers up front, every RESULT
  quoted with its disqualifying token in the same sentence
  (diag-not-prod, GRH-conditional, GRH=unknown≠unconditional,
  verifier FAIL≠cond2 failure). New: a regression ladder
  is not closed until the independent verifier has run on
  its exports — add "verifier ok=1 at pinned sha" as the
  final rung of every future gate, since two consecutive
  windows (EXIT:4 unpack, doubling-flag mismatch) were
  interface bugs that every internal rung passed.
