# Cond2 halving code plan — implementation spec

Date: 2026-12-19. H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS run in this scope. This is the
code-level plan for the halving computation designed in
`stoll_bypass_design.md` §4, `stoll_cond2_c7_design.md` §3,
`stoll_cond2_c13_design.md`, and priced by
`cond2_vacuity_screen.md` §3. It specifies files, functions,
data shapes, calibration gates, and acceptance tests so the
implementing agent writes code once, generically, instead of
per-curve scripts.

## 0. State the code must respect (do not re-derive)

- Cond2: `Y ∩ colspace(sigmaMatrix) ⊆ {0, sigmaD0}`, where
  `Y = q(i(X) + Γ)`, `Γ = ⟨D0⟩`, vectors in pairing
  coordinates against exported test elements `γ_j`,
  length `2t+1`. Tag `q_computed`; only C7 is vacuous
  (`im_eq_pi2Gamma`, validation-only halving).
- Queue (vacuity screen §3): C7 validation → C13, t10
  (s=2) → t6, t8, t16 (s=3) → t9, t11 (s=4) → t15, t17
  (s=5) → C19, t14 (s=6) → t12 (s=7) → t18 (s=11).
  t19 reuses C19. Iso-row curves (C19, t16, t17) and the
  t15 norm-test audit gate the *trust* in their
  `sigmaMatrix`, not the code: code takes `sigmaMatrix`
  as input data with provenance flags, never recomputes it.
- Blocking dependency per curve: Selmer JSON emitted first
  (`testCoeffs`/`testLabels`/`sigmaMatrix`/`sigmaD0`
  verbatim). Only C7 JSON exists today
  (`drafts/c7_selmer_export.json`, `stollSigma` block;
  note its leading `json\n` header line — loader must strip
  it, as the existing verifier does). Halving code must
  refuse to run for a curve whose JSON is absent; it must
  never re-select test elements.
- Disk `X`: Branch B `y ≡ 4 (mod 8)`, representatives
  `y = 4, 12, 20, 28`. Branch A disk is **not** inherited:
  `y ≡ 0 (mod 12)` meets both mod-8 classes, so Branch A
  runs take disk congruence + representatives as explicit
  config, pinned in that curve's brief before its slot.
  Code treats disk as config, never as a Branch-B default
  silently applied to Branch A.
- Model pin in every export header: `W² = g_t(y)`,
  `g_t = 4R_{2t}(y) − 3`, `W = 2x+1`, genus `g = t−1`,
  Mumford variable renamed (e.g. `Y`) so it never collides
  with coordinate `y`. `K₂ = Q₂[z]/(g_{2t}(z))`,
  `g_{2t} = z^{2t−1} + 4(z^{2t−2} + … + 1)`, `e = 2t−1`
  totally ramified, `θ = 1/z`, `J(Q₂)[2] = 0` (unique
  halves; Newton-polygon certificate exported per curve,
  not asserted from memory).

## 1. Files to create (implementing agent, next slot)

Exactly three code files + one verifier, all generic in `t`:

1. `drafts/stoll_halving.py` — driver + 2-adic Mumford
   arithmetic + tree recursion + export writer. Pure
   Python integers mod `2^N`; no Sage, no Coleman.
2. `drafts/stoll_halving_hilbert.gp` — PARI batch helper:
   given a list of global representatives `μ ∈ K*`
   (coefficient rows in power basis of `z`) and the
   exported `γ_j` (`testCoeffs`, `[num, den]` string
   pairs), prints pairing vectors via `nfhilbert` at the
   prime above 2. Function-wrapped `main()`, one-line
   defs, ends `quit;`, self-describing START/RESULT lines
   (standing GP rules; missing RESULT = failure, GP can
   exit 0 on syntax error).
3. `drafts/stoll_q_export_schema.md` — no: schema lives in
   §5 below and in the export header; do not create a
   fourth doc that can drift. (Listed to pre-empt it.)
4. `drafts/stoll_q_verifier.py` — independent F2/shape
   verifier (§6). Shares no code with the driver beyond
   JSON loading; in particular it does not import
   `stoll_halving.py`.

Per-curve artefacts (generated, never hand-edited):
`drafts/stoll_q_c{t}_export.json` (Branch B naming as in
existing designs; Branch A `stoll_q_t{t}_export.json`),
run log `drafts/stoll_q_c{t}_20261219.log` with RESULT line.

Config is CLI/env, not code edits per curve:
`t`, Selmer JSON path, disk congruence + representatives,
`N`, depth cap, output path. A run that requires editing
`stoll_halving.py` for a new curve is a code bug against
this plan — fix the code generically, rerun C7 validation.

## 2. Module spec: `stoll_halving.py`

All 2-adic quantities are Python `int` residues mod `2^N`
with `N` explicit in every function signature that needs
it (no global precision). Polynomials are coefficient
lists low-to-high. Every public function states its
precision contract in its docstring: inputs mod `2^N`,
outputs mod `2^N`, and what is asserted vs assumed.

### 2.1 Polynomial layer (mod `2^N`)

- `padd, psub, pmul, pmod, pdivmod, pgcd_ext` over
  `Z/2^N` — but note `Z/2^N` is not a field: Cantor
  arithmetic needs inversions of leading coefficients /
  resultants that are units mod 2. Implement
  `inv_unit(a, N)` (Newton/Hensel, assert `a` odd) and
  make every division go through it; a non-unit divisor
  is a hard error with node context logged, never a
  silent `pow(a, -1, 2**N)` on an even `a` (which raises
  anyway — catch and re-raise with context).
- `hensel_sqrt_unit(a, N)`: sqrt of `a ≡ 1 (mod 8)` in
  `Z₂` mod `2^N`, branch recorded by caller. Used for
  representative points `W_y = sqrt(g_t(y))`; assert
  `W_y² ≡ g_t(y) (mod 2^N)` and record branch sign
  relative to the `y=4` representative (involution pairs
  must give pairing vectors summing to the ∞-disk
  convention — assert in calibration, §4).

### 2.2 Mumford layer

- `class Mumford: a, b` coefficient lists, invariant
  asserted on construction: `a` monic, `deg b < deg a ≤ g`,
  `b² ≡ g_t (mod a)` at precision `2^{N−guard}` (exact
  mod `2^N` is not achievable after halving steps that
  lose guard bits; the invariant check uses the guard,
  and guard consumption is logged per node).
- `mumford_add(P, Q, t, N)`, `mumford_double(P, t, N)`,
  `mumford_neg(P)` — Cantor composition/reduction for
  odd-degree model. `D0` Mumford data is config/exported
  explicitly, never re-derived inside the loop from a
  sign convention (C7 design §3.1).
- `pairing_mu(P) -> coeff row`: `μ = (−1)^d · a(θ)`,
  `d = deg a`, returned as a global representative:
  coefficient row in power basis of `z` for the element
  of `K = Q[z]/(g_{2t})` obtained by lifting Mumford
  coefficients mod `2^N` to integers in `[0, 2^N)`.
  The lift choice is part of the export (representatives
  stated); stability under `N → N+10` is the empirical
  assert that the lift ambiguity (multiples of `2^N`)
  does not move the square class — this is exactly the
  `1 + 𝔪^{2e+1}` precision argument, `N ≥ 2e + guard`.

### 2.3 Pairing vectors (Hilbert batch)

- `pairing_vectors(mus, selmer_json, t) -> list[bitvec]`:
  writes a temp GP input (μ rows + `testCoeffs` verbatim
  from Selmer JSON), calls `stoll_halving_hilbert.gp`
  once per batch (all tree nodes needing vectors at a
  recursion level, or whole-tree two-pass — see §3),
  parses RESULT lines, asserts count and length `2t+1`
  per vector, entries in `{0,1}`.
  Entry convention pinned: `vec[j] = (1 − ⟨γ_j, μ⟩₂)/2`,
  matching `sigma_export_patch.md` §2. The GP helper
  asserts the prime above 2 is unique/totally ramified
  (`idealprimedec` length 1, `e = 2t−1`) and prints it;
  driver checks the printed `e` against `2t−1`.
- Batching is a correctness feature, not just speed:
  calibration vectors (§4) must go through this same
  code path as tree nodes. No special-case pairing code
  for calibration.
- Alternative (b) direct local arithmetic in
  `Q₂[z]/(g_{2t})` (C7 design §3.3) is **not** in v1.
  Record implementation choice `(a) global-lift nfhilbert`
  in export header. If `N`-stability fails (§7), (b) is
  the named fallback, implemented behind the same
  `pairing_vectors` signature.

### 2.4 Halving step

- `is_divisible(vec) -> bool`: `vec == 0` (nondegeneracy +
  spanning `γ_j`, `rankAug = 2t+1` certified in Selmer
  export; driver asserts `rankAug == 2t+1` and
  `complete == true` from JSON before trusting this).
- `halve(P, t, N) -> Q`: Stoll Prop 5.1. Find `s` with
  `s² ≡ (−c)^{deg a}(a − a₁f₁) (mod g_t)`, where Stoll's `c`
  is the leading coefficient of `g_t`, i.e. **`c = 4`**
  (`g_t = 1 + 4Y + … + 4Y^{2t-1}`, not monic; correction per
  `drafts/stoll_51_transcription.md` §2–§3). `c = 4` is
  square-equivalent to `c = 1` (`(−4)^d = (−1)^d (2^d)^2`,
  `d = deg a`: same half, `s, u, v` rescaled by `2^d`), but
  mixing normalisations is a precision/bookkeeping hazard
  over `Q₂`; implement the true `c = 4` normalisation and
  declare it in the code/export header (transcription
  §3.2, §6). Solve congruence system (5.1) for
  `(u, v, w)`, half is `Q = [w, r]`. **The exact (5.1)
  form, with `a₁, f₁, u, v, w, r` defined, is now pinned in
  `drafts/stoll_51_transcription.md` §2 (with the `d = 1`
  tree-node collapse in §4 and checklist in §6); transcribe
  it into the code header from there / Stoll's paper — not
  from memory.** The guard remains the
  verification assert:
- **Per-node verification (mandatory, no flag to skip):**
  `mumford_double(Q)` coefficients agree with `P` mod
  `2^{N−guard}`. Failure = failed node, run aborts with
  node data logged; a half that does not double back is
  never exported as data.
- Uniqueness: `J(Q₂)[2] = 0` ⇒ at most one half; code
  does not enumerate translates. If `halve` finds two
  inequivalent `s` branches giving halves that both
  double back but differ, that contradicts the Newton
  certificate — abort and log, do not pick one.

### 2.5 Tree recursion

- Node record: `index, parent, coset (0|D0), mumford a/b
  rows (strings), pairing vector, divisible flag,
  doubling-verified flag, depth, guard_bits_consumed`.
- Recursion (Lemma 2.4 shape): start nodes
  `i(P_y) + T`, `T ∈ {0, D0}`, per representative `y`.
  Every visited node contributes its pairing vector to
  `Y`. Descend while either coset `Q`, `Q + D0` is
  divisible (vector 0), replacing `Q` by the half of the
  divisible coset. Terminate branch when both cosets
  have nonzero vectors (`ν(Q + Γ) = 0`); record terminal
  vectors. Depth cap **40**, pre-registered: cap hit =
  reported FAIL with path vectors exported, never
  silently truncated `Y`.
- Two-pass vs level-batch: pairing vector of a node is
  needed to decide descent, so batch per recursion level
  across all live branches/representatives. Expected
  tree is a path per coset (unique halves), so batches
  are small; do not over-engineer parallelism. One heavy
  CAS job at a time (standing rule): GP Hilbert batches
  are the CAS slot; no concurrent Selmer/certify job.
- Constancy: compute `Y` per representative; assert all
  equal. If not, subdivide disk (`y mod 2^k`, `k`
  increasing), `Y` = union over partition actually used,
  partition exported, Cor 3.2 cited as labelled S1b
  justification — never as computed fact. Partition
  growth is logged per level; explosion routing in §7.

## 3. Precision discipline (numbers, not vibes)

- Floor `N ≥ 2e + guard`, `e = 2t−1`, `guard ≥ 10`.
  Run pairs `(N, N+10)` and assert `Y`, depth, and every
  node pairing vector identical:
  C7 `N=40→50` (e=13, floor 36); C13 `N=70→80` (e=25,
  floor 60); C19 `N=94→104` (e=37, floor 84 — recompute
  from formula at runtime, these are checks not inputs);
  Branch A from same formula per `t`. Driver computes
  floor from `t` and refuses `N` below it.
- Guard accounting: Mumford invariant and doubling
  asserts are checked mod `2^{N−guard}`; if a node's
  guard consumption exceeds `guard`, abort that run and
  rerun at higher `N` — do not widen tolerance mid-run.
- Export both `N` values and both `Y` sets (or their
  equality assert + hash). `HALVING-PRECISION-N` flag.

## 4. Calibration gates (before any tree, every run)

In order; any failure stops the run, tree not started:

1. Selmer JSON loads (strip leading `json\n` if present);
   `t` matches config; `localDim == 2t+1`;
   `rankAug == 2t+1`; `complete == true`;
   `testLabels`/`testCoeffs` lengths `2t+1`;
   `sigmaMatrix` shape `(2t+1) × s`; `sigmaD0` length
   `2t+1`, nonzero; `cond1 == true`. Record `s`,
   `kerSigmaDim`, `rankSigma = s − kerSigmaDim`,
   cond2 tag in log header (vacuity-screen rule).
2. Newton certificate: GP helper prints factorisation
   type at 2 (single prime, `e = 2t−1`, `f = 1`);
   driver asserts. Export as `J_Q2_2TORSION-ZERO` data.
3. Representative points: `W_y² ≡ g_t(y) (mod 2^N)` per
   representative; branch signs recorded.
4. Pairing calibration through production path (§2.3):
   `vec(i(P_{y0})) == sigmaD0` (G0; for C7 both are
   `e₁₁`, `pairVec4MinusTheta` in JSON — assert against
   JSON field when present, else against `sigmaD0`),
   `vec(D0) == sigmaD0`, `vec(i(P_{y0}) + D0) == 0`.
   Failure = normalisation/sign/model mismatch: fix
   declaration, do not run tree (G0 discipline).
5. Toy tests (§8) green in same slot before first real
   run of a code version; code version/hash in log.

## 5. Export schema (`stoll_q_*_export.json`)

Plain JSON, `json.load`-able as-is (no `json\n` header —
that C7 Selmer quirk is not to be propagated). Fields:

- `header`: `t`, branch, model pin, disk congruence,
  representatives, partition used (or `constancy_at_mod`),
  Selmer JSON filename + sha256, `testLabels` echo,
  Hilbert implementation choice, tool versions
  (Python, PARI/gp as actually run), `N` pair, depth cap,
  code version/hash, runtime.
- `sigma`: `s`, `kerSigmaDim`, `rankSigma`, `sigmaMatrix`
  (copied from Selmer JSON), `sigmaD0`, `imSigmaBasis`
  (colspace basis computed by driver F2 code — verifier
  recomputes independently), `pi2Gamma = [0vec, sigmaD0]`.
- `newtonCert`: prime-above-2 data (`e`, `f`, count).
- `calibration`: the three §4.4 vectors + expected values
  + pass flags.
- `tree`: node records (§2.5), Mumford coefficients as
  integer strings mod `2^N` (strings, not floats — JSON
  numbers lose precision above 2^53 and `N` exceeds that
  from C13 on).
- `Y`: list of bitvectors length `2t+1`, sorted, deduped;
  `Y_per_representative` before union; `depth`, `nu`
  evidence (terminal node indices).
- `cond2`: bool recomputed by driver, justification tag
  `q_computed` (C7 validation run: `q_computed_validation`
  + flag `VALIDATION-ONLY-NOT-C7-GATE`), excluded-element
  check: list of `im σ ∖ {0, sigmaD0}` elements found in
  `Y` (must be empty for PASS; non-empty is a genuine
  FAIL result, exported as such, §7).
- `provenanceFlags`: `HALVING-PRECISION-N`,
  `Q-CONSTANCY-COR3.2` or explicit partition,
  `J_Q2_2TORSION-ZERO`, plus inherited labels verbatim
  from Selmer JSON (GRH ambient, iso rows, B2a/S1a) —
  halving code copies provenance, never upgrades it.
- RESULT line in log, same tokens every curve:
  `RESULT stoll_q t=<t> s=<s> cond2=<0|1> tag=<tag>
  depth=<d> |Y|=<n> N=<N>/<N+10> stable=<0|1>
  constancy=<mod|partition-size> calib=1 GRH=<0|1>
  isoUsed=<k>`. Missing RESULT = failure.

## 6. Verifier spec (`stoll_q_verifier.py`)

Independent Python, F2 + shape only, no import of driver:

- Load export + Selmer JSON; check header sha256 matches
  Selmer file; `testLabels` echo exact match;
  `sigmaMatrix`/`sigmaD0` in export equal Selmer JSON
  values byte-for-value (catches coordinate drift, the
  easiest silent cond2 break).
- Recompute colspace(`sigmaMatrix`) by own F2 code;
  check `imSigmaBasis` spans it; recompute
  `Y ∩ colspace ⊆ {0, sigmaD0}` and `cond2` bool;
  check every Y vector length `2t+1`, entries 0/1,
  sorted/deduped; terminal-node vectors consistent with
  `Y` as claimed; node rows well-formed (parent indices
  valid, coefficient strings parse, lengths ≤ g+1).
- Mutation tests shipped with verifier, run in its
  acceptance: flip a Y entry to an excluded im-σ element
  ⇒ verifier must FAIL (for C7 validation, where excluded
  set is empty, flip a `sigmaMatrix` entry instead and
  confirm mismatch check catches it); truncate a node row
  ⇒ shape FAIL; alter `testLabels` echo ⇒ FAIL.
- Header states what verifier cannot check: halving
  arithmetic mod `2^N` beyond exported doubling flags,
  tree completeness, constancy — labelled S1b regardless
  of verifier PASS. Verifier PASS + calibration green +
  N-stability is the acceptance bundle; no single leg
  suffices.

## 7. Acceptance / failure routing (pre-registered)

- **PASS** (per curve): calibration green, `Y` stable
  `N→N+10`, constancy or finite partition exported,
  depth < 40, verifier PASS, excluded list empty.
  Consequence: Stoll cond1+cond2 complete for that curve
  modulo inherited labels (GRH/iso/B2a/S1a/S1c as
  exported). Record depth/`|Y|`/runtime/precision as
  budget inputs for next curve; do not extrapolate
  linearly in `t` (genus and `e` both grow).
- **Calibration FAIL:** stop, fix declaration; no tree,
  no export beyond log. Repeated calibration failure on
  Branch A first run ⇒ disk pinning wrong, back to brief.
- **Inclusion FAIL** (excluded element in `Y`): genuine
  mathematical outcome, not bug by default. Recheck
  calibration + precision once (rerun `N+20`), then route
  curve to Route B (generator search/parity) per
  `coleman_true_ann_plan.md`; do not widen partition or
  raise depth cap to make it pass. Export the FAIL.
- **Precision instability:** raise `N` once (+20), rerun;
  still unstable ⇒ log depth/ν evidence, stop, reprice
  queue (large ν measurement). Fallback implementation
  (b) direct local arithmetic is staffed only on this
  evidence, behind same signature (§2.3).
- **Depth cap hit:** FAIL with path vectors; `i(X)` close
  to `cl(Γ)` beyond known coset (Lemma 2.5 territory).
  For C7 validation this blocks C13 staffing until
  understood; it does not affect C7 closure (vacuous).
- **Partition explosion:** log size vs modulus; if union
  keeps growing, cond2-by-halving may be impractical at
  that genus — escalate as Route A risk, do not cap
  partition silently.
- **GP helper failure** (missing RESULT, wrong `e`,
  vector count/length mismatch): abort run; definitions-
  load syntax check before rerun (standing GP rule).

## 8. Toy / unit tests (before C7 validation slot)

Shipped in `stoll_halving.py` as `--self-test`, run and
logged in the same slot as first real use of each version:

1. Polynomial layer: random polys mod `2^40`,
   `pdivmod`/`pgcd_ext` identities; `inv_unit` on odd
   residues; non-unit divisor raises with context.
2. Hensel sqrt: `a = 1+8k` random, square back mod `2^N`;
   branch flip negates.
3. Mumford: on C7 model at small `N`, `i(P_4) + D0`
   doubling/negation identities; `2·(P) − 2·(P) = 0`;
   invariant `b² ≡ g (mod a)` preserved by add/double.
4. Halving round-trip: pick random Mumford `Q` (small
   genus toy curve or C7 representative classes), compute
   `P = 2Q`, `halve(P)` must double back to `P` and —
   uniqueness — equal `Q` up to the exported convention;
   sign branch of `s` exercised both ways.
5. Pairing batch: μ = 1 ⇒ zero vector; μ = −z ⇒
   `sigmaD0` for C7 JSON (this is calibration §4.4
   rehearsed as unit test); batch of ≥3 μ rows returns
   vectors in input order (order-scramble is a real
   failure mode in GP list parsing — assert with
   distinguishable rows).
6. Export/verifier: synthetic export with planted
   excluded element ⇒ verifier FAIL; truncated node ⇒
   FAIL; clean synthetic ⇒ PASS. Empty-`Y`-adjacent edge:
   `s=1` shape (C7) through full pipeline code path with
   tag `q_computed_validation`, no placeholder qSet
   anywhere (forbidden by C7 design §5).

## 9. Run protocol per curve (serialized CAS slot)

1. Pre-flight: Selmer JSON exists + sha256; disk config
   pinned (Branch A explicit); code version + self-test
   log; free memory check; no other heavy CAS/Lean job.
2. Calibration (§4) → tree at `N` → tree at `N+10` →
   stability assert → export → verifier same slot.
   Timeout pre-registered per curve from previous curve's
   measured runtime ×4 headroom (C7 first run: generous
   cap, it is the measurement). Expiry = record + diagnose,
   never silent extend (certify-ladder discipline).
3. Same-turn bookkeeping by parent agent on RESULT:
   STATUS row with `s, kerSigmaDim, rankSigma,
   sigmaD0_nonzero, cond2 tag` (vacuity-screen rule),
   provenance labels carried, depth/`|Y|`/runtime as next
   curve's budget. Lean instantiation (`QSetInclusion`
   constructor, generator-transcribed `sigmaMatrix`/`Y`,
   minimal imports) is a separate serialized main-only
   check, not part of the CAS slot.
4. Order: C7 validation → C13 → t10 → t6, t8 → t16
   (iso caveat) → t9, t11 → t15 (norm audit first),
   t17 (iso) → C19 (iso; JSON first), t14 → t12 → t18.
   A curve whose JSON/disk/audit prerequisite is missing
   is skipped in queue, not run on spec.

## Friction footer

- Slowed by: halving spec was spread across three design
  files (bypass §4, C7 §3, C13) with overlapping but
  non-identical detail — precision numbers, export fields,
  and failure routing had to be reconciled into one code
  contract; Branch A disk pinning and per-curve Selmer
  JSONs are still missing, so the code must treat both as
  hard config prerequisites rather than defaults.
- Guessed: depth/`|Y|` small and constancy already at
  `y ≡ 4 (mod 8)` representatives (Cor 3.2 guarantees a
  finite partition, not this one); `guard = 10` margin
  above the derived `2e` floor; global-lift `nfhilbert`
  stability in `N` for node classes (empirical, gated by
  `N→N+10` assert); GP batch pairing throughput adequate
  at genus 18/`e=37` (unmeasured until C19 slot; batching
  per level keeps call count at tree depth, but per-call
  `nfhilbert` price at `e=37` is unknown — measure on C7,
  reprice before C13, per CAS call-budget rule).
- Rule that would help: cond2 code briefs state, up front,
  curve `t`/branch, `s`, `kerSigmaDim`, `rankSigma`,
  `sigmaD0` status, cond2 tag, Selmer JSON path+sha256,
  disk congruence+representatives, `N` pair from the
  `2e+guard` formula, and timeout from previous measured
  runtime — and the implementing agent ships self-test +
  calibration + export + verifier as one acceptance
  bundle, since RESULT `cond2=1` alone (like RESULT
  `sigma_rank`) has repeatedly hidden which quantity was
  actually checked.
