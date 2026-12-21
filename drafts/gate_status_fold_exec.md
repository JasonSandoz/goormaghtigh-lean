# Gate: status fold execution — swarm4 7/10

Scope ONLY this file. No Lean/git/heavy CAS run by author; nothing
applied, committed, pushed, dispatched, or submitted. This sheet is the
execution card main uses to fold landed gate artefacts into the status
docs in the same turn they land. Sources: `drafts/build_status_fold_0855.md`,
`drafts/apply_delta_results_fold.md`, `drafts/apply_r4b_fold_card.md`,
`drafts/apply_t15b_fold_card.md`, `drafts/apply_phi_axioms_card.md`,
parent transcript through 2026-12-21 08:56 PST. Labels kept whole; no
result promoted beyond its source label. Fully-qualified leaf names only
(R1.H2.R1.H1 = Branch A first; bare "H1" is returned unstaffed).

## State being folded (headline, unchanged unless a gate moves it)

H2 OPEN. Estimate **~81% unconditional / ~55% LTS-submittable
(judgement, not measurement)**. No H2 reduction or leaf solved; nothing
uploadable to Left to Solve yet. One reduction at a time: R1.H2.R1,
leaf H1 = Branch A (y≡0 mod 6) first, then leaf H2 = Branch B
(y≡2 mod 18), then R2, then R3 (held, last slot). Heavy venue: GitHub
Actions `heavy-slot.yml`, parallel per kind+target, caps via inner
timeout (job timeout = headroom only), acceptance parses artefact
`slot.log` (RESULT + EXIT required; missing RESULT = failure, GP green
≠ pass). Local VM balloon 6,443,824 kB; local gate B+D never lowered
in-slot. Heads at last fold: H2 `482f1c8`, H1 workflow-only `9ac88bc`.

## Landed artefacts awaiting / completed fold

| Artefact | Evidence | Ceiling (quote whole) |
|---|---|---|
| t9 paircheck PASS | GHA 50848701579, `v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0 | cond1=0 genuine; enlarged-Γ live; repairs nothing alone; t9 GRH-conditional, s=4, slack B=2 |
| t3 probe | GHA 50848709075, disc=89424, clgp=1, fu=2, n2=1 | disc_ok=0 adjudicated: field d_K vs poly disc(g)=1430784, ratio 16=index²; G2 unblocked, not run |
| δ t16 Slot V PASS | GHA 50851319589, `rankV=40 kerVdim=16 permBlock=1 unitValsZero=1 decPinned=1`, EXIT:0 | s=0 identification; pays nothing toward δ_class; GRH label unchanged |
| δ t15 Slot V | GHA 50851564083 success, RESULT copied verbatim from artefact | pre-registered (0,2)-shave kill ceiling; δ_class unbounded; B=7 |
| δ t10 Slot V | dispatched, cap300 frozen, pending at writing | expected GS kill + identification; B=5; no claim until RESULT+EXIT in slot.log |
| φ t10 Lean check | GHA 50847253259 in flight at writing; prior 50845845193 SIGTERM inconclusive | finite layer only; δ_class open B=5; axioms/mutations owed after EXIT:0 |
| R4b t9 diag | GHA 50850919084, cap600, `T=9 MODE=diag`, in flight | pricing only unless cert=1 (then t9 δ_class paid, GRH shrinks t9 only); EXIT:124 = expiry, no cap escalation |
| t15 B diag | GHA 50850926820, N=6200, toy/calib/tree 600/600/1800, DISCARD | EXIT:0 prices prod Np only, no cond2 claim; EXIT:4 = ceiling, fresh Jason decision, no rerun |
| assembly kill check | dispatched kind=lean, pending | elaboration only; zero math debt paid; no leaf closed |

Void/refused runs recorded, never silently dropped: t3 probe first
dispatch cancelled by old single concurrency group (50846493139);
paircheck first run GP syntax errors at EXIT:0/no RESULT = failure
(50846501482); δ t16 first dispatch refused missing `--main-agent-held`
(50850933151, EXIT:99).

## Execution order (main, same turn as each landing)

1. Download artefact, parse `slot.log`: head sha, kind/target/args/env,
   RESULT line verbatim, EXIT, elapsed, peak RSS, GP/Lean version.
   Missing RESULT or EXIT = failure/inconclusive, stated as such.
2. Fold into `STATUS.md` top, `drafts/status_2217.md`
   (supersede-in-place, one live sheet max), and `plan.md` /
   `OBLIGATIONS.md` / `README.md` where they quote the same state.
   Trust drafts logs over STATUS body where they conflict; fix the
   stale line in the same edit, do not stack a new sheet over it.
3. Grep stale phrases after fold (old run ids as "pending", superseded
   caps/gates, bare "H1", dropped GRH/Stage-1/isoUsed labels) and fix
   hits in the same commit.
4. Record venue/cap/gate supersessions explicitly in the fold (GHA
   runner vs local gate-B; inner cap vs job timeout; apt GP vs
   Sage-env GP 2.17.4).
5. Launch replacement work in the same turn (swarm back to 10, next
   parallel slot dispatched) before reporting; status reply opens with
   running artefacts + last gate artefact + next dispatch/gate, never
   bare reassurance.
6. Commit/push only within Jason's approval scope; report hash.
   R3 spend/submit and any cap raise need fresh Jason approval.
   Solved leaf (checked EXIT:0, standard axioms only, LTS lint clean,
   credits) → package → Left to Solve per his standing instruction;
   nothing else is uploaded.

## Acceptance for the fold itself

- Every number in STATUS/status_2217 traces to a slot.log RESULT/EXIT
  or a checked file sha; estimates labelled judgement with both
  denominators (~81% / ~55%) and what moved them.
- Labels ride numbers whole: GRH-conditional, cond1/cond2, s,
  kerDim/kerDimUpper, isoUsed, slack B, Stage-1/not-true-Ann,
  DISCARD, caps frozen.
- No leaf/reduction claimed solved without EXIT:0 log + axioms ⊆
  {propext, Classical.choice, Quot.sound} + LTS lint + zero labelled
  debt. Literature citation ≠ discharge.
- One live status sheet; superseded sheets carry a pointer, not a
  second competing truth.

## Friction footer

- Friction: status sheets stacked while STATUS.md lagged, and practice
  (parallel GHA) outran the rulebook (agents.md "one Lean check at a
  time, ever"). Rule: fold is part of the slot, same turn, supersede
  in place; contradicting rule lines amended in the same edit as the
  practice change. Measure: prep:gate artefact ratio and stale-phrase
  grep hits per fold; next artefact in every lane must be a gate log,
  not another sheet. Keep/revise/prune after next swarm.
