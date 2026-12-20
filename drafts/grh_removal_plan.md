# GRH removal plan — H2 Selmer fields

Date 2026-12-19 ~20:40 PST. Scope: this file only. No Lean, no git,
no heavy CAS run by this agent; every run proposed below is for the
main agent's serialised CAS slot, one at a time, with timeout +
RESULT/EXIT line, per agents.md. Everything uncommitted (Jason).

Inputs trusted: `drafts/status_2040.md` (all Selmer done),
RESULT lines in `drafts/pari_20261219_*_selmer_fast*.log`,
`drafts/wall1_bnfcertify_semantics.md` (bnfinit/bnfcertify semantics,
PARI 2.15.4; Sage-env gp reported 2.17.4 in one toy audit — record
the binary/version that actually runs in every new log header),
`drafts/wall1_ker_bound_routes.md` (routes/kills, pre-Selmer),
field-data sheets `drafts/branchA_t*_field_data.md`,
`drafts/stoll_bypass_design.md` §3 (σ robustness scope).

## 0. What GRH actually conditions — and what it does not

`bnfinit` default is rigorous modulo GRH alone (no extra heuristic;
the pre-2.4.0 Bach-constant-0.3 regime is obsolete folklore, do not
quote it). GRH enters the Selmer pipeline at exactly three points,
all through the `bnf` of `K = Q[z]/(g_{2t})`,
`g_{2t} = z^{2t-1} + 4(z^{2t-2} + … + 1)`:

1. **Class group.** Computed `clgp` may be wrong if GRH fails.
   Ambient dim is `t + |S_K| + dim Cl_S(K)[2]`-shaped, so a missed
   2-part of `Cl_S(K)` means missing ambient generators.
2. **Fundamental units.** Computed units are guaranteed only to
   generate a finite-index subgroup of the full unit group. A
   2-part in that index means missing S-unit ambient generators.
3. **Discrete logs** (`bnfisprincipal`-type coordinates of ambient
   generators) inherit 1–2; flag-0 `bnf` also has precision caveats
   downstream — re-run `bnfinit(P,1)` before importing units or
   certifying.

GRH does **not** condition: local rows / Gram pairings / spans,
σ matrices and cond1, norm rows, Coleman series and gate rows,
spectral tail, t20/21 height+finite certificates, Jacobi sieve.
Those are unconditional given the ambient they were computed in.

**Stoll σ does not bypass this.** `stoll_bypass_design.md` §3:
the bypass is robust to `ker ψ ≠ 0` / uncertified `h_K` *provided*
the exported kernel contains the true Selmer group, i.e. ambient
exhaustiveness + local conditions necessary. Ambient exhaustiveness
is exactly points 1–2 above. So GRH removal = ambient
exhaustiveness, for both the rank-bound route and the σ route.
Anyone claiming "σ route needs no GRH removal" must first exhibit
an ambient whose exhaustiveness is proved without the `bnf`.

## 1. Inventory: every field, slack, certify status

Threshold = `t−3` (Exact-3). Slack = threshold − kerDim.
`log10|d_K|` from field-data sheets (estimates labelled there;
C7/C13/C19 from `wall1_bnfcertify_semantics.md` §4 ln values).

| field | deg | log10\|d_K\| | kerDim | thr | slack | clgp (GRH) | certify status |
|---|---|---|---|---|---|---|---|
| t6  | 11 | 15.9 | 3  | 3  | **0**  | trivial | not attempted |
| C7  | 13 | 21.3 | 1  | 4  | 3  | trivial | **full =1 in 3.8s, unconditional** |
| t8  | 15 | 25.9 | 3  | 5  | 2  | trivial | not attempted |
| t9  | 17 | 30.7 | 4  | 6  | 2  | **order 2** | not attempted |
| t10 | 19 | 35.5 | 2  | 7  | 5  | trivial | not attempted |
| t11 | 21 | 40.4 | 4  | 8  | 4  | trivial | not attempted |
| t12 | 23 | 45.5 | 7  | 9  | 2  | trivial | not attempted |
| C13 | 25 | 45.7 | 2  | 10 | 8  | trivial | **full EXIT:124 @3600s; quotient EXIT:124 @3600s** |
| t14 | 27 | 55.8 | 6  | 11 | 5  | trivial | not attempted |
| t15 | 29 | 60.1 | 5  | 12 | 7  | trivial | not attempted |
| t16 | 31 | 66.3 | 3  | 13 | 10 | trivial | not attempted; 2 iso rows owed separately |
| t17 | 33 | 71.7 | 5  | 14 | 9  | trivial | not attempted; 2 iso rows owed separately |
| t18 | 35 | 77.2 | 11 | 15 | 4  | trivial | not attempted |
| C19 (=t19 field) | 37 | 82.6 | 6 | 16 | 10 | trivial | not attempted; 1 iso row owed separately |

All σ full rank, cond1=1, every row. Iso-completion rows
(C19 1, t16 2, t17 2) are ALGEBRAIC-B2a and are a separate debt
from GRH; neither debt pays the other.

Calibration points for certify cost: success at log10|d_K| = 21.3
(C7, 3.8s full), failure at 45.7 (C13, >3600s full *and*
quotient). The cliff is somewhere in between and is currently
unmapped. Extrapolation across it is unreliable
(`wall1_bnfcertify_semantics.md` §4) — map it, don't guess it.

## 2. Reformulation: slack absorption (weaker than exactness)

We do not need `h_K = 1`, exact `clgp`, or full unit generation.
Define the **ambient defect**

```
δ = dim_{F2}(true ambient) − dim_{F2}(computed ambient)
  = (dim Cl_S(K)[2]_true − dim Cl_S(K)[2]_computed)
  + (2-part defect of computed S-units in true S-units mod squares)
```

(assuming computed ambient injects into true ambient — itself to
be stated/proved in the bridge, B1/B2a; if injection fails the
accounting below is void). Then true kerDim ≤ computed kerDim + δ,
so the rank-bound route closes unconditionally iff

```
δ ≤ slack        (per field, table §1)
```

and the σ route needs the analogous statement that no missing
ambient direction creates a `ker Σ` direction outside `⟨d0⟩` —
slack absorption does **not** automatically give that; σ-route
GRH removal needs either δ = 0 or a per-field check that the
possible missing directions (bounded by δ) cannot break cond1.
State which route each field's GRH removal is for.

Consequences:

- **t6 slack 0**: needs δ = 0 exactly. Fortunately t6 is the
  smallest field (log10|d_K| = 15.9 < C7's 21.3); full certify
  is the obvious first run and plausibly seconds.
- **Large-slack fields** (t16/C19 slack 10, t17 9, C13 8, t15 7)
  need only a *bound* on δ, not exactness — but no current route
  bounds δ at all for large fields (§5), so slack is headroom
  waiting for a bound, not progress by itself.
- **t9 clgp order 2** is already inside the computed ambient;
  quotient-certify there would prove true `Cl` is a quotient of
  `C2`, i.e. `dim Cl[2] ≤ 1` as computed — slack accounting
  unchanged, no redesign triggered. Nontrivial clgp is a
  measurement, not an abort (t9 exporter precedent).

## 3. Tiered certify ladder (main CAS slot, serialised)

Run ascending by log10|d_K| so each result calibrates the next
cap. One heavy CAS job at a time; pre-flight free memory / binary
+ version / `PATH=$HOME/miniforge3/envs/sage/bin:$PATH`; log header
self-describes tool, version, exact command incl. flags, start/end;
GP scripts function-wrapped in `main()`, end `quit;`, missing
RESULT line = failure even on EXIT:0.

Protocol per field:

1. `bnf = bnfinit(g, 1)` (exact compact units; flag 0 precision
   caveat). Print `clgp`, `#fu`, regulator; assert they match the
   Selmer log's values before certifying — mismatch = stop,
   diagnose, do not certify a different `bnf` than the exporter used.
2. **Full `bnfcertify(bnf)` first** while fields are small: =1
   settles class group *and* units (δ = 0) in one log line.
3. On timeout, **quotient `bnfcertify(bnf,1)`** in a separate
   capped slot: =1 settles the class-group half of δ only
   (true `Cl` is a quotient of computed; computed trivial ⇒
   `h_K = 1`; t9 ⇒ `dim Cl[2] ≤ 1`). Units remain uncertified —
   §4 then owns the rest of δ. Never report quotient =1 as
   "field certified".
4. Caps pre-registered, expiry = record and move up the ladder,
   never extend silently. Suggested caps (judgement, revise from
   measured cliff): t6/t8 600s, t9/t10 1800s, t11/t12 3600s.
   A field that expires at its cap is GRH-labelled until a
   Jason-level machine commitment says otherwise (C13 precedent:
   both routes EXIT:124 @3600s, pre-registered no-rerun).

Expected outcome (labelled guess): t6, t8 certify full; t9, t10
borderline; t11, t12 at/past the C13 cliff. Even the pessimistic
outcome converts 2–4 fields to unconditional and maps the cliff,
which is the input every §5 decision needs.

**C13 diagnostic before any rerun:** the two EXIT:124 logs contain
only clgp/start lines — no stage information. A short (≤600s)
diagnostic run with PARI debug output enabled and explicit
`parisize`, flag-1 `bnf`, exists to answer "which stage eats the
hour: generation check or unit-index saturation?" — quotient
expiring too suggests generation check, but that is inference,
not evidence. No blind longer rerun; longer = Jason decision with
the diagnostic in hand. Same diagnostic shape for C19 before
spending a quotient slot there (C13 precedent makes success
unlikely; a capped attempt is still the cheapest evidence).

## 4. Unit-index defect (the half quotient-certify doesn't pay)

If quotient =1 but full certify expires, remaining δ is the
2-part of `[U : U_computed]` (S-unit version analogous). Options,
in order:

1. **2-saturation check**: verify no element of `U ∖ U_computed`
   has square in `U_computed` (equivalently `U_computed` is
   2-saturated). This is exactly δ_unit = 0 and is weaker than
   full generation. Whether PARI exposes a usable primitive
   (`bnfsunit` / saturation routines) at these degrees is a
   research item — do not assert feasibility in a brief without
   a toy calibration (C7 first: known answer δ = 0).
2. **Index prime-divisor bound**: in Buchmann-style algorithms the
   computed unit index's prime divisors are constrained by the
   factor-base bound — if a citable statement gives "index is
   B-smooth / prime factors ≤ B1" for our `bnfinit` parameters,
   then ruling out the prime 2 specifically may be cheap even
   when full certification is not. Research item: find the exact
   statement + hypotheses before staffing; folklore here is how
   GRH labels get silently upgraded.
3. **Regulator lower bounds** (Zimmert/Friedman): `R_true =
   R_computed / index`. Computed regulators are huge (C13
   1.98e13, C19 7.53e26) and universal lower bounds at unit rank
   12/18 are tiny by comparison, so this bounds the index by an
   astronomically useless number. Listed to kill it: do not staff.
4. **Slack absorption**: δ_unit ≤ slack − δ_class suffices (§2).
   Any bound from 1–2 that lands inside slack closes the field
   for the rank-bound route even without δ = 0.

## 5. Large fields (t14–t18, C13, C19): no computational route today

These sit at/past the C13 cliff (log10|d_K| ≥ 45.7). Honest state:

- **Full/quotient certify**: C13 failed both at 3600s; larger
  fields are worse. Only lever is machine commitment (days,
  checkpointed, debug-instrumented) — Jason decision, §3
  diagnostic first. PARI certify is single-threaded; more cores
  don't help one field, but independent fields could run in
  parallel *if* memory allows (7.8 GiB total — parisize per job
  must be budgeted; serialised-CAS rule exists for a reason,
  relaxing it is a main-agent call with free-memory pre-flight).
- **Unconditional generation** (Minkowski/Zimmert presentation):
  infeasible, documented kill (`wall1_ker_bound_routes.md`
  Route 3). Minkowski bounds here are 1e14 (C13) to 1e28 (C19)
  and grow with t. Do not re-propose.
- **Analytic h_K bounds** (Louboutin/Odlyzko): documented dead
  end at these root discriminants (67–171). Do not re-propose.
- **Genus theory / ramification count**: false reasoning for
  non-Galois odd-degree K, documented trap (Route 5). The ≤6
  ramified primes do not bound `Cl[2]`. Do not re-propose.
- **Golod–Shafarevich + Shafarevich**: arithmetic updated with
  real slacks. Signature (1,t−1) gives `r − d ≤ t`, finite
  2-tower ⇒ `d² < 4(d+t)` ⇒ `d ≤ ⌊2 + 2√(t+1)⌋⁻`:
  C13 d≤9 vs slack 8 (off by 1), C19 d≤10 vs slack 10 (exact),
  t15 d≤9 vs 7, t16 d≤10 vs 10 (exact), t17 d≤10 vs 9 (off by
  1), t18 d≤10 vs 4. But (a) tower finiteness is unproved and
  root discriminants are inside infinite-tower territory,
  (b) this bounds `dim Cl_K[2]` only — δ_unit (§4) is untouched,
  (c) δ ≤ d is itself lossy (S-class quotient should shave the
  genus part, unquantified). Verdict: conditional arithmetic
  observation, not a bound; never quote `d ≤ 9/10` without the
  finiteness hypothesis in the same sentence. Revive only with
  a finiteness input or an S-tower variant finite for a proved
  reason.
- **Other software**: Magma pruned (no licence, Jason confirmed —
  do not re-ask). Sage class group is PARI underneath. Hecke.jl /
  KASH unconditional class-group proof options, if any, rest on
  the same Minkowski-scale generation check — a half-hour
  literature check is legitimate swarm work; installing and
  running at degree 25–37 without that check is not.
- **Avoiding the field**: no per-t alternative currently closes
  t12–t19 without Selmer ambient (spectral gives height bounds
  only at t20/21, F(17),F(18) < 0; Jacobi is sieve thinning;
  MW sieve needs rank bound = Selmer). If a Coleman/Stoll variant
  with ambient-free cond1 appears, it reopens this section —
  until then every large field's GRH label is load-bearing.

## 6. Fallback: ship GRH-conditional, labelled

If large-field GRH removal stays blocked, the honest fallback is
a GRH-conditional H2 with the hypothesis named in the statement /
leaf, never absorbed:

- Repo: OBLIGATIONS rows stay OPEN-conditional; no
  GRH-conditional result marked DISCHARGED (standing rule).
- LTS: R3 leaves H2/H3 as stated are unconditional; a
  GRH-conditional proof does not discharge them. Options are
  (a) hold R3 until GRH removal lands, (b) spend R3 with H2/H3
  leaves and GRH provenance in the header disclosure, (c) a
  conditional-statement reduction if LTS rules allow — all Jason
  decisions, and R3 is the last slot, so decide before spending.
- Per-field partial progress still counts: every field certified
  in §3 shrinks the conditional surface to named fields, which
  is exactly what a future machine commitment or new idea needs.

## 7. Recommended order + acceptance criteria

1. **t6 full certify** (slack 0, smallest field) — cap 600s.
   Accept: log `RESULT … bnfcertify=1` + clgp/fu match Selmer
   log ⇒ t6 unconditional, δ = 0.
2. **t8, t9, t10, t11, t12 ladder** (§3 protocol/caps), full
   then quotient on expiry. Accept per field as in 1; quotient
   =1 upgrades class label only, §4 owns units, label says so.
3. **C13 diagnostic** (debug, flag-1, ≤600s) → Jason decision on
   long-run commitment with stage evidence. No blind rerun.
4. **§4 research items** (2-saturation primitive, index
   prime-divisor statement) with C7 toy calibration before any
   large-field claim.
5. **C19 capped quotient attempt** only after 3's diagnostic
   says what the hour buys; cap pre-registered, expiry recorded.
6. **§5 literature check** (Hecke/KASH proof mode) — swarm-sized,
   no install without a cited generation bound beating Minkowski.
7. Update STATUS/OBLIGATIONS same turn as each RESULT lands;
   GRH labels shrink field-by-field, never wholesale.

## Friction footer

- Trouble: certify cost cliff unmapped between C7 (3.8s) and C13
  (EXIT:124 ×2) while t8–t12 sit inside the gap unattempted;
  C13 expiry logs carry no stage information, so "try longer"
  vs "try quotient" vs "give up" was decided blind; slack was
  only computable once all Selmer RESULTs landed, so earlier
  GRH discussion demanded exactness (h_K = 1) where δ ≤ slack
  suffices.
- Rule: certify briefs state field size (log10|d_K|), slack,
  full-vs-quotient target, cap, and debug/parisize settings
  before launch; expiry logs must contain stage evidence or the
  run is repeated as a diagnostic, not extended; GRH-removal
  claims state δ accounting (class half + unit half) against
  slack, never a bare "certified".
- Expected effect: ladder maps the cliff with cheap fields first,
  no second blind 3600s expiry, and partial (quotient/slack)
  progress is recorded as progress instead of all-or-nothing.
