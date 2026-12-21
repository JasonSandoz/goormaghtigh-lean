# Batch P P10 — Quasi-RH θ=31/32 explicit formula (t25 M3, statement half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Sources:
`drafts/swarm97_theories_batch_p.md` P10 row; `drafts/theories/t25.md`
Moonshot 3 (lines 110–141) + header lead (lines 25–28, 38);
`drafts/batchP_P00_comparator.md` template. Every AxiomMath claim
below is a **lead**, not a fact: no AxiomMath source, statement file,
licence, or pin file is in-tree (grep for `DedekindZetaZeroFree` /
`AxiomMath` hits only theory/queue `.md` leads, no `.lean`).

## Verdict

Kill criterion, quoted verbatim from the P10 row:

> Kill on statement/pin/licence failure here; kill in Q if margin
> still negative at B0=10^8 or archimedean cost eats the exponent gain.

**Verdict: BLOCKED fetch-needed** (not KILL, not PASS). No clause is
triggered on evidence, because no clause can be tested: the statement
artefact is not in-tree and Batch P forbids fetching. Equally, no
clause passes — a lead paraphrase (`ζ_K(s)≠0` for `Re s>31/32`, t25:112–114)
is exactly the reputation-fill P00 Field 0 auto-FAILs. The Q-half
(margin at B0=10^8, archimedean cost) is untouched here by design;
t25's own ordering (pricing script first, audit only if margin >+2 at
B0≤10^7, t25:127–134) and swarm97's ("pricing … must precede any
import talk") agree that import talk before Q pricing is premature
even if this sheet later passes.

Exact artefact needed (parent-authorised fetch slot, not Batch P):
`AxiomMath/DedekindZetaZeroFree` at a named commit — specifically
(1) the file declaring the zero-free theorem (full signature),
(2) `lean-toolchain` + lake manifest (Lean/Mathlib pins),
(3) `LICENSE` (+ vendor-tree licence if closure enters it),
(4) `#print axioms` / comparator record for that theorem,
(5) module list sufficient to recount the ~1.3M-line closure lead.

## Ceiling / venue

**PAY (possible, unpriced), in-repo only; LTS 0 direct.** If the
statement is genuine and Q pricing closes: damping `b=θ−1/2=15/32`,
`F=f/cosh(bx)`, prime weight `~log Q / Q^{31/32}` vs unconditional
`Q^{-1}` / GRH `Q^{-1/2}` (t25:116–122) could pay delta at t17–t19 —
the wall no other Batch P row except P01 (in-repo) / P03 touches.
Exponent gain over unconditional is only 1/32; t17 deficit is 18.35
incl-S at B0=10^6 (t25:123), so PAY is contingent on Q margin, not on
this sheet. Consumption still needs an explicit-formula bridge
M4_θ (general b) that does not exist in-tree (t25:135–138).
LTS: ~5,528 files / 1.3M lines lead closure (t25:132–133) is not
single-file submittable; LTS ceiling 0 direct regardless of PASS.
`delta_paid` stays 0 until composed and checked in our tree.

## P00 statement-audit sheet (filled to evidence, rest BLOCKED)

0. **Evidence rule.** Evidence inventory: swarm97 P10 row;
   t25:25–28, 38, 110–141; P00 template; one in-tree grep (above).
   No external file read. All fields below are pointer / BLOCKED /
   lead-flagged; none reputation-filled.
1. **Statement identity.** BLOCKED fetch-needed: theorem file +
   commit (artefact 1). Lead paraphrase only: `zeta_K(s) != 0` for
   `Re s > 31/32`, every K, "anchored on Mathlib `dedekindZeta`",
   plus Hecke L corollary (t25:112–114). Unverified: that ζ_K is
   Mathlib `NumberField.dedekindZeta` (not a custom continuation —
   note Mathlib's is a priori only the Re s>1 object, so *which*
   function is claimed zero-free on 31/32<Re s≤1, and via what
   continuation definition, is the first identity question); definition
   closure entirely unlisted.
2. **Quantifier/hypothesis inventory.** BLOCKED. Lead says "every K"
   (t25:113) — must verify coverage of our actual objects: not just
   K_t (t17/t18/C19, r1=1, deg 33–37) but L, the unramified elementary
   2-extension whose zeta the BDDF gate consumes, degrees d·n up to
   1024·37 (same coverage trap as P01). Hidden-hypothesis screen is
   the crux: a *uniform* strip Re s>31/32 for every number field is
   vastly beyond classical unconditional zero-free regions
   (discriminant/height-dependent, width ~1/log), so any smuggled
   restriction — |Im s| bound, discriminant bound, signature/degree
   restriction, GRH-for-something hypothesis, effectiveness constant
   depending on K — collapses the PAY ceiling. Each must be read off
   the signature, not assumed absent.
3. **Non-vacuity / anti-trap.** BLOCKED. Traps named for the fetch
   audit: (a) antecedent unsatisfiable / K-range empty at our
   signature; (b) zero-free stated only where ζ_K is *defined* by a
   custom extension that could be artificially zero-free;
   (c) `31/32` applying to a normalised/shifted variable;
   (d) sanity instance K=ℚ must recover ζ(s)≠0 for Re s>31/32 —
   itself a quasi-RH-strength claim, so failure/success there is
   diagnostic either way.
4. **Axioms whitelist.** BLOCKED fetch-needed: `#print axioms`
   record (artefact 4). "Standard axioms only" is a lead (t25:26–27),
   not evidence. Whitelist: propext / Classical.choice / Quot.sound;
   sorryAx or native_decide = FAIL. No grep run (nothing in-tree).
5. **Pin diff.** BLOCKED fetch-needed: toolchain + manifest
   (artefact 2) vs ours Lean v4.34.1 / Mathlib d13f23b7. Lead warning
   already in t25:133–134: version may not be 4.34.1 (sibling repo
   used 4.36.0) — pin drift is a live kill clause, not a formality.
   No build-at-pin evidence exists; building is Batch R, gated on
   PASS here *and* Q margin.
6. **Licence/credit.** BLOCKED fetch-needed: `LICENSE` (artefact 3).
   Apache-2.0 is reported for the parent repo in t25 M4 context
   (t25:154–156) with vendor licence to verify separately — lead
   only, and credits required. Absent/unclear licence = FAIL for
   import regardless of maths.
7. **Import-closure size.** BLOCKED (recount or nothing): lead
   ~5,528 files / 1.3M lines (t25:132–133; swarm97 "~1.3M-line closure
   lead"). Single-file extractability unknown; on the lead numbers,
   in-repo closure build is a major Batch R cost and LTS is 0.
8. **Comparator mechanics.** BLOCKED: no challenge/solution split
   or comparator record in-tree; if one exists upstream it is part
   of artefact 4. Reminder per P00: comparator pass ≠ statement
   fidelity (Fields 1–3 are that audit).
9. **Kill criterion applied.** Statement clause: BLOCKED (Field 1–3).
   Pin clause: BLOCKED, adverse lead noted (Field 5). Licence
   clause: BLOCKED (Field 6). Q clauses (margin <0 at B0=10^8;
   archimedean cost eats gain): not in this half, pre-registered
   for Batch Q with actual prime sums, θ∈{31/32,7/8,11/12},
   B0 grid to 10^8, f_cos + plateau (t25:127–130). Per P00 Field 9,
   any clause BLOCKED ⇒ verdict at best BLOCKED. Hence BLOCKED.
10. **Ceiling + venue.** PAY-possible in-repo t17–t19 (contingent
    Q margin + M4_θ bridge + statement PASS); LTS 0 direct.
    Verdict BLOCKED fetch-needed (artefact list above).
11. **Sign-off.** No field filled by reputation; every entry is a
    pointer, lead-flagged paraphrase, or BLOCKED. Next steps in
    order: (i) Batch Q pricing (no fetch needed, kills cheaply);
    (ii) only if margin >+2 at B0≤10^7, parent-authorised fetch of
    artefacts 1–5 and re-run of this sheet; (iii) Batch R closure
    build only after both. Do not staff import work before (i).

RESULT batchP_P10=0 verdict=BLOCKED delta_paid=0

Friction footer: the row is labelled "statement half" but the
statement is not in-tree, so the honest output is a BLOCKED sheet,
not an audit — rule: Batch P rows whose artefact is external should
be dispatched fetch-first or explicitly as BLOCKED-sheet rows, so a
wave slot is not spent rediscovering the fetch gate. Ordering tension
between t25 (price first, audit second) and swarm97 P10 (audit row
in wave P1, pricing in Q) resolved by sequencing both gates before
import talk — rule: when sources disagree on gate order, take the
conjunction, not either alone. Memory-tight respected: two file
reads, two bounded greps, one write; no git/Lean/heavy/GHA/download.
