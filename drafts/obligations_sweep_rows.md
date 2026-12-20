# OBLIGATIONS rows — sweep / height / Coleman reconcile (draft)

Date: 2026-12-19. Swarm 9/10, disjoint scope: this file only.
No Lean, no git, no heavy CAS run for this draft.
Uncommitted until both walls finished (Jason, 2026-12-19).

Purpose: per-field OBLIGATIONS rows for three developments that
postdate the merge plan (`drafts/obligations_merge_plan.md`, new
rows 161–171 proposed there, unmerged). Numbering here starts at
**172** to avoid colliding with 161–171; if the merge lands with
different numbering, renumber this block as a whole, never
interleave. Status vocabulary as in `OBLIGATIONS.md`
(DISCHARGED / DISCHARGED-ELSEWHERE / OPEN / OPEN-PUBLISHED /
VACUOUS / DRAFT / SUPERSEDED). One row per labelled field /
closing datum; closing criterion stated in Status. Nothing below
is discharged by this draft: every row is OPEN or DRAFT until its
evidence link exists.

Sources: `drafts/spectral_branchA_p3_audit.md` (Branch A constant
2.35 → 2.02 cheap, → ≈1.79 exact; F(17), F(18) < 0, no spectral
knockout of t = 17/18; t = 20/21 height bounds only),
`drafts/newton_dominance_audit.md` (S-centred series, unit-b0 rows,
v3(F_alpha(P)) = m on whole endgame disk, C7),
`drafts/coleman_subdisk_c7.md` (subdisk refinement, sole survivor
x ≡ 364 mod 729, y ≡ 83 mod 729), Jason 2026-12-19 11:37 PST
(sweep bypass for t = 20/21; Coleman conflict reconciliation
order: same local parameter at S, same primitive row
normalisation, before subdisk work).

## A. Height-bound corollaries (spectral, Branch A)

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 172 | Branch A constant corollary: `constUB = 202/100` on `y % 12 = 0` slice (vs unified worst-branch 235/100), from existing rounded proof inputs (`drafts/spectral_branchA_p3_audit.md` §3; required ≈2.0197) | formalization | branch-split statement in adapter copy of record; serialized check EXIT:0, standard axioms; all four adapter copies updated or drift explicitly recorded | spectral | OPEN — audit numerics only (mpmath 30-digit, not interval proof); no Lean statement exists yet. Closing: checked corollary + log link |
| 173 | Exact-accounting Branch A constant ≈1.79 (t-dependent p=3 loss 23/100 → ≤0.115 at t ≥ 17, radical-loss allocation, overhead rounding) | formalization (optional) | as 172 with exact constants | spectral | OPEN, low priority — only if a t = 21 finite check becomes load-bearing (audit recommendation); do not staff before 172. Closing: as 172, or SUPERSEDED by 172+sweep if sweep closes t = 20/21 at 2.02 |
| 174 | t = 20 Branch A height bound, exact integer form: `y ≤ Y20` with Y20 pinned (audit: y ≤ 1.7×10⁶ at C = 2.02; 3.3×10⁵ exact) | formalization | corollary of 172 at t = 20; bound stated as exact integer inequality, rounding direction verified (bound must round **up**, never down) | spectral | OPEN — "1.7×10⁶" is a rounded audit figure, not a consumable bound. Closing: checked `y ≤ Y20` with explicit Y20; sweep rows 178–179 must use this Y20, not the rounded figure |
| 175 | t = 21 Branch A height bound, exact integer form: `y ≤ Y21` (audit: y ≤ 1.3×10⁴ at C = 2.02; 4.2×10³ exact) | formalization | corollary of 172 at t = 21, as 174 | spectral | OPEN — as 174. Closing: checked `y ≤ Y21`; sweep row 180 uses this Y21 |
| 176 | t = 19 Branch A height improvement `log y ≤ 30.6` (from `< 36` checked corollary) | formalization | corollary of 172 at t = 19 | spectral | OPEN, optional — budgeting input for Coleman/sieve only; Branch B t = 19 unaffected. Closing: checked corollary or explicit decision not to land |
| 177 | Non-obligation record: spectral elimination of t = 17/18 (F(17) = −0.084, F(18) = −0.0087 < 0; max F(18) ≈ −0.0082 over q) and of t = 20/21 on y > 2000 | — | none; recorded so it is not re-proposed | spectral | SUPERSEDED / closed-by-audit — constants or q re-optimisation cannot exclude t = 17/18 in this shape; t = 20/21 route is height+sweep (§B), not elimination. q-scan was numeric, not interval proof; reopening requires a different shape/local theorem, stated as such |

## B. Finite sweep bypass, t = 20 and t = 21 (Branch A)

Claim under obligation (Jason 2026-12-19 11:37 PST): height
bounds 174/175 + `y ≡ 0 (mod 12)` + q ≡ 2 (mod 3) sieve
(q = 5 forces y ≡ 0 mod 60; q = 11 leaves y ≡ 0, 1 mod 11)
leave ~5,151 candidates at t = 20 and ~1,083 at t = 21,
bypassing C70 factorisation (t = 20) and degree-41 bnfinit
(t = 21). Candidate counts re-verified by light enumeration for
this draft: y ∈ [12, 1.7×10⁶], y ≡ 0 mod 60, y mod 11 ∈ {0,1}
gives **5,150** positive candidates (5,151 including y = 0,
which is not a solution slice point); ⌊13000/12⌋ = 1,083.
Counts are bound-sensitive: they must be recomputed at the exact
Y20/Y21 from rows 174/175 before any certificate is sized.

Existing computation, honestly labelled:
`drafts/t20_t21_sweep.py` + `drafts/sweep_20261219_t20_t21.log`
swept **all** y ≡ 0 (mod 12) to the rounded bounds
(141,666 candidates at t = 20, 1,083 at t = 21), hits = [].
That is stronger computationally than the sieved sweep but is
**not** a Lean-checkable certificate, uses rounded bounds, and
does not discharge any row below.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 178 | q ≡ 2 (mod 3) sieve lemma, formalised: the exact statement consumed by the sweep (which q, which residue classes survive, why a solution y must lie in them), incl. q = 5 ⇒ y ≡ 0 (mod 60) and q = 11 ⇒ y mod 11 ∈ {0,1} on Branch A | formalization | elementary residue argument in Lean; relate to existing row 18 (`BridgeInputs.exists_prime_two_mod_three`, OPEN elementary unwired) — discharge jointly or state why distinct | bridge | OPEN — sieve currently a claim in chat, no statement pinned. Closing: checked lemma with statement quoted verbatim in the sweep certificate header; counterexample sanity check on quantifiers before check |
| 179 | t = 20 candidate enumeration completeness: every Branch A solution with y ≤ Y20 (row 174) is in the enumerated candidate set (size recomputed at exact Y20; 5,150 at rounded bound) | formalization + computation | enumeration generated from 174+178, completeness proved, not asserted; candidate list exported with provenance (script, version, bound, count) | finite-curves | OPEN. Closing: checked completeness lemma + exported list whose count matches the lemma |
| 180 | t = 20 sweep certificate: no candidate from row 179 satisfies x²+x+1 = R₄₀(y) (equivalently 4R₄₀(y)−3 is not a square), in Lean-checkable form | computation certificate | per-candidate witness (e.g. prime/modulus non-residue or between-squares) checkable without `native_decide` (forbidden in LTS files); decide-cost budget stated per modulus; serialized check EXIT:0, standard axioms | finite-curves | OPEN — Python sweep hits = [] is evidence, not discharge. Closing: checked certificate file + log; certificate size/elaboration time recorded (5k candidates is the feasibility question, answer it with the check, not by assertion) |
| 181 | t = 21 candidate enumeration + sweep certificate, as 179+180 at Y21 (row 175), ~1,083 candidates at rounded bound | formalization + computation certificate | as 179/180; q-sieve optional at this size — state whether used | finite-curves | OPEN. Closing: as 179+180 combined; bypasses degree-41 class-group computation only once checked |
| 182 | Wiring: discharge `BridgeInputs.curve_A` slices t = 20 and t = 21 (row 19, currently OPEN for t ∈ {6..21}) from 174+179+180 and 175+181 respectively; remove t = 20/21 from Selmer/Coleman queues and record C70 ECM / deg-41 bnfinit as no longer on critical path | formalization (wiring) | statement-match RawSol form; STATUS/plan/README/OBLIGATIONS updated same turn | bridge | OPEN, blocked on 174/175/178–181. Closing: checked wiring + docs updated; until then C70/deg-41 remain live blockers in docs — do not pre-emptively delete them from queues |
| 183 | Sweep script provenance: `drafts/t20_t21_sweep.py` bounds are rounded audit figures (1700000/13000), candidate definition unsieved, no RESULT/EXIT discipline beyond print | computation hygiene | annotate script header: rounded bounds, superseded by exact-Y20/Y21 certificate route; keep log as exploratory evidence only | finite-curves | DRAFT — annotation owed. Closing: header added; no future brief cites the log as a bound or certificate |

## C. Coleman C7 conflict reconciliation (S-centred vs subdisk)

Conflict: `drafts/newton_dominance_audit.md` — S-centred series
F_alpha = F_alpha(S) + b0·w + (b2/3)w³ + …, w = W uniformizer at
Weierstrass point S, primitive rows with v3(b0) = 0 (3 of 5 probe
rows) give v3(F_alpha(P)) = m exactly for P ≠ S on the whole
endgame disk, hence F_alpha(P) ≠ 0, no subdisk refinement needed
for C7 rank-1. `drafts/coleman_subdisk_c7.md` — x-centred
subdisk refinement leaves sole survivor x ≡ 364 (mod 729),
y ≡ 83 (mod 729), min v3(c0) = 6 at centre, "simple Coleman zero
signature", does not close C7. Both cannot be read at face value
simultaneously: a unit-b0 S-centred series excludes a genuine
zero in the disk except S itself. Reconciliation order (Jason
2026-12-19 11:37 PST): compare local parameter at S and
primitive row normalisation across both probes **before** any
further subdisk work. Note the audits already flag likely
sources: c0 is a constant term at the x = 4 centre, not a term
of the S-centred series (which has no constant term,
F_alpha(S) = 0); min-v3(c0) is basis-dependent unless the
annihilator row is pinned by name; tail-coefficient integrality
in the subdisk gate was guessed, not pinned.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 184 | Local-parameter identity: both probes state their parameter at S explicitly (exact uniformizer w = W vs x − x(S) vs desk/Sage scaled coordinates) and the conversion between them, incl. v3(y−r) = 2·v3(w) scaling | computation audit | side-by-side parameter table in one reconciliation draft; each probe's series re-expressed in the common parameter | coleman | OPEN — first reconciliation step, blocks 186–188. Closing: table + re-expression, with model/coordinate order stated per probe (Sage scaled monic model vs desk model named) |
| 185 | Primitive row normalisation identity: annihilator row alpha pinned by name/coefficients in both probes; primitivity (min v3(a_i) = 0) and basis stated; min-over-rows quantities replaced by named-row quantities | computation audit | export row coefficients from both probes under common normalisation; verify same row (or explicit basis change) | coleman | OPEN — second reconciliation step. Closing: named row + coefficients + normalisation check; any "min v3(c0)" claim without a named row is withdrawn or restated |
| 186 | S-centred unit-b0 datum, export-grade: primitive row with v3(b0) = 0, finite form A(2) mod 3 ≠ 0 (b0 = 2A(r)/g7′(r), g7′(r) unit), with precision-stability (prec+8) and provenance | computation (Sage) | Sage export + verifier; guard precision stated; HEURISTIC label removed only on export | coleman | OPEN — probe values v3(b0) = [2,0,0,0,4], v3(b2) = [0,1,0,0,0] at prec 15 are heuristic until exported. Closing: exported datum + verifier PASS; this is the gate datum the Lean bridge consumes (row 188) |
| 187 | Subdisk survivor re-evaluation: x ≡ 364 (mod 729) class re-examined under S-centred series with rows 184–186 fixed — either shown to be S itself / centre artefact (min v3(c0) = k signature explained by proximity to S), or exhibited as a genuine F_alpha zero contradicting 186 | computation audit | evaluate S-centred F_alpha valuation on the survivor class; state m = v3(w) for the class | coleman | OPEN, blocked on 184–186. Closing: written verdict with valuations; if genuine zero survives, 186's row/parameter is wrong and the error is localised, not averaged over. No further subdisk refinement (mod 2187+) until this row closes |
| 188 | Lean p=3 bridge re-pin: bridge currently P*-centred with `lead_spec` (¬3∣c0) uninstantiable at C7; replace with S-centred w-series dominance field (unit b0, tail bound 2km − v3(2k+1) ≥ 1) or subdisk dominance form per `drafts/coleman_p3_bridge_subdisk_amend.md`, whichever 187 verdict supports | formalization | amended bridge shape, serialized check EXIT:0, standard axioms; old bridge recovered as special case or explicitly superseded | coleman | OPEN, blocked on 187 (shape choice depends on verdict). Closing: checked amended bridge + statement of which dominance form is consumed; relates to merge-plan row 161 (p=3 bridge data OPEN per t) — update that row, do not duplicate |
| 189 | Rank-1 annihilator input provenance: existence of alpha (annihilator of log D0 / Stoll σ input) is conditional on Selmer/Stoll data, not free; C7 closure claim must carry that dependency | hypothesis tracking | cite Selmer export / σ-matrix row once it exists; until then every C7 Coleman conclusion labelled rank-1-conditional | coleman | OPEN — dominance rows 184–188 close the disk, not the curve, without this input. Closing: dependency wired to the Selmer/σ obligation row that supplies alpha |
| 190 | t = 13/19 transfer: per-t Hensel root r_t (surviving residues y ≡ 38 mod 81 at t = 13, 47 mod 81 at t = 19 — do not template t = 7 classes), W_t ∈ C(Q3) verification, unit-A(r_t) row existence | computation (Sage) | per-t probe + export as 186; genus 12/18 Sage cost benchmarked before production | coleman | OPEN — arithmetic transfer argued in `drafts/coleman_subdisk_general_t.md`, Sage unprobed at these genera. Closing: per-t exported datum or recorded gate failure with fallback (more rows → MW sieve → p=2), no silent prime switch |

## D. Bookkeeping

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 191 | Merge rows 172–190 into `OBLIGATIONS.md` after merge-plan rows 161–171 land; update row 19 (curve_A t-range) and merge-plan row 161 (p=3 bridge) cross-references; STATUS same turn | docs | merge per `drafts/obligations_merge_plan.md` discipline: never renumber 1–86, gaps preserved, headline updated last | docs | OPEN, blocked on 161–171 merge. Closing: rows present in OBLIGATIONS.md with numbers unique; grep verification recorded |

## Friction footer

- Trouble: two Coleman probes (S-centred dominance vs subdisk
  refinement) reached apparently contradictory conclusions
  because centre, local parameter, and row normalisation were
  not pinned identically across probes; "min v3(c0)" is
  basis-dependent and c0 is not even a term of the S-centred
  series. Rule (smallest fix): Coleman briefs state centre,
  local parameter at the centre, model/coordinate order, and
  the annihilator row by name with its normalisation, before
  any valuation table; cross-probe comparisons start with
  parameter + row identity (rows 184–185), not with conclusions.
  Expected effect: conflicts localise to a parameter/row
  mismatch in one step instead of spawning refinement work
  (mod-729 subdisk) that may be unnecessary.
- Trouble: rounded audit bounds (1.7×10⁶, 1.3×10⁴) were
  immediately consumed by a sweep script as if exact, and the
  candidate count (~5,151) silently includes y = 0. Rule:
  height-bound briefs deliver exact integer bounds with
  rounding direction stated, or label figures "rounded,
  not consumable"; candidate counts state the interval
  endpoints and whether 0 is included. Expected effect: sweep
  certificates sized on the bound they will actually consume
  (rows 174/175/179).
- Trouble: exploratory Python sweep (hits = [], 141,666
  candidates) risks being cited as discharging t = 20/21.
  Rule: computation logs that are not Lean-checkable
  certificates carry an "exploratory evidence only" header
  naming what would discharge the row (row 183). Expected
  effect: claim discipline survives handoffs.
- Repeat-of-logged: per-field OBLIGATIONS rows at structure/
  claim creation (existing rule) — applied here; the friction
  is that merge-plan rows 161–171 are still unmerged, forcing
  provisional numbering 172+. Rule stands; measure by whether
  191 closes without renumbering collisions.
