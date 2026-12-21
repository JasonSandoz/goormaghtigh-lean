# theories-h2.md

Ranked moonshots 2026-12-21. delta_paid=0 closes=0 all. External claims leads until statement/axioms/pin audit.

## Rank order
1. t17
2. t25
3. t18
4. t01
5. t03
6. t23
7. t04
8. t21
9. t14
10. t02
11. t20
12. t05
13. t06
14. t11
15. t24
16. t12
17. t16
18. t10
19. t19
20. t13
21. t22
22. t07
23. t08
24. t15
25. t09

---

# Rank t17

# Theory 17 — AI Lean proofs by major labs / GitHub: import, mine, or mimic

Date: 2026-12-21. Scope: moonshot research only; no git, no heavy run.
Status labels: every external claim below is a lead, not settled fact,
until its statement file + axioms + pinned build are audited in-tree.
Repo pins that matter: Lean v4.34.1, Mathlib d13f23b7, OAI spectral
modules already imported from openai/math d8a83e95f278.

## 0. H2 blockers this theory must move

1. delta_class / GRH: t9 paid (certify=1), t12 BDDF numeric closes,
   t10/t11/C13 pairing done, t14-t16 feasible, t17/t18/C19 BDDF dead
   (deficits 18-29); targeted GRH(zeta_L) gate verified numeric
   margins +63/+26/+81 at B0=2000, ~300 witnesses/field, conditional.
2. Poitou-in-Lean core: honest 10-13.5k LOC (M1 Hilbert reciprocity
   4.2-5.5k, M2 Hecke theta 2.2-3k, M3 Hadamard 1.6-2.2k,
   M4 contour/Parseval 1.1-1.6k, M5/M6 gate/checker ~1k).
   PoitouBDDFCert.lean (656 lines) already Lean-PASS behind a
   conditional Prop boundary.
3. Coleman true-annihilator fusion: interface files written,
   discharge instances t7/t8/C13 owed; formal-log route 2.8-3.8k LOC.
4. LTS packaging: single file, no external imports, standard axioms,
   CI 30min/7GB. Any imported library proof is in-repo progress,
   NOT LTS progress, unless it can be distilled into the single file.

## 1. What the labs actually shipped (leads, with audit status)

### 1.1 OpenAI openai/math — ERH / abc / Beal / spectral (Dec 2026)

- ERH family 384: Lean scope note claims, for every number field K,
  every zero of zeta_K in 0<Re s<1 has Re s=1/2, plus RH, GRH for
  primitive Dirichlet characters, and Hecke/Artin L-function
  continuation + zero location (finite Euler factors omittable).
  Source: https://github.com/openai/math/blob/main/lean/docs/384.md
- Independent check (Sutherland, MIT): source commit 0a7d702ba75d,
  Lean v4.34.1, Mathlib d13f23b7 — EXACTLY our pins. Solution closure
  1,081 modules / 199,784 lines; sandboxed build pass, leanchecker
  and lean4lean replay 2008/2008, standard axioms only.
  Caveat stated by checker: statements are OpenAI challenge files;
  statement fidelity is a separate question.
  Source: https://math.mit.edu/~drew/erh/
- abc (family 383) and Schanuel, Beal (family 385, spectral height
  already used by us) shipped same week with Comparator challenges.
  abc/Schanuel independent replay status weaker than ERH at last
  report; treat as unaudited.
- Process: ~748 manuscripts, ~42% formalized, review status
  `unchecked` in formalization.yaml. Comparator guarantees:
  same statement as challenge, whitelisted axioms, kernel accept.
  It does not guarantee the challenge statement means the theorem.

### 1.2 Anthropic / Alpoge Claude proofs (Nov-Dec 2026)

- RH/GRH Lean proof attributed to Alpoge working with Claude,
  reported confirmed by Lean/Mathlib communities 2026-11-21;
  Dec 7 abc statements, Dec 12 proofs, Sutherland checked all 41
  statements by Dec 16. Scale reported 17.4M lines for RH/GRH —
  two orders above OpenAI ERH closure. Audit status: statement
  provenance less clean than OpenAI Comparator setup.

### 1.3 Google DeepMind — AlphaProof / AlphaProof Nexus / Formal Conjectures

- AlphaProof IMO 2024 silver, Gemini IMO 2025 gold, AlphaProof
  Nature Nov 2025. AlphaProof Nexus (2026): agentic formal proof
  search, reported 9/353 Erdos problems + 44/492 OEIS conjectures
  Lean-checked. Formal Conjectures repo supplies challenge
  statements OpenAI ERH/abc adapted from.
- Transferable asset is not a theorem; it is the loop: LLM draft ->
  Lean compile -> error feedback -> lemma decomposition, plus
  challenge-file discipline.

### 1.4 Harmonic Aristotle, ByteDance Seed-Prover, DeepSeek/Godel/Kimina

- Aristotle: IMO 2025 gold-equivalent, all Lean-verified; with
  GPT-5.2 Pro informal argument, Erdos #728 resolved Jan 2026
  (arXiv:2601.07421), Tao acknowledged; later note: methods close
  to Pomerance 2014. Erdos #124 was the weaker variant — canonical
  statement-fidelity failure.
- Seed-Prover (ByteDance): lemma-style whole-proof, iterative Lean
  feedback + self-summarization, IMO 2025 gold formal solutions;
  open repo. Godel-Prover-V2 (Princeton), DeepSeek-Prover-V2,
  Kimina-Prover: open-source Lean provers, benchmark-strong,
  competition/undergraduate level, not research-library level.
- Math Inc Gauss: strong Prime Number Theorem formalized in Lean
  Sep 2025 (Tao/Kontorovich challenge), repo math-inc/strongpnt.
  Analytic infrastructure, human-expert-assisted autoformalization.

### 1.5 Axiom Math — Stacks Project + CFSG + Faltings in Lean

- AxiomMath/Stacks: Lean formalization of Stacks Project, reported
  ~16M lines / ~64k modules, no sorry/native_decide, standard
  axioms, StacksCore (human-reviewed) vs StacksFrontier
  (AI-written, kernel-checked, unreviewed). Toolchain reported
  v4.34.0-rc2 at release, README now v4.37.0 — pin mismatch with us.
  Source: https://github.com/AxiomMath/Stacks
- CFSG formalized Oct 2026; Faltings theorem reported formalized
  Nov 2026 on Stacks library. Faltings = finiteness of rational
  points, ineffective: does not determine C_t(Q).

### 1.6 Community verification stack

- Comparator (Lean devs): challenge/solution split, axiom whitelist,
  kernel replay, optional paranoid multi-kernel. Independent
  checkers leanchecker / lean4lean / nanoda etc after summer-2026
  kernel-bug scares.
- Lesson repeated everywhere: kernel accept != statement fidelity.
  Erdős #124 weaker variant, Hodge statement 10k-line definition
  closure, CFSG statement ~5,600 crucial lines in Tau Ceti.

## 2. Moonshots, ranked

### M17.1 IMPORT ERH: discharge R6 hypothesis, kill delta t17-t19 in-repo

Claim: if openai/math ERH closure builds at our pins (Sutherland
says it does: v4.34.1 + Mathlib d13f23b7), then GRH(zeta_L) for the
putative unramified L/K_t is a theorem, not a hypothesis. Our
verified GRH gate (margins +63/+26/+81, B0=2000) then pays
delta_class(t17,t18,C19) <= B_t unconditionally IN-REPO, provided
the GRH explicit-formula branch (M4 with F=f) and M1 Kummer
existence are formalized. ERH does not remove M1/M4; it removes
the conditional label and the Jason R6 decision.

Stronger variant: mine ERH closure for reusable infrastructure —
Dedekind zeta continuation, functional equation, theta/Poisson,
Hadamard, log-derivative bounds — i.e. M2+M3 and part of M4 may
already exist inside the 1,081 modules, in our exact Mathlib pin.
That could cut Poitou core from 10-13.5k LOC to M1+M4-residue+M5/M6.

Even stronger: Bach bound under (now proved) GRH: Cl_K generated
by prime ideals of norm <= 12 (ln|D_K|)^2. ln|D_K| ~165/178/190
for t17/t18/C19 gives bounds ~327k/380k/433k — finite, shardable.
A Lean-checkable generation certificate (prime ideals + principal
relations + rank) could certify delta directly, bypassing BDDF
explicit formula entirely for t17-t19. Certificate size is the
question, not feasibility of the bound.

Kill tests (cheap, in order):
1. Fetch docs/384.md + Comparator challenge at pinned commit;
   read ExtendedRiemannHypothesis definition closure line by line.
   Kill if zeta_K definition does not agree with Mathlib
   NumberField.dedekindZeta on Re s>1, or zero quantifier is
   vacuous/weakened.
2. Grep ERH closure module names for: theta, poisson, hadamard,
   explicit, logDerivative, primeIdeal, chebotarev, classGroup.
   Kill the mining variant if closure is a sealed monolith with
   no reusable intermediate theorems exported.
3. Price Bach certificate: count prime ideals norm<=433k in K_19
   (GP, degree 37) and relation matrix rank needed. Kill if
   witness count >~500k (Lean CI ceiling) — GRH-gate route with
   ~300 witnesses then dominates anyway.
LTS impact: zero directly (199,784 lines cannot enter single
file). In-repo unconditional % up; LTS % unchanged. Must not be
reported as LTS progress.

### M17.2 IMPORT abc: effective Goormaghtigh via explicit abc

Hexagon reduction claims Baker explicit abc excludes 9 of 17
residual pairs; Pham spectral reduces m=3 to n in {6,8,10,12,14}.
If OpenAI abc Lean proof (family 383) is Comparator-clean and
effective (primitive-recursive abc claimed), H2 might follow from
abc + finite check, bypassing Selmer/Coleman/Poitou entirely
in-repo. Kill test: read abc challenge statement; kill if
constants are ineffective/noncomputable, if statement is
asymptotic-only, or if independent replay has not passed.
Expected outcome: probably kill (effectivity + audit), but the
test is one afternoon and payoff is total. LTS impact zero.

### M17.3 MINE Stacks/Axiom for Coleman theory fields

StacksFrontier may contain: formal groups, differentials on
curves, Jacobian/abelian variety basics, Riemann-Roch, formal
completion — exactly B2/C1 theory fields we are hand-building
(2.8-3.8k LOC). Moonshot: extract the minimal tag closure for
formal-group log + Strassmann gate, port to v4.34.1 pin.
Kill tests: (1) tag search for formal group / differentials /
Jacobian; kill if tags absent or Frontier-only with incompatible
definitions. (2) Toolchain delta v4.37 vs v4.34.1: count breaking
Mathlib renames in extracted closure; kill if port >~1k LOC of
mechanical fixes. LTS impact: negative if imported; positive
only as a specification to re-prove distilled lemmas against.

### M17.4 MIMIC Nexus/Aristotle loop for discharge instances

Our bottleneck is no longer ideas; it is discharge: Coleman
instances t7/t8/C13, Poitou M1-M4 lemmas, assembly wiring.
AlphaProof Nexus / Aristotle / Seed-Prover pattern: informal
sketch -> Lean draft -> compiler feedback -> AST lemma
decomposition -> recurse, with hammer pre-pass (grind/ring/omega/
linarith/simp/norm_num/decide/aesop) before LLM tokens.
Moonshot: point that loop at our interface files
(ColemanTrueAnnihilator, FormalGroupLog, PoitouBDDFCert boundary)
with obligations as challenge statements, 10 agents disjoint
scopes, serialized Lean check — i.e. formalize the swarm we
already run, with compiler-error feedback as the shared state.
Kill test: one obligation (e.g. tailHorizon arithmetic or a
cond2 row) end-to-end; kill if loop cannot beat current
agent+slot.log cycle time. Open provers (Godel/DeepSeek/Kimina)
are lemma-level only; do not expect research-level discharge.

### M17.5 COMPARATOR discipline for H2 leaves

Adopt challenge/solution split internally: frozen challenge file
per leaf (R1.H2.R1.H1 Branch A, .H2 Branch B, delta_t, cond2_t)
using only Mathlib definitions, solution files untrusted,
axiom whitelist = standard three, kernel replay on GHA.
Prevents our known failure classes: false quantification,
vacuous cond1, wrong-branch false-green, statement drift in
interface files. Kill test: none — cheap, do regardless.
This is the highest certainty-per-hour item in this file.

### M17.6 Gauss strong PNT -> prime-ideal sums for BDDF t14-t16

Strong PNT with error term (math-inc/strongpnt) plus Chebotarev
effective bounds could replace actual prime-sum computation for
t14-t16 margins with theorem-grade estimates. Kill test: check
whether strongpnt exports PNT for arithmetic progressions or
only zeta; BDDF needs prime ideals in K_t by splitting type,
so plain PNT likely insufficient. Low priority: actual sums
already work and are exact.

### M17.7 Faltings / Mordell import — expected kill

Axiom Faltings formalization gives finiteness of C_t(Q), t>=4,
but ineffective and statement closure huge. Does not determine
points, does not bound height, LTS-impossible. Record as dead
unless an effective Faltings (Vojta/Bombieri-Lang) formalization
with explicit height bound appears. OpenAI Vojta/Zilber-Pink
claims ride with abc family; same audit gate as M17.2.

## 3. What not to do

- Do not import 16M-line Stacks or 200k-line ERH into the LTS
  file or claim LTS progress from imports. Two denominators
  stay separate: in-repo unconditional vs LTS-submittable.
- Do not trust any lab claim from press/summary alone: Erdős #124
  weaker variant and unchecked formalization.yaml are the norm.
  Statement file + axioms + pinned replay, or it did not happen.
- Do not re-derive M2/M3 before grepping ERH closure for them.
  Writing Hecke theta from scratch while a same-pin formalization
  may already contain it is the largest avoidable waste available.
- Open-source provers will not prove Poitou/Coleman research
  lemmas; use them only inside M17.4 loop for leaf obligations.

## 4. Exact next artefacts (test queue for parent)

1. ERH statement audit sheet: challenge definitions vs Mathlib
   dedekindZeta, quantifier check, axiom list, commit pin.
   (M17.1 kill test 1)
2. ERH closure grep inventory: module names + exported theorem
   names matching theta/poisson/hadamard/explicit/chebotarev/
   classGroup; reusable-lemma table M2/M3/M4 coverage.
   (M17.1 kill test 2)
3. Bach certificate pricing t17/t18/C19: prime-ideal counts to
   12(ln|D|)^2, relation rank, witness estimate vs CI ceiling.
   (M17.1 strong variant)
4. abc challenge effectivity audit: constants computable?
   replay status? (M17.2)
5. Stacks tag search: formal group, differentials, Jacobian,
   Riemann-Roch; Frontier/Core status; toolchain delta estimate.
   (M17.3)
6. Comparator challenge files for delta_t and cond2_t leaves,
   frozen, Mathlib-only definitions. (M17.5)

## 5. Sources

- https://github.com/openai/math/blob/main/lean/docs/384.md
- https://math.mit.edu/~drew/erh/
- https://github.com/AxiomMath/Stacks
- https://arxiv.org/abs/2601.07421v2
- https://hexagonmath.org/2612.03209
- https://novumindex.org/topics/lean-formal-verification-ai-proofs
- https://intelligenceprogress.com/frontier/mathematics
- https://frontierdot.com/blog/ai-mathematicians-timeline-what-is-verified/

Friction footer: search results mix refereed, lab-claimed, and
summary-site material at identical visual weight; every number
above is labelled lead vs verified, and kill tests are ordered
cheapest-first so parent testing starts with statement audits,
not builds. No git/heavy run performed.

---

# Rank t25

# T25 — Wild card moonshots: import the 2026 AI-lab libraries instead of rebuilding them

Scope: Goormaghtigh R1.H2, `x^2+x+1 = R_{2t}(y)`, curves `C_t`, descent fields
`K_t = Q[z]/(g_{2t})`, `n = 2t-1`, `r1 = 1`. Current blockers assumed known:
`delta_class(t) <= B_t` (tightest t12 B=2; t17 B=7, t18 B=4, C19 B=9),
Poitou-in-Lean core estimated 10–13.5k LOC, BDDF numerically dead at
t17/t18/C19 (deficits 18–29), spectral `M17 = M18 = inf`, `M19 = 35.45`,
Coleman formal-log fusion 2.8–3.8k LOC. No Magma. LTS = single self-contained
file, standard axioms only, CI 30 min / ~7 GB — that constraint is the main
filter on every idea below: several moonshots close H2 *in-repo* while being
LTS-inadmissible as imports, and must be labelled that way, never silently
promoted.

All external claims below are leads to verify, not settled facts. Dates are
2026-12-21 context; several sources are unrefereed registries/preprints.

## 0. The landscape in one paragraph

2026 AI-lab Lean output is no longer competition maths. Search evidence:
OpenAI `openai/math` reportedly contains Lean formalizations of ERH for
Dedekind zeta functions (631 files, import closure 1,081 modules, Mathlib
pin `d13f23b7`, Lean v4.34.1 — *exactly our pins*), explicit abc
(1,189 modules, 248,201 lines, commit `d8a83e95` — the same rev already
vendored locally for spectral modules), and Vojta/Zilber–Pink; Anthropic/
Alpöge reportedly released Dirichlet GRH and FLT formalizations; Axiom Math
released a Dedekind-zeta zero-free region `Re s > 31/32` for every number
field with standard axioms only, vendoring a class-field-theory library
(`FiniteAbelianGlobalReciprocityv2`); Pham's spectral Goormaghtigh preprint
claims a degree-12 genus-0 cover eliminating even `n >= 16` conditional on
OpenAI spectral inequalities. If even one of ERH / abc / quasi-RH imports
cleanly at our pins, the Poitou core (M1–M4) may be *bought, not built*.
That is the wild card: stop pricing M1–M4 as greenfield until import tests
fail.

Sources (verbatim URLs from search):
- https://github.com/alvarlaigna/awesome-ai-math
- https://jupitergroup.org/papers/erh-independent-check.html
- https://github.com/AxiomMath/DedekindZetaZeroFree
- https://whataifound.org/finding/2026-12-12-abc-vojta-openai
- https://hexagonmath.org/2612.03209
- https://github.com/robertkohahimn/goormaghtigh-powerful-repunits
- https://arxiv.org/html/2607.26230
- https://github.com/CBirkbeck/LeanBridge

## Moonshot 1 — Import ERH, pay delta_class everywhere via Bach (highest leverage)

Claim to test: `openai/math` `lean/OAI/NumberTheory/ExtendedRiemannHypothesis/`
proves, for every number field K, a continuation of Mathlib's
`NumberField.dedekindZeta K` with all nontrivial zeros on `Re s = 1/2`,
standard axioms, Mathlib `d13f23b7`, Lean v4.34.1. An independent check
reports the closure builds from source (10,007 jobs) and statements match a
comparator challenge definition-for-definition.

Why it matters: ERH for `zeta_L` is exactly our R6 hypothesis, except proved.
Our targeted-GRH gate already verified numerically: margins +63/+26/+81 at
B0=2000 for t17/t18/C19, ~270–319 degree-1 candidates each. ERH import
turns R6 from Jason-decision conditional into unconditional in-repo, and
also pays t10–t16 without M1–M4. Alternatively ERH -> Bach: Cl(K) generated
by prime ideals of norm `<= 12 (log|D_K|)^2`. Pricing: t17
`log|D| ~ 33 ln 149 ~ 165`, Bach bound ~327k; t18 ~378k; C19 ~434k.
Degree-1 prime ideals up to ~400k number in the tens of thousands —
relation-matrix rank computation is PARI-feasible, witness checking is
Kronecker-checker-feasible in chunks. Two independent consumption paths
(explicit-formula gate vs Bach generation) from one import.

Test protocol (cheap first, kill fast):
1. Statement audit only: fetch challenge/solution statements, check ERH
   quantifies over Mathlib `dedekindZeta`, no custom `IsDedekindZeta`
   loophole, `r1=1` fields included, L (unramified elementary 2-extension,
   degree `d*n` up to 1024*37) included — ERH for *every* number field must
   cover L, not just K_t.
2. Axiom audit: `#print axioms` equivalent from their audit artefacts;
   standard three only.
3. Import-closure build on GHA at our pins, one target, cap 1800 s/module
   batching as with existing OAI spectral modules (7 modules already built
   EXIT:0 locally — precedent that OAI code builds here).
4. Bridge lemma: ERH(zeta_L) -> PoitouBDDFHyp GRH branch (F = f_cos) or
   ERH -> Bach generation -> delta_class <= B. Price both; Bach may avoid
   explicit-formula formalization entirely if a Lean Bach statement exists
   in the closure (search closure for class-group generation bounds before
   writing anything).

Kill criteria: statement is about a custom zeta not provably Mathlib's;
closure does not build at pin; LTS ruling — import closure 1,081 files is
not single-file LTS, so even success = in-repo unconditional + LTS still
needs distillation or a ruling that ERH may be cited. Do not let in-repo
success inflate the LTS percentage.

## Moonshot 2 — Import explicit abc, bound y directly, skip curves

Claim to test: OpenAI abc, explicit `c <= max(tow_6(10^15 N), rad(abc)^(1+eps))`,
Lean-checked, same commit family `d8a83e95` already vendored for spectral.

Math: `x^2+x+1 = R_{2t}(y)`. Write `(2x+1)^2 + 3 = 4 R_{2t}(y)`, or
`x(x+1) = R_{2t}(y)-1 = y (y^{2t-1}-1)/(y-1) + (y-1)`-type splittings;
standard abc application to `1 + y + ... ` gives quality of repunit triples
growing with t, bounding t and y. But explicit constant is a 6-tower:
direct finite check is astronomically impossible. Value is not the bound;
value is (a) abc over number fields / Vojta truncated height may give a
*structural* finiteness with better shape on the specific cover, and
(b) the ATG (arithmetic tensor geometry) machinery shares 306 declarations
with ERH — importing abc may drag in ERH-adjacent adelic comparison lemmas
usable for M1/M2.

Test: derive the best explicit `log y` bound abc gives at t=17,18,19 on
paper first (one page, exact constants). If bound > 10^6, kill as direct
route, keep only as library-mining. Expected outcome: kill direct, mine
library. Rank below ERH.

## Moonshot 3 — Quasi-RH theta=31/32 explicit formula (Axiom) for t17–19

Claim to test: AxiomMath/DedekindZetaZeroFree proves `zeta_K(s) != 0` for
`Re s > 31/32`, every K, standard axioms, statement anchored on Mathlib
`dedekindZeta`. Also Hecke L corollary.

Math: generalise BDDF damping `F = f / cosh(x/2)` (theta=1) and GRH
`F = f` (theta=1/2) to `F = f / cosh(b x)`, `b = theta - 1/2 = 15/32`.
Prime weight becomes ~ `log Q / Q^{1/2+b} = log Q / Q^{31/32}` vs
unconditional `Q^{-1}` and GRH `Q^{-1/2}`. Exponent gain over unconditional
is only 1/32, but prime-sum growth changes from `4 log B0` to
`~ C * B0^{1/32}` shape — at B0 = 10^8 that factor is ~1.78 before
constants, while archimedean cost rises because damping is weaker.
Whether margin at t17 (deficit 18.35 incl-S at B0=10^6) closes at feasible
B0 is a pure numerics question — answer it before any Lean.

Test protocol:
1. Python pricing script: theta-generalised ceiling + actual prime sums
   (actual sums mandatory, density pricing banned by our rules) for
   theta in {31/32, 7/8, 11/12} at t17/t18/C19, B0 grid to 10^8,
   f_cos and plateau f. Report margin, rho_needed, witness count.
2. If margin > +2 at B0 <= 10^7 with witness count <= 500k, then audit
   Axiom statement/closure; note repo reportedly compiles ~5,528 files /
   1.3M lines at one pin — import cost is real, and Lean version may not
   be 4.34.1 (ERH-totally-real sibling used 4.36.0; check).
3. Consumption still needs explicit-formula bridge (M4 with general b) —
   but zero-positivity for theta<1 may be *easier* than full Poitou:
   zeros are confined to `Re <= 31/32`, kernel `k_a` positivity range
   shrinks. Price M4_theta vs M4_full.

Kill: margin still negative at B0=10^8, or arch cost eats the gain, or
closure pins incompatible.

## Moonshot 4 — Vendor Axiom's class-field-theory library for M1

The DedekindZetaZeroFree repo vendors `FiniteAbelianGlobalReciprocityv2`
under `vendor/class-field-theory`. M1 (Hilbert reciprocity / Kummer
existence of unramified L/K, 4.2–5.5k LOC greenfield) is exactly global
reciprocity territory. Even if quasi-RH pricing fails, mining this vendor
tree for: local Hilbert symbol, global product formula, unramified
quadratic extensions, Artin map for elementary 2-extensions — could cut M1
by half or more.

Test: inventory vendor tree declarations (names only), grep for
reciprocity/Hilbert/Kummer/unramified, check Lean/Mathlib pins and licence
(Apache-2.0 reported for the parent repo — verify vendor licence separately;
credits required). Build one leaf module on GHA. Kill if pins drift >1 minor
version or declarations are statement-only.

## Moonshot 5 — CertifyingInvariantsNF / LeanBridge IdealArithmetic hybrid

Claim: Lean 4 framework certifying discriminant, signature, units mod p-th
powers, and class group structure from CAS certificates, hundreds of LMFDB
fields verified; vendored into LeanBridge `IdealArithmetic`. Limitation:
uses Minkowski bound only — for K_17, Minkowski bound is astronomically
larger than Bach/BDDF bounds, so off-the-shelf certification is infeasible
at degree 33–37.

Moonshot hybrid: keep their certificate *checking* infrastructure
(ring of integers, prime-ideal decomposition, factor-base relations,
class-group structure from relation matrix) and replace the generation
bound: Minkowski -> BDDF gate (t10–t16) / Bach under ERH / quasi-RH bound
(t17–19). Their Sage certificate generator + our PARI relation data.
This could replace hand-rolled Kronecker checker + scorer with a maintained
framework, and unit-group-mod-squares certification speaks directly to
delta_unit / V_K dimension counts.

Test: run their pipeline on a small K_t we already know (t6 or t8,
certify-backed) and compare certificate size / Lean check time vs our
checker. Then degree-scaling probe t12. Kill if check time at t8 already
exceeds our 512-witness chunk benchmark by >10x, or Sage-only generator
cannot ingest PARI relations.

## Moonshot 6 — Pham degree-12 genus-0 cover R: bypass t>=8 curves entirely?

Claim to test: Pham (Hexagon 2612.03209, unrefereed, conditional on OpenAI
spectral inequalities) eliminates even n>=16 via degree-12 genus-0 cover R
with 2-full free fibre, reducing m=3 to n in {6,8,10,12,14} i.e.
t in {3,4,5,6,7}. Our H2 needs t up to 19 (Branch B) / 22 (Branch A)
because our spectral shape gives F(17),F(18) < 0. If Pham's cover +
spectral input is sound and formalizable, t17/t18/C19 delta_class problem
*evaporates* — no class groups at those t at all.

This was previously pruned as conditional/infeasible-LTS (Thm 3.3 not
formalized). Wild-card retest with new evidence: companion repo claims
Lean formalization 34 theorems zero sorry (v4.33.1) for structural
identities + conditional assembly, C QR sieve, 55-digit constants.
Questions: (1) Is the spectral input Pham assumes the same OAI spectral
theorem we already vendored (7 modules built), or a stronger unformalized
form? (2) Does cover R argument depend on powerful-repunit machinery or
stand alone for m=3? (3) Exact statement of Thm 3.3 input vs our
hg/spectral discharge — maybe our discharged spectral slice already
implies his input at the needed parameters.

Test: statement-level audit only, one page: list every hypothesis Pham's
even-n>=16 elimination consumes, mark each discharged / vendored /
missing in our tree. Kill if missing item is the full spectral theorem
in unformalized form. This is the cheapest potential t17–19 kill on the
list — audit before pricing anything else for those t.

## Moonshot 7 — FLT / Faltings / Stacks imports as curve-killers

Anthropic FLT formalization (13M lines reported) and Axiom Stacks/Faltings
formalizations are almost certainly LTS-inadmissible and statement-mismatched
(FLT is about x^n+y^n=z^n, our curves are hyperelliptic genus t-1; Faltings
is ineffective). Wild-card value is narrow: (a) FLT proof infrastructure
(modularity, Galois representations) contains class-group / unit machinery
for cyclotomic fields — our Z[omega] splitting lives there; (b) Stacks
vendor tree may contain Jacobian / formal group / Coleman-adjacent
algebraic geometry that shortens FormalGroupLog discharge fields.
Test: declaration inventory grep only (Jacobian, formal group, logarithm,
class group) in Stacks frontier tier; no builds. Kill on pin mismatch.
Expected: low yield, keep as background mining, do not staff heavily.

## Moonshot 8 — Autoformalization swarms (AlphaProof/Aristotle/Gauss-style) on discharge fields

Our interface files (ColemanTrueAnnihilator, FormalGroupLog,
PoitouBDDFCert) isolate discharge fields as named Props. Lab systems
(DeepMind AlphaProof, Harmonic Aristotle, Math Inc Gauss) reportedly
formalize research-level statements agentically. Moonshot: package each
discharge field as a self-contained challenge file (statement + minimal
imports + comparator), run swarm agents against fields in parallel,
accept only kernel-checked, standard-axiom, minimal-import results.
This is process, not math — but our friction history (prep-sheet stacking,
interface-without-instance) says field-by-field challenge packaging is the
antidote. Test: one field (Bernoulli tail / Strassmann algebraic proof,
already sketched in 4 lines) as pilot; measure agent-hours to checked
proof. Kill if pilot produces interface restatements instead of discharge.

## Moonshot 9 — Schanuel / transcendence -> Baker-type effective bound

OpenAI Schanuel formalization (1.4M lines reported) implies algebraic
independence results; classical route: linear forms in logarithms (Baker)
bound repunit equations effectively but with huge constants. Moonshot:
Schanuel-strength input might give a *qualitative* t bound below 17 via
multiplicative independence of y and y-1 type arguments, bypassing spectral
slope. Honestly low probability: constants and statement match both dubious,
import closure enormous. Test: paper-only derivation attempt, one page,
exact statement needed vs Schanuel corollary available. Kill fast if no
clean corollary. Listed for completeness; do not staff before 1/3/6.

## Moonshot 10 — Comparator / multi-kernel audit as LTS negotiation evidence

If ERH/abc imports close H2 in-repo, LTS single-file rule becomes the
binding constraint. Lab practice (lake comparator, leanchecker, con-leche,
multi-kernel audits by Sutherland/MIT) suggests a submission format:
statement file + pinned external closure + comparator certificate.
Moonshot: propose to LTS a two-tier submission (single-file statement,
hash-pinned library closure, standard axioms verified by independent
kernel) with ERH closure as test case. This is a Jason/LTS decision, not
math; prepare evidence pack only if Moonshot 1 succeeds. Credits:
OpenAI/Gemini Neon High/spectral authors per existing rules; Axiom/Pham/
CertifyingInvariants authors if their code is used.

## Ranked test queue (parent to dispatch after theories-h2.md assembly)

1. Pham statement audit (Moonshot 6) — cheapest possible t17–19 bypass.
2. ERH statement + axiom audit (Moonshot 1, steps 1–2) — no build yet.
3. Quasi-RH theta pricing script (Moonshot 3, step 1) — pure numerics,
   actual prime sums, kill/keep in one run.
4. Axiom vendor CFT inventory (Moonshot 4) — declaration grep only.
5. CertifyingInvariantsNF t8 pilot (Moonshot 5).
6. abc paper bound derivation (Moonshot 2) — expected kill, one page.
7. ERH closure GHA build (Moonshot 1, step 3) — only if 2 passes.
8. Discharge-field challenge pilot (Moonshot 8).

Each test: RESULT line with closes/delta_paid/grh labels whole, kill
criteria stated up front, no density pricing, no import without pin +
licence + credits check. Nothing here pays delta_class today:
delta_paid=0, GRH labels retained, closes=0 until an artefact lands.

## Friction footer

Search results in this space mix refereed, unrefereed, and registry-grade
claims with identical surface confidence (ERH/abc/FLT headlines vs
statement-only releases). Rule: every external Lean claim enters our tree
only via statement audit + axiom audit + pin check, in that order, before
any build or pricing depends on it; headline line counts are never evidence.

---

# Rank t18

# Moonshot 18 — GitHub Lean number theory as imported infrastructure

Date: 2026-12-21. Scope: new Lean number-theory formalisations by major AI labs
and on GitHub, mined for Goormaghtigh R1.H2. No git, no heavy run in this note.
All external claims below are leads to audit, not settled facts; several are
unrefereed December 2026 claims whose Lean statements must be read definition
by definition before any use. `delta_paid=0`, GRH labels unchanged, closes=0.

## H2 state this is aimed at

- Need `delta_class(t) <= B_t`: t10=5, t11=4, t12=2, C13=8, t14=5, t15=7,
  t16=8, t17=7, t18=4, C19=9. t9 already `delta=0` by `bnfcertify=1`.
- BDDF numeric gate closes t9/t12, pairing done t10/t11/C13, t14–t16 feasible;
  t17/t18/C19 BDDF dead (deficits 18–29, B0* 1e8–1e9).
- Poitou-in-Lean from scratch priced 10–13.5k LOC: M1 Hilbert reciprocity/CFT
  4.2–5.5k, M2 Hecke theta 2.2–3k, M3 Hadamard 1.6–2.2k, M4 contour/Parseval
  1.1–1.6k, M5/M6 gate/checker (gate file already Lean-PASS, conditional Prop).
- Targeted GRH(zeta_L) gate verified numerically: margins +63/+26/+81 at
  B0=2000, ~270–319 degree-1 candidates for t17/t18/C19 — conditional only.
- LTS constraints: single self-contained file, no external imports, no
  sorry/axiom/native_decide/#-commands/double-quotes, standard axioms only,
  CI 30min/~7GB, minimal Mathlib imports. Any imported library therefore helps
  the in-repo unconditional proof first; LTS use needs extraction/minimisation
  of the exact lemmas consumed, with credits.

## What is actually out there (audited leads)

### 1. OpenAI `openai/math` family 384 — ERH for Dedekind zeta (highest value)

- Scope note claims: for every number field K, every zero of the analytic
  continuation of `zeta_K` in `0<Re(s)<1` has `Re(s)=1/2`; also classical RH,
  GRH for primitive Dirichlet characters, meromorphic continuation + critical
  line zeros for finite-order Hecke L-functions, and zero/pole location for
  Artin L-functions. Source: https://github.com/openai/math/blob/main/lean/docs/384.md
- Independent checks reported: 1,081 modules / 199,784 lines, Lean v4.34.1,
  Mathlib `d13f23b7` — **exactly our pin** — standard axioms only, comparator
  and kernel replays pass. Sources: https://math.mit.edu/~drew/erh/ and
  https://mrubinst.github.io/openai-erh-lean-check/
- Caveat carried whole: checkers verify the formal statements as written;
  whether definitions match the manuscript claims is a separate human audit,
  and the manuscript is unrefereed. The ERH statement quantifies over every
  holomorphic continuation agreeing with Mathlib `NumberField.dedekindZeta`
  on `Re(s)>1`, which pins the function by uniqueness — that shape is auditable
  and not obviously vacuous.

Why it matters here: our R6 fallback is exactly GRH(zeta_L) for the putative
unramified elementary 2-extension L/K_t. If family 384's statement is what it
says, R6 stops being an axiom/hypothesis and becomes an imported theorem for
**all** t, including t17/t18/C19, at ~300 witnesses each instead of BDDF's
millions. It does not by itself give the explicit formula: we still need
Poitou/Weil M2–M4 (continuation, functional equation, Hadamard, contour) or
equivalents inside the 1,081-module closure.

### 2. AxiomMath `DedekindZetaZeroFree` — zero-free region + vendored CFT

- Lean formalisation claiming `zeta_K(s) != 0` for `Re(s) > 31/32` for every
  number field, plus finite-order Hecke L corollary, standard axioms only.
  Source: https://github.com/AxiomMath/DedekindZetaZeroFree
- Dependencies named in-repo: Mathlib, Tau Ceti, vendored
  `FiniteAbelianGlobalReciprocityv2` under `vendor/class-field-theory`, adapted
  LeanPool Dedekind-zeta/ANT code, adapted openai/math analytic number theory.
  Formalisation metadata: https://raw.githubusercontent.com/AxiomMath/DedekindZetaZeroFree/896b6774bdc04a2817877c333878d9b6738eb543/formalization.yaml
- Value split: (a) the vendored CFT is a candidate M1 replacement — existence
  of L/K with prescribed splitting is exactly finite abelian reciprocity;
  (b) zero-free `Re>31/32` alone only improves the Poitou kernel denominator
  from `cosh(x/2)` to about `cosh(15x/32)`, prime weight exponent
  `Q^{-31/32}` vs `Q^{-1}` — far too small against t17–19 deficits 18–29.
  Kill (b) as a t17–19 route; keep (a).

### 3. NYLL / Tau Ceti class field theory libraries

- NYLL claims local + global CFT in Lean: finite abelian reciprocity
  (ray-class Artin map, Frobenius at unramified primes), class-field
  existence (every ray-class subgroup is an Artin kernel), function-field
  reciprocity. Entry points `Nyll.ClassFieldTheory.Theorems.GlobalClassFieldTheory.All`
  etc. Source: https://reservoir.lean-lang.org/@n-yamaguchi-0729/Nyll and
  https://n-yamaguchi-0729.github.io/NYLL/libraries/class-field-theory/finite-global-reciprocity/
- Toolchain mismatch: Lean v4.36.0 vs our v4.34.1 pin — port cost unknown,
  statement audit owed. Tau Ceti roadmap describes the same programme via
  class formations, with principal ideal theorem and conductor–discriminant
  formula as open headline items. Source:
  https://raw.githubusercontent.com/TauCetiProject/TauCetiRoadmap/main/TauCetiRoadmap/ClassFieldTheory/README.md
- Value: M1 (4.2–5.5k LOC from scratch) is the single largest Poitou block.
  Even a statement-level import that constructs L/K_t unramified with S/H
  splitting and `|D_L|=|D_K|^d` deletes most of M1. Conductor–discriminant
  being open there is a warning: `|D_L|=|D_K|^d` may need our own short proof
  from unramifiedness rather than coming free.

### 4. DeepMind Cohen–Lenstra (Pagano/Cogentic) — mostly a negative result for us

- Claims average 5-torsion of imaginary quadratic class groups = 2, second
  moment bound for 3-torsion, Lean-checked main theorems; code publication
  and independent build were still pending in reports. Source:
  https://freshsynapse.com/articles/deepmind-gemini-agents-cohen-lenstra-2026-12-05/
- No direct use: averages over quadratic fields say nothing about
  `delta_class` of specific degree 33/35/37 fields K_17/K_18/K_19. Only
  transferable asset would be infrastructure (class-group torsion counting,
  Bhargava-cube parametrisation) — not on our critical path. Do not staff.

### 5. Lean Pool — AI-maintained archive, search surface

- 211 pooled projects / ~3.2M lines claimed, AI-grown/maintained, with
  linters + LLM statement review. Source: https://arxiv.org/pdf/2609.25199v1
- Value is as a **search index**, not a theorem: grep it for explicit formula,
  Bach class-group generation, Coleman/Chabauty, Selmer, Hilbert symbol,
  Hadamard factorisation, Poisson summation on lattices. Any hit still needs
  statement audit + pin check before use.

### 6. Mathlib itself — what is already free

- Dedekind zeta definition + class number formula
  (`NumberField.tendsto_sub_one_mul_dedekindZeta_nhdsGT`), zeta/L functional
  equations over Q, Dirichlet theorem, `WeakFEPair` Mellin machinery.
  Source: https://arxiv.org/html/2503.00959v3
- Gaps remain: completed `Lambda_L`, its functional equation for general L,
  Hadamard order-1, global Hilbert reciprocity. That is precisely M1–M3.

## Moonshot ideas, ranked, each with a kill test

### MS18.1 Import ERH to delete R6 (t17/t18/C19) — test first

Claim to test: family 384 gives GRH(zeta_L) for L = putative unramified
2-extension of K_t, t=17,18,19, as a theorem at our exact pin.
First artefact: statement-extraction sheet — copy the comparator ERH
statement, unfold `IsDedekindZeta`, check (i) quantifier really ranges over
all number fields incl. degree `d*n` up to 1024*37, (ii) zero means zero of
continuation in open strip, (iii) no hidden hypothesis (GRH, class number,
signature) in the theorem signature, (iv) import closure size for the single
ERH theorem vs whole 1,081 modules.
Kill criteria: statement vacuous/restricted, or closure cannot build under
GHA cap1800 per target, or licence/credit terms block vendoring.
Payoff if alive: R6 decision evaporates; t17–19 close at B0=2000 margins
+63/+26/+81 once explicit formula (MS18.2) exists. LTS still needs extraction
to a single file — price that separately, do not assume it.

### MS18.2 Mine the ERH closure for M2–M4 (explicit formula ingredients)

Claim to test: a 200k-line Dedekind-zeta development must contain analytic
continuation, functional equation or substitutes, log-derivative/prime-ideal
sum identities, zero counting — i.e. most of M2+M3+M4 already formalised.
First artefact: module/lemma inventory grep over the closure for
`logDeriv`, `primeIdeal`, `explicit`, `Hadamard`, `functionalEquation`,
`completedZeta`, `residue`, `contour` — names only, no build.
Kill criteria: closure proves zeros-on-line by a route with no reusable
continuation/FE/log-derivative lemmas exposed (possible if proof is
Stepanov-style multiplicity, as summaries suggest).
Payoff: Poitou core drops from 10–13.5k LOC to assembly + M5/M6 gate.

### MS18.3 Vendored CFT from AxiomMath as M1 replacement

Claim to test: `vendor/class-field-theory` in DedekindZetaZeroFree builds at
or near our pin and states existence: given `Cl_S(K) ->> (Z/2)^{B+1}`, get
unramified Galois L/K, Gal=(Z/2)^{B+1}, S-primes split.
First artefact: statement sheet for the vendored reciprocity/existence
theorems + toolchain/Mathlib pin diff vs v4.34.1/d13f23b7.
Kill criteria: only reciprocity for a given L (no existence direction), or
pin drift makes port >1k LOC, or splitting conclusion absent.
Payoff: deletes most of M1 4.2–5.5k LOC; remaining M1 work = dyadic place
specialisation (unique v2, pi2=z^t/2, U^unr = squares ∪ 5·squares) already
audited in-repo.

### MS18.4 NYLL global CFT port, statement-first

Same target as MS18.3, independent source. Test: does
`finiteAbelianGlobalReciprocity` + class-field existence compose to our
exact L/K_t statement, and what does v4.36→v4.34.1 port cost on the minimal
import closure (not `All`)?
Kill: existence stated only via ideles with no ray-class interface, or
closure drags function-field/local libraries wholesale.
Payoff: cross-check on MS18.3; whichever CFT library is smaller wins.

### MS18.5 Bach bound from ERH closure / Lean Pool

Claim to test: somewhere in openai/math or Lean Pool there is a formalised
Bach-type bound — Cl(K) generated by prime ideals of norm
`<= 12 (log|D_K|)^2` under GRH, or unconditional variants.
First artefact: grep inventory for `Bach`, `generat`, `classGroup` + bound
shape; record exact hypotheses.
Kill: bound needs ERH import anyway (then MS18.1 dominates) or constant
gives B0 ~ 4e5 at t17 with witness count above Lean CI ceiling.
Payoff: alternative δ payment avoiding explicit-formula assembly; ~450–550
witnesses at B0=3000–4000 was already priced feasible for GRH gate.

### MS18.6 abc / Vojta / Bombieri–Lang bypass for C_t directly

OpenAI family also claims abc over number fields, Vojta, strong
Bombieri–Lang in Lean. Moonshot: apply abc to `x^2+x+1=R_{2t}(y)` or
Bombieri–Lang to C_t (genus t-1>=16) to bound t or y directly, skipping
Selmer/Coleman for large t.
First artefact: statement sheet — exact abc bound shape (effective?
explicit constants?), does it bound repunit exponent or only height ratio.
Kill: ineffective constants, or bound still leaves t17–19 range to sweep,
or statement audit fails. Expect kill; cheap to test on paper.
Payoff if alive: whole δ problem bypassed for large t.

### MS18.7 Lean Pool grep sweep for Coleman/Selmer/Hadamard/Poisson

First artefact: one grep pass over Lean Pool index for `Coleman`, `Chabauty`,
`Selmer`, `Hadamard`, `Poisson`, `HilbertSymbol`, `explicitFormula`,
`classField`. Record hits with pin + statement shape.
Kill: no hits beyond what MS18.2/18.3 already cover.
Payoff: possibly M3 Hadamard or formal-group log already done elsewhere.

### MS18.8 Comparator-style statement audit as reusable infrastructure

Every import above lives or dies on statement fidelity (DeepMind Formal
Papers audit reportedly found 9/15 sampled statements mismatched). Moonshot
process idea: adopt comparator challenge files for our own PoitouBDDFHyp —
state δ payment as a challenge theorem, prove it against imported ERH/CFT,
let comparator check statement identity. Cheap, prevents self-deception.
Kill: none; do regardless if any MS18.1–18.4 survives.

## Recommended test order after this file

1. MS18.1 statement extraction (paper only, hours not days).
2. MS18.2 + MS18.7 grep inventories (no builds).
3. MS18.3/MS18.4 CFT statement sheets + pin diffs.
4. MS18.5/MS18.6 paper kills.
5. Only then: one GHA build of the smallest surviving import closure,
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT + slot.log
   EXIT/elapsed/peak RSS required, head sha verified.

## Friction footer

Search results mix refereed, unrefereed, and AI-generated claims at the same
rank; every external theorem above is labelled claim/lead with its audit
test, none quoted as settled. Rule: imported-library moonshots ship
statement-extraction sheet + pin diff before any build dispatch; kernel
acceptance elsewhere is not statement fidelity here.

---

# Rank t01

# T01 Moonshot: Poitou-in-Lean by Importing the December 2026 AI-Lab Analytic Stack

Scope: delta_class / BDDF payment for Goormaghtigh R1.H2, t10-t16 unconditional,
t17/t18/C19 conditional backup. No git, no heavy run in this note.
Labels whole: delta_paid=0 until a checked artefact says otherwise; GRH retained
except t9 certify=1. External claims below are leads audited against search
results, not settled facts; several are unrefereed December 2026 releases.

## 1. What we actually need (not full Poitou)

We do not need a general Poitou-Odlyzko library. We need one inequality for
K_t (n=2t-1, r1=1, unique dyadic place, pi2=z^t/2, R2 2-maximal verified
t=3..19) and its putative unramified elementary 2-extension L/K,
d=2^(B+1), S-primes split free:

  W_cert <= log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 4 int(f)/d,
  H = n/sinh x + 1/(1+cosh x), f = autocorr(trapezoid G) or f_cos.

Numeric side already closes t9 (+8.15, also certify=1), t12 (+2.18,
148,992 verified witnesses); t10/t11/C13 pairing landed; t14-t16 feasible
B0<=6e6. PoitouBDDFCert.lean (656 lines) checks EXIT:0 with the analytic
core isolated as a pure Prop PoitouBDDFHyp. The moonshot is discharging
that Prop by importing, not rewriting, the analytic stack AI labs shipped
in December 2026.

## 2. External landscape found (search, 2026-12-21)

### 2.1 OpenAI ERH / openai/math — the big one
Independent check page reports: OpenAI released Lean proof of extended
Riemann hypothesis (ERH) for Dedekind zeta, 12 Dec 2026, repo openai/math,
1083 modules, ~200k lines, Lean v4.34.1, Mathlib pin d13f23b7 — exactly
our pins. All modules compile, axioms only propext/Classical.choice/
Quot.sound, kernel replay + lean4lean passed. Theorems include RH/GRH/ERH
and Hecke/Artin L-function statements; ERH quantifies over holomorphic
continuations of Mathlib dedekindZeta.
Source: https://mrubinst.github.io/openai-erh-lean-check/

Implication: if ERH for zeta_L is available as a checked theorem at our
pin, targeted GRH(zeta_L) R6 for t17/t18/C19 stops being an axiom/hypothesis
and becomes a theorem — provided (a) statement matches our L (unramified
elementary 2-extension, not just K_t), (b) LTS single-file rules allow the
import closure (they do not: no external imports, 30min/7GB; 1083 modules
cannot inline). So ERH import closes the mathematics in-repo, not LTS
packaging. That distinction must stay explicit.

Caution: a second search result (anaxia liouville-energy-rh) claims Mathlib
has no Hecke/Artin L-functions and Weil-Poitou explicit formula is not
formalized there; and Axiom ERH (totally real/CM) is conditional on three
deep axioms (Brumer-Stark, averaged Colmez, heights/class groups/units).
Do not conflate Axiom conditional ERH with OpenAI unconditional claim.
Audit statement-by-statement before any use.
Sources: https://ai.satyajit.si/articles/ai-proved-number-theory
https://github.com/anaxia-research/liouville-energy-rh

### 2.2 Odlyzko-Poitou already formalized (twice, reportedly)
- FLT issue #458: contributor (Codex) reports odlyzko_bound for totally
  complex K, finrank>=18, |discr|>=8.25^finrank, standard axioms,
  ~27,000 LOC, merged into lean-pool (Vilin97/lean-pool#317).
- Prove2Me: NumberField.archTermDerived_le_log_abs_discr, Weil-Guinand
  explicit formula for Dedekind zeta, totally complex, strip-positivity
  hypothesis on F, prime+zero sums discarded by positivity; rests on
  functional equation + Hadamard + log-derivative of completed zeta.
  Claude, Sep 2026, Mathlib 0df444a / Lean v4.33.1.
- Jupiter group note (Claude, 16 Dec 2026): BridgeChebotarev.lean 672 lines
  compiles in OpenAI environment, discharges GRH hypotheses of ToukoUrsin/
  odlyzko-discriminant (eleven Odlyzko.*_of_zetaGRH theorems) from OpenAI
  ERH; Morley-Smith TauTrack/OdlyzkoPoitou unconditional bounds
  4pi e^(1+gamma)~60.84 totally real, 4pi e^gamma~22.38 general,
  ERH bounds 215.33/44.76, comparator-checked by author.
Sources: https://jupitergroup.org/papers/four-checks-december-2026.html
https://beta.prove2.me/theorems/2dbea469-b4a9-5d23-a9f0-df3bfb385dab
https://imperialcollegelondon.github.io/FLT/docs/FLT/Assumptions/Odlyzko.html

Moonshot read: our fields are r1=1, neither totally real nor totally
complex, and we need prime-sum retained (W_cert on LHS), not discarded.
Odlyzko discriminant bound is the wrong inequality shape: it lower-bounds
log|D_K| by arch term alone. We need upper bound on certified prime sum.
But the underlying explicit-formula lemma (archTermDerived...) is exactly
M3+M4; if its proof term is importable, we keep prime sum instead of
discarding it and get Poitou ceiling in one step. Test: locate source,
check signature (r1,r2 general?), check F hypotheses accept plateau f
(C2? compact support? strip positivity via |Ghat|^2 — our f_audit proved
min fhat>=0, but strip version Re Phi(rho)>=0 for rho off line is the
k_a Parseval statement, stronger).

### 2.3 TauCeti — Hecke theta, Hadamard order-1, Hilbert product
Search hits show an active AI-assisted (Claude Code / Gemini) Lean library:
- DedekindZeta/Unfolding.lean: Hecke unfolding over unit cone,
  fundamentalCone, latticeTheta, Mellin pair, trace-dual lattice;
  integral = Gamma_R(s)^r1 Gamma_R(2s)^r2 sum |N(a)|^-s, Re s>1.
- Hadamard factorization order<=1: OrderLE.exists_eq_cexp_mul_divisorProductOne,
  logDeriv partial fractions, re_logDeriv cancellation for zeros in strip
  with f(1-z)=c conj(f(conj z)); Landau log-derivative lemma instead of
  minimum modulus. Zeta instance included; Dedekind/Hecke genus-one
  factorization stated as remaining milestone in one PR, included in another
  (40548: Hadamard + L-function zero-sum bounds) — verify which.
- Finite-order/vertical-strip growth from split Mellin integrals,
  WeakFEPair/IsStrongFEPair, mellinKernelFEPair for number-field lattice.
- Hilbert symbol product formula: over K when sqrt(b) in cyclotomic
  extension, hence all rational b; over Q all a,b. General K arbitrary
  radicands NOT yet on main (needs CFT hilbertProductFormula).
Sources: https://git.taucetiproject.org/TauCetiProject/TauCeti/src/commit/74aafcdebd82f9f99b0a42ce579b25e827e5b4ec/TauCeti/NumberTheory/LFunctions/DedekindZeta/Unfolding.lean
https://git.taucetiproject.org/CBirkbeck/TauCeti/commits/branch/main/TauCeti/Analysis/Analytic/IsolatedZeros.lean
https://git.taucetiproject.org/CBirkbeck/TauCeti/commit/0d0da4df406ec404e3bd58f0df599b99c35bd79f.patch

Moonshot read: M2 (Hecke theta) and M3 (Hadamard) may already exist in
TauCeti at usable generality. M1 Hilbert reciprocity exists only for
rational radicands — but note our isotropy argument needs (a,b)_v for
a,b in V_K arbitrary. Rational-radicand case does not suffice. However
unique dyadic place + pi2 principal + u2 explicit may reduce needed
reciprocity to symbols against rational/uniformizer classes? Unproved;
flag as research question, not claim.

### 2.4 Weil explicit formula repos
QuantQJ/weil-gaussian-lean: Weil explicit formula + Gaussian RH criteria,
Dedekind zeta Q(sqrt5)=zeta*L(chi5) for deg2. Gaussian test functions only;
our plateau f is not Gaussian. Useful as contour-shift template (M4),
not drop-in.
Source: https://github.com/QuantQJ/weil-gaussian-lean

### 2.5 Algebraic number theory mega-formalization
algebraic-number-theory-lean (Mathlib v4.35): Tate thesis, self-duality of
adeles, functional equations of Hecke L and completed Dedekind zeta,
20 headline theorems standard axioms, comparator-checked, statements not
human-reviewed. If FE of completed Dedekind zeta is really there, M2 is
done externally; porting v4.35->v4.34.1 is the cost.
Source: https://www.scivora.io/articles/algebraic-number-theory-in-lean-4-numberfieldkb-2026

## 3. Moonshot ideas (ranked, testable)

### Moonshot A: Discharge PoitouBDDFHyp from Odlyzko explicit-formula lemma
Hypothesis: archTermDerived_le_log_abs_discr (or lean-pool Odlyzko) proof
contains prime-sum term before discarding; specializing F=f/cosh(x/2)
gives our ceiling with W_cert retained.
Test (cheap, decisive): fetch source, grep prime sum / logDeriv expansion,
check (r1,r2) generality and F hypotheses vs plateau f. Kill criterion:
totally-complex-only with r1 hard-coded 0 in arch term, or prime sum
already discarded in statement with no intermediate lemma.
Payoff: M2+M3+M4 collapse to import+specialize; remaining M1 only.

### Moonshot B: ERH import kills R6 hypothesis for t17/t18/C19 in-repo
Hypothesis: OpenAI ERH at our exact pin applies to zeta_L, L unramified
elementary 2-extension; GRH explicit formula margins +63/+26/+81 at
B0=2000 (~300 witnesses) then pay delta t17-19 conditional-on-import,
unconditional modulo ERH theorem trust.
Test: locate ERH statement in oai-lean (local copy exists, 7 modules built;
full 1083-module closure not built locally), check quantifiers: all number
fields? Dedekind zeta of L specifically? Kill: ERH only for K_t itself or
only Dirichlet/Hecke over Q. LTS caveat remains: import closure violates
single-file; this is in-repo closure + LTS debt, label whole.

### Moonshot C: TauCeti M2+M3 transplant, write only M1+M4 glue
Hypothesis: TauCeti mellinKernelFEPair + Hadamard order-1 + zero-sum
bounds compose to logDeriv expansion of completed Dedekind zeta.
Test: build TauCeti at our pin (heavy, parent dispatch), instantiate
K=K_12, check statement shapes. Kill: signature mismatch (Gamma_R(2s)^r2
vs our Gamma_C), or Dedekind instance missing (milestone not landed).

### Moonshot D: Rational-radicand Hilbert reciprocity suffices via pi2/u2
Hypothesis: V_K isotropy for K_t reduces to symbols (a,b) with b rational
or b in { -1,2,5,u2 } using unique dyadic place, U_unr = squares union
5*squares, pi2 principal, delta(D0)=-z = u2^-1 mod squares.
Test: pure math audit first (no Lean): write isotropy proof attempt,
mark every Hilbert symbol invoked; if any needs arbitrary b, dead.
Payoff: M1 shrinks from 4.2-5.5k LOC to TauCeti import + finite check.
Risk: likely false in general; dim V_K = t+r, obstruction H dim 2t,
pairing genuinely bilinear on V_K. Skeptical prior.

### Moonshot E: Reverse Odlyzko — discriminant bound contrapositive for delta
Idea: assume delta>B, get L with |D_L|=|D_K|^d, rd_L=rd_K ~63-171,
apply unconditional Odlyzko-Poitou lower bound rd>=22.38 general —
no contradiction (rd_K far above). Dead on arrival; recorded to prevent
re-proposal. Prime-sum retention is essential, discriminant bound alone
pays nothing. Same reason analytic h_K routes died earlier.

### Moonshot F: Gaussian kernel swap to match weil-gaussian-lean
Idea: replace plateau f by Gaussian so existing Weil formalization applies.
Check numeric: Gaussian f not compactly supported, pole term and tail
change; recompute margins t12 (+2.18 slack thin) under Gaussian kernel
before any Lean. Likely margin loss kills t12; test numerically first
(parent CAS), kill if margin<0.5.

## 4. Failure modes / honesty gates
- Unrefereed Dec 2026 claims (ERH, Odlyzko 27k LOC, TauCeti) — statement
  audit + axioms check + pin match before trusting; comparator/kernel
  replay claims are leads, not our verification.
- LTS single-file: any import-based discharge is in-repo only; LTS still
  needs inlining or named-hypothesis packaging. Never quote delta_paid
  without venue label.
- Signature r1=1: totally real/complex specializations do not apply.
- F hypotheses: plateau f is C1? autocorr of trapezoid is C1 piecewise
  quadratic, f'' has jumps; explicit-formula lemmas requiring C2 or
  exponential decay may reject it. f_cos is C-infinity on support? cos
  bump extended by 0 is only C1 at endpoints (derivative 0, second
  derivative jump). Check differentiability hypotheses exactly.
- Strip positivity Re Phi(rho)>=0 off critical line is not fhat>=0;
  needs k_a Parseval. GRH branch needs only fhat>=0.

## 5. Next artefacts (parent to dispatch/test)
1. Fetch lean-pool Odlyzko + Prove2Me source; signature audit (Moonshot A).
2. Locate ERH statement in openai/math; quantifier audit (Moonshot B).
3. TauCeti build probe at pin d13f23b7, K12 instance (Moonshot C).
4. Math audit D on paper; numeric audit F in Python.
Order A,B,C cheapest-first; D,F parallel paper/numeric.

Friction footer: search results mix refereed, unrefereed, and AI-generated
claims with identical presentation; every external theorem above is labelled
lead-not-fact and needs statement+axioms+pin audit before use. Rule: external
Lean claims enter theories file with source URL, pin, signature, and kill
criterion, never as discharged debts.

---

# Rank t03

# T03 — Dedekind zeta in Lean: import the completed-zeta package, do not rebuild Hecke

Moonshot 3 of 25. Scope: `zeta_L` analytic continuation / functional equation /
order-1 growth for the putative unramified elementary 2-extension `L/K_t`,
as needed by Poitou-BDDF (`delta_class <= B_t`). No git, no heavy run in
this note. Labels: **[checked-local]** = verified in pinned tree by grep;
**[web-claim]** = external claim, not audited here; **[design]** = proposal.

## 1. Why this is the bottleneck

Poitou needs, for `L/K_t` unramified degree `d = 2^(B+1)`, `|D_L| = |D_K|^d`:

```
Lambda_L(s) = |D_L|^(s/2) Gamma_R(s)^(d) Gamma_C(s)^(d(t-1)) zeta_L(s)
Lambda_L(1-s) = Lambda_L(s),  xi_L = s(s-1) Lambda_L entire order <= 1
```

then Hadamard + contour shift + Parseval positivity (M3/M4) and Kummer/Hilbert
existence of `L` (M1). Prior in-repo estimate: M2 Hecke theta 2.2-3.0k LOC,
M3 Hadamard 1.6-2.2k, total Poitou 10-13.5k LOC. T03 asks: can an existing
Lean artefact supply M2 (+ growth for M3) as a black box, collapsing the
critical path to M1 + M4 + gate?

## 2. What exists — audited

### 2.1 Pinned Mathlib [checked-local]

- `Mathlib/NumberTheory/NumberField/DedekindZeta.lean` (Roblot 2025):
  `NumberField.dedekindZeta` = L-series of ideal counts (Re s > 1 only, no
  continuation), `dedekindZeta_residue`, Dirichlet class number formula as a
  real limit `tendsto_sub_one_mul_dedekindZeta_nhdsGT`. No `Lambda_K`, no
  functional equation, no Euler product statement in that file.
- `Complex.Gammaℝ`, `Complex.Gammaℂ` exist (used by external package below).
- Poisson summation: only 1-D Gaussian
  `Real.tsum_exp_neg_mul_int_sq` / `Complex.tsum_exp_neg_quadratic`
  (`Analysis/SpecialFunctions/Gaussian/PoissonSummation.lean`) and Fourier
  Poisson for decaying functions. No lattice Poisson on `L (x) R`.
- `Analysis/Complex/Hadamard.lean` is Hadamard **three-lines**, not
  Hadamard factorisation. No Borel-Caratheodory / canonical product found.
- Riemann/Dirichlet case is complete: Loeffler-Stoll formalised zeta and
  Dirichlet L via Jacobi theta + Mellin (~1400 lines Fourier part)
  [web-claim: arXiv:2503.00959]. That proof pattern does not lift verbatim:
  number-field theta needs unit fundamental domain + ideal-class sum.

### 2.2 Prove2Me completed-zeta package [web-claim — highest value lead]

Search result (crawled ~13d before 2026-12-21): a proved statement

```
NumberField.exists_completedDedekindZeta_package (K) [Field K] [NumberField K] :
  exists Lambda : C -> C,
    DifferentiableOn C Lambda {0,1}^c
    /\ (forall s != 0,1, Lambda (1-s) = Lambda s)
    /\ (forall Re s > 1, Lambda s = |discr K|^(s/2) GammaR^r1 GammaC^r2 dedekindZeta K s)
    /\ (exists xi entire, xi = s(s-1)Lambda off {0,1},
        log ||xi s|| <= C ||s|| log ||s||  for ||s|| >= 2)
    /\ xi 0 != 0 /\ xi 1 != 0
    /\ (not exponential type lower bound)
```
attributed "by Claude, Sep 5 2026, Mathlib 0df444a (Lean v4.33.1)", plus a
companion polynomial bound for `(s-1)zeta_K` on Re s = -1/2. Source:
https://beta.prove2.me/theorems/7f1aa5b8-5c71-5ea9-9805-e278dd59f14d

**This is exactly M2 + M3-growth in one existential package.** Caveats, all
load-bearing: (a) v4.33.1 pin vs our v4.34.1 / LTS v4.33.1 — actually LTS pin
matches, repo pin does not; (b) preamble `import Mathlib` + huge heartbeats
— LTS single-file/minimal-import/30min-7GB compliance unknown; (c) proof
artefact availability/licence/size unknown — a statement page is not code;
(d) existential `Lambda` is fine for Poitou (we only consume properties),
but M4 also needs logarithmic-derivative / zero-sum form, which the package
does **not** state: no `Lambda'/Lambda`, no zero counting, no partial-fraction
expansion. Growth `C|s|log|s|` is the right input for Jensen -> sum |rho|^-2.

### 2.3 OpenAI ERH / Alpoge-Claude RH [web-claim — do not build on]

Dec 2026: openai/math Family 384 claims ERH for Dedekind zeta of all number
fields, ~200k lines Lean, Comparator challenge, standard axioms; independent
rebuild not yet reported at crawl time. Alpoge/Claude RH+GRH(Dirichlet)
Nov 2026 claimed Lean-FRO certified. Even if true, these are (i) not
LTS-importable (size), (ii) definition-audit pending, (iii) using ERH to pay
`delta_class` would convert our unconditional t10-t16 into conditional-on-
unrefereed-claim — strictly worse than R6 targeted `GRH(zeta_L)` as an
explicit hypothesis parameter. **Use only as a source-mining target**: their
`Lambda_L` construction, if extractable as a module, is M2. Do not cite as
discharge. Sources: https://openai-aftermath.mathnt.net/index.php?title=The_extended_Riemann_hypothesis_for_Dedekind_zeta_functions&oldid=5587

### 2.4 GitHub small repos [web-claim]

- `QuantQJ/weil-gaussian-lean`: Weil explicit formula for Riemann zeta +
  Dedekind zeta of Q(sqrt5) factorisation `zeta_K = zeta * L(chi5)` Re s>1.
  Pattern value: explicit-formula bookkeeping in Lean; not general `K`.
  https://github.com/QuantQJ/weil-gaussian-lean
- Hexagon/Pham-style factorisation for abelian fields (zeta_K = product of
  Dirichlet L, Re s>1): useless for `K_t`, Galois group S_{2t-1}, non-abelian.
  Recorded to prune: no cyclotomic/Dirichlet shortcut for `K_t` or `L`.

## 3. Moonshot ideas (ranked, each with kill test)

### M3.1 Vendor the Prove2Me package as M2 black box [design]
Obtain proof source; port v4.33.1 -> v4.34.1; strip to minimal imports;
measure elaboration RAM/time as standalone file. If it checks inside
30min/7GB, M2 (2.2-3k LOC) + growth half of M3 are **deleted** from plan.
Kill test: source unavailable / proof >~20k LOC / import closure pulls
all Mathlib with >7GB. Fallback: re-derive only the *statement* as our
`PoitouBDDFHyp`-style Prop boundary and keep M2 on critical path.
Note LTS: external code must be inlined in single file with credits;
licence check is a gate, not an afterthought.

### M3.2 Package -> explicit formula without full Hadamard [design]
From package alone derive M4 input via Jensen + canonical product only for
`xi_L`, avoiding general Hadamard: growth `log|xi| <= C|s|log|s|` gives
`N(R) = O(R log R)`, `sum |rho|^-2 < infty`; functional equation + reality
gives `Re B = -sum Re(1/rho)` bookkeeping. Still 1.6-2.2k LOC unless
Mathlib Jensen (`Complex` disk zero counting) covers the counting step —
audit before writing. Moonshot variant: **avoid zeros entirely** via
Weil positivity on `Lambda'/Lambda` contour shift directly (test function
`F = f/cosh(x/2)`, shift Re 2 -> -1, residues at 0,1 only, zero-sum
positivity from Parseval applied to `k_a` kernel as in prior design).
That needs `Lambda'/Lambda` meromorphic + vertical growth of log-derivative,
neither in package — derive from package growth + three-lines (exists!)
on strips avoiding zeros; horizontal-line pigeonhole needs zero density,
circular unless Jensen first. Order: Jensen -> density -> log-deriv bound
-> contour. No shortcut found; claim otherwise is a red flag.

### M3.3 Specialise to `L/K_t` shape to shrink M2 if rebuilt [design]
If M2 must be rebuilt, do **not** prove for general number fields. Use:
`r1(L)=d`, `r2(L)=d(t-1)`, unique dyadic place, `R2` 2-maximal order,
`pi2 = z^t/2`, disc closed form (all verified in-repo t=3..19).
Theta sum over ideals of `L` still needs unit domain of `L` (rank d*t-1,
huge) — specialisation does **not** shrink the hard part. Honest verdict:
general-K package (M3.1) dominates bespoke M2. Kill bespoke-M2 unless
M3.1 dies.

### M3.4 Residue/class-number cross-check as free consistency gate [design]
Package `xi(1) != 0` + Mathlib residue formula pin `Res Lambda` at s=1 in
terms of `h_L R_L / sqrt|D_L|`. Poitou ceiling derivation must reproduce
pole term `4 int f / d` after dividing by d; any mismatch factor (2, pi,
`GammaR` vs `GammaC` normalisation) shows up here before M4 is written.
Cheap exact test: numeric `K=Q` (Lambda = pi^(-s/2) Gamma(s/2) zeta) and
`K=Q(sqrt5)` against weil-gaussian factorisation. Do this first in code.

### M3.5 Tate/adelic route — prune [design]
Prove2Me page notes Tate zeta-integral statements consume the package.
Adelic Poisson on `A_L` is not shorter in Lean (adele ring exists in
Mathlib, Tate thesis does not). Prune unless M3.1 source turns out to be
adelic and already paid for.

## 4. Test plan for parent (after theories-h2.md assembled)

1. Fetch Prove2Me artefact; record licence, LOC, pin diff v4.33.1->v4.34.1.
   (Browser/fetch task — not done here.)
2. Standalone GHA Lean check, minimal imports, wall/RSS vs 30min/7GB.
3. Statement audit vs §2.2: Gamma normalisations, `discr` cast/sign,
   `nrRealPlaces/nrComplexPlaces` for `L` (= d, d(t-1)), xi nonvanishing.
4. Derive `Lambda'/Lambda` interface lemma list (M4 contract) from package;
   price Jensen step against Mathlib.
5. Numeric gate M3.4 at Q and Q(sqrt5).

## 5. Ceiling

`delta_paid = 0`. Nothing here discharges Poitou; M1 (Kummer/Hilbert,
4.2-5.5k LOC) and M4 (1.1-1.6k) remain regardless. Value is purely
critical-path deletion of M2+growth if M3.1 artefact is real, licensed,
and LTS-sized. ERH claims must not be used as discharge.

Friction footer: web results are Dec-2026-dated claims with future-dated
attributions relative to training data; every external item above is
labelled [web-claim] and needs artefact-level audit before integration —
rule: statement pages and press coverage never count as Lean evidence,
only a checked file with EXIT:0 + axioms does.

---

# Rank t23

# t23 — Descent varieties: covering collections, explicit 2-covers, second descent, Brauer–Manin/Kim on the cover

Date: 2026-12-21. Moonshot 23/25 for `theories-h2.md`. Research/design only:
no git, no Lean check, no heavy CAS run for this file. No Magma (no licence).
All external AI-lab claims below are leads to audit, not settled facts;
several are unrefereed December 2026 releases and Lean-kernel acceptance of a
statement is not evidence the statement is the intended theorem.

## 0. Where H2 stands, and what a descent *variety* buys that Selmer linear algebra does not

Curves `C_t : X^2 = 4R_{2t}(y) - 3`, genus `g = t-1`, odd-degree model,
rational Weierstrass points at infinity and `y = -1`, known points
`(0,±1)`, `(-1,0)`, infinity. Descent field `K_t = Q[z]/(g_{2t})`,
`n = 2t-1`, `r1 = 1`, `J(Q)[2] = 0`, one known MW class `D0` (plus the t9
`D1` found 2026-12-21). Selmer kernel dimensions are already under the
Chabauty threshold `t-3` at every t; honest slack
`B_t = (t-3) - kerDimUpper`: t9=2, t10=5, t11=4, t12=2, C13=8, t14=5,
t15=7, t16=8, t17=7, t18=4, C19=9. `delta_unit = 0` everywhere;
`delta_class` is the open GRH wall (t9 certified `delta=0`; BDDF numeric
closes t10–t16 modulo Poitou-in-Lean; t17/t18/C19 BDDF-dead, targeted
GRH(zeta_L) margins +63/+26/+81 conditional only). Coleman true-annihilator
assembly and cond2 at t15–t18/t9-enlarged are the other walls.

Repo already has: Bruin–Stoll slice fake-Selmer design
(`drafts/bruin_stoll_fake_selmer.md`, auxiliary-prime kills of surviving
two-cover classes, explicit `D_delta` construction explicitly *parked*),
and Cassels–Tate target analysis (`drafts/cassels_tate_target.md`: naive
Hilbert-symbol matrix identically zero by reciprocity; real pairing needs
local covering data not in current exports; PARI feasibility poor).
This file is only the part those two parked: **construct the descent
varieties themselves and do arithmetic on them** — minimization, point
search, Brauer–Manin, second descent, and Selmer-variety (Kim/Dogra)
dimension counts. The moonshot thesis:

> Every rational point of `C_t` lifts to a rational point of one of
> finitely many explicit varieties `D_delta` (the 2-covers), indexed by
> the already-computed Selmer kernel. All current H2 machinery bounds
> *dimensions* (rank, annihilator, delta). Descent varieties convert the
> problem into finitely many *explicit Diophantine systems* whose
> coefficients we can minimize, sieve, and feed to Brauer–Manin /
> second-descent obstructions that are invisible to dimension counts.
> In particular they are the only known unconditional-looking handle on
> t17/t18/C19 that does not pass through `Cl(K_t)` at all: a Brauer–Manin
> or second-descent kill of every non-known cover closes the curve
> without `delta_class`, without Poitou, and without R6.

That last sentence is the moonshot. It is also where the risk is: covers
have huge genus, local solubility is already guaranteed for Selmer
classes, and Brauer groups of such covers are not computable in general.
Sections 2–3 rank concrete sub-ideas by (payoff × testability); §4 is the
external Lean/AI-lab landscape; §5 is the exact test queue for the parent
agent; §6 kill criteria.

## 1. The varieties, concretely for C_t

### 1.1 Two-cover model (Bruin–Stoll quadratic forms)

For `delta in K_t^*/K_t^*2` with `N(delta)` a square (repo normalisation:
leading coefficient 4 is a square), the 2-cover `D_delta -> C_t` is the
pullback of `[2] : J -> J` along Abel–Jacobi. Bruin–Stoll §3 gives a model
as an intersection of quadrics in `P^{2t-2}`: writing the roots of `f_t`
as `theta_i` (conjugates of `z`), a point of `D_delta` is, over the
splitting field, a tuple `(w_i)` with

```
w_i^2 = delta_i * (y - theta_i),     prod_i w_i = c * X   (c explicit),
```

Galois-descended to quadrics over Q in the coordinates of `delta` in the
power basis (or better, the `R_2` 2-maximal basis
`{1,...,z^{t-1}, z^t/2,...,z^{2t-2}/2}`, verified 2026-12-21).
Genus of `D_delta` is `2^{2g}(g-1)+1`-scale: Chabauty on the cover is
not a plan, and nobody should propose it. What *is* a plan: the equations
are `2t-1` quadrics of very special shape (each is a norm-form condition
in one variable `y`), so local solubility, Brauer classes of quaternion
type, and second-descent data are all computable from `delta` and the
factorisation of `y - theta_i` — no generic variety machinery needed.

Known covers: `delta = d0 = -z` (image of `D0`; `D_{d0}` has the known
points), `delta = 1` (the `[2]`-pullback of the basepoint; rational point
iff `D0 in 2J(Q)`, known false), t9 also `D1`-cosets. Every other Selmer
class is a cover with everywhere-local points and (conjecturally) no
rational point: a Sha element made into equations.

### 1.2 Slice covers (congruence-refined descent)

Branch conditions (`y = 0 mod 12` Branch A, `y = 20 mod 36` Branch B,
Jacobi conditions `(y-1/133)=+1` t17, `(y-1/47)=-1` t18,
`(y-1/149)=+1` C19, `y = 0,1 mod 5` t18) are themselves covering
conditions: each is a torsor under a finite abelian group (cyclic /
quadratic characters of `y`, `y-1`). Composing the 2-cover with the
congruence cover gives a *slice descent variety* `D_{delta,branch}` whose
rational points are exactly the H2 solutions in that branch lifting
`delta`. Repo slice fake-Selmer already computes which `delta` survive
the 2- and 3-adic slice conditions; the variety upgrade is to impose the
congruence *inside the equations* (substitute `y = 12u`, `y = 36u+20`,
etc.) before minimization/sieving, so coefficient size and local
obstructions see the branch. Cheap, and it is the correct input shape for
every test in §5.

### 1.3 Selmer varieties (Kim / Dogra), for contrast

Chabauty–Kim replaces `J` by unipotent Albanese varieties; the Selmer
variety `Sel_n(C)` is a (pro-)variety, and finiteness follows from a
dimension inequality. Dogra's 2-descent for Bloch–Kato Selmer groups
(arXiv:2312.04996) makes the depth-2 piece explicit for hyperelliptic
curves with a rational Weierstrass point — which `C_t` has — via the same
`K_t^*/squares` Kummer description we already compute, and was designed
exactly for curves where rank is outside classical Chabauty range.
For H2 rank is *inside* range (`kerDim <= t-3`), so Kim is not needed for
dimension reasons; its value here is different: the Bloch–Kato Selmer
group at depth 2 is a *finer* invariant than `Sel^(2)(J)` and could in
principle separate Sha classes that 2-descent cannot, i.e. it is a
second-descent substitute with Galois-cohomological (hence
Lean-statement-friendly) packaging. See moonshot M5.

## 2. Ranked moonshots

### M1. Minimized cover models + integral-point sieve on D_delta (highest testability)

**Idea.** Magma's two-cover descent is famous not for the Selmer set but
for *minimisation and reduction* of the covering models, after which a
point search on the cover often finds the rational point or proves the
model has no small points. We have no Magma, but our covers are special:
`w_i^2 = delta_i (y - theta_i)`. Taking norms / resultants, a rational
point gives `y` such that `delta * (y - z)` is a square in `K_t` up to the
known factor — equivalently `y - z = delta * alpha^2`, `alpha in K_t`.
That is a *Thue-type / norm equation in one rational parameter y*: the
coordinates of `alpha` in the `R_2` basis are `2t-1` unknowns, the
condition that `delta * alpha^2 + z` lies in Q (all non-constant
coordinates vanish) is `2t-2` quadrics. Minimization = choose the
representative `delta` in its square class (multiply by squares of
S-units / small elements) and the basis of `K_t` to minimise coefficient
height of those quadrics; then sieve the quadric system modulo many
primes (a covering-collection / MW-sieve hybrid on the cover, where the
mod-ell point count is a finite-field computation in `K_t (x) F_ell`,
not a Jacobian computation).

**Why H2-specific.** Representatives `delta` are already exported as
S-unit exponent vectors; the S-unit group is computed (GRH-labelled where
applicable). Coefficient height after reduction is an empirical question
with a cheap answer at t7/t8 (certified fields, small degree 13/15)
before anyone touches t17–19. If reduced models at t7 have coefficients
`<= 10^3`, the sieve has a chance at t17/t18 where *no* other
unconditional route exists; if coefficients are `>= 10^9` already at t7,
kill M1 in one afternoon (see §6).

**Payoff.** A mod-ell sieve kill of all non-known covers at t17, t18 or
C19 closes that curve with zero class-group input — it bypasses
`delta_class`, Poitou and R6 simultaneously. Even a partial kill
(eliminating all but the known cosets at t14–t16) de-risks the BDDF
witness counts there.

**Lean path.** The certificate is finite: list of covers, reduced
quadrics, primes ell, and for each cover a prime where the quadric system
has no `F_ell` point in the branch slice. That is a `decide`-shaped
finite check over explicit polynomials — LTS-friendly in a way Poitou
(10–13.5k LOC) is not. Theory fields: Bruin–Stoll cover construction +
slice identification (already scoped in `bruin_stoll_fake_selmer.md` §6).

### M2. Brauer–Manin obstruction on D_delta from quaternion algebras (the t17/t18/C19 moonshot proper)

**Idea.** For a 2-cover `D_delta`, quaternion algebras
`(a, g(y))` with `a in Q^*/squares`, `g in Q(y)` chosen so the algebra is
unramified on `D_delta` (residues cancel against the cover equations),
give Brauer classes whose local invariants sum to a constant on
`D_delta(A_Q)`. If that constant is nonzero for every adelic point —
checked place by place, and outside a finite set the invariant is
automatically 0 on integral points — then `D_delta(Q) = empty` despite
everywhere-local solubility. This is descent-meets-Brauer–Manin
(Skorobogatov), and for hyperelliptic 2-covers the relevant algebras are
explicit: candidates `(delta_i, y - theta_i)`-type symbols descended via
corestriction from `K_t`, i.e. exactly the Hilbert-symbol data our
exporters already compute, but assembled as a *function on the cover*
rather than paired between two Selmer classes (which is why it does not
collapse to the identically-zero naive Cassels–Tate matrix).

**Why it might work here.** Sha[2] classes for Jacobians are precisely
where Brauer–Manin on covers is expected to bite (the obstruction is
conjecturally the only one for these torsors, and for 2-covers of
hyperelliptic curves there are theorems relating it to Cassels–Tate).
Our surviving covers are Sha candidates by construction. The computation
is: enumerate a finite candidate set of quaternion classes (from S-unit
`a` and low-degree `g`), compute local invariant functions on
`D_delta(Q_v)` for `v` in S plus small primes, check whether the sum is
constant nonzero. All steps are Hilbert symbols in `K_t` and residue
computations — PARI-feasible, no Magma, no class group.

**Payoff.** Same as M1 but stronger: Brauer–Manin can kill covers that
pass every mod-ell sieve (that is the point of the obstruction).
This is the single most promising unconditional exit for t17/t18/C19
identified in this file, and it is *independent* of the spectral/QR/R6
triangle: no height bound needed.

**Risk / kill criterion.** Candidate Brauer classes may all give constant
0 (obstruction vanishes — happens when the class is in the image of
`J(Q)/2J(Q)`, i.e. cover secretly has a point, or when Brauer group of
the cover is too small). Test first at a curve where a non-known cover is
*known* to be Sha: any t where `kerDim > 1 + (extra known classes)` and
cond1/cond2 already force rank < kerDim, e.g. t10 (ker 2, known span 1)
or C13 (ker 2). If Brauer–Manin kills the extra cover at t10, scale up;
if it gives 0 at t10 and C13 both, deprioritise.

### M3. Second descent / 4-covers via Albanese–Albanese Cassels–Tate (Poonen–Stoll, Shukla–Stoll)

**Idea.** Repo CT analysis concluded the pairing needs local covering
data and PARI feasibility is poor via degree-`2(2t-1)` Hilbert symbols.
The Albanese–Albanese definition (Poonen–Stoll) computes the pairing from
local points on the covers `D_alpha`, `D_beta` and a linear form
`L = sum x_j z^j` evaluated in `K_{t,v}^*/squares`, then a product of
local Hilbert symbols *in K_t* (not in `K_t(sqrt(w))`). Shukla–Stoll
develop this for hyperelliptic Jacobians with a rational Weierstrass
point — `C_t` qualifies twice over. Fisher–Yan's genus-2 CT computation
(arXiv:2306.06011) is the proof of concept that explicit CT beats
4-descent effort-wise; the general-hyperelliptic Albanese–Albanese route
is the version that scales to genus `t-1`.

**Payoff quantified.** Pairing rank `2k` proves
`dim Sel^(2) <= kerDimUpper - 2k` in effect, i.e. raises the BDDF slack
`B_t -> B_t + 2k`. At t18 (`B=4`, ker 11) even `k=2` doubles slack and
moves BDDF from dead (deficit ~28) to merely infeasible — not enough
alone. The real payoff is elsewhere: CT rank at t14–t16 shrinks the
witness counts BDDF needs, and CT at t17/t18/C19 combined with M2
(Brauer–Manin is morally the geometric shadow of CT) tells us *which*
covers are killable before spending sieve budget. Also: a CT computation
is a *certificate* that Sha[2] is exactly the radical complement, which
upgrades every `kerDimUpper` in the repo from an upper bound to a rank
determination modulo the radical bridge — valuable for Coleman
true-annihilator promotion (`Delta r` becomes known, not bounded).

**Test.** Implement Albanese–Albanese pairing at t7 (genus 6, certified,
ker 1: pairing must be zero — a free negative control) and t10 (ker 2:
pairing is a single bit; nonzero bit proves rank 1, Sha[2] dim 1).
Local points on `D_alpha` at bad places via Hensel lifting in the
quadric model of §1.1. If local-point finding at `v=2` (wild, totally
ramified `p2 = (pi2)`, `e = 2t-1`) fails, that is the known hard spot —
budget for it explicitly, use the `R_2` basis and `pi2 = z^t/2`
uniformizer.

### M4. Descent by (1 - zeta) / isogeny descent on cyclic-cover factors

**Idea.** Tau Ceti has a human-controlled roadmap "Descent by 1 - zeta
on Jacobians of cyclic covers of the line" — Schaefer/Poonen–Schaefer
descent for `y^n = f(x)`, where `1 - zeta_n` is an isogeny with small
kernel and the Selmer group lives in a much smaller field than the full
splitting field. `C_t` is hyperelliptic (`n=2`, `1-zeta = 2`: no gain),
but the *equation* `x^2+x+1 = R_{2t}(y)` has hidden cyclic structure:
`R_{2t}(y) = prod_{d|2t, d>1} Phi_d(y)`, and in `Z[omega]`,
`(x-omega)(x-omega-bar) = prod Phi_d(y)` with pairwise-coprime factors
in Branch A (verified in theorem audit; the norm-equation splitting does
not collapse to a lower-genus curve). Moonshot: descent on the
*Prym / factor Jacobians* of the cyclic covers `u^3 = Phi_d(y)`-type
curves (cube because `Z[omega]` norms are ternary, and `Phi_d(y)` for
`3 nmid d` has prime divisors `p = 1 mod 3` or `p | d`), where
`1 - omega` descent has kernel of order 3 and Selmer groups live over
`Q(omega)`-extensions of degree `phi(d)` — for t18, `d in {2,4,6,9,12,18,36}`,
largest `phi = 12`, versus `n = 35` for `K_18`. A rank bound on the
relevant Prym factor plus the coprime splitting could bound solutions
without `K_18` class group.

**Honesty.** This is the most speculative item here: the factor curves
may have genus/rank making descent useless, the map from H2 solutions to
Prym points needs construction, and repo already killed "quotient curve
gain 0" for Jacobian factorisation of `C_t` itself — M4 is about factors
of the *repunit*, not of `J(C_t)`, but the burden of proof is on M4 to
show it is not the same dead end in disguise. Cheap first test (§5 T4):
compute genera and 2-/3-Selmer dimensions for the `Phi_d` factor curves
at t18 in Sage/PARI; kill if any needed factor has Selmer dim >= genus.

### M5. Dogra Bloch–Kato depth-2 Selmer variety as a Sha separator

**Idea.** Implement Dogra's explicit Bloch–Kato Selmer computation
(arXiv:2312.04996) for `C_t` at `p=2`: bound the rank of the Bloch–Kato
Selmer group of `H^2_et(J-bar, Z2(2))`-type representation via Galois
cohomology of `K_t`, using our existing local-image machinery. If the
Bloch–Kato dimension is strictly less than what `Sel^(2)(J)` predicts
under maximal Sha, the difference certifies that some covers have no
rational point — a cohomological second descent.

**Payoff / risk.** Packaging is Lean-friendly (statements about Galois
cohomology, cf. OpenAI math Sha/Selmer modules already vendored in repo
as OAI), but the computation is research-grade and Dogra's method is
explicitly "should lead to" practical computation, not a turnkey
algorithm. Rank below M1–M3; staff only if M2/M3 show Sha classes are
real and need separating at t17–19.

### M6. Covering collections from automorphisms / twists of the branch slice

**Idea.** `C_t` has hyperelliptic involution only, but the *slice*
conditions have Galois groups (quadratic Jacobi characters, mod-36
residue system, `Phi`-exclusion at `p = 2 mod 3`). The full covering
collection for the slice is a finite set of twists; enumerating it
explicitly and intersecting with the 2-cover collection gives descent
varieties whose local solubility at auxiliary primes is *stronger* than
either alone (this is the variety-level version of the QR/Jacobi/Phi
sieve, but exact rather than density-based: a twist killed at one prime
is killed, no expectation argument). Combined with M1 minimization this
is the certificate shape that could replace the QR-sweep height bound
for C19: instead of sweeping `y < e^35.45`, kill each of finitely many
slice covers at an auxiliary prime or by Brauer–Manin (M2).

**Test.** At C19, enumerate slice twists (Branch B `y=20 mod 36`,
Jacobi `(y-1/149)=+1`, Phi-exclusion), intersect with Selmer covers
(ker 6, so <= 64 covers before slicing), and for each surviving cover
search auxiliary primes `ell <= 500` for a local kill in the quadric
model. Report survivors. This is a finite computation with a binary
outcome; survivors > 0 after budget = route exhausted at C19, fall back
to R6/QR as already priced.

## 3. What not to do (pre-registered dead ends for this lane)

- Chabauty/Coleman on `D_delta` itself: genus `2^{2g}(g-1)+1`. No.
- Naive CT matrix from pairwise Hilbert symbols of Selmer reps:
  identically zero (repo, reciprocity). Any CT proposal must name its
  local covering data source (M3) or it is this dead end.
- Magma `TwoCoverDescent` / `CasselsTatePairing`: no licence; Magma docs
  are useful only as an algorithm spec (minimisation/reduction steps).
- Generic Brauer group computation of `D_delta`: not feasible; M2 is
  restricted to explicit quaternion candidates from S-unit data.
- Density/expectation arguments dressed as descent: QR expectation
  `< 1` is not a kill; M6 kills are per-cover, per-prime, exact.
- Quoting AI-lab Lean results (below) as discharged theory: statement
  audit first, every time (DeepMind's own Formal Papers README warns
  statements can diverge from intended mathematics; Axiom ERH is
  conditional on named axioms; Hexagon Chabauty–Kim is unrefereed).

## 4. External landscape: AI labs, GitHub, Lean (leads to audit)

1. **Tau Ceti** (Lean FRO / Mathlib Initiative incubated, AI-authored
   library downstream of Mathlib, human-controlled roadmaps):
   roadmaps include "Descent by 1 - zeta on Jacobians of cyclic covers
   of the line", "Anabelian geometry and nonabelian Chabauty",
   "Abelian schemes and arithmetic moduli (the Jacobian challenge)",
   Selmer/Iwasawa roadmaps. Relevance: M4's descent formalism and the
   Jacobian tower our Coleman/Selmer bridge currently fakes with
   interface structures may land there first; monitor, do not depend.
   https://github.com/TauCetiProject/TauCetiRoadmap
2. **OpenAI math** (already vendored in repo, rev d8a83e95): Sha
   finiteness / Selmer statement modules (`OAI.NumberTheory.ShaAV`,
   `ShaCohomology`), spectral material used for the tail. Relevance:
   M5 statement packaging; check whether their Selmer definitions match
   repo `Sel^(2)` normalisation before importing anything.
3. **Google DeepMind, Dec 2026**: Cohen–Lenstra class-group torsion
   claims with multi-million-line Lean packages, and Formal Papers
   corpus (~25k AI formalisations). Relevance: corpus-mining for
   descent/Kummer/Hilbert-symbol lemmas; class-group torsion machinery
   is adjacent to `delta_class` but for quadratic fields, not `K_t`.
   Unrefereed; statement-divergence warning applies.
   https://aiseeker.dev/en/news/deepmind-cohen-lenstra-lean-formalization-corpus/
4. **Axiom, Nov 2026**: ERH for totally real/CM fields in Lean,
   conditional on three named axioms (averaged Colmez, Brumer–Stark).
   Relevance: the *pattern* — deep input as explicit named hypothesis
   parameter, `#print axioms` clean — is exactly our R6/PoitouHyp
   discipline; nothing to import for descent varieties.
   https://ai.satyajit.si/articles/ai-proved-number-theory
5. **Hexagon AI-steered preprints, Dec 2026**: Chabauty–Kim over number
   fields with Lean-checked counting/linear-algebra steps and explicit
   arithmetic inputs (https://hexagonmath.org/2612.03058); uniform
   Selmer/rank bounds conditional on ERH + Artin holomorphy + Alpöge
   class-group bounds (https://hexagonmath.org/2612.01114). Relevance:
   M5 dimension-inequality shape; both unrefereed, inputs are the whole
   content — audit before any use.
6. **GitHub explicit-descent Lean projects** (small, unaudited):
   389a1 BSD formalisation with explicit cubic descent field, converse
   descent proved, Selmer bound as named axiom
   (https://github.com/wwwourstudio/bsd-conjecture);
   certified Selmer pipeline with Sage/Lean receipts, end-to-end Lean
   certification explicitly open
   (https://github.com/towre676-cloud/certified-selmer-pipeline);
   Selmer-tower stopping certificates
   (https://math.paulcooper.ai/lean/bsd/F09BSD/SelmerTowerAndStopping.lean).
   Relevance: certificate/receipt shapes for M1/M3 exports; none is a
   reusable descent library.
7. **Classical sources that actually carry M1–M3**: Bruin–Stoll,
   Two-cover descent on hyperelliptic curves, Math. Comp. 78 (2009),
   arXiv:0803.2052 (https://archive.org/download/arxiv-0803.2052/0803.2052.pdf);
   Stoll, Descent and covering collections, Ohrid 2014 notes
   (https://mathe2.uni-bayreuth.de/stoll/papers/Ohrid2014-Stoll.pdf);
   Fisher–Yan, CT pairing on genus-2 Jacobians, arXiv:2306.06011
   (https://arxiv.org/pdf/2306.06011); Dogra, 2-descent for Bloch–Kato
   Selmer groups, arXiv:2312.04996 (https://arxiv.org/html/2312.04996v4);
   Creutz, explicit descent in Picard group of cyclic covers, ANTS X
   (https://msp.org/obs/2013/1-1/obs-v1-n1-p15-p.pdf);
   Magma handbook two-Selmer set / CT pairing as algorithm spec only
   (https://docs.magma-maths.org/ArithmeticGeometry/HyperellipticCurves/two-selmer-set.html).

## 5. Test queue for the parent agent (in order; each is one dispatch)

- **T1 (M1 pilot, t7/t8).** Build quadric models `D_delta` for all Selmer
  classes at t7 (ker 1) and t8 (ker 3) from exported representatives;
  reduce representative height over S-unit square multiples; report
  coefficient heights. Acceptance: `RESULT cover_models t=7 covers=2
  max_coeff=... reduced_max_coeff=...` + verifier recomputing that known
  points lift to `D_{d0}` and no point lifts to `D_1`. Kill M1 if reduced
  coefficients at t8 exceed `10^6`.
- **T2 (M2 pilot, t10/C13).** Enumerate quaternion Brauer candidates from
  S-unit data; compute local invariant sums on the non-known cover(s);
  negative control: known cover `D_{d0}` must give sum 0, and `D_1` at
  t7 must give the known obstruction or 0 with explanation. Acceptance:
  per-cover `bm_sum` with place-by-place table; a nonzero constant at
  t10 or C13 promotes M2 to t17/t18/C19 immediately.
- **T3 (M3 pilot, t7 then t10).** Albanese–Albanese CT pairing: t7 must
  return zero matrix (negative control), t10 returns one bit. Local
  points on covers at bad places incl. `v=2` via `R_2`/`pi2` Hensel.
  Acceptance: pairing matrix + local-point certificates; nonzero t10 bit
  = rank/Sha determination, fold into Coleman `Delta r`.
- **T4 (M4 cheap kill test, t18).** Genera + Selmer dims of `Phi_d`
  factor curves, `d | 36`. Kill M4 if any required factor has
  Selmer dim >= genus or the solution-to-Prym map cannot be written.
- **T5 (M6, C19).** Slice-twist enumeration intersect Selmer covers;
  auxiliary-prime local kills `ell <= 500` in quadric model; report
  survivors with per-cover killing prime or survivor list. Survivors
  after budget = M6 exhausted at C19 (record, do not extend budget
  silently).
- **T6 (M5, only if T2/T3 positive).** Dogra depth-2 dimension at t17
  or t18 vs `Sel^(2)` prediction. Research-grade; timebox and report
  dimension or explicit blocker.

Every test: RESULT line required, GRH/certify provenance of the Selmer
input quoted whole, survivors never reported as rational points,
auxiliary-prime budgets pre-registered (repo rule), no Magma, Lean
checks serialized/GHA per standing rules if a certificate file results.

## 6. Kill criteria and honest ceiling

- M1 dies if reduced cover coefficients are large already at t8 (T1).
- M2 dies if Brauer candidates give sum 0 at both t10 and C13 (T2) —
  then Sha covers here are Brauer–Manin-unobstructed at quaternion level
  and t17/t18/C19 revert to R6/QR pricing already on record.
- M3 dies if local points on covers at `v=2` cannot be Hensel-lifted in
  the quadric model within budget (T3); CT then stays parked as repo
  already has it.
- M4 dies on T4 dimension count. M5 is last-resort. M6 dies on T5
  survivors.
- Ceiling whole: nothing in this file closes any curve, pays
  `delta_class`, or discharges a theory field. `delta_paid=0`, GRH labels
  unchanged, closes=0. The value is a finite, explicit, per-cover
  certificate shape (M1/M2/M6) that is independent of class groups —
  the only such shape currently on the table for t17/t18/C19 — plus a
  CT computation (M3) that converts kerDim upper bounds into rank/Sha
  determinations feeding Coleman promotion.

## Friction footer

External search surfaced mostly unrefereed Dec-2026 AI-lab claims
(Hexagon, DeepMind corpus, Axiom) whose Lean statements need audit before
any use — recorded as leads with provenance, never as discharged theory.
Repo already had slice fake-Selmer and naive-CT-dead-end notes; this file
is scoped to the parked explicit-variety step only, to avoid duplicating
the other 24 theory lanes. Rule: descent-variety proposals must name the
cover model, the obstruction type (sieve / Brauer–Manin / CT / Kim), and
a negative control at a certified curve before any t17–19 spend.

---

# Rank t04

# T04 Moonshot: Coleman via Formal-Group Logarithm in Lean (no rigid geometry)

Scope: Wall 2 / Coleman true-annihilator fusion for Goormaghtigh R1.H2,
C_t: X^2 = f_t(y) = 4R_{2t}(y)-3, genus g=t-1, good odd prime p in {3,5}.
No git, no heavy run in this note. Labels whole: interface files exist
(drafts/FormalGroupLog.lean 313 lines, drafts/ColemanTrueAnnihilator.lean
428 lines, both Lean-UNCHECKED at writing, GHA checks dispatched);
delta_paid=0, closes=0, GRH/certify/iso labels attach per curve at discharge.
External claims are leads from search 2026-12-21, audited, not settled facts.

## 1. What we actually need (not Coleman integration)

Chabauty needs exactly one implication per residue disk: a differential
omega annihilating log_J(J(Q)) (true annihilator, dimension from Selmer
rank bound r_Sel <= g-2 via delta_unit=0 + delta_class<=B_t) whose disk
series F(u)=c0+sum c_m u^m, c_m = a_{m-1} p^{m-1}/m, a_k in Z_p, passes a
Newton-polygon gate (alpha0-unit e=1,V=0, or general e with finite checks
m in (e, M_tail(V,p)], M_tail=floor((p-1)/(p-2) V)+1; j0 alone unsound,
p=3,e=2,V=1 tie at c_3=3a_2). Stage-1 exports + promotion slice t7/t8/C13
exist; theory fields B1/B2/C1/C2 are the blocker. The moonshot: replace
rigid-analytic Coleman (Monsky-Washnitzer, Frobenius lift, wide opens —
none in Mathlib) by the formal-group logarithm on
J^1(Q_p)=ker(J(Q_p)->J(F_p)), extended by an explicit multiple m killing
J(F_p) (Cantor double-and-add over F_p, Mumford coordinates), with
log_{Jhat}(D) = z_lin(D) mod p^2 for p>=3. Estimated 2.8-3.8k LOC total
(B1 ~300, B2 1.8-2.4k, C1 ~250, C2 ~400), vs an unbounded rigid library.

## 2. External landscape found (search, 2026-12-21)

### 2.1 FLT-project formal groups (Claude, Sep 2026) — the importable core
prove2.me records a large MvFormalGroup development on Mathlib pin
0df444a (Lean v4.33.1), proved by Claude, tagged flt: d-dimensional formal
group laws as MvPowerSeries tuples, commutativity, nthSeries [n]_F,
linearPart, adicEval, Hazewinkel functional-equation logarithm over
Q_p[V] (exists_isComm_log_mvPolynomial_padic), Hasse-Witt nilpotency
slope bound for log coefficients
(exists_coeff_mem_span_pow_sub_log_of_isNilpotent_hasseWitt), scaled/box
truncations of the logarithm in p^N R. This is exactly the B2 substrate:
a formal group law + logarithm with coefficient valuation control, already
kernel-checked somewhere. Caveats: NOT in our pinned Mathlib d13f23b7
(grep MvFormalGroup in local Mathlib/NumberTheory: no hits), LTS pin is
v4.33.1 which matches their pin — porting direction is favourable, but
single-file LTS forbids external imports, so this is a copy-and-minimise
source, not a dependency. Licence/provenance must be checked before reuse;
credits owed if derived.

### 2.2 Furio-Lombardo quartic (AI-generated, Lean 4, standard axioms)
Zenodo/GitHub (mt0-svg/furio-lombardo-quartic): plane quartic rational
points via degree-21 descent, Prym genus-2 Jacobians, Stoll Selmer-group
Chabauty at a 2-adic place, formal logarithm injectivity on G(pi^4 O_v)
with image containing (pi^n O_v)^2, finite computations kernel-checked,
no compiled code trusted. Closest existence proof that Selmer-Chabauty +
formal log can be carried end-to-end in Lean today. Genus 2 / 2-adic /
Prym-specific; our g up to 18, p=3/5, hyperelliptic Mumford — transfer is
architectural (certificate shapes, kernel-checked finite data), not code.

### 2.3 Chabauty-Kim in Lean (Dec 2026, unrefereed)
hexagonmath 2612.03058: Kim nonabelian Chabauty over number fields,
Lean formalisation explicitly conditional — etale fundamental groups,
Galois-cohomology duality, p-adic Hodge enter as hypotheses; deductions
+ counting/linear algebra checked (lake comparator, nanoda). Lesson for
us: hypothesis-isolation (our PoitouBDDFHyp / discharge-field pattern) is
the accepted shape; do not wait for the full library.

### 2.4 AI-lab provers (AlphaProof, Gauss, Seed/DeepSeek/Kimina/Goedel)
2025-26 systems prove competition/undergraduate Lean at scale; Gauss
(Math Inc) formalised strong PNT ~25k lines in 3 weeks building complex
analysis (Borel-Carathéodory). No lab has shipped Jacobian/Coleman/
Chabauty infrastructure. Usable lesson is process, not library:
decomposition into discharge-field interfaces + verifier-in-the-loop
repair, which our swarm already runs. Do not budget on a lab dropping a
Coleman library.

### 2.5 Mathlib gaps (pinned d13f23b7)
No Jacobian variety, no formal group law, no Strassmann theorem, no
Coleman integration, no 2-descent. Present: MvPowerSeries, Padic,
Hensel-type lemmas, elliptic curves. Everything B1-C2 is new code;
MvPowerSeries substitution/adic evaluation is the load-bearing API and
the FLT development (2.1) shows it can carry formal groups.

## 3. Moonshot design (testable pieces, in order)

M4.1 Strassmann gate as pure algebra (~400 LOC, do first).
Algebraic Weierstrass division: e(F)=max{m: v_p(c_m)=min_k v_p(c_k)},
F(t1)=0 => F=(t-t1)F1 with e(F1)<=e(F)-1 by coefficient comparison;
induction => at most e(F) roots in Z_p. Bernoulli v_p(m)<=(m-1)/(p-1)
gives tail horizon M_tail(V,p). No p-adic analysis, no completeness
beyond coefficient valuations. Counterexample control: F=1+z must NOT
certify (normalisation trap already recorded in-tree).

M4.2 Formal group at infinity for C_t (~600 LOC).
s=y^g/X uniformizer at infinity, w=1/y Hensel solution
w(s)=4s^2+sum gamma_k s^{2k} in Z_p[[s^2]], omega_j=y^j dy/(2X)
expands with Z_p coefficients. Symmetric coordinates sigma_k in p^k Z_p,
Newton power sums P_m in p^m Z_p. This is concrete power-series algebra
over Z_p[[s]], testable coefficient-by-coefficient against Sage exports
already in tree (Stage-1 kernels t7/t8/C13).

M4.3 Abel trace identity = homomorphism property (~800 LOC, hardest).
For Mumford relation D1+D2-D3=div(h), sum over div(h) of ord_Q(h) omega_j
= 0 (trace of regular differential on P^1 vanishes), integrate termwise.
This replaces rigid geometry. Failure mode: formalising div(h) on C_t
without a curve library — mitigate by working only with explicit
Mumford pairs (u,v), u monic deg<=g, v^2=f mod u, and Cantor composition
as polynomial identities in Z_p[y], never abstract divisors.

M4.4 Extension by multiple + disk identity (~500 LOC).
m killing [Ptilde]-[P0] in J(F_p) by Cantor double-and-add (finite check,
kernel decide on F_p[y] arithmetic, g<=18, p=3: J(F_3) small — disks at
t7/C13 are only (0,+-1) known + (-1,0) Weierstrass; t8 adds (1,+-1)
zero-point). log_J(D)=(1/m)log_Jhat(mD) independent of m; c0=0 known-point,
c0 valuation at precision p^{v_p(m)+2} zero-point; Weierstrass disk odd
series, alpha0-unit closes even at p=3.

M4.5 Jet-rank promotion C1 (~250 LOC).
dim V_true >= dim V_known - Delta_r, saturated lattices preserve
codimension mod p, rank-nullity on ev_{<e}: e+Delta_r < dim V_known
=> exists true jet. Requires full Stage-1 basis matrix export when
Delta_r>0 (single-row exports insufficient — exporter change, cheap).

## 4. Test plan for parent (after theories-h2.md assembled)

T1. GHA Lean check FormalGroupLog.lean + ColemanTrueAnnihilator.lean
    (already dispatched; fix error classes in one pass from slot.log).
T2. M4.1 standalone: Strassmann gate file, core Lean + minimal imports,
    mutations: F=1+z rejected, j0-trap (p=3,e=2,V=1, a2 unit) rejected,
    alpha0-unit accepted with empty check range.
T3. Coefficient cross-check M4.2 vs Sage Stage-1 export t8 (certify-backed,
    kernel 13): w(s), omega_j coefficients mod 3^k exact match.
T4. Cantor order m at p=3 for t7/t8/C13 disk classes; record v_3(m),
    precision p^{v_3(m)+2}; if 3|m on t8 (1,+-1), price the lift.
T5. Provenance/licence audit of FLT MvFormalGroup source before any
    copy; measure minimal-import closure size vs LTS single-file budget.

## 5. Risks / kill criteria

- Abel trace (M4.3) blows past ~1.5k LOC or needs abstract divisor theory
  => fall back to hypothesis-isolated B2 (discharge field), ship
  conditional-on-B2 package; still closes assembly shape.
- Delta_r>0 with only single-row Stage-1 exports on needed disks =>
  re-export full basis (Sage, GHA) before C1; do not weaken C1.
- p=3 wildness: m divisible by 3 and c0 valuation tie => switch disk
  prime to p=5 where 3|t multi-disk already handled, or accept precision
  lift cost explicitly.
- LTS: 2.8-3.8k LOC + witness data in one file, 30min/7GB — keep
  minimal imports, packed Nat data, no double-quotes/#-commands.

RESULT t04 Coleman formal-group moonshot design=1 external_leads=5
closes=0 delta_paid=0 grh_labels_retained=1

Friction footer: search surfaced December-2026 unrefereed/AI-generated
claims (Chabauty-Kim, Furio-Lombardo, FLT formal groups) — all labelled
leads with provenance, none quoted as settled; local Mathlib grep for
MvFormalGroup returned no hits, so importability is a port, not a
dependency. Rule: external Lean claims ship pin + axiom status +
in-tree grep before entering a design.

---

# Rank t21

# Moonshot 21 — p-adic analysis in Lean for Goormaghtigh R1.H2

Status: research note, delta_paid=0, closes=0. No git/heavy run.
Context: C_t: X^2=4R_{2t}(y)-3, genus t-1, Coleman/Chabauty at p=3,5,
formal-group log interface in drafts/FormalGroupLog.lean +
ColemanTrueAnnihilator.lean (interface only, discharge owed).
LTS: single file, standard axioms, no sorry/native_decide/#-commands,
minimal Mathlib imports, CI 30min/7GB. No Magma.

## What actually exists (verified)

Local pinned Mathlib (~/workspace/mathlib4):
- NumberTheory/Padics/: PadicNumbers, PadicIntegers, Hensel
  (hensels_lemma), MahlerBasis (Mahler theorem for continuous
  f: Z_[p] -> E), LocalField, HeightOneSpectrum, AddChar, Measure.
- RingTheory/PowerSeries/WeierstrassPreparation.lean:
  PowerSeries.exists_isWeierstrassFactorization over complete
  local ring — NEW and load-bearing (see Moonshot A).
- Absent (grep): Strassmann, Coleman integration, formal group
  logarithm, rigid/Monsky-Washnitzer cohomology, Tate algebra
  restricted power series as analytic functions on disks.

External:
- Lewis 2019, Hensel in Lean (CPP), origin of Mathlib padics:
  https://arxiv.org/pdf/1909.11342
- TauCeti roadmap (Lean FRO/Mathlib Initiative, AI-welcome,
  human-steered): roadmaps explicitly include Coleman integration
  I+II, p-adic period rings, (phi,Gamma)-modules, anabelian/
  nonabelian Chabauty. Roadmap = specification, not library yet.
  https://github.com/TauCetiProject/TauCetiRoadmap
- Weierstrass preparation p-adic discussion, Zulip Feb 2025;
  restricted series Z_p<T> identified as right object, not Q_p:
  https://leanprover-community.github.io/archive/stream/287929-mathlib4/topic/Weierstrass.20Preparation.20Theorem.html
- OpenAI Dec 2026 openai/math drop claims p-adic Schanuel,
  abc, ERH with huge Lean exports; independent kernel replays
  reported, statement-fidelity still community review. Treat as
  UNVERIFIED lead, never as discharge; LTS cannot import it
  (size, pin, single-file). Possible use: statement shapes for
  p-adic exp/log disk only.
  https://www.taonhu.com/blog/openai-abc-schanuel-extended-riemann-hypothesis-lean-proofs/
- GitHub ABC-RESEARCH claims p-adic Baker/abc 0-sorry: same
  caution, audit statement vs theorem before any use.
  https://github.com/Miyamoto-Renya/ABC-RESEARCH

## Moonshot A (rank 1): Strassmann for free from Weierstrass prep
Claim to test: algebraic Strassmann (our C2 gate) is a corollary
of Mathlib Weierstrass preparation over Z_[p], no analysis.
F in Z_p[[t]], e = max{m : v_p(c_m)=min}, scale min=0.
Then F mod p has order exactly e, F is Weierstrass divisor,
F = unit * distinguished polynomial degree e. Roots in Z_p
are roots of polynomial => <= e. This replaces hand-rolled
Weierstrass division induction in FormalGroupLog with one
Mathlib theorem + polynomial root bound.
Test: 150-300 LOC file StrassmannZp.lean, minimal imports
(PowerSeries.WeierstrassPreparation, Padics.PadicIntegers),
toy F=1+t, F=t^2+3t (p=3, e=2 tie case c_3 trap), mutation
F with e misdeclared must fail. Falsifier: distinguished/
order API mismatch for non-unit leading coeff after scaling,
or completeness instance for Z_[p] not found.
Payoff: C2 gate discharged generally, all t, p>=3 (and p=2
with care), instead of per-disk Bernoulli horizon arithmetic.
Horizon check (e, M_tail] still needed to compute e from
finite coefficients: v_p(c_m) >= (p-2)/(p-1)(m-1) tail bound
already in interface; combine: finite check => e => Strassmann.

## Moonshot B: Restricted series disk algebra Z_p<T> as normed ring
Define Tate/restricted series directly: coeff -> 0 p-adically,
Gauss norm = max |c_i| (attained, ultrametric). Prove ring,
evaluation on Z_p, derivative/integral with 1/m loss bounded
by Bernoulli v_p(m)<=(m-1)/(p-1). This is the analytic object
Coleman tiny integrals actually live in; formal PowerSeries
alone cannot evaluate at t in Z_p.
Test: evaluation hom + integral bound for omega_j expansions
on t7/t8/C13 p=3 disks, coefficients from Sage export.
Falsifier: coeff decay for a_{j,k} fails integrality at
Weierstrass disk (X=0) — then switch parameter u=X, series odd.
LOC est 600-1000. Reusable for every disk/prime.

## Moonshot C: Mahler-basis Coleman (avoid power series entirely)
Mathlib has Mahler theorem: continuous f:Z_[p]->E expands in
binomial basis, coeff ->0. Coleman integral on a disk is
locally analytic, hence continuous; annihilator condition
F_c(t)=0 for rational points. Moonshot: bound zeros via
Mahler coefficient valuations (finite-difference operator
Delta^[n] f(0)) instead of Strassmann — a p-adic Rolle theorem
via forward differences, purely algebraic in Lean.
Test numerically first (Sage/Python, light): compute Mahler
coeffs of F_c on t8 (1,+-1) disk p=3, check valuation profile
gives zero bound <=1. If profile flat, kill quickly.
Risk: locally analytic != polynomial-like; Mahler coeff decay
only c0, zero bound may need analyticity radius input anyway.

## Moonshot D: Formal group log via invariant differential ODE
Avoid symmetric-power/Abel trace: define log_J coefficients
recursively from d(log)=omega and Mumford coordinates as
formal power series over Z_p, prove homomorphism from
formal group law of hyperelliptic Jacobian (Cantor addition
as rational maps, denominators units on kernel of reduction).
Test: genus 2 toy curve first, check log(D1+D2)=log D1+log D2
to order p^3 symbolically. Falsifier: denominator vanishes
mod p on J^1 — then restrict to deeper subgroup pJ^1, pay
extra factor p in c0 precision (v_p(m)+3).
LOC est 1500-2500, still << rigid cohomology.

## Moonshot E: p-adic L / Coleman at p=5 for t18 disks
t18: y=0,1 mod5 disks, known points (0,+-1). Tiny integrals
only, no Frobenius: F_0(z)=sum b_{m-1}5^{m-1}z^m/m, alpha0-unit
=> unique zero. Moonshot is not new theory but packaging:
single StrassmannZp + restricted-series evaluation closes
all four disks from finite coefficient certificate.
Test: certificate format (coeffs mod 5^k, k<=4) + checker.
Kill criterion: h(0)=0 mod5 for every true annihilator row
(jet rank fails) — then p=5 dead, do not force.

## Anti-moonshots (do not pursue)
- Importing OpenAI/abc Lean exports: unverified statement
  fidelity, millions LOC, LTS-incompatible.
- Full Monsky-Washnitzer / rigid cohomology in Lean: no
  Mathlib base, TauCeti roadmap only, >>10k LOC.
- p-adic Schanuel/Baker for H2: no Diophantine equation here
  needs linear forms in p-adic logs; height already spectral.
- Coleman via Frobenius (tiny vs large integrals): our disks
  contain known points or c0!=0; Frobenius buys nothing.

## Ranked next artefacts for parent to test
1. StrassmannZp.lean from Weierstrass preparation (A) — smallest,
   discharges C2 generally. Gate: EXIT:0 + axioms standard.
2. Restricted series evaluation/integral (B) on t8 p=3 disk.
3. Mahler numeric profile probe (C) — light script, kill fast.
4. Formal group log genus-2 toy (D) before general g.
5. t18 p=5 certificate checker (E) once A+B land.

Friction footer: web claims (OpenAI/ABC-RESEARCH) are leads with
statement-fidelity risk, labelled unverified; Mathlib presence
claims grep-verified in pinned tree, absence claims are grep
absence only. Rule: p-adic analysis imports must name exact
module; Strassmann/Coleman do not exist in Mathlib — build A/B.

---

# Rank t14

# Moonshot 14 — Selmer group in Lean (fake-Selmer bridge B1/B2/B3)

Status: research note, closes=0 delta_paid=0. No git/Lean/heavy run here.
Test case throughout: curve t=14 (Branch A, genus 13, descent field
`K_14` degree 27, exported ambientDim=47, localRows=47, rank(M)=41,
kerDim=s=6, threshold t-3=11, honest slack B=5, isoUsed=0, cond1=1,
cond2 GRH-conditional Stage-1; `drafts/t14_selmer_fast_v3.json`,
GRH-conditional ambient, clgp trivial under GRH, fu=13).
Nothing below removes GRH at t14; BDDF/delta_class is a separate wall.

## What is actually missing

Not the matrix. The 47x47 F2 kernel computation is kernel-checkable
today (Bool reflection + soundness lemma, cf. PoitouGateAndChecker).
Missing is the *meaning* of the matrix, in repo vocabulary
(`drafts/theory_b2_descent.lean`, statement-only, no instance):

- B1: computed ambient = true `K(S,2)` (S-unit/class-group exact
  sequence, dimension formula), incl. delta_class budget.
- B2a-ker / B2a-rows: exported rows = true local conditions
  `Im delta_v` (sound + complete + omitted primes), and pairing
  identification for the Stoll sigma route. Iso rows break
  rows_sound at C19/t16/t17; t14 isoUsed=0 is the clean test case.
- B2b: fake-to-true, `selmerDim <= fakeDimUpper + kerPsiBound`.
- B3: `rank + torsionDim <= selmerDim` — no Jacobian, no descent
  exact sequence, no Galois cohomology API in Mathlib at pin.

Moonshot = discharge B1+B2+B3 for odd-degree hyperelliptic
`X^2=f(y)`, `deg f=2t-1`, *without* building Jacobians, abelian
varieties, or etale cohomology — only the inequality direction
consumed, with PARI exports as certificates.

## Recent Lean / AI-lab landscape (web, 2026-12-21)

1. **Mathlib has the ambient, not the sequence.**
   `Mathlib.RingTheory.DedekindDomain.SelmerGroup` defines
   `K⟮S,n⟯ = {x in Kˣ/(Kˣ)ⁿ : ord_v(x) ≡ 0 mod n, v∉S}` but the
   fundamental exact sequence, exactness and finiteness are literal
   TODOs in the module docstring.
   https://leansearch.net/doc/Mathlib.RingTheory.DedekindDomain.SelmerGroup.html

2. **TauCeti (Lean FRO / Mathlib Initiative downstream, AI-authored)
   has now proved exactly that sequence.** `TauCeti...SInteger.
   SelmerGroup.Basic`: `1 → O_S(K)ˣ/(O_S(K)ˣ)ⁿ → K⟮S,n⟯ →
   Cl_S(R)[n] → 1`, via S-integers being Dedekind with height-one
   primes `v∉S`; plus `SelmerGroup/Card.lean`:
   `#K⟮S,n⟯ = (O_Sˣ : (O_Sˣ)ⁿ) * #Cl_S[n]`, and for n=2,
   `#K⟮∅,2⟯ = 2^(r+1) * #Cl(R)[2]`.
   https://taucetiproject.github.io/TauCeti/docs/TauCeti/RingTheory/DedekindDomain/SInteger/SelmerGroup/Basic.html
   This is B1's algebraic core, already formalised downstream of
   Mathlib. LTS is single-file/no-external-imports, so consumption
   = vendor a minimised copy (licence/pin audit owed), not import.

3. **Stoll's EllipticCurves + TauCeti port: Selmer bound via etale
   algebra, no Jacobian.** TauCeti bounds explicit 2-Selmer of
   `y²=f(x)` (cubic f) by units/class groups of factors of
   `F[X]/(f)`, following Michael Stoll's `EllipticCurves` project
   (https://github.com/MichaelStollBayreuth/EllipticCurves,
   Apache-2.0, rev 3bfe124 cited in TauCeti commit), defining
   `selmerGroupA` for the etale algebra with norm condition and
   proving cardinality bounds, exact `#A(S,2)` including class-group
   2-torsion (Stoll assumed it trivial). Our descent algebra is
   `Q[y]/(g_28) = K_14`, a field, degree 27 instead of 3 — the
   *shape* is identical: ambient `K(S,2)`, norm-square condition,
   local conditions at S. Nobody has done deg f > 3 / genus > 1.

4. **OpenAI math: Selmer corank = rank, at statement level for
   abstract abelian varieties.** `lean/docs/386.md` scopes BSD rank,
   Sha finiteness, `p`-primary Selmer corank = Mordell-Weil rank for
   every elliptic curve / abelian variety, in Lean 4.34.1 / Mathlib
   d13f23b7 (our pin). https://github.com/openai/math/blob/main/lean/docs/386.md
   Trap: instantiating `AbVar` at `J_14` requires a Jacobian object
   Mathlib lacks; supplying an abstract AbVar satisfying the axioms
   is vacuous for C_14 unless Abel-Jacobi/Mumford identification is
   proved. Audit-only, do not plan on it. Same caution as the
   GitHub BSD-389a1 repo, where `two_selmer_bound` is an explicit
   axiom and everything else is proved around it — good hygiene
   pattern (named hypothesis, standard axioms elsewhere), not a
   discharge. https://github.com/wwwourstudio/bsd-conjecture

5. **TauCeti roadmap confirms the gaps are recognised, not solved:**
   abelian schemes/Jacobian challenge, Coleman integration,
   anabelian/nonabelian Chabauty are roadmap items, i.e. no library
   Jacobian/Coleman to import. https://github.com/TauCetiProject/TauCetiRoadmap
   Computational side: genus-2/3 PARI `seld.gp` bounds 2-Selmer for
   odd-degree h, any factorisation, local image sampled to exact
   dimension `dim J(Q_p)[2] + [p=2]g`; even-degree fake Selmer
   explicitly not done. Our model is odd-degree — the favourable
   case. https://rstation.ai/r/diophantine_septuple/posts/176

## Moonshot ideas, ranked

### M14.1 Vendor TauCeti B1 + generalise Stoll selmerGroupA to deg 27
Port (minimise, licence-checked) TauCeti exact sequence/card, then
generalise Stoll/TauCeti `selmerGroupA` from cubic etale algebra to
`A = Q[X]/(f)`, `deg f` odd arbitrary, `f` separable: define
`A(S,2) = {alpha in K(S,2) : N(alpha) in (Qˣ)²}` (field case),
local condition at v in S = alpha in Im(delta_v) replaced by the
*computable* beta-span condition exported by PARI.
Payoff: B1 discharged modulo (a) S-unit generators + class group
input = exactly delta_class/GRH budget, honestly labelled, and
(b) ambientDim formula checked against 47 at t14.
Risk: TauCeti pin drift vs Mathlib d13f23b7; S-integer class group
`Cl_S` vs repo `Cl_K[2]`/delta bookkeeping mismatch (S primes split
free in BDDF quotient — same accounting must be reused, no
double-count). LOC guess: 1.5-3k vendored/minimised + 500 glue.

### M14.2 Mumford-delta B3 without Jacobians (the real moonshot)
Define `J(Q)/2J(Q)` shadow directly: Mumford pairs `(u,v)`,
`u monic, deg v < deg u <= g, u | f - v²`, equivalence = Cantor
reduction; delta(u,v) = leading-coeff-weighted `u(theta)`-type
element of `Kˣ/(Kˣ)²` (Schaefer). Prove only:
(i) delta well-defined under principal divisors — norm identity
`N(a - b·theta) = ±(resultant)`-shape, elementary polynomial
algebra, toy-checkable genus 2/3 first;
(ii) delta(D0) = -z, known points map to exported coords;
(iii) image lands in fake Selmer: local condition at v∉S from
valuation parity, at v∈S from explicit local point/divisor
witnesses (beta rows are exactly these witnesses);
(iv) kernel of delta on the *known* subgroup + dimension count
gives `rank <= s + delta_class`-shape bound consumed by assembly,
never defining rank from selmerDim (B3 vacuity trap in repo file).
No Jacobian variety, no cohomology: divisor arithmetic on one
curve. This is the hyperelliptic analogue of the BSD-389a1 repo's
proved converse descent `delta(P) square => P in 2E(Q)`, scaled to
genus 13. LOC guess 2.5-4k, mostly Cantor/Mumford equivalence —
the equivalence relation is the swamp; alternative: define the
source group abstractly as `Div^0 / principal` with Mumford reps
only as certificates, quotient by explicit relations.

### M14.3 Duality shortcut for B2a completeness
Instead of proving exported rows complete prime-by-prime, exhibit
the kernel basis (dim 6, incl. D0) and prove the Cassels pairing
Gram matrix on ambient is nondegenerate on the quotient by the
known isotropic subspace, so Selmer ⊆ (known)^perp dimension
count closes B2b-upper. Needs Hilbert-symbol pairing in Lean
(absent; dyadic place unique, pi2=z^t/2, R2 2-maximal — repo ring
anatomy makes v2 explicit, U^unr = squares ∪ 5·squares).
Probably not cheaper than M14.2; keep as fallback if local-image
completeness stalls at huge bad primes
(48779677, 172948729, 125247914016097, 1659235422904441 at t14 —
note betaSpanDims there are small: 4,5,2,7; witnesses are the
certificate, primality/ideal identification is the cost).

### M14.4 Certificate reflection layer (do regardless, cheap)
Generated Lean from `t14_selmer_fast_v3.json`: packed F2 matrix,
kernel basis, D0 coords, Gram matrix, Bool checker + soundness
lemma, `decide`-free. Proves rank(M)=41, kerDim=6, cond1, isotropy
as pure linear algebra. Discharges nothing theoretical — label
whole — but removes matrix trust from every later step and
benchmarks kernel time at 47x47 (trivial; t18 37/52 scale fine).

### Dead / do-not-staff
- Import OpenAI ShaAV/BSD and instantiate at J_t: no Jacobian
  object, vacuous-instance trap, LTS import ban.
- Full Galois-cohomology Selmer `H¹(Q, J[2])`: Mathlib/TauCeti
  roadmap-scale, years, not needed for inequality direction.
- Even-degree fake Selmer generality: our model odd-degree;
  genus-2 kit confirms even case is the hard one — stay odd.

## Cheap tests for parent (not run here, no heavy)

1. TauCeti audit: fetch SelmerGroup Basic/Card at a pinned rev;
   licence, Lean/Mathlib pin vs d13f23b7, sorry/axiom grep, LOC of
   transitive imports. Falsifier: pin incompatible or card formula
   needs S-unit rank input we cannot certify at t14.
2. Stoll audit: `selmerGroupA` definition/hypotheses — where is
   deg f = 3 used? Norm condition, disc-valuation hypothesis
   (`v_p(disc f) <= 1` for S=∅) fails at t14 (index 8192=2^13);
   confirm nonempty-S version covers S={2,3,487,...} above.
3. Ambient arithmetic check: TauCeti card formula at t14 inputs
   (unit rank 13, |S_fin|=7 with splitting types, Cl_S[2] under GRH
   trivial) reproduces ambientDim=47 exactly. Mismatch = B1
   bookkeeping bug somewhere, find before writing Lean.
4. Mumford toy: genus-2 curve, delta well-definedness norm identity
   in Lean scratch (principal divisor from `a - b·y`), statement
   only. Falsifier: identity needs class-group input.
5. Reflection prototype M14.4 on t14 matrix; kernel wall/RSS.

## Verdict

Prior: M14.1+M14.4 high (~70%, engineering + pin audit);
M14.2 medium (~35%, equivalence-relation swamp is the risk);
M14.3 low-medium. Combined M14.1+M14.2+M14.4 is the first credible
route to B1/B2/B3 instances at a genus>1 curve in Lean, reusing
TauCeti/Stoll instead of waiting for Jacobian libraries. It does
not touch delta_class (t14 slack 5, BDDF numeric feasible,
Poitou owed) or Coleman true-annihilator — Selmer Lean is
necessary, not sufficient, for closing t14.

Friction footer: web search worker died mid-research (broken pipe,
4 queries lost); note built from first 4 searches + local repo.
Rule: front-load highest-value queries; record search failures in
the artefact, never silently retry identical queries.

---

# Rank t02

# t02 — Hilbert reciprocity in Lean (moonshot)

Scope: Goormaghtigh R1.H2, Poitou/BDDF M1 only. No git, no heavy run in this note.
Status labels: `verified-local` = checked in pinned Mathlib tree on this machine;
`lead-unverified` = web/GitHub search hit, not audited, do not import or quote as fact;
`conjecture-design` = proposed route, needs the tests in §7 before staffing.

## 0. Thesis (the moonshot)

Do **not** formalize Hilbert reciprocity for a general number field, and do not
formalize class field theory. Formalize only the one identity H2 consumes, for
the one family $K_t=\mathbb{Q}[z]/(g_{2t})$, $g_{2t}=z^{2t-1}+4\sum_{j<2t-1}z^j$:

> For $a,b\in V_{K_t}:=\{u\in K_t^\times/(K_t^\times)^2:\forall\mathfrak p,\ 2\mid v_{\mathfrak p}(u)\}$,
> $(a,b)_{v_2}(a,b)_\infty=1$, where $v_2$ is the unique dyadic place and
> $\infty$ the unique real place ($r_1=1$).

Everything else in M1 (isotropy $\Rightarrow\dim\mathrm{im}\,\psi\le t$
$\Rightarrow\dim V_K^{\mathrm{unr}}\ge r$, Frobenius descent to
$\mathrm{Cl}(K)/2\mathrm{Cl}(K)$, splitting of $S$/$H_{\mathrm{known}}$/witnesses,
$[L:K]=2^{B+1}$, $|D_L|=|D_K|^d$) is linear algebra + Kummer + the already-audited
ring anatomy ($\pi_2=z^t/2$, $\mathfrak p_2=(\pi_2)$ principal, $R_2$ 2-maximal,
$N(z)=-4$, $u_2$ norm 1, $\delta(D_0)=-z\equiv u_2^{-1}$ mod squares).

Why this specialization might collapse the usual 4.2–5.5k LOC M1 estimate:

1. **Unique dyadic place, odd degree.** Newton polygon of $g_{2t}$ is one segment
   slope $-2/(2t-1)$, $\gcd(2,2t-1)=1$: $g_{2t}$ irreducible over $\mathbb{Q}_2$,
   $e=n=2t-1$, $f=1$, $[K_{t,v_2}:\mathbb{Q}_2]=n$ odd, residue field $\mathbb{F}_2$.
2. **Unique real place.** $r_1=1$, signature $(1,t-1)$; archimedean symbol is
   just a sign. Ordinary vs narrow is one bit, not $r_1$ bits.
3. **Principal dyadic prime.** $\mathfrak p_2=(\pi_2)$: every ideal class has an
   odd representative, so Frobenius descent never needs a dyadic correction term.
4. **Tame places are free.** At odd $\mathfrak p\nmid2$, $a,b\in V_K$ have even
   valuation, tame symbol $=1$ by the residue-field formula — no reciprocity
   needed there, only the definition of the tame symbol.
5. **Odd local degree may reduce $v_2$ to $\mathbb{Q}_2$.** This is the actual
   moonshot (§3): norm/corestriction for an odd-degree local extension may let
   Mathlib's existing quadratic reciprocity over $\mathbb{Q}$ do the global work,
   instead of Hecke theta / Milgram–Hecke over $K_t$.

If (5) fails, fall back to §4 (theta) or §5 (avoid reciprocity entirely).
Do not start §4 until §7 tests T1–T3 have run.

## 1. What H2 actually needs (exact consumption)

From the M1 design already in the repo context:

- $\mathcal H=(\mathcal O_{v_2}^\times/U_{v_2}^{\mathrm{unr}})\times(\mathbb{R}^\times/(\mathbb{R}^\times)^2)$,
  $\dim_{\mathbb{F}_2}\mathcal H=2t$, non-degenerate pairing
  $\langle x,y\rangle=(x,y)_{v_2}(x,y)_\infty$.
- $\psi:V_K\to\mathcal H$, $\dim V_K=t+r$, $r=\dim\mathrm{Cl}(K)[2]=\dim\mathrm{Cl}(K)/2\mathrm{Cl}(K)$.
- Isotropy: $\langle\psi a,\psi b\rangle=1$ for $a,b\in V_K$ $\Rightarrow$
  $\dim\mathrm{im}\,\psi\le t$ $\Rightarrow$ $\dim\ker\psi=\dim V_K^{\mathrm{unr}}\ge r$.
- Descent: for $u\in V_K^{\mathrm{unr}}$, $(\alpha)=\mathfrak p\mathfrak a$ odd,
  $\prod_{\mathfrak q\mid(\alpha)}(u/\mathfrak q)^{v_{\mathfrak q}(\alpha)}
  =(u,\alpha)_{v_2}(u,\alpha)_\infty=1$.
  Note: this second use has $\alpha\notin V_K$ in general ($v_2(\alpha)=0$ but
  odd valuations arbitrary). **Any shortcut must cover both uses**, or prove
  descent separately (e.g. $u$ unramified $\Rightarrow$ $K(\sqrt u)/K$ unramified
  $\Rightarrow$ Frobenius depends only on ideal class — that is unramified CFT
  for quadratic extensions, which may itself be cheaper than reciprocity: §5).
- Output: $B+1$ independent $u_i\in V_{K,S,H}^{\mathrm{unr}}$,
  $L=K(\sqrt{u_1},\dots,\sqrt{u_{B+1}})$, $d=2^{B+1}$, $S$/$H_{\mathrm{known}}$/
  certified witnesses split completely, $|D_L|=|D_K|^d$.

Acceptance for t02 is therefore **not** "Hilbert reciprocity in Lean". It is:
a Lean statement of the boxed identity + descent, with every hypothesis either
proved for $K_t$ or named as a discharge field, standard axioms only, LTS-clean
(no sorry/axiom/native_decide/#-commands/double-quotes in the eventual file),
minimal Mathlib imports. `delta_paid=0` until that file checks.

## 2. Prior art / external leads

### 2.1 Verified locally in pinned Mathlib (`verified-local`)

- Quadratic reciprocity over $\mathbb{Q}$ **exists**:
  `legendreSym.quadratic_reciprocity` in
  `Mathlib/NumberTheory/LegendreSymbol/QuadraticReciprocity.lean`
  (authors Chris Hughes, Michael Stoll; via quadratic Gauss sums), plus
  `jacobiSym.quadratic_reciprocity` and supplements `legendreSym.at_two`,
  `legendreSym.at_neg_two`. This is the single most valuable existing asset:
  any route reducing to $\mathbb{Q}$ inherits the global law for free.
- Gauss-sum infrastructure exists under
  `Mathlib/NumberTheory/LegendreSymbol/QuadraticChar/` and `GaussSum` files —
  relevant if §4 needs finite-field Gauss sums, not yet audited for reuse.
- Kummer theory (field-theoretic) exists: `Mathlib/FieldTheory/KummerExtension.lean`.
  Relevance: $[L:K]=2^{B+1}$ from independent square classes. Not yet checked
  that its hypotheses (roots of unity; here $\mu_2=\{\pm1\}\subset K_t$) match.
- Poisson summation exists in 1D forms:
  `Mathlib/Analysis/Fourier/PoissonSummation.lean`,
  `Mathlib/Analysis/SpecialFunctions/Gaussian/PoissonSummation.lean`.
  No lattice Poisson summation on $K\otimes\mathbb{R}$ was found by filename search.
- Number-field scaffolding exists: `Mathlib/NumberTheory/NumberField/`
  (`ClassNumber.lean`, `Units/`, `InfinitePlace/`, `Completion/`, `AdeleRing.lean`,
  `FiniteAdeleRing.lean`, `ProductFormula.lean` with
  `NumberField.prod_abs_eq_one`-shape product formula for absolute values).
  The absolute-value product formula is **not** Hilbert reciprocity; do not
  confuse them in briefs.
- No file matching `*Hilbert*` (symbol sense), `*ClassField*` was found by
  filename search in the pinned tree. Treat "Mathlib has no Hilbert symbol /
  no CFT" as `verified-local` at filename level only; a grep-level audit is
  test T4 in §7.

### 2.2 Web/GitHub leads (`lead-unverified`, audit before any use)

Search hits only; none opened, none imported, several are future-dated relative
to training data and must be re-verified against primary sources:

- Michael Stoll (2022, Lean Zulip): quadratic Hilbert symbol over $\mathbb{Q}$
  defined with product formula proved, "several thousand lines", planned Mathlib
  PRs by explicit formula per place (infinity / 2 / odd), product formula from
  quadratic reciprocity. If that code is public and licensed compatibly, it is
  the closest prior art for §3's $\mathbb{Q}$-side — but LTS single-file rules
  mean re-derivation, not vendoring, unless Jason decides otherwise.
- A "TauCeti" project claiming class-field-theory / Hilbert-symbol /
  quadratic-reciprocity-from-Hilbert-reciprocity files in Lean. Unverified;
  check: does it prove reciprocity or assume it? Which Mathlib pin? Axioms?
  Licence? Until audited it changes no estimate.
- Quartic reciprocity over $\mathbb{Z}[i]$ formalized in Lean (GitHub repo
  found by search): proof route via Gauss sums (Ireland–Rosen). Relevant as a
  *technique* precedent — reciprocity in a quadratic field via Gauss sums in
  Lean is apparently feasible — not as code to reuse for $K_t$.
- Google DeepMind `formal-conjectures`: issue proposing formalizing Hilbert's
  12th problem / Stark conjectures (statements, not proofs). No usable M1 content
  expected; do not staff.
- Left-to-Solve Hilbert-symbol-flavoured statements reduce to
  `legendreSym.quadratic_reciprocity` shape. Confirms §2.1 is the live asset.

Rule (from repo agents.md friction log): external Lean claims ship with
repo/commit/axioms/pin or they are not evidence. All of §2.2 is currently
**not evidence**.

## 3. Moonshot A — odd-degree norm reduction to $\mathbb{Q}$ (test first)

Idea: $[K_{t,v_2}:\mathbb{Q}_2]=n$ odd and $r_1=1$ may make the $v_2,\infty$
pairing computable from norms to $\mathbb{Q}$, where reciprocity is already in
Mathlib.

Facts to check (each is a test, not an assertion):

1. **Norm detects squares in odd degree.** For a finite extension $E/F$ of
   local fields of odd degree, is $x\in E^\times$ a square iff $N_{E/F}(x)$ is
   a square in $F^\times$? (Forward is trivial. Backward: $E(\sqrt x)/E$ has
   degree $\le2$; norm-square condition plus odd degree should force
   $\sqrt x\in E$ via degree considerations in a Galois closure / corestriction
   on $H^1(-,\mu_2)$: cor$\circ$res $=[E:F]=n$ odd $=$ identity on
   $\mathbb{F}_2$-vector spaces.) If true, square classes of $K_{t,v_2}$ inject
   into / are detected by square classes of $\mathbb{Q}_2$ (dim 3:
   $\{-1,2,5\}$), and $U_{v_2}^{\mathrm{unr}}$ is detected by the unramified
   class $5$ — consistent with the earlier design note
   $U_{v_2}^{\mathrm{unr}}=(\mathcal O_{v_2}^\times)^2\cup5(\mathcal O_{v_2}^\times)^2$.
2. **Symbol compatibility.** $(a,b)_{K_{v_2}}$ vs $(N a,N b)_{\mathbb{Q}_2}$:
   corestriction of quaternion algebras satisfies
   $\mathrm{inv}_{\mathbb{Q}_2}(\mathrm{cor}\,\alpha)=\mathrm{inv}_{K_{v_2}}(\alpha)$,
   and projection formula $\mathrm{cor}(a\cdot\mathrm{res}\,\beta)=N(a)\cdot\beta$
   only when one entry is rational. For general $a,b\in V_K$ there is **no**
   naive $(Na,Nb)$ formula — this is the main mathematical risk. Possible
   repairs:
   a. $a,b\in V_K$ have $N(a)=\mathrm{sgn}(a)\cdot\square$,
      $N(b)=\mathrm{sgn}(b)\cdot\square$ (since $(a)=\mathfrak a^2$,
      $|N(a)|=N(\mathfrak a)^2$, sign from the one real place). So norm data is
      almost trivial; the pairing must be recovered from finer $v_2$ data, e.g.
      $a$ mod squares in the explicit $R_2$ basis, not from $N(a)$ alone.
   b. Choose representatives: $V_K$ is generated by units mod squares plus
      class-group lifts; $\delta_{unit}=0$ already, and explicit unit $u_2$
      plus computed Selmer data may give generators where one entry can be
      taken rational or explicit enough for projection formula. Danger:
      generator-dependent proof = per-$t$ certificate, not a theorem; may
      still be acceptable if it is a finite check per $t$ in the BDDF range
      ($t\le16$ unconditional; $t17$–$19$ R6-conditional anyway).
   c. Prove isotropy directly as a finite $\mathbb{F}_2$-linear-algebra fact:
      $\mathcal H$ has dim $2t$ with explicit basis from $R_2$; $\psi(V_K)$ is
      spanned by images of explicit generators (units + $\mathfrak a^2=(a)$
      lifts from computed class group). Isotropy on generators is a finite
      computation **if** the pairing on $\mathcal H$ is defined by an explicit
      $v_2$ formula whose well-definedness/non-degeneracy is proved once.
      This trades global reciprocity for: explicit local symbol at $v_2$ +
      completeness of generators (which is exactly $\delta_{class}\le B$
      territory — circularity check required, §6).
3. **Descent use** $(u,\alpha)_{v_2}(u,\alpha)_\infty=1$ with $u$ unramified,
   $v_2(\alpha)=0$: here $u\in U_{v_2}^{\mathrm{unr}}$ mod squares, and unramified
   classes are norms from the unramified quadratic extension, so
   $(u,\alpha)_{v_2}=1$ may follow from **local** norm theory at $v_2$ alone
   (unit norm group of unramified extension = all units, since residue field
   $\mathbb{F}_2$, $f=1$), plus sign at $\infty$ from $u>0$. If so, descent
   needs no global reciprocity at all — only local unramified norm computation.
   This would be a major simplification; verify the exact statement.

Estimated LOC if A works: local symbol at $v_2$ explicit formula + square-class
detection (600–1,200), isotropy/descent assembly (300–600), Kummer/linear
algebra glue (300–500). Total **1.2–2.3k**, vs 4.2–5.5k for general M1.
Confidence: low-medium. Failure mode is 2 above.

## 4. Moonshot B — Hecke theta / Milgram–Hecke (the known route)

Shared Poisson engine with M2 ($\Lambda_L$ functional equation): lattice
Poisson on $K\otimes\mathbb{R}$, theta transformation, Weil indices
$\gamma_v(a)$, $(a,b)_v=\gamma_v(ab)\gamma_v(1)/\gamma_v(a)\gamma_v(b)$,
product $=1$. Mathematically standard, no new idea needed; cost is
formalization: multi-dim Poisson, fundamental domain for units, local Weil
indices at $v_2$ (wild), archimedean signs. Prior estimate 4.2–5.5k LOC for
M1, but shared with M2 (2.2–3.0k) so marginal cost lower if M2 is built anyway.
Mathlib gaps: lattice Poisson, theta functions for number fields, local
Hilbert symbol, Weil index. Existing 1D Poisson + Gauss sums are ingredients,
not the engine.

Staff B only if A fails tests T1–T3 **and** M2 is confirmed on critical path
(it is, for Poitou). Even then, specialize: unique dyadic place, $f=1$,
$r_1=1$ should cut local computations drastically vs general $K$.

## 5. Moonshot C — avoid reciprocity: quadratic unramified CFT via genus theory

Existence of $L/K$ unramified, Galois group $(\mathbb{Z}/2)^{B+1}$, $S$ split,
is a statement about $\mathrm{Cl}_S(K)/2\mathrm{Cl}_S(K)$ and Kummer theory.
Alternative: prove directly that
$\dim V_K^{\mathrm{unr}}\ge\dim\mathrm{Cl}_S(K)/2\mathrm{Cl}_S(K)$-type bounds
via ambiguous class number / genus theory for the quadratic extensions
$K(\sqrt u)$ themselves, or via Poitou–Tate duality for $\mu_2$ — both are
usually proved *using* reciprocity, so this may be circular. The non-circular
core to look for: elementary genus theory uses only quadratic reciprocity over
$\mathbb{Q}$ plus norm arguments — for general $K_t$ (degree $2t-1$, not
quadratic over $\mathbb{Q}$) genus theory in that form does not apply.
Verdict: C is a literature-search task (one agent, timeboxed), not a build.
Kill criterion: any proof sketch invoking Artin reciprocity, Poitou–Tate, or
"by CFT" is circular for our purposes and closes nothing.

## 6. Circularity / honesty checks

- $\delta_{class}\le B$ is what BDDF+Poitou will prove; M1 must not assume
  $\dim\mathrm{Cl}(K)/2$ is small, only that it is $\ge B+1$ leads to
  contradiction via $L$. Generator-completeness arguments (§3.2c) that use
  computed class groups are GRH-conditional unless certify-backed (t9 done;
  t10–16 BDDF-numeric). Label every such use; `grh=1` until discharged.
- Narrow vs ordinary: $u>0$ at the real place must be enforced or
  $\mathrm{Cl}$ replaced by narrow class group consistently in BDDF ceiling
  ($r_1=1$ correction $-1$ already pinned). A sign error here silently
  changes $d$ by a factor 2.
- $S$-splitting: $L$ from $\mathrm{Cl}_S$ quotient, $S$-primes split free;
  do not double-count $S$ weight in BDDF (already a repo rule).
- Statement audit: boxed identity must quantify over $V_K$ as defined, with
  $v_2,\infty$ the *only* factors; a version with all places is general
  reciprocity and re-opens the 4–5k LOC problem.

## 7. Tests to run after theories-h2.md is assembled (parent to dispatch)

- **T1 (math, paper/PARI, small $t$):** Verify §3.1 norm-detects-squares and
  $U_{v_2}^{\mathrm{unr}}=\langle5\rangle$ mod squares for $t=3,4,5$ by explicit
  2-adic computation in $R_2$ basis. Pass = square-class map
  $K_{t,v_2}^\times/(K_{t,v_2}^\times)^2\to\mathbb{Q}_2^\times/(\mathbb{Q}_2^\times)^2$
  injective on computed representatives, kernel trivial.
- **T2 (math, counterexample hunt):** For $t=3..8$, take computed $V_K$
  generators (units + class lifts; label GRH where applicable), evaluate
  $(a,b)_{v_2}(a,b)_\infty$ via explicit local symbol (PARI `nfhilbert` only
  where degree/ramification rules allow; repo rule bans it at $e\ge13$ for
  norm-image Gram — respect that), check $=1$ and check whether any
  $(Na,Nb)_{\mathbb{Q}_2}$-type formula predicts it. Pass for A = formula found;
  pass for isotropy-only = identity holds but no norm formula (then §3.2c).
- **T3 (descent locality):** Prove on paper: $u\in U_{v_2}^{\mathrm{unr}}$,
  $v_2(\alpha)=0$, $u>0$ $\Rightarrow$ $(u,\alpha)_{v_2}(u,\alpha)_\infty=1$
  using only local unramified norm group. Pass = descent removed from global
  reciprocity scope.
- **T4 (Mathlib audit):** Grep-level (not filename) audit of pinned Mathlib for
  Hilbert symbol, local norm residue, Weil index, lattice Poisson, theta,
  class field theory; record exact declaration names or absence. Also audit
  §2.2 leads (Stoll code, TauCeti) for statement/axioms/pin/licence.
- **T5 (Lean skeleton, no heavy check by this agent):** Statement-only file
  with boxed identity + descent as named discharge fields, minimal imports,
  LTS lint clean; parent runs serialized/GHA check. Pass = statement typechecks
  and fields are exactly T1–T3 outputs, nothing stronger smuggled in.
- **T6 (negative control):** Mutate sign at $\infty$ / drop $u>0$ / use narrow
  class group; T2 computation must detect failure. Guards against vacuous
  isotropy (cf. cond2 vacuity screen history).

## 8. Recommendation

1. Run T1–T4 first (cheap, falsifiable). A is the only route that beats the
   10–13.5k LOC Poitou estimate materially.
2. If A partially works (descent local, isotropy finite-check), M1 becomes
   explicit local algebra + certificates — still a win, label GRH honestly.
3. If A fails, B (theta) shared with M2 is the honest route; re-price Poitou
   total before staffing, and consider whether R6-style conditional M1
   (named hypothesis field, standard axioms) is acceptable interim for
   t10–16 while B is built. That is a Jason decision, not an agent decision.
4. C: one timeboxed literature agent maximum.

Friction footer: web search returned future-dated/unverified project claims
(TauCeti, quartic reciprocity repo, DeepMind issue) that could not be audited
in-scope; rule applied: external Lean prior art is `lead-unverified` until
repo/commit/axioms/pin/licence are checked, and no estimate in this file
depends on it. Local Mathlib claims were checked by filename/grep in the
pinned tree only (T4 owed for grep-level completeness).

---

# Rank t20

# Theory 20 — Height bounds: moonshots for H2

Status: research note, no claim discharged. `delta_paid=0 closes=0`.
Scope: R1.H2, `x^2+x+1 = R_{2t}(y)`, Branch A `y≡0 mod 12`,
Branch B `y≡20 mod 36` (C19 is Branch B). No Magma.

## 0. Where height bounds actually bite

Checked in-repo spectral shape (hg tail):

```
F(t) * L <= C,   L = log y
F(t) = (S - 2/3) t - 7/6 - R/(2t-1),  S = 0.73639967, R = 3.40306633
C = 2.02 (Branch A), 2.35 (Branch B);  M_t = C/F(t) if F>0 else infinity
```

| t | F(t) | M_t | ΔS to F=0 | ΔS to M_t≤32 |
|---|---:|---:|---:|---:|
| 17 | -0.08433 | ∞ | +0.00496 | +0.00867 |
| 18 | -0.00870 | ∞ | +0.00048 | +0.00399 |
| 19 | +0.06629 | 35.45 | — | +0.00038 |
| 20 | +0.14074 | 14.35 | — | already |

So the whole height game is: **raise slope S by ~0.0004–0.009, or cut
cost C / the `7/6 + R/(2t-1)` terms, or replace the shape entirely.**
t18 is tantalisingly close to finite (ΔS=0.00048 for F>0, but M18≤32
needs ΔS=0.0040 — finite-but-useless is the trap; price M, not F>0).
C19 needs only ΔS=+0.00038 for M19≤32 (single-file QR-sieve window),
+0.0008 was earlier quoted for M≤29. t17 needs ΔS≈0.0087 for M≤32:
a genuinely new kernel, not parameter tuning.

Dead already (do not re-propose): LFL tightening (cutoff is spectral
hg, not LFL; F(17),F(18)<0 in this shape), Δ_loc double-count
(C already assembled; F≤0 makes C irrelevant), BDDF at t17–19,
S-enlargement (3∈S), smooth-cofactor (gain 0.27 vs deficit 36.3).

## 1. External landscape (searched 2026-12-21, unrefereed unless noted)

1. **OpenAI spectral height inequalities** (Dec 2026, unrefereed;
   Lean library formalises a degree-6 cyclic specialization).
   Pham, *Spectral Height Bounds for Goormaghtigh's Conjecture and
   Powerful Repunits* (Hexagon 2612.03209, conditional on OpenAI):
   degree-12 genus-0 cover R eliminates even n≥16 for m=3, leaving
   n∈{6,8,10,12,14}; C6/C12 covers for higher m / powerful repunits.
   Lean assembly zero-sorry but analytic input conditional.
   https://hexagonmath.org/2612.03209
   https://github.com/robertkohahimn/goormaghtigh-powerful-repunits
   Free-fibres follow-up: dihedral/Platonic covers D_N, A4/S4/A5,
   Klein no-go (no Platonic cover beats C12/D12 or C30/D30), exact
   ties S4=N12, A5=N30. https://github.com/robertkohahimn/free-fibres-dihedral-platonic
   Brocard–Ramanujan Lean proof applies degree-6 cyclic spectral
   inequality in **two opposite orientations and sums** — orientation
   averaging removes prime-power distribution dependence.
   https://arxiv.org/html/2612.26449
2. **Linear forms in logarithms, ineffective sharp exponent**
   (arXiv:2611.30820, Claude-assisted, Lean 4 verified): interpolation
   determinant on G_m^n × G_a, OpenAI π-irrationality method.
   Ineffective constant ⇒ useless directly for M_t, but the
   determinant machinery is the template for an *effective* variant.
   https://aixiv.online/abs/2611.02638
3. **Effective Dobrowolski–Lehmer** (Lean 4.34, 22,964 lines,
   standard axioms): log M(α) > 0.66012·B(d) kernel-checked;
   0.77622·B(d) via Gaussian-smoothed Dedekind-zeta explicit formula
   (paper + exact Python, not Lean). Reuses OpenAI harmonic modules.
   https://www.aliuyar.dev/math/effective-dobrowolski-lehmer-bound/
4. **Padé linear-form bounds in Lean** (Collatz m-cycles, Google):
   explicit terminal lower bound for (K+L)ln2 − K ln3 via symmetric
   multipoint Padé, zero sorry/native_decide, 10,042 lines.
   Template for certified LFL constants without importing Baker.
   https://hexagonmath.org/2612.00599v2
5. **Mathlib heights**: `Mathlib.NumberTheory.Height.*` now has
   Northcott instances (Stoll), projective height in TauCeti fork;
   Néron–Tate canonical height + regulator positivity formalised
   (977 lines, standard axioms). No Weil-height machine for curves
   of genus ≥2, no Vojta/Bombieri–Lang in Mathlib.
   https://github.com/leanprover-community/mathlib4/commit/8936b68fbe99eefd1c63f21e0308eda5b91c8563

Trust rule: every external constant above is a lead. Recompute in-repo
before use; several Dec-2026 preprints in this area have already had
optimistic constants corrected by factors 1.3–300× in our audits.

## 2. Moonshots, ranked by (payoff × testability) / cost

### H20.1 — Two-orientation spectral averaging for R_{2t} (Brocard trick)
Apply the spectral inequality to both orientations of the
factorisation (y^t−1)(y^t+1)-type split / (α, ᾱ) in Z[ω] and sum.
Prime powers dividing the "wrong" factor currently pay full cost in
one orientation; averaging may raise effective S by reclaiming the
asymmetry term. Test: recompute F(t) with orientation-averaged local
weights at t=17,18,19 in exact rational/mpmath arithmetic; success
iff ΔS ≥ 0.0004 (C19→M≤32) — stretch ΔS≥0.004 (t18 finite+useful).
Kill: ΔS < 0.0002 after exact local-factor accounting.
Cost: 1 script, no Lean. This is the cheapest possible slope.

### H20.2 — Non-cyclic cover optimisation beyond Klein no-go
Free-fibres no-go covers Platonic covers vs C12/D30 for *their*
problems; our cover is dictated by R_{2t} with branch data at
y=0,1,∞ and the Z[ω] splitting. Search dihedral D_N covers with
N ∤ 36 (N=20,24,28,30,42,60) and mixed-frequency profiles
(two-embedding, order-2+order-3) optimising S directly by SDP/grid
over frequency weights, objective = S at t=18,19 not asymptotic.
Success: any profile with S ≥ 0.7404 (t18 M≤32) or S≥0.7368 (C19).
Kill: SDP optimum over the enlarged class < 0.7370 — then slope
route is provably exhausted for this cover family; record as no-go.
Cost: numeric optimisation script; Lean only if it wins.

### H20.3 — Cost-side surgery: the 7/6 and R/(2t−1) terms
F(t) loses 7/6 ≈ 1.167 flat and R/(2t−1) ≈ 0.09–0.10. Audit each
term's origin in the hg bridge: archimedean place, ramified primes
2,3, the (8t−3) discriminant factor, y≤2000 slice boundary.
Branch-specific exact local factors (v2(y)≥2, v3(y)≥1 Branch A;
y≡20 mod 36 Branch B) may already be double-charged in C vs F.
Success: exact recomputation cutting constant by ≥0.013 at t19
(equivalent ΔS 0.0004) or ≥0.15 at t17. Kill: term-by-term ledger
shows every constant tight to <0.005. Cost: audit script + reading
bridge constants; no new theory. **Do this before H20.2** — cheapest.

### H20.4 — Effective LFL via Padé determinant (Baker replacement)
Equation gives |x²+x+1 − y^{2t}/(y−1)| small ⇒ linear form in
log y, log(x−ω) over Q(ω). Classical LFL gives log y ≪ t^κ with
huge constants (repo label: do-not-formalise, t/m ≤ 20295).
Moonshot: multipoint Padé determinant à la Collatz/π-irrationality
with only 2–3 logarithms over Q(ω) (degree 2!) — constants may be
small enough at t=17–19 specifically, even if asymptotic shape is
worse. Test: compute Padé bound numerically for t=17,18,19;
success iff M_t ≤ 40 (then QR sieve / sharding closes).
Kill: M_t > 100 at optimal parameters. Cost: numeric prototype;
Lean formalisation only on success (template exists, §1.4).

### H20.5 — Dobrowolski/Mahler-measure height floor for z-root
K_t root z (g_{2t}(z)=0, |z|≈1 complex roots, one real ≈ −3):
Mahler measure M(g) is exactly computable; effective Dobrowolski
0.66·B(2t−1) lower-bounds height of any non-root-of-unity algebraic
number appearing as ratio of conjugates in the descent. If a
solution forces a unit/element of K_t with height below the
Dobrowolski floor for t≥17, contradiction without class groups.
Test: identify candidate element (e.g. (y−z)/(y−z̄) type), compute
its height bound from equation vs floor 0.66·(loglog d/log d)³.
Honest prior: floor is ~0.66·0.02 ≈ 0.013 at d=35 — very weak;
only works if candidate height is forced O(1/t²). Kill fast by
arithmetic. Cost: 1 page calculation. Lean asset exists (§1.3).

### H20.6 — Vojta / Schmidt subspace via Mathlib heights (long shot)
Subspace theorem would give finiteness with ineffective constants —
useless for M_t unless quantitative (Evertse–Schlickewei). No
Mathlib subspace theorem; TauCeti/Ralf Stephan Subspace-Theorems
repo has Northcott + height infrastructure only. Record as
**not a route** unless quantitative version appears; do not staff.

### H20.7 — Height bound from QR-sieve feedback (self-improving M)
QR expected survivors below e^36: 0.10 (t18), 0.0014 (C19).
Inverted: a *partial* sweep to e^32 plus a *weaker* height bound
M≤35.45 already closes C19 if sweep is sharded 16–32 ways in Lean
(GMP Nat.land binary-tree, ~4–13 CPU-hours at M=35.45).
Moonshot is engineering, not math: benchmark kernel Nat.land
throughput on 10^5 blocks; if ≥3× faster than assumed, M=35.45
fits LTS sharding and **no slope gain needed for C19 at all**.
Kill: benchmark confirms ≥4 CPU-hours and LTS forbids sharding
(single file 30min) — then H20.1/H20.3 slope is mandatory.
Cost: 1 Lean benchmark file, GHA check.

### H20.8 — p-adic height / Coleman–Gross regulator bound
Chabauty–Kim / quadratic Chabauty gives effective height bounds
when rank = genus−1 type conditions hold; our Selmer rank ≤ t−3
vs genus t−1 is exactly the quadratic-Chabauty regime. A p-adic
height pairing bound could cap log y directly at t=17,18 where
spectral fails, reusing Coleman exports. Test: compute p-adic
height matrix at p=3/5 from existing Stage-1 data, check
nondegeneracy + bound shape. Kill: pairing degenerate or bound
> e^60. Cost: Sage prototype on existing exports; formalisation
is the expensive part (no p-adic height in Mathlib).

## 3. Test queue (parent to dispatch after theories-h2.md assembled)

1. H20.3 constant ledger audit (script, exact fractions) — first.
2. H20.1 orientation-averaged F(t) recomputation t=17,18,19.
3. H20.7 Nat.land kernel benchmark (Lean, GHA).
4. H20.2 SDP profile optimisation, objective S(18), S(19).
5. H20.4 Padé LFL numeric bound t=17,18,19.
6. H20.5 Dobrowolski floor arithmetic (kill-or-keep in 1 page).
7. H20.8 p-adic height prototype from Coleman exports.

Each test: RESULT line with ΔS / M_t / kill verdict, exact constants,
no density pricing, branch class asserted (C19 = Branch B).

## 4. Honest ceiling

Height bounds alone close at most C19 (via QR sweep) and possibly
t18 (if ΔS≥0.004). t17 needs ΔS≈0.0087 — beyond every incremental
idea above except H20.2/H20.4 succeeding outright. Otherwise t17
(and t18 if slope fails) remains targeted-GRH(ζ_L) R6 territory,
which is a Jason decision, not a height-bound result. Nothing here
pays δ_class or removes GRH labels.

Friction footer: external Dec-2026 spectral claims are conditional/
unrefereed and constants have repeatedly been optimistic in audits —
every moonshot above is priced as a recomputation test with a kill
criterion, never as an imported bound. ΔS targets computed from
in-repo F(t), not external M values.

---

# Rank t05

# T05 — Spectral height moonshots (AI-lab / GitHub research)

Scope: R1.H2, $x^2+x+1=R_{2t}(y)$, Branch A $y\equiv0\pmod{12}$,
Branch B $y\equiv20\pmod{36}$ (C19). Question: can a *new* spectral
profile/cover/flag move the height wall so t17/t18 get finite $M_t$ or
C19 $M_{19}=35.45\to\le32$ (single-file QR sieve) / $\le29$ (sharded)?
No git/heavy run in this note. All external claims unrefereed unless
Lean-checked; treat as leads, audit constants before use.

## 0. Baseline (in-repo, checked shape)

Master: $F(t)L\le C$, $L=\log y$,
$F(t)=(S-\tfrac23)t-\tfrac76-R/(2t-1)$, $S=0.73640$, $R=3.40307$,
$C=2.02$ (A) / $2.35$ (B). Hence
$F(17)=-0.08433$, $F(18)=-0.00870$, $F(19)=+0.06629$,
$M_{17}=M_{18}=\infty$, $M_{19}=35.45$
(`drafts/spectral_m_audit.py`, `drafts/lfl_cutoff_audit.py`).
Gaps: C19 to $M=29$ needs $\Delta F=+0.0147$ (slope $+0.0008$);
to $M=32$ needs $\Delta F=+0.0071$. t18 finite needs $\Delta F>0.0087$
but then $M_{18}$ huge unless $\Delta F\gtrsim0.078$ ($M\le29$);
t17 needs $\Delta F\gtrsim0.154$ for $M\le29$. Local lift
$\Delta_{\rm loc}\ge2\ln2+\ln3$ is **not** free: $C$ already assembled;
$C$-subtraction double-counts and cannot fix $F\le0$.
QR expectation $<e^{36}$: 0.10 (t18), 0.0014 (C19) — expectation
$\ne$ certificate (`drafts/qr_wheel_audit.py`).

## 1. What major labs / GitHub actually have (Dec 2026)

1. **OpenAI, Absolute spectral height inequalities** (family 385,
   14 Dec 2026, openai/math @d8a83e95). Variable-order rational-flag
   Thm 3.3 + independent-order algebraic-flag Thm 10.2; balance rule
   "no line $>$ half total weight"; degree-independence is the point:
   lift to a cover, test conjugates against different targets.
   Lean: Beal/FLT checked (925 modules, standard axioms, Sutherland
   replay); general height inequality is manuscript + cyclic
   specialization formalized — **not** the full Thm 3.3/10.2 in Lean.
   Sources: https://lowrank.github.io/latent-seminar/2026-Fall/on-spectral-heights-for-sums-of-powers-and-powerful-progressions ,
   https://www.jetsonsage.com/briefs/openai-absolute-spectral-height-inequality
2. **Tariolle, Brocard–Ramanujan** arXiv:2612.26449, Lean checked,
   standard axioms. Trick transferable: apply degree-6 cyclic
   inequality **twice, opposite orientations** $(X,Y),(-Y,-X)$;
   sum kills unknown prime-power distribution, coefficient
   $0.309+0.155=0.464$ uniform. Repo:
   https://github.com/Tariolle/brocard-ramanujan ,
   https://arxiv.org/abs/2612.26449v1
3. **Pham, Spectral height bounds for Goormaghtigh** Hexagon
   2612.03209v1, conditional on OpenAI SH. Degree-6 hexagonal $C_6$,
   degree-12 genus-0 cover $R$ (2-full free fibre) kills even
   $n\ge16$ for $m=3$ leaving $n\in\{6,8,10,12,14\}$ — note: that is
   $n=2t$, i.e. $t\le7$, **different slice** from our $t=17$–$19$
   ($n=34$–$38$) already past tail; do not import thresholds blindly.
   $C_{12}$ over $\mathbb Q(\sqrt3)$ for powerful repunits.
   Lean zero-sorry conditional assembly v4.33.1.
   https://github.com/robertkohahimn/goormaghtigh-powerful-repunits ,
   https://hexagonmath.org/pdf/2612.03209v1
4. **Hexagon 2612.03306** (Codex, no human check declared): spectral
   + Padé + sieves $\to$ 713 $\to$ 17 length pairs, conditional
   (explicit abc). https://hexagonmath.org/2612.03306
5. **Optimal cyclotomic covers** Hexagon 2612.03207: classification
   $N=M\in\{12,24,30,42\}$ positive gain; pentagonal $N=5/\mathbb Q(\sqrt5)$,
   hexagonal $N=3/\mathbb Q$ minimize root degree. Conditional.
   https://hexagonmath.org/2612.03207
6. **Baker / linear forms in logs, Lean**: Perassi qualitative Baker
   (Claude agents, Bertrand–Masser route, no bound);
   Baker–Wüstholz leaderboard statement still `sorry` in prompt,
   several AI provers claim accepted solutions (unverified here);
   ABC-RESEARCH claims effective arch+p-adic Baker, 0 sorry
   (Gemini, unrefereed, 235k LOC claim). Leads only.
   https://lean-lang.org/eval/problems/bakerWustholz_linearForms_logs/ ,
   https://github.com/Miyamoto-Renya/ABC-RESEARCH ,
   https://leanweekly.news/2026-12-04/
7. **DeepMind AlphaProof Nexus**: 9/353 Erdős, Lean search; strengths
   combinatorics/NT where Mathlib mature, analytic NT untouched.
   No height-bound library to import. Method lesson: evolutionary
   sketch + compiler feedback, not new inequality.
8. **Mathlib heights**: `AdmissibleAbsValues`/`Northcott` emerging
   (Stoll talk Mar 2026); no spectral, no Baker, no Dedekind-zeta FE
   for general $L$. http://mathe2.uni-bayreuth.de/stoll/talks/Brig-2026-print.pdf

## 2. Moonshot ideas (ranked, each with kill-test)

### M5.1 Two-orientation / conjugate-pair averaging (Tariolle transplant) ★
Our $F$ loses $R/(2t-1)$ + arch cost asymmetrically in $y\leftrightarrow$
reciprocal / $x-\omega\leftrightarrow x-\bar\omega$ in $\mathbb Z[\omega]$.
Apply hg inequality to both orientations of the algebraic mark
$Q$ and $\bar Q$ (and $y\mapsto y^{-1}$-dual flag), sum: prime
multiplicities in $\Phi_d(y)$ get uniform coefficient regardless of
which factor $\alpha_d,\bar\alpha_d$ absorbs them — exactly Tariolle.
*Test (cheap, numeric):* recompute $S,R$ under symmetrized profile;
kill if $\Delta S<0.001$ (C19 needs slope $+0.0008$, t18 $+0.0044$
for $M\le29$ is $\Delta S$ same order). This is the only idea with
Lean-checked precedent at same constants scale.

### M5.2 Algebraic flag over $\mathbb Q(\omega)$ instead of $\mathbb Q(\sqrt{-3})$ rational flag
$x^2+x+1=N_{\mathbb Q(\omega)/\mathbb Q}(x-\omega)$; inert
$p\equiv2\pmod3$ never divide $R_{2t}(y)$ (already audited).
Use Thm 10.2 independent-order algebraic flag with flag = $\omega$-line,
orders varying per interval: gain = primes $p\equiv1\pmod{2t}$ splitting
$\Phi_{2t}$ excluded/forbidden roots counted at algebraic, not rational,
height. *Test:* price $\Delta S$ from forbidden-root density
$\varphi(2t)/(2t)$ at $t=17,18,19$ vs current $S$; kill if gain
$<0.01$ after balance-rule penalty (no line $>$ half).

### M5.3 Cover shopping: $C_6$ / $R$ (deg-12) / $C_{12}$ / pentagonal, per-$t$
Pham $R$ has 2-full free fibre; our fibre is $\Phi_{2t}(y)$-powerful-ish.
Search small covers $z^N=\varepsilon A/D$, $N\in\{3,5,6,12,24,30,42\}$
(classified positive-gain set) with $A$ = cyclotomic factor
$\Phi_{2t}(y)$ or $\Phi_t(y^2)$-balanced pair at t18
($(y^{18}+1,(y-1)R_{18}(y))$, $(y^3,R_{12}(y^3))$).
*Test:* SDP/numeric optimizer over frequency profile per cover,
exact-rational rounding, report $(S,R,C)$ triple; kill cover if
$F(19)$ gain $<0.007$ or balance violated. Automation: profile
optimization is convex-ish — let optimizer, not hand constants, search.

### M5.4 Variable order = $t$-dependent order schedule
Current shape fixes order; Thm 3.3 allows order change per frequency
interval. Near critical $t_{\rm crit}\in(18,19)$, small slope gain
leverages huge $M$ change. Optimize order schedule $k(u)$ jointly
with profile $g$ (Rayleigh-quotient style, cf. BDDF $g^*$).
*Test:* continuous relaxation upper bound on $\Delta S$; if ceiling
$<0.0008$, C19 spectral route dead, stop. If $\ge0.005$, t18 finite
$M$ plausible, t17 still needs $0.009$ slope — price honestly.

### M5.5 Exact local-factor audit (no double-count) + $p=3,5$ disks as spectral intervals
Branch A $v_2\ge2,v_3\ge1$; t18 $y\equiv0,1\pmod5$ only.
Instead of subtracting $\Delta_{\rm loc}$ from $C$, insert $2,3,5$
as *active intervals* with known local proximity $G_v$ in hg sum —
may legitimately raise $S$ (not lower $C$). *Test:* recompute
assembled $C,S$ from hg source with/without; kill if $\Delta F$
is exactly the double-counted amount.

### M5.6 Spectral + QR hybrid certificate (don't need $M\le29$)
At $M_{19}=35.45$, GMP `Nat.land` binary-tree sieve est. 4–13 CPU-h,
16–32 shards. Moonshot: meet-in-the-middle CRT / inclusion via
covering-set primes $p\equiv1\pmod{38}$ (37 forbidden classes at
$p=191$) to cut wheel density another $10$–$100\times$, making
35.45 single-file. *Test:* exact wheel density with joint QR×Φ
counts (never $2^{-K}$; small primes kill nothing, e.g. t18 $p=7,37$);
kill if density gain $<10\times$ at $W\le10^9$.

### M5.7 Baker fallback for t17/t18 (independent of spectral)
$x-\omega=\prod\alpha_d$ coprime in $\mathbb Z[\omega]$ $\Rightarrow$
linear form in logs of units/$\alpha_d$ small. Effective Baker
(arch + 3-adic) could bound $\log y$ finite even where $F<0$,
likely astronomically large — useful only if constants beat
$10^{15}$ after LLL reduction (de Weger). *Test:* price with
Baker–Wüstholz constants at degree 2, $n_{\log}\le4$; kill if
reduced bound $>e^{36}$. Do not import ABC-RESEARCH claims unchecked.

### M5.8 Padé / auxiliary polynomial (Hexagon 2612.03306 transplant)
Padé approximants to $(1-y^{2t})/(1-y)$ vs $(x-\omega)$ relation
give extra Diophantine approximation exponent beyond spectral.
*Test:* exponent gain vs $F$ deficit 0.009/0.084; likely t18-only.

## 3. Recommended test order (parent executes after theories merge)

1. M5.4 ceiling computation (1 script, kills/confirms all spectral).
2. M5.1 symmetrized $S,R$ recompute.
3. M5.5 local-interval audit (guard double-count).
4. M5.3 cover optimizer for $N\in\{6,12\}$ at t19 only.
5. M5.6 wheel density exact joint count.
Each: RESULT line with $\Delta F(t)$, $M_t$, closes=0/1, delta_paid=0.
Success criterion: $\Delta F(19)\ge0.0071$ ($M\le32$) = C19 unconditional
path; $\Delta F(18)\ge0.078$ = t18; t17 spectral presumed dead unless
$\Delta F\ge0.154$ — R6/GRH($\zeta_L$) remains t17/t18 fallback.

## 4. Failure modes / rules

- Conditional-on-SH $\ne$ Lean-checked; only cyclic specialization +
  Tariolle/Beral-style uses are kernel-checked. Quote strength whole.
- Pham $n\ge16$ elimination is $n=2t$ slice, not our $t\ge17$.
- Never $2^{-K}$ QR pricing; exact per-prime survival, joint QR×Φ.
- $\Delta_{\rm loc}$ subtraction = double-count unless re-derived in hg.
- Balance rule: any profile with one line $>$ half weight is invalid
  under Thm 3.3 — optimizer must enforce it.
- Baker/ABC-RESEARCH/leaderboard claims: audit statement + axioms
  before any use; qualitative Baker gives no bound.

Friction: external formulas stripped in several sources; constants
above are in-repo audited values, external gains labelled estimates.
Rule: every spectral claim ships $(S,R,C,F,M)$ + balance check +
Lean-checked vs manuscript label.

---

# Rank t06

# T06 — QR sieve in the Lean kernel (moonshot 6)

Status: research note, closes=0, delta_paid=0, GRH labels unchanged.
No git/heavy run made for this note. All numbers below are either
in-tree audit RESULTs or arithmetic on them, labelled as such.

## 1. The idea in one paragraph

For `C_t : X^2 = f_t(y) := 4*R_{2t}(y) - 3`, any integer solution
forces `Legendre(f_t(y), p) ∈ {0,+1}` for every odd prime `p`
(Weil QR obstruction). Each prime kills roughly half the residues
`y mod p`. Branch class + Jacobi `(8t-3, y-1) = +1` + QR at ~59
primes `p ≤ 293` gives exact combined densities (CRT, coprime
moduli, measured per-prime survival — never `2^{-K}` pricing;
`drafts/qr_wheel_audit.py`, EXIT:0):

```
t=18 (Branch A y≡0 mod 12)   density 2.348e-17, expected survivors < e^36: 0.101
C19  (Branch B y≡20 mod 36)  density 3.262e-19, expected survivors < e^36: 0.00141
```

Expectation < 1 is not a proof. The moonshot: turn the sweep of
`[12, Y]`, `Y = e^{M_t}`, into a kernel computation. Lean's kernel
hands fourteen `Nat` literal operations to GMP — add, sub, mul, div,
mod, gcd, beq, ble, **land, lor, xor, shiftLeft, shiftRight**, pow —
so a bitmask sieve written purely with `Nat.land`/`shiftRight` on
literal masks runs at GMP speed inside `decide +kernel`, with no
`native_decide` axiom (forbidden here and by LTS). External
precedent: a 2026 celestial-mechanics formalization checks 3,418
certificates exactly this way (`decide +kernel`, checker arithmetic
restricted to the GMP-accelerated ops, 7.6 CPU-hours total, no
compiler trusted) — proof by reflection: prove the checker sound
once, let the kernel replay it. DeepMind's AlphaProof Code
(2026, ~4–6.5M lines Lean for Signal) is the same lesson at scale:
untrusted generation, tiny kernel as judge; the residual risk is
specification, not evaluation. Conversely `bv_decide` and
`native_decide` assert evaluation through an extra axiom — both
disqualified. Lean's experimental kernel VM (lean4 PR #16493,
Nov 2026) would make this trivial but is not in Lean 4.34.1 / the
LTS pin; do not design against it.

## 2. Where it can and cannot apply (hard gates)

Spectral height (`drafts/spectral_m_audit.py`, EXIT:0):
`F(t)*log y ≤ C`, `F(17)=-0.08433`, `F(18)=-0.00870`,
`F(19)=+0.06629`, so

```
M17 = M18 = ∞        (no finite Y to sweep — sieve irrelevant)
M19 = 35.45          (Branch B, C=2.35; only live target)
```

Corrections to external versions of this proposal, both load-bearing:

- **C19 is Branch B** (`y≡20 mod 36`), not Branch A. Any wheel
  built on `12 ∣ y` for C19 sieves the wrong residue set. The
  correct wheel modulus must carry the mod-36 class (and the
  Jacobi period `4*149` must be handled coprimely or folded in
  explicitly; `p=149` and `p=3` are excluded from the QR product
  in the audit for CRT exactness).
- **Half-kill per prime is false at small p**: t18 survival is
  `7/7` at p=7, `37/37` at p=37, `12/13` at p=13. Measured QR
  density to 293 is 318× (t18) / 13.4× (C19) larger than `2^-59`.
  Prime selection must use exact `surv(p)` counts.
- **QR×Φ overlap**: the `Z[ω]` norm exclusion at `p≡2 mod 3`
  lives mod `p^2` at the same prime as QR mod `p`; joint/separate
  ratio measured 3.70 (t18) / 1.68 (C19) for p≤101. Multiplying
  separate survivals overstates sieve power. A joint mask is
  legal (period `p^2`) but must be priced as such.

## 3. Pricing (arithmetic on audit densities, not a benchmark)

Block model: prefilter wheel (branch+Jacobi+small QR) leaves
density `ρ_W ≈ 0.013` of integers as candidate bits; tile each
further QR prime into a `2^20`-bit mask by repeated doubling
(`lor`/`shiftLeft`, ≤16 doublings), `land` masks per block,
early-exit when accumulator is 0. Blocks `≈ ρ_W * e^M / 2^20`:

```
M19 = 35.45   Y=2.49e15   blocks≈3.1e7   @1ms/blk 8.6h    @0.1ms/blk 0.86h
M19 = 32.5    Y=1.30e14   blocks≈1.6e6   @1ms/blk 27min   @0.1ms/blk 2.7min
M19 = 32.0    Y=7.90e13   blocks≈9.8e5   @1ms/blk 16min   @0.1ms/blk 1.6min
M19 = 31.0    Y=2.90e13   blocks≈3.6e5   @1ms/blk 6min    @0.1ms/blk 36s
```

LTS single-file budget is 30 min / ~7 GB. So the sieve closes C19
unconditionally **iff** (a) spectral tightening pulls `M19 ≤ ~32`
(slope gap to M=29 is `F +0.0147`, i.e. slope `+0.0008`; to M=32
roughly half that — the only plausible tightening target in the
family), **or** (b) measured kernel throughput beats 0.1 ms/block
at M=35.45, **or** (c) sharding is accepted outside single-file
LTS (16–32 parallel Lean targets; does not satisfy LTS as-is).
Expected survivors at M=32 are `2.6e-5` (C19), so a completed
sweep finding only known points is overwhelmingly likely — the
risk is purely kernel throughput and the height bound, not
arithmetic surprise. Note `y=0` is a genuine point: no covering
system kills all integers, the sweep must be over the bounded
interval with known points carved out explicitly.

## 4. Moonshot variants worth testing (ranked)

1. **Benchmark first, theory second.** The entire proposal hinges
   on one unmeasured constant: ms/block in the 4.34.1 kernel.
   `C19QRSieveBench.lean`: soundness lemma (mask bit j = QR
   condition at `y = r + W*j`, proved once), mask generation
   in-kernel from the prime list (no giant literals — AST/RAM),
   binary splitting tree over blocks (depth ≤25; unary `Nat.rec`
   stack-overflows), `decide +kernel` at 10^3/10^4/10^5 blocks,
   report wall/RSS per block. Mutations: flipped mask bit,
   wrong branch class, dropped prime must each fail.
2. **Prime-set optimisation, not p≤293.** Kernel cost ≈
   blocks × primes-evaluated-before-early-exit. Choose primes
   minimising exact `surv(p)` per tiling cost, searching p up to
   ~10^5 for Weil-deviation outliers (`surv ≈ 1/2 - O(t/√p)`,
   best maybe ~0.35), ordered by kill rate. Exact counts only;
   a prime with `surv=1` (p=7, 37 at t18) is pure overhead.
3. **Block-width sweep.** `2^20` bits = 128 KB is an L2 guess.
   Measure `2^16 / 2^20 / 2^24 / 2^28`: wider blocks amortise
   kernel term overhead per `land` but exceed cache and inflate
   mask-shift cost (`shiftRight` by `kL mod p` per prime/block).
   The optimum is empirical; GMP `mpz_and` is linear, kernel
   dispatch is not.
4. **Joint QR+Φ masks** at `p≡2 mod 3` with period `p^2`, priced
   by exact joint counts (see overlap correction above). Only
   worth it if variant 2 shows prime count, not block count, is
   the bottleneck.
5. **Adaptive CRT decision tree (true moonshot).** Instead of a
   linear sweep, recursively split residue classes, choosing at
   each node the prime maximising kill given the class; leaves
   are classes killed by a named prime. If adaptivity prunes
   enough, certificate size could beat `ρ_W*Y/2^20` blocks.
   Failure mode: branching factor p per level usually swamps
   the halving; needs a small simulation before any Lean.
   Expectation-not-proof applies to the simulation too.
6. **Spectral slope +0.0004–0.0008 for C19** is the multiplier
   on everything above (each `ΔM=-1` is 2.72× fewer blocks).
   Cheaper than any kernel trick if the hg constants have slack;
   `F(19)` is small precisely because 19 sits just above
   `t_crit ∈ (18,19)`. No version of this rescues t17/t18
   (`F<0`: constant/local-lift improvements are irrelevant,
   `Δ_loc` subtraction would double-count the assembled C).

## 5. Failure modes / acceptance

- `decide` without `+kernel` may elaborate-evaluate and blow
  stack/RAM differently; acceptance run must state the tactic
  form, wall, peak RSS, head sha, EXIT, and axioms
  (propext/Classical.choice/Quot.sound only — grep for
  `native_decide`/`bv_decide` is not sufficient, whitelist axioms).
- Mask literals as `List Int`/`List Nat` ASTs will OOM
  elaboration at scale; masks must be generated by kernel
  computation from small data (prime, residue pattern) or packed
  as single `Nat` literals.
- Soundness lemma must pin: branch class (B for C19), Jacobi
  sign convention with `gcd(y-1,149)>1` kept (not silently
  dropped), known-point carve-out, interval endpoints
  `Y = floor(e^{M19})` derived from the spectral theorem
  statement actually proved, not the audit float.
- A completed sweep at M=35.45 in shards is a valid in-repo
  unconditional C19 closure but not LTS-submittable single-file;
  label strength exactly, never bare "promoted".

## 6. Next artefact

`drafts/C19QRSieveBench.lean` (variant 1) + exact `surv(p)`
prime-selection table to p≤10^5 (variant 2, light Python).
Gate: if measured throughput ≥0.5 ms/block and no spectral
tightening lands, C19 sieve is shard-only and R6(19) stays the
LTS route; if ≤0.1 ms/block, M=35.45 single-file is live and
this becomes the C19 main line. t17/t18 remain R6-or-new-kernel
regardless — the sieve does not touch them.

Friction footer: external wheel pricing assumed Branch A for C19
and half-kill at every prime; rule — branch class asserted and
exact per-prime survival counted before any block arithmetic,
joint QR/Φ counts at shared primes, never `2^{-K}`.

Sources: in-tree `drafts/qr_wheel_audit.py`,
`drafts/spectral_m_audit.py` (both EXIT:0, RESULTs quoted);
reflection/`decide +kernel` GMP precedent
https://hexagonmath.org/pdf/2611.00392v1 ; kernel VM (not in pin)
https://github.com/leanprover/lean4/pull/16493 ; AlphaProof Code
https://deepmind.google/documents/36/Formal_Verification_of_Signal_6_1.pdf

---

# Rank t11

# Moonshot 11 — LLL / BKZ class-group certificates

Status: RESEARCH ONLY. `delta_paid=0`, GRH labels unchanged, closes
nothing. No git, no Lean check, no heavy CAS run for this file.
Target: Goormaghtigh R1.H2, fields `K_t = Q[z]/(g_{2t})`,
`n = 2t-1`, `r1 = 1`, `r2 = t-1`. Need (WEAK)
`delta_class(t) <= B_t`, honest slack
`t9=2, t10=5, t11=4, t12=2, C13=8, t14=5, t15=7, t16=8, t17=7,
t18=4, C19=9`; `delta_unit=0` everywhere. t9 already
`delta_class=0` by `bnfcertify=1`. BDDF numeric gate closes
t9/t12, pairing landed t10/t11/C13, t14–t16 feasible at
`B0 <= 6e6`, t17/t18/C19 BDDF-dead (deficits 18–29).

## 0. Thesis, in one paragraph

LLL does **not** solve the class-group problem here: it cannot prove
generation of `Cl_S(K)/2Cl_S(K)` by a feasible factor base (that is
the analytic half — Minkowski infeasible, Bach circular, BDDF/Poitou
the live route). What LLL/BKZ *can* do, and what no current lane
does, is turn the **relation / saturation half** and the
**witness-production half** into small, kernel-checkable integer
certificates: (A) certified 2-saturation of the relation lattice by
Fincke–Pohst enumeration in LLL-reduced ideal lattices, in the
spirit of the new Lean p-saturation certificates; (B) BKZ mining of
short elements of prime ideals to produce BDDF pairing witnesses
`alpha*alpha' = +/- p` (or paired `q`) with *small coefficients*,
shrinking the Lean witness-checking cost that is the real gate at
t12 (148,992 witnesses) and t14–t16. The external-candidate +
verified-checker pattern is now available in Lean itself (HexLLL),
so the LTS file never trusts PARI/fplll and never runs LLL in the
kernel: it checks a unimodular transform, a Gram matrix, and
rational Lovász/size-reduction inequalities. Moonshot claim: (A)+(B)
make the BDDF route's finite certificate *cheaper to check than to
produce*, and give an independent, GRH-free saturation proof for
the 2-part that does not pass through `bnfcertify` Phase 1.

## 1. What LLL cannot do (do not re-propose)

- **Generation.** Every class has an integral representative of norm
  `<= M_K = (n!/n^n)(4/pi)^{r2} sqrt|d_K|` (Minkowski, in Mathlib as
  `NumberField.minkowskiNormBound` /
  `exists_ideal_in_class_of_norm_le`). `log10 M_K ~ 9.9` at t9,
  `~15.7` at t12: enumerating prime ideals to `M_K` is dead beyond
  t9, and the factor base would be astronomically larger than any
  relation search. LLL does not shrink `M_K`.
- **Bach bound** `12 (log|d_K|)^2` generation is GRH-conditional;
  invoking it to remove GRH is circular. It is exactly what
  `bnfinit` assumes and `bnfcertify` Phase 1 verifies by brute
  force over primes (t9: bound 47,685,028, 1050 s, success;
  t12 diag cap600 reached only p=5,044,021, 0.00053% — infeasible).
- **Analytic index bounds** (Louboutin/Odlyzko standalone) already
  killed at root discriminants 63–171; LLL does not strengthen them.
- **t17/t18/C19 rescue.** BDDF deficit 18–29 is a prime-sum
  (information) deficit, not a search deficit: smooth-cofactor
  mining gained W=0.27 against a 36.3 post-census deficit at t17.
  Better lattice reduction finds the same witnesses faster; it does
  not create the missing `exp(36/4) ~ 8700x` of prime weight.
  Anyone selling LLL as a t17 fix is selling speed as mass.

## 2. External research (2026 state)

### 2.1 Hex / HexLLL — verified LLL in Lean 4 (the key find)

`leanprover/hex` (Kim Morrison; dev monorepo `kim-em/hex-dev`) is a
verified computational-algebra library in Lean 4: Mathlib-free
computational cores with separate `*-theory` Mathlib-facing APIs.
Relevant components: `HexLLL`/`HexLLLTheory`, `HexGramSchmidt`,
`HexNumberField`, `HexMatrix`, `HexDeterminant`. Public LLL entry
points keep two paths with an identical post-condition
(`isLLLReduced B' delta (11/20)`, same lattice, short-vector bound):
a **certified external-candidate dispatch** (provider proposes
`B', U, V`; `certCheck B B' U V delta (11/20)` verifies) and, when
no candidate certifies, an exact native reducer. This is precisely
the architecture LTS needs: untrusted fast reducer outside, small
exact checker inside.

Caveats, whole: (i) hex-dev tracks current Lean (search result says
v4.37.0) vs our pin v4.34.1 / Mathlib `d13f23b7` — porting or
vendoring the checker is work, and LTS single-file rules forbid the
dependency anyway, so we copy the *checker design*, not the import;
(ii) `by decide +kernel` side conditions in their examples are fine
for us only if they stay kernel `decide` on small data — no
`native_decide`, ever; (iii) Hex certifies reducedness of an integer
basis, not anything about ideals: the ideal-lattice Gram matrix and
its identification with `K_t` arithmetic are ours to build.

Sources: https://reservoir.lean-lang.org/@leanprover/hex ,
https://github.com/kim-em/hex-dev

### 2.2 Chavarri Villarello–Dahmen — certifying class groups in Lean

"Formally certifying number field invariants" (arXiv:2607.26230,
Jul 2026): Lean 4 certification of discriminant, signature, unit
group mod p-th powers, and class group structure, verifying hundreds
of LMFDB entries; Sage script emits certificates + Lean proofs;
repo `CertifyingInvariantsNF`. Two design points transfer directly:

1. **Delegate relation-finding to CAS, verify relations in Lean.**
   Their text is explicit that finding relations (ideal factoring +
   LLL) is the expensive part and is delegated; Lean checks that
   the relations hold. Same split as HexLLL's certCheck.
2. **p-saturation certificates.** To certify
   `Cl(O_K) ~= prod Z/n_i` they certify, prime by prime, that the
   presented relations are p-saturated: if
   `prod J_i^{a_i} = (b)` and `n_i | p*a_i` for all i then
   `n_i | a_i`. We need only **p = 2**, and only an upper bound on
   the 2-rank defect (`<= B_t`), not the full structure — a strictly
   weaker certificate than theirs. Their factor base is Minkowski
   (infeasible for us, §1); ours must come from BDDF generation
   (numeric t10–t16, Poitou Lean owed). The saturation machinery is
   the reusable part; the generation bound is not.

Also noted there: Hex announced as the Lean LLL library; prior
verified LLL is Isabelle/HOL (Divas–Thiemann–Yamada lineage) with
the same certified-checker approach running ~10x faster than the
fully verified algorithm and faster than Mathematica — evidence the
checker pattern, not in-kernel reduction, is the right shape.
Sources: https://arxiv.org/pdf/2607.26230.pdf ,
https://pmc.ncbi.nlm.nih.gov/articles/PMC7413592/

### 2.3 Anthropic formal-math lattices — reductions, not algorithms

`anthropics/formal-math/lattices` (Nov 2026): Lean 4 formalization
of four lattice-cryptography papers (quasi-polynomial quantum
algorithms, SVP reductions to SIS/SIVP/LWE/GapSVP, dual-attack
converses, PKE from GapSVP), 132 main theorems, standard axioms
only, Mathlib pin `d13f23b7` — *our* pin. Useful as: (a) proof that
large lattice formalization is feasible at our toolchain;
(b) possible source of Gram–Schmidt / successive-minima lemmas.
Not useful as: an LLL implementation or class-group input — it
formalizes asymptotic reductions for quantum word RAM, no concrete
reduction algorithm, no number fields. Do not cite it as LLL
infrastructure. Source:
https://raw.githubusercontent.com/anthropics/formal-math/HEAD/README.md

### 2.4 Classical algorithmics (what PARI already does)

Buchmann/Hafner–McCurley: factor base `B(T)` = prime ideals of norm
`< T`; random products `I` of factor-base ideals; LLL on the
Minkowski embedding of `I` produces a small-height `alpha in I`;
`J = I/(alpha)` factoring over the factor base gives a relation;
Smith normal form of the relation matrix gives the presented group;
stopping via analytic `hR` estimate (GRH). PARI `bnfinit` is this;
`bnfcertify` removes GRH by verifying generation up to the Bach
bound (Phase 1) plus unit saturation (Phase 2). `idealred` is
LLL-reduction of an ideal. So "use LLL for class group" is not new
— it is the incumbent. The moonshot is only in *certifying* its
output in Lean at the 2-part, and in *mining witnesses* with BKZ
instead of per-prime `bnfisprincipal`.
Sources: https://www.math.u-bordeaux.fr/~kbelabas/research/OnBach.pdf ,
https://pari.math.u-bordeaux.fr/dochtml/ref-stable/General_number_fields.html

## 3. Moonshot A — certified 2-saturation by ideal-lattice enumeration

Setup. Factor base `P` = prime ideals of norm `<= X` (X at Bach
scale, generation supplied separately by BDDF/Poitou, never by
Bach). Relation lattice `R_X <= Z^P` from smooth principal ideals
`(alpha)`, `alpha` found by LLL/BKZ on ideal lattices (CAS side,
untrusted). Presented group `Z^P / R_X` surjects onto the subgroup
`H_X <= Cl_S(K)` generated by `P`. Defect decomposition (already in
`drafts/design_delta_class_fix.md` Route 3):

```text
delta_class <= [2-rank defect of Z^P/R_X vs H_X]   (relations)
             + dim_{F2} (Cl_S(K)/H_X,S)[2]          (generation)
```

BDDF addresses generation. This moonshot addresses relations:
prove `[R_true : R_X]` is **odd**, i.e. `R_X` is 2-saturated, so
the 2-parts of presented and true groups agree.

Why 2-saturation is a finite enumeration. A saturation defect at 2
is a vector `v in R_true \ R_X` with `2v in R_X`. Mod `R_X` there
are only finitely many such cosets: they are the 2-torsion of
`Z^P/R_X`, computable by Smith normal form; count `2^s` with
`s = dim (Z^P/R_X)[2]`, expected small (computed clgp is trivial or
order 2 at our fields, so `s` should be 0–2 if relations are
complete). For each candidate coset representative `v`, set
`A_v = prod p^{v_p}` (fractional ideal, S-primes allowed with the
usual quotient care). Then `v in R_true` iff `A_v` is principal.
So saturation = **non-principality certificates for finitely many
explicit ideals** `A_v`, plus principality witnesses for the ones
that are principal (which then enlarge `R_X` and restart).

Non-principality by certified enumeration. If `A = (beta)`, then
after multiplying by a unit, `beta` can be balanced in the log
embedding: `|log|sigma(beta)||` bounded by the covering radius of
the log-unit lattice (dimension `t-1`, regulator known from
computed units; `delta_unit=0` says the unit lattice is already
2-saturated, which is exactly the input needed). Hence a generator,
if it exists, lies in an explicit ellipsoid in the Minkowski
embedding of `A`: `T2(beta) = sum_v |sigma_v(beta)|^2 <= C(A, R_K)`.
LLL/BKZ-reduce a Z-basis of `A` (as a lattice under `T2`, Gram
matrix exact rational from the integral basis — we have the
2-maximal order `R_2` with explicit basis
`{1,...,z^{t-1}, z^t/2,...,z^{2t-2}/2}`, and odd-index maximality
data from exporters); Fincke–Pohst enumerate all lattice vectors in
the ellipsoid; check none has `|N(beta)| = N(A)` with the right
ideal factorization. If enumeration is empty of generators, `A` is
non-principal. Certificate = reduced basis + unimodular transform +
Gram matrix + enumeration tree bounds; Lean checks integer/rational
arithmetic only. This is the Chavarri–Dahmen saturation idea with
the discrete-log step replaced by geometry-of-numbers enumeration,
which is where LLL actually earns its keep: reducedness bounds the
enumeration tree.

Honest pricing. Dimension `n = 19..37`. Ellipsoid radius from unit
balancing grows like `exp(O(R_K^{1/(t-1)}))`; regulators at our
fields are large (t12 `R ~ 8.9e13`), so `C(A,R_K)` may make
enumeration explode even after BKZ-20/30. This is the kill risk and
it is measurable cheaply at t10/t11 before any Lean work (test T1
below). Mitigations if radius is too big: (i) enumerate in the
*log* lattice cosets instead (closest-vector in log-unit lattice,
dimension `t-1 <= 18`, BKZ feasible); (ii) use norm-equation
sieving: `beta in A`, `N(beta) = +/- N(A)` is a Thue-type equation,
LLL on the coefficient lattice with norm constraint via
`alpha*alpha' = +/- N(A)` Kronecker form we already check;
(iii) restrict to cosets `v` that actually occur — if `s = 0`
(presented group has no 2-torsion beyond computed), saturation is
vacuous and Moonshot A is unnecessary at that field. Check `s`
first; it is free.

What it buys if it works: an unconditional, Lean-checkable proof
that the relation lattice's 2-part is exact, independent of
`bnfcertify` Phase 1/2 and of Poitou. Combined with BDDF
generation (Poitou Lean still owed) it pays `delta_class <= B_t`;
combined with a *future* generation proof it is the other half.
Alone it pays nothing — say so in every report.

## 4. Moonshot B — BKZ witness mining + coefficient shrinking

BDDF payment needs, per certified prime ideal `p` (norm `q`), a
witness `alpha in p` with `(alpha) = p * a` where `a` is S-smooth
or paired (`a = q'` another certified prime), checked in Lean as
`alpha*alpha' = +/- q*h` in `Z[z]/(g_{2t})` (Kronecker packing,
`drafts/kronecker_checker.lean`, `PoitouGateAndChecker.lean`).
Current production: PARI `bnfisprincipal`-style pairing per prime
(t9: 5,144 candidates; t12: 148,992 witnesses; t14–t16 will need
comparable counts at `B0` 5–6e6). Two costs bind: CAS time per
prime, and Lean kernel time/RAM per witness, which scales with
coefficient size of `alpha, alpha'`.

BKZ mining. For each prime ideal `p`, take a Z-basis of `p` in the
Minkowski embedding, BKZ-reduce (block 20–30, dimension `n<=31` for
t<=16 — trivial for fplll), and enumerate short vectors. Each short
`alpha in p` has small `|N(alpha)| = q * |N(a)|`; factor `|N(a)|`:
if S-smooth or a single prime `q'`, it is a witness. One reduction
yields *many* candidate alphas (all short vectors, not one
principal generator), and shortness in `T2` correlates with small
coefficients in the power basis after the fixed linear change —
directly shrinking Kronecker witness size. Expected wins:
(1) amortized CAS cost per witness down (one BKZ + enumeration vs
one `bnfisprincipal` per prime); (2) coefficient bit-length down,
hence Lean checking cost down — measure both (test T2).
(3) Yield at t14–t16 where `rho_needed ~ 0.94–0.98`: pairing must
succeed for almost every candidate prime; short-vector enumeration
gives multiple shots per prime instead of one.

Coefficient shrinking as a standalone trick. Even for existing
witnesses (t12's 148,992), replace `alpha` by `u*alpha` for units
`u` chosen by closest-vector in the log-unit lattice to balance
embeddings, then LLL-reduce the coefficient vector modulo the
relations lattice of the ideal. Witness identity
`alpha*alpha' = +/- q*h` is preserved up to unit norm `+/-1`
(absorbed in sign; `N(u)=1` for our `u_2`, check per unit).
If mean coefficient bits drop by >= 20%, Lean gate cost drops
materially with zero new mathematics. Measure on banked t12
records first (test T3) — but note t12 records live in GHA
artefacts, not in-tree; regenerate a 512-witness chunk.

Lean side. Checker already designed (`PoitouGateAndChecker`:
packed Nat witnesses, digit-bound guard, naive fallback). LLL
certificate format to add, HexLLL-style: basis `B`, transform `U`,
inverse `V`, check `U*V = I`, `B' = U*B`, Gram `G = B'^T B'`
(exact integers if basis integral in the embedding coordinates we
choose — use coefficient lattice with Gram from trace form
`Tr(alpha*conj(alpha))` to stay integral), size-reduction
`|2*mu_ij| <= 1` and Lovász inequalities as rational comparisons
via Gram determinants (fraction-free). No floats, no
`native_decide`, chunked `decide` on bounded ints. LOC estimate:
checker 300–500, Gram/trace-form identification for `K_t`
200–400, enumeration-tree checker (Moonshot A) 500–900. All
single-file compatible, minimal imports.

## 5. Test plan (parent to dispatch; kill criteria pre-registered)

- **T1 (saturation radius probe, t10/t11, CAS only).** Compute
  presented group 2-torsion count `s` from existing relation data;
  if `s=0` at t10–t16, Moonshot A is vacuous — record and stop.
  Else for each candidate `A_v`: LLL/BKZ-reduce ideal basis,
  compute balancing ellipsoid bound `C(A,R_K)`, estimate
  Fincke–Pohst node count. Kill A if estimated nodes `> 1e8` at
  t11 after BKZ-30, or if `C` needs regulator precision we cannot
  certify. Success = node estimate `<= 1e6` at t11, scaling
  measured to t14.
- **T2 (BKZ mining yield, t14 sample).** 1,000 candidate primes
  near `B0=5e6`: compare (a) current pairing: witnesses found,
  wall time, mean coeff bits; (b) BKZ-24 + short-vector enumeration
  (fplll via Sage, or PARI `idealred`+`qfminim`): same metrics.
  Kill B-mining if yield or time is not >= 2x better, or coeff
  bits not smaller. Note PARI/Sage version logging per repo rules;
  RESULT line mandatory, missing RESULT = failure.
- **T3 (coefficient shrinking, t12 chunk).** 512 banked/regenerated
  witnesses: unit-balancing + coefficient LLL; report mean/max
  coeff bits before/after and Kronecker identity re-verified exact.
  Kill if mean bits drop < 20%.
- **T4 (Lean checker prototype).** `drafts/lll_cert_checker.lean`:
  HexLLL-style `certCheck` on integer matrices, toy basis +
  mutation tests (non-unimodular U, failed Lovász, wrong Gram),
  zero imports beyond minimal, no double-quotes/`sorry`/
  `native_decide`. GHA Lean check serialized per repo rules.
  Kill/park if kernel time on a dimension-31 Gram check exceeds
  ~60 s (extrapolates badly to witness counts).
- **T5 (saturation end-to-end toy, t7/C7).** C7 is unconditional
  (`bnfcertify=1`, ker 1): run Moonshot A pipeline there where
  answer is known; enumeration must certify non-principality of
  the right cosets (or `s=0` vacuity) and agree with certify.
  Any disagreement = bug in design, stop and re-derive.

Order: T1+T3 cheap probes first (paper/CAS-light), T2 next, T4/T5
only if a probe survives. No cap extensions, no silent retries;
each test states finite space, per-call price, and RESULT format
up front per agents.md.

## 6. Risks and failure modes

- **Regulator blow-up** (A): balancing radius exponential in
  `R_K^{1/(t-1)}`; likely the killer at t>=14. T1 measures it.
- **Enumeration certificate size** (A): Fincke–Pohst tree as Lean
  data could exceed witness data it replaces. Cap: if certificate
  > 10 MB/field, A is a CAS proof, not an LTS proof.
- **Gram integrality**: Minkowski `T2` Gram in power basis is
  rational, not integral; use trace form or scaled basis (`R_2`
  basis has halves) and track denominators exactly — a single
  missed factor 2 invalidates reducedness claims. Mutation-test.
- **S-quotient care**: `Cl_S` vs `Cl`; S-prime ideals in `A_v`
  factorization and index-269-type primes (C13) must be excluded
  or tracked explicitly, same discipline as BDDF scorer
  (dedupe `(p, r mod p)`, drop S records from `W_reduced`).
- **Toolchain drift**: Hex at Lean v4.37 vs pin v4.34.1; copy
  design, not code, unless a pinned compatible rev is verified.
- **Overclaim**: LLL speedups are not delta payment. Every artefact
  carries `delta_paid=0` until generation (BDDF+Poitou) and
  saturation both land with RESULT+verifier.

## 7. Bottom line

Rank: B (witness mining/shrinking) is engineering with measurable
payoff inside the current BDDF plan — staff T3/T2 first. A
(certified 2-saturation) is the true moonshot: it would give the
relation half of `delta_class` an unconditional Lean certificate
independent of `bnfcertify`, but regulator-driven enumeration cost
probably kills it above t11; T1 decides for the price of a probe.
Neither touches t17/t18/C19, Coleman, or Poitou core; neither
changes the ~83%/~57% judgement today.

Friction footer: brief was one line ("moonshot 11 LLL class
group"); scope reconstructed from parent context (25-agent
theories-h2 swarm) + repo delta design doc. Two web searches failed
mid-task (local worker broken pipe); continued with paper full text
already fetched — rule: fetch primary source early, searches are
discovery only. External 2026 sources (Hex, Anthropic lattices,
Chavarri–Dahmen) are leads with URLs above, not verified in-tree;
verify pins/revs before any code reuse.

---

# Rank t24

# T24 Moonshot: Analytic Class Number — Residue × Computed Regulator

Scope: delta_class(t) <= B_t for Goormaghtigh R1.H2 descent fields K_t
(n=2t-1, r1=1, r2=t-1, w=2, rd 63.48..171.25, B: t9=2,t10=5,t11=4,t12=2,
C13=8,t14=5,t15=7,t16=8,t17=7,t18=4,C19=9). No git, no heavy run here.
Labels whole: delta_paid=0, GRH retained except t9 certify=1, closes=0.
External claims are leads with kill criteria, not settled facts.

## 1. The formula and why the textbook route is dead

Analytic class number formula, kappa_K = Res_{s=1} zeta_K(s):

  kappa_K = 2^{r1} (2pi)^{r2} h_K R_K / (w_K sqrt|D_K|)
  =>  h_K R_K = kappa_K * sqrt|D_K| / (2^{r2} pi^{r2})   [r1=1, w=2]

Textbook analytic bound: Louboutin kappa_K <= (e log|D_K|/(2(n-1)))^{n-1},
equivalently h_K R_K <= (w/2)(2/pi)^{r2} (e log d_K/(4n-4))^{n-1} sqrt(d_K),
then divide by a regulator lower bound (Zimmert/Friedman, R >> exp(cn)).
Pricing at our fields: (1/2)log2|D_K| = (n/2)log2(rd) alone is ~75 bits at
t12 (n=23, rd=94.70) and ~137 bits at C19 (n=37, rd=171.25); the Louboutin
factor adds O(n log log d) bits, Friedman-type R_lower removes only O(n)
bits with small constant. Resulting log2 h_K bound is tens of bits, versus
need h_K < 2^{B+1} (B+1 <= 10) to force dim Cl/2Cl <= B by size alone.
This is the already-recorded death of analytic h_K / Louboutin / Odlyzko
routes; do not re-propose. Sources:
https://tmeemt.github.io/Chest/Articles/Art13.html
https://arxiv.org/pdf/2007.10313 (Garcia-Lee, explicit residue bounds)
https://ddd.uab.cat/pub/pubmat/pubmat_a2007vEXTRA/pubmat_a2007vextrap119.pdf
(Friedman regulator series/lower bounds)

## 2. What is new since that death

### 2.1 Mathlib now has the residue formula (Lean asset)
Mathlib NumberField/DedekindZeta.lean (Roblot, 2025) defines dedekindZeta,
dedekindZeta_residue = 2^nrRealPlaces (2pi)^nrComplexPlaces regulator
classNumber / (torsionOrder sqrt|discr|), and proves
tendsto_sub_one_mul_dedekindZeta_nhdsGT: (s-1) zeta_K(s) -> residue as
s->1+ (Dirichlet class number formula), via ideal-counting asymptotics
Ideal.tendsto_norm_le_div_atTop. So the residue identity is NOT a
from-scratch formalization debt anymore; what Mathlib lacks is (a) Euler
product / prime-ideal expansion with explicit tail, (b) analytic
continuation + functional equation of zeta_K (only s->1+ real limit),
(c) explicit error terms anywhere. Check pin: our Mathlib d13f23b7 may
predate/postdate this file — verify presence at pin before planning.
Source: https://github.com/leanprover-community/mathlib4/blob/a3a10db0e9d66acbebf76c5e6a135066525ac900/Mathlib/NumberTheory/NumberField/DedekindZeta.lean

### 2.2 We already own the two expensive inputs
- Computed regulator + units with delta_unit=0 (odd saturation l=3,5,7
  full rank t9/t12; unit index no prime factor <=7). E.g. t12 regulator
  88947716976483.407 landed in diag log; t9 hR residue ratio 1.002, no
  I_gen>=8 signature (drafts/delta_hR_residue.py). Regulator is not a
  lower-bound abstraction for us; it is a computed number whose only
  uncertainty is the unit index (odd part / saturation).
- Certified splitting data: BDDF witness sets (t12: 148,992 verified
  degree-1 primes to B0=2e6; t9 pairing complete; t10/t11/C13 pairing
  landed). That is exactly the small-prime Euler-factor data that
  Louboutin-style bounds throw away except through the crude factor
  Pi_K(2)/Pi_Q(2)^n (small-prime influence term in TME-EMT summary).

### 2.3 AI-lab analytic stack (context, audited in t01)
OpenAI quasi-RH 7/8 zero-free half-plane is for Dirichlet L and finite-order
Hecke L over Q(sqrt-3), Lean-formalized per repo scope note — NOT Dedekind
zeta of K_t or Artin/Hecke L over K_t. It does not directly bound kappa_{K_t}.
Any use must go through factorization of zeta over a subfield/quotient,
which prime-degree K_t does not have. Recorded to prevent re-proposal.
Source: https://openai-aftermath.mathnt.net/index.php?title=The_quasi-Riemann_hypothesis&oldid=807
QuantQJ/weil-gaussian-lean: Weil explicit formula (Gaussian) + Dedekind
zeta Q(sqrt5)=zeta*L(chi5); template only, degree 2.
Source: https://github.com/QuantQJ/weil-gaussian-lean

## 3. Moonshot ideas (ranked, testable)

### Moonshot A (main): Certify h_K by residue interval / computed regulator
Idea: replace bnfcertify (dead past log10|dK|~30.7 cliff except t9) by an
analytic interval for kappa_K tight enough that
  h_K = kappa_K sqrt|D_K| / (2^{r2} pi^{r2} R_K)
is pinned to an integer, or at least h_K < 2^{B+1} (then dim Cl/2Cl <= B
by size; even weaker: odd part of h_K known + h_K < 2^{B+1} * odd).
Inputs: R_K computed (unit-index uncertainty = delta_unit, already 0 for
2-part; odd index uncertainty scales h_K inversely — must be bounded),
sqrt|D_K| exact from disc formula (verified t=3..19, ring anatomy audit),
kappa_K interval from one of:
  (i) Euler product over prime ideals p<=X with explicit tail.
      log kappa tail ~ sum_{p>X} (deg-1 count)/p ~ log log scale:
      convergence is Mertens-slow; Garcia-Lee give unconditional explicit
      Mertens theorems for number fields with error in n, log|D| — price
      X needed for kappa factor < 2 (or < 8/5 to separate h=1 from h>=8
      at B=2). Prior: X astronomical. Kill criterion: required log X
      exceeds witness B0 already computed (2e6) by >10x with no reuse.
  (ii) Ideal counting: #{a: Na<=X} = kappa_K X + error, explicit error
      (Debaene-type / Garcia-Lee). Same pricing question; counting ideals
      to X in K_t via norm forms may reuse BDDF prime data + multiplicativity.
  (iii) Hecke integral / Friedman series: R_K/w = sum_a g(Na/sqrt|D|) over
      principal ideals (g explicit, one sign change, total positivity).
      Dual form: kappa via theta/Mellin split at u=1 (M2 Hecke theta in
      t01). Rapid convergence in Na/sqrt|D| — but sqrt|D| is e^{~75} at
      t12, so terms Na << sqrt|D| are all in g's small-x regime; price
      how many principal ideals / what precision separates h values.
      This is the same analytic core as Poitou M2; if M2 is built/imported,
      Moonshot A(iii) is a corollary, not a shortcut around it.
Test (cheap, decisive, parent CAS): at t9 (h=2, certify=1, ground truth)
and t12 (computed clgp=1, R landed), compute kappa Euler product to
X=2e6 from existing splitting data, compare log kappa_partial vs log kappa
implied by hR; measure tail decay rate vs Garcia-Lee bound; extrapolate X
for factor-2 kappa at t14-t19. Kill if extrapolated X > 1e12 or tail
bound (not heuristic) cannot certify factor < 2^{B+1}/h_computed.
Payoff if alive: delta_class=0 strong form (not just <=B) for fields where
h_computed small, feeding sigma directly; independent of BDDF/Poitou M1/M3/M4.

### Moonshot B: Small-prime sharpened Louboutin with certified Pi_K factor
Idea: TME-EMT small-prime influence bound replaces kappa upper bound by
kappa <= [Pi_K(2)/Pi_Q(2)^n] * (Louboutin factor), and generalizations use
Euler factors at small primes exactly. Our certified splitting census
gives exact local factors to B0=2e6 at t12. Price: does exact small-prime
factor + computed R_K (not R_lower) already give h_K < 2^{B+1}?
Arithmetic prior: h_K bound = kappa_bound * sqrt|D|/(2^{r2}pi^{r2}R_K);
with R_K computed huge (t12 ~8.9e13) this is far stronger than Friedman
division. At t12: sqrt|D|/(2^{11}pi^{11}R) = kappa^{-1} * h = 1/kappa if
h=1; need kappa_bound < 8*kappa_true. Louboutin kappa_bound vs true kappa
ratio is the whole question — measure it at t9/t12 where kappa_true known
from hR. Kill if ratio > 2^{B+1} at t12 (B=2, need <8) — likely, since
Louboutin bound is (e log d/(2(n-1)))^{n-1} ~ (e*109/44)^{22} ~ e^{42},
while kappa_true is presumably O(1)-O(100). Expected dead; one-line
numeric check prevents re-proposal. Variants with exact Euler factors to
B0 replace e^{42} by tail bound only — that is Moonshot A(i) restated.

### Moonshot C: Brauer-Siegel ratio for L/K instead of K
Idea: assume delta_class > B, L/K unramified elementary 2-extension,
d=2^{B+1}, |D_L|=|D_K|^d, rd_L=rd_K. Analytic class number for L:
kappa_L/kappa_K = prod_{chi != 1} L(1,chi) over quadratic characters of
Cl_S quotient; also = (h_L R_L)/(h_K R_K) * (archimedean/discriminant
factors, explicit). Lower-bound each L(1,chi) (Stark explicit residue
lower bounds: kappa >= 0.36232/sqrt|D| general, Stark-type
kappa > c/(n g(n) |D|^{1/n}) for n>=3, Garcia-Lee summary) and upper-bound
kappa_L/kappa_K via certified split primes (each split prime contributes
local factor (1-1/p)^{-d} to zeta_L vs (1-1/p)^{-1} to zeta_K).
This is BDDF/Poitou in residue clothing: split-prime product to B0 grows
like (log B0)^d / ... versus Stark lower bound decaying polynomially in
|D_L|^{1/n_L}=rd_K. Pricing may differ from BDDF ceiling because residue
at s=1 (not explicit-formula prime sum with f/cosh weights) has different
tail: Mertens for L vs K. Test numerically at t12/t17: log(kappa_L/kappa_K)
implied by split census to B0 vs Stark floor for d=8 (t12, B=2) and
d=256 (t17, B=7). Kill if census product at feasible B0 (<=1e8) does not
exceed floor by margin > tail uncertainty. Note t17 BDDF deficit 36.3
suggests residue version also dead there; t14-t16 are the live cases.
Lean cost if alive: Mathlib residue formula for K and L + Euler product
comparison — still needs Euler product of dedekindZeta (gap 2.1a) and
existence of L (M1 CFT). Not a shortcut; a different inequality shape
sharing the same debts. Value: cross-check BDDF margins independently.

### Moonshot D: Regulator-index analytic certificate (delta_unit odd part)
Idea: Moonshot A needs R_K exact, i.e. unit index I_gen=1, not just
2-part. Friedman series R/w = sum_{principal a} g(Na/sqrt|D|) with g of
known sign pattern gives inequalities from partial sums over principal
ideals generated by known units/elements (u2, -z, D0/D1 elements): if
partial sum already exceeds R_computed/I for I>=3 odd, then I=1.
Existing evidence: t9 hR ratio 1.002 no I_gen>=8 signature. Formalize
pricing: g(x) asymptotics as x->0 (log terms) — principal ideals of small
norm are exactly our witness alpha with |N alpha|=p or pq; BDDF census
doubles as principal-ideal census. Test at t9/t12: Friedman partial sum
over certified principal ideals vs R_computed/3, /5, /7.
Kill if partial sum << R/3 (series mass at Na~sqrt|D|, unreachable).
Payoff: removes odd unit-index uncertainty from Moonshot A and from
bnfcertify-style arguments generally; delta_unit strong form.

### Moonshot E: Lean residue-formula instantiation as LTS packaging asset
Idea: even if analytic bounds pay nothing, Mathlib dedekindZeta_residue +
tendsto formula, instantiated at K_t (disc formula, r1=1, w=2), gives a
checked Lean statement h_K R_K = kappa_K sqrt|D_K|/(2pi)^{r2} with kappa_K
defined as limit — a clean interface where a future kappa interval
(Moonshot A) or L/K ratio (Moonshot C) plugs in, replacing ad-hoc
PoitouBDDFHyp-style Props for the class-number side. Test: check file
exists at pin d13f23b7; if yes, statement-only Lean file, minimal imports,
serialized check. Kill: file absent at pin / regulator definition mismatch
(Mathlib regulator vs PARI reg normalization — verify factor conventions
against t9 numbers before trusting). LTS caveat: import closure of
DedekindZeta.lean vs single-file rules; in-repo asset first.

## 4. Failure modes / honesty gates
- h_K < 2^{B+1} is sufficient, not necessary: computed clgp may have large
  odd part (t9 h=2 fine; check computed h odd parts t14-t19 before pricing
  Moonshot A — if h_computed already >= 2^{B+1} via odd factor, size
  argument dead and need 2-part of h, which residue cannot separate).
- Regulator normalization: PARI reg, Mathlib regulator, Friedman R/w
  conventions differ by factors (2^{r1}, sqrt n, w). Pin against t9
  ground truth (h=2, certify=1) before any t>=12 claim.
- Euler-product tail bounds are the whole game; heuristic Mertens tail
  is evidence, not certificate. Garcia-Lee constants must be quoted with
  (n, log|D|) dependence, never as O(1).
- Siegel-zero / Stark lower bounds: effective but tiny; Moonshot C floor
  must use explicit constants, and exceptional-zero case split stated.
- delta_paid=0 until interval + regulator index + Lean consumption all
  landed with RESULT; numeric kappa agreement is evidence only.

## 5. Next artefacts (parent to dispatch/test, cheapest first)
1. Numeric: kappa_true vs Louboutin bound vs Euler partial to B0 at
   t9/t12 (Moonshot B kill check + A(i) tail pricing), reuse BDDF census.
2. Numeric: Friedman partial sum over certified principal ideals t9/t12
   vs R/3 (Moonshot D pricing).
3. Check DedekindZeta.lean at pin d13f23b7 + regulator normalization
   vs t9 (Moonshot E).
4. Paper pricing: Garcia-Lee Mertens error at (n,log|D|) for t14-t19,
   X needed for kappa factor 2 (Moonshot A(i) go/no-go).
5. Only if 1/4 alive: S-class variant (kappa_S, S-primes removed) —
   S-enlargement already dead for BDDF, but residue S-factor is exact
   finite product, reprice before dismissing.

Friction footer: analytic class number routes died before (Louboutin/
Odlyzko) and search results repackage them attractively; every bound
above is priced against need h<2^{B+1} and computed R_K before being
called a moonshot. Rule: residue claims quote kappa_true (from hR ground
truth t9) beside kappa_bound, never bound alone.

---

# Rank t12

# Moonshot 12 — Unit saturation (t12 focus)

Date: 2026-12-21. Scope: research/theory only. No git, no Lean check,
no heavy CAS run for this file. `delta_paid=0` throughout; nothing here
removes a GRH label.

## 0. Where t12 actually stands (repo artefacts, not briefs)

- Field `K_12 = Q[z]/(g_24)`, degree `n=23`, signature `(1,11)`,
  unit rank `t-1=11`, torsion `{±1}`, index `[O_K:Z[z]]=2048`
  (2-power, so odd primes are Dedekind-clean).
- Honest slack `B_12 = 2` (tightest with t9): need
  `delta_class <= 2`, equivalently no unramified `(Z/2)^3` quotient,
  i.e. `8 ∤ I_gen = [Cl(K):G_FB]` in Buchmann bookkeeping.
- `delta_unit = 0` already: Legendre φ-matrix rank 12/12 at primes
  `p <= 31` (`drafts/delta_unit_legendre_t12_20261220.log`,
  `RESULT delta_unit t12 rank=12 t=12 dunit_hi=0 rows=12
  pmax_used=31 GRH_class=open slack=2`). So `2 ∤ I_unit`.
- Odd saturation `ell in {3,5,7}` full rank `t-1=11`
  (`drafts/delta_unit_odd_saturation.py`): no prime factor `<=7`
  divides the free-part unit index `I_unit`.
- BDDF numeric gate already closes t12 (margin `+2.183851`,
  148,992 verified witnesses); full `bnfcertify` expired in
  Phase 1 (reached `p=5,044,021`, 0.00053% of bound).
  Computed regulator `R~ = 88947716976483.407`, computed
  `clgp = 1`, `fu = 11`.
- hR bookkeeping (`drafts/delta_hR_residue.py`):
  `h~ R~ / (h_K R_K) = I_rel * I_unit / I_gen ≈ 1`.
  Mertens/Euler detector uncertainty ~±35% at `X=1e4`: sees a
  factor 8, never a factor 2. Signature only, not proof.

**Framing:** unit saturation alone can never pay `delta_class`.
Its moonshot value is (a) formalising `delta_unit=0` in Lean
cheaply, and (b) squeezing `I_unit` so hard that the hR identity
plus a rigorous residue interval leaves no room for `8 | I_gen`
without an implausibly large compensating `I_rel`. (b) is the
only route by which saturation could touch `delta_class` at all,
and it must be priced honestly (see §3, Moonshot B).

## 1. External research — what exists to steal

### 1.1 CertifyingInvariantsNF (the exact match)

Chavarri Villarello–Dahmen, *Formally certifying number field
invariants* (arXiv:2607.26230): Lean 4 certification of
discriminant, signature, **unit group modulo p-th powers**, and
class group, with SageMath generating certificates and Lean
checking them; hundreds of LMFDB entries verified.
https://arxiv.org/html/2607.26230

Section 7 is precisely our φ-matrix, formalised:

- `p`-saturation of generator/relation data, equivalent integral
  formulation: if `prod J_i^{a_i} = <b>` and `n_i | p a_i` for all
  `i`, then `n_i | a_i` for all `i`.
- Discrete-log detection: prime ideal `q` with `p | N(q)-1`,
  `log_{ξ,p}(x) ∈ F_p` vanishes on p-th powers. Restricted in
  Lean to **inertia-degree-one** primes `N(q)=q` so the residue
  field is `ZMod q`, where Mathlib computation works. Proportion
  of degree-1 prime ideals tends to 1, so this is not a real
  restriction — and our t12 rows already use small degree-1
  primes (`p<=31` for ell=2).
- `LogFiniteRing` / `LogFiniteZMod`, `DiscreteLogCertificate`
  (certificate = integer `m`, exponent `k`, checks `x-m ∈ q`,
  `ξ^k = m` in `ZMod q`, `k ≡ t mod p`), `IsOrderOf` structure
  certifying primitivity via factorisation of `q-1`, custom
  `squareAndMultiply` + `zmod_pow` tactic for kernel-friendly
  exponentiation.
- Theorem 3 (logarithmic matrix): units mod p-th powers basis +
  relation elements `α_i` with `p | n_i`; full-rank log matrix
  over `F_p` ⇒ p-saturated. This is the class-group upgrade of
  our unit-only φ test.
- Honest alternative noted by the authors: Buchmann/class-number
  formula approximation of `h_K R_K` certifying both invariants
  at once, avoiding saturation — exactly our hR identity, and
  exactly as hard to make rigorous (see Moonshot B).
- Source: GitHub repo `CertifyingInvariantsNF`
  (CBirkbeck/CertifyingInvariantsNF per Reservoir listing;
  vendored into LeanBridge `IdealArithmetic`).
  https://reservoir.lean-lang.org/@CBirkbeck/LeanBridge

Caveat: their fields are LMFDB-sized. Degree 23, regulator
`8.9e13`, discriminant `log10|d_K| ≈ 45.5` is far outside their
demonstrated range; the *certificate shapes* transfer, the
*scaling* does not automatically. Degree-1-only rows and
`ZMod q` arithmetic are the parts that scale to us, because our
rows are already tiny (`p<=31`, 12 rows for ell=2).

### 1.2 Mathlib unit/S-unit infrastructure

- Dirichlet unit theorem is in Mathlib
  (`Mathlib.NumberTheory.NumberField.Units.DirichletTheorem`):
  `Units.rank`, `fundSystem`, `basisModTorsion`,
  `exist_unique_eq_mul_prod`, regulator and torsion order.
  https://leansearch.net/doc/Mathlib.NumberTheory.NumberField.Units.DirichletTheorem.html
- S-unit rank theorem also formalised (finite generation +
  `finrank = #S + Units.rank`), used for
  `natCard_sUnit_quotient_range_powMonoidHom` — the exact
  quotient cardinality our Selmer/δ accounting consumes.
  https://prove2.me/theorems/91f441f2-166b-5dc5-bdd3-3190d9276343
- What Mathlib does **not** have: saturation certificates,
  explicit unit bases for a concrete field, regulator lower
  bounds, class-number formula. Those are the gaps any Lean
  saturation file must fill itself, certificate-style.

### 1.3 How CAS actually saturates (and why regulator bounds die here)

Elsenhans–Voight, *Computing class groups and unit groups in
Magma*: unit group rigorous by default via **regulator lower
bound + p-saturation for all p < R~/R_lb**; floating point makes
it non-formalizable as-is, ball arithmetic could fix that.
https://jvoight.github.io/articles/clgpunitgp-magma-02Oct25.pdf

Pricing for t12: `R~ = 8.89e13`. Any known regulator lower bound
(Remak/Friedman type, roughly `c^n`-scale with small `c`) gives
`R_lb` many orders of magnitude below `R~`, so
`R~/R_lb` is astronomically larger than any feasible saturation
prime list. **Regulator-bound saturation is dead at t12** — do
not staff it. Saturation here only works prime-by-prime via
symbol matrices (cheap per prime, §2), never via a bound that
closes the list.

### 1.4 AI-lab Lean pattern worth copying

Recent lab results (AlphaProof/DeepMind, Aristotle/Harmonic,
Seed-Prover/ByteDance, DeepSeek-Prover, Gauss/Math Inc. strong
PNT) share one transferable pattern, and it is not raw proving
power: **decompose into statement-only lemmas + a small trusted
checker, verifier as reward, self-correction from Lean errors.**
https://www.cs.virginia.edu/~rmw7my/Courses/AgenticAISpring2026/Major%20Breakthroughs%20in%20Lean%204-Based%20Auto-Formalized%20Mathematics.html

For saturation this means: do not ask any prover (human or AI)
to prove `delta_unit=0` from Dirichlet theory. Ship the
12-row φ certificate as data, a `Bool` checker recomputing
symbols in `ZMod p` (CertifyingInvariantsNF style), and one
soundness lemma: full-rank symbol matrix ⇒ no nontrivial
combination is an ell-th power. Checker-first is also the only
shape compatible with LTS single-file/CI limits.

## 2. Why symbol-matrix saturation is cheap at t12 (the good news)

Per prime `ell`, saturation needs rank `t-1=11` over `F_ell`
(ell odd; torsion drops) or rank `t=12` over `F_2`. Rows come
from degree-1 prime ideals above rational primes
`p ≡ 1 (mod ell)`, `p ∤ index`, `p ∉ S_fin`. Each row is
11 discrete logs in `F_p^×` — trivial arithmetic, certificate
re-verifiable from `(p, h, log-vector)` alone, prime search
untrusted. Controls already designed in
`delta_unit_odd_saturation.py`: `ellpower-one` must drop rank
to 10, `square-one` must stay 11 (an ell-test flagging squares
is measuring the wrong defect).

So extending saturation from `ell<=7` to `ell<=101` or beyond
is a light, embarrassingly parallel computation — dozens of
11×11 rank computations. The question is never cost; it is
what the result *buys*. That is §3.

## 3. Moonshots, ranked, with kill criteria

### Moonshot A — Lean `delta_unit` certificate file (formalisation payoff)

Port the CertifyingInvariantsNF degree-1 log-certificate shape
to our existing t12 φ rows (ell=2, `p<=31`, 12 rows) plus
ell=3,5,7 rows: `LogFiniteZMod`-style checker, `IsOrderOf`
primitivity certificates, full-rank `F_ell` matrix check,
soundness lemma stated against Mathlib `Units.rank`/S-unit
quotient cardinality.

- Pays: `delta_unit=0` as a checked Lean artefact instead of a
  Python log; reusable template for every t (rows already exist
  t9–t18/C13/C19). Removes one unformalised input from the
  δ = δ_unit + δ_class split.
- Does not pay: any `delta_class`. Label whole.
- Kill criterion: if checker elaboration/kernel time at degree
  23 blows CI budget on the 12-row t12 instance, stop — larger
  t will only be worse. Test t12 first precisely because B=2
  makes it the binding field.
- Next artefact: statement-only Lean file (checker + soundness
  lemma + t12 data), no proof search.

### Moonshot B — Saturation ladder + rigorous hR interval (the only δ_class touch)

Extend odd saturation to all `ell <= L` for large `L`
(say 101, then 1009 — still cheap per §2), so `I_unit = 1` or
`I_unit >= next prime > L` (or a product of such). Combine
with a **rigorous** interval for `Res zeta_K` (Belabas–Friedman
explicit formula with error term, ball arithmetic) tight
enough that `I_rel * I_unit / I_gen ∈ (1-ε, 1+ε)` with
`ε` small. If additionally `I_rel` is bounded independently
(factor-base relation index from the BDDF witness set is the
candidate), then `8 | I_gen` forces a compensating factor
`>= 8(1-ε)` in `I_rel * I_unit`; saturation to `L=101` forces
that compensation into `I_rel` alone or into `I_unit >= 103`,
each separately checkable/falsifiable.

- Honest ceiling: this is a *detection/falsification* protocol,
  not a proof of `delta_class <= 2`, unless `I_rel` gets a
  rigorous bound `< 8(1-ε)` — nobody currently has that.
  Mertens ±35% is nowhere near rigorous; Belabas–Friedman
  error at `log|d_K| ≈ 104.7` needs pricing before any claim.
- Kill criteria: (i) any `ell <= L` rank `< 11` with a genuine
  kernel combination that verifies as an ell-th power ⇒
  `I_unit > 1`, story changes, stop and recompute regulator;
  (ii) rigorous residue interval width `>=` factor 2 at feasible
  `X` ⇒ detector cannot speak to B=2, downgrade to signature.
- Next artefact: saturation ladder script run `ell<=101`
  (light, parallel per ell) with controls; RESULT line per ell.
  Separately, price Belabas–Friedman interval width at t12
  parameters on paper before coding anything.

### Moonshot C — Class-group p-saturation on the BDDF factor base

CertifyingInvariantsNF Theorem 3 applied with `J_i` = BDDF
prime ideals and `α_i` = pairing witnesses: if the BDDF set
generates `Cl(K)` (which is what Poitou would give) and the
log matrix (units mod p + relation elements) is full rank,
then p-saturation certifies the class-group structure at p.
For p=2 this is morally `delta_class` itself.

- Honest ceiling: circular without Poitou — generation of
  `Cl(K)` by the factor base is the unproved input. With
  Poitou, BDDF already closes t12 and saturation adds nothing.
  Value is only as an independent cross-check of the witness
  set (rank defects would expose bad witnesses).
- Kill criterion: log matrix rank defect at p=2 not explained
  by known relations ⇒ witness set suspect; investigate, do
  not claim saturation.
- Next artefact: none until Poitou gate/checker lands; then a
  rank computation on existing witnesses, light.

### Moonshot D — S-unit saturation directly for Selmer (skip δ split)

Saturate S-units mod 2 for the t12 Selmer S-set in one
certificate, bypassing the δ_unit/δ_class decomposition:
symbol rows at degree-1 primes outside S, rank target =
S-unit rank from Mathlib S-unit theorem.

- Pays: one formalised input to Selmer dimension instead of
  two; S-unit quotient cardinality lemma already in Mathlib.
- Risk: S contains large primes (`30156950740058633` in t12
  export); rows must avoid S, fine, but the soundness lemma
  must handle S-unit denominators — more theory than Moonshot
  A's plain units. Rank target also larger, more rows.
- Kill criterion: soundness lemma needs class-group input
  (then it is Moonshot C in disguise, circular). Check the
  statement before writing the checker.
- Next artefact: statement-only draft + rank target computed
  from export; compare row count vs Moonshot A.

### Dead ends (priced, do not staff)

- Regulator lower bound + saturation below `R~/R_lb`: ratio
  astronomically large at `R~=8.9e13` (§1.3).
- Full unit-group certification à la LMFDB framework at degree
  23 / `log10|d_K|≈45.5`: scaling unproven, Minkowski/factor
  base steps infeasible; only the degree-1 certificate shapes
  transfer.
- Saturation as a standalone `delta_class` proof: impossible
  in principle — it constrains `I_unit`, never `I_gen` alone.
  Any claim otherwise is overclaim; label `delta_paid=0`.

## 4. Test plan (in order, all light)

1. **Ladder run**: extend `delta_unit_odd_saturation.py` to
   `ell <= 101`, t12 only, controls per ell
   (`ellpower-one` rank 10, `square-one` rank 11).
   Acceptance: RESULT line per ell, missing RESULT = failure.
   Expected: all rank 11 ⇒ `I_unit` has no prime factor `<=101`.
2. **Checker prototype**: Moonshot A statement file with t12
   ell=2 rows; measure kernel check time/RSS in GHA slot
   (parent dispatches; not run here). Gate: comfortably inside
   LTS CI budget or kill.
3. **Interval pricing**: Belabas–Friedman residue interval
   width at t12 (`n=23`, `log|d_K|≈104.7`) vs feasible Euler
   product length; decide if Moonshot B detector can ever
   speak below factor 8. Paper computation first.
4. Only if 1–3 pass: `I_rel` bound attempt from BDDF relation
   lattice; otherwise Moonshot B stays a falsification protocol
   and BDDF+Poitou remains the t12 payment route.

## 5. Bottom line

Unit saturation at t12 is **done as mathematics**
(`delta_unit=0`, no prime factor `<=7` in `I_unit`), **cheap to
extend** (symbol matrices, §2), and **valuable to formalise**
(Moonshot A, CertifyingInvariantsNF shapes). It is **not** a
`delta_class` route except through the hR identity with a
rigorous residue interval and an `I_rel` bound nobody has
(Moonshot B). Rank: A > B (test 1+3) > D > C. `delta_paid=0`,
GRH labels unchanged, closes nothing by itself.

Friction footer: brief was one line ("moonshot 12 unit
saturation") with no scope — interpreted as t12 unit saturation
from repo state (B=2, δ_unit=0, odd ell<=7 done); rule: theory
files state their interpretation and `delta_paid` ceiling in
the header, never assume the brief carried context. External
scaling claims (LMFDB certification, regulator bounds) priced
against t12 parameters before recommending, not quoted raw.

---

# Rank t16

# Theory 16 — Cyclotomic moonshots for Goormaghtigh R1.H2

Date: 2026-12-21. Scope: research/design only. No git, no Lean check, no heavy CAS.
Status labels are load-bearing: **repo-verified**, **external lead (unverified here)**,
**conjecture/moonshot**, **dead**. Nothing below closes H2 or any curve by itself.

## 0. Executive verdict

The cyclotomic route is not a closure route in its bare form
(`p | Phi_d(y) => p = 1 mod d` is classical sieve information), and two
natural strengthenings are already dead in-repo:

- Jacobian cyclotomic factorisation of `C_t`, `t = 6..22`: dead,
  `f_t = 4 R_{2t}(y) - 3` is irreducible over `Q` (`dead_end.md`, 2026-12-18).
- Composite-`t` pullback: dead. `d | t` gives divisibility
  `R_{2d}(y) | x^2+x+1` only, never a solution of a lower curve
  (`dead_end.md`, 2026-12-18).
- Zsigmondy + quartic Pell for even `t`: dead as a uniform closure
  (`h2_zones_readme.md` §20.2). A primitive prime divisor only upgrades
  `q = 1 mod 4r` to `q = 1 mod 12r`; infinitely many bases pass.

What is **not** dead, and is the only cyclotomic statement in-repo with
descent-shaped content, is the audited factorwise statement
(`drafts/user_thm4_cyclo_audit.md`, repo-verified 2026-12-19):

> For `t in {6,8,9,12,16,18}` (i.e. `2t = 2^a 3^b`), Branch A
> `y = 0 mod 12`, `y >= 12`: every `Phi_d(y) = 1 mod 12` for `d | 2t`,
> `d > 1`; the values `{Phi_d(y)}` are pairwise coprime; every
> `p | Phi_d(y)` has `p = 1 mod d`. If moreover `x^2+x+1 = R_{2t}(y)`,
> then every such `p = 1 mod lcm(3,d)`, and each `Phi_d(y)` is
> individually a norm from the Eisenstein integers `Z[omega]`.

The moonshots below all try to extract more than a sieve from that
factorwise-norm splitting. Ranked by (payoff x testability) / cost:

1. **M16.1 Primary-associate / cubic-reciprocity lock on the factors
   `alpha_d`** — cheapest decisive test, purely elementary.
2. **M16.2 Argument-sector + size descent on `prod alpha_d = x - omega`**
   — turns non-uniqueness of norm representations into a finite check.
3. **M16.3 Powerful-value / exponent-pattern obstruction**
   (strong-Zsigmondy shape) — external Lean lead exists; test is a
   prime-exponent census.
4. **M16.4 Cyclotomic-unit / cross-ratio units in the descent field**
   — attacks `delta_unit`/Selmer side, not the desk equation.
5. **M16.5 Kummer-lemma transplant (FLT-regular template)**
   — only if a prime-conductor cyclotomic field genuinely appears.
6. **M16.6 Statement-fidelity mining of AI-lab Lean corpora**
   — process moonshot: harvest lemmas, never headlines.

## 1. Exact setup (self-contained)

Desk equation (Branch A slice): `x^2 + x + 1 = R_{2t}(y)`,
`R_{2t}(y) = (y^{2t}-1)/(y-1) = prod_{d | 2t, d > 1} Phi_d(y)`,
`y = 0 mod 12`. Curves `C_t : X^2 = 4 R_{2t}(y) - 3`, genus `t-1`.
Current H2 state (parent context, 2026-12-21): spectral tail `t <= 22`;
Selmer kernel under threshold at all remaining `t`; `delta_unit = 0`;
`delta_class` paid only at `t9` (certify), BDDF-numeric at `t10`-`t16`
pending Poitou-in-Lean, BDDF dead at `t17/t18/C19`. Cyclotomic ideas
therefore only matter if they (a) kill a whole `t` or branch slice
without class groups, (b) shrink a witness/sieve certificate, or
(c) supply a Lean lemma the Poitou/Coleman packages need. A new sieve
density alone is **not** progress — that bar is explicit because
curve-bypass thinning (50-160x) already failed to close anything.

Two hypothesis traps, both repo-verified, that every moonshot must respect:

- **Factor 3 needs the equation.** `p | Phi_d(y) => p = 1 mod lcm(3,d)`
  is false for bare Branch A `y` when `3 ∤ d`:
  `Phi_4(12) = 145 = 5 * 29`, both primes `2 mod 3`. The `mod 3` comes
  from `x^2+x+1`, not cyclotomic theory. Any Lean statement must carry
  the desk equation as a hypothesis (two-source congruence rule).
- **Factorwise norm is conditional.** E.g. `Phi_16(12) = 17 * 97 * 260753`
  (light check this session, sympy `factorint`, EXIT:0) contains
  `17 = 2 mod 3`, so `Phi_16(12)` is not an Eisenstein norm. It becomes
  one only on an actual solution. Tests on non-solution slice points
  must therefore test the *contrapositive shape* (what a solution would
  force), never assert the norm property on the slice.

## 2. External research: what the labs / GitHub actually offer

All items are leads to verify against primary sources before use;
several are unrefereed December-2026 claims. URLs copied verbatim from
search results this session.

### 2.1 Bang-Zsigmondy in Lean (TauCeti) — most directly reusable

A TauCeti commit claims a complete Lean proof of Bang-Zsigmondy
(`exists_prime_dvd_pow_sub_pow`), its exact characterisation, index and
prime-divisor lower bounds on homogeneous cyclotomic values, and
multiplicative-order corollaries
(`exists_prime_orderOf_eq`, `exists_prime_dvd_pow_add_pow`, ...),
with only the exact valuation formula for homogeneous cyclotomic values
left open:
https://git.taucetiproject.org/TauCetiProject/TauCeti/src/commit/3f2d623fb51d9c637d6bf81e9686bf5147d63306/TauCeti/NumberTheory/PrimitivePrimeDivisors

Relevance: our repo already knows Zsigmondy does not close even `t`
(§0), so the value is not the existence statement. The value is
(i) the *exact characterisation* + lower bounds `n < Phi_n(a,b)`,
`p < Phi_n(a,b)` for `p | n`, outside `(2,1,6)`-type exceptions, as
ready-made Lean lemmas for certificate-size accounting, and
(ii) the order corollaries as a formalised template for
`ord_p(y) = d` arguments, replacing hand-rolled order reasoning in any
future `Phi_d` Lean file. Kill criterion: if the statements carry
coprimality/base hypotheses incompatible with `y = 0 mod 12` slice
points, or the code does not build against pinned Mathlib `d13f23b7`,
it is a paper lead only.

### 2.2 Strong Zsigmondy / powerful cyclotomic values (Pham, Hexagon)

A December-2026 preprint claims: conditional on OpenAI's algebraic-flag
spectral height inequality, `a^n + b^n` is never powerful for `n >= 11`,
`a^n - b^n` never powerful for `n >= 12`, and `Phi_{2^r p^k}(a,b)` never
powerful for primes `p >= 13`, with 68 Lean theorems, zero sorry,
repo `robertkohahimn/strong-zsigmondy-powerful-forms`:
https://hexagonmath.org/2612.04746

Relevance: "powerful" = every prime exponent `>= 2`. Our factorwise
norms have the opposite flavour (each `Phi_d(y)` is a norm, exponents
unrestricted), so this does **not** apply as stated. The transferable
idea is the *method*: spectral height + cube-boost square-reduction to
certify that a cyclotomic value has a prime to the first power, with a
finite deterministic certificate. See M16.3. Caveat: conditional on the
same spectral input family H2 already uses; importing it cannot
strengthen the unconditional column, and Pham-type inputs are already
pruned in-repo as unrefereed/conditional (summary state). Treat as
method lead, never as a theorem to cite.

### 2.3 FLT for regular primes in Lean — the Kummer template

Complete Lean formalisation of FLT for regular primes, including
Kummer's lemma via Hilbert Theorems 90-94 rather than class field
theory; cyclotomic ring of integers `Z[zeta_p]`, discriminants,
ramification were built for it and partly upstreamed to Mathlib:
https://ueaeprints.uea.ac.uk/id/eprint/99887/1/hal-04718128.pdf

Relevance: this is the existence proof that deep cyclotomic-unit /
class-group arguments *can* be formalised elementarily (Hilbert 90-94
instead of ideles) — the same architectural bet as our
Hilbert-reciprocity Poitou M1. It is a template for *how* to formalise,
not a lemma we can apply: Kummer's lemma needs a regular prime
conductor and a unit `= rational integer mod p`; H2 has neither until
M16.5 manufactures one.

### 2.4 DeepMind Cohen-Lenstra + Formal Papers — process warning

December-2026 reports: DeepMind posted Cohen-Lenstra class-group
papers with claimed Lean formalisations (multi-million-line packages,
initially unpublished code, unrefereed), plus a ~25k-paper AI
formalisation corpus where outside audit found statement mismatches
(kernel checks the formal statement, not the intended theorem):
https://aiseeker.dev/en/news/deepmind-cohen-lenstra-lean-formalization-corpus/

Relevance to H2: none mathematical (quadratic class groups, average
torsion — not `Cl(K_t)[2]` for our degree `2t-1` fields). Process
relevance is high and matches our own rules: AI-lab Lean headlines are
statement-fidelity risks. Any lemma harvested from such corpora needs
the same treatment as pasted agent mathematics: restate, check
hypotheses on a non-solution slice point, mutation-test, then trust.
See M16.6.

### 2.5 Axiom ERH / conditional Lean — labelling template

Reports of Lean ERH for totally real/CM fields conditional on three
named deep axioms (Brumer-Stark, averaged Colmez, heights/class
groups/units), no sorry, axioms explicitly listed:
https://ai.satyajit.si/articles/ai-proved-number-theory

Relevance: our `K_t` are neither totally real (`r1 = 1`, `r2 = t-1`)
nor CM in general, so no direct use. The transferable pattern is the
honest conditional packaging — named hypothesis parameters, axiom list
printed — which is exactly the R6 targeted-`GRH(zeta_L)` shape already
priced for Jason. No new decision is created by this lead.

### 2.6 Mathlib cyclotomic API already in the pin (repo-verified)

Checked in `~/workspace/mathlib4` this session. Available:
`Polynomial.cyclotomic`, `prod_cyclotomic_eq_X_pow_sub_one`,
`prod_cyclotomic_eq_geom_sum`, `cyclotomic_dvd_geom_sum_of_dvd`,
`cyclotomic_coeff_zero` (`Phi_n(0) = 1` for `n > 1`, the `= 1 mod 12`
engine), `orderOf_root_cyclotomic_dvd`, `coprime_of_root_cyclotomic`,
`cyclotomic.irreducible`, `cyclotomic.isCoprime_rat`,
eval bounds `(q-1)^totient < Phi_n(q) < (q+1)^totient`-shape
(`sub_one_pow_totient_lt_cyclotomic_eval`,
`cyclotomic_eval_lt_add_one_pow_totient`), `eval_one_cyclotomic_*`.
Not present (searched, no hits): resultant formula for
`Res(Phi_m, Phi_n)`, prime-divisor order characterisation
`p | Phi_d(y), p ∤ d => ord_p(y) = d` as a packaged lemma,
Zsigmondy. Those three are the exact formalisation gap for the
audited factorwise theorem; each is elementary and finite for the
six `t` values (divisor sets are tiny), so a per-`t` `decide`-checked
resultant table plus one general order lemma is the cheap path —
**not** a general resultant theory.

## 3. Moonshots

### M16.1 Primary-associate / cubic-reciprocity lock (test first)

**Idea.** On a solution, write `x - omega = prod_d alpha_d` in
`Z[omega]` with `N(alpha_d) = Phi_d(y)`, `alpha_d` pairwise coprime
(forced by pairwise coprimality of the norms + `Z[omega]` UFD).
Each `alpha_d` is defined up to a unit (6 units) and conjugation.
Normalise each `alpha_d` to be *primary* (`alpha = 2 mod 3` in the
Eisenstein sense, when `3 ∤ N(alpha_d)` — true here since
`Phi_d(y) = 1 mod 12`). Cubic reciprocity then constrains
`(alpha_d / alpha_e)_3` pairwise, and the product constraint
`prod alpha_d = x - omega` has a known residue class modulo `3`
(and modulo `lambda^k`, `lambda = 1 - omega`). Moonshot claim to test:
the primary normalisations are *incompatible* with the product class
for some `t in {6,8,9,12,16,18}`, or force `y` into a thinner
congruence class than Branch A, for free.

**Why it might work.** This is the standard way factorwise-norm
splittings become descent: coprimality in the UFD plus reciprocity
between the factors, not just norm existence per factor. The repo
audit explicitly flags this gap: "a further argument (coprimality in
`Z[omega]` plus size/argument constraints) would still be needed."

**Decisive cheap test (no heavy CAS).** For each `t`, enumerate the
divisor set and compute, purely from `Phi_d(y) = 1 mod 12` and
`alpha_d` primary, the possible values of `alpha_d mod 3` and
`alpha_d mod lambda^4` given `N(alpha_d) = 1 mod 12`; check whether
`prod alpha_d = x - omega` is achievable mod `3` / `lambda^4` with
`x` free. If achievable for all `t`, M16.1 is dead at this modulus —
record and move to `mod 9` / `mod 7`-type split-prime moduli only if
the `mod 3` test shows *near*-incompatibility (e.g. forces
`x = c mod 3` contradicting Jacobi data). Also test the conjugate
choice: conjugation flips the cubic character, so count how many of
the `2^{tau}` sign patterns survive; if exactly the patterns with
`prod = x - omega` survive, no gain.

**Kill criterion.** Product class achievable with a positive-density
set of `(x mod 3, sign pattern)` for every `t` => dead, log in
`dead_end.md` shape. **Payoff if alive:** a whole-`t` kill or a new
congruence feeding the QR/Jacobi sieve with a *proof*, formalisable
with finite `decide` over `Z[omega]/(3)` — LTS-cheap.

### M16.2 Argument-sector + size descent

**Idea.** `arg(x - omega)` is tiny (`~ sqrt(3)/(2x)`). Each
`alpha_d` can be chosen in a sector of angle `pi/3` (unit freedom)
but conjugation reflects `arg alpha_d -> -arg alpha_d`. So
`sum_d s_d arg(alpha_d) = arg(x-omega) + k pi/3` for signs
`s_d in {+1,-1}`. Meanwhile `|alpha_d| = sqrt(Phi_d(y)) ~ y^{phi(d)/2}`,
and `alpha_d | x - omega` with quotient of known size. Moonshot:
for the largest factor (`d = 2t`, `phi(2t)` maximal), the congruence
`x = omega mod alpha_{2t}` plus `|alpha_{2t}| ~ y^{phi(2t)/2}` and
`x ~ y^{t - 1/2}` forces `alpha_{2t}` to be *close to a real multiple*
of `x - omega` in argument, i.e. `Im(alpha_{2t} / (x-omega))` small;
combined with `N(alpha_{2t}) = Phi_{2t}(y) = 1 mod y^{e}` for
2-power `2t` (e.g. `t = 16`: `Phi_32(y) = y^16 + 1`), this is a Thue-type
equation `a^2 - ab + b^2 = y^16 + 1` with `a + b omega | x - omega`.

**Test.** Numerical sector census: for slice `y = 12, 24, ..., 240`
(non-solutions — test the *shape*, per §1 trap), factor each
`Phi_d(y)` lightly where feasible, and for those `Phi_d(y)` that are
Eisenstein norms compute all `alpha_d` arguments; measure whether
sign-pattern sums can land in the tiny target sector at the rate
random arguments predict (`~ tau * sector width`). If yes, argument
alone gives only density thinning — dead as closure, keep as sieve.
The Thue sub-idea is testable separately: `a^2 - ab + b^2 = y^16 + 1`
solutions with `y = 0 mod 12` — search small `y` for representations
and check `a/b` ratio distribution vs. the divisibility constraint.

**Kill criterion.** Sector hits at random rate + Thue representations
exist for infinitely many slice `y` (expected) => dead as closure.
**Payoff if alive:** only credible for `t = 16` (pure 2-power tower
`y+1, y^2+1, y^4+1, y^8+1, y^16+1`, pairwise coprime, each
`= 1 mod` a large power of `y`) — a single-curve elementary kill
would still be valuable because `t16` currently needs BDDF + Poitou.

### M16.3 Powerful-value / first-power-prime obstruction

**Idea.** Adapt the strong-Zsigmondy method (§2.2): show some
`Phi_d(y)` on a solution must have a prime divisor `p` to the first
power with `p = 1 mod lcm(3,d)` and `p > Phi_d(y)^{1/2}`-type size,
forcing `alpha_d = pi * beta` with `pi` prime in `Z[omega]`,
`N(pi) = p`, and `beta` small; then `x = omega mod pi` and
`ord_p(y) = d` plus size bounds on `beta` give a finite check.
Equivalently: rule out `Phi_d(y)` being "norm-powerful" (every prime
exponent even, i.e. `Phi_d(y)` a square up to small factors), which is
the only way `alpha_d` avoids a large prime factor.

**Test.** Prime-exponent census on slice points: for
`t in {6,8,9,12,16,18}`, `y = 12k`, `k <= 50`, factor `Phi_d(y)`
(light; values up to `y^{phi(d)}`, use trial division + Pollard rho,
cap and label partial factorisations honestly). Record: max prime
exponent pattern, largest prime factor ratio `log p_max / log Phi_d(y)`,
frequency of squarefree kernel `> Phi_d(y)^{1/2}`. Compare against
random-integer baseline. If `Phi_d(y)` is routinely squarefree with a
dominant prime, M16.3's premise is plausible but still needs the
spectral-height input to become a proof — price it as conditional.
If exponents are routinely `>= 2` (powerful-like), dead.

**Kill criterion.** No exponent anomaly vs. baseline, or the only
proof path imports the conditional spectral input at full strength
(then it cannot beat the existing spectral tail). **Payoff:** a
certificate-shape lemma (`exists p, p || Phi_d(y) /\ p = 1 mod lcm(3,d)`)
usable in QR-sieve certificates for `t17/t18/C19`-adjacent slices
where BDDF is dead — but note `2t` there has prime factors `>= 5`,
so pairwise coprimality fails and the statement must be re-audited
per `t`; do not transplant.

### M16.4 Cyclotomic / cross-ratio units for the descent field

**Idea.** `delta_unit = 0` is already proved, so units are not the
blocker; the blocker is `delta_class`. But explicit units matter for
Stoll `sigma` saturation (`Gamma` enlargement, cf. `t9` D1) and for
cond2. Moonshot: the Weierstrass points of `C_t` are roots of
`f_t`; cross-ratios `(theta_i - theta_j)/(theta_i - theta_k)` are
units in the splitting field, and Galois-orbit products may descend
to explicit units of `K_t` beyond the known `u_2`-type unit
(`delta(D0) = -z`, `u_2 = sum z^j`, `N(u_2) = 1`, repo-verified
2026-12-21 ring audit). The cyclotomic flavour: `f_t` roots are
related to `y`-values with `R_{2t}(y) = 3/4`, i.e. `y^{2t} - 1 =
(3/4)(y-1)` — not roots of unity, so no literal cyclotomic units;
the prior `tau(2t-1) - 1` rank prediction is already falsified as a
unit count at `t = 6` (non-cyclotomic unit exists). 

**Test.** For `t = 8` (certify-backed, small): compute cross-ratio
orbit products symbolically in the power basis, check integrality and
norm `= +-1`, check independence from known units mod squares.
Light exact arithmetic only; if orbit products are non-integral or
dependent, dead. **Kill criterion:** any of integrality / independence
fails at `t = 8`. **Payoff:** explicit `Gamma` enlargement candidates
for cond2 at `t15`-`t18` without MW search — but cond2 is paused
under the one-problem rule, so this is a queued idea, not a dispatch.

### M16.5 Kummer-lemma transplant

**Idea.** Manufacture a regular-prime cyclotomic field inside the
problem: for prime `p | 2t` or `p | 2t-1` (e.g. `t = 19`: `p = 19`;
`t = 13`: `p = 13`), `Phi_p(y) | R_{2t}(y)`-type factors give
`N_{Q(zeta_p)/Q}(y - zeta_p) = Phi_p(y)`. On a solution `Phi_p(y)`
is an Eisenstein norm and pairwise-coprime to sibling factors.
Moonshot: combine `y - zeta_p` in the compositum `Q(zeta_p, omega)`
with Kummer's lemma (unit `= a mod p` => `p`-th power, for regular
`p`) to force `y - zeta_p = unit * beta^p`-shape, then size/argument
contradiction. 

**Honest pricing.** This is the weakest moonshot: `Phi_p(y)` is a norm
from `Q(omega)`, not a `p`-th power in `Q(zeta_p)`; no step currently
produces the `p`-th-power ideal that Kummer's lemma consumes, and
regularity of the specific `p` plus class-group input reintroduces
exactly the `delta_class` wall in a different field. **Test before
any Lean:** write the ideal factorisation of `(y - zeta_p)` in
`Q(zeta_p, omega)` on paper for `t = 13`; if exponents are not all
`0 mod p` on a solution, dead immediately. Expected outcome: dead.
Recorded here so the FLT-regular template (§2.3) is not mistaken for
an applicable lemma. **Payoff if alive:** would bypass BDDF at prime
`t` — hence worth the one-page paper test, no more.

### M16.6 Corpus mining with statement fidelity (process)

**Idea.** Systematically mine AI-lab / GitHub Lean corpora
(DeepMind Formal Papers, TauCeti, flt-regular, Axiom) for the three
missing Mathlib lemmas of §2.6 (resultant table shape, prime-divisor
order characterisation, Zsigmondy) and for `Z[omega]` cubic
reciprocity / primary-element API needed by M16.1. Every harvested
lemma passes: (1) restatement in our notation, (2) hypothesis check
on non-solution slice point `y = 12` (catches the factor-3 trap
shape), (3) mutation test (negate conclusion / drop hypothesis,
confirm the test detects it), (4) build against pinned Mathlib in
GHA before it enters any file that claims progress.

**Test.** Timebox: one pass over TauCeti PrimitivePrimeDivisors +
Mathlib `NumberTheory/Zsqrtd` / Eisenstein API surface; output is a
lemma inventory with exact names, not prose. **Kill criterion:**
inventory empty or statements incompatible => formalise the three
lemmas directly (finite divisor sets make this cheap). **Payoff:**
M16.1/M16.3 become Lean-feasible without new theory libraries.

## 4. Recommended test order (for the parent to dispatch after theories-h2.md)

1. **M16.1 mod-3 / lambda^4 product-class test** — hours, elementary,
   decisive kill or new congruence. First.
2. **M16.6 lemma inventory** (TauCeti + Eisenstein API) — parallel,
   unblocks Lean shape for everything else.
3. **M16.3 exponent census** — light computation, labelled partial
   factorisations; decides whether powerful-value method has a premise.
4. **M16.2 sector census + `t16` Thue search** — only if M16.1 shows
   near-incompatibility (otherwise density thinning, already priced).
5. **M16.5 one-page paper test** at `t = 13` — expected dead, cheap.
6. **M16.4** — queued behind cond2 unpausing; do not dispatch under
   the one-problem (delta) rule.

Explicit non-goals: no new sieve-density claims, no Jacobian
factorisation revival, no composite-`t` pullback, no citing
conditional spectral/Zsigmondy preprints as unconditional input, no
`tau(2t-1)-1` rank prior as a unit count.

## 5. Friction footer

- Trouble: external search results mix refereed formalisations
  (FLT-regular), plausible community Lean (TauCeti Zsigmondy), and
  unrefereed December-2026 lab claims (DeepMind, Axiom, Pham) at the
  same visual authority. Two of the four would silently import
  conditional inputs (spectral height, named axioms) into an
  unconditional column if quoted by headline.
- Rule: every external lead in theories-h2.md carries (refereed? /
  code public? / conditional on what? / statement checked on a slice
  point?) before it can rank a moonshot; conditional leads may supply
  method, never margin.
- Secondary: the factor-3 trap (`Phi_4(12) = 5*29`) and conditional
  factorwise norm (`17 | Phi_16(12)`) both punish slice-point
  testing done naively; tests must be contrapositive-shaped.
  Rule recorded in §1; apply to every cyclotomic test brief.

---

# Rank t10

# T10 Moonshot: Bilu–Hanrot / Tzanakis Thue machinery vs H2

Moonshot 10 of 25. Scope: can Thue-equation technology
(Tzanakis–de Weger 1989; Bilu–Hanrot 1996/1998/1999) close any remaining
H2 curve, bypassing Coleman true-annihilator and/or delta_class/GRH?
No git, no heavy run in this note. Labels: **[checked-local]** verified in
tree or by light computation here; **[web]** external source read in search
results; **[claim]** unrefereed December 2026 AI-lab/GitHub claim, audit
owed; **[design]** proposal.

**Naming pin.** There is no joint "Bilu–Hanrot–Tzanakis" paper. The stack is:
Tzanakis–de Weger, *On the practical solution of the Thue equation*,
J. Number Theory 31 (1989) 99–132; Bilu–Hanrot, *Solving Thue equations
of high degree*, J. Number Theory 60 (1996) 373–392 (DOI
10.1006/jnth.1996.0129) **[web]**; Bilu–Hanrot, *Solving superelliptic
Diophantine equations by Baker's method*, Compositio Math. 112 (1998)
273–312 **[web]**; Bilu–Hanrot, *Thue equations with composite fields*,
Acta Arith. 88 (1999) 311–326 **[web]**. Do not confuse with
Bilu–Hanrot–**Voutier** (primitive divisors), already an open published
hypothesis in-repo (OBLIGATIONS row 24, pronic) **[checked-local]**.

**Verdict up front: direct route NO-GO, one variant worth a cheap test.**
Thue machinery needs a *fixed* right-hand side so one algebraic factor is
tiny; H2 curves have growing RHS and no tiny factor. The superelliptic
extension needs number fields of degree ~10^3 at t17–19. The solver also
inherits exactly our GRH wall (fundamental units / class group of K_t).
The only genuinely new idea found is an Eisenstein bilinear reformulation
(§4) whose smallness is in the *argument*, not the modulus — a
two-logarithm form in a quadratic field, where effective Baker bounds are
classical and possibly now Lean-importable (§5). Test protocol §6, kill
criteria included.

## 1. What the machinery actually does

Thue equation: `F(u,v) = m`, `F` irreducible binary form degree `n >= 3`,
`m` fixed. Write `F(u,v) = a * prod_j (v - alpha_j u)`. For a large
solution one factor is exceptionally small:
`|v - alpha_{j0} u| ~ |m| / |u|^{n-1}`. In `K = Q(alpha)`,
`beta = v - alpha u = mu * prod_i eps_i^{b_i}` (mu from finitely many
norm-equation representatives, eps_i fundamental units, r = unit rank).
Ratios of conjugates give linear forms
`Lambda = log|mu_j/mu_k| + sum_i b_i log|eps_i^{(j)}/eps_i^{(k)}|`
that are exponentially small in `log|u|`. Baker's theory (linear forms in
logarithms) lower-bounds `|Lambda|`, hence an explicit but astronomical
bound on `max|b_i|`. Then *reduction*: Tzanakis–de Weger use LLL on an
r-dimensional lattice; Bilu–Hanrot's observation is that there are r−1
independent such forms, equivalently r forms in **two** logarithms with
two unknown coefficients, so Baker–Davenport continued-fraction reduction
suffices and LLL in high dimension is avoided **[web]**. Solved examples:
degree 19 (`2x^19 + y^19 = ±1, ±2`, r=9) and degree 33 (r=32) **[web]**;
composite-field variant (small subfield degree >= 3) reached degree 2505
totally real **[web]**. PARI/GP `thueinit`/`thue` implements Bilu–Hanrot
improvement of Tzanakis–de Weger; Sage inherits it **[web]**. Crucially,
PARI docs: `thueinit(P, flag)` with flag nonzero certifies
unconditionally, otherwise GRH is assumed **[web]** — certification is
`bnfcertify` on the Thue field, i.e. our delta wall in another costume.

Superelliptic extension: `a y^p = f(x)` reduced *directly* to linear
forms in logarithms (no intermediate Thue/unit equations), Baker–Davenport
reduction, enumeration below reduced bound; algebraic data in fields of
degree at most `p n (n-1)/2`, n = deg f; examples only p=3, n=4 **[web]**.

## 2. Why direct application to C_t fails (three independent reasons)

H2 desk form: `x^2 + x + 1 = R_{2t}(y)`, curve
`C_t : X^2 = 4 R_{2t}(y) - 3 =: f_t(y)`, deg f_t = 2t−1, genus t−1,
descent field `K_t = Q[z]/(g_{2t})`, `g_{2t} = z^{2t-1} + 4 sum_{i<2t-1} z^i`,
signature (1, t−1), unit rank t−1 **[checked-local: master-theory.md]**.

**(a) No tiny factor.** Thue smallness comes from fixed m. Here
`prod_j (y - alpha_j) = f_t(y)/4 ~ y^{2t-1}` with every
`|y - alpha_j| ~ y` for large y (roots alpha_j are fixed, mostly complex,
one real). No conjugate ratio is exponentially small; the linear form is
O(log y), not `exp(-c log y)`. Baker gives nothing. This is the same
reason integral points on hyperelliptic curves are *not* Thue equations:
the classical route is descent `y - alpha = kappa * xi^2` in K_t
(kappa in a finite squareclass set) — which is exactly our existing
Schaefer 2-descent/Selmer computation, already done, ker under threshold
all t. Pairing two roots to force a Thue equation
`kappa xi^2 - kappa' xi'^2 = alpha' - alpha` lives in the compositum
Q(alpha, alpha'), degree ~(2t−1)(2t−2): t17 → 1056, t18 → 1190,
C19 → 1332. Bilu–Hanrot superelliptic bound `p n (n-1)/2` with p=2,
n=2t−1 gives the same numbers. No implementation (PARI/Magma/Sage) does
algebraic data (units, class group, norm representatives) in degree
~10^3 fields with huge discriminants (log10|d_K| already 82.64 at C19
before compositum). Composite-field speedup needs a small subfield of
degree >= 3 **[web]**; K_t has Galois group expected S_{2t-1}, no
subfields at all. Dead.

**(b) GRH inheritance.** Even where a Thue equation exists, solving it
needs fundamental units + norm representatives in the Thue field,
GRH-conditional unless certified **[web: PARI flag]**. For K_t that
certification is delta_class itself: t9 certified, t10–16 BDDF-numeric,
t17–19 blocked. Thue does not bypass the wall; it re-imports it.

**(c) Lean absence.** Mathlib (pinned v4.34.1) has no Baker lower bound,
no Thue solver, no LLL-based reduction certificate format. Formalising
Tzanakis–de Weger end-to-end is a multi-thousand-LOC analytic project
comparable to Poitou M1–M4, for a route that fails (a) anyway.

## 3. What Thue machinery *could* still do in-repo (minor)

- **Small-t cross-checks.** For t=3,4,5 auxiliary Thue equations from
  factorisations (e.g. coprime-factor splits) are PARI-solvable in
  seconds and could independently cross-check Coleman/Selmer exports.
  Evidence only; GRH flag must be quoted whole. Not a closure path.
- **Pronic/BHV adjacency.** OBLIGATIONS row 24 (Bilu–Hanrot–Voutier
  primitive divisors, l>=15) is a different theorem; Thue solvers do not
  discharge it. Do not let the shared surnames blur the obligation.
- **Reduction-step technology transfer.** Baker–Davenport continued
  fractions are the cheapest rigorous reduction in the whole stack and
  are elementary to formalise (continued fractions exist in Mathlib).
  If any future H2 argument produces a two-logarithm form with explicit
  Baker bound, the reduction half is Lean-feasible (~200–400 LOC
  estimate **[design]**). §4 is a candidate producer.

## 4. The moonshot variant: Eisenstein bilinear form (argument smallness)

Factor the even repunit: `R_{2t}(y) = R_t(y) (y^t + 1) = x^2 + x + 1`.
For even y: `gcd(R_t(y), y^t+1) | 2` (since y^t ≡ 1 mod R_t(y), so
y^t+1 ≡ 2) and both factors odd, hence **gcd = 1** **[checked-local:
light computation t=3..8, y in {2,4,6,12}, gcd=1 throughout]**.
In Eisenstein integers Z[ω], ω = e^{2πi/3} (UFD), `x^2+x+1 = N(x-ω)`.
Prime p ≡ 2 mod 3 dividing x^2+x+1 has even exponent; by coprimality the
exponent inside each factor is already even, so under a putative solution
each factor is itself a norm: `R_t(y) = N(A)`, `y^t+1 = N(B)`,
`A B = unit * (x - ω)`. (Without a solution this fails in general —
checked: e.g. t=4, y=2, neither factor represented **[checked-local]** —
so representability is a genuine sieve condition, same family as the
existing Jacobi/Φ exclusions.)

Now the key identity: `AB - conj(AB) = (x-ω) - (x-ωbar) = ωbar - ω`,
i.e. **Im(AB) is a fixed constant** (√3/2 up to unit), while
`|A| ~ y^{(t-1)/2}`, `|B| ~ y^{t/2}`. So `arg(AB) ~ y^{-(2t-1)/2}`:
the *argument* of AB is exponentially small in log y. Writing
A = a1 + a2 ω, B = b1 + b2 ω, Im(AB) = const is one bilinear Diophantine
equation in four unknowns with two norm constraints
`N(A) = R_t(y)`, `N(B) = y^t + 1` (polynomials in y). Equivalently
`AB / conj(AB) = e^{2i arg(AB)}` is a unit-modulus algebraic number
extremely close to 1, and `log(AB/conj(AB))` is a linear form in
logarithms of A, B and conjugates — but A, B are unknown, so this is not
yet Baker-ready. It becomes Baker-ready only if A, B are pinned to finite
families: A is determined by y via `N(A) = R_t(y)`, and representations
of values of R_t by the norm form are governed by the same descent data
we already compute. Honest assessment **[design]**: this is a
repackaging of the Z[ω] splitting already audited (curve-bypass thinning
50–160×, closes 0), *unless* the bilinear equation plus norm constraints
can be eliminated to a genuine binary Thue equation in two unknowns.
Elimination attempt: parametrise B via `y^t + 1 = N(B)`; for t odd/even
B has structure from `y^t = -1` roots in cyclotomic fields — degree
φ(2t) or φ(t), small when t has few prime factors (t=17: φ(34)=16;
t=18: φ(36)=12; C19: φ(38)=18). A norm equation in Q(ζ_{2t}) with
`N_{Q(ζ)/Q}(y - ζ) = Φ_{2t}(y)` dividing y^t+1 is already our Φ-sieve.
The new content would be coupling A and B through Im(AB)=const across
two different fields (quadratic × cyclotomic) — a Thue–Mahler-flavoured
system. No literature hit found for this exact coupling **[web: searches
2026-12-21]**; treat as original-design, high risk, cheap to kill (§6).

## 5. Lean landscape: effective Baker may already exist (audit owed)

Searches found December 2026 claims that change the cost model if true:

- **ABC-RESEARCH** (GitHub, created 2026-12-04): claims Lean 4/Mathlib,
  0 sorry/custom axioms, *effective* Archimedean and p-adic Baker bounds
  (single-exponential, no (log B)^n), Thue/Thue–Mahler bounds, subexponential
  abc; produced with Gemini 4 Neon; toolchain v4.37.0-rc1 (not our pin)
  **[claim]**. aiXiv abstract repeats the claim, authors not reviewed
  **[web]**.
- **carlok/diaz-modulus-lean + baker-linear-forms-lean**: qualitative
  Baker theorem (linear independence of logs, constant term) formalised,
  standard axioms, Lean/Mathlib v4.36.0 **[claim]**. Qualitative is
  *insufficient* for Thue: no explicit constant, no bound on exponents.
- **Chudnovsky–Chudnovsky arXiv:2611.39117**: ineffective measure for
  linear forms in logs, Lean-verified ancillary files **[claim]**.
  Ineffective constant — also insufficient for computation, useful only
  for finiteness statements we do not need.
- **TauCeti** library: Thue/Thue–Mahler *reduction* to unit equations
  formalised, Baker/Yu inputs taken as hypotheses **[web]** — confirms
  the reduction half is formalisable, the analytic half is the gap.

If ABC-RESEARCH's effective Baker statement is real, correctly stated
(algebraic α_i, complex log branches, explicit constants), and importable
at acceptable closure size, then any two-log form we can manufacture
(§4, or Bennett–de Weger-style |a x^n − b y^n| = 1 shapes) becomes a
finite check with Baker–Davenport reduction formalised in-house. That is
the actual moonshot: **import effective Baker, manufacture a two-log
form, reduce by continued fractions**. Audit before any reliance:
statement match, axiom print, toolchain port v4.37-rc1 → v4.34.1,
import-closure LOC/RAM vs LTS single-file rules (external imports barred
for LTS; in-repo closure only, same caveat as Poitou T01).

## 6. Test protocol for parent (cheap first, kill criteria)

1. **PARI toy + GRH flag (minutes).** `thueinit(x^13-5)`, `thue(tnf,-4)`
   expect [[1,1]] GRH-conditional; rerun flag=1 unconditional, time it.
   Then a degree-19 Bilu–Hanrot example shape. Purpose: calibrate what
   "solved" costs and confirm flag semantics in our PARI version.
   Kill: none — calibration only.
2. **Degree/regulator pricing (minutes, arithmetic).** Tabulate
   compositum degree (2t−1)(2t−2) and superelliptic field degree for
   t=17,18,19 (1056/1190/1332) vs largest Thue field ever solved
   (degree 33 general, 2505 composite totally-real **[web]**).
   Kill direct route permanently if no subfield structure — expected.
3. **Eisenstein elimination probe (hours, symbolic).** For t=3 (smallest),
   attempt elimination of (a1,a2,b1,b2,y) from N(A)=R_3(y), N(B)=y^3+1,
   Im(AB)=const to a binary form equation; check degrees. If elimination
   degree explodes already at t=3, kill §4. If a Thue equation of degree
   <= 9 emerges, PARI-solve t=3 as proof of concept and price t=17.
4. **ABC-RESEARCH audit (hours).** Clone, grep flagship Baker statement,
   check α_i algebraic (not just rational/integer bases), explicit
   constant present, #print axioms, build one module at our pin or price
   the port. Kill import route if statement is rational-only, constant
   ineffective, or closure > LTS budget.
5. **Only if 3+4 pass:** manufacture two-log form for t17, explicit Baker
   bound, Baker–Davenport reduction in Python first, count survivors.
   Kill if reduced bound still > 10^6 cases.

## 7. Interaction with current critical path

- Does not unblock delta_class t17–19 (inherits it, §2b), Coleman
  true-annihilator (different smallness), or cond2 t15–18.
- If §4+§5 both pass, it is an *independent* closure for individual t
  (like QR sieve for C19), most plausible at t17 (φ(34)=16 smallest
  cyclotomic degree, B=7). Probability judgement **[design]**: direct
  Thue <2%, Eisenstein variant 5–10%, effective-Baker import being
  audit-clean ~30% (December 2026 AI-lab claims in this repo have
  repeatedly needed correction). Expected value is in the audit (step 4),
  which also serves every other Baker-flavoured moonshot.
- Credits: Gemini Neon High guidance per master-theory.md header if any
  of this reaches a submission; ABC-RESEARCH itself is Gemini-derived
  per its aiXiv record **[web]** — credit chain must be explicit.

## Sources

- Bilu–Hanrot 1996, DOI 10.1006/jnth.1996.0129 —
  https://explore.openaire.eu/search/publication?pid=10.1006%2Fjnth.1996.0129
- Bilu–Hanrot 1999 composite fields —
  http://matwbn.icm.edu.pl/ksiazki/aa/aa88/aa8842.pdf
- Bilu–Hanrot 1998 superelliptic —
  https://www.cambridge.org/core/journals/compositio-mathematica/article/solving-superelliptic-diophantine-equations-by-bakers-method/613BD988A165B9F45DC25945FF53B34A
- Tzanakis–de Weger Thue–Mahler example —
  https://math.deweger.net/papers/[10]TzdW-SpThueMahl-MathComp[1991].pdf
- PARI thue/thueinit docs (GRH flag) —
  https://www.skalatan.de/archive/pariguide/doc/Polynomials_and_power_series.html
- Sage/PARI solver provenance (Bilu–Hanrot improvement of Tzanakis–de Weger) —
  https://arxiv.org/pdf/1306.0883
- ABC-RESEARCH (claim, audit owed) — https://github.com/Miyamoto-Renya/ABC-RESEARCH
  and https://aixiv.online/abs/2612.02224
- Qualitative Baker in Lean (claim) — https://github.com/carlok/diaz-modulus-lean
- Ineffective log measure, Lean ancillary (claim) — https://arxiv.org/abs/2611.39117
- TauCeti Thue reduction, Baker as hypothesis —
  https://git.taucetiproject.org/CBirkbeck/TauCeti/commits/commit/f5d2abd79ab770f3d1eaafc9bf188783789fcd9c/TauCeti/NumberTheory/UnitEquation

Friction footer: brief named a non-existent joint paper and collided with
Bilu–Hanrot–Voutier already in OBLIGATIONS; naming pin + OBLIGATIONS grep
before research would have saved the first search round. Rule: moonshot
briefs state full citation or "method stack" explicitly; surname triples
checked against OBLIGATIONS.md first.

---

# Rank t19

# Moonshot 19 — Explicit-formula kernels beyond plateau / f_cos

Status: research note, 2026-12-21. `delta_paid=0`, GRH labels unchanged,
closes=0. No git/heavy run in this note. Every kernel claim below must state
support, shape, constant, prime-sum model, and whether S is included.

## 0. Baseline in this repo (do not re-litigate)

For a putative unramified elementary 2-extension `L/K_t`, `[L:K]=d=2^(B+1)`,
`n=2t-1`, `r1(K)=1`, the unconditional BDDF/Poitou ceiling used here is

```text
W_P(f) <= log|D_K| - n(gamma+log(4pi)) - 1
          + int_0^inf (1-f(x)) H(x) dx + (4/d) int_0^inf f(x) dx,
H(x) = n/sinh(x) + 1/(1+cosh(x)),
W_P(f) = sum_{certified split prime powers} 4 log Q/(Q^m+1) f(m log Q)
         (+ S contribution only under the Cl_S quotient accounting).
```

Admissibility is not cosmetic: zero-sum positivity needs
`F(x)=f(x)/cosh(x/2)` with nonnegative strip transform. The safe construction
is `f = autocorr(G)/||G||_2^2`, hence `fhat = |Ghat|^2/||G||_2^2 >= 0`.
Repo audit: plateau `f=autocorr(G)`, `G` trapezoid rise `B`, plateau `A`,
fall `B`, is valid; literal trapezoid `f` is invalid (min fhat about -0.91 in
the mutation control). Odlyzko cosine autocorrelation

```text
f_cos(x) = (1-|x|/T) cos(pi x/T) + sin(pi|x|/T)/pi,  |x|<=T,
int_0^T f_cos = 4T/pi^2,
```

is valid and Lean-friendly (closed-form moments), but at actual operating
points it gained nothing over actual-opt plateau (about -0.06 to -0.20 margin).
Numeric state: t9 certified by `bnfcertify=1`; t12 BDDF numeric closes
(margin +2.184, 148,992 verified witnesses); t10/t11/C13 pairing landed;
t14-t16 feasible at `B0 <= 6e6`; t17/t18/C19 BDDF deficits are roughly
18-29 at `B0=1e6` incl-S, so a kernel tweak worth `<1` cannot close them.
Any moonshot must therefore either (a) prove a multi-unit gain, (b) prove an
optimality ceiling that kills kernel search permanently, or (c) change the
explicit-formula object (multi-kernel/characters, signed kernel + zero input,
low-zero input), not merely reshape `f`.

## 1. External leads checked

1. **FLT/Prove2Me Poitou kernel formalisation (lead, verify before use).**
   Search results claim Lean proofs (Claude, Sep 2026, Mathlib 0df444a,
   Lean v4.33.1) for admissibility of `F(x)=exp(-11x^2/100)/cosh(x/2)` and an
   Odlyzko discriminant bound for totally complex fields degree >=24:
   https://prove2.me/theorems/7eecb2e9-fd88-59e3-a23e-005e04c6559b and
   https://beta.prove2.me/theorems/2dbea469-b4a9-5d23-a9f0-df3bfb385dab .
   The displayed formal statements end in `sorry` placeholders on the page, so
   this is **not** evidence of a usable proof until source, axioms, and build
   are obtained and replayed. Even if real: totally complex signature does not
   match `K_t` (`r1=1`) or `L` (`r1=d`), and discriminant lower bound is the
   dual direction from our split-prime upper ceiling. Reusable part would be
   kernel admissibility/strip positivity and archimedean integral technology.
   Test: locate source repo/commit, `#print axioms`, port only the kernel
   lemma shape; kill if no source or axioms exceed standard three.

2. **GitHub finite kernel pieces.** `anaxia-research/liouville-energy-rh`
   explicitly says Weil/Poitou explicit formula is not formalised in Mathlib,
   but formalises finite pieces for `G(u)=(1-u)cos(pi u)+sin(pi u)/pi`
   (our `f_cos` shape), sinh/cosh tail bounds, and a final inequality from an
   explicit-formula hypothesis:
   https://github.com/anaxia-research/liouville-energy-rh .
   Useful as a Lean-shape reference for `f_cos`, not as Poitou discharge.
   Other RH-claim repos found in search are not used: extraordinary claims,
   no audited transfer to Dedekind `zeta_L`.

3. **Class-group generator kernels.** Grenie-Molteni note BDDF weight is a
   convolution square of a one-step function; two/three-step convolution
   squares improve GRH generator constants (6.04, 4.81 vs Bach-type constants),
   and multistep versions do better experimentally:
   https://arxiv.org/abs/1607.02430v4 . This supports discrete multi-step
   `G` optimisation, but constants are GRH/asymptotic; our gate is finite,
   unconditional, actual prime sums. Hughes/Jaswal-style optimised
   autocorrelation test functions are the same family (preprint, unrefereed):
   https://hexagonmath.org/api/v1/works/2612.01388v1/source?path=main.tex .

4. **Cohn-Elkies / Fourier-positive LP duality.** OpenAI Aug 2026 geometry-of-
   numbers Lean certificates use linear programming over Fourier-positive test
   functions; the transferable idea is primal kernel + dual obstruction
   certificate, not sphere packing itself:
   https://blog.ecitis.org/openai-sphere-packing-codes-ehrhart/ .
   For BDDF, the dual could prove no admissible kernel closes t17 at given
   `B0`, ending kernel search with a theorem instead of folklore.

5. **Low zeros.** Omar's note: Odlyzko vs Serre inequalities from Weil explicit
   formula, contribution of low zeros can improve discriminant bounds:
   https://www.cambridge.org/core/services/aop-cambridge-core/content/view/27AE7C4A8DE5F082B07D292010A75696/S1461157000000656a.pdf/note_on_the_contribution_of_low_zeros_to_weils_explicit_formula_for_minimal_discriminants.pdf .
   Transfer: if `zeta_L` has a low zero, repulsion/zero-free input may allow a
   signed or notched kernel; if no low zero, archimedean term improves. Either
   way is a dichotomy kernel, not a single positive `f`.

## 2. Moonshot A — Finite-B0 SDP-optimal discrete kernel + dual kill certificate

**Idea.** Stop optimising asymptotic shape. For each field and cutoff `B0`,
maximise the exact finite objective over discrete step `G` on grid `h`:

```text
maximise_g  W_actual(autocorr(g)) - Ceil(autocorr(g))
subject to  ||g||_2 = 1, g supported on M grid points, g >= 0 optional.
```

Both terms are quadratic forms in `g`: prime weights give a Toeplitz matrix
`P` with entries from certified split primes at lags `m log Q`; ceiling gives
archimedean/pole quadratic form `C` from `int (1-f)H` and `int f`. So the
optimum is the top generalised eigenvalue of `(P-C, I)` — Rayleigh quotient,
exactly the discrete `g*` already identified, but with **actual prime lag
matrix** instead of continuum density. Rounding `g*` to integers gives exact
rational `f`, `epsilon=1-R1/R0`, pole term; Lean checks via Kronecker-style
integer arithmetic, no quadrature.

**Why it might beat plateau/cos:** plateau/cos are two-parameter families;
eigenvector `g*` is the exact optimum in the discrete class and can put mass
where actual split primes sit in log scale. Expected gain over plateau is
probably small (cos already within 0.2), so the real prize is the **dual**:
top eigenvalue is an upper bound for every discrete kernel on that grid;
refining `h` and bounding discretisation error could prove
`sup_f margin(t17,B0) < 0` for all admissible `f`, a permanent kill theorem.

**Test (cheap, decisive):**
- Build `P-C` for t12 (known close), t14/t15/t16 (feasible), t17 (deficit).
  Use actual certified/paired records where available; label density-proxy
  runs as proxy, never certified.
- Report eigenvalue margin vs plateau margin at same `(B0,S accounting)`.
- Kill A as a closer if gain `<0.5` at t14-t16 and `<2` at t17; keep A as
  dual-kill if eigenvalue bound + discretisation error still `<0` at t17 for
  `B0` up to feasible witness counts.
- Lean artefact: integer `g` vector, exact `R_k`, margin rational; PSD/
  autocorr positivity by construction, no eigenvalue proof needed for primal.
  Dual certificate needs rational PSD decomposition of `lambda I-(P-C)`.

**Failure modes:** prime lag matrix from uncertified records overstates `P`;
grid aliasing at small lags; `g>=0` constraint dropped silently (autocorr
still valid for signed `g`, but prime weight `f` can go negative at some lags —
that is allowed only if objective uses actual signed weights, which it does);
discretisation error swamps dual bound.

## 3. Moonshot B — Character multi-kernel explicit formula for elementary abelian L/K

**Idea.** `L/K` is elementary abelian 2-extension, so

```text
zeta_L(s) = zeta_K(s) * prod_{chi != 1} L(s, chi),
```

product over quadratic characters of `Cl_S(K)/2`. A certified split prime has
`chi(p)=+1` for every `chi`; a general prime has a sign vector. Instead of one
kernel for `zeta_L`, use a nonnegative combination of kernels `f_chi` for each
character L-function, or equivalently a kernel on the group algebra
`R[(Z/2)^(B+1)]`. Optimise weights over characters to maximise split-prime
contribution relative to sum of archimedean/conductor terms. Conductor of each
quadratic `chi` is trivial (unramified), archimedean factor depends only on
sign at real places — for `r1(K)=1`, characters split into even/odd at infinity,
giving two archimedean types. This is a genuine enlargement: single-kernel
BDDF is the diagonal subspace `f_chi = f`.

**Why it might gain:** primes that split completely are exactly those with all
signs `+`; character weighting can reward the all-plus pattern more than the
average pattern, like a Walsh-Hadamard filter. In coding terms, BDDF uses the
all-ones codeword weight; multi-kernel uses the full dual code. Gain bounded
by character orthogonality — plausibly `O(1)`, not 18-29, unless archimedean
types differ enough. Still worth one numeric test because it is the only
kernel idea that uses the actual group structure.

**Test:**
- Model prime sign vectors by Chebotarev density over `(Z/2)^(B+1)` plus actual
  splitting data for certified primes; compute LP optimum over character
  weights with positivity per character (each `f_chi` autocorr).
- Kill if density-model gain `<1` at t17/t18/C19 or if Lean cost (Artin
  L-functions, absent from Mathlib) exceeds single-kernel Poitou by >30%.
- Note: formalisation cost is high (Hecke L-functions for quadratic characters
  of `K`, not Dirichlet over Q). Only pursue if numeric gain is multi-unit.

## 4. Moonshot C — Signed kernel + zero-density / low-zero dichotomy

**Idea.** Positivity `fhat>=0` everywhere is sufficient, not necessary, if we
pay for negative part with zero-density estimates or a low-zero dichotomy:
choose `f` maximising prime weight minus ceiling minus
`int_{fhat<0} |fhat| * (zero density bound)`. Beurling-Selberg extremal
functions and prolate/DPSS concentration are the classical signed-kernel
technology. Dichotomy version: either `zeta_L` has a zero in a low box
(then Deuring-Heilbronn repulsion / explicit zero contribution helps) or it
does not (then a kernel with notch at low frequencies is admissible in effect).

**Why it might gain:** positive-definite constraint is the main shape limiter;
signed kernels can approximate a sharp log-cutoff `1_{x<=log B0}` much better,
raising `W` per witness. This is how explicit-formula bounds are sharpened in
practice (Odlyzko low-zero tables). Risk: zero-density for `zeta_L` degree
`d*n` huge (d up to 1024) — density bounds scale with `log|D_L| = d log|D_K|`,
after dividing by `d` may still be usable, but constants could eat the gain.

**Test:**
- Numeric: optimise signed `f` on grid with penalty
  `lambda * int |fhat_-|` for a range of `lambda`; plot margin gain vs
  negative mass. If gain `<2` before negative mass exceeds plausible
  zero-density payment, kill.
- Literature gate: explicit zero-density constant for Dedekind zeta with
  `r1=d` signature, stated per unit `d`. No constant, no pursuit.
- Lean cost: highest of all options (zero counting already in M3, plus density
  estimate). Only if numeric gain is large.

## 5. Moonshot D — Gaussian Poitou kernel with imported admissibility

**Idea.** `F_a(x)=exp(-a x^2)/cosh(x/2)`, i.e. `f_a(x)=exp(-a x^2)`.
Pole term closed form `sqrt(pi/a)`-type; archimedean integral one-parameter;
strip positivity from Gaussian Fourier transform. If FLT/Prove2Me kernel lemma
is real and source-available, admissibility may already be formalised.
Optimise `a` per field/`B0` on actual prime sums.

**Expected value:** low as a closer (Gaussian tail wastes prime weight at large
log Q or archimedean term at small a; plateau/cos likely dominate), high as a
Lean shortcut if admissibility proof imports cleanly and margin loss vs
plateau is `<` existing slack at t10-t16. Test is one script: actual-sum
margin vs plateau at t12/t14/t15/t16, optimal `a`. Kill as closer if loss
`>0.5`; keep as formalisation fallback if loss `< slack`.

## 6. Moonshot E — Kernel adapted to S and ramification (local-factor kernel)

**Idea.** Current accounting drops non-certified primes and treats S by
quotient. A kernel with prescribed values at finitely many lags
`x=log Nq` for `q in S` and ramified primes could extract exact local
contributions instead of lower bounds, and avoid double-counting corrections.
Finite interpolation constraints on `f` (values/derivatives at S lags) inside
SDP A. Gain is at most S-weight already counted as lower bound — small, but
it removes accounting slack and audit risk. Fold into A as constraints; do not
staff separately.

## 7. Ranking and exact next tests

| Rank | Idea | Next artefact | Kill criterion |
|---|---|---|---|
| 1 | A: SDP/Rayleigh actual-lag kernel + dual | `drafts/kernel_sdp_audit.py`: eigenvalue margin vs plateau t12/t14/t17, actual vs proxy labelled | gain `<0.5` feasible fields and dual not negative at t17 |
| 2 | D: Gaussian import test | margin-vs-plateau script + source/axiom check of Prove2Me lead | loss `>0.5` or no source |
| 3 | B: character multi-kernel | density-model LP gain t17/t18/C19 | gain `<1` |
| 4 | C: signed/low-zero | signed-kernel penalty curve + zero-density constant lookup | gain `<2` at payable negative mass |
| 5 | E: S-lag constraints | fold into A | n/a |

Honest ceiling: kernel research most likely buys `<1` margin and a dual kill
theorem for t17-t19, not closure. Closure still needs Poitou core formalisation
for t10-t16 and a non-kernel exit (spectral/QR or R6 decision) for t17-t19.
Do not let kernel optimisation become prep-sheet stacking: one script, actual
sums, RESULT line, then keep or kill.

Friction footer: external kernel claims arrived with formulas stripped and one
formalisation lead displays `sorry` in its statement; rule: kernel artefacts
state `(support, shape, constant, prime-sum model, S included/excluded, gain)`
and formalisation leads are source+axioms checked before any margin is quoted.

---

# Rank t13

# t13 — Genus theory moonshots for Goormaghtigh R1.H2

Status: research only. `delta_paid=0`, GRH labels unchanged, closes nothing.
No git / heavy CAS / Lean run in this slot.

## 0. Where genus theory could bite, and the standing kill

Target recap (self-contained): $C_t:X^2=4R_{2t}(y)-3$, genus $t-1$,
descent field $K_t=\mathbf Q[z]/(g_{2t})$,
$g_{2t}=z^{2t-1}+4\sum_{i<2t-1}z^i$, $n=2t-1$, signature $(1,t-1)$,
$\pi_2=z^t/2$, $\mathfrak p_2=(\pi_2)$ principal, $R_2$ 2-maximal
(verified in-tree). Need
$\delta_{\rm class}(t)=\dim_{\mathbf F_2}\mathrm{Cl}_{S}(K_t)[2]$-type
defect $\le B_t$ (t9=2, t10=5, t11=4, t12=2, C13=8, t14=5, t15=7,
t16=8, t17=7, t18=4, C19=9); $\delta_{\rm unit}=0$; t9 certified
$\delta=0$; BDDF numeric closes t9/t12, feasible t10–t16, dead
t17–t19; Poitou-in-Lean core (10–13.5k LOC) is the payment vehicle.

**Standing kill (do not re-propose naively).** In-tree record
(`drafts/delta_t12_paper_kills.py`, `delta_class_gs_shaving.md`,
`delta_class_alternatives_after_routeA.md`): ramified primes in $S$
give genus characters = a *quotient* of the dual of
$\mathrm{Cl}_K[2]$ — structure / lower-bound information. Genus
theory cannot upper-bound $\dim\mathrm{Cl}_S[2]$ or exclude
non-genus classes; $K_t$ is non-Galois of odd degree, so classical
ambiguous-class arguments do not apply to $K_t/\mathbf Q$ at all.
Every moonshot below is therefore an *inversion*: use genus theory
on a quadratic (or $S$–$T$) extension where it is exact, and move
the information to $K_t$ by norm, capitulation, governing-field
Frobenius, or as a certificate-compression layer inside Poitou —
never as a direct upper bound on $\delta_{\rm class}$.

## 1. What exists in Lean / major-lab formalisation (checked 2026-12-21)

- **Mathlib 4.34.1**: `ClassGroup`, `NumberField.Units.rank`,
  `HeightOneSpectrum`, `jacobiSym` (over $\mathbf Z$ only). No genus
  theory, no Rédei matrix/symbol, no local/global Hilbert symbol,
  no governing fields. Any genus route is new library, not import.
- **Alpöge + Claude, GRH-for-Dirichlet-$L$ in Lean 4 (2026)**:
  contains `classGroup_sq_bijective` — for prime
  $d\equiv7\pmod8$, squaring is a bijection on
  $\mathrm{Cl}(\mathbf Q(\sqrt{-d}))$, i.e. odd class number, proved
  as genus theory for prime discriminant (std-axioms claimed).
  This is the only machine-checked genus-theory fragment found;
  it is quadratic-over-$\mathbf Q$, prime-discriminant only.
  Source: https://the-omega-institute.github.io/trureturing-mdbook/Blueprint/D5/S3/Zeros/GRH/Lib/CM/Genus/QuadraticZeta.html
- **Prove2Me / TYZ genus sums (Nov 2026, Mathlib v4.33.1)**:
  definitions only — $g(n)=\#(2\mathrm{Cl}(\mathbf Q(\sqrt{-n})))$
  via `powMonoidHom 2` range cardinality, admissible partitions of
  prime factors. No genus theorem proved.
  Source: https://prove2.me/theorems/c5ee3dc8-7cd0-40be-b4e9-1c7db8493a4f
- **Expository (not Lean)**: Elber, genus theory via
  $\mathrm{Pic}(\mathcal O_L)^G=\mathrm{Pic}(\mathcal O_L)[2]$ for
  quadratic $L/K$ with $\mathrm{Pic}\,\mathcal O_K=0$, Galois
  cohomology of $\mathrm{Div}/\mathrm{PDiv}$ — the cleanest
  formalisation blueprint found, and it generalises to $L/K$
  quadratic over any base with trivial class group.
  Source: https://dfoiler.github.io/posts/2025/11/genus-theory/

Gap note: two follow-up web searches (GitHub Lean genus repos,
capitulation bounds) failed with a local worker error and were not
retried; the Lean inventory above is from the three successful
searches plus in-tree Mathlib knowledge. Treat "only fragment
found" as search-bounded, not exhaustive.

## 2. Moonshots, ranked

### M13.1 — $S$–$T$ genus theory as Poitou certificate compression (most plausible)

Mfumu–Maire (arXiv:2407.03754, 2024) develop genus theory for a
number field $K$ with tame ramification in $T$ and splitting in
$S$ through a governing field: the $S$–$T$ genus number of a cyclic
degree-$p$ extension $L/K$ is expressed via the rank of a matrix of
Frobenius elements of ramified primes in the governing extension;
for quadratic $L/\mathbf Q$ these are Legendre symbols between
ramified primes and $S$.
Source: https://arxiv.org/pdf/2407.03754

Inversion for us: BDDF/Poitou already pays for $H_{\rm known}$
(the span of $S$ + certified witnesses in
$\mathrm{Cl}_S/2\mathrm{Cl}_S$) by explicit $\alpha\alpha'=\pm p$
witnesses (148,992 at t12). The genus part of that span is exactly
the part computable by a Rédei-type matrix over the ramified
primes of $\mathrm{disc}(K_t)$ — whose odd part is the single
explicit integer
$(4(2t)^{2t}+3^{2t}(2t-1)^{2t-1})/(8t-3)^2$ (in-tree disc formula).
If its prime factorisation is short (testable per $t$), the genus
subspace of $H_{\rm known}$ gets a matrix-rank certificate of size
$O(\omega(\mathrm{disc})^2)$ instead of thousands of witnesses,
shrinking the Lean witness payload for t14–t16 where counts are
largest. This does **not** change $\delta_{\rm class}$ or margins;
it attacks the 30 min / 7 GB LTS witness-ingestion wall, which is
a real gate (packed-Nat benchmark pending).
Test (light, next slot): factor odd disc part for t=10..16
(ECM, already the in-tree degree-$\ge31$ discipline), count
$\omega$, build Legendre/Rédei matrix over ramified primes $\cup S$,
compare its rank to the genus part of computed $H_{\rm known}$.
Kill criterion: $\omega$ large ($>25$) or rank mismatch vs computed
span — then compression is illusory, stop.

### M13.2 — Genus theory on the quadratic resolvent / Eisenstein side, norm transfer

Classical genus theory is exact for quadratic fields. Two quadratic
fields are already in the proof: $\mathbf Q(\sqrt{-3})$
($\mathbf Z[\omega]$, spectral side) and
$\mathbf Q(\sqrt{8t-3})$ ($g_{2t}(1)=8t-3$, Jacobi sieve
$((y-1)/(8t-3))$). Their 2-class groups are Rédei-matrix computable
in closed form, and Alpöge's Lean fragment covers prime
discriminants. Moonshot: a norm/capitulation diagram
$\mathrm{Cl}(\mathbf Q(\sqrt{8t-3}))[2]\to\mathrm{Cl}(K_t)[2]$
(or via the compositum $K_t(\sqrt{8t-3})$, a quadratic extension of
$K_t$ where Elber's $\mathrm{Pic}^G=\mathrm{Pic}[2]$ applies if the
base class group were known — circular) — honest assessment:
capitulation kernels bound what *dies* in an extension, i.e. again
lower/structure information, and no in-tree mechanism converts it
to an upper bound on $\delta_{\rm class}$. Value is only as a
consistency check on computed $\mathrm{Cl}_S$ (genus characters must
match), catching exporter bugs cheaply. Rank: cheap audit, not a
closure route. Do not staff beyond a one-script check.

### M13.3 — Rédei / governing-field 4-rank and 8-rank for $t17$–$t19$ R6 shrinkage

Stevenhagen/Cohn–Lagarias governing fields determine 2-, 4-, 8-ranks
of quadratic class groups from Frobenius in a governing extension;
Stokvis (2025) extends Rédei reciprocity to hyperelliptic function
fields for 8-rank.
Source: https://ir.cwi.nl/pub/36081/36081.pdf
Inversion: our R6 fallback is targeted GRH($\zeta_L$) for
t17/t18(/C19) with $\sim$300 witnesses. Genus/Rédei theory says the
*first* layer ($\mathrm{Cl}[2]$ genus part) is unconditional and
matrix-computable; the GRH is only needed for the non-genus part.
Moonshot: restate R6 as GRH only for the quotient
$\mathrm{Cl}_S[2]/(\text{genus part})$, i.e. a smaller-degree
putative $L$ ($d$ reduced by $2^{\text{genus rank}}$), if the genus
rank at t17–t19 is $\ge2$–$3$ this shrinks $d=256/32/1024$
materially and weakens the named hypothesis — better LTS honesty
even if Jason still must decide R6. Test: compute genus rank from
ramified-prime Legendre matrix at t17/t18/C19 (needs disc
factorisation, ECM at degree 33–37 — feasible, in-tree discipline).
Kill criterion: genus rank 0–1, or genus part already inside
$H_{\rm known}$ accounting (double-count — the standing BDDF rule:
$S$ records dropped from $W_{\rm reduced}$, no double-count).

### M13.4 — Maire compositum trick, inverted (speculative, likely dead)

Maire: a field with trivial class group can sit below an infinite
unramified extension via compositum with a nonabelian stem field;
genus theory + Golod–Shafarevich applied to the compositum.
Source: https://teoyujie.org/essays/mathematics-reading-list/on-infinite-unramified-extensions/
Inversion attempt: $K_t$ *is* a stem field (expected Galois group
$S_{2t-1}$). If $\delta_{\rm class}$ were large, GS on a compositum
$K_t\cdot\mathbf Q(\sqrt d)$ would force infinite 2-tower,
contradicting Odlyzko root-discriminant bounds — but in-tree record
already kills GS shaving (finiteness unproved at these root
discriminants 67–171; GS bounds relations from below, never
$d(\mathrm{Cl}[2])$ from above; C13 Slot GS undecided EXIT:124).
Genus theory does not repair the direction. Recorded to prevent
re-proposal; reopening needs a cited relation-side bound, per
in-tree rule.

### M13.5 — Function-field genus theory for the Coleman side (orthogonal)

Stokvis's hyperelliptic function-field Rédei theory governs 8-rank
of class groups of $y^2=D(x)$ over $\mathbf F_q(x)$ — i.e. 2-power
rank of Jacobians of hyperelliptic curves over finite fields.
Our Coleman disks live on $\widetilde C_t/\mathbf F_p$ ($p=3,5$);
$\#J(\mathbf F_p)$ 2-part and the formal-log multiple $m$ killing
$J(\mathbf F_p)$ are exactly finite-field Jacobian arithmetic.
Moonshot: genus/Rédei matrix over $\mathbf F_p$ roots of
$f_t\bmod p$ predicts the 2-rank of $J(\mathbf F_p)$, bounding
$v_2(m)$ a priori and hence Cantor precision $p^{v_p(m)+2}$ in the
zero-point disk gate — a planning bound, not a proof ingredient.
Cheap to test against computed $J(\mathbf F_3)$ data for t7/t8/C13
when those instances are built. Low priority.

## 3. Lean formalisation cost if any moonshot survives testing

- Quadratic genus theorem ($\dim\mathrm{Cl}[2]=\#\{\text{ramified}\}-1$,
  spanned by ramified primes) via Elber's cohomology route:
  est. 800–1,500 LOC new (Div/PDiv cohomology for quadratic $L/K$;
  Mathlib has neither the sequence nor ambiguous classes).
  Alpöge's prime-discriminant fragment may shortcut the
  $\mathbf Q(\sqrt{8t-3})$ case when $8t-3$ is prime
  (t=7:53, t=10:77 no, t=13:101, t=16:125 no, t=19:149) — check
  licence/compatibility before importing anything; LTS single-file
  rules mean re-derivation in-file regardless.
- Rédei matrix rank certificate (M13.1/M13.3): pure
  $\mathbf F_2$ linear algebra + Legendre symbols — Mathlib has
  `jacobiSym` and matrix rank; est. 300–600 LOC, kernel-checkable
  by `decide` on packed matrices. This is the only genus piece
  that fits LTS CI comfortably.
- $S$–$T$ governing-field genus theory in general: CFT-level,
  same cost class as Poitou M1; do not start.

## 4. Recommended next tests (in order, all light)

1. Factor odd part of $\mathrm{disc}(K_t)$, t=10..19 (ECM);
   report $\omega(\mathrm{disc})$ per $t$. Gates M13.1 + M13.3.
2. Rédei/Legendre matrix over ramified primes $\cup S$ per $t$;
   genus rank vs computed $H_{\rm known}$ genus part; check
   double-count against BDDF $W_S$ accounting.
3. If genus rank $\ge2$ at t17/t18: price R6 with reduced $d$
   for Jason's decision brief (hypothesis strictly weaker).
4. Consistency audit M13.2 one script; then stop genus staffing
   unless 1–3 surprise.

## Friction footer

- Trouble: genus theory is a documented in-tree kill for
  $\delta_{\rm class}$ upper bounds; a naive "research genus
  theory" brief re-derives the trap. Two follow-up web searches
  also failed (local worker) and could not be retried.
- Rule: genus briefs must state the inversion (which quadratic /
  $S$–$T$ extension, which transfer map, which direction the
  bound runs) in the first paragraph; "genus part" claims carry
  the double-count check against $H_{\rm known}$/$W_S$ in the
  same sentence.
- Expected effect: genus work either compresses witnesses /
  weakens R6 measurably in one light slot, or is closed with
  $\omega(\mathrm{disc})$ numbers instead of recurring as a
  moonshot every swarm.

---

# Rank t22

# Moonshot 22 — Mordell–Weil sieve without generators: Selmer-coset sieve

Status: research note, untested. No Magma (no licence). delta_paid=0, closes=0.

## Idea in one line

Classical MW sieve needs explicit finite-index generators of J(Q) — which we
do not have and cannot get (that is the whole δ_class / saturation wall).
Moonshot: run the sieve not on J(Q)/N·J(Q) generated by known points, but on
the **finite set of Selmer cosets** we already compute: the image of C(Q) in
J(Q)/2J(Q) ⊆ Sel⁽²⁾(J) is constrained to ≤2^kerDim explicit cosets of the
known subgroup ⟨D0⟩ (plus D1 at t9), and each surviving coset is then sieved
modulo odd primes p via reduction J(F_p)/N·J(F_p) using only Mumford
arithmetic over F_p (Sage/PARI, no Magma) plus the branch congruence
(y≡0 mod 12 / y≡20 mod 36) restricting C(F_p) to a thin subset.

## Background (verified sources)

- MW sieve (Scharaschkin, Flynn, Bruin–Stoll): embed C↪J, pick smooth N and
  good primes S; C(Q) maps into J(Q)/NJ(Q), and its image must lie in the
  preimage of ∏_{p∈S} im(C(F_p)→J(F_p)/NJ(F_p)). Expected surviving cosets
  shrink multiplicatively in p; certify by exhibiting a point per survivor
  or emptiness. Bad-prime/component-group and higher-power variants exist;
  coset restriction (points in specified cosets of nJ(Q)) is a standard
  third application (Stoll, Oberwolfach 2007,
  http://www.mathe2.uni-bayreuth.de/stoll/papers/Oberwolfach2007.pdf).
- Modern genus-2 rank-1 implementation is Magma-only (≥2.29), assumes a
  finite-index generator is *given*; termination conditional on two
  conjectures (Stoll 2025/26, https://arxiv.org/html/2509.24604v1/).
  Magma `Chabauty` likewise requires the infinite-order point as input
  (https://docs.magma-maths.org/ArithmeticGeometry/HyperellipticCurves/chabauty-method.html).
- Quadratic-Chabauty + MW sieve literature is explicit: the sieve refinement
  needs explicit MW generators, feasible in practice only g≤3; finite
  unknown index is OK only if coprime to sieve moduli, checked a posteriori
  by saturation (https://arxiv.org/pdf/1504.07040). Our genera are 6–18.
- Lean side: no MW-sieve/Chabauty formalisation in Mathlib; recent AI-lab
  Lean work (AxiomMath Faltings/Mordell, Chabauty–Kim notes) formalises
  finiteness/deductions with arithmetic inputs as hypotheses, not explicit
  sieve certificates. So any certificate here must be finite-data + our own
  bridge, same pattern as cond2/GateCert.

## Why it might work here specifically

1. **Rank is tiny relative to genus.** kerDim ≤ t−3 with slack B≥2
   (t9 ker4, t12 ker7 vs g=11, C19 ker6 vs g=18). Known subgroup is
   rank 1 (D0; t9 rank 2 with D1). The unknown part of J(Q)/2J(Q) is
   bounded by the Selmer cosets we already enumerate — at most
   2^(kerDim−1) cosets of ⟨D0⟩ to kill (t9: 8, C19: 32, t18: 1024 worst).
2. **Branch congruence thins C(F_p).** Only y in one class mod 12/36 count,
   cutting im(C(F_p)) by ~12–36× before sieving; Jacobi/Φ conditions thin
   further (measured densities 0.6–2%). Classical sieve gets no such gift.
3. **Coset, not point, target.** We do not need C(Q) exactly; killing every
   non-known Selmer coset proves rank = known rank, i.e. δ paid in effect
   (Sha[2] contribution separated by existing cond1/σ machinery). Even
   killing cosets only for t17/t18/C19 — where BDDF is dead — would break
   the current wall without Poitou.
4. **Finite certificate shape.** Per prime p: list C(F_p) branch points,
   their Mumford images in J(F_p)/NJ(F_p), and the coset-compatibility
   matrix. All finite-field arithmetic, Lean-checkable by decide/kernel
   Nat packing, no p-adic analysis, no class group.

## Why it probably fails (honest obstructions)

- Repo dead-end already recorded: "Odd-p MW sieve as Selmer dodge for
  C13/C19 — still needs rank bound + MW generators" (dead_end.md,
  2026-12-18). The coset variant dodges generators only if Selmer cosets
  really bound J(Q)/2J(Q) — true — **and** reduction maps on unknown
  coset representatives can be computed. They cannot directly: a Selmer
  class is a K×/(K×)² element, not a divisor. Mapping Selmer coset →
  J(F_p)/NJ(F_p) requires either a rational point in the coset (unknown)
  or local solubility data at p composed with the descent map — the
  latter is exactly the local-image computation (Im δ_p) we do for
  Selmer rows, but now needed modulo N for odd N, where no δ_N machinery
  exists in-repo. This is the crux; everything else is bookkeeping.
- Density: each prime kills a coset with probability ≈ 1 − |C(F_p)|/|J(F_p)/NJ(F_p)|.
  |J(F_p)| ~ p^g huge, N must be ~p^{g/2} for the quotient to be
  sieve-sized; Mumford arithmetic at genus 18 over F_p with N ~ 10^9
  means discrete-log-type computations in J(F_p) — infeasible naively,
  feasible only via pairing/character quotients (e.g. sieve in a
  1-dim quotient of J(F_p)/NJ(F_p) via a character, losing kill rate).
- Unknown index: ⟨D0⟩ may have index divisible by sieve primes;
  saturation at odd primes is precisely what we cannot do.

## Testable version (cheap, decisive)

Toy instance t7 (C7, unconditional, kerDim=1, rank known =1): sieve must
kill zero cosets — calibration only. Real test t9 (kerDim=4, 8 cosets,
D1 known): implement character-quotient sieve in Sage: for primes
p≤200 good, compute branch-restricted C(F_p), map via Abel–Jacobi +
random character χ: J(F_p)→Z/N, check whether the 6 unknown cosets'
local images (via δ_p local solubility, odd-p analogue needed) are
excluded. If local-image map for odd N cannot even be defined from
Selmer data, moonshot dies at step 1 — that is the first test.

Kill criteria: (i) no definition of Selmer-coset → J(F_p)/NJ(F_p) image
without generators; (ii) kill rate per prime <2% at feasible p,N;
(iii) certificate size >10^6 entries/curve. Any one ⇒ archive as dead end
with measurement, per agents.md.

## Payoff if it works

Independent of Poitou/BDDF/GRH: pays effective rank for t17/t18/C19,
the three fields with no other unconditional route. Even partial
(cosets killed at t17 only) removes the R6 decision for that field.

## Friction footer

Search results confirm MW sieve implementations are Magma/genus≤3/
generator-input; no Lean or Sage turnkey route exists — briefs must not
assume one. Rule: moonshot notes state the generator-input assumption
up front, since that is exactly our wall.

---

# Rank t07

# Moonshot 7 — Cassels–Tate pairing

Date: 2026-12-21. Scope: this file only. No git, no Lean run, no heavy CAS.
Repo state used: `drafts/cassels_tate_target.md`,
`drafts/immunity_4c_cassels_tate.md`, landed Selmer numbers quoted in
`drafts/bddf_plateau_actual_t17_t19.py` header. External claims are leads,
audited below, not settled facts. `delta_paid=0`, closes nothing.

## 0. Verdict first

Cassels–Tate (CT) in its classical form **cannot close t17/t18/C19 and
cannot rescue BDDF**, for arithmetic reasons that are now quantifiable
(§2), on top of the two kills already in-tree (§1). The one live
moonshot is not classical CT at all: it is the Morgan–Smith
finite-Galois-module pairing with **modified local conditions**
(SMod category), i.e. mechanism 4a/4b in CT clothing, aimed directly at
the missing class-group directions `Q` rather than at Sha (§4). It has
a cheap falsifiable prototype at C13/t8 (§5). Classical CT computation
is worth at most one calibration slot (C7, then t8) as a rank-target
instrument for curves where a true Selmer basis already exists; it must
never be quoted as delta or sigma evidence.

## 1. What is already dead in-tree (do not re-staff)

From `cassels_tate_target.md` (2026-12-19) and
`immunity_4c_cassels_tate.md` (2026-12-20), both still standing:

1. **Naive matrix is identically zero.** For Selmer representatives
   `alpha, beta in K*/K*^2`, `prod_v <alpha,beta>_v = 1` by Hilbert
   reciprocity. CT is not pairwise Hilbert symbols of representatives;
   it needs local covering data: for each basis class `beta_j` and
   place `v in S`, a local divisor with `delta(D_{j,v}) = beta_j`,
   Mumford `u_{j,v}`, `w_{j,v} = u_{j,v}(z)/beta_j = theta_{j,v}^2` in
   `K_v`, and local term `prod_{P|v} (alpha, theta_{j,v})_P` with
   `theta notin K` in general. `nfhilbert` does not typecheck on
   `theta`. Combination vectors `e_{j,v}` are not in current exports.
2. **Rank formula direction.** With `s = dim Sel^(2)`, `r = rank J(Q)`,
   `rho = rank` of CT matrix (even): `r = s - rho - dim(Sha[2] cap
   Sha_div) <= s - rho`. CT measures Sha, not rank. Equality/parity
   needs bridge CT2 (`Sha[2] cap Sha_div = 0`, e.g. Sha finite).
3. **Immunity 4c killed logically.** CT lives on `Sha[2]/div`; sigma is
   localisation at 2; `Y` halving data appears in no CT formula.
   Countermodels with identical CT data realise `sigma(w)=0`,
   `sigma(w)=v`, or a fresh coset. CT on `Sel_true` needs the missing
   representatives (circular, = certify in disguise); CT on `Sel_c` at
   C13/t10 (`s=2`, `d0` radical, alternating) is forced `0`.
4. **Software frontier.** Magma/PARI CT is elliptic-curve only (and no
   Magma licence); published Jacobian CT is genus 2 (Fisher–Yan,
   arXiv:2306.06011, twisted Kummer surface rational point needed,
   used for all LMFDB genus-2 ranks — genus 16–18 with `J(Q)[2]=0` is
   outside every published implementation).

## 2. New quantification: CT rank cannot pay the BDDF deficit

Landed numbers (honest, `kerDimUpper`, never bare `kerDim` at iso>0):

| curve | kerDimUpper | thr = t-3 | B = thr-kerUpper | d = 2^(B+1) | BDDF incl-S margin @B0=1e6 |
|---|---|---|---|---|---|
| t17 | 7 (ker 5, iso 2) | 14 | 7 | 256 | -18.35 |
| t18 | 11 | 15 | 4 | 32 | -28.62 |
| C19 | 7 (ker 6, iso 1) | 16 | 9 | 1024 | -26.35 |

If a CT matrix of rank `rho` on the computed Selmer space were in hand,
the rank bound becomes `r <= kerUpper - rho + delta_class`, i.e. the
tolerable delta rises to `B' = B + rho`. Three facts kill this as a
BDDF rescue:

- **Ceiling barely moves, and the wrong way.** BDDF ceiling is
  `log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 4 int f / d`.
  Raising `B` only shrinks the pole term `4 int f / d`
  (`int f ~ 19` at plateau scale): t17 `~0.30`, C19 `~0.07` — already
  negligible; t18 `~2.4` at `d=32`, and `rho=4` would *lower* the
  ceiling by `~2.25`, making the margin worse. Prime weight `W_P`
  does not depend on `B` at all. A deficit of 18–29 in weight is
  untouched by any `rho`.
- **`rho` is capped small.** Alternating + `d0` in radical:
  `rho <= s-1` rounded even: t17 `rho <= 4` (s=5), t18 `rho <= 10`
  (s=11), C19 `rho <= 4` (s=6; kerUpper 7 is an upper bound, not a
  basis). Even maximal `rho` gives `B' <= 11/14/13` — and per above
  `B'` is not the binding quantity for BDDF.
- **Missing directions are invisible.** `delta_class` directions `Q`
  can be Sha (raising `rho_true`) or Mordell–Weil (raising `r`) with
  identical `Sel_c` CT data (§1.3 countermodels). So `r <= kerUpper -
  rho + delta` is the best CT statement, and `delta` is exactly the
  unknown. CT + BDDF is therefore not a compound route; it is BDDF
  with a relabelled `B`.

Conclusion: any proposal of the form "compute CT, raise B, BDDF closes
t17–19" is dead on arithmetic before feasibility. This also retro-kills
the external "Cassels–Tate/local-image raise B18 +2 to +4" lead at
full strength, not just as insufficient.

Where classical CT *does* still pay: rank-target setting on curves with
a true basis and small `s` (C13 `rho=2` would force `r=1`, D0 alone;
t8 `s=3`, `rho in {0,2}` decides `r=3` vs `r=1` modulo CT2). That is
generator-search economics, not delta payment.

## 3. External landscape audit (AI labs / GitHub / literature)

- **OpenAI Sha finiteness claim (2026-12-19, family 386).** Four
  manuscripts + Lean formalizations added to `openai/math` PR #10
  (merged 2026-12-20), including finiteness of Tate–Shafarevich groups
  of abelian varieties over number fields, with Comparator challenge
  statements and standard axioms only. Status per independent
  summaries: claimed, statement unaudited, no independent Lean rebuild
  on record, definitions are OpenAI's own. **If** it survives audit, it
  discharges bridge CT2 (`Sha_div = 0`) for every `J_t`, making
  `r = s_true - rho_true` and parity exact — valuable, but it supplies
  neither `s_true` (delta) nor `rho_true` (basis + covering data), so
  it does not by itself move t17–19. Do not import as a theorem; track
  as a labelled external claim with audit gate (statement match against
  Mathlib-adjacent definitions, Comparator rebuild) before any use.
  Sources: https://github.com/openai/math/pull/10 ,
  https://vibemathed.com/problem/finiteness-of-tate-shafarevich-groups-of-abelian-varieties-over-number-fields
- **Hexagon CT formalization (2026-12-20).** "Universal relations among
  Cassels–Tate pairings of simultaneous quadratic twists"
  (hexagonmath.org/2612.04853v1): Lean 4 + Mathlib + Tau Ceti
  formalizes the finite-module cochain definition of the pairing for
  elliptic-curve twists; identification with classical Sha pairing
  relies on Morgan–Smith §6.1; human contributor has not independently
  verified every line. Reusable part for us: the cochain-level pairing
  definition and its kernel characterization are exactly the SMod
  formalism of §4, already in Lean. Not reusable: elliptic/twist
  specifics, `Q(sqrt5)` 2-division field. Source:
  https://hexagonmath.org/2612.04853v1
- **Morgan–Smith finite Galois modules.** Category `SMod_F` (finite
  Galois modules with local conditions), Selmer functor, duality, and
  for every short exact sequence a pairing
  `CTP_E : Sel M_2 x Sel M_1^vee -> Q/Z` with kernels the images of
  `Sel M`, `Sel M^vee`; generalizes Sha CT and Poonen–Stoll
  antisymmetry. Field-change companion (2024, Res. Number Theory
  10:61) adds restriction of scalars and applies it to class groups /
  Cohen–Lenstra. This is the only CT framework in the literature whose
  domain can be *chosen* to see class-group directions. Sources:
  https://arxiv.org/abs/2103.08530 , https://eprints.gla.ac.uk/327643/
- **Fisher–Yan genus 2** (above): confirms CT = 4-descent information
  at 2-descent cost *when computable*; method needs twisted Kummer
  rational point and genus-2 covering models. No genus >= 3 analogue
  in print. Source: https://arxiv.org/abs/2306.06011
- **Creutz improved 2-descent / Pic^1 Selmer set:** emptiness of
  `Sel_2^{alg}(J_1)` forces `dim Sha[2] >= 2` via CT nondegeneracy on
  `Sha[2]/2Sha[4]`; implemented in Magma, gives parity-correct rank
  bounds. Our curves have rational point at infinity, so `Pic^1` is
  trivial as a torsor — the mechanism is vacuous here, but the
  *shape* (a computable Selmer set for a torsor detecting Sha) is the
  template for §4's modified-condition Selmer sets.
  Source: https://www.math.canterbury.ac.nz/~b.creutz/Papers/Improve2descent.pdf
- **No Mathlib CT/Selmer/Sha.** Mathlib 4.34 has no Selmer group,
  Tate–Shafarevich group, or CT pairing (search 2026-12-21; only
  external/unrefereed claims found, several clearly not credible and
  excluded). Any Lean consumption is a labelled bridge field
  (matrix + rank + CT1/CT2 flags), with only the alternating-matrix
  rank arithmetic finite-checkable in Lean — that part is easy and
  should be written once, generically, if §5 ever produces a matrix.

## 4. The moonshot: SMod pairing with modified local conditions

Idea: stop pairing `Sel_c` with itself (Sha, sigma-blind). Pair two
*different* Selmer groups whose local conditions differ exactly at the
places where our ignorance lives — `S` (class-group directions) and
`2` (sigma) — so that nondegeneracy constrains `Q = Sel_true/Sel_c`
directly. In Morgan–Smith language: choose finite module `M = J[2]`
(or, via Schaefer, the `mu_2`-module over `K_t` with restriction of
scalars) and two local-condition decorations `W`, `W'` with
`W_v = W'_v` for `v notin S cup {2}`, strict at `2` on one side
(`sigma = 0` condition) and relaxed at `S` on the other. The pairing
`Sel_W x Sel_{W'}^vee -> Q/Z` plus Greenberg–Wiles dimension formula
then relates `dim ker sigma_true`, `dim Q`, and computable dual
Selmer dimensions. This is precisely immunity mechanism 4a/4b
(Poitou–Tate with modified local condition at 2) — the boundary rule
from `immunity_4c_cassels_tate.md` §5 applies: it lives only if the
dual side is computable from landed exports, and it must be budgeted
under 4a/4b's C13 kill test, not as "CT".

Why it might work here when generic CT cannot:

- Our ignorance is unusually structured: unique dyadic place,
  `pi_2 = z^t/2`, `R_2` 2-maximal, unramified quadratic at `v_2` is
  `K_{v_2}(sqrt5)` (ring anatomy, verified in-tree). Local condition
  at 2 is explicit linear algebra over `F2` in the ambient coordinates
  already exported (Gram/coordGens/betaCoords in Selmer JSONs).
- `S`-relaxed dual side is `S`-unit / class-group data of `K_t`:
  the same ambient `K(S,2)` coordinates the exporter already computes.
  The pairing matrix entries are Hilbert-symbol-shaped and may be
  computable from exported Grams without local covering points
  `theta_{j,v}` — this is the key feasibility difference from
  classical CT, and the first thing to verify or kill.
- Field-change CT for class groups (Morgan–Smith 2024) suggests the
  `Cl_S(K)[2]` side has its own pairing (Rédei-type): a computed
  Rédei matrix on `S`-primes could bound the 4-rank part of `Q`,
  complementing BDDF's 2-rank bound. Even `dim Q <= B + 2` style
  slack would matter for t18 (`B=4`, tightest) if BDDF weight could
  be re-aimed — it cannot (§2), so this only pays combined with
  Coleman rank threshold `r <= t-3` directly, not via BDDF.

Honest ceiling: this is a research-level duality computation with no
published genus-16–18 instance, no software, and a real chance the
dual Selmer side is exactly as unknown as `Q` (circularity in SMod
clothing). The prototype in §5 is designed to detect that cheaply.

## 5. Falsifiable test plan (for parent to dispatch after theories-h2.md)

Ordered; any kill stops the track. No heavy CAS until T2 passes.

- **T0 (paper, 1 agent):** Write the exact SMod dimension formula for
  `M = J[2]`, `W/W'` differing at `S cup {2}`, in our coordinates:
  which dimensions are landed (kerDimUpper, sigma rank, ambient dim,
  `|S|`), which are unknown (`dim Q`, `dim ker sigma_true`), and
  whether the formula bounds `dim Q` or merely restates it.
  Kill: formula contains `dim Q` on both sides with equal coefficient
  (circular) or needs `Sel_true` basis.
- **T1 (paper + light linear algebra):** At C13 (`s=2`, classical CT
  forced 0): compute the modified-condition pairing matrix from
  exported Gram/coords only. Prediction if moonshot is alive: matrix
  is *not* forced zero and its rank gives a nontrivial constraint
  consistent with known `kerDim=2`, cond1=1. Kill: matrix forced zero
  by `d0`-radical/alternating for every decoration choice, or entries
  need `theta_{j,v}` local square roots (then it is classical CT
  feasibility, §1.4, parked).
- **T2 (calibration, classical CT, small):** C7 end-to-end matrix must
  be `[0]`; t8 (`s=3`, certified) matrix must have zero diagonal,
  `d0` row zero, even rank `rho in {0,2}`. This prices the
  covering-data pipeline (combination vectors `e_{j,v}`, `w_{j,v}`,
  local symbols at wild `v_2` degree `2t-1`) at the cheapest curves.
  Kill: any §3 test in `cassels_tate_target.md` fails, or per-`(j,v)`
  cost extrapolates beyond budget at degree 33–37.
- **T3 (only if T0+T1 pass):** t18 modified pairing (`s=11`, `B=4`,
  tightest slack): success = a proved bound `delta_class <= 4 + c`
  with `c` explicit and Coleman-consumable, or `dim ker sigma_true`
  pinned. Failure = bound weaker than BDDF-infeasible region or
  GRH-labelled inputs sneaking in (quote labels whole).
- **T4 (Lean, generic):** alternating `F2` matrix rank/parity checker
  + labelled bridge fields `ctMatrix/ctRank/CT1/CT2` per
  `cassels_tate_target.md` §4. No CT theory in Lean; matrix arithmetic
  only. Kill: none — cheap, but only staff if T2/T3 produce a matrix.

Expected outcome, stated in advance: T0/T1 most likely kill (dual side
= `Q` in disguise), classical CT remains a rank-target tool for
C13/t8-class curves, and t17–19 still need QR-sweep/spectral or R6.
The value of the slot is a cited kill or a genuinely new duality
input — both are deliverables; a nonzero classical `rho` at t17–19
alone is *not* progress toward delta and must not be reported as such.

## 6. Interaction with other tracks

- **BDDF/Poitou:** no interaction (§2). CT does not add prime weight.
- **Coleman/Stoll:** classical CT sets generator-search target
  (`s - rho` classes) where basis exists; SMod variant, if alive,
  feeds cond1 (`ker sigma_true`) directly.
- **R6 targeted GRH:** independent; CT under GRH is still Sha data.
- **OpenAI Sha finiteness:** if audited true, CT2 bridge discharged
  everywhere; revisit parity targets (`s-1` search) — still no delta.

## Friction footer

- Trouble: "Cassels–Tate" arrives as a moonshot name with three
  different objects conflated — classical Sha pairing (sigma-blind,
  BDDF-irrelevant by §2 arithmetic), 4-descent substitute (genus-2
  frontier, no software at genus 16–18), and SMod modified-condition
  duality (live but really mechanism 4a/4b). Prior in-tree kills
  (naive matrix zero, immunity countermodels) were at risk of being
  re-litigated under the moonshot label; §2's `B+rho` quantification
  is the new part and should be quoted whenever CT-for-t17–19 is
  proposed again.
- Rule: every CT claim states (i) which pairing (classical Sha /
  SMod modified, decorations named), (ii) domain basis status
  (`Sel_c` vs `Sel_true`, delta circularity check), (iii) what it
  bounds (`r`, `rho`, `dim Q`, `ker sigma`) with the formula, and
  (iv) calibration case with known answer (C7 `[0]`, C13 forced 0,
  t8 `rho in {0,2}`). A bare `rho` or "raise B" claim without the
  BDDF weight arithmetic is returned unstaffed.
- Guessed: SMod pairing entries computable from exported Grams without
  local covering data (§4) — flagged as T1's exact kill test, not
  assumed. OpenAI/Hexagon external claims reported with audit status,
  not relied on. Not guessed: §2 arithmetic, §1 kills, software scope.

---

# Rank t08

# Moonshot 8 — Chabauty–Kim (depth ≥2) for Goormaghtigh R1.H2

Status: research theory only. `closes=0 delta_paid=0`. No git/heavy run.
Date: 2026-12-21. Scope: can nonabelian / quadratic / affine Chabauty–Kim
bypass a current wall (δ_class t17–19, Coleman true-annihilator, cond2
t15–18, t9 cond1 defect), or is it strictly harder than depth-1?

## 0. Verdict up front

Depth-1 Chabauty–Coleman is already in the favourable regime here:
`C_t : X^2 = 4R_{2t}(y)-3`, genus `g=t-1`, known MW rank ~1 (D0; plus
t9 D1), Selmer rank bound `rSel ≤ g-2` *conditional on δ_class ≤ B_t*.
The walls are not "rank ≥ genus" (the problem Kim solves) but
(a) proving the rank bound without GRH (δ_class, BDDF/Poitou), and
(b) formalising Coleman + true-annihilator promotion in Lean.
Chabauty–Kim depth 2 does not remove (a) or (b): its global input is
*more* Galois cohomology (Bloch–Kato Selmer variety, p-adic heights,
Néron–Severi), and its local input is iterated Coleman integrals.
It is therefore a **moonshot of last resort for t17/t18/C19 only**,
where BDDF is dead and the alternative is R6 targeted GRH(ζ_L) or a
QR-sweep certificate. Even there it only helps if a *computable*
depth-2 equation exists whose global side can be bounded by data we
already have (2-descent Selmer + explicit divisors), without first
proving δ_class ≤ B. That is the one testable idea below (M8.1).
Everything else is either ineffective (dimension inequality at
"sufficiently large depth") or a larger formalisation than Coleman.

## 1. What the literature / AI-lab frontier actually gives (audited)

### 1.1 Classical depth-2 / quadratic Chabauty (refereed, computable)
- Balakrishnan–Dogra, *An effective Chabauty–Kim theorem*:
  depth-2 locus `X(Q_p)_2`, bound polynomial in genus, under technical
  conditions involving `ρ_f(J) = dim NS(J_Q) + dim NS(J_Qbar)^{c=-1}`.
  https://arxiv.org/pdf/1803.10102
- Balakrishnan–Dogra–Müller–Tuitman–Vonk, *Quadratic Chabauty and
  rational points I: p-adic heights*: first examples beyond
  Chabauty–Coleman, rank = genus; p-adic height pairing gives a
  quadratic equation on each residue disk.
  https://arxiv.org/html/1601.00388v2
- Rank criterion (depth 2): roughly `r < g + ρ - 1` where
  `ρ = rank NS(J/Q)`. Gain over depth-1 is at most `ρ-1` extra
  dimensions of rank headroom.
- Computations exist in Sage/Magma for small genus (g=2,3 mostly),
  punctured elliptic curves, thrice-punctured line; e.g. Lüdtke et al.
  mixed elliptic / polylog Chabauty–Kim, Sage code on GitHub:
  https://martinluedtke.github.io/publications/
  https://martinluedtke.github.io/files/corwin_luedtke_initial_report_2026.pdf
  No Magma licence here; Sage-only reproducibility must be checked
  per package before planning around it.

### 1.2 Dec 2026 AI-assisted dimension-inequality claims (unrefereed)
- Zehavi (2026), reported via MathWorld: Kim dimension inequality at
  all sufficiently large levels, genus ≥2, rational basepoint, odd p
  good reduction; credits GPT-6 Astra (Iwasawa kernel bound).
  **No effective level, no equality of locus with rational points.**
  https://mathworld.wolfram.com/Chabauty-KimMethod.html
- Goel, *Kim's (2005) Nonabelian Chabauty Method Proves Mordell's
  Conjecture Over Every Number Field*, Hexagon 2612.03058,
  2026-12-16, primarily AI-generated (Anthropic/Gemini per listing),
  Lean 4 formalisation of 30 statements: 12 unconditional
  counting/linear-algebra steps + 18 deductions **from explicit
  arithmetic/geometric hypotheses**, because Mathlib lacks étale
  fundamental groups of curves, Galois-cohomology duality over number
  fields, and p-adic Hodge theory.
  https://hexagonmath.org/2612.03058
  https://hexagonmath.org/pdf/2612.03058v1
  Audit rule: this is exactly our `PoitouBDDFHyp` pattern — a
  conditional Prop boundary, not a discharge. It cannot be cited as
  closing any curve, and LTS forbids importing the hypothesis as an
  axiom. Its only reusable content is the 12 unconditional
  counting lemmas, *if* they compile standalone under our pins
  (Lean 4.34.1, minimal imports, no `#`-commands/double quotes).
- Tau Ceti roadmap (Lean FRO / Mathlib Initiative, AIs-welcome):
  roadmaps for anabelian geometry + nonabelian Chabauty and Coleman
  integration exist as specifications, not finished libraries:
  https://github.com/TauCetiProject/TauCetiRoadmap
  https://raw.githubusercontent.com/TauCetiProject/TauCetiRoadmap/main/TauCetiRoadmap/AnabelianGeometryAndNonabelianChabauty/README.md
  Useful as an interface spec (nonabelian H^1, U⟨n⟩ quotients,
  Selmer variety S_n, period map to Q_n, `dim S_n < dim Q_n`
  criterion); not importable mathematics today.

### 1.3 Lean state
Mathlib has Q_p/Z_p + Hensel (Lewis 2019), no Jacobian, no Coleman
integration, no étale π1, no Bloch–Kato, no p-adic heights.
https://arxiv.org/pdf/1909.11342
Any CK formalisation is therefore: local analytic power series
(feasible, cf. `drafts/FormalGroupLog.lean`,
`drafts/ColemanTrueAnnihilator.lean` interfaces) + global hypotheses
as named Prop fields (not discharge). Same ceiling as Coleman,
strictly more fields.

## 2. Moonshot ideas, ranked by testability

### M8.1 (only real candidate) Quadratic Chabauty as δ_class bypass at t17/t18/C19
Idea: depth-1 needs `annDim ≥ 1`, i.e. rank bound `r ≤ g-1`, proved
via Selmer + δ_class ≤ B_t (B17=7, B18=4, B19=9; BDDF dead there).
Depth-2 needs only `r < g + ρ - 1`. If `ρ = rank NS(J_t/Q)` is
large, the rank bound we must prove weakens by `ρ-1`, i.e. δ_class
allowance grows: `B_t' = B_t + (ρ-1)`. That does **not** by itself
prove δ_class ≤ B_t' — we have no upper bound on δ_class at
t17–19 at all (that is the wall). So M8.1 helps only in the
following sharper form:

  Compute the p-adic height / iterated-integral function
  `F_2(P) = ∫∫ ω_i ω_j + (height correction)` on each residue disk
  at p=3 (t17, C19: 3∤t) / p=5 (t18 disks), and show its values on
  rational points lie in a *finite explicitly computed set* using
  only: known divisors D0 (and D1-type classes), 2-descent Selmer
  representatives already computed (kerDim t17=5/upper7, t18=11,
  C19=6/upper7), and local conditions at S. If the global height
  pairing matrix on the Selmer/known span has rank forcing F_2 to
  take finitely many values with Strassmann separation on every
  non-known disk, disks close without δ_class.

Kill criteria (cheap, do first):
1. Compute `ρ = rank NS(J_t/Q)` lower/upper bounds for t=17,18,19
   (endomorphism ring / Rosati; generic hyperelliptic Jacobian is
   simple with NS rank 1 ⇒ gain ρ-1 = 0 ⇒ M8.1 dead in rank form).
   Our curves have only the hyperelliptic involution visibly;
   expect ρ=1. **This is the expected outcome — price it first.**
2. Even if ρ>1: is there a Sage (no Magma) implementation of
   quadratic Chabauty for genus 16–18? Published computations are
   genus ≤3 / punctured elliptic. Height pairing on J of dimension
   16+ via Coleman–Gross / Nekovář is not a weekend port.
3. Global side still needs `H^1_f(G_Q, V)` dimension = rank +
   Sha[ℓ^∞] control — i.e. a δ-type unknown reappears at depth 2
   (Bloch–Kato Selmer vs MW). If the finite-value set needs
   Sha vanishing, M8.1 is circular.

Expected verdict: dead by (1). Test cost: one NS/endomorphism
computation per t (PARI/Sage, light). Do that before any theory.

### M8.2 Depth-2 iterated integrals for cond1/cond2-defect disks
Idea: t9 original cond1=0 (repaired by D1), cond2 open t15–18.
A double Coleman integral `∫_b^P ω_i ∫ ω_j` is a locally analytic
function vanishing (up to known constants) on rational points if
the corresponding unipotent Albanese class is global. On a disk
where every linear annihilator fails the α0-unit/Newton gate
(j0 trap, c_e tie at p=3), a quadratic function might separate.
Reality check: global vanishing needs the depth-2 Selmer condition,
strictly stronger input than cond1 (Γ saturation). Where cond2
fails for *precision* reasons (t15 EXIT:4, N ceiling 6200) depth-2
needs more precision, not less. Where it fails for *dimension*
reasons, depth-2 global input is exactly what's missing.
Test: on t8 (certify-backed, promotion slice) compute one iterated
integral in Sage and check Strassmann separation on the (1,±1)
zero-point disks vs linear gate. If no separation gain on the
calibration curve, kill M8.2 permanently. Cost: one Sage script,
no Lean. This is a calibration experiment, not a closure path.

### M8.3 Affine / integral Chabauty–Kim on the punctured curve
Idea: solutions are integral points; remove ∞ and/or Weierstrass
points, use affine CK (Leonhardt–Lüdtke, AffChab1/2 Sage code) /
S-unit / polylog quotient. The thrice-punctured line is the only
case with a proved dimension conjecture (Soulé vanishing
H^1(Q, Q_p(k))=0 even k≥2, dim 1 odd k≥3) — our curve is not
P^1 minus 3 points, and no map to it is known (quotient curves
already audited dead, gain 0). Kill unless a map C_t → P^1\{0,1,∞}
with controlled fibres appears; none is known. Recorded dead.

### M8.4 Chabauty–Kim over Q(ω), Q(√-3)
Idea: equation splits as `(x-ω)(x-ωbar)=R_{2t}(y)` in Z[ω];
base-change to K=Q(ω), use CK over a number field (Goel claim
above) / quadratic-field quadratic Chabauty (Balakrishnan et al.
have quadratic-field examples). Reality: rank over Q(ω) ≥ rank
over Q, genus unchanged, local places above p multiply; depth-1
margin shrinks. The Z[ω] splitting already gave its value
(Φ-exclusion, Jacobi sieve, densities 0.6–2% — thinning, not
closure; see theorem/curve-bypass audits). No new equation appears
at depth 2 over Q(ω) that is not already a Q-equation.
Kill criteria: exhibit one depth-2 function over Q(ω) whose
Galois conjugate is independent and whose global values are
controlled without δ. None known. Recorded dead pending that.

### M8.5 Import Zehavi/Goel dimension inequality as black box
Idea: cite "dim Sel_n < dim Q_n for n≫0" to get finiteness, then
effectivise. Reality: no effective n, no locus equality, Lean
version is conditional on hypotheses Mathlib cannot state, LTS
single-file/standard-axioms forbids the hypothesis-as-axiom move,
and finiteness is already known (Faltings / spectral tail t≤22).
Zero marginal value for H2. Recorded dead. Only salvage: audit
the 12 unconditional counting lemmas for reuse in Poitou M1
dimension counting (isotropy/rank-nullity shapes) — a code-reuse
check, not a theory.

### M8.6 Formal-group depth-2 in Lean (interface-only moonshot)
Idea: extend `FormalGroupLog.lean` with iterated-integral power
series: on a disk, `F_2(u) = Σ c_m u^m` with Bernoulli tail bounds
`v_p(c_m) ≥ (p-2)/(p-1)·(m-1) - O(log m)`, Newton-polygon gate
identical in shape to C2, global vanishing as named Prop fields.
This is formalisable (~400–700 LOC core Lean, same pattern as
C1/C2) and would make any future M8.1/M8.2 computation
Lean-consumable. But interface without instance closes nothing —
exactly the prep-sheet trap. **Do not build until M8.1 kill test 1
(ρ>1) or M8.2 calibration passes.** Recorded gated.

## 3. Exact next artefacts (in order, each with kill rule)

1. `drafts/ck_ns_rank_t17_19.py` — NS rank / endomorphism bound
   for J_17, J_18, J_19 (Sage/PARI, light, RESULT line with
   `rho_lb rho_ub gain=rho-1`). Kill M8.1 if gain=0 at all three.
2. If gain>0 anywhere: literature/code check for Sage quadratic
   Chabauty at genus ≥16 (no Magma); kill if Magma-only.
3. `drafts/ck_iterated_t8.py` — M8.2 calibration on t8 (1,±1)
   disks; kill M8.2 if no separation beyond linear gate.
4. Only if 1–3 survive: M8.6 Lean interface + disk computation
   design. Otherwise fold verdict into theories-h2.md as
   "CK depth≥2: dead/gated, depth-1 Coleman + Poitou/R6 remain".

## 4. Failure modes summary
- Rank-form gain needs ρ>1; generic Jacobian ⇒ ρ=1 ⇒ no gain.
- δ-type unknown reappears as Bloch–Kato Selmer / Sha at depth 2.
- No effective depth (Zehavi/Goel), conditional Lean only.
- Computations in literature are small genus; g=16–18 height
  pairings unimplemented in Sage, Magma unavailable.
- Formalisation strictly larger than Coleman true-annihilator
  (étale π1, p-adic Hodge, heights absent from Mathlib).

## 5. Sources
- https://arxiv.org/pdf/1803.10102 (Balakrishnan–Dogra effective CK)
- https://arxiv.org/html/1601.00388v2 (quadratic Chabauty I)
- https://martinluedtke.github.io/publications/ (CK computations, Sage)
- https://hexagonmath.org/2612.03058 (Goel, AI-assisted, conditional Lean)
- https://mathworld.wolfram.com/Chabauty-KimMethod.html (Zehavi report)
- https://github.com/TauCetiProject/TauCetiRoadmap (Lean roadmap spec)
- https://arxiv.org/pdf/1909.11342 (Mathlib p-adics/Hensel)

Friction footer: search results mix refereed CK computations with
Dec-2026 AI-assisted dimension-inequality claims whose Lean is
explicitly conditional on unstateable-in-Mathlib hypotheses —
rule: every CK claim quoted with (effective depth? locus equality?
global input needed? Sage-vs-Magma?) before pricing it as a route;
dimension inequality alone never counts as closure.

---

# Rank t15

# Moonshot 15 — Jacobian factor / split-Jacobian Chabauty

Status: research note, closes=0 delta_paid=0. Prior repo verdict: Jacobian
factorisation listed dead (`drafts/branchB_wall1.md:265`,
`drafts/wall1_ker_bound_routes.md:20`) — this note reopens only with a
cheap falsification test, not as a plan.

## Idea
If `J_t = Jac(C_t)`, `C_t: X^2=4R_{2t}(y)-3`, genus `g=t-1`, is isogenous
over Q (or a small extension) to a product `A x B` with `dim A` small,
then: (i) rank bound needed only on the factor hit by Abel–Jacobi,
(ii) Coleman annihilator can be pulled from the small factor,
(iii) 2-Selmer / delta_class problem splits into smaller fields,
possibly bypassing BDDF wall at t17/t18/C19. Composite t also gives
quotient curves via `y -> y^d` type maps when `d | 2t` (repo:
quotient/automorphism unexplored, `drafts/branchA_landscape.md`),
whose Jacobians are factors (Prym complements).

## Why probably dead
`f_t` Galois group expected S_{2t-1}, endomorphism ring expected Z,
no nontrivial automorphisms beyond hyperelliptic involution for
prime-ish t (17,19). Split Jacobian would force Frobenius charpoly
`L_p(T)` reducible at every good p. One irreducible `L_p` kills it.

## Cheap test (parent to run, not run here)
For t in {17,18,19}, good p in {3,5,7,11} (p not dividing disc,
3∤t for p=3): compute `#C(F_{p^k})`, k=1..g, via Sage/PARI
hyperelliptic zeta (`hyperellipticzeta` / `ellzeta` analogue) or
direct counts at small p; recover `L_p(T)` by Newton identities;
factor over Z. Reducible at all tested p + consistent factor degrees
=> escalate (endomorphism lattice / quotient curve search).
Irreducible at any p => moonshot dead permanently, record RESULT.
Composite t=18 separately: enumerate quotient curves for d|36,
genera, ranks via existing Selmer data.

## Recent Lean / AI-lab landscape (web, 2026-12-21)
- Buzzard Jacobian Challenge: Jacobian/Albanese universal property
  formalised as Prop structure, concrete construction open;
  github.com/mrdouglasny/jacobian-challenge — interface only,
  no arithmetic (rank/Selmer) content usable here.
- TauCeti/Centauri roadmap + FrenzyMath Archon Horizon Algebraic
  Jacobian Challenge: building Pic^0 tower from scratch, Mathlib
  lacks relative Picard/abelian varieties — confirms no library
  Jacobian to import; any factor argument must be elementary
  (differentials + Mumford coordinates, as in FormalGroupLog).
- Chabauty–Kim over number fields (Hexagon 2612.03058, unrefereed):
  Lean only modulo explicit hypotheses (etale pi1, duality absent).
- Stoll 2026 split-Jacobian MW-sieve talk: certification pattern =
  exhibit elliptic curve inside J explicitly; detection via period
  lattice End(J) guess, then verify. Adapt: guess factor from
  L_p factorisation, verify by explicit correspondence/differential
  subspace stable under Frobenius at several p.

## Lean consumption if test passes
Stable differential subspace `V subset H^0(Omega^1)` (Frobenius-stable
mod p, rational basis) gives annihilator rows without full J:
formal-log interface already in `drafts/FormalGroupLog.lean`.
No Jacobian variety object needed — certificate = basis matrix +
stability checks + rank bound on factor.

## Verdict
Prior: low (<5%). Value: one-afternoon falsification; if irreducible
L_p found, permanently prune. Do not staff beyond test.

---

# Rank t09

# t09 — Modular methods (Frey / Darmon / level lowering) for R1.H2

Date: 2026-12-21. Scope: moonshot research only. No git, no Lean check,
no heavy CAS run in this note. Every external claim below is a lead to
verify against primary sources before use; nothing here pays delta,
closes a curve, or changes a GRH label.

## 0. Verdict up front

Modular methods are **not** a drop-in replacement for the current
Stoll sigma + Coleman + BDDF/Poitou route, for one structural reason
(§2): every natural Frey curve attached to an H2 solution has
discriminant a *square* (up to small factors), not an ell-th power, so
Ribet level lowering does not strip the bad primes dividing the
solution. That is the exact opposite of Fermat, where
Delta = 16(abc)^{2p} and mod-p lowering removes every odd bad prime.

There are nevertheless three moonshots worth one cheap test each,
ranked in §5:

1. **Jacobian factor / elliptic quotient of C_t for t = 17, 18, 19**
   via Frobenius characteristic polynomials. If J_t has a rational
   elliptic factor, a quotient map C_t -> E plus rank-0 / Mordell-Weil
   sieve could bypass delta_class for that t entirely. Cheap, decisive,
   no new theory. Prior probability low, payoff total for that t.
2. **Norm-factor signature transform**: A = R_t(y), B = y^t + 1 are
   coprime (up to 2) and AB = x^2+x+1 is an Eisenstein norm, so A and
   B are separately Eisenstein norms. For t = 17, 19 prime this gives
   Norm(beta) = y^t + 1, a signature-(t,2,2)-flavoured equation.
   Test whether any Bennett-Skinner / Darmon-Merel recipe actually
   applies; expected answer no (§3), but the test is a literature
   table lookup plus identity search, not a research project.
3. **FLT-in-Lean library as oracle**: 2026 AI-lab formalisations
   reportedly contain modularity of semistable elliptic curves and
   Ribet level lowering in Lean (§4). Even if unusable for LTS
   single-file submission, an importable `modularity_of_semistableModel`
   would turn any future Frey construction into a checked conditional
   theorem in days instead of years. Audit size/version/interface
   before believing any of it.

Everything else (Darmon Frey representations of signature (2,3,t),
Hilbert modular forms over the descent field K_t, multi-Frey
intersection) is real mathematics but priced in §5 as
multi-month-to-multi-year formalisation with no finite level in sight.
Do not staff it ahead of Poitou/Coleman.

## 1. The equation, in the forms modular methods would need

H2 desk: x^2 + x + 1 = R_{2t}(y) = (y^{2t}-1)/(y-1), t <= 22 by the
spectral tail, hard residue t = 17, 18, 19 (C19 Branch B), branches
y = 0 mod 12 (A) / y = 20 mod 36 (B). Equivalent forms:

- (2x+1)^2 + 3 = 4 R_{2t}(y). Lebesgue-Nagell shape X^2 + D = RHS,
  except RHS is a repunit, not a perfect power. Bennett-Siksek's
  Lebesgue-Nagell machinery (Frey-Hellegouarch + level lowering +
  Baker) needs X^2 + D = Y^n with n >= 3 varying; here the exponent
  2t is *bounded* and the base y varies. The modular method's power
  comes from a large prime exponent; H2 has the dual shape.
- Factorisation: R_{2t}(y) = A * B with A = R_t(y), B = y^t + 1.
  gcd(A,B) | 2: if d | A and d | B then y^t = 1 mod d (from
  y^t - 1 = (y-1)A) and y^t = -1 mod d, so d | 2. Also
  B - (y-1)A = 2 exactly. And AB = Norm_{Q(omega)}(x - omega),
  omega = e^{2pi i/3}. Since A, B are coprime up to 2, every prime
  p = 2 mod 3 occurs with even exponent in each of A, B separately
  (odd p), i.e. A and B are each norms from Z[omega] up to the
  2-part, which branch congruences control. So there exist
  alpha, beta in Z[omega] with Norm(alpha) = A', Norm(beta) = B'
  (A', B' = A, B with 2-parts removed), and x - omega = unit *
  alpha * beta up to the same small factors. This is the only
  genuinely new algebraic input modular methods could exploit, and
  it is elementary; verify the 2-part and the prime 3 separately
  per branch before quoting it.
- For t prime (17, 19): Norm(beta) = y^t + 1, i.e.
  X1^2 + 3 Y1^2 = 4(y^t + 1) for integers X1, Y1. One t-th power,
  one constant, a binary quadratic form. Bennett-Skinner signature
  (p,p,2) needs *two* p-th powers: A a^p + B b^p = C c^2.
  Darmon-Merel (p,p,2) and (p,p,3) likewise. We have signature
  (t,2,2) with coefficients, which is a genus-(t-1)/2-ish
  hyperelliptic problem again, not a Frey-curve problem. This is
  the core mismatch.
- For t = 18: B = y^18 + 1 = (y^6)^3 + 1 = (y^2)^9 + 1,
  R_36(y) = prod_{d|36, d>1} Phi_d(y), each Phi_d(y) an Eisenstein
  norm up to small factors (e.g. Phi_36(y) = y^12 - y^6 + 1 =
  Norm(y^6 + omega^2)-shaped). More factorisation, same signature
  problem: exponents 3 and 9 are small and fixed, so level lowering
  at ell = 3 or 9 runs into Mazur-type irreducibility failure and
  wild ramification, exactly where the classical recipes exclude
  small exponents (p >= 5, usually p >= 7 or 11 in the recipes).

## 2. The discriminant obstruction (why naive Frey fails)

Three natural Frey candidates from a putative solution, with
A, B as above:

- E1 (Legendre): lambda = 1 - 2/B = (y^t-1)/(y^t+1),
  E1: Y^2 = X(X-1)(X-lambda). Delta proportional to
  lambda^2 (1-lambda)^2 = 4(y^t-1)^2 / B^4. At an odd prime
  q | A (so q | y^t-1, q not | B, q not | y-1 generically):
  v_q(lambda) = v_q(A) > 0, c4 = 16(lambda^2-lambda+1) is a
  q-unit, so E1 is multiplicative at q with
  v_q(Delta_min) = 2 v_q(A).
- E2 (roots 0, (y-1)A, -2; note (y-1)A + 2 = B):
  Delta = 16 ((y-1)A)^2 * 2^2 * B^2 = 64 (y^{2t}-1)^2.
- E3 (roots 0, A, -B): Delta proportional to (AB(A+B))^2
  = (N (A+B))^2, N = x^2+x+1.

In every case v_q(Delta) is *even* at every bad prime q, with no
reason to be divisible by any chosen prime ell >= 3. Ribet lowering
removes q from the Serre level of rho_{E,ell} only when
ell | v_q(Delta) (and q != ell, multiplicative reduction). Here
that divisibility is exactly what we do not have: v_q(A) is
typically 1 (primitive prime divisors of Lucas-type sequences
usually occur to the first power). Hence the Serre level retains
rad(A) or rad(B) or rad(y^{2t}-1), all of which grow with the
solution. There is no finite list of newforms to eliminate. This
kills the naive modular method for H2, and any proposed Frey curve
must be required to exhibit, symbolically, a prime ell >= 5 and a
proof that ell | v_q(Delta) at every bad q outside a fixed finite
set. That is the acceptance test; no candidate in the literature
surveyed passes it for repunit equations, which is presumably why
Goormaghtigh is attacked by Bilu-Hanrot-Voutier primitive divisors,
Baker bounds, and (in this repo) spectral + Chabauty methods rather
than modularity.

Two apparent loopholes, both closed on inspection:

- **Choose ell dividing t.** t = 17 or 19 gives ell = t, but
  v_q(Delta) = 2 v_q(A) is not divisible by t. The congruence
  A = R_t(y) = (y-1)^{t-1} in F_t[y] (since y^t-1 = (y-1)^t in
  characteristic t) is a statement mod t, not a valuation
  divisibility at q | A. No lowering.
- **Choose ell dividing A or B.** Then ell is not fixed, Mazur
  irreducibility and the newform space both move with the solution,
  and ell | Delta with ell = representation prime is the
  finite-flat / Serre weight case, not level lowering. No finite
  elimination.

## 3. What the literature actually offers

- **Generalised Fermat / Darmon program.** Darmon's program handles
  Ax^p + By^q = Cz^r with *one varying prime exponent* p, via Frey
  representations: 2-dimensional Galois representations over
  Q(zeta_r) or similar, unramified outside {0,1,infty} geometrically,
  inertia orders (r,q,p), realised in Jacobians of Frey hyperelliptic
  curves of GL2-type, modularity via Hilbert modular forms, then
  level lowering over the cyclotomic field and newform elimination.
  Chen-Koutsianas' survey and Billerey-Chen-Dieulefait-Freitas-Najman
  (signature (r,r,p)) are the current state. H2 would need signature
  (2,3,t) — order 2 from the quadratic x-side, order 3 from the
  Eisenstein norm, order t from the repunit exponent — with t
  *fixed* at 17/18/19, not varying. Fixed signature means the
  triangle group (2,3,t) and its Shimura/modular curve are fixed
  objects; rational points on that curve are a Chabauty problem of
  the same difficulty as C_t itself, not a level-lowering
  contradiction. Worth one look at the genus of the relevant
  Shimura curve for (2,3,17) and (2,3,19) (test T4 below); if genus
  is large, stop.
- **Bennett-Skinner / Bennett-Vatsal-Yazdani recipes** for signatures
  (p,p,2) and (p,p,3) with arbitrary coefficients: explicit Frey
  curves, conductor and Serre level tables, irreducibility via
  Mazur, then newform elimination, often with multi-Frey
  intersection (several Frey curves from one solution, intersect
  Hecke eigenvalue constraints; Bennett-Patel-Siksek) and the
  symplectic argument. Applicable only if an identity search finds
  a^p + b^p = c^2 or c^3 with a, b, c rational functions of x, y
  and p >= 5. From §1, the available p-th powers are y^t (t prime)
  and constants; the other side is a norm / quadratic form. An
  identity search is cheap and should be run once to close the
  question (test T3), with the expected negative result recorded.
- **Lebesgue-Nagell X^2 + D = Y^n** (Bugeaud-Mignotte-Siksek;
  Bennett-Siksek): Frey curve from Y^n - D = X^2 as signature
  (n,n,2). Our X^2 + 3 = 4R_{2t}(y) matches only if R_{2t}(y) is
  itself near a perfect power. It is a product of two coprime
  norms A, B; neither is a power. No.
- **Modularity of J_t itself.** C_t: X^2 = 4R_{2t}(y) - 3, genus
  t-1 = 16, 17, 18 for the hard cases. J_t is a priori a generic
  hyperelliptic Jacobian: no automorphisms beyond hyperelliptic
  involution expected (f_t coefficients 1,4,4,...,4 are not
  palindromic, so no reciprocal involution y -> 1/y), no GL2-type
  structure expected, endomorphism ring Z expected. But "expected"
  is not "checked": Frobenius polynomials at a few good primes
  decide whether there is an elliptic factor or repeated factor
  (test T1). This is the same spirit as the repo's existing
  Jacobian-factorisation dead end for the descent, but aimed at
  C_t directly and at the three hard t only; if it was already
  checked for C_17/C_18/C_19, cite that artefact and close T1.
- **Hilbert modular forms over K_t.** The descent field K_t has
  signature (1, t-1), not totally real, so Hilbert modularity does
  not apply; automorphic forms on GL2 over K_t are Bianchi-type
  (mixed signature), where level lowering and newform computation
  are far less developed and not in any Lean library. Dead end for
  formalisation purposes.
- **Theta series / Eisenstein norm forms.** A and B represented by
  x^2 - xy + y^2 is a weight-1 theta series statement; counting
  representations gives nothing about y^t + 1 being a norm beyond
  the prime-exponent parity already used. No.

## 4. Lean landscape: AI labs and GitHub (leads, unverified)

Search results at 2026-12-21 report, and the parent must verify from
primary repositories before any reliance:

- **Anthropic FLT formalisation (reported Sep 2026):** a complete
  Lean proof of Fermat's Last Theorem following
  Darmon-Diamond-Taylor (Wiles + Taylor-Wiles), built on Mathlib,
  Buzzard's Imperial FLT project, and flt-regular; reportedly
  ~13M lines, standard axioms only, second-kernel checked, repo
  labelled unmaintained research artefact. Interfaces reportedly
  include `WeierstrassCurve.modularity_of_semistableModel`
  (semistable integral model => a_ell matches a normalised weight-2
  eigenform on some Gamma0(N)), residual modularity, Hecke-Galois
  data, and level lowering to S2(Gamma0(2)) = 0 for the Frey
  package. Lean/Mathlib pin reported as v4.33.1 in theorem pages,
  versus this repo's v4.34.1 — version skew alone may block import.
- **Buzzard Imperial FLT project:** human-led, blueprint-driven,
  modern route via hardly-ramified representations
  (unramified outside 2ell, flat at ell, upper-triangular at 2),
  potential modularity + modularity lifting over totally real fields
  of even degree. The hardly-ramified interface is exactly the
  shape a hypothetical H2 Frey representation would need to match,
  and exactly what §2 says our candidates do not satisfy
  (ramified at every q | A).
- **DeepMind Formal Papers / PaperLib (reported Dec 2026):**
  tens of thousands of autoformalised papers, with the lab's own
  warning that statements can diverge from intended mathematics
  despite kernel checking. Relevant only as a possible source of
  modular-forms definitions; statement-fidelity audit mandatory.
- **Mathlib itself:** modular forms, cusp forms, Gamma0(N),
  q-expansions, Hecke operators, elliptic curves / Weierstrass
  curves exist; modularity theorem, Ribet lowering, Mazur
  irreducibility do not (they live, if anywhere, in the FLT
  projects above). No Hilbert/Bianchi modular forms, no Darmon
  Frey representations, no Shimura curves.

LTS consequence: single-file, no external imports, standard axioms,
30 min / 7 GB. Even a perfect FLT library cannot be imported into an
LTS submission; it could only (a) prove a conditional in-repo
theorem, (b) serve as a statement oracle for what to formalise, or
(c) be mined for a small self-contained lemma. Price any use
accordingly; do not let "modularity is in Lean now" inflate the
LTS percentage.

## 5. Moonshots, ranked, with exact tests and kill criteria

### M1. Elliptic quotient of C_17 / C_18 / C_19 (test first)

Claim to test: J_t has a rational elliptic factor, or C_t has a
non-hyperelliptic automorphism / low-genus quotient, for some hard t.
Test T1 (Sage, no Magma): for t in {17,18,19}, good primes
p in {5,7,11,13} (check p not | disc(f_t) first), compute
`HyperellipticCurve(f_t).frobenius_polynomial(p)` or equivalent
Kedlaya/Harvey implementation; factor the degree-2g characteristic
polynomial over Z; look for a degree-2 factor (elliptic factor),
repeated factor (extra endomorphisms / GL2-type), or factorisation
pattern stable across p. Also compute automorphism group if Sage
supports it for genus >= 16 hyperelliptic curves; if not, test
Möbius symmetries of the root set of f_t numerically/symbolically.
Kill criterion: char polys irreducible-ish with distinct roots and
no degree-2 factor at two good primes => J_t simple, no quotient,
close M1 permanently and record in dead_end.md. Success criterion:
stable degree-2 factor => compute quotient map, rank of E(Q),
integral points / Mordell-Weil sieve on C_t -> E; that bypasses
delta_class for that t and jumps the queue ahead of Poitou for
that curve only.

### M2. Norm-factor Frey identity search (close the signature question)

Test T3 (symbolic, minutes): search for identities
a^p + b^p = c^2 or c^3, p in {17,19} (and p=3,9 for t=18, flagged
small-exponent), with a, b, c built from {1, y, A, B, N, x, 2x+1,
y-1, y+1} and rational coefficients, using the relations
AB = N, B - (y-1)A = 2, (2x+1)^2 + 3 = 4AB, Norm(beta) = B.
Equivalently: verify the §1 signature accounting in a script with
the A/B norm-factorisation parity check (prime p = 2 mod 3 exponent
even in A and B separately, 2-part and 3-part per branch) so the
norm statement itself is banked as a lemma for other lanes
(Eisenstein descent may want it independently of modular methods).
Kill criterion: no identity found in the searched family =>
Bennett-Skinner/Darmon-Merel recipes inapplicable, record and stop.
Do not expand the search family without a new algebraic idea.

### M3. FLT-Lean library audit (oracle value only)

Test T5 (repo audit, no heavy build): locate the Anthropic FLT repo
and Buzzard FLT repo from primary sources; record Lean/Mathlib pin,
licence, size, exact statement of modularity and level-lowering
theorems, whether they are stated for general semistable curves or
only for the Frey package, and whether a single theorem can be
imported without building millions of lines. Kill criterion:
pin mismatch with v4.34.1 plus monolithic build => oracle only,
cite statements, do not attempt import. Success criterion:
importable modularity interface => any future Frey candidate
passing the §2 acceptance test becomes a checked conditional
theorem; still not LTS-submittable.

### M4. Multi-Frey / Serre-level computation (only if M2 surprises)

If, contrary to expectation, a Frey candidate with ell | v_q(Delta)
outside a fixed set appears, then: compute conductor, Serre level,
weight, character symbolically per branch; compute dim S2(Gamma0(N))
and newform Hecke eigenvalues a_3, a_5 via PARI `mfinit`/`mfeigenbasis`
or Sage modular symbols; compare with a_3(E), a_5(E) forced by
y mod 15 branch classes; symplectic argument if mod-ell image is
in normaliser of split Cartan. This is the standard elimination
pipeline and is *not* to be built before the §2 test passes.

### M5. Darmon signature (2,3,t) Shimura curve (research, not engineering)

Test T4 (literature/table): genus and rational-point status of the
triangle/Shimura curve for signature (2,3,17) and (2,3,19), and
whether a Frey representation of that signature is realised by
J_t or a quotient. Kill criterion: genus >= 2 with no Chabauty
advantage over C_t itself => stop; this becomes a paper, not a
repo task. Expected outcome: kill.

### Explicitly not moonshots

- Hilbert/Bianchi modular forms over K_t: wrong signature, no Lean.
- Modularity of J_t as a whole: no GL2-type structure expected,
  no computational handle at genus 16-18, no Lean interface.
- Level lowering at ell | t or ell | AB: §2 loopholes, closed.
- Importing FLT-Lean into LTS: forbidden by single-file rule.

## 6. Interaction with current lanes

- delta_class / BDDF / Poitou: modular methods offer no substitute
  for t = 17, 18, 19 unless M1 hits. The R6 targeted-GRH decision
  is unchanged by anything here.
- Coleman / cond2: an elliptic quotient (M1 success) would replace
  Coleman for that t; otherwise no interaction.
- Eisenstein norm factorisation A, B separately norms (M2 byproduct)
  is potentially useful to descent/Selmer lanes independently:
  it splits the condition Norm(alpha) = AB into two smaller norm
  equations with coprime values. Flag to parent for cross-lane use;
  do not assume it is already in the repo (grep found no
  Frey/Darmon/modular-method material in repo .md files at writing).
- Estimates: no change to ~83% unconditional / ~57% LTS judgement.
  M1 is a lottery ticket with a cheap draw; price it as such.

## 7. Sources (search-result leads; verify before quoting)

- Darmon program survey, Chen-Koutsianas:
  https://ar5iv.labs.arxiv.org/html/2507.15149
- Darmon, equations x^n + y^n = z^2, z^3:
  https://www.math.mcgill.ca/darmon/pub/Articles/Research/08.Fermat-nn23/paper.pdf
- Bennett-Siksek, Lebesgue-Nagell:
  https://arxiv.org/pdf/2109.09128
- Ternary equations signature (p,p,k) survey:
  https://arxiv.org/pdf/2504.14518
- Power values of power sums survey (modular method overview):
  https://arxiv.org/pdf/2306.05168
- Buzzard FLT blueprint overview:
  https://ImperialCollegeLondon.github.io/FLT/blueprint/ch_overview.html
- Hardly-ramified definitions, Imperial FLT:
  https://imperialcollegelondon.github.io/FLT/docs/FLT/GaloisRepresentation/HardlyRamified/Defs.html
- Reported Anthropic FLT Lean route summary:
  https://tianyipeng.github.io/fermats-last-theorem/route/index.html
- Reported FLT-in-Lean status page:
  https://fermatslasttheorem.com/guides/formalizing-fermats-last-theorem-in-lean/
- Goormaghtigh / Grantham search bound:
  https://arxiv.org/html/2410.03677v3

Note: the last-but-two URLs are secondary summaries of reported
2026 AI-lab work, not primary repositories. T5 exists precisely to
replace them with primary sources or discard them.

Friction footer: brief was one line ("modular methods") with no
scope; scope reconstructed as Frey/Darmon/level-lowering versus
H2's bounded-exponent shape, with the discriminant-square
obstruction derived symbolically in §2 rather than assumed.
Rule: every future modular-method proposal for H2 must first pass
the §2 acceptance test (exhibit ell >= 5 with ell | v_q(Delta) at
every bad q outside a fixed finite set) before any newform,
modularity, or Lean-import work is staffed.

---
