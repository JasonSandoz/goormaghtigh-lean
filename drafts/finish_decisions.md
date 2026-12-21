# Finish decisions — H2 close-out picks (2026-12-21, swarm 10/10)

**Purpose:** one reply surface for every fork that blocks finishing
H2. Nothing here launches a run, changes a gate, or spends a cap;
main records Jason's picks (or explicit "defaults go") before any
launch card is amended. No commit/push/submit beyond Jason's
2026-12-21 commit-all instruction without fresh approval.

State in one line: H2 open, ~81% unconditional / ~55%
LTS-submittable (judgement). Selmer all done, cond2 production
landed t5/t6/t8/C19/t10–t14 (GRH labels where applicable),
δ_unit sweep done; remaining Coleman true-annihilator assembly,
δ_class, t9 cond1 defect, t15–t18 cond2, φ Lean check,
assembly/pronic/small-t wiring, LTS packaging.

**One-line default reply:** `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`
— or just `defaults go`. Any single item can be overridden alone.

## 1. Certify / δ_class spend (R4)

δ_class is unbounded past t8; GRH labels stand field-by-field.
Success cliff sits well below t9, so each option buys a chance or
information, not an expectation. Source:
`drafts/jason_decisions_brief.md` §1,
`drafts/delta_class_alternatives_after_routeA.md` §R4.

| Pick | Price | Buys | Risk |
|---|---|---|---|
| R4a nothing | 0 | Standing position | δ_class frozen; GRH surface unchanged |
| **R4b ★** t9 `MODE=diag`, cap600s, stage prints/heartbeat, main-held, mem-gated | 10 min serial slot | Stage evidence pricing every longer run | Pays no field alone; only worth it if launch card states how discipline differs from the earlier t9 diag expiry @600s |
| R4d t10 quotient, cap900s | 15 min serial slot | Quotient=1 ⇒ δ_class=0 at t10, feeds σ | Needs explicit waiver/reorder of "t9 diagnostic first"; success unlikely on cliff evidence |
| R4c/e longer t9 / C13 rerun | 1–2+ machine-hours | Chance at δ=0 outright | Not recommended: no stage evidence; C13 already burned 3600s×2 under pre-registered no-rerun |

Default: **R4b only**, hold R4d until R4b reports. Timeout =
recorded, field stays GRH-labelled, never auto-escalates cap.

## 2. R6 GRH-conditional fallback timing

If δ_class lands nowhere, fallback ships H2 GRH-conditional with
hypothesis named in statement/leaf. LTS R3 leaves H2/H3 are
unconditional, so a conditional proof does not discharge them:
(a) hold R3, (b) spend R3 with GRH provenance disclosed,
(c) conditional-statement reduction if LTS rules allow.

Default: **defer pick until just before any R3 spend; hold R3
until then.** Trigger to revisit: δ routes exhausted, or R3 spend
proposed — whichever first. Deciding now only anchors early while
R1–R4 δ routes are live and fields keep shrinking the surface.

## 3. t15 cond2 fork

Measured: full-tree diag N=3460 cap1800 EXIT:4, rep32 depth1
hidden loss 4024 > budget 3392; plausible Lmax ≈5040–5829
(judgement transfer). No N covers that range and fits cap1800
full-tree. Labels: GRH-conditional, cond1=1, s=5, not true-Ann,
no t15 cond2 claim. Source: `drafts/t15_decision_brief.md`.

| Pick | Price | Buys | Risk |
|---|---|---|---|
| **B+C ★** worst-reps diag (16,32; N=6200; cap1800; export discarded) + structural C1 dedup audit in parallel | ~880–1900s + swarm time | Measured Lmax pricing prod exactly; C1 (~36% wall saving if sound) is only route fitting full tree in cap1800 | No cond2 row from B; subset export must not wear mod-4 constancy label; C1 needs soundness audit before driver patch |
| A full tree N=5190 cap1800 | ~1750–2400s vs cap | Lmax if finishes | <50% (judgement); prod needs second cap decision |
| A′ full tree N≥5900 + cap 2700–3600s | wall ~2130–3080s, prod likely same | One-shot diag+prod | Explicit machine commitment, recorded pre-launch |
| D park t15 | slot elsewhere | Progress on other lanes | t15 open; t16–t18 anchors stale until repriced |

Default: **B+C, hold cap1800, defer A.** Also owed with the pick:
an **N ceiling** above which t15 halving is abandoned for a
backup route — set before B returns, not after. Reply e.g.
`3:B+C ceiling=7000`.

## 4. Memory gate

Measured: balloon holds ~6.14 GiB of 8.19 GB; effective RAM
≈1.75 GB; MemAvailable normal 300–480 MiB, deflation windows to
~1.9 GiB, **never ≥2.5 GiB**. Keeping the 2.5 GiB C13 GS gate is
indefinite deferral of control retry3 → C13 GS (first δ_class
bound attempt), not caution with an ETA.
Source: `drafts/mem_gate_decision_brief.md`.

| Pick | Gate | Unblocks | Risk |
|---|---|---|---|
| A keep 2.5 GiB | unchanged | Nothing known | Zero OOM risk; δ_class/GRH frozen |
| **B ★** ≥1024 MiB + SwapFree ≥512 MiB at launch minute, logged; heartbeat/trap/peak-RSS; cap600 unchanged | Inside observed window band | Retry3 → C13 GS on first deflation window | Threshold from avail distribution, not measured peak RSS; ≳1 GiB resident run can still OOM — bounded to one slot, RSS log reprices gate |
| C ≥450 MiB + SwapFree ≥512 MiB | Launchable ~now | Retry3 + GS immediately | Within noise of undecided death band; second death teaches little. Not recommended |
| D platform RAM/balloon ask | Outside repo | Potentially everything | Unknown lead time; ask in parallel regardless |

Default: **B+D** (run under B, pursue D in parallel).

## 5. R3 / LTS spend

R3 is the last reduction slot; leaves H1–H4 kept as stated
(shrink rejected). Finish pass (imports 16→10, header/credits,
v4.34.1→v4.33.1 pin check, axiom scratch, byte lint) is prepared
but spending the slot is Jason's call, and §2 says hold until
δ evidence / GRH-fallback timing resolves.

Default: **hold R3**; packaging prep continues, no submission.
Override only with explicit `5:spend-R3` (plus §2 pick if
GRH-conditional disclosure is intended).

## Guardrails under every pick

Caps/gates recorded pre-launch, never extended in-slot; no
auto-rerun; one heavy CAS at a time; Lean checks serialized,
main only; GRH / Stage-1 / not-true-Ann labels ride every
number; δ/GS claims carry route + 2-tower-finiteness caveat in
the same sentence; timeouts recorded as timeouts, never upgraded
to failures of the mathematics.

## Reply box

1. [ ] Certify: R4a / **R4b★** / R4d (waiver) / R4b+R4d
2. [ ] R6 timing: **defer to pre-R3★** / decide now (a/b/c)
3. [ ] t15: **B+C★** / A / A′ / D; N ceiling: ____
4. [ ] Mem gate: A / **B★** / C / D / **B+D★**
5. [ ] R3: **hold★** / spend-R3

## Friction footer

- Slowed by: decision material already existed across
  `jason_decisions_brief.md`, `t15_decision_brief.md`, and
  `mem_gate_decision_brief.md` (~900+ lines for t15 alone) with
  overlapping vocabularies; this sheet is a join + R3 item, not
  new analysis, and had to reconcile defaults stated three ways.
- Guessed: nothing load-bearing; prices/labels inherited from
  cited sheets, measured vs judgement kept distinct. The
  `defaults go` token and item 5 are this sheet's synthesis —
  sources price R3 hold/spend but set no single reply token.
- Rule that would help: every fork sheet ends with a ≤15-line
  decision box (options, price, default, reply token) so a
  consolidated finish sheet is a copy, not a re-derivation; any
  gate never observed passable is flagged as a Jason decision
  within one swarm, not carried as routine deferral.
