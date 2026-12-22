# swarm117 lane1 — t17 last orbit gap: already closed in computed kernel; exact blocker is iso

HEAD `acb792a`. Light artefact search + independent exact check (<1s CAS).
This note only: no Lean/GHA/git/other edits, caps frozen, nothing dispatched.

## Verdict (brief premise stale)

The brief's "span 4/5" is superseded. **Two closing independent
generators already exist on record** (crack30, independently audited
swarm112), each alone raising the known span 4/5 → **5/5 in the
computed kernel**. No further producer search can raise the span in
present coordinates. The exact remaining blocker is not a missing
generator but **iso discharge**: `isoUsed=2`, quote
**`kerDimUpper=7`, never bare `kerDim=5`** — true s may be 7, in which
case up to 2 more independent classes would be needed post-discharge.

## Closing generators (evidence)

Source: `drafts/crack30.py` header RESULT (EXIT:0, 159.7s, box monic u
deg5..12 w5..8 coeffs −2..2 some |c|=2, tested=99,399,168 both slices,
hits=3 raising_hits=2, `t17_span=4/5->5/5`, delta_paid=0 closes=0 grh=1);
audit `drafts/swarm112_crack30_audit.md` (hits_exact=3/3,
mutations_break=6/6, coords_match=3/3, base_rank=4/5,
span_raise_each=5/5, discrepancies=0, EXIT:0). Base span was
{x4=0} (x4 = index 3; base D0+orbit+crack21 coords [1,1,0,0,1]).

- Hit 1 (deg8 w6): u=[1,-1,-2,1,2,0,-1,0,1],
  v=[5,-4,-10,10,16,0,-8,-6], coords [1,1,1,1,0], x4=1.
- Hit 2 (deg12 w8): u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1],
  v=[-9,-6,-8,6,4,10,4,8,-4,-6,-10,-2], coords [1,0,1,1,1], x4=1.

Independent re-check this lane (exact Fraction arithmetic, no repo
imports, f17 coeffs [1]+[4]*33): both u | v^2−f17 with remainder
exactly 0; F2 rank of audited base coords = 4, base+hit1 = 5,
base+hit2 = 5. Consistent with crack30/swarm112. (Coords themselves
rest on the Slice(17)/beta infrastructure, as swarm112 states; the
Selmer kernel was not rederived here.)

## Exact blocker (diag artefact)

`drafts/swarm116_t17_gha_audit.md` / `swarm116_t17_routeB_prep.md`:
GHA heavy-slot run 50900521298, correct ref, final RESULT+EXIT:0 in
slot log:

```
RESULT t17_v4_dispatch mode=run-diag-slot ok=1 fail=none
verdict=genuine_routeA_closed kerDim=5 kerDimUpper=7 isoUsed=2
exactCertAccepted=0 exactTests=70 exactMs=6888 control=7/7
reasons={'accept': 7, 'unit_class': 63} GRH=1 closes=0
EXIT:0
```

Route A is genuinely closed (0/70 exact certs accepted, control 7/7 —
not a tooling failure). Until iso is discharged: no cond2 row is
quotable from the 5/5 span, enlarged-Γ cond2 vacuity is only
potential, and sigma/pi2 recomputation with the new generator,
saturation, Coleman true-annihilator logs, delta_class all remain
owed. `GRH=1, delta_paid=0, closes=0` regardless of producer hits.

## Priced next computation (decision owed, not run here)

Per swarm116 routeB prep, the single next critical-path step is one
GHA Route B slot (m5 then m6 exact-only pool) — but it requires the
**exact-test cap 120 → 400 decision (Jason/main)**, since caps are
frozen and this lane may not raise/dispatch. Pricing on record:
cap400 leaves 330 tests for m5+m6 after the 70 spent; m5 arrivals
≈62–114 (exhausts inside cap), m6 ≈526 truncates — cap400 =
m5-full + m6-partial-or-full, not a bound; projected wallclock
≈104s at mean 98ms/test (≪600s). All other caps frozen
(toy120/exporter900/verifier300/inner1500s/timeout60min).
Acceptance: `routeb_discharged` only (isoUsed=0,
kerDimUpper=kerDim, exactCertAccepted≥1 with ≥2 owed rows,
RESULT+EXIT:0 correct ref). Kill: `routeb_exhausted_lt2` only →
accept isoUsed=2/kerDimUpper=7, t17 deprioritised.
`routeb_truncated_cap`/`partial1`/`incomplete` prove nothing beyond
their labels; no auto tranche.

Hedge only (not critical path, swarm116 producer-next): if filler
lanes are wanted against true s=7, cheapest disjoint box is
|c|=3-present deg5..12 w5..6 = 44,673,024 candidates (≤163s at
0.5M/s planning rate, ≤300s lane cap, no cap raise). Any hit is
non-raising in current coords by construction and must bank full
u+v+coords for post-iso re-scoring. Do not staff instead of the
cap400 decision; stop producer spend if Route B kills.

RESULT swarm117_t17_gap brief_span=4/5_stale closing_generators=2 crack30_hits_x4eq1=2 span_computed_kernel=5/5 recheck_rem_zero=2/2 ranks=4,5,5 isoUsed=2 kerDim=5 kerDimUpper=7 diag_run=50900521298 verdict=genuine_routeA_closed exactCertAccepted=0/70 control=7/7 blocker=iso_discharge_only next=routeb_m5m6_gha_slot exact_cap=120_to_400_jason_decision_owed hedge_laneA=44673024_le163s_planning caps_frozen=1 dispatched=0 GRH=1 delta_paid=0 closes=0
EXIT:0

## Friction footer

- Slowed by: brief carried the pre-crack30 span (4/5); confirming
  supersession required cross-reading crack30 header, swarm112 audit,
  and swarm116 gha/routeB notes (headers at three span values 3/5,
  4/5, 5/5 across crack scripts, per swarm116 producer-next).
- Guessed: nothing; generator/blocker/pricing all quoted from
  artefacts, divisibility+rank recomputed exactly in-lane.
- Rule that would help: swarm briefs citing a span fraction must cite
  producing script + coords + isoUsed/kerDimUpper (e.g. "5/5 computed,
  crack30, isoUsed=2, upper=7"), so lanes don't re-staff closed gaps.
