# Batch P P00 — Comparator statement-audit template (all import rows)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim below is a **lead**, not a fact, until this sheet passes with
in-tree evidence. Sources: `drafts/swarm97_theories_batch_p.md` P00 row;
`drafts/theories/t17.md` M17.5 (comparator discipline for H2 leaves);
`drafts/theories/t18.md` MS18.8 (comparator-style audit as reusable
infrastructure); `drafts/theories/t25.md` Moonshot 10 (comparator /
multi-kernel audit as LTS negotiation evidence — its LTS two-tier
negotiation is a Jason/LTS decision, explicitly out of scope here).

## Verdict

Kill/acceptance criterion, quoted verbatim from the P00 row:

> Reject template if any field can be filled "by reputation" without a
> file:line pointer; every field must demand evidence or BLOCKED.

**Verdict: PASS** — the template below satisfies it by construction:
every field's only admissible entries are (a) a `file:line` pointer or
verbatim statement text, (b) `BLOCKED fetch-needed: <exact artefact>`,
or (c) `FAIL: <pointer to the offending text>`. There is no field whose
admissible entry is a reputation, headline, line count, lab name, or
"kernel-checked elsewhere". Fields 0 and 11 make this mechanical: a
sheet containing any reputation-filled field is auto-FAIL, and the
auditor must sign the evidence inventory. A PASS here means only
"template survives for P01–P10 use", never delta payment.

## Ceiling / venue

**INDIRECT, both venues, pays nothing alone.** In-repo: prevents the
known failure classes (false quantification, vacuous cond1,
wrong-branch false-green, statement drift — t17 M17.5) and gates every
import row (ERH/CFT/abc/comparator deduped to one staffing each in
Batch P). LTS: a completed sheet is evidence-pack material only
(t25 M10); it does not make any import LTS-submittable, and the
two-tier submission proposal remains Jason's decision. Ceiling quoted
without venue is a sheet defect (Field 10).

## The template (copy verbatim per import row; one sheet per artefact)

```
# Statement-audit sheet: <Batch P row> <artefact/theorem name>
Auditor/date: <name, date>   Pins ours: Lean v4.34.1, Mathlib d13f23b7
External claim status: LEAD until every field below is evidence-filled.

0. EVIDENCE RULE (auto-FAIL gate)
   Every entry below is exactly one of: file:line pointer | verbatim
   quoted statement text | BLOCKED fetch-needed: <exact artefact> |
   FAIL: <pointer>. Any entry citing reputation, headline, press,
   line/module count, or another project's kernel accept = sheet FAIL.
   Evidence inventory (list every file read, with line ranges): ___

1. STATEMENT IDENTITY vs MATHLIB ANCHOR
   - Challenge/statement file + commit/hash (pointer): ___
   - Verbatim statement text (full signature, no paraphrase): ___
   - Mathlib anchor declaration(s) it must equal/extend (name +
     file:line in our pin, e.g. NumberField.dedekindZeta): ___
   - Identity verdict: defeq / propositionally equal (proof pointer) /
     merely same name / different object. Same-name-only = FAIL.
   - Definition closure: every non-Mathlib definition in the statement
     listed with file:line; any definition that could smuggle strength
     (custom zeta, custom class group, custom "unramified") flagged.
     Unlisted definition = BLOCKED, not assumed standard.

2. QUANTIFIER / HYPOTHESIS INVENTORY
   - Every binder: name, type, range/domain, explicit vs implicit vs
     instance-implicit (instance args can hide hypotheses): ___
   - Every hypothesis: verbatim, classified as (i) our target satisfies
     it (pointer to in-tree instance), (ii) open obligation, or
     (iii) hidden strength (GRH/class-number/signature/effectivity
     assumed, not proved) — (iii) present = FAIL for PAY claims.
   - Coverage check: does the quantifier range cover OUR objects
     (fields L/K_t, degrees, primes, t values) — enumerate the exact
     required instances and mark each covered/excluded: ___
     Any required instance excluded = FAIL (row kill criterion).
   - Conclusion strength: verbatim; weaker variant / inequality in
     wrong direction / non-effective constant = FAIL. Constants:
     explicit values or BLOCKED; "exists C" with no bound = ineffective.

3. NON-VACUITY / ANTI-TRAP CHECKS
   - Antecedent satisfiable: exhibit or cite one instance (pointer);
     unsatisfiable antecedent = vacuous = FAIL.
   - No conclusion-in-hypothesis, no hypothesis defeq to False/empty
     type, no quantifier over empty index set: checked how (pointer).
   - Sanity instance: statement specialised to a known case gives the
     known answer (pointer); mismatch = FAIL.
   - Known trap screen for this row (vacuous cond1 shape, wrong-branch,
     sign/normalisation, r1=1 / deg / v_p edge cases): each named,
     each marked pass/fail/BLOCKED with pointer. Unnamed trap = BLOCKED.

4. AXIOMS WHITELIST
   - #print axioms output or comparator certificate (pointer; if the
     artefact is not in-tree this field is BLOCKED fetch-needed, and
     no axioms claim may be made): ___
   - Whitelist exactly: propext, Classical.choice, Quot.sound.
     sorryAx, native_decide/Lean.ofReduceBool, or any extra axiom = FAIL.
   - sorry/admit grep over the closure (command + result pointer);
     grep not run = BLOCKED, never "reportedly none".

5. PIN DIFF
   - Their Lean toolchain (file:line) vs v4.34.1: same / delta named.
   - Their Mathlib rev (file:line) vs d13f23b7: same / delta named.
   - Port risk: declarations used that changed between pins (list or
     BLOCKED); pin drift > row threshold = FAIL per row criterion.
   - Build-at-pin evidence: pointer to an actual build/replay record
     at OUR pins, or BLOCKED. A build at their pins is not evidence
     at ours.

6. LICENCE / CREDIT
   - Licence file (pointer) + terms for vendoring/modification: ___
   - Credit/attribution obligations (names verbatim from source): ___
   - Licence absent/unclear/blocks vendoring = FAIL for import,
     regardless of mathematical pass.

7. IMPORT-CLOSURE SIZE
   - Modules + LOC of transitive closure (how counted, pointer to
     count output; headline counts from the source are leads, recount
     or BLOCKED): ___
   - Single-file extractability: can the needed statement+proof be
     cut to a self-contained file, estimated LOC, or BLOCKED.
   - Closure vs row budget (in-repo budget and LTS budget stated
     separately): within / exceeds / BLOCKED.

8. COMPARATOR MECHANICS (when a challenge/solution split exists)
   - Challenge file frozen + hash (pointer); solution file (pointer).
   - Comparator run record: command, EXIT, axioms it whitelisted,
     kernel(s) replayed (pointer) — or BLOCKED fetch-needed/run-needed
     (Batch R; a P agent does not run it).
   - Reminder recorded on sheet: comparator guarantees same statement
     as challenge + whitelisted axioms + kernel accept; it does NOT
     guarantee the challenge statement means the theorem (Field 1–3
     are that audit). Quoting a comparator pass as statement fidelity
     = sheet FAIL.

9. ROW KILL CRITERION, APPLIED
   - Row's exact kill criterion quoted verbatim: ___
   - Each clause marked triggered / not triggered / BLOCKED, with the
     Field number + pointer deciding it. Any clause BLOCKED ⇒ row
     verdict at best BLOCKED, never PASS.

10. CEILING + VENUE VERDICT
    - Kind: PAY / BYPASS / INDIRECT (exactly one, or split by part).
    - In-repo ceiling if it eventually lands: ___ (delta_paid stays 0
      until composed and checked in our tree).
    - LTS ceiling: ___ (default 0 direct for external closures;
      nonzero requires Field 7 single-file evidence, not optimism).
    - Verdict: PASS (survives to Batch Q/R) / KILL / BLOCKED
      fetch-needed: <exact artefact>. PASS is never delta payment.

11. SIGN-OFF
    - "No field above was filled by reputation; every entry is a
      pointer, verbatim text, BLOCKED, or FAIL." Auditor: ___
    - RESULT line (Field 12) copied to the row's output file.
    - Friction footer: what was hard to evidence, smallest rule fix.

12. RESULT batchP_P<nn>=<0|1> verdict=<PASS|KILL|BLOCKED> delta_paid=0
```

## Standing rules the template enforces (from the three sources)

- **Kernel accept ≠ statement fidelity** (t17 §1.6, t18 MS18.8,
  t25 friction footer): Fields 1–3 precede any build/pricing talk;
  order is statement audit → axiom audit → pin check.
- **Fetch gate:** source not in-tree ⇒ `BLOCKED fetch-needed: <exact
  artefact>` and stop that sub-item; fetching is a separate
  parent-authorised slot, never implied by Batch P. This sheet needed
  no fetch: its inputs (t17/t18/t25 + Batch P queue) are in-tree.
- **Internal reuse:** the same sheet, with Mathlib-only frozen
  challenge files, applies to our own leaves (delta_t, cond2_t,
  PoitouBDDFHyp) per t17 M17.5 / t18 MS18.8 — Fields 5–7 then read
  "in-tree, pointer" and Field 8 is the GHA kernel replay (Batch R).
- **Dedup:** comparator is staffed once (this row); P01/P04/P08/P10
  consume this template, they do not re-derive it.
- **Out of scope:** t25 M10 LTS two-tier negotiation (Jason/LTS
  decision); R6/R4/cap forks untouched. This template prices
  evidence; it takes no fork.

RESULT batchP_P00=1 verdict=PASS delta_paid=0

Friction footer: the three sources describe comparator discipline at
three altitudes (internal leaves t17, import infrastructure t18, LTS
negotiation t25) with no shared field list; merging required demoting
t25's negotiation to an out-of-scope note and promoting t17's
failure-class list into Field 3's trap screen — rule: one template,
altitude-specific parts become named fields or explicit exclusions,
never parallel templates. Pin values (Lean v4.34.1 / Mathlib d13f23b7)
are quoted from the Batch P queue, not re-verified against a toolchain
file this run (none at repo root; hunting further would exceed light
scope) — rule: quoted pins carry their pointer, auditors re-verify at
Field 5. Memory-tight respected: one queue read, three bounded greps/
seds, one write; no git/Lean/heavy/GHA/download.
