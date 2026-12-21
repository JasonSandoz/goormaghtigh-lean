# C19 bridge queue — exact `gen_cond2_bridge.py` extension after prod + verifier

H2 swarm16 7/10. Queue sheet only: **no Lean, no git, no heavy CAS run by
author; nothing committed/pushed/submitted.** Target: extend
`drafts/gen_cond2_bridge.py` (currently C7/C13/t6/t8 only) with a C19
section and regenerate whole `drafts/h2_stoll_cond2_bridge.lean`
(currently 26 theorems, check EXIT:0 in
`drafts/check_20261220_cond2_bridge_t6t8.log`, sha256 `2f5b94d1…c231`,
axioms in `drafts/check_20261220_cond2_t6t8_axioms.log`) **only after**
the C19 prod halving export and its independent verifier PASS are both
on record (§1). This sheet is not a cond2 claim for C19.

## 0. State at writing (2026-12-20 ~01:49 PST, read off disk)

- Selmer input frozen: `drafts/c19_selmer_export.json`, sha256
  `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`,
  generic verifier PASS (0 errors, 4 warnings = the expected labels),
  `VERIFY_EXIT:0` in `drafts/c19_verify.log`. Pins: t=19, branch B,
  localDim=39 (=2t+1), `kerDim=s=6`, `sigmaMatrix` 39×6,
  `kerSigmaDim=0`, `d0Coords=[1,0,1,0,0,0]`, `depUsed=0`,
  **`isoUsed=1`**, `kerDimUpper=7`, `kerDimNoIsoRows=6`, threshold 16,
  certifyMode/Result 0/0 (bnfcertify never run), GRH-conditional
  class/units. Quote `kerDimUpper=7`, never bare `kerDim=6`, wherever
  the bound is used.
- Prod halving **running, not landed**:
  `drafts/halving_c19_prod_v6_n200_20261220.log` START
  2026-12-20T09:47:03Z, N=200 (repriced; the runbook/exec-sheet
  N=230/240 is superseded — do not quote it as the prod pair),
  cap 3600, gp-timeout 900, preflight `t=19 s=6 kerDim=6
  kerSigmaDim=0 rankSigma=6 sigmaD0_nonzero=1 mode=tree
  cond2_tag=q_computed N=200 floor=84 reps=[4, 12, 20, 28]`,
  Selmer sha in log header = `af8a7938…3286` ✓. At writing it is at
  root nodes only; no RESULT line, no `drafts/stoll_q_c19_export.json`
  consumed by this queue yet.
- **Diag export is banned as bridge input**:
  `drafts/stoll_q_c19_diag_v6_n500_export.json` (sha256
  `5c3c14f2…9c29`, pinned in the prod log header) is a diagnostic
  N=500 artifact. Never feed it to the generator as `--c19`, never
  rename/copy it to the prod path, even if it verifier-PASSes
  (t8-diag precedent, `drafts/cond2_t6t8_bridge_queue.md` §0).
- Generator today has no `c19` key: `CURVES`/`ORDER` =
  `c7, c13, t6, t8`, and several emission paths hardcode Branch A /
  C13 / legacy shapes that would mislabel C19 if only a registry row
  were added (§2 items 3–6 — in particular the generic `ker_theorem`
  else-branch prints "GRH-free input", which is **false** at C19).

## 1. Gates before any generator patch is exercised on prod data

All must hold; any failure = stop (§5), do not emit.

1. Prod RESULT on record in
   `drafts/halving_c19_prod_v6_n200_20261220.log` (or its successor
   log if the slot was relaunched — then re-pin N from that log,
   do not assume 200):
   `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=<d> |Y|=<n>
   N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1` and
   `EXIT:0`. The suffix **`GRH=1 isoUsed=1`** is load-bearing: if it
   prints `GRH=unknown`, `isoUsed=0`, or `isoUsed=unknown`,
   provenance inheritance broke — stop, do not accept the run
   (`drafts/c19_halving_exec.md` §7). `cond2=0` (inclusion FAIL,
   ≤62 excluded candidates at s=6) is a mathematical outcome routed
   per exec sheet §8, **not** bridge input: this queue only fires
   on `cond2=1`.
2. `drafts/stoll_q_c19_export.json` exists from that prod run, its
   `header.selmer_json_sha256` = `af8a7938…3286` (the frozen Selmer
   above). A different pin means halving used a re-exported Selmer:
   stop and adjudicate; do not just swap the `--c19-selmer` path
   (iso/kerDimUpper pins in §0 would be void until re-pinned).
3. Slot V verifier PASS, same turn the export lands, binding the
   export bytes:

   ```sh
   cd ~/workspace/goormaghtigh-lean
   { sha256sum drafts/stoll_q_c19_export.json
     python3 drafts/stoll_q_verifier.py drafts/stoll_q_c19_export.json \
       drafts/c19_selmer_export.json; echo "VERIFY_EXIT:$?"
   } 2>&1 | tee drafts/stoll_q_c19_verify.log
   ```

   Require `RESULT stoll_q_verifier t=19 s=6 rankSigma=6 cond2=1
   claimed=1 excluded=0 consistent=1 ok=1` and `VERIFY_EXIT:0`.
   (Verifier recomputes cond2 from exported Y+σ; it does not recheck
   halving arithmetic, disk constancy, or the Newton cert — S1b
   labels stand.)
4. Existing inputs unchanged: C7/C13/t6/t8 q exports and t6/t8 v3
   Selmer JSONs at the sha256s already frozen in the current bridge
   header. If any changed, this is no longer a C19-only extension —
   stop and re-queue.

## 2. Exact generator extension (light Python slot, disjoint from emit)

Patch `drafts/gen_cond2_bridge.py` only; no `.lean` hand-edits, no
export/Selmer JSON edits. Every item below is required — a registry
row alone silently mislabels C19 (see §0 last bullet).

1. **Registry + order.** Add to `CURVES`:
   `c19: key="c19", display="C19", suffix="19", infix="c19", t=19,
   branch="B", local_dim=39, expected_ker_dim=6, tag="q_computed",
   grh=True, disk=(8, 4), emit_qset=True, vacuity=False`, plus new
   frozen provenance fields (item 2). Append `"c19"` **last** in
   `ORDER` (`c7, c13, t6, t8, c19`), not after `c13`: existing
   data/theorem blocks then keep their relative order and the churn
   audit (§3) is a pure append + header/comment diffs. Header curve
   list will read "C7, C13, t6, t8, C19" — accept that ordering
   artefact, do not churn sections for branch grouping. Update the
   module docstring canonical command/order sentence to match.
   This auto-creates CLI flags `--c19` / `--c19-selmer` (argparse
   loops over `ORDER`) and the `zero39` def (render loops over
   curves; suffix is localDim, as with `zero13`/`zero17`).
2. **Provenance gates (new; the GRH=1/isoUsed=1 discipline).**
   `validate_selmer` currently returns `dep_used/iso_used/
   certify_mode/certify_result` unchecked and does not return
   `kerDimUpper/kerDimNoIsoRows`. Extend it to also return
   `ker_dim_upper=data.get("kerDimUpper")`,
   `ker_dim_no_iso=data.get("kerDimNoIsoRows")`, and in
   `validate_q` (or `validate_selmer` via spec fields
   `expected_iso_used`, `expected_dep_used`,
   `expected_ker_dim_upper`) hard-refuse unless, for C19:
   `isoUsed == 1` (exact int, `type(...) is int` — bool must not
   pass as 1), `depUsed == 0`, `kerDimUpper == 7`,
   `kerDimNoIsoRows == 6`, `certifyMode == 0 and certifyResult == 0`.
   Rationale: `isoUsed=0` or a certify result appearing would be a
   **status upgrade** (true-row replacement / GRH removal) that must
   be adjudicated and re-pinned by a human, never silently
   transcribed into a stronger-looking bridge; likewise
   `isoUsed≥2`/`kerDimUpper≥8` is a status downgrade. Existing
   curves' behaviour must not change (gate only where the spec
   fields are set, i.e. C19 for now). A1 already hard-refuses
   `header.grh is not True` for `grh=True` specs — verify the
   Branch A `grh=null` relaxation cannot leak to C19 (it is scoped
   `branch=="A" and grh is False`; add a mutation test, item 7).
   If the prod q export carries its own provenance/`isoUsed` fields,
   any present value must agree with 1 / GRH true; absence in the q
   header is not fatal because provenance is sourced to the
   sha-pinned Selmer file + prod RESULT suffix (§1.1) — record in
   the slot report which case held.
3. **Selmer file mandatory for C19.** The CLI currently refuses a
   q export without `--*-selmer` only for Branch A; C7/C13 may omit
   it (legacy, d0Coords derived, warning flagged). Extend the guard
   so `c19` without `--c19-selmer` also refuses (A3): the
   isoUsed/kerDimUpper gates and the s=kerDim cross-check cannot be
   checked from the q export alone, and deriving `d0Coords` as a
   unique preimage would bypass exactly the provenance this queue
   exists to pin. C7/C13 omission behaviour unchanged.
4. **Data-section header.** `data_section` special-cases C13, then
   Branch A ("GRH-free (bnfcertify=1); depUsed = …"), else generic.
   Add a C19 branch emitting e.g.
   `/-! ## Generated data: C19 (localDim 39, s = 6, kerSigmaDim = 0)
       GRH-ambient + isoUsed = 1 (ALGEBRAIC-B2a iso row at v=2,
       kerDimUpper = 7; see header). Note zero39's suffix is the
       localDim, not a curve index. -/`
   and a qSet docstring in the generic shape (`qSet19 = Y, |Y| = <n>,
   export order; S1b not proved here; only cond2_c19 is`) — the
   existing else-branch already does this; confirm no C13-specific
   text (`|Y| = 4`, "Selmer-verifier FAIL") is inherited.
5. **Theorem docstrings.** `ker_theorem`: add a C19 branch —
   "Stronger finite fact at C19 (kerSigmaDim = 0 in the export):
   only the zero coefficients map to zero. GRH-ambient +
   isoUsed = 1 input; see header gates." — **never** the Branch A
   "GRH-free" else-text. `cond2_theorems`: the generic else-branch
   is already correct for s=6 and must be used (not the C13
   closed-form branch): `cond2_c19`, `cond2_c19_excluded`
   (62 = 2⁶−2 excluded im-σ elements), `im_sigma_c19_enumeration`
   (length 64 ∧ Nodup); the existing `|Y| > 512` per-element split
   applies unchanged and must be flagged to main if it triggers.
   `shape_theorem`: extend the `qSet.Nodup` conjunct condition from
   Branch-A-only to Branch A or C19 (still only when the generator
   asserted Y duplicate-free; C7/C13 shapes byte-identical).
6. **Header text + render comments.** In `header_text`: (a) frozen-
   inputs line for C19 must carry, beyond the generic fields
   (export sha256, selmer pin, `N_pair` as exported — expect
   `[200, 210]`, tag, `GRH = true`, branch B, disk 4 mod 8, depth,
   |Y|, constancy/partition, `s = kerDim = 6`,
   `d0Coords = [1, 0, 1, 0, 0, 0]`, code_hash, depUsed/isoUsed/
   certify 0/0): `kerDimUpper = 7` and the iso-row label — extend
   the `extra` line construction for C19 rather than relying on
   `isoUsed = 1` alone. (b) Pending-gates list: add a C19 gate
   (numbering is dynamic — it will be gate 4) stating verifier PASS
   is not asserted by the generator and must be on record
   (`drafts/stoll_q_c19_verify.log`, §1.3) before C19 is quoted as
   cond2 PASS, and that GRH + ALGEBRAIC-B2a iso row + S1a/S1b/S1c +
   Coleman remain labelled — extending the file must not launder
   the existing C7/C13/t6/t8 gates, which stay verbatim.
   (c) Evidence-shape paragraph: generic else-branch already emits
   the `cond2_c19 (Y ∩ im σ ⊆ π₂(Γ)); S1b …; GRH too.` shape —
   extend it for C19 with `+ isoUsed = 1 (kerDimUpper = 7)` so the
   iso label is in the evidence sentence, not only the gates list.
   (d) `ALLCOEFFS_DOC_EXTENDED` says "s ≤ 3 here" — false once C19
   lands; update to s ≤ 6 (keep the s=2/s=3 order examples; first
   coordinate fastest). This is the one expected non-header churn
   line in existing text. (e) `render` cond2 comment: add a C19
   paragraph (62 non-π₂(Γ) colspace members absent from Y;
   `cond2_c19_excluded`). Legacy friction footers preserved as now.
7. **Mutation tests (light, /tmp copies, `--out` always /tmp;
   record every REFUSE line in the slot report).** Must refuse,
   exit 1, `--out` untouched: C19 `header.grh` null and false;
   Selmer `isoUsed=0`, `isoUsed=true`, `kerDimUpper=6`,
   `certifyResult=1` (each with q header re-pinned to the mutated
   Selmer sha so the refusal is attributable to the provenance
   gate, not the sha pin — audit precedent in
   `drafts/gen_cond2_bridge_patch_audit.md`); `--c19` without
   `--c19-selmer`; diag export as `--c19` (sha-pin/A1 refusal —
   if it somehow passes A1–A6, that is itself a stop-the-line
   finding: the diag/prod distinction is then only in §1, and main
   must add an explicit guard before emit); truncated Y / flipped
   sigma bit (A4/A5). Positive control: unmutated prod inputs emit
   to /tmp with warnings exactly as §3 predicts.

Expected new names (7 theorems, 33 total; 5 data defs + `zero39`):
`sigmaCols19 sigmaD0_19 pi2Gamma19 qSet19 testLabels19`;
`shape_c19 cond1_c19 ker_sigma_c19_trivial sigmaD0_c19_eq
cond2_c19 cond2_c19_excluded im_sigma_c19_enumeration`, with
`cond1_c19` RHS `c = [false,false,false,false,false,false] ∨
c = [true,false,true,false,false,false]` and
`sigmaD0_c19_eq : combo sigmaCols19 [true,false,true,false,false,false]
= sigmaD0_19` (d0Coords from the Selmer pin, never hardcoded
all-ones), `shape_c19` pinning cols 6×39, `qSet19.length = |Y|`,
labels 39, `(allCoeffs 6).length = 64`. A5 simulation must pass
before emit — a later Lean failure is then elaboration, not data.

## 3. Emit (exact commands; light Python, any agent, after §1+§2)

Selmer-only pre-check first (emits nothing; catches a swapped Selmer
before the real emit):

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/gen_cond2_bridge.py --c19-selmer drafts/c19_selmer_export.json
# require: RESULT selmer-only C19 s=6 kerDim=6 localDim=39
#   d0Coords=[1, 0, 1, 0, 0, 0] depUsed=0 isoUsed=1 certify=0/0
#   sha256=af8a7938…3286 gates=PASS emitted=nothing ; exit 0
```

Then the full regeneration (all five curves, one emit — never a
C19-only file, never drop t6/t8 to "simplify"):

```sh
sha256sum drafts/h2_stoll_cond2_bridge.lean   # pre-emit bytes (expect 2f5b94d1…c231)
cp drafts/h2_stoll_cond2_bridge.lean /tmp/h2_stoll_cond2_bridge_pre_c19.lean
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "GEN_EXIT:$?"
```

Require exit 0 and RESULT shape
`RESULT emitted drafts/h2_stoll_cond2_bridge.lean sha256=<new>
C7(s=1,|Y|=4,d0Coords=[1]) C13(s=2,|Y|=4,d0Coords=[1, 1])
t6(s=3,|Y|=4,d0Coords=[1, 1, 0]) t8(s=3,|Y|=4,d0Coords=[1, 0, 1])
C19(s=6,|Y|=<n>,d0Coords=[1, 0, 1, 0, 0, 0]) warnings=<k>`
with `<n>` = prod |Y| from §1.1 (flag to main before §4 if
`<n> > 512`, per-element split, or `<n>` ≠ RESULT `|Y|`).
Expected warnings: exactly the current six (C7/C13 no-Selmer ×2;
t6/t8 grh=null + RREF-basis ×4) plus **at most** one C19 RREF-basis
span-equality warning if the prod export's `imSigmaBasis` is not
the sigma columns. Any other warning (Y duplicates, Y missing
0/σ(D0)) = stop and report; `--allow-synthetic` and
`--allow-y-missing-pi2` are **banned** for this emit (dry-run only,
/tmp `--out`).

Immediately, same slot:

```sh
python3 drafts/gen_cond2_bridge.py --check \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"   # require RESULT check PASS … byte-identical, exit 0

diff /tmp/h2_stoll_cond2_bridge_pre_c19.lean drafts/h2_stoll_cond2_bridge.lean
grep -nE '^theorem|^def (sigma|qSet|testLabels|zero)' drafts/h2_stoll_cond2_bridge.lean
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
```

Churn expectations: C7/C13/t6/t8 data/theorem blocks byte-identical
to pre-emit; only the header (curve list, C19 frozen inputs incl.
kerDimUpper=7, gate 4, C19 evidence paragraph), the `allCoeffs`
docstring (s≤6), `zero39`, the cond2 comment C19 paragraph, and the
new C19 blocks differ. Sorry/native_decide grep hits prose only, if
anything. If existing blocks moved or changed, stop — do not
hand-merge, do not hand-edit the `.lean`.

## 4. Serialized Lean check + axiom gate (MAIN AGENT ONLY)

One Lean job at a time, ever; swarm quiesced, free-memory preflight
first. No subagent runs this. Same slot, in order: (a) check,
(b) axioms for all 33 theorems, (c) mutations on /tmp copies only.
Bind EXIT:0 to exact bytes via sha256, mirroring
`check_20261220_cond2_bridge_t6t8.log` /
`check_20261220_cond2_t6t8_axioms.log` header shape. Size note:
s=6 ⇒ 64 combos × 39-Bool vectors; `cond2_c19` costs
|Y| × 64 membership checks — kernel-trivial at any plausible |Y|
(the t6/t8 file checked in 10s); timeout 600 is headroom, not a
budget to spend.

```sh
cd ~/workspace/goormaghtigh-lean
# (a) finite-layer check — imports nothing, decide +kernel only
{ echo "file: drafts/h2_stoll_cond2_bridge.lean"
  date -u +%FT%TZ; sha256sum drafts/h2_stoll_cond2_bridge.lean
  lean --version; free -h
  start=$(date +%s); timeout 600 lean drafts/h2_stoll_cond2_bridge.lean
  echo "EXIT:$?"; echo "elapsed_seconds: $(( $(date +%s) - start ))"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_bridge_c19.log

# (b) axiom gate: concatenated copy in /tmp, repo file untouched
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_c19_axiom_check.lean
for thm in shape_c7 shape_c13 shape_t6 shape_t8 shape_c19 \
           cond1_c7 cond1_c13 cond1_t6 cond1_t8 cond1_c19 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           ker_sigma_t6_trivial ker_sigma_t8_trivial ker_sigma_c19_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq sigmaD0_t6_eq sigmaD0_t8_eq \
           sigmaD0_c19_eq \
           cond2_c7_im_eq_pi2Gamma cond2_c13 cond2_c13_columns_excluded \
           im_sigma_c13_enumeration \
           cond2_t6 cond2_t6_excluded im_sigma_t6_enumeration \
           cond2_t8 cond2_t8_excluded im_sigma_t8_enumeration \
           cond2_c19 cond2_c19_excluded im_sigma_c19_enumeration; do
  echo "#print axioms GoormaghtighH2StollCond2.$thm" \
    >> /tmp/cond2_c19_axiom_check.lean
done
{ sha256sum drafts/h2_stoll_cond2_bridge.lean
  timeout 600 lean /tmp/cond2_c19_axiom_check.lean; echo "EXIT:$?"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_c19_axioms.log
```

(If `cond2_c19` split per element for |Y|>512, substitute the
`cond2_c19_<i>` names; if plain `lean` is not on PATH in main's
shell, use the same binary as the t6/t8 log header — do not
improvise a lake build for this import-free file.)

Axiom expectations: most theorems "does not depend on any axioms";
`cond2_c19`/`cond2_c19_excluded` may depend on `propext` only
(C13/t6/t8 precedent; quote as-is, never round to "no axioms").
Red flags = stop and diagnose, no claim: `sorryAx`,
`Lean.ofReduceBool`, `Classical.choice`, `Quot.sound`, or any axiom
on `shape_c19`/`ker_sigma_c19_trivial`/`sigmaD0_c19_eq`/
`im_sigma_c19_enumeration`.

(c) Mutation sanity, same slot, /tmp copies only (proves the s=6
check can fail): flip one `true` in `sigmaCols19` ⇒
`ker_sigma_c19_trivial` or `sigmaD0_c19_eq` must fail EXIT:1;
append a non-π₂(Γ) im-σ element to `qSet19` ⇒ `cond2_c19` must
fail. Record both EXITs in the slot report.

Claim wording only after §1 gates + (a) EXIT:0 + (b) clean, labels
in the same sentence: "C19 cond1+cond2 finite checks Lean-checked
(decide +kernel, axioms ⊆ {propext}), q_computed, depth <d>, |Y|=<n>,
N=200/210 stable, constancy mod8, Q-verifier PASS — **modulo GRH
ambient + ALGEBRAIC-B2a iso row at v=2 (isoUsed=1, kerDimUpper=7) +
B2a/S1a pairing identification**; finite layer only, S1b/S1c +
Coleman remain labelled, C19 not closed, `curve_B` unchanged."
Never bare "cond2=1", never at C13 (`isoUsed=0`) strength, never
bare `kerDim=6` for the bound. Then update
STATUS/plan/README/OBLIGATIONS/agents.md per standing rule.
Nothing committed/pushed without Jason approval. Iso discharge
(true-row replacement / B2a justification) and GRH removal are
separate slots; if either lands, §2.2's gates will refuse the new
export by design — that refusal is the re-pinning prompt, not a bug
to patch around silently.

## 5. Refuse / stop conditions (do not work around)

- Prod RESULT missing, `cond2≠1`, suffix not `GRH=1 isoUsed=1`,
  verifier not `ok=1`/EXIT:0, or selmer pin ≠ `af8a7938…3286`:
  no generator work on prod data, no emit (§1).
- Diag export (`stoll_q_c19_diag_v6_n500_export.json`) or any
  renamed diag as `--c19`: refuse (§0); if A1–A6 cannot tell it
  from prod, stop and add a guard first (§2.7).
- Generator exits nonzero (`REFUSE A1…A6 … RESULT refused; nothing
  emitted, --out untouched`): report the exact REFUSE line to main;
  never hand-edit the `.lean`, q export, or Selmer JSON to make it
  pass. In particular A3 (s≠kerDim=6) means a vacuous/stale export,
  and provenance refusals (`isoUsed`/`kerDimUpper`/certify drift)
  are status changes for human adjudication, not transcription
  details.
- `--allow-synthetic` / `--allow-y-missing-pi2` on the prod emit:
  banned (§3). Unexpected warnings, `--check` drift, existing-block
  churn, sorry/native_decide grep hits outside prose: stop before
  §4.
- Lean EXIT≠0, timeout, or axiom red flag: diagnose elaboration vs
  data (A5 simulation pre-verified the data; failure is
  elaboration/decide-reducibility — pre-registered fallbacks are
  Nodup-drop in `shape_c19` and per-element `cond2_c19` split, both
  via generator change + re-emit + re-check, never hand-edits or
  tactic swaps to `simp`/plain `decide`/`native_decide`).
- Any step requiring commit/push/submit: out of scope; Jason
  approval first, always.

## Friction footer

- Slowed by: the brief said "after prod+verifier", but prod was
  still at root nodes (N=200 repriced, superseding every N=230/240
  line in the runbook/exec sheet) and a diag N=500 export already
  sits next to the prod path — so the queue had to pin which
  artifact, which N pair, and which RESULT suffix constitute
  "prod" before the generator extension could even be specified,
  and reading `gen_cond2_bridge.py` showed a registry-row-only
  extension would print "GRH-free" at C19 via the Branch A
  else-branch in `ker_theorem`.
- Guessed: prod lands `cond2=1`, depth/|Y| small, constancy mod8,
  `header.grh=true` (Branch B driver behaviour at C13), and
  `imSigmaBasis` either sigma columns or span-equal RREF; if
  `cond2=0`, constancy splits, or |Y|>512, §1/§3 route to the exec
  sheet's stop rules / per-element split instead of this queue.
  Also guessed `kerDimUpper/kerDimNoIsoRows` are top-level Selmer
  fields (verifier log + exec sheet §0 say so; generator patch
  slot must confirm key names against the JSON before coding §2.2).
- Rule that would help: every new-curve bridge brief should name
  the prod export path + expected RESULT suffix (incl. GRH/iso
  provenance tokens) + the banned diag path in the brief itself,
  and generator specs should carry per-curve provenance
  expectations (`isoUsed/depUsed/certify/kerDimUpper`) in the
  registry from the start, so a status upgrade/downgrade refuses
  at A1 instead of being transcribed by a generic else-branch.
