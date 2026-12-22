# swarm118 lane8 — Assembly audit: BridgeInputs suppliers vs owed

Date: 2026-12-21. Write-early audit, read-only except this file.
No Lean/GHA/git/CAS by author. H2 OPEN (~84% unconditional /
~58% LTS judgement; wiring moves neither). Nothing
solved/uploadable; applied ≠ discharged; zero math debt paid here.

## Correction to brief premise (verified on disk)

Brief says "10 fields, wire-only 6->7->4 unapplied". Stale.
`h2_spectral_bridge_full.lean` (3434 lines, sha256
`0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`,
same pin as swarm116) has `structure BridgeInputs` :3103 with
**8 fields**. Steps 6 and 7 are **applied, unchecked**; only
step 4 is unapplied. Do not re-apply 6/7, do not quote 10 fields.

- Step 6 `prime_factor`: in-file `prime_factor_of_rawSol` :3071
  (+ private `prime_dvd_x2x1` :3034), field deleted, use site
  `not_mod12_four (s : RawSol)` :3206 (no `H` binder) calls it
  :3213. No banked bridge EXIT:0 log naming this sha
  (swarm112: 0/70 banked logs; swarm116 re-verified) —
  applied-unchecked, not discharged.
- Step 7 `exists_prime_two_mod_three`: in-file theorem :3075,
  field deleted, use site :3210. Same unchecked status; 6+7 can
  now only share one combined check explicitly covering both.
- Step 4 `closed_mod4`: field still present :3126, sole use
  `· exact H.closed_mod4 s hmod4` :3374 in `no_rawSol` :3364;
  no `closed_mod4_of_rawSol`, no kill import. Applier dry-run
  verified exact (swarm116): `python3 drafts/assembly_step4_apply.py`
  → `RESULT assembly_step4_apply fields=8->7 apply=0
  in_sha256=0b7fda05…98e25a out_sha256=4e3ea054…17b1c4c
  lean_checked=0 EXIT:0`.

## Field-by-field: supplier vs owed (8 remaining + 2 applied)

| # | field (line) | supplier now? | owed / blocker |
|---|---|---|---|
| 1 | `hg` :3107 `Global Shape.Local` | YES elsewhere: `hg_proved` `h2_spectral_hg_full.lean:2788`, checked EXIT:0 standard axioms (hg copy) | Not wired into bridge copy; 798-module spectral closure (openai/math `d8a83e95f278`); stays labelled leaf / wire last, never claim discharged from adapter copies |
| 2 | `closed_small_assembly` :3113 `y≤2000 → t%2520=1 ∧ y∈pronic19` (NOT False) | NO: `h2_closed_small_assembly.lean` absent on disk (re-verified ls); 970/970 script only | Standalone file EXIT:0 (hensel_split rename/fix, olean topo, repunit defeq, 323-case elaboration), then import + delete field |
| 3 | `pronic_large_t` :3122 `y∈pronic19, t≥2521 → False` | NO | m=1 pronic bridge (`pronicSeq = ±1`) + unconditional non-Wieferich kill; BHV false as quantified (Q=0) — never wire unrepaired, never "modulo BHV" |
| 4 | `closed_mod4` :3126 `y%4=2 → False` | YES: `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible` `h2_y_mod4_eq2_kill.lean:1938`, banked GHA 50852376977 EXIT:0 (~29s, ~4.15GB RSS); conversion `repunit_sum_eq_of_rawSol` already in bridge :3238, kill `repunit` defeq is the one elaboration risk | Wiring only, blocked below (gate + venue), applier ready |
| 5 | `closed_small_t` :3130 `y>2000, 4∣y, t≤5 → False` | PARTIAL only: t4/t5 Selmer+cond2 unconditional finite layer; t5 disk pin for this slice only | Coleman true-annihilator assembly/promotion, S1 identification, t3 (p13 route); shrink slice-by-slice only |
| 6 | ~~`prime_factor`~~ applied :3071 | YES in-file | Bridge check EXIT:0 + axioms scratch (combined 6+7) |
| 7 | ~~`exists_prime_two_mod_three`~~ applied :3075 | YES in-file | Same combined check |
| 8 | `curve_A` :3139 `y%12=0, 6≤t≤19 → False` (never ≤21; t20/21/22 already in dispatch) | NO theorem; per-curve data only (certify-uncond t6/t8/t9; orbit span full t15, gap-1 t12/t17/t18; cond2 finite layers several t, GRH-conditional most) | Per-curve Selmer+cond1+cond2+Coleman true-Ann (α₀-unit/c_e polygon gate, never j0; Stage-1 ≠ true-Ann) + δ_class=0 + saturation/fusion; no slice deletable yet |
| 9 | `curve_B` :3143 `y%12=8, log y≥8.2, t∈{7,13,19} → False` | NO theorem; C7 unconditional data, C13 orbit span 2/2, C19 span 5/6 gap-1, cond2 finite layers GRH-conditional | δ_class/GRH removal, C19 last gap + iso row, Coleman fusion, wiring |
| 10 | `curve_B_small` :3150 `y%12=8, log y<8.2, 7≤t≤21, t%6=1 → False` | NO | Frontier extension to y≲3641 or sharper tail via curve_B; after curve_B promotion shape known |

Summary: suppliers exist for 1 (elsewhere), 4 (ready to wire),
6+7 (applied). Partial data, no supplier theorem: 5, 8, 9.
No supplier: 2, 3, 10. No field beyond 4 is wire-only.

## Exact next wiring step (main only; order is the point)

Step 4 is next and last wire-only step (8→7), but **not
applyable yet** — two blockers, both live at swarm116 and
unchanged on disk this slot:

1. **8-field green gate.** No banked bridge slot.log at
   `0b7fda05…`. Default: dispatch bridge check first, fold
   EXIT:0 recording steps 6+7 against it, *then* apply step 4.
   Alternative only if main records an explicit stacking waiver
   (combined 6+7+4 attribution) — lane wording that applies 4
   then checks 6+7+4 *is* that waiver, not the default.
2. **Kill-olean venue.** `h2_y_mod4_eq2_kill.olean` absent
   (re-verified); heavy-slot workflow builds no repo deps, so
   step-4 bridge fails at `import h2_y_mod4_eq2_kill` in GHA,
   and ~4.15GB RSS exceeds ~1.85GiB local effective host.
   Fix specced exact in `drafts/swarm116_assembly_venue_prep.md`:
   opt-in `repo_deps` input + "Build repo deps" step
   (`lean -j1 -s65536 -o` in listed order, path-refusal guards,
   default empty = current behaviour). t20/t22 oleans are
   tracked, so only the kill import lacks a venue.

Sequence once main clears 1 (or records waiver) and 2 lands:

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
# gate check (unless waiver): dedupe gh run list first, then
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
# after green folds AND venue exists:
python3 drafts/assembly_step4_apply.py          # dry: fields=8->7 out 4e3ea054…17b1c4c EXIT:0
python3 drafts/assembly_step4_apply.py --apply  # 4 hunks: kill import; closed_mod4_of_rawSol
                                                # before log-split comment; delete field+doc;
                                                # use site :3374 -> closed_mod4_of_rawSol s hmod4
sha256sum h2_spectral_bridge_full.lean   # expect 4e3ea054…17b1c4c, STOP otherwise
# commit/push within Jason standing scope, record head (dispatch checks pushed ref),
# re-dispatch same shape with repo_deps=h2_y_mod4_eq2_kill.lean;
# acceptance: RESULT+EXIT:0 in slot.log, axioms scratch no sorryAx,
# fields=7 (hg, closed_small_assembly, pronic_large_t, closed_small_t,
# curve_A, curve_B, curve_B_small); update STATUS/plan/README/OBLIGATIONS same turn.
```

Caps frozen (inner 3600 / 180 min as sheeted); kill trailing
`#print axioms` (:1964) rides import — fine in repo bridge,
strip only in LTS copy, never edit kill file in this slot.
After 7 fields: next is field 2 (standalone assembly file),
then 3, 5, 8/9, 10, 1 last — per
`drafts/assembly_fields_next_exact.md`, no reordering into
math-debt fields under a "wiring" label.

## Do-not-write

10 fields / 6→7→4 all unapplied (stale premise); 6/7
"discharged" before bridge EXIT:0; closed_mod4 "wire-only"
without repunit conversion + venue; assembly done / H2 closed
while any field remains; curve_A ≤21; closed_small as False;
% bump from wiring.

## Friction footer

- Trouble: brief premise (10 fields, 6→7→4 unapplied) was two
  swarms stale — 6/7 applied-unchecked, 8 fields, step-4
  applier+venue already specced (swarm110–116). Acting on the
  premise would re-apply landed hunks or re-spec finished prep.
- Rule: every assembly brief/audit greps `structure
  BridgeInputs` + field lines + sha at write time and states
  applied-vs-checked per step; briefs carry the sha they were
  written against, and a sha mismatch voids the premise, not
  the audit.
- Expected effect: next slot is the gate dispatch / venue
  landing, not another prep sheet; no double-apply.
