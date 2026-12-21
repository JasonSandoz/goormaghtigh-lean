# Run: status fold — swarm6 7/10

Scope ONLY this file. No Lean/git/heavy CAS run by author; nothing
applied, committed, pushed, dispatched, or submitted. Main executes.
Sources: `drafts/exec_status_apply.md`, `drafts/gate_status_fold_exec.md`,
parent transcript through 2026-12-21 ~08:57 PST. Labels whole;
fully-qualified leaf names only.

## Headline (quote whole, judgement labelled)

H2 OPEN. ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged — no artefact below moves it by itself). One reduction at
a time: R1.H2.R1 leaf H1 (Branch A, y≡0 mod 6) first, then leaf H2
(Branch B), then R1.H2.R2, then R1.H2.R3 held (last LTS slot).
Nothing solved; nothing uploadable to Left to Solve. Defaults
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` authorised 2026-12-21 08:15
PST; t15 N ceiling 6200 / cap1800 frozen. Venue: GitHub Actions
`heavy-slot.yml`, parallel per kind+target, inner timeout = cap,
job timeout = headroom only; local balloon 6,443,824 kB, local
gate B+D not lowered, local Lean still serialized.

## Landed gate artefacts (parse slot.log, never run conclusion)

- Smoke lean EXIT:0, peak RSS ~2.03 GB (runner 15 GiB).
- t9 paircheck PASS: `v_all_plus=1 d0_pattern_ok=1 calls=38`,
  EXIT:0 — cond1=0 genuine, enlarged-Γ live, repairs nothing alone.
  First dispatch void (GP multi-line literals, EXIT:0, no RESULT).
- t3 probe: disc adjudicated — field d_K=89424 vs polynomial
  disc(g)=1430784, ratio 16=index²; S=[2,3,23], clgp=1, fu=2;
  G2 unblocked, not run.
- δ Slot V t16 PASS `rankV=40 kerVdim=16`, s=0 identification,
  pays nothing toward δ_class. δ t15 / δ t10 Slot V success —
  RESULT copied verbatim from artefact at fold, ceilings whole
  (δ_class still unbounded; tightest t9/t12 B=2; δ_unit=0).
- Void/refused runs recorded, not hidden: t3 concurrency-cancelled,
  φ first run SIGTERM inconclusive, δ t16 first dispatch refused
  (missing `--main-agent-held`), paircheck first run syntax-void.

## In flight at writing (re-check at fold minute)

φ t10 Lean check 50847253259; R4b t9 certify diag cap600
50850919084; t15 B subset diag N=6200 cap1800 DISCARD 50850926820;
assembly y%4=2 kill lean 50851678582. Each folds same turn it
lands: RESULT+EXIT from artefact, labels whole, pre-registered
routing only (EXIT:4/124 = censored/expiry, never cond2 failure;
missing RESULT = failure; cert=1 shrinks GRH for that t only).

## Fold execution (main, one commit)

1. Supersede `drafts/status_2217.md` headline in place (one live
   sheet; old title kept as superseded line). Its 2026-12-20 /
   HEAD d273821 / "no pick" headline is stale on all three counts.
2. Fold STATUS.md top, plan.md, OBLIGATIONS.md, README.md where
   superseded; stale-phrase grep (`no pick`, `Lean-UNCHECKED`,
   `≥2GiB gate` as sole venue, bare "H1") must return 0 live hits.
3. Record supersessions with dates: local-serialized → GHA
   parallel per-target; gate B+D local-only; caps frozen, job
   timeout never extends a cap; R3/cap raises need Jason.
4. Launch replacement swarm/slots before reporting; status reply
   opens with running artefacts + last gate artefact + next
   dispatch, never bare reassurance.
5. Commit/push only within Jason's approval scope; report hash.

## Acceptance

Every number traceable to a slot.log RESULT/EXIT or dated sheet;
GRH/Stage-1/not-true-Ann labels ride every t-number; solved-leaf
bar unchanged (checked EXIT:0 + standard axioms + LTS lint +
zero labelled debt) — nothing meets it yet.

## Friction footer

Status lane prep:gate failure: five sheets (build/gate/exec/run)
for one fold while status_2217 headline stayed a day stale.
Rule: fold ships same turn as the landing artefact; a status
sheet expires after one swarm unapplied and the next status
artefact must be the folded headline diff + stale-grep log,
not another sheet. Measure: headline age at each status reply.
