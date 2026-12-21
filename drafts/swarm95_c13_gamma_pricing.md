# swarm95 — C13 C1 gamma-solve pricing: bnfsunit fallback vs Option B

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author; no computation run, no runtime measured. Inputs:
`drafts/swarm95_c13_relaxed_check_design.md` (§§2–7, esp. §3 C1
and the pricing gate), `drafts/swarm95_c13_269_g1_decision.md`
(§4B/C), `drafts/swarm95_c13_269_spec.md` (§2 Option B, §3
acceptance). All costs below are judgement prices in slots, not
measurements. Caps frozen throughout; raising any cap needs
Jason. Labels unchanged by this note: `[269]`, GRH,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Headline / recommendation

Price C1 as a **two-stage gate, not one authorization**:

1. **Authorize light C1 only** (cached/recomputable GRH-labelled
   bnf data, discrete log of `[P_twin]` mod `S_K` classes,
   square-root solve, `bnfisprincipal`-type extraction of `γ`
   with explicit `𝔰, 𝔟`). Expected: 1 light serialized CAS slot,
   minutes-scale per design §7, small blast radius. Hard STOP
   at the gate if it needs `bnfsunit` — that is a new decision,
   not an escalation inside the slot.
2. **If the gate trips, heavy-C (`bnfsunit` fallback) before
   Option B**, *provided* main first confirms the Option B
   exporter can ingest a cached `bnfsunit(S_fin ∪ {269})`
   artefact. Reason (§2): the `bnfsunit` run is the dominant
   cost and it is **shared** — B needs the same enlarged
   S-unit group — while B's extra cost (full downstream
   re-derivation) is paid unconditionally by B and only on
   STOP/dim-3 by heavy-C. If the exporter cannot ingest the
   artefact, heavy-C-then-B pays `bnfsunit` twice and the
   ordering flips: choose B directly.
3. **Option B remains the deterministic fall-through** on any
   §4.3 STOP, gate refusal, or dim-3 outcome. It is never the
   cheap option; it is the option whose cost does not depend
   on the relaxed-class bit.

## 1. What is actually being bought

C1 must produce explicit `γ` with verifier-checked
`(γ) = P_twin·𝔰·𝔟²` (design §§2.3/3): parity `e_twin` at 269,
even outside `S_fin ∪ {269}`, norm square/adjusted/unnormalized
recorded. `β₀ = 14 − θ` is not `γ` and buys nothing as a column.
C1 success alone discharges nothing; it buys the 46th column
for the §4 check, whose `star_extra` bit decides
`dim Sel_L = 2` (`[269]` discharged, export byte-identical,
σ/cond2/Slot V untouched) vs `dim Sel_L = 3` (STOP, exported
kerDim 2 wrong, downstream reopens). C0, C2, P1/(★) row, and
matrix algebra are light in every route and are not the price
difference; they are excluded from the comparison below.

## 2. Price comparison

| Cost item | Light C1 | Heavy-C: `bnfsunit` fallback | Option B: enlarged-S |
|---|---|---|---|
| CAS | 1 light slot (dlog + linear solve + extraction) | 1 heavy slot at frozen cap: full `bnfsunit` at `S_fin' = S_fin ∪ {269}`, ambient dim `45 + c`, `c = #{P \| 269}` unknown until C0 | Heavy slot(s) at frozen caps: same enlarged S-unit computation inside re-export, plus matrix/kerDim recomputation |
| Memory / coefficient height | Low if bnf cache hits; `γ` from one principal-ideal extraction, height checked at C2 | **Main risk.** Degree-25 field, `S_fin` contains primes up to `140841385373621`; S-unit generators for `45 + c` columns can have large coefficients, and extraction + C2 ideal equality + Hilbert entry for `γ` must all fit memory-tight conditions. Timeout/memory kill = `EXIT:124`/STOP, ceiling unchanged | Same S-unit height risk, borne by **all** `45 + c` columns through matrix, local rows at every `S_fin'` prime (incl. 269 beta span, dim `c−1`), cond1/cond2 — strictly more exposure than extracting one `γ` |
| Downstream re-derivation | None if `star_extra=1` | None if `star_extra=1`; B's downstream only if STOP/dim-3, and then with explicit `ξ` in hand | **Unconditional and full** (spec §2.2): Selmer matrix + kerDim, cond1/cond2 re-verified, phi/Slot V/bridge rows re-emitted or retired, serialized Lean re-checks of everything consuming old `S_fin`. Multiple slots across CAS + Lean queue, not one |
| Blast radius / threshold risk | None: export untouched | None if dim 2; dim 3 reopens σ/cond2/Slot V/Poitou instantiation — but that is a true result B would also find, not damage caused by C | Old kerDim/threshold/slack void until recomputed; enlarged S can only grow the S-unit side, so new kerDim may break threshold/slack the C13 row relied on (spec §2.2). This risk is paid even in the good outcome |
| Determinism | Depends on cache state — unknown until probed | Depends on `bnfsunit` finishing inside frozen cap; no runtime on record for `S_fin'` | Deterministic *procedure*, not deterministic *cost*: same frozen-cap timeout exposure on the S-unit step, plus downstream slots |
| Labels | GRH ambient label reused, no new strength, no bnfcertify rerun (EXIT:124 @3600s stands) | Same GRH label; `bnfsunit` completeness is GRH-conditional exactly as the existing ambient identification — no label worsens, none improves | Same; does not discharge GRH (G1 §4B) |
| Failure leaves | Ceiling `dim Sel_L ∈ {2,3}`, labels intact, B still available, nothing spent downstream | Same ceiling; `bnfsunit` artefact reusable for B **iff** exporter ingests it (check before authorizing — §0.2) | Export-only success without downstream = STOP (spec §3); a half-re-derived C13 row is worse than the current labelled row |

Net: light C1 ≪ heavy-C ≤ B in expected cost, with the
heavy-C/B gap equal to B's unconditional downstream
re-derivation plus threshold risk. The only scenario where B
beats heavy-C on price is non-reusable `bnfsunit` artefact
(pay the dominant cost twice) or design §§2/4.2 failing review
(C unsound at any price). The only scenario where heavy-C
beats light C1 is cache miss — which is precisely the gate.

## 3. Gate criteria (exact; no silent escalation)

Light C1 may proceed only while **all** hold; first failure
stops the slot and prints the §5 gate line:

- bnf data for C13 is cached, or recomputable inside the
  existing light cap, at the same GRH-labelled strength the
  export already relies on. No bnfcertify rerun, no cap raise.
- Discrete log / square-root solve / extraction complete
  inside the light cap and memory envelope; `γ, 𝔰, 𝔟` explicit
  and small enough for C2 ideal-equality verification inside
  its light slot.
- No `bnfsunit` call, at any `S`, inside the light slot.

Two failures are **not** gate trips and must not route to
`bnfsunit`: (a) solver reports `[P_twin] ∉ Cl_S(K)²` (no `γ`
exists) — that is design §4.3 inconsistency STOP, since a
relaxed element of parity `e_twin` would itself be a `γ`;
running `bnfsunit` to overrule it would cherry-pick between
two GRH-labelled computations. (b) C2 rejects the extracted
`γ`, or accepts `β₀` as a `γ` — verifier/machinery STOP,
all C output void until audited. `bnfsunit` fallback is
authorized only for *cost* failure (cache/cap/memory), never
for *mathematical* failure.

## 4. Decision owed (exact; main/Jason, on record)

Prerequisite, already owed per design §7: record G1 §5
lines 1–2 (PT-269 rejected; spec §1.3 interpretation) and
design §§2/4.2 review sign-off. Then exactly one of:

```
DECISION c13_gamma route=light-only        # C1 light slot; bnfsunit gate = STOP, return for decision
DECISION c13_gamma route=heavy-C           # light first; on cost-gate trip, bnfsunit(S_fin') authorized at frozen cap, exporter-ingest confirmed
DECISION c13_gamma route=B                 # skip C; enlarged-S re-export per spec §2, frozen caps, full downstream
DECISION c13_gamma route=D                 # carry omitted_complete labelled; no CAS spent, [269] stands
```

Recommended: `light-only` now; `heavy-C` vs `B` decided only
if/when the gate actually trips, with exporter-ingest checked
at that point (checking it now costs a light slot against a
branch that may never occur). No decision recorded = no CAS;
ceiling and labels stand. Cap raises under any route need
Jason explicitly; a timeout is reported, never retried at a
higher cap by the runner.

## 5. Acceptance RESULT/EXIT

C1 stage only (buys the column; discharges nothing):

```
RESULT c13_269_gamma route=<light|bnfsunit> gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
EXIT:0
```

Gate trip / failures (ceiling `dim Sel_L ∈ {2,3}` unchanged,
labels intact, fall through per §4 decision):

```
RESULT c13_269_gamma STOP reason=bnfsunit_gate        # cost failure; decision owed, §4
RESULT c13_269_gamma STOP reason=no_gamma             # [P_twin] not in Cl_S(K)^2; §4.3 inconsistency
RESULT c13_269_gamma STOP reason=c2_reject            # gamma or verifier failed; audit before any rerun
EXIT:1
```
Timeout/memory kill on any route: same STOP line with
`reason=timeout` + `EXIT:124`. Missing/duplicated line or
traceback: `EXIT:1`, hold stands.

Final acceptance is unchanged from design §6 / spec §3 and is
not printed by C1: dim-2 prints the
`rank_rel=43 ker_rel=3 star_extra=1 ker_true=2` line set +
`RESULT c13_269_redundancy PASS` +
`RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY` +
`EXIT:0` (`[269]` discharged only; GRH, `delta_paid=0`,
`poitou_owed=1`, `grh=1` survive); dim-3 prints
`star_extra=0 ker_true=3` + STOP `dimSel=3` + `EXIT:1` with
explicit `ξ`; Option B prints `RESULT c13_269_enlargedS PASS`
+ `RESULT sfin_reconfirm C13 PASS` + `EXIT:0` only after
export checks **and** downstream re-derivation within
threshold.

FOLD: C1 light (cached bnf dlog + extraction, 1 light slot) is
the only route that is cheap in every outcome; `bnfsunit`
fallback and Option B share the dominant enlarged-S-unit cost
(ambient `45 + c`, degree 25, frozen cap, height/memory risk),
but B additionally pays full downstream re-derivation and
kerDim-threshold risk unconditionally, while heavy-C pays
them only on STOP/dim-3 — so heavy-C before B iff the
`bnfsunit` artefact is exporter-reusable, else B directly.
Authorize `light-only` now, gate-trip returns for the
heavy-C/B/D decision; mathematical failure (no `γ`, C2 reject)
is STOP, never a `bnfsunit` escalation.

Friction footer:
- Trouble: "fallback" language invites treating `bnfsunit` as
  a routine continuation of the light slot, when it is in
  fact Option B's dominant cost arriving through the side
  door — and, if the exporter cannot ingest its output,
  paying that cost twice. Symmetrically, "deterministic
  Option B" invites ignoring that B's determinism is
  procedural while its S-unit step carries the same frozen-cap
  timeout exposure and its downstream/threshold costs are
  unconditional.
- Smallest fixing rule: every C1 authorization names its route
  (`light-only|heavy-C|B|D`) and its gate line in advance;
  cost failure stops for a recorded decision, mathematical
  failure stops for audit, and neither escalates inside the
  slot. Before any heavy-C authorization, confirm
  exporter-ingest of the `bnfsunit` artefact in one line.
- Measure: C1 either prints the §5 `route=light` line with
  `c2_ok=1`, prints a named STOP (`bnfsunit_gate|no_gamma|
  c2_reject|timeout`) with ceiling/labels intact, or is a
  HOLD; any `bnfsunit` run without a recorded `heavy-C`
  decision, or any B re-export presented as acceptance
  without downstream lines, is a HOLD.
