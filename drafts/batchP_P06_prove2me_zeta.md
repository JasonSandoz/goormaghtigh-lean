# Batch P P06 — Prove2Me completed-zeta package import (t03 M3.1)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. The Prove2Me
package is a **lead**, not a fact, until this sheet passes with in-tree
evidence. Sources read: `drafts/swarm97_theories_batch_p.md` P06 row;
`drafts/batchP_P00_comparator.md` (template); `drafts/theories/t03.md`
§1–§5 (contract §2.2, M3.1/M3.4/M3.5); grep of `theories-h2.md` for
other Prove2Me mentions (see dedup note). No artefact was fetched.

## Verdict

Kill criterion, quoted verbatim from the P06 row:

> Kill if source unavailable, proof >~20k LOC, import closure exceeds
> LTS budget, or normalisation/nonvanishing mismatch vs contract.
> Bespoke M2 stays killed unless M3.1 dies; Tate/adelic M3.5 pruned
> unless M3.1 already adelic.

**Verdict: BLOCKED fetch-needed** — no clause is triggered on present
evidence, and none can be cleared either. The proof source is not
in-tree (grep for `completedDedekindZeta` / `Prove2Me` over `*.lean`
in the repo: no hits), so per the Batch P fetch gate this row stops at
BLOCKED rather than KILL: "source unavailable" in the kill criterion
means unavailable at source after a parent-authorised fetch attempt,
not merely absent from our tree — otherwise every external row would
be born killed and the fetch gate would be meaningless. On paper, the
transcribed statement (t03 §2.2) matches the §2.2 contract shape with
no visible normalisation/nonvanishing mismatch, subject to the
transcription ambiguities in Field 3. Licence, LOC, closure, axioms,
and pin diff are all unevidenced. A BLOCKED is not a PASS: M3.1 does
not survive to Batch Q/R until the fetch lands and Fields 1–7 fill.

Exact artefact needed (fetch is a separate parent-authorised slot):

`BLOCKED fetch-needed: proof source (.lean file(s) + import closure)
for NumberField.exists_completedDedekindZeta_package at
https://beta.prove2.me/theorems/7f1aa5b8-5c71-5ea9-9805-e278dd59f14d
(t03.md:62), with licence file, lean-toolchain and Mathlib pin
records; statement page alone is not code (t03.md:69-70 caveat (c))`

Dedup note: two other Prove2Me leads in-tree are **different
artefacts** and are not audited here — the Weil–Guinand
`archTermDerived_le_log_abs_discr` explicit-formula item
(`theories-h2.md:903-907`, t01 consumer, totally complex) and the
TYZ genus-sums definitions (`theories-h2.md:4933-4937`, definitions
only). Evidence for either must not be counted for M3.1, or vice versa.

## Ceiling / venue

**INDIRECT, pays no delta alone, both venues.** If it eventually
lands: deletes M2 (Hecke theta, 2.2–3.0k LOC) plus the growth half of
M3 from the Poitou critical path (total 10–13.5k LOC; t03.md:19-20,
99-102). M1 (Kummer/Hilbert existence of `L`, 4.2–5.5k LOC) and M4
(1.1–1.6k LOC) remain regardless (t03.md:161-164), so `delta_class`
is not paid by this row even on full success. In-repo venue: vendoring
is possible in principle if licence permits and the v4.33.1→v4.34.1
port is small. LTS venue: **0 direct until evidenced** — external
code must be inlined single-file with credits (t03.md:106-107), and
the lead's `import Mathlib` preamble + "huge heartbeats" (t03.md:68-69)
put single-file/minimal-import/30min-7GB compliance in doubt; the one
favourable lead is that the LTS pin v4.33.1 reportedly matches the
artefact's pin while our repo pin v4.34.1 does not (t03.md:67-68) —
that helps LTS pinning, not closure size. Never quote this ceiling
without venue: in-repo critical-path deletion ≠ LTS-submittable.

## Statement-audit sheet (P00 template, filled)

```
# Statement-audit sheet: P06 NumberField.exists_completedDedekindZeta_package
Auditor/date: Batch P P06 agent, 2026-12-21
Pins ours: Lean v4.34.1, Mathlib d13f23b7 (per Batch P queue / P00)
External claim status: LEAD until every field below is evidence-filled.

0. EVIDENCE RULE — evidence inventory: swarm97_theories_batch_p.md
   (P06 row); batchP_P00_comparator.md (template); theories/t03.md
   lines 1-175; theories-h2.md:895-915, 4925-4950 (dedup greps);
   repo-wide *.lean grep for completedDedekindZeta/Prove2Me (no hits).
   No external file read; nothing below is filled by reputation.

1. STATEMENT IDENTITY vs MATHLIB ANCHOR
   - Statement file + commit: BLOCKED fetch-needed (artefact above).
     Only a transcription exists in-tree: t03.md:50-59, attributed
     "by Claude, Sep 5 2026, Mathlib 0df444a (Lean v4.33.1)"
     (t03.md:60-62) — attribution is a lead, not evidence.
   - Verbatim statement text: unavailable; t03.md:50-59 transcription
     is the best in-tree proxy and is explicitly a paraphrase-grade
     record (see Field 3 ambiguities). Do not audit against it as if
     verbatim.
   - Mathlib anchor: NumberField.dedekindZeta (Re s>1 only, no
     continuation in pinned Mathlib; t03.md:28-32) and
     Complex.Gammaℝ / Complex.Gammaℂ (exist at pin; t03.md:33).
     Transcription's `dedekindZeta K s`, `GammaR`, `GammaC` plausibly
     name these, but identity is BLOCKED until source text is read —
     same-name-only would be FAIL per P00 Field 1.
   - Definition closure: BLOCKED. `discr`, `r1`, `r2`, `entire`, and
     the growth constant C are all undefined in the transcription;
     any could smuggle strength or a nonstandard normalisation.

2. QUANTIFIER / HYPOTHESIS INVENTORY (against transcription only)
   - Binders as transcribed: (K) [Field K] [NumberField K], then
     exists Lambda : C -> C (t03.md:50-51). No degree, signature, or
     Galois hypothesis visible — if verbatim, coverage includes the
     putative unramified L/K_t once L exists as a NumberField
     instance; that instance construction is M1's job, not P06's.
   - Hypotheses: none visible beyond instances. Hidden-strength
     check (GRH/class-number assumed in instance args or section
     variables): BLOCKED — section variables are invisible in a
     transcription.
   - Conclusion as transcribed: DifferentiableOn off {0,1};
     Lambda(1-s)=Lambda(s) for s != 0,1; on Re s>1,
     Lambda s = |discr K|^(s/2) GammaR^r1 GammaC^r2 dedekindZeta K s;
     exists entire xi, xi = s(s-1)Lambda off {0,1},
     log||xi s|| <= C||s||log||s|| for ||s||>=2; xi 0 != 0,
     xi 1 != 0; "(not exponential type lower bound)" (t03.md:52-58).
   - Constants: C unquantified in transcription (exists C? forall?
     depends on K?) — BLOCKED; effectivity of C is not needed for
     M2-as-black-box but its binder scope is part of statement
     identity.

3. NON-VACUITY / ANTI-TRAP CHECKS (paper, vs t03 §1/§2.2 contract)
   - Contract shape match: §1 needs Lambda_L(s) =
     |D_L|^(s/2) Gamma_R(s)^d Gamma_C(s)^(d(t-1)) zeta_L(s),
     FE, xi entire order <=1 (t03.md:14-15). Transcription matches
     iff r1 = nrRealPlaces L = d and r2 = nrComplexPlaces L =
     d(t-1) (t03.md:153-154 test-plan item) and GammaR/GammaC are
     Mathlib's Gammaℝ/Gammaℂ evaluated at s (not a 2s-shifted or
     pi-factor variant). All three: BLOCKED pending source.
   - Discriminant trap: |discr K|^(s/2) — cast path (abs in Z/R,
     then complex power, branch choice) and sign handling for
     discr K < 0 are invisible in transcription. BLOCKED.
   - xi scope trap: transcription indentation leaves ambiguous
     whether `xi 0 != 0 /\ xi 1 != 0` sits inside the `exists xi`
     (contract: yes, same xi; t03.md:55-57) or is ill-scoped
     paraphrase. Nonvanishing is load-bearing for M3.4 residue
     pinning (t03.md:135-138). BLOCKED.
   - Vagueness trap: "(not exponential type lower bound)"
     (t03.md:58) is not a statement; whatever it transcribes must
     be read verbatim before M3.2 Jensen pricing relies on growth.
   - Known gap, not a trap: package states no Lambda'/Lambda, no
     zero counting, no partial fractions (t03.md:71-73); M4 input
     must be derived (Jensen route, t03.md:109-123). Priced in
     ceiling, not a kill clause.
   - Sanity instance: none run (Batch Q M3.4). Paper warning for Q:
     the specified gate cases K=Q (r1=1,r2=0) and K=Q(sqrt5)
     (r1=2,r2=0) both have r2=0, so M3.4 as specified cannot detect
     a GammaC normalisation error — yet r2 = d(t-1) > 0 for L, so
     GammaC is exactly where a factor error would hurt. Recommend
     parent add an r2>0 case (e.g. imaginary quadratic) to the Q
     gate before M4 is written; P06 does not unilaterally expand Q.

4. AXIOMS WHITELIST: BLOCKED fetch-needed. No #print axioms output,
   no sorry/admit grep possible without source. Whitelist when run:
   propext, Classical.choice, Quot.sound exactly (P00 Field 4).

5. PIN DIFF: lead pins Lean v4.33.1 / Mathlib 0df444a (t03.md:60-61)
   vs ours v4.34.1 / d13f23b7 — one minor Lean step, Mathlib delta
   unmeasured. Port risk and build-at-our-pin evidence: BLOCKED.
   LTS pin reportedly v4.33.1 (t03.md:67-68): if confirmed, LTS
   needs no port but still needs closure/licence evidence.

6. LICENCE / CREDIT: BLOCKED fetch-needed. Availability/licence/size
   explicitly unknown in-tree (t03.md:69-70). Licence absent or
   blocking vendoring = FAIL for import regardless of mathematics.

7. IMPORT-CLOSURE SIZE: BLOCKED. No LOC count exists in-tree; kill
   thresholds pre-registered: proof >~20k LOC, or closure pulling
   all Mathlib beyond LTS budget / >7GB elaboration (t03.md:104-105).
   `import Mathlib` + huge heartbeats lead (t03.md:68-69) is a risk
   flag, not a measurement. Single-file extractability: BLOCKED.

8. COMPARATOR MECHANICS: no challenge/solution split known for this
   artefact; BLOCKED fetch-needed with the source. A statement page
   is not a comparator record.

9. ROW KILL CRITERION, APPLIED clause by clause:
   - source unavailable: BLOCKED (absent in-tree; availability at
     source untested — fetch not authorised in Batch P).
   - proof >~20k LOC: BLOCKED (no source to count).
   - import closure exceeds LTS budget: BLOCKED (Field 7).
   - normalisation/nonvanishing mismatch vs contract: not triggered
     on transcription; BLOCKED as a clearance (Field 3 traps).
   Any clause BLOCKED => verdict at best BLOCKED (P00 Field 9). No
   clause triggered => not KILL. Hence BLOCKED, above.

10. CEILING + VENUE: INDIRECT; in-repo deletes M2 + M3-growth from
    Poitou path, M1+M4 remain, delta_paid stays 0; LTS 0 direct
    until single-file/licence/closure evidence exists. Verdict
    BLOCKED fetch-needed (artefact named in Verdict section).

11. SIGN-OFF: No field above was filled by reputation; every entry
    is a pointer, verbatim transcription flagged as such, BLOCKED,
    or FAIL. Auditor: Batch P P06 agent, 2026-12-21.
```

## Standing consequences (unchanged by this row)

- **Bespoke M2 stays killed**: M3.1 is BLOCKED, not dead, so the
  t03 M3.3 verdict stands — specialisation to `L/K_t` does not shrink
  the unit-domain hard part (rank `d·t−1`; t03.md:125-132). Reviving
  bespoke M2 requires M3.1 to actually die (a triggered kill clause
  after fetch), not merely to be unfetched.
- **Tate/adelic M3.5 stays pruned**: whether the package is adelic
  internally is unknown without source; "Prove2Me page notes Tate
  zeta-integral statements consume the package" (t03.md:143) is a
  lead about consumers, not evidence the proof is adelic/paid.
  Prune stands unless fetched source shows otherwise.
- **M3.4 numeric gate is Batch Q** (Q and Q(√5); t03.md:134-140),
  gated on fetch + statement audit first — running numerics against
  an unaudited transcription would test our guess, not their
  package. Add an r2>0 case per Field 3 warning (parent decision).
- **Next step is a fetch slot, not a build**: parent-authorised
  fetch of the named artefact, then re-run this sheet's Fields 1–7
  against source text; only a PASS there promotes M3.1 to Batch R
  port/check (30min/7GB standalone, t03.md:148-152). If fetch shows
  source unavailable / licence blocks / >~20k LOC / closure over
  budget, verdict flips to KILL and bespoke-M2 pricing reopens.

RESULT batchP_P06=0 verdict=BLOCKED delta_paid=0

Friction footer: the kill criterion's "source unavailable" collides
with the Batch P fetch gate — read literally, absence in-tree would
kill every external row before its authorised fetch; resolved by
treating in-tree absence as BLOCKED and reserving that kill clause
for post-fetch unavailability — rule: kill clauses about the source
apply only after the fetch slot they presuppose. The §2.2
transcription is paraphrase-grade (unbound C, ambiguous xi scope,
"(not exponential type lower bound)") yet is the only in-tree
statement record, so the paper audit could check shape but clear
nothing — rule: transcriptions must be labelled verbatim vs
paraphrase at capture time. M3.4's gate cases both have r2=0 and so
cannot test GammaC, the factor L actually exercises — rule: numeric
gates must cover every normalisation factor the target instance
uses, checked on paper before Q runs. Three distinct Prove2Me
artefacts circulate in-tree under one name — rule: dedup and cite by
theorem-page ID, never by platform name. Memory-tight respected:
queue + template + t03 reads, bounded greps, one write; no
git/Lean/heavy/GHA/download.
