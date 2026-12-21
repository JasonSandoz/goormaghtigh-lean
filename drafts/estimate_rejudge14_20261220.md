# H2 estimate re-judge 14 — 2026-12-20 (swarm39 10/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge13_20261220.md`
at **~82% unconditional (78–86%) / ~54% LTS-submittable
(50–59%)**, scored ~82.0/~54.5, which pre-registered (§4,
Down): "a third silent death, now under main-held execution
(−~0.75: mitigation failed, cause unknown again, and the
rollout's scheduling model breaks)". This sheet prices that
landing with a cause distinction: **t12 diag retry2, IN-RUN
main-held, was killed by a runtime restart ~12:29Z — not by
parent-run-end reaping and not cause-unknown — after completing
the first tree to depth 4; retry3 relaunched main-held
12:29:53Z**. No t12 RESULT, t11-prod, veto, iso, GRH-removal,
Coleman, theory, or assembly landing is counted here.

## Headline

- **~82% unconditional** (range 77–86%), scored ~81.75.
- **~54% LTS-submittable** (range 49–59%), scored ~54.25.

Net −~0.25/−~0.25 on 82.0/54.5, in two separately priced
parts: **−~0.5 process** for the restart death (§1: the
pre-registered −0.75 does not fire in full, because two of its
three stated grounds fail on the facts; it does not discount
to −0.25 either, because the slot waste is the largest yet and
no launch mode survives a restart) **+ ~0.25 information** for
the completed first tree (§2: half the withheld +0.5 RESULT
tranche paid early, the rest still gated on retry3
RESULT+verifier). Both headlines hold by rounding; both scored
values fell. Floor −1/−1 (restart cadence is an unmeasured
left tail, §1); ceiling unchanged (information up, process
down, cancel at the top).

## 1. Process: restart death (−~0.5, not −0.75, not −0.25)

Landed (as an event, not a result): t12 diag v7 N=5700 retry2,
START 2026-12-20T12:11:32Z IN-RUN main-held, cap1800,
gp-timeout600, GRH-conditional diag-not-prod, pinned shas
(driver `5aacec3d…21a7f9`), launch avail=337Mi
(`drafts/halving_t12_diag_v7_n5700_retry2_20261220.log`).
Last write 12:28:53Z, mid-stability-tree (N=5710) depth 1;
**no RESULT, no EXIT, no FAIL**, no t12 export. Retry3's header
records the cause (`drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`,
START 12:29:53Z): "retry2 IN-RUN killed by runtime restart
~12:29Z mid-stability-tree depth1 no_RESULT_no_EXIT, first
tree depth4 loss_max_seen1896 partial-not-Lmax", same pinned
shas, cap1800, gp-timeout600. The restart attribution is
corroborated independently of the header's assertion: retry3
launch memory avail=1.9Gi, swap 0B/1.0Gi, used 5.9Gi, against
retry2's avail=337Mi, swap 335Mi used, used 7.5Gi — a memory
reset no ordinary process death produces.

Why the pre-registered −0.75 does not fire in full. The clause
priced a conjunction, and its parenthetical named the grounds:
mitigation failed + cause unknown again + scheduling model
breaks. On the facts: (a) **Mitigation did not fail at what it
mitigated.** Main-held execution survived 17m21s
(12:11:32Z→12:28:53Z last write), against detached lifetimes
of 6m50s (attempt 1) and 2m34s (retry1), and carried the job
through the full first tree into the stability tree — the
parent-run-end reaping path that killed attempts 1–2 is, on
this evidence, actually closed by main-held launch. (b) **Cause
is known**, and known to be exogenous to launch mode: a
runtime restart kills detached and main-held alike, so this
death is near-zero evidence about which launch mode to use,
whereas the −0.75 was priced as evidence the chosen mode does
not work. Charging it in full would price the token ("third
silent death") over the predicate the ledger actually
registered. (c) **Scheduling model breaks — partially, in a
transformed way.** That component does fire: there is now no
known execution mode that survives a restart, the diag is not
checkpointed/resumable, and exposure grows with job duration,
so the larger remaining jobs (t14–t18/C13/C19 diag+prod,
larger s, larger N) carry strictly more restart risk per run
than t12 did.

Why not −0.25 either. (a) **Slot waste is the largest yet:**
17m21s of the one-heavy-CAS serial slot for zero RESULT,
against ~9m24s across both detached deaths; t12 has now
consumed ~26m45s of compute over 11:59:48Z→12:29:53Z elapsed
for no measurement quotable downstream (cap #2 is volume-bound;
this is the binding currency). (b) **Restart cadence is
unmeasured.** One restart in the observed window is consistent
with both "rare platform event, negligible expected tax" and
"restarts every few hours, every 20–30min job carries material
death probability and the rollout's expected slot cost
multiplies". A single observation cannot separate those; −0.5
is the midpoint charge and §5 pre-registers the frequency test
that resolves it. (c) The offsets are real but capped, and are
already spent inside −0.5 rather than credited again: retry3
relaunched ~60s after retry2's last write (relaunch latency is
not the problem), and post-restart memory headroom
(avail 1.9Gi, swap 0) temporarily removes the thin-headroom
constraint that bound at 337–341Mi — temporarily, because
swarm relaunch re-consumes it; it is not a structural fix and
earns no separate +. LTS takes the same −0.5: a submittable
artefact needs runs that survive to EXIT, under whichever
failure mode.

## 2. Information: first tree complete (+~0.25, half-tranche)

Retry2's log is censored — no RESULT, no Lmax, nothing
inheritable by t14's N or t12's prod forecast
(`drafts/t12_retry2_closeout_exact.md` §4) — but it is not
information-free, and it differs qualitatively from the
depth≤1 partials rejudge12/13 correctly priced at zero. The
first tree (N=5700) ran to **depth 4 across all reps**
(241 NODE lines total; depth reset to the N=5710 stability
tree at line 149), with loss_max_seen=1896 at the terminal
rep32/depth4 node, per-depth maxima 116/875/1464/1876/1896 —
against loss_budget=5644, i.e. ~3748 bits of headroom at the
deepest node seen. The stability tree then reproduced depth
0–1 exactly (identical losses and pairing vectors, min_abs_prec
shifted +10) until the restart. What remains uncertain about
t12 diag is now operational (another death, cap1800, verifier
on the export), not mathematical conditioning: the EXIT:4
saturated outcome at N=5700, live when only depth≤1 losses
≤674 were seen, is on this evidence remote — formally still
armed until a RESULT lands (§5), but no longer a plausible
branch. That de-risking is worth half the withheld +0.5
"t12 diag RESULT with finite Lmax + verifier ok=1" tranche,
paid early and deducted from it: retry3 RESULT+verifier now
pays the remaining +~0.25, not +0.5 again (§5). 1896 itself is
**partial-not-Lmax** (retry3 header's token, kept): it is not
quoted as an Lmax, does not set t14 N_final or a t12 prod Np,
and carries GRH-conditional diag-not-prod tokens in every
sentence that mentions it. A reader who holds the
rejudge12/13 line that no censored log moves the estimate
charges net −0.5, scored 81.5/54.0, headlines 82/54 — same
headlines, lower scored values; the disagreement is over
whether a completed first tree is evidence, and this sheet
judges that it is.

## 3. What did not move (explicit non-moves)

- t12 cond2/Lmax: still unmeasured after four launches. No
  RESULT, no export, no verifier verdict; cond2 claim still
  gated on retry3 closeout in full. First-tree completion
  closes neither t12, Branch A, nor H2.
- Verifier ok=1 on t6/t8/t10/t11-diag exports: stands; t10/
  t11-diag remain GRH-conditional, t11 diag-only, no cond2
  row/prod/PASS. Neither death reopens it.
- t11 veto lift / prod, cond2 rollout t14–t18/C13/C19,
  t16/t17 iso discharge (withheld +0.25 each), t9 rescue,
  GRH removal past t8 (t18 slack=4 binding), Coleman beyond
  t8, theory B1/B2/C1/C2 + S1*, assembly wiring/pronic/
  curve_B, C13 [269], C19 isoUsed=1: all untouched.

## 4. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** Mechanism confirmed
   (t11), first-tree t12 conditioning now de-risked (§2); what
   remains is volume — per-curve diag → prod at t11–t18/
   C13/C19 — under a two-mode operational tax: detached heavy
   jobs die at parent run end (2/2, mitigated by main-held),
   and no launch mode survives a runtime restart (1/1
   main-held), with no checkpoint/resume and unmeasured
   restart cadence. This cap absorbed the −0.5 and gained
   the +0.25.
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding. Unchanged.
5. **Theory + Coleman + LTS packaging.** B1/B2/C1/C2, Coleman
   true-annihilator assembly, packaging. Still caps LTS
   hardest — hence ~54%, not ~82%.

## 5. Next estimate moves (pre-registered)

Up: t12 diag retry3 (main-held, pinned sha) RESULT EXIT:0
with finite measured Lmax and verifier ok=1 on its export
(+~0.25, the unpaid half of the tranche §2 split; +~0.25 more
if measured Lmax leaves ≥500 bits headroom at N=5700, i.e.
Lmax ≤5144 — likely on §2's evidence, counted only when
measured; +~0.25 clawback of rejudge13's −0.5, main-held
surviving to EXIT being the mitigation proven — the restart
−0.5 of §1 is not clawed back by a clean run, only by a
restart-surviving mode); checkpoint/resume or any launch mode
proven to survive a runtime restart with RESULT/EXIT on
record (+~0.25); t11 prod EXIT:0 verifier PASS (+~0.75–1,
GRH label attached); veto lift taken (+~0.25); t16/t17 iso
discharge (+0.25 each); t9 pair-check B PASS (small), D1 hit
(+~2–3); any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged. Down: retry3 silent death **by a second runtime
restart within ~hours of the first** (−~1.0: cadence is high,
expected slot cost of every remaining heavy job reprices —
this supersedes, not stacks with, the −0.75 clause); retry3
silent death main-held with cause unknown or parent-run-end
(−~0.75: the rejudge13 clause fires in full, mitigation
failed as originally meant); retry3 hitting cap1800/
gp-timeout600 with no RESULT (−~0.25, volume worse than the
pace retry2 set, distinct from death); t12 diag EXIT:4
saturated at N=5700 (−~0.75, clause still armed — now
implausible per §2, and if it fires despite the completed
first tree that is a model break to be re-priced then, not
pre-charged now); t11 prod EXIT:4 or constancy split (−~1);
veto lift deferred across further swarms (−~0.5); t16/t17
cond1=0 on re-reading (−~2–3 each); t9 exhaustion (−~2–3);
δ>slack at t18 (−~1). Not moves: 1896 quoted as Lmax or fed
into t14 N_final / t12 prod Np; any dead log quoted as "t12
failed"; retry3 "running" quoted as progress; post-restart
avail=1.9Gi quoted as a structural memory fix; verifier ok=1
re-quoted without diag/GRH tokens; pricing/spec sheets
themselves.

## Friction footer

- Trouble: discounting a pre-registered −0.75 to −0.5 on a
  cause distinction is exactly the move a ledger exists to
  prevent — every future death will arrive with a story. The
  defence is narrow and stated in §1: the clause's own
  parenthetical specified its grounds, two of three fail on
  corroborated facts (17m21s main-held survival; memory-reset
  evidence for restart), and the discount is to the recurrence
  price, not to zero. If the next death also gets discounted,
  the pre-registration discipline is broken and §5's
  cause-split down-clauses are the guard: unknown-cause and
  second-restart deaths are priced *above* −0.75 in one case
  and at it in the other, in advance.
- Trouble: paying +0.25 on a censored log breaks the
  rejudge12/13 "partial losses price nothing" line. Kept
  distinct by depth/completeness (full first tree, terminal
  node, stability reproduction) rather than by loss size, and
  deducted from the RESULT tranche so it cannot be paid
  twice; sensitivity for a reader who rejects it is stated
  in §2 (net −0.5, same headlines).
- Trouble: restart cause rests on retry3's header plus memory
  corroboration; no independent runtime log is cited in
  drafts/. If the attribution is wrong and retry2 died
  cause-unknown under main-held, §1's price should have been
  the full −0.75 (net −0.5 with §2, scored 81.5/54.0).
  Rule candidate: death provenance in a retry header cites
  its evidence (memory snapshot, process check, restart
  marker), not just its conclusion — retry3's header plus
  its free(1) block accidentally did this; make it deliberate.
- Guessed: −0.5 gross process (midpoint between recurrence
  price and full clause, driven by unmeasured cadence);
  +0.25 half-tranche split; floor −1/ceiling 0; second-restart
  window "~hours" and its −1.0.
- Rule: kept from rejudge3–13 — prior number + counted scope
  + pre-registered triggers up front, disqualifying tokens
  in-sentence, price the predicate not the token. New:
  pre-registered down-clauses state their grounds in the
  parenthetical (rejudge13 did; it is what made this cause
  distinction decidable rather than negotiable), and every
  heavy-job death is priced by cause class — parent-end /
  restart / unknown / timeout / EXIT-token — never as a bare
  death count.
