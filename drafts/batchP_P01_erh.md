# Batch P P01 — Import ERH statement audit (t17 M17.1 / t18 MS18.1 / t25 M1 / t01-B)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. External claim
(openai/math family-384 ERH) is a **lead**, not a fact. Sheet per
`drafts/batchP_P00_comparator.md`; scope/kill per
`drafts/swarm97_theories_batch_p.md` P01 row. Dedup: ERH staffed once,
here.

## Verdict

Kill criterion, quoted verbatim from the P01 row:

> Kill if zeta mismatch, vacuous/weakened quantifier, hidden
> GRH/class-number/signature hypothesis, L or degree range excluded,
> licence blocks vendoring. Closure-build feasibility is Batch R,
> gated on this PASS.

**Verdict: BLOCKED fetch-needed** — no kill clause is triggered by the
evidence in-tree, but licence (and original statement/axioms artefacts)
cannot be evidenced in-tree, so per P00 Field 9 the row cannot PASS.
Exact artefacts owed (parent-authorised fetch slot, not done here):
(1) openai/math Comparator challenge file for family 384 at source
commit `0a7d702ba75d` (commit as transcribed in `drafts/erh_audit.py`
docstring; `lean/docs/384.md` named at `drafts/theories/t17.md`
M17.1 kill test 1); (2) licence/credit file at that same commit;
(3) `#print axioms` / comparator certificate artefact for
`extended_riemann_hypothesis` at that commit.

## Ceiling / venue

**PAY, in-repo only; LTS 0 direct.** If it eventually lands (fetch +
Batch R closure build + bridge): PAY t17/t18/C19 in-repo at B0=2000
(margins +63/+26/+81, lead — `drafts/theories/t17.md` M17.1,
`drafts/theories/t25.md` Moonshot 1), R6 evaporates in-repo. LTS:
0 direct (~200k lines / 1,081 modules lead, cannot enter single
file — t17 M17.1 "LTS impact: zero directly"). ERH alone also does
not pay: continuation existence + explicit-formula/Bach bridge (M1/M4
residue) still owed (below). `delta_paid=0` until composed and
checked in our tree.

## Statement-audit sheet (P00 fields)

0. **Evidence rule.** Entries are file pointers, verbatim transcribed
   text, BLOCKED, or FAIL only. Evidence inventory:
   `drafts/swarm97_theories_batch_p.md` P01 row;
   `drafts/batchP_P00_comparator.md` (template);
   `drafts/theories/t17.md` M17.1; `drafts/theories/t18.md` §1 +
   MS18.1; `drafts/theories/t25.md` Moonshot 1;
   `drafts/erh_audit.py` (prior in-tree audit script transcribing the
   reproduced challenge text + encoded checks; not re-run here).
   No ERH source, challenge file, licence, or axioms artefact is
   in-tree (`erh_audit.py`: "no ERH source in tree"; local oai-lean
   is the spectral/Beal pin, no ERH).

1. **Statement identity vs Mathlib anchor.** Verbatim statement text
   as transcribed in `drafts/erh_audit.py` docstring (lead —
   transcription of a reproduced challenge file, not the original):
   `IsDedekindZeta K Z := DifferentiableOn ℂ Z {1}ᶜ ∧ ∀ s, 1 < s.re
   → Z s = NumberField.dedekindZeta K s`;
   `ExtendedRiemannHypothesis K := ∀ Z, IsDedekindZeta K Z → ∀ s,
   0 < s.re → s.re < 1 → Z s = 0 → s.re = 1/2`;
   `theorem extended_riemann_hypothesis (K : Type*) [Field K]
   [NumberField K] : ExtendedRiemannHypothesis K`.
   Anchor: Mathlib `NumberField.dedekindZeta` itself, agreement on
   Re s>1 — no custom zeta (t18 §1: quantifies over every holomorphic
   continuation agreeing with `dedekindZeta` on Re(s)>1, pinning Z by
   uniqueness). Identity verdict: propositionally anchored by the
   Re>1 agreement clause, *conditional on transcription fidelity* —
   original file BLOCKED fetch-needed (artefact 1 above), so this
   field is not PASS-grade evidence. Definition closure:
   `IsDedekindZeta`/`ExtendedRiemannHypothesis` are the only
   non-Mathlib definitions in the transcribed statement; neither
   smuggles strength on its face (agreement + holomorphy off {1});
   full closure BLOCKED with artefact 1.

2. **Quantifier / hypothesis inventory.** Binders: `K : Type*`,
   instance-implicit `[Field K] [NumberField K]` only — no degree,
   signature (r1=1 included), Galois, class-number, or GRH hypothesis
   in the transcribed signature (t25 Moonshot 1 test 1; t18 MS18.1
   check (iii)). Coverage: ∀ number fields covers the unramified
   elementary 2-extension L (not only K_t) at degrees d·n up to
   1024·37=37888 (C19; t17 256·33, t18 32·35 per `erh_audit.py`
   §5) — no required instance excluded on the transcribed shape.
   Conclusion: strip zeros (0<Re s<1) lie on Re s=1/2 — full-strength
   ERH shape, no weakened inequality/effectivity constant at issue.
   Hidden-strength classification: none visible; instance args are
   the standard Field/NumberField classes our L would carry.
   All conditional on artefact 1.

3. **Non-vacuity / anti-trap.** Not vacuous in the dangerous
   direction: antecedent `IsDedekindZeta K Z` pins Z via Re>1
   agreement + holomorphy on connected {1}ᶜ (identity theorem), so
   no fake-Z escape (`erh_audit.py` §4; t18 §1 "not obviously
   vacuous"). Named trap that *does* bite consumption, not the kill
   criterion: **existence of a continuation is not asserted** — the
   theorem is ∀ Z, (continuation → zeros on line); supplying Z for
   zeta_L (Hecke/M2, or mining the closure — P05) remains owed, as
   do functional equation and explicit-formula/Bach bridge (M4).
   Differentiable-not-meromorphic + open strip only: sufficient for
   strip zeros, insufficient alone for Poitou/Bach consumption.
   Sanity instance: none checkable in-tree — BLOCKED with artefact 1.

4. **Axioms whitelist.** BLOCKED fetch-needed: artefact 3 above.
   Reported standard-three-only (propext/Classical.choice/Quot.sound)
   + kernel/comparator replay is a lead (t18 §1; `erh_audit.py`
   docstring), not evidence; no axioms claim made. sorry-grep over
   closure: not run (closure not in-tree) = BLOCKED, never
   "reportedly none".

5. **Pin diff.** Reported Lean v4.34.1 / Mathlib d13f23b7 = our pins
   (lead: t17 M17.1, t18 §1, t25 Moonshot 1; `erh_audit.py` checks
   our STATUS pins and notes local OAI spectral pin differs from ERH
   source commit). Their toolchain/Mathlib files: BLOCKED with
   artefact 1. Build-at-our-pins evidence: none in-tree; Batch R,
   gated on this row PASSing after fetch.

6. **Licence / credit.** BLOCKED fetch-needed: artefact 2 above.
   No licence text in-tree; vendoring terms unknown. This clause
   alone blocks PASS (kill clause "licence blocks vendoring" is
   neither triggered nor cleared).

7. **Import-closure size.** Lead only: 1,081 modules / 199,784 lines
   (t17 M17.1, t18 §1) — not recounted, closure not in-tree =
   BLOCKED for counting. Single-file extractability: no evidence;
   assume none. Vs budgets: in-repo conceivable as vendored closure
   (Batch R pricing); LTS budget exceeded by ~200k lines (Field 10).

8. **Comparator mechanics.** Challenge/solution files and comparator
   run record: BLOCKED fetch-needed (artefacts 1+3); a P agent does
   not run it. Reminder: comparator pass ≠ statement fidelity;
   Fields 1–3 above are that audit and remain transcription-grade
   until artefact 1 lands.

9. **Kill criterion applied, clause by clause.**
   - zeta mismatch: not triggered on transcribed text (Re>1 agreement
     with `NumberField.dedekindZeta`); final check BLOCKED artefact 1.
   - vacuous/weakened quantifier: not triggered (Field 3); existence-
     of-continuation gap is a consumption cost, not vacuity.
   - hidden GRH/class-number/signature hypothesis: not triggered on
     transcribed signature; BLOCKED artefact 1 for certainty.
   - L or degree range excluded: not triggered (∀ number fields,
     up to 1024·37 covered).
   - licence blocks vendoring: BLOCKED artefact 2 — undecided.
   Any clause BLOCKED ⇒ verdict at best BLOCKED (P00 Field 9).

10. **Ceiling + venue.** PAY in-repo (t17/t18/C19 at B0=2000, margins
    +63/+26/+81 lead, R6 evaporates) / LTS 0 direct (~200k lines).
    Verdict BLOCKED fetch-needed (artefacts 1–3 above); PASS would
    mean only "survives to Batch R closure build", never delta.

11. **Sign-off.** No field filled by reputation; every entry is a
    pointer, transcribed text labelled lead, BLOCKED, or FAIL.
    Next step is a parent-authorised fetch of artefacts 1–3, then
    re-audit Fields 1/4/5/6 against originals; only then Batch R.

RESULT batchP_P01=0 verdict=BLOCKED delta_paid=0

Friction footer: a prior in-tree audit (`drafts/erh_audit.py`) already
transcribed the statement and encoded the shape checks, but no output
sheet or fetched artefact accompanied it, so P01 still cannot PASS —
rule: transcription in a script docstring is a lead pointer, not
statement evidence; fetch slots should land the challenge+licence+
axioms artefacts together or the audit re-blocks. The
existence-of-continuation gap is easy to misread as vacuity (kill) or
to miss entirely (false PASS); it is neither — rule: name it as a
consumption cost (P05/M2) on every ERH sheet. Memory-tight respected:
ls + bounded greps/seds + three file reads + one write; no
git/Lean/heavy/GHA/download.
