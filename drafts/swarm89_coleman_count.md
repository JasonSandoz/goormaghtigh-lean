# swarm89 7/10 — Coleman Stage-1 count recount

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Sources: `drafts/swarm88_coleman_prec12.md`,
`drafts/swarm88_latest3.md`, `drafts/coleman_results_0920.md`,
`drafts/coleman_remaining.md`, banked slot logs
`drafts/banked_20261221_coleman_*.log`, in-tree JSON listing.
Run/head/RESULT quoted as triples; tier quoted with every PASS.

## Recount: Stage-1 = 9; promotions / true-Ann / closed = 0

Universe = 16 Coleman curves: Branch B C7/C13/C19 + Branch A
t4,t5,t6,t8,t9,t10,t11,t12,t14,t15,t16,t17,t18
(`coleman_remaining.md`). Excluded, no slot: t7/t13/t19
(= C7/C13/C19 duplicates), t20/t21 wiring-only, t22 eliminated,
t3 separate small-t sieve design. Stage-1 closes no curve/leaf;
GRH/true_ann labels ride every row.

| # | curve | evidence | tier |
|---|---|---|---|
| 1–3 | C7, C13, C19 | in-tree `coleman_t{7,13,19}_p3_logD0_export.json` | old rows; C19 `ortho_mod_ok=false` caveat stands (below) |
| 4 | t8 | in-tree `coleman_t8_p3_logD0_export_v2.json`, validator log EXIT:0 `FULL_STAGE1_EXPORT` | validator PASS on disk; no mutation quoted |
| 5 | t10 | 50855146595 @`10b5dbc` prec10/guard15 kernel_dim=17 stable=1 ortho=1 GRH=1 | **full bundle**: validator `PASS_ALL_DISKS` + mutation rejected; JSON sha `013e34e5…b5e0`, not in-tree |
| 6 | t12 | 50855166975 @`10b5dbc` p5 prec10 kernel_dim=21 stable=1 ortho=1 GRH=1 | exporter-only; sha `6c05ad93…0067d`, JSON not in-tree |
| 7 | t5 poly | 50856229496 @`983bfd9` p5 prec10 kernel_dim=7 `PASS_ALPHA0_C0_POLYGON_V1` c0_v5=1,1 GRH=0 stable=1 ortho=1 | exporter-only; sha `1f2e9941…58147`, JSON not in-tree |
| 8 | t6 poly | 50856235692 @`983bfd9` p5 prec10 kernel_dim=9 `PASS_ALPHA0_C0_POLYGON_V1` stable=1 ortho=1 (RESULT has no GRH/schema field; ambient GRH=0 certify-backed, zero-slack kerDim=3=thr) | exporter-only, v1 scalar-c0 schema caveat; sha `ebcc3e0b…cf85`, JSON not in-tree |
| 9 | **t11 prec12 (new since swarm88's 8)** | 50856548133 @`6f1106b` p3 **prec12/guard20** kernel_dim=19 alpha0_hol_mod3=1 GRH=1 stable=1 ortho=1 EXIT:0 120s (`banked_20261221_coleman_t11p12_50856548133.log`) | exporter-only; JSON written in runner, not in-tree, no sha quoted in log |

Count check: 4 (pre-2026-12-21) + t10 = 5 (swarm87) + t12/t5/t6
= 8 (swarm88) + t11 = **9**. No other new export is banked:
50856555637 (sage @`6f1106b`, in-progress at swarm88_latest3,
identity owned by swarm89_latest4) is **not counted** — if it
lands as t14 prec12, count becomes 10 only on its slot.log
RESULT, not on inference.

## t11 prec12 reading (swarm88 pre-register, resolved)

- Swarm88 pre-registered: ortho=1 stable=1 at prec12 = fix
  confirmed; dot at 3^11 = shortfall moved, revert
  prec10/internal16. Outcome is the first branch: prec10
  ortho=0 (50855175051, dot=3^9 rows 15/16/18) → prec12/guard20/
  internal12 ortho=1 stable=1. **Prec12 remedy confirmed for
  t11; no revert, no prec14.**
- Caveats that travel: (i) stability is **guard-span**
  stability (combo match mod prec), weaker than old single-row
  row-stability — promotion must not inherit it silently;
  (ii) prec12 breaks the frozen-prec10 assumption — validator
  v2 accepts any guard>prec, but any promotion consumer
  assuming K=10 must be checked; (iii) GRH=1, Stage-1,
  true_ann=0, cond2 for t11 is landed GRH-conditional
  (Stage-1, not true-annihilator) per standing state.
- t5/t6 polygon: unchanged from swarm88 — c0 vanishes mod 5
  structurally, `c0-polygon-v1` at unchanged prec10; swarm87's
  drift/empty-polygon diagnoses remain retracted. t6 RESULT
  still prints stale `gate=alpha0_unit+c0_unit` on a polygon
  PASS and lacks GRH/schema fields.

## Validator tiers (never bare "PASS")

- **Tier A, full bundle (exporter + validator --strict PASS +
  mutation rejected): t10 only** among the five new exports.
- **Tier B, validator PASS on disk, mutation not quoted: t8**
  (2026-12-20 log). C7/C13/C19 are pre-bundle rows; do not
  retro-quote them as bundle PASS.
- **Tier C, exporter-only PASS, validator+mutation+JSON
  landing all owed: t12, t5, t6, t11** (t6 additionally needs
  v1→v2 dict-c0 adapter or validator-v1 path; t11 needs
  prec12/K=12 consumer check). Landing = copy scoped JSON
  from artefact, sha-verify (t11 sha must be taken from
  artefact — slot log quotes none), then validator+mutation
  in bundle shape. Count stays 9 whatever the validator says;
  a validator FAIL demotes tier, it does not un-bank the run.
- **C19 conforming re-export still owed and now has a failed
  attempt**: 50855187022 @`10b5dbc` `coleman_c19_reexport.py`
  EXIT:1, `entry known only to precision 11 < prec 12; refusing
  to lift a garbage top digit (raise internal_guard, do not
  emit)`, 344s. Honest refusal, no garbage emitted; C19 stays
  counted with `ortho_mod_ok=false` caveat, re-export needs
  internal_guard raised before retry — same top-digit family
  as t11, opposite knob (internal, not prec).

## Promotions: 0, and Stage-1 growth does not move it

Promotions / true-Ann / Coleman-closed = **0** at Stage-1=9,
same as at 4. t8 promotion chain is still the template and
still gated at Gate1 (main-owned exact-text apply,
swarm83: sources byte-identical to pre-gate, 11/11 picks
None, generator pin intact) — five new Stage-1 rows queue
behind it, none leapfrogs it. Every promotion additionally
needs true-ann intersection recomputation + theory fields
(B1/B2/C1/C2, S1a/S1c) + serialized Lean EXIT:0 + axioms +
binding mutations. Quote "9 Stage-1, 0 promotions" as one
sentence; either half alone misleads.

## Remaining curves: 7 of 16 have no Stage-1 export

- **t14** — nearest: prec10 50855181061 stable=0 ortho=1
  kernel_dim=25 EXIT:1, reclassified single-row-match
  artefact; prec12/guard20 + guard-span defaults already in
  exporter @`6f1106b`, bundle dispatch owed (or already the
  unidentified in-progress run — latest4 owns identity).
  GRH=1, cond2 landed GRH-conditional.
- **t15, t18** (p5) and **t16, t17** (p3) — no exporter run
  banked; cond2 also still owed for t15–t18, so export alone
  promotes nothing. t16/t17 additionally iso-gated
  (kerDimUpper labels). Order per remaining sheet: cond2
  rollout and exports interleaved, t18 last-but-not-starved.
- **t4** — no Coleman export (cond2 row is in the 69-thm
  bridge; that is Stoll, not Coleman). Unconditional ambient.
- **t9** — **do not queue**: cond1=0 genuine blocks halving;
  row shape depends on rescue exit (enlarged-Γ/Coleman rescue
  undecided). Counted in the 7, but not dispatchable.

Next, in order: (1) land + bundle-validate t11/t12/t5/t6
JSONs (Tier C→A); (2) t14 prec12 bundle dispatch if
50856555637 is not already it; (3) C19 re-export with raised
internal_guard; (4) t15–t18/t4 exporters as cond2 allows;
(5) t8 Gate1 (main) — the only promotion-critical item,
unaffected by (1)–(4).

FOLD: Coleman Stage-1 recount = 9/16 (C7/C13/C19/t8 in-tree +
t10 full-bundle + t12/t5-poly/t6-poly/t11-prec12 exporter-only,
JSONs not in-tree), promotions/true-Ann/closed = 0. New since
swarm88's 8: t11 50856548133 @6f1106b prec12/guard20
kernel_dim=19 stable=1 ortho=1 GRH=1 EXIT:0 — swarm88
pre-register resolved as fix-confirmed (not dot-at-3^11), with
guard-span-stability + K=12-consumer caveats travelling.
Validator tiers: A bundle = t10 only; B validator-on-disk =
t8; C exporter-only owed validator/mutation/landing =
t12/t5/t6/t11 (t6 v1-c0 adapter, t11 sha from artefact).
C19 re-export 50855187022 EXIT:1 precision-11<12 honest
refusal — caveat stands, retry needs raised internal_guard.
Remaining 7: t14 (prec12 bundle owed; unidentified
50856555637 not counted), t15/t16/t17/t18 (export + cond2
owed), t4 (no export), t9 (rescue-blocked, do not queue).
t8 Gate1 still the sole promotion gate; Stage-1 growth moves
no promotion number.
Friction: (1) count moved 4→5→8→9 across three swarms while
four of five new JSONs never landed in-tree and t11's slot
log quotes no sha — "banked" currently means artefact-only;
rule: a Stage-1 count increment folds only with in-tree JSON
path + sha256 or explicit `artefact-only, landing owed`
tag per row (this sheet tags; measure next count sheet has
0 untagged rows). (2) t11 prec12 PASS arrived while swarm88
still described prec12 as "not yet run" — sheets describing
a remedy as untested must carry an expiry/run-id watch, else
the next swarm re-prices a settled bet. (3) RESULT schema
drift persists (t6 no GRH/schema, stale gate string; t11 no
sha) — unify exporter RESULT fields before t14/t15 dispatch
manufactures more variants.
