# Plan — Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.H2

Leaf: branch B, `y ≡ 2 (mod 18)`, `t ≥ 7`, `t ≡ 1 (mod 6)`, every
divisor of `t` ≡ 1 (mod 6), `y ≥ 20`, `y-1` nonsquare → no solution of
`x²+x+1 = R_{2t}(y)`. Exact statement in `README.md` /
`lab/tree/R1.H2.R1.lean`. Status: **OPEN** (11 pts).

## Done

- [x] Reduction R1.H2.R1 proved (@rickmanelius): all preloaded
  constraints (cube split, Jacobi sets mod 7/13/17, `J(4y+1|241) ≠ -1`,
  `y-1` nonsquare, divisor condition) derived from the equation;
  `main : H1 → H2 → R1.H2` in `lab/tree/R1.H2.R1.lean`.
- [x] `y ≡ 2 (mod 4)` closed for all `t` (`h2_y_mod4_eq2_kill.lean`);
  hence branch-B remainder has `4 ∣ y`, i.e. `y ≡ 20 (mod 36)`.
- [x] All `y ≤ 2000` closed (frontier/zone files kept on branch);
  small bases `y ≤ 60` also via Track B certificates
  (`h2_trackB_closed.lean`, covers branch-B bases 20, 38, 56).
- [x] Spectral-tail audit (`h2_spectral_tail_audit.md`): q=7/4 cyclic
  inequality numerics + local-jet skeleton verified on paper;
  threshold improved to `t ≤ 22` for `y > 2000`.
- [x] Spectral adapter complete (`h2_spectral_adapter.lean`, 2,743
  lines, compile-checked clean, zero warnings, standard axioms):
  all ten `AdapterInputs` fields discharged; `t_le_22` / `t_le_21`
  conditional **only** on `hg : Global Shape.Local`.
  Branch B consequence: `t ∈ {7, 13, 19}`.
- [x] Import minimization across repo (minimal imports rule);
  serialized-check discipline in place.

## In progress

- [ ] Discharge `hg`: serialized 798-module build of the openai/math
  closure at pinned rev `d8a83e95f278` (3-wide by dependency level),
  then `hg_proved := global_of_spectral @Spectral.inequality
  localBridge` + axiom print → tail bound unconditional.
- [ ] Serialized re-checks of import-minimized files kept on this
  branch, dependencies first.

## Next

1. **Bridge glue**: Lean bridge from leaf hypotheses to adapter `Sol`
   slice (`y ≡ 20 (mod 36)`, `y > 2000` or closed-region dispatch),
   concluding `t ∈ {7, 13, 19}` inside the leaf proof skeleton.
2. **Curve reconnaissance** for `C_7, C_13, C_19`
   (`x²+x+1 = R_{2t}(y)`, genus 6/12/18): Jacobian rank / 2-Selmer
   bounds (Magma/Sage/PARI) before committing to a method;
   Chabauty at `p = 2` if rank < genus, MW sieve fallback.
3. **Cheap cuts first**: Eisenstein inert locks
   (`h2_eisenstein_inert_locks.lean`), cyclotomic/Jacobi sieves using
   preloaded mod 7/13/17/241 constraints, cube-split descent
   (`y = ab`, `a³ ∣ x-y`, `b³ ∣ x+y+1`) per curve.
4. **Formalize per curve** in dependency order `t = 7 → 13 → 19`,
   minimal imports, serialized checks, axiom prints each time.
5. **Assemble leaf proof**: closed regions + tail + three curves →
   `H2`; check against submission format (`submission/MANIFEST.md`,
   single-file constraints, Lean pin) before any submission.
   Credits: @JasonSandoz, Gemini Neon High, @rickmanelius (reduction),
   OpenAI/Tariolle (spectral).

## Risks / open questions

- `hg` closure build cost/failures (791 modules to build); adapter is
  conditional until it lands. Single-file Left to Solve submission
  cannot embed the 798-module closure — submission route TBD
  (reduction into sub-hypotheses vs. desk note), needs Jason approval.
- Rank ≥ genus on `C_13`/`C_19` would block plain Chabauty; fallback
  odd-`p` Chabauty + MW sieve, or abc/BHV-style finiteness backstop
  (conditional, labelled).
- Composite-`t` pullback does not exist in general — not needed here
  (branch B tail leaves only prime `t`), do not assume it elsewhere.

## Template (for untouched branches)

Copy this file and fill in: leaf statement summary, Done / In
progress / Next checklists, risks. Keep README (problem, exact Lean,
theory, formulas) written before plan updates.

## Living log

- 2026-12-18 (overnight): Consult `dead_end.md` before retrying any
  route. C7 field deg 13: class number 1, `bnfcertify=1`
  unconditional (PARI cypari2, `~/workspace/tools/pari/c7_field.out`),
  unit rank 6; exact-3 needs dim Sel^(2) ≤ 4 — computation in
  progress. Bridge-B draft (`drafts/h2_branchB_bridge.md` in main
  workspace): y≡20 mod36 dispatch, t∈{7,13,19}; finite range
  2000<y≤3640 has 45 candidates, preloads leave {2756,3080}, all
  pairs mod-p killed p≤29 (Python, Lean formalization owed).
  Correction: "all y≤2000 closed" above is piecewise/unassembled —
  52-base gap, branch-B narrowed to y≡20(36), y≤2000, t≥31; BHV
  hypothesis as formalized false (Q=0), repair drafted. Do not claim
  closed_small until assembled + checked.
- Submission/push rule (Jason, 2026-12-18): push to git when a branch
  is proved/disproved with valid Lean checks; detailed commit
  messages; README + plan.md living; dead_end.md dated entries.
  Left-to-Solve submission only on exact kernel-checked statement,
  standard axioms, `#print axioms` verified.
