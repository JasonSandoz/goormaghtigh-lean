# H2 estimate re-judge 25 — 2026-12-20 (swarm55 9/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge24_20261220.md` at **~85%
unconditional (79–88%) / ~57% LTS-submittable (52–61%)**,
scored ~84.75/~57.0. New since rejudge24, priced below:
(1) **C13 Slot V PASS** exactly as expected; (2) **bridge
gate 1 C7 half discharged** (verifier + mutations + header
fold); (3) **two literature kills** — finiteness-threshold
and Route B. δ_class is still unbounded at all eleven
GRH-conditional curves; no GRH label moves on any of these.

## Headline (judgement)

- **~85% unconditional** (range 79–88%), scored ~84.5 —
  **−0.25** on rejudge24.
- **~57% LTS-submittable** (range 52–61%), scored ~57.0 —
  **unchanged**.

Breakdown: Slot V **+0.25/0**; C7 gate **0/0** (recording
debt retired, no mathematics, no packaging volume);
literature kills **−0.5/0**. Ranges unchanged: the kills
remove hoped-for routes inside the existing δ_class cap
rather than opening a new tail below the floor, and
nothing here touches the LTS binding caps. Scored ledger
vs the rejudge12 baseline (82.5/55.0) now +2.0/+2.0.

## 1. C13 Slot V PASS: +0.25/0

What landed, exactly: `RESULT c13_valuations rankV=32
kerVdim=13 permBlock=1 unitValsZero=1 decPinned=1`,
`EXIT:0` (`drafts/pari_20261220_c13_sgen_valuations_retry4.log`;
attempts 1–3 died on script string-function bugs and a
bare-`gp` PATH failure, logs preserved — plumbing, not
mathematics, and not priced either way). This is the
pre-registered expected shape verbatim: valuation-parity
matrix full rank, kernel exactly the 13 unit columns,
dec order pinned. Consequences that are real: C13
S-unit identification is discharged, and the gated
Slot GS (shave 1, δ_class ≤ 8 conditional on unproved
2-tower finiteness) is now staffable with its inputs
pinned rather than assumed.

Why only +0.25 and no LTS credit: expected-shape
confirmation at one curve retires a shape-defect tail
(ker V ⊋ units would have forced accounting re-derivation
before any GS quote), but it lands **no δ_class bound** —
rejudge24's pre-registered +~0.5 for the first
δ_class^hi ≤ B RESULT is untouched and still armed for
Slot GS itself. The dyadic-cap logic also cuts the other
way for other fields: clean Slot V at t10/t15 (designs on
record) is pre-registered as a GS *kill* there, so Slot V
success is not a transferable template win. LTS: log-resident
evidence, transcription still owed, +0.

## 2. C7 gate discharged: 0/0

What landed: `RESULT stoll_q_verifier t=7 s=1 rankSigma=1
cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
`VERIFY_EXIT:0`, self-test PASS, mutations M1–M4 each
`EXIT:1` with binding labels
sigmaMatrix/sigmaD0/testLabels/selmerSha256 (Y-flip
explicitly non-binding at s=1, not counted), then the
generator-only header fold: bridge sha
`f9bfe6b5…0d38`, 68 theorems, header-only diff, Lean
`EXIT:0`, axioms total=68 none=50 propext=18 other=0.
Bridge gate 1 is now discharged on both halves; gate 2
(C13 adjudication, [269] debt) unchanged.

Why 0/0: this was recording debt, priced as such in
every prior sheet — the C7 proof route remains the
vacuity argument, the verifier PASS is validation-only
corroboration, and rejudge24's "next bridge extension
standalone +0/+0 unless last-curve" clause covers a
header-only fold exactly. Crediting it would pay for
bookkeeping; the value is that a stale "C7 half OPEN"
can no longer be quoted against the file, which is
hygiene inside the existing number, not above it.

## 3. Literature kills: −0.5/0

Two staffed hopes died in writing:

- **Finiteness threshold KILL everywhere**
  (`drafts/finiteness_threshold_lit.md`): best
  unconditional root-discriminant threshold ≈23–24 vs
  root discs 63.48 (t9), 67.36 (C13), 73.72 (t10),
  171.25 (C19); the GRH-conditional threshold ≈47–49 is
  also below every one, so GRH-Odlyzko is numerically
  insufficient, not merely circular. No literature
  argument proves or nearly proves finiteness of any of
  our 2-towers; "within plausible range" folklore for
  t9/C13/t10 is superseded. Every GS δ_class number
  therefore permanently carries "conditional on unproved
  2-tower finiteness" unless a structure-using proof
  appears — the hypothesis is not a placeholder awaiting
  a citation.
- **Route B c ≥ 2 dead as a literature item**
  (`drafts/route_b_literature.md`): exact Shafarevich
  gives r − d ≤ 13 at C13 with no signature/root-of-unity/
  dyadic correction to harvest; c ≥ 2 is equivalent to
  λ ≥ 2 Minkowski units / a ≥2-dimensional universal-norm
  subspace, a field-specific tower property heuristics
  say is usually absent. Finite-layer computations can
  kill Route B further but can never pay it (wrong
  direction). Same translation at t16 (c=1), t10/t17
  (c=2), t11/t14 (c=3), C19 (c≥4).

Why −0.5 and not rejudge24's −~1 "GS finiteness shown
false/unprovable in scope": finiteness is not shown
false, and Slot GS Route A (shave 1 at C13/C19) is
untouched — what died is (a) any prospect of discharging
the finiteness hypothesis from the literature, which
caps every GS close at conditional/provisional forever
on current knowledge, and (b) the relation-shave route
that was the only staffed adjunct for fields where
Route A arithmetic doesn't pay. That is roughly half
the pre-registered clause. LTS 0: conditional labels
were already in every quotable form; the kills change
what unconditional H2 can hope for, not what a labelled
submission contains. Explicitly not double-charged:
δ_class unbounded (already cap 1), tight budgets B=2
(already priced), σ needing δ=0/immunity (unchanged).

## 4. Caps (why not higher), binding order

1. **δ_class unbounded everywhere, now with fewer exits.**
   Sole GRH defect; GS conditional on finiteness that
   literature cannot discharge (§3), Route B dead,
   budgets B = 2 at t9/t12, no δ_class RESULT yet.
   Remaining staffed paths: Route A shave 1 (C13 Slot GS
   now gated-open, C19 mirror), (1,1) at t16, Jason-gated
   quotient certify, immunity proofs. This cap hardened
   since rejudge24 even as Slot V de-risked its first slot.
2. **t9 rescue execution.** Unchanged (paircheck owed,
   memory gate; δ work does not touch it).
3. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision, default B+C cap 1800 held.
4. **Cond1 hazard (t16/t17 iso).** Unchanged.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest. B1/B2/C1/C2 + S1*, t8 promotion owed
   (+0.25/+0.25 armed), φ/Slot-V transcription debt,
   C19 `ortho_mod_ok=false` adjudication owed before
   any C19 promotion transcription.

## 5. Next estimate moves (pre-registered)

Up: C13 Slot GS shave=1 RESULT (δ_class ≤ 8 conditional
on unproved 2-tower finiteness, hypothesis in-sentence,
rank-bound provisional B1/B2a) **+~0.5** per rejudge24
first-δ_class clause, not more — the finiteness label
is now known-permanent, so no "hypothesis discharge"
premium is armed behind it; each further curve
δ_class^hi ≤ B +~0.25; δ_class = 0 outright at any curve
+~0.75 (de-conditions σ); t8 promotion landing
**+0.25/+0.25** (armed remainder); C19 Slot V expected
shape +~0.25 (second shave-1 field staffable); t15 fork
resolved + diag finite Lmax verifier ok=1 (+~0.5);
t16 (1,1) both halves evidenced (+~0.5, c=1 half only
via λ ≥ 1 certificate, never literature); B1/B2/C1/C2
any one discharged; t9 D1 hit (+~2–3). Down: Slot GS
decided shave=0 (u0-not-in-span / sign / sweep miss)
−~0.5 (Route A dead at the cheapest field, C19 inherits
the doubt); Slot GS defect/timeout −~0.25, no cap
extension without Jason; δ_class^hi > B proved at t9/t12
−~1 each; clean Slot V at t10/t15 recorded as GS kill
there −~0.25 total (pre-registered expectation, small);
t15 EXIT:4 again at raised N −~0.75; fork undecided
across further swarms −~0.25 armed; t16/t17 cond1=0
−~2–3 each; ceiling-drop in a downstream quote (Slot V
→ "δ_class bounded", C7 gate → "C7 closed", GS number
without finiteness hypothesis) corrected only after
propagation −~0.25 LTS; bridge check EXIT≠0 / axiom red
flag / binding mutation EXIT:0 −~0.5/−~0.75. Not moves:
header-only folds; verifier PASS quoted as proof route;
design/literature sheets beyond the kills priced §3;
docs fold-in of already-landed work; script-bug retries
that land the pre-registered shape.

## Friction footer

- Trouble: this brief ("Slot V pass, C7 gate, lit kills")
  again did not mark new-since-rejudge24 vs cumulative —
  the rejudge24 friction rule (briefs state landings
  new-since-prior explicitly) was not applied by the
  brief, though all three items were in fact new and
  verifiable from RESULT lines/sheet verdicts before
  scoring. Measure: rule still unadopted at brief level;
  keep it, and note the estimate agent verifying scope
  from artefacts is the backstop, not the fix.
- Kept/working: pre-registered clauses adjudicated all
  three items (first-δ_class +0.5 correctly *not* paid
  for Slot V; bridge-extension +0/+0 covered the C7
  fold; finiteness −1 clause split honestly to −0.5 for
  hypothesis-permanence vs falsity). Splitting predicates
  into per-step prices continues to pay.
- Guessed: −0.5 for the two kills combined (no
  pre-registered number for "routes die, hypothesis
  stands"); +0.25 Slot V (shape-defect tail size is
  judgement); ranges held rather than widened.
- Rule: kept from rejudge3–24 — prior number + counted
  scope + pre-registered triggers up front, ceilings
  in-sentence, price the predicate not the token,
  overlapping down-clauses never stack, template value
  paid once, mutation clauses name binding mutations.
  New: a literature kill of a *discharge route* for a
  standing hypothesis is priced at half the falsity
  clause for that hypothesis, and the surviving
  conditional label is stated as permanent-on-current-
  knowledge in the same sentence as any armed premium
  behind it.
