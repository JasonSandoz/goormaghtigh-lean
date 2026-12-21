# H2 estimate re-judge 4 — 2026-12-20 ~02:23 PST (swarm23 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge3_20261220.md`
(~02:17 PST) at **~79% unconditional (71–85%) / ~52%
LTS-submittable (44–59%)**, which counted t10 diagnostic halving
(+~1) and t9 v3 cond1=0 as an unadjudicated hazard (−~3, implicit
~60/40 artefact-vs-genuine), and explicitly did **not** count t10
prod (in flight), any t11 row, or a t9 rescue. This sheet prices
exactly the three landings since: **t10 prod cond2** (positive,
pre-registered trigger), **t11 full-basis cond1=1** (positive,
small), and **t9 cond1 adjudicated genuine** with a priced
enlarged-Γ plan (negative, at the low end of the pre-registered
downside). Nothing else is re-counted; in particular the t11
diagnostic tree in flight at writing is not counted.

## Headline

- **~78% unconditional** (range 72–84%), down from ~79%.
- **~51% LTS-submittable** (range 45–58%), down from ~52%.

Net −1/−1: +~1.5 (t10 prod) + ~0.5 (t11 cond1) − ~3 (t9 genuine)
= −1. The point barely moves but its composition changes for the
better in one respect and worse in another: two pre-registered
up-triggers fired cleanly, so the cond2-rollout and cond1-hazard
caps both soften; against that, the t9 downside branch is no
longer a tail scenario to be discounted by artefact odds — it is
the actual state, and t9 now needs a new workstream (targeted
extra-class search or Coleman detour) rather than a re-export.
The range narrows slightly at both ends: the artefact-refund
upside (~81–82% in rejudge3) is gone, and the unpriced-rescue
downside (~74–76% before a rescue was priced) is partly retired
by the enlarged-Γ plan's two success exits (§1.3) — but only
partly, since no class has been found and existence is not
guaranteed.

## 1. What moved

### 1.1 t10 production cond2=1 — first t≥9 prod row (+~1.5)

Landed: `RESULT stoll_q t=10 s=2 cond2=1 tag=q_computed depth=4
|Y|=4 N=1340/1350 stable=1 constancy=mod4 calib=1 GRH=1
isoUsed=0`, EXIT:0 (`halving_t10_prod_v6_n1340_20261220.log`,
START 10:17:21Z, Np=ceil10(48+1271+15)=1340 off the diag Lmax),
export `stoll_q_t10_export.json`, and Q-verifier
`RESULT stoll_q_verifier t=10 s=2 rankSigma=2 cond2=1 claimed=1
excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0
(`stoll_q_t10_verify.log`). The disqualifying token travels in
the same sentence, per the rejudge3 rule: **GRH=1** — the t10
Selmer ambient is GRH-conditional (certify owed), so this is a
GRH-labelled finite row, not an unconditional t10 closure.

This is exactly rejudge3 §4's pre-registered up-trigger ("t10
prod cond2=1 + Q-verifier ok, +~1–2, first GRH-labelled prod
row"), scored at +1.5, mid-band. What it earns beyond the diag's
+1 already counted: prod ≠ diag — the row is now quotable at
production strength (trust floor T=48, loss budget 1292, stable
across the 1340/1350 pair, verifier-consistent), and the
export→diag→prod sequence has now run end-to-end once past t8
in minutes-scale wall time. Cond2 prod count at t≥9 goes
0-for-9 → 1-for-9 (t9 blocked on cond1, §1.3; t11 diag in
flight, not counted). Capped at mid-band, not top: s=2 is the
easiest shape in the remaining family, the GRH label is
unchanged, and one row does not retire per-curve risk at
s=4–11. Closes nothing by itself: not t10 unconditionally, not
Branch A, not H2.

### 1.2 t11 full-basis cond1=1 — hazard-rate evidence (+~0.5)

Landed: `RESULT t11_selmer schemaVersion=2 rank=22 kerDim=4
threshold=8 slack=4 kerDimUpper=4 gate=PASS_threshold Md0ok=1
kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=23/23 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []]`, EXIT:0 (`pari_20261220_t11_selmer_v3.log`),
with `sigmaFast rankAug=23/23 … kerSigmaDim=0 cond1=1` at
**s=4=kerDim** (verifier notes `sigmaCols=4 kerDim=4 s=4`, PASS
0 errors / 2 warnings, VERIFY_EXIT:0, `t11_v3_verify.log`).
Disqualifying tokens: **GRH-conditional** (certifyMode=0,
clgp trivial but uncertified) and quadpair/divpoly witnesses
exporter-asserted per the verifier warning. Toy/calib EXIT:0
(`halving_t11_calib_v6_20261220.log`, calib=1) and a diagnostic
tree at N=2100 launched 10:23:02Z
(`halving_t11_diag_v6_n2100_20261220.log`, no RESULT at writing)
— **not counted**; diag credit, if it lands, belongs to the next
sheet under the same cap logic as t10's diag.

Credit is small by design. Rejudge3 §4 pre-registered
"cond1=true full-basis exports at t11/t12 (hazard-rate evidence,
small each)", and `cond1_hazard_screen.md` ranked t11 the
**lowest**-hazard of the seven then-unmeasured curves (s=4, the
t9 shape, but clgp trivial where t9's is order 2 — the screen's
only observed discriminator). A pass where a pass was most
expected is weak evidence about t12 (s=7) and t18 (s=11), which
remain the exposure. What it does earn: the full-basis base rate
moves 8 pass / 1 fail → 9/1, the unmeasured set shrinks
7 → 6 (t12, t14–t18), t11 halving is unblocked (slack 4, the
healthiest margin in Branch A), and the clgp-discriminator
hypothesis survives its first out-of-sample test — consistent
with t9 being a class-group-fed extra direction rather than a
generic failure mode. That last point is worth as much as the
row itself, but n=1 positive still; +0.5, no more.

### 1.3 t9 cond1 genuine — artefact refund cancelled, rescue priced (−~3)

Landed: `t9_cond1_adjudication.md` verdict **genuine**. The
2026-12-19 cond1=1 was void, not contradicted: that run
restricted σ to ⟨d0⟩ (s=1), so cond1 tested only σ(d0)≠0; the v3
run at s=4=kerDim finds ker σ = ⟨v⟩, v=(1,0,1,1) ∉
{0, d0Coords=(1,0,0,1)}, σ(d0)≠0. Basis, test-row, exporter, and
script-drift artefact hypotheses are each ruled out (identical
M/ker hashes across runs, σ body byte-identical, caller Bmat the
sole σ-relevant diff, F2 recomputation from JSON agrees,
verifier hard-checks s=kerDim). Standing caveats unchanged and
travelling: **GRH-conditional ambient** (clgp order 2, certify
EXIT:124 on record) and B2a/S1a pairing identification; the
adjudication's test B (independent nfhilbert pair-check, 38
calls, cap 300s) is still owed and would upgrade pairing values,
never the GRH label. Stale cond1=1 shorthand in three downstream
sheets is flagged for strike on next docs fold-in (not edited
here). t9 halving/cond2 stays blocked off this export at every N.

Scoring: rejudge3 §4 pre-registered "t9 cond1=0 adjudicated
genuine with no cheap Γ class (−~3–5, new workstream)". Charged
at −3, the low end, because the second landing,
`t9_enlarged_gamma_plan.md`, prices the rescue rather than
leaving it open-ended: exactly one extra class suffices and the
target is exactly 2 of the 14 classes outside span{d0}
(coords(D1) ∈ {v, v+d0Coords}); both targets are pure-unit
supported (a0..a8, no S-prime generators), giving cheap sieve
conditions; cond2's RHS is unchanged (σ(v)=0), though Y must be
recomputed over 4 Γ/2Γ cosets and the halving driver/verifier
need generalisation (no D1 input today — real cost, priced in
the plan); Coleman annihilator dim drops g−1=7 → g−2=6, still
well above classical rank-4 Chabauty. Crucially the search has
two success exits: target hit → enlarged-Γ Stoll; off-target hit
→ finite-index + Coleman true-Ann. Why not less than −3: no
class is found, existence is not guaranteed (if r=2 and the
image misses v, no D1 exists at any height and enlarged-Γ Stoll
is dead for t9 — the fallback then carries the whole curve),
the driver generalisation is unbuilt, and this is unambiguously
a new workstream on the critical path where rejudge3 still had
~60% artefact odds. Why not −5: the kerDim≤threshold bound
(4 ≤ 6, slack 2) is untouched, the target set is small and
exactly characterised, and §1.2's t11 pass plus the hazard
screen support t9-specific (clgp order 2) rather than
route-level failure. The rejudge3 artefact-refund branch
(restore ~81–82%/~54–55%) is cancelled, not deferred.

Net: +1.5 + 0.5 − 3 = −1 on both numbers. LTS moves in lockstep
again: t10 prod is packaging-consumable in shape but GRH-labelled
like every t≥9 row, t11 cond1 is a gate pass not a row, and t9's
new workstream adds LTS surface (driver generalisation, extra
log) roughly in proportion to its unconditional cost — no
LTS-specific premium/discount this round.

## 2. What did not move (explicit non-moves)

- t11 diag/prod cond2: diag in flight at N=2100, no RESULT —
  no credit taken; do not move again for the calib/toy.
- GRH removal t9–t18/C13/C19: untouched; all three landings are
  GRH-conditional and change no label. Certify timeouts stand.
  (t11 clgp trivial is uncertified-trivial, not a removal.)
- Coleman beyond t8 p3 Stage-1: unchanged (no t6 row, no
  promotion/true-Ann/Lean instantiation; t9 Coleman is a priced
  fallback, not a landed row).
- Theory identification B1/B2/C1/C2 + S1a/S1b/S1c, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1/
  kerDimUpper=7, t16/t17 iso rows, t5 LMAX 851-vs-854: unchanged.
- Cond1 at t12/t14–t18: still unmeasured at full basis (their
  2026-12-19 cond1=1 lines are the void s=1 form). t11's pass
  does not transfer.
- t9 pair-check test B, D1 search, driver generalisation: priced
  / specified, none landed.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution (new, top).** A known-blocked curve
   with a priced but unexecuted rescue: D1 existence depends on
   unknown rank/image (r ∈ {2,4} under fake=true + parity),
   search + driver/verifier generalisation unbuilt. This is now
   a schedule-and-existence risk, not a hazard rate.
2. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened (9/1 base rate, t11 pass, clgp discriminator
   surviving) but t12 s=7 and t18 s=11 are beyond all measured
   precedent except C19 s=6, and t16/t17 iso rows are epistemic
   hazard a computed pass would not retire. A second genuine
   cond1=0 is still a route-level event (−~4+).
3. **Cond2 rollout completion.** First prod row landed (t10);
   8 curves remain, each its own export→diag→prod on one
   heavy-CAS slot, s up to 11 untested at tree level.
4. **GRH removal past t8.** δ≤slack at ~11 curves where certify
   timed out; nothing landed.
5. **Theory identification (B1/B2/C1/C2, S1*) + Coleman
   promotion/assembly + LTS packaging volume.** Finite rows
   still not consumed by the main proof; caps LTS hardest —
   hence ~51%, not ~78%.

## 4. Next estimate moves (pre-registered)

Up: t11 diag cond2=1 (small, diag cap as t10) then t11 prod
cond2=1 + Q-verifier ok (+~1, second prod row, first at s=4);
t9 pair-check test B PASS (small — removes Gram-bug tail, GRH
label stays); t9 D1 target hit (coords ∈ {v, v+d0Coords},
+~2–3, rescue existence retired) or off-target class +
finite-index route priced as executable (+~1–2); cond1=true at
t12 s=7 (+~1, strongest hazard evidence available); t6 Coleman
row PASS; any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged.
Down: t9 search exhaustion with no class at searched height
(−~2–3, existence doubt compounds; exhaustion is evidence,
never proof); cond1=0 at a second curve (−~4+, route-level);
t11 prod genuine cond2 failure (not EXIT:4 guard refusal);
δ>slack at a large-t curve; [269] audit failing; pair-check
test B failure (Σ withdrawn, t9 σ claims void either way,
−~2 and re-export queue jumps).
Not moves: t10 prod re-quoted, t11 diag quoted as prod, more
exports without an s=kerDim cond1 reading, toys/calibrations,
verifier PASSes on counted rows, pricing/spec sheets (incl.
`t9_enlarged_gamma_plan.md` and `cond1_hazard_screen.md`
themselves beyond what §1 already charges/credits), docs
fold-in, striking the stale t9 cond1=1 shorthand.

## Friction footer

- Trouble: three landings in ~6 minutes pulling both ways, and
  the t11 diag launched (02:23) while this sheet was being
  written — its log already shows preflight s=4/kerSigmaDim=0,
  which is PASS-shaped but is not a RESULT. Scoring required
  holding the line at "in flight, not counted" against a log
  that looks like progress. Also: t9's verdict and its rescue
  plan landed as separate sheets with opposite signs; pricing
  either alone would have mis-stated the move by ~2 points.
- Guessed: −3 for t9 genuine (low end of the pre-registered
  −3–5, on the strength of the plan's two success exits — but
  the r=2-misses-v branch probability is unmeasured, so this is
  judgement, not arithmetic); +0.5 for t11 (lowest-hazard curve
  passing is weak evidence; the clgp-discriminator survival is
  doing half the work); that LTS again moves in lockstep despite
  t9 adding driver-generalisation surface.
- Rule: estimate sheets state prior number + what it counted +
  pre-registered triggers, and score landings against those
  triggers before inventing new ones (worked again: t10 prod
  +1.5 inside its +1–2 band, t9 genuine inside −3–5, t11 small
  as registered). Kept from rejudge3: every RESULT quoted
  carries its disqualifying token in the same sentence (GRH=1,
  s=4=kerDim, diag≠prod). New: when a verdict and its rescue
  plan land in the same window, price them as one net move with
  both signs shown — never let the plan's existence silently
  refund the verdict, nor the verdict erase the plan.
