# Trouble log entries + rules — 2026-12-19 11:37 PST swarm (agent 10/10)

Scope: this file only. No Lean, no git, no heavy CAS. Sources:
`drafts/newton_dominance_audit.md` (S-centred dominance probe),
`drafts/coleman_subdisk_c7.md` (recentred subdisk probe),
`drafts/spectral_branchA_p3_audit.md` (Branch A height bounds),
Jason 11:37 PST messages (t=20/t=21 sweep; Coleman conflict
comparison order). Entries below are in `agents.md` trouble-log
format, ready for main agent to merge verbatim; rules state
trigger / action / expected effect per the self-improving loop.
Uncommitted until both walls finished (Jason).

## 0. Reconciliation first: the two Coleman probes do not conflict

Before logging rules, the apparent contradiction dissolves on
the numbers both probes already printed — this is the evidence
the rules below are built on:

- Subdisk survivor centre `x0 = 364`: `W = 2x0+1 = 729`,
  so `m = v3(W) = 6`, and subdisk `min v3(c0) = 6 = k`.
  S-centred probe predicts `v3(F_alpha(P)) = m = 6` exactly
  for unit-`b0` rows. **Equality, not contradiction:** the
  recentred gate needs strict `v3(c0) < k` to exclude the
  class; the S-centred series gives the exact valuation `= m`,
  which is nonzero, hence excludes every rational point
  `P != S` — a strictly stronger statement the recentred
  gate shape cannot express.
- Row-by-row match confirms same primitive rows, same
  normalisation: subdisk `v3(c0)` at `x0=364` is
  `[8,6,6,6,10]`; S-centred `v3(b0) = [2,0,0,0,4]`, plus
  `m=6` gives `[8,6,6,6,10]`. At `x0=13` (`m=3`):
  `[5,3,3,3,7]` both ways. At `x0=4` (`m=2`): `[4,2,2,2,5]`
  vs `[4,2,2,2,6]` — only row 4 differs, exactly where the
  cubic term (valuation 5) beats the linear term (6), as the
  S-centred audit flagged. Subdisk gate rows 2–4 (1-indexed,
  `v3(c1)=0`) are S-centred rows 1–3 (0-indexed, unit `b0`).
- The nested survivor classes converge 3-adically to `S`
  itself (`x0 = 4, 13, 40, 121, 364, ...`, `W = 9, 27, 81,
  243, 729, ...`, `m = k` at each level): the "genuine
  Coleman zero" is `S = (r, -1/2)`, in the residue disk but
  in no integer subdisk. Subdisk refinement was converging
  to the known Weierstrass point, not to an unknown zero.
- Parameter comparison (Jason's first check): subdisk uses
  `v = x - x0` with `v3(v) >= k` on the class; S-centred
  uses uniformizer `w = W = 2x+1` with `v3(w) = m`. On the
  surviving class `m = k` exactly at the centre, so the two
  parameters differ by the centre offset, and only `w`
  sees that `F_alpha` has no constant term. Row
  normalisation was already the same (primitive integral
  rows); centre/parameter was the whole discrepancy.

Conclusion for STATUS/plan wording: do not write "probes
conflict" or "surviving zero class needs sieve/second prime"
for C7 rank-1. Correct statement: S-centred dominance closes
the endgame disk given a unit-`b0` (equivalently `A(2) mod 3
!= 0`) annihilator row; subdisk table is corroborating data,
its §4 closer ranking is superseded for C7 (still the right
fallback shape if unit-`A(r)` rows fail at t=13/19).

## 1. Trouble entries — Coleman probe conflict

- 2026-12-19: two parallel Coleman probes (S-centred
  dominance, recentred subdisk) reported apparently opposite
  headlines — "whole endgame disk closed, no refinement
  needed" vs "genuine zero survives, refinement never
  excludes, needs sieve/second prime" — from numerically
  identical data (`v3(c0) = v3(b0) + m` row-by-row, §0).
  Cost: a reconciliation round and a near-miss STATUS entry
  budgeting an MW sieve against the Weierstrass point `S`.
  Rule: parallel probes of the same Coleman disk must state
  centre, local parameter, and row normalisation in the
  headline block (not only in methods), and any "surviving
  zero / does not close" headline must name the 3-adic limit
  point of the surviving classes or state it is unidentified.
  Trigger: two drafts quote valuations of the same `F_alpha`.
  Action: main agent diffs centre/parameter/rows before
  diffing conclusions; agents include the conversion
  (`m = v3(2x0+1)` vs `k`) when a sibling probe exists.
  Expected effect: interpretation conflicts caught at
  integration in minutes, no closer budgeted against a known
  point.
- 2026-12-19: subdisk gate `v3(c0) < k` (strict, recentred)
  was read as evidence *for* a zero when it failed with
  equality `v3(c0) = k = m`, although equality is exactly
  the S-centred prediction for a nonzero value. Rule: a
  failed strict-dominance gate is reported as "gate
  inconclusive at equality", never as zero evidence, unless
  the centre valuations grow faster than the class depth
  (`min v3(c0) - k` increasing). Briefs for refinement
  probes state the expected `min v3(c0) - k` signature for
  (a) no zero, (b) zero at a known point, (c) unknown zero,
  before running. Expected effect: equality case routed to
  exact-valuation series instead of more refinement levels.
- 2026-12-19: refinement levels were computed to mod 729
  before anyone asked what point the nested classes converge
  to; the centres `W = 3^k` pattern was visible at mod 81.
  Rule: subdisk/refinement briefs include a stop check after
  two levels — compute `v3(W)` (or distance to every known
  point in the disk) at surviving centres; if survivors
  converge to a known point, stop refining and switch to
  the series centred there. Expected effect: caps wasted
  refinement at two levels; centre choice becomes data-driven
  early, when it is cheap.
- 2026-12-19: coefficient names collided across centres
  again (`c0` constant term at `P*`/`x=4` centre vs dominant
  coefficient at `S`; `W` point vs coordinate; `f_t` vs
  `g_t`) — repeat of the friction footer in
  `newton_dominance_audit.md`, i.e. by Rule 0 a brief-template
  defect, not an agent error. Rule: Coleman brief template
  carries a symbol table (model, centre, parameter, each
  coefficient's series) copied verbatim into every Coleman
  brief; drafts that introduce a centre rename its
  coefficients (`b0` at `S`, `c0` at `x0`) on first use.
  Expected effect: no re-derivation to check which series a
  valuation belongs to; repeat-footer count for this class
  goes to zero or the template is revised again.

## 2. Trouble entries — height-bound sweep (t=20, t=21)

Context (Jason 11:37 PST, arithmetic spot-checked): Branch A
constant `202/100` gives `y <= 1.7e6` at t=20, `y <= 1.3e4`
at t=21 (`spectral_branchA_p3_audit.md` §4–5; exact-constant
versions `3.3e5` / `4.2e3`). With `y = 0 mod 12` plus the
`q = 2 mod 3` sieve (`q=5` forces `y = 0 mod 60`; `q=11`
leaves `y = 0,1 mod 11`): t=20 candidates
`~1.7e6/60 * 2/11 ~ 5,151`; t=21 `~1.3e4/12 ~ 1,083`. This
bypasses C70 ECM (t=20) and degree-41 bnfinit (t=21) *if*
the bound and sieve are landed as checked artefacts. Trouble
is in the landing, not the idea:

- 2026-12-19: height bounds quoted rounded (`1.7e6`,
  `1.3e4`) in chat/audit prose while a sweep needs an exact
  integer ceiling with provenance (which constant, `202/100`
  vs exact `~1.79`, which slice hypotheses `4|y, y>2000,
  y%12=0`, log base/rounding direction). Sweeping to a
  rounded bound risks an off-by-slice gap at the top end
  that no amount of candidate checking repairs. Rule: any
  height bound destined for a finite sweep is exported as
  exact integer `Ymax` + constant used + slice hypotheses +
  the corollary statement it will be checked as, in the same
  draft that proposes the sweep; rounded bounds are labelled
  "budgeting only, not sweep-ready". Expected effect: sweep
  completeness is auditable from one line; no silent gap
  between spectral corollary and sweep range (including the
  `y <= 2000` assembly side, which the sweep does not cover).
- 2026-12-19: sieve restrictions (`q=5 => y=0 mod 60`,
  `q=11 => y=0,1 mod 11`) arrived as chat arithmetic; the
  underlying `q = 2 mod 3` lemma (which primes, which
  congruence on `y`, proof source in repo or new) is not yet
  pinned to a checked statement, and candidate counts
  (~5,151 / ~1,083) depend on it. Rule: sweep briefs name
  the sieve lemma by file:line or assign its proof as step 1,
  state each prime's surviving residue set explicitly, and
  recompute the candidate count from the exact `Ymax` and
  residue sets (not from rounded densities) before the sweep
  runs. Expected effect: count quoted to Jason is the count
  actually checked; a wrong residue set is caught by the
  lemma statement, not by a missing solution.
- 2026-12-19: "fast direct sweep" is fast in Python but the
  deliverable is a checked Lean artefact: ~5k candidates at
  t=20 with `R_40(y)`-scale integers is a `decide`/certificate
  cost question (cf. H4 packaging: 1411 decides already over
  budget), and the certificate shape (per-candidate
  non-square witness prime vs interval/residue covering) was
  not stated. Rule: finite-sweep proposals state the Lean
  consumption shape and a measured per-candidate cost on a
  10-candidate sample before the full sweep is queued;
  Python-only sweeps are labelled exploratory until the
  certificate shape is fixed. Expected effect: no completed
  sweep that cannot be landed; check-time budget known
  before the CAS/Lean slot is spent.
- 2026-12-19: bypassing C70/degree-41 via sweep changes
  queue priority (ECM slot, t=21 pipeline) but STATUS/plan
  still carry the old blockers as load-bearing. Rule: when a
  bypass is adopted, the same turn demotes the bypassed
  blocker in STATUS/plan to "fallback if sweep fails" with
  the sweep's exact gate (`Ymax` corollary checked + sieve
  lemma checked + certificate checked); blockers are never
  deleted on a proposal, only on the checked artefact.
  Expected effect: queue reflects reality without overstating
  closure — t=20/t=21 stay open until the sweep lands green.

## 3. Rules to add to brief templates (condensed)

1. Coleman headline block: centre, parameter, row
   normalisation, symbol table; "surviving zero" headlines
   name the limit point or say unidentified.
2. Failed strict gate at equality = inconclusive, not zero
   evidence; refinement briefs pre-state
   `min v3(c0) - k` signatures and a two-level stop check
   (distance to known points).
3. Sweep-ready height bound = exact `Ymax` + constant +
   slice hypotheses + corollary statement; rounded =
   budgeting only.
4. Sweep briefs: sieve lemma file:line, explicit residue
   sets, candidate count recomputed from exact inputs,
   Lean certificate shape + sampled per-candidate cost
   before queueing.
5. Bypass adoption demotes (never deletes) the bypassed
   blocker in STATUS/plan same turn, gated on the checked
   artefact.

## Friction footer

- Slowed by: reconciling two probes whose headlines conflicted
  while their tables agreed — required reconstructing the
  centre/parameter conversion (`m = v3(2x0+1)`, row index
  shift 1-based vs 0-based) from methods sections, since
  neither headline block carried it. Sweep counts had to be
  re-derived from rounded bounds; exact `Ymax` values are in
  the spectral audit's §4–5 prose, not in a sweep-ready line.
- Guessed: nothing load-bearing. Row correspondence in §0 is
  inferred from exact valuation matches at three centres
  (including the row-4 cubic exception), not from shared row
  coefficients — main agent should confirm coefficient-level
  identity when the unit-`b0` row is exported. Sieve lemma
  provenance (`q = 2 mod 3`) not located in repo this pass;
  flagged as step 1 rather than assumed.
- Rule that would help: the headline-block rule (§3.1) —
  centre/parameter/rows in every Coleman headline would have
  made §0 a one-line diff instead of a reconstruction, and
  the exact-`Ymax` rule (§3.3) would make sweep proposals
  checkable on arrival.
