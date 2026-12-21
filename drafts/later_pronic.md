# later_pronic — pronic lane execute-or-STOP trigger (swarm14 5/10)

Scope: this file only. No Lean/git/heavy CAS run by author.

## State quoted whole

H2 open, ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last (held).
Nothing solved, nothing uploadable to Left to Solve.

Pronic sub-state: Pronic19 unconditional non-Wieferich kill (needs no BHV);
4 surviving splits (380,5), (552,8), (600,8), (1892,11) from the orientation
generator (134 = 38 k-split + 88 u-order + 8 patterns); general-k bridge
draft (555 lines, 36 theorems) UNCHECKED, labelled `PronicCollapseInputs`
owed, even-t uncovered; `BHVOddLehmerHyp` false as quantified
(counterexample (R,Q,ℓ)=(−1,0,15)), repair = insert `Q ≠ 0 →` at
`h2_pronic_complete_bhv.lean:208-214` with call site
`(pow_ne_zero 2 (by omega : y ≠ 0))`, concatenated copy regenerate/hand-patch;
BHV stays labelled OPEN-PUBLISHED. `closed_small: y≤2000 → False` cannot
discharge as stated; assembly must carry labelled `pronic_large_t` field.
Coverage: 970 = 538 frontier + 52 closed52 + 216 mod4 + 162 mod12=4 +
2 prime-power {128,512}.

## Pre-state re-measured at writing (head 5d136d3)

- `hensel_split.lean`: absent (rename unapplied).
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean`: 0 (BHV repair unapplied).
- Stale `import qadic_aligned`: `composite_certs.lean:5`,
  `composite_helpers.lean:8`, `h2_trackB_ruleB.lean:10` (qadic edits unapplied).
- `h2_check.sh` extension: unapplied per prior sheets.
Deviation from this pre-state at execution minute = STOP and re-derive,
never patch over drift.

## Later order (main-held; execute verbatim or dated STOP)

A. Harness extension first (`h2_check.sh` per `drafts/pronic_hensel_exact.md`).
B. Plain `mv` rename to `hensel_split.lean` + uncomment quad import + 3 qadic
   edits (exact hunks in `pronic_hensel_exact.md`, 272 lines).
C. BHV two-hunk `Q ≠ 0` repair (structure field + `pow_ne_zero` call site);
   regenerate/hand-patch concatenated copy in same commit.
D. One-job GitHub Actions topo harness (`drafts/impl_pronic_topo.py`
   skeleton): 12-module topo order quad → hensel → small_bases → qadic_jay →
   free_kills → engine → ruleB → helpers → closed → composite → bridge,
   frozen per-module caps (hensel/composite_certs 1800, others 900),
   dep-oleans built in-job (fresh runners share none; parallel per-target
   dispatch cannot build a topo chain), sha256 pins per module,
   stop-on-first-failure, `RESULT pronic_topo upto=<n> ok=<k>/<n>
   fail=<module|none>` last line. Skeleton first dispatch is `--check-only`
   (currently correctly refuses rc=2, hensel absent).
E. General-k bridge check → u-order lemma → one-split ClassEq gate → bulk →
   collapse → assembly wiring of `pronic_large_t`.
F. Axioms scratch (standard three only: propext, Classical.choice,
   Quot.sound) + same-turn fold into STATUS/plan/OBLIGATIONS/README/
   status sheet (supersede in place, one live sheet).

Caps frozen throughout; job timeout is headroom only, inner timeout enforces
the cap. No cap/tolerance widening in-slot; expiry recorded as expiry.

## Acceptance (conjunctive, parsed from artefact slot.log)

EXIT:0 + RESULT last line present + head sha + peak RSS + axioms ⊆ standard
three + docs folded same turn. Missing RESULT = failure (GP/Lean green alone
is never a pass). Applied-but-unchecked ≠ discharged; venue failure ≠ proof
failure. One fix per slot; module-local fix on failure, no rerun of the whole
chain at raised caps without a Jason decision.

## Ceiling

Elaboration prerequisite only. Closes no curve, no leaf, no reduction;
discharges no `pronic_large_t`; BHV remains OPEN-PUBLISHED labelled debt;
nothing uploadable to Left to Solve from this lane alone. R3 spend/submit
and any cap raise remain Jason decisions.

## Friction footer

Trouble: ≥9 pronic prep sheets (next/then/after/later…), zero applied
diffs, zero gate logs — prep:gate failure, expiry clauses written in every
sheet and breached by staffing the next one, including this sheet (logged).
Smallest fixing rule: a main-held-edit lane gets exactly one execute-or-STOP
trigger sheet; after it, the lane is returned unstaffed until an applied
diff + gate log lands or a dated STOP/refusal is recorded in STATUS.
Trigger: next pronic staffing request. Action: refuse the prep sheet, point
at this trigger, staff a lane with a gate artefact instead. Expected effect:
prep:gate ratio in this lane stops growing; freed slots produce gate logs
elsewhere. Measure next swarm by artefact kind: ≥1 gate log, 0 new pronic
prep sheets; keep/revise/prune the rule on that count.
