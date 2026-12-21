# swarm98 — C13 C0 + gamma artefact production spec (exact)

- Date: 2026-12-21. Light EXECUTE only: no git/Lean/heavy/GHA/downloads,
  no CAS run by author, nothing dispatched. This file is the production
  spec for the two artefacts whose absence blocks dim-2 discharge at
  `drafts/swarm97_c13_dim2_acceptance.md` §0/§3 gap 1 (no `c0`-,
  `gamma`-, `269_primes`- or `269_gamma`-named non-md file; hence no
  `c0_artefact_sha256`/`gamma_artefact_sha256`, no verbatim terminal
  lines to consume). It consolidates, without altering,
  `drafts/swarm95_c13_dispatch_brief.md` (one slot, two gated phases),
  `drafts/swarm95_c13_c0_spec.md` (Phase A), and the vacuous-`clgp`
  Phase B amending `drafts/swarm95_c13_gamma_light_spec.md` §§2–5.
- Ceiling/labels unchanged by either artefact, verbatim: `ker M ⊆ Sel_L`,
  `dim Sel_L ∈ {2,3}` given GRH + B2a, `[269]`, GRH, `delta_paid=0`,
  `poitou_owed=1`, `grh=1`. H2 OPEN. C0 buys prime identification only;
  gamma buys the 46th column only; neither discharges `[269]`, neither
  prints any final-acceptance (§3 dim-2 / §4 dim-3) line.

## 0. Entry gate — STOP until filled; cap frozen, none set here

Dispatch is void until main records all four lines verbatim, filled
(no placeholders), in the slot brief/log header. Any line missing,
placeholder unfilled, or value mismatched at slot start =
`RESULT c13_269_primes STOP reason=input_pin` + `EXIT:1` before any CAS,
Phase B emits no line.

```
DECISION c13_gamma route=light-only
DECISION c13_gamma cap_light=<N>s cap_name=<name> cap_source=<where named>
DECISION c13_gamma signoff_c0_spec=<name/date> signoff_clgp_vacuous=<name/date>
DECISION c13_gamma pins export_sha256=<full sha256> exporter_sha256=<full sha256>
```

- **Cap: STOP — no filled cap is on record.** Every sheet sets no cap
  number and raises none (dispatch brief §0, C0 spec §1, light spec
  §1.2); a grep of `drafts/*.md` for a filled `cap_light=` /
  recorded `DECISION c13_gamma` finds only the templates above.
  This spec invents no number: naming the existing frozen light cap
  (wall-clock + memory envelope, `cap_name` + `cap_source`) is
  main/Jason's. Unnamed cap = `input_pin` STOP. Timeout at the named
  cap = `reason=timeout` + `EXIT:124`, cost class, never converted,
  no retry at a higher cap. A cap raise needs Jason.
- **Sha pins: resolved by prefix match, full values verified here**
  (light `sha256sum`, 2026-12-21; re-verify at log open, mismatch =
  `input_pin` STOP before CAS; prefix-only pin = unfilled):
  ```
  b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e  drafts/c13_selmer_export.json      (80,645 B; matches expected prefix b7140d91…)
  2219851f18eef6dab0cdd1343d42cd638e25cb366028b89efbec27577e68d807  drafts/c13_selmer_fast_json.gp    (56,449 B; matches expected prefix 2219851f…)
  ```
  This closes swarm97 §3 gap 3's exporter ambiguity: the
  `2219851f…` pin names `c13_selmer_fast_json.gp`, **not**
  `drafts/c13_selmer_export.gp` (29,157 B, sha256
  `a115bd7080da9ac5c55c341f0d92cd2f735884ffa96bd8d6a637a60602b9ce4f`,
  prefix mismatch — do not pin or substitute it).
  `drafts/stoll_q_c13_export.json` is the Stoll/cond2 export, not
  this pin — do not substitute. `drafts/branchB_c13_269_audit.py`
  (3,116 B) is an audit candidate only, neither artefact.
- `route=light-only`: no heavy route, no `bnfsunit`, no
  `bnfcertify` (historical `EXIT:124 @3600s` stands, no rerun/conversion),
  no escalation in-slot. Cost stops return for the pricing §4
  `heavy-C|B|D` decision; mathematical/machinery stops return for
  audit; neither is decided in-slot.

## 1. Pinned inputs (both phases)

Exporter θ-basis conventions verbatim (`θ` a root of `g`, never
`z = 1/θ`); mathematical pins on record, not recomputed:
`K = Q(θ)`, `[K:Q] = 25`;
`S_fin = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]`;
exported ambient `U_S` dim 45, `M` 45×45 rank 43,
`ker M = ⟨α₀, α₁⟩`; `index = 1101824 = 2^12·269`, 269 unramified,
model-bad, index prime; `β₀ = 14 − θ`, `v_{P_twin}(β₀) = 1` at the
unique `f = 2` prime `P_twin | 269`, `v_P(β₀) = 0` at other `P | 269`.

```
g = x^25 + 4*sum(i=0,24,x^i);
nf = nfinit(g);
```

Phase B additionally, and only after C0 `ok=1`: `bnf = bnfinit(g);`

Forbidden throughout, attested in log: Dedekind at 269 (`g mod 269`
factor type `[(1,2),(23,1)]` is **not** the splitting type, never
quoted as one); power-basis reduction mod 269 anywhere;
`bnfsunit`/`bnfcertify` anywhere; identifying `P_twin` by assumed
list position; `β₀ = 14 − θ` as `γ` or as the appended column;
delta_class bound / owed Poitou row / C13 descent conclusion as
inputs; silent field/order/basis drift.

## 2. Phase A — C0 artefact: `idealprimedec(nf,269)` / `P_twin`

`nf`-only: **no `bnfinit`** in this phase (no `clgp` print, no
discrete log, no extraction). Single call, maximal order, returned
order preserved (do not sort — Phase B and final acceptance refer
to `P_twin` by index in this list):

```
primes = idealprimedec(nf, 269);
c = #primes;
```

Record for each `i = 1..c`: `(e_i, f_i)` and the full prime-ideal
datum as returned (HNF/generators verbatim, sufficient to
reconstruct the ideal without rerunning). Machine checks, all required:

1. `Σ_i e_i·f_i = 25`.
2. Every `e_i = 1` (269 unramified; any `e_i > 1` contradicts
   `v_269(disc K) = 0` on record — STOP, not a rounding issue).
3. `N(P_i) = 269^{f_i}` for each `i`.
4. Some `f_i` odd (forced by `Σ f_i = 25` given (2); record which —
   norm-surjectivity witness).

`c` and `[(e_1,f_1),…,(e_c,f_c)]` are outputs, not pins; any value
satisfying (1)–(4) is admissible at this step.

`P_twin` identification — conjunction, all checked, exact
maximal-order ideal arithmetic (`β₀` as polynomial `14 − x`):

1. Exactly one index `t` with `f_t = 2`. Zero or ≥2 =
   `STOP reason=prime_mismatch`; do not disambiguate among several
   `f = 2` primes by congruence (that rewrites the downstream premise).
2. `θ ≡ 14 (mod P_twin)`: `idealval(nf, 14 − x, primes[t]) ≥ 1`.
   No power-basis residue computation, no `g mod 269` root reading.
3. Full β₀ valuation vector recorded verbatim in list order:
   `v_{P_twin}(β₀) = 1` exactly, `v_{P_i}(β₀) = 0` for all `i ≠ t`,
   each by `idealval(nf, 14 − x, primes[i])`.
4. Norm cross-check as independent arithmetic line:
   `Σ_i f_i·v_{P_i}(β₀) = 2`.

Record `P_twin := primes[t]`, `t`, `(e_t,f_t) = (1,2)`,
`N(P_twin) = 269²`. Bare "`f = 2` prime exists" without `t` + ideal
datum does not satisfy C0.

Independent cross-check: `factorpadic(g, 269, 10)`, degrees only;
multiset of `Q_269`-factor degrees must equal `{f_1,…,f_c}` (valid
since every `e_i = 1`; if check 2 failed the phase has already
STOPped — no rescue comparison). Record both multisets verbatim.
No local factor/root/`θ ≡ 14` reading from `factorpadic`.

Phase A terminal line — exactly one, verbatim:

```
RESULT c13_269_primes c=<c> types=<[(e1,f1),...]> twin_idx=<t> twin_f=2 beta0_val_twin=1 beta0_val_other=0 factorpadic_degrees_match=1 ok=1
EXIT:0
```

Failures (ceiling `dim Sel_L ∈ {2,3}` unchanged):

```
RESULT c13_269_primes STOP reason=input_pin        # §0 gate/sha/cap absent or mismatched; no CAS run
RESULT c13_269_primes STOP reason=prime_mismatch   # Σ e_i f_i != 25, some e_i > 1, N(P_i) != 269^f_i, f=2 count != 1, θ != 14 mod P_twin, β₀ vector != (1 at t, 0 else), Σ f_i v_i != 2, or factorpadic degrees != {f_i}
RESULT c13_269_primes STOP reason=timeout          # + EXIT:124, cost class, never converted, no retry at higher cap
EXIT:1
```

`prime_mismatch` is STOP-for-audit (contradicts on-record
arithmetic); never routed to heavier computation, a different
prime, or a relaxed check in-slot. Phase B starts only on
`ok=1` + `EXIT:0`, consuming `P_twin` by `twin_idx` + Phase A
artefact sha256 (§4) — never re-derived, never by list position alone.

## 3. Phase B — gamma artefact: light extraction, vacuous `clgp`

Entry condition, machine-checked in-slot: recomputed `bnf.clgp`
printed verbatim and equal to `[1, [], []]` exactly. Anything else:
this branch is inapplicable, `STOP reason=input_pin` (premise
mismatch, re-brief under the general light spec §§2–3); do not
improvise the general solve, never print `no_gamma` (deleted/
unreachable in this branch; printing it voids the run).

What collapses (record, do not compute): `d = []`, `v(P_twin) = []`,
`dlog=vacuous`, solution `y = []`, `s` all-zero (empty), `t = []`,
`𝔰 = 1`, `𝔟 = 1`, so `I = P_twin·𝔰·𝔟² = P_twin`. No `S_K`
enumeration/ordering, no log calls, no Smith/Hermite solve, no rank
certificate. (General-branch target, for the record only:
`(γ) = P_twin·𝔰·𝔟²`; here it collapses to `(γ) = P_twin`.)

Convention probes, before trusting extraction (the
`bnfisprincipal(P_twin)` return is the extraction, not a probe, and
must not be cited as one):

1. `bnfisprincipal(bnf, (β₀))` returns `[]` and its generator `γ_β`
   satisfies `(γ_β) = (β₀)` exactly as maximal-order ideals.
2. `bnfisprincipal(bnf, (1))` returns `[]` with unit generator,
   `(γ_1) = (1)` checked exactly.
3. Log: `d=[]`, generator order empty, sign/moduli convention
   vacuous — none may be invented downstream.

Either probe failing = `STOP reason=c2_reject`.

Extraction: single call `bnfisprincipal(bnf, P_twin)` with the
C0-identified `P_twin` (by `twin_idx` + C0 artefact sha). Returned
exponent vector must be `[]`; returned generator is candidate `γ`,
coefficients + denominators recorded verbatim. No hand-adjustment
by units/`U_S` elements except the recorded norm adjustment below.
Re-deriving `γ` downstream, re-running extraction, or substituting
`β₀` for `γ` voids any consuming slot.

C2, unchanged and load-bearing alone — none skippable as "vacuous",
exact ideal arithmetic in the maximal order, independent of the
solver path: `(γ) = P_twin` exactly; `φ(γ) = e_twin`; `γ ∉ U_S`
via `φ`; `|Nγ| = 269²` forced (any other `|Nγ|` is `c2_reject`);
`β₀` negative control must reject (acceptance voids all output,
`STOP reason=c2_reject`, audit before rerun). Consumed C2 content
downstream: `(γ) = P_twin`, `|Nγ| = 269²`, `φ(γ) = e_twin`,
`γ ∉ U_S`, `β₀` control rejected; `γ` consumed only by
coefficients/denominators + artefact sha.

Norm normalization (optional, recorded; light spec §4.4): if
`Nγ ∈ Q*²`, `norm=square`. Else if the squarefree part lies in
`N(U_S)` per exported norm rows, may replace `γ ← γ·a`,
`a ∈ U_S` recorded explicitly, re-run C2 on the product,
`norm=adjusted`. Else keep `γ` as extracted, `norm=unnormalized`.
Sign not forced (negative ⇒ squarefree part `−1`). All three are
acceptance-eligible; discarding `γ` for norm reasons is forbidden.

Phase B terminal line — exactly one, verbatim (`c2_ok=1` required):

```
RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1
EXIT:0
```

Failures (ceiling/labels unchanged; fall-through only per a newly
recorded pricing §4 `heavy-C|B|D` decision, never in-slot):

```
RESULT c13_269_gamma STOP reason=input_pin       # clgp != [1,[],[]], or sha/artefact/C0 absent/mismatched
RESULT c13_269_gamma STOP reason=c2_reject       # probe failure, bnfisprincipal(P_twin) error/no generator/non-[] vector, C2 failure, |Nγ| != 269^2, or β₀ control accepted
RESULT c13_269_gamma STOP reason=bnfsunit_gate   # cost: recomputation/extraction past named light cap; decision owed
RESULT c13_269_gamma STOP reason=timeout         # + EXIT:124, cost class, never converted
EXIT:1
```

Extraction failure under asserted trivial `clgp` contradicts the
GRH-labelled presentation or the machinery: `c2_reject`,
STOP-for-audit, never `no_gamma`. Cost failure (`bnfsunit_gate`,
`timeout`) is the only class that may route to a heavy-C/B
decision; mathematical failure (`c2_reject`, `prime_mismatch`)
must not route to `bnfsunit`.

## 4. Artefacts emitted (two, separately sha-pinned) + void conditions

Production emits **two separately hashable artefacts** (the dispatch
brief's single log may carry both, but final acceptance pins them
separately — swarm97 §0), each sha256 printed in the log:

- **C0 artefact** → pinned downstream as
  `DECISION c13_final_acceptance c0_artefact_sha256=<full sha256>`:
  §0 decision lines as recorded, pinned input shas (§0 full values)
  and named cap, `g`/`nfinit` lines as run; full returned-order
  prime list with ideal data, `c`, type list, `Σ e_i f_i` / `e_i = 1`
  / `N(P_i)` / odd-`f_i` checks; `twin_idx`, congruence and full β₀
  valuation vector, `Σ f_i v_i` line; `factorpadic` degrees + match
  check; the verbatim `RESULT c13_269_primes … ok=1` line + `EXIT:0`.
- **Gamma artefact** → pinned downstream as
  `DECISION c13_final_acceptance gamma_artefact_sha256=<full sha256>`:
  §0 lines, C0 artefact sha + consumed `RESULT c13_269_primes …`
  line verbatim, `bnfinit` line as run; `clgp=[1,[],[]]` print;
  both probe outcomes; `d=[]` / `v(P_twin)=[]` / `y=[]` / `s` empty /
  `t=[]`, `𝔰 = 𝔟 = 1`; `γ` coefficients/denominators (raw and, if
  adjusted, final, with `a` explicit), `Nγ` with sign, `norm=`;
  C2 and `β₀`-control outcomes; the verbatim
  `RESULT c13_269_gamma route=light clgp=[1,[],[]] dlog=vacuous s=1 b=1 gamma_parity=e_twin norm=<square|adjusted|unnormalized> c2_ok=1`
  line + `EXIT:0`.

A bare solver/prime-list printout without the checks above is not
an artefact. Suggested filenames (slot's choice, recorded in log;
none exists yet): `drafts/c13_269_primes_artefact.*` and
`drafts/c13_269_gamma_artefact.*` — whatever names are chosen, the
full sha256s are what downstream pins cite, never the names alone.

Void (`EXIT:1`, hold stands, output void regardless of other
lines): missing/duplicated terminal line in either phase, or a
Phase B line after a Phase A STOP; §0 gate unfilled/mismatched at
CAS start (incl. unnamed cap, prefix-only sha); any `bnfinit` in
Phase A; any `bnfsunit`/`bnfcertify` call; any Dedekind or
power-basis-mod-269 step, including quoting `[(1,2),(23,1)]` as
splitting type; sorted/reordered prime list; `P_twin` named without
`twin_idx` + ideal datum + artefact sha; `no_gamma` line, dlog
vector table, or `S_K` ordering in Phase B; `β₀` as `γ`/column;
stale line carried over; any label dropped in claim lines.

Forbidden claims at either stage: "`[269]` discharged",
"`dim Sel_L = 2`" (with or without "unconditionally"), "class group
trivial unconditionally" (`clgp=[1,[],[]]` is GRH-conditional),
"γ column appended" (final-acceptance slot), at Phase A also
"`γ` exists"; H2 progress beyond the C13 `[269]` discharge.
Final acceptance remains a separate slot (swarm97 §§1–3):
reproduced-`M` control, `(★)`/`star_extra`, negative controls, then
fresh dim-2 terminal set — untouched here.

## Friction footer

- Friction: the two artefacts are spec-complete across three swarm95
  sheets but were never produced, and the gate that blocks them is
  invisible in each sheet read alone — every sheet says "named cap /
  full shas, set elsewhere", so a dispatcher can believe another
  sheet filled them (none did: cap still unnamed, and until this
  spec the exporter pin's file was ambiguous). Prefix shas
  (`b7140d91…`/`2219851f…`) additionally invite pinning the
  plausibly-named `c13_selmer_export.gp` instead of the
  prefix-matching `c13_selmer_fast_json.gp`.
- Smallest fixing rule: one production spec carrying the §0 gate
  verbatim with each field marked filled (full sha values above) or
  STOP (cap/sign-offs), two separately sha-pinned artefacts, and
  exactly one verbatim terminal line per phase; dispatch only when
  all four §0 lines print filled in the log header.
- Measure: a valid production log opens with the four filled §0
  lines + sha re-verification, shows Phase A checks before any
  `bnfinit`, `clgp` print before probes before extraction, both
  artefact sha256s, and exactly the §2/§3 terminal lines with
  matching `EXIT:0/1/124`; any Phase B output after a Phase A STOP,
  placeholder in §0, `P_twin`/`γ` cited without artefact sha, or a
  downstream pin naming `c13_selmer_export.gp` means this spec was
  bypassed and the output is void.
