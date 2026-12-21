# swarm96 — theories t13–t25 ranked (rank_b)

Status: research/ranking only. `delta_paid=0`, GRH labels unchanged, closes=0.
No git / Lean / heavy CAS / GHA / downloads in this slot. Source: headers,
verdicts, ranked sections and kill criteria of `drafts/theories/t13.md`–`t25.md`
(read 2026-12-21). Every external claim below is a **lead (unverified here)**
until its statement file + axioms + pinned build are audited in-tree; none is
quoted as settled fact.

## Method

- **delta_paid potential** = ceiling if the moonshot fully lands, in three
  kinds, never conflated: **PAY** (pays `delta_class(t) <= B_t` directly,
  B: t9=2,t10=5,t11=4,t12=2,C13=8,t14=5,t15=7,t16=8,t17=7,t18=4,C19=9),
  **BYPASS** (removes the curve/field so delta is moot), **INDIRECT**
  (LOC/label/certificate compression; delta_paid stays 0 until composed).
  LTS impact stated separately: a 200k-line import can pay delta in-repo and
  still be LTS-inadmissible.
- **Test cost**: P = paper/grep/statement audit (hours), L = light script /
  numeric census, M = medium CAS or Lean prototype (serialized/GHA slot),
  H = heavy build. Rank ≈ (ceiling × prior) / test cost, prior taken from the
  source file where stated, else marked judgement.
- **Dedup**: ERH import appears in t17 M17.1 = t18 MS18.1 = t25 M1 (one entry,
  rank 1); CFT vendoring t18 MS18.3/MS18.4 = t25 M4 (rank 4); abc t17 M17.2 =
  t18 MS18.6 = t25 M2 (rank 9); comparator t17 M17.5 = t18 MS18.8 = t25 M10
  (do-regardless, unranked). Do not staff duplicates.

## Ranked moonshots (t13–t25, deduplicated)

| # | Moonshot (source) | delta_paid ceiling | Test cost | Exact kill criterion |
|---|---|---|---|---|
| 1 | **Import ERH** (t17 M17.1 / t18 MS18.1 / t25 M1). Lead: openai/math family 384 proves GRH(ζ_K) all K at Lean v4.34.1/Mathlib d13f23b7, std axioms | **PAY t17/t18/C19** at B0=2000 (margins +63/+26/+81 per t17) once M1+M4 formalised; R6/Jason decision evaporates. LTS: 0 direct (~200k lines, single-file impossible) | P (statement audit) → H (closure build, only if audit passes) | Kill if: zeta_K ≠ Mathlib `NumberField.dedekindZeta` on Re s>1, zero quantifier vacuous/weakened, hidden hypothesis (GRH/class number/signature) in signature, quantifier excludes degree d·n up to 1024·37, closure cannot build under GHA cap1800/target, or licence/credit terms block vendoring |
| 2 | **Pham degree-12 genus-0 cover R** (t25 M6). Lead: Hexagon 2612.03209, unrefereed, conditional on OpenAI spectral ineqs; eliminates even n≥16 | **BYPASS t17/t18/C19** (and t≥8 generally): delta problem evaporates, no class groups at those t. Cheapest potential t17–19 kill on the table | P (one-page statement audit) | Kill if any hypothesis Pham needs is missing in-tree in unformalized form — specifically if the missing item is the full spectral theorem |
| 3 | **Quasi-RH θ=31/32 explicit formula** (t25 M3). Lead: AxiomMath `DedekindZetaZeroFree`, ζ_K(s)≠0 for Re s>31/32, std axioms, Mathlib-anchored | **PAY t17–t19 possibly**: damping F=f/cosh(bx), b=15/32, prime weight ~log Q/Q^{31/32} vs unconditional Q⁻¹; constants/archimedean cost decide. Import ~1.3M lines (lead) — LTS 0 direct | L (pricing script, actual prime sums) before any import | Kill if margin still negative at B0=10⁸, or archimedean cost eats the exponent gain, or pin/licence blocks import |
| 4 | **Vendor CFT library for M1** (t18 MS18.3 AxiomMath vendor tree / MS18.4 NYLL / t25 M4). Leads, unrefereed Dec 2026 | **INDIRECT, largest LOC cut**: deletes most of M1 (Hilbert reciprocity/Kummer existence, 4.2–5.5k of Poitou 10–13.5k LOC); whichever of MS18.3/MS18.4 is smaller wins, other is cross-check | P (statement sheet + pin diff) | Kill if: only reciprocity for a given L (no existence direction), splitting conclusion for S-primes absent, existence only via ideles with no ray-class interface, or port >1k LOC / pin drift >1 minor |
| 5 | **Mine ERH closure for M2–M4** (t18 MS18.2; t17 M17.1 strong variant) | **INDIRECT**: Poitou core 10–13.5k LOC → assembly + M5/M6 gate if theta/Poisson/Hadamard/log-derivative already formalised in-closure | P (module/lemma grep inventory, no build) | Kill mining variant if closure is a sealed monolith with no reusable intermediate theorems exported |
| 6 | **Selmer-coset MW sieve** (t22). No external lead; in-repo construction | **BYPASS/PAY-equivalent t17/t18/C19**: kills ≤2^(kerDim−1) unknown Selmer cosets (C19: 32, t18: 1024 worst) independent of Poitou/BDDF/GRH; even t17-only removes R6 for that field | L–M (Sage character-quotient sieve, t9 pilot: kerDim=4, 8 cosets, p≤200) | Kill if (i) no definition of Selmer-coset → J(F_p)/NJ(F_p) image without generators (local-image map for odd N undefinable), or (ii) kill rate <2%/prime at feasible p,N. Note repo dead-end (odd-p MW sieve needs generators, 2026-12-18) is the thing being dodged — test must show the dodge is real |
| 7 | **Brauer–Manin on 2-covers D_δ** (t23 M2, pilot T2) + minimized cover models (t23 M1/T1) | **BYPASS-shaped**: finite per-cover certificate independent of class groups — per t23 the only such shape for t17/t18/C19; pays no delta, kills covers. M1 is the enabling pilot | L–M (T1: quadric models t7/t8; T2: quaternion candidates t10/C13, negative control D_{d0} sum must be 0) | Kill M1 if reduced cover coefficients at t8 exceed 10⁶. Kill M2 if Brauer candidates give invariant sum 0 at both t10 and C13 (then quaternion-level BM-unobstructed; t17–19 revert to R6/QR) |
| 8 | **Analytic class number: residue × computed regulator** (t24 A main, B Louboutin sharpened, C Brauer–Siegel L/K) | **PAY, strong form**: h_K < 2^{B+1} (A even pins h_K integer; delta_class=0 form) using computed R_K + certified splitting census; no Poitou needed if interval tight enough | L (numeric: κ_true vs Louboutin vs Euler partial at t9/t12 ground truth; Garcia–Lee Mertens pricing t14–t19) | Kill A if extrapolated X > 10¹² or tail pricing fails at t9/t12; kill B if h_K bound ratio > 2^{B+1} at t12 (need <8 — source says likely); kill C if census product at B0≤10⁸ does not separate. Prior per source: X astronomical — cheap test, low prior |
| 9 | **Import explicit abc / Vojta / Bombieri–Lang** (t17 M17.2 / t18 MS18.6 / t25 M2). Lead: OpenAI abc, c ≤ max(tow₆(10¹⁵N), rad^{1+ε}) | **BYPASS all large t** if effective — but 6-tower constant makes direct finite check astronomically impossible; realistic value is library-mining only | P (one-page bound derivation at t=17,18,19) | Kill direct route if derived log y bound > 10⁶ (expected kill); kill entirely if constants ineffective or statement audit fails |
| 10 | **Height/spectral slope surgery** (t20 H20.3 cost ledger → H20.1 orientation averaging → H20.2 non-cyclic covers; H20.7 QR feedback) | **BYPASS C19, possibly t18; never t17** (needs ΔS≈0.0087, beyond incremental ideas). Pays no delta, removes no GRH label. H20.7: if Nat.land ≥3× faster than assumed, M=35.45 fits LTS sharding, no slope gain needed for C19 | L (exact-fraction ledger script; F(t) recomputation t17–19) / M (H20.7 Lean benchmark on GHA) | Kill H20.3 if every constant tight to <0.005 (success = cut ≥0.013 at t19 / ≥0.15 at t17). Kill H20.1 if ΔS<0.0002 exact (success ΔS≥0.0004 C19, stretch ≥0.004 t18). Kill H20.2 if SDP optimum <0.7370 (success S≥0.7404 t18 / ≥0.7368 C19). Kill H20.7 if benchmark confirms ≥4 CPU-hours and LTS forbids sharding |
| 11 | **Genus/Rédei inversion** (t13 M13.3 R6 shrinkage; M13.1 S–T compression; M13.2 resolvent audit) | **INDIRECT only** — standing kill: genus theory gives a quotient of dual of Cl_K[2], cannot upper-bound dim Cl_S[2]; K_t non-Galois odd degree. Ceiling: restate R6 as GRH only for Cl_S[2]/(genus part), d=256/32/1024 shrunk by 2^{genus rank}; weaker named hypothesis, Jason still decides | L (ECM disc factorisation t10–19; Rédei/Legendre matrix over ramified primes ∪ S) | Kill M13.3 if genus rank 0–1 at t17/t18/C19, or genus part already inside H_known accounting (double-count vs BDDF W_S). Kill M13.1 if ω(disc)>25 or rank mismatch vs computed. M13.4 Maire compositum: likely dead, do not staff |
| 12 | **Kernel optimisation** (t19 A SDP/Rayleigh actual-lag + dual; D Gaussian; B character multi-kernel; C signed/low-zero) | **INDIRECT, ceiling <1 margin** per source: most likely buys a dual kill theorem for t17–t19 (sup_f margin<0), not closure. Closure still needs Poitou (t10–t16) + non-kernel exit (t17–t19) | L (one script: eigenvalue margin vs plateau t12/t14/t17, actual vs proxy labelled) | Kill A as closer if gain <0.5 at t14–t16 and <2 at t17 (keep as dual-kill only if eigenvalue bound + discretisation error <0 at t17). Kill D if loss >0.5 or no source; B if density-model gain <1; C if gain <2 at payable negative mass |
| 13 | **Cyclotomic factorwise lock** (t16 M16.1 primary-associate/cubic reciprocity; M16.3 powerful-value; M16.2 sector descent) | **BYPASS-shaped, t∈{6,8,9,12,16,18} Branch A only** (2t=2^a3^b): new congruence/descent from Φ_d(y) norm splitting. Bare sieve, Jacobian factorisation, composite-t pullback, Zsigmondy+Pell all already dead in-repo — do not revive | L (M16.1 mod-3/λ⁴ product-class test, hours, elementary; M16.3 prime-exponent census) | Kill M16.1 if product class achievable with positive density (no incompatibility). Kill M16.3 if no exponent anomaly vs baseline. Kill M16.2 if sector hits at random rate. M16.5 Kummer transplant: one-page paper test at t=13, expected dead. M16.4 queued behind cond2, do not dispatch under one-problem (delta) rule |
| 14 | **Selmer-in-Lean bridge** (t14 M14.1 TauCeti vendor + Stoll generalise; M14.2 Mumford-δ; M14.4 reflection). TauCeti/Stoll = leads to audit | **INDIRECT, necessary-not-sufficient**: B1/B2/B3 instances at genus>1 (t14 test case: ambientDim=47, kerDim=6, slack B=5); touches neither delta_class nor Coleman annihilator. Priors per source: M14.1+M14.4 ~70%, M14.2 ~35%, M14.3 low-medium | P (TauCeti/Stoll audits: pin vs d13f23b7, sorry/axiom grep, where deg f=3 used, v_p(disc)≤1 fails at t14 index 8192) → M (M14.4 reflection prototype) | Kill M14.1 if pin incompatible or card formula needs uncertifiable S-unit rank input; ambient check must reproduce ambientDim=47 exactly or B1 bookkeeping bug. Kill M14.2 if genus-2 toy norm identity needs class-group input. LOC: M14.1 1.5–3k+500 glue, M14.2 2.5–4k |
| 15 | **p-adic Strassmann from Weierstrass prep** (t21 A; B restricted series; C Mahler; D formal-group log ODE) | **INDIRECT (Coleman C2 gate, all t, p≥3)**: discharges Strassmann generally vs per-disk horizon arithmetic; delta_paid=0 | M (150–300 LOC StrassmannZp.lean, serialized/GHA; toys F=1+t, F=t²+3t p=3 e=2 tie case, mutation must fail) | Kill if distinguished/order API mismatch for non-unit leading coeff after scaling, or completeness instance for Z_[p] not found. Gate: EXIT:0 + std axioms |
| 16 | **Split-Jacobian Chabauty** (t15) | **BYPASS/PAY-split if true** (rank on small factor, delta splits into smaller fields, BDDF wall at t17–19 possibly bypassed) — prior <5% per source; prior repo verdict dead, reopened only as falsification | L (one afternoon: L_p(T) factorisation, t∈{17,18,19}, good p∈{3,5,7,11}) | Kill permanently if L_p irreducible at any tested good p; escalate only if reducible at all p with consistent factor degrees. Do not staff beyond test |
| 17 | **CertifyingInvariantsNF / LeanBridge hybrid** (t25 M5). Lead | **INDIRECT**: certificate-checking infrastructure only; Minkowski bound astronomically infeasible at degree 33–37 off-the-shelf | M (pipeline on t6/t8 known field, then t12 scaling probe) | Kill if check time at t8 already blows budget |
| 18 | **Autoformalization swarms on discharge fields** (t25 M8 / t17 M17.4). Leads: AlphaProof/Aristotle/Gauss reportedly formalize research statements | **INDIRECT**: LOC on named Props (Coleman/FormalGroupLog/PoitouBDDFCert fields); delta_paid=0 until a field actually discharges | M (one-field pilot: Bernoulli tail / Strassmann; measure agent-hours to kernel-checked proof) | Kill if pilot produces interface restatements instead of discharge |

**Do regardless (unranked, cheap, prevents self-deception):** comparator-style
statement audit for any import that survives (t17 M17.5/t18 MS18.8/t25 M10 —
note t25 M10 as LTS two-tier negotiation is a Jason/LTS decision, not math);
t14 M14.4 reflection layer; t24 E residue-formula Lean interface (kill if file
absent at pin d13f23b7 or regulator definition mismatch).

**Do not staff:** t13 M13.4/M13.5 (speculative/orthogonal), t16 dead list
above, t17 M17.7 Faltings import (ineffective, LTS-impossible; same t25 M7
FLT/Faltings/Stacks as curve-killers — grep-only background mining, kill on
pin mismatch), t20 H20.6 Vojta/subspace (ineffective, no Mathlib theorem),
H20.5 Dobrowolski (floor ~0.013 at d=35, kill fast by 1-page arithmetic if
ever touched), t23 M5 Dogra depth-2 (only if T2/T3 positive), t25 M9 Schanuel
(paper-only, kill fast if no exact statement match).

## Per-theory verdicts (one line each)

- **t13 genus**: inversion only; ceiling is a weaker R6 hypothesis, never a delta upper bound.
- **t14 Selmer Lean**: credible B1/B2/B3 route (~70% M14.1+M14.4), necessary not sufficient.
- **t15 split Jacobian**: prior <5%; value is permanent pruning by one irreducible L_p.
- **t16 cyclotomic**: bare route dead; only factorwise-norm lock (M16.1) is descent-shaped, Branch A 2^a3^b t only.
- **t17 AI-lab imports**: ERH import is the whole game in-repo; LTS % unchanged by it — never report as LTS progress.
- **t18 GitHub NT infrastructure**: same ERH/CFT leads as t17/t25, best kill tests; statement extraction before any build.
- **t19 kernels**: honest ceiling <1 margin + dual kill theorem; one script then keep-or-kill, no prep-sheet stacking.
- **t20 heights**: closes at most C19 (QR) and possibly t18; t17 stays R6/Jason territory.
- **t21 p-adic Lean**: Strassmann-from-Weierstrass is the smallest real discharge (C2, all t).
- **t22 Selmer-coset sieve**: only GRH/Poitou-independent route aimed exactly at t17/t18/C19; definability of coset image is the crux.
- **t23 descent varieties**: M1/M2/M6 finite per-cover certificates independent of class groups; delta_paid=0 ceiling stated whole.
- **t24 analytic class number**: strong-form PAY if interval tight; prior says X astronomical — numeric kill first.
- **t25 wild cards**: Pham audit cheapest t17–19 bypass; ERH highest leverage; abc/Schanuel expected paper kills.

## Dispatch queue (cheapest decisive first; disjoint scopes, parallelisable)

1. **P-batch (paper/grep, no builds)**: ERH statement audit (#1) + ERH closure grep (#5) + Pham statement audit (#2) + CFT statement sheets/pin diffs (#4) + abc one-page bound (#9) + TauCeti/Stoll audits (#14). Each: RESULT line, kill verdict vs criteria above, leads labelled.
2. **L-batch (light scripts)**: quasi-RH pricing (#3), t24 numeric κ kill (#8), t20 H20.3 ledger + H20.1 F(t) (#10), t19 kernel SDP audit (#12), t13 disc ECM + Rédei matrix (#11), t16 M16.1 product-class (#13), t15 L_p factorisation (#16). Actual sums only, no density pricing, RESULT + EXIT each.
3. **M-batch (only survivors; Lean serialized/GHA per standing rules)**: t22 t9 sieve pilot (#6), t23 T1→T2 (#7), StrassmannZp.lean (#15), t14 M14.4 reflection (#14), H20.7 Nat.land benchmark (#10).
4. **H (gated)**: ERH closure GHA build only if #1 audit passes; Bach certificate pricing (prime ideals norm ≤12(ln|D|)² ≈ 327k/380k/433k t17/t18/C19, kill if witnesses >~500k) only if ERH alive — GRH-gate route with ~300 witnesses otherwise dominates.

Nothing above pays delta_class today. The three entries that could change the
t17/t18/C19 wall rather than shave it are #1/#2/#3 (all external leads, all
paper-killable first) and #6/#7 (in-repo, GRH-independent). Everything else
is LOC, margin, or label improvement and should be reported as such.

## Friction footer

- Friction: t13–t25 overlap heavily (ERH ×3, CFT ×3, abc ×3, comparator ×3);
  ranking without dedup would triple-staff the same audit. Rule: dedup by
  claim, keep the sharpest kill criterion, cite all sources on one line.
- Friction: several source files bury kill criteria mid-section (t22, t24) or
  state priors only in verdicts (t14, t15); extraction needed heading+kill
  grep, not headers alone. Rule: theory files should carry kill criterion in
  the moonshot heading block — cheapest fix for the next ranking pass.
- Friction: none operational; light slot, no heavy/Lean/GHA touched, memory respected.
