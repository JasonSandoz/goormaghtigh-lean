# swarm95 9/10 — swarm94 integration checklist for main (apply order)

Scope ONLY this file. Author: light reads/greps only — NO Lean/git/heavy/
GHA dispatch, no downloads, no other file edited, no self-test run
(memory tight; main runs the light checks named below). Audited
2026-12-21 ~09:51 PST against disk state at audit minute; re-verify
every pin/grep at apply minute — a mismatch is STOP/re-derive, never
stack a second apply. H2 OPEN; nothing below closes a curve/leaf by
itself; ceilings in each source sheet travel whole.

Artefacts audited (all of `drafts/swarm94_*`):
`swarm94_t12_shard0_precheck.md` (1/10), `swarm94_t9_bind_patch.md`
(2/10), `swarm94_b1c1_bank.md` (3/10), `swarm94_t18_run_id.md` (4/10),
`swarm94_coleman_land_prep.py` (5/10), `swarm94_t6_adapter.py` (6/10),
`swarm94_pronic_patch.md` (7/10), `swarm94_phi_shape.md` (8/10),
`swarm94_t18_wrapper_fix.md` (9/10), `swarm94_status_fold.md` (10/10).

## 0. Verdict table

| # | Item | State at audit | Class |
|---|------|----------------|-------|
| 1 | t12 shard 0 correction (run 50859032362) | landed EXIT:0, 16/16; STATUS fold still says MISSING | **correction, apply FIRST; DO NOT dispatch shard 0** |
| 2 | STATUS headline fold (84/55) | paste-ready block, but shard-0 clauses stale (see §1) and silent on B1/C1/t18-diag | paste-ready **only after §1 amendments** |
| 3 | pronic `Nat.prime_three` | unapplied: `h2_free_kills.lean:96` still `(by norm_num)` | **diff-ready, exact one line** |
| 4 | t9 bind/registry GRH label patch | unapplied: label-grep hits 7/2/7/6/1 across the 5 files | **diff-ready** (bind+registry); driver/gate/config = exact grep-list + canonical substitution, same sitting |
| 5 | t18 prod wrapper 64→80 + cap de-assert | unapplied: `ceil10(64…)` l.5, `TREE_CAP = 3600` l.53, `cap3600-frozen` l.344 | **diff-ready; authorises no launch** |
| 6 | Coleman Tier C land prep (t12+t5) | script in tree; no t12/t5 Coleman JSON in `drafts/` (only t7/t13/t19/t8) | runnable-ready, needs main's serial artefact download |
| 7 | t6 Coleman v1→v2 adapter | script in tree; no real t6 export to adapt yet | runnable-ready (`--self-test` first) |
| 8 | phi `--shape` H1–H9 + diag cards A/B | unapplied: no `--shape`/`SHAPES` in `drafts/gen_phi_bridge.py` | **spec-ready, NOT a literal diff** — one implementer assignment |
| 9 | B1 EXIT:0 / C1 EXIT:1 banking | no `banked_*50854335906*` / `*50854345325*` log in tree; C1 still 0 `import` lines (B1: 3) | bank-ready (sha-pinned); C1 fix **not** diff-ready (minimal import untested) |
| 10 | t18 diag run 50853836543 EXIT:4 | no `banked_*50853836543*` log in tree | bank-ready (sha-pinned); failure fold owed |

Apply order below is by hazard: stop a duplicate dispatch and a false
headline first, bank evidence, land the small exact diffs before any
run that would mint stale labels, then runnable scripts, then the
large spec, then md propagation in the same turn as each landing.

## 1. FIRST — t12 shard-0 correction + stale STATUS-fold lines

Fact (swarm94 1/10, supersedes swarm92/swarm93 "shard 0 missing"):
run **50859032362**, `target: drafts/bddf_t12_prod_shard0.gp`,
**EXIT:0**, `RESULT bddf_t12_production_gp shard=0 lo=0 hi=125000
primes=11730 candidates=11635 reduced=11635 skipped=0
elapsed_ms=37279 delta_paid=0 grh=1`. Shards 0–15 all EXIT:0,
union (0,2000000] contiguous, Σprimes=**148929** (=137199+11730),
Σcandidates=Σreduced=**148992** (=137357+11635), Σskipped=0.
Still `delta_paid=0 grh=1`; reduced=candidates forced under asserted
clgp=1; REDUCED alphas unscored; S_fin 1677323 scorer-only.
**Do NOT run the cap900 shard-0 dispatch command** quoted in
swarm94 1/10 / swarm93 — it duplicates 50859032362.

### 1a. Exact stale lines in `drafts/swarm94_status_fold.md` (do not paste as-is)

Line numbers are in the fold draft file; §1 block is the paste text,
§2/FOLD are main's instructions — all of these must be amended
before/at apply, or the fold mints the falsehood it exists to fix:

- ll.55–60: "shards 1–15 landed EXIT:0 covering (125000,2000000],
  Σprimes=137199, Σcandidates=Σreduced=137357 … shard 0 (0,125000]
  is MISSING (expected 11730 counted primes, … no landed RESULT)"
  → replace with 16/16, (0,2000000], Σprimes=148929,
  Σcandidates=Σreduced=148992, shard 0 = run 50859032362 EXIT:0 +
  RESULT above; keep "REDUCED alpha records not yet banked in-tree,
  alpha witnesses unverified" (still true — no shard slot.logs
  banked in tree at audit).
- ll.66–69: "Next t12 artefact is shard-0 RESULT+EXIT (pre-check no
  out-of-range shard-0 run first; frozen sketch cap900) + 16 banked
  slot.logs + scorer RESULT" → next artefact is **16 banked
  slot.logs + scorer RESULT only**; delete the dispatch clause.
- §2.2 ll.132–134: absence re-check "no t12 shard-0 RESULT" is
  already false → re-check instead: no
  `RESULT bddf_certified_scorer t=12`, no `RESULT t9_d1_bind pass=1`
  (those two absences stand), and shard-0 RESULT present as above.
- §2.3 l.140: propagate "t12 shard-0-missing state" → propagate
  "t12 16/16 shards EXIT:0, delta_paid=0 grh=1, scorer owed".
- §2.5 l.151: "t12 shard-0 dispatch (after dedupe pre-check) + bank
  16 slot.logs + scorer RESULT" → "bank 16 slot.logs (shard 0 =
  50859032362; shards 1–15 per swarm92 table: 50859041304,
  50859100746, 50859109588, 50859116416, 50859123149, 50859131135,
  50859137698, 50859145843, 50859153137, 50859050440, 50859057753,
  50859065622, 50859074393, 50859083047, 50859092293) + scorer
  RESULT; no shard dispatch".
- FOLD ll.165–166: "BDDF shards 1–15 EXIT:0 delta_paid=0 grh=1 with
  shard 0 (0,125000] missing" → 16/16 form as ll.55–60.
- FOLD l.175: "misses t12 infeasibility + shard-0 absence" →
  "…+ 16/16 shard state".
- FOLD l.182 measure: "STATUS head quotes 84/55 + cert=1 +
  shard-0-missing" → "…+ shard0=50859032362 EXIT:0 16/16".
- Not stale, keep verbatim: t12 full bnfcertify infeasible
  (50854910017 EXIT:124), delta_class(t12)≤B=2 OPEN, margin>0 =
  numeric WEAK gate only, margin≤0 = Jason/main decision, % 84/55
  (shard-0 landing moves no %: delta_paid=0, unscored — do not
  re-price on it).

Also stale by omission: the fold block never mentions B1 EXIT:0 /
C1 EXIT:1 (§6) or t18 diag EXIT:4 (§7). Main either adds one clause
each (statement-only / failed-statement / diag-failed ceilings
whole) or folds them in the same turn separately — do not let the
84/55 headline imply they are still "in flight/unknown".

### 1b. Files main touches + acceptance

- Touch: `STATUS.md` (corrected block above the 09:11 fold; fill
  time/head/in-flight at apply minute), then same-turn propagation
  `plan.md`, `README.md`, `OBLIGATIONS.md` (81→84, LTS 55, t9
  cert=1 scope, t12 16/16, pairing ceiling). Historical provenance
  labels verbatim.
- Bank: 16 t12 shard `slot.log`s into `drafts/` (slot.log only +
  sha256 each, delete bundles), then light scorer:
  `python3 drafts/bddf_certified_scorer.py --t12-log <16 banked logs>`
  — read margin/closes_numeric honestly; missing RESULT = failure.
- Acceptance greps (after fold):
  `grep -n '50859032362' STATUS.md` ≥1 hit with EXIT:0;
  `grep -n '148929' STATUS.md` ≥1; `grep -ni 'shard 0.*missing\|shard-0-missing\|shard 0.*MISSING' STATUS.md plan.md README.md OBLIGATIONS.md`
  = 0 hits in the new headline/propagation (older superseded folds
  below may retain history — check hits are not in the head block);
  `grep -n '84% unconditional' STATUS.md` in head block;
  scorer: `grep -h 'RESULT bddf_certified_scorer t=12' <scorer log>`
  present before any margin is quoted.

## 2. Pronic one-line patch (diff-ready; smallest, do early)

Source `drafts/swarm94_pronic_patch.md`. Pre-state verified at audit:
`h2_free_kills.lean:96` still
`have hp_eq : p = 3 := (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3`.
Main re-verifies sha256
`8830797dc12b81d26ce5009e4a80f71fbe5af42b984e5b3f7bcfedbd63718ece`
before applying; deviation = STOP. Patch is exactly
`(by norm_num)` → `Nat.prime_three` on that line only; no new
import; do not repo-wide sed lookalikes (sheet names them), do not
bundle the :83 `haveI` cosmetic.
- Touch: `h2_free_kills.lean` (1 line); then main dispatches topo
  rerun same turn (sheet acceptance), banks
  `drafts/banked_<date>_pronic4_<runid>.log`, folds
  STATUS/plan/OBLIGATIONS/README same turn.
- Acceptance greps: pre-dispatch
  `grep -n 'Nat.prime_three' h2_free_kills.lean` = line 96 hit;
  `grep -c 'prime_dvd_prime_iff_eq hp (by norm_num)' h2_free_kills.lean` = 0.
  Post-run, from banked log (conjunctive, sheet §Acceptance):
  post-patch pin `a206c2ad…c10894`, `BUILD end h2_free_kills rc=0`,
  zero `sorryAx`, `RESULT pronic_topo upto=9 ok=<k>/9` k≥5
  (9/9 + dispatch ok=1 + EXIT:0 = topo PASS, separate stronger claim).

## 3. t9 label patch (diff-ready; BEFORE any bind/registry run)

Source `drafts/swarm94_t9_bind_patch.md`. Authority: t9 cert=1 run
50854840015 EXIT:0, delta_class(t9)=0≤B=2, closes nothing.
Canonical: standing `GRH=1`/`grh=1` → `cert=1 delta_class=0
grh_field=0`. Unapplied at audit — label-grep hit counts:
`t9_d1_bind.py` 7, `t9_all_ker_witnesses.py` 2,
`t9_cond2_4coset_driver.py` 7, `t9_enlarged_cond2.py` 6,
`t9_t1_enlarged_config.json` 1.
- Touch (all five, one sitting — driver/gate output is echoed into
  the bind log): `drafts/t9_d1_bind.py`,
  `drafts/t9_all_ker_witnesses.py` (literal diff in sheet; registry
  ceiling becomes `delta_class_proved_by_registry=0`, do NOT flip
  `targets_T1_T2_witnessed`/`cond1_repair_claimed`),
  `drafts/t9_cond2_4coset_driver.py`, `drafts/t9_enlarged_cond2.py`,
  `drafts/t9_t1_enlarged_config.json` (exact grep-list + canonical
  substitution in sheet tail).
- Keep verbatim (provenance): bind l.95 survivor-RESULT regex,
  l.152 `record.get("GRH") == 1`, `t9_survivors.md:15`,
  `t9_t1_record.json:37`. Naive sed breaks the binding chain.
- Acceptance grep (sheet, verbatim gate — must return ONLY the
  provenance regex hit, line shifts +1 after docstring hunk):
  `grep -n -i 'GRH=1\|grh=1\|GRH-conditional\|certifyMode=0' drafts/t9_d1_bind.py drafts/t9_all_ker_witnesses.py drafts/t9_cond2_4coset_driver.py drafts/t9_enlarged_cond2.py drafts/t9_t1_enlarged_config.json`
  Any other hit = do not run bind. Then light bind → registry →
  enlarged-Γ diag in that order; bind log must contain
  `cert=1 delta_class=0 grh_field=0`, zero standing GRH=1 outside
  the quoted survivor line.

## 4. t18 wrapper fix (diff-ready; prevents a bad dispatch)

Source `drafts/swarm94_t18_wrapper_fix.md`; target
`drafts/t18_cond2_prod_wrapper.py` only. Two fixes: gate
`ceil10(64+Lmax+15)` → `ceil10(80+Lmax+15)` (T=80; 64-form Np is
10–20 low, never dispatch on it) and delete the asserted cap3600 —
tree cap becomes required env `T18_PROD_CAP` +
`T18_PROD_CAP_DECISION` (recorded Jason decision), fail-closed
EXIT:2, no default. Unapplied at audit (l.5/l.53/l.344 above).
- Acceptance greps (sheet post-apply checks):
  `grep -nE '64 \+ lmax|ceil10\(64|cap3600|TREE_CAP' drafts/t18_cond2_prod_wrapper.py` = 0 hits (don't touch sha pins);
  `grep -n '80 + lmax + 15\|ceil10(80' drafts/t18_cond2_prod_wrapper.py` hits gate+header;
  syntax-check; unset cap env ⇒ EXIT:2 before toy; 64-priced N ⇒
  EXIT:2 at `prod_n()`.
- Ceiling: diff authorises **no launch**. Dispatch still needs
  landed diag Lmax (the §7 subset diag FAILED EXIT:4 — its max
  loss 3626 is not a landed full-diag Lmax), Np from the 80-form,
  and Jason's recorded cap decision.

## 5. Runnable scripts (main runs; author ran neither)

### 5a. Coleman Tier C landing prep — `drafts/swarm94_coleman_land_prep.py`
Lands t12 (run 50855166975, GRH=1) + t5-poly (run 50856229496,
GRH=0) Stage-1 JSONs first; Tier C 0/5 landed, promotions/true-Ann/
closed=0 either way. Main: download artefact dirs **serially**
(parallel download truncated 5/6 historically), then
`python3 drafts/swarm94_coleman_land_prep.py --self-test`, check-only
run with `--src-dir` ×2, then `--land` (sha-verify → validator
`--strict` → binding mutations must REJECT → copy to canonical
`drafts/` name → re-verify). Sha mismatch = STOP, never substitute.
- Touch on `--land`: the two canonical Coleman JSONs in `drafts/`
  only (t5 canonical name drops `_gha2`); then STATUS fold.
- Acceptance: one `RESULT swarm94_coleman_land row=…` per row +
  summary `ok=1`, EXIT:0; missing RESULT = failure. Validator FAIL
  demotes that row only. Grep after:
  `ls drafts/coleman_t12*.json drafts/coleman_t5*.json` present and
  `grep -c 'stage1=1 true_ann=0' <land log>` matches rows landed.

### 5b. t6 adapter — `drafts/swarm94_t6_adapter.py`
Pure v1 scalar-c0 → v2 dict-c0 shape change (`ramified_y1_W0` →
`ramified_y1`), numbers verbatim, ambiguity rejected, idempotent.
No real t6 export exists yet, so this is readiness, not a landing.
- Touch: nothing until a real t6 v1 JSON exists; then adapted
  output is a new file (`-o` refuses overwrite), input unmutated.
- Acceptance: `python3 drafts/swarm94_t6_adapter.py --self-test`
  ⇒ `RESULT swarm94_t6_adapter self_test=1 pass=1`, EXIT:0; real
  export scored adapter → `coleman_validator_v2.py --strict` with
  0 manual edits. Adapter pass certifies nothing; Stage-1 ≠ true-Ann.

## 6. Bank B1/C1 + t18-diag slot.logs; C1 import fix (not diff-ready)

- B1 run 50854335906: slot.log EXIT:0 at a8ca981, 1760 B, sha256
  `c5187f38bb535189c45616b67c300344a4a506f4bfaf3b2d7f563977ba9dac0a`
  → bank `drafts/banked_20261221_theory_b1_50854335906.log`.
  B1 statement CHECKED, discharge still owed; pays zero math debt.
- C1 run 50854345325: slot.log EXIT:1 at a8ca981, 8474 B, sha256
  `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`
  → bank `drafts/banked_20261221_theory_c1_50854345325.log`.
  C1 FAILED/UNCHECKED, root cause 0 imports (verified at audit).
  Fix owed before any consumer cites C1: main preflights the exact
  minimal Mathlib import (untested in sheet — not diff-ready),
  edits `drafts/theory_c1_coleman.lean`, redispatches lean slot,
  banks new EXIT+sha. Never quote C1 as checked meanwhile.
- t18 diag run 50853836543 (e5bc2e9): toy+calib RESULT pass EXIT:0,
  tree no RESULT, FAIL halve rep16 depth0, **EXIT:4**, elapsed
  1005s, export absent, no cond2 claim → bank slot.log only as
  `drafts/banked_20261221_t18diag_50853836543.log`, 21,582 B,
  sha256 `fda65230e4880018e0c12b4ed22aa096930ffc04369cafc2c8050ba1d234eadc`.
  N>7500 rerun is Jason's call (outside authorised 6500–7500 band).
- Acceptance greps: `sha256sum` of each banked log equals its pin
  above; `grep -h '^EXIT:' drafts/banked_20261221_theory_b1_50854335906.log drafts/banked_20261221_theory_c1_50854345325.log drafts/banked_20261221_t18diag_50853836543.log`
  = EXIT:0 / EXIT:1 / EXIT:4 respectively; pre-redispatch
  `grep -c '^import' drafts/theory_c1_coleman.lean` ≥1. Scoring is
  by slot.log EXIT, never workflow conclusion.

## 7. Phi `--shape` (spec-ready only; largest item, schedule as assignment)

Source `drafts/swarm94_phi_shape.md` (H1–H9 re-anchored; swarm80 H9
line numbers stale, anchors by content+sha). Nothing applied since
swarm80; phi t10 Lean-UNCHECKED; un-reshaped full re-dispatch
forbidden (local OOM EXIT:-9; GHA SIGTERM/VOID). This is **not** a
paste-able diff: one main-serialised implementer writes H1–H9.
- Touch: `drafts/gen_phi_bridge.py` (H1–H8),
  `.github/workflows/heavy-slot.yml` (H9 tee/PIPESTATUS, all four
  branches incl. sage), generated diagnostic `.lean` files.
  Canonical `drafts/h2_phi_t10_bridge.lean` never hand-edited.
- Acceptance, in ladder order (sheet §2, stop on fail): pre-apply
  pins re-recorded (generator sha256 `5d2bbc60…dbdf7`, canonical
  `e98d6cac…da053`, workflow `e38ab802…ddf05`); `--shape full` to
  temp path byte-identical to canonical pin, `--check` PASS;
  cheap/row4/row4staged/diag shapes generate+check, non-full
  headers diagnostic-only; negative tests REFUSE (marker/bit/mask
  corruption, path-guard violations). Greps:
  `grep -n 'SHAPES' drafts/gen_phi_bridge.py` ≥1;
  `grep -n 'PIPESTATUS' .github/workflows/heavy-slot.yml` = 4
  branches; canonical sha unchanged.
- Only then dispatch A diag-cheap, then B row4staged, per sheet
  §3/§4 cards (inner 3300 < job 60m; 13 / 14 markers in order;
  banked EXIT:0 + elapsed + RSS + head + all markers; conclusion
  alone ≠ acceptance). Ceiling: t10 finite layer only, GRH/delta
  unmoved, native_decide forbidden. No further phi state sheets —
  next phi artefact is the applied patch or a banked slot.log.

## 8. Same-turn md propagation + commit discipline

Per landing above, main updates STATUS.md + plan.md/README.md/
OBLIGATIONS.md (and agents.md only if a rule changes) in the same
turn, superseding in place, labels/ceilings whole; commit/push only
within Jason's standing H2 approval, per-unit. Jason decisions
still owed and untouched by this checklist: t15 ceiling, D2 t10
quotient cap900, t18 prod cap (§4) and any N>7500 (§6), R3,
cap raises generally (caps frozen), per-unit pushes.
Final acceptance sweep before reporting integration done:
`grep -n '84% unconditional' STATUS.md` (head),
`grep -n '50859032362' STATUS.md`,
`grep -n 'Nat.prime_three' h2_free_kills.lean`,
t9 label gate (§3) = 1 provenance hit,
t18 wrapper gate (§4) = 0 hits — each either green or explicitly
reported as not-yet-applied with its blocker; never report a sheet
as applied because it exists.

Friction footer:
- Trouble: swarm94 ran as 10 parallel sheets, so 10/10 (STATUS fold)
  was drafted against the pre-1/10 world and would have pasted
  "shard 0 MISSING" + a duplicate-dispatch next-step into the
  headline the same hour 1/10 proved 16/16 EXIT:0; likewise the
  fold omits 3/10+4/10 outcomes. Parallel sheets cannot see each
  other, so integration is a real step, not a formality.
- Smallest fixing rule: every swarm's last slot is an integration
  checklist (this shape) that re-greps each sibling artefact
  against disk, classifies diff-ready vs spec-ready vs bank-ready,
  and lists stale lines in any fold draft by line number; main
  applies in that order and never pastes a fold draft unamended.
  Fold drafts must carry an "absences re-checked at apply minute"
  list — and the integrator checks it, since authors can't.
- Measure: zero duplicate dispatches and zero stale-absence
  headlines from swarm94; next swarm's fold draft needs ≤1 stale
  line found at integration. Secondary friction: three of ten
  artefacts (pronic, phi, Coleman landing) are re-verifications of
  fixes specified in earlier swarms — sheets are cheap, applying
  is the bottleneck; if swarm96 staffs any of §§2/5a/7 as a
  re-check instead of the apply/run, that is the friction repeating.
