# H2 estimate re-judge 10 — 2026-12-20 (swarm33 7/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge9_20261220.md`
at **~80% unconditional (74–86%) / ~53% LTS-submittable
(47–59%)**, scored ~80.25/~53.25 underneath, which priced
t17 cond1=1 at s=5 with isoUsed=2 and pre-registered (§4):
up "t18 cond1=true at s=11 (+~1, last beyond-precedent curve,
cap #3 discharged)"; down "first v7 tree EXIT:4 saturated
N-tracking (−~1.5, rejudge8's reversal clause)". This sheet
prices exactly the two landings since: **t18 clean cond1=1 at
s=11** and the **v7 gate-1/toy/calib passes followed by a
t6 prod-N EXIT:4 interface bug**. No cond2 row, Coleman row,
t9-rescue, iso discharge, GRH-removal, or assembly landing is
counted here, whether or not any is in flight.

## Headline

- **~81% unconditional** (range 75–86%), scored ~81.0.
- **~54% LTS-submittable** (range 48–59%), scored ~54.0.

Net +~0.75/+~0.75 on the scored 80.25/53.25: +~1.0 for t18
(the pre-registered tranche, paid in full, §1.1) minus ~0.25
for the v7 prod bug (§1.2), with gate-1/toy/calib passes
scored 0 as pre-registered non-moves. The headline ticks one
point on the t18 discharge, not on the v7 sequence. Range
floor +1 (cap #3's last first-reading exposure is gone);
ceiling unchanged (caps #1/#2/#5 still bind, and the v7 bug
is a reason the ceiling does not rise with the floor). The
−~1.5 reversal clause does **not** fire: it was conditioned
on saturated N-tracking loss, and the observed EXIT:4 is a
return-shape bug at loss_from_N=1 (§1.2) — charging −1.5 for
it would be renegotiating a pre-registered trigger ex post.

## 1. What moved

### 1.1 t18 cond1=1 at s=11, clean (+~1.0/+~1.0)

Landed: `RESULT t18_selmer schemaVersion=2 rank=37 kerDim=11
threshold=15 slack=4 kerDimUpper=11 gate=PASS_threshold
Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=37/37 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []]`, EXIT:0
(`drafts/pari_20261220_t18_selmer_v3.log`), verifier PASS
0 errors / 3 warnings, VERIFY_EXIT:0, sigmaCols=11 kerDim=11
s=11, ambientDim=48, rank(M)=37, witnesses point=26
quadpair=6 divpoly=9 (`drafts/t18_v3_verify.log`).
Disqualifying token in the same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0, clgp trivial but uncertified),
plus the standing fieldDisc-cofactor and exporter-asserted
quadpair/divpoly warnings. Everything else is clean in the
strong sense the iso curves were not: isoUsed=0, depUsed=0,
kerDimUpper=kerDim=11 (no completion, no withheld tranche),
gate token is `PASS_threshold`, not `PASS_threshold_iso_upper`,
kerSigmaDim=0 at the full basis s=11 — four beyond the
previous measured maximum (t12, s=7), on the curve
`drafts/cond1_family_complete_next.md` §3 identified as the
family's last unmeasured datum and worst-positioned potential
failure (critical path, no spectral height bound).

Scored +1.0/+1.0, exactly rejudge9 §4's pre-registered
tranche. For: the cond1 family is now complete — 15 pass /
1 fail, t9 the sole cond1=0 — so cap #3's first-reading
exposure is discharged, not merely softened; the pass came
at s=11 where the hazard screen's exposure logic was most
pessimistic, and t18's trivial (GRH-conditional) clgp keeps
t9's class-group discriminator intact through its hardest
test; slack=4 at kerDim=11 is real δ≤slack headroom for a
future GRH-removal argument at the largest curve. Against
more: GRH status unchanged (this buys hazard evidence, not
an unconditional row); slack 4 is the thinnest margin among
large-t curves, so the δ≤slack route at t18 has less room
than at t15/t17; cond1=1 staffs no cond2 spend by itself —
t18 halving remains gated on conditioning/veto/driver
readiness (§1.2 is directly in its path); and the two
iso-re-export re-readings (t16/t17) remain as cap #3's
residual. LTS moves the full +1.0: a clean verifier-PASS v3
export at isoUsed=0 is LTS-consumable shape with no
ALGEBRAIC-B2a token, unlike the t16/t17 rows; the GRH token
it carries was already priced in cap #4/#5 volume.

### 1.2 v7 gate1/toy/calib pass, prod EXIT:4 bug (−~0.25/−~0.25)

Landed, driver sha256
`93922266773753034bea85a93324250e67cca0a34555af997a2d126aaca74816`
pinned in every log header:

- Gate 1: `RESULT self_test stoll_halving_v7 groups=17
  pass=17 halve=stoll-5.1-c4-cert-v7 gp=not-run
  synthetic_oracles=labelled`, EXIT:0
  (`drafts/halving_v7_selftest_20261220.log`).
- Toy: `RESULT stoll_q_toy t=6 s=3 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=11 newton_f=1 nprimes=1
  pass=1`, EXIT:0 (`drafts/halving_t6_toy_v7_20261220.log`).
- Calib: `RESULT stoll_q_calibration t=6 s=3 y0=4 calib=1
  N=100 newton_e=11 newton_f=1 nprimes=1`, EXIT:0
  (`drafts/halving_t6_calib_v7_20261220.log`).
- Prod-N regression (t6, N=610, tree mode): calibration and
  all eight root pairing nodes clean (loss_from_N=0/1,
  min_abs_prec=610/609), root pairing_result vectors read,
  then at the first halve (rep=4, depth=0, path=root):
  `FAIL stage=halve … halve_fn must return (half, HalfCert),
  got un-unpackable result (cannot unpack non-iterable
  Mumford object); an uncertified half is never accepted`,
  **EXIT:4**, no Y, no export
  (`drafts/halving_t6_prod_v7_n610_20261220.log`).

Scored 0 for gate1/toy/calib: rejudge8 already paid +0.75
for this driver on the self-test 17/17, and rejudge8 §4 /
rejudge9 §4 both list self-test re-quotes and
toys/calibrations as not-moves. The logged reruns at the
same sha confirm the credited object; they do not mint new
credit. (They do retire one excuse: the prod failure cannot
be blamed on toy/calib plumbing, gp path, or the Selmer
input, all of which just passed at the same pins.)

Scored −0.25 for the prod bug, not −1.5. The reversal clause
(rejudge8 §1.2/§4, carried in rejudge9 §4) fires on "first
v7 tree EXIT:4 saturated with N-tracking hidden loss" —
mechanism falsified. Observed loss is the opposite of
saturated: loss_from_N=1 at min_abs_prec=609 against
T=32/N=610, i.e. the conditioning the v7 mechanism was
built to fix looks benign at every node reached, and the
tree died on a Python return-shape mismatch
(`halve_fn` returning a bare Mumford object where the
driver requires `(half, HalfCert)`) before any half was
accepted or rejected on precision grounds. The structural
hypothesis (Cantor-double amplification) is therefore
neither confirmed nor falsified by this run; it remains
untested at depth≥1 and at t11's rep32 failure point.
What the −0.25 does charge: (a) gate 2's Y/tree-shape
regression vs the v6 t6 export is still unclosed — v7 still
has zero trees, zero Y, and the veto-lift decision still
has no v7 tree evidence to cite; (b) a prod-path interface
bug survived a 17/17 self-test that includes
halve-cert checks, so self-test coverage of the real tree
path is weaker than the +0.75 credit assumed — readiness
confidence, not soundness, is what drops; (c) one more
fix-and-rerun cycle of schedule latency on cap #2's
critical path. Mitigating, and why not −0.5: the failure
is fail-closed — the driver refused an uncertified half
exactly as designed, so no v6 row is contaminated and no
false cond2 claim was manufacturable; the bug is
localised (first halve, root, deterministic) rather than
precision-dependent; and root pairing at N=610 with
loss≤1 is mildly positive conditioning evidence, banked
here as offset rather than as a separate + tranche. LTS
takes the same −0.25: the certificate surface LTS was
credited for in rejudge8 is intact (it is what refused),
but its first prod-path exercise produced no consumable
row.

Note at writing: `drafts/stoll_halving_v7.py` on disk no
longer matches the logged sha (a fix appears to be in
flight in another slot). No rerun log at a new sha has
landed, so this sheet prices the logged EXIT:4 only; a
patched driver earns nothing until gate1/toy/calib/prod
rerun logs land at its pin.

## 2. What did not move (explicit non-moves)

- Cond2 rollout / t11 veto: still STOP, still zero v7
  trees. Gate 1 + gate-2 pre-rungs (toy/calib) are closed;
  gate 2 proper (prod-N Y regression) is open after EXIT:4,
  gates 3–4 untouched. N prices remain v6-stale. The
  veto-latency clock is neither fired nor reset by a
  fail-closed interface bug — but it is still running.
- t16/t17 iso discharge: stars still open, withheld +0.25
  each still owed; t18's clean pass does not discharge
  their re-export re-readings (cap #3 residual).
- t9 rescue, GRH removal t9–t18/C13/C19, Coleman beyond
  t8, theory B1/B2/C1/C2 + S1*, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1: all
  untouched. t18 is GRH-conditional and changes no label;
  slack=4 is headroom, not a removal.
- No cond2 claim anywhere in §1: t18 cond1=1 licenses
  staffing downstream work, v7 toy/calib write no export,
  and the prod run wrote no Y. v6 rows keep their labels.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue. Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning + veto.**
   Unchanged in rank, slightly re-hardened in texture: v7
   mechanism candidate intact and now gate-1/pre-rung
   verified, but its first prod tree died on integration,
   so cap #2 again prices fix-and-rerun latency before the
   decisive conditioning test can even be attempted.
3. **Cond1 hazard.** Discharged as a first-reading cap:
   family complete, t9 sole fail. Residual is only the
   t16/t17 iso-replacement re-readings (−~2–3 each if
   cond1=0 there); no unmeasured curve remains.
4. **GRH removal past t8.** δ≤slack at ~11 curves; t18
   slack=4 is the tightest large-t margin and now the
   binding arithmetic case, nothing landed.
5. **Theory identification + Coleman promotion/assembly +
   LTS packaging volume.** Caps LTS hardest — hence ~54%,
   not ~81%. One clean GRH export and one fail-closed
   driver bug leave its volume essentially unchanged.

## 4. Next estimate moves (pre-registered)

Up: v7 prod-N rerun at a new pin landing Y/tree/pairing
identical to v6 t6 export (gate 2 closed, +~0.5, restoring
the −0.25 with interest); v7 first real diag tree (t11
re-run or t12, as main prices it) RESULT with Lmax not
tracking N (+~1–1.5, mechanism confirmed); t16 or t17 iso
discharge with cond1 re-earned (withheld +0.25 each); t9
pair-check test B PASS (small), D1 target hit (+~2–3); t6
Coleman row PASS; any δ≤slack GRH removal at t9+ (t18
slack=4 the hardest, priced accordingly); B1/B2/C1/C2 any
one discharged. Down: v7 rerun EXIT:4 saturated N-tracking
at any depth (−~1.5, reversal clause still armed — this
sheet's bug does not discharge it); v7 fix breaking
gate1/toy/calib on rerun, or a second distinct prod-path
interface bug (−~0.5, self-test coverage itself in doubt);
t16/t17 replacement s=kerDimUpper with cond1=0 (−~2–3
each); t9 search exhaustion (−~2–3); δ>slack at t18
(slack=4, −~1); [269] audit failing; veto lift deferred
across further swarms (−~0.5). Not moves: t18 cond1
re-quoted without GRH-conditional/s=11/slack=4, gate1/
toy/calib re-quoted as a tree or cond2 result, the EXIT:4
re-quoted as saturated/N-tracking or as cond2 failure, an
unlogged driver patch quoted as a fix, verifier PASSes on
counted rows, pricing/spec sheets themselves, docs fold-in.

## Friction footer

- Trouble: two pre-registered triggers fired in opposite
  directions in the same window, and the down-trigger's
  surface form (first v7 tree, EXIT:4) matched while its
  stated condition (saturated N-tracking loss) did not —
  loss_from_N=1 at the failing node. A sheet keying on
  "EXIT:4" alone would have charged −1.5 and headlined
  ~79/52, burying the t18 discharge under a falsification
  that did not occur. Held apart: EXIT code = routing
  token, FAIL line + loss fields = priced content.
- Trouble: the driver file changed sha on disk while this
  sheet was being written (fix in flight, no rerun log).
  Pricing the patch would have been pricing an unlogged
  object; ignoring the change would have left a stale pin
  quote. Priced the logged sha only, flagged the mismatch.
- Guessed: −0.25 for the bug (a reader weighting "17/17
  self-test missed the prod path" charges −0.5 and
  headlines ~81/54 anyway on 80.75/53.75 rounding; a reader
  weighting fail-closed + loss=1 charges ~0 and headlines
  81/54 on 81.25/54.25 — headline robust, scored value is
  the judgement); floor +1/ceiling +0 rather than shifting
  both; LTS lockstep on both tranches.
- Rule: kept from rejudge3–9 — prior number + what it
  counted + pre-registered triggers up front, landings
  scored against those triggers, every RESULT quoted with
  its disqualifying token in the same sentence
  (GRH-conditional, s=11, slack=4, EXIT:4≠cond2 failure,
  toy/calib≠tree). New: when a down-trigger's exit code
  fires but its stated mechanism condition does not, say
  so explicitly, charge only the observed failure mode,
  and keep the original clause armed for its real
  condition — otherwise any bug spends the falsification
  budget and the true saturation, if it comes, arrives
  pre-discounted.
