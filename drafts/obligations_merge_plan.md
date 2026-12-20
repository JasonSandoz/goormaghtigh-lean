# Obligations merge plan — OBLIGATIONS.md consolidation

Drafted 2026-12-19. Plan only: this file does not merge anything.
`OBLIGATIONS.md` (rows 1–86, at head `1c3418e`) remains the ledger
until the main agent executes §6 in one serialized edit. Nothing
committed/pushed (Jason: leave uncommitted until both walls
finished). No Lean/git/heavy CAS was run for this plan; statuses
below are read from existing logs/drafts, and every status change
proposed here names its evidence file so the merger can re-verify
from the tail of the log, not from this plan's say-so.

## 1. Sources to merge, in authority order

| Source | Rows/content | Authority |
|---|---|---|
| `OBLIGATIONS.md` | rows 1–86, §§1–10, status vocabulary | canonical numbering 1–86; never renumber |
| `drafts/obligations_wall_rows.md` | rows 87–160 (87–133 cert/bridge shapes, 140–152 field/class data, 153–160 normalisation N0–N6; 134–139 deliberately unused) | canonical numbering 87–160 as drafted, subject to §3 status updates and §4 dedupe |
| `drafts/obligations_h2_critical_rows.md` | critical-path restatement (W1/W2/A/S rows), newer check evidence | status evidence only — its W/A/S ids must NOT enter the ledger; map each to canonical rows per §5 |
| `drafts/obligations_rows.md` | extraction method/audited exclusions behind rows 1–86 | provenance pointer in header; no rows |
| `drafts/status_update_1117.md` | apply-ready STATUS/plan/README text; notes rows 87–160 unmerged | cross-check only; merge must land same turn as that STATUS update or explicitly after it (§6 step 1) |
| Per-design drafts named in rows (pipelines, bridges, audits) | closing evidence / new labelled fields | evidence links; new fields get new rows per §4.3, not silent absorption |

Conflict rule: where sources disagree on status, the newest
evidence-bearing source wins (check/CAS log > critical-rows >
wall-rows > OBLIGATIONS.md), and the merged row cites that log.
Where they disagree on statement shape, the checked Lean file wins
over every draft.

## 2. Canonical numbering

1. Rows 1–86: unchanged numbers. Status text may be updated (§3.1)
   but no row is deleted; superseded rows keep their number with
   status SUPERSEDED and a pointer to the replacing row.
2. Rows 87–160: adopt wall-rows numbering verbatim, including the
   134–139 gap (reserved for Selmer/Coleman instantiation rows when
   first export lands; do not backfill with unrelated rows).
3. New rows start at 161 (§4.3). One row per labelled field, per
   agents.md rule; per-t rows are written once as "per t" with the
   t-set named, matching rows 47–50/87–160 convention — except
   Branch A, where §4.3 splits by Coleman prime class because the
   discharge route genuinely differs (3∤t p=3 vs 3∣t p=5).
4. The merged file keeps OBLIGATIONS.md's 6-column table format.
   Wall-rows' seventh column (closing criterion) folds into Status
   as "Closing: …" — do not widen every table in the file for one
   section; the criterion text must survive the fold verbatim in
   substance, since it is the anti-claim-inflation device.
5. Section order after merge: existing §§1–8, then §9 walls
   (87–133), §10 field/class data (140–152), §11 normalisation
   (153–160), §12 post-wall-rows additions (161+), then audited
   exclusions and headline renumbered last. Headline (§10 today)
   is rewritten, not appended to (§6 step 7).

## 3. Status updates to apply during merge (evidence already in repo)

### 3.1 Existing rows 1–86

| Row(s) | Proposed status change | Evidence |
|---|---|---|
| 14 `closed_small` | DISCHARGED-ELSEWHERE → **OPEN as stated / restate**: `y≤2000 → False` cannot discharge (pronic bases survive, t unbounded, tail needs y>2000); replacement shape is assembly `t%2520=1 ∧ y∈pronic19` + `pronic_large_t` | `drafts/closed_small_assembly_audit.md`; restatement shape checked `h2_assembly_restatement.lean`, `drafts/check_20261219_assembly_restatement.log` EXIT:0; coverage 970/970 `drafts/closed_small_assembly_script.py` |
| 19 `curve_A` | bound restates t≤22 → t≤21; t=22 slice now also y≤4096 | `h2_t22_y4096_ext.lean`, `drafts/check_20261219_t22_y4096_ext.log` EXIT:0; dispatch shape in assembly restatement (above) |
| 21 `curve_B_small` | bound restates t≤21 for free (t%6=1 excludes 22); log-slice content unchanged OPEN | assembly restatement `curve_B_small_t_le_21`, same log |
| 24 BHV | OPEN-PUBLISHED → **FALSE AS QUANTIFIED + repair owed**: missing `Q≠0`, counterexample `(R,Q,ℓ)=(-1,0,15)`; repaired form is honest BHV Thm 1.4 corollary; pronic19 route no longer needs BHV (non-Wieferich, §4.3 row 168+) — row stays OPEN-PUBLISHED only for the general-k statement, pronic19 dependence removed | `drafts/bhv_pronic_audit.md`, `drafts/bhv_q_repair_patch.md` (patch designed, not applied/checked — do not mark repaired) |
| 17, 18, 22, 23 bridge glue | shape DISCHARGED-ELSEWHERE (ht6/y%36/prime-factor fields derivable from RawSol); wiring into bridge copy still owed — keep that clause | `h2_bridge_glue.lean` check EXIT:0 (critical-rows evidence table) |
| 16, 30–42 small-t | unchanged OPEN; add route pointers: t=3 p=13 MW-sieve+Coleman (Exact-3 threshold fails), t=4/5 zero-slack export design; exhaustiveness field gap in n6/n8 `rational_points` named in row 34/41 status | `drafts/t3_small_curve_pipeline.md`, `drafts/zone3_t4_t5_export_design.md` |
| 44, 62, 71 vacuous | unchanged VACUOUS; headline must keep naming them | — |
| 83–86 draft reduction | note R3 is the actual last-slot reduction, glue checked with stubbed parent, standard axioms; draft R2 rows superseded as submission route, kept as history | `reductions/…R1.H2.R3.lean`, `drafts/check_20261219_r3_glue.log` + axioms log EXIT:0 |

### 3.2 Wall rows 87–160 (drafted before several checks landed)

| Row(s) | Proposed status change | Evidence |
|---|---|---|
| 87 general cert draft | DRAFT → **shape DISCHARGED** (assembly arithmetic only; discharges no data row — keep that sentence) | `h2_branchB_certs.lean` check EXIT:0; decide counts dropped, `ct_mod2_exact_three` covers #C(F₂)=3 |
| 113–122 Coleman p=2 bridge | DRAFT/OPEN shape → **shape DISCHARGED, data OPEN per t**; C1–C3 remain labelled OPEN (rows 119–121 unchanged in substance) | `h2_coleman_exact3_bridge.lean` check EXIT:0 |
| 112 bundled `chabauty_bridge` | → SUPERSEDED as shape (per its own closing criterion, now met by §B file landing) | row above |
| 123 C7 cert re-shape | re-check clause: general certs checked; C7-specific instance still absent — keep OPEN, narrow wording | `h2_branchB_certs.lean` |
| 124–127 F2KernelCert | DRAFT/OPEN → **generic theorem DISCHARGED**; per-t instances OPEN (no export yet) | `h2_selmer_kernel_cert.lean`, `drafts/check_20261219_h2_selmer_kernel_cert.log` EXIT:0 |
| 128–131 B1/B2a/B2b/B3 | unchanged OPEN labelled; add σ/Stoll note: B2a pairing rows are also the Stoll σ input (new row 164), cond1 is not a B-row discharge | `drafts/stoll_bypass_design.md`, `drafts/sigma_export_patch.md` |
| 140–142, 144–145, 148–149 field data | unchanged DISCHARGED-ELSEWHERE (computed externally, Lean transcription owed) | PARI logs named in rows |
| 143/147/151 Selmer matrices | unchanged OPEN; add exporter status: scripts written, σ-patched, parse-fixed, definitions-load clean, general exporter toy-validated at t=3 (kerDim=1, sigma_rank=7/7, cond1=1, g0ok=1); **not run at t=7/13/19** — scripts existing is not matrix evidence | `drafts/c7/c13/c19_selmer_export.gp`, `drafts/selmer_export_general.gp`, `drafts/generic_selmer_verifier.py` (35 mutation tests PASS) |
| 146 C13 class | unchanged OPEN conditional; add running state with expiry: full `bnfcertify` under `timeout 3600` from 2026-12-19 10:52 PST, log clgp-only; expiry ⇒ ">1h at deg 25" + explicit quotient-vs-rerun decision, not silent extension | `drafts/pari_20261219_c13_bnfcertify.log`, `drafts/cas_queue_plan.md` Q0 |
| 150 C19 class | unchanged OPEN conditional; queue position: quotient-first after C13 export (cas queue Q5b) | `drafts/cas_queue_plan.md` |
| 153–159 N0–N6 | unchanged OPEN; note export JSON schema now carries normalisation declaration + omitted-model-bad-primes field (269 rule), so closing evidence is the first real export, not a separate document | `drafts/selmer_export_general.gp` schema v2 |
| 160 ker ψ equivalence | unchanged OPEN flagged-unproved; do not cite | reconstruction draft |

## 4. Dedupe and new rows

### 4.1 Known duplicates — one canonical row, cross-reference the other

- Rows 102 = 130 (B2b), 106 = 131 (B3): canonical = 130/131
  (Selmer-design shape, matches checked `SelmerBridgeCert`
  naming); 102/106 become "see row 130/131" stubs keeping numbers.
- Rows 45–50 (finite-curve skeleton) vs 87–160: skeleton rows stay
  canonical for Branch A t∈{6..21}; wall rows refine Branch B
  t∈{7,13,19} only. Row 48/50 status gains pointer "Branch B:
  rows 101–103/119–121; Branch A: rows 161–163".
- Row 24 BHV vs new pronic rows: row 24 keeps the general
  hypothesis; pronic19 discharge route is new rows, not a row-24
  status upgrade.
- Critical-rows W/A/S ids: mapped in §5, never copied as rows.

### 4.2 Shapes checked since wall-rows that must not spawn duplicate rows

Coleman p=3 bridge, p=5 bridge, Branch A p=3 two-disk bridge, and
assembly restatement are new *shapes* with the same C1–C3-style
labelled residue as rows 119–121. They get one row each for the
shape+data split (§4.3 rows 161–163, 167), with C1/C2/C3 content
cross-referenced to 119–121 rather than re-rowed per prime. If the
merger instead rows C1–C3 per prime, rows 119–121 must be marked
as the p=2 instance to avoid triple-counting the same theory debt.

### 4.3 New rows 161+ (per-field, closing criterion in Status)

| # | Obligation | Status at merge | Closing evidence |
|---|---|---|---|
| 161 | Coleman p=3 bridge (Branch B endgame disk, lead gate v₃(c0)=0): shape checked, data absent | shape DISCHARGED (`h2_coleman_p3_bridge.lean`, check log EXIT:0); data OPEN per t∈{7,13,19} | Sage export + verifier + bridge instance check EXIT:0; lead-gate failure ⇒ subdisk refinement row, not silent prime switch |
| 162 | Coleman p=5 bridge (3∣t Branch A, multi-disk, gate type + tail factor per disk) | shape DISCHARGED (`h2_coleman_p5_bridge.lean` EXIT:0); data OPEN per t∈{6,9,12,15,18,21} | as 161; p=5 good reduction all six, #C(F₅)=4,7,3,5,5,6 (`drafts/coleman_alt_prime_3divt.md`) |
| 163 | Coleman Branch A p=3 two-disk bridge (3∤t, rational centres, c1-unit gate) | shape DISCHARGED (`h2_coleman_branchA_p3_bridge.lean` EXIT:0); data OPEN per t∈{8,10,11,14,16,17,20} | as 161; known points exactly (0,0),(0,−1),∞ all t (`drafts/known_points_table.md`; false (2,90) point deleted from consumers) |
| 164 | Stoll σ-matrix in Selmer exports (augmented-column rank gate 2t+1, cond1 ker Σ⊆⟨d0⟩, G0 pairvec equality) + halving/cond2 | OPEN — exporters σ-patched pre-run, toy t=3 cond1=1; user snippet audited insufficient (valuation rows only), `idealstar` kept as cross-check only | first real export with `stollSigma` block + verifier recomputation; C13 is real gate (27/27), C7 plumbing only |
| 165 | MW generator span / finite-index subgroup H per t (rank>1: C13 2 extra classes, C19 5; parity cuts proof target by one, not search target) | OPEN — designs only; no Magma licence (Jason, 2026-12-19), Mumford sieve + Stoll are the routes | independent classes exported with descent coords + saturation/index status; never rows from ⟨D0⟩ alone without rank=1 certification |
| 166 | Sage Coleman data production (API: `HyperellipticCurve_padic_field` after `change_ring(Qp)`, monic model required; endgame centre residue is Weierstrass mod 3, frobenius/teichmuller paths currently fail there) | OPEN — Sage 10.10 installed, probe EXIT:0 genus 6, log-vector integral P→conjugate computed; integral to P* blocked (`drafts/coleman_lead_probe_20261219.log` teichmuller IndexError) | lead-gate data per 161–163 with precision-stability (prec+8) + provenance; boundary-point/tiny-integral route documented if P* path stays blocked |
| 167 | Assembly wiring: restated BridgeInputs fields into `h2_spectral_bridge_full.lean` (delete `closed_small`, add assembly+`pronic_large_t`, curve_A/B_small t≤21, t22+log-split inline) | OPEN — patch designed verbatim, restatement shape checked; hensel_split rename + check-script extension are prerequisites, in that order | wiring check EXIT:0; fields-kept resting point acceptable interim, named as such |
| 168 | Pronic bridge: orientation dispatch (134 patterns: 38 k-split, 88 u-order, 8 collapse-cert) + general-k closed forms | OPEN — generator PASS all 134 classified, orders PARI-cross-checked; u-order kill needs NEW Lean lemma (γ class equation), collapse cert decide cost unmeasured; general-k draft unchecked, hensel rename blocks check | bridge file check EXIT:0 + 19-case discharge of `pronic_large_t` via non-Wieferich p∣2k+1 (p≤89; corrected p=79 at y=1560) |
| 169 | BHV Q≠0 repair application (structure + sole call site + concatenated `_check` copy) | OPEN — patch designed (`drafts/bhv_q_repair_patch.md`), not applied | recheck EXIT:0, axioms exactly standard three, no sorryAx; counterexample re-tested |
| 170 | Branch A per-t Selmer+certify (13 curves, zero-slack: ker≤t−3 or route parks; t=20 S unwritable until C70 ECM split; t=14/18 gate-0 subfields; 3∣t c₃ symbolic until idealprimedec) | OPEN all t — pipelines written t=6,8–12,14–18,20,21, field data complete except t20 cofactor | per-t export+verifier+instance, easiest-first (8 pilot gates the rest); ker=t−2 marginal outcome pre-registered per pipeline, not rounded to pass |
| 171 | Small-t C3/C4/C5 data (t3 p=13, t4 ker≤1, t5 ker≤2) | OPEN — designs only | per-t export+data+exhaustiveness field check EXIT:0 (rows 30–42 refined, not replaced) |

Rows 161–171 are a floor, not a ceiling: any labelled field in
the checked bridge files not covered by 119–121/161–163 gets its
own row at merge time by grepping the structures, per agents.md.

## 5. Critical-rows mapping (so nothing is lost or double-counted)

W1.1→146, W1.2→150, W1.3→153–159, W1.4→143, W1.5→147,
W1.6→151, W1.7→128–131, W1.8→89/96/152; W2.1→166, W2.2→161,
W2.3→161+165, W2.4→119–121, W2.5→133; A.1→170 (t16/17 field
data now in repo — A.1's "drafts pending" is stale, verify before
copying), A.2/A.3→170, A.4→162/163, A.5→167; S.1→171+30–42,
S.2→14+167+168, S.3→15/21, S.4→24+168/169, S.5→77+167.
After merge, critical-rows file gets a header pointer to
OBLIGATIONS.md and is no longer updated independently (its own
friction rule — update same turn a log lands — transfers to the
ledger).

## 6. Merge execution order (main agent, serialized, one edit session)

1. Land or explicitly defer `drafts/status_update_1117.md` STATUS
   text first; ledger and STATUS must not contradict for even one
   turn (STATUS is source of truth, ledger cites it).
2. Snapshot row count/status histogram of current OBLIGATIONS.md
   (rows 1–86) into the merge commit-message-equivalent note in
   STATUS; this is the before/after diff anchor.
3. Append §§9–11 from wall-rows with §3.2 status updates and §4.1
   dedupe stubs applied inline (not as a later cleanup pass).
4. Apply §3.1 status updates to rows 14, 17–19, 21–24, 83–86 in
   place; every changed status gains its evidence filename.
5. Add §12 rows 161–171; grep checked bridge/cert structures for
   labelled fields and add any missing per-field rows before
   closing the section.
6. Validation, all must pass before declaring merged:
   - row numbers unique, 1–86 + 87–133 + 140–171 present, gaps
     only 134–139 (reserved, labelled as such in §9 header);
   - every DISCHARGED/DISCHARGED-ELSEWHERE row cites a log/file
     that exists in repo (script the filename extraction; a cited
     log that does not exist blocks merge);
   - no GRH/heuristic-conditional result marked DISCHARGED
     (rows 146/150/170 grep check);
   - no VACUOUS row cited as assuming content anywhere in merged
     text; rows 44/62/71 still named in headline;
   - cross-references resolve (every "row N" / "rows N–M" target
     exists); critical-rows mapping §5 spot-checked;
   - STATUS/plan/README statements about obligations count and
     BHV/pronic/closed_small wording match merged ledger.
7. Rewrite headline section from merged state (discharged /
   discharged-elsewhere / open-critical / vacuous / superseded
   lists regenerated, not edited line-by-line).
8. Update agents.md trouble log only if merge itself hit friction
   (self-improving loop); record merge date + row range in
   OBLIGATIONS.md header. Still uncommitted.

Explicitly not in this merge: committing/pushing, LTS packaging
rows, D12/Pham rows, import-minimisation rows — peripheral to H2
closure per Jason focus instruction; they get rows only when they
acquire labelled Lean fields on the critical path.

## Friction footer

- Slowed by: three overlapping ledgers (86 + 87–160 + critical
  W/A/S) with status drift between them — wall-rows predates at
  least six EXIT:0 checks, critical-rows predates Sage install,
  σ-patch, BHV-false and pronic-orientation results; each status
  above had to be re-grounded in a log tail rather than copied.
- Guessed: new-row split 161–171 (per-prime Coleman rows vs
  per-field C1–C3 rows is a judgement call, flagged in §4.2 with
  the alternative); A.1 t16/17 staleness asserted from summary
  context, marked verify-before-copying in §5.
- Rule that would help: one ledger, updated same turn a check/CAS
  log lands (critical-rows' own rule, promoted to OBLIGATIONS.md
  in §5); draft row files carry an expiry line naming the checks
  they predate, so merge-time status re-grounding is a checklist,
  not archaeology.
