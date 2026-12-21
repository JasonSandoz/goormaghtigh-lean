# swarm95 — C13 dispatch brief: C0 + light gamma (vacuous `clgp`)

Assembled dispatch-ready brief from
`drafts/swarm95_c13_c0_spec.md` (C0) and
`drafts/swarm95_c13_clgp_vacuous.md` (light gamma,
amending `drafts/swarm95_c13_gamma_light_spec.md` §§2–5).
Scope ONLY this file. Light only: no Lean/git/heavy/GHA/
downloads, no CAS run by author, nothing dispatched by
this file. One slot, two gated phases: Phase A (C0 prime
identification) then, only on C0 `ok=1`, Phase B (light
gamma extraction). Each phase emits exactly one terminal
`RESULT` line; if Phase A STOPs, Phase B does not run and
emits no line. Labels verbatim throughout: `[269]`, GRH,
`delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 0. Decision lines main must record BEFORE dispatch

Dispatch is void until main records all of the following
verbatim (filled, no placeholders) in the slot brief/log
header. This brief sets no cap number and raises none;
caps frozen. Any line missing, placeholder left unfilled,
or value mismatched at slot start = STOP
`reason=input_pin` before any CAS.

```
DECISION c13_gamma route=light-only
DECISION c13_gamma cap_light=<N>s cap_name=<name> cap_source=<where named>
DECISION c13_gamma signoff_c0_spec=<name/date> signoff_clgp_vacuous=<name/date>
DECISION c13_gamma pins export_sha256=<full sha256> exporter_sha256=<full sha256>
```

- `route=light-only` is the light-spec §1 gate: no heavy
  route, no `bnfsunit`, no `bnfcertify` (its
  `EXIT:124 @3600s` stands, no rerun), no escalation
  inside the slot. Cost stops return for the pricing §4
  `heavy-C|B|D` decision; mathematical/machinery stops
  return for audit. Neither is decided in-slot.
- Cap naming: one named light cap (`cap_name` +
  `cap_light=<N>s`) covering the slot, quoted in the log
  header before CAS. Unnamed cap = `input_pin` STOP.
  Timeout at that cap = `reason=timeout` + `EXIT:124`,
  cost class, never converted, no retry at a higher cap.
- Pins: full sha256s recorded by main; expected prefixes
  export `b7140d91…`, exporter `2219851f…` (input pins
  §1). Slot log opens with sha re-verification against
  these; mismatch = `input_pin` STOP before CAS. A
  prefix-only pin in the dispatch header is not filled.

## 1. Pinned inputs (both phases)

Exporter θ-basis conventions verbatim (`θ` a root of
`g`, never `z = 1/θ`):

```
g = x^25 + 4*sum(i=0,24,x^i);
nf = nfinit(g);
```

Phase B additionally, and only after C0 `ok=1`:

```
bnf = bnfinit(g);
```

Forbidden throughout: Dedekind at 269 (269 is an index
prime, `index = 1101824 = 2^12·269`; `g mod 269` factor
type `[(1,2),(23,1)]` is **not** the splitting type and
must never be quoted as one); power-basis reduction mod
269 anywhere; `bnfsunit`/`bnfcertify` anywhere;
identifying `P_twin` by assumed list position; `β₀ =
14 − θ` as `γ` or as the appended column.

## 2. Phase A — C0: `idealprimedec(nf,269)` / `P_twin`

`nf`-only: **no `bnfinit`** in this phase (no `clgp`
print, no discrete log, no extraction). Single call,
maximal order, returned order preserved (do not sort —
Phase B refers to `P_twin` by index in this list):

```
primes = idealprimedec(nf, 269);
c = #primes;
```

Record for each `i = 1..c`: `(e_i, f_i)` and the full
prime-ideal datum as returned (HNF/generators verbatim,
sufficient to reconstruct without rerunning). Machine
checks, all required:

1. `Σ_i e_i·f_i = 25`.
2. Every `e_i = 1` (269 unramified; any `e_i > 1`
   contradicts `v_269(disc K) = 0` on record — STOP).
3. `N(P_i) = 269^{f_i}` for each `i`.
4. Some `f_i` odd (record which).

`c` and `[(e_1,f_1),…,(e_c,f_c)]` are outputs, not pins.

`P_twin` identification — conjunction, all checked,
exact maximal-order ideal arithmetic (`β₀` as `14 − x`):

1. Exactly one index `t` with `f_t = 2`. Zero or ≥2 =
   STOP `reason=prime_mismatch`; do not disambiguate
   among several `f = 2` primes by congruence.
2. `θ ≡ 14 (mod P_twin)`: `idealval(nf, 14 − x,
   primes[t]) ≥ 1`.
3. Full valuation vector recorded verbatim in list
   order: `v_{P_twin}(β₀) = 1` exactly, `v_{P_i}(β₀) =
   0` for all `i ≠ t`, each by `idealval`.
4. Norm cross-check as independent arithmetic line:
   `Σ_i f_i·v_{P_i}(β₀) = 2`.

Record `P_twin := primes[t]`, `t`, `(e_t,f_t) = (1,2)`,
`N(P_twin) = 269²`. Bare "`f = 2` prime exists" without
`t` + ideal datum does not satisfy C0.

Independent cross-check: `factorpadic(g, 269, 10)`,
degrees only; multiset of `Q_269`-factor degrees must
equal `{f_1,…,f_c}` (valid since every `e_i = 1`; if
check 2 failed the phase has already STOPped — no
rescue comparison). Record both multisets verbatim. No
local factor/root/`θ ≡ 14` reading from `factorpadic`.

Phase A terminal line — exactly one:

```
RESULT c13_269_primes c=<c> types=<[(e1,f1),...]> twin_idx=<t> twin_f=2 beta0_val_twin=1 beta0_val_other=0 factorpadic_degrees_match=1 ok=1
EXIT:0
```

```
RESULT c13_269_primes STOP reason=input_pin        # §0 gate/sha/cap absent or mismatched; no CAS run
RESULT c13_269_primes STOP reason=prime_mismatch   # Σ e_i f_i != 25, some e_i > 1, N(P_i) != 269^f_i, f=2 count != 1, θ != 14 mod P_twin, β₀ vector != (1 at t, 0 else), Σ f_i v_i != 2, or factorpadic degrees != {f_i}
RESULT c13_269_primes STOP reason=timeout          # + EXIT:124, cost class, never converted, no retry at higher cap
EXIT:1
```

`prime_mismatch` is STOP-for-audit: it contradicts
on-record arithmetic and must not be routed to a
heavier computation, different prime, or relaxed check
in-slot. C0 buys prime identification only — no `γ`,
no column, nothing discharged. Phase B starts only on
`ok=1` + `EXIT:0`, consuming `P_twin` by `twin_idx` +
Phase A artefact sha256.

## 3. Phase B — light gamma, vacuous `clgp` branch

Entry condition, machine-checked in-slot: recomputed
`bnf.clgp` printed verbatim and equal to `[1, [], []]`
exactly. Anything else: this branch is inapplicable,
STOP `reason=input_pin` (premise mismatch, re-brief
under the general light spec); do not improvise the
general §§2–3 solve, never print `no_gamma`.

What collapses (record, do not compute): `d = []`,
`v(P_twin) = []`, `dlog=vacuous`, solution `y = []`,
`s` all-zero (empty), `t = []`, `𝔰 = 1`, `𝔟 = 1`, so
`I = P_twin·𝔰·𝔟² = P_twin`. No `S_K` enumeration or
ordering, no log calls, no Smith/Hermite solve, no rank
certificate. `no_gamma` is deleted/unreachable in this
branch; printing it voids the run.

Convention probes, before trusting extraction (the
`bnfisprincipal(P_twin)` return is the extraction, not
a probe, and must not be cited as one):

1. `bnfisprincipal(bnf, (β₀))` returns `[]` and its
   generator `γ_β` satisfies `(γ_β) = (β₀)` exactly as
   maximal-order ideals (associates fine).
2. `bnfisprincipal(bnf, (1))` returns `[]` with unit
   generator, `(γ_1) = (1)` checked exactly.
3. Log: `d=[]`, generator order empty, sign/moduli
   convention vacuous — none may be invented downstream.

Either probe failing = STOP `reason=c2_reject`.

Extraction: single call `bnfisprincipal(bnf, P_twin)`
with C0-identified `P_twin`. Returned exponent vector
must be `[]`; returned generator is candidate `γ`,
coefficients + denominators recorded verbatim.

C2, unchanged and load-bearing alone — none skippable
as "vacuous": exact `(γ) = P_twin` in the maximal
order; `φ(γ) = e_twin`; `γ ∉ U_S` via `φ`; `β₀`
negative control must reject (acceptance voids all
output, STOP `reason=c2_reject`); `|Nγ| = 269²` forced
(any other `|Nγ|` is `c2_reject`). Sign not forced:
`norm=square|adjusted|unnormalized` per light spec
§4.4 verbatim; negative sign ⇒ squarefree part `−1`,
handled there, never grounds to discard `γ`.

Phase B terminal line — exactly one (C1 stage only;
buys the 46th column, discharges nothing):

```
RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
EXIT:0
```

```
RESULT c13_269_gamma STOP reason=input_pin       # clgp != [1,[],[]], or sha/artefact/C0 absent/mismatched
RESULT c13_269_gamma STOP reason=c2_reject       # probe failure, bnfisprincipal(P_twin) error/no generator/non-[] vector, C2 failure, |Nγ| != 269^2, or β₀ control accepted
RESULT c13_269_gamma STOP reason=bnfsunit_gate   # cost: recomputation/extraction past named light cap; decision owed
RESULT c13_269_gamma STOP reason=timeout         # + EXIT:124, cost class, never converted
EXIT:1
```

Extraction failure under asserted trivial `clgp`
contradicts the GRH-labelled presentation or the
machinery: `c2_reject`, STOP-for-audit, never
`no_gamma`. No failure escalates inside the slot.

## 4. Artefact and void conditions

Artefact (sha256 printed in log): §0 decision lines as
recorded, pinned input shas and named cap, `g`/`nfinit`
(and Phase B `bnfinit`) lines as run; Phase A full
returned-order prime list with ideal data, `c`, type
list, `Σ e_i f_i` / `e_i = 1` / norm checks, `t`,
congruence and full β₀ valuation vector, `Σ f_i v_i`
line, `factorpadic` degrees + match check; Phase B
`clgp` print, both probe outcomes, `d=[]` /
`v(P_twin)=[]` / `y=[]` / `s` empty / `t=[]`,
`𝔰 = 𝔟 = 1`, `γ` coefficients/denominators (raw and,
if adjusted, final), `Nγ` with sign, C2 and
`β₀`-control outcomes.

Void (`EXIT:1`, hold stands, output void regardless of
other lines): missing/duplicated terminal line in
either phase, or a Phase B line after a Phase A STOP;
any `bnfinit` in Phase A; any `bnfsunit`/`bnfcertify`
call; any Dedekind or power-basis-mod-269 step,
including quoting `[(1,2),(23,1)]` as splitting type;
sorted/reordered prime list; `P_twin` named without
`twin_idx` + ideal datum + artefact sha; `no_gamma`
line, dlog vector table, or `S_K` ordering in Phase B;
`β₀` as `γ`/column; §0 gate unfilled at CAS start.

## 5. Ceilings and labels — unchanged

C0 is exact maximal-order arithmetic introducing no new
GRH strength and removing none; `clgp=[1,[],[]]` from
`bnfinit` is GRH-CONDITIONAL at the same strength the
export relies on, and even a C2-verified `(γ) =
P_twin` claims no label change in this slot. `[269]`,
GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1` all
survive either phase's `ok=1`/`c2_ok=1`; ceiling
`dim Sel_L ∈ {2,3}` unchanged; ambient exported
`U_S`/`M` data remains GRH-labelled. Final acceptance
(dim-2 `rank_rel=43 ker_rel=3 star_extra=1 ker_true=2`
+ redundancy PASS + `sfin_reconfirm`
PASS-WITH-269-REDUNDANCY + `EXIT:0`, or dim-3 STOP +
`EXIT:1` with explicit `ξ`) is a separate slot,
untouched here. Forbidden claims at either stage:
"`[269]` discharged", "dim Sel_L = 2", "class group
trivial unconditionally"; at Phase A also "`γ` exists /
column appended"; at Phase B also "γ column appended";
dropping any label.

FOLD: dispatch only after main records the §0 lines
(`route=light-only`, named light cap, sign-offs, full
export/exporter sha256s); Phase A `nf`-only C0 —
`idealprimedec(nf,269)` in returned order with ideal
data, `Σ e_i f_i = 25`, all `e_i = 1`, `N(P_i) =
269^{f_i}`, unique `f = 2` `P_twin` at recorded `t`
with `θ ≡ 14 mod P_twin`, β₀ vector `1` at `t` / `0`
else, `Σ f_i v_i = 2`, `factorpadic` degrees matching
`{f_i}` — one `RESULT c13_269_primes … ok=1` +
`EXIT:0` or STOP `input_pin|prime_mismatch|timeout`;
only then Phase B — `clgp=[1,[],[]]` entry print,
`(β₀)` + `(1)` probes, vacuous dlog/solve (`𝔰 = 𝔟 =
1`), `γ` from `bnfisprincipal(bnf, P_twin)`, C2
`(γ) = P_twin` + `β₀` rejection + `|Nγ| = 269²` — one
`RESULT c13_269_gamma route=light clgp=[1,[],[]]
dlog=vacuous … c2_ok=1` + `EXIT:0` or STOP
`input_pin|c2_reject|bnfsunit_gate|timeout`, `no_gamma`
deleted; ceiling `dim Sel_L ∈ {2,3}` and all labels
intact, nothing discharged.

Friction footer:
- Trouble: C0 and the vacuous branch live in separate
  drafts with separate gates, so a combined slot can
  silently merge them — running `bnfinit` before/without
  C0 identification, treating the extraction return as
  its own convention probe, or dispatching on prefix
  shas / an unnamed cap because each draft mentions the
  gate only in passing.
- Smallest fixing rule: one brief, two gated phases,
  §0 decision lines (route, named cap, sign-offs, full
  pins) recorded by main before CAS, Phase B consuming
  `P_twin` only by `twin_idx` + Phase A artefact sha,
  exactly one terminal line per phase.
- Measure: slot log opens with the four filled §0
  lines and sha re-verification, shows Phase A checks
  before any `bnfinit`, `clgp` print before probes
  before extraction, artefact sha256, and exactly the
  §2/§3 terminal lines with matching `EXIT:0/1/124`;
  any Phase B output after a Phase A STOP, placeholder
  in §0, or `P_twin` cited without `twin_idx` means the
  brief was not followed and output is void.
