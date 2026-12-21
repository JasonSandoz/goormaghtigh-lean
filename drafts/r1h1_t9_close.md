# t9 close — cond1 / paircheck / GHA slot (R1.H1-first 3/10)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/
commit by author. Jason's sequencing (2026-12-21): solve one
reduction at a time, first first, until all solved. t9 is a
Branch A curve inside R1.H2, so under that sequencing it is not
the first target — but its paircheck slot is already dispatched
on GitHub Actions and costs no local slot, so it runs to
completion and its log is banked; no new t9 work is staffed ahead
of the earlier reduction.

## State, quotable only whole

t9 v3, **GRH-conditional**, kerDim 4 / threshold 6 / slack 2,
kerDimUpper=4, **s=4=kerDim, cond1=0, kerSigmaDim=1**, isoUsed=0,
depUsed=0, clgp order 2, verifier PASS (0 errors, 2 warnings).
ker σ = ⟨v⟩, v=(1,0,1,1), d0Coords=(1,0,0,1), σ(d0)≠0 with 1s
exactly at j=12,13,17,19, rank σ=3<s=4. Γ=⟨D0⟩ Stoll blocked
before cond2; halving off this export is not a PASS path. The
2026-12-19 cond1=1 was void (σ on ⟨d0⟩, s=1). Export pin:
`drafts/t9_selmer_fast_v3.json` sha256
`7158fdeed7a26e31b9d76d8a582a68ae8c85eb6c061512a6cd0512bd43521944`.
A cond1 quote without `s=4=kerDim` + GRH label is void on sight.

## GHA slot (live)

- Workflow `heavy-slot.yml` (1bdfe33 on R1.H2, b3e0094 on
  default R1.H1 for dispatch), concurrency group serializes.
- Paircheck run **50846501482**, dispatched 2026-12-21T16:29:32Z,
  kind=gp, target `drafts/t9_paircheck_ready.gp` (committed
  68807b0), timeout_minutes=30, pending behind φ t10 Lean run
  50845845193 at writing. Smoke run 50845431550 green
  (EXIT:0, peak RSS 2.03 GB, runner 15 GiB/14 GiB available) —
  the local memory gate (balloon 6,443,824 kB, ~1.8 GiB
  effective) does not bind on the runner.
- Runner GP is apt pari-gp, not Sage-env 2.17.4; version is
  logged in the run. Signs are exact; a version-dependent sign
  would itself be a finding, not a rerun excuse.

## Audit caveats main must record with the log

`drafts/swarm77_t9_paircheck_audit.md`: script template-faithful
(38 nfhilbert calls, A 32×17, GAM 19×17, sha256
`9641f5424d4363820669b4bc2a9d04464cb70c29a94069f9be4b43438f068b54`)
but three launch-discipline supersessions were never recorded:
cap 600s header vs card 300s; gate B+D vs sheets' ≥2 GiB (moot
on runner, 14 GiB available); ready script replaces the
generator+F2-preflight artefact path (embedded constants carry
header assertion only). Main records all three explicitly when
folding the log, or the result is quoted as
template-faithful-but-discipline-unrecorded. No silent upgrade.

## Acceptance / routing (pre-registered, from paircheck card)

- **PASS** (EXIT:0 + exact RESULT + sign patterns + verifier):
  σ pairing identification confirmed; cond1=0 is genuine.
  Next t9 step is the repair input — D1 with T1=v or T2=v+d0
  for enlarged Γ=⟨D0,D1⟩, or certified finite-index alternative
  (`drafts/finish_t9.md` §2/§4) — staffed only when sequencing
  reaches t9.
- **Sign failure**: σ rerun forced; export constants suspect;
  do not adapt constants to fit.
- **VOID** (EXIT:124 / missing RESULT / drift): record, diagnose
  from last HEARTBEAT/STAGE line, reprice under a new sheet.
  No in-slot cap extension, no second launch hoping for
  different signs.
- Acceptance bundle = run URL + downloaded slot.log (EXIT,
  elapsed, peak RSS, GP version) + verifier same slot + docs
  fold same turn. RESULT alone is not done.

## What closing t9 still needs after paircheck

Paircheck PASS does not close t9. Remaining, in order: repair
input (D1/enlarged Γ) → halving/cond2 on enlarged Γ → Coleman
p5 six disks (α₀-unit/c_e gate, never j0) → Lean bridge row →
δ_class ≤ 2 (tightest slack, with t12) for GRH removal →
theory labels B1/B2/C1/C2. Until then t9 stays
GRH-conditional, cond1=0, not closed; Branch A/H2 not closed.

## Friction footer

Friction: sheet accumulation over zero gate artefacts, then a
ready script that silently replaced the generator/preflight
path and two gate/cap numbers. Rule: when a slot moves venue
(local → GHA), the dispatch record must name every superseded
gate/cap/artefact discipline in one line at dispatch time, not
at fold time; the next t9 artefact must be the paircheck log,
and this sheet is the last paper step before it.
