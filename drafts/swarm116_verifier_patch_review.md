# swarm116 — adversarial review: C19 verifier patch spec

Date: 2026-12-21. Light audit, read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. Subject:
`drafts/swarm116_c19_verifier_mutation_spec.md` (§2 patch,
§3 mutations, §4 acceptance). Patch is **not yet landed**
(`generic_selmer_verifier.py` still range-check-only,
ll.984–991; no `ker_no_iso_recomp` in tree). H2 OPEN; GRH=1,
`delta_paid=0`, `closes=0` unchanged; iso not discharged.

## 0. Verdict

**Do not land §2 as written — two crash bugs, both trivially
fixable.** The mathematics, mutations M1–M3, and regression
values are all confirmed independently (§3). With the §1
fixes the spec is landable; without them the self-test
fixture crashes (B1) and M3 itself crashes instead of
asserting its substring (B2).

## 1. Blockers in §2 as written

- **B1 — `labels` is shadowed; note line crashes or lies.**
  §2 assumes `labels` = `rowLabels` (set l.702) is in scope
  at ll.961–993. It is not: the iso branch rebinds
  `exps, labels = w.get("poolExponents"), w.get("poolLabels")`
  (l.918), and nothing restores it. Consequences for
  `isoRows={[labels[i] for i in iso_rows]}`:
  synthetic fixture iso row 7 vs `poolLabels` len 3 →
  `IndexError`, self-test dies; C19 iso row 25 vs pool len 98
  → no crash, silently prints pool label #25 instead of
  `loc2_18` (acceptance's exact-note check would catch it,
  but only if main compares literally). t16/t17 same hazard.
  Fix: use `want_labels` (l.703, already checked equal to
  `rowLabels` at l.706 and always well-formed once
  primes/spans validate), never `labels`.
- **B2 — `ker_no_iso_recomp` undefined exactly when §2.2
  skips.** §2.2 recomputes only `if okM and precondition`;
  §2.3 then notes "always" and §2.4 equality-checks whenever
  the field is present, both referencing the possibly-unbound
  variable. The M3 mutation (order broken, field present)
  hits this path: as written it raises `NameError`, not the
  `"witness->row mapping undefined"` error M3 asserts.
  Malformed-M exports with the field present likewise crash
  instead of reporting the shape error — violating §2.2's own
  "do not crash on malformed M" guard. Fix: initialise
  `ker_no_iso_recomp = None`; note/equality/warn only when
  not `None`; when skipped, the order/shape error already
  fired and is the whole report. §2.4's absent-field warning
  ("recomputed value in note line") must also be gated on
  not-`None`, else it points at a note that does not exist.

## 2. Non-blocking corrections (land with §1)

- **Trigger too broad.** §2.1 fires the order error whenever
  the field is present, even with zero iso witnesses — but
  with no iso rows the recompute is `ambient-rank(M)`
  regardless of witness order, so the mapping is not needed
  and a shuffled-but-valid legacy export would newly fail.
  Narrow trigger to `fam_counts["iso"] > 0` (covers
  field-present and absent-field-warn paths alike); still
  recompute+equality-check the field when present with no
  iso (C13 path). No current artefact distinguishes these
  (all grouped, §3), so this is pure future-proofing.
- **Non-dict witness crash.** Existing loop `continue`s on
  non-dict `w` (ll.794–796) but leaves it in `wit`; §2.1/§2.2
  `w.get(...)` then crashes on such input if the trigger
  fires. Guard `isinstance(w, dict)` in both comprehensions
  (non-dict already errored; treat as `v=None`, family≠iso).
- **Note gating.** "Note line always" would add a
  `kerDimNoIsoRows recomputed=…` note to every export,
  including the 16 with neither field nor iso rows where it
  restates `kerDim`. Gate the note to field-present or
  iso-present, matching the trigger; downstream note parsers
  and exact-note asserts then see no churn.
- **Residual trust, state it in the header.** The patch
  proves field = `ambient-rank(M minus rows at iso witness
  positions)` under two exporter assumptions it cannot check:
  (i) within-place witness↔row order (grouped-by-v is
  enforced; permutation *within* v=2 is invisible — C19
  swap 16↔17 measured insensitive, spec §3.1, and no
  mutation on current artefacts can detect it); (ii) the
  `family=="iso"` labels themselves (poolExponents are never
  bound to the M row). So §4's "fully backed" overclaims by
  exactly the exporter row-order convention (cited
  `c19_exporter_port.gp` ll.1079, 1172–1182 — that citation
  is the backing, not the verifier). Header text should say
  "recomputed … under grouped witness order" and keep the
  ALGEBRAIC-B2a warning; a future within-v-sensitive
  synthetic fixture (two same-v witnesses, one iso-essential)
  is the only way to mutation-test (i), optional, not a
  landing blocker.
- Bool/float field values need no extra guard: equality
  `True==1`/`6.0==6` could pass §2.4 but the retained range
  check's `is_int` already errors. `keep=range(ambient)` is
  sound: `okM` enforces square ambient×ambient M (l.710).

## 3. Independently re-measured (timeout 300, pure Python)

Verifier imported as module; `verify()` + `rank_f2` on the
actual artefacts (C19 sha256 `af8a7938…c3286` = pin):

- Regression values exact: C19 iso row [25] `loc2_18`,
  rankNoIso 46, recomp 6 = field, 0 errors today; C13
  isoRows [], rankNoIso 43, recomp 2 = field; t16 v3
  `loc2_14,loc2_15`, rankNoIso 53, recomp 3, field absent;
  t17 v3 `loc2_15,loc2_16`, rankNoIso 26, recomp 5, field
  absent. All grouped-order. §2 expected notes correct
  (modulo B1's label source).
- Grouped survey: 20/20 dict-`betaSpanDims` witness JSONs in
  `drafts/` grouped; the 21st, `t4_selmer_fast.json`, has
  legacy list spans and already fails `spans_ok` before the
  iso block, so it is not a regression risk — spec's "20"
  is right, denominator just unstated. Only C13/C19/t16/t17
  trigger field-or-iso, so §4's acceptance set is complete
  for current artefacts; no wider sweep owed.
- M1 isolating confirmed: fixture field 3→2 and C19 6→7 both
  `errors=[]` today. M3 isolating confirmed: swap wit 3↔4
  `errors=[]` today, grouped=False after. M2 confirmed
  non-isolating as spec says: flip `norm_3` row 2 col 2 →
  rankNoIso 5→4, recomp 4, pre-existing errors exactly
  rank(M) + identity-3; substring assert is necessary and
  sufficient. Step-0 rejections (§3.1) stand: iso-row flip
  invariant under deletion; C19 swap 16↔17 recomp still 6,
  `errors=[]` today.
- Fork gap confirmed: `verify_t16_v4.py` ll.1002–1009,
  `verify_t17_v4.py` ll.1027–1034 range-check-only; spec is
  right to flag, not silently sync. Note B1/B2 fixes must be
  ported too if main syncs forks later — the shadowing line
  exists in both forks by construction.

## 4. Landable form (main)

§2 with: `want_labels` in the note; `ker_no_iso_recomp=None`
sentinel gating note/equality/warn; trigger
`fam_counts["iso"]>0` for the order error, note gated to
field-or-iso; `isinstance(w,dict)` guards; header wording
"under grouped witness order". Acceptance §4 unchanged,
plus: M3 must produce the substring error with no traceback
(this is the B2 regression test), and self-test fixture note
must read `isoRows=['loc3_1']` (B1 regression test). Any
traceback = patch bug, stop per §4.

RESULT swarm116_verifier_patch_review verdict=do_not_land_as_written blockers=B1_labels_shadowed_l918_fixture_IndexError_C19_silent_wrong_label_use_want_labels,B2_recomp_undefined_on_skip_M3_NameError_sentinel_gate fixes=trigger_iso_only,dict_guard,note_gating,header_grouped_order_caveat mutations_M1_M3_isolating_confirmed M2_substring_necessary_confirmed regression=C19_6of52_rank46_C13_2_t16_3_t17_5_all_grouped_20of20 acceptance_set_complete forks_gap_confirmed iso_discharged=0 verifier_edited=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: spec's "in scope" claim for `labels` was wrong
  in a way only visible by tracing rebinding through the
  200-line witness loop; line-number citations in the spec
  were otherwise accurate.
- Guessed: nothing numerical — every value above re-measured
  on the pinned artefacts / replicated fixture via the
  verifier's own `verify`/`rank_f2`. Trigger-narrowing and
  note-gating are judgements, flagged for main.
- Rule that would help: patch specs that insert code into
  `verify()` must name each variable's last assignment line,
  not just its definition — measure: next verifier spec
  cites assignment lines for every name it reuses, catching
  shadowing before review.
