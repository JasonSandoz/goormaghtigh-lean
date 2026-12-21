# H2 finish status — 2026-12-21 08:15 PST

Head: `d273821` (pushed 2026-12-21, 644 files). H2 **OPEN**.
Estimate (judgement, not measurement): ~81% unconditional in-repo /
~55% LTS-submittable.

## Jason decision 08:15 PST: defaults go, remember your rules

Defaults authorised:
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`

1. **R4b** — t9 certify diagnostic only; hold longer certify (R4d).
   No silent cap extension; expiry = record, not extend.
2. **R6 defer** — GRH-conditional fallback deferred to pre-R3.
3. **t15 B+C** — worst-reps diag + C1 audit, hold cap 1800.
4. **Mem gate B+D** — ≥1024 MiB MemAvailable + SwapFree ≥512 MiB,
   platform ask in parallel.
5. **Hold R3** — last LTS reduction slot unspent.

## Rules in force (agents.md)

- Swarm coding/research/everything besides Lean checks, 10 agents,
  disjoint file scopes; Lean checks serialized, one at a time,
  main agent only; one heavy CAS job at a time.
- Update all relevant .md files (STATUS/plan/README/OBLIGATIONS/
  agents.md) on material changes, same turn.
- agents.md self-improving loop: observe friction → log trouble →
  smallest fixing/speeding rule → apply in next briefs → measure →
  keep/revise/prune. Friction footer in every swarm report.
- Lean: import only what is needed from Mathlib, never wholesale.
- Never stop: always have a subagent doing something; launch next
  swarm on integration. Focus all efforts on closing H2.
- Nothing pushed/submitted without Jason approval for that action
  (the d273821 push was approved; no blanket licence).
- No Magma licence — Magma-dependent routes pruned.
- Do not silently extend computation caps or take forks that are
  Jason's decisions; price options and ask. Defaults above are
  the decisions taken; anything beyond them needs a new ask.

## Done

- Spectral tail unconditional t≤22 / t≤21; t=22 eliminated;
  t=20/21 height + finite cert, closed modulo assembly wiring
  (dispatch landed, `curve_A ≤19`).
- All Selmer matrices computed, kerDim under threshold
  (Branch B C7=1, C13=2, C19=6; Branch A t6=3, t8=3, t9=4,
  t10=2, t11=4, t12=7, t14=6, t15=5, t16=3, t17=5, t18=11).
  Unconditional curves: C7, t6, t8 (bnfcertify=1); rest
  GRH-conditional. t4/t5 also unconditional per later sheets.
- Stoll σ cond1=1 except t9 (cond1=0, kerSigmaDim=1, blocks
  halving); cond2 production landed t5/t6/t8/C19/t10–t14,
  C7/t4 vacuous; cond2 bridge 69 theorems, Lean check PASSED
  (axioms check for 69-thm version failed/uncounted).
- δ_unit sweep done, dunit_hi=0 for C13/C19/t9–t18; GRH removal
  turns on δ_class ≤ slack alone (tightest slacks t9/t12 = 2).
- Slot V passed C13 (rankV=32/kerVdim=13), C7 (11/7),
  C19 (33/19); C13 Slot GS undecided (EXIT:124 at cap600).
- φ t10 per-row split emitted, --check PASS, Lean-unchecked
  (earlier shape OOM-killed EXIT:-9; do not retry same shape).
- t8 Coleman finite layer emitted and checked; full promotion
  not started.

## Left to finish H2

- Coleman true-annihilator assembly (P₀ gate is α₀-unit /
  c_e Newton polygon; j0 criterion insufficient). Stage-1
  exports only; promotions/true-Ann/Coleman-closed = 0.
- δ_class via R2 (gated), R4 (R4b diag authorised), R6 (deferred).
  Route A dead at every t; immunity R3 dead; R1/R5 killed.
- t9 cond1 defect — paircheck memory-blocked (mem gate B+D now
  authorised).
- t15/t16/t17/t18 cond2 (t15 B+C authorised; t16/t17 iso-gated;
  t18 s=11 last).
- φ t10 Lean check (serialized, main only, mem pre-flight).
- C19 ortho_mod_ok=false re-export.
- Lean assembly / pronic / small-t wiring (BHV false as
  quantified, Q≠0 repair owed; pronic 134 = 38+88+8).
- LTS packaging (theory fields B1/B2/C1/C2 blockers; R3 held,
  keep H1–H4).

## Finish sheets (this swarm)

`finish_coleman.md`, `finish_delta.md`, `finish_t9.md`,
`finish_t15_t18.md`, `finish_phi.md`, `finish_assembly.md`,
`finish_pronic.md`, `finish_smallt.md`, `finish_lts.md`,
`finish_decisions.md` — one live sheet per topic, superseded
in place; STATUS.md body lags, trust drafts logs/status sheets
and latest daily memory over it.

## Friction footer

- Trouble: decision material scattered across three briefs with
  overlapping vocabularies; status sheets stack and lag RESULT
  lines; caps/forks risk silent extension under "don't stop".
- Rule: every fork sheet ends with ≤15-line decision box with
  one-line default reply; one live status/finish sheet per topic
  superseded in place; defaults authorised are quoted verbatim
  in the live status sheet same turn, and anything beyond them
  is a new Jason decision, never an in-slot extension.
- Expected effect: defaults launch without re-litigating forks;
  no cap, slot, or push moves without a named approval.
