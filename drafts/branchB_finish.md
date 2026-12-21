# Branch B finish — C7 / C13 / C19 (t = 7, 13, 19)

Date: 2026-12-19. Disjoint scope: this file only. No Lean
check, no git, no heavy CAS by author; main agent serializes
Lean checks and the CAS queue. Focus: closing H2 only.

Branch B slice: `y ≡ 20 (mod 36)`, `y > 2000`,
`t ∈ {7, 13, 19}`, desk equation `x^2 + x + 1 = R_{2t}(y)`,
curve `C_t : W^2 = g_t(y) = 4R_{2t}(y) − 3`, `W = 2x + 1`,
genus `t − 1`. This is the R3 H3 leaf. "Finished" means, per
curve: named primitive annihilator row + p=3 gate + true-Ann
membership route + provenance labels discharged or explicitly
carried in the leaf statement + Lean field instantiated,
checked EXIT:0, standard axioms in scratch. Anything less is
Stage-1 and must be called Stage-1.

## 0. State in hand (do not recompute)

| curve | kerDim | threshold t−3 | σ | cond1 | isoUsed | GRH | Stage-1 row |
|---|---|---|---|---|---|---|---|
| C7 | 1 | 4 | 15/15 | 1 | 0 | **unconditional** (bnfcertify=1, 3.8s) | `[1,0,…,0]`, A(2)=1 |
| C13 | 2 | 10 | 27/27 | 1 | 0 | conditional (full+quotient certify EXIT:124 @3600s) | `[1,0,…,0]`, A(2)=1 |
| C19 | 6 (kerDimUpper 7) | 16 | 39/39 | 1 | 1 at v=2 | conditional (certify not attempted) | `[1,0,…,0]`, A(2)=1 |

- Selmer RESULT lines: `drafts/pari_20261219_c{7,13,19}_selmer_fast*.log`
  (C7 fast16 verifier PASS; C13 fast3; C19 fast3). All σ full
  rank, `g0ok=1`, kerDim well under threshold.
- Sage Stage-1 D0-log exports prec 10:
  `drafts/coleman_t{7,13,19}_p3_logD0_export.json`
  (kernel_dim 11/23/35; A_hol pass 6/12/18). Rows annihilate
  `log D0` only — necessary, not sufficient. Dimension
  counting never yields a gate row (C7: 2 of 5 primitive
  D0-kernel basis rows fail `A(2) ≢ 0 mod 3`).
- Gate geometry settled: p=3 S-centred Newton gate,
  `A(2) ≢ 0 (mod 3)` forces `v3(F_α(P)) = m = v3(W)` on the
  whole endgame disk; nested survivor classes converge
  3-adically to `S = (r, −1/2)`, no integer point reaches it.
  Do not staff subdisk refinement / MW sieve against survivor
  classes. Per-t endgame residues differ (t7 y≡2, t13 y≡38,
  t19 y≡47 mod 81); never template.
- `(2,90)` is not on C7 (8191 = R₁₃(2); C7 needs 16383).
  Any consumer citing it is stale; known points are exactly
  `(y,x) = (0,0), (0,−1), ∞` as far as known — completeness
  is the closure target, not claimed.
- GateCert3 extraction ready, unchecked
  (`drafts/gatecert3_lean_ready.md`, plan
  `drafts/gatecert3_check_plan.md`): `shape`/`vanishes` are
  labelled theory fields. EXIT:0 on it proves finite
  gate/assembly only, never H3 closure.

## 1. Critical path: Stoll cond2 (Route A), per curve

Route A (preferred, `drafts/stoll_bypass_design.md`,
`drafts/coleman_true_ann_plan.md` §1): Γ = ⟨D0⟩; cond1 done
everywhere (ker σ ⊆ ⟨d0⟩, subject to §3 caveats); cond2
`q(i(X)+Γ) ∩ im σ ⊆ {0, σ(d0)}`, X = {y ≡ 4 mod 8} (Branch B
lands here), halving tree at p=2. Pass ⇒ every rational
endgame point lies in saturation(⟨D0⟩) ⇒ Stage-1 row is a
true-Ann row for the slice. No MW generators, no saturation
index. Cond2 is not yet computed for any curve; halving code
does not exist yet. This is the Branch B critical path.

1. **C7 — cond2 vacuous, validation only.** s=1, rank σ=1,
   σ(d0)=e₁₁≠0, im σ = π₂(Γ); tag `im_eq_pi2Gamma`, q not
   computed, no placeholder qSet in Lean. C7 is unconditional
   and is the first-closed-curve calibration artifact: fused
   Stoll+Coleman field end-to-end in Lean first (§4), and the
   halving implementation is validated on C7 plumbing
   (precision, constancy on y≡4 mod 8, unique halves from
   J(Q₂)[2]=0 via total ramification at 2, calibration
   asserts vec(i(P₄))=σ(d0), vec(D0)=σ(d0), sum 0) before any
   C13 slot. Measured C7 depth/|Y|/runtime are C13 budget
   inputs; do not extrapolate linearly (genus 6→12, e 13→25).
2. **C13 — first genuine gate.** s=2, kerSigmaDim=0,
   |im σ|=4 vs |π₂(Γ)|=2; two extra elements must be shown
   absent from Y=q(i(X)+Γ). Design pinned in
   `drafts/stoll_cond2_c13_design.md`: representatives
   y=4,12,20,28; e=25; N=70 rerun 80, Y/depth/vectors
   asserted identical; depth cap 40 pre-registered, cap hit =
   reported FAIL, never truncated Y; per-node Mumford-doubling
   assert; calibration asserts before tree.
   **Blocking dependency: emit C13 Selmer JSON + verifier
   first** (`drafts/c13_json_export_plan.md`): current exporter
   has no JSON writer, rerun ~442s precedent, schema v2,
   kernel cert generalised to kerDim=2, RESULT tokens must
   match fast3 exactly or stop/diagnose, verifier same slot,
   `omittedModelBadPrimes:[269]` recorded (269 unramified
   index prime; audit deferred-but-recorded). testCoeffs/
   testLabels echo verbatim into halving export or Y vectors
   are incomparable to colspace(σ).
3. **C19 — s=6, e=37, N≥84.** Same pipeline, priced from
   measured C13 halving cost before staffing. Prerequisites
   beyond C13's: JSON+verifier emitted; iso row dealt with
   (§3) before cond2 is trusted — label `ISO-ROW-OPEN` until
   then and do not quote cond1 as settled. t19 Branch A
   reuses this field/Selmer state; no duplicate bnfinit.

Export discipline (all curves): `stoll_q_*_export.json` with
t/model/disk/representatives/testLabels echo + Selmer export
filename, tool/version, N; tree nodes (parent, Mumford coeffs
mod 2^N as strings, pairing vector length 2t+1, divisible +
doubling flags); Y; imSigmaBasis; π₂(Γ)={0,σ(d0)}; cond2
recomputed by independent verifier from Y+σ (mutation tests:
flip Y entry to extra im-σ element must fail; truncate node
must fail); provenance flags `HALVING-PRECISION-N`,
`Q-CONSTANCY-COR3.2` or exported finite partition,
`J_Q2_2TORSION-ZERO` with Newton certificate per curve.
Schema ships with Lean consumer template before exporter runs.

Failure routing, pre-registered: inclusion failure (extra
im-σ element in Y) is a mathematical outcome, not a bug by
default — recheck calibration/precision once, then route that
curve only to Route B (§2), log offending Y class; never
widen partition to make it pass. Precision instability: raise
N once, then log depth/ν and stop. Partition explosion: log,
route to §2.

## 2. Route B (fallback per failed curve only)

Finite-index subgroup H ⊆ J(Q) suffices; full MW basis never
required. Mumford divisor sieve designs:
`drafts/c13_generator_search_design.md`,
`drafts/c19_generator_search_design.md`; δ(D)=(−1)^d·u(θ),
θ=1/z, calibrate u=y reproducing d0 before trusting any hit;
claimed points ship substitution checks. s independent
classes ⇒ rank=s, Sha[2]=0, Ann = kernel of s×g Sage log
matrix; exhibit gate row in kernel, re-verify A(2) on the
exhibited row (never inherit Stage-1 pass counts). Parity
recomputed from actual kerDims (C13 s=2 ⇒ rank even modulo
Sha/divisibility; C19 s≤7 via kerDimUpper until isoUsed=0,
not s=6). CT matrix identically zero by reciprocity;
r = s − ρ − dim(Sha[2]∩Sha_div); CT in PARI last resort.
No Magma licence — do not staff Magma routes. Saturation:
span needs no index; orthogonality claims state p-saturation
(2-saturation free at count=s, 3-saturation not).

## 3. Provenance debts (travel with every claim)

- **GRH (C13, C19).** Ambient exhaustive only under GRH;
  failure shrinks ambient — the dangerous direction for
  Route A robustness. Rows carry `GRH-CONDITIONAL` until
  discharged. Slack absorption: need ambient defect
  δ = δ_class + δ_unit ≤ slack (C13 slack 8, C19 slack 10),
  not h_K=1. C13 full+quotient certify both EXIT:124
  @3600s — closed as a route; longer run is a Jason
  machine-commitment decision, diagnostic (stage prints)
  before any rerun. C19 certify not attempted; C13 precedent
  makes quotient success unlikely — diagnostic first, no
  speculative slot past the mapped cliff. δ_unit routes
  (2-saturation primitive, index prime-divisor bound) are
  research items toy-calibrated on C7; regulator lower
  bounds, Minkowski/analytic/genus routes are dead — do not
  restaff. Fallback if GRH stands: H3 leaf statement carries
  the GRH label explicitly; per-field discharge shrinks the
  conditional surface. Never silently upgrade.
- **Iso row (C19).** One ALGEBRAIC-B2a row at v=2, true span
  17/18. Not critical-path for the kerDim bound
  (kerDimUpper 7 ≪ threshold 16; quote that, never bare 6),
  but it can shrink exported kernel below true Selmer —
  exactly the direction voiding Route A robustness. Before
  C19 cond2 is trusted: replace with true row (exact square
  test via factorpadic + idealstar/ideallog on the
  uncertifiedIndependent candidates, per
  `drafts/iso_row_replacement_plan.md` Route A; do not widen
  quad Amax) or supply B2a justification. Lean cert omits
  iso rows; slack absorbs.
- **JSON/verifier owed** for C13/C19 (log-only today);
  verifier recomputes σ, kerSigma, cond1, cond2, kerDimUpper
  from exported matrices, never trusts GP booleans. RESULT
  lines carry s, kerSigmaDim, rankSigma, sigmaD0_nonzero,
  cond2 tag alongside cond1 from now on (augmented
  sigma_rank ≠ rank σ — the vacuity screen had to grep 14
  logs to recover this).

## 4. Lean / LTS landing order (main agent, serialized)

1. GateCert3 standalone check per
   `drafts/gatecert3_check_plan.md` (verbatim extraction, two
   minimal imports, LTS lint on extracted bytes, axioms
   scratch, two-attempt stop). Proves finite layer only.
2. C7 fused field end-to-end: `Cond2Evidence.ImEqPi2Gamma`
   constructor (no qSet), annihilator_vanishes_of_stoll
   consuming finite cond1 check + Sage D0-log orthogonality
   at stated precision (precision-to-exactness labelled),
   obligation rows S1a (σ identification B2a), S1c (Stoll
   Thm 2.1, published), per-field, never vacuous. C7
   unconditional ⇒ calibration artifact for H3 sizing.
3. C13: JSON+verifier → halving → `QSetInclusion`
   instantiation (σ 27×2, qSet=Y, decide/F2KernelCert,
   generator-transcribed, never hand-copied) → gate row
   re-verified A_full and A_hol, stop on disagreement
   (2g vs g convention). GRH label in field/leaf.
4. C19: JSON+verifier + iso resolution → halving (priced
   from C13) → same instantiation (σ 39×6).
5. Assembly: H3 leaf kept as stated in R3 (H1–H4, R3 is
   last slot; no re-cut for sub-slice progress); equation-form
   conversion via checked `eq_repunit_of_mul`
   (`drafts/lts_gatecert_bridge.md`); minimal Mathlib imports
   only; submission-pin v4.33.1 port check before any LTS
   claim; credits Gemini Neon High (spectral credits not
   copied here). Theory fields B1/B2/C1/C2 proved in-file or
   carried in leaf — never transcription-filled.
6. Docs same turn as each RESULT/EXIT:0: STATUS/plan/README/
   OBLIGATIONS/agents.md, one live status sheet max, dated
   supersedes-line. Nothing submitted without Jason approval.

## 5. Acceptance checklist per curve

- [ ] Selmer JSON emitted + verifier PASS (recomputed σ/cond1;
      C7 already, C13/C19 owed)
- [ ] Cond2: vacuity tag (C7) or Y export + verifier-recomputed
      inclusion, N→N+10 stable (C13/C19)
- [ ] Named primitive row, A(2) mod 3 ≠ 0 re-verified on final
      row, A_full/A_hol agree
- [ ] Provenance: GRH discharged or label carried; isoUsed=0
      or kerDimUpper quoted + B2a/true-row resolution (C19)
- [ ] Lean field instantiated, EXIT:0, standard axioms scratch
- [ ] Docs updated same turn; friction footer on every report

## Friction footer

- Trouble: Branch B read as "data done" from kerDims + Stage-1
  rows while cond2, JSON/verifier (C13/C19), iso row (C19),
  and GRH (C13/C19) are all still open; each debt lives in a
  different draft, so no single sheet prices finishing.
- Rule: Branch B claims state curve + cond2 tag + JSON/verifier
  status + GRH/iso labels in the same sentence; this sheet is
  the one live Branch B queue, superseded in place on every
  RESULT, never stacked.
- Expected effect: halving gets staffed before more
  Selmer-adjacent work; C13 JSON dependency surfaces before a
  halving slot is burned; no Stage-1 row promoted by
  transcription.
