# swarm77 8/10 — Coleman t8 labels audit

Scope ONLY this file. NO Lean/git/heavy CAS, generator not run.
Audit: `drafts/coleman_t8_gen_labels_patch.md` (swarm76 6/10) vs
`drafts/coleman_t8_labels_fill.md` (§1 factual, §2 main picks,
§3 acceptance) / `drafts/coleman_t8_promotion_exact.md`
(gate disjunct, ceiling, labels-that-travel-whole), spot-checked
against `drafts/gen_t8_promotion.py` and the cited logs (read-only).

## Verdict

**PASS with two textual fixes before main applies** — neither
touches the design (separate `FACTUAL_LABEL_LINES`, all 11 main
picks stay `None`, refusal intact), both are one-line edits to
the patch sheet's emitted strings:

1. **Verifier citation overstates its log.** Emitted lines 12–13
   read `verifier ok=1 s=3 rankSigma=3 kerSigmaDim=0
   sigmaD0_nonzero=1 (drafts/stoll_q_t8_verify.log)`, but that
   log contains only the q-export sha, `RESULT
   stoll_q_verifier t=8 s=3 rankSigma=3 cond2=1 claimed=1
   excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0` — no
   `kerSigmaDim`, no `sigmaD0_nonzero`. `kerSigmaDim=0` is in
   `drafts/pari_20261219_t8_selmer_fast1.log`
   (`sigmaFast … kerSigmaDim=0 cond1=1`, `RESULT t8_selmer
   … kerDim=3 … isoUsed=0`); no t8 log found carrying
   `sigmaD0_nonzero=1`. The defect originates in labels_fill §1
   and the patch inherits + hardens it into an emitted header.
   Fix: drop both fields from the verifier clause, or split
   citations (`kerSigmaDim=0` → Selmer log; `sigmaD0_nonzero`
   only with a named source). Do not emit a log citation for
   fields the log does not contain.
2. **Dimension names collide unqualified.** Emitted line 3 has
   bare `kernel_dim=13` and line 8 bare cond2 `s=3`, with no
   `kerDim=3` anywhere in the factual block. promotion_exact
   ("Dimension guard") and exec §1 both insist Stage-1
   `kernel_dim=13=2g−1 ≠` Selmer `kerDim=3` and that dimension
   counting never yields a gate row; agents.md likewise wants
   cond quotes carrying `s=kerDim` in the same sentence.
   Fix: `stage1_kernel_dim=13 (!= Selmer kerDim=3)` on line 3
   and `s=3=kerDim` (or `kerDim=3`) on line 8. As written a
   reader skimming the header can pair 13 with s=3 wrongly,
   and the cond2 quote is formally under-labelled.

Everything else checks out; no true-annihilator overclaim found.

## Gate alpha0-unit / c_e

- Correct disjunct, correctly hedged: emitted
  `gate=alpha0-unit/c_e alpha0_hol_mod3=1 kernel_dim=13
  alpha0_pass_rows=1 (alpha0-unit disjunct; c_e polygon not
  computed/not needed; j0 not used, insufficient alone)`
  matches promotion_exact gate paragraph and labels_fill §1
  values (exec §1: same triple; export JSON `kernel_dim: 13`).
  The slash in `alpha0-unit/c_e` could alone imply both were
  computed; the parenthetical on the next two lines kills that
  reading. Keep them adjacent if main rewraps.
- Patch sheet L7 "discharged on the alpha0-unit disjunct" is
  gate-scope only and matches the existing emitted header
  (`gen_t8_promotion.py` L431–438: "P0 gate discharged via
  alpha0-unit … One row gates both disks … P0 pass alone is
  necessary-not-sufficient, not promotion"). The factual block
  itself never says "discharged", and it lands directly after
  that paragraph, so in situ the necessary-not-sufficient
  qualifier travels with it. Gate disks / lead signs c0=0,
  c1=+1/−1 / a0=1 normalisation are already in that header
  (L425–438), correctly not duplicated.
- No j0-as-gate, no dimension-counting gate, no c_e claim
  anywhere in the added text. PASS.

## True-annihilator overclaim check

- Ceiling stated three times in added text, all negative:
  sheet header ("No promotion claim … promotions/true-Ann=0,
  Coleman-closed curves=0, H2 open"), comment block ("no
  promotion / true-Ann / curve-closed claim"), emitted lines
  18–22 (counts 4/0/0, "Stage-1 until the fused step closes;
  the fused field, when staffed, is a labelled hypothesis,
  not proved in Lean. Finite layer only -- not promotion.").
  Matches labels_fill counts/ceiling and promotion_exact
  ceiling verbatim in substance.
- Main picks untouched: target read confirms 11 `None`
  entries (MAIN_LABELS L151–156, MAIN_DECISIONS L159–163);
  diff adds no assignment to either dict, so `emit_fused()`
  refusal (L558–559) still fires and the slot does not open
  on this patch — exactly labels_fill §2/§3. L2 cited, not
  re-derived. No L1/L3/S1a–c/shape/B1/B2 text smuggled into
  the factual tuple (checked line by line; S1a's
  unconditional/isoUsed content appears only as cond2-driver
  provenance, not as a σ identification).
- Exact lift: emitted `exact lift c := -L0/L13 (unit pivot);
  shadow c=19980 mod 3^10 shadow only, designed, not
  discharged here` matches labels_fill §1. Minor tightening
  available: standing alone, line 6 names the exact lift
  before line 7's "not discharged"; in situ the preceding
  header paragraph (L446–447, "asserted by the fused field,
  not constructed in Lean from the shadow") covers it.
  Optional: append "asserted by fused field" to line 7 if
  main wants the factual block quotable standalone.
- Finite-layer sha comment-only is right: applying the patch
  changes emitted bytes, so emitting `ba005bcd…23a78` would
  self-stale; sheet correctly re-owes `--check` + Check A at
  the new sha, old sha as prior only, no % bump. This is the
  one labels_fill §1 factual field deliberately not emitted,
  and the reason is stated, not silent.

## Cross-file consistency (labels, numbers, provenance)

Verified against sources, not just between sheets:

- Target identity: `gen_t8_promotion.py` 668 lines, sha256
  `5acbd8f1…117b` — matches sheet; drift=STOP instruction
  present. Hunk contexts match target bytes at L163–168 and
  L446–451; 39 added lines (37+2), 0 deletions; 22 factual
  lines, max length 61 — all as sheet claims. (Author's
  /tmp apply + AST claims not re-run; textual counts above
  are this audit's.)
- cond2 RESULT line matches
  `halving_t8_prod_v6_n1280_20261220.log` exactly
  (`s=3 cond2=1 tag=q_computed depth=4 |Y|=4 N=1280/1290
  stable=1 constancy=mod4 calib=1 … isoUsed=0`), satisfying
  labels_fill §3's `gate=` + `q_computed` + N + verifier-ok
  header requirement once applied. The log's `GRH=unknown`
  is handled as driver provenance only, neither upgrading
  nor downgrading bnfcertify — as labels_fill §1 requires.
- Provenance: `pari_20261219_t8_certify.log` carries
  `certify 1`; emitted "bnfcertify=1, unconditional" is the
  labels_fill/promotion_exact label, travelling whole with
  the GRH=unknown caveat in the same block. No label imported
  from t6/C13, no GRH-neighbour lending.
- Curve/branch/p/prec: `curve=t8 branch=A (y=0 mod 12)
  prime p=3 prec10/guard15` matches labels_fill §1 and
  promotion_exact (slice y≡0 mod 12; prec10/guard15).
  Shape-pin disk y≡0 mod 4 correctly absent (main pick).
- Residual Sage-basis pin, shadow basis-factor pin: already
  in existing header (L440–447), correctly not duplicated;
  promotion_exact's travel-whole list is thus covered by
  header+block jointly, not by the block alone — main should
  not quote the factual block as the whole label set.
- Pins: sheet's "5 input pins" is the emitted header count
  (COLEMAN/SELMER/QEXPORT + cond2 bridge + Branch A bridge,
  L449–455); `PINS`/`verify_pins()` check 18 pins total
  including cond2 bridge `0bc6d5d3…` (69-thm). Patch adds no
  pin, quotes no superseded sha (dd0514a3/f2709ae3/f9bfe6b5
  absent from added text). Applying the patch does not
  invalidate pins (generator itself is not pinned), but the
  regenerated finite file is new bytes: Check A re-owed,
  as sheet states.
- FORBIDDEN scan re-done textually: no `native_decide /
  sorry / admit / axiom / macro / syntax / elab / attribute /
  #print / #check / #eval / import Mathlib / ColemanLogCertA3
  / genCount / 49707 / 11880` (generator L399–402 list) in
  any emitted factual line. Note the sheet's paraphrase of
  the list ("#-commands, wholesale Mathlib, weighted
  shadows") is looser than the literal list; the literal
  scan passes regardless.

## Gaps / exact fixes for main agent

1. Before applying: fix verifier clause (drop or re-cite
   `kerSigmaDim=0` / `sigmaD0_nonzero=1`) and dimension
   qualifiers (`stage1_kernel_dim=13 (!= Selmer kerDim=3)`,
   `s=3=kerDim`) in the patch sheet's diff, then re-verify
   target sha `5acbd8f1…117b` in the same slot. Also fix the
   same verifier mis-citation in labels_fill §1 so it stops
   propagating.
2. Optional: "asserted by fused field" on emitted line 7 for
   standalone quotability.
3. After applying: regenerate, `--check` byte-identical,
   Check A serialized main-only at new sha before quoting
   any header line; promotion slot still closed until all
   §2 picks land in exact text (labels_fill §3) — this patch
   satisfies only the header-carries-labels clause.
4. Not verified here (by scope): patch apply-on-copy, AST
   parse, generator `--check`, any Lean check. Author claims
   those; main's apply slot is the verification.

## Friction

- Trouble: a factual field copied sheet-to-sheet
  (labels_fill §1 → patch emitted header) carried a log
  citation that the cited log does not support
  (`kerSigmaDim/sigmaD0_nonzero` vs `stoll_q_t8_verify.log`);
  cross-sheet consistency looked perfect while provenance was
  wrong. Rule: audit of a labels patch must grep each cited
  log for the exact fields attributed to it, not only diff
  the sheets against each other. Measure: this audit found
  1 such mis-citation in 3 cited logs. Expected effect:
  emitted headers never cite a log for fields it lacks.
- Trouble: two different "kernel dimensions" (Stage-1 13,
  Selmer kerDim 3) plus cond2 `s=3` in one header block with
  only one of them named. Rule: any header block quoting
  both Coleman and Selmer dimensions qualifies each
  (`stage1_kernel_dim`, `Selmer kerDim=s`) in the same block.
  Expected effect: no dimension-pairing misread at quote time.
- Guessed: nothing; all numbers above read from target/logs
  this slot. Generator not run, no Lean/git/CAS.
