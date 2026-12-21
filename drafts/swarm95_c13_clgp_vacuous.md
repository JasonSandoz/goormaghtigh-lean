# swarm95 — C13 light gamma: `clgp=[1,[],[]]` vacuous branch

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/
downloads, no CAS run, nothing dispatched. Amendment to
`drafts/swarm95_c13_gamma_light_spec.md` (§§2–5) for the
degenerate case flagged in
`drafts/swarm95_c13_input_pins.md` §2: the recorded bnf
has `clgp=[1, [], []]` (also asserted in the exporter).
This file decides how the light spec reads *if* the
recomputed bnf reproduces that; it waives nothing else —
decision gate, named light cap, export pins, and the
still-missing C0 artefact (input pins §3) are all still
owed before CAS. Labels verbatim: `[269]`, GRH,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 1. Branch entry condition (machine-checked, in-slot)

The vacuous branch is entered only after the pinned
recomputation (input pins §2:
`g = x^25 + 4*sum(i=0,24,x^i); nf = nfinit(g);
bnf = bnfinit(g);`) prints `bnf.clgp` verbatim and it
equals `[1, [], []]` exactly: class number 1, no cyclic
factors, no generator ideals. That print is part of the
artefact. If `clgp` is anything else, this amendment is
inapplicable and the slot STOPs for re-brief under the
general light spec (`reason=input_pin`, premise mismatch
— §4 below); it does not improvise the general §§2–3
solve inside a brief written for the vacuous branch, and
it never prints `no_gamma` on that basis.

## 2. What collapses

- **Discrete logs vacuous.** With no cyclic factors,
  `⊕_i Z/d_i` is the zero group (`d = []`). Every
  `v(·)` — `v(P_twin)` and `v(P)`, `P ∈ S_K` — is the
  empty vector `[]` by type, not by computation. Light
  spec §2.3's log calls and §2.1's `S_K` enumeration for
  log purposes are omitted; the artefact records
  `d=[]`, `v(P_twin)=[]`, `dlog=vacuous` instead of a
  vector table. No `S_K` ordering is needed, since no
  exponent is ever reported against it (§3).
- **Square-root solve vacuous.** `Cl(K) = 0`, hence
  `Cl_S(K) = 0` and `[P_twin] = 0 ∈ Cl_S(K)²`
  trivially. The §3 system `2y + Σ s_j v(P_j) ≡
  −v(P_twin)` has no equations; the recorded solution
  is `y = []`, `s = ` all-zero (empty), `t = []`. No
  Smith/Hermite solve, no rank certificate — the
  `clgp=[1,[],[]]` print plus empty-vector typing is
  the whole consistency record. `no_gamma` is
  unreachable in this branch (§4).
- **Extraction is `bnfisprincipal(P_twin)` directly.**
  `𝔰 = 1` (empty product of `S_K` primes, admissible
  `S_K`-ideal) and `𝔟 = 1` (empty product of generator
  ideals, admissible fractional ideal), so
  `I = P_twin · 𝔰 · 𝔟² = P_twin` and light spec §4.2
  becomes the single call `bnfisprincipal(bnf,
  P_twin)`, with `P_twin` as identified by C0 in the
  maximal order (`f = 2`, `θ ≡ 14 mod P_twin`; no
  Dedekind, no power-basis reduction mod 269, as
  before). Returned exponent vector must be `[]`
  (the only vector of its type; anything else is a
  shape/machinery failure) and the returned generator
  is the candidate `γ`, coefficients + denominators
  recorded verbatim. `β₀` is still forbidden as `γ`
  and as the appended column.
- **C2 unchanged and now load-bearing alone.** Exact
  ideal check `(γ) = P_twin` in the maximal order
  (the `𝔰 = 𝔟 = 1` instance of `(γ) = P_twin·𝔰·𝔟²`),
  `φ(γ) = e_twin`, `γ ∉ U_S` via `φ`, and the `β₀`
  negative control (C2 on `β₀` must reject; acceptance
  voids all output, STOP `reason=c2_reject`). Since
  the log/solve layer no longer cross-checks anything,
  this equality plus the control is the entire
  verification — neither may be skipped as "vacuous".
  Norm: `|Nγ| = N(P_twin) = 269²` is forced by the
  equality (`f = 2`); any other `|Nγ|` is `c2_reject`.
  Sign is not forced: `norm=square|adjusted|
  unnormalized` per light spec §4.4 verbatim (negative
  sign ⇒ squarefree part `−1`, handled there, never
  grounds to discard `γ`).

## 3. Convention probe substitute (§2.2 replacement)

Light spec §2.2 asks for a probe on "one class-group
generator ideal from the bnf presentation" — none
exists. Substitute, run before trusting extraction:

1. `(β₀)` probe: `bnfisprincipal(bnf, (β₀))` must
   return exponent vector `[]`, and the returned
   generator `γ_β` must satisfy `(γ_β) = (β₀)` as
   maximal-order ideals, checked exactly. (Generator
   need not equal `β₀`; associates are fine — the
   ideal equality is the check.)
2. Unit-ideal probe: `bnfisprincipal(bnf, (1))`
   returns `[]` with generator a unit, `(γ_1) = (1)`
   checked exactly.
3. Record in the log: `d=[]`, generator order empty,
   sign/moduli convention vacuous — there is no sign
   to pin and none may be invented downstream.

The `bnfisprincipal(P_twin)` zero-vector (`[]`) return
is the extraction itself, not an independent convention
probe, and must not be cited as one. If either probe
fails (non-`[]` vector, missing generator, ideal
equality fails), STOP `reason=c2_reject` (machinery),
exactly as a failed §2.2 pin does in the general spec.

## 4. Amended acceptance RESULT/EXIT

Exactly one terminal line. Success (C1 stage only;
buys the 46th column, discharges nothing):

```
RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
EXIT:0
```

Failures, ceiling `dim Sel_L ∈ {2,3}` unchanged:

```
RESULT c13_269_gamma STOP reason=input_pin       # clgp != [1,[],[]] (premise mismatch, re-brief general spec), or sha/artefact/C0 absent/mismatched
RESULT c13_269_gamma STOP reason=c2_reject       # probe failure, bnfisprincipal(P_twin) error/no generator/non-[] vector, C2 failure, |Nγ| != 269^2, or β₀ control accepted
RESULT c13_269_gamma STOP reason=bnfsunit_gate   # cost: recomputation/extraction past named light cap; decision owed
RESULT c13_269_gamma STOP reason=timeout         # + EXIT:124, cost class, never converted
EXIT:1
```

`reason=no_gamma` is deleted in this branch: under
the asserted trivial `clgp`, `γ` must exist, so an
extraction failure contradicts the (GRH-labelled) bnf
presentation or the machinery — that is `c2_reject`,
STOP-for-audit, and printing `no_gamma` here voids
the run (`EXIT:1`, hold stands), as do the general
spec's other void conditions (missing/duplicated
terminal line, any `bnfsunit`/`bnfcertify` call, any
mod-269 power-basis reduction, `β₀` as `γ`). No
failure escalates inside the slot; cost stops return
for the pricing §4 `heavy-C|B|D` decision,
mathematical/machinery stops return for audit.
Artefact (sha256 printed in log): pinned input shas,
C0 output, `clgp` print, both probe outcomes,
`d=[]`/`v(P_twin)=[]`/`y=[]`/`s` empty/`t=[]`,
`𝔰 = 𝔟 = 1`, `γ` coefficients/denominators (raw and,
if adjusted, final), `Nγ` with sign, C2 and
`β₀`-control outcomes.

## 5. Ceilings and GRH label — unchanged

`clgp=[1,[],[]]` comes from `bnfinit` and is
GRH-CONDITIONAL at the same strength the export
relies on; `bnfcertify EXIT:124 @3600s` stands, no
rerun, no new GRH strength. Even though a C2-verified
`(γ) = P_twin` equality is exact ideal arithmetic
once `γ` is in hand, this slot claims no label
change: `[269]`, GRH, `delta_paid=0`,
`poitou_owed=1`, `grh=1` all survive, ceiling
`dim Sel_L ∈ {2,3}` unchanged, and final acceptance
(pricing §5 / design §6 / spec §3: dim-2
`rank_rel=43 ker_rel=3 star_extra=1 ker_true=2` +
redundancy PASS + `sfin_reconfirm` PASS-WITH-269-
REDUNDANCY + `EXIT:0`, or dim-3 STOP + `EXIT:1` with
explicit `ξ`) is a separate slot, untouched here.
Forbidden claims at this stage, as before: "`[269]`
discharged", "dim Sel_L = 2", "γ column appended",
"class group trivial unconditionally", dropping any
label. The ambient exported `U_S`/`M` data the column
joins remains GRH-labelled regardless of how `γ` was
extracted.

FOLD: if recomputed `clgp=[1,[],[]]` exactly, the
light route collapses to: C0-identified `P_twin`,
`(β₀)` + `(1)` convention probes returning `[]` with
exact ideal equalities, vacuous dlog/solve
(`d=[]`, `y=[]`, `s` empty, `𝔰 = 𝔟 = 1`), extraction
`γ` from `bnfisprincipal(bnf, P_twin)`, C2 check
`(γ) = P_twin` + `β₀` rejection + `|Nγ| = 269²`;
one terminal line `route=light clgp=[1,[],[]]
dlog=vacuous … c2_ok=1` + `EXIT:0`, or STOP
`input_pin|c2_reject|bnfsunit_gate|timeout` —
`no_gamma` deleted, ceiling and GRH labels intact.

Friction footer:
- Trouble: trivial `clgp` makes two general-spec
  steps degenerate (dlog table, generator-ideal
  probe) and one STOP reason (`no_gamma`)
  unreachable; left unwritten, a slot either
  improvises substitutes mid-run or STOPs
  `c2_reject` on a literal reading of §2.2, and a
  failed extraction could be misreported as
  mathematical `no_gamma` when it actually
  contradicts the GRH-labelled presentation.
- Smallest fixing rule: write the degenerate branch
  into the brief before CAS — entry condition
  (`clgp` print equals `[1,[],[]]`), probe
  substitute, amended terminal lines — and classify
  extraction failure as `c2_reject`/audit, never
  `no_gamma`, whenever triviality was asserted.
- Measure: slot log shows the `clgp` print, both
  probe equalities, `dlog=vacuous`, and exactly one
  §4 terminal line with matching `EXIT:0/1/124`;
  any `no_gamma` line, vector table, or `S_K`
  ordering in this branch means the brief was not
  followed and the output is void.
