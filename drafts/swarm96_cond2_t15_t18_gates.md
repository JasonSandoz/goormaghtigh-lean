# swarm96 — cond2 gates t15/t16/t17/t18 inventory

Date: 2026-12-21. Scope ONLY this file. Light inventory from
`STATUS.md` (top fold 2026-12-21 ~09:11 PST), `OBLIGATIONS.md`,
`drafts/cond2_queue_t15_t18.md`, `drafts/finish_t15_t18.md`,
`drafts/swarm93_cond2_t15_t18.md`, `drafts/swarm94_t18_run_id.md`,
`drafts/swarm94_t18_wrapper_fix.md`, plus on-disk wrapper grep.
No git/Lean/heavy/GHA/download run by author. No new cap/N
invented: every cap/N below is quoted from a repo record;
unrecorded = stated unrecorded / Jason decision.

Labels ride every number: all four GRH-conditional
(certifyMode=0/certifyResult=0), cond1=1, Stage-1/halving
not true-Ann, δ_unit^hi=0, δ_class unbounded (rank needs
≤slack, σ needs =0). EXIT:4 = precision/halve exhaustion,
EXIT:124 = wall; neither is a cond2 failure, neither is
cond2=0/1 evidence. H2 OPEN; cond2 PASS alone closes no
curve/leaf/Branch/H2.

## 0. Headline

**No cond2 row has landed for any of t15/t16/t17/t18**: no
diag EXIT:0 with measured own Lmax, no prod
`RESULT cond2=1`, no Q-verifier ok=1, no bridge row.
Both ungated diags have now run and censored EXIT:4
(t15 at its N=6200 ceiling; t18 at band-top N=7500 —
landed since swarm93, §1). t16/t17 remain iso-gated
(isoUsed=2) with no cond2 wrapper in existence; their live
wrappers are Selmer-v4 iso-discharge dispatchers, a
prerequisite, not cond2. Cross-curve N anchoring is dead
(t15 falsified it); stale Ns banned as prices: t16 7670,
t17 8170, t18 8660, prod forecasts, veto ceilings,
1.3× values. Own-Lmax pricing only:
Np = ceil10(T + Lmax_own + 15).

## 1. Per-curve gates

| curve | s=kerDim / isoUsed / kerDimUpper / slack B / T | exists | blocks cond2 |
|---|---|---|---|
| t15 | 5 / 0 / 5 / 7 / 68 | v3 export+verifier PASS (`t15_selmer_fast_v3.json`, `t15_v3_verify.log`); subset diag wrapper `t15_b_gha_wrapper.py`; structural toys (`t15_structural_loss.py`, `t15_scaled_addition.py`, `t15_equilibrated_solve.py` toy PASS, no cond2 claim) | diag censored (below); no prod wrapper armed (template only); fork is Jason's |
| t16 | 3 / **2** / 5 / 8 / 72 | v3 export+verifier PASS; v4 exact-component exporter `t16_selmer_fast_v4.gp` toy PASS, verifier `verify_t16_v4.py` exact-branch self-test PASS, dispatcher `t16_v4_dispatch.py` (pins present) | iso gate: no halving at any N before iso discharge; no v4 RESULT+JSON+verifier PASS folded (STATUS 09:11 lists v4 run 50854548692 in flight; bare gp exporter scores partial, never full); no cond2 wrapper |
| t17 | 5 / **2** / 7 / 7 / 76 | v3 export+verifier PASS; v4 exporter `t17_selmer_fast_v4.gp` toy PASS; `verify_t17_v4.py` now exists on disk; dispatcher `t17_v4_dispatch.py` | iso gate as t16, plus dispatcher gate shut in code: `VERIFIER_PIN = None` (verified on disk this inventory), header still says verifier does not exist — pin + header update owed before dispatch; do not dispatch around it; no v4 JSON; no cond2 wrapper |
| t18 | 11 / 0 / 11 / 4 / 80 | v3 export+verifier PASS; diag wrapper `t18_b_gha_wrapper.py`; prod wrapper `t18_cond2_prod_wrapper.py` armed-but-gated | diag censored (below), so no landed Lmax to price prod; prod wrapper has two unapplied defects (below); prod cap is Jason's |

### t15 diag — censored at ceiling

Subset diag reps16,32, N=6200, cap1800, gp-timeout600,
export DISCARD: **EXIT:4** (GHA 50850926820, banked
`banked_20261221_t15b_50850926820.log`). Toy/calib PASS
EXIT:0; tree precision exhaustion rep32 depth2,
L32 ≥ 6306 censored (deg_w=14, budget 6200−68=6132,
exceeded by 174), L16 ≥ 3424 censored (lower bound only,
deeper nodes unexercised), DISCARD absent, no verifier,
no cond2 claim. Earlier full diag N=3460 EXIT:4
(Lmax ≥ 4024 censored) likewise claims nothing.
Prod would price Np=ceil10(68+Lmax+15)=ceil10(L32+83)
≥ 6390, unpriced above the censored bound; loss may
grow with N. Pre-registration: EXIT:4 at the authorised
ceiling authorises no rerun, no higher N, no prod.

### t18 diag — censored at band-top (supersedes swarm93 "unlanded")

Run 50853836543 identified (`swarm94_t18_run_id.md`):
`t18_b_gha_wrapper.py` subset diag reps16,32, N=7500
(top of authorised 6500–7500 band, judgement not
pricing), cap1800, gp-timeout600. Toy RESULT pass=1
EXIT:0, calib RESULT calib=1 EXIT:0, tree **no RESULT,
EXIT:4**, elapsed 1005s, export absent, no cond2 claim.
Failure is not plain precision exhaustion: second
(stability) tree, halve rep16 depth0 root deg_a=2,
deg_w=0..16 inconsistent rows, deg_w=17 CantorError;
whether higher N repairs it or it is a real obstruction
is **not decided by the log**. Deepest rep16 d3 / rep32
d4; max loss_from_N 3626 (rep32 depth4) — observed
maxima only, not a measured Lmax, so prod cannot be
priced from them. slot.log sha256
`fda65230…eadc` (21,582 B) reported in swarm94 but
**not banked** into `drafts/` (no
`banked_20261221_t18diag_50853836543.log` on disk at
this inventory) — banking owed by folder. Earlier
50853111127 was wrong-ref (R1.H1) EXIT:2, zero wrapper
code ran. N>7500 is outside the authorised band.

### t18 prod wrapper — two defects, fix diff-ready, NOT applied

Verified on disk this inventory: wrapper still gates
`T18_PROD_N == ceil10(64 + T18_DIAG_LMAX + 15)` and
still asserts `TREE_CAP = 3600` / `cap3600-frozen`.
(1) Formula: sheets price ceil10(**80**+Lmax+15), T=80;
64-form underprices Np by 10–20 — never dispatch on it.
(2) Cap: cap3600 asserted in code where sheets reserve
prod cap (1800 vs longer) to Jason with Lmax in hand;
code assertion ≠ authorisation, no such decision
recorded. Fix is diff-ready in
`swarm94_t18_wrapper_fix.md` (64→80; delete hardcoded
cap, require env `T18_PROD_CAP` +
`T18_PROD_CAP_DECISION`, fail-closed EXIT:2) but the
wrapper itself was not edited there and is not edited
here. Even post-fix, dispatch separately requires a
landed diag Lmax (absent — diag EXIT:4) and the
recorded Jason cap decision.

### t16/t17 iso gate (pre-cond2)

Discharge = exact-component v4: full iff
exactCertAccepted≥2 and isoUsed=0 (then cond1 re-earned
at exact s, GRH label stays, cond2 unlocks as a
separate slot); partial isoUsed=1 / none isoUsed=2 keep
the gate closed and kerDimUpper must be quoted. Route C
(B2a justification accepted by main in writing) is the
recorded alternative; Route-C rows keep
isoUsed=2/kerDimUpper in every claim sentence forever.
Only after discharge: toy/calib, subset diag (own-Lmax,
no diag N recorded — do not invent), then prod
Np=ceil10(72+Lmax+15) t16 / ceil10(76+Lmax+15) t17.
Order t16 before t17. Exact-test budgets: t16 ≤120,
t17 ≤63 (queue sheet).

## 2. Caps — frozen, quoted, none extended here

| lane | cap (frozen) | source |
|---|---|---|
| toy / calib pre-rungs | 600s each, calib only if toy EXIT:0 | queue sheet; wrappers |
| subset diag (t15 done, t18 done, t16/t17 future) | 1800s, `--gp-timeout 600` | queue sheet |
| t16 v4 dispatcher chain | toy120 → exporter900 → verifier+mutation300, inner1200 | swarm93 §2 |
| t17 v4 dispatcher chain | toy120 → exporter900 → verifier300, inner1500 | swarm93 §2 |
| iso discharge slot | one slot, ≤1800s (cap set in its queue sheet) | queue sheet slots 6–7 |
| prod t15 | **unrecorded as authorised** — second Jason decision with Lmax in hand, sheets price 1800 vs 2700–3600 | finish/queue sheets |
| prod t16/t17 | **unrecorded as authorised** — Jason decision with Lmax in hand, same pattern | swarm93 §2 |
| prod t18 | **Jason decision with Lmax in hand** (1800 vs longer); code's 3600 is a defect, not a cap | now_t18 / swarm94 fix |
| N ceilings | t15 N=6200 ceiling spent (EXIT:4); t18 band 6500–7500 spent at 7500 (EXIT:4); any higher N = explicit Jason N | STATUS 09:02/09:11; swarm94 run-id |

No ladder (no +60), no widened tolerance/trust floor,
no in-slot extension, no auto-rerun, under any slot.
EXIT:4/124 = censored bound, stop-and-report.

## 3. Acceptance gates (pre-registered, unchanged)

Diag EXIT:0 prices prod only (measured subset Lmax +
Y agreement), claims no cond2/constancy, export
discarded. Prod cond2 means exactly:
`RESULT cond2=1 tag=q_computed stable=1 calib=1` +
EXIT:0 + Q-verifier ok=1 same slot;
Lmax_prod ≤ Lmax_diag+15; min_abs_prec ≥ T every node;
Y/depth/vec/stable match diag; driver/helper/verifier/
Selmer-JSON sha256 pins drift = stop+reprice; labels
whole; missing RESULT = failure. Fold must transcribe
extraction verbatim (per-rep maxima, depths, DISCARD
sha-or-absent, wall/RSS).

## 4. Jason decisions owed (none taken here)

1. **t15 fork** (after EXIT:4 at N=6200; default
   B+C already spent on the diag): (a) structural loss
   reduction at fixed ceiling — attack rep32 depth2
   deg_a=14 node; artefacts so far are toys/desk
   analysis, no driver loss cut shown; rep32 is a
   singleton v₂ class so dedup/per-class-N does not
   help it; success = toy/driver RESULT showing loss
   cut at that node, then diag re-price inside
   N=6200/cap1800 or a fresh ceiling. (b) Raise N
   ceiling above 6374 by explicit Jason N only (fold
   example band 6500–7000, one diag slot cap1800; cap
   raise would be a separate decision) — buys a new
   censoring point unless EXIT:0, since 6306 is a
   censored lower bound. (c) Defer/leapfrog (fold
   recommendation: defer, then structural; raise only
   with explicit N). Default if silent = hold: no
   rerun at any N, no prod. Also owed with any prod:
   prod cap decision and N-ceiling/abandon line.
2. **t18 after EXIT:4 at N=7500**: no pre-registered
   next step in the sources read beyond "N>7500 needs
   Jason" and the undecided precision-vs-obstruction
   question at the rep16 depth0 halve. Options needing
   Jason/main pricing before any slot: structural/
   driver investigation of the inconsistent-rows halve
   at fixed band, explicit N>7500 diag, or defer.
   Nothing here authorises a rerun. Prod cap decision
   also owed, but only once a diag Lmax exists.
3. **Prod caps t15/t16/t17/t18**: each a Jason decision
   with that curve's measured Lmax in hand (none in
   hand for any of the four). No cap in §2 marked
   unrecorded may be filled by analogy.
4. Not Jason's, but gating and owed by main/agents:
   apply swarm94 t18 wrapper fix + post-apply greps;
   bank t18 diag slot.log with sha check; pin
   `verify_t17_v4.py` sha256 in `t17_v4_dispatch.py`
   + fix stale header; fold t16 v4 slot bundle
   (RESULT+JSON+verifier+mutation) when it lands.

## 5. What a PASS would not finish

Per curve after any cond2 PASS still owed: δ_class
≤slack (rank) / =0 (σ) — R2 identification-only pays
nothing, R4 certify is Jason-gated, R6 deferred,
Route A/immunity/R1/R5 dead; Coleman true-Ann assembly
(α₀-unit/c_e Newton gate, never j0; promotions=0);
Lean bridge wiring; LTS theory fields B1/B2/C1/C2.
No cond2=0/1 statement of any sign exists for
t15–t18 today.

FOLD: cond2 t15–t18 all unlanded (GRH-conditional,
cond1=1, Stage-1 not true-Ann, δ_class unbounded):
t15 subset diag reps16,32 N=6200 cap1800 EXIT:4
(50850926820 banked, L32≥6306 censored, budget 6132,
prod Np≥6390 unpriced above, fork = Jason: structural-
at-ceiling / explicit-N raise / defer-leapfrog);
t18 subset diag reps16,32 N=7500 cap1800 EXIT:4
(50853836543 identified swarm94, toy/calib PASS,
halve rep16 depth0 inconsistent — precision-vs-
obstruction undecided, max observed loss 3626 not an
Lmax, slot.log sha fda65230…eadc unbanked, N>7500 =
Jason); t16 (s=3 isoUsed=2 kerDimUpper=5 slack8) /
t17 (s=5 isoUsed=2 kerDimUpper=7 slack7) iso-gated,
no cond2 wrapper exists, v4 dispatchers are the live
lane (t17 VERIFIER_PIN=None gate shut though verifier
exists; no v4 RESULT+JSON+verifier PASS folded for
either); t18 prod wrapper defects unapplied on disk
(ceil10(64+…) vs sheets' ceil10(80+…), cap3600
asserted vs Jason-decision — diff-ready swarm94, fix
before any dispatch, landed Lmax + Jason cap still
owed); caps frozen as §2, prod caps all four
unrecorded/Jason, no cap/N invented here.

Friction: this inventory is the fourth generation of
the same lane state (queue → finish → swarm93 →
here), and two facts changed between generations
without a fold touching the older sheets (t18 diag
landed EXIT:4; verify_t17_v4.py landed while its
dispatcher header still says it does not exist), so
every inventory must re-grep wrappers and re-check
banked logs rather than trust the last sheet.
Smallest fixing rule: one live queue sheet per lane,
updated in place at fold time (diag RESULT/EXIT,
gate-file landings, wrapper-fix application), with
dated supersession lines; inventories then cite it
instead of re-deriving. Measure: next cond2 inventory
quotes the queue sheet's date and finds no on-disk
fact newer than it.
