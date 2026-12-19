# Plan — R1.H1 (odd length)

Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H1` · Desk: open, 22 pts (2026-12-18) · Parent R1.
Statement and theory: see `README.md`. This file is filled in (substantial work done).

## Status summary

Mathematically complete architecture (Tracks A/B/C); pieces kernel-checked, standard
axioms, no `sorry`. **Not yet an unconditional checked artifact on this branch:**
`h1_complete` is conditional on `TrackCMain`; `trackC_wiring.lean` (the instantiation)
is DRAFT/UNCHECKED and needs the Ramanujan–Nagell file from `main`. Nothing submitted.

## Done

- [x] Track A (Padé/BGK, `a ≥ 40`, `M ≥ 15`): `bgk1-jay`…`bgk4_jay`, `trackA_closed`.
- [x] Track B (quadratic orders, `3 ≤ a ≤ 39`): bridge/Hensel/q-adic/composite certs,
      `trackB_closed`; `a ∈ {3,4,7}` in `small_bases_3_4_7.lean`.
- [x] Track C pieces: Runge `M ∈ {5,7,9}` inline in assembly; `M = 11, 13` in
      `runge2.lean` (`case311`/`case313`, checked, standard axioms); Ramanujan–Nagell
      proved upstream as R1.H1.R2.H1 (file on `main`, not here).
- [x] Conditional assembly `h1_complete`/`h1_complete_geom` checked
      (`h1_complete_check2.log`, `h1_unconditional_check2.log`).
- [x] Prepared reduction files for child R1.H1.R2.H2 (`submission/…R1/R2/R3.lean`,
      checks in `submission/check/check{2,3}`) — prepared, NOT submitted.
- [x] Branch pruned to H1-relevant files (2026-12-18); H2/H3 material lives on its own
      branches / `main`.

## Next steps (in order)

1. **Assembled unconditional check** (orchestrator-serialized, one Lean process):
   concatenate per `trackC_wiring.lean` recipe — conditional assembly (~7,262 lines) +
   `runge2.lean` + Ramanujan–Nagell namespace from `main` + wiring; check; grep log;
   `#print axioms h1_unconditional` must be `[propext, Classical.choice, Quot.sound]`.
   Watch: repunit definitional-equality between BGK/Runge namespaces (draft's main risk);
   wall time vs desk checker ~30 min limit; minimal imports for any new file.
2. If assembly passes: update README status to unconditional (with log committed),
   decide submission route with Jason (single-file H1 solution vs child reductions;
   credit @JasonSandoz + Gemini (Google) Neon High theorem guidance).
3. If assembly fails: fix wiring (likely repunit bridge lemma), re-check serialized.
4. Desk hygiene before any submission: re-verify tree/leases/R-numbering, lint,
   Jason approval. No submission without it.

## Gaps / risks

- Ramanujan–Nagell source not on this branch (by design: proved upstream / on `main`);
  assembly must import or inline it.
- Module-name imports (`bgk3`, `bgk4`, `hensel_split`) resolve only in concatenated
  assemblies; standalone per-file checks will fail until renamed/assembled.
- `pell1.lean` (Yuan/He descent) still assumes Le's lemma as hypothesis — alternative
  route only, not used by main assembly.
- README paper text overclaims "complete unconditional" relative to branch artifacts;
  status section at top of README is the accurate version until step 1 lands.

## Template (for untouched branches)

Status / Done / Next steps / Gaps — as above, filled only when work exists.
