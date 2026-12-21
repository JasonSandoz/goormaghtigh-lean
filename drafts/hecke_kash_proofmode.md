# Hecke/KASH proof mode for the 2-part of Cl — unconditional? cost, availability, vs PARI certify cliff

Date: 2026-12-20 (H2 swarm66 4/10). Scope: this file only.
No Lean, no git, no CAS run, no install by this agent; nothing
committed/pushed/submitted. Paper/literature sheet only — it
authorises no install and no run. This is R1.3 of
`drafts/delta_class_alternatives_after_routeA.md` §2 (2-part-only /
proof-mode software check), done as a cited check.

Sources: repo `drafts/grh_removal_v2.md` §0 (certify cliff,
ceilings), `drafts/delta_class_alternatives_after_routeA.md` §1–§2
(B table, R4 menu), `drafts/sage_availability.md` (machine has no
julia/sage/magma), `drafts/certify_ladder_scripts.md` (bnfcertify
semantics); external docs cited inline with URLs.

## 0. Verdict

**Cited "no" for a 2-part shortcut; cited "yes, but Minkowski-priced"
for full proof mode. Do not install either system for this purpose.**

- Both Hecke.jl (`class_group(O; GRH=false)`) and KASH
  (`OrderClassGroup(O)` with no bound argument) do offer a genuinely
  unconditional class-group computation — correctness does not depend
  on GRH. That part is real, not marketing.
- Neither documents a **2-part-only** proof mode: no p-part parameter,
  no "certify Cl[2] / Cl_S[2] only" entry point in the class-group
  API of either system. Proof mode proves the **whole** class group,
  and the mechanism is the same generation check PARI certify is
  already dying on: prime ideals up to an unconditional (Minkowski)
  bound must be taken into account, vs the Bach/GRH bound
  `12·(log|d_K|)²` in conditional mode.
- At our fields that bound is astronomical even at the smallest
  expired field (§2: t9 Minkowski ≈ 10^9.8 vs Bach ≈ 6·10⁴).
  Proof mode in Hecke/KASH is therefore **not cheaper than the PARI
  certify cliff — it is the same cliff with a worse constant and no
  stage evidence**, plus an install Jason has not approved.
- Availability does not rescue it: Hecke is free/open (Julia/OSCAR)
  but julia is absent from this machine; KASH is free-as-in-beer,
  closed-source, effectively unmaintained since KASH 3 (2005-era
  binaries, site last modified 2008), and webkash kills jobs at 20 s.
  Neither is a drop-in.

Standing ceilings unchanged: δ_unit^hi = 0 at all 11
GRH-conditional fields, so a full proof-mode success at a field
would give δ_class = 0 ≤ B and close that field's rank-bound leaf
(PROVISIONAL until bridge B1/B2a; σ/Stoll still needs δ = 0 total or
cond1/cond2 immunity — δ_class = 0 alone does not de-condition a
cond2 prod row). The question was only whether proof mode buys that
cheaper than PARI certify. It does not.

## 1. What each system actually offers

### 1.1 Hecke.jl / OSCAR

- API: `class_group(O::AbsSimpleNumFieldOrder; bound = -1,
  redo = false, GRH = true)`. Docs: "By default, the correctness is
  guaranteed only assuming the Generalized Riemann Hypothesis (GRH).
  … `GRH`: If `false`, the correctness of the result does not depend
  on GRH." (`bound` overrides the factor-base bound.)
  https://docs.hecke.thofma.com/v0.27/orders/ideals/
  Same signature/semantics across doc versions v0.22–v0.27 and in
  OSCAR's copy of the Hecke manual.
- So `GRH=false` is a real unconditional mode for the **full** class
  group (and, via the same keyword threading, for
  `locally_free_class_group(O; GRH=false)`: "certify the number-field
  class group computations unconditionally",
  https://docs.hecke.thofma.com/dev/manual/algebras/orders ).
- No 2-part parameter anywhere in the documented signature: no
  `p`, no Sylow/primary-component restriction, no S-class-group
  proof entry point. `factor_base_bound_grh` / `factor_base_bound_bach`
  expose only the GRH-side bounds.
- Nearest loophole, **undocumented as a proof shortcut**:
  `ray_class_group(m, inf_plc; n_quo)` returns the ray class group
  "modulo `n_quo`" (for m = O_K, empty inf_plc this is Cl itself, so
  `n_quo=2` targets Cl/2Cl, whose F₂-dimension equals dim Cl[2] —
  exactly δ_class's raw material).
  https://docs.hecke.thofma.com/dev/manual/number_fields/class_fields
  But `ray_class_group` documents **no `GRH` keyword**, so on the
  documented surface it inherits the conditional class-group
  computation underneath; nothing states that saturation/generation
  is checked only mod 2. Claiming a cheap unconditional Cl/2Cl from
  this would require reading Hecke source (or asking upstream) —
  a research question, not a documented feature. Do not staff a run
  on it; see §4 for the only legitimate follow-up.
- Unit group: `unit_group(O)` documents no GRH/proof keyword either;
  Hecke proof mode as documented is a class-group statement. (For us
  that is enough in principle — δ_unit^hi = 0 already via φ — but it
  means Hecke `GRH=false` ≙ PARI quotient `bnfcertify(bnf,1)=1`,
  δ_class = 0 only, never δ = 0 total. Quote it that way if it ever
  runs.)

### 1.2 KASH / KANT

- API: `OrderClassGroup(O [,b] [,"fast"] [,"Euler"])`. Docs: "If it
  [bound b] is omitted, OrderClassGroup uses the Minkowski bound for
  the computation of the class group. The Minkowski bound always
  guarantees correct results. However, when the field discriminant is
  large, the Minkowski bound requires very time consuming
  computations." `"fast"` = skip the check (recoverable later via
  `OrderClassGroupCheck`); `"Euler"` = Euler-product criterion.
  https://page.math.tu-berlin.de/~kant/doc/html/html/OrderClassGroup.html
- So KASH's **default is already unconditional** — and explicitly
  Minkowski-bound generation. Passing a small `b` (e.g. a Bach-scale
  bound) is exactly the conditional/heuristic mode; there is no
  intermediate "prove only the 2-part" bound or flag.
  `OrderClassGroupFactorBasisProve(o, lb, ub)` only checks that a
  small factor basis generates the same subgroup as a large one —
  i.e. it re-runs the large-basis generation check; its own doc
  notes the Euler-product criterion it replaces "is not fully
  proven". No p-part restriction.
- Historical feature lists do advertise "unconditional and conditional
  (GRH) computation of class groups and of fundamental units"
  (KASH 1.61/1.8 announcements, 1996/1997) — consistent with the
  Minkowski-default reading above, not evidence of a smarter proof.
- Availability: "KASH is freely available" but closed source (Sage's
  interface doc: "a free (as in beer!) but closed source program …
  To use KASH, you must first install it",
  https://doc.sagemath.org/html/en/reference//interfaces/sage/interfaces/kash.html ).
  KASH 3 (2005) binaries were for Linux/x86, Mac OS X, MS Windows of
  that era; the TU Berlin KASH page was last modified 2008-09-03 and
  offers ftp download + webkash, which terminates commands after
  20 s. https://page.math.tu-berlin.de/~kant/kash.html
  A 20-second web toy and a ~20-year-old closed binary are not a
  production route for degree 17–37 fields, independent of cost.

### 1.3 The common mechanism (why "proof" = Minkowski here)

All relation-method systems split the same way (Magma handbook
states it most plainly, and it is the algorithm family Hecke/KASH/
PARI all implement): rigorous ⇒ prime ideals up to the Minkowski
bound taken into account; GRH ⇒ Bach bound `12(log|d_K|)²` suffices;
Minkowski generation is "exponential in the size of Δ" while the
GRH/Bach version is subexponential (Biasse–Fieker, the Hecke
authors' own class-group paper: "The use of the Minkowski bound
certifies the result unconditionally, but it causes the algorithm to
take a time exponential in the size of Δ").
https://magma.maths.usyd.edu.au/magma/handbook/text/416
There is no known unconditional sub-Minkowski generation bound for
the full class group, and none of Hecke/KASH documents a p-part
generation theorem that would give one for Cl[2] specifically.
That is the mathematical content of the cited "no": a 2-part proof
mode would be a new theorem + implementation, not a flag.

## 2. Cost at our fields vs the PARI certify cliff

Minkowski bound M = (n!/nⁿ)·(4/π)^{r₂}·√|d_K|, signature (1, r₂),
n = 2t−1 (Branch A) / n = 25, 37 (C13, C19); log₁₀|d_K| from
`delta_class_alternatives_after_routeA.md` §1. Bach bound
12·(ln|d_K|)² for scale. Arithmetic only, no CAS run.

| field | n | log₁₀\|d_K\| | log₁₀ Minkowski | Bach bound |
|---|---|---|---|---|
| t8 (certified) | 15 | 25.9 | 8.2 | 42,679 |
| t9 | 17 | 30.64 | 9.8 | 59,730 |
| t10 | 19 | 35.48 | 11.5 | 80,090 |
| t11 | 21 | 40.43 | 13.2 | 103,997 |
| t12 / C13 | 23 / 25 | 45.46 / 45.71 | 15.0 / 14.4 | 131,484 / 132,934 |
| t14 | 27 | 55.76 | 18.6 | 197,815 |
| t15 | 29 | 60.06 | 20.0 | 229,500 |
| t16 | 31 | 66.34 | 22.4 | 280,004 |
| t17 | 33 | 71.72 | 24.4 | 327,260 |
| t18 | 35 | 77.16 | 26.3 | 378,789 |
| C19 | 37 | 82.64 | 28.3 | 434,503 |

Read against the measured PARI cliff (`grh_removal_v2.md` §0): full
`bnfcertify` success ≤ log₁₀|d_K| 25.9 (t8); t9 full+quotient+diag
EXIT:124 at 900/900/600 s; t10–t12 full EXIT:124 @900 s; C13
full+quotient EXIT:124 @3600 s, pre-registered no-rerun.

- PARI's `bnfcertify` is already the *smart* end of unconditional
  certification (it certifies a GRH-computed `bnf` rather than
  redoing Minkowski generation from scratch; quotient mode certifies
  the class half only). It expires at t9, where Minkowski ≈ 6·10⁹
  prime-ideal norms would have to be accounted for by a
  generation-based proof. Hecke `GRH=false` / KASH default face the
  same accounting with no documented shortcut; expecting either to
  finish t9 inside any cap we would pre-register is expecting it to
  beat PARI certify at PARI certify's own game, blind.
- The gap widens brutally: every field past t9 is ≥ 10^11.5
  Minkowski; C13/C19/t18 are 10^14–10^28. No constant-factor
  implementation win (Hecke's sieve relation collection is genuinely
  good — under GRH) closes 5–23 orders of magnitude in the
  generation bound. Sieve speed helps the conditional computation we
  already have; it does not shrink the unconditional bound.
- Memory/stage evidence: neither system documents checkpointing or
  stage output that would make a long proof-mode run more legible
  than the PARI expiry logs (START/clgp only). A Hecke/KASH expiry
  would teach us strictly less than the R4b t9 diagnostic already on
  the Jason menu, at install + learning-curve cost on top.

Conclusion on cost: proof mode is **dominated** by the existing R4
options. R4a (do nothing) and R4b (t9 PARI diagnostic, Jason-gated)
both remain strictly better spends; Hecke/KASH proof mode does not
re-price R4c (longer t9 certify) downward — if anything it confirms
the cliff is algorithmic, not a PARI quirk, which is useful
corroboration for the R4 ask.

## 3. Availability / install reality

- This machine: no `julia`, no `kash`, no `sage`, no `magma`
  (`drafts/sage_availability.md`; re-confirmed `which julia kash` →
  none, 2026-12-20). Any use is an install first.
- Hecke: free and open-source, part of OSCAR, actively maintained
  (docs current, v0.27+); installation is Julia + package registry —
  a real but ordinary install. It is Jason's call per R1.3 ("install
  itself is Jason's call"), and §2 says the payoff for δ_class does
  not justify asking. (If Julia/OSCAR is ever installed for other
  reasons — e.g. Coleman — `class_group(O; GRH=false)` on t8 as a
  calibration against known `bnfcertify=1` would be a cheap sanity
  datum, still not a production route past t8.)
- KASH: free-as-in-beer, closed source, unmaintained in practice
  (2005 binaries / 2008 web page / 20 s webkash cap). Even setting
  cost aside, provenance and reproducibility for an LTS-bound proof
  are worse than PARI on every axis. Kill outright; do not propose
  to Jason.
- Magma comparison for completeness: Magma's default `ClassGroup`
  is likewise Minkowski-rigorous with `Proof := "GRH"` as the
  conditional escape — same cliff — and Jason has no licence anyway.
  No system in this family escapes §1.3.

## 4. Recommendation

1. **Close the software branch** (R1.3 deliverable): no available-
   without-Magma system certifies the 2-part of Cl/Cl_S, or the class
   group with proof, at degree 17–37 without Minkowski-scale
   generation. Hecke `GRH=false` and KASH Minkowski-default are
   unconditional in principle and infeasible at our discriminants;
   neither beats, nor re-prices, the PARI certify cliff.
2. **No install ask to Jason for δ_class.** If an install is ever
   proposed, it must be justified by a different payoff (Coleman/
   OSCAR), with Hecke proof mode as a calibration by-catch only.
3. **One legitimate paper follow-up, optional and cheap:** read
   Hecke source for `ray_class_group(n_quo=2)` to determine whether
   saturation is genuinely checked only modulo 2 and whether a
   GRH-free path exists undocumented. Expected outcome is "full
   conditional class group underneath" (kill, cited); a surprise
   "mod-2 saturation, GRH-free" would be a new-method claim needing
   upstream confirmation before any run. Source-reading only; no
   install, no run, half-hour cap. Not staffed by this sheet.
4. δ_class effort stays where `delta_class_alternatives_after_routeA.md`
   put it: R1.1 (C13 relation shave c ≥ 2, conditional on tower
   finiteness), R2 (Slot V coord-0 contingency), R3 (cond1/cond2
   immunity scoping), R4 (Jason-gated certify menu, unchanged).

## Friction footer

- Friction: search results for "Hecke proof class group" are heavily
  polluted by Magma `Proof :=` docs and by unrelated "Hecke
  L-function / GRH proof" pages; the load-bearing Hecke signature
  (`GRH = true` keyword) only surfaced via site-restricted doc
  search. KASH docs are similarly buried under 1990s announcements;
  the current `OrderClassGroup` reference page is the citable source,
  not the feature lists.
- Rule candidate for agents.md: for external-software capability
  claims, cite the vendor's current API reference page (signature +
  keyword semantics) and state the mechanism/bound, never feature-
  list prose ("unconditional computation available") — the bound is
  the claim. Also record doc version/date, since Hecke signatures
  drift across versions (NfOrd → AbsSimpleNumFieldOrder).
- What worked: pricing proof mode by computing Minkowski vs Bach
  bounds from the already-tabulated log₁₀|d_K| made the comparison
  to the measured PARI cliff immediate and quantitative, no run
  needed. Reuse for any future "try system X proof mode" proposal:
  bound table first, install discussion only if the bound survives.
