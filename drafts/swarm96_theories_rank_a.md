# Swarm96 — Theories rank A (t01–t12 moonshots)

Scope: light ranking only, from headers/verdicts/kill sections of
`drafts/theories/t01.md`..`t12.md`. No git/Lean/heavy/GHA/download run.
`delta_paid=0` for every row until a checked artefact says otherwise;
GRH/certify labels unchanged. All December-2026 external claims
(OpenAI ERH/abc, Hexagon, TauCeti, Prove2Me, lean-pool Odlyzko, Axiom,
FLT formal groups, ABC-RESEARCH, etc.) are **leads**, not facts, until
statement + pin + axioms + licence audit with EXIT:0 in our tree.

Ranking key: (i) delta_paid potential = can it pay `delta_class<=B_t`
(or equivalently close a curve bypassing delta), for how many t, in-repo
vs LTS; (ii) test cost = cheapest falsifying test first. A cheap kill
outranks an expensive maybe.

## Ranked table

| # | Theory | delta_paid potential | Cheapest decisive test (cost) | Exact kill criterion |
|---|--------|----------------------|-------------------------------|----------------------|
| 1 | **t01 Poitou-in-Lean by importing Dec-2026 analytic stack** | Highest: direct BDDF/Poitou payment t10–t16 unconditional; ERH-import backup would discharge R6/GRH(zeta_L) t17/t18/C19 **in-repo only** (1083-module closure is not LTS single-file). Numeric side already closes t9/t12 margins; `PoitouBDDFCert.lean` isolates analytic Prop. | Fetch + signature/axioms/pin audit of lean-pool Odlyzko (Moonshot A), then ERH quantifier audit (B), then TauCeti build probe at pin (C). Paper/fetch cost, no heavy run. | A: (r1,r2) generality or F-hypotheses (plateau f C1, f'' jumps; strip positivity ≠ fhat>=0) reject r1=1 / our f. B: ERH only for K_t itself, not unramified elementary 2-extension L, or statement ≠ Mathlib `dedekindZeta`. C: signature mismatch (Gamma_R(2s)^r2 etc.) / does not build at pin d13f23b7. F (Gaussian swap): recomputed t12 margin <0.5. E (reverse Odlyzko) already dead: rd_K 63–171 >> 22.38, no contradiction. |
| 2 | **t03 Dedekind zeta: import completed-zeta package** | High but indirect: deletes M2 (functional equation/order-1 growth for zeta_L) from Poitou critical path; pays no delta alone — M1 (4.2–5.5k LOC) + M4 (1.1–1.6k) remain regardless. | Fetch Prove2Me artefact, record licence/LOC/pin diff v4.33.1→v4.34.1; numeric M3.4 gate at Q and Q(sqrt5) first (light code). | M3.1: source unavailable, proof >~20k LOC, import closure exceeds LTS budget, Gamma/discr normalisation or xi-nonvanishing mismatch vs §2.2 contract. Bespoke M2 killed unless M3.1 dies (unit domain of L rank d·t-1; specialisation does not shrink hard part). Tate/adelic M3.5 pruned unless M3.1 already adelic/paid. |
| 3 | **t02 Hilbert reciprocity, specialised to K_t only** | High: M1 is the other Poitou blocker; specialised identity `(a,b)_{v2}(a,b)_inf=1` on V_{K_t} is the only route beating 10–13.5k LOC Poitou estimate materially. Partial win (descent local + isotropy finite-check) still valuable, GRH-labelled honestly. | T1–T4 cheap/falsifiable: explicit 2-adic computation t=3,4,5; counterexample hunt t=3..8; paper descent-locality proof; grep-level Mathlib audit. No build before these. | Any proof sketch invoking Artin reciprocity / Poitou–Tate / general CFT = kill (that is the thing being avoided). T2: identity fails, or holds with no norm formula and no finite-check isotropy route (§3.2c fails). T6 negative control must detect sign/drop-u>0/narrow-class mutations, else vacuous — kill. Literature route C: max one timeboxed agent, not a build. |
| 4 | **t05 Spectral height moonshots** | No delta_class payment, but equivalent closure potential: ΔF(19)>=0.0071 ⇒ C19 M<=32 single-file QR path; ΔF(18)>=0.078 ⇒ t18; t17 presumed dead unless ΔF>=0.154 (R6 remains fallback). | M5.4 ceiling computation: 1 script, kills/confirms all spectral variants. Then M5.1 symmetrised (S,R), M5.5 local-interval audit, M5.3 cover optimizer N∈{6,12} t19 only. Light CAS. | M5.1: ΔS<0.001 (C19 needs slope +0.0008, t18 +0.0044 — below that, dead). Cover: exact-rational (S,R,C) triple gives ΔF below thresholds above, or balance rule violated (one line >half weight). M5.6 wheel: density gain <10x at W<=1e9 (exact counts, never 2^-K). M5.7 Baker: reduced bound >e^36. Δ_loc subtraction = double-count unless re-derived in hg — automatic reject. |
| 5 | **t06 QR sieve in Lean kernel** | Zero delta; C19-only closure bypass (in-repo unconditional at M=35.45 sharded; LTS only if throughput/kernel shape allows single-file). Does not touch t17/t18 (F<0 there). | `C19QRSieveBench.lean` variant 1 + exact surv(p) table p<=1e5 (light Python). One bench decides main-line vs shard-only. | Throughput >=0.5 ms/block with no spectral tightening ⇒ shard-only, R6(19) stays LTS route. <=0.1 ms/block ⇒ M=35.45 single-file live. Also kill/reject: `decide` without `+kernel` acceptance, mask literals as List ASTs (OOM), soundness lemma not pinning Branch B class / Jacobi gcd(y-1,149)>1 case / known-point carve-out / Y=floor(e^M) from proved spectral statement. Axioms whitelist only (propext/Classical.choice/Quot.sound). |
| 6 | **t04 Coleman via formal-group logarithm** | Zero delta (Wall 2, not Wall 1), but necessary for any Coleman closure: true-annihilator promotion. Interface files exist (FormalGroupLog 313 + ColemanTrueAnnihilator 428 lines, Lean-UNCHECKED at writing). Ranked below delta routes only because brief ranks by delta_paid. | T2 Strassmann gate standalone + mutations (F=1+z rejected; j0-trap p=3,e=2,V=1 rejected; alpha0-unit accepted empty range); T3 coefficient match vs Sage t8 export; T4 Cantor order m at p=3. Parent/GHA Lean, not this agent. | Abel trace M4.3 >~1.5k LOC or needs abstract divisor theory ⇒ fall back to hypothesis-isolated B2, ship conditional-on-B2. Delta_r>0 with single-row Stage-1 exports ⇒ re-export full basis before C1, do not weaken C1. 3\|m with c0 valuation tie at p=3 ⇒ switch disk to p=5 or price precision lift explicitly. LTS: 2.8–3.8k LOC + witness data must fit 30min/7GB single file. |
| 7 | **t11 LLL/BKZ class-group certificates** | Partial: B (witness mining/shrinking) is engineering inside current BDDF plan, measurable payoff; A (certified 2-saturation) would give relation half of delta_class an unconditional Lean certificate independent of bnfcertify, but generation half still needs BDDF+Poitou. Neither touches t17/t18/C19. | T1+T3 cheap probes first (paper/CAS-light): enumeration node estimate; witness yield/time. T2 next; T4/T5 only if probe survives. Caps frozen. | A: estimated Fincke–Pohst nodes >1e8, or certificate >10 MB/field (CAS proof, not LTS), or regulator radius R_K^{1/(t-1)} blow-up confirmed t>=14 (expected killer above t11). B-mining: yield/time not >=2x better, or mean bits drop <20%. Kernel Gram check (dim-31) exceeds budget ⇒ kill/park. Gram integrality/denominator mutation must be caught. |
| 8 | **t12 Unit saturation (t12 focus)** | Near-zero delta: delta_unit=0 already done (rank 12/12, odd ell<=7 full rank 11); saturation constrains I_unit, never I_gen alone — standalone delta_class proof impossible in principle. Only touch is Moonshot B via hR identity + rigorous residue interval + I_rel bound nobody has. A (formalise certificate shapes) is cheap insurance, not payment. B_12=2 remains BDDF+Poitou's job. | Ladder ell<=101 t12 only with per-ell controls (light, existing script); interval pricing on paper (Belabas–Friedman width vs Euler product); checker prototype kernel time/RSS via parent GHA. | B: (i) any ell<=L rank <11 genuine (would contradict delta_unit=0 — investigate, not progress); (ii) rigorous residue interval width >= factor 2 at feasible length (needs <8(1-eps); Mertens ±35% nowhere near). A: checker elaboration/kernel time outside LTS CI budget at degree 23. D: soundness lemma needs class-group input ⇒ kill. Rank inside file: A > B(tests 1+3) > D > C. |
| 9 | **t10 Bilu–Hanrot / Tzanakis Thue** | Direct route NO-GO (unit rank t-1, degree explodes; inherits delta, does not unblock Coleman/cond2). One variant: Eisenstein/two-log Baker, independent per-t closure most plausible t17, judged 5–10% [design]; direct Thue <2%; effective-Baker import audit-clean ~30%. Value is mostly the audit serving other Baker moonshots. | §6 cheap-first: subfield-structure test; degree check (explodes already t=3?); import-statement audit (rational-only? constants?); only then two-log form + Baker–Davenport in Python, count survivors. | No subfield structure ⇒ kill direct route permanently (expected). Thue degree explodes at small t ⇒ kill §4 variant. Import statement rational-only / constant unusable ⇒ kill import route. Reduced bound >1e6 cases ⇒ kill. |
| 10 | **t09 Modular methods (Frey/Darmon/level lowering)** | Lottery ticket, cheap draw: structural obstruction — natural Frey discriminant is a square (up to small factors), not ell-th power, so Ribet lowering does not strip bad primes. Only live shot M1: elliptic quotient C_t→E + rank-0/MW. No delta, no % change (~83%/~57% judgement unchanged in file). | T1 Sage (no Magma): Frobenius char polys at good primes, t=17,18,19, look for stable degree-2 factor. Light. | Char polys irreducible-ish, distinct roots, no degree-2 factor at two good primes ⇒ J_t simple, no quotient, kill M1. Any Frey proposal must first exhibit ell>=5 with ell \| v_q(Delta) at every bad q outside fixed finite set (§2 acceptance test) before newform/modularity/Lean-import work is staffed. No identity in searched family ⇒ kill that variant. Import route: kill if not importable without millions of LOC. |
| 11 | **t07 Cassels–Tate pairing** | Classical CT: zero delta, proven in-file — rho raises tolerable B to B+rho but BDDF deficits t17–19 (18–29) dwarf any even rho<=s; CT measures Sha, sigma-blind, immunity 4c already killed logically. Only live item is Morgan–Smith SMod modified-condition pairing (= mechanism 4a/4b in CT clothing), at most one calibration slot C7 then t8. Nonzero classical rho at t17–19 is explicitly not progress. | T0/T1 paper/formula audit first (dual side = Q in disguise?); calibration C7 [0], C13 forced 0, t8 rho∈{0,2}. No heavy CAS until T2 passes. Lean matrix checker T4 only if T2/T3 produce a matrix. | T0: formula contains dim Q both sides equal coefficient ⇒ kill. T1: SMod matrix forced zero on C13 (known kerDim=2, cond1=1) ⇒ kill. Any §3 cassels_tate_target test fails, or per-(j,v) local data not computable from exported Grams without covering data ⇒ kill/park. Expected outcome pre-registered: T0/T1 kill. |
| 12 | **t08 Chabauty–Kim depth>=2** | Zero delta expected: depth-1 already favourable (rank ~1 << g-2 conditional on delta); walls are delta proof + Coleman formalisation, not rank>=genus. Depth-2 gain = rho-1 where rho=rank NS(J/Q); generic Jacobian rho=1 ⇒ gain 0. Formalisation strictly larger than Coleman (etale pi1, p-adic Hodge, heights absent from Mathlib); genus 16–18 computations unimplemented in Sage, Magma unavailable. | `ck_ns_rank_t17_19.py`: NS/endomorphism bounds t=17,18,19, RESULT rho_lb/rho_ub/gain. Light Sage/PARI. Do not build M8.6 Lean interface before this passes (prep-sheet trap). | gain=rho-1=0 at all three t ⇒ M8.1 dead in rank form (expected verdict). Quadratic Chabauty Magma-only at genus>=16 ⇒ kill. M8.2 calibration t8: no separation beyond linear gate ⇒ kill permanently. No map C_t→P1\{0,1,inf} ⇒ kill M8.4-style variant. Dimension inequality alone (Zehavi/Goel leads) never counts as closure. |

## Cross-cutting notes

- **Delta critical path is t01+t03+t02 as one stack**, not three
  independent bets: t01 imports the explicit-formula layer, t03 deletes
  M2, t02 is M1. If t01-A audit passes, t03/t02 pricing must be redone
  before staffing either — the import may already contain their content.
  Conversely if t01 leads all fail audit, t02-A + t03-M3.1 is the honest
  build route and Poitou total (10–13.5k LOC) needs re-pricing / Jason
  decision on R6-style named-hypothesis interim for t10–t16.
- **C19 has two non-delta bypasses** (t05 spectral ΔF, t06 kernel sieve)
  that compose: t05 success (M<=32) makes t06 single-file; t06 bench
  result prices how much t05 gain is actually needed. Run t05-M5.4
  ceiling + t06 bench before any cover-shopping.
- **t17/t18 have no cheap bypass in t01–t12** except t01-B ERH import
  (in-repo only, lead) and t10 Eisenstein-Baker (5–10% design judgement).
  Everything else either inherits delta (t10 direct, t08, t07) or is
  C19/t<=16-scoped (t05, t06, t11, t12). R6 targeted GRH(zeta_L) remains
  the stated fallback; do not let moonshot count disguise that.
- **Dead-on-arrival, do not re-propose:** t01-E reverse Odlyzko,
  t07 classical CT for t17–19, t08 depth>=2 absent rho>1, t09 naive Frey
  without ell-power discriminant, t12 saturation-as-delta, t03 bespoke
  M2 while M3.1 alive, t10 direct Thue absent subfield structure.
- Venue labels mandatory: in-repo unconditional ≠ LTS-submittable
  (t01-B, t06 sharded). Never quote delta_paid without venue.

## Recommended dispatch order (parent)

1. t01 A/B signature audits + t03 fetch/licence + M3.4 numeric gate
   (all fetch/paper/light; one agent each, disjoint).
2. t02 T1–T4; t05 M5.4 ceiling; t06 bench + surv(p) table.
3. Cheap kills in parallel: t08 NS rank, t09 T1 char polys, t07 T0/T1,
   t10 subfield/degree test, t11 T1/T3, t12 ladder+interval pricing.
4. t04 T2/T3/T4 via parent-serialised/GHA Lean slot (not light agents).
5. Re-rank after step 1–2 RESULTs; staffing any build (t02-B theta,
   t03 M4 contract, t04 M4.3) before audits return is premature.

RESULT swarm96 theories_rank_a=1 ranked=12 delta_paid=0 closes=0
external_claims=leads_only

Friction footer: brief said read headers/verdicts only; full files are
156–374 lines each and verdict/kill material is split between §0 and
tail sections, so grep for verdict/kill/rank plus head/tail was needed —
rule: theory files should carry a one-line `VERDICT:` + `KILL:` in the
header so ranking agents never need body reads. No friction from
external sources this run (none consulted; all external claims inherited
as leads from t01–t12 and labelled as such). Memory-tight constraint
respected: two bounded greps, one write, no Lean/heavy/GHA/git.
