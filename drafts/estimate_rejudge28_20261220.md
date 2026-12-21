# H2 estimate re-judge 28 — 2026-12-20 (swarm64 10/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge27_20261220.md` at **~84%
unconditional (78–88%) / ~57% LTS-submittable (52–61%)**,
scored ~84.25/~56.75.

## New since rejudge27

Verbatim live-status heading (`drafts/status_2217.md`,
swarm63 fold):

> # Status 2026-12-20 08:15 PST (swarm63) — H2 open; balloon deflated, MemAvailable 6146MiB, memory gate PASS (snapshot at launch reading, not a permanent platform fix); C7 GS control retry3 shave=0 EXIT:0 with 24 calibration lines, re-pin script sha256 dd825554…; C13 GS retry1 EXIT:124 cap600, zero calibration lines, first nfhilbert >600s, Route A undecided (NOT shave=0/1); φ Lean check OOM EXIT:-9, zero checked bytes still (emitted≠checked, no φ/t10/δ/GRH claim moves); δ_class still unbounded everywhere, any eventual GS bound conditional on unproved 2-tower finiteness in the same sentence; estimate rejudge27 ~84%/~57% (judgement); GRH labels unchanged

Items priced below: (1) **control PASS under a deflated
balloon**; (2) **C13 GS timeout, first `nfhilbert` >600 s**;
(3) **C19 Slot V expected shape** (retry1 RESULT postdates
the heading); (4) **φ Lean OOM, zero checked bytes**;
(5) **forced-sign flag on the GS sign gate**
(`drafts/gs_g1a_redesign.md` §6, also postdates the
heading). No δ_class bound landed; no GRH label moves;
δ_class still unbounded at all eleven GRH-conditional
curves, any eventual GS bound conditional on unproved
2-tower finiteness in the same sentence.

## Headline (judgement)

- **~83% unconditional** (range 76–88%), scored ~83.25 —
  **−1.0 scored** on rejudge27.
- **~56% LTS-submittable** (range 50–61%), scored ~56.25 —
  **−0.5 scored**.

Breakdown: gate-pass + control PASS **+0.25/0**; C13
timeout / G1a redesign forced **−0.25/0**; C19 Slot V
**+0.25/0**; φ OOM **−0.5/−0.25**; forced-sign flag
**−0.75/−0.25**. Range low ends drop 78→76 / 52→50: two
independent front-of-queue routes (GS shave semantics, φ
transcription check) now each need a redesign/adjudication
before they can pay, widening the downside tail; the top
does not move because no mathematics got worse — the sign
corollary, if it holds, was always true, and the φ bytes
were never checked. Scored ledger vs the rejudge12 baseline
(82.5/55.0) is now +0.75/+1.25. This is deliberately not
"unchanged": control + Slot V are real but small, and they
do not offset a predetermined-shave flag plus an OOM that
revokes rejudge27 §1's emit credit.

## 1. Balloon deflated, control retry3 PASS: +0.25/0

What landed, exactly: launch avail 6275 MiB, balloon
256 MiB, memGate pass (≥2560 MiB) in
`drafts/pari_20261220_c7_gs_control_retry3.log`; 24 G1a
calibration calls all lhs=rhs (16–397 ms), G1b
`alpha0=-3 three_property_ok=1`, G2 rankA=7 rankAug=8
solvable=0, `RESULT c7_gs_shaving_control shave=0
reason=u0-not-in-span`, EXIT:0. This discharges the
heartbeat-edit re-owed control and re-pins the script
(dd825554… for C13 mode).

Why +0.25, and why no more: rejudge27 §5 pre-registered
+0.25 for "fork resolved *and* a slot survived it" — that
predicate occurred, albeit by balloon deflation rather
than Jason's B/D pick, so half of §2's −0.5 is refunded.
Not more: the heading itself says snapshot, not platform
fix; gates are unchanged and re-read every launch; control
validates the pipeline at C7 (deg 13, e=13) only and, per
§2, priced nothing at C13. LTS +0: no submittable bytes,
and the φ slot that the same window might have served
OOM'd (§4). The remaining −0.25 of rejudge27 §2 stays
charged until a δ_class-bearing slot actually runs under
a non-snapshot gate.

## 2. C13 GS timeout: −0.25/0

What landed, exactly
(`drafts/pari_20261220_c13_gs_shaving_retry1.log`):
avail 6146 MiB, memGate pass, G−1/G0 clean
(rankV=32, clgpOrder=1, fu=12 at total_ms=1577), then
zero calibration lines and EXIT:124 at cap600 — the first
G1a `nfhilbert` at e=25/deg 25 did not return in ~598 s,
with 41 more calls queued. Decided as a timeout, not
OOM, not shave=0/1, Route A undecided; δ_class unbounded.

Why −0.25: this is rejudge27 §5's pre-registered "G1a
per-call price >~120 s forcing calibration redesign"
clause, at its stated price. Not the −0.5 silent-death
clause (wrapper wrote EXIT:124, cause named) and not the
−0.5 decided-shave=0 clause (no RESULT). The redesign
sheet (`drafts/gs_g1a_redesign.md`: norm-image gram +
fresh coords + reciprocity-from-signs, zero `nfhilbert`,
expected G1a' ~32 s, strictly stronger pinning) is design
only and priced 0 as a class — but it converts "mandatory
redesign" from an open problem into a writer slot, which
is why the timeout does not cost more. Charged here is
only the redesign/slot loss; the semantic damage found
*by* the redesign is §5, not stacked twice for one slot.

## 3. C19 Slot V expected shape: +0.25/0

What landed, exactly
(`drafts/pari_20261220_c19_sgen_valuations_retry1.log`):
`RESULT c19_valuations rankV=33 kerVdim=19 permBlock=1
unitValsZero=1 decPinned=1`, EXIT:0 — the pre-registered
expected shape, S-unit identification discharged at C19,
GS-mirror precondition met. (Retry1 because attempt 1 died
on single-`\` comment lines, EXIT:0 with no RESULT; the
launch card `drafts/c19_slotv_launch_card.md` now exists.)

Why +0.25: rejudge27 §5 pre-registered "C19 Slot V
expected shape +~0.25"; pay it at par. Ceilings: this is
a precondition, not a δ_class bound (B = 9 /
kerDimUpper = 7, GS still owed, any eventual bound
conditional on unproved 2-tower finiteness in the same
sentence), and §5's sign corollary applies to the C19
mirror (t=19 odd) before its GS design inherits the
script — so the precondition's value is discounted there,
not here. LTS +0: CAS precondition, no submittable bytes.

## 4. φ Lean OOM: −0.5/−0.25

What landed, exactly
(`drafts/check_20261220_phi_t10_bridge.log`): emitted
bytes sha256 9d857cb2…, gate PASS at avail_kb=349824
(≥300 MiB), wall_s=73.04, peak_rss_kb=6014260 (~5.7 GiB),
EXIT:-9. Zero checked bytes; emitted ≠ checked ≠
submittable, unchanged. The log does not localise the
kill to a theorem; `drafts/phi_lean_oom_redesign.md`
(split `rows_ok` per row, deg-17 row isolated, cheap-first
ordering, ≥2 GiB launch gate until peak <1 GiB measured)
is design only, priced 0.

Why −0.5/−0.25: rejudge27 §5 pre-registered "φ Lean
EXIT≠0 / fuel exhaustion / axiom red flag −~0.5 (revokes
§1 and reopens transcription route)" — EXIT:-9 is that
predicate, so §1's +0.25 emit credit is revoked and a
further −0.25 charged for the reopened route (whole-
structure `decide +kernel` is now a demonstrated defect
class, peak ~5.7 GiB is at the LTS CI ceiling with no
margin, and the 300 MiB gate is proved meaningless as a
fit test). LTS −0.25 scored: φ was the transcription
template for the remaining curves; until a split file
checks with measured peak, no φ bytes are quotable toward
submittable. Not −1: nothing false-passed, the emitted
bytes and `--check` reproducibility stand, the redesign
has a concrete localisation plan, and the kill decides
nothing about correctness of the monicPoly/combo-form
fixes.

## 5. Forced-sign flag: −0.75/−0.25

What landed, exactly: a design-sheet corollary, not a
RESULT (`drafts/gs_g1a_redesign.md` §6). The reciprocity
leg applied to (α, a13) forces sign(α)<0 for any α with
coord_P2(α)=u0 and (α) a square ideal, because
P2=(a13) is principal with negative generator; conditions
(i)+(ii)+(iii) of the exec sheet are mutually inconsistent
at t odd. Under current RESULT semantics C13 is shave=0
on both G2 branches (u0-not-in-span, or reason=sign with
G4 unreachable) — the slot as specified cannot certify
(★), the C7 control cannot discriminate the sign branch,
and the same applies to the C19 mirror. Main adjudication
owed before the redesigned slot is spent: (a) run anyway
for membership/narrow datum, (b) re-derive the candidate
line/sign condition first (Route A possibly dead a
priori; effort to Route B / certify), or (c) both.

Why −0.75/−0.25, the largest single move here: if the
corollary holds, the two front-of-queue δ_class slots
(C13, C19) cannot pay as specified, and the first-δ_class
+~0.5 clause moves from "next slot" to "after
adjudication + possible re-derivation" — that is worse
than one lost slot. Not −1.5+: it is unadjudicated
(design-sheet math, however clean), the narrow-datum and
re-derived-line branches may still pay something, other
curves/Route B/certify/immunity paths remain staffed,
and no proved δ_class^hi > B or cond1=0 has landed.
LTS −0.25: GRH removal is the LTS-critical path and its
front queue just got longer. Pre-registered continuation:
adjudication confirms Route A dead a priori with no
replacement line **−~0.5 further**; adjudication finds a
paying line/condition (sign gate was mis-specified, slot
can certify) **+~0.5 refund**; a sign-branch RESULT
quoted as a near-miss, or another cap600 spent
rediscovering predetermined shave=0, is a ceiling-drop
**−~0.25**.

## 6. Caps (why not higher), binding order

1. **δ_class unbounded everywhere; GS semantics under
   adjudication.** Sole GRH defect. Control validated,
   C19 Slot V landed, but C13/C19 shave as specified is
   flagged predetermined (§5), G1a redesign writer slot
   owed (§2), finiteness hypothesis permanent-on-current-
   knowledge, budgets B = 2 at t9/t12, still no δ_class
   RESULT anywhere.
2. **φ transcription unchecked.** OOM (§4); split redesign
   + bisection + acceptance gate (Lean + axioms + binding
   mutations) owed before any φ credit re-arms.
3. **t9 rescue execution.** Unchanged (paircheck owed).
4. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision.
5. **Cond1 hazard (t16/t17 iso).** Unchanged.
6. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest. B1/B2/C1/C2 + S1*, t8 promotion owed
   (+0.25/+0.25 armed), C19 ortho re-export owed.

## 7. Next estimate moves (pre-registered)

Up: sign adjudication finds paying line **+~0.5** (§5);
redesigned G1a' control + C13 membership decided (either
branch, honestly labelled) +~0.25; first δ_class RESULT
shave=1 (bound conditional on unproved 2-tower
finiteness, hypothesis in-sentence) **+~0.5**; each
further curve δ_class^hi ≤ B +~0.25; δ_class = 0 outright
+~0.75; φ split file Lean EXIT:0 + axioms clean + binding
mutations rejected, peak measured <2 GiB **+0.5/+0.5**
(re-arms §4 in full, LTS included only then); t8 promotion
**+0.25/+0.25**; t15 fork resolved + diag verifier ok=1
(+~0.5); t16 (1,1) both halves (+~0.5); B1/B2/C1/C2 any
one discharged; t9 D1 hit (+~2–3).
Down: sign adjudication kills Route A with no replacement
**−~0.5** (§5); redesigned slot defect-stops on
gram/reciprocity mismatch −~0.25; second φ OOM after split
/ deg-17 row alone >2 GiB −~0.5; δ_class^hi > B proved at
t9/t12 −~1 each; t15 EXIT:4 at raised N −~0.75; t16/t17
cond1=0 −~2–3 each; balloon re-inflates and gates freeze
slots through another full swarm cycle −~0.5 (rejudge27
§2's remaining charge comes due); ceiling-drop (control
quoted as C13/φ result, Slot V quoted as δ_class bound,
sign-branch RESULT as near-miss, GS number without
finiteness hypothesis) corrected only after propagation
−~0.25 LTS. Not moves: further design/launch-card sheets
alone; docs fold-in; gate PASS snapshots; script-bug
retries landing the pre-registered shape (C19 retry1 was
paid for the RESULT, not the retry).

## Friction footer

- Trouble: the brief's five items span two folds — the
  verbatim heading covers control/C13/φ but predates C19
  Slot V retry1 and the sign flag, so quoting it alone
  would understate both the best and worst news. Also
  "sign flag" is unnamed in any status heading; it lives
  only in `gs_g1a_redesign.md` §6. Rule: briefs should
  date-stamp items that postdate the quoted heading and
  name the file/section for flags no heading carries.
- Kept/working: pre-registered clauses adjudicated
  cleanly four times (control refund, G1a-redesign price,
  Slot V credit, φ EXIT≠0 revocation all at stated
  prices); refuse/RESULT discipline meant every failure
  here is quotable at exact strength (EXIT:124 named,
  EXIT:-9 with peak RSS, EXIT:0-without-RESULT caught at
  C19 attempt 1 and not misread).
- Guessed: −0.75/−0.25 for the sign flag (no
  pre-registered number for a predetermined-branch
  corollary; sized above one lost slot because two queue
  heads are affected, below a dead route because
  adjudication is pending and branches remain); LTS
  splits on §4/§5 (−0.25 each) by analogy to rejudge27 §2.
- Rule: kept from rejudge3–27 — prior number + counted
  scope + pre-registered triggers up front, ceilings
  in-sentence, price the predicate not the token,
  overlapping down-clauses never stack (timeout charged
  for redesign cost, sign flag for semantics, one slot
  not charged twice), emitted ≠ checked ≠ submittable.
  New: a reciprocity-forced/predetermined branch found on
  paper is priced when found, not when the slot confirms
  it — and refunded only by an adjudication that finds a
  paying line, not by running the slot anyway.
