# swarm95 — C13 C0: `idealprimedec(nf,269)` / `P_twin` identification spec

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/
downloads, no CAS run by author, nothing dispatched.
This is the exact production spec for the missing C0
artefact (`drafts/swarm95_c13_input_pins.md` §3, owed by
`drafts/swarm95_c13_gamma_light_spec.md` §0(c) and consumed
by `drafts/swarm95_c13_clgp_vacuous.md` §§2/4 as
"C0-identified `P_twin`"). It authorizes no run by itself:
dispatch still needs the light-spec §1 gate (recorded
`DECISION c13_gamma route=light-only`, sign-offs, named
light cap). C0 buys prime identification only — no `γ`,
no column, nothing discharged. Labels verbatim: `[269]`,
GRH, `delta_paid=0`, `poitou_owed=1`, `grh=1`. H2 OPEN.

## 1. Inputs (pinned, verify before CAS)

Field/order conventions verbatim from input pins §2
(exporter θ-basis; `θ` a root of `g`, never `z = 1/θ`):

```
g = x^25 + 4*sum(i=0,24,x^i);
nf = nfinit(g);
```

C0 is `nf`-only: **no `bnfinit`** (hence no `clgp` print,
no discrete log, no extraction in this slot — those are
the vacuous-branch slot, gated on this artefact), and no
`bnfsunit`/`bnfcertify` call anywhere. Slot log opens with
the export/exporter sha re-verification (input pins §1:
export `b7140d91…`, exporter `2219851f…`) and the named
light cap quoted from the brief; unnamed cap or sha
mismatch = STOP `reason=input_pin` before CAS (light
spec §§1.2/5). This spec sets no cap number and raises
none; caps frozen.

Forbidden throughout: Dedekind at 269 (269 is an index
prime, `index = 1101824 = 2^12·269`; the `g mod 269`
factor type `[(1,2),(23,1)]` is **not** the splitting
type and must never be quoted as one — probe §0);
power-basis reduction mod 269 anywhere; identifying
`P_twin` by assumed list position instead of §3 checks.

## 2. Enumeration: `idealprimedec(nf, 269)`

Single call, maximal order:

```
primes = idealprimedec(nf, 269);
c = #primes;
```

Record in the artefact, in returned order (do not sort —
downstream refers to `P_twin` by its index in this list):
for each `i = 1..c`, the pair `(e_i, f_i)` and the full
prime-ideal datum as returned (HNF/generators verbatim,
sufficient to reconstruct the ideal without rerunning).
Machine-checked, all required:

1. `Σ_i e_i·f_i = 25` (`[K:Q] = 25`).
2. Every `e_i = 1` (269 unramified in `K`; any `e_i > 1`
   contradicts `v_269(disc K) = 0` on record — STOP, §5,
   not a rounding issue).
3. `N(P_i) = 269^{f_i}` for each `i` (norm check tying
   the recorded ideal datum to its claimed `f_i`).
4. Some `f_i` odd (forced by `Σ f_i = 25` given (2);
   record which — norm-surjectivity witness, probe P0.3).

`c` and the type list `[(e_1,f_1),…,(e_c,f_c)]` are
outputs, not pins: neither is known on record, and any
value satisfying (1)–(4) is admissible at this step.

## 3. `P_twin` identification (conjunction, all checked)

`β₀ = 14 − θ`, represented in `nf` as the polynomial
`14 − x`. Candidate selection and checks, exact ideal
arithmetic in the maximal order only:

1. **Uniqueness of `f = 2`.** Exactly one index `t` with
   `f_t = 2`. Zero or ≥2 such primes contradicts the
   on-record "unique `f = 2` prime" (light spec §0,
   probe P0.2): STOP `reason=prime_mismatch` (§5) — do
   not disambiguate among several `f = 2` primes by the
   congruence check and proceed; that would silently
   rewrite the premise downstream slots rely on.
2. **Congruence.** `θ ≡ 14 (mod P_twin)`, checked as
   `idealval(nf, 14 − x, primes[t]) ≥ 1`, i.e.
   `β₀ ∈ P_twin` as maximal-order ideals. No residue
   computation in the power basis, no `g mod 269` root
   reading.
3. **β₀ valuations (sharp form of (2)).**
   `v_{P_twin}(β₀) = 1` exactly, and `v_{P_i}(β₀) = 0`
   for every `i ≠ t`, each by `idealval(nf, 14 − x,
   primes[i])`, full valuation vector recorded verbatim
   in list order. (2) is the `≥ 1` component of the
   first equality; both are recorded so a slot cannot
   pass on congruence alone with `v ≥ 2`, nor on
   valuations at an unnamed prime.
4. **Norm cross-check.** `Σ_i f_i·v_{P_i}(β₀) = 2`
   (probe P0.2: `= v_269(f(14)/4)`, audit §2 arithmetic
   reproduced by machine). Given (3) this reads
   `2·1 + Σ_{i≠t} f_i·0 = 2`; it is recorded as an
   independent arithmetic line, not derived in prose.

`P_twin := primes[t]` with `t`, `(e_t,f_t) = (1,2)`,
`N(P_twin) = 269²` recorded. This index-plus-datum pair
is the artefact downstream extraction consumes
(`bnfisprincipal(bnf, P_twin)`, vacuous §2); a bare
"`f = 2` prime exists" claim without `t` and the ideal
datum does not satisfy C0.

## 4. Independent cross-check (`factorpadic`)

No-Dedekind second route (probe P0.4, light spec §0(c)):
`factorpadic(g, 269, 10)`, factor degrees only. Required:
the multiset of `Q_269`-factor degrees equals the
multiset `{f_1,…,f_c}` from §2 (valid because every
`e_i = 1`; if §2(2) failed the slot has already STOPped
and this comparison is not to be attempted as a rescue).
Record both multisets verbatim. Agreement of the two
routes is the verifier content; a bare `idealprimedec`
printout alone is not C0. `factorpadic` output is used
for degrees only — no local factor, root, or `θ ≡ 14`
reading is taken from it (that is §3, maximal order).

## 5. Acceptance RESULT/EXIT

Exactly one terminal line. Success (identification only;
buys the C0 artefact, discharges nothing):

```
RESULT c13_269_primes c=<c> types=<[(e1,f1),...]> twin_idx=<t> twin_f=2 beta0_val_twin=1 beta0_val_other=0 factorpadic_degrees_match=1 ok=1
EXIT:0
```

Failures, ceiling `dim Sel_L ∈ {2,3}` unchanged:

```
RESULT c13_269_primes STOP reason=input_pin        # sha/cap/decision gate absent or mismatched; no CAS run
RESULT c13_269_primes STOP reason=prime_mismatch   # Σ e_i f_i != 25, some e_i > 1, N(P_i) != 269^f_i, f=2 count != 1, θ != 14 mod P_twin, β₀ valuation vector != (1 at t, 0 else), Σ f_i v_i != 2, or factorpadic degrees != {f_i}
RESULT c13_269_primes STOP reason=timeout          # + EXIT:124, cost class, never converted, no retry at higher cap
EXIT:1
```

`prime_mismatch` is mathematical/machinery STOP-for-audit:
it contradicts on-record arithmetic (unramified, unique
`f = 2`, `v_{P_twin}(β₀) = 1`) and must not be routed to
a heavier computation, a different prime, or a relaxed
check inside the slot. Void conditions (`EXIT:1`, hold
stands, output void regardless of other lines):
missing/duplicated terminal line; any
`bnfinit`/`bnfsunit`/`bnfcertify` call; any Dedekind or
power-basis-mod-269 step, including quoting
`[(1,2),(23,1)]` as splitting type; sorted/reordered
prime list; `P_twin` named without `t` + ideal datum.
Artefact (sha256 printed in log): pinned input shas and
cap, `g`/`nfinit` lines as run, full §2 list with ideal
data, `c`, type list, `Σ e_i f_i` and `e_i = 1` checks,
`t`, congruence and full β₀ valuation vector,
`Σ f_i v_i` line, `factorpadic` degrees and match check.

## 6. Ceilings and labels — unchanged

C0 itself (`nfinit` + `idealprimedec` + `idealval` +
`factorpadic` degrees) is exact maximal-order arithmetic
and introduces no new GRH strength; it also removes
none. `[269]`, GRH, `delta_paid=0`, `poitou_owed=1`,
`grh=1` all survive a C0 `ok=1`: the ambient export and
any `bnf`/`clgp=[1,[],[]]` presentation remain
GRH-labelled (`bnfcertify EXIT:124 @3600s` stands, no
rerun), ceiling `dim Sel_L ∈ {2,3}` unchanged, and the
gamma extraction (vacuous §§2–4) plus final acceptance
(dim-2 `rank_rel=43 ker_rel=3 star_extra=1 ker_true=2` +
redundancy PASS + `sfin_reconfirm`
PASS-WITH-269-REDUNDANCY + `EXIT:0`, or dim-3 STOP +
`EXIT:1` with explicit `ξ`) are separate slots, untouched
here. Forbidden claims at C0 stage: "`[269]` discharged",
"dim Sel_L = 2", "`γ` exists / column appended" (that
needs the extraction slot's C2, not prime identification),
"class group trivial" (no `bnf` was run), dropping any
label.

FOLD: C0 is exactly: pinned `g`, `nf = nfinit(g)` only
(no `bnf`), `idealprimedec(nf,269)` recorded in returned
order with ideal data, machine checks `Σ e_i f_i = 25`,
all `e_i = 1`, `N(P_i) = 269^{f_i}`; `P_twin` the unique
`f = 2` prime (index `t` recorded) with `θ ≡ 14 mod
P_twin` and β₀ valuation vector exactly `1` at `t`, `0`
elsewhere, `Σ f_i v_i(β₀) = 2`; `factorpadic(g,269,10)`
degrees matching `{f_i}`. One terminal line
`RESULT c13_269_primes … ok=1` + `EXIT:0`, or STOP
`input_pin|prime_mismatch|timeout` — ceiling and labels
intact, nothing discharged.

Friction footer:
- Trouble: C0 is referenced as an input by three drafts
  but was never run or saved (input pins §3), and its
  two identification facts (`f = 2`, `θ ≡ 14`) invite
  two distinct shortcuts — reading splitting type off
  `g mod 269` (Dedekind, invalid at the index prime) and
  picking whichever prime satisfies one check when the
  other fails — either of which hands the extraction
  slot a wrong or ambiguous `P_twin` that C2 would then
  "verify" against itself.
- Smallest fixing rule: C0 artefact must carry the full
  returned-order list with ideal data plus the
  conjunction checks (§3.1–3.4) as machine lines, and
  any premise failure (including `f = 2` count ≠ 1) is
  `prime_mismatch` STOP-for-audit, never in-slot
  disambiguation.
- Measure: slot log shows export/exporter sha match,
  zero `bnf*`/Dedekind/power-basis-mod-269 steps, the
  §2–§4 check lines verbatim, artefact sha256, and
  exactly one §5 terminal line with matching
  `EXIT:0/1/124`; a downstream slot citing `P_twin`
  without `twin_idx` + artefact sha means C0 was not
  consumed as specified and its output is void.
