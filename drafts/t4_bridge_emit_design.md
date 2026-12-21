# t4 selmer-only vacuity emit design — bridge 68 → 69 theorems

H2 swarm70 4/10. Design only: **no Lean, no git, no CAS, no commit;
generator and bridge `.lean` untouched; this file is the only file
created.** Authorities: `drafts/s1_bridge_wiring_next.md` §1 (the
named blocker + exact theorem), `drafts/cond2_rollout_t4t5.md` §1
(vacuity verification), `drafts/t5_bridge_queue.md` §5 (why a
registry row alone cannot emit t4), `drafts/gen_cond2_bridge.py`
on disk (t4 spec already registered, ORDER last, `--t4` q-export
hard-refused at `main` entry). Nothing here closes t4, the zone3
slice, or H2: S1a/S1c identification + Coleman assembly remain
labelled; S1b is not applicable (vacuity route, as at C7).

## 0. Frozen state, re-verified by author (light Python only)

- Bridge: `drafts/h2_stoll_cond2_bridge.lean`, **68 theorems**
  (`grep -c '^theorem '` = 68), sha256
  `f9bfe6b579aec285e0e6c1b143c9b60a223f579767036ddfe158bcbb610c0d38`.
  Canonical `--check` (docstring command, C7…t11) **PASS
  byte-identical**, 12 warnings. This sha is the regression pin
  for §5; any slot-start mismatch voids the counts below.
- t4 Selmer: `drafts/t4_selmer_fast_v3.json`, sha256
  `5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818`;
  `--t4-selmer` alone today prints `RESULT selmer-only t4 s=1
  kerDim=1 localDim=9 d0Coords=[1] depUsed=0 isoUsed=0
  certify=2/1 … gates=PASS emitted=nothing`, EXIT:0, no warnings.
- Frozen facts (v3 full-basis export, never v2): `t=4`,
  `branch=zone3`, `kerDim=kerDimUpper=threshold=1`, `slack=0`,
  `kerEqD0=1`, `localDim=9=2t+1`, `sigmaMatrix` 9×1 with single
  column `[0,0,0,0,0,0,1,0,1]`, `sigmaD0=[0,0,0,0,0,0,1,0,1]≠0`,
  `d0Coords=[1]`, `kerSigmaDim=0`, `cond1=true`, `isoUsed=depUsed=0`,
  certifyMode/Result `2/1` (log
  `drafts/pari_20261219_t4_certify2.log`), `omittedModelBadPrimes=[]`,
  testLabels `ambient_a0…ambient_a8`. Selmer verifier PASS,
  0 errors / 1 quadpair warning (`drafts/t4_v3_verify.log`).
  Hence rank σ = 1, `im σ = {0, σ(D0)} = π₂(Γ)`, exclusion set
  `2¹−2 = 0`, tag `im_eq_pi2Gamma`, unconditional. **No
  `stoll_q_t4_export.json` exists and none is to be created**:
  no halving, no disk/N/depth/Y question.

## 1. Emit shape: exactly +1 theorem, and why not +5

`t5_bridge_queue.md` §5 sketched the full C7-shaped quintet
(`shape_t4 cond1_t4 ker_sigma_t4_trivial sigmaD0_t4_eq
cond2_t4_im_eq_pi2Gamma`, 68→73). The swarm70 brief and
`s1_bridge_wiring_next.md` §1 fix **68→69**: emit only

```lean
theorem cond2_t4_im_eq_pi2Gamma :
    (allCoeffs 1).map (combo sigmaCols4) = [zero9, sigmaD0_4] ∧
    sigmaD0_4 ≠ zero9 := by
  decide +kernel
```

(mirror of `cond2_c7_im_eq_pi2Gamma`), plus three data defs and
**no others**:

```lean
def zero9 : List Bool := List.replicate 9 false

def sigmaCols4 : List (List Bool) :=
  [
    [false, false, false, false, false, false, true, false, true]
  ]

def sigmaD0_4 : List Bool :=
  [false, false, false, false, false, false, true, false, true]
```

Deliberate omissions, each with its cost stated, not hidden:

- **No `shape_t4`/`cond1_t4`/`ker_sigma_t4_trivial`/
  `sigmaD0_t4_eq`.** At s=1 these carry no content beyond the
  emitted theorem + the `allCoeffs`/`combo` defs: `allCoeffs 1 =
  [[false],[true]]` by definition, so cond1's disjunction is
  exhaustive by enumeration, `ker_sigma` follows from the map
  equality plus `sigmaD0_4 ≠ zero9`, and `sigmaD0_t4_eq` is the
  second element of the map equality. The generator's A5
  simulation (§3) still *checks* all five contents in Python
  before emitting; only the Lean transcription is +1. If the
  labelled S1a/S1c layer later needs named `cond1_t4` etc., that
  is a separate +4 uniformity decision for main — do not bundle
  it silently into this slot, and do not quote t4 as having the
  quintet.
- **No `pi2Gamma4`/`testLabels4`/`qSet4` defs.** Without a shape
  theorem they would be unpinned decoration. Labels are pinned
  instead by the frozen Selmer sha256 in the header (§4) and the
  generator's label gates (§3); `π₂(Γ)` appears as the literal
  `[zero9, sigmaD0_4]` in the theorem, exactly as at C7. Cost:
  if S1a wiring needs testLabels *in Lean* at t4, this emit does
  not provide them — revisit then, with a shape theorem.
- **No qSet, no excluded/enumeration theorem** (exclusion set
  empty; enumeration is the map equality itself).

Placement (ORDER already has `t4` last, so append-only):
`zero9` after `zero23`; t4 data section after the t11 data
section; `cond2_t4_im_eq_pi2Gamma` last in the cond2 section,
after `im_sigma_t11_enumeration`. Existing 68 theorems and all
existing data defs byte-identical and in place (§5 diff guard).

## 2. Generator path: selmer-only curve dict, no synthetic q export

The one new code path: build the curve dict from
`validate_selmer` output instead of `validate_q`. **Never**
fabricate a q-export JSON (no fake header/N_pair/Y/code_hash —
that would manufacture halving provenance vacuity exists to
avoid). Concretely, in `drafts/gen_cond2_bridge.py`:

1. **Spec**: t4 row already correct (`tag=None, disk=None,
   emit_qset=False, vacuity=True`, provenance expectations
   iso/dep 0/0, certify 2/1). Add two fields:
   `selmer_only=True` (the predicate every site below keys on —
   never `key == "t4"` accretion) and
   `expected_selmer_sha256="5303c364…8818"` (full hash). Rationale:
   every other curve's Selmer sha is pinned by its q header
   (`header.selmer_json_sha256`); t4 has no q header, so without
   a spec pin a re-export would be silently transcribed. A
   re-export must refuse and be re-pinned by a human, same
   discipline as `expected_n_pair`.
2. **`build_selmer_only_curve(spec, selmer, warnings)`**: refuse
   unless `selmer["sha256"] == spec["expected_selmer_sha256"]`;
   refuse unless `d0_coords == [1]` (implied by s=1 +
   combo=σ(D0)≠0, asserted anyway so the header never prints an
   unasserted value); refuse unless testLabels are 9 *distinct*
   strings (`validate_selmer` checks count/type only;
   `validate_q`'s distinctness gate must not be lost on this
   path — add it here, not in `validate_selmer`, so other
   curves' pre-flight behaviour is unchanged). Return a curve
   dict with the same keys `render`/`simulate` consume:
   `spec, s=1, cols, sigma_d0, zero=[0]*9, labels, d0_coords,
   selmer`, plus `selmer_only=True`, `q_path=None, q_sha256=None,
   header={}, depth=None, Y=[], y_nodup=True`. `Y=[]` is an
   internal sentinel only: §4 sites must never render it as
   `|Y| = 0` data.
3. **`main` wiring**: keep the `--t4` q-export hard-refuse first,
   verbatim. After the q-curve loop, if `t4` in selmers **and**
   at least one q curve was built, append
   `build_selmer_only_curve(...)` (ORDER position is last, so
   append = ORDER). If `--t4-selmer` is passed *alone*, behaviour
   is unchanged: validate-only, `emitted=nothing` — a t4-only
   emit would let the default `--out` silently replace the
   68-theorem bridge with a 1-theorem file. Same for any future
   selmer-only curve: emit only inside a multi-curve emit.
   Consequence to state in the docstring: the canonical command
   gains `--t4-selmer drafts/t4_selmer_fast_v3.json`; running the
   *old* canonical command afterwards regenerates the 68-theorem
   file (byte-identical to the §0 pin) and `--check` against the
   69-theorem bridge FAILs — drift detection working, not a bug.
4. **Docstring**: canonical command + `--t4-selmer` line;
   selmer-only paragraph updated (t4 joins the emit when passed
   alongside q curves; alone still validate-only; `--t4` q
   export still refused). Deterministic-order line gains t4.

## 3. Refuse-to-emit gates on this path (A1–A6 mapping)

Already enforced by `validate_selmer` + spec, no new code:
t/branch exact, `localDim=9=2t+1`, `kerDim=1` frozen,
full-kernel `s=kerDim` (v2 `<d0>`-only shape refused),
`kerSigmaDim=0`, `combo(cols,d0Coords)=sigmaD0`, iso/dep 0/0,
certify 2/1 exact-int. New in §2: Selmer sha pin, `d0Coords=[1]`,
labels distinct. `simulate(curve)` runs unchanged and must pass
all of: shape lengths, cond1, ker-trivial, σ(D0) eq, and the
vacuity need `image == [zero, sigma_d0] and sigma_d0 != zero`
(the `sigmaD0≠0` gate lives here — a zero σ(D0) refuses at A5,
named). `simulate`'s Y-length need is vacuous over `Y=[]`;
that is correct, there is no Y. Warnings: t4 contributes **0**
(no legacy-schema, no grh=null, no RREF warning on this path);
canonical warnings stay **12**. Any new warning = stop, the
path absorbed something silently.

## 4. Render sites: every consumer of curve fields, audited

`render` loops over curves for data/shape/cond1/ker/σ(D0)/cond2.
For `selmer_only` curves: data section emitted (special header
line below), shape/cond1/ker/σ(D0) theorems **skipped** (§1),
cond2 theorem emitted via the existing `vacuity` branch of
`cond2_theorems` (already produces exactly the §1 statement —
no change there). Site-by-site:

- `data_section`: generic fallback header would print
  label-free text; add a `selmer_only` branch *before* the
  fallback: `Generated data: t4 (localDim 9, s = 1, kerSigmaDim
  = 0) / Selmer-only vacuity (im_eq_pi2Gamma): no q export, no
  halving; GRH-free (bnfcertify=1), isoUsed = depUsed = 0 (see
  header). Note zero9's suffix is the localDim, not a curve
  index.` Emit `sigmaCols4`/`sigmaD0_4` only: `pi2Gamma` and
  `testLabels` blocks are skipped for selmer-only (guard both
  on `not spec.get("selmer_only")`; qSet already guarded by
  `emit_qset=False`). σ(D0) doc line keeps `d0Coords = [1]`.
- `header_text` intro: names/closes lines pick up t4
  automatically (`…, t11, t4`). GRH intro list must **not** gain
  t4 (GRH-free); the existing conditional builds it from
  t12/t14/t10/t11 only — verify, don't assume.
- `header_text` inputs loop: selmer-only prints one line,
  `  - t4 Selmer only (no q export; vacuity): drafts/t4_selmer_fast_v3.json`,
  never a `t4 q export: None` line.
- `header_text` frozen-inputs loop: selmer-only branch prints
  `selmer_json_sha256 = 5303c364…8818 (spec-pinned)`,
  `tag = im_eq_pi2Gamma, GRH = false, branch = zone3,
  s = kerDim = 1, d0Coords = [1]`, `depUsed = 0, isoUsed = 0,
  certifyMode/Result = 2/1 (drafts/pari_20261219_t4_certify2.log)`,
  and scope line `zone3 / closed_small_t slice only; cond2
  vacuous, q not computed, S1b n/a`. No `N_pair/disk/depth/|Y|/
  constancy/code_hash` placeholders — absent fields stay absent.
- `header_text` evidence loop: the `vacuity` branch currently
  prints the C7 validation-Y text with `tag {spec['tag']}` =
  `None` at t4 — must special-case selmer-only: `t4 evidence
  shape: cond2_t4_im_eq_pi2Gamma (im σ = π₂(Γ), vacuity route;
  S1b not applicable, GRH none). No Y set was computed at t4:
  the Selmer export alone is the evidence; wiring a halving
  qSet would import the S1b obligation vacuity avoids.`
  C7's paragraph byte-identical.
- Pending gates: append gate **10** (after t11's gate 9) iff t4
  present: Selmer verifier PASS on record
  (`drafts/t4_v3_verify.log`, 0 errors / 1 quadpair warning —
  warning carried in every t4 claim), generator does not assert
  it; unconditional certify 2/1, iso/dep 0; zone3 slice only;
  S1a/S1c + Coleman labelled; closes nothing. Gates 1–9
  byte-identical, counter stays dynamic.
- cond2 section comment: add t4 para after t11's:
  `t4: im σ = π₂(Γ) exactly, and σ(D0) ≠ 0 — the vacuity
  evidence; no q-set enters the t4 proof shape.` (C7 para
  wording, curve name swapped.)
- `main` RESULT summary: selmer-only formats as
  `t4(s=1,vacuous,d0Coords=[1])`, never `|Y|=0`.
- `allCoeffs` doc tier: max s unchanged (7) ⇒ generic tier,
  byte-identical. `zero_defs`: `zero9` appended by the existing
  loop. Legacy footers unchanged.

Byte-identity contract: with t4 absent, output is byte-identical
to the §0 pin (all new branches keyed on `selmer_only`, absent
elsewhere). With t4 present, allowed diffs exhaustively:
header (names/closes, t4 inputs+frozen lines, gate 10, t4
evidence para), `zero9` def, t4 data section, cond2 comment t4
para, `cond2_t4_im_eq_pi2Gamma`. Any other diff = stop, do not
hand-merge.

## 5. Slot sequence + test matrix (main agent executes)

1. **Preflight**: bridge sha = §0 pin, 68 theorems; `--t4-selmer`
   alone gates=PASS; no heavy job live. Patch generator per
   §2–§4 (light Python; `--allow-synthetic`/
   `--allow-y-missing-pi2` banned for prod emit, as always).
2. **Regression**: old canonical command (no `--t4-selmer`) ⇒
   byte-identical to §0 pin, 68 theorems, warnings=12.
   `--t4-selmer` alone ⇒ validate-only, emitted=nothing,
   unchanged RESULT line. `--t4 <anything>` ⇒ A1 refuse,
   `--out` untouched.
3. **Emit**: canonical command + `--t4-selmer
   drafts/t4_selmer_fast_v3.json` ⇒ **69 theorems**,
   warnings=12, RESULT summary ends `t4(s=1,vacuous,d0Coords=[1])`;
   `--check` PASS byte-identical; diff vs §0 pin confined to
   §4's allowed list (verify mechanically, e.g. theorem-name
   list = old 68 + `cond2_t4_im_eq_pi2Gamma`, in order).
4. **Refusals** (exit 1, `--out` sentinel untouched; JSON
   mutations on /tmp copies): Selmer sha mismatch (any byte
   flip, no re-pin) ⇒ spec-pin refuse; then with pin updated in
   a /tmp generator copy, each must refuse at its named gate:
   `kerDim=2`, `kerSigmaDim=1`, `sigmaD0` zeroed (A5),
   `d0Coords=[0]`, `certifyResult=0`, `isoUsed=1`, duplicate
   testLabel, sigmaMatrix bit flip breaking combo=σ(D0) (A4).
   The two-stage form matters: stage 1 proves the pin binds,
   stage 2 proves the mathematics gates bind behind it.
5. **Serialized Lean check (main only, one at a time, mem
   preflight, cap pre-registered)**: EXIT:0 on the exact
   69-theorem bytes (sha256 in log); axiom gate over all 69 —
   expectation (labelled, not a result): 50 none / 19 propext
   (the new `≠` conjunct joins the propext class, as
   `cond2_c7_im_eq_pi2Gamma`); red flags
   `sorryAx`/`Lean.ofReduceBool`/`Classical.choice`/`Quot.sound`
   = stop. /tmp mutations, quoted per-mutation with binding
   labels: flip one `sigmaCols4` bit ⇒ `cond2_t4_im_eq_pi2Gamma`
   fails; `sigmaD0_4 → zero9` ⇒ fails. No subagent runs Lean.
6. **Docs fold same turn as EXIT:0** (main): STATUS/plan/README/
   OBLIGATIONS — t4 vacuity Lean-transcribed, bridge 69
   theorems, supersede stale S1 wording in
   `pronic_smallt_next.md`/`pronic_exec_checklist.md` in place.
   Nothing committed/pushed/submitted without Jason approval.

Claim ceiling, verbatim shape: "t4 cond2 vacuous
(`im_eq_pi2Gamma`) on the v3 full-basis Selmer export,
Lean-transcribed as `cond2_t4_im_eq_pi2Gamma` in the cond2
bridge (69 theorems, EXIT:0, axioms none/propext); unconditional
(bnfcertify=1, isoUsed=depUsed=0; quadpair verifier warning
carried), S1b n/a, S1a/S1c + Coleman labelled, zone3/
`closed_small_t` slice only — t4 not closed, `closed_small_t`
field untouched."

## Friction footer

- Slowed by: three sheets describe this emit at three sizes —
  `t5_bridge_queue.md` §5 the +5 quintet, `s1_bridge_wiring_next.md`
  §1 the +1 theorem with C7-shaped data, the brief 68→69 — and
  the generator's render/header code assumes every curve has a
  q header, Y, and a tag, so the design work was auditing every
  field consumer (`header_text` alone has four loops that would
  print `None`/`|Y|=0` at t4) rather than the mathematics,
  which was settled in swarm13.
- Guessed: +1 (not +5) is the intended shape, per brief +
  swarm69 §1, with the quintet's redundancy at s=1 as the
  justification — if main actually wants uniformity, §1 states
  the +4 delta explicitly instead of burying it; axiom split
  50/19 is an expectation from the C7 precedent, not measured;
  omitting `testLabels4` from Lean is safe for S1 wiring as
  currently sheeted (labels pinned by sha), but that consumer
  has not been built yet.
- Rule that would help: every generator-extension sheet should
  state theorem-count delta as `old → new` *and* name the exact
  theorems added — "C7-shaped section" meant +5 in one sheet
  and +1 in another, and only the count in the brief
  disambiguated. Longer term, key render branches on spec flags
  (`selmer_only`, as here) at first touch: t4 is the second
  vacuity curve and the first selmer-only one, and each
  `key == "c7"`-style site is a place the next such curve
  silently prints wrong header text.
