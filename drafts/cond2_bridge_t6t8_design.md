# cond2 bridge extension to t6/t8 — design (swarm10 7/10)

Scope: design only. **No Lean check, no git, no heavy CAS run by author;
nothing committed/pushed/submitted; no `.lean` file edited.** This sheet
specifies how `drafts/h2_stoll_cond2_bridge.lean` (C7/C13 finite layer,
v3 check EXIT:0 in `drafts/check_20261219_cond2_bridge_v3.log`, audited in
`drafts/cond2_v3_audit.md`, axioms in
`drafts/check_20261219_cond2_axioms.log`) extends to Branch A t6/t8
**once the q exports land**. At writing time no `drafts/stoll_q_t*`
export exists (t6 Slot H stopped for repricing, EXIT:4 ladder exhausted —
`drafts/t6_halving_exec.md`); nothing here is a cond2 claim for t6/t8, and
a future EXIT:0 on the extended file closes neither curve by itself
(S1a/S1b/S1c + Coleman assembly remain labelled obligations, as at C7/C13).

## 0. Inputs already frozen (read off disk, light Python only)

Full-kernel Selmer exports now exist for both curves (the v2 exports had
σ computed on `Bmat=<d0>` only — s=1, vacuous cond1/cond2; **never
transcribe from v2**, see `t6_halving_exec.md` §0):

| | t6 | t8 |
|---|---|---|
| Selmer JSON | `drafts/t6_selmer_fast_v3.json` | `drafts/t8_selmer_fast_v3.json` |
| sha256 | `b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6` | `24c656263ccf59b92d39ab6b445c33f369e1548bf5567e4ad72a99f17de5f781` |
| kerDim = s | 3 | 3 |
| localDim (= 2t+1) | 13 | 17 |
| σ matrix | 13×3 | 17×3 |
| `stollSigma.d0Coords` = top-level `d0Coords` | `[1,1,0]` | `[1,0,1]` |
| kerSigmaDim / cond1 | 0 / true | 0 / true |
| flags | certifyMode=2, certifyResult=1, isoUsed=0, **depUsed=1** | certifyMode=2, certifyResult=1, isoUsed=0, depUsed=0 |
| GRH | false (bnfcertify=1) | false (bnfcertify=1) |

Consequences vs the C7/C13 pattern:

- **Neither curve is vacuous.** s=3 ⇒ |im σ| = 8 (kerSigmaDim=0),
  π₂(Γ) = {0, σ(D0)} has 2 elements, exclusion set = 2³−2 = **6**
  elements. Both curves take the **C13 evidence shape**
  (`qSet` + `cond2 : Y ∩ im σ ⊆ π₂(Γ)`), not the C7
  `im_eq_pi2Gamma` shape. No generic `StollCert` with mandatory qSet is
  introduced (existing header rule stands); t6/t8 simply both use the
  qSet shape.
- **cond1 is non-tautological here** (unlike `cond1_c7`, flagged in the
  v3 audit): at s=3, `c = 0 ∨ c = d0Coords` excludes 6 of the 8
  coefficient vectors. State it in the consumed form *and* keep the
  stronger `ker_sigma_*_trivial`, as at C13.
- d0Coords is **not** all-ones ([1,1,0] / [1,0,1]), so
  `sigmaD0_*_eq : combo sigmaCols* [true,true,false] = sigmaD0_*`
  (t6) / `[true,false,true]` (t8) is a real cross-check between two
  separately transcribed lists, not a definition. The generator must
  emit the Bool list from the export's d0Coords, never hardcode
  all-ones (the C7/C13 coincidence).
- t6's **depUsed=1** must appear in the file header and in every claim
  sentence quoting the t6 theorems (queue §2E/§5 discipline); t8 is
  clean. Both are GRH-free — the header must say so with the certify
  log pointers, not inherit C13's GRH-ambient wording.

## 1. Placement decision: extend the existing file, regenerate whole

Append t6/t8 sections to `drafts/h2_stoll_cond2_bridge.lean` inside the
existing namespace `GoormaghtighH2StollCond2`, reusing
`xorVec`/`combo`/`allCoeffs` verbatim. Rationale: the file imports
nothing, so a sibling file cannot import it as a module without new
build plumbing; duplicating the three defs in a second namespace invites
drift between two `combo` definitions that the labelled S1a/S1c layer
would then have to reconcile. One namespace, one finite layer.

Guard against churn: regeneration (§3) must reproduce the C7/C13
sections **byte-identically** (diff against the pre-extension file,
sha256 `f557a615e8a0f8494a7b3ba748a601291835af38bacf2bf07f56e00c1a2ebbc5`
at v3-audit time); only the header's frozen-inputs/gates block and the
new t6/t8 sections may change. If that diff is not clean, stop — do not
hand-merge. (Fallback if main prefers isolation: new file
`drafts/h2_stoll_cond2_bridge_t6t8.lean`, namespace
`GoormaghtighH2StollCond2T6T8`, defs copied verbatim with a header note
pinning the source file's sha256. The theorem/data spec below is
identical either way.)

## 2. Data shape per curve (generated, do not hand-edit)

Naming follows the C13 template with curve suffix `6`/`8`
(`zero13`, `zero17` for the zero vectors — note the suffix is localDim
for `zero*`, curve index elsewhere; keep the existing convention and
comment it, since `zero13` vs C13 is a foreseeable misread):

```lean
def zero13 : List Bool := List.replicate 13 false   -- t6
def zero17 : List Bool := List.replicate 17 false   -- t8

-- t6 (localDim 13, s = 3, kerSigmaDim = 0, depUsed = 1)
def sigmaCols6  : List (List Bool) := [ ⟨3 cols × 13 Bool⟩ ]
def sigmaD0_6   : List Bool        := [ ⟨13 Bool⟩ ]
def pi2Gamma6   : List (List Bool) := [ zero13-list, sigmaD0_6-list ]
def qSet6       : List (List Bool) := [ ⟨|Y| vecs × 13 Bool, export order⟩ ]
def testLabels6 : List String      := [ ⟨13 labels⟩ ]

-- t8 (localDim 17, s = 3, kerSigmaDim = 0, clean): sigmaCols8,
-- sigmaD0_8, pi2Gamma8, qSet8, testLabels8 analogously.
```

- Bool literals only (`true`/`false`), one vector per line, exactly as
  C7/C13 — no `0`/`1` numerals, no packed `Nat` bitmasks (readability
  for audit + the Prelude-only constraint, §4).
- `qSet*` preserves **export order** of `Y` (C13 precedent); do not
  sort. If Branch A constancy splits by mod-8 class and the export is a
  partition union (`branchA_cond2_queue.md` §2H), `Y` in the export is
  already the union — transcribe that, and record
  `constancy_at_mod`/`partition_used` from the header in the file
  header. Never transcribe `Y_per_representative` as separate qSets.
- `testLabels6` ends in `"one_plus_pi2_pow_2"` (not an `ambient_a*`
  label) and `testLabels8` skips a12/a17–a20 — transcribe verbatim;
  these irregularities are exactly what the label pin is for.
- Header block per curve, mirroring C7/C13: q-export sha256,
  `selmer_json_sha256` (must equal the §0 v3 hashes above — if the
  halving run used a re-export, the header records *that* hash and the
  discrepancy vs §0 is flagged, not silently absorbed), `N_pair`,
  `tag = q_computed`, depth, |Y|, constancy/partition shape,
  `code_hash`, GRH = false + certify log pointer, depUsed (t6),
  and the pending-gates list (§6).

### Theorems per curve (all `decide +kernel`)

```lean
theorem shape_t6 : …            -- lengths: cols 3×13, sigmaD0_6 13,
                                -- pi2Gamma6 = [zero13, sigmaD0_6],
                                -- ∀ y ∈ qSet6, y.length = 13,
                                -- qSet6.length = |Y|, labels 13,
                                -- (allCoeffs 3).length = 8, coeffs len 3
theorem cond1_t6 :
    ∀ c ∈ allCoeffs 3, combo sigmaCols6 c = zero13 →
      c = [false,false,false] ∨ c = [true,true,false]   -- d0Coords
theorem ker_sigma_t6_trivial :
    ∀ c ∈ allCoeffs 3, combo sigmaCols6 c = zero13 →
      c = [false,false,false]
theorem sigmaD0_t6_eq :
    combo sigmaCols6 [true,true,false] = sigmaD0_6
theorem cond2_t6 :
    ∀ y ∈ qSet6, y ∈ (allCoeffs 3).map (combo sigmaCols6) →
      y = zero13 ∨ y = sigmaD0_6
theorem cond2_t6_excluded :
    ∀ v ∈ (allCoeffs 3).map (combo sigmaCols6),
      v ≠ zero13 → v ≠ sigmaD0_6 → v ∉ qSet6     -- the 6 exclusions
theorem im_sigma_t6_enumeration :
    ((allCoeffs 3).map (combo sigmaCols6)).length = 8 ∧
    ((allCoeffs 3).map (combo sigmaCols6)).Nodup
```

(t8 identical with 17/`[true,false,true]`/`zero17`.) Notes:

- `cond2_*_excluded` generalises `cond2_c13_columns_excluded`: at s=3
  the excluded set is 6 elements (3 columns + 3 pairwise xors minus
  whichever combos give 0/σ(D0) — here the 6 non-{0,d0} combos), not
  just the columns. State it over the full im-σ enumeration so the
  labelled layer need not reconstruct it. Redundancy with `cond2_*`
  is deliberate (C13 precedent).
- `im_sigma_*_enumeration` cannot be the C13 closed form
  `[zero] ++ cols ++ [sigmaD0]` (that was s=2-specific: allCoeffs order
  [00,10,01,11]). At s=3, `allCoeffs` order is
  [000,100,010,110,001,101,011,111] (first coordinate fastest), so the
  enumeration is [0, col₁, col₂, col₁⊕col₂, col₃, col₁⊕col₃,
  col₂⊕col₃, col₁⊕col₂⊕col₃] — note σ(D0) is **not** last at either
  curve (t6: position 4, combo 110; t8: position 6, combo 101).
  Length + `Nodup` is the robust statement; if the labelled layer
  wants the explicit list, the generator emits it from the same
  allCoeffs order and the theorem is a plain list equality — but do
  not hand-derive positions in the brief; let the generator compute.
- `List.Nodup` decidability is core (`List.decidableBAll`-family);
  if `decide +kernel` balks at `Nodup` Prelude-only, drop to length
  only — kerSigmaDim=0 content is already in `ker_sigma_*_trivial`.
  Pre-register this fallback so a check failure is a known branch.
- Add `qSet*.Nodup` to `shape_*` **only if** the generator asserts
  Y is duplicate-free in the export; if Y legitimately contains
  duplicates, omit and record |Y| as exported. Never dedupe silently
  in transcription.

## 3. Generator script spec (persist it this time)

The C7/C13 generator was not persisted (disjoint scope), so regeneration
is a reconstruction from the header — the v3 audit's friction item.
Fix: land **`drafts/gen_cond2_bridge.py`** (light Python, no CAS) as
part of the extension slot, and name it in the generated header.

CLI (proposed):

```sh
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
python3 drafts/gen_cond2_bridge.py --check …   # regenerate to stdout,
                                               # diff vs --out, EXIT≠0 on drift
```

Refuse-to-emit assertions (any failure = stop, no partial file;
these are the transcription-integrity gates Lean cannot check):

1. Per q export: `cond2_tag = "q_computed"` (t6/t8; C7 stays
   `q_computed_validation`), `acceptance.overall = true` with every
   acceptance field true, `cond2_excluded_in_Y = []`, `cond2 = true`,
   `header.grh = false`, `header.branch = "A"`,
   `header.disk_mod/residue` = Branch A disk (never Branch B 8/4),
   `header.selmer_json_sha256` = sha256 of the `--t*-selmer` file
   actually passed.
2. Cross-file σ identity: q-export `sigma.sigmaMatrix` transpose =
   `sigma.imSigmaBasis` = Selmer `stollSigma.sigmaMatrix` transpose;
   `sigma.sigmaD0` = Selmer `stollSigma.sigmaD0`;
   `sigma.testLabels` = `header.testLabels` = Selmer
   `stollSigma.testLabels`; `sigma.pi2Gamma = [0, sigmaD0]`.
3. **Full-kernel gate (the v2 lesson):** s := width of `sigmaMatrix`
   must equal Selmer `kerDim` (= 3 both curves) and
   `stollSigma.d0Coords` length = kerDim and equals top-level
   `d0Coords`. An s=1 export (σ on `<d0>`) must hard-fail here even
   though every finite check would pass vacuously in Lean.
4. `combo(sigmaCols, d0Coords) = sigmaD0`, `sigmaD0 ≠ 0`,
   `kerSigmaDim = 0`, every Y vector length = localDim = 2t+1,
   Y entries ∈ {0,1}, `0 ∈ Y` and `sigmaD0 ∈ Y` expected (warn-and-
   flag in header if absent — cond2 would still be statable but the
   antecedent coverage changes; do not silently emit).
5. Python-side simulation of every emitted theorem (shape/cond1/ker/
   σ(D0)/cond2/excluded/enumeration) before writing — swarm8 precedent:
   a later Lean failure must be elaboration, not false data.
6. Deterministic output: fixed section order (defs, C7, C13, t6, t8,
   theorems grouped as now), export order for Y, no timestamps inside
   the `.lean` (hashes only), byte-identical on re-run from same
   inputs; `--check` mode proves it.

Mutation tests for the generator (light, same slot): flip one bit in a
copy of `sigmaCols6` input ⇒ assertion 4 or 5 fails; truncate Y ⇒
assertion 4/5 or cond2 simulation fails; feed the v2 Selmer JSON as
`--t6-selmer` ⇒ assertion 3 fails. Record results in the slot report.

## 4. Imports and decide-reducibility

- **Imports: none.** Init.Prelude only, as now; never `import Mathlib`
  wholesale (standing rule), and no `import Init` either — the v1/v2
  failures were the `OfNat ℕ 0` numeral-pattern trap, already solved
  by `Nat.zero`/`Nat.succ` constructor patterns in `allCoeffs`, which
  is reused unchanged. New code must obey the same ban: no numeral
  *patterns*; numeral *terms* in statements (`allCoeffs 3`,
  `length = 13`) are fine (v3 proves it). No new defs beyond data +
  `zero13`/`zero17` are needed; if one is added, it must reduce by
  kernel `Decidable` unfolding like `combo`/`allCoeffs`.
- **Size estimate:** allCoeffs 3 = 8 combos; vectors 13/17 Bool;
  `cond2_*` costs |Y| × (8 membership equality checks × ≤17 Bool
  compares). Even |Y| = 64 (depth ≫ C7/C13's |Y|=4) is ~10⁴ Bool
  compares — kernel-trivial, same 1s scale as v3. `decide +kernel`
  everywhere; **never `native_decide`** (would import
  `Lean.ofReduceBool` trust, contradicting the axiom gate §5).
- Pre-registered fallback if |Y| lands unexpectedly large (≳ 512) or
  decide times out in the serialized slot: split `cond2_*` into
  per-element theorems generated from Y (same statement shape per
  element), still `decide +kernel`. Do not switch tactics to
  `simp`/`decide` (elaborator whnf) or restate as Bool equality —
  the ∀-∈ forms are what the labelled layer consumes (swarm8 rule).

## 5. Axiom gate (extends the v3 audit command)

Same serialized slot as the check, main agent only, one Lean job.
Log must start with `sha256sum` of the checked file (v3-audit lesson:
bind EXIT:0 to exact bytes, not mtime), then `#print axioms` for all
theorems — the existing 12 plus the 14 new ones
(`shape_t6 cond1_t6 ker_sigma_t6_trivial sigmaD0_t6_eq cond2_t6
cond2_t6_excluded im_sigma_t6_enumeration` and t8 analogues) — via the
audit's concatenated-copy recipe, repo file untouched.

Expected, by analogy with `check_20261219_cond2_axioms.log`:

- Most theorems: "does not depend on any axioms".
- `cond2_*` / `cond2_*_excluded` may depend on **`propext`** only
  (C13's `cond2_c13` and `cond2_c13_columns_excluded` did; the ∀-∈/∉
  forms pull it in). `propext` is acceptable and must be quoted as-is,
  not rounded to "no axioms".
- **Red flags = stop and diagnose:** `sorryAx`, `Lean.ofReduceBool`
  (native_decide crept in), `Classical.choice`, `Quot.sound`, or any
  axiom on `shape_*`/`ker_sigma_*`/`sigmaD0_*_eq`. Also grep the file
  for `sorry|admit|native_decide|axiom|unsafe` outside prose
  (audit precedent) in the same slot.
- Mutation sanity in the same slot (copy in /tmp, never the repo
  file): flip one `true` in `sigmaCols6` ⇒ `ker_sigma_t6_trivial` or
  `sigmaD0_t6_eq` must fail EXIT:1; delete one excluded element's
  absence by appending a non-π₂(Γ) im element to `qSet6` in the copy
  ⇒ `cond2_t6` must fail. Proves the extended check can fail at s=3,
  where cond1/cond2 are no longer near-tautological.

Claim wording after EXIT:0 + axiom gate, labels in the same sentence:
"t6/t8 cond1+cond2 finite checks Lean-checked (decide +kernel, axioms
⊆ {propext}), q_computed depth d, |Y|=…, N=a/b stable, constancy
mod4/partition-union, unconditional (bnfcertify=1; t6 depUsed=1),
Q-verifier <status> — finite layer only; S1a/S1b/S1c + Coleman remain
labelled, neither curve closed."

## 6. Gates before the extension slot is staffed

1. q exports exist with RESULT lines (`cond2=1 tag=q_computed …
   stable=1 calib=1 GRH=0`) per queue §2H — exporter-asserted until
   Slot V. t6 additionally needs the repricing decision first
   (ladder exhausted at N=180; no third ladder step, no N=181 fix).
2. `stoll_q_verifier.py` PASS on each export (Slot V, same turn the
   export lands; C7/C13 still owe theirs — do not accumulate debt).
   Until then the generated header carries gate wording exactly as
   the current header does for C7/C13, and C13's unadjudicated Selmer
   verifier FAIL remains flagged — extending the file must not
   launder C13's status.
3. Selmer verifier PASS on the v3 JSONs on record with the
   full-kernel check (t6: `drafts/t6_v3_verify.log` PASS; t8
   equivalent required), hashes matching §0 or discrepancy flagged.
4. Generator (§3) landed and `--check` clean against the
   pre-extension file's C7/C13 sections before t6/t8 sections are
   added — sequence the slot generator-first, data-second.

## Friction footer

- Slowed by: the brief said "once q exports land", but the σ data
  needed to size the design (s, localDim, d0Coords) lives in the
  Selmer JSONs, whose v2 versions are vacuous s=1 traps — the design
  had to discover the v3 full-kernel re-exports and the t6 halving
  repricing stop from sibling sheets before the data shape could be
  pinned; a brief naming the current Selmer JSON paths/hashes would
  have saved the archaeology.
- Guessed: |Y| stays small enough for monolithic `decide +kernel`
  (fallback pre-registered §4); `List.Nodup` is decidable Prelude-only
  (fallback §2); q-export schema for Branch A matches C7/C13 keys
  (`sigma`/`Y`/`acceptance`/`header`) — if the Branch A driver adds
  partition fields under new names, §3 assertion 1 needs the exact
  key names from the landed export, not this sheet.
- Rule that would help: every generated-`.lean` brief names the
  generator script's home in the same brief (the C7/C13 generator's
  absence is still costing reconstruction), and status sheets quote
  Selmer JSON path + sha256 + s alongside the RESULT line, so
  "Selmer done" distinguishes v2-vacuous from v3-full-kernel at a
  glance.
