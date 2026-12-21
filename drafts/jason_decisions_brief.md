# Jason decisions brief — four priced forks, defaults marked (swarm68 9/10, 2026-12-20)

**No decision is taken here and nothing is authorised to run.**
Each item: default recommendation (override freely), price, what it
buys, risk. Reply with the four picks, e.g. `1:R4b 2:defer 3:B+C 4:B`.
No commit/push/submit without your approval. Detail sheets cited;
this page is the join, not a replacement.

## 1. Certify spend: R4b (t9 diagnostic) / R4d (t10 quotient)

Source: `drafts/delta_class_alternatives_after_routeA.md` §R4.
Context: δ_class unbounded past t8; GRH labels stand field-by-field;
success cliff ~4.7 log₁₀ units below t9, so every option below buys
a chance or information, not an expectation. Default until you pick
is **R4a: do nothing, cost 0** — standing position, not a stall.

| Option | Price | Buys | Risk / note |
|---|---|---|---|
| **R4b ★ default ask** — t9 `MODE=diag`, cap 600s, stage prints/heartbeat, main-held, mem-gated, fresh log | 10 min serial heavy slot | Stage evidence: which stage eats the cap, or that 600s yields no stage output (⇒ longer blind runs buy nothing observable). Prices every longer run honestly | Pays no field alone (t9 slack B=2, σ repair owed regardless). t9 diag already expired once @600s — **only worth repeating if stage-print/heartbeat discipline differs from that run, stated in the launch card** |
| R4d — t10 quotient, cap 900s (full expired @900s; quotient never attempted; B=5, smallest s≥3 field) | 15 min serial heavy slot | Quotient=1 ⇒ δ_class=0 at t10, the only outcome class that also feeds σ; cheapest δ_class=0 test in queue | Needs you to **waive/reorder** the standing "t9 diagnostic before production fields" rule, in the same decision. Cliff evidence says success unlikely |
| R4c/R4e — longer t9 (3600–7200s) / C13 rerun | 1–2+ machine-hours, slot blocked throughout | Chance at δ=0 outright | **Not recommended now**: no stage evidence yet; C13 already burned 3600s×2 under a pre-registered no-rerun, ~20 log₁₀ units past the cliff |

**Default: approve R4b only (with the differing-discipline
condition); hold R4d until R4b reports.** A timeout is recorded,
the field stays GRH-labelled, and never auto-escalates to a bigger cap.

## 2. R6 GRH-conditional fallback — timing, not substance

Source: same sheet §R6; `drafts/grh_removal_plan.md` §6.
If δ_class lands nowhere, fallback = H2 shipped GRH-conditional,
hypothesis named in statement/leaf, per-field labels shrinking
only as fields close. LTS R3 leaves H2/H3 are unconditional, so a
conditional proof does not discharge them; options are (a) hold R3
until GRH removal lands, (b) spend R3 with GRH provenance disclosed
in the header, (c) conditional-statement reduction if LTS rules allow.

**Default: defer the R6 pick until just before any R3 spend, and
hold R3 until then.** R3 is the last slot, so the decision must
precede spending it — but nothing is gained by deciding now while
R1–R4 δ routes (incl. item 1 above) are still live, and every field
closed meanwhile shrinks the conditional surface to named fields.
Deciding early only risks anchoring on (b)/(c) before the δ
evidence is in. Trigger to revisit: δ routes exhausted, or R3
spend proposed — whichever first.

## 3. t15 cond2 fork

Source: `drafts/t15_decision_brief.md`, `drafts/t15_exit4_fork.md`.
Measured: full-tree diag N=3460, cap1800, EXIT:4 at 409.6s, rep32
depth1 hidden loss 4024 > budget 3392; plausible Lmax ≈5040–5829
(judgement transfer). No N both covers that range and fits cap1800
for a full 8-rep × 2-tree run. Labels: GRH-conditional, cond1=1,
s=kerDim=5, Stage-1/halving, not true-Ann, no t15 cond2 claim.

| Option | Price | Buys | Risk |
|---|---|---|---|
| **B+C ★ default** — worst-reps diag (reps 16,32 only, N=6200, cap1800, export discarded, no claim) + structural desk audit in parallel (C1 class-dedup, ~36% wall saving if sound) | ~880–1900s, mostly inside cap; audit is swarm time | Measured Lmax → prices full-tree/prod cap decision exactly; C1 is the only route making the full tree fit cap1800 without a raise | No cond2 row from B; subset export must not wear a mod-4 constancy label; C1 needs soundness audit before any driver patch (new pins + toy/calib, t15+ only) |
| A — full tree N=5190, cap1800 | ~1750–2400s wall vs cap | Lmax if it finishes | <50% success (judgement); worst-of-both; prod then needs a second cap decision |
| A′ — full tree N≥5900 + cap raise 2700–3600s | wall ~2130–3080s, prod likely same again | One-shot diag+prod path | Explicit machine commitment; raise recorded pre-launch, never in-slot |
| D — park t15 | slot to t16–t18 reprice / other lane | Progress elsewhere | t15 stays open; t16–t18 anchors stale until repriced |

**Default: B+C, hold cap1800, defer A.** Also owed whenever you
pick: an N ceiling above which t15 halving is abandoned for a
backup route — decide before B returns, not after.

## 4. Memory gate variant B

Source: `drafts/mem_gate_decision_brief.md`,
`drafts/mem_pressure_audit.md`. Measured: virtio balloon holds
6.14 GiB of 8.19 GB MemTotal; effective guest RAM ≈1.75 GB;
MemAvailable normal band 300–480 MiB, deflation windows to
~1.9 GiB, **never** ≥2.5 GiB. The current 2.5 GiB C13 GS gate is
unreachable by any repo-side action — keeping it is indefinite
deferral of control retry3 → C13 GS (first δ_class bound attempt),
not caution with an ETA. Blocked behind it: C7 control retry3
(prerequisite for any GS_MODE=c13), C13 GS rerun (cap600), and
practically W1 Lean windows (own 300 MiB gate).

| Option | Gate | Unblocks | Risk |
|---|---|---|---|
| **B ★ default** | MemAvailable ≥1024 MiB **and** SwapFree ≥512 MiB at launch minute, logged in START; heartbeat + trap + peak-RSS recording; parisize/cap600/one-heavy-CAS unchanged | Retry3 → C13 GS on first deflation window (1024 MiB is inside the observed 1843/1957 MiB window band); failure, if any, is decidable and priced | 1024 MiB is ~3× the death band but set from the avail distribution, **not** measured peak RSS (that number does not exist); a ≳1 GiB resident `nfhilbert` can still OOM — bounded to one slot, and RSS log then re-prices the gate with evidence |
| A — keep 2.5 GiB | unchanged | Nothing on any known timescale | Zero added OOM risk; δ_class/GRH labels frozen indefinitely |
| C — ≥450 MiB + SwapFree ≥512 MiB | launchable ~now | Retry3 + C13 GS immediately | Within noise of the undecided `unknown(parent-end\|OOM)` death conditions; a second death teaches little. Not recommended |
| D — platform RAM/balloon change | ask platform | Potentially everything, incl. future certify/Coleman slots | Unknown lead time, outside repo control; worth asking **in parallel** regardless (reply `B+D`) |

**Default: B (plus D as a parallel platform ask).** Launch cards
already carry variant B as three marked assignment lines
(`GATE_MI=1024; SWAP_REQ_MI=512`), Jason-approved only — nothing
changes until you say so.

## Reply box

1. [ ] Certify: R4a (nothing) / **R4b★** / R4d (waiver) / R4b+R4d
2. [ ] R6 timing: **defer to pre-R3★** / decide now: hold R3 / spend R3 disclosed / conditional reduction
3. [ ] t15: **B+C★** / A / A′ (cap raise) / D park; N ceiling: ____
4. [ ] Mem gate: A / **B★** / C / D / **B+D★**

Guardrails under every pick: caps/gates recorded pre-launch, never
extended in-slot; no auto-rerun; GRH/Stage-1/not-true-Ann labels
ride every number; δ/GS claims carry route + 2-tower-finiteness
caveat in the same sentence where applicable.

## Friction footer

- Slowed by: four decision sheets (~900+ lines for t15 alone,
  mem brief, delta sheet) with overlapping recommendations and no
  single reply surface; this page had to reconcile defaults that
  were each stated in different vocabularies (R4a-default vs
  R4b-ask, B+C, variant B).
- Guessed: nothing load-bearing; all prices/labels inherited from
  the cited sheets, measured vs judgement kept distinct. R6
  "defer" default is this brief's synthesis — sources price the
  options and set the pre-R3 deadline but do not themselves
  recommend deferring.
- Rule that would help: every fork/decision sheet ends with a
  ≤15-line decision box (options, price, default, reply token) so
  a consolidated brief is a copy, not a re-derivation; and any
  gate never observed passable is flagged as a Jason decision
  within one swarm, not carried as a routine deferral.
