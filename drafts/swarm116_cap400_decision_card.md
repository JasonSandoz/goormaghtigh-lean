# Jason decision card — two cap400s, decided separately (swarm116)

Light audit, this note only. No dispatch/git/Lean/GHA by author.
H2 OPEN throughout: GRH=1, `delta_paid=0`, `closes=0` on both.
Approving either buys **no leaf closure** — each only retires an
iso-completion (ALGEBRAIC-B2a) row debt so downstream work
(cond2 / enlarged-Γ / saturation) can be staffed. Caps are frozen
by standing rule; defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`
name neither. **Yes to one does not imply yes to the other.**

## 1. t17 Route B — cap 120 → 400  [ready to dispatch on yes]

- **State:** kerDim=5 computed, `isoUsed=2`, quote
  `kerDimUpper=7`; 2 true v=2 rows owed (span 14/16 → 16/16).
  Diag run 50900521298 (correct ref, EXIT:0):
  `verdict=genuine_routeA_closed`, controls 7/7,
  `exactCertAccepted=0/70` (63 candidates all `unit_class`) —
  Route A genuinely dead, Route B is the sole remaining iso path.
  Prep/impl already landed and self-tested; nothing owed first.
- **Cost of yes:** exactly 1 GHA heavy slot, pool m5 (972 tried)
  then m6 (2916), stop at span 16/16. Other caps frozen:
  toy120 / exporter900 / verifier300 / inner1500s / timeout60.
  Cap400 leaves 330 tests for m5+m6 (m5 exhausts; m6 partial-or-
  full — not a bound). Projected exact time ~104s at k=3
  sensitivity (diag mean 98ms/test), far inside exporter900.
- **Ceiling of yes:** best case `routeb_discharged`
  (isoUsed=0, kerDimUpper=kerDim, verifier PASS, no B2a) —
  unlocks staffing t17 cond2; GRH/delta/closes unchanged.
  Cap120 fallback truncates inside m5 and proves nothing.
- **Kill (pre-registered):** only `routeb_exhausted_lt2`
  (capHit=0, controls 7/7, m5+m6 fully tried, <2 accepts) kills:
  accept isoUsed=2/kerDimUpper=7, cond2 unstaffed, t17
  deprioritised. Truncation (`capHit=1`) proves nothing, kill
  not triggered; `partial1` (isoUsed=1, upper 6) re-prices,
  no auto second tranche. Cap>400 / bounds / m>6: fresh ask.
- **Ask:** approve one t17 Route B GHA slot at exact cap400,
  all other caps frozen, kill as above — **yes / no**.

## 2. C19 iso — new exact cap400  [yes = approve slot shape; prep first]

- **State:** kerDim=6 computed, `isoUsed=1`, `kerDimUpper=7`,
  v=2 span 17/18 — exactly 1 true row owed. Step 0 **verified**
  (`swarm116_c19_iso_step0.md`): deleting the iso row leaves
  rank 46, ker 6, kernel unchanged ⇒ quote **s ∈ {5,6}**
  (known span 5/6, missing `c5+c6=1`), not {5,6,7}. Iso not
  discharged: s=6 vs s=5 still open.
- **Cost of yes:** 1–2 light prep slots first (port
  `exactSquareCert` + controls/verifier from t17 v4; no C19
  exact-cert code exists yet — this is the real prep t17 has
  paid and C19 has not), then exactly 1 GHA heavy slot:
  baseline 92 m3/m4 candidates + 12 controls = 104 tests, then
  m5 (972) before m6 (2916), stop at span 18/18. Cap400 leaves
  296 for m5+m6 (m5 full, m6 partial-or-full; only 1 accept
  owed, so realised tests may be far fewer). Frozen otherwise
  per C19 precedent: toy120 / exporter1800 / verifier300 /
  inner2400 / timeout60. Projected exact time ~120s at k=3.
  No standalone Route A slot (t17 diag makes it expected-dead;
  its 92 candidates ride as this slot's baseline).
- **Ceiling of yes:** best case 1 accept ⇒ isoUsed=0,
  kerDimUpper=kerDim=6, s=6 exact (GRH-labelled); enlarged-Γ
  then blocked only by the closing generator. Note the free
  alternative ceiling: closing generator (`c5+c6=1`) landing
  first + step-0 verification ⇒ s=6, iso moot — but needs a
  main design decision to amend the enlarged-emit refusal rule
  (Jason-visible, separate from this cap). Generator hunt and
  iso slot can run in parallel; neither waits on the other.
- **Kill (pre-registered):** cap400 exhausted (capHit=0,
  controls 12/12) with 0 accepts ⇒ m≤6 divpoly at current
  bounds lacks the row; accept isoUsed=1 quoting s∈{5,6},
  enlarged route becomes generator-only. Truncation proves
  nothing, kill not triggered; controls <12/12 or errors =
  incomplete, ≤1 fix-confirm rerun. Cap>400 / bounds / m>6 /
  prec>40 / second tranche: fresh ask each. kerDim≠6 or moved
  coords voids cond2/orbit pins — stop, never edit pins to fit.
- **Ask:** approve C19 prep port + one GHA slot at exact
  cap400 (exporter1800/inner2400 shape), kill as above —
  **yes / no**. (Step-0 audit already done; prep alone needs
  no Jason ask, but dispatch at cap400 does.)

## Recommendation (separable)

t17 yes is the cheaper, ready-now decision (prep paid, diag
verdict in). C19 yes can wait for prep to land without losing
anything, and its value drops if the closing generator lands
first — but approving now removes a future stall. Either no
leaves that slice at its quoted ceiling (t17 upper 7, C19
s∈{5,6}) with no other work blocked.

RESULT swarm116_cap400_decision_card t17=ready_prep_landed_diag_genuine_routeA_closed_run50900521298_isoUsed2_upper7_owed2rows_cost1GHA_cap120to400_frozen_toy120_exp900_ver300_inner1500_to60_kill_routeb_exhausted_lt2_only_ceiling_iso0_unlock_cond2_staffing c19=step0_verified_s_in_5_6_isoUsed1_upper7_span17of18_owed1row_cost1to2light_prep_plus1GHA_cap400_frozen_toy120_exp1800_ver300_inner2400_to60_kill_exhausted_0accepts_controls12of12_ceiling_iso0_s6exact_or_generator_first_iso_moot separable=1 defaults_name_neither=1 GRH=1 delta_paid=0 closes=0 dispatch_by_author=0 EXIT:0

Friction footer: sources agreed once step-0 (C19 s∈{5,6}) was
folded in — pricing note predates it and still says "may
reframe"; main fold should update pricing/STATUS so the next
brief quotes one s-interval per slice instead of re-deriving
which ceiling (upper7 vs no-iso6 vs span5) is verifier-backed.
No git/Lean/GHA/dispatch performed; this note only.
