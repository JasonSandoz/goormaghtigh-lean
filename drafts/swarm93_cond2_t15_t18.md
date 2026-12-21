# swarm93 6/10 — cond2 t15/t16/t17/t18 state, wrappers/diag pricing, t15 fork

Date: 2026-12-21. Scope ONLY this file. No Lean/git/heavy/dispatch
run by author. No cap invention: every cap/N below is quoted from an
existing repo record; unrecorded = stated unrecorded / Jason decision.
Labels whole, ride every number: all four GRH-conditional
(certifyMode=0/certifyResult=0), cond1=1, Stage-1/halving not
true-Ann, δ_unit^hi=0, δ_class unbounded (rank needs ≤slack,
σ needs =0). EXIT:4 = precision exhaustion, EXIT:124 = wall;
neither is a cond2 failure. H2 OPEN; cond2 PASS alone closes no
curve/leaf/revision.

## 0. TL;DR

**No cond2 row has landed for any of t15/t16/t17/t18** (no diag
EXIT:0 with measured Lmax, no prod RESULT cond2=1, no Q-verifier
ok=1, no bridge row for any of the four). t15 diag ran and censored
(EXIT:4 at the N=6200 ceiling); t18 diag wrapper is armed at
DIAG_N=7500 but no banked RESULT/EXIT for it is in the repo;
t16/t17 cond2 is iso-gated (isoUsed=2) and no cond2 wrapper exists
for either — the live wrappers there are Selmer-v4 iso-discharge
dispatchers, a prerequisite, not cond2. Two wrapper defects to fix
before any t18 prod dispatch: prod-N formula underprices by 16 vs
every sheet, and its cap3600 is asserted in code where sheets say
prod cap is a Jason decision (§2).

## 1. Per-t state

| curve | s=kerDim / isoUsed / kerDimUpper / slack B / T | cond2 state (latest repo evidence) |
|---|---|---|
| t15 | 5 / 0 / 5 / 7 / 68 | subset diag reps16,32 N=6200 cap1800 **EXIT:4** (GHA 50850926820, banked `banked_20261221_t15b_50850926820.log`); pooled Lmax ≥6306 censored > budget 6132; no prod, no verifier, DISCARD absent (banked log:104 `export_DISCARD=absent`) |
| t16 | 3 / **2** / 5 / 8 / 72 | none; iso-gated. v3 rank53 kerDim3 thr13 sigma33/33 cond1=1. No halving at any N before iso discharge |
| t17 | 5 / **2** / 7 / 7 / 76 | none; iso-gated. v3 rank26 kerDim5 thr14 sigma35/35 cond1=1 |
| t18 | 11 / 0 / 11 / 4 / 80 | none; ungated, 2046 exclusions. v3 rank37 kerDim11 thr15 sigma37/37 cond1=1 isoUsed=0. Diag wrapper armed (below), no landed diag RESULT in repo |

Sources: `finish_t15_t18.md`, `next_t16_t18_cond2.md`,
`fold_t15b_exit4.md`, `now_t18.md`, STATUS 2026-12-21 09:11 fold.
Stale Ns banned (t16 7670, t17 8170, t18 8660, all cross-curve
anchoring — t15 falsified it). Own-Lmax pricing only:
Np = ceil10(T + Lmax_own + 15) per curve.

### t15 diag, now with banked extraction (supersedes swarm83/84 gap)

Banked log landed after swarm84's "unrecorded" check, so per-rep
numbers ARE now quotable from `banked_20261221_t15b_50850926820.log`:

- Toy PASS EXIT:0 (23.527s), calib PASS EXIT:0 (`y0=16 calib=1`,
  23.479s), tree EXIT:4, elapsed 303s, DISCARD absent.
- NODE max by rep: rep32 = 5620 (pairing/pairing_result/halve,
  depth2), rep16 = 3424 (halve/verify, depth2); deepest depth
  rep16 = rep32 = 2; top3 = [5620,5620,5620] (log:89-101).
- FAIL node is rep32 depth2 root/D0/D0 deg_a=14, loss 5620; its
  embedded diagnostics are therefore rep32-attributed in the banked
  log (log:87): deg_w=14 loss **6306** (`min_abs_prec=-106 < T=68`),
  deg_w=13 loss 5686. So **L32 ≥ 6306 censored** is now recorded,
  not inference (swarm83 §3 / swarm84 caveat discharged by banking).
- **L16 ≥ 3424 censored** (observed NODE max only): rep16's depth2
  half verified, but the tree aborted at rep32 depth2, so rep16
  deeper nodes were never exercised — 3424 is a lower bound, not a
  terminal L16, and does not prove a cheap per-class leg.
- Budget: N=6200, T=68 ⇒ 6132 usable; 6306 exceeds it by 174.
  Slope-scaled transfer corroborated, absolute-increment falsified
  (fold card pre-registration). True Lmax unmeasured above 6306;
  loss may grow with N.

## 2. Wrappers / diag pricing (as recorded; nothing dispatched here)

| lane | wrapper | chain / caps (frozen, quoted) | pricing / gate |
|---|---|---|---|
| t15 diag | `t15_b_gha_wrapper.py` (= `swarm80_t15b_wrapper.py`) | toy600 → calib600 → tree reps16,32 N=6200 cap1800, gp-timeout600, DISCARD, no verifier, no args | DONE, EXIT:4 (§1). EXIT:0 would not have authorised prod Np>6200 |
| t15 prod | none armed (`t15_prod_queue_template.md` only) | prod cap unrecorded as authorised: sheets price it as a second Jason decision, 1800 vs 2700–3600, with Lmax in hand (`finish_t15_t18.md`) | Np=ceil10(L32+83) ≥ ceil10(6306+83)=**6390**, unpriced above (censored) |
| t16 iso (pre-cond2) | `t16_v4_dispatch.py` | toy120 → exporter900 → verifier+mutation300, inner1200, timeout60 headroom; exactTests ≤120 | full: exactCertAccepted≥2, isoUsed=0 ⇒ cond2 unlocks (separate slot); partial isoUsed=1 / none isoUsed=2 keep gate closed, quote kerDimUpper. STATUS 09:11: v4 exporter toy PASS + verifier self-test PASS; no v4 RESULT+JSON+verifier PASS folded yet. A bare gp exporter run (50854548692) scores partial, never full |
| t17 iso (pre-cond2) | `t17_v4_dispatch.py` | toy120 → exporter900 → verifier300, inner1500 | **gate shut in code**: header says `verify_t17_v4.py` does not exist, `VERIFIER_PIN=None`, refuses dispatch. That file now exists on disk (2026-12-21 17:13) but the pin is still None — pin + header update owed before dispatch; do not dispatch around the gate. Exporter toy PASS per STATUS; no v4 JSON |
| t16/t17 cond2 | **none exists** | after iso discharge only: toy/calib cap600 each (calib only if toy EXIT:0), subset diag, then prod | diag N own-Lmax only (no number recorded — do not invent); prod Np=ceil10(72+Lmax+15) t16, ceil10(76+Lmax+15) t17; prod cap = Jason decision with Lmax in hand (same pattern as t15/t18 sheets) |
| t18 diag | `t18_b_gha_wrapper.py` (armed port of t15B) | toy600 → calib(y0=16)600 → tree reps16,32 **DIAG_N=7500** cap1800, gp-timeout600, DISCARD, no verifier, no args, GHA-only fail-closed | 7500 = top of authorised 6500–7500 band, judgement not pricing (t15 censored, cross-curve dead); >7500 needs Jason. Run 50853111127 dispatched on wrong ref (R1.H1): EXIT:2, zero wrapper code ran. STATUS 09:11 lists "t18 diag 50853836543" in flight, but swarm85/swarm92 record that run as target-unknown with no outcome named, and no banked t18 diag log/RESULT is in `drafts/` — **treat t18 diag as unlanded until slot.log RESULT+EXIT is banked**; identify 50853836543 from dispatch record |
| t18 prod | `t18_cond2_prod_wrapper.py` (armed, gated) | toy600 → calib full reps600 → prod full reps 4,8,…,32 **cap3600 in code** → Q-verifier same slot; refuses unless env T18_PROD_N/T18_DIAG_LMAX set from a landed diag | **DEFECT 1 (formula):** code gates `T18_PROD_N == ceil10(64+Lmax+15)` ("t14 pricing rule") but every sheet prices t18 prod at ceil10(**80**+Lmax+15) with T=80 — code underprices Np by 16; fix/adjudicate before dispatch, never dispatch on the 64 form. **DEFECT 2 (cap):** cap3600 is asserted frozen in code, sheets (`now_t18.md`, `build_t18_diag_card.md`, `finish_t15_t18.md`) say prod cap (1800 vs longer) is a Jason decision with Lmax in hand — no such decision is recorded in the sources read; code assertion ≠ authorisation. Acceptance otherwise conjunctive and correct: RESULT cond2=1 stable=1 calib=1 GRH=1 + verifier ok=1 + export in slot-out, missing RESULT = failure |

Diag acceptance (all lanes, pre-registered): EXIT:0 prices prod
only (measured subset Lmax + Y agreement), claims no cond2/
constancy; EXIT:4/124 = censored bound, stop-and-report, no auto
N/cap raise, no ladder, no rerun; fold must transcribe extraction
verbatim (per-rep maxima, depths, DISCARD sha-or-absent, wall/RSS)
— t15B banked log shows the wrapper prints it; fold sheets dropped
it until banking (swarm83/84).

Prod acceptance (every prod): `RESULT cond2=1 tag=q_computed
stable=1 calib=1` + EXIT:0 + Q-verifier ok=1 same slot;
Lmax_prod ≤ Lmax_diag+15; min_abs_prec ≥ T every node;
Y/depth/vec/stable match diag; pins (driver/helper/verifier/
Selmer JSON sha256) drift = stop+reprice; labels whole.

## 3. t15 fork decision pricing (Jason's; not taken here)

Ceiling discipline: EXIT:4 at the authorised N=6200 (Jason
"Defaults go" 3:B+C, cap1800 frozen) authorises no rerun, no
higher N, no prod. Options as priced in `fold_t15b_exit4.md`,
updated with banked per-rep numbers:

1. **Structural loss reduction at fixed ceiling** (no N raise).
   Attack rep32 depth2 deg_a=14 node: representative change,
   Mumford conditioning, scaled addition, equilibrated solve,
   per-class N via C1 split-tree form (C1 UNSOUND standalone,
   SOUND-WITH-VERIFY only split-tree/per-class-N). Cost: design +
   toy + diag slots; payoff uncertain. Artefacts so far are toys,
   not driver loss cuts: `t15_structural_loss.py` (desk analysis),
   `t15_scaled_addition.py` (addition = 59% of rep32 depth1 loss
   4024: d0=355 / addition=2362 / halve=1307, per its header),
   `t15_equilibrated_solve.py` (toy PASS per STATUS 09:11, no
   cond2 claim). Caveat priced in: rep32 is a singleton v₂ class,
   so dedup/per-class N cuts wall/other reps only — only a
   loss-cutting change helps rep32; and L16 ≥3424 is censored, so
   the "cheap leg" is unproven. Success criterion before any new
   diag: a toy/driver RESULT showing loss cut at the deg_a=14
   node, then diag re-price inside N=6200/cap1800 or a fresh
   Jason ceiling.
2. **Raise N ceiling** above 6306+68=6374, explicit Jason N only.
   Fold's example band N≈6500–7000, cost one diag slot cap1800
   (cap raise itself would be a separate Jason decision; none
   recorded). Arithmetic: N=6500 budget 6432 = censored 6306 +126
   margin; N=7000 budget 6932 = +626. Risk: 6306 is a censored
   lower bound from a node already past its trust floor, deeper
   nodes unexercised, loss may grow with N — a raise buys a new
   censoring point unless it EXIT:0s with per-rep L16/L32
   extracted; driver ladder N+=40×2 is already exceeded by 6306.
   Even EXIT:0 only prices prod Np=ceil10(L32+83); prod cap then
   is the next Jason decision (1800 vs 2700–3600 per sheets).
3. **Defer t15, leapfrog** (fold recommendation: 3 then 1; 2 only
   with explicit Jason N). t18 ungated diag (armed, §2) → t16/t17
   iso discharge → return to t15 with t18's measured loss curve
   and any structural lever that proved out. Cost: t15 stays open
   longest; no ceiling precedent set; no slot spent guessing N.

Default if Jason silent = hold: t15 prod does not dispatch, no
rerun at any N. Nothing downstream is damaged by B: no cond2 row,
subset labels quarantined, DISCARD absent and never to be verified
to "upgrade" it.

## 4. What is NOT established / next exact steps

- No cond2=0/1 statement of any sign exists for t15–t18; no curve
  is closer to closed by anything in §2 except t15's loss bound.
- Next artefacts, in lane order: (a) identify/bank t18 diag run
  (50853836543?) slot.log RESULT+EXIT + extraction verbatim, or
  dispatch `t18_b_gha_wrapper.py` on R1.H2 ref if it never ran;
  (b) fix t18 prod wrapper formula 64→80 (or record adjudication)
  and record Jason prod-cap decision before it can dispatch;
  (c) t16 v4 slot bundle fold (RESULT+JSON+verifier+mutation) and
  t17 verifier pin + header update, then t17 v4 slot;
  (d) t15 Jason fork decision (options §3) or structural toy
  RESULT at the deg_a=14 node. After any cond2 PASS per curve
  still owed: δ_class ≤slack/=0, Coleman true-Ann (α₀-unit/c_e
  gate, never j0), Lean bridge wiring, LTS theory fields.

FOLD: cond2 t15–t18 all unlanded (GRH-conditional, cond1=1,
Stage-1 not true-Ann, δ_class unbounded): t15 subset diag
reps16,32 N=6200 cap1800 EXIT:4 (50850926820, now banked —
L32≥6306 censored rep32-attributed, L16≥3424 censored, DISCARD
absent, budget 6132 exceeded by 174, prod Np=ceil10(L32+83)≥6390
unpriced above, fork = Jason decision: structural-at-ceiling /
explicit-N raise 6500–7000 example one diag cap1800 / defer-
leapfrog, fold rec defer→structural); t16 (s=3 isoUsed=2
kerDimUpper=5 slack8) and t17 (s=5 isoUsed=2 kerDimUpper=7
slack7) iso-gated, no cond2 wrapper exists, live wrappers are
Selmer-v4 iso dispatchers (toy120/export900/verifier300; t17 gate
shut in code VERIFIER_PIN=None though verify_t17_v4.py now exists
— pin owed; no v4 RESULT+JSON+verifier PASS folded for either);
t18 (s=11 isoUsed=0 kerDimUpper=11 slack4, 2046 exclusions)
ungated, diag wrapper armed DIAG_N=7500 cap1800 (band-top
judgement, >7500 Jason) but no banked diag RESULT in repo
(50853111127 wrong-ref EXIT:2 zero code; 50853836543 named t18
diag in STATUS but target-unknown in swarm85/92 — identify/bank
before quoting), prod wrapper gated on landed diag Lmax but has
two defects: formula ceil10(64+Lmax+15) underprices sheets'
ceil10(80+Lmax+15) by 16, and cap3600 asserted in code where
sheets reserve prod cap to Jason with Lmax in hand — fix both
before dispatch; no cap/N invented here, prod caps for
t15/t16/t17 unrecorded as authorised (Jason decision pattern
1800 vs 2700–3600 quoted from sheets only).

Friction: state for one lane lives in ≥6 sheet generations plus
wrapper docstrings, and the wrappers have silently diverged from
the sheets (t18 prod 64-vs-80 formula, cap3600 vs Jason-decision;
t17 dispatch header "verifier does not exist" stale within hours).
Smallest fixing rule: wrapper docstring must cite the pricing
sheet + formula constants it implements, and a grep at fold time
for `ceil10(` / `TREE_CAP` across wrappers vs the live queue sheet
flags divergence before dispatch; stale gate headers get
superseded-in-place when the gating file lands. Measure: next
dispatch brief quotes formula+cap from wrapper and sheet agreeing,
or names the divergence as a blocker.
