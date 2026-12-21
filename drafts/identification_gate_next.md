# Identification gates after the cond2 bridge — exact next obligations

Date: 2026-12-20. H2 swarm15 10/10, disjoint scope: this file
only. No Lean check, no git, no heavy CAS by author; main agent
serializes Lean, one heavy CAS at a time. Nothing
committed/pushed/submitted without Jason approval.

Inputs read: `OBLIGATIONS.md` rows 19/47–50 + §11 P1/P4/P6,
`drafts/stoll_bypass_design.md` §5 (S1a/S1b/S1c definitions),
`drafts/coleman_true_ann_plan.md` §§4–6,
`drafts/gatecert3_theory_next.md` (C7/C13 shape/vanishes
V0–V7/S1–S5), `drafts/cond2_bridge_t6t8_design.md`,
`drafts/coleman_branchA_next.md`. This file discharges nothing
and supersedes none of them; it is the ordered gate list that
sits *after* the cond2 finite bridge and *before* any
`curve_A`/`curve_B` wiring claim, so the next briefs do not
re-derive which identification is owed where.

## 0. Landed state consumed (quote, do not upgrade)

Finite layer only, all identification-gated:

- **C7/C13 cond2 bridge** checked, audited, axioms clean
  (`drafts/cond2_v3_audit.md`,
  `drafts/check_20261219_cond2_axioms.log`): C7 vacuous tag
  `im_eq_pi2Gamma` (s=1, validation Y is
  `VALIDATION-ONLY-NOT-C7-GATE`, S1b not applicable); C13
  `q_computed` PASS N=170, GRH=1, isoUsed=0 (N=130 EXIT:4
  trust-floor log is evidence, never quoted).
- **t6/t8 cond2 bridge finite layer DISCHARGED**
  2026-12-20 ~01:24 PST: `drafts/h2_stoll_cond2_bridge.lean`
  sha256 `2f5b94d1…08b8d8c231`, serialized check EXIT:0
  (`drafts/check_20261220_cond2_bridge_t6t8.log`), axiom gate
  EXIT:0 (`drafts/check_20261220_cond2_t6t8_axioms.log`):
  shape/cond1/ker/sigmaD0/im-enumeration axiom-free,
  `cond2_t6`/`cond2_t8` (+excluded) propext-only — never quote
  those two as axiom-free. t6: s=kerDim=3, |Y|=4,
  N_pair [610,620], constancy mod4, **depUsed=1 quoted with
  every t6 claim**; t8: s=kerDim=3, |Y|=4, N_pair [1280,1290],
  constancy mod4, depUsed=0. Diag runs (t6 N=600, t8 N=1400)
  were no-PASS-claim pricing; quote prod only.
  Unconditionality rests on the v3 exports'
  certifyMode=2/certifyResult=1, not on the halving logs'
  `GRH=unknown` tag.
- **GateCert3 finite layer** EXIT:0
  (`drafts/check_20261219_gatecert3_v3.log`); `shape`/`vanishes`
  are labelled theory fields taken as arguments. Stage-1
  Branch B rows `[1,0,…,0]`, `A(2)=1` are
  necessary-not-sufficient; no real Coleman row exists yet on
  Branch A (validators PASS only, OBLIGATIONS P4).
- **Not landed, do not template from the above:** C19 cond2
  (toy queued, N=230/240 tree unrun, isoUsed=1,
  kerDimUpper=7 — never bare kerDim at isoUsed=0 strength);
  t9–t18 cond2 rollout (GRH-conditional, per-curve N from
  measured loss); GRH removal (δ≤slack route; certify
  EXIT:124 expiries are not success and cap extensions are
  Jason decisions).

A bridge EXIT:0 proves statements about transcribed Bool
lists. Every gate below is what identifies those lists, and
the Coleman row, with the actual mathematics. Until a gate's
acceptance line is met, its label travels in every claim
sentence, doc comment, and OBLIGATIONS row that consumes it.

## 1. Gate 0 — pins before any discharge (blocking, paper only)

No S1/shape/vanishes work starts until these are recorded
(main agent records in OBLIGATIONS; swarm drafts propose):

1. **Curve/slice/disk pin per curve.** Equation form
   `C_t: W^2 = g_t(y) = 4R_{2t}(y)-3`, `W=2x+1`, genus `t-1`;
   slice (Branch B `y%36=20`, Branch A `y%12=0`); Stoll disk
   `X` (Branch B `y≡4 mod 8`; Branch A `y≡0 mod 4`, constancy
   modulus as exported — mod4 at t6/t8, mod8 at C7/C13) with
   the slice⊆X inclusion written out; Coleman prime/disk set
   per curve (Branch B p=3 endgame disk; Branch A t6 p5
   3 disks incl. ramified `y≡1`, t8 p3 2 known disks) with
   `#C(F_p)` checksum, affine disks separated from ∞.
2. **Full row vs truncation pin.** α is the full 2g de Rham
   row in basis `ω_i = y^i dy/W`, `i=0..2g-1`, Sage factor
   `2·4^(i+1-t)` carried explicitly; GateCert3's length-g
   `row` is its holomorphic truncation. Orthogonality lives
   in the full row (Branch B: last coefficient
   45792/19476 mod 3^10); `shape`/`vanishes` stated for the
   truncation alone would be a silent non-proof
   (`gatecert3_theory_next.md` §1.1). Branch A analogue:
   report `A_full` and `A_hol`, stop on disagreement.
3. **Proxy/normalisation pin.** One definition under which
   `shape` and `vanishes` are simultaneously meaningful:
   either restate over `Q_3`/`Z_3` (resp. `Q_p`/`Z_p`)
   `F_α(P)=⟨α, log[P-∞]⟩`, or a ℤ proxy with explicit
   scaling/rounding proved for both fields. A proxy defined
   only up to the two fields' conclusions is circular and
   forbidden. Basepoint identity (`F_α(S)=0` via `[S-∞]`
   2-torsion at Branch B; Branch A known-disk centres) stated
   once, cited by both fields — two normalisations = gap.
4. **Provenance pin per curve.** GRH / isoUsed /
   kerDimUpper / slack / depUsed / certify status
   (full/quotient/none) / Stage-1 vs true-Ann / cond2 tag
   (`im_eq_pi2Gamma` / `q_computed_validation` /
   `q_computed`) + verifier status, with preflight
   `s = sigmaCols = kerDim` asserted (halving off
   `s<kerDim` exports is forbidden; old v2 ⟨d0⟩-only σ is
   void, never transcribe from it).

Acceptance: the four pins written in the consuming file's
header + OBLIGATIONS row. A discharge brief that cannot fill
them is not ready to staff.

## 2. Gate T — transcribed-list identification (Lean-adjacent)

Obligation: the Bool lists in the bridge (`sigmaCols*`,
`sigmaD0_*`, `qSet*`, `testLabels*`, `pi2Gamma*`) *are* the
exported data, byte-for-byte, in export order.

- Generator-transcribed only, never hand-copied; generator
  emits `d0Coords` Bool list from the export (t6 `[1,1,0]`,
  t8 `[1,0,1]` — not the C7/C13 all-ones coincidence).
- Header pins: q-export sha256, `selmer_json_sha256` (must
  equal the v3 hash the halving consumed; a re-export hash
  discrepancy is flagged, not silently absorbed), `N_pair`,
  tag, depth, |Y|, constancy/partition shape, `code_hash`,
  GRH/certify pointer, depUsed (t6), pending-gates list.
- Regeneration reproduces prior sections byte-identically;
  unclean diff = stop, no hand-merge. `qSet` preserves export
  order (partition union transcribed as the union, never
  per-representative qSets); `testLabels` verbatim including
  irregularities (t6 ends `one_plus_pi2_pow_2`; t8 skips
  a12/a17–a20) — the irregularities are what the pin is for.
- Independent verifier recomputes σ/ker/cond1/cond2 from the
  exported matrices (Q-verifier `ok=1` in-log, saved log
  path); RESULT booleans are reports, not certificates. A
  verifier PASS with no saved log is unverified.

Split: **Lean** checks only finite facts about the lists
(shape lengths, cond1, ker triviality, `sigmaD0_eq`
cross-check between separately transcribed lists, cond2
inclusion/exclusions, im enumeration — `decide +kernel`,
axioms scratch standard-only). **External** (generator +
verifier + hash chain) carries Gate T itself. Lean never
verifies halving-tree arithmetic mod 2^N; that stays with the
external verifier, and tree *completeness* stays labelled
(S1b) regardless — in-Lean Mumford checking buys little and
is skipped initially (`stoll_bypass_design.md` §5).

## 3. Gate S1a — σ identification (theory, labelled B2a)

Obligation, per curve: exported `sigmaMatrix` is Stoll's σ
on a basis of a group containing `Sel^(2)` (fake Selmer
allowed, §3 robustness), coordinates identified with
`J(Q_2)/2J(Q_2)` via `δ_2` / B2a normalisation, and
`sigmaD0 = σ(d0)`, `pi2Gamma = {0, sigmaD0} = π₂(Γ)`,
`Γ=⟨D0⟩`. Sub-obligations, each cited or labelled, none
recomputed by the finite check:

1. **Ambient exhaustiveness direction.** Route A robustness
   needs exported kernel ⊇ true Selmer (ambient exhaustive +
   local conditions necessary). State which direction is
   consumed; GRH failure shrinking the ambient (missed
   units/classes) is the dangerous direction. C7/t6/t8:
   unconditional (bnfcertify=1). C13/C19/t9–t18:
   `GRH-CONDITIONAL` travels into `vanishes` until δ≤slack
   removal lands; never quoted bare.
2. **Local-row validity.** Each row counts only with named
   `Im δ_v` membership certificate, `(-1)^m` norm identity
   asserted, norm-test sets spanning `Q_v*/squares`
   (v=2 `{-1,2,5}`; odd v least nonsquare unit + p — fixed
   `{-1,2,5}` at odd places under-constrains). Iso-completion
   rows (C19 1, t16 2, t17 2) can shrink the kernel below
   true Selmer — exactly the voiding direction: replace with
   true rows (quad-pair/div-poly, global-rank acceptance,
   depUsed budget = the one reciprocity dependence) or supply
   the B2a justification; until then `ISO-ROW-OPEN`, cond1
   not quoted as settled. (Not critical-path where
   kerDimUpper is well under threshold, but the label stands.)
   Exporter-asserted warnings (quadpair/divpoly, C13 omitted
   prime [269], t15/t18 norm tests) are recorded debts, not
   silently absorbed.
3. **Pairing-coordinate identification.** Pairing vectors are
   `J(Q_2)/2J(Q_2)` coordinates in the stated test-label
   basis; G0 normalisation cross-check (pairing vector of
   `4-1/z` = that of `-z`; `pairVec4MinusTheta = sigmaD0`;
   calibration `vec_i_P = sigmaD0`) cited per curve.
   Failure = normalisation factor mismatch: fix declaration,
   rerun export — do not patch downstream.
4. **d0 identification.** `d0Coords` is D0 in the same basis;
   `d0 ∈ ker`-side facts (`g0ok`, `kerEqD0` where claimed)
   and `sigmaD0 ≠ 0` (or its vanishing, if so) recorded with
   the same basis pin. cond1's finite content
   (`ker σ ⊆ ⟨d0Coords⟩`, in fact kerSigmaDim=0 at
   C7/C13/t6/t8) is Lean-checked; that this *is* Stoll
   condition (1) is S1a.

Split: **theory field** (`THEORY-BRIDGE-B2a/Stoll-S1a` flag
travels from exporter JSON through bridge header into the
fused field's doc comment). No Lean statement can currently
express it — Mathlib has no Jacobian of `C_t`, no `J(Q_2)`,
no δ/σ — so it is carried as a labelled obligation row at
structure creation, never as a vacuous `Prop`-typed field
(cf. rows 44/62 anti-pattern) and never transcription-filled
for LTS (proved in-file or carried in the R3 leaf).

## 4. Gate S1b — qSet identification (theory, labelled; N/A at C7)

Obligation, per non-vacuous curve: `qSet ⊇ q(i(X)+Γ)` for
the Gate-0 disk `X` and `Γ=⟨D0⟩`. Rests on halving
completeness + Cor 3.2 constancy; each ingredient cited from
the export header/flags, none recomputed by the finite
inclusion check `Y ∩ im σ ⊆ {0, sigmaD0}`:

1. **Halving completeness.** Tree exported with per-node
   doubling asserts, depth < cap (cap 40; non-termination =
   report FAIL with depth reached, never silently truncate
   Y), `J(Q_2)[2]=0` Newton-polygon cert (C13: e=25, f=1),
   precision trust floor respected (C13 N=170/180, T=60;
   t6 prod N=610/620; t8 prod N=1280/1290 — diag N values
   are pricing evidence only), Y stable under N→N+guard,
   pairing-vector stability (`N ≥ 2e+guard`, guard ≥ 10).
2. **Constancy.** q constant on X at the exported modulus
   over the exported representatives (C13 mod8, reps
   4/12/20/28; t6/t8 mod4), or partition union exported as
   the union with `constancy_at_mod`/`partition_used`
   recorded. Constancy is Cor 3.2, labelled — verifier PASS
   does not check it (verifier scope limit, stated in every
   consumer).
3. **Vacuity discipline.** Where `im σ = π₂(Γ)` (C7), S1b is
   explicitly **not applicable**, vacuity criterion recorded,
   no qSet field and no placeholder Y in the Lean evidence
   (`Cond2Evidence := ImEqPi2Gamma | QSetInclusion`); the
   validation Y is never consumed as a gate. Conversely,
   s≥2 curves (C13, all Branch A) are genuine qSet gates —
   vacuity language must not leak into them.
4. **Failure routing, pre-registered.** `Y` meets
   `colspace(Σ) ∖ {0, sigmaD0}` ⇒ cond2 fails for that
   curve: enlarge Γ (found classes) or abandon bypass for
   that curve (X-shrinking must be 2-adic; no stronger
   Branch B congruence is available) — logged with the
   failing matrix/Y as evidence, decision recorded, no
   tolerance widening / N-ladder extension by inertia.

Split: finite inclusion/exclusion list-membership is
**Lean** (`cond2_*`, `cond2_*_excluded` over the full im-σ
enumeration, redundancy deliberate); completeness/constancy/
precision are **theory-labelled S1b** with external verifier
evidence for the arithmetic half only.

## 5. Gate S1c — Stoll Thm 2.1 application (theory, labelled)

Obligation, per curve: cond1 (Gate T + S1a) + cond2 (Gate T
+ S1b, or vacuity) ⇒ every rational point of the slice has
`i(P) ∈ Γ̄`, the saturation of `⟨D0⟩` in `J(Q)`.

- Cite the exact Thm 2.1 form used; torsion-Γ form is
  inapplicable; endgame class identification
  (`σ(d0)` = class of the slice, G0/calibration cross-check)
  stated, slice⊆X inclusion from Gate 0 invoked explicitly.
- Conclusion is saturation membership — **not** disk-empty,
  not `i(P) ∈ Γ` on the nose, not a rank bound. Rows 47
  (`rank_ge_one`, D0 non-torsion) and 49 (`rank_le_selmer`,
  descent exact sequence) are separate theory fields; S1c
  neither discharges nor needs them, and no draft may
  silently substitute one for another.
- Γ is exactly `⟨D0⟩` with D0 as pinned in Gate 0/S1a.4; if
  Γ is enlarged under S1b.4 failure routing, S1c, the
  Coleman orthogonality target (§7), and all labels are
  restated for the enlarged Γ before any consumption.

Split: **published-theorem theory field**, fused into the
Coleman `vanishes` justification (§7), not a standalone
Jacobian vocabulary (packaging A, `stoll_bypass_design.md`
§5; abstract-`Jt` packaging B only if ≥3 curves need the
same bridge and main agent so decides — vacuous-field drift
risk recorded).

## 6. Gate C-shape — Coleman series shape (theory + finite gate)

Obligation, per curve/disk: for the Gate-0 α, `F_α` on each
unknown disk has the claimed local form with unit leading
coefficient (Branch B: `F_α(P)/W = b0 + 3T`, `b0≡2 mod 3`,
`v_3(F_α(P)) = m = v_3(W)` exactly; Branch A: per-disk gate
below), so `F_α(P)=0` is impossible on that disk. Ordered
sub-steps (Branch B S1–S5 of `gatecert3_theory_next.md` §2,
uniform t∈{7,13}, C19 reuses once its α/cond2 exist;
Branch A per prime/disk table):

1. Hensel root / disk centre (Branch B `r∈Z_3`, `r≡2 mod 3`,
   `g_t'(r)≡1 mod 3` from checked `gate_root_*` finite
   facts; t6 ramified disk centred at Hensel root `r≡1 mod 5`,
   not y=1). Exported root/gprime congruences are
   consistency data; only the consumed modulus is claimed.
2. Formal inversion / series integrality for the **full**
   `A_full` (non-holomorphicity at ∞ irrelevant locally;
   no step quotes the truncation's series), convergence on
   the disk stated.
3. Leading congruence from the checked finite gate
   (`¬3∣evalCoeffs row 2` Branch B; Branch A corrected gate:
   α₀-unit or finite `c_e` Newton-polygon/unique-minimum
   check with tail bound `v_p(c_e) ≥ -v_p(e)` — **j0-only
   criterion is refuted, never exported**; P₀ gate is
   α₀-unit/`c_e` polygon). Exact `c_t≡0 mod 3` (Branch B)
   verified from the exact lift (§7.1), not the mod-3^10
   print; a unit discrepancy forces row replacement +
   serialized recheck, never absorption into the tail.
4. Basepoint identity (Gate 0.3), same normalisation as
   vanishes.
5. Margin/tail valuation citing checked lemmas by name
   (Branch B `margin_not_dvd`; Branch A exact tail factor
   per disk, endpoint ramification type), with the
   `W≡0 mod p` derivation from slice + curve equation
   written, not assumed from the congruence alone.
6. **All-disks simultaneity (Branch A, load-bearing).** One
   row gates *all* unknown disks simultaneously; intersection
   of per-disk gate conditions inside the D0 kernel checked
   *before* row export. Per-disk Stage-1 existence proves
   nothing. Known-disk gate α₀-unit; unknown disks
   `v_p(c0)=0` form per prime table (t6 p5 3 disks, t8 p3
   2 known only; backup-prime/subdisk/Route-B routing
   pre-registered in `coleman_branchA_next.md` §3, gate
   failure logged with disk + row-space dimension).

Split: finite gate values/root congruences/margin lemma are
**Lean-checked**; Hensel/series/Coleman-integral identification
is **theory** (no Mathlib Coleman library) unless Gate 0.3(a)
`Q_p` restatement is chosen, in which case exact PadicInt
modules are named under the minimal-import rule and the
series layer becomes a serialized Lean obligation — decision
recorded before staffing, not discovered mid-proof. Sage
series numerics are not a shape discharge.

## 7. Gate C-vanishes — annihilator vanishing (theory, fused)

Obligation, per curve: the same Gate-0 α satisfies
`F_α(P)=0` for every rational slice point P (under the
Gate-0.3 pin), i.e. α is in the true annihilator *on the
slice* via Stoll — not "Stage-1 row is true-Ann"
unqualified. Chain, in order; no step consumes a later one:

1. **Exact α lift (precision-to-exactness).** One equation
   `⟨α, log D0⟩=0` over `Q_p`, pivot column with scaled log
   entry a unit (Branch B pivot 2g−1; re-derive the scaling
   exponent per curve, do not trust parentheticals), basis
   factor accounted; hence exact `α = ω_0 + c_t·ω_{2g-1}`
   (Branch B form) with exported coefficients as finite
   shadows (`ortho_mod_ok`, minor det=1). Pivot not a unit
   after scaling ⇒ stop, re-choose gate row combination;
   never lower precision claims silently. Branch A: D0 log
   row + kernel basis export (JSON + independent verifier,
   schema ships with Lean consumer template *before* exporter
   runs; prec 10 default, rerun +guard, gate row unchanged
   asserted; scaled monic model, variable `'x'`, basis
   length 2g, `K(p)**int` never float powers).
2. **Cond1/cond2 consumption.** Finite evidence from Gate T
   (transcribed σ/sigmaD0/qSet, ker/sigmaD0/im checks) +
   S1a identification + S1b (or C7 vacuity) + S1c ⇒
   `i(P) ∈ Γ̄`. Verifier PASS (Gate T) precedes any
   consumption; RESULT lines alone never feed this gate.
3. **Saturation ⇒ vanishing.** `∃n≠0, m: n·i(P) = m·D0`;
   apply log (torsion kernel), pair with α, use §7.1 +
   basepoint identity: `n·F_α(P) = 0`, n≠0 char 0 ⇒
   `F_α(P)=0`. No MW generators, no saturation index, no
   p-saturation question enters; a draft needing one has
   left the Stoll route — stop and re-brief (Route B is a
   logged per-curve decision, not drift).
4. **Provenance travels.** C7: S1a+S1c only, unconditional.
   t6/t8: S1a+S1b+S1c, unconditional via certify, t6
   depUsed=1 in the same sentence. C13: S1a+S1b+S1c+GRH.
   C19/t16/t17: + ISO-ROW-OPEN until §3.2 replacement.
   `vanishes` is never quoted without its label set.

Split: **one labelled Lean field**
`annihilator_vanishes_of_stoll` consuming the finite
cond1/cond2 checks + finite ortho shadow at stated precision,
doc comment citing Thm 2.1, Γ=⟨D0⟩, saturation⇒vanishing,
per-curve cond2 tag and GRH/iso/dep labels; exactness,
S1a/S1b/S1c, and log-pairing identification are the labelled
theory content of that field. Minimal imports only,
generator-transcribed matrices, serialized main-agent check
EXIT:0 + axioms scratch (standard only). A checked field with
labels still attached is progress, not closure.

## 8. Order of execution and wiring gate

1. Gate 0 pins recorded (main agent, OBLIGATIONS).
2. Gate T verifier/hash audit for any curve whose bridge
   section is to be consumed (light; unblocks all below).
3. §7.1 exact-lift writeup (feeds §6.3 and §7.3) — C7 first
   (unconditional calibration), then t8/t6 (unconditional
   Branch A; t8 p3 before t6 p5 multi-disk), then C13
   (+GRH label). Coleman export and Stoll identification are
   independent until §7.2; neither waits on the other, but
   row *promotion* waits on both.
4. §6 shape writeup per curve/disk set (uniform where the
   disk shape is uniform; no templating Branch B series onto
   Branch A disks or vice versa).
5. S1a/S1b/S1c + §7.2–7.4 vanishes writeup per curve in the
   same order; obligation rows created at structure creation,
   per field, never vacuous.
6. Lean fused field (§7 split) C7 end-to-end → serialized
   check → t8 → t6 → C13 instantiation of the same structure.
7. **Wiring gate (last, separate).** Only with shape+vanishes
   discharged-or-honestly-labelled under Gate 0 pins may
   `curve_A`/`curve_B` dispatch consume the curve, with
   rows 47/49 theory fields and assembly wiring as their own
   obligations; C13 must not shrink `curve_B` unconditionally
   while GRH=1. Docs (STATUS/plan/README/OBLIGATIONS/
   agents.md) updated same turn as each RESULT/EXIT:0, one
   live status sheet max.
8. Then, reusing these gate shapes only where disk/prime/
   evidence shape genuinely matches: C19 (iso-row replacement
   + halving toy→tree first), t9–t18 rollout (GRH labels,
   norm-test audit t15/t18, multi-disk intersection before
   export for 3∣t), small-t, GateCert3/LTS packaging
   (B1/B2/C1/C2 proved in-file or R3-leafed, R3 keeps H1–H4).

Do not write at any intermediate stage: "C7/C13/t6/t8
closed", "cond2 PASS ⇒ vanishes" (skips Gates T/S1/§7),
"bridge EXIT:0 closes curve_A/curve_B", "Stage-1 row is
true-Ann" unqualified, "C13/C19 unconditional", diag-N cond2
claims, bare kerDim at isoUsed>0, or any % bump from a
finite-layer landing alone. Correct interim form: "cond2
finite bridge EXIT:0 (tags/labels per curve, §0);
identification gates T/S1a/S1b/S1c + Coleman shape/vanishes
open per `drafts/identification_gate_next.md`; no row closed
wholesale."

## 9. Lean / theory split — summary table

| Piece | Lean (serialized, main only) | Theory / external (labelled) |
|---|---|---|
| Transcription | finite facts about lists, `decide +kernel`, axioms scratch | generator, hash chain, independent verifier (Gate T) |
| cond1 | ker ⊆ ⟨d0Coords⟩, ker triviality, sigmaD0_eq | σ = Stoll σ, δ₂/B2a coords, ambient direction, GRH/iso (S1a) |
| cond2 | Y∩imσ inclusion, exclusions, im enumeration; C7 im=π₂(Γ) | Y ⊇ q(i(X)+Γ): halving completeness, Cor 3.2, precision (S1b; N/A C7) |
| Saturation | — (no Jacobian vocabulary) | Thm 2.1 application, Γ=⟨D0⟩ (S1c); rows 47/49 separate |
| Coleman shape | gate/root finite checks, margin lemma | Hensel, series integrality, integral identification, all-disks row (§6) |
| Coleman vanishes | fused labelled field + finite ortho shadow | exact α lift, log pairing, saturation⇒vanishing (§7) |
| Wiring | dispatch/assembly checks, minimal imports | rows 47/49, LTS B1/B2/C1/C2 leaf discipline |

## Friction footer

- Trouble: the identification debt was stated in at least
  five places with different granularity (OBLIGATIONS P1
  one-liners, stoll design §5, true-Ann §5, GateCert3 V0–V7
  Branch-B-only, t6/t8 bridge design) and no single ordered
  list spanning C7/C13 + t6/t8 + Coleman shape/vanishes;
  each alone schedules stale work (e.g. GateCert3 plan
  predates t6/t8 cond2 landing; bridge design predates the
  prod runs). Second trouble: "S1a/S1b/S1c + shape/vanishes
  remain" as a brief line hides Gate 0 (full-row/proxy pins)
  and Gate T (transcription/hash/verifier), which are the
  two cheapest places for a silent non-proof.
- Guessed: nothing numeric; all RESULT/hash/N values quoted
  from OBLIGATIONS/drafts read this turn. Judgement calls:
  Gate 0/Gate T promoted to named gates ahead of S1;
  C7→t8→t6→C13 consumption order (unconditional calibration
  before GRH-labelled, single-disk before multi-disk);
  rows 47/49 explicitly fenced off from S1c.
- Rule: every identification/consumption brief states, up
  front, (i) Gate-0 pins (slice/disk, full row, proxy,
  provenance incl. cond2 tag + verifier status), (ii) which
  of T/S1a/S1b/S1c/shape/vanishes it discharges vs merely
  consumes labelled, (iii) label set travelling into the
  claim (GRH/iso/depUsed/Stage-1), (iv) acceptance line from
  the gate section above. A brief that cannot fill these
  four lines is not ready to staff; measure = rework rounds
  per swarm and label-stripping incidents at integration.
