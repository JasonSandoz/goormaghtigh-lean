# swarm90 6/10 — Coleman Stage-1 recount incl t14 prec12

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Sources: `drafts/swarm89_coleman_count.md` (Stage-1=9),
`drafts/swarm89_latest4.md` (t14 run identification/RESULT),
banked slot logs `drafts/banked_20261221_coleman_*.log`,
in-tree JSON listing (re-checked this sheet). Run/head/RESULT
quoted as triples; tier quoted with every PASS.

## Recount: Stage-1 = 10/16; promotions / true-Ann / closed = 0

Universe = 16 Coleman curves: Branch B C7/C13/C19 + Branch A
t4,t5,t6,t8,t9,t10,t11,t12,t14,t15,t16,t17,t18. Excluded, no
slot: t7/t13/t19 (= C7/C13/C19 duplicates), t20/t21 wiring-only,
t22 eliminated, t3 separate small-t sieve. Stage-1 closes no
curve/leaf; GRH/true_ann labels ride every row.

| # | curve | evidence | tier |
|---|---|---|---|
| 1–3 | C7, C13, C19 | in-tree `coleman_t{7,13,19}_p3_logD0_export.json` | pre-bundle rows; C19 `ortho_mod_ok=false` caveat stands |
| 4 | t8 | in-tree `coleman_t8_p3_logD0_export_v2.json`, validator EXIT:0 `FULL_STAGE1_EXPORT` | Tier B: validator PASS on disk, no mutation quoted |
| 5 | t10 | 50855146595 @`10b5dbc` prec10/guard15 kernel_dim=17 stable=1 ortho=1 GRH=1 | **Tier A full bundle**: validator `PASS_ALL_DISKS` + mutation rejected; sha `013e34e5…b5e0`, JSON not in-tree |
| 6 | t12 | 50855166975 @`10b5dbc` p5 prec10 kernel_dim=21 stable=1 ortho=1 GRH=1 | Tier C exporter-only; sha `6c05ad93…0067d`, JSON not in-tree |
| 7 | t5 poly | 50856229496 @`983bfd9` p5 prec10 kernel_dim=7 `PASS_ALPHA0_C0_POLYGON_V1` c0_v5=1,1 GRH=0 stable=1 ortho=1 | Tier C exporter-only; sha `1f2e9941…58147`, JSON not in-tree |
| 8 | t6 poly | 50856235692 @`983bfd9` p5 prec10 kernel_dim=9 `PASS_ALPHA0_C0_POLYGON_V1` stable=1 ortho=1, no GRH/schema field (ambient GRH=0, zero-slack kerDim=3=thr) | Tier C exporter-only, v1 scalar-c0 caveat; sha `ebcc3e0b…cf85`, JSON not in-tree |
| 9 | t11 prec12 | 50856548133 @`6f1106b` p3 prec12/guard20 kernel_dim=19 alpha0_hol_mod3=1 GRH=1 stable=1 ortho=1 EXIT:0 | Tier C exporter-only; JSON in runner, not in-tree, no sha in slot log |
| 10 | **t14 prec12 (new since swarm89's 9)** | 50856555637 @`6f1106bd` sage `coleman_t14_export.py` prec12/guard20 kernel_dim=25 alpha0_hol_mod3=1 alpha0_pass_rows=1 A_full_pass_rows=25 gate_row=0 GRH=1 stable=1 ortho=1 EXIT:0, slot 347s (`swarm89_latest4.md`) | Tier C exporter-only; JSON `coleman_t14_p3_logD0_export.json` written in runner, not in-tree, no sha/validator/mutation quoted |

Count check: 4 (pre-2026-12-21) + t10 = 5 (swarm87) +
t12/t5/t6 = 8 (swarm88) + t11 = 9 (swarm89) + t14 = **10**.
This resolves swarm89's open identity question: 50856555637
*was* the t14 prec12 run, and it landed EXIT:0 — count moves
on its RESULT, exactly as swarm89 pre-registered. No other
new Coleman export is banked in drafts/logs at this fold;
in-tree JSONs remain exactly the original four (C7/C13/C19/t8,
re-listed this sheet) — **6 of 10 Stage-1 rows are
artefact-only, landing owed**.

## t14 prec12 reading: prec12 remedy now 2-for-2

- Prior t14: 50855181061 prec10/guard15 kernel_dim=25
  stable=0 ortho=1 EXIT:1, reclassified single-row-match
  artefact. At prec12/guard20 + guard-span combo match:
  stable=1 ortho=1, kernel_dim=25 at both prec and guard
  (`mv=-5 s=5` per latest4). Same fix, same outcome as t11
  (ortho 0→1). **Prec12/guard20/internal12 + guard-span is
  the settled default for the p3 ortho/stable-shortfall
  family; no prec14, no revert.** Remaining p3 curves
  (t16/t17) should dispatch at these defaults first try,
  not prec10-then-fix.
- Caveats travel unchanged: (i) stability is **guard-span**
  stability (combo match mod prec), weaker than old
  single-row row-stability — promotion must not inherit it
  silently; (ii) prec12 breaks frozen-prec10 — validator v2
  accepts any guard>prec, but any promotion consumer
  assuming K=10 must be checked (now two rows, t11+t14,
  carry K=12); (iii) GRH=1, Stage-1, true_ann=0; t14 cond2
  is landed GRH-conditional (Stage-1, not true-annihilator)
  per standing state, so t14 joins t10/t11/t12 as
  export+cond2 both present, promotion still gated below.

## Validator tiers (never bare "PASS")

- **Tier A, full bundle (exporter + validator --strict PASS +
  mutation rejected): t10 only.** (Field anomaly worth one
  line: banked t10 log's validator RESULT prints `pass=0`
  alongside `verdict=PASS_ALL_DISKS`, while dispatch RESULT
  says `validator=pass ok=1` — quote verdict+dispatch, not
  the pass field, until exporter/validator field is fixed.)
- **Tier B, validator PASS on disk, mutation not quoted: t8.**
  C7/C13/C19 are pre-bundle; do not retro-quote as bundle.
- **Tier C, exporter-only, validator+mutation+JSON landing
  all owed: t12, t5, t6, t11, t14** (5 rows; t6 additionally
  v1→v2 dict-c0 adapter or validator-v1 path; t11/t14
  prec12/K=12 consumer check; t11/t14 shas must be taken
  from artefact — neither slot log/extraction quotes one).
  Landing = copy scoped JSON from artefact, sha-verify, then
  validator+mutation in bundle (t10) shape. A validator FAIL
  demotes tier; it does not un-bank the run or move count.
- **C19 conforming re-export still owed**, failed attempt
  stands: 50855187022 @`10b5dbc` EXIT:1, `entry known only
  to precision 11 < prec 12; refusing to lift a garbage top
  digit`, 344s. Retry needs raised internal_guard (opposite
  knob from t11/t14: internal, not prec). C19 stays counted
  with `ortho_mod_ok=false` caveat.

## Promotion gate: 0, and Stage-1=10 does not move it

Promotions / true-Ann / Coleman-closed = **0**, same as at
Stage-1=4. The gate stack, in order, none leapfrogged by new
exports: (1) **t8 Gate1** — main-owned exact-text apply,
still the template and sole promotion-critical item
(swarm83: sources byte-identical to pre-gate, 11/11 picks
None, generator pin intact); (2) per-curve true-annihilator
intersection recomputation (Stage-1 gate row ≠ true Ann);
(3) theory fields B1/B2/C1/C2 + S1a/S1c identification;
(4) serialized Lean EXIT:0 (main only) + axioms check;
(5) binding mutations. Six artefact-only rows additionally
cannot even enter (2) until JSONs land + Tier C→A validates.
Quote "10 Stage-1, 0 promotions" as one sentence; either
half alone misleads. GRH labels: of the 10, unconditional
ambient = C7/t8/t5/t6; GRH=1 = C13/C19/t10/t11/t12/t14 —
Stage-1 completion does not touch delta_class/GRH removal.

## Remaining: 6 of 16 have no Stage-1 export

- **t15, t18** (p5) and **t16, t17** (p3) — no exporter run
  banked; cond2 also still owed for t15–t18, so export alone
  promotes nothing. t16/t17 additionally iso-gated
  (kerDimUpper labels; quote upper, never bare kerDim).
  Dispatch shape now settled: p3 at prec12/guard20/
  guard-span defaults (t11/t14 precedent), p5 polygon-aware
  gate available (t5/t6 precedent) if c0 vanishes mod 5;
  bundle shape (exporter+validator+mutation+sha in-slot)
  mandatory — Tier C must stop growing. t18 last-but-not-
  starved (critical path, no spectral height bound).
- **t4** — no Coleman export (its cond2 row in the 69-thm
  bridge is Stoll, not Coleman). Unconditional ambient;
  cheapest remaining unconditional row, queue ahead of
  GRH rows if slot contention.
- **t9** — **do not queue**: cond1=0 genuine blocks halving;
  row shape depends on rescue exit (enlarged-Γ/Coleman
  rescue undecided). Counted in the 6, not dispatchable.

Next, in order: (1) land + bundle-validate the 5 Tier-C
JSONs (t12/t5/t6/t11/t14) — landing debt, not new exports,
is now the Coleman bottleneck; (2) C19 re-export with raised
internal_guard; (3) t4 + t15–t18 exporters in bundle shape
as cond2 allows (p3 prec12 defaults, p5 polygon-aware);
(4) t8 Gate1 (main) — only promotion-critical item,
unaffected by (1)–(3); (5) t9 only on rescue exit.

FOLD: Coleman Stage-1 recount = 10/16 (C7/C13/C19/t8 in-tree
+ t10 Tier-A full-bundle + t12/t5-poly/t6-poly/t11-prec12/
t14-prec12 Tier-C exporter-only, JSONs artefact-only),
promotions/true-Ann/closed = 0. New since swarm89's 9: t14
50856555637 @6f1106bd prec12/guard20 kernel_dim=25 stable=1
ortho=1 GRH=1 EXIT:0 (flips 50855181061 prec10 stable=0) —
prec12/guard-span remedy now 2-for-2 (t11 ortho, t14
stable), settled p3 default, guard-span + K=12 caveats
travelling. Validator tiers: A = t10 only (pass=0 field
anomaly vs PASS_ALL_DISKS verdict); B = t8; C owed
validator/mutation/landing = t12/t5/t6/t11/t14 (t11/t14 sha
from artefact); C19 re-export EXIT:1 precision-11<12,
internal_guard raise owed. Remaining 6: t15/t16/t17/t18
(export + cond2 owed; t16/t17 iso-gated), t4 (no export,
unconditional), t9 (rescue-blocked, do not queue).
Promotion gate unchanged: t8 Gate1 (main) → true-ann →
theory B1/B2/C1/C2 → serialized Lean + axioms + mutations;
Stage-1 growth moves no promotion number.
Friction: (1) 6/10 Stage-1 JSONs still artefact-only and
t14, like t11, folded with no sha quoted — swarm89's rule
(count increment folds only with in-tree path+sha or explicit
artefact-only tag) held via tagging, but landing debt grew
5→6 anyway; rule upgrade: no *new* Coleman dispatch while
Tier-C landing backlog >0 unless bundle-shaped (validator+
mutation+sha in-slot, t10 shape) — measure: next count sheet
Tier-C ≤5 and falling. (2) t10 validator RESULT `pass=0`
next to `verdict=PASS_ALL_DISKS` is a fold-trap of the same
family as sentinel `-1` — RESULT boolean fields must agree
with verdict string or be dropped. (3) t14 identity was
"unidentified in-progress" in swarm88, resolved only in
swarm89_latest4 — dispatcher run-id→target ledger at dispatch
time still unapplied (4th+ sweep); measure next sweep 0
unidentified Coleman runs.
