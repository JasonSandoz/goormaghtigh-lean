# t8 promotion steps 3–5 — next exec, re-pinned (swarm57 10/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. This sheet authorises
no run: main owns sequencing, Lean checks main-only serialized
(one at a time, swarm quiesced), one heavy CAS at a time (none
queued — landed row needs no re-export).

Relation to prior sheet: `drafts/t8_promotion_exec.md`
(sha256 `dd1896792723d8d8ae0bff3f36019c76aa3204706f2698ef9be7297d6abe9084`)
remains the protocol of record for steps 3–5. This sheet is the
delta since it was written: re-pinned inputs (§1, one drift
found and adjudicated), the exact label blockers still owed
(§2), and the cert/mutation shape restated as the executable
checklist (§3–§4). Where this sheet and the exec sheet differ
on a pin, this sheet wins; everywhere else the exec sheet's
wording stands. Steps 1–2 (basis audit PASS raw-dot
c ≡ 19980 mod 3¹⁰; exact lift designed c := −L₀/L₁₃) are
unchanged and not re-opened here.

**Counts unchanged: Coleman Stage-1 exports = 4 (C7, C13, C19,
t8); promotions / true-Ann assemblies = 0; curves closed by
Coleman = 0; H2 open. Ceiling unchanged, quotable whole:
"both halves landed, promotion owed"** (exec sheet §0 long form
stands verbatim). No promotion artefact exists yet: no
`drafts/h2_coleman_t8_promotion.lean`, no `drafts/gen_t8*.py`,
no `drafts/check_20261220_t8_promotion*.log` on disk at writing
(author-checked). Steps 3–5 have not started; nothing below is
a progress claim.

## 1. Re-pinned inputs (author-recomputed sha256, 2026-12-20)

Drift = STOP before transcription, except the one adjudicated
drift in §1.1. Main re-pins every row in the step-4 generator
header and step-5 check-log headers; never edit a pin to fit.

| input | sha256 | vs exec §1 |
|---|---|---|
| `drafts/coleman_t8_p3_logD0_export_v2.json` | `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768` | same |
| `drafts/coleman_t8_export_fix.py` | `340da9239418ea9017cb301328b0defe181bee9367c2b5d135563e9e8de669ad` | same |
| `drafts/coleman_t8_p3_validator.py` | `8fa0dc6a7baa02f1a1f3fd78e4c296637e42d29793c7b9534aef876fc24b7f63` | same |
| `drafts/t8_selmer_fast_v3.json` | `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781` | same |
| `drafts/stoll_q_t8_export.json` (cond2 prod) | `fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9` | same |
| `drafts/h2_stoll_cond2_bridge.lean` (68 thm) | `f9bfe6b579aec285e0e6c1b143c9b60a223f579767036ddfe158bcbb610c0d38` | **DRIFT, §1.1** |
| `drafts/gen_cond2_bridge.py` | `19b01bad5cdf832ac5822064f9ad6b0e725fea2e62f0067bb00f6659086b2670` | **DRIFT, §1.1** |
| `h2_coleman_branchA_p3_bridge.lean` (root) | `1cefcc076f4cf4f0f7b8dafac2af95bd166f6d05ac06a37527f618b796045f41` | same |
| `drafts/t8_promotion_queue_exact.md` | `1eec92b3dd867a404123e8eed0382d20d59b8dce3ff732b2f15bca89a1d10644` | same |
| `drafts/t8_exact_lift.md` | `c4478dd7b355e5ab5fa275f96c04a4fee0395bce4abfa919fa884a7ee2da5d84` | same |
| `drafts/t8_basis_code_audit.md` | `c54f7c01c92641711fce6dfb6e2b9b9198f5ef21862a658aa7a0826ea12679ee` | same |
| `drafts/coleman_trueann_v2.md` | `fc7e11fe8be0650c668798241e1e1410b631211e8fd304308fdbe031e598296d` | same |
| `drafts/coleman_promotion_next.md` | `072eada21b221ba56dd803e0dd10a1e59a6ef9427dbb1b466b5eb5e84472d706` | same |
| `drafts/theory_fields_b1_design.md` (new, §2) | `e66cfcb52e3af74622da4277a1a5df829f4f9ab9c3984c57ddc093297381ce48` | new |
| `drafts/coleman_promotion_template.md` (consumer, not input) | `520f0cf7be410863561a203a7bde7ffdd15a85f3c640b68ebe4d203fd1ba0fd4` | new |

Facts carried with the pins are exec §1 verbatim (row
`alpha_full = [1,0,…,0,19980]`, `D0_log_row_mod` length-14,
prec10/guard15 stable, `kernel_dim=13` ≠ Selmer `kerDim=3`,
unconditional certifyMode=2/certifyResult=1, cond2 prod
N=1280/1290 verifier ok=1, Branch A p3 bridge EXIT:0 with stale
"DRAFT, UNCHECKED" header at the checked sha). None re-derived
here; all still pinned by the unchanged hashes above.

### 1.1 Bridge sha drift — adjudicated, re-pin and proceed

Exec §1 pinned bridge `dd0514a3…` / generator `49026830…`.
Current bytes are bridge `f9bfe6b5…0d38` / generator
`19b01bad…`, still 68 theorems (`grep -c '^theorem'` = 68,
author-checked). Cause on record: C7 gate-1 header-only fold
(`drafts/status_2217.md`: "header-only diff, theorem bodies
unchanged, mutations not re-owed"; "Quote the bridge only as
f9bfe6b5… (f2709ae3… and dd0514a3… are superseded shas)").
Re-checked at the new sha: `drafts/check_20261220_cond2_bridge_c7gate.log`
(sha256 `1c0edcd9a2c21ccffcac7b119a6f20856c84d2b3c80b2e5fbd202eed973e3340`)
records the `f9bfe6b5…` bytes, `lean_path=/home/hatch/.elan/bin/lean`,
EXIT:0; axioms log `drafts/check_20261220_cond2_c7gate_axioms.log`
(sha256 `0c29583165f924d6656e4d04a01eb42f2521152b343a20bd7c6b568635636534`)
EXIT:0, 50 none / 18 propext / 0 other per status sheet, with
`cond2_t8`/`cond2_t8_excluded` propext-only in the log itself.
Bridge header's frozen t8 inputs still read export
`fca3a3c1…` / selmer `24c65626…`, N_pair [1280,1290],
d0Coords [1,0,1], depUsed=0, isoUsed=0, certify 2/1 — the t8
finite layer (`cond1_t8`, `sigmaD0_t8_eq`, `cond2_t8`,
`cond2_t8_excluded`) is untouched by the drift.

Disposition: this is the exec sheet's own anticipated case
("cond2 bridge sha moves as curves land"), not a STOP. The
step-4 header pins `f9bfe6b5…`/`19b01bad…`; quoting
`dd0514a3…` anywhere in steps 3–5 artefacts is a defect.
Any *further* bridge/generator drift after this sheet is
STOP-and-repin again — the adjudication covers exactly this
one header-only fold, evidenced above, nothing future.

Preflight before step 3 (main, light, unchanged from exec §1):
all §1 sha256 match; RESULT/EXIT lines present in their logs;
no Lean/CAS job running; MemAvailable ≥ 300Mi gate computed
and logged before any Lean slot; `lean` by exact path
`~/.elan/bin/lean`, echoed in every check-log header.

## 2. Step 3 — exact label blockers owed (main-supplied text)

No label text has been supplied since the exec sheet; no
OBLIGATIONS row for the fused field exists yet (author grep:
`annihilator_vanishes_of_stoll_t8` appears only in
`coleman_promotion_next.md` and the exec sheet, in no `.lean`
file and not in OBLIGATIONS.md). **Invent no labels**: main
writes the text; this sheet fixes only the owed set. Each
label gets an OBLIGATIONS row at structure creation and is
cited by name in the fused field's doc comment; labels travel
in the same sentence as any claim they support; none is
discharged by a finite check, verifier ok=1, or a neighbour.

Owed, in dependency order (content spec: exec §2 verbatim —
not restated, to keep one wording home):

1. **L1** (row = scaled log D0, Coleman D0 = Stoll Γ generator)
   — most consequential; unit-multiple mismatch kills the
   wrong class.
2. **L3** (pairing = plain dot in ω-coordinates).
   **L2 is not owed as text**: audited code fact, cite
   `t8_basis_code_audit.md` + exporter pointers L311–313 /
   L322–328 / L207–210 + residual Sage-basis pin.
3. **S1a** (σ identification, ambient exhaustive; unconditional
   at t8, isoUsed=0 — no ISO-ROW-OPEN, no imported GRH label).
4. **S1b** (halving completeness; state Q-verifier does not
   check constancy/residuals, `cond2_t8` is finite check only).
5. **S1c** (Stoll Thm 2.1 exact form + saturation ⇒ F_α(P)=0;
   no Route B staffed).
6. **Shape pins (C2/C3 side)**: Stoll disk y≡0 mod 4 ⊇ slice;
   two Coleman disks; per-disk sign c₁=±1 asserted per centre;
   c₀=0 exactly; C2 tail=(y·3)·K + series identification as
   labelled theory; C3 shrunk to proved lemma if possible,
   else labelled field — either way an OBLIGATIONS row; one
   normalisation a₀=1, any rescale is a new sheet.
7. **B1/B2/C1/C2 disposition** — partially moved, still
   main-owned. C1 = fused field §3.2, C2 = `series_tail_bounds`
   shape (item 6). **B1**: `theory_fields_b1_design.md` §3.1/§5
   (swarm56, design sheet — "authorises … no label change")
   records B1-strong discharged unconditional at t8 via full
   bnfcertify=1, σ consumers owing S1a/S1b/S1c + Coleman, not
   B1. That is a design-sheet record, not a disposition: main
   must still record in the step-4 header either (a) B1
   not-owed at t8 citing that sheet + certify pin, or (b) a
   B1 field with OBLIGATIONS row — silence is not a
   disposition, and no swarm agent picks (a)/(b). **B2**: no
   t8-specific value in any source read; main names it with an
   OBLIGATIONS row or records not-applicable with reason.

Step-3 exit: label text for items 1,3,4,5,6 + B1/B2
disposition (item 7) drafted, OBLIGATIONS rows drafted, all
pinned verbatim in the step-4 file header. A label that cannot
be stated exactly pauses promotion at that gate; finite layers
remain valid as finite data (exec §6 routing).

## 3. Step 4 — cert shape (executable checklist)

Shape decisions (exec §3.1, main confirms or overrides
explicitly, never by drift): **(i) log-cert truncation option
(b)** — bridge untouched, length-14 orthogonality shadow as
standalone theorems in the t8 file; forbidden: length-7
truncation into `ColemanLogCertA3.logs` (dot 40554 ≢ 0
mod 3¹⁰) and `genCount=0`/empty vacuous fill. **(ii) single-row
fused cert option (a)** — rank dropped, one α₀-unit row +
vanishes + shape, reuse `series_ne_zero_known3`; forbidden:
vacuous log fill, two-row rank substitution, kerDim=3 as rank
bound, second kernel row without its own C1. File
`drafts/h2_coleman_t8_promotion.lean` (main pins final
name/path; `.lean.txt` staging acceptable if recorded),
minimal imports only, never wholesale Mathlib. Main confirms
before generation whether root bridge / cond2 bridge are
importable or standalone (cond2 bridge Prelude-only, namespace
`GoormaghtighH2StollCond2`, at re-pinned sha §1.1) and records
the mechanism in the header; if standalone, copy bodies, do
not import, say so.

### 3.1 Generator-transcribed finite layer

Generator (main pins name, e.g. `drafts/gen_t8_promotion.py`),
cond2-bridge style: refuse-to-emit asserts + `--check`
byte-identical regeneration. No hand-edited JSON, no
hand-copied row tables. Refuse-to-emit (exit 1, output
untouched on any failure), all before emission:

- sha256 of export/Selmer-v3/q-export = §1 pins; schema/t/p/g/
  prec/guard = `coleman_d0/v2`/8/3/7/10/15; `kernel_dim=13`,
  `alpha0_hol_mod3=1`, `alpha0_pass_rows=1`, stable/ortho=1.
- `alpha_full` length 14 = `[1,0,…,0,19980]`; `alpha_hol`
  length 7 = `[1,0,0,0,0,0,0]`, prefix of `alpha_full`;
  `D0_log_row_mod` length 14 = exec §1 row; scaling exp 1,
  min valuation −1.
- Raw dot Σ alpha_full[j]·D0_log_row_mod[j] ≡ 0 (mod 59049)
  recomputed in-generator; weighted shadows refused: last
  entry 49707 or 11880 ⇒ refuse (convention regression).
- Pivot ¬3∣44465, gcd(44465,59049)=1; v₃(40554)=3;
  19980=3³·740, ¬3∣740; α₀=1.
- Selmer: kerDim=3, thr=5, kerDimUpper=3, isoUsed=0,
  depUsed=0, d0Coords `[1,0,1]`, certifyMode=2/result=1;
  q-export `selmer_json_sha256` = v3 pin (Gate T hash chain).

Emitted: `alphaFull8`, `alphaHol8`, `d0LogRow8`, pivot 13,
prec 10 (names per `t8_exact_lift.md` §6). Kernel basis
13×14 only if an ortho-of-basis claim is made — default not
transcribed, not claimed. Finite lemmas `decide +kernel`, no
`native_decide`, no sorry/admit/axiom/macro/syntax/elab/
attribute/#-commands in the emitted file (`#print axioms`
only in §4 scratch): length/prefix pins; `ortho_mod_3pow10`
(full length-14 dot ≡ 0 mod 59049, one stated form quoted
everywhere); `pivot_unit` ¬3∣44465; `alpha0_unit` ¬3∣1;
`lead_zeroZero`/`lead_zeroNegOne` coeffs [0,1]/[0,−1] with
§2 signs.

### 3.2 Fused labelled field + assembly corollary

One field `annihilator_vanishes_of_stoll_t8` (main pins exact
name/statement): ∃ exact α ∈ H¹_dR(C₈)⊗ℚ₃, α_hol = e₀
exactly, ⟨α, log D0⟩ = 0 exactly, F_α(P) = 0 on y≡0 mod 12
slice, via c := −L₀/L₁₃ + S1a/S1b/S1c + Γ=⟨D0⟩ +
saturation⇒vanishing. Doc comment cites in order:
`t8_exact_lift.md` §2/§3/§4 (L1–L3, L2 audit pointers), §2
labels S1a/S1b/S1c, cond2 q_computed prod N=1280/1290 ok=1,
unconditional-via-certify, isoUsed=0/depUsed=0, shape pins,
B1/B2 disposition, and the §1.1 re-pinned bridge sha. Labelled
hypothesis/structure field — never vacuous Prop, never
sorry/axiom, never asserting only the mod-3¹⁰ congruence
(known failure mode). c ∈ ℚ₃ asserted, not constructed
in-Lean from the shadow; doc comment says so. Assembly
corollary `CurveSolA3 8 → False` modulo labelled fields via
`series_ne_zero_known3`; `curve_A` wiring is a separate last
gate, not this file/slot. Per-field OBLIGATIONS rows at
structure creation.

## 4. Step 5 — serialized Lean checks, axioms, mutations

Two serialized checks, swarm quiesced, memory gate §1 before
each, log names pre-registered (main adjusts date only if run
date differs, recorded in header): **Check A** finite layer
only, `drafts/check_20261220_t8_promotion_finite.log`;
**Check B** full file, `drafts/check_20261220_t8_promotion_fused.log`,
only after Check A EXIT:0 at identical finite-layer bytes
(any byte change re-owes Check A). Header echoes file, exact
lean path, pre-registered mutations, UTC timestamp, sha256 of
file checked, Lean 4.34.1, `free -h`; EXIT:0 line mandatory —
missing EXIT/RESULT line is failure even on process exit 0.
Import-free: `PATH=$HOME/.elan/bin:$PATH lean <file>`; if §3
mechanism imports modules, main pins exact `LEAN_PATH` in
header before the run, minimal imports only.

**Axiom gate**: scratch file `#print axioms` for every emitted
theorem, same serialized discipline,
`drafts/check_20261220_t8_promotion_axioms.log`, EXIT:0.
Expected finite lemmas axiom-free or propext-only per theorem;
assembly axioms exactly as pre-stated (propext inherited if
`cond2_t8` consumed — state it; at re-pinned bridge sha that
is propext-only per §1.1). STOP red flags: `sorryAx`,
`ofReduceBool`, unexpected `Classical.choice`/`Quot.sound`,
any axiom beyond the pre-stated set; fused field appearing in
an axiom list = wrong shape (it is a hypothesis).

**Mutations** (pre-registered, binding labels mandatory;
scratch copies, original sha unchanged after; per-mutation
results quoted, never bare "mutations EXIT:1";
`drafts/check_20261220_t8_promotion_mutations.log`).
Author re-verified the arithmetic read-only 2026-12-20:
raw dot mod 59049 = 0 at 19980, 44465 at 19981, 58239 at
49707, 32400 at 11880, 19980 at pivot 44466, truncation dot
40554; gcd(44465,59049)=1.

1. `alphaFull8` last 19980→19981: `ortho_mod_3pow10` fails,
   MUT_EXIT:1 (binding; dot shifts by pivot 44465).
2. Last 19980→49707: MUT_EXIT:1 (binding; weighted-shadow
   regression).
3. Last 19980→11880: MUT_EXIT:1 (binding; inverse-weighted).
4. `d0LogRow8[13]` 44465→44466: MUT_EXIT:1 (binding;
   ¬3∣44466 false — 3∣44466 — pivot-unit fails; dot shifts).
5. `alphaHol8[0]`/`alphaFull8[0]` 1→3: MUT_EXIT:1 (binding;
   `alpha0_unit` ¬3∣3 false).
6. Truncation control, length-7 hol dot ≡ 0 mod 59049:
   MUT_EXIT:1 (binding; dot=40554 — full row load-bearing).

A passing mutation (MUT_EXIT:0) is a logged shape defect:
lemma non-binding as stated, reprice before quoting, never
silently drop the mutation.

## 5. Exit criterion (exactly one of)

- **Pass:** Checks A+B EXIT:0 at §1 pinned shas (bridge
  `f9bfe6b5…`), axiom gate clean as pre-stated, mutations
  1–6 binding, generator `--check` byte-identical, §2 labels
  + OBLIGATIONS rows in place, docs updated same turn
  (STATUS/plan/README/OBLIGATIONS/agents.md + cond2/true-Ann
  sheets' t8 row; supersede in place). Quotable whole: exec
  §5 pass sentence verbatim, with bridge sha updated to
  `f9bfe6b5…` if quoted. Becomes template shape
  (`coleman_promotion_template.md` consumers wait on this);
  no second promotion shape before it lands; % rejudge is a
  separate sheet.
- **Logged shape defect** repricing later promotions before
  any start (mutation non-binding, label unstatable,
  build-mechanism block, axiom red flag).

Anything short leaves §0 ceiling/counts unchanged: no
unqualified "true-Ann", no "t8 closed", no "α constructed in
Lean", no % bump. Failure routing exec §6 verbatim (pin drift
STOP except §1.1's adjudicated fold; label unstatable pauses
at gate; generator refusal = transcription/convention bug,
never weaken assert; finite-layer `decide +kernel` failure =
regenerate, never hand-merge; no re-export queued, conditional
900s cap + validator `--strict` + sha256 discipline if main
re-runs one; Route B only on logged Route-A failure).
Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: exec §1 bridge pin went stale within hours
  (C7 header-only fold), and its own drift=STOP rule, applied
  blindly, would stall the slot on a change that provably
  does not touch t8 — while ignoring drift generally is how
  stale shas get quoted as current. Rule applied: drift is
  adjudicated only with evidence in-sheet (new sha recomputed,
  theorem count, EXIT:0 check+axioms logs at the new bytes,
  header frozen t8 inputs unchanged, superseded shas named),
  and the adjudication is scoped to exactly that fold; any
  further drift re-triggers STOP. Expected effect: slot
  proceeds on verified bytes without weakening the pin rule
  for the next fold.
- Trouble: B1 design sheet landing ("B1-strong discharged at
  t8") tempts treating B1/B2 disposition as closed by
  citation, but that sheet explicitly authorises no label
  change and says nothing about B2. Rule applied: §2 item 7
  keeps disposition main-owned with two named options for B1
  and B2 still fully owed; design record quoted as record,
  not disposition. Expected effect: no label silently dropped
  between sheets.
- Trouble: re-issuing steps 3–5 tempts restating label
  contents, creating a second wording home that drifts from
  exec §2. Rule applied: this sheet lists the owed set and
  points at exec §2 for content; only pins, blockers, and
  checklist shape are restated. Expected effect: main writes
  label text against one spec.
- Guessed: file/generator/log names (main pins at staffing),
  §3 shape options (recommended in source, main confirms),
  B1 option (a)/(b) (main decides). Measured by author:
  sha256 table, theorem count, absence of promotion
  artefacts, mutation arithmetic. Everything else inherited
  from exec sheet + cited artefacts and goes stale on the
  next landing.
