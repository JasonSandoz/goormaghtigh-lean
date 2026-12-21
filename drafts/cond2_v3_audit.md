# cond2 bridge v3 check audit (swarm9 1/10)

Scope: read-only audit of `drafts/h2_stoll_cond2_bridge.lean` (366 lines,
sha256 at audit time
`f557a615e8a0f8494a7b3ba748a601291835af38bacf2bf07f56e00c1a2ebbc5`)
against the three serialized check logs. No Lean run, no git, no CAS by
this agent.

## Verdict

**The v3 check is non-vacuous as a finite Bool-data check, and its 1s
elapsed time is expected — but it proves statements about the
transcribed lists only, not Stoll cond1/cond2 for the actual C7/C13
curves.** The identification of those lists with σ, π₂(Γ), and Y, plus
S1a/S1c (both curves), S1b + GRH (C13), and the header's two pending
verifier gates, all remain outside the file. Nothing here closes C7 or
C13, exactly as the file header (lines 1–57) says.

## Log comparison

| log | date (UTC) | elapsed | EXIT | errors |
|---|---|---|---|---|
| `check_20261219_cond2_bridge.log` (v1) | 2026-12-20T07:28:51 | 1s | 1 | 1 synth-instance + 9 `decide` |
| `check_20261219_cond2_bridge_v2.log` | 2026-12-20T07:37:54 | 6s | 1 | 1 type mismatch + 9 `decide` |
| `check_20261219_cond2_bridge_v3.log` | 2026-12-20T07:38:08 | 1s | 0 | 0 (no errors, no warnings) |

All three: same head `14cc7968962173d5825b9b25e211dbf294fe57be`, file
untracked (`??`), Lean 4.34.1, Mathlib `d13f23b7…` on `LEAN_PATH`
(though the file imports nothing, see below).

- v1 failure was one root cause, not ten: line 86
  `OfNat ℕ 0` synthInstanceFailed (no such instance in
  Init.Prelude-only, no-import files) broke `allCoeffs`, and the 9
  failing `decide`s are exactly the statements mentioning
  `allCoeffs`; the 3 `allCoeffs`-free checks
  (`sigmaD0_c7_eq`, `sigmaD0_c13_eq`, `cond2_c13_columns_excluded`)
  passed. Every stuck term in the log contains `allCoeffs`.
- v2 replaced the numeral pattern but kept a `ℕ` annotation:
  line 94 `Nat.zero … expected ℕ`, same 9 `decide` failures shifted
  +9 lines. So v2 proved nothing new over v1.
- v3 is the first clean elaboration of the whole file: current source
  has `allCoeffs : Nat → …` matching on `Nat.zero`/`Nat.succ`
  (lines 93–96) and every proof is `decide +kernel`.
- Binding caveat: no log records a hash of the checked file, only head
  + untracked status. The current file's mtime (07:38:08 UTC) matches
  the v3 log's date second, so it is almost certainly the checked
  version, but that is timing evidence, not a content binding. Future
  check logs should record `sha256sum` of the target file.

## Why 1s / EXIT:0 is credible (not a skipped check)

- **No imports at all** (no `import` line; Init.Prelude only), so no
  Mathlib oleans are loaded — this alone explains sub-second-to-1s
  wall time. The `LEAN_PATH` in the log header is harness boilerplate,
  unused by this file.
- The finite content is tiny: 12 theorems, vectors of length 15 (C7)
  and 27 (C13), coefficient enumerations of size 2 and 4, `|qSet13| = 4`.
  Kernel reduction of `decide +kernel` over these is microseconds of
  real work; process startup dominates.
- Cross-check: v1 also finished in 1s while *failing* 9 `decide`s, so
  1s is this file's normal elaboration scale; v2's 6s is the outlier
  (plausibly elaborator whnf spinning on the stuck `allCoeffs`, and/or
  the lower free memory in its header), not v3 being suspiciously fast.
- No `sorry`, `admit`, `native_decide`, `axiom`, `unsafe`, or
  attributes anywhere in the file (grep-verified; the only hits for
  those tokens are in header/footer prose). All 12 proofs are
  `decide +kernel` (lines 218, 231, 244, 249, 256, 264, 270, 274, 288,
  294, 300, 307), i.e. kernel-checked `Decidable` reduction — no
  `Lean.ofReduceBool` trust hole as `native_decide` would introduce.

## What exactly is proved

All statements are about the literal `List Bool` data in namespace
`GoormaghtighH2StollCond2`, with `combo` = xor-fold of selected columns
and `allCoeffs s` = all 2^s coefficient lists. Ordered-list equalities
are proved, which are stronger than the corresponding set equalities.

### C7 (localDim 15, s = 1)

- `shape_c7`: column/`sigmaD0_7`/`pi2Gamma7` lengths 15,
  `sigmaCols7.length = 1`, `pi2Gamma7 = [zero15, sigmaD0_7]`,
  `testLabels7.length = 15`, `allCoeffs 1` has 2 length-1 entries.
- `cond1_c7`: ∀ c ∈ `allCoeffs 1`, `combo sigmaCols7 c = zero15` →
  c = `[false]` ∨ c = `[true]`. **This one is tautological**: the
  conclusion enumerates all of `allCoeffs 1`, so it carries no
  information about σ. It is stated in the shape the labelled layer
  consumes, but nobody should cite it as evidence.
- `ker_sigma_c7_trivial` (the real cond1 content): only `[false]`
  maps to `zero15` — i.e. the single σ column is nonzero.
- `sigmaD0_c7_eq`: `combo sigmaCols7 [true] = sigmaD0_7` (the two
  separately transcribed lists agree).
- `cond2_c7_im_eq_pi2Gamma` (the cond2 vacuity evidence):
  `(allCoeffs 1).map (combo sigmaCols7) = [zero15, sigmaD0_7]` and
  `sigmaD0_7 ≠ zero15`. Antecedent-free and falsifiable: flipping the
  single `true` in `sigmaCols7` or `sigmaD0_7` breaks it. No q-set
  enters the C7 proof shape, by design (header lines 50–53).

### C13 (localDim 27, s = 2; GRH-ambient input, verifier FAIL unadjudicated)

- `shape_c13`: as C7 at length 27, plus `qSet13.length = 4`, all Y
  vectors length 27, `allCoeffs 2` has 4 length-2 entries.
- `cond1_c13`: kernel coefficients ⊆ {`[false,false]`, `[true,true]`}.
  Non-tautological: it excludes `[true,false]`/`[false,true]`, i.e.
  neither σ column is zero. (Weaker than the next item.)
- `ker_sigma_c13_trivial`: only `[false,false]` maps to `zero27`
  (columns nonzero and distinct — their xor `sigmaD0_13` is nonzero).
- `sigmaD0_c13_eq`: `combo sigmaCols13 [true,true] = sigmaD0_13`.
- `cond2_c13`: ∀ y ∈ `qSet13`, y ∈ im-σ enumeration →
  y = `zero27` ∨ y = `sigmaD0_13`. Non-vacuous: the antecedent holds
  for 2 of the 4 Y vectors (0 and σ(D0) themselves), and the content
  is that the other im members (the two σ columns) are absent from Y.
- `cond2_c13_columns_excluded`: neither σ column ∈ `qSet13` — the same
  content in excluded form (with `im_sigma_c13_enumeration` it implies
  `cond2_c13`; redundancy is deliberate, for the labelled layer).
- `im_sigma_c13_enumeration`: colspace = `[zero27] ++ sigmaCols13 ++
  [sigmaD0_13]` in `allCoeffs` order.

### What is NOT proved (do not over-cite)

- That `sigmaCols*`/`sigmaD0_*`/`pi2Gamma*`/`qSet13` equal the actual
  σ, σ(D0), π₂(Γ), q(i(X)+Γ) of the curves: transcription from
  `drafts/stoll_q_c7_export.json` / `stoll_q_c13_export.json` is
  asserted in the header (with frozen sha256s), not checked by Lean.
  `testLabels*` pin coordinate order only by length in Lean; label
  *values* are never compared against anything.
- Header gates 1–2 (lines 36–48) still open: no independent
  `stoll_q_verifier.py` PASS on record; C13 Selmer verifier FAIL
  (`drafts/c13_verify_report.md`) unadjudicated. C13 rows are
  explicitly not certificate-grade and must not shrink `curve_B`.
- S1a/S1c identification, S1b (C13 q-set ⊇ q(i(X)+Γ)), GRH at C13,
  Coleman shape/vanishes: all labelled obligations outside this file.
- `combo`'s zip-truncation: harmless here only because shape guards
  pin every length; the theorems say nothing about mismatched-length
  inputs (nor need to).

## Axiom check for main (serialized, one Lean job)

No imports ⇒ plain `lean` on a concatenated copy suffices; the repo
file itself stays untouched. Expected output: every theorem
"does not depend on any axioms". Any `sorryAx` or `Lean.ofReduceBool`
is a red flag contradicting this audit.

```bash
cd ~/workspace/goormaghtigh-lean
{ cat drafts/h2_stoll_cond2_bridge.lean
  for t in shape_c7 shape_c13 cond1_c7 cond1_c13 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq \
           cond2_c7_im_eq_pi2Gamma cond2_c13 \
           cond2_c13_columns_excluded im_sigma_c13_enumeration; do
    echo "#print axioms GoormaghtighH2StollCond2.$t"
  done
} > /tmp/cond2_axiom_check.lean
lean /tmp/cond2_axiom_check.lean   # serialized; record EXIT + output in drafts/
```

Optional same-slot mutation sanity (proves the check can fail):
copy the file to `/tmp`, flip the sole `true` in `sigmaCols7` to
`false`, re-run `lean` on the copy — `ker_sigma_c7_trivial` and
`cond2_c7_im_eq_pi2Gamma` must fail (EXIT:1). Do not mutate the repo
file.

## Friction footer

- Slowed by: check logs record head + untracked status but no hash of
  the (untracked, still-moving) target file, so binding v3's EXIT:0 to
  the current source rests on mtime coincidence; also v1/v2's ten
  errors each had to be correlated by hand to see the single
  `allCoeffs` root cause.
- Guessed: v2's 6s vs v1/v3's 1s is stuck-whnf/memory noise, not
  extra checking (its error set is identical to v1's); `decide
  +kernel` proofs here depend on no axioms (standard for kernel
  `Decidable` reduction, but unconfirmed until main runs the command
  above — this audit ran no Lean).
- Rule that would help: serialized check harness should log
  `sha256sum` of the checked file (and ideally run the `#print axioms`
  block for `decide`-only draft files in the same slot), so a later
  audit binds EXIT:0 to exact bytes instead of timestamps.
