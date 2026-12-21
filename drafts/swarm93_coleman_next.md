# swarm93 5/10 — Coleman true-annihilator / Tier C next (t5/t6/t11/t12/t14)

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Sources: `drafts/swarm92_coleman_tierc.md`, `drafts/swarm90_coleman10.md`,
`drafts/swarm92_critical2.md` (critical path), banked Coleman logs,
in-tree JSON re-listing this sheet, `drafts/coleman_validator_v2.py`
(CLI tail), `drafts/coleman_promotions_queue.py` (header/CURVES).
Run/head/RESULT as triples; tier with every PASS.

## Landing state: 0/5 Tier C landed — unchanged swarm90→92→93

Re-listed this sheet: in-tree Coleman export JSONs are still exactly
four — `coleman_t{7,13,19}_p3_logD0_export.json` +
`coleman_t8_p3_logD0_export_v2.json`. No file newer than
`swarm92_coleman_tierc.md` is a Coleman landing (only delta/bddf/
swarm92-93 sheets). **Stage-1 = 10/16 counting artefact-only rows,
4/16 in-tree; promotions / true-Ann / Coleman-closed = 0.**
Quote both halves together; either alone misleads (swarm90 rule,
and note swarm92_critical2's "Stage-1 exports = 4" is the in-tree
count, not a recount dispute).

| curve | run / head | RESULT (exporter, Tier C) | sha | landing owed |
|---|---|---|---|---|
| t12 | 50855166975 @`10b5dbc` | p5 prec10 kernel_dim=21 stable=1 ortho=1 GRH=1 | `6c05ad93…0067d` | copy JSON, sha-verify, validator --strict, mutation |
| t5 poly | 50856229496 @`983bfd9` | p5 prec10 kernel_dim=7 `PASS_ALPHA0_C0_POLYGON_V1` c0_v5=1,1 GRH=0 stable=1 ortho=1 | `1f2e9941…58147` | same |
| t6 poly | 50856235692 @`983bfd9` | p5 prec10 kernel_dim=9 `PASS_ALPHA0_C0_POLYGON_V1` stable=1 ortho=1, no GRH/schema field (ambient GRH=0, zero-slack kerDim=3=thr) | `ebcc3e0b…cf85` | same **+ v1 scalar-c0 → v2 dict-c0 adapter or validator-v1 path first** |
| t11 prec12 | 50856548133 @`6f1106b` | p3 prec12/guard20 kernel_dim=19 alpha0_hol_mod3=1 GRH=1 stable=1 ortho=1 EXIT:0 | **none quoted** | sha from artefact first, then same + K=12 consumer check |
| t14 prec12 | 50856555637 @`6f1106bd` | p3 prec12/guard20 kernel_dim=25 alpha0_hol_mod3=1 alpha0_pass_rows=1 A_full_pass_rows=25 gate_row=0 GRH=1 stable=1 ortho=1 EXIT:0 | **none quoted** | sha from artefact first, then same + K=12 consumer check |

Also artefact-only, outside this sheet's five: t10 Tier A
(50855146595, validator `PASS_ALL_DISKS` + mutation rejected,
sha `013e34e5…b5e0`, JSON not in-tree) — it is the bundle template,
and its JSON landing is owed too (6/10 Stage-1 rows not in-tree).
Cond2 halves already present for all five (t5/t6 certify-backed;
t11/t12/t14 GRH-conditional, Stage-1 not true-annihilator), so
landing + Tier C→A validation is the only missing input before
these rows can enter true-annihilator intersection recomputation
(`drafts/true_ann_intersection.py` exists; promotion =
Stage-1 export + cond1/cond2 recomputed there, per
`coleman_promotions_queue.py` header — closes no curve alone).

## Validator owed: tooling done, runs owed (5× --strict + mutation)

- Validator is in-tree and sufficient: `coleman_validator_v2.py
  [--strict] export.json`, exit 0 iff `PASS_ALL_DISKS` (and under
  --strict `FULL_STAGE1_EXPORT` completeness); accepts any
  guard>prec, so t11/t14 prec12 needs no validator change — the
  K=12 check is on downstream promotion consumers assuming frozen
  K=10, not on the validator. Its RESULT prints `stage1=1
  true_ann=0` — a validator PASS can never be quoted as true-Ann.
- Owed per row, in bundle (t10) shape, one slot each or paired:
  artefact copy → sha256 verify against table above (t11/t14: record
  sha from artefact) → `validator --strict` RESULT → binding
  mutation rejected → land JSON + RESULT/sha in drafts. Missing
  RESULT = failure.
- t6 is the only row where validator choice is itself owed:
  v2 expects `named_gate_row.c0 = {disk_id: int}` (validator
  header); t6 export is v1 scalar-c0. Either write the v1→v2
  adapter (code-only, dispatchable now, no artefact needed) or
  explicitly run the t6-specific validator path
  (`drafts/coleman_t6_validator.py` exists) and record why that
  suffices for Tier A. Do not run v2 blind on t6: a schema FAIL
  would be uninterpretable (demotes nothing, proves nothing).
- Pre-registered failure semantics: validator FAIL on landing
  demotes that row's tier only — exporter run stays banked,
  Stage-1 count stays 10. Sha mismatch on t12/t5/t6 = artefact ≠
  banked run: stop, never validate a substitute JSON under the
  banked run id. Guard-span stability caveat (t11/t14) and GRH=1
  labels travel into promotion; validator PASS does not discharge
  either.

## Bottleneck: two serial gates, neither is compute

1. **Artefact landing (Tier C five + t10).** Three rows carry shas;
   landing is copy + verify + validate + mutate — minutes once an
   owner with artefact access is assigned. It has now sat at 5
   across swarm90→92→93 because no swarm slot owns the copy
   (swarm92 friction, still unapplied). Until landed, these rows
   cannot enter true-ann recomputation at all.
2. **t8 Gate1 template (main-owned), sole promotion-critical item.**
   Critical path (swarm92_critical2): Sage smoke (t8 re-export) →
   main fills t8 MAIN_LABELS verbatim → fused emit `--check` →
   serialized Lean EXIT:0 → axioms + binding mutations; gate =
   α₀-unit/c_e Newton polygon, j0 banned. Promotions stay 0 until
   this lands, however many Tier C rows validate; replication to
   t5/t6/t11/t12/t14 copies its shape, so a shape defect found
   late multiplies. Landing (1) and Gate1 (2) are independent —
   run in parallel, neither waits for the other.
3. Behind both: theory fields B1/B2/C1/C2 + S1a/S1c, serialized
   Lean + axioms per curve. Not dispatchable from this sheet.

Not bottlenecks / do not queue: new Coleman exports while Tier-C
backlog >0 unless bundle-shaped in-slot (swarm90 rule — t15–t18/t4
exporters wait or bundle); t9 (cond1=0 rescue-blocked); C19
conforming re-export (50855187022 EXIT:1 precision 11<12, raise
internal_guard) is owed but off this sheet's critical path.

## Next dispatchable (parent assigns; author dispatched nothing)

In order, each with RESULT+sha+validator+mutation acceptance:
1. **Land t12 + t5** (cleanest: sha in hand, no schema/prec caveat)
   — pipeline proof for the landing slot; also land t10 JSON
   (Tier A, sha in hand) in the same slot if artefact access allows.
2. **Land t11 + t14** — sha from artefact recorded first, then
   validator --strict + mutation + K=12 consumer grep/check.
3. **t6 adapter** (code-only, can start before artefact access):
   v1 scalar-c0 → v2 dict-c0 adapter + self-test, or written
   validator-v1-path decision; then land t6 as in (1).
4. **t8 Gate1** stays main's serialized slot — not a swarm dispatch;
   swarm-side prep only if main asks (labels/emit shape audit).
Measure next Coleman sheet: Tier C ≤2 and falling, 0 rows without
sha, in-tree JSONs ≥7. If still 0/5, landing-slot rule has failed
a third time and needs a named owner, not another recount sheet.

FOLD: Coleman Tier C landing unchanged swarm90→93: 0/5 landed,
in-tree JSONs still exactly C7/C13/C19/t8 (Stage-1 10/16
artefact-counted, 4/16 in-tree, promotions/true-Ann/closed=0).
t12 50855166975 sha 6c05ad93…0067d, t5-poly 50856229496 sha
1f2e9941…58147, t6-poly 50856235692 sha ebcc3e0b…cf85 (v1-c0
adapter owed), t11-prec12 50856548133 + t14-prec12 50856555637
(no sha quoted) all Tier C exporter-only; validator v2 in-tree
(--strict, PASS_ALL_DISKS+FULL_STAGE1, prints true_ann=0),
validator+mutation+landing owed 5× (+t10 Tier-A JSON landing).
Cond2 halves present for all five, so landing is the only
missing input to true-ann intersection recomputation.
Bottleneck = artefact landing (no owner slot, 3rd sweep at 5)
in parallel with main-owned t8 Gate1 template (sole
promotion-critical item; promotions=0 until it lands), not
compute. Next dispatchable: land t12+t5 (+t10) → t11+t14
(sha-from-artefact, K=12 check) → t6 adapter (code-only, start
now) then land; no new exports while backlog >0 unless
bundle-shaped. Validator FAIL demotes tier only; sha mismatch
= stop, no substitute JSON.
Friction: (1) third consecutive recount of an unchanged 0/5 —
recount sheets are substituting for the landing slot they keep
recommending; rule: next swarm's Coleman slot IS the landing
(t12+t5), recount only as its RESULT footer, measure Tier C<5
or escalate to named owner. (2) t11/t14 still sha-less in every
banked artefact, so even the landing slot must start with
artefact archaeology; exporter RESULT printing JSON sha256
in-slot (t10 bundle shape) remains unapplied to the newest
rows — make it a dispatch-acceptance gate, not a preference.
(3) Stage-1 count quoted as both 10 (artefact) and 4 (in-tree)
in same-day sheets (swarm90 vs swarm92_critical2) — always
quote as "10 artefact-counted / 4 in-tree" pair.
