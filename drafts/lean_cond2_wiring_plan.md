# Lean cond2 wiring plan — C7/C13 q rows → bridge `curve_B`

Date: 2026-12-19. H2 swarm6 10/10, disjoint scope: this file only.
No Lean run, no git, no heavy CAS by author; nothing committed.
Main agent serializes every Lean check below, one at a time.

## 0. Headline: cond2 data landed; it does not by itself discharge `curve_B`

Both halving exports now exist and pass their internal acceptance:

- C7: `drafts/stoll_q_c7_export.json`, log
  `drafts/stoll_q_c7_validation_20261219.log`:
  `RESULT stoll_q t=7 s=1 cond2=1 tag=q_computed_validation
  depth=1 |Y|=4 N=90/100 stable=1 constancy=mod8 calib=1 GRH=0`,
  EXIT:0. Proof-side tag remains `im_eq_pi2Gamma` (§2): the computed
  Y is validation, and using it as the C7 proof would import the
  S1b obligation (`qSet ⊇ q(i(X)+Γ)`) that vacuity avoids.
- C13: `drafts/stoll_q_c13_export.json`, log
  `drafts/stoll_q_c13_20261219_n170.log`:
  `RESULT stoll_q t=13 s=2 cond2=1 tag=q_computed depth=1 |Y|=4
  N=170/180 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=0`,
  EXIT:0 (the N=130 run, `stoll_q_c13_20261219.log`, correctly
  refused on the trust floor, EXIT:4 — cite the N=170 run only).

`curve_B` is one field covering t ∈ {7,13,19}; cond2 is one of
three inputs per curve (finite cond1+cond2 checks; labelled
S1a/S1b/S1c Stoll identification; Coleman `shape`/`vanishes`).
Wiring therefore happens in a new standalone cert file first, and
the bridge field shrinks per curve only when that curve's labelled
fields are explicitly re-homed — never silently "closed".
C13 additionally carries GRH and an unresolved Selmer-verifier
FAIL (§1 gates), so C13 must not shrink `curve_B` unconditionally.

## 1. Gates before any Lean transcription (light, main-agent queue)

1. Run `drafts/stoll_q_verifier.py` on both q exports; require
   PASS + mutation tests. No verifier PASS on the landed exports
   is on record yet — internal `acceptance.overall=true` in the
   JSON is exporter-asserted, not independent.
2. C13 Selmer verifier FAIL (`drafts/c13_verify_report.md`: 6
   errors, three v=3 divpoly witnesses; `omittedModelBadPrimes
   [269]` audit open) must be adjudicated (exporter vs verifier
   convention) before C13 rows are transcribed as certificate
   data. Transcribing first would freeze disputed coordinates.
3. Freeze inputs by hash in the generated file header:
   C7 `selmer_json_sha256=8f82d438…0303e`, C13
   `b7140d91…5967e`, both `code_hash=a88af702…67fd`
   (`stoll_halving.py v4`), N pairs 90/100 and 170/180, tags
   above. Regeneration from the same JSON must be byte-identical
   (diff check), per the generated-file rule.

## 2. Exact finite data to transcribe (generator only, never hand-copy)

Generator reads `drafts/stoll_q_c{7,13}_export.json` (`sigma`,
`Y`) and emits Bool lists. Columns, not rows: `sigmaMatrix` in
JSON is row-major (15×1 / 27×2); Lean stores `sigmaCols` so
colspace enumeration is a fold. Values below are for review
cross-check against generator output, not a transcription source.

C7 (localDim 15, s=1, kerSigmaDim=0, d0Coords=[1]):

- `sigmaCols7 = [[0,0,0,0,0,0,0,0,0,0,0,1,0,0,0]]` (= e₁₁)
- `sigmaD0_7 = e₁₁`; `pi2Gamma7 = {0, e₁₁}`; `imSigma7 = {0, e₁₁}`
- `qSet7` (validation only, do not wire as proof):
  `0`, `e₁₁`,
  `[0,1,0,0,0,1,0,0,0,1,1,0,0,0,0]`,
  `[0,1,0,0,0,1,0,0,0,1,1,1,0,0,0]`

C13 (localDim 27, s=2, kerSigmaDim=0, d0Coords=[1,1]):

- `sigmaCols13 =`
  `[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,0,1,1,1]`,
  `[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,0,0,1,1,1,1,1,0,0,1]`
- `sigmaD0_13 = xor of the two cols`
  `= [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,1,1,1,0]`
  (consistent with d0Coords=[1,1] — generator asserts this)
- `qSet13 = Y =` `0`, `sigmaD0_13`,
  `[0,0,0,0,1,0,1,1,1,1,0,1,1,0,0,0,0,1,0,1,1,1,0,0,1,0,1]`,
  `[0,0,0,0,1,0,1,1,1,1,0,1,1,0,0,1,1,0,1,1,1,1,0,1,0,1,1]`
- Excluded im-σ elements (the two non-π₂(Γ) colspace members,
  absent from Y — this absence *is* cond2 at C13): the two
  columns themselves. `cond2_excluded_in_Y = []` in export.

Also emit `testLabels7/13` as `List String` (15/27 labels) with a
length check: this pins the pairing coordinates the Y vectors
live in; without it a future re-export with permuted test
elements would still typecheck against stale Y. Tree nodes /
Mumford coefficients are NOT transcribed: halving arithmetic and
tree completeness stay labelled S1b (verifier-checked externally);
in-Lean tree checking buys nothing while constancy is labelled.

## 3. New file: `h2_stoll_cond2_bridge.lean` (root, standalone first)

Minimal imports: finite layer needs none beyond Init (`List Bool`,
`decide`); fused layer imports only the promoted GateCert3 file
(§4 step 2). Never `import Mathlib` wholesale. Namespace
`GoormaghtighH2StollCond2`. Contents, in order:

```lean
def xorVec : List Bool → List Bool → List Bool  -- zipWith xor
def combo (cols : List (List Bool)) (coeffs : List Bool) : List Bool
  -- fold xor over selected cols, zero vector of localDim
def allCoeffs : ℕ → List (List Bool)  -- 2^s enumerations, s ≤ 2 here

-- generated data (§2) + header hashes
def sigmaCols7 …  def sigmaD0_7 …  def qSet13 …  -- etc.

theorem cond1_c7 : ∀ c ∈ allCoeffs 1, combo sigmaCols7 c = zero15 →
    c = [false] ∨ c = [true] := by decide
theorem cond2_c7_im_eq_pi2Gamma :
    (allCoeffs 1).map (combo sigmaCols7) = [zero15, sigmaD0_7] ∧
    sigmaD0_7 ≠ zero15 := by decide
theorem cond1_c13 : ∀ c ∈ allCoeffs 2, combo sigmaCols13 c = zero27 →
    c = [false, false] ∨ c = [true, true] := by decide
theorem cond2_c13 : ∀ y ∈ qSet13,
    y ∈ (allCoeffs 2).map (combo sigmaCols13) →
    y = zero27 ∨ y = sigmaD0_13 := by decide
theorem sigmaD0_c13_eq : combo sigmaCols13 [true, true] = sigmaD0_13
  := by decide
-- length/shape guards, all decide: every col/Y/label list length
```

Design points, each load-bearing:

- **No generic `StollCert` with a mandatory `qSet` field**
  (`stoll_cond2_c7_design.md` §5): C7 evidence is
  `cond2_c7_im_eq_pi2Gamma`, C13 evidence is `cond2_c13`. If a
  generic structure is wanted later (C19/Branch A reuse), it gets
  a sum-type `Cond2Evidence` with those two constructors; C7 is
  never instantiated with `qSet := []` or `qSet := pi2Gamma7`.
- `decide` at these sizes (≤27-bit vectors, ≤4 combos, |Y|=4) is
  trivial; `F2KernelCert` (`h2_selmer_kernel_cert.lean:37`,
  checked EXIT:0) is not needed here — reserve it for cond1 at
  larger s. If `decide` surprises, fallback is `decide +kernel`
  (GateCert3 precedent), one variable at a time.
- Labelled layer (fused, option A of `stoll_bypass_design.md`
  §5): per curve, a def taking `shape`/`vanishes` exactly as
  `gateCert7`/`gateCert13` do
  (`drafts/h2_coleman_gate_bridge.lean:106` / `:119`), where the
  `vanishes` argument's doc comment — not its type — carries the
  justification: finite `cond1_*`/`cond2_*` theorems above +
  S1a (σ identification B2a) + S1c (Stoll Thm 2.1, Γ=⟨D0⟩,
  saturation) + Sage D0-log orthogonality; C13 adds S1b
  (qSet ⊇ q(i(X)+Γ), Cor 3.2 constancy at mod 8, N=170/180) and
  GRH-AMBIENT. C7 explicitly: S1b not applicable, GRH none.
  Name C13's def `…_grh` so no consumer can drop the label by
  omission. Obligation rows S1a/S1b/S1c per curve at creation.

## 4. Bridge anchors and the `curve_B` edit (last, staged)

Current `h2_spectral_bridge_full.lean` (3379 lines; re-grep every
anchor before applying — line numbers drift each landing):

- Imports end `:12-13`: `import h2_t20_t21_finite` /
  `import h2_t22_y4096_ext` — new import goes after `:13`.
- `structure RawSol` `:3012`, fields end `:3020`
  `heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1`.
- `structure BridgeInputs` `:3037`; `curve_B` doc `:3086-3087`
  (`/-- Branch B finite curves, large y: y ≡ 8 (mod 12),`),
  field `:3088-3090`:
  `curve_B : ∀ s : RawSol, s.y % 12 = 8 →`
  `82 / 10 ≤ Real.log s.y →`
  `(s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False`
- `curve_B_small` `:3095-3097` — untouched by this wiring.
- Dispatch `theorem no_rawSol` `:3309`; sole `curve_B` use
  `:3353` `exact H.curve_B s h8 hlog (by omega)`, inside the
  `hlog : 82 / 10 ≤ Real.log s.y` branch with `h21`, `ht6'`
  in scope; `curve_B_small` use `:3355`.

Conversion gap to close before any bridge edit: GateCert3's
`CurveSol` (`drafts/h2_coleman_gate_bridge.lean:13-18`) requires
`hmod : y % 36 = 20`, `hy : 2000 < y`,
`heq : x^2+x+1 = repunit y (2*t)`. From dispatch scope:
`hy` is available (`hsmall` pushed at `:3316`-ish, y > 2000);
`heq` via existing `repunit_sum_eq_of_rawSol` (`:3183`);
but `y % 36 = 20` is NOT derivable from `y % 12 = 8` + `ht6`
(y%36 ∈ {8,20,32}). This is not cosmetic: the cond2 halving
data covers only the disk X = {y ≡ 4 mod 8}, and y%12=8 alone
gives y%8 ∈ {0,4} (y=8 is the counterexample) — only the
Branch B slice y%36=20 lands in X. So as stated, `curve_B`
is broader than the cond2+Coleman package: either the leaf
interface supplies y%36=20 (like `ht6`, an extra dispatch
hypothesis from leaf H2 — check whether R3 H3 actually gives
it for the large-y slice, do not assume), or the labelled
`vanishes` field must additionally cover the y%8=0 subdisk,
which no current data does. `no_curve_sol_of_gate3` never
uses `hmod`, so weakening `CurveSol.hmod` to `y % 12 = 8` at
promotion (§5 step 2) is proof-safe but moves the congruence
obligation into the labelled field's doc — it does not delete
it. Do not strengthen `curve_B`'s hypothesis to y%36=20 to
match — that would shrink what the bridge proves. Stage II
(§4) is blocked until this congruence source is pinned.

Staged field edit (only after §5 steps 1–4 check EXIT:0):

- Stage I (default): **no bridge edit.** Cert file checked
  standalone; `curve_B` unchanged; STATUS wording: "C7/C13
  cond1+cond2 finite checks Lean-checked; curve_B still open
  modulo S1a/S1c (+S1b/GRH at C13) and Coleman shape/vanishes."
- Stage II (C7 only, main-agent decision): shrink `curve_B`
  hypothesis to `(s.t = 13 ∨ s.t = 19)`, add labelled fields
  `curve_B7_shape`/`curve_B7_vanishes` (types copied from
  `gateCert7` args, RawSol form), dispatch `:3353` becomes a
  `rcases` on t with t=7 routed to the cert theorem. This is
  hypothesis re-homing for per-field obligations, not closure;
  doc comments must say so. C13 does not get Stage II until GRH
  is discharged or Jason accepts a `curve_B13_grh_*` field pair
  in `BridgeInputs` — either way the GRH label is in the name.
- Never restate `curve_B` to include t=20/21-style proved slices,
  and never let Stage II wording claim "C7 closed" while
  shape/vanishes are labelled fields.

## 5. Serialized check order (main agent only, one at a time)

0. §1 gates (verifiers, hash freeze). No Lean.
1. Generate `h2_stoll_cond2_bridge.lean` finite layer only
   (§3 theorems, no labelled defs). Check standalone:
   `./h2_check.sh h2_stoll_cond2_bridge.lean
   drafts/check_<date>_stoll_cond2_finite.log`, accept EXIT:0;
   axioms scratch (`#print axioms cond2_c13` etc.), accept only
   propext/Classical.choice/Quot.sound (decide should need none
   beyond Quot.sound-free kernel reduction — report actual).
   On failure: one variable (decide → decide +kernel → explicit
   combo enumeration), never raise timeout first.
2. Promote `drafts/h2_coleman_gate_bridge.lean` to root
   (checked EXIT:0 as drafts, `check_20261219_gatecert3_v3.log`)
   with the §4 `hmod` weakening as the only edit; re-check root
   copy + axioms. Guard: `grep -c "y % 36 = 20"` = 0 afterwards.
3. Add fused labelled defs (§3) importing the root GateCert3
   file only; check + axioms. Pre-check greps: `qSet7` absent
   from proof layer (validation comment only), `grh` in C13 def
   name, S1a/S1b/S1c doc tags present per curve.
4. (Optional, same slot discipline) `no_curve_sol7_of_stoll` /
   `no_curve_sol13_of_stoll_grh` wrapper theorems; check.
5. Stage II bridge edit (§4) only if decided; apply by unique
   text anchor (`exact H.curve_B s h8 hlog`), bottom-up;
   pre-check field list with `grep -E '^  [a-zA-Z0-9_]+ :'`
   (capital/digit-safe regex, bridge_wiring_review C3);
   `./h2_check.sh h2_spectral_bridge_full.lean …`, EXIT:0 +
   axioms scratch; sha256 the two imported cert files before
   and after (stale-olean guard).
6. Docs same turn as each EXIT:0 (STATUS/plan/README/
   OBLIGATIONS/agents.md), wording per §4 Stage I/II; S1a/S1b/S1c
   rows per curve, C13 GRH + verifier-FAIL status explicit.
   Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed by: three stale layers had to be reconciled before
  wiring could be specified — `branchB_finish.md` still says
  "cond2 not yet computed for any curve" while both q exports
  landed EXIT:0; `stoll_bypass_design.md` §5's generic
  `StollCert` hard-codes `qSet` (wrong for C7 even now that a
  validation Y exists); GateCert3's `CurveSol.hmod : y % 36 = 20`
  is stronger than anything `curve_B` dispatch can supply, and
  nothing flags that mismatch until conversion is attempted.
  Also: no stoll_q verifier PASS on record for the landed
  exports, and the C13 Selmer verifier FAIL sits in a different
  report from the cond2 RESULT line that depends on its
  coordinates.
- Guessed: `decide` closes all finite checks at these sizes
  (near-certain, fallback pre-registered); weakening
  `CurveSol.hmod` to y%12=8 does not disturb GateCert3 proofs
  (grep-verified `hmod` unused in `no_curve_sol_of_gate3`, but
  the root re-check is the arbiter); Stage II re-homing is
  worth doing for C7 before C19 lands (judgement — Stage I is
  the safe default).
- Rule that would help: every cond2 RESULT line is reported
  with its verifier status and its Lean consumer's exact field
  type in the same breath (curve + tag + verifier PASS/FAIL +
  GRH/iso labels + which bridge field it can/cannot shrink);
  and any cert structure's `CurveSol`-style hypothesis bundle
  is checked against the dispatch scope that must supply it at
  design time, not at wiring time.
