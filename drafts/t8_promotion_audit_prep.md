# t8 promotion — audit prep: re-pin, basis-factor/pivot, P0 gate field (swarm70 5/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted. Light sha256 +
integer recomputation on landed artefacts only. This sheet
authorises no run: main owns sequencing, Lean checks main-only
serialized, one heavy CAS at a time (none queued).

Protocol of record remains `drafts/t8_promotion_exec.md`
(steps 3–5) as re-pinned by `drafts/t8_promotion_next_exec.md`.
This is the pre-staffing audit-prep delta: pins re-verified
today (§1), the basis-factor/pivot audit re-run as a checklist
with today's recomputed values (§2), and the P0 gate field
specified so it is not improvised at generation time (§3).
Steps 1–2 unchanged: basis audit PASS (raw dot, c ≡ 19980
mod 3¹⁰), exact lift designed (c := −L₀/L₁₃), not discharged.

**Counts unchanged: Coleman Stage-1 exports = 4 (C7, C13, C19,
t8); promotions / true-Ann assemblies = 0; curves closed by
Coleman = 0; H2 open. Ceiling unchanged: "both halves landed,
promotion owed"** (exec §0 long form). No promotion artefact
exists yet — author-checked today: no
`drafts/h2_coleman_t8_promotion*`, no `drafts/gen_t8*`, no
`drafts/check_*t8_promotion*` on disk. Steps 3–5 not started;
nothing below is a progress claim.

## 1. Re-pin (author-recomputed sha256, 2026-12-20)

**No drift vs `t8_promotion_next_exec.md` §1.** Every hash
below was recomputed today and matches that sheet, including
the adjudicated bridge fold. Drift from here = STOP before
transcription, re-issue against the new artefact; never edit
a pin to fit. Main re-pins every row in the step-4 generator
header and step-5 check-log headers.

| input | sha256 |
|---|---|
| `drafts/coleman_t8_p3_logD0_export_v2.json` | `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768` |
| `drafts/coleman_t8_export_fix.py` (producer, audited) | `340da9239418ea9017cb301328b0defe181bee9367c2b5d135563e9e8de669ad` |
| `drafts/coleman_t8_p3_validator.py` | `8fa0dc6a7baa02f1a1f3fd78e4c296637e42d29793c7b9534aef876fc24b7f63` |
| `drafts/t8_selmer_fast_v3.json` | `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781` |
| `drafts/stoll_q_t8_export.json` (cond2 prod) | `fca3a3c117652881d3ad82b1a43252afd7316bc7d0cc6b8786a7cc8635c57fb9` |
| `drafts/h2_stoll_cond2_bridge.lean` (68 thm, re-counted today) | `f9bfe6b579aec285e0e6c1b143c9b60a223f579767036ddfe158bcbb610c0d38` |
| `drafts/gen_cond2_bridge.py` | `19b01bad5cdf832ac5822064f9ad6b0e725fea2e62f0067bb00f6659086b2670` |
| `h2_coleman_branchA_p3_bridge.lean` (root) | `1cefcc076f4cf4f0f7b8dafac2af95bd166f6d05ac06a37527f618b796045f41` |
| `drafts/t8_promotion_queue_exact.md` | `1eec92b3dd867a404123e8eed0382d20d59b8dce3ff732b2f15bca89a1d10644` |
| `drafts/t8_exact_lift.md` | `c4478dd7b355e5ab5fa275f96c04a4fee0395bce4abfa919fa884a7ee2da5d84` |
| `drafts/t8_basis_code_audit.md` | `c54f7c01c92641711fce6dfb6e2b9b9198f5ef21862a658aa7a0826ea12679ee` |
| `drafts/t8_pivot_audit.md` | `fc7c68347414ead2b3423a04c812da7756c70bfa49ddb54fdef7f60a06c8849c` |
| `drafts/coleman_trueann_v2.md` | `fc7e11fe8be0650c668798241e1e1410b631211e8fd304308fdbe031e598296d` |
| `drafts/coleman_promotion_next.md` | `072eada21b221ba56dd803e0dd10a1e59a6ef9427dbb1b466b5eb5e84472d706` |
| `drafts/t8_promotion_exec.md` | `dd1896792723d8d8ae0bff3f36019c76aa3204706f2698ef9be7297d6abe9084` |
| `drafts/t8_promotion_next_exec.md` | `5e323514a010cb2b76b3371599a267cf3131f23e855ae6fbfb9d78f4a5d43c5e` |
| `drafts/theory_fields_b1_design.md` | `e66cfcb52e3af74622da4277a1a5df829f4f9ab9c3984c57ddc093297381ce48` |
| `drafts/coleman_promotion_template.md` (consumer) | `520f0cf7be410863561a203a7bde7ffdd15a85f3c640b68ebe4d203fd1ba0fd4` |

Superseded bridge shas `dd0514a3…` / `f2709ae3…` must not be
quoted in steps 3–5 artefacts (next_exec §1.1). Facts carried
with the pins are exec §1 verbatim; none re-derived beyond §2.

## 2. Basis-factor / pivot audit prep (recomputed today)

Purpose: the exact checklist the step-4 generator's
refuse-to-emit asserts and the step-5 finite lemmas must
encode, with today's values so a mismatch at staffing time is
visible immediately. All values below recomputed by author
from the pinned JSON (mod 3¹⁰ = 59049), integer arithmetic
only; exporter line pointers re-grepped today.

### 2.1 Basis factor — provenance, never re-apply

- [ ] `basis_factor` length 14, `[num,den]` pairs, each equal
  to `2·4^(i+1−8)` exactly (recomputed: all 14 match):
  `1/8192, 1/2048, 1/512, 1/128, 1/32, 1/8, 1/2, 2, 8, 32,
  128, 512, 2048, 8192`. Endpoints `[1,8192]` / `[8192,1]`.
- [ ] Every num/den a power of 2, hence 3-adic unit
  (recomputed: all `num%3≠0`, `den%3≠0`) — rescaling cannot
  create/destroy primitivity, so valuation checks cannot
  discriminate the three shadows; only the code trace can.
- [ ] Code trace (L2, audited — cite, do not re-derive):
  factor applied once, to the log row only, exporter
  `coleman_t8_export_fix.py` L311–313
  (`row[i] = omega_factor(T,i)·raw[i]/2`); kernel from
  `right_kernel` of that row (L322–328, grep-confirmed
  L324 today), no per-coordinate factor on kernel vectors;
  `alpha_full` exported unweighted (L223–225); orthogonality
  is the plain dot (L207–210). Validator enforces raw dot
  but skips the length-14 `[num,den]` shape — eyeball/generator
  pin above is load-bearing.
- [ ] Shadow discrimination (recomputed today):
  `40554 + c·44465 mod 59049` = **0 at c=19980** (raw dot,
  holds), 58239 at c=49707 (factor re-applied, rejected),
  32400 at c=11880 (factor inverted, rejected), 44465 at
  c=19981 (mutation 1 control). Generator must refuse last
  entry 49707/11880 outright (convention regression), not
  merely fail the dot.
- [ ] Residual pin carried, labelled: Sage basis
  `X^i dX/(2V)` is a repo pin; a common factor-2 error
  cancels in c, only a per-index discrepancy could move the
  shadow, none indicated. Travels in the fused field's doc
  comment; not discharged by this prep.

### 2.2 Pivot — column 13, unit, unique lift coordinate

- [ ] `D0_log_row_mod` length 14, all entries in `[0,59049)`
  (recomputed), = `[40554, 34263, 33471, 34884, 1944, 19251,
  12744, 15300, 429, 25767, 23790, 36143, 26870, 44465]`;
  scaling exponent 1, min valuation −1 (common scalar,
  kernel/c unaffected; geometric reading belongs to L1).
- [ ] Pivot `D0[13] = 44465 ≡ 2 (mod 3)`, `gcd(44465,59049)=1`
  (recomputed) — unit pivot, so with α₀=1 fixed the shadow
  c ≡ 19980 is the *only* lift coordinate; no second free
  parameter absorbs a shape error.
- [ ] Kernel RREF (recomputed): 13 rows, columns 0..12 the
  identity, column 13 free; every row plain-dots to 0 mod
  59049; every free entry equals `−D0[r]·D0[13]⁻¹ mod 59049`
  exactly — full kernel of the exported row, not a sub-basis.
  `kernel_dim=13=2g−1` (D0-log) ≠ Selmer `kerDim=3`;
  conflating them voids the sheet.
- [ ] Named row = kernel row 0 verbatim:
  `alpha_full = [1,0,…,0,19980]`, `alpha_hol = [1,0,0,0,0,0,0]`
  (length-7 prefix), prec 10 / guard 15, stable/ortho true.
  `v₃(40554)=3`, `19980=3³·740`, `¬3∣740` (recomputed) —
  c is neither a unit nor 0; never write "α = ω₀+19980·ω₁₃"
  without "mod 3¹⁰ shadow".
- [ ] Truncation control (recomputed): length-7 hol dot
  = 40554 ≢ 0 mod 59049 — full length-14 row is load-bearing
  (exec §3.1 option (b); mutation 6). Forbidden: length-7
  truncation into `ColemanLogCertA3.logs`, `genCount=0`
  vacuous fill, kerDim=3 as rank bound, second kernel row
  without its own C1.

Audit-prep exit: every box above either re-verified at
staffing time against §1 pins or the slot STOPs. A fourth
shadow residue, a factor found in an unlisted exporter
location, or a non-RREF kernel means re-design, never fit.

## 3. P0 gate field — specification for step 4

The P0 gate is the α₀-unit / c_e Newton-polygon gate; a j0
criterion alone is insufficient and must not be recorded as
the gate. At t8 the gate is discharged on the **α₀-unit
disjunct**; the field must say exactly that, so no later
reader mistakes which disjunct fired or imports a polygon
computation that was never run.

Field (main pins exact name/statement at staffing; suggested
`p0_gate_t8`, carried in the fused certificate alongside
`annihilator_vanishes_of_stoll_t8`, cited in its doc comment,
with its own OBLIGATIONS row if it asserts anything beyond
the finite layer):

- **Finite content (generator-transcribed, `decide +kernel`):**
  `alpha0_unit : ¬3∣1` with α₀ read from the pinned export,
  not hard-coded from this sheet: `alpha_full[0]=1`,
  `alpha_hol[0]=1`, `alpha0_hol_mod3_per_basis_row =
  [1,0,…,0]`, `alpha0_hol_pass_rows=1` (unique gate row, no
  combo-search ambiguity), `gate_status = PASS_ALPHA0_UNIT`,
  prec10/guard15 stable. Mutation 5 (α₀ 1→3) must bind
  against this field's lemma.
- **Gate disks:** `gate_disks = [known_y0_W1, known_y0_W-1]`,
  reason pinned verbatim from export: slice y≡0 mod 12 lands
  only in y≡0 mod 3 disks; y=1 pair and y=2 ramified disk
  slice-disjoint. One row gates both disks. Per-disk lead
  coeffs [0,1] / [0,−1] (`lead_zeroZero`/`lead_zeroNegOne`),
  sign c₁=±1 asserted per centre in the header (finite check
  is sign-insensitive; the pin is theory), c₀=0 exactly at
  both centres. `membership` still reads Stage-1 in the
  export — correct until exec §5 pass; the P0 field does not
  upgrade it.
- **Disjunct record (doc comment, verbatim intent):** "P0
  gate discharged via α₀-unit (alpha0_hol_mod3=1, unique pass
  row); c_e Newton polygon not computed and not needed on
  this disjunct; j0 criterion not used and insufficient
  alone." If main instead requires the polygon at t8, that
  is a new CAS slot with its own cap — not silently absorbed
  into this field, and this sheet must be re-issued.
- **Forbidden shapes:** a P0 field asserting only
  `alpha0_hol_mod3=1` as a bare congruence with no disk/sign
  pins; a field claiming the c_e polygon or a j0 pass; a
  vacuous `Prop`; sorry/axiom; a second normalisation
  (one a₀=1 shared by shape, vanishes, and P0 — any rescale
  of α is a new sheet). The gate is necessary-not-sufficient
  (export's own wording): P0 pass alone is not promotion,
  not true-Ann, not "t8 closed".

## 4. Hand-off

Next step is exec §2 / next_exec §2: main-supplied label text
(L1, L3, S1a, S1b, S1c, shape pins; L2 cited from audit) +
B1/B2 disposition, then step-4 generation under §2–§3 above.
No swarm agent fills a label value or picks the B1 option.
Failure routing exec §6 verbatim. Nothing committed/pushed/
submitted without Jason approval.

## Friction footer

- Trouble: re-pin sheets decay into copy-forward ritual —
  hashes transcribed from the previous sheet prove nothing.
  Rule applied: every §1 hash recomputed today and diffed
  against next_exec §1 (result: no drift, stated as a
  measured outcome, bridge theorem count re-counted);
  §2 values recomputed from the pinned JSON, not quoted.
  Expected effect: staffing-time mismatch is a real signal,
  not sheet-vs-sheet drift.
- Trouble: "P0 gate" is exactly the kind of shorthand that
  gets filled by whichever criterion is nearest to hand
  (j0) at generation time. Rule applied: §3 names the
  discharging disjunct (α₀-unit), explicitly records the
  c_e polygon as not computed/not needed and j0 as not
  used/insufficient, and makes the alternative a re-issued
  sheet + own CAS slot. Expected effect: gate provenance
  survives into the fused cert instead of being reconstructed
  from a PASS string.
- Trouble: basis-factor/pivot audits already exist twice
  (pivot audit, basis code audit); a third restatement risks
  a third wording home. Rule applied: §2 is a checklist of
  generator asserts/finite lemmas with today's values,
  pointing at the audits for derivation; it adds no new
  claim. Expected effect: prep is consumed by the generator
  header, then this sheet is dead weight by design.
- Guessed: field name `p0_gate_t8` (main pins), that the
  α₀-unit disjunct suffices at t8 without the c_e polygon
  (main confirms — §3 records the alternative). Measured by
  author: §1 hashes, theorem count, absence of promotion
  artefacts, §2 arithmetic. Everything else inherited from
  exec/next_exec sheets and goes stale on the next landing.
