# Bridge t12/t14 cond2 finite-layer design (swarm44 7/10)

Scope: design only. **No Lean check, no CAS, no git, no commit by
author; only this file created.** Specifies extending
`drafts/h2_stoll_cond2_bridge.lean` (C7/C13/t6/t8, sha256
`2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
EXIT:0 + axioms in `drafts/check_20261220_cond2_bridge_t6t8.log` /
`drafts/check_20261220_cond2_t6t8_axioms.log`) to t12/t14, exactly
analogous to `drafts/cond2_bridge_t6t8_design.md`, now that both q
exports have landed and passed the Q-verifier. Nothing here closes
t12/t14: S1a/S1b/S1c + Coleman true-annihilator assembly remain
labelled obligations, and both curves are GRH-conditional.

## 0. Frozen inputs (read off disk, light Python only)

| | t12 | t14 |
|---|---|---|
| q export | `drafts/stoll_q_t12_export.json` | `drafts/stoll_q_t14_export.json` |
| q sha256 | `ea180a414e656d147a348dadd6bc006cef05808541d5f126d7d5a7006b8e40f1` | `44ae54628ee412b43aa3d2c1ca1ec646fa4209c4d85b1519a830968c244f1362` |
| Selmer JSON | `drafts/t12_selmer_fast_v3.json` | `drafts/t14_selmer_fast_v3.json` |
| Selmer sha256 (= header pin) | `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01` | `c98391f18d8e17e0efadddb762c130e90aa94416f91835960955a7a854dc022a` |
| s = kerDim (threshold/slack) | 7 (≤9, slack 2) | 6 (≤11, slack 5) |
| localDim = 2t+1 | 25 | 29 |
| σ matrix | 25×7, rankSigma 7, kerSigmaDim 0 | 29×6, rankSigma 6, kerSigmaDim 0 |
| d0Coords | `[0,0,0,1,0,1,0]` | `[0,1,1,0,0,0]` |
| cond2 / tag / depth / \|Y\| | true / `q_computed` / 4 / 4 | true / `q_computed` / 4 / 4 |
| N_pair, constancy, partition | [1970,1980], mod 4, None | [2510,2520], mod 4, None |
| disk | 0 mod 4 (Branch A) | 0 mod 4 (Branch A) |
| GRH | **true** (certifyMode/Result 0/0) | **true** (certifyMode/Result 0/0) |
| depUsed / isoUsed / clgp | 0 / 0 / trivial (GRH-cond.) | 0 / 0 / trivial (GRH-cond.) |
| code_hash | `5aacec3d…f9` (halving v7, both) | same |
| Q-verifier | PASS ok=1, `drafts/stoll_q_t12_prod_v7_verify_20261220.log` | PASS ok=1, `drafts/stoll_q_t14_prod_v7_verify_20261220.log` |
| prod RESULT | cond2=1 stable=1 calib=1 GRH=1, `halving_t12_prod_v7_n1970_20261220.log` | cond2=1 stable=1 calib=1 GRH=1, `halving_t14_prod_v7_n2510_retry1_20261220.log` |

Consequences vs t6/t8:

- **Same evidence shape, larger s.** Neither vacuous: |im σ| = 128
  (t12) / 64 (t14), π₂(Γ) = {0, σ(D0)}, exclusion sets **126 / 62**
  elements (vs 6 at s=3). Both take the qSet shape
  (`cond2 : Y ∩ im σ ⊆ π₂(Γ)` + `cond2_*_excluded` over the full
  enumeration), not C7 vacuity. No generic `StollCert`.
- **GRH flips sign vs t6/t8.** header.grh = true (not null), Selmer
  certify 0/0. Every header/claim sentence must say GRH-conditional;
  never inherit t6/t8's "GRH-free (bnfcertify=1)" wording. This also
  breaks a generator gate as written (§3, trap 1).
- d0Coords are sparse and not all-ones, so `sigmaD0_*_eq` is a real
  cross-check; generator emits the Bool list from the Selmer file.
- Y is duplicate-free, contains 0 and σ(D0) at both curves (checked
  author-side), so `qSet*.Nodup` shape conjunct is emitted, as t6/t8.
- Label irregularities to pin verbatim: t12 `testLabels12` skips
  a22/a25 (25 labels, ends `ambient_a26`); t14 skips a20/a24/a29/a30
  (29 labels, ends `ambient_a32`). No `one_plus_pi2_pow_2` label.
- Loss-story wording is part of the claim, per prod-log NOTEs: t12
  "quotable under amended gate, benign sqrt-Newton sawtooth
  (`drafts/t12_loss_shift_reconcile.md`), exact-loss gate NOT met as
  written"; t14 "quotable under benign tolerance, Stage-1 not
  true-annihilator". The generator cannot derive these from JSON —
  they enter as per-curve spec text (§3, trap 3), or the bridge
  header silently upgrades both claims.

## 1. Placement: extend the existing file, regenerate whole

Append t12/t14 to `drafts/h2_stoll_cond2_bridge.lean` inside
`GoormaghtighH2StollCond2`, reusing `xorVec`/`combo`/`allCoeffs`
verbatim (same rationale as t6/t8 design §1: no imports ⇒ no module
import of a sibling; one finite layer, no `combo` drift).

Byte-identity guard, refined: regeneration must reproduce the
C7/C13/t6/t8 **data sections and all 26 existing theorems
byte-identically**. Allowed diffs, exhaustively: (a) header frozen-
inputs/pending-gates/evidence-shape blocks gain t12/t14 lines;
(b) `allCoeffs` docstring `s ≤ 3` → generic (§3, trap 4);
(c) cond2 section comment gains per-curve paragraphs (§3, trap 2).
Any other diff = stop, do not hand-merge. Verify by diffing against
the pre-extension file at the §0 sha256 before the Lean slot.

## 2. Data + theorems per curve (generated, do not hand-edit)

Naming: suffix = curve index (`sigmaCols12`), except `zero*` =
localDim (`zero25`, `zero29` — no collision with existing
zero13/15/17/27; comment the convention as before).

```lean
def zero25 : List Bool := List.replicate 25 false   -- t12
def zero29 : List Bool := List.replicate 29 false   -- t14

-- t12 (localDim 25, s = 7, kerSigmaDim = 0, GRH = true)
def sigmaCols12  : List (List Bool) := [ ⟨7 cols × 25 Bool⟩ ]
def sigmaD0_12   : List Bool        := [ ⟨25 Bool⟩ ]
def pi2Gamma12   : List (List Bool) := [ zero25-list, sigmaD0_12-list ]
def qSet12       : List (List Bool) := [ ⟨4 vecs × 25 Bool, export order⟩ ]
def testLabels12 : List String      := [ ⟨25 labels, verbatim⟩ ]

-- t14 (localDim 29, s = 6): sigmaCols14 (6×29), sigmaD0_14,
-- pi2Gamma14, qSet14 (4×29), testLabels14 (29) analogously.
```

Bool literals only, one vector per line, Y in export order (never
`Y_per_representative`, never sorted/deduped) — t6/t8 rules unchanged.

Theorems per curve (7, all `decide +kernel`; t14 analogues with
29/`zero29`/`[false,true,true,false,false,false]`):

```lean
theorem shape_t12 : …            -- cols 7×25, sigmaD0_12 25,
                                -- pi2Gamma12 = [zero25, sigmaD0_12],
                                -- ∀ y ∈ qSet12, y.length = 25,
                                -- qSet12.length = 4, qSet12.Nodup,
                                -- labels 25, (allCoeffs 7).length = 128,
                                -- coeffs len 7
theorem cond1_t12 :
    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →
      c = [false,false,false,false,false,false,false] ∨
      c = [false,false,false,true,false,true,false]   -- d0Coords
theorem ker_sigma_t12_trivial :
    ∀ c ∈ allCoeffs 7, combo sigmaCols12 c = zero25 →
      c = [false,false,false,false,false,false,false]
theorem sigmaD0_t12_eq :
    combo sigmaCols12 [false,false,false,true,false,true,false]
      = sigmaD0_12
theorem cond2_t12 :
    ∀ y ∈ qSet12, y ∈ (allCoeffs 7).map (combo sigmaCols12) →
      y = zero25 ∨ y = sigmaD0_12
theorem cond2_t12_excluded :
    ∀ v ∈ (allCoeffs 7).map (combo sigmaCols12),
      v ≠ zero25 → v ≠ sigmaD0_12 → v ∉ qSet12     -- 126 exclusions
theorem im_sigma_t12_enumeration :
    ((allCoeffs 7).map (combo sigmaCols12)).length = 128
    -- NO Nodup conjunct at s ≥ 6: see §4 sizing decision
```

Notes:

- `cond1_*` is strongly non-tautological (excludes 126/62 of
  128/64 coeff vectors); keep both consumed form and stronger
  `ker_sigma_*_trivial`, as C13/t6/t8.
- σ(D0) position in allCoeffs order (first coordinate fastest) is
  generator-computed, never hand-derived in briefs (t6/t8 rule);
  no closed-form enumeration list at s = 6/7.
- Header block per curve mirrors t6/t8 plus: GRH = true +
  certify 0/0 (explicitly *not* GRH-free), Q-verifier PASS log path
  (unlike t6/t8 Slot-V debt — do not copy that gate text onto
  t12/t14), loss-wording note (§0), pending gates (§6).

## 3. Generator extension (`drafts/gen_cond2_bridge.py`, persisted)

Registry-driven already: CLI args are generated from `ORDER`, and
`validate_selmer`/`validate_q`/`simulate`/theorem emitters are
spec-generic. Minimal extension:

```python
"t12": dict(key="t12", display="t12", suffix="12", infix="t12", t=12,
            branch="A", local_dim=25, expected_ker_dim=7,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=False,
            sigma_cols_note="", sigma_d0_note="", labels_note="",
            claim_note="…amended-gate benign-loss wording…",
            verifier_log="drafts/stoll_q_t12_prod_v7_verify_20261220.log"),
"t14": dict(… local_dim=29, expected_ker_dim=6, grh=True,
            enum_nodup=False, claim_note="…benign tolerance;
            Stage-1 not true-annihilator…", verifier_log=…),
ORDER = ["c7", "c13", "t6", "t8", "t12", "t14"]
```

Four hardcoded traps must be fixed in the same slot — each is a
place where t6/t8 facts were baked in as if Branch-A-generic:

1. **Certify gate refuses GRH curves.** `validate_q` refuses any
   Branch A curve whose Selmer `certify_result != 1`, with a
   "header.grh=false" message — unconditional on `spec["grh"]`.
   t12/t14 (grh=True, certify 0/0) would hard-refuse. Fix: gate
   applies only when `spec["grh"] is False`; when True, require
   header.grh is True (already exact-matched) and record
   certify 0/0 in the header without refusing. Regression: t6/t8
   regeneration byte-identical, and a synthetic grh=False/certify=0
   copy still refuses.
2. **cond2 section comment hardcodes s = 3 / six.** `render` emits
   "…at s = 3 — the six non-π₂(Γ) members…" for *all* Branch A
   curves present whenever t6/t8 are included. Generalise to one
   paragraph per non-vacuous curve with its own s and 2^s−2
   (C13 keeps its columns wording). This is allowed-diff (c) in §1;
   t6/t8 paragraphs must come out textually unchanged.
3. **Pending-gates block hardcodes t6/t8 status** ("Slot V not
   asserted… t6 depUsed = 1… both GRH-free"). Split per curve
   group: t6/t8 gate text unchanged; new t12/t14 gate records
   Q-verifier PASS logs, GRH = true / certify owed, loss wording
   from `claim_note`, S1a/S1b/S1c + Coleman labelled. Never let
   the t6/t8 GRH-free sentence cover t12/t14 by proximity.
4. **`allCoeffs` docstring says s ≤ 3** with the s = 3 enumeration.
   Replace with s-generic text (first coordinate fastest; keep
   s = 2 example for C13 readers) only when a curve with s > 3 is
   present, so C7–t8-only regeneration stays byte-identical.
   Allowed-diff (b) in §1.

Refuse-to-emit assertions A1–A6 carry over unchanged and already
cover: tag/acceptance/cond2/excluded=[], disk 4/0, selmer sha pin,
σ cross-file identity (incl. imSigmaBasis span-equality fallback —
expect the RREF warning at t12/t14 as at t6/t8; flagged, not
absorbed), full-kernel s = kerDim = frozen spec (7/6), combo(d0Coords)
= σ(D0) ≠ 0, Y shape + 0/σ(D0) ∈ Y, Python simulation of every
emitted theorem (update `simulate` for `enum_nodup=False`: length
only), deterministic byte-identical output + `--check`.

Canonical regeneration (main agent, serialized slot):

```sh
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
  --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
  --out drafts/h2_stoll_cond2_bridge.lean
python3 drafts/gen_cond2_bridge.py --check …same args…   # drift = EXIT≠0
```

Generator mutation tests (light, same slot): flip one bit in a copy
of t12 σ input ⇒ A2/A4 or simulation refuses; set header.grh=false
in a t14 copy ⇒ A1 refuses (spec grh=True); truncate Y ⇒ A4 refuses;
feed t6 Selmer as `--t12-selmer` ⇒ A1/A3 refuses. Record in slot
report. Also `--t12-selmer` alone (selmer-only mode) must print
s=7/d0Coords and emit nothing — free pre-flight before the full run.

## 4. Imports and decide sizing (the one real deviation)

- **Imports: none.** Init.Prelude only, never `import Mathlib`
  wholesale, no `import Init`; no numeral *patterns* (allCoeffs
  constructor patterns reused unchanged), numeral terms fine.
  No new defs beyond data + `zero25`/`zero29`. `decide +kernel`
  everywhere; never `native_decide`.
- **Sizing.** |Y| = 4 as before, but allCoeffs grows 8 → 128/64.
  cond2 costs |Y|·2^s membership eqs (4·128·25 ≈ 13k Bool compares
  t12); cond1/ker/excluded are O(2^s · s · localDim) — all trivial.
  The superlinear term is `List.Nodup` on the enumeration:
  ~128²/2 = 8k pairwise list eqs × 25 Bool at t12 (290× the s=3
  pair count), kernel-whnf-priced. **Decision: drop the Nodup
  conjunct for s ≥ 6 (`enum_nodup=False`), keep length = 2^s.**
  Rationale: Nodup content (σ injective) is already exactly
  `ker_sigma_*_trivial`; the labelled layer consumes cond2/excluded,
  not enumeration distinctness; pre-empting a kernel timeout in the
  serialized slot beats uniformity of statement shape. If main
  prefers uniformity, flip the flag and pre-register: check cap
  hit ⇒ regenerate with flag off, no tactic change, no
  `simp`/Bool-equality restatement (∀-∈ forms are the interface).
- Expected check time: same order as t6/t8 file (10 s elapsed in
  its log, startup included); even 5× is a non-event serialized.

## 5. Axiom gate + mutation sanity (same serialized slot, main only)

Log starts with `sha256sum` of the checked file, then `#print axioms`
for all 40 theorems (26 existing + 14 new: `shape/cond1/
ker_sigma_*_trivial/sigmaD0_*_eq/cond2/cond2_*_excluded/
im_sigma_*_enumeration` × t12/t14) via concatenated copy, repo file
untouched. Expected by t6/t8 analogy: no axioms except `cond2_*` /
`cond2_*_excluded` may depend on **`propext`** only, quoted as-is.
Red flags = stop: `sorryAx`, `Lean.ofReduceBool`, `Classical.choice`,
`Quot.sound`, any axiom on shape/ker/sigmaD0/enumeration. Grep
`sorry|admit|native_decide|axiom|unsafe` outside prose in same slot.

Mutation sanity on /tmp copies: flip one `true` in `sigmaCols12`
⇒ `ker_sigma_t12_trivial` or `sigmaD0_t12_eq` fails EXIT:1; append
a non-π₂(Γ) im element to `qSet14` copy ⇒ `cond2_t14` fails.
Proves the check can fail where exclusions number 126/62.

Claim wording after EXIT:0 + axiom gate, labels in same sentence:
"t12/t14 cond1+cond2 finite checks Lean-checked (decide +kernel,
axioms ⊆ {propext}), q_computed depth 4, |Y|=4, N=1970/1980 and
2510/2520 stable, constancy mod 4, Q-verifier PASS, **GRH-conditional**
(certify 0/0), t12 amended-gate / t14 benign-tolerance loss wording
— finite layer only; S1a/S1b/S1c + Coleman remain labelled, neither
curve closed."

## 6. Gates before the extension slot is staffed

1. Exports + Q-verifier PASS already on record (§0) — unlike t6/t8
   design time, no export is awaited. Re-verify sha256s match §0 at
   slot start; a re-export invalidates this sheet's frozen table,
   not just the header.
2. Generator traps 1–4 (§3) fixed with t6/t8 byte-identity proven
   *before* t12/t14 sections are added: sequence generator-first
   (regenerate C7–t8, `--check` clean), data-second.
3. C7/C13 pending gates (Slot V, C13 Selmer verifier FAIL) remain
   flagged in the header exactly as now — extending the file must
   not launder them, and t12/t14's clean verifier status must not
   be read back onto C7/C13/t6/t8.
4. GRH removal (certify/δ≤slack) and Coleman assembly are separate
   queues; this slot neither waits for nor substitutes for them.

## Friction footer

- Slowed by: the generator is spec-generic in its validators but
  t6/t8-specific in four prose/gate sites (§3 traps) — including a
  certify gate that would refuse exactly the GRH-conditional curves
  it will meet most often from here (t9–t18 all GRH=1); finding
  them required reading all 1197 lines against the t12/t14 JSON
  facts, since no sheet lists which generator text is per-curve.
- Guessed: kernel cost of enumeration Nodup at s=7 is the only
  sizing risk (decision §4 removes it rather than measuring it —
  no Lean run allowed here); imSigmaBasis at t12/t14 is RREF-shape
  like t6/t8 (span fallback handles either); `simulate` needs only
  the enum_nodup branch changed.
- Rule that would help: generator spec entries should carry every
  per-curve claim fact (grh, verifier log, loss wording) from the
  first curve onward, and render/header code must never mention a
  curve name or an s-value literally — the t6/t8 extension baked
  "s = 3 / six / GRH-free / Slot V" into shared text, and each
  subsequent curve pair now pays an audit to unbake it. A grep for
  `t6|t8|s = 3|six` in the generator, clean outside CURVES/legacy
  footers, is the cheap invariant to enforce in the slot.
