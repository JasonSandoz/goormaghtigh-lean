# Plan — R1.H2.R1.H1 ($y \equiv 0 \pmod 6$, branch A)

Status: **open**. Template sections filled with actual work done; unchecked
items are the remaining route.

## Done

- [x] Reduction R1 (@rickmanelius) preloaded constraints identified; exact
  `H1` statement extracted (`lab/tree/R1.H2.R1.lean`).
- [x] $y \equiv 2 \pmod 4$ closed for all $t$ (LEAN-GREEN) ⇒ on this leaf
  only $4 \mid y$, i.e. $y \equiv 0 \pmod{12}$, survives.
- [x] All $y \le 2000$ closed (LEAN-GREEN; frontier files
  `h2_frontier_62_to_2000_rq*.lean`).
- [x] Spectral tail: adapter `h2_spectral_adapter.lean` (2,743 lines)
  compile-checked clean, zero warnings, axiom-clean
  (propext/Classical.choice/Quot.sound). All ten `AdapterInputs` fields
  discharged (active/inactive/light local classes, archimedean, envelope,
  prime-sum lower bound). Result: $t \le 22$ for $y > 2000$,
  $t \le 21$ for $\log y \ge 8.2$, conditional only on
  `hg : Global Shape.Local` (openai/math @ `d8a83e95f278`).
- [x] Import minimization across repo files (20-agent swarm; serialized
  re-checks pending).
- [x] Branch pruned to leaf-relevant files; README with exact statement,
  theory, formulas.

## In progress

- [ ] `hg` discharge: serialized 798-module closure build of openai/math
  (3-wide by dependency level, Jason-approved), then `hg_proved` and
  unconditional $t \le 22$ / $t \le 21$.
- [ ] Serialized checks of import-minimized files, dependencies first.
- [ ] Bridge: repunit equation + preloaded hypotheses ⇒ adapter `Sol`
  slice ($y \equiv 0 \pmod{12}$, $y > 2000$, $t \ge 6$), and glue back to
  `H1` conclusion.

## Remaining finite curves (branch A, $t \in \{6,\dots,22\}$)

- [ ] $t = 22$: finite range $2000 < y \lesssim 3010$ — cheapest first
  (sieve/certificates over ~84 bases $y \equiv 0 \pmod{12}$).
- [ ] $t = 6$: finish Selmer + Exact-3 pipeline (`ct_*.lean`,
  `h2_n6_chabauty.lean`) — validates method for higher genus.
- [ ] Prime $t \in \{7,11,13,17,19\}$: rank/Selmer reconnaissance per curve
  $C_t$ (genus $t-1$) before committing to Chabauty; odd-$p$ Chabauty +
  Mordell–Weil sieve fallback.
- [ ] Composite $t \in \{8,9,10,12,14,15,16,18,20,21\}$: cyclotomic cuts +
  Eisenstein-norm Thue before Selmer (no pullback to lower curves).
- [ ] Zone 3 $t \in \{3,4,5\}$: Coleman/Chabauty conditional closures —
  discharge or replace.
- [ ] Pronic BHV conditionality ($\ell \ge 15$) decision: prove, cite, or
  route around.

## Assembly / submission

- [ ] Single-file submission shape assessed: spectral tail cannot embed
  (adapter + 798-module closure; submission pin Lean v4.33.1 vs 4.34.1).
  Options: reduction into 2–4 hypotheses (tail / branch A curves /
  branch B curves / small-base closure) or wait for full closure.
  Jason approval required before any lease/submission/desk note.
- [ ] Credits in any submission: @JasonSandoz, Gemini (Google) Neon High
  (theorem guidance), OpenAI + Tariolle for spectral material,
  @rickmanelius for reduction R1.

## Risks / notes

- Composite-$t$ curves do not pull back; budget per-curve work.
- Cyclotomic rank prior $\tau(2t-1)-1$ is conjectural and wrong at $t=6$;
  reconnaissance first.
- Adapter uses `nlinarith` 5× vs repo "zero nlinarith" LEAN-GREEN claim —
  replace or scope the claim.
- No commits/pushes/submissions without Jason's go-ahead; Lean checks
  serialized (upstream closure modules up to 3-wide).
