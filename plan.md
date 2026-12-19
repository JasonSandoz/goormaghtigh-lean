# Plan — `R1.H1.R2.H2` (odd n ≥ 5, 3 ≤ y < x, y ∣ x(x+1))

Status: **open on Left to Solve (11 pts)**; related PR #308230 by @JasonSandoz.
This branch is heavily worked — plan filled in with actual status, not template.

## Done (in this branch)

- [x] Exact target isolated: `lab/tree/R1.H1.R2.lean` (`H2` def, reduction
  `main : H1 → H2 → R1.H1` proved; sibling H1 Ramanujan–Nagell proved upstream).
- [x] **Claimed complete H1 closure**: `h1_complete_jay.lean` stitches
  Track A (`bgk4_jay.lean`, y ≥ 40, n ≥ 15 Padé), Track B
  (`composite_certs.lean`, 3 ≤ y ≤ 39 quadratic-order certificates),
  inline Runge (n = 5,7,9), Track C (y = 2 Ramanujan–Nagell, n = 11, 13).
  Header claims zero `sorry`/`nlinarith`, standard axioms only.
  Write-up: `H1_proof_paper.md`. If it checks as claimed, this step H2
  (a sub-case) is closed by restriction.
- [x] Reduction packages prepared (not submitted), see `submission/MANIFEST.md`:
  - `…H2.R1.lean` Le-split: Pell descent proved; conditional on Le's two
    literature conclusions as leaves.
  - `…H2.R2.lean` Runge n-split: n ∈ {5,7,9,11,13} discharged in main,
    residue n ≥ 15 split by n % 4. Checked clean at submission pin
    (Lean v4.33.1) per MANIFEST verification log.
  - `…H2.R3.lean` third package (see MANIFEST).
- [x] Sieves/filters: `jacobi205/257.lean`, `badprime.lean`,
  `small_bases_3_4_7.lean`, `fencepost.lean`, `gap2/gap2odd.lean`.
- [x] Conditional abc finiteness (`abc*.lean`) — desk value only.

## Caveats / verify before claiming closure

- [ ] `h1_complete_jay.lean` imports `bgk4` but only `bgk4_jay.lean` is in
  the tree — import name must be reconciled before it can check standalone.
- [ ] Re-run serialized Lean check of the full H1 stitch at a pinned
  toolchain (minimal imports only, per repo rule) and confirm
  `#print axioms` = standard three. Not re-verified in this branch pass.
- [ ] Confirm PR #308230 contents vs. this branch; avoid duplicate submission.
- [ ] Assemble single-file submission for this step from the H1 closure
  (restrict to y ≥ 3) or via the R2 Runge reduction; lint per MANIFEST.

## Next steps

1. Fix `bgk4` import; serialized check of `h1_complete_jay.lean` + deps.
2. If green: extract H2 corollary, package as
   `proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.lean`,
   Jason approval before submitting.
3. If not green: fall back to submitting `…H2.R2.lean` reduction
   (n ≥ 15, n % 4 leaves) and attack leaves with Track A/B machinery.
4. Keep this branch pruned to H1-odd-relevant files; everything lives on `main`.
