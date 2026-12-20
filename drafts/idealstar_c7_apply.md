# Idealstar cross-check — C7 apply sheet

Date: 2026-12-19. FOCUS H2 swarm 3/10, disjoint scope: this file
only. No Lean, no git, no heavy CAS run. Exact apply instructions
for `drafts/c7_selmer_export.gp` only, from
`drafts/idealstar_crosscheck_patch.md` §2–§3/§6 (canonical block +
C7 instantiation). Anchors re-verified against the current file
2026-12-19 (406 lines); re-grep before applying, they drift.
C7 is the timing gate: enable=1, s=1 so cond1 vacuous — this run
prices `idealstar` structure at deg 13 / modulus 𝔓₂²⁷ before any
C13/C19 decision. Nothing committed.

## 1. Insert canonical block (helpers)

Copy the §2 GP block of `idealstar_crosscheck_patch.md` verbatim
(`idlBidStage`, `idlCoordStage`, `idlJson`, including the header
comment) into `c7_selmer_export.gp` immediately **after** the
`sigJson(sig) = ...;` definition (line 177) and before the blank
line preceding `main() = {` (line 179). It reuses
`sigJvec/sigJmat/sigBool/sigCoeffJson` and globals `nf`, `g`;
brace-wrapped throughout. Do not edit the block while copying —
in particular keep `getwalltime()` (not `gettime()`, reset trap),
the stripped-unit-part `ideallog` (never raw non-unit), and the
`iferr` failure semantics (never abort the Selmer export).

## 2. Early structure call (inside main)

After `nf = nfinit(g);` (line 187), before the `print("disc=...`
line, insert:

```gp
idlb = idlBidStage(7, idealprimedec(nf,2)[1], 1);
```

Placement is load-bearing: structure cost is unmeasured and GP
has no catchable internal timeout (`alarm`+`iferr` verified
non-catchable), so it runs before `bnfinit`/ambient/beta stages —
a hang here dies having spent ~nothing under the queue's external
`timeout`, and the operator flips enable to 0. Expected on
success: print `idealstar structure_ms=... cyc=[...14 even
components...] modulusExp=27`.

## 3. Late coordinates call

After `stage("sigma pairing");` (line 360), insert:

```gp
idl = idlCoordStage(idlb, gens, 18, 7, dec[1][1], 8, matrix(18,1,i,j,d0[i]), d0, [1]);
stage("idealstar coords");
```

Arguments mirror the `sigStage` call at line 359 exactly
(`gens, 18, 7, dec[1][1], 8`, Bmat = d0 column, d0vec = `d0`,
d0coords = `[1]` since s=1). Expected print:
`idealstar coords_ms=... kerDim=... cond1=... g0ok=...
rankCoordAmb=...`.

## 4. JSON sibling + provenance flag

In the `json = Str(...)` chain, after the line
`  ",\"stollSigma\":", sigJson(sig),` (line 397), insert:

```gp
  ",\"idealstarCrosscheck\":", idlJson(idl),
```

In the provenance flags string (line 386), append
`; idealstarCrosscheck THEORY-BRIDGE-B2a/Stoll-S1a` after
`cond1 verifier-recomputed`, before the closing `\"}`.

## 5. RESULT tokens

Line 402: insert before `" total_ms="`:

```gp
" idealstar_ms=", idl[16], " idl_ker=", idl[8], " idl_cond1=", idl[10], " idl_g0ok=", idl[7],
```

## 6. Header comment

Append to the file header (after line 29's syntax-check note):
idealstar cross-check applied per this sheet, enable=1 timing
gate, failure exports `status:"failed"` and never aborts.

## 7. Post-apply checks (main agent, serialized)

1. Definitions-load syntax check: strip `main();`/`quit;`
   (lines 405–406 post-insertion equivalents), load definitions,
   confirm clean. The anonymous-function `coord` closure inside
   `idlCoordStage` is the one construct not toy-verified in situ;
   if GP rejects it, hoist to top-level
   `idlCoord(alpha, P2, pi2, bid)` (globals `nf`, `g`), identical
   body — do not improvise other changes.
2. Grep: exactly one each of `idlBidStage(7`, `idlCoordStage(idlb`,
   `idealstarCrosscheck`, `idlJson(idl)`; enable flag is `1`.
3. Run only in the serialized CAS queue slot (Q1), existing
   command unchanged:
   `timeout 1800 gp -q drafts/c7_selmer_export.gp > drafts/pari_20261219_c7_selmer.log 2>&1`,
   then the verifier. Do not run ad hoc.
4. Acceptance: `status:"ok"`, `modulusExp=27`, `cyc` 14 even
   components, shapes `idealstarCoords` 15×18,
   `idealstarSigma` 15×1, `kerIdealstarDim ≤ 1`,
   `cond1Idealstar:true` (vacuous at s=1), `g0CoordEqual:true`.
   Confirm no double quote in any exported error string (JSON is
   unescaped; if one appears, strip quotes in `idlJson`).
5. Record `structure_ms`/`coords_ms` in STATUS same turn and
   apply the decision rule **before** C13/C19 scripts run:
   structure ≤60s ⇒ enable C13; ≤300s ⇒ enable C13 only,
   re-decide C19 after C13 timing; >300s or failure ⇒ drop
   cross-check, `nfhilbert` only (cond1 does not depend on it).
6. Verifier agreement gate (crosscheck patch §5) is still owed
   for both sigma blocks; C7 export without it is
   timing/plumbing evidence only — do not quote cond1 agreement
   until the verifier recomputes it.

## Friction footer

- Slowed by: nothing in the C7 file itself — anchors matched the
  crosscheck patch §3 exactly. The residual risks are all
  inherited: unmeasured `idealstar` structure cost at deg 13
  (hence early placement + external timeout as the only guard),
  the in-situ closure parse, and unescaped JSON error strings.
- Guessed: that `idealprimedec(nf,2)` early is cheap at deg 13
  (totally ramified; rides along with the timing log); 60s/300s
  thresholds are judgement from the patch, revisit at the log.
- Rule: per-curve apply sheets re-verify every anchor line
  against the current file and state the acceptance tokens +
  decision rule inline, so the applier never has to reconstruct
  them from the design doc mid-queue-slot.
