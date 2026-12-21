# do_status — swarm7 7/10 (2026-12-21)

Scope: ONLY this file. NO Lean/git/heavy CAS run by this agent.

## Headline, quotable whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement, unchanged).
First leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6), then Branch B leaf, then
R1.H2.R2, then R1.H2.R3 last/held. Nothing solved, nothing uploadable to
Left to Solve. Defaults authorised 2026-12-21 (`1:R4b 2:defer 3:B+C 4:B+D
5:hold-R3`), t15 N ceiling 6200 / cap1800 frozen. Heavy venue = GitHub
Actions `heavy-slot.yml`, parallel per-target (separate runners, ~15 GiB);
local Lean still serialized (VM balloon ~6.15 GiB, effective ~1.8 GiB).
Head at writing: `30202b8` (R1.H2 branch).

## Landed since status_2217 headline (2026-12-20, HEAD d273821, stale)

- GHA smoke EXIT:0, peak RSS ~2.03 GB (runner 15 GiB).
- t9 paircheck PASS: `v_all_plus=1 d0_pattern_ok=1 calls=38`, EXIT:0 —
  cond1=0 genuine, enlarged-Γ repair live, repairs nothing alone.
- t3 probe: clgp=1, fu=2, disc adjudicated d_K=89424 vs disc(g)=1430784
  (ratio 16 = index², spec slip, not field mismatch).
- δ Slot V PASS t16 (`rankV=40 kerVdim=16`, s=0 identification), t15, t10 —
  each pays nothing toward δ_class; δ_class still unbounded, tightest
  slack t9/t12 B=2, δ_unit=0, GRH labels unchanged.
- Void runs recorded: φ SIGTERM inconclusive, paircheck GP-syntax green
  (no RESULT = failure), t3 concurrency-cancelled, δ t16 missing-flag refuse.

## In flight at writing (re-check at fold minute, never quote stale)

φ t10 Lean check, R4b t9 certify diag cap600, t15 B subset diag N=6200
cap1800, assembly y%4=2 kill Lean check — all parallel on GHA.

## Do (main, same turn as each landing)

1. Parse artefact `slot.log` RESULT+EXIT (run conclusion alone ≠ pass;
   missing RESULT = failure; killed = inconclusive).
2. Supersede `drafts/status_2217.md` headline in place (one live sheet),
   fold STATUS/plan/OBLIGATIONS/README where superseded, labels whole.
3. Stale-phrase grep (old HEAD, "no pick", local-gate-only venue claims).
4. Launch replacement work before reporting; commit within Jason's
   approval scope. R3 spend, cap raises, LTS upload need fresh approval
   (upload only on a genuinely solved leaf).

## Friction footer

Status lane prep:gate failure — multiple status sheets, headline still
2026-12-20. Rule: fold ships same turn as the landing artefact; a status
sheet expires after one swarm unapplied; next status artefact must be a
folded headline + gate log, not another sheet. Measure next swarm:
lanes staffed past expiry, target 0.
