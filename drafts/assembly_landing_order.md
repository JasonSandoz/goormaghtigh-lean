# Assembly landing order — exact serialized Lean sequence

Date: 2026-12-19 ~22:53 PST. H2 swarm4 10/10. Author: no Lean
check, no git, no heavy CAS run; anchors grep/read-verified this
session. Main agent only runs every check below, one Lean at a
time, quiesced swarm/heavy CAS (~7.8 GiB RAM). Nothing committed,
pushed, or submitted without Jason approval. Line numbers are
pre-landing anchors: re-grep each anchor immediately before its
edit; earlier hunks shift later lines.

Order rationale: bridge first, because it fixes the honest field
set (`curve_A ≤ 19`, `closed_small_assembly` + `pronic_large_t`,
`curve_B_small ≤ 21`) that GateCert3, pronic, and small-t later
plug into; landing any of those against the current field set
(`closed_small : … → False` :3027, `curve_A … s.t ≤ 22` :3051)
would wire into statements that are about to be deleted or
shrunk. GateCert3 finite layer second (already green in drafts,
cheap promotion, no bridge edit). BHV repair third (independent
claim hygiene, gap-filler only). Small-t last (its Lean shape
depends on CAS/theory gates not yet landed, and its bridge slice
is `closed_small_t`, which Step 1 deliberately leaves unchanged).

Dependency graph:

```
Step 1 bridge wiring ──┬─> Step 2c GateCert3 curve_B slice wiring (per t)
                       ├─> Step 4d small-t closed_small_t split wiring
                       └─> pronic_large_t discharge (NOT in this sheet:
                           m=1 bridge owed; BHV never consumed)
Step 2a GateCert3 promotion ─> Step 2b shape/vanishes per t (theory-gated)
Step 3 BHV Q≠0 repair: independent of 1/2/4; do not let it displace them
Step 4a–c small-t per t: CAS/verifier-gated, then Lean, then 4d
```

Global stop rules: stop on first non-EXIT:0; fix in place, one
variable at a time, per the step's pre-registered triage; never
raise timeouts silently; never re-run `h2_check.sh` onto a log
that already has appended axioms output (its `tee` clobbers);
docs (STATUS/plan/README/OBLIGATIONS/agents.md) update same turn
as a green check, never before it; no percentage bump from
wiring/promotion/repair alone.

## Step 1 — Bridge wiring (post-review), `h2_spectral_bridge_full.lean`

Sources: `drafts/bridge_wiring_patch_ready.md` (hunks) +
`drafts/bridge_wiring_review.md` (corrections C1–C5, landing
sequence). Where they differ, the review wins. Do NOT also apply
`drafts/assembly_wiring_patch.md` §1–2 (`curve_A ≤ 21`),
`drafts/t20_t21_wiring.md` as a separate landing, or the
`t22_branchA`/`tail21_of_large` fields from
`h2_assembly_restatement.lean:105-114` — all superseded,
double-apply traps (review §Double-apply traps 1–3).

### 1a. Pre-flight + olean pre-build (main, serialized)

Guard first: `grep -c "def pronic19\|no_t20_of_rawSol"
h2_spectral_bridge_full.lean` must be 0, else landing already
happened — stop. No repo-root `*.olean` exists now (ls-verified);
`h2_check.sh` builds only OAI oleans, so build the two finite
imports first, with `-R .` added per review, sha256 recorded:

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/.elan/bin:$PATH"
sha256sum h2_t20_t21_finite.lean h2_t22_y4096_ext.lean \
  | tee drafts/check_20261219_bridge_wiring_oleans.log
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)" \
  timeout 900 lean -j1 -s65536 -R . -o h2_t20_t21_finite.olean \
  h2_t20_t21_finite.lean \
  >> drafts/check_20261219_bridge_wiring_oleans.log 2>&1; echo EXIT:$?
LEAN_PATH="$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$(ls -d $HOME/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd:)" \
  timeout 900 lean -j1 -s65536 -R . -o h2_t22_y4096_ext.olean \
  h2_t22_y4096_ext.lean \
  >> drafts/check_20261219_bridge_wiring_oleans.log 2>&1; echo EXIT:$?
```

Accept EXIT:0 twice; stop otherwise (finite inputs moved —
diagnose, do not patch around). Then scratch-import fail-fast
(2-line file importing both modules, same LEAN_PATH) before
touching the bridge. `h2_t20_t21_finite.lean` is GENERATED —
regenerate, never hand-edit; if regenerated, rebuild its olean
and re-sha256. Do not import `h2_free_kills`, any assembly file
(absent), or `drafts/h2_coleman_gate_bridge.lean` in this step.

### 1b. Apply hunks bottom-up 5→4→3→2→1 (or text-anchored)

Anchors (current file, 3228 lines): imports end :11
(`import Mathlib.Tactic.IntervalCases`); `RawSol` :3001-3009;
`BridgeInputs` :3019; `closed_small` :3027 (doc :3024-3026);
`closed_small_t` :3034-3035 (UNCHANGED — Step 4's anchor);
`curve_A` :3051-3052 (doc :3047-3050); `curve_B` :3055-3057
(UNCHANGED — Step 2c's anchor); `curve_B_small` :3062-3064
(doc :3058-3061); `solOfRaw` :3132-3134; `branchA_t_le` :3143;
`no_rawSol` :3177, dispatch sites :3179-3180 / :3196-3197 /
:3206; `conclusion_of_no_rawSol` :3218. Height inputs:
`y_lt_1800000_of_t_eq_20_branchA` :2882,
`y_lt_12800_of_t_eq_21_branchA` :2908, `t_le_21` :2855.
Finite inputs: `GoormaghtighH2T20T21Finite.no_t20_branchA`
(`h2_t20_t21_finite.lean:291`, `repunit y 40`), `no_t21_branchA`
(:694, 12800, `repunit y 42`),
`GoormaghtighH2T22Ext.no_t22_branchA_y4096`
(`h2_t22_y4096_ext.lean:112`, `2000 < y ≤ 4096`, `repunit y 44`).

- Hunk 5 (dispatch, patch §2): 5a replace :3179-3180
  (`closed_small_assembly` + `pronic_large_t`, `t % 2520 = 1`
  ⇒ `t ≥ 2521`); 5b replace :3197 ONLY (review C1 — keep
  :3196 `rcases hmod with h0 | h8` verbatim; patch sheet's
  :3196-3197 range deletes the case split); 5c :3206
  `ht22` → `(by omega)`; 5d case-tree comment text
  :3165-3175 (keep :3163 header) + second-namespace header
  :2959-2977 (review C2 — not :2960; rewrite the stale
  "only IntervalCases" imports comment to name the two finite
  imports). First-namespace `#print axioms` block :2929-2954
  untouched. Do not rename `no_t22_branchA_y4096` despite the
  t22 file's stale header instruction (trap 4); header text
  fix only, or leave + note in STATUS.
- Hunk 4 (fields): 4a :3024-3027 → `closed_small_assembly` +
  labelled `pronic_large_t` (doc must say BHV false as
  quantified / not wired, never "closed modulo BHV");
  4b :3047-3052 `curve_A` ≤22 → ≤19 (never ≤21);
  4c :3058-3065 `curve_B_small` ≤22 → ≤21, keep/re-add one
  blank line before `/-! ## 2` (:3066). Unchanged verbatim:
  `hg`, `closed_mod4`, `closed_small_t`, `prime_factor`,
  `exists_prime_two_mod_three`, `curve_B`. No new
  `t22_branchA`/`tail21_of_large` fields.
- Hunk 3 (glue after `solOfRaw`, before `branchA_t_le`):
  `repunit_sum_eq_of_rawSol`, `log_ge_of_gt_4096`,
  `no_t20/21/22_of_rawSol`, with review C4 fix applied in
  advance: `(ne_of_gt (by linarith [hy1] : (0 : ℤ) <
  (s.y : ℤ) - 1))`, not `(by positivity : (s.y : ℤ) - 1 ≠ 0)`.
- Hunk 2: bridge-local `pronic19` after `RawSol` (:3009),
  list verbatim from `h2_assembly_restatement.lean:33-35`
  (19 bases; canonical until assembly file checks, then
  import + delete this copy — one definition at a time).
- Hunk 1: two imports after :11. Minimal imports only.

Pre-check greps (review C3 corrected forms; patch §3 regexes
are broken — do not use them): field list via
`grep -E '^  [a-zA-Z0-9_]+ :'` over the `BridgeInputs` block
must be exactly, in order: `hg`, `closed_small_assembly`,
`pronic_large_t`, `closed_mod4`, `closed_small_t`,
`prime_factor`, `exists_prime_two_mod_three`, `curve_A`,
`curve_B`, `curve_B_small` (10 fields). `grep -nE
'H\.closed_small( |[^_])'` = zero;
`H.closed_small_assembly`/`H.pronic_large_t` one use each
(5a); `H.curve_A` one use with `ht19`;
`no_t20/21/22_of_rawSol` one dispatch use each; inside
`BridgeInputs` no `s.t ≤ 22` remains, only
`curve_B_small ≤ 21`.

### 1c. Check (main only)

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_spectral_bridge_full.lean \
  drafts/check_20261219_bridge_wiring.log; echo EXIT:$?
```

Accept EXIT:0 in log. Expected ~90s + olean loads; if elapsed
balloons past ~5 min suspect stale/missing olean from 1a, do
not raise timeouts. On failure: patch §4 triage, one variable
at a time (unknown module → 1a; `geom_sum_mul` → inline
identity from `h2_free_kills.lean:33`, never import it;
repunit defeq → `show`/`unfold`; cast shape → `Nat.cast_sum`).
Never revert to ≤21 to make it pass.

### 1d. Axioms scratch + close-out (main only)

Build bridge olean (`-R .`, same LEAN_PATH as 1a, append to
the 1c log), then scratch file (outside repo, deleted after)
`import h2_spectral_bridge_full` + `#print axioms` for
`GoormaghtighH2Spectral.no_t20_of_rawSol`, `no_t21_of_rawSol`,
`no_t22_of_rawSol`, `no_rawSol`, `conclusion_of_no_rawSol`
(commands verbatim in patch §3, add `-R .`). Accept only
`propext`/`Classical.choice`/`Quot.sound` each; no
`Lean.ofReduceBool`/`sorryAx`. Re-sha256 both finite files,
diff vs 1a (stale-olean guard). Only now docs, wording exactly
patch §5 proves/does-not-prove: dispatch total with honest
fields; t=20/21/22 Branch A discharged in-file modulo `hg`;
`curve_A` obligation t∈{6,…,19}; does NOT prove H2, any curve
field, `pronic_large_t`, Selmer/cond2/Coleman/GRH progress, or
LTS-submittability. No "t=20/21/22 closed" unqualified.

## Step 2 — GateCert3: promotion, then shape/vanishes per t

State now: finite layer already green in drafts —
`drafts/h2_coleman_gate_bridge.lean` (155 lines),
`drafts/check_20261219_gatecert3_v3.log` EXIT:0, 3s (v1/v2
EXIT:1, `two_mul_add_one_lt_three_pow` hpow/omega — keep logs,
they are the failure evidence). Root `h2_coleman_gate_bridge.lean`
absent (ls-verified). Anchors in drafts copy: `CurveSol` :13,
`GateCert3` :25 (`shape`/`vanishes` fields), 
`no_curve_sol_of_gate3` :41, wrappers t7/t13/t19 :53/:57/:61,
`gate_root_t7/13/19` :70/:74/:78, `margin_not_dvd` :95,
`gateCert7/13/19` :106/:119/:133 (Stage-1 rows `[1,0,…,0]`,
`A(2)=1`, necessary-not-sufficient). Sources:
`drafts/gatecert3_lean_ready.md`, `drafts/gatecert3_check_plan.md`.

### 2a. Promote verbatim to root + re-check (main only)

Copy `drafts/h2_coleman_gate_bridge.lean` byte-verbatim to repo
root `h2_coleman_gate_bridge.lean` (the checked bytes, not the
ready-sheet code block — they may differ by the v1→v3 fixes;
diff first and record which is canonical). No import additions
(stays `Mathlib.Tactic.NormNum` +
`Mathlib.Algebra.BigOperators.Group.Finset.Basic`), no header
rewrite in transit. Lint grep on promoted bytes:
`sorry|admit|axiom|native_decide|macro|syntax|elab|attribute`,
`#`-commands, double-quote — expect zero; Gemini credit line
survives. Then:

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_coleman_gate_bridge.lean \
  drafts/check_20261219_coleman_gate_bridge.log; echo EXIT:$?
```

Accept EXIT:0 + elapsed recorded. A drafts-path green does not
count as root green (different byte stream / module name).
Axioms scratch after (separate file, no `#` in deliverable):
`GoormaghtighH2ColemanGate.no_curve_sol_of_gate3`,
`margin_not_dvd`, `gate_root_t19` — subset of standard three
only. Docs same turn, wording: "GateCert3 finite gate +
assembly checked EXIT:0; shape/vanishes remain labelled theory
fields." Never "H3 closed" / "GateCert3 closes C7/C13/C19".
No bridge edit in 2a; `curve_B` stays a field.

### 2b. shape/vanishes discharge — theory-gated, per t, C7→C13→C19

Not landable today: no true-annihilator row exists yet.
`shape` = S-centred series / exact valuation (Wall 2, no
Mathlib Coleman library); `vanishes` = α ∈ true Ann (Stoll
cond2 halving / generator route; Stage-1 D0 rows
necessary-not-sufficient; P₀ gate = α₀-unit / c_e Newton
polygon, j₀ patterns insufficient). Order by gate hardness:
C7 first (ker1 unconditional, bnfcertify=1, cond2 vacuous),
C13 second (ker2, first real cond2 gate, GRH-conditional —
certify EXIT:124 full+quotient; `vanishes` provenance carries
GRH label until removed/bypassed), C19 last (ker6,
GRH-conditional). Per t, one serialized landing each:

1. Replace `gateCert{t}` row only if the true-Ann row differs
   from `[1,0,…,0]`; re-verify `gate : ¬ 3 ∣ evalCoeffs row 2`
   for the new row (large Ann dim does not imply a row outside
   `ker(α ↦ A(2) mod 3)`).
2. Supply `shape` and `vanishes` proofs (or narrower labelled
   subfields with per-field OBLIGATIONS rows at creation —
   never absorb silently); keep `GateCert3` statement shape
   unless a restatement sheet is reviewed first.
3. Check (main only), same command as 2a with per-t log suffix,
   e.g. `drafts/check_20261219_coleman_gate_bridge_c7.log`;
   axioms scratch for `no_curve_sol_gate_t{t}`.
4. Acceptance wording per t names provenance + GRH label
   exactly; a C7 discharge says nothing about C13/C19.

### 2c. Bridge slice wiring (only after 2b green for that t)

Separate serialized bridge edit + full Step-1c check command
(new log, e.g. `drafts/check_20261219_bridge_curveB_c7.log`):
import `h2_coleman_gate_bridge` (build its olean first, `-R .`,
as in 1a), convert `RawSol` slice (y%12=8, log y ≥ 8.2,
t = that t) to `CurveSol t` (note `hmod : y % 36 = 20` must be
derived, not assumed — if the slice does not imply it, the
conversion lemma is owed work, not a cast), discharge that
disjunct of `curve_B` (:3055-3057 post-Step-1 anchor re-grep),
shrink `curve_B` to the still-open t list. Never shrink
`curve_B` ahead of a discharged slice; never wire Stage-1 rows.

## Step 3 — Pronic BHV `Q ≠ 0` repair (independent, gap-filler)

Sources: `drafts/pronic_bhv_repair_ready.md` +
`drafts/pronic_apply_review.md` (GO with anchor corrections;
review wins on line numbers). Claim discipline: pronic route
does not consume BHV before or after; sequence kill is
unconditional (`h2_pronic_universal_non_wieferich`,
`h2_pronic_universal.lean:391`). This step does not advance
`pronic_large_t` (m=1 solution→sequence bridge owed, separate
queue) and must not displace Steps 1/2/4. Slot only in a
serialized-check gap. Defect: `BHVOddLehmerHyp` false as
quantified, counterexample `(R,Q,ℓ)=(-1,0,15)`.

Apply 4 edits (or regenerate check copy, preferred if
reproducible; hand-patch noted in log header):
`h2_pronic_complete_bhv.lean` replace :205-214 (docstring +
structure, insert `Q ≠ 0 →` after `IsCoprime R Q →`) and
:231-232 call site (insert `(pow_ne_zero 2 (by omega : y ≠ 0))`
as second argument, after coprimality); same two edits in
`h2_pronic_complete_bhv_check.lean` at :5612-5621 and
:5638-5639. Patching source only leaves the false hypothesis
in a file named "check" — the easiest way to botch this.
Imports unchanged (:1-8, minimal); pre-registered no-new-import
fallback if `pow_ne_zero` fails:
`(by intro h; exact absurd (pow_eq_zero h) (by omega : y ≠ 0))`;
if that also fails, stop — at most one targeted module import,
named in log. Pre-check greps: `grep -c "Q ≠ 0"` = 3 per file,
`grep -c "pow_ne_zero"` = 1 per file, diff has no new
`sorry|admit|axiom|native_decide`; eyeball argument order
(greps catch counts, not order). The stale "BHV-conditional"
comment at `h2_assembly_restatement.lean:46-49` is NOT fixed
here (bridge task's fix; Step 1 Hunk 4a already states it
correctly in the bridge).

Check (main only):

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh h2_pronic_complete_bhv_check.lean \
  drafts/check_20261219_h2_pronic_complete_bhv_qrepair.log; echo EXIT:$?
```

Accept EXIT:0; `#print axioms` for `h2_pronic_complete_all_k`
and `h2_pronic_quadElt_complete_all_k` only
`[propext, Classical.choice, Quot.sound]`, no `sorryAx`
(pre-repair logs 1–3 contain `sorryAx`, never cite; check4
superseded by this log). Caveat recorded in log/docs: this
elaborates only the concatenated `_check` copy, whose imports
are broader than the source's :1-8 — it does not prove
`pow_ne_zero` resolves through the source closure
(`import h2_pronic_universal` :8). Either additionally check
the source (build `h2_pronic_universal.olean` with `-R .` as
in 1a, then `./h2_check.sh h2_pronic_complete_bhv.lean
drafts/check_20261219_h2_pronic_complete_bhv_source.log`) or
record explicitly that source elaboration remains unverified.
Never claim both files checked on one log. Docs same turn per
ready sheet §6 (OBLIGATIONS row 24, `dead_end.md:8`, plan/
README/STATUS wording); BHV remains labelled published
hypothesis, not formalized, not instantiated.

## Step 4 — Small-t t=3/4/5 (CAS-gated Lean, then bridge split)

Anchor: `closed_small_t` (bridge :3034-3035 pre-Step-1,
unchanged by Step 1; re-grep after Step 1) — `2000 < s.y →
4 ∣ s.y → s.t ≤ 5 → False`. Sources: `drafts/small_t_next.md`
(Steps A–E), `drafts/t3_small_curve_pipeline.md` (G1–G6).
Do NOT instantiate current `ChabautyHypotheses`
(`h2_n6_chabauty.lean:242`) / `ChabautyHypothesesN8`
(`h2_n8_chabauty.lean:165`) — no membership field; structure
v2 first (small_t_next Step E): `points_exhaustive` or direct
`chabauty13` field, C1/C2/C3 labelled subfields, `F2KernelCert`
data, per-field OBLIGATIONS rows at creation, minimal Mathlib
imports. Rename Zone3 → C3/C4/C5 in all new files. t=2 is a
separate genus-1 leaf: scope explicitly, do not let
`closed_small_t`/R3 H4 silently absorb it (verify `RawSol.ht`
lower bound at wiring time).

CAS state at writing (RESULT lines, grep-verified): t4
`kerDim=1` = threshold 1, `kerEqD0=1`, σ 9/9 cond1=1
(`drafts/pari_20261219_t4_selmer_fast1.log`, EXIT:0; log still
says GRH=1 as run) + certify full=1
(`drafts/pari_20261219_t4_certify2.log`); t5 `kerDim=2` =
threshold 2, σ 11/11 cond1=1, second kernel vector
UNIDENTIFIED — never label d3 without D3 descent coords
(`drafts/pari_20261219_t5_selmer_fast1.log`, EXIT:0, GRH=1 as
run) + certify full=1 (`drafts/pari_20261219_t5_certify.log`);
t3 certify full=1 only (`drafts/pari_20261219_t3_certify_toy2.log`)
— no t3 Selmer RESULT yet. Certify=1 in a separate log does
not retroactively relabel a GRH=1 Selmer log: the Lean
instantiation must cite both logs and state exactly which half
each certifies. JSON/verifier owed per curve before Lean
instantiation (parameterised, no hardcoded dims).

Lean order within Step 4 (each its own serialized check, main
only; no check command is runnable until its draft file exists
— command shape given so the slot is pre-registered):

### 4a. t4 first (cheapest: ker = ⟨d0⟩, cond2 vacuity screen)

Gate before Lean: verifier on `drafts/t4_selmer_fast.json`;
cond2 vacuity screen (rank σ=1 + σD0≠0 ⇒ vacuous) before
staffing halving. Then structure-v2 instance + closure theorem
for C4 in a new root file (name fixed at draft time, e.g.
`h2_c4_small_t.lean` — placeholder, not an existing file):

```bash
cd ~/workspace/goormaghtigh-lean
./h2_check.sh <new_c4_file>.lean \
  drafts/check_20261219_c4_small_t.log; echo EXIT:$?
```

Accept EXIT:0 + axioms scratch (standard three) for the
closure theorem; labelled theory fields named in docs, no
"C4 closed" unqualified while any field is labelled.

### 4b. t5 second (kerDim=2, unidentified second vector)

Gates: verifier on t5 JSON; second-vector identification or
explicit UNIDENTIFIED labelling carried into Lean field names;
index-72 flag disposition recorded. Same command shape:
`./h2_check.sh <new_c5_file>.lean
drafts/check_20261219_c5_small_t.log`. Zero slack
(kerDim = threshold): any verifier mismatch stops the landing,
does not get averaged away.

### 4c. t3 last (rank 1; Exact-3 threshold 0 fails by design)

Gates: field probe (basis/index/d_K/h_K/units) + Selmer via
fast exporter once S/amb pinned from probe (do not guess amb);
jac-order table reconciliation (G3) before citing either;
Coleman p=13 calibration (G4: annihilator row, 16 disks, c1
unit; sieve alone does not close — both halves stated
together; α₀-unit/c_e gate discipline). Same command shape:
`./h2_check.sh <new_c3_file>.lean
drafts/check_20261219_c3_small_t.log`.

### 4d. Bridge split wiring (only as slices discharge)

Per discharged t (or once, after 4a–4c all green — preferred,
one bridge edit): split `closed_small_t` by t / replace with
per-t fields shrinking to still-open t, dispatch site
:3189 pre-Step-1 (`H.closed_small_t s hsmall h4 ht5`, re-grep)
updated in the same edit; full Step-1c check command, new log
`drafts/check_20261219_bridge_small_t.log`; axioms scratch for
`no_rawSol`/`conclusion_of_no_rawSol`. Never shrink
`closed_small_t` ahead of a checked slice; t=2 leaf handled
explicitly in the same sheet that touches `t ≤ 5`.

## What this order does not do

No step discharges `hg`, `closed_small_assembly` (assembly
file absent; coverage 970/970 script-verified only),
`pronic_large_t`, `curve_A` t∈{6,…,19}, `curve_B_small`,
`closed_mod4`, `prime_factor`, `exists_prime_two_mod_three`,
or any GRH label beyond the per-t provenance stated above.
Selmer data complete ≠ assembly. LTS packaging (OAI imports,
`#print axioms` block, v4.33.1 port) is separate, Jason-gated.

## Friction footer

- Friction: four landings were described in seven sheets at
  three different states (bridge patch + review corrections,
  GateCert3 ready + check plan + already-green drafts copy,
  BHV ready + apply review, small-t queue predating t4/t5
  RESULTs), with stale anchors in OBLIGATIONS (`closed_small_t`
  cited :2820 vs live :3034) and a green GateCert3 log whose
  file lives in drafts/ while every sheet says "extract to
  root". Without one order sheet, main could wire GateCert3
  into a `curve_B` about to be restated, or spend the
  serialized slot on BHV hygiene ahead of the bridge.
- Rule (smallest fix): one landing-order sheet per assembly
  wave, stating per step: source sheet + which wins on
  conflict, live anchors re-grepped that session, exact check
  command + log name, acceptance wording, and the gate that
  must be green before the step is even landable; supersede it
  in place as steps land, never stack a second order sheet.
- Expected effect: main runs checks in dependency order with
  no re-derivation; measure by next wave needing zero
  order/anchor corrections at apply time; keep/revise/prune
  when Step 1 lands.
- Guessed: new small-t file names (placeholders, flagged);
  t4 cond2 vacuity (screen owed, not assumed); GateCert3
  drafts bytes = canonical (diff owed at 2a). Nothing else
  load-bearing is guessed; no Lean/CAS/git was run by author.
