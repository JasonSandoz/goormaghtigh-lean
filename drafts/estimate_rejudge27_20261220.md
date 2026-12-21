# H2 estimate re-judge 27 — 2026-12-20 (swarm62 10/10)

Scope: this file only. No Lean, no git, no CAS run for this
note; nothing committed/pushed/submitted. **Judgement
estimate, not a result.** H2 remains **open**. Prior:
`drafts/estimate_rejudge26_20261220.md` at **~85%
unconditional (79–88%) / ~57% LTS-submittable (52–61%)**,
scored ~84.5/~57.0.

## New since rejudge26

Verbatim live-status heading (`drafts/status_2217.md`,
swarm62 fold):

> # Status 2026-12-20 07:58 PST (swarm62) — H2 open; φ retry2 EMITTED drafts/h2_phi_t10_bridge.lean 21247B 600 lines sha256 9d857cb2… EXIT:0, --check byte-identical EXIT:0, Lean gate FAIL MemAvailable ~209MiB <300Mi so serialized Lean check deferred, zero checked bytes yet (emitted≠checked, no φ/t10/δ_class/GRH claim moves); δ_class still unbounded everywhere, any eventual GS bound conditional on unproved 2-tower finiteness in the same sentence; estimate unchanged ~85%/~57% (rejudge26, judgement); GRH labels unchanged

Items priced below: (1) **φ t10 emit + `--check` after two
REFUSEs**; (2) **2.5 GiB mem gate proved unreachable
repo-side, Jason pick owed**; (3) **swarm58–61
design/decision sheets** (§3). The heading's "estimate
unchanged" is rejudge26 carried forward, not this note's
verdict. No δ_class bound landed; no GRH label moves;
δ_class still unbounded at all eleven GRH-conditional
curves, any eventual GS bound conditional on unproved
2-tower finiteness in the same sentence.

## Headline (judgement)

- **~84% unconditional** (range 78–88%), scored ~84.25 —
  **−0.25 scored** on rejudge26.
- **~57% LTS-submittable** (range 52–61%), scored ~56.75 —
  headline held, **−0.25 scored**.

Breakdown: φ emit/`--check` **+0.25/0**; mem gate
unreachable + critical path frozen pending Jason's pick
**−0.5/−0.25**; swarm58–61 designs **0/0**. Range low end
79→78: a Jason-gated infrastructure fork now sits in front
of the δ_class critical path, widening the downside tail
without moving the top (no math got worse). Scored ledger
vs the rejudge12 baseline (82.5/55.0) is now +1.75/+1.75.
This is deliberately not "unchanged": an emitted-but-
unchecked φ bridge and a proved-unreachable gate are not
equal and opposite, and copying the heading's carried
number would hide the fork.

## 1. φ emit/check after two refusals: +0.25/0

What landed, exactly, in order. First run REFUSE
(`drafts/gen_phi_t10_20261220.log`): `REFUSE row 0: p=5
divides a coefficient denominator (out file untouched:
sha256 before=None after=None)` — a false refusal, not
data: the assert read `p % den != 0` ("den ∤ p", the
converse of its message), and with denominators ⊆ {1,2},
`p % 1 == 0` refuses every first row, so the emit path was
unreachable as written. Retry1 REFUSE
(`drafts/gen_phi_t10_retry1_20261220.log`): `h degrees
[2, 2, 1, 1, 17, 3, 1, 2, 2, 1] != expected [2, 2, 1, 1,
17, 3, 2, 2, 2, 1]`, out again untouched — the registry's
expected-degree list was wrong at two positions against
the pinned rows. Retry2 EMITTED
(`drafts/gen_phi_t10_retry2_20261220.log`):
`drafts/h2_phi_t10_bridge.lean`, 21247 bytes, 600 lines,
sha256 `9d857cb2…`, 15 theorems incl. `ker_trivial` /
`ker_trivial_rows` in the N·M combo orientation and
`rows_ok` by `decide +kernel` as *stated*; `--check`
(`drafts/gen_phi_t10_check_20261220.log`) byte-identical,
same sha256. The generator as run also carries the
swarm59 audit fixes (monicPoly normalisation in gcdFuel;
ker_trivial wrong-side correction), now emitted rather
than merely designed.

Why +0.25, and why no more: this retires generator-
reachability and reproducibility risk on the φ
transcription debt (cap 5) — refuse-to-emit worked in the
safe direction twice (nothing emitted, nothing false-
passed, logs preserved), the fixes were one-line /
registry-only, and emit + byte-identical `--check` is the
first actual φ artifact, sized like the control/Slot-V
shape credits. But **`--check` is the generator
re-generating and byte-comparing; it is not a Lean
check.** The serialized Lean check was deferred (mem
gate FAIL, ~209 MiB < 300 MiB, §2), so the binding risk —
`decide +kernel` fuel/timing on the deg-17 row's
irreducibility gcd, the exact defect class the monicPoly
fix addresses — is still unmeasured, and the emitted
header itself says φ contributes zero submittable bytes
until the full acceptance gate passes. Emitted ≠ checked
≠ submittable; δ_unit/δ_class/GRH claims move not at all
(δ_class open at t10, slack B = 5). The two refusals cap
the credit rather than drawing a separate penalty: both
were safe-direction, but a predicate inverted against its
own message plus a wrong registry list is why no
"generator ready" credit beyond +0.25 is quotable until
Lean + axioms + mutations land. LTS +0: unchecked bytes
are not submittable bytes.

## 2. Mem gate unreachable, Jason pick owed: −0.5/−0.25

What landed, exactly: a measurement, not a decision.
`drafts/mem_pressure_audit.md` (swarm59): virtio balloon
holds 6,443,824 kB (6.14 GiB, 79% of 8.19 GB MemTotal),
effective guest RAM ≈1.75 GB, idle MemAvailable
~180–300 MiB with nothing heavy running, max ever
recorded 1957 MiB. The 2.5 GiB C13 GS gate is therefore
**unreachable by any repo-side action and has never been
observed** — it needs host balloon deflation of ≳2.3 GiB
from current state, outside our control, no ETA.
`drafts/mem_gate_decision_brief.md` (swarm60) prices
A keep 2.5 GiB (indefinite deferral) / B ≥1024 MiB +
SwapFree ≥512 MiB (recommended, band observed at
1843/1957 MiB, so wait-for-window) / C ≥450 MiB (priced,
not recommended — repeats the band where C13 GS died
cause=unknown(parent-end|OOM)) / D platform fix, B+D
recommended. **No option taken, gate not lowered, Jason
pick owed.** Blocked behind it, in order: C7 control
retry3 (re-owed after the swarm58 heartbeat edit to the
GS script, sha256 `4fd8181d…`, CONTROL_LOG_SHA re-pin
owed; prerequisite for any GS_MODE=c13), C13 GS rerun
(first δ_class slot), and in practice W1/φ Lean checks
under their own 300 MiB gate (φ already deferred at
~209 MiB).

Why −0.5/−0.25: rejudge26 priced the C13 death (−0.25)
under an implicit "gate is a wait" assumption; that
assumption is now disproved. As things stand the
δ_class critical path — the sole GRH defect — is frozen
behind a decision only Jason can take, and even the
recommended B is a wait-for-window gate with real OOM
ambiguity (no peak-RSS record exists for the nfhilbert
workload), not a launch. That is worse than one lost
slot, hence −0.5 rather than another −0.25; it is not
−1+ because the audit also *found* the viable path (B's
band has been observed, D is named, the brief makes the
pick one reply), and no mathematics got worse. LTS
−0.25 scored: Lean packaging slots (φ check, W1) queue
behind the same scarce avail, though the LTS binding
caps remain theory/Coleman. Not stacked with §1's
deferred φ Lean check — one frozen-slot cause, charged
once here. If Jason picks A (or no pick lands), this
clause re-prices down further (pre-registered §5); a B/D
pick alone earns nothing back until a slot actually runs
under it.

## 3. Swarm58–61 designs: 0/0

Design/decision/exec sheets landed since rejudge26 (by
mtime): `c13_slot_gs.gp`, `c19_sgen_valuations.gp`,
`next_slots_after_gsdeath.md`, `w1_preflight_audit.md`,
`assembly_w1_exec.md`, `mem_pressure_audit.md` (priced
§2), `phi_ker_trivial_design.md`,
`gen_phi_bridge_audit.md`, `mem_gate_decision_brief.md`
(priced §2), `t8_b_disposition_memo.md`,
`control_retry3_launch_card.md`, `phi_emit_launch_card.md`,
`next_slots_after_phirefuse.md`, plus the GS heartbeat
script edit (per-call G1a/G1b/G3 prints only, no logic/
RESULT change — but it re-owes control retry3, §2).

Priced 0/0 as a class, per the standing rule. Naming so
0 is not read as "worthless": `gen_phi_bridge_audit.md`
found the monicPoly and ker_trivial-orientation defects
*before* the Lean slot (both now emitted, §1 — credit
paid there, not twice); `control_retry3_launch_card.md`
and `phi_emit_launch_card.md` make the next gated slots
paste-and-read rather than wrapper authorship;
`t8_b_disposition_memo.md` is options-only, main pick
owed, t8 promotion still owed (armed +0.25/+0.25
unchanged); W1 preflight says do-not-launch (mem gate +
one-line Check B.5 fix owed). None discharges a cap.

## 4. Caps (why not higher), binding order

1. **δ_class unbounded everywhere; GS queue frozen
   behind the mem-gate pick.** Sole GRH defect. Control
   validated (rejudge26), C13 Route A undecided, retry3 +
   rerun both deferred (§2), finiteness hypothesis
   permanent-on-current-knowledge, budgets B = 2 at
   t9/t12, still no δ_class RESULT. Staffed paths once
   unblocked: control retry3 → C13 GS heartbeat rerun,
   C19 mirror, (1,1) at t16, Jason-gated quotient
   certify, immunity proofs.
2. **t9 rescue execution.** Unchanged (paircheck owed,
   memory gate; repair design landed, execution owed).
3. **Cond2 rollout + t15 fork.** Unchanged; fork still
   Jason's decision, default B+C cap 1800 held.
4. **Cond1 hazard (t16/t17 iso).** Unchanged.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest. B1/B2/C1/C2 + S1* (B1 design landed,
   discharge owed), t8 promotion owed (+0.25/+0.25
   armed), φ transcription now emitted-but-unchecked
   (§1, Lean + acceptance gate owed), C19 ortho
   re-export owed.

## 5. Next estimate moves (pre-registered)

Up: φ Lean check EXIT:0 + axioms clean + binding
mutations rejected **+0.25/+0.25** (the other half of
§1's shape credit, LTS side included only then); Jason
picks B/D **and** control retry3 then runs decided
shave=0 under the new gate +0.25 (refunds half of §2 —
the fork resolved *and* a slot survived it; pick alone
0); C13 GS shave=1 RESULT (δ_class ≤ 8 conditional on
unproved 2-tower finiteness, hypothesis in-sentence)
**+~0.5** (first-δ_class clause; §2's −0.5 not refunded
on top); each further curve δ_class^hi ≤ B +~0.25;
δ_class = 0 outright +~0.75; C19 Slot V expected shape
+~0.25; t8 promotion landing **+0.25/+0.25**; t15 fork
resolved + diag finite Lmax verifier ok=1 (+~0.5);
t16 (1,1) both halves (+~0.5); B1/B2/C1/C2 any one
discharged; t9 D1 hit (+~2–3).
Down: Jason picks A / no pick while slots stay frozen
through another full swarm cycle −~0.5 (deferral becomes
the plan, not the wait); second silent GS death /
EXIT:137 / again no EXIT −~0.5; C13 GS decided shave=0
−~0.5; G1a per-call price >~120 s forcing calibration
redesign −~0.25; φ Lean EXIT≠0 / fuel exhaustion on
deg-17 row / axiom red flag −~0.5 (revokes §1 and
reopens transcription route); δ_class^hi > B proved at
t9/t12 −~1 each; t15 EXIT:4 at raised N −~0.75;
t16/t17 cond1=0 −~2–3 each; ceiling-drop (emitted φ
quoted as checked/submittable, `--check` quoted as Lean
check, GS number without finiteness hypothesis)
corrected only after propagation −~0.25 LTS. Not moves:
further design/exec/launch-card sheets; docs fold-in;
gate pick with no slot run under it; script-bug retries
landing the pre-registered shape.

## Friction footer

- Trouble: the brief named the new items (heading
  verbatim; φ emit/check, mem gate unreachable,
  refusals) but the heading itself carries rejudge26's
  "estimate unchanged", inviting a copy-forward. Resisted
  by pricing §1/§2 independently and stating the
  supersession in §0. Residual friction: "refusals" was
  plural without naming retry1's degree-list REFUSE,
  which no status heading mentions (swarm62 heading
  jumps refuse→emitted); found only by listing logs.
  Rule: briefs citing refusals/retries should name every
  log in the chain, since headings compress them away.
- Kept/working: refuse-to-emit discipline made both φ
  defects cheap and quotable (out untouched, sha
  before/after in-log); the mem audit converted an
  indefinite deferral into a one-reply Jason decision
  with priced options. Pre-registered clauses again
  adjudicated cleanly (no first-δ_class credit, no
  decided-shave=0 penalty — neither predicate occurred).
- Guessed: +0.25 for emit/`--check` with zero checked
  bytes (sized by shape-credit analogy, capped by the
  refusals); −0.5/−0.25 for gate-unreachable (no
  pre-registered number for an infrastructure fork;
  sized between one lost slot and a dead route, since B
  is observed-band viable but unpicked).
- Rule: kept from rejudge3–26 — prior number + counted
  scope + pre-registered triggers up front, ceilings
  in-sentence, price the predicate not the token,
  overlapping down-clauses never stack, template value
  paid once, mutation clauses name binding mutations.
  New: emitted ≠ checked ≠ submittable are three
  separate predicates with separate credits (emit/check
  +0.25/0, Lean+axioms+mutations +0.25/+0.25 armed);
  a proved-unreachable gate is priced when proved, not
  when the decision lands, and the pick alone refunds
  nothing — only a slot surviving the new gate does.
