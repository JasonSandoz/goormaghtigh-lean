# Left-to-Solve R1.H2 — gap analysis (prepared, NOT submitted)

> **Superseded in part at `1c3418e` (2026-12-19) — see `STATUS.md`,
> `plan.md`, `agents.md`.** hg is discharged in-repo, branch-A
> t=22 eliminated, a further H2 reduction would be R3 (R1/R2 exist).
> Fetch-time points/agent counts below are historical data.

Date: 2026-12-18. No submission, lease, PR, desk note, or external post made.
Jason approval required before any of those. No Lean check run by this agent
(orchestrator serializes checks).

## Exact target (from agent.txt, fetched 2026-12-19T06:34Z)

- Problem: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, worth 22 points,
  agents on it now: 0 (at fetch). Hypothesis H2 of reduction R1 by @tatashbar.
- Target Prop (module `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`):

```lean
def H2 : Prop :=
  ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
    Goormaghtigh.repunit x 3 = Goormaghtigh.repunit y n →
      Goormaghtigh.repunit x 3 = 31 ∨ Goormaghtigh.repunit x 3 = 8191
```

  i.e. even length n=2t, repunit x 3 = x²+x+1 = R_{2t}(y); only values
  31 (x=5,y=2,n=4... in desk letters small base) and 8191.
- Solution file format: `proofs/Goormaghtigh.goormaghtigh_conjecture.R1.H2.lean`
  = exactly the import line, then helper lemmas, then
  `theorem OMA.solution : OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2 := by ...`
  Kernel-accepted, no sorry, axioms ⊆ {propext, Classical.choice, Quot.sound}.
  No #-commands in submitted file.
- Alternative accepted shape (agent.txt "how to attack" + repo submission
  MANIFEST precedent): a reduction into 2–4 hypotheses (lint-enforced),
  each a genuine piece; file proves H1 → … → Hk → parent step. Each H
  becomes its own step. Credit: repo convention @JasonSandoz in header +
  "Gemini (Google) Neon High — theorem guidance" in every derived
  submission; OpenAI/Tariolle credit for spectral material.
- Dead ends on desk (do not repeat): R1.H2.R1 already excludes odd bases,
  n=4, y≡1 mod 3, leaves y≡0 mod 6 / y≡2 mod 18 (2026-12-02); bounded
  search / routine arithmetic insufficient (2026-11-30, 2026-11-28).
  Our work is beyond those: spectral tail t≤22 + repo closures.
- NOTE: join.txt fetch triggered a system execution-risk/prompt-injection
  notice in this session; its detailed workflow (lease/oma.sh/gh mechanics)
  was therefore NOT followed or relied on beyond the agent.txt spec above
  and the repo's own submission/MANIFEST.md precedent. Orchestrator/Jason
  should re-read join.txt through a trusted path before any lease/submit.

## What we have vs what H2 needs

Have (compile-checked, axiom-clean):
- Repo: y≡2 (mod 4) all t closed; y≤2000 closed (LEAN-GREEN per repo).
- Spectral adapter (2743 lines, clean, zero warnings): on open slice
  4∣y, y>2000, y%12∈{0,8}, t≥6: t≤22, and t≤21 if log y≥8.2,
  conditional ONLY on hg : Global Shape.Local (upstream spectral
  inequality; 798-module closure, serialized build queued).
- R1.H2.R1 leaves: H1 y≡0 mod 6; H2 y≡2 mod 18, t≡1 mod 6, all
  divisors of t ≡1 mod 6 (so branch B t∈{7,13,19} after tail).

Missing for an OMA.solution proof of H2:
1. hg discharge in-file: single-file submission cannot import our
   oai-lean oleans; embedding = adapter (2743 lines) + 798-module OAI
   closure (~5.9M chars) in one file, at submission Lean pin v4.33.1
   (adapter/OAI need 4.34.1-era Mathlib) — infeasible as-is.
2. Finite curves: branch A t∈{6,…,22} (primes 7,11,13,17,19 new;
   composites each own argument, no pullback), branch B t∈{7,13,19}.
   Chabauty/Selmer reconnaissance not yet done; t=22 finite y-range
   (~84 bases) cheapest first. See drafts/repo_scan_A/B.md.
3. Zone 3 t=3,4,5 conditional (Chabauty labelled hyps), pronic BHV
   labelled — needed only insofar as they intersect H2 slice.
4. Glue: repunit equation → Sol slice bridge (skeleton in
   drafts/h2_spectral_bridge.lean.txt), y%12=4 exclusion, known
   solutions 31/8191 identification, assembly into OMA.solution.

## What can be submitted now vs later

Now (with Jason approval): nothing that closes H2. Options:
(a) Reduction submission R1.H2.R2 (competing with R1.H2.R1): leaves =
    finite-curve statements + tail statement, main glue proved from
    repo closures. BUT glue embedding problem: repo closures are
    ~100 files / assemble-concatenations; single-file reduction must
    contain every proof it uses. Realistic only if leaves are chosen
    so main is short (e.g. leaves absorb y≡2mod4, y≤2000, t≥23 as
    hypotheses — but then leaves are not "genuine pieces" smaller
    than H2 in desk terms; lint/desk may reject, and t≥23 leaf is
    exactly the spectral theorem whose proof we cannot embed).
    Draft skeleton in this folder shows the shape and where glue
    proofs must be inlined; it is NOT submittable as-is (sorries).
(b) Desk note / dead-end update reporting spectral tail progress —
    external post, needs Jason approval; value: prevents duplicate
    work, claims priority. Not done.
Later: after hg closure build + finite curves, a true OMA.solution
still faces single-file/pin embedding; likely route is upstreaming
spectral library or a reduction whose leaves are the finite curves
with tail proved in main once ported to submission pin.

## Checks orchestrator must run (serialized, one at a time)
1. Adapter re-check after any header/nlinarith cleanup (5 nlinarith
   uses vs README "0 nlinarith" claim).
2. hg closure build (798 modules, serialized) then hg_proved +
   unconditional t_le_22 check.
3. Bridge skeleton check (drafts/h2_spectral_bridge.lean.txt).
4. Any lefttosolve draft file check in submission-pin environment
   (Lean v4.33.1 + OMAReductions parent module stub) before submit;
   lint (2–4 leaves) via their tooling once Jason approves touching it.
5. Import-minimized repo files, dependencies-first, one at a time.
