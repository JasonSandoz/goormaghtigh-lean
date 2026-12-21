# swarm95 — C13 prime 269 Option A redundancy probe design

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author; no computation run here beyond light greps/reads.
Inputs: `drafts/swarm95_c13_269_spec.md` §1 (Option A),
`drafts/prime269_audit.md` (2026-12-19, §§1–5),
`drafts/wall1_c13_selmer_pipeline.md` §§1/1.1/5.1,
`drafts/c13_selmer_export.json` (metadata only).
This is a probe *design*: it authorizes no run and discharges
nothing. Labels stay verbatim until spec §3 acceptance:
`[269]`, GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1`.

## 0. Headline: the spec §1 claim needs one refinement before probing

Spec §1 asks to prove the 269 local condition "already implied
by the conditions at `S_fin`". The audit shows this is false at
ambient level and true at kernel level, and the probe must not
conflate the two:

- **Ambient level (FALSE, do not attempt).** `Im δ_269 ≠ U_269`
  (audit §2): `β₀ = 14 − θ ∈ Im_269 ∖ U_269`, with
  `v_{P_twin}(β₀) = 1` at the unique `f = 2` prime
  `P_twin | 269`. On the 45-dim S-unit ambient the omitted
  condition is exactly one nontrivial F₂ functional (★):
  `α ∈ Im_269 ⟺ ⟨α, β₀⟩_269 = 1` for
  `α ∈ U_269 ∩ ker N_269`, i.e.
  `Legendre(Norm_{F_{269²}/F_269}(α mod P_twin)) = 1`.
  A general ambient `α` can fail it. Any "proof" of ambient
  redundancy is proving a false statement — STOP on sight.
- **Kernel level (audit §3, exact, GRH-free given the exported
  basis).** Both kernel basis elements
  `α₀ = a₀a₂`, `α₁ = a₆a₁₀a₁₁` (kerDim 2, `d₀ = α₀α₁`) satisfy
  `⟨αᵢ, β₀⟩_269 = 1`, so no 269 row can shrink `ker M`.
- **Completeness level (audit §4, OPEN — this is the probe's
  actual target).** `ker M` could a priori be too *small*: a
  true Selmer element with odd `v_{P_twin}` (like `β₀` itself)
  lies outside `K(S,2)` and is invisible to the 45-column
  ambient. Option A succeeds iff this gap closes without
  enlarging `S`.

So the Option A theorem to probe is precisely:

> **(A-269)** `Sel^{(2)}(J/Q) = ker M` (dim 2, same
> representatives `α₀, α₁`), where `M` is the exported 45×45
> matrix at `S_fin = [2, 3, 538073, 1167482317, 3456875449,
> 140841385373621]`, i.e. enlarging `S` by 269 changes neither
> kerDim nor the kernel, hence not σ/cond1/cond2/Slot V.
> Dependencies allowed: GRH (ambient completeness, stays
> labelled), B2a (Cassels maximal isotropy, as everywhere).
> Dependencies forbidden (spec §1.3): delta_class bound, the
> C13 Poitou-lemma row this unlocks, the C13 descent
> conclusion. Whether the Poitou–Tate/Greenberg–Wiles
> dimension formula (below) counts as "assuming the Poitou
> row" is the probe's first decision gate (§4, G1) — it is a
> general theorem about Selmer structures, not the C13 row
> instantiation, but that distinction must be accepted on
> record, not assumed by the prover.

Index factor (spec §1.2), explicit: `index = 1101824 =
2^12·269`, `v_269(disc f) = 2 = 2·1 + 0`, so 269 is unramified
in `K` (every `P | 269` has `e_P = 1`) but model-bad
(`f mod 269` double root `y = 14`; semistable toric reduction,
twin cluster). No step may assume the power-basis model is
maximal/good at 269; in particular `g mod 269` factor type
`[(1,2),(23,1)]` is **not** the splitting type (Dedekind
fails, `269 | index`) and must never be quoted as one.

## 1. Primes above 269: enumeration plan (probe step P0)

`c = #{P | 269}` is unknown on record (pipeline §1.1; audit
§2 did not need it). A-269 via route (a) below does not need
`c` either, but spec §1.1 requires every prime above 269
enumerated in the exact statement, and the negative control
(§3) and any fallback pricing need it. Enumeration is light
(`nfinit` 69 ms on record) but is still a CAS slot: main-agent
serialized, not run here.

P0 deliverable (single artefact, verifier-style `ok=1`):
1. `idealprimedec(nf, 269)` output: list of `(e_P, f_P)` with
   `Σ e_P·f_P = 25`, every `e_P = 1` (unramified check —
   failure here contradicts `v_269(disc K) = 0` and is a STOP,
   not a rounding issue), `c` recorded.
2. Identify `P_twin`: the unique `f_P = 2` prime with
   `θ ≡ 14 (mod P_twin)`; cross-check `v_{P_twin}(14 − θ) = 1`
   and `v_P(14 − θ) = 0` for all other `P | 269`, and
   `Σ f_P·v_P(β₀) = v_269(f(14)/4) = 2` (audit §2 arithmetic
   reproduced by the machine, not re-asserted in prose).
3. Norm-surjectivity witness: some `f_P` odd (forced by total
   degree 25; record which), giving `dim ker N_269 = 2c − 2`,
   `dim U_269 = dim Im_269 = c − 1`.
4. Independent cross-check, no Dedekind: factor `g` over
   `Q_269` (Hensel/Newton from the maximal order, or
   `factorpadic`) and match factor degrees to the `f_P` list.
   Agreement of two routes is the verifier content; a bare
   `idealprimedec` printout alone is not (spec §1.3).
5. Exact RESULT line, e.g.
   `RESULT c13_269_primes c=<c> types=<list> twin_f=2 ok=1`
   with `EXIT:0`; any mismatch ⇒ `EXIT:1`, hold stands.

Pricing: one light CAS slot, minutes of compute; the cost is
serialization/queueing, not caps. No cap question arises.

## 2. Probe steps P1–P3 (in order; each gates the next)

**P1 — Functional nontriviality + kernel pass, machine-checked.**
Compute the (★) functional on all 45 ambient generators:
`⟨aⱼ, β₀⟩_269 = ∏_{P|269} nfhilbert(nf, aⱼ, β₀, P)`
(pipeline §5.1 outside-prime spot-check, pre-registered but
apparently never run/recorded). Expected, all three required:
(i) functional is **nonzero** on the ambient (some `aⱼ` or
norm-kernel combination pairs to `−1`) — this is the internal
negative control, §3; (ii) it vanishes on `α₀, α₁, d₀`
(reproducing audit §3 by machine, including the `α₁` case
where denominators 269 block the power-basis shortcut);
(iii) global reciprocity sanity: product of symbols over
`S_fin ∪ {269, ∞}` is `1` on ambient norm-kernel pairs.
Artefact: the 45-bit row + kernel evaluations, `ok=1` verifier
recomputation from exported generator coefficients, exact
RESULT/EXIT. Pricing: light CAS (45 Hilbert symbols at one
odd prime), one serialized slot; memory trivial vs bnf work
because no class-group computation is involved — but it must
not be bundled into a heavy slot "while we're at it".

**P2 — Beta-span at 269 (only if P1 surprises or G1 fails).**
Generate `Im_269` from local points `β_{y₀} = y₀ − θ`,
`f(y₀)` a `Q_269`-square, `y₀` smooth mod 269, plus `β₀`
itself; target span dim `c − 1`, isotropic, containing the
`β₀` direction, with `Im_269 ∩ U_269` codimension 1 in each
(audit §2 dimension count made computational). This converts
(★) from theory-field arithmetic to a checked span statement.
Pricing: light-to-moderate CAS; search over `y₀ mod 269^k`
is bounded and small (residue field 269), but span failure
would need the explicit square-class-coordinate fallback
(pipeline §5.1) — time-box the search (§4) rather than
letting it grow. P2 is *not* needed if route (a) theory field
is accepted with audit §2 as its local input; it is insurance
and the bridge to Option B pricing (it pre-computes exactly
the `c − 1` local rows Option B would need).

**P3 — Completeness: route (a) theory field PT-269.**
Draft the labelled field (audit §4a) as a standalone
statement with hypotheses checked one by one for C13:
two Selmer structures on `J[2]` identical at every place
except 269 (`U_269` vs `Im_269`), both maximal isotropic of
dim `c − 1` in `H¹(Q_269, J[2]) ≅ ker N_269`, each its own
orthogonal complement; Greenberg–Wiles ⇒ equal Selmer
dimensions; audit §3 inclusion `ker M ⊆ Sel` + equal finite
dims ⇒ equality. Checklist the draft must discharge:
- `U_269`-Selmer really is `ker M`: ambient identification
  `U_S = K(S,2)` is GRH-labelled (bnfcertify EXIT:124 @3600s
  on record, no rerun); B2a at `v ∈ S_fin`; unramified
  criterion outside `S_fin ∪ {269}`; `∞` = sign norm row.
- Local term equality: `dim L_269 − dim H⁰(Q_269, J[2])`
  identical for both choices — `H⁰` term is structure-
  independent, `dim L_269 = c − 1` both ways (P0/P1/P2
  inputs); no hidden dependence on `c` beyond that.
- Non-circularity audit against spec §1.3, line by line:
  no delta_class, no C13 Poitou row, no descent conclusion,
  no GRH beyond the already-labelled ambient field.
- LTS packaging consequence stated: PT-269 joins B2a as a
  named theory field on the C13 row; if LTS rules reject a
  new field at this stage, Option A fails on packaging even
  if the mathematics is accepted — that is a G1 question,
  not a P3 surprise.
Pricing: drafting + adversarial review, no compute. This is
the long pole of Option A (§4).

Explicitly **not** in the probe: a Lean formalization of
Greenberg–Wiles/Poitou–Tate. That is a research-scale
formalization, unbounded by any cap, and pricing it inside
Option A would silently convert A into the most expensive
option on the table. If Jason/main require Lean-checked
PT-269 (spec §1.3 "any Lean step is checked serialized"
governs steps that exist; it does not mandate creating one),
Option A should be abandoned for B at G1, on record.

## 3. Negative controls (spec §1.4; all must fail correctly)

1. **Internal (P1(i)).** The (★) functional must be nonzero
   somewhere on the ambient/norm kernel. If the probe
   machinery reports it identically zero, the machinery is
   wrong (it would "prove" ambient redundancy, refuted by
   audit §2) — STOP, fix machinery, do not celebrate.
   Mutation form: pick `aⱼ` with `⟨aⱼ, β₀⟩ = −1`; then
   `α₀·aⱼ` (adjusted into norm kernel if needed) must be
   *rejected* by the 269 test. A template that passes it
   proves nothing.
2. **Wrong-prime control.** Run the identical template at a
   prime where the local condition is known non-redundant
   on the kernel: e.g. pretend a ramified `p ∈ S_fin`
   (538073, beta span 5) is omitted and ask whether
   "kernel passes + dimension invariance" discharges it.
   It must fail at the kernel-pass step (the `p`-rows are
   load-bearing in `M`; deleting them grows the kernel
   beyond dim 2 / breaks `d₀` discipline) — record the
   failing RESULT line. If it "passes", the template is
   vacuous and Option A is void.
3. **Sign/convention control.** `β₀` vs `−β₀` (audit §2 sign
   note) and `θ` vs `z = 1/θ` conventions must give the same
   functional on units; disagreement localizes a convention
   bug before it contaminates P1. Cheap, do it in P1.
4. **Stale-basis control.** If the ambient basis ever changes
   (GRH field resolved differently, re-export), audit §3/P1
   kernel evaluations are void and must be re-run on the new
   basis (audit §5). The probe artefact must pin the export
   it consumed (hash/date) so staleness is detectable.

## 4. Time-box pricing and decision gates (judgement estimates)

Option A is mathematics + light CAS, so caps do not bound it;
the box is a decision, per spec §1. Proposed box, priced in
agent-slots/wall-clock at current swarm cadence:

| Step | Cost (judgement) | Gate |
|---|---|---|
| G1 decision: PT-269 admissible under spec §1.3 + LTS theory-field rules? | main/Jason, no compute | No ⇒ Option A dead, go B |
| P0 prime enumeration | 1 light CAS slot, minutes | `ok=1` or STOP |
| P1 functional + controls 1,3 | 1 light CAS slot + verifier | nonzero ambient, zero on ker |
| P3 PT-269 field draft | 1–2 swarm slots drafting | hypotheses checklist complete |
| P3 adversarial review | 1 slot, disjoint reviewer | circularity audit signed |
| P2 beta-span (insurance only) | 1 light CAS slot, search boxed | span `c−1` or drop P2 |
| Wrong-prime control (§3.2) | light linear algebra on exported `M` | must FAIL as designed |

Total: ~4–6 light slots, no heavy CAS, no cap raises, no
Lean. Suggested box: **one swarm cycle** from G1 approval;
if P3 review has not signed by then, or G1 is not answered,
fall through to the Option B decision (spec §4) rather than
extending silently. Compare Option B (spec §2): deterministic
but heavy re-export + full downstream re-derivation +
kerDim-threshold risk under frozen caps, and it also does
not discharge GRH. Option A's only unbounded-risk branch —
Lean-formalizing PT-269 — is excluded above by design; if
that exclusion is unacceptable, that *is* the G1 answer.

Acceptance remains exactly spec §3 Option A lines, fresh run:
```
RESULT c13_269_redundancy PASS
RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY
EXIT:0
```
(A1: export byte-identical, `omittedModelBadPrimes == [269]`
stays, discharge record in the instantiation brief; A2
metadata re-export only with field-by-field diff.) The
redundancy PASS line may print only when P0+P1 artefacts,
PT-269 field + review, and all §3 controls are on record.
Any STOP/missing line/nonzero exit ⇒ `EXIT:1`, hold and
labels unchanged. Acceptance discharges `[269]` only;
`delta_paid=0`, `poitou_owed=1`, `grh=1` survive it.

## 5. What would kill Option A (pre-registered)

- G1 answered no (PT-269 = assuming the Poitou row, or LTS
  rejects new theory field, or Lean-checked PT demanded).
- P0 contradicts unramifiedness (`e_P > 1` somewhere) or
  `P_twin` identification fails — audit §2 arithmetic wrong,
  everything downstream reopens.
- P1 functional nonzero on `α₀`/`α₁` — kernel genuinely
  shrinks; that is not a probe failure but a mathematical
  result: C13 row as exported is wrong, STOP-and-report,
  Option B (or worse) territory.
- P1 functional identically zero on ambient, or wrong-prime
  control passes — machinery/template vacuous, results void.
- Box expiry without signed P3 review.

FOLD: Option A is not ambient redundancy (false: `β₀` witness,
one nontrivial functional (★)) but kernel-pass (audit §3,
exact) + completeness via PT-269 dimension invariance
(audit §4a, open). Probe = G1 admissibility decision, then
P0 enumerate primes above 269 (`idealprimedec`, no Dedekind,
identify `P_twin`), P1 machine-check (★) on 45 generators
(nonzero ambient / zero on kerDim-2 kernel), P3 draft +
adversarially review PT-269 field, with wrong-prime and
mutation negative controls; ~4–6 light slots, one-swarm-cycle
box, no heavy CAS/Lean/cap raises; failure or expiry falls
through to Option B. Until spec §3 lines print fresh,
`[269]` + GRH labels and `delta_paid=0 poitou_owed=1 grh=1`
stand.

Friction footer:
- Trouble: spec §1's "local condition already implied"
  phrasing invites proving ambient redundancy, which the
  audit's `β₀` witness refutes; the real gap is completeness
  (extra Selmer element outside `U_S`), and its only
  no-recompute closer (PT-269) sits next to spec §1.3's
  no-assuming-Poitou rule, so an unpriced probe could burn
  the whole box before discovering it was inadmissible.
- Smallest fixing rule: this probe splits A-269 into
  ambient (false) / kernel (done, exact) / completeness
  (target), front-loads the G1 admissibility decision before
  any slot is spent, and pre-registers kill conditions and
  negative controls so a vacuous template cannot print PASS.
- Measure: Option A either lands spec §3 lines with P0/P1
  artefacts + signed PT-269 review + failing controls on
  record within one swarm cycle of G1, or it is declared
  dead/expired and the Option B decision is taken; any
  ambient-redundancy claim, Dedekind splitting type at 269,
  or PASS without controls is a HOLD.
