# Batch P P07 — TauCeti dual audit (t01-C analytic + t14 M14.1 Selmer)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. TauCeti is a
December-2026 external **lead**, not a fact. One audit, two consumers,
two verdict lines (dedup rule, `drafts/swarm97_theories_batch_p.md`
P07 row). Template: `drafts/batchP_P00_comparator.md`. Pins ours:
Lean v4.34.1, Mathlib d13f23b7 (quoted from Batch P queue, P00
friction note applies).

## Verdicts

Kill criterion, quoted verbatim from the P07 row:

> Kill analytic half on signature mismatch / no build evidence at pin.
> Kill Selmer half if pin incompatible or card formula needs
> uncertifiable S-unit rank; ambient check must reproduce
> ambientDim=47 exactly in Batch R or B1 bookkeeping is buggy.

- **Analytic half (t01-C): BLOCKED fetch-needed** — not KILL. No
  TauCeti source is in-tree (no `TauCeti/`, `tauceti/`, or `vendor/`
  directory; `tauceti` grep hits only `drafts/theories/*.md`,
  `theories-h2.md`, `research-record.md`, swarm96/97 drafts — zero
  `.lean` files), so neither signature identity nor build-at-pin
  evidence can be filled except by reputation, which P00 Field 0
  auto-FAILs. Absence of evidence is the fetch gate, not a signature
  mismatch: no clause of the kill criterion is *triggered*, both are
  *undecidable* in-tree.
  `BLOCKED fetch-needed: TauCeti DedekindZeta/Unfolding.lean +
  Hadamard/zero-sum modules at commit
  74aafcdebd82f9f99b0a42ce579b25e827e5b4ec (t01.md:102), with
  lean-toolchain + lake-manifest (Mathlib rev) + licence file.`
- **Selmer half (t14 M14.1): BLOCKED fetch-needed** — not KILL, same
  reason. Pin compatibility, sorry/axiom status, deg f=3 usage,
  `v_p(disc)≤1` hypothesis shape, and card-formula S-unit-rank input
  all live in source we do not have; t14.md:163 itself lists this
  fetch as cheap test 1, not yet run.
  `BLOCKED fetch-needed: TauCeti
  RingTheory/DedekindDomain/SInteger/SelmerGroup/Basic.lean +
  SelmerGroup/Card.lean + Stoll selmerGroupA port module(s) at a
  pinned rev, with lean-toolchain + lake-manifest + licence file.`

A BLOCKED here is "survives to a parent-authorised fetch slot", never
delta payment and never a PASS.

## Ceiling / venue

**INDIRECT, both halves, neither pays delta** (P07 row, verbatim
ceiling): "M2+M3 transplant (t01) and B1/B2/B3 Selmer bridge (t14,
prior ~70% with M14.4); neither pays delta."

- In-repo: analytic half would collapse Poitou M2 (Hecke theta) + M3
  (Hadamard) to import+glue, leaving M1+M4 (t01.md:152-157); Selmer
  half discharges B1's algebraic core modulo S-unit/class-group input
  = the delta_class/GRH budget, honestly labelled (t14.md:93-102),
  LOC guess 1.5–3k vendored/minimised + 500 glue (t14.md:103-104).
  delta_paid stays 0 until composed and checked in our tree.
- LTS: 0 direct for both. LTS is single-file/no-external-imports, so
  consumption = vendor a minimised copy after licence/pin audit
  (t14.md:49-53); no single-file extractability evidence exists yet
  (P00 Field 7 = BLOCKED). Ceiling without venue is a sheet defect.

## P00 sheet, analytic half (t01-C)

Evidence inventory: `drafts/swarm97_theories_batch_p.md` P07 row;
`drafts/batchP_P00_comparator.md`; `drafts/theories/t01.md:86-113,
152-157,184,202`; `drafts/theories/t03.md:14` (our Lambda convention).
No TauCeti file read — none in-tree.

1. **Statement identity vs Mathlib anchor: BLOCKED.** Lead text only:
   "integral = Gamma_R(s)^r1 Gamma_R(2s)^r2 sum |N(a)|^-s, Re s>1"
   (t01.md:90), `mellinKernelFEPair`, Hadamard
   `OrderLE.exists_eq_cexp_mul_divisorProductOne` (t01.md:91-96).
   No verbatim signature, no definition closure (custom Gamma_R?
   custom zeta? — unlisted definition = BLOCKED per P00 Field 1),
   no anchor check vs Mathlib `NumberField.dedekindZeta`.
2. **Quantifier/hypothesis inventory: BLOCKED.** (r1,r2) generality,
   Re s>1 vs continuation, and coverage of our K_t (r1=1) are all
   lead-level. Internal contradiction in the lead itself: Dedekind/
   Hecke genus-one factorisation is "stated as remaining milestone in
   one PR, included in another (40548…) — verify which"
   (t01.md:94-96). If the milestone has not landed, t01-C's own kill
   clause ("Dedekind instance missing", t01.md:156-157) triggers —
   decidable only from source.
3. **Non-vacuity / trap screen: one trap pre-priced on paper.**
   Signature trap named in P07 scope: Gamma_R(2s)^r2 (lead,
   t01.md:90) vs our Gamma_C convention,
   `Lambda_L(s) = |D_L|^(s/2) Gamma_R(s)^d Gamma_C(s)^(d(t-1))
   zeta_L(s)` (t03.md:14). Hand check: with the standard
   Gamma_R(s)=π^(−s/2)Γ(s/2), Gamma_C(s)=2(2π)^(−s)Γ(s), one has
   Gamma_C(s)=2^(1−s)·Gamma_R(2s) — the two conventions differ by an
   explicit elementary factor 2^((1−s)r2), absorbable in the
   completed-zeta normalisation, *provided* TauCeti's Gamma_R is the
   standard one. That proviso is exactly Field 1's definition
   closure: BLOCKED, not assumed. So: no mismatch is visible at
   lead level, and none can be excluded either.
4. **Axioms whitelist: BLOCKED fetch-needed** (source above). No
   `#print axioms`, no sorry grep run or claimable.
5. **Pin diff: BLOCKED.** Their Lean/Mathlib rev unknown in-tree;
   build-at-our-pin evidence absent — t01.md:155,202 list "build
   TauCeti at our pin (heavy, parent dispatch)" / "TauCeti build
   probe at pin d13f23b7, K12 instance" as future work. This is the
   "no build evidence at pin" clause: undecidable, not triggered —
   Batch R owns the build, gated on fetch + statement PASS.
6. **Licence/credit: BLOCKED.** No licence file in-tree for TauCeti
   analytic modules. (Apache-2.0 at t14.md:59 is *Stoll's*
   EllipticCurves, rev 3bfe124 — do not transfer it to TauCeti.)
7. **Import-closure size: BLOCKED.** No LOC count possible; headline
   counts would be leads (P00 Field 7).
8. **Comparator mechanics: N/A** — no challenge/solution split cited.
9. **Kill criterion applied:** signature mismatch — BLOCKED (Field
   1/3); no build evidence at pin — BLOCKED (Field 5). No clause
   triggered ⇒ not KILL; clauses BLOCKED ⇒ at best BLOCKED, never
   PASS (P00 Field 9).

## P00 sheet, Selmer half (t14 M14.1)

Evidence inventory: `drafts/theories/t14.md:35-104,156-186`;
P07 row; P00 template. In-tree anchors that *are* evidence:
K_14 degree 27, exported ambientDim=47, localRows=47, rank(M)=41
(t14.md:5); index 8192=2^13 (t14.md:167); unit rank 13, |S_fin|=7
(t14.md:171-173).

1. **Statement identity: BLOCKED.** Lead text only: exact sequence
   `1 → O_S(K)ˣ/(O_S(K)ˣ)ⁿ → K⟮S,n⟯ → Cl_S(R)[n] → 1` and card
   formula `#K⟮S,n⟯ = (O_Sˣ : (O_Sˣ)ⁿ) * #Cl_S[n]`, n=2 case
   `#K⟮∅,2⟯ = 2^(r+1) * #Cl(R)[2]` (t14.md:42-53). Mathlib anchor
   exists in-tree as a definition with TODO exact sequence
   (`Mathlib.RingTheory.DedekindDomain.SelmerGroup`, t14.md:36-40),
   but whether TauCeti's `K⟮S,n⟯`/`Cl_S` are defeq to Mathlib's /
   our `Cl_K[2]` bookkeeping is unverifiable without source.
   Known accounting trap, named: "S primes split free in BDDF
   quotient — same accounting must be reused, no double-count"
   (t14.md:103-104).
2. **Quantifier/hypothesis inventory: BLOCKED, two named traps.**
   (a) deg f=3: Stoll/TauCeti `selmerGroupA` is for cubic f; ours is
   deg 27, "Nobody has done deg f > 3 / genus > 1" (t14.md:54-64).
   Where deg=3 is used (definition vs proof vs card bound) is a
   source question (t14.md:166-168, cheap test 2). (b) `v_p(disc f)
   ≤ 1` for S=∅ "fails at t14 (index 8192=2^13)"; whether the
   nonempty-S version covers S={2,3,487,…} is unconfirmed
   (t14.md:167-168). If the hypothesis is baked into the definition
   rather than the S choice, M14.1 generalisation cost re-prices.
3. **Non-vacuity / sanity instance: pre-registered, Batch R.**
   Ambient check must reproduce ambientDim=47 exactly from t14
   inputs (unit rank 13, |S_fin|=7 with splitting types, Cl_S[2]
   GRH-trivial); mismatch = B1 bookkeeping bug (t14.md:171-173;
   P07 kill criterion). Not run here — it needs the card formula's
   exact S-unit-rank input shape (Field 2), i.e. the fetch.
4. **Axioms whitelist: BLOCKED fetch-needed.** sorry/axiom grep is
   t14 cheap test 1 (t14.md:163-165), not run; no claim made.
5. **Pin diff: BLOCKED.** "TauCeti pin drift vs Mathlib d13f23b7"
   is the named risk (t14.md:103); their rev is not in-tree.
   Pin-incompatible clause of the kill criterion: undecidable.
6. **Licence/credit: BLOCKED.** "vendor a minimised copy
   (licence/pin audit owed)" (t14.md:52-53); Stoll Apache-2.0
   (t14.md:59) covers the upstream project, not TauCeti's port.
7. **Import-closure size: BLOCKED** (transitive-import LOC is part
   of t14 cheap test 1). The 1.5–3k+500 figure is a guess
   (t14.md:104), labelled as such.
8. **Comparator mechanics: N/A.**
9. **Kill criterion applied:** pin incompatible — BLOCKED (Field
   5); card formula needs uncertifiable S-unit rank — BLOCKED
   (Fields 1–3; note the input we *can* certify is bounded: B1
   payoff is explicitly "modulo (a) S-unit generators + class group
   input = exactly delta_class/GRH budget" t14.md:100-101, so the
   kill triggers only if the formula needs rank input beyond that
   budget — source decides); ambientDim=47 — Batch R gate,
   pre-registered. No clause triggered ⇒ not KILL; BLOCKED ⇒ never
   PASS.

## What unblocks this row (parent-authorised, in order)

1. Fetch slot: the two exact artefacts named in the verdicts, at
   pinned revs, with toolchain/manifest/licence. One fetch serves
   both halves (dedup by artefact).
2. Re-run this sheet Fields 1–7 from source (paper/grep, still
   Batch P cost): signature + definition closure, Dedekind-instance
   landed-or-milestone, deg=3 usage sites, `v_p(disc)≤1` shape,
   card-formula S-unit input, sorry/axiom grep, pin diff, licence.
3. Only on statement PASS: Batch R build-at-pin probe (analytic,
   K12 instance, t01.md:202) and ambientDim=47 reproduction
   (Selmer). P14 (in-repo Stoll generalisation audit) is independent
   and need not wait.

RESULT batchP_P07=0 verdict=BLOCKED analytic=BLOCKED_fetch-needed selmer=BLOCKED_fetch-needed delta_paid=0

Friction footer: both consumers' theory files already contained the
correct cheap-test list (t01.md:202, t14.md:163-173) but phrased as
"fetch/build" without the fetch gate, so a P agent could drift into
downloading — rule: theory-file cheap tests that name an external
artefact inherit the Batch P fetch gate verbatim, `BLOCKED
fetch-needed: <exact artefact>`, no implied authorisation. The
Gamma_R(2s) vs Gamma_C trap was priceable by hand (factor
2^((1−s)r2)) but only conditional on TauCeti's Gamma_R being standard
— rule: hand-priced convention conversions are recorded as
conditional, with the definition-closure field left BLOCKED, never
promoted to signature PASS. Stoll's Apache-2.0 sits one paragraph
from the TauCeti licence gap and invites transfer — rule: licence
evidence is per-artefact; upstream licence ≠ port licence. Memory-
tight respected: two bounded greps, two bounded seds, one write; no
git/Lean/heavy/GHA/download.
