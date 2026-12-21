# Defaults launch — H2 (2026-12-21)

**Authorization:** Jason, 2026-12-21 08:15 PST: "Defaults go,
remember your rules tho" — adopting the default line from
`drafts/finish_decisions.md`:
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`.
This sheet records the launch; it runs nothing itself. No Lean,
git, or heavy CAS was run to write it. "Defaults go" is **not**
approval to commit, push, or submit: nothing is
committed/pushed/submitted without Jason's fresh approval for
that action, and R3 (item 5) is explicitly held.

State carried in, labels whole: H2 open, ~81% unconditional /
~55% LTS-submittable (judgement, not measurement). Selmer all
done; cond2 production t5/t6/t8/C19/t10–t14 (GRH-conditional
where applicable, Stage-1 not true-annihilator); δ_unit sweep
done, δ_class unbounded past t8; t9 cond1 defect; t15–t18 cond2
open; Coleman true-annihilator assembly, φ Lean check,
assembly/pronic/small-t wiring, LTS packaging remain.

## The five picks, as launched

1. **R4b — certify diagnostic only.** t9 `MODE=diag`, cap600s,
   stage prints/heartbeat, main-held, memory-gated (item 4).
   Buys stage evidence pricing every longer certify run; pays no
   field alone and does not change any GRH label by itself.
   Launch card must state how its discipline differs from the
   earlier t9 diag expiry @600s, or the slot is not spent.
   R4d (t10 quotient) stays held until R4b reports; R4c/e
   (longer t9 / C13 rerun) not authorized. Timeout = recorded
   as a timeout, field stays GRH-labelled, cap never
   auto-escalates and is never extended in-slot.
2. **R6 — defer.** GRH-conditional fallback timing is not
   decided now. Revisit trigger: δ routes exhausted, or an R3
   spend is proposed — whichever first. Until then no
   conditional-statement reduction is prepared as if chosen,
   and no H2/H3 leaf is described as discharged by a
   GRH-conditional proof.
3. **t15 B+C, cap1800 held.** B: worst-reps diag (reps 16,32;
   N=6200; cap1800; export discarded — a subset export must not
   wear the mod-4 constancy label and yields no cond2 row).
   C: structural C1 dedup audit in parallel (swarm lane, no
   heavy CAS); no driver patch until the audit proves C1 sound.
   A / A′ full-tree runs and any cap above 1800 are **not**
   authorized by defaults. Still owed, not set by "defaults
   go": the **N ceiling** above which t15 halving is abandoned
   for a backup route. Main must get Jason's ceiling (or record
   his explicit waiver) before B returns — it must not be
   invented in-slot or set after seeing B's Lmax.
4. **Memory gate B+D.** B: heavy CAS launches only at
   MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB measured at
   the launch minute and logged, with heartbeat/trap/peak-RSS
   recorded; existing caps unchanged (R4b cap600, t15 cap1800).
   The old 2.5 GiB gate is retired by this pick, not silently
   bypassed: every launch log names gate B and the two readings.
   A launch-minute reading below either threshold = do not
   launch, record and wait for a deflation window; thresholds
   are never lowered in-slot to make a launch fit. D: platform
   RAM/balloon ask pursued in parallel, outside the repo; it
   does not block B-gated work and B-gated work does not wait
   for it. Peak-RSS from the first B-gated runs reprices the
   gate for later slots — reported, not self-applied.
5. **Hold R3.** Last reduction slot unspent; leaves H1–H4 kept
   as stated. LTS packaging prep (imports, header/credits, pin
   check prep, lint) may continue; no submission, and no
   finish pass that presumes the spend. Override requires
   Jason's explicit `5:spend-R3`, plus the item-2 pick if
   GRH-conditional disclosure is intended.

## Launch order (serial heavy lane)

One heavy CAS job at a time, main-held, in this order unless a
RESULT changes the pricing and main re-sequences on the record:

1. R4b t9 diag (cap600) — cheapest information first.
2. t15 B worst-reps diag (cap1800) — after the N-ceiling
   question is put to Jason; C1 audit runs in the swarm lane
   alongside either slot.
3. Whatever R4b / B / C1 price next, re-queued explicitly —
   no successor slot is pre-authorized by this sheet beyond
   items 1–5 above.

Swarm lane (parallel, disjoint file scopes, 10 agents):
C1 dedup audit, Coleman true-annihilator prep, t16–t18 cond2
prep, assembly/pronic/small-t prep, LTS packaging prep, docs
fold-ins. Agents do not run Lean checks or heavy CAS.

## Rules in force (Jason: "remember your rules tho")

- Swarm coding/research/everything besides Lean checks with
  10 agents, disjoint scopes; **Lean checks serialized, one at
  a time, main agent only**; one heavy CAS job at a time.
- Update all relevant .md files (STATUS/plan/README/
  OBLIGATIONS/agents.md) on material changes, same turn as the
  RESULT that causes them; one live sheet per topic, superseded
  in place, no stale-sheet stacking.
- agents.md self-improving loop: observe friction → log trouble
  with evidence → smallest fixing/speeding rule → apply in next
  briefs → measure → keep/revise/prune. Every swarm report ends
  with a friction footer.
- Lean: import only what is needed from Mathlib, never
  wholesale.
- Caps and gates recorded pre-launch, never extended or lowered
  in-slot; no auto-rerun; a timeout is recorded as a timeout,
  never upgraded to a failure of the mathematics.
- Labels ride every number: GRH-conditional, Stage-1 /
  not-true-annihilator, kerDimUpper vs kerDim, δ route +
  2-tower-finiteness caveat in the same sentence as any δ/GS
  claim. RESULT lines carry s, kerSigmaDim, rankSigma,
  sigmaD0_nonzero, cond2 tag alongside cond1.
- Acceptance is the bundle — RESULT + JSON/export + verifier
  PASS in the same slot — never a RESULT line alone.
- Focus all efforts on closing H2; peripheral work only if it
  unblocks closure. No Magma-dependent routes (no licence).
- Nothing committed, pushed, or submitted without Jason's
  approval for that specific action. Defaults authorize the
  five picks above and nothing else.

## Acceptance / reporting

- Each heavy slot reports: gate-B readings, cap, RESULT/EXIT,
  verifier outcome, peak RSS, and what it reprices — same turn,
  folded into STATUS/plan/README/OBLIGATIONS as applicable.
- R4b success = stage evidence that prices (or kills) longer
  certify runs; it is not a δ_class bound and must not be
  quoted as one.
- t15 B success = measured Lmax pricing prod exactly; C1
  success = soundness verdict with the wall saving measured,
  not assumed. Neither is a t15 cond2 claim.
- Any slot that cannot launch under gate B, or hits its cap,
  is reported as blocked/timed-out with the next priced option
  — work does not silently stop and caps do not silently grow.

## Friction footer

- Slowed by: "defaults go" adopts five picks but leaves one
  sub-decision the source sheet explicitly owed — the t15
  N ceiling. Recording it as still-owed (rather than inventing
  a number or blocking B outright) is the only reading that
  neither exceeds the authorization nor stalls the launch.
- Guessed: launch order R4b before t15 B (cheapest information
  first, both under gate B); the source sheet prices the picks
  but does not sequence the serial heavy lane. Main may
  re-sequence on the record if a RESULT reprices it.
- Rule that would help: a defaults line should be complete —
  every sub-decision a pick owes (ceilings, thresholds, order)
  either carries its own default or is named in the reply token
  as still-owed, so "defaults go" never needs interpretation
  at launch time.
