# swarm95 10/10 — Coleman TierC landing audit (t5/t6/t11/t12/t14)

Scope ONLY this file. Light grep/read-only audit by author: NO
Lean/git/heavy/GHA dispatch/download, no script execution
(self-tests below are parent steps, not run here — memory tight).
Sources re-read this sheet: `drafts/swarm92_coleman_tierc.md`,
`drafts/swarm93_coleman_next.md`, `drafts/coleman_results_0920.md`,
`drafts/coleman_validator_v2.py` (620 lines, header/CLI/grep),
`drafts/swarm94_coleman_land_prep.py` (468 lines, full read),
`drafts/swarm94_t6_adapter.py` (324 lines, header/adapt/CLI),
in-tree `drafts/*.json` re-listing. Run/head/RESULT as triples;
tier with every PASS; ceilings whole throughout.

## Verdict: 0/5 TierC landed — 4th consecutive sweep (swarm90→92→93→95)

In-tree Coleman export JSONs are still exactly four:
`coleman_t{7,13,19}_p3_logD0_export.json` +
`coleman_t8_p3_logD0_export_v2.json` (re-listed this sheet; no
t5/t6/t10/t11/t12/t14 Coleman JSON, no other `coleman_*export*.json`).
**Stage-1 = 10/16 artefact-counted / 4/16 in-tree; promotions /
true-Ann / Coleman-closed = 0.** Quote the pair together.
What changed since swarm93 is tooling only: swarm94 landed the
t12+t5 landing script and the t6 adapter (below). No artefact
copy, validator RESULT, or mutation RESULT for any of the five
is banked in drafts (grep for both swarm94 script names in
`drafts/*.md`/`*.log`: no hits outside the scripts themselves;
only `__pycache__` .pyc timestamps 17:48 suggest a local import/
run whose RESULT was never banked — do not quote it as a pass).

| curve | run / head | RESULT (exporter, TierC) | sha256 (full where known) | in-tree? |
|---|---|---|---|---|
| t12 | 50855166975 @`10b5dbc` | p5 prec10/guard15 kernel_dim=21 stable=1 ortho=1 GRH=1 EXIT:0 | `6c05ad93fa1d4806ce420f09a0aa14b55a052ead4c6906195082a252a6d0067d` | no |
| t5 poly | 50856229496 @`983bfd9` | p5 prec10/guard15 kernel_dim=7 `PASS_ALPHA0_C0_POLYGON_V1` c0_v5=1,1 GRH=0 stable=1 ortho=1 EXIT:0 | `1f2e994122e088debcc29cc164b4a1f70061a8b3f6c2eb18ef0ccdc455358147` (artefact name `…_gha2.json`) | no |
| t6 poly | 50856235692 @`983bfd9` | p5 prec10/guard15 kernel_dim=9 `PASS_ALPHA0_C0_POLYGON_V1` stable=1 ortho=1 EXIT:0, no GRH/schema field (ambient GRH=0, zero-slack kerDim=3=thr), v1 scalar-c0 | `ebcc3e0bd376fb00c7504bc60128fcff75ea75e9b19ca9784cd2cc4553c4cf85` | no |
| t11 prec12 | 50856548133 @`6f1106b` | p3 prec12/guard20 kernel_dim=19 alpha0_hol_mod3=1 GRH=1 stable=1 ortho=1 EXIT:0 | **none quoted anywhere in drafts** | no |
| t14 prec12 | 50856555637 @`6f1106bd` | p3 prec12/guard20 kernel_dim=25 alpha0_hol_mod3=1 alpha0_pass_rows=1 A_full_pass_rows=25 gate_row=0 GRH=1 stable=1 ortho=1 EXIT:0 | **none quoted anywhere in drafts** | no |

Full shas t12/t5/t6 are from `coleman_results_0920.md` artefact
extraction (banked slot logs quote no sha). Also still owed,
outside the five: t10 TierA JSON (50855146595, validator
`PASS_ALL_DISKS` + mutation rejected in-slot, sha
`013e34e539c1863f22e1e33032914ab81ff085faca755a5f94d0daf4ff55b5e0`,
JSON not in-tree) — 6/10 Stage-1 JSONs not in-tree. Cond2 halves
already present for all five (t5/t6 certify-backed; t11/t12/t14
GRH-conditional, Stage-1 not true-annihilator), so landing +
TierC→A validation is the only missing input before these rows
can enter true-annihilator intersection recomputation. Landing
closes no curve/leaf and promotes nothing by itself.

## Validator v2: ready, no change needed for any of the five

`drafts/coleman_validator_v2.py [--strict] export.json`, exit 0
iff `PASS_ALL_DISKS` and (under `--strict`) `FULL_STAGE1_EXPORT`
completeness; RESULT line last on every path, missing RESULT =
failure; prints `stage1=1 true_ann=0` always — a validator PASS
can never be quoted as true-Ann. Recomputes (never trusts
exporter booleans): disk table, α₀-unit/c_e Newton gate, c0/d_e
polygon, D0-orthogonality, combo→row+every c0, guard stability,
j0-key ban at any depth; SELMER table covers t5–t19. Accepts any
`guard_prec > prec ≥ 1`, so t11/t14 prec12/guard20 needs **no**
validator change (named-row K must equal prec, i.e. K=12 — the
K=12 check is on downstream promotion consumers assuming frozen
K=10, not on the validator). Expects v2 dict-c0
(`named_gate_row.c0 = {disk_id: int}`) — t6 v1 scalar-c0 must go
through the adapter first; never run v2 blind on raw t6 (schema
FAIL would be uninterpretable: demotes nothing, proves nothing).

## swarm94 tooling readiness (code-complete for 3/5 rows, unbanked)

**`swarm94_coleman_land_prep.py` — t12+t5 only, landing-ready
pending artefact dirs + banked self-test.** `ROWS` hard-codes
both banked triples + full shas above, artefact/canonical names
(t5 `_gha2` artefact → canonical `coleman_t5_p5_logD0_export.json`;
content sha is identity, filename is not). Pipeline per row:
scoped-basename find under `--src-dir`s (never a glob; multiple
hits OK iff byte-identical, differing hits = ambiguous
stale-sibling STOP) → sha256 verify (mismatch = STOP, never
validate/land a substitute under the banked run id) → identity
fields (t/p/prec/guard/schema `coleman_d0/v2`/kernel_dim) →
validator `--strict` requiring exit 0 AND RESULT containing
`pass=1 verdict=PASS_ALL_DISKS completeness=FULL_STAGE1_EXPORT
stage1=1 true_ann=0` (bare exit/`pass=` never quoted) → binding
mutations (alpha_hol[0]+=p, alpha_guard[0]+=1, combo[0]+=1,
c0[k]+=1; ≥2 binding required) + label controls (j0 key,
membership="true Ann"), ALL must reject → only with `--land`,
atomic copy to canonical drafts/ name, refuse overwrite of a
differing existing file, re-verify landed sha + re-validate.
Default check-only copies nothing. Exit 0 iff every selected row
passes; one RESULT line per row + summary. Toy-only `--self-test`
(tempdir + fake validator; covers sha-stop, ambiguity, missing,
differing-dest, idempotent land). Gaps: (a) no t6/t11/t14/t10
rows — extending `ROWS` is the t11/t14/t10 landing step;
(b) never downloads (by design — parent downloads SERIALLY,
parallel `gh run download` truncated 5/6 in swarm92 extraction,
~377 stale siblings per bundle); (c) no banked self-test/real
RESULT in drafts yet.

**`swarm94_t6_adapter.py` — t6 shape problem solved in code,
landing wrapper still owed.** Pure v1→v2 shape change, numbers
verbatim (v5(c0)=1 polygon rows stay v5(c0)=1): scalar
c0/c0_guard → `{ramified_y1: int}`, `kernel_basis_c0_mod` list →
`{ramified_y1: [...]}`, `ramified_y1_W0`→`ramified_y1` (v2's
`int(disk_id[10:])` cannot parse the v1 id), `combo_coeffs_mod5`
→`combo_coeffs_modp`, alpha0 alias; absent/None fields stay
absent/None (v2 completeness still flags them), None named row
adapted around not invented, already-v2 idempotent, input
unmutated; rejects j0 anywhere, wrong t/p/genus (6/5/5), non-int
c0, misaligned kernel c0, unknown/missing/duplicate gate disks.
CLI `in.json [-o out.json]` (`-o` refuses overwrite), RESULT
line, exit 0 iff adapted. Toy `--self-test` asserts unadapted v1
fails v2 and adapted (unit + polygon toys) passes
`PASS_ALL_DISKS`/`FULL_STAGE1`. Gaps: adapter certifies nothing
(validator `--strict` on output still owed); no sha/landing/
mutation wrapper — adapted bytes necessarily have a **different
sha** from banked v1 `ebcc3e0b…cf85`, so t6 identity must be
recorded as the pair (v1 sha → adapted sha + adapter version),
never by replacing the banked sha; no banked self-test RESULT.

## Exact next landing step per curve (parent/main executes; author dispatched nothing)

Common acceptance, every row, t10 bundle shape: serial artefact
download (assert slot.log present) → sha256 verify → validator
`--strict` RESULT (`pass=1 verdict=PASS_ALL_DISKS
completeness=FULL_STAGE1_EXPORT stage1=1 true_ann=0`) → binding
mutations all rejected → JSON landed under canonical drafts/
name + RESULT/sha banked in drafts. Missing RESULT = failure.
Validator FAIL demotes that row's tier only (exporter run stays
banked, Stage-1 10/16 unmoved). Sha mismatch = STOP.
GRH labels travel unchanged (t12/t11/t14 GRH=1; t5/t6 GRH=0
ambient); guard-span stability caveat (t11/t14) travels into
promotion. **Ceiling: TierC→A is Stage-1 only, `true_ann=0`,
closes/promotes no curve; promotion still needs t8 Gate1
template (main-owned, sole promotion-critical item) + true-ann
intersection recomputation + theory fields B1/B2/C1/C2.**

1. **t12 + t5 (first; pipeline proof — tooling already written).**
   Parent: `python3 drafts/swarm94_coleman_land_prep.py
   --self-test` (bank RESULT), serial-download runs 50855166975
   + 50856229496 artefacts, check-only run with both `--src-dir`s,
   then `--land` rerun. Acceptance: summary `ok=1 rows=t12,t5
   land=1`, per-row sha = table above, mutations_rejected = all,
   canonical `coleman_t12_p5_logD0_export.json` +
   `coleman_t5_p5_logD0_export.json` in-tree. Land t10 JSON in
   the same slot if artefact access allows (needs a `ROWS` entry:
   run 50855146595, sha above, p3 prec10/guard15 kernel_dim=17
   GRH=1; validator/mutation already banked in-slot, re-run on
   landed copy anyway).
2. **t11 + t14 (sha archaeology first, then same pipeline).**
   Serial-download 50856548133 + 50856555637, record sha256 of
   `coleman_t11_p3_logD0_export.json` /
   `coleman_t14_p3_logD0_export.json` from the artefacts (no
   quoted sha exists to verify against — first recording IS the
   banked sha; cross-check identity fields t/p/prec12/guard20/
   kernel_dim 19/25/GRH=1 before trusting it), add both to
   `swarm94_coleman_land_prep.py` `ROWS` (or a successor script),
   check-only → `--land` as in (1), plus K=12 consumer grep/check
   (any promotion consumer assuming frozen K=10) recorded with
   the RESULT. Acceptance as common, prec=12.
3. **t6 (adapter path; can prep before artefact access).**
   Parent: `python3 drafts/swarm94_t6_adapter.py --self-test`
   (bank RESULT), serial-download 50856235692, sha-verify raw v1
   JSON = `ebcc3e0b…cf85` **before** adapting, adapt to v2,
   record adapted sha as pair with v1 sha, validator `--strict`
   + binding mutations on adapted bytes, land adapted JSON as
   canonical `coleman_t6_p5_logD0_export.json` with
   `adapted_from` provenance intact (keep raw v1 sha in the
   banked RESULT; do not land raw v1 under the canonical name
   and do not overwrite the banked sha with the adapted sha).
   Acceptance as common + adapter RESULT `pass=1`.
4. **Then:** no new Coleman exports while TierC backlog >0 unless
   bundle-shaped in-slot (exporter + validator + mutation + JSON
   sha in RESULT, t10 shape). C19 conforming re-export
   (50855187022 EXIT:1 precision 11<12, raise internal_guard)
   and t9 (cond1=0 rescue-blocked) stay off this path; t8 Gate1
   stays main's serialized slot, parallel to landing.

Measure next Coleman sheet: TierC ≤2 and falling, 0 rows without
sha, in-tree Coleman JSONs ≥7. If still 0/5, this is the 4th
recount of an unchanged backlog and the landing slot needs a
named owner with artefact access, not another audit sheet —
swarm94 removed the tooling excuse for t12/t5/t6.

FOLD: Coleman TierC landing audit swarm95: still 0/5 landed
(4th sweep swarm90→95), in-tree Coleman JSONs exactly
C7/C13/C19/t8, Stage-1 10/16 artefact-counted / 4/16 in-tree,
promotions/true-Ann/closed=0. Rows: t12 50855166975@10b5dbc
sha 6c05ad93…0067d GRH=1, t5-poly 50856229496@983bfd9 sha
1f2e9941…58147 GRH=0, t6-poly 50856235692@983bfd9 sha
ebcc3e0b…cf85 v1 scalar-c0, t11-prec12 50856548133@6f1106b +
t14-prec12 50856555637@6f1106bd (no sha quoted anywhere), all
TierC exporter-only. Validator v2 ready for all five (--strict
PASS_ALL_DISKS+FULL_STAGE1, prints stage1=1 true_ann=0, any
guard>prec so prec12 fine, K=12 check is downstream-only).
swarm94_coleman_land_prep.py is landing-ready for t12+t5
(scoped find, sha-stop, identity fields, validator RESULT
parsing, binding+label mutations, atomic --land, toy self-test;
no t6/t11/t14/t10 rows, never downloads, no banked RESULT);
swarm94_t6_adapter.py solves t6 v1→v2 in code (verbatim numbers,
ramified_y1_W0→ramified_y1, ambiguity rejected; adapted sha ≠
banked v1 sha, record as pair; validator+mutation+landing
wrapper still owed). Next per curve: (1) parent self-test +
serial download + check-only→--land t12+t5 (+t10 ROWS entry),
(2) t11+t14 sha-from-artefact first + ROWS extension + K=12
consumer check, (3) t6 verify v1 sha → adapt → validator/
mutations → land adapted with provenance. Ceiling whole:
TierC→A = Stage-1 only, true_ann=0, closes/promotes nothing;
t8 Gate1 (main) + intersection recomputation + B1/B2/C1/C2
still gate promotion. Validator FAIL demotes tier only; sha
mismatch = STOP, no substitute JSON.
Friction: (1) 4th recount of 0/5 — swarm94 wrote the landing
tooling and it still has no banked RESULT, so the bottleneck
is purely artefact-access ownership; rule: parent runs
land_prep --self-test + t12/t5 serial download in the next
slot, measure TierC<5 or name an owner, recount sheets stop.
(2) swarm94 scripts' only execution trace is __pycache__
timestamps with no banked RESULT — unbanked runs are
indistinguishable from unrun code; rule: every script slot
banks its RESULT line in drafts before the swarm closes.
(3) t11/t14 remain sha-less in every banked artefact and t6's
adapted sha will differ from its banked sha — exporter RESULT
printing JSON sha256 in-slot (t10 bundle shape) plus
v1→adapted sha-pair recording must be dispatch-acceptance
gates, not preferences.
