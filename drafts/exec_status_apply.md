# Exec: status apply — swarm5 7/10

Scope ONLY this file. No Lean/git/heavy CAS run by author; nothing
applied, committed, pushed, dispatched, or submitted. This is the
apply card main executes to bring the status docs current with the
2026-12-21 GitHub Actions landings. Sources:
`drafts/gate_status_fold_exec.md`, `drafts/build_status_fold_0855.md`,
parent transcript through 2026-12-21 08:56 PST. Labels whole;
fully-qualified leaf names only (R1.H2.R1.H1 = Branch A first).

## Why apply is owed (measured staleness)

- `drafts/status_2217.md` headline still reads "Status 2026-12-20
  (swarm73)", HEAD `d273821`, "Jason decisions still no pick/nothing
  authorised", φ Lean-UNCHECKED behind a local ≥2GiB gate. All three
  are superseded: defaults authorised 2026-12-21 08:15 PST, GHA
  parallel venue in force, heads advanced (H2 `17090ac` at last
  parent fold, H1 workflow-only `9ac88bc`).
- `STATUS.md` top fold is the 2026-12-21 defaults fold (swarm76);
  it predates every GHA gate artefact below.

## Apply steps (main, one commit)

1. Re-read artefact `slot.log` for each landed run; copy RESULT/EXIT
   verbatim. Missing RESULT = failure, never inferred from run
   conclusion.
2. Supersede `drafts/status_2217.md` headline in place (old title
   kept as "Superseded title" line, per existing convention) with a
   2026-12-21 headline quoting, whole:
   - H2 OPEN; ~81% unconditional / ~55% LTS-submittable (judgement,
     unchanged — no gate below moves the estimate by itself).
   - One reduction at a time: R1.H2.R1, leaf H1 Branch A first,
     then leaf H2 Branch B, then R2, then R3 held (last slot).
     Nothing solved; nothing uploadable to Left to Solve.
   - Defaults `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` authorised;
     t15 N ceiling 6200 / cap1800 frozen.
   - Venue: GHA `heavy-slot.yml` parallel per kind+target, inner
     timeout = cap, job timeout = headroom only; local balloon
     6,443,824 kB, local gate B+D not lowered.
   - Landed: smoke EXIT:0 (peak RSS 2.03 GB); t9 paircheck PASS
     `v_all_plus=1 d0_pattern_ok=1 calls=38` (cond1=0 genuine,
     enlarged-Γ live, t9 GRH-conditional s=4 slack B=2); t3 probe
     disc=89424 adjudicated field d_K vs disc(g)=1430784
     (ratio 16=index²), G2 unblocked not run; δ t16 Slot V PASS
     `rankV=40 kerVdim=16` s=0 identification, pays nothing toward
     δ_class; δ t15 Slot V success (RESULT verbatim from artefact,
     (0,2)-shave kill ceiling, B=7); δ t10 Slot V success (RESULT
     verbatim, B=5, expected-kill ceiling).
   - In flight at apply minute (re-check, never copy stale):
     φ t10 Lean check 50847253259; R4b t9 diag cap600
     50850919084; t15 B diag N=6200 DISCARD 50850926820;
     assembly kill Lean check. Each with ceiling: φ finite layer
     only; R4b pricing unless cert=1; t15 B EXIT:0 prices prod Np
     only / EXIT:4 ceiling + fresh Jason decision; assembly
     elaboration only, zero math debt.
   - Void runs recorded: 50846493139 cancelled (old concurrency),
     50846501482 GP syntax/no RESULT = failure, 50850933151
     refused missing `--main-agent-held` EXIT:99,
     50845845193 φ SIGTERM inconclusive.
   - δ_class unbounded everywhere; tightest slack t9/t12 B=2;
     GRH labels unchanged; Coleman promotions/true-Ann = 0.
3. Fold the same headline facts into `STATUS.md` top; update
   `plan.md` / `OBLIGATIONS.md` / `README.md` only where they quote
   superseded state (decisions pending, φ unchecked-local-gate,
   serial-only Lean, old heads).
4. Stale-phrase grep after edit: `no pick`, `nothing authorised`
   (as current state), `d273821` as HEAD, bare `H1` for the Branch A
   leaf, `pending` beside landed run ids, dropped GRH/Stage-1/
   isoUsed/DISCARD labels. Fix hits in the same commit.
5. Launch replacement work before reporting (swarm back to 10, next
   parallel slot); status reply opens with running artefacts + last
   gate artefact + next dispatch, never bare reassurance.
6. Commit/push only within Jason's approval scope; report hash.
   R3 spend/submit and cap raises need fresh Jason approval.
   Solved leaf (EXIT:0 + standard axioms + LTS lint + credits) →
   Left to Solve per standing instruction; nothing else uploaded.

## Acceptance

- Every number traces to a slot.log RESULT/EXIT or checked-file sha;
  estimates labelled judgement, both denominators, mover stated.
- Labels ride numbers whole (GRH-conditional, cond1/cond2, s,
  kerDim/kerDimUpper, isoUsed, slack B, Stage-1/not-true-Ann,
  DISCARD, caps frozen).
- One live status sheet; superseded titles carry pointer lines.
- No leaf claimed solved without EXIT:0 + axioms ⊆ {propext,
  Classical.choice, Quot.sound} + LTS lint + zero labelled debt.

## Friction footer

- Friction: three status sheets (build/apply/gate) stacked while
  `status_2217.md` headline stayed a day stale — prep:gate ratio
  failure in the status lane itself. Rule: the fold edit ships in
  the same turn as the landing it records; a status sheet that does
  not itself change STATUS/status_2217 expires after one swarm and
  the next status artefact must be the applied fold + grep output.
  Measure stale-phrase hits per fold; keep/revise/prune after next
  swarm.
