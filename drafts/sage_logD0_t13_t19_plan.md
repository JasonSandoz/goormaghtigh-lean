# Sage log-D0 + primitive-row A(2) gate plan: t=13 (g=12), t=19 (g=18), p=3

Date: 2026-12-19. Swarm agent 2 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS run by author. Uncommitted
until both walls finished (Jason).

Purpose: exact, ready-to-run plan for the one Coleman datum
C13/C19 still owe after the S-centred Newton-dominance
reconciliation (`drafts/coleman_probe_reconcile.md` §4,
`drafts/newton_dominance_audit.md` §6): a named primitive
annihilator row `alpha` with finite gate `A(2) mod 3 != 0`,
which forces `v3(F_alpha(P)) = m >= 1` on the whole Branch B
endgame disk. Jason's 2026-12-19 11:42 PST generalisation
(same gate verbatim at g=12,18; margin `2km - v3(2k+1) >= 1`;
`dim Ann >= 9` at r<=3, `>= 12` at r<=6) is taken as the
theory input; this file is only the computation plan. The
real D0 Coleman log at g=12,18 and exporting `alpha` happen
on this machine (Sage 10.10), serialised in the CAS queue.

## 0. Notation pins (read before running; two collisions)

- Desk curve `C_t`: `x^2+x = f_t(y)`, `f_t = y+...+y^{2t-1}`,
  `W = 2x+1`, `W^2 = g_t(y) = 4 f_t(y) + 1`, genus `g = t-1`.
  Endgame disk: `y = 2 mod 3` (Branch B `y = 20 mod 36`),
  `W = 0 mod 3`. `S = (r_t, -1/2)`, `g_t(r_t) = 0`,
  uniformizer `w = W` at `S`.
- **A-polynomial collision — compute both, never conflate.**
  Repo convention (`newton_dominance_audit.md` §1): annihilator
  row `alpha = sum_{i=0}^{2g-1} a_i omega_i`,
  `omega_i = y^i dy/W` (full H^1_dR basis, length `2g`),
  `A_full(y) = sum_{i=0}^{2g-1} a_i y^i`, and
  `b0 = 2 A_full(r_t) / g_t'(r_t)` (from `dy/W = 2 dw/g_t'(y)`).
  Jason's 11:42 note writes `A(2) = sum_{j=0}^{g-1} alpha_j 2^j`
  (holomorphic truncation `A_hol`) and `c_{alpha,0} = 2A(2) mod 3`.
  These are different functionals on a `2g`-row unless the
  exported row is holomorphic-only. The script must export the
  full row and report **both** `A_full(2) mod 3` and
  `A_hol(2) mod 3` per row; the gate consumed by the repo
  bridge shape is `A_full`. If they disagree on every row,
  stop and reconcile conventions before claiming either gate.
- **f' vs g' label.** Jason's `f_t'(y(S)) mod 9` values
  (1, 7, 4 for t=7,13,19) are in fact `g_t'(r_t) mod 9`
  (verified by author in pure Python, Hensel lift mod 3^12:
  `r_7 = 55487`, `r_13 = 448697`, `r_19 = 467336`, residues
  mod 27 = 2, 11, 20 as stated; `f_t'(r_t) mod 9` = 7, 4, 1).
  Immaterial: `g_t' = 4 f_t'`, both 3-adic units, gate
  unchanged. Script asserts `g_t'(r_t) mod 3 != 0` from its
  own lift, not from either table.

## 1. What this computation does and does not prove

Stage 1 (this plan): Coleman log of `D0 = [(0,0)-inf]` only,
kernel of that one log row (dim `2g-1` = 23 at t=13, 35 at
t=19), primitive rows, `A(2) mod 3` screen.

- If `A_full(2) mod 3 = 0` on **every** primitive kernel row
  (and the mod-3 kernel span is saturated, §4): gate fails
  definitively for any annihilator contained in this kernel,
  including the true `Ann`. Record and stop; do not rerun at
  higher prec hoping for a different mod-3 answer (§5 prec
  ladder is a stability check, not a search).
- If some row passes: **necessary, not sufficient.** A D0-only
  row annihilates `log D0`, not the full MW group (r may be
  3 at t=13, 6 at t=19). Closure still needs Stage 2:
  intersect the kernel with generator log rows / Stoll sigma
  rows from Wall 1 and re-screen `A(2)` on the true `Ann`
  (dim >= 9 / >= 12 by Jason's count, so a codimension-1
  functional vanishing on all of it would be a real, reportable
  obstruction, not a dimension accident). Never quote a
  Stage-1 pass as "C13/C19 Coleman closed".

## 2. Script: extend, do not fork

Base: `drafts/sage_coleman_fix_general.py` (583 lines; all
Sage 10.10 traps already pinned in its header: `change_ring`
base-change, monic scaling `u=4X, W=4^t V`, variable `"x"`,
`2g` basis, conversion `omega_i = 2*4^{i+1-t} * X^i dX/(2V)`,
D0 via conjugate pair `(0,-1)->(0,0)` halved). Its current
flow then attempts the `P*` endpoint integral, which crashes
in the Weierstrass disk and exits 1 after export — that stage
is **not wanted here** (S-centred gate needs no `c0`).

Exact change (main agent applies; ~40 lines):

1. New flag `--log-only`: after annihilator kernel + export,
   skip the disk-`c0` stage entirely; `lead_gate_pass` fields
   replaced by the A(2) block below; exit 0 on completed
   screen regardless of pass/fail (gate outcome is data, in
   RESULT tokens), exit 1 only on computation failure.
2. A(2) block, per primitive row `a` (already scaled
   `min v3(a_i) = 0`, exported mod `3^prec`):
   - `A_full_mod3 = sum(a_i * 2^i for i in range(2g)) % 3`
   - `A_hol_mod3  = sum(a_i * 2^i for i in range(g)) % 3`
   - `primitive_ok = any(a_i % 3 != 0)`
   - named gate row: first row with `A_full_mod3 != 0`,
     exported in full as `gate_row = {index, coeffs_mod,
     A_full_mod3, A_hol_mod3}`; if none, `gate_row = null`.
   - functional-vanishing check: `A_full` identically 0 on the
     mod-3 row span iff all rows give 0 (linearity) — report
     `A_full_functional_zero_on_kernel_mod3` bool; same for
     `A_hol`. This is the basis-independent statement; the
     named row is the certificate.
3. Root block (pure Python, before Sage import): Hensel-lift
   `r_t` mod `3^12` from `r=2 mod 3` on `g_t`; assert
   `g_t(r_t) = 0 mod 3^12`, `g_t'(r_t) mod 3 != 0`; export
   `r_t_mod_3_12`, `gprime_mod9`. Cross-check values:
   t=13: 448697, 7; t=19: 467336, 4. Mismatch = stop, model
   drift, do not run Coleman.
4. Saturation guard (§4): export existing `minor` (det prime
   to p) plus `kernel_dim`, `log_valuations`,
   `log_scaling_exponents` (already exported). Add
   `row_span_rank_mod3` = F3-rank of primitive rows mod 3.
5. RESULT line, last on every exit path, e.g.
   `RESULT exit=0 t=13 p=3 log_only=1 kernel_dim=23
   A_full_pass_rows=<k> A_hol_pass_rows=<k2> gate_row=<idx|-1>
   prec=<prec> elapsed=<s>`.
   Timeout/error paths: `RESULT exit=124 gate=timeout ...`
   written by the wrapper (§3), never a bare kill.

Self-test first (pure Python, no Sage): extend `--self-test`
with root-lift asserts for t=7,13,19 (values §0/§2.3) and
A(2) arithmetic on a toy row. Must pass before any CAS slot
is spent.

## 3. Run protocol: prec, timeout, queue

- Queue: one heavy CAS job at a time. Do not start until the
  C13 `bnfcertify` slot resolves (~11:52 PST expiry branch,
  `drafts/cas_queue_next.md`) and Q1 C7 Selmer export has had
  its slot or is explicitly reordered by main agent. t=13
  before t=19 (smaller genus prices the scaling; a t=13
  timeout is evidence against promising t=19 in one slot).
- Environment: `PATH=$HOME/miniforge3/envs/sage/bin:$PATH`
  (gap subprocess), interpreter
  `~/miniforge3/envs/sage/bin/python`, Sage 10.10. Record
  `sage_version` in export (script already does).
- Precision ladder: **prec=10 first** (C7 log-D0 valuations
  were probe-exact at prec 10; gate is mod 3, kernel mod 3
  needs the scaled log row mod 3, so prec 10 has ~9 digits
  of headroom over the minimum). `--guard 8` as in existing
  usage (internal `prec_int = prec+guard`). If and only if
  Stage 1 passes or is ambiguous (rows with `A_full_mod3`
  depending on coefficients known only mod 3^1 — should not
  happen at prec 10), rerun **prec=15** (C7 audit prec) and
  require: same `kernel_dim`, same `row_span_rank_mod3`,
  same pass/fail pattern of the A(2) functionals, gate row
  congruent mod 3 up to unit scalar. Disagreement = precision
  artefact, report both, claim neither.
- Timeouts (wrapper `timeout`, log + RESULT preserved):
  t=13 prec10: `timeout 1800`; t=13 prec15 confirm:
  `timeout 1800`; t=19 prec10: `timeout 3600`; t=19 prec15:
  only on t=13 evidence, `timeout 3600`. Rationale: genus
  12/18 BBK Frobenius cost unbenchmarked
  (`drafts/coleman_scaling_benchmark.py` never run under
  Sage; its 600s/case default is a benchmark cap, not a
  production promise). Expiry is a recorded result
  (`>30min at g=12, prec10`), next step is benchmark-priced
  retry or prec reduction to 6 (gate still mod 3) — an
  explicit main-agent decision, not a silent extension.
- Exact commands (from repo root):

  ```
  python3 drafts/sage_coleman_fix_general.py --self-test
  PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
    ~/miniforge3/envs/sage/bin/python \
    drafts/sage_coleman_fix_general.py --t 13 --prime 3 \
    --disk endgameB --log-only --prec 10 --guard 8 \
    --out drafts/coleman_t13_p3_logD0_export.json \
    > drafts/sage_20261219_t13_logD0_prec10.log 2>&1; echo EXIT:$?
  ```

  t=19 analogous (`--t 19`, `timeout 3600`,
  `coleman_t19_p3_logD0_export.json`,
  `sage_20261219_t19_logD0_prec10.log`). `--disk endgameB`
  only pins centre/slice metadata; `--log-only` must not
  touch the endpoint integral. Pre-flight before each:
  `free -g` (7.8 GiB box; certify/Selmer not co-resident),
  sha256 of script recorded in log header by wrapper echo.

## 4. Primitive-row and saturation discipline

- Rows: `right_kernel()` basis over Q3, each scaled to
  `min v3(a_i) = 0` (existing code). `A(2) mod 3` is then
  well-defined up to F3-unit scalar per row; zero/nonzero is
  invariant. Export rows mod `3^prec`, not just mod 3, so
  Stage 2 intersection and Lean transcription need no rerun.
- Saturation risk: kernel basis from Q3 may span a
  finite-index sublattice of the true Z3 kernel; mod-3 span
  could then be smaller than the true annihilator mod 3,
  and "functional zero on all rows" would overclaim failure.
  Guards, all required before a fail verdict: (i) existing
  `minor` det prime to 3; (ii) `row_span_rank_mod3 ==
  kernel_dim` (rows independent mod 3); (iii) log row scaled
  so `min valuation = 0` with at least one unit entry known
  mod 3^2 (prec headroom §3). If any guard fails, verdict is
  "screen inconclusive — saturate kernel lattice first"
  (HNF/Smith over Z3 or kernel of log matrix mod 3^k lift),
  not gate failure. A pass needs no saturation: one explicit
  primitive row in the kernel with `A_full(2) != 0 mod 3` is
  a certificate regardless of lattice index.
- Row naming: gate row cited as
  `coleman_t13_p3_logD0_export.json:gate_row` (index +
  coeffs), never "row 1" bare — C7 row-index shift between
  drafts is the cautionary tale (`coleman_probe_reconcile.md`
  §2). Basis stated in export: `omega_i = y^i dy/W`,
  conversion factor `2*4^{i+1-t}` vs Sage basis (3-adic
  units, gate-invariant, but transcription-relevant).

## 5. Acceptance / rejection criteria (pre-registered)

- **Pass (Stage 1):** exit 0, `kernel_dim = 2g-1`,
  `ortho_mod_ok = true`, root asserts pass, some row
  `A_full_mod3 != 0`, prec-15 confirm agrees (§3). Then:
  gate row is the Coleman certificate candidate pending
  Stage 2 (true-Ann intersection); STATUS updated same turn
  with exactly that wording.
- **Fail:** exit 0, all guards §4 green, `A_full` zero on
  whole mod-3 kernel span at prec 10 and prec 15. Then
  S-centred p=3 route is dead at that t (not just unproven);
  fallback per existing design (Stoll/sieve/other prime),
  and Jason's dim-Ann argument says this would mean the
  functional vanishes on a >=9/12-dim space — report as a
  structural fact, check `A_hol` disagreement first (§0).
- **Inconclusive:** timeout, saturation guard red,
  prec-ladder disagreement, root-assert mismatch, log row
  vanishing to precision (`gate=log_zero`). Each has its
  named next step above; none licenses a claim either way.
- Bookkeeping same turn as any run: STATUS (gate outcome +
  label Stage-1-only), OBLIGATIONS row for Stage 2
  intersection, export JSON + log paths cited. No commit
  (both-walls rule).

## Friction footer

- Slowed by: existing script's only modes are probe /
  full-with-crashing-endpoint; the log-only screen the
  reconciled gate actually needs is not a mode, and its
  export has no A(2) field — plan had to specify the flag
  rather than a command line. Also two silent convention
  collisions in the incoming note (`A_hol` vs repo `A_full`;
  `f'` values that are `g'`) that a verbatim transcription
  would have baked into the export.
- Guessed: timeouts 1800/3600 and prec-10-first are
  extrapolations from C7 (prec 10 exact, prec 15 audit) with
  no g=12/18 timing anchor — benchmark still unrun. Stated
  as caps with recorded-expiry branches, not estimates.
- Rule that would help: Coleman briefs state the A-polynomial
  degree convention (`2g` full vs `g` holomorphic) and which
  derivative (`f'`/`g'`) a quoted unit refers to, alongside
  centre/parameter/row-normalisation; and gate-screen scripts
  get a `--log-only` mode at design time so a screen never
  pays for, or crashes in, an endpoint integral it does not
  consume.
