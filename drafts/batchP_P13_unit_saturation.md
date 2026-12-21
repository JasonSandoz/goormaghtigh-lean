# Batch P P13 — Unit saturation / residue interval (t12, paper half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Sources:
`drafts/swarm97_theories_batch_p.md:78` (P13 row);
`drafts/theories/t12.md` (Moonshots A–D, rank A > B(tests 1+3) > D > C);
`drafts/batchP_P00_comparator.md` (evidence discipline: pointer,
verbatim text, BLOCKED, or FAIL — nothing by reputation);
`drafts/delta_hR_residue.py:55-63` (in-tree Mertens detector limits).
Ladder `ell<=101` is Batch Q and was not run. External certificate
shapes (CertifyingInvariantsNF, Belabas–Friedman) are leads, not facts,
until statement/pin/axioms audit in our tree.

## Verdict

Kill criteria, quoted verbatim from the P13 row
(`swarm97_theories_batch_p.md:78`):

> Kill B if rigorous residue interval width ≥ factor 2 at feasible
> length. Kill D if soundness lemma needs class-group input. Rank
> inside file: A > B(tests 1+3) > D > C.

Clause-by-clause:

- **A (Lean `delta_unit` certificate shapes): PASS to Batch R spec.**
  Checker-shape spec at degree 23 below; no kill clause applies to A
  in this row (its own kill — kernel/CI blow-up on the 12-row t12
  instance, `t12.md:174-177` — is a Batch R measurement, not paper).
- **B (ladder + rigorous hR interval): KILL as a `delta_class` proof;
  BLOCKED as a priced detector.** Two independent reasons, either
  sufficient for the proof kill:
  1. *Missing `I_rel` bound (in-principle, interval-independent).*
     Even a perfect interval (`eps=0`) plus full saturation only
     forces a compensating factor `>= 8(1-eps)` into `I_rel * I_unit`
     if `8 | I_gen`; excluding it needs a rigorous `I_rel < 8(1-eps)`
     bound, and "nobody currently has that" (`t12.md:191-198`).
     Saturation constrains `I_unit`, never `I_gen` alone
     (`t12.md:32,259-261`); standalone saturation-as-delta is
     impossible in principle and is on the do-not-staff list.
  2. *No rigorous width `< factor 2` is evidenced in-tree.* The only
     in-tree interval is the Mertens/Euler detector: `~+-35%` at
     `X=1e4`, i.e. width ratio `1.35/0.65 ≈ 2.08 ≥ 2`, and it is a
     heuristic uncertainty, not a rigorous bound
     (`t12.md:27-30`; `delta_hR_residue.py:60-63`: "enough to see a
     factor 8, nowhere near enough to see a factor 2"). That triggers
     the row's kill clause for the *current* detector. Whether a
     Belabas–Friedman explicit-formula interval beats factor 2 at
     feasible length cannot be priced from in-tree material: no BF
     error theorem, constants, or test-function parameters at
     `n=23`, `log|d_K| ≈ 104.7` are in the tree (`t12.md:186-200`
     explicitly leaves this pricing undone). Per the Batch P fetch
     gate this sub-item is `BLOCKED fetch-needed: Belabas–Friedman
     explicit residue-interval error statement with constants
     evaluable at n=23, log|d_K|≈104.7` — not a PASS, and not a
     fabricated width. Note also the t12 hR ratio itself cannot
     currently be formed from repo artefacts (`ratio_owed=1`,
     `delta_hR_residue.py:55-59`), so B lacks even its input ratio.
  B survives only as what t12 already calls it: a
  detection/falsification protocol (factor-8 signature), never a
  proof of `delta_class <= 2`. Its test 1 (ladder `ell<=101`,
  controls `ellpower-one` rank 10 / `square-one` rank 11,
  `t12.md:264-268`) remains a cheap Batch Q falsification check;
  test 3 (interval pricing) is BLOCKED above. Neither pays delta.
- **D (S-unit saturation for Selmer): PASS on paper — kill clause not
  triggered.** The soundness lemma needs no class-group input
  (argument in §3 below): it needs only (i) the true S-unit rank
  (Mathlib S-unit theorem, `t12.md:96-99`), (ii) certified S-unit
  generators, (iii) degree-1 prime rows outside S where residues are
  defined. Class-group generation (Moonshot C's circular input,
  `t12.md:221-224`) is not invoked. D stays ranked below A: larger
  rank target, more rows, denominator handling (`t12.md:240-246`).
- **C (class-group p-saturation on BDDF factor base): not staffed.**
  Circular without Poitou, redundant with it (`t12.md:221-224`);
  cross-check value only, after the Poitou gate exists.

**Row verdict: PASS** — meaning A (and D behind it) survive to
Batch Q/R as cheap insurance; B is killed as a proof route and
BLOCKED as a priced detector. PASS is never delta payment.

## Ceiling / venue

**INDIRECT, near-zero delta, both venues.** In-repo: A formalises
`delta_unit=0` at t12 (already known: φ-matrix rank 12/12, `p<=31`,
`t12.md:15-18`; odd `ell in {3,5,7}` full rank 11, `t12.md:19-21`)
as a checked artefact and gives a reusable template for other t;
it removes one unformalised input from the `δ = δ_unit + δ_class`
split and pays no `delta_class`. `B_12=2` (need `8 ∤ I_gen`,
`t12.md:12-14`) remains BDDF+Poitou's job, exactly as the row states.
LTS: the checker-first shape (data + `Bool` checker + one soundness
lemma, `t12.md:132-138`) is the only LTS-compatible shape, but
nothing here is built, checked, or single-file-extracted yet, so LTS
ceiling is 0 until a Batch R prototype passes at pin with whitelisted
axioms. Regulator-bound saturation is dead at t12 (`R~ = 8.89e13`,
`R~/R_lb` astronomical, `t12.md:115-119`) — do not revive.

## 1. Interval pricing on paper (B, test 3)

Setup (`t12.md:27-30,181-200`): `h~ R~ / (h_K R_K) = I_rel * I_unit /
I_gen ≈ 1`. A rigorous residue interval of relative half-width `eps`
puts the ratio in `(1-eps, 1+eps)` up to the computed-side inputs.
Requirements, in increasing strength:

- Width `< factor 2` ⟺ `(1+eps)/(1-eps) < 2` ⟺ `eps < 1/3`. This is
  also exactly the separation condition for distinguishing ratio
  hypotheses differing by a factor 2 (delta 2 vs 3): intervals
  `(1-eps,1+eps)` and `(2(1-eps),2(1+eps))` disjoint ⟺ `eps < 1/3`.
- Excluding `8 | I_gen` needs more than width: compensation
  `I_rel * I_unit >= 8(1-eps)` must be independently excluded, i.e.
  rigorous `I_rel < 8(1-eps)` once saturation forces `I_unit = 1` or
  `I_unit >= 103` (ladder to 101). No such `I_rel` bound exists
  in-tree. Width alone, however tight, does not close B.

Euler/Mertens pricing (hand arithmetic on in-tree numbers only):
`eps ≈ 0.35` at `X=1e4` gives width `≈2.08 ≥ 2` — already past the
kill line, before rigour. Convergence is `O(1/log X)`
(`delta_hR_residue.py:60`); calibrating `eps ≈ C/log X` at the
in-tree point (`C ≈ 0.35 * log(1e4) ≈ 3.2`) is a heuristic, not a
bound, but it prices the shape: `eps < 1/3` nominally at
`X >~ 1.6e4`, halving `eps` requires squaring `X` (`1e4 -> 1e8` for
`eps ≈ 0.175`, width `≈1.42`). A *rigorous* `eps(X)` must carry
explicit constants depending on `n=23` and `log|d_K| ≈ 104.7`
(`t12.md:199-200`); those constants are not in-tree, and the
heuristic calibration must not be quoted as one (P00 Field 0).
Belabas–Friedman width vs Euler product is therefore BLOCKED
fetch-needed (exact artefact in Verdict), and B's proof form is
killed regardless by the `I_rel` gap. Any GRH-conditional interval
would also be pointless for payment: under GRH the BDDF gate already
closes t12 numerically (margin `+2.183851`, `t12.md:22-24`).

## 2. Checker-shape spec at degree 23 (A, for Batch R)

Field data (`t12.md:9-11`): `K_12 = Q[z]/(g_24)`, `n=23`, signature
`(1,11)`, unit rank 11, torsion `{±1}`, index `[O_K:Z[z]]=2048`
(odd primes Dedekind-clean; `ell=2` rows use `p<=31`, `p ∤ index`
required per row, `t12.md:144-145`).

Certificate data (untrusted; checker recomputes everything):

- Generators: 11 free units + torsion `-1` (ell=2 target rank
  `t=12`; odd ell target rank `t-1=11`, torsion drops,
  `t12.md:142-143`). Each generator as `A(z)/d`, `A ∈ Z[z]`,
  `deg < 23`, `d ∈ Z_{>0}`, plus an inverse certificate `B(z)/e`
  with `A*B ≡ d*e (mod g_24)` — checker verifies by polynomial
  multiplication mod `g_24` (23² coefficient products per pair);
  this certifies "is a unit" with no norm/class input. Record max
  coefficient bit-length in the file header: coefficient height, not
  degree, is the kernel-cost risk at degree 23, and A's kill
  criterion is measured on exactly this instance (`t12.md:174-177`).
- Rows: per prime `ell`, degree-1 rows `(p, h, ξ, factorisation of
  p-1, log-vector)`: `p ≡ 1 (mod ell)`, `p ∤ 2048`, `g_24(h) ≡ 0
  (mod p)` (prime ideal `(p, z-h)`, residue field `ZMod p`),
  `ξ` primitive mod `p` certified `IsOrderOf`-style from the `p-1`
  factorisation, residues `m_i = A_i(h)/d_i mod p` recomputed by the
  checker (`p ∤ d_i` checked), discrete logs `ξ^{k_i} = m_i` checked
  by `ZMod p` exponentiation, matrix entries `k_i mod ell`.
  Prime/row search is untrusted; only `(p,h,ξ,k-vector)` is data
  (`t12.md:145-147`).
- Checker (`Bool`, kernel-friendly): primality of each `p`
  (certificate or bounded trial division — `p` small for ell=2;
  state the bound), `g_24(h) ≡ 0`, primitivity, residue/log checks,
  Gaussian elimination rank over `F_ell` (12×12 at ell=2), equality
  with target rank. No `decide` over unbounded types; all arithmetic
  in `ZMod p` / bounded `Int`.
- Soundness lemma (statement-only first, `t12.md:178-179`): if the
  symbol matrix has full rank (12 at ell=2 incl. torsion column, 11
  at odd ell), then no nontrivial combination
  `(-1)^e ∏ u_i^{a_i}` (`a_i mod ell`, not all zero) is an `ell`-th
  power in `O_K^×`; composed with Mathlib `Units.rank = 11`
  (Dirichlet, `t12.md:92-95`) this gives `[O_K^× : H]` not divisible
  by `ell` for the generated subgroup `H` — at ell=2 exactly
  `2 ∤ I_unit`, i.e. `delta_unit=0` formalised. The lemma must be
  stated against Mathlib anchors per P00 Fields 1–3 (no custom unit
  group, no hidden rank hypothesis: rank enters as a named Mathlib
  theorem application, pointer required).
- Anti-traps / controls (mandatory in Batch R, pre-registered here):
  `ellpower-one` control must drop rank to 10 and `square-one` must
  stay 11 at odd ell (`t12.md:149-152`); flipping any single log
  entry must make the checker return `false` or drop rank (mutation
  binding, cf. cond2 vacuity screen discipline); a row with
  `p | 2048` or `p ∤ (ell | p-1)` must be rejected by the checker,
  not by convention. Axioms whitelist exactly
  propext/Classical.choice/Quot.sound (P00 Field 4); `sorry` grep
  over the file, result recorded.
- Size shape: ell=2 is 12 rows × 12 cols at `p<=31` plus ell=3,5,7
  rows (`t12.md:163-166`) — data is tiny; the file's cost is the
  soundness lemma and coefficient-height arithmetic, which is why
  t12 (binding field, B=2) is the prototype and larger t is gated
  on it.

## 3. D soundness audit (kill clause not triggered)

Claim: S-unit saturation soundness needs no class-group input.
Argument: let `V = O_{K,S}^× / (O_{K,S}^×)^ell`, finite-dimensional
of dimension `r = #S + 11` (plus torsion contribution at ell=2) by
the Mathlib S-unit rank theorem (`t12.md:96-99`) — a rank theorem,
not a class-group computation. Each degree-1 prime `q ∉ S` with
`ell | N(q)-1` gives a symbol map `V -> F_ell` (discrete log of the
residue mod `q`; well-defined because S-units are integral and
nonzero at `q ∉ S`, and vanishing on `ell`-th powers). If certified
S-unit generators have symbol matrix of rank `r`, their images span
a subspace of dimension `r = dim V`, hence span `V`; so every S-unit
is `∏ gen^{a_i}` times an `ell`-th power — saturation at `ell`.
Inputs used: S-unit rank, generator S-unit certificates
(principal-ideal factorisation `(α) = ∏_{q∈S} q^{e_q}` checkable by
ideal arithmetic/membership, or valuation certificates per `q∈S`),
rows outside S. Inputs not used: `Cl(K)`, generation of `Cl(K)` by
any factor base, `I_gen`. That is exactly the C/D boundary
(`t12.md:231-246`): C needs generation, D does not. Residual risks
are engineering, not circularity: S contains a large prime
(`30156950740058633` in the t12 export, `t12.md:240-241`) so
generator certificates must handle large-`q` valuations, and the
rank target/row count exceed A's. Next artefact if staffed:
statement-only draft + rank target computed from export, compared
against A's row count (`t12.md:247-248`) — behind A in rank.

## Rank restated

A > B(tests 1+3) > D > C, with B now read as: test 1 (ladder
`ell<=101`) = Batch Q falsification only; test 3 (interval pricing)
= BLOCKED fetch-needed and proof form killed; D = paper-pass,
staffed only after A; C = not staffed until Poitou exists.
`B_12=2` payment remains BDDF+Poitou. `delta_paid=0`.

RESULT batchP_P13=1 verdict=PASS A=PASS_to_R B=KILL_proof+BLOCKED_fetch D=PASS_paper C=not_staffed delta_paid=0

Friction footer: the row's B kill clause ("rigorous width ≥ factor 2
at feasible length") cannot be evaluated as stated from in-tree
material — the only in-tree width is a heuristic Mertens ±35%
(width ≈2.08, already ≥2 but not rigorous) and no Belabas–Friedman
constants are in-tree, so B had to be split into KILL-as-proof
(`I_rel` gap, interval-independent) vs BLOCKED-as-detector (fetch
gate) rather than a clean clause trigger; rule: kill clauses that
quantify over external theorems must name the in-tree artefact that
would decide them, else the verdict is forced into this split.
The `8(1-eps)` in the row is an `I_rel` bound requirement, not an
interval-width requirement — conflating them would have let a tight
interval masquerade as a proof; rule: state width requirement
(`eps<1/3`) and compensation requirement (`I_rel<8(1-eps)`)
separately in every hR claim. Memory-tight respected: two file
reads, bounded greps, one write; no git/Lean/heavy/GHA/download.
