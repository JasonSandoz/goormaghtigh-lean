# LTS packaging prep — B1/B2/C1/C2 + R3 H1–H4 held (swarm116)

Date: 2026-12-21. Light read-only audit; this file only.
No edits/git/Lean/GHA/submission. Head at audit: `850d710`
(dirty tree, other lanes in flight — do not quote clean).
Headline stands: H2 OPEN ~84% unconditional / ~58%
LTS-submittable (judgement, STATUS 2026-12-21 ~12:15 PST;
swarm116 fold draft concurs, nothing here moves it).
Nothing solved, nothing uploadable.

## Theory fields: statement-only, zero discharge

All four files exist in `drafts/`; each header says
statement-only / discharges nothing, no instance at any
curve. Transcription ≠ discharge (finish_lts step 4).

| Field | File | Shape landed | Checked evidence | Discharge owed |
|---|---|---|---|---|
| B1 | `theory_b1_selmer.lean` (93 lines) | `AmbientInjection` (weak: injection + defect ≤ named budget δ), `AmbientExhausts` (strong, δ=0), `RankBoundBudget`, `AmbientInjectionWithinBudget`; S/strength/budget parameters, no GRH in type | No banked Lean log found for B1 in drafts/ (only B2/C2 below) — treat as UNCHECKED until main cites EXIT+RESULT | Strong only where certify=1 (t4/t5/C7/t6/t8, +t9 cert=1 run 50854840015 EXIT:0, δ_class(t9)=0); weak nowhere discharged; δ_class open t14–t18/C19, numeric BDDF closes t10/t11/t12/C13 blocked on Poitou gate (delta_paid=0, GRH=1). σ route needs strong; weak never de-conditions |
| B2 (=B2a+B2b+B3, bare "B2" banned LTS-facing) | `theory_b2_descent.lean` (233) | `LocalRowsExact` (rows_sound/complete/omitted_complete separate), `LocalRowsIdentified`, `FakeToTrueUpper/Exact`, `RankLeSelmer/RankLeBound` + glue theorems; ker vs rows strengths distinct | `banked_20261221_theory_b2_50855103096.log` EXIT:0 (statement file only) | B2a owed every curve (incl. C13 [269] omitted-prime, iso rows C19/t16/t17 rows_sound risk — quote kerDimUpper); B2b-exact only modulo B1/B2a at certify curves; B3 open everywhere incl. C7 (no Jacobian/descent API at pin d13f23b7) |
| C1 | `theory_c1_coleman.lean` (153) | `AnnihilatorVanishes` / `...Global`, slice theorems; 4 sub-debts separate (exact lift, membership, value ID, gate compat); gate = α₀-unit or c_e Newton polygon, never j0 | No banked Lean log found for C1 — UNCHECKED until cited | No instance any curve/prime/disk/row; membership consumes B1-strong+B2a-rows; Stage-1 D0 rows + cond1/cond2 PASS are inputs, not vanishing; Coleman promotions still 0 (t8 closest, labels_missing=11 first blocker) |
| C2 (+C3) | `theory_c2_disk.lean` (265) | `DiskSpec`, `SeriesShapeTail`, value decomposition; shape/tail/disk/gate separate; coordinates pinned per instance | `banked_20261221_theory_c2_50855108386.log` EXIT:0 (statement file; header still says UNCHECKED in-slot — stale vs banked log, fold owed) | No instance; truncated row ≠ C2 without tail bound + C3 disk spec. Naming trap: GateCert3 `vanishes`=C2 (Branch B p=3) vs p=5 bridge numbering swap vs Stoll cond2 (neither) — name spelling in every LTS-facing line; C1/C2 slice overlap at C7/C13/C19 must not double-count |

Design provenance: `lts_fields_b1b2c1c2_next.md` (swarm76,
consolidates c1/c2/b2a/b2b_b3 designs; finish_lts "C1/C2
designs owed" is stale), `theory_fields_b1_design.md`,
`lts_packaging_next2.md` (swarm69), `finish_lts.md`.
Immunity/Route A/R1-literature dead — no cheaper field.

## R3 / H1–H4: held, exactly

- Default `5:hold-R3` authorised 2026-12-21: R3 = last
  reduction slot (R1,R2 exist; max 3 reductions, leaf
  cap 4), unspent, spent only on Jason explicit
  `5:spend-R3` (+ item-2 pick if GRH-conditional
  disclosure intended). Prep may continue; no submission,
  no finish pass presuming spend. Stop if H2 closes first.
- Leaves kept as stated (`lts_r3_bridge.md`): H1 spectral
  tail t≥23, 4∣y, y>2000, y%12∈{0,8} (labelled OAI leaf,
  never inlined); H2 Branch A y%12=0, 6≤t≤22, y>2000
  (shrink to t≤19 REJECTED — t=20/21 not re-labelled,
  header discloses); H3 Branch B y%36=20, t∈{7,13,19},
  y>2000; H4 y%4=2 ∨ y≤2000 ∨ t≤5 (guard 2≤t essential).
  R3 glue stubbed EXIT:0 historically; that is not a spend.
- No field weakened/shrunk/inlined to fit R3; if a field
  cannot be carried honestly inside H1–H4, that is a
  Jason decision, not a silent re-cut.

## Exact remaining packaging evidence (in order)

1. Math debts first (packaging cannot substitute):
   Poitou primary equations + discharge (unlocks
   t10/t11/t12/C13 δ); BDDF numeric t14–t18/C19;
   last orbit generator t17/t18/C19 (gap 1 each,
   saturation/Coleman fusion owed, closes=0);
   cond2 t16/t17/t18 (+ enlarged bridge 77-thm promotion
   serialized Lean/axioms, currently Lean-UNCHECKED);
   Coleman true-Ann (t8 labels 11 → m/rKnown pins →
   emission → Lean → axioms → mutations); φ t10 per-row
   split check (prior EXIT:-9 OOM, do not retry shape);
   C19 ortho re-export; assembly wiring 6→7→4, pronic,
   small-t (BridgeInputs 10 fields).
2. Per-field discharge or honest leaf carriage: each
   B1/B2a/B2b/B3/C1/C2 instance proved in-file or explicit
   hypothesis in leaf statement with strength/curve/S/
   budget/GRH/iso/Stage-1 labels in same sentence.
   First calibration: C7 end-to-end one file
   (`lts_c7_calibration.md/.lean`, spec 2026-12-19 —
   measurement of lines/decides/time/memory owed;
   do not quote as landed without serialized EXIT:0).
   B1/C1 statement files still need banked EXIT logs.
3. R3 finish pass ONLY on Jason approval: imports 16→10
   (minimal, never wholesale Mathlib), header/credits
   (Gemini Neon High; spectral OpenAI/Tariolle),
   v4.34.1→v4.33.1 pin check, axiom scratch (standard
   axioms, `#print` stripped from submission copy),
   byte lint textual incl. comments (no sorry/admit/
   axiom/native_decide/macro/syntax/elab/attribute,
   line-initial `#`, any double-quote), duplication
   diff vs R1/R2, single self-contained file, CI
   30min/~7GB. Then submit — fresh approval.
4. Acceptance discipline: RESULT+EXIT in artefact,
   missing RESULT = failure; emitted ≠ checked ≠
   submittable; every number carries GRH/iso/δ labels.

Jason decisions owed: `5:spend-R3` (held — no action),
R6 deferred (only if Poitou dies), any cap raise
(caps frozen), GRH-conditional disclosure pick if R3
ever spent before δ closes.

## Friction footer

- Trouble: ≥20 `lts_*.md` sheets at different states;
  stale claims resurface (finish_lts C1/C2-owed,
  theory_c2 header UNCHECKED vs banked EXIT:0,
  B1/C1 no banked log vs B2/C2 banked). Audit had to
  cross-check logs, not sheets, for checked status.
- Rule: one live finish sheet superseded in place;
  every LTS claim carries date + provenance + log
  citation (EXIT/RESULT) in same line; statement-file
  header updated in the fold that banks its check.
- Measure: next LTS swarm cites this sheet + banked
  logs only; count stale-sheet citations, prune on fold.
