# swarm95 — C13 C1 gamma-solve, light route: exact spec

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author; no computation run, nothing dispatched. This spec
executes pricing §0.1/§4 `route=light-only` and nothing else:
cached GRH-labelled bnf discrete log of `[P_twin]` modulo
`S_K` classes, square-root solve, `bnfisprincipal` extraction
of explicit `γ, 𝔰, 𝔟`, C2 verification in-slot. It authorizes
no run by itself (decision gate §1) and discharges nothing:
C1 buys the 46th column only. Labels verbatim until design §6
lines print fresh: `[269]`, GRH, `delta_paid=0`,
`poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Inputs and sha pins (verify before any CAS)

Draft inputs, sha256 as read by author (mismatch = STOP
`reason=input_pin`, re-derive, never proceed on drifted text):

```
d2555f7a7490fc55cde02821addf003a7ebdb9caec7037571e8e57ba65bf8803  drafts/swarm95_c13_gamma_pricing.md
ddb418c43a67613b8f1d0a55ee9b4988cdc090ee512f9dd8054ee4b1eb12ae27  drafts/swarm95_c13_relaxed_check_design.md
1a78f7be17dd5dda9e1ed4193884278a79d5084a4eebcd8db78288b25ba92153  drafts/swarm95_c13_269_spec.md
9ac305e6dc9dcec18816c811a6e5a613cb39a409af96b95c1d86ba94b4b65985  drafts/swarm95_c13_269_g1_decision.md
8dc78da6d852e8b9eba92edbb757f8020dfb42eff543bcc8164dd75bfe50472c  drafts/swarm95_c13_269_redundancy_probe.md
26c0aee5cecf680c8a1c61573383e5b8788f59604d8eb5fb951a41f982d41abf  drafts/prime269_audit.md
```

Mathematical pins (design §1, on record, not recomputed):
`K = Q(θ)`, `[K:Q] = 25`;
`S_fin = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]`;
exported ambient `U_S` dim 45, `M` 45×45 rank 43,
`ker M = ⟨α₀, α₁⟩`; `index = 1101824 = 2^12·269`, 269
unramified, model-bad, index prime; `β₀ = 14 − θ`,
`v_{P_twin}(β₀) = 1` at the unique `f = 2` prime
`P_twin | 269`, `v_P(β₀) = 0` at other `P | 269`;
`bnfcertify EXIT:124 @3600s` stands (no rerun).

Artefact pins owed at dispatch, recorded in the slot log
*before* the solve (absent/mismatched = STOP
`reason=input_pin`, not a licence to substitute): path +
sha256 of (a) the C13 export consumed (probe §3.4 stale-basis
control), (b) the cached bnf artefact, or the exact
recomputation command if recomputed inside the light cap,
(c) the C0 output (`idealprimedec(nf,269)` list `(e_P,f_P)`,
`c = #{P|269}`, `Σ e_P f_P = 25`, all `e_P = 1`, `P_twin`
identified by `f = 2`, `θ ≡ 14 mod P_twin`, β₀ valuations
machine-checked, `factorpadic` cross-check, `ok=1`). No sha
for (a)/(b) is on record in the drafts above; this spec does
not invent one — main pins them in the dispatch brief.

## 1. Authorization gate (all required, else no CAS)

1. Recorded `DECISION c13_gamma route=light-only` (pricing
   §4), plus G1 §5 lines 1–2 and design §§2/4.2 review
   sign-off (pricing §4 prerequisite).
2. Dispatch brief names the existing light cap (wall-clock +
   memory envelope) verbatim. Caps frozen; this spec sets no
   number and raises none. Unnamed cap = dispatch incomplete,
   STOP before CAS.
3. bnf data cached, or recomputable inside that cap, at the
   same GRH-labelled strength the export relies on. No
   `bnfcertify` rerun, no new GRH strength, no `bnfsunit` at
   any `S` inside the slot (pricing §3). First failure of
   any of these is the gate trip of §5, never an escalation.

Forbidden throughout: Dedekind at 269; power-basis reduction
mod 269 anywhere (solver or verifier — index prime);
appending `β₀` as the column or accepting it as `γ`;
delta_class bound, owed Poitou row, C13 descent conclusion
as inputs (design §1); retry at a higher cap; silent
substitution of field/order/basis conventions (`θ` vs
`z = 1/θ` fixed by the pinned export, recorded in log).

## 2. Step 1 — discrete logs modulo `S_K`

All ideal arithmetic in the maximal order of the pinned bnf.

1. Enumerate `S_K` = primes above `S_fin` (`idealprimedec`
   per rational prime, ordered by `S_fin` order then C0-style
   `(e,f)` listing; the ordering is part of the artefact,
   since `𝔰` exponents are reported against it).
2. Convention pin, before trusting any log: run
   `bnfisprincipal` on a known principal ideal (e.g. `(β₀)`)
   and on one class-group generator ideal from the bnf
   presentation; record the returned exponent-vector
   convention (sign, generator order, cyclic moduli `d_i`)
   in the log. If the convention cannot be pinned from these
   two probes, STOP `reason=c2_reject` (machinery), do not
   guess signs downstream.
3. Discrete logs: `v(x) ∈ ⊕_i Z/d_i` for `x = P_twin` and
   for every `P ∈ S_K`, via `bnfisprincipal`-type log in the
   cached bnf presentation. Record every vector verbatim.
   Any log call that triggers recomputation beyond the light
   cap / memory envelope, or demands certification, is the
   cost gate (§5), not a reason to widen the slot.

## 3. Step 2 — square-root solve in `Cl_S(K)`

Target (design §2.3): explicit `γ, 𝔰, 𝔟` with

```
(γ) = P_twin · 𝔰 · 𝔟²,   𝔰 an S_K-ideal, 𝔟 fractional,
```

equivalently `[P_twin] ∈ Cl_S(K)²`,
`Cl_S(K) = Cl(K)/⟨S_K prime classes⟩`. In logs, with
`y ∈ ⊕ Z/d_i` the class of `𝔟` and `s_j ∈ Z` the exponent
of the `j`-th `S_K` prime in `𝔰`, solve exactly over `Z`:

```
2·y_i + Σ_j s_j·v(P_j)_i + d_i·t_i = −v(P_twin)_i   ∀i
```

(signs per the §2.2 convention pin; if the pin gives the
opposite sign for `v`, flip every `v` consistently and record
it — the system shape does not change). Solve by exact
integer linear algebra (Smith/Hermite normal form or
equivalent); no floating point, no search bound, no
truncation of `s_j`/`y_i` ranges. Record one solution
`(y, s, t)` verbatim, plus the solver's rank/consistency
certificate data sufficient to recheck the equations by
substitution.

- **Unsolvable** ⇒ `[P_twin] ∉ Cl_S(K)²`, no `γ` exists:
  STOP `reason=no_gamma` (§5). This is mathematical failure
  (design §4.3 inconsistency), **never** a `bnfsunit`
  escalation — running `bnfsunit` to overrule it would
  cherry-pick between two GRH-labelled computations
  (pricing §3).
- Solvable but solution height makes §4 extraction or C2
  exceed the light envelope ⇒ cost gate, §5. Do not shop
  for a smaller solution by unbounded search inside the slot;
  one recorded reduction attempt by exact lattice/linear
  means inside the cap is allowed, then gate.

## 4. Step 3 — extraction and C2 verification

1. Construct `𝔟 = Π_i g_i^{y_i}` (`g_i` = bnf class-group
   generator ideals, pinned order), `𝔰 = Π_j P_j^{s_j}`, and
   `I = P_twin · 𝔰 · 𝔟²` as maximal-order ideals. By §3,
   `[I] = 0` in `Cl(K)`.
2. Extract `γ` by `bnfisprincipal(bnf, I)`-type call: the
   returned exponent vector must be `0` and the returned
   generator is the candidate `γ` (coefficients +
   denominators recorded verbatim). Nonzero vector, missing
   generator, or a call that escalates cost ⇒ STOP
   (`c2_reject` if mathematical/machinery, gate if cost).
   No hand-adjustment of `γ` by units/`U_S` elements except
   the recorded norm adjustment of step 4.
3. C2 verifier, independent of the solver path, exact,
   ideal arithmetic only: check `(γ) = P_twin·𝔰·𝔟²` as
   ideals in the maximal order (this one equality certifies
   design (i) even outside `S_K ∪ {P|269}` and (ii)
   `φ(γ) = e_twin` simultaneously); check `Nγ` squarefree
   part (`S_fin`-supported plus sign) and sign; check
   `γ ∉ U_S` via `φ`. Negative control in the same slot:
   C2 run on `β₀` must **reject** it (design §5.2); if it
   accepts `β₀`, all C output is void, STOP
   `reason=c2_reject`, audit before any rerun.
4. Norm normalization (design §2.3, optional, recorded):
   if `Nγ ∈ Q*²`, `norm=square`. Else if the squarefree
   part lies in `N(U_S)` per exported norm rows, may replace
   `γ ← γ·a`, `a ∈ U_S` recorded explicitly, re-run C2 on
   the product, `norm=adjusted`. Else keep `γ` as extracted,
   `norm=unnormalized`. All three are acceptance-eligible;
   discarding `γ` for norm reasons is forbidden.
5. Artefact: one file/log section containing pinned input
   shas, `S_K` ordering, all `v(·)` vectors, `(y,s,t)`,
   `𝔰, 𝔟` exponents, `γ` coefficients/denominators (raw and,
   if adjusted, final), `Nγ` squarefree part + sign, C2 and
   β₀-control outcomes; sha256 of the artefact printed in
   the log. A bare solver printout without C2 is not an
   artefact.

## 5. STOP discipline and acceptance RESULT/EXIT

Exactly one terminal RESULT line per run. Success (C1 stage
only; buys the column, discharges nothing, `[269]`/GRH/
`delta_paid=0 poitou_owed=1 grh=1` all survive):

```
RESULT c13_269_gamma route=light gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
EXIT:0
```

Failures — ceiling `dim Sel_L ∈ {2,3}` unchanged, labels
intact, fall-through only per a newly recorded pricing §4
decision (`heavy-C|B|D`), never inside this slot:

```
RESULT c13_269_gamma STOP reason=bnfsunit_gate   # cost: cache/cap/memory/height; decision owed
RESULT c13_269_gamma STOP reason=no_gamma        # [P_twin] ∉ Cl_S(K)^2; §4.3 inconsistency, audit
RESULT c13_269_gamma STOP reason=c2_reject       # γ/verifier/convention failed; audit before rerun
RESULT c13_269_gamma STOP reason=input_pin       # sha/artefact/C0 mismatch or absent; re-derive pins
EXIT:1
```

Timeout/memory kill: same STOP line with `reason=timeout`
(cost class) + `EXIT:124`, reported as-is; the runner never
retries at a higher cap and never converts a timeout into
`no_gamma` or `c2_reject`. Cost failure (`bnfsunit_gate`,
`timeout`) is the only class that may route to a heavy-C/B
decision; mathematical failure (`no_gamma`, `c2_reject`) is
STOP-for-audit and must not route to `bnfsunit` (pricing
§3). Missing/duplicated terminal line, traceback, any
`bnfsunit`/`bnfcertify` invocation in the log, any mod-269
power-basis reduction, or `β₀` presented as `γ` ⇒ `EXIT:1`,
hold stands, output void regardless of other lines.

Final acceptance is not printed by C1 and is unchanged
(pricing §5 / design §6 / spec §3): dim-2
`rank_rel=43 ker_rel=3 star_extra=1 ker_true=2` +
`RESULT c13_269_redundancy PASS` +
`RESULT sfin_reconfirm C13 PASS-WITH-269-REDUNDANCY` +
`EXIT:0` (`[269]` only discharged); dim-3 `star_extra=0
ker_true=3` + STOP `dimSel=3` + `EXIT:1` with explicit `ξ`.
Forbidden claims at C1 stage: "`[269]` discharged", "dim
Sel_L = 2", "γ column appended" (that is the §4 check, a
separate slot), dropping any label.

FOLD: light C1 is exactly: pin inputs by sha (drafts above;
export/bnf/C0 pinned at dispatch, none invented), pin the
`bnfisprincipal` log convention on known ideals, take cached
bnf discrete logs of `[P_twin]` and all `S_K` prime classes,
solve `2y + Σ s_j v(P_j) ≡ −v(P_twin)` exactly over `Z`
(unsolvable = `no_gamma` STOP, never `bnfsunit`), extract
`γ` from `I = P_twin·𝔰·𝔟²` by `bnfisprincipal` with zero
exponent vector, and C2-verify `(γ) = P_twin·𝔰·𝔟²` plus the
β₀-rejection control in-slot, norm recorded as
`square|adjusted|unnormalized`. One terminal line:
`route=light … c2_ok=1` + `EXIT:0`, or a named STOP
(`bnfsunit_gate|no_gamma|c2_reject|input_pin|timeout`) with
ceiling and labels intact; cost stops return for the
heavy-C/B/D decision, mathematical stops return for audit,
nothing escalates inside the slot.

Friction footer:
- Trouble: the light route's three silent-escalation paths
  are (a) a `bnfisprincipal`/log call quietly recomputing or
  certifying bnf data past the light cap, (b) sign/convention
  drift in discrete logs producing a `γ` for the wrong ideal
  equation that still "looks principal", and (c) treating
  `no_gamma` or a C2 rejection as a reason to try `bnfsunit`
  rather than as the mathematical/machinery STOP pricing §3
  requires. A fourth: dispatching without export/bnf sha
  pins because the drafts name no sha, making staleness
  undetectable (probe §3.4).
- Smallest fixing rule: convention-pin logs on known ideals
  before the solve, C2 ideal equality + β₀ negative control
  before any RESULT line, artefact sha in the log, and every
  failure classified cost-vs-mathematical in its STOP reason
  at print time; missing pins stop the slot before CAS.
- Measure: run prints exactly one §5 terminal line with
  `EXIT:0/1/124` matching it, log contains zero
  `bnfsunit`/`bnfcertify` calls and zero mod-269 power-basis
  reductions, and any `EXIT:0` is backed by a sha-pinned
  artefact whose `(γ) = P_twin·𝔰·𝔟²` rechecks by
  substitution; anything else is a HOLD with `[269]` intact.
