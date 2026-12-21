# Swarm97 — Theories Batch P: paper/grep dispatch queue

Merged from `drafts/swarm96_theories_rank_a.md` (t01–t12) and
`drafts/swarm96_theories_rank_b.md` (t13–t25), 2026-12-21.
Light only: this file is the deliverable; no git/Lean/heavy/GHA/download
was run to produce it. `delta_paid=0`, closes=0, GRH/certify labels
unchanged. Every December-2026 external claim (OpenAI ERH/abc, Hexagon/
Pham, TauCeti, Prove2Me, lean-pool Odlyzko, AxiomMath, NYLL, FLT/Faltings,
ABC-RESEARCH, autoformalizers, etc.) is a **lead**, not a fact, until
statement + pin + axioms + licence audit passes in our tree. Venue is
mandatory on every ceiling: in-repo unconditional ≠ LTS-submittable;
never quote a ceiling without its venue.

## Batch definition and standing rules for every P agent

- **P = paper/grep/statement audit only.** No Lean build, no CAS beyond
  hand arithmetic, no heavy run, caps frozen. Light-script items from
  swarm96 go to Batch Q, Lean/GHA items to Batch R (listed at the end);
  a P agent must not drift into them.
- **Fetch gate:** several audits need an external statement file. If the
  source is not already in-tree, the agent records
  `BLOCKED fetch-needed: <exact artefact>` and stops that sub-item —
  fetching is a separate parent-authorised slot, not implied by Batch P.
  No agent downloads on its own initiative.
- **One agent, one row, one output file** `drafts/batchP_P<nn>_<slug>.md`,
  disjoint scopes, parallelisable within a wave. Inputs are read-only:
  the cited `drafts/theories/tXX.md` sections + in-tree files named in
  the row. No edits to theory files, STATUS, or `theories-h2.md` in
  Batch P.
- **Output contract per row:** (1) verdict PASS / KILL / BLOCKED against
  the row's exact kill criterion, quoted verbatim; (2) evidence pointers
  (file:line or statement text) for each sub-question; (3) ceiling
  restated with venue (PAY / BYPASS / INDIRECT; in-repo vs LTS);
  (4) `RESULT batchP_P<nn>=<0|1> verdict=<...> delta_paid=0` line;
  (5) friction footer. A PASS is "survives to Batch Q/R", never
  delta payment.
- **Dedup is binding:** ERH (t01-B = t17 M17.1 = t18 MS18.1 = t25 M1),
  CFT vendoring (t18 MS18.3/MS18.4 = t25 M4), abc (t17 M17.2 =
  t18 MS18.6 = t25 M2), comparator (t17 M17.5 = t18 MS18.8 = t25 M10)
  are each staffed exactly once, in the row named below. TauCeti is
  audited once (P07) for both its consumers (t01-C analytic, t14
  Selmer). Do not re-staff duplicates under another theory number.
- **Comparator discipline (P00) runs first** so every later row uses the
  same statement-audit sheet; P01–P10 then run as one 10-agent wave.

## Wave P0 — template (1 agent, before P1)

| ID | Exact scope | Kill / acceptance criterion |
|----|-------------|------------------------------|
| P00 comparator sheet | From t17 M17.5 / t18 MS18.8 / t25 M10: write the one-page statement-audit template every import row must fill — statement identity vs Mathlib anchor, quantifier/hypothesis inventory, axioms whitelist (propext/Classical.choice/Quot.sound), pin diff vs Lean v4.34.1 / Mathlib d13f23b7, licence/credit terms, import-closure LOC, venue verdict. Paper only; t25 M10's LTS two-tier negotiation is a Jason/LTS decision, explicitly out of scope. | Reject template if any field can be filled "by reputation" without a file:line pointer; every field must demand evidence or BLOCKED. |

## Wave P1 — highest ceiling, cheapest decisive test (10 agents, parallel)

Order within wave is by ceiling×prior/cost; all ten are independent and
run concurrently. Re-pricing dependencies are noted, not serialised:
if P01/P02 pass, t02/t03 build pricing (P06/P09 consumers) must be
redone before any Batch R staffing.

| ID | Moonshot (sources) | Exact scope (paper/grep only) | Ceiling if it eventually lands | Exact kill criterion |
|----|--------------------|-------------------------------|-------------------------------|----------------------|
| P01 | Import ERH (t17 M17.1 / t18 MS18.1 / t25 M1 / t01-B) | Statement audit per P00 sheet: is `zeta_K` Mathlib `NumberField.dedekindZeta` on Re s>1; zero quantifier non-vacuous; hidden hypotheses in signature; quantifier covers unramified elementary 2-extension L (not only K_t) and degrees d·n up to 1024·37; licence. No build. | PAY t17/t18/C19 in-repo at B0=2000 (margins +63/+26/+81 lead), R6 evaporates; LTS 0 direct (~200k lines). | Kill if zeta mismatch, vacuous/weakened quantifier, hidden GRH/class-number/signature hypothesis, L or degree range excluded, licence blocks vendoring. Closure-build feasibility is Batch R, gated on this PASS. |
| P02 | Odlyzko explicit formula import (t01-A; F Gaussian swap paper half) | Signature/hypotheses audit of lean-pool Odlyzko lead: (r1,r2) generality at r1=1, plateau f C1 / f'' jumps, strip positivity vs fhat>=0; state exact t12 margin formula and 0.5 threshold for F (recomputation is Batch Q). | PAY t10–t16 unconditional via BDDF/Poitou if analytic Prop discharges; LTS only if closure fits single file. | Kill A if (r1,r2) or F-hypotheses reject r1=1 / our f. Kill F on paper if margin formula cannot reach 0.5 under any admissible swap (numeric confirm in Q). t01-E reverse Odlyzko already dead (rd_K 63–171 >> 22.38) — do not re-propose. |
| P03 | Pham degree-12 genus-0 cover R (t25 M6) | One-page statement audit of Hexagon 2612.03209 lead: list every hypothesis Pham needs, mark each in-tree / formalised / missing-unformalised. No spectral computation. | BYPASS t17/t18/C19 (even n≥16 eliminated); delta moot there. Cheapest potential t17–19 kill. | Kill if any needed hypothesis is missing in unformalised form — specifically if the missing item is the full spectral theorem. |
| P04 | Vendor CFT library for M1 (t18 MS18.3 Axiom / MS18.4 NYLL / t25 M4) | Statement sheets + pin diffs for both candidates, head-to-head: existence direction vs reciprocity-for-given-L, S-prime splitting conclusion, ray-class interface vs ideles-only, port LOC estimate. Smaller wins, other is cross-check. Interface needs cross-checked against t02's specialised identity (read-only). | INDIRECT, largest LOC cut: deletes most of M1 (4.2–5.5k of Poitou 10–13.5k LOC). delta_paid stays 0 until composed. | Kill a candidate if: no existence direction, no S-prime splitting, ideles-only with no ray-class interface, port >1k LOC, or pin drift >1 minor. Kill both ⇒ t02 specialised route (P09) is the M1 plan. |
| P05 | Mine ERH closure for M2–M4 (t18 MS18.2) | Grep inventory only, no build: are theta/Poisson/Hadamard/log-derivative intermediate theorems exported and reusable, with module/lemma names. If closure not in-tree: BLOCKED fetch-needed with exact artefact named. | INDIRECT: Poitou 10–13.5k LOC → assembly + M5/M6 gate if ingredients exist. | Kill mining variant if closure is a sealed monolith with no reusable intermediate theorems exported. |
| P06 | Completed-zeta package import (t03 M3.1) | Licence/LOC/pin-diff record for Prove2Me lead (v4.33.1→v4.34.1); check Gamma/discriminant normalisation and xi-nonvanishing against t03 §2.2 contract on paper. Numeric M3.4 gate at Q, Q(√5) is Batch Q. | INDIRECT: deletes M2 from Poitou critical path; pays no delta alone (M1+M4 remain). | Kill if source unavailable, proof >~20k LOC, import closure exceeds LTS budget, or normalisation/nonvanishing mismatch vs contract. Bespoke M2 stays killed unless M3.1 dies; Tate/adelic M3.5 pruned unless M3.1 already adelic. |
| P07 | TauCeti dual audit (t01-C analytic + t14 M14.1 Selmer) | One audit, two verdict lines. Analytic: signature match (Gamma_R(2s)^r2 etc.), build-at-pin evidence on paper. Selmer: pin vs d13f23b7, sorry/axiom grep, where deg f=3 is used, v_p(disc)≤1 failure at t14 (index 8192), card-formula S-unit rank input. No build (Batch R). | INDIRECT: M2+M3 transplant (t01) and B1/B2/B3 Selmer bridge (t14, prior ~70% with M14.4); neither pays delta. | Kill analytic half on signature mismatch / no build evidence at pin. Kill Selmer half if pin incompatible or card formula needs uncertifiable S-unit rank; ambient check must reproduce ambientDim=47 exactly in Batch R or B1 bookkeeping is buggy. |
| P08 | Explicit abc / Vojta / Bombieri–Lang (t17 M17.2 / t18 MS18.6 / t25 M2) | One-page bound derivation at t=17,18,19 from the lead statement (c ≤ max(tow6(10^15 N), rad^{1+ε})): derived log y bound, effectiveness of constants, statement audit per P00. | BYPASS all large t if effective; realistic value library-mining only. | Kill direct route if derived log y bound >10^6 (expected); kill entirely if constants ineffective or statement audit fails. |
| P09 | Hilbert reciprocity specialised to K_t (t02 T3+T4 paper half) | Paper descent-locality proof attempt + grep-level Mathlib audit for `(a,b)_{v2}(a,b)_inf=1` on V_{K_t}; explicit 2-adic computation and counterexample hunt (T1/T2) are Batch Q. Every proof step checked for smuggled general CFT. | INDIRECT→PAY-enabling: only route beating 10–13.5k LOC Poitou materially (M1); partial win (descent local + finite-check isotropy) still valuable, GRH-labelled honestly. | Kill if any sketch step invokes Artin reciprocity / Poitou–Tate / general CFT (that is the thing being avoided), or descent is not local on paper. Literature route C: max one timeboxed agent, not a build — not in Batch P. |
| P10 | Quasi-RH θ=31/32 explicit formula (t25 M3, statement half) | Statement audit per P00 of AxiomMath `DedekindZetaZeroFree` lead (ζ_K(s)≠0 for Re s>31/32, Mathlib anchoring, axioms, pin, licence, ~1.3M-line closure lead). Pricing with actual prime sums is Batch Q and must precede any import talk. | PAY t17–t19 possibly (damping b=15/32); LTS 0 direct. | Kill on statement/pin/licence failure here; kill in Q if margin still negative at B0=10^8 or archimedean cost eats the exponent gain. |

## Wave P2 — cheap kills and paper halves (10 agents, parallel, after P1 launched)

| ID | Moonshot (sources) | Exact scope | Ceiling | Exact kill criterion |
|----|--------------------|-------------|---------|----------------------|
| P11 | Cassels–Tate / Morgan–Smith SMod (t07 T0/T1) | Formula audit: is dual side Q in disguise; SMod matrix forced-zero check on C13 (kerDim=2, cond1=1) on paper; calibration expectations C7 [0], t8 rho∈{0,2}. No CAS. | Classical CT zero delta (proven in-file; deficits 18–29 dwarf rho≤s). SMod at most one calibration slot. | Kill if T0 formula contains dim Q both sides equal coefficient, or T1 SMod forced zero on C13. Pre-registered expected outcome: T0/T1 kill. Nonzero classical rho at t17–19 is explicitly not progress. |
| P12 | Bilu–Hanrot/Tzanakis + Eisenstein two-log Baker (t10, audit half) | Import-statement audit (rational-only? constants usable?) + paper statement of subfield-structure test and degree-growth check; execution is Batch Q. | Direct Thue <2%, two-log variant 5–10% [design], most plausible t17; audit serves other Baker moonshots. | Kill import route if statement rational-only / constant unusable. Q-side kills pre-registered: no subfield structure ⇒ direct route dead permanently; degree explodes at small t ⇒ §4 variant dead; reduced bound >10^6 cases ⇒ dead. |
| P13 | Unit saturation / residue interval (t12, paper half) | Interval pricing on paper: Belabas–Friedman width vs Euler product, factor-2 requirement (needs <8(1−eps); Mertens ±35% nowhere near); checker-shape spec at degree 23. Ladder ell≤101 is Batch Q. | Near-zero delta: delta_unit=0 done; saturation constrains I_unit, never I_gen alone — standalone delta_class proof impossible in principle. A (certificate shapes) is cheap insurance. B_12=2 remains BDDF+Poitou's job. | Kill B if rigorous residue interval width ≥ factor 2 at feasible length. Kill D if soundness lemma needs class-group input. Rank inside file: A > B(tests 1+3) > D > C. |
| P14 | Stoll generalisation audit (t14, in-repo half) | Grep in-tree Stoll/Selmer code: where deg f=3 / genus assumptions enter, v_p(disc)≤1 usage, what M14.4 reflection must reproduce (ambientDim=47, kerDim=6, slack B=5 at t14). TauCeti half is P07; prototype is Batch R. | INDIRECT necessary-not-sufficient (B1/B2/B3); touches neither delta nor Coleman annihilator. | Kill M14.2 (Mumford-δ) on paper if genus-2 toy norm identity needs class-group input (toy execution Batch Q/R). LOC guard: M14.1 1.5–3k+500 glue, M14.2 2.5–4k. |
| P15 | Analytic class number (t24 E + paper thresholds for A/B/C) | Grep: residue-formula Lean interface present at pin d13f23b7? Regulator definition match? Write exact numeric kill thresholds for Q (κ_true vs Louboutin vs Euler partial at t9/t12; Garcia–Lee Mertens t14–t19). No numeric run here. | PAY strong form if interval tight (h_K < 2^{B+1}, A pins h_K); prior: X astronomical — cheap test, low prior. | Kill E if interface absent at pin or regulator mismatch. Q kills pre-registered: A if extrapolated X>10^12 or tail pricing fails t9/t12; B if h_K bound ratio >2^{B+1} at t12 (need <8); C if census product at B0≤10^8 does not separate. |
| P16 | Genus/Rédei inversion (t13 M13.2/M13.3 paper half) | Resolvent audit + double-count check: is genus part already inside H_known / BDDF W_S accounting; state exact genus-rank threshold. ECM disc factorisation + Rédei matrix are Batch Q. | INDIRECT only — standing kill: genus theory gives quotient of dual of Cl_K[2], cannot upper-bound dim Cl_S[2]. Ceiling is weaker named R6 hypothesis; Jason still decides. | Kill M13.3 if genus part already counted (double-count), or in Q if genus rank 0–1 at t17/t18/C19. Kill M13.1 in Q if ω(disc)>25 or rank mismatch. M13.4 Maire compositum: do not staff. |
| P17 | Cyclotomic factorwise lock (t16 M16.5 + M16.1 statement) | One-page Kummer-transplant paper test at t=13 (expected dead); write exact M16.1 mod-3/λ^4 product-class statement and incompatibility criterion for Q. Branch A t∈{6,8,9,12,16,18} only. | BYPASS-shaped, Branch A only. Bare sieve / Jacobian factorisation / pullback / Zsigmondy+Pell already dead in-repo — do not revive. | Kill M16.5 if no exact transplant statement. Q kills pre-registered: M16.1 if product class achievable with positive density; M16.3 if no exponent anomaly; M16.2 if sector hits at random rate. M16.4 queued behind cond2, not dispatched. |
| P18 | Grep-only wild cards (t25 M7/M9, t17 M17.7) | FLT/Faltings/Stacks-as-curve-killers and Schanuel: exact-statement match check only, pin check, effectiveness check. Background mining, no staffing beyond this row. | None direct; Faltings ineffective + LTS-impossible. | Kill on pin mismatch, ineffective constants, or no exact statement match (expected for all). |
| P19 | Deferred-batch spec freeze: spectral/QR/kernel/height thresholds (t05, t06, t11, t19, t20) | Paper only: freeze exact success/kill thresholds and script/bench specs so Batch Q/R agents execute without re-deriving — t05 ΔF(19)≥0.0071 / ΔF(18)≥0.078 / t17 ΔF≥0.154, M5.1 ΔS<0.001 kill; t06 throughput ≥0.5 vs ≤0.1 ms/block, axioms whitelist, soundness-lemma pinning list; t11 nodes >10^8 / cert >10 MB kills, B-mining ≥2x yield + ≥20% bits; t19 gain <0.5 (t14–16) / <2 (t17) kills; t20 H20.3 cut ≥0.013 t19, H20.1 ΔS≥0.0004 C19, H20.2 S≥0.7368 C19 / ≥0.7404 t18. No computation. | t05/t06/t20: BYPASS C19, possibly t18, never t17 (t20). t11 partial (relation half). t19 ceiling <1 margin + dual kill theorem. | Kill this row's spec if any threshold cannot be traced to its theory file section; thresholds are copied, not re-judged, in Batch P. Δ_loc subtraction = double-count unless re-derived in hg — automatic reject, noted in spec. |
| P20 | Coleman/Strassmann paper gates (t04 + t21, spec half) | Freeze gate specs for Batch R: t04 T2 Strassmann mutations (F=1+z rejected; j0-trap p=3,e=2,V=1 rejected; alpha0-unit accepted empty range), T3 coefficient-match target (Sage t8 export), T4 Cantor order m at p=3; t21 StrassmannZp toys (F=1+t, F=t²+3t p=3 e=2 tie, mutation must fail), distinguished/order API + Z_[p] completeness instance grep in Mathlib at pin. No Lean build. | Zero delta (Wall 2): true-annihilator promotion (t04) + C2 discharge all t, p≥3 (t21). Necessary for any Coleman closure. | Kill t21 route on paper if completeness instance absent at pin or API mismatch for non-unit leading coeff after scaling. t04 fallbacks pre-registered: Abel trace M4.3 >~1.5k LOC or abstract divisor theory ⇒ hypothesis-isolated B2; Delta_r>0 single-row exports ⇒ re-export full basis, do not weaken C1; 3\|m c0 tie at p=3 ⇒ switch disk p=5 or price precision lift. |

## Explicitly not in Batch P (deferred, with gate)

- **Batch Q (light scripts, after P verdicts):** quasi-RH pricing (P10
  PASS), t24 numeric κ kill (P15), t20 H20.3 ledger + H20.1 F(t), t19
  kernel SDP, t13 disc ECM + Rédei matrix, t16 M16.1 product-class,
  t15 L_p factorisation t∈{17,18,19} p∈{3,5,7,11} (kill permanently if
  irreducible at any good p; prior <5%), t09 T1 Frobenius char polys
  t=17,18,19 (kill M1 if no stable degree-2 factor at two good primes),
  t08 NS-rank script (kill if gain=rho−1=0 at all t — expected),
  t02 T1/T2, t03 M3.4 numeric gate, t05 M5.4 ceiling then M5.1/M5.5/
  M5.3, t06 surv(p) table p≤10^5, t10 subfield/degree execution,
  t11 T1/T3 probes, t12 ladder ell≤101. Actual sums only, no density
  pricing; RESULT + EXIT each; caps frozen.
- **Batch R (Lean serialized locally / per-target GHA, survivors only):**
  ERH closure build (P01 PASS only; Bach certificate pricing only if ERH
  alive — witnesses >~500k kill, else GRH-gate ~300 witnesses dominates),
  t22 Selmer-coset sieve t9 pilot (kerDim=4, 8 cosets, p≤200; kill if
  coset image undefinable without generators or kill rate <2%/prime),
  t23 T1 quadric models t7/t8 (kill if t8 coefficients >10^6) → T2
  Brauer candidates t10/C13 with negative control (kill if invariant
  sum 0 at both), StrassmannZp.lean 150–300 LOC (P20 spec; EXIT:0 +
  std axioms), t14 M14.4 reflection prototype, t04 T2/T3/T4, t06
  C19QRSieveBench variant 1, t20 H20.7 Nat.land benchmark (kill if
  ≥4 CPU-hours and LTS forbids sharding), t25 M5 pipeline on t6/t8
  (kill if t8 check time blows budget), t25 M8 one-field
  autoformalization pilot (kill if interface restatements, not
  discharge).
- **Do not staff at all:** t01-E, t07 classical CT for t17–19, t08
  depth≥2 absent rho>1, t09 naive Frey without ell-power discriminant
  (ell≥5, ell | v_q(Delta) at every bad q outside fixed finite set is
  the acceptance test before any staffing), t12 saturation-as-delta,
  t03 bespoke M2 while M3.1 alive, t10 direct Thue absent subfield
  structure, t13 M13.4/M13.5, t16 dead list (P17), t17 M17.7 beyond
  P18 grep, t20 H20.6 Vojta (ineffective), H20.5 Dobrowolski (1-page
  arithmetic kill if ever touched), t23 M5 Dogra unless T2/T3 positive,
  t25 M9 beyond P18.
- **Jason decisions untouched by Batch P:** R6 targeted GRH(zeta_L)
  (evaporates only if P01 eventually lands in-repo; LTS form still his),
  R4/cap raises, t25 M10 LTS two-tier negotiation. Batch P prices
  options; it does not take these forks.

## Dispatch order (parent)

1. P00 (template) — single agent, fast.
2. Wave P1 = P01–P10 in parallel (10 agents, disjoint). These carry
   every ceiling that could change the t17/t18/C19 wall (P01/P03/P10,
   all external leads, all paper-killable) plus the Poitou-stack audits
   (P02/P04/P05/P06/P07/P09) and the expected abc kill (P08).
3. Wave P2 = P11–P20 in parallel (10 agents, disjoint). Mostly cheap
   kills (P11/P17/P18) and spec freezes (P19/P20) that make Q/R
   executable without re-derivation.
4. Re-rank on P1+P2 RESULTs before staffing any Q/R build. In
   particular: P01 PASS re-prices P04–P07/P09 consumers; P03 PASS
   moots t17–19 delta work; P04 both-kill promotes t02 (P09/Q) to the
   M1 plan. Staffing builds before audits return is premature.
5. t17/t18 honesty note for every status quoting this queue: outside
   P01 (in-repo only), P03, P10, and Batch-R t22/t23, nothing here
   bypasses R6 for t17/t18. Moonshot count must not disguise that.

## theories-h2.md assembly outline

Current state (observed this run, read-only): `theories-h2.md` at repo
root already exists, 6190 lines, header `delta_paid=0 closes=0 all.
External claims leads until statement/axioms/pin audit.`, rank order
t17, t25, t18, t01, t03, t23, t04, t21, t14, t02, t20, t05, t06, t11,
t24, t12, t16, t10, t19, t13, t22, t07, t08, t15, t09, followed by
per-theory bodies under `# Rank tXX` separators. Batch P does not edit
it. Proposed v2 assembly (separate parent-authorised pass, mechanical
first, editorial second — never mixed):

1. **Front matter (new, ~2 pages):** title + date + `delta_paid=0
   closes=0` + leads disclaimer + venue rule (in-repo ≠ LTS) + pins
   (Lean v4.34.1, Mathlib d13f23b7) + how to read (PAY/BYPASS/INDIRECT
   definitions from rank_b method section).
2. **Merged moonshot table (new):** the deduplicated 30-row ranking —
   rank_a 12 rows + rank_b 18 rows, duplicates collapsed per Batch P
   dedup rule, each row: ceiling+venue, test cost P/L/M/H, exact kill
   criterion, Batch P/Q/R row ID. This table, not file order, is the
   dispatch authority. Note the known tension to resolve editorially:
   file rank order (t22 at 21, t23 at 6) vs moonshot rank (t22/t23 are
   the only in-repo GRH-independent t17–19 routes) — keep both, label
   which is which; do not silently re-order bodies to match the table.
3. **Batch ledger (new, append-only):** Batch P queue (this file's
   P00–P20) with verdict column filled as RESULTs land; Q/R queues
   appended when dispatched. One line per row, RESULT verbatim.
4. **Theory bodies (existing, mechanical):** `drafts/theories/t01.md`–
   `t25.md` concatenated in current rank order under `# Rank tXX`
   separators, byte-identical to sources at assembly time; assembly
   script records source line counts and verifies total + separator
   count (25) with grep, EXIT recorded. No content edits during
   concatenation.
5. **Header retrofit (editorial, separate pass, one agent per theory
   or scripted with review):** each theory body gains a 4-line header
   block — `VERDICT:`, `KILL:`, `CEILING: <PAY/BYPASS/INDIRECT +
   venue>`, `BATCH: <P/Q/R row IDs>` — copied from the merged table,
   so future ranking agents never need body reads (the swarm96 friction
   fix). Duplicate moonshot sections (ERH ×4, CFT ×3, abc ×3,
   comparator ×3) get a one-line pointer to the canonical Batch P row;
   bodies stay, staffing authority moves to the table.
6. **Dead appendix (new):** the do-not-staff list above, one line each
   with kill evidence pointer, so dead routes are not re-proposed.
7. **Provenance footer:** source files + line counts, assembly date,
   RESULT lines of the assembly pass, friction footer. Any later
   re-assembly bumps a version line in front matter; theories-h2.md is
   a generated view — `drafts/theories/` remains the editable source.

RESULT swarm97 theories_batch_p=1 merged=25_theories batchP_rows=21
(P00+P01-P20) waves=3 delta_paid=0 closes=0 external_claims=leads_only

Friction footer: rank_a and rank_b use different ranking keys
(delta-potential/test-cost vs ceiling×prior/cost with PAY/BYPASS/
INDIRECT kinds); merging required adopting rank_b's kind+venue labels
throughout and re-expressing rank_a rows in them — rule: one label
system per queue, stated in front matter. TauCeti appears under two
theories with different kill criteria; merged into one audit row with
two verdict lines rather than two agents reading the same repo — rule:
dedup by artefact audited, not by theory number. theories-h2.md was
already assembled (6190 lines) before this queue existed, so the
outline is a v2 retrofit (front table + ledger + headers), not a fresh
assembly — rule: check for existing assembled artefact before outlining
its creation. Memory-tight respected: two file reads, two bounded
greps, one write; no git/Lean/heavy/GHA/download.
