# t8 promotion — exact exec protocol, steps 3–5 (swarm52 9/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. This sheet authorises
no run by itself: main owns sequencing, Lean checks are main-only
serialized (one at a time, swarm quiesced), one heavy CAS at a
time (none is queued here — the landed row needs no re-export).

Sources of record, read in full by author:
`drafts/t8_promotion_queue_exact.md` (slot identity, ordered
steps), `drafts/t8_exact_lift.md` (step 2 design, labels L1–L3,
§6 consumption spec), `drafts/t8_basis_code_audit.md` (step 1
verdict), `drafts/coleman_trueann_v2.md` (five-part assembly,
ceilings). Detail companions cited where used:
`drafts/coleman_promotion_next.md` (S1a/S1b/S1c definitions,
shape mismatches §4.1, Lean plan §4.2–4.3), `drafts/t8_pivot_audit.md`.

## 0. State at writing — what is already discharged

Queue steps 1–2 are done as paper/code audit; steps 3–5 below
are the whole remaining slot.

- **Step 1 DONE (basis-factor/pivot audit).**
  `t8_basis_code_audit.md` verdict: **raw-dot reading holds,
  c ≡ 19980 (mod 3¹⁰)**; `basis_factor` already folded into
  `D0_log_row_mod` exactly once (exporter
  `coleman_t8_export_fix.py` L311–313), kernel/`alpha_full`
  coordinates already ω-basis coordinates (L322–328, L155–170,
  L223–225), pairing is the plain dot (L207–210). Shadows
  49707 (factor re-applied) and 11880 (factor inverted) are
  rejected artefacts. No re-export, no hand-patch. Label L2 of
  `t8_exact_lift.md` §4 is an audited code fact, still cited.
  Residual pin carried: Sage basis `X^i dX/(2V)` is a repo pin
  (a common factor-2 error would cancel in c; only a per-index
  discrepancy could move the shadow, none indicated).
- **Step 2 DONE as design (exact lift).** `t8_exact_lift.md`:
  unique c ∈ ℚ₃, c := −L₀/L₁₃, v₃(c) = 3, c ≡ 19980 (mod 3¹⁰),
  α := ω₀ + c·ω₁₃, α_hol = e₀ **exactly** (ω₁₃ non-holomorphic),
  unit pivot L₁₃ shadow 44465 (¬3∣44465), L₀ shadow 40554
  (v₃ = 3). The lift is discharged only when step 4's fused
  field carries it (§3 below); until then it is designed, not
  discharged. Never write "α = ω₀ + 19980·ω₁₃" without
  "mod 3¹⁰ shadow" attached — that α kills log D0 only mod 3¹⁰.
- Parts (i) Stage-1 gate row and (iii) Stoll cond1/cond2
  membership are landed (pins §1). Promotion = closing
  (ii) + (iv) + (v) on top; no part substitutes for another.

**Counts unchanged until §5 exit: Coleman Stage-1 exports = 4
(C7, C13, C19, t8); promotions / true-Ann assemblies = 0;
curves closed by Coleman = 0; H2 open.**

Ceiling until this protocol completes, quotable whole:
**"both halves landed, promotion owed"** — precisely: "t8
Stage-1 D0 row, α₀-unit, prec10/guard15 stable, unit pivot at
column 13, shadow c ≡ 19980 mod 3¹⁰, basis-factor convention
code-audited (raw dot; factor folded into D0 row once); exact
lift designed, not yet discharged; cond2 finite layer EXIT:0;
promotion gates S1a/S1b/S1c + shape/vanishes open."
Not a true annihilator, not an exact differential in Lean, not
"t8 closed", no % bump from steps 1–2.

## 1. Pinned inputs (re-verify by hash at consumption; drift = STOP)

Author-recomputed sha256 on 2026-12-20. Main re-pins every row
in the step-4 generator header and the step-5 check-log header;
any mismatch stops the slot before transcription — regenerate
this sheet against the new artefact, never edit a pin to fit.

| input | sha256 |
|---|---|
| `drafts/coleman_t8_p3_logD0_export_v2.json` | `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768` |
| `drafts/coleman_t8_export_fix.py` (producer, audited) | `340da9239418ea9017cb301328b0defe181bee9367c2b5d135563e9e8de669ad` |
| `drafts/coleman_t8_p3_validator.py` | `8fa0dc6a7baa02f1a1f3fd78e4c296637e42d29793c7b9534aef876fc24b7f63` |
| `drafts/t8_selmer_fast_v3.json` | `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781` |
| `drafts/stoll_q_t8_export.json` (cond2 prod) | `fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9` |
| `drafts/h2_stoll_cond2_bridge.lean` (68 thm) | `dd0514a37d3a5d298cbc262c327f9880454ee4c270c5ac0c1cfda8675c5cb4dd` |
| `drafts/gen_cond2_bridge.py` | `49026830451d59e47e966378da8994aea8a42636ddf0051892c9ad061686db85` |
| `h2_coleman_branchA_p3_bridge.lean` (root; = `drafts/coleman_branchA_p3_bridge.lean.txt`) | `1cefcc076f4cf4f0f7b8dafac2af95bd166f6d05ac06a37527f618b796045f41` |
| `drafts/t8_promotion_queue_exact.md` | `1eec92b3dd867a404123e8eed0382d20d59b8dce3ff732b2f15bca89a1d10644` |
| `drafts/t8_exact_lift.md` | `c4478dd7b355e5ab5fa275f96c04a4fee0395bce4abfa919fa884a7ee2da5d84` |
| `drafts/t8_basis_code_audit.md` | `c54f7c01c92641711fce6dfb6e2b9b9198f5ef21862a658aa7a0826ea12679ee` |
| `drafts/coleman_trueann_v2.md` | `fc7e11fe8be0650c668798241e1e1410b631211e8fd304308fdbe031e598296d` |
| `drafts/coleman_promotion_next.md` | `072eada21b221ba56dd803e0dd10a1e59a6ef9427dbb1b466b5eb5e84472d706` |

Facts carried with the pins (quote with labels, do not upgrade):

- Row: schema `coleman_d0/v2`, t=8, p=3, g=7, Branch A, slice
  y ≡ 0 mod 12, model W² = g₈(y) = 4·R₁₆(y) − 3, W = 2x+1,
  basis ω_j = y^j dy/W, j = 0..13, holomorphic = first 7.
  Export RESULT (`coleman_t8_p3_export_20261220.log`):
  `gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
  prec=10 guard_prec=15 stable=1 ortho=1 elapsed=29.08`,
  EXIT:0. Validator `--strict` EXIT:0
  (`coleman_t8_p3_validate_20261220.log`), PASS_ALPHA0_UNIT /
  FULL_STAGE1_EXPORT shape. Named row
  `alpha_hol = [1,0,0,0,0,0,0]`,
  `alpha_full = [1,0,…,0,19980]` (length 14),
  `D0_log_row_mod = [40554, 34263, 33471, 34884, 1944, 19251,
  12744, 15300, 429, 25767, 23790, 36143, 26870, 44465]`,
  `D0_log_scaling_exponent = 1`, `D0_log_min_valuation = −1`,
  `basis_factor[0] = [1,8192]`, `basis_factor[13] = [8192,1]`
  (provenance only — never re-apply, §0).
  `kernel_dim = 13 = 2g−1` (D0-log) ≠ Selmer `kerDim = 3`;
  conflating them voids every sentence in this protocol.
  `membership` field still reads Stage-1; correct until §5.
- Membership: Selmer v3 kerDim=3 < thr=5, slack 2,
  kerDimUpper=3, isoUsed=0, depUsed=0, localDim=17, σ 17×3,
  kerSigmaDim=0, cond1 true, d0Coords `[1,0,1]`,
  **unconditional** (certifyMode=2/certifyResult=1,
  `pari_20261219_t8_certify.log`; never source unconditionality
  to a halving log's GRH tag; lends nothing to GRH neighbours).
  Cond2 prod N=1280/1290, depth=4, |Y|=4, constancy mod4,
  disk 0 mod 4; Q-verifier `RESULT stoll_q_verifier t=8 s=3
  rankSigma=3 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`
  (`stoll_q_t8_verify.log`). Diag N=1400 is pricing history;
  quote prod only. Finite layer in cond2 bridge:
  `cond1_t8`, `sigmaD0_t8_eq`, `cond2_t8`, `cond2_t8_excluded`
  (cond2 pair propext-only, never quote axiom-free).
- Branch A p3 bridge (root file above): checked EXIT:0,
  48s (`drafts/check_20261219_coleman_branchA_p3_bridge.log`,
  Lean 4.34.1, Mathlib d13f23b7); its in-file header still says
  "DRAFT, UNCHECKED" — stale header, same sha as the checked
  file; quote the log, flag the header, do not re-check on
  header wording alone. Shape: `CurveSolA3` (y>2000, y%12=0,
  3∤t), two known disks zeroZero/zeroNegOne,
  `series_ne_zero_known3` proved, assembly modulo labelled
  C1 `annihilator_vanishes`, C2 `series_tail_bounds`
  (tail = (y·3)·K), C3 `diskOf_spec`. Two shape mismatches
  block naive instantiation (`coleman_promotion_next.md` §4.1)
  and are resolved by decision in §3.1, not by filling.

Preflight before step 3 (main, light): all sha256 above match;
RESULT/EXIT lines above present in their logs; no Lean/CAS job
running; MemAvailable ≥ 300Mi gate computed and logged before
any Lean slot (defer below threshold, never lower to fit);
`lean` resolved by exact path `~/.elan/bin/lean` (not on
default PATH — bare `lean` died EXIT:127 once) and echoed in
every check-log header.

## 2. Step 3 — theory labels (main-supplied; do not invent)

Main writes the label text; this protocol fixes only which
labels must exist, what each must state, and where they live.
No swarm agent fills a label value. Each label gets an
OBLIGATIONS row at structure creation (§3), and the fused
field's doc comment (§3.3) cites every label by name. Labels
travel in the same sentence as any claim they support, forever;
none is discharged by a finite check, a verifier `ok=1`, or a
neighbouring curve's label.

- **L1 (row = log D0).** `D0_log_row_mod` is the common-scalar-
  scaled reduction mod 3¹⁰ of the Coleman log of
  D0 = [(0,1) − ∞]-class (sign/basepoint convention:
  F_α(P) = ⟨α, log[P−∞]⟩, [P−∞] = ±D0 at the two known
  centres) in the basis dual to ω_j; Coleman D0 = Stoll Γ=⟨D0⟩
  generator (d0Coords `[1,0,1]`, `sigmaD0_t8_eq` evidence).
  Most consequential label: a unit-multiple mismatch leaves c
  defined but kills the wrong class. Includes the `/2` halving
  and common 3^s scaling geometric reading (common scalars;
  cannot affect c or the kernel).
- **L2 (basis convention) — audited, cited.** Raw dot;
  `basis_factor` folded into the D0 row once, never re-applied;
  cite `t8_basis_code_audit.md` with exporter pointers
  L311–313 / L322–328 / L207–210, plus the residual Sage-basis
  pin (`X^i dX/(2V)` repo pin; common-factor-2 error cancels).
- **L3 (pairing form).** ⟨·, log D0⟩ is the plain dot product
  in ω-coordinates; no cup-product/residue matrix intervening.
- **S1a (σ identification).** Exported σ is Stoll's σ
  (δ₂/B2a coordinates; ambient ⊇ Sel⁽²⁾ exhaustive).
  Unconditional at t8, isoUsed=0 — no ISO-ROW-OPEN label, and
  no GRH/depUsed label imported from t6/C13.
- **S1b (halving completeness).** qSet ⊇ q(i(X)+Γ): halving
  completeness depth 4<40, N=1280/1290 stability, Cor 3.2
  constancy mod4. State explicitly: Q-verifier PASS does not
  check constancy/residuals; `cond2_t8` is the finite
  intersection check only.
- **S1c (Stoll Thm 2.1 + saturation ⇒ vanishing).** Exact form
  cited (torsion-Γ form inapplicable): cond1+cond2 ⇒
  i(P) ∈ Γ̄ for slice points; ∃n≠0, m: n·i(P) = m·D0; log +
  pairing with α + basepoint identity ⇒ n·F_α(P) = 0 ⇒
  F_α(P) = 0. No Route B generator search is staffed — Route A
  has not failed.
- **Shape pins (C2/C3 side).** Stoll disk X: y≡0 mod 4,
  slice ⊆ X (y≡0 mod 12 ⇒ y≡0 mod 4) written out; Coleman
  disks exactly the two known y≡0 mod 3 disks (y=1 pair, y=2
  ramified disk slice-disjoint); one row gates both disks,
  α₀=1 unit, per-disk c₁ = ±α₀ = ±1 with the sign asserted at
  each centre stated in the header (finite check is
  sign-insensitive, `lead_spec` needs only ¬3∣c₁; the pin is
  theory); c₀ = 0 exactly at both centres; C2 tail=(y·3)·K and
  series identification labelled theory (no Mathlib Coleman
  library; Sage numerics are not a shape discharge); C3
  shrunk to proved lemma if possible (y%12=0 ⇒ 3∣y;
  x%3∈{0,2} from equation mod 3), else labelled field —
  either way an OBLIGATIONS row. One normalisation a₀=1 shared
  by shape and vanishes; any rescale of α is a new sheet.
- **B1/B2/C1/C2 applicability.** Main records which of
  B1/B2/C1/C2 apply to t8 and their field names before step 4
  (queue sheet: source gives no t8-specific values — main
  supplies them). C1 is realised as the fused field §3.3, C2 as
  `series_tail_bounds` shape above; B1/B2 either named with
  OBLIGATIONS rows or explicitly recorded not-applicable with
  reason. Silence is not a disposition.

Step-3 exit: label text + OBLIGATIONS rows drafted and pinned
in the step-4 file header verbatim. A label that cannot be
stated exactly pauses promotion at that gate; finite layers
remain valid as finite data (§6 routing).

## 3. Step 4 — single-row fused certificate

### 3.1 Shape decisions (recorded in header before generation)

Per `coleman_promotion_next.md` §4.1, both recommended options,
main confirms or overrides explicitly — never by drift:

1. **Log-cert truncation: option (b).** Bridge untouched; the
   length-14 orthogonality shadow lives as standalone theorems
   in the t8 file, consumed by the fused field's doc comment.
   Forbidden: instantiating `ColemanLogCertA3.logs` with the
   length-7 truncation (dot 40554 ≢ 0 mod 3¹⁰ — fails) or with
   `genCount=0`/empty matrix (passes vacuously, destroys
   provenance). Full length-14 row is mandatory everywhere.
2. **Two-row/rank shape: option (a), single-row fused cert.**
   Rank dropped; one α₀-unit row + vanishes + shape excludes
   the slice (GateCert3 precedent), assembly reuses
   `series_ne_zero_known3`. Forbidden substitutes: vacuous log
   fill, two-row rank substitution, kerDim=3 quoted as a rank
   bound, second kernel row without its own C1. Option (b)
   (second row e₁+23328·e₁₃) only if assembly wiring already
   consumes the two-row shape — main decision, recorded.

File: `drafts/h2_coleman_t8_promotion.lean` (main pins final
name/path at staffing; `.lean.txt` staging then copy to check
name is acceptable if recorded). Imports minimal only, never
`import Mathlib` wholesale. Main confirms before generation
whether root bridge / cond2 bridge are importable modules or
standalone (cond2 bridge is Prelude-only, namespace
`GoormaghtighH2StollCond2`) and records the mechanism in the
header — referencing `cond2_t8` cross-file is a build-mechanism
question, not to be discovered mid-check. If standalone, copy
bodies, do not import, and say so.

### 3.2 Generator-transcribed finite layer

Generator script (main pins name, e.g.
`drafts/gen_t8_promotion.py`), cond2-bridge style:
refuse-to-emit asserts + `--check` byte-identical regeneration.
No hand-edited JSON, no hand-copied row tables into Lean.

Refuse-to-emit asserts, all before any emission (exit 1,
sentinel/output untouched on any failure):

- sha256 of export JSON, Selmer v3 JSON, cond2 q-export equal
  §1 pins; export schema/t/p/g/prec/guard =
  `coleman_d0/v2`/8/3/7/10/15; `kernel_dim=13`,
  `alpha0_hol_mod3=1`, `alpha0_pass_rows=1`, stable/ortho=1.
- `alpha_full` length 14, equals `[1,0,…,0,19980]`;
  `alpha_hol` length 7, equals `[1,0,0,0,0,0,0]` and is the
  length-7 prefix of `alpha_full`; `D0_log_row_mod` length 14,
  equals §1 row; scaling exponent 1, min valuation −1.
- Raw dot `Σ alpha_full[j]·D0_log_row_mod[j] ≡ 0 (mod 59049)`
  recomputed in the generator; weighted shadows refused:
  last entry 49707 or 11880 (or either weighted dot vanishing
  in place of the raw dot) ⇒ refuse — convention regression.
- Pivot: ¬3∣44465, gcd(44465, 59049)=1; v₃(40554)=3;
  19980 = 3³·740, ¬3∣740; α₀=1, ¬3∣1.
- Selmer side: kerDim=3, thr=5, kerDimUpper=3, isoUsed=0,
  depUsed=0, d0Coords `[1,0,1]`, certifyMode=2/certifyResult=1;
  q-export `selmer_json_sha256` equals the v3 pin halving
  consumed (Gate T hash chain).

Emitted data (names per `t8_exact_lift.md` §6):
`alphaFull8 = [1,0,…,0,19980]`, `alphaHol8 = [1,0,0,0,0,0,0]`,
`d0LogRow8` = §1 row, pivot index 13, prec 10. Kernel basis
(13×14) transcribed only if an ortho-of-basis claim is made —
default: not transcribed, not claimed.

Finite lemmas, `decide +kernel`, no `native_decide`, no
sorry/admit/axiom/macro/syntax/elab/attribute/#-commands in the
emitted file (LTS-forbidden set; `#print axioms` lives only in
the §4 scratch file):

- `alphaHol8_eq` / length pins: `alphaFull8.length = 14`,
  `alphaHol8.length = 7`, prefix relation.
- `ortho_mod_3pow10`: full length-14 dot ≡ 0 mod 59049
  (equivalently `40554 + 19980·44465 ≡ 0 (mod 59049)` — state
  the form the doc comment quotes, quote that one everywhere).
- `pivot_unit`: ¬3∣44465 (and/or 44465 invertible mod 59049 —
  one form, quoted consistently; uniqueness of the shadow
  residue follows from it).
- `alpha0_unit`: ¬3∣1.
- `lead_zeroZero` / `lead_zeroNegOne`: coeffs [0,1] / [0,−1]
  satisfying `lead_spec` shape, signs as pinned in §2.

### 3.3 Fused labelled field + assembly corollary

One field, `annihilator_vanishes_of_stoll_t8` (main pins exact
name/statement): asserts existence of exact α ∈ H¹_dR(C₈)⊗ℚ₃
with α_hol = e₀ exactly, ⟨α, log D0⟩ = 0 exactly, and
F_α(P) = 0 on the Branch A slice y≡0 mod 12 — via c := −L₀/L₁₃
(unit pivot, shadow §3.2), S1a/S1b/S1c, Γ=⟨D0⟩,
saturation⇒vanishing. Doc comment cites, in order:
`t8_exact_lift.md` §2 (ratio definition), §3 (shadow lemmas),
§4 labels L1–L3 with §0 audit outcome (L2 pointers), §2 labels
S1a/S1b/S1c, cond2 tag q_computed (prod N=1280/1290, verifier
ok=1), unconditional-via-certify, isoUsed=0/depUsed=0, shape
pins. The field is a labelled hypothesis/structure field —
never a vacuous `Prop`, never sorry/axiom, never a field
asserting only the mod-3¹⁰ congruence (that substitution is
the known failure mode). Lean has no Coleman log: c ∈ ℚ₃ is
asserted, not constructed in-Lean from the shadow, and the
doc comment says so.

Assembly corollary: `CurveSolA3 8 → False` modulo the labelled
fields (C1-fused, C2, C3-or-lemma), via `series_ne_zero_known3`
single-row route. Wiring into `curve_A` dispatch is a separate
last gate — not this file, not this slot. Per-field OBLIGATIONS
rows created at structure creation.

## 4. Step 5 — serialized Lean checks (main only)

Two serialized checks, swarm quiesced, one at a time, memory
gate §1 before each. Log names pre-registered (main adjusts
date only if the run date differs, recorded in header):

- **Check A (finite layer):** §3.2 data + lemmas only.
  Log `drafts/check_20261220_t8_promotion_finite.log`.
- **Check B (fused + assembly):** full file §3.2+§3.3.
  Log `drafts/check_20261220_t8_promotion_fused.log`.
  Check B only after Check A EXIT:0 at the same finite-layer
  bytes; any byte change to the finite layer re-owes Check A.

Invocation pattern (exact path pinned, header echoes it):

```
file: drafts/h2_coleman_t8_promotion.lean
lean_path: /home/hatch/.elan/bin/lean
mutations_pre_registered: <§4.2 list verbatim>
<UTC timestamp>
<sha256 of file checked>
Lean (version 4.34.1, …)
<free -h output>
EXIT:0
elapsed_seconds: <n>
```

Command: `PATH=$HOME/.elan/bin:$PATH lean <file>` for an
import-free/Prelude-only file; if the §3.1 mechanism decision
imports bridge/Mathlib modules, main pins the exact
`LEAN_PATH` in the header before the run (precedent:
`check_20261219_coleman_branchA_p3_bridge.log`) and imports
only what is needed. EXIT:0 required; a missing EXIT line or
a RESULT-less log is failure even on process exit 0. Failure
routing §6 — regenerate, never hand-merge lists.

### 4.1 Axiom gate

Scratch file (not the emitted file) with `#print axioms` for
every emitted theorem/lemma, checked in the same serialized
slot discipline. Log
`drafts/check_20261220_t8_promotion_axioms.log`, EXIT:0.
Expected: finite lemmas axiom-free or propext-only, stated
per theorem; assembly corollary's axioms exactly as recorded
(propext inherited if `cond2_t8` consumed — state it).
Red flags, any one = STOP and diagnose: `sorryAx`,
`ofReduceBool`, unexpected `Classical.choice` / `Quot.sound`,
any axiom beyond the pre-stated set. The fused field is a
hypothesis, not an axiom; if it appears in an axiom list the
shape is wrong.

### 4.2 Mutations (pre-registered, binding labels mandatory)

Each mutation applied to a scratch copy; original file sha
unchanged afterwards; quote per-mutation results, never bare
"mutations EXIT:1". Log
`drafts/check_20261220_t8_promotion_mutations.log`.

1. `alphaFull8` last entry 19980 → 19981: expect
   `ortho_mod_3pow10` fails, MUT_EXIT:1 (binding; dot shifts
   by pivot 44465 ≢ 0 mod 59049).
2. Last entry 19980 → 49707: expect MUT_EXIT:1 (binding;
   weighted-shadow regression — raw dot no longer vanishes,
   uniqueness via unit pivot).
3. Last entry 19980 → 11880: expect MUT_EXIT:1 (binding;
   inverse-weighted shadow, same reason).
4. `d0LogRow8[13]` 44465 → 44466: expect MUT_EXIT:1 (binding;
   ¬3∣44466 false, pivot-unit lemma fails; dot also shifts).
5. `alphaHol8[0]` 1 → 3 (and `alphaFull8[0]` likewise):
   expect MUT_EXIT:1 (binding; `alpha0_unit` ¬3∣3 false).
6. Truncation control: length-7 hol dot stated as ≡ 0
   mod 59049: expect MUT_EXIT:1 (binding; dot = 40554 ≢ 0 —
   proves the full length-14 row is load-bearing, §3.1.1).

A mutation that passes (MUT_EXIT:0) is a logged shape defect:
the corresponding lemma is non-binding as stated; reprice
before quoting, do not silently drop the mutation.

## 5. Exit criterion (exactly one of)

- **Pass:** Checks A+B EXIT:0 at pinned shas, axiom gate clean
  as pre-stated, mutations 1–6 binding as pre-registered,
  generator `--check` byte-identical, labels §2 + OBLIGATIONS
  rows in place, docs updated same turn (STATUS / plan /
  README / OBLIGATIONS / agents.md + cond2/true-Ann sheets'
  t8 row; supersede in place, do not stack). Then quotable,
  whole: **"t8 true-Ann-on-the-slice (Route A/Stoll):
  exact α = ω₀ + c·ω₁₃ ∈ H¹_dR(C₈)⊗ℚ₃, c := −L₀/L₁₃,
  v₃(c)=3, shadow c ≡ 19980 mod 3¹⁰ (raw dot, basis-factor
  code-audited), α_hol = e₀ exactly, ⟨α, log D0⟩ = 0 exactly,
  F_α vanishes on y≡0 mod 12 slice; unconditional
  (bnfcertify=1), alpha0_hol_mod3=1, prec10/guard15 stable,
  cond2 prod q_computed verifier ok=1; modulo labelled
  L1/L3, S1a/S1b/S1c, C2/C3 shape fields; finite layer
  EXIT:0, axioms as recorded; not wired into curve_A,
  t8 not closed, H2 open."** Becomes the template shape for
  later promotions; no second promotion shape staffed before
  this lands. Any % rejudge is a separate sheet, not implied.
- **Logged shape defect** repricing later promotions before
  any of them start (mutation non-binding, label unstatable,
  build-mechanism block, axiom red flag).

Anything short of either leaves the §0 ceiling and counts
unchanged: no unqualified "true-Ann", no "t8 closed", no
"α constructed in Lean", no % bump. "Curve closed"
additionally needs bridge/LTS wiring, outside this slot.
Nothing committed/pushed/submitted without Jason approval.

## 6. Failure routing (pre-registered)

- Pin drift (§1) ⇒ STOP, re-issue sheet against new artefact;
  never edit a pin, JSON, or Lean table to fit.
- Label (§2) cannot be stated exactly / S1a/S1b audit finds
  ambient or local-row defect ⇒ label travels, promotion
  pauses at that gate; finite layers stay banked as finite
  data. Enlarging Γ restates S1c + orthogonality target
  before any consumption.
- Generator refuse-to-emit fires ⇒ transcription/input bug
  until proved otherwise; fix generator or input provenance,
  never weaken an assert to emit. Weighted-shadow refusal
  (49707/11880) specifically means convention regression —
  back to §0 audit, not a number patch.
- Lean finite layer fails `decide +kernel` ⇒
  transcription/generator bug until proved otherwise;
  regenerate byte-identically, never hand-merge.
- Axiom red flag / non-binding mutation ⇒ §5 shape-defect
  exit; do not quote the affected lemma.
- No Coleman re-export is queued. If main nonetheless re-runs
  one: single serialized CAS slot, cap 900s judgement (~30×
  the 29.08s anchor; expiry = record + reprice, never silent
  extension), validator `--strict` + eyeball pins
  (basis_factor shape, branch/slice/gate_disks are validator
  gaps) + sha256 in the same slot, or it did not happen;
  fresh export under a new name, this sheet re-issued against
  the new sha. Gate-failure routing: c_e polygon rows →
  subdisk refinement → backup prime (new bridge cost) →
  Route B only on a logged Route-A failure (precision EXIT:4
  is not that failure; Route B unpriceable, no Magma). No
  silent cap extension on EXIT:4/124.

## Friction footer

- Trouble: steps 1–2 landing (audit PASS + exact-lift design)
  makes "promote t8" sound like wiring, but the remaining
  work is exactly where silent non-proofs live: vacuous log
  fill, length-7 truncation, kerDim-as-rank, a fused field
  asserting only the mod-3¹⁰ congruence, labels absorbed into
  "exact lift done". Rule applied: every such substitution is
  named forbidden at its decision point (§3.1, §3.3), the
  truncation failure is mutation 6 (binding, pre-registered),
  and labels are main-supplied text with OBLIGATIONS rows
  (§2), never swarm-filled. Expected effect: shape defect, if
  any, surfaces as a §5 logged defect in this slot instead of
  propagating as the template for C7/C13/C19.
- Trouble: three shadows {19980, 49707, 11880} all pass every
  valuation/gate check (basis factors are 3-adic units), so a
  future regeneration under a changed exporter convention
  would pass finite checks except the transcribed number
  itself. Rule applied: generator refuses weighted shadows
  (§3.2) and mutations 2–3 prove the raw-dot lemma binds
  against both rejected readings (§4.2); `basis_factor` is
  quoted as provenance-only in every header. Expected effect:
  convention regression becomes a refusal/mutation failure,
  not a silent rescaling of c.
- Trouble: inherited pins go stale silently (bridge header
  still says UNCHECKED at the checked sha; cond2 bridge sha
  moves as curves land). Rule applied: §1 pins are
  author-recomputed hashes with drift = STOP, stale-header
  discrepancy flagged in place, and check logs must echo the
  sha actually checked. Expected effect: quote strength
  follows artefacts + logs, not sheet recency.
- Guessed: file/generator names in §3 (main pins at staffing),
  option (b)/(a) shape decisions §3.1 (recommended in source,
  main confirms), log dates §4 (adjust to run date), B1/B2
  applicability §2 (main disposition owed). Nothing measured
  by author; all counts, caps, congruences, RESULT strings
  inherited from the four source sheets and pinned artefacts.
