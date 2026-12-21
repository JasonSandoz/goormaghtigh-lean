# Batch P P05 — Mine ERH closure for M2–M4 (t18 MS18.2)

Light/grep only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim is a **lead**, not a fact, until statement + pin + axioms +
licence audit passes in our tree (P00 sheet,
`drafts/batchP_P00_comparator.md`). Sources:
`drafts/swarm97_theories_batch_p.md` P05 row; `drafts/theories/t18.md`
MS18.2; cross-pointers `drafts/theories/t17.md` §1.1,
`drafts/theories/t25.md` Moonshot 1 (same artefact, deduped — ERH
statement audit itself is P01, not re-staffed here).

## Verdict

Kill criterion, quoted verbatim from the P05 row:

> Kill mining variant if closure is a sealed monolith with no reusable
> intermediate theorems exported.

**Verdict: BLOCKED fetch-needed** — neither PASS nor KILL is
evidencable in-tree. The ERH closure is not in this repo: no
`ExtendedRiemannHypothesis/` directory, no `OAI/`/`vendor/` tree at
repo root (bounded `ls`/`find` this run), and the only OAI material
present is the previously vendored spectral adapter/bridge files
(`h2_spectral_*.lean`), which are not the ERH closure. Per the Batch P
fetch gate and P00 Field 0, absence of the artefact is BLOCKED, never
a reputation-filled PASS, and equally not a KILL: "sealed monolith"
is a property of the closure's exported lemma surface, which cannot
be inspected until the closure is fetched. Fetching is a separate
parent-authorised slot, not implied by Batch P; no download was made.

`BLOCKED fetch-needed: openai/math ERH closure at lead commit
0a7d702ba75d (t17.md:35), path
lean/OAI/NumberTheory/ExtendedRiemannHypothesis/ (t25.md:47) plus its
transitive import closure (lead: 1,081 modules / 199,784 lines,
t18.md §1), with lean/docs/384.md scope note; pins to verify on
arrival: Lean v4.34.1, Mathlib d13f23b7 (lead: exactly our pins).`

Note the pin/commit numbers above are leads quoted from t17/t18/t25,
not verified against any fetched file this run (P00 Field 5 discipline).

## Grep inventory (the P05 deliverable, pre-registered)

What M2–M4 need, and the exact inventory to run the moment the
closure lands. LOC are the from-scratch prices mining would delete
(t18.md:16; t17.md §0): M2 Hecke theta 2.2–3k, M3 Hadamard 1.6–2.2k,
M4 contour/Parseval 1.1–1.6k, inside Poitou 10–13.5k total.

| Ingredient (consumer) | Grep terms (t18 MS18.2 list + P05 row) | In-tree evidence now | Status |
|---|---|---|---|
| Theta series / Poisson summation on lattices (M2) | `theta`, `Poisson`, `WeakFEPair` | none from ERH closure; only our own `drafts/M2_HeckeTheta.lean` stub and interpolation-`theta` in `drafts/PoitouBDDFCert.lean:341` (unrelated) | BLOCKED fetch-needed (above) |
| Analytic continuation + functional equation of completed zeta (M2/M3 boundary) | `functionalEquation`, `completedZeta`, `residue` | Mathlib gap noted t18.md §6: completed `Lambda_L`, general-L FE, Hadamard order-1 all absent at pin — precisely M1–M3 | BLOCKED fetch-needed |
| Hadamard factorisation / zero counting (M3) | `Hadamard`, `explicit`, zero-count terms | none in-tree | BLOCKED fetch-needed |
| Log-derivative / prime-ideal sum identities (M3→M4 explicit formula) | `logDeriv`, `primeIdeal`, `explicit` | none in-tree from closure | BLOCKED fetch-needed |
| Contour / Parseval assembly (M4) | `contour`, `Parseval` | none in-tree from closure | BLOCKED fetch-needed |

Inventory protocol on fetch (names only, no build — Batch R owns any
build, gated on P01 PASS): for each hit record module path + lemma
name + verbatim signature; classify exported-and-reusable vs
`private`/proof-internal vs statement-about-custom-definitions
(P00 Fields 1–2); a hit counts toward mining only if its statement
anchors to Mathlib objects (`NumberField.dedekindZeta` etc.), not
closure-private definitions. Kill then applies exactly as quoted:
zero reusable intermediates across all five rows ⇒ KILL mining
variant (P01 import itself unaffected). Pre-registered risk making
KILL a live outcome, not a formality: t18 MS18.2 notes the closure
may prove zeros-on-line by a Stepanov-style multiplicity route with
no continuation/FE/log-derivative lemmas exposed at all.

## Ceiling / venue

**INDIRECT, in-repo only; LTS 0 direct.** If ingredients exist and are
reusable, Poitou drops from 10–13.5k LOC toward assembly + M5/M6 gate
(t18 MS18.2 payoff; P05 row ceiling) — it pays no delta alone: M1
(P04/P09) and the explicit-formula assembly remain, and
`delta_paid` stays 0 until composed and checked in our tree. LTS:
a ~200k-line external closure is not single-file submittable; LTS
value would require extraction/minimisation of the exact lemmas
consumed, priced separately, never assumed. Conversely if P01 lands,
ERH-as-theorem may moot much of M2–M4 for t17/t18/C19 anyway (R6
evaporates in-repo) — mining's residual value is then the
unconditional explicit-formula route for the remaining t, which is
why P05 is INDIRECT insurance, not on the t17–19 critical path.
Jason decisions untouched: R6, R4/caps, LTS two-tier.

## RESULT / friction

RESULT batchP_P05=0 verdict=BLOCKED delta_paid=0

Friction footer: the row's decisive test (grep the closure) and its
fetch gate collide — the artefact the grep needs is exactly what
Batch P forbids fetching, so the honest output is a pre-registered
inventory + exact BLOCKED artefact, not a verdict on reusability;
rule: when a P row's evidence lives outside the tree, the deliverable
is the grep protocol frozen verbatim (terms, classification, kill
trigger) so the fetch slot executes without re-derivation. Commit/
path/pin leads had to be assembled from three theory files (t17
commit, t25 path, t18 size) with no single canonical pointer — rule:
deduped artefacts get one canonical lead block (repo, commit, path,
pins) cited by every consuming row. Memory-tight respected: two
queue/template reads, bounded greps/seds, one write; no
git/Lean/heavy/GHA/download.
