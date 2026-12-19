# Plan — R1.H2 (even length)

Status: **open, main effort.** Base commit `792abeb`. Desk notation
$x^2+x+1 = R_{2t}(y)$, $y$ small base. See `README.md` for the exact
statement, theory, and formulas.

## Done (in this branch, LEAN-GREEN per repo logs)

- [x] Reduction structure: R1.H2.R1 leaves ($y\equiv0\pmod6$;
      $y\equiv2\pmod{18}$, $t\equiv1\pmod6$, divisors of $t$ all
      $\equiv1\pmod6$) and R1.H2.R2 ($t=2$ proved) in `lab/tree/`.
- [x] $t=2$ closed (conductor-19 descent, `h2_r2_h1.lean`).
- [x] Odd $y$, $y\equiv4\pmod6$, prime powers, square $y$ killed
      (`h2_free_kills.lean`).
- [x] **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- [x] **All $y \le 2000$** (`h2_frontier_62_to_2000_rq.lean`, Track B
      certificates, pronic/square remainder).
- [x] Richaud–Degert, small-unit ladders, conductor descent,
      Eisenstein inert locks, half-period Nagell, Track B closed
      families (`h2_trackB_*`, `h2_eisenstein_*`, `h2_*nagell*`, …).
- [x] Pronic $y=k(k+1)$ all $k$ — **conditional on BHV** ($\ell\ge15$,
      labelled `BHVOddLehmerHyp`).

## Done but uncommitted / in progress (main clone working tree)

- [x] Spectral-tail adapter `h2_spectral_adapter.lean`: 2,743 lines,
      compile-checked clean, zero warnings, axiom-clean, minimal
      imports; all 10 `AdapterInputs` obligations discharged
      (active/inactive/light local classes at $q=7/4$, Archimedean
      bound, prime-sum lower bound, final assembly).
      Result: $t \le 22$ on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$;
      $t \le 21$ given $\log y \ge 8.2$ — conditional **only** on
      `hg : Global Shape.Local`.
- [ ] `hg` discharge: 798-module OpenAI closure (791 to build) from
      `openai/math` @ `d8a83e95f278`, building 3-wide by dependency
      level; then `hg_proved := global_of_spectral
      @Spectral.inequality localBridge` and unconditional $t\le22/21$.
      Keep `hg` in a companion file so the adapter check stays fast.
- [ ] Import minimization: all 109 repo Lean files narrowed from
      wholesale `import Mathlib`/`Mathlib.Tactic` to needed modules
      (20-agent swarm, uncommitted); serialized checks pending,
      dependencies first. Rule: minimal imports only.
- [ ] Commit adapter + import work to this branch once checks pass;
      update adapter header status; add `h2_spectral_check.sh` + pin
      record (Lean 4.34.1, Mathlib `d13f23b7`).
- [ ] Bridge file: repunit equation → adapter `Sol`, $y\bmod12=4$
      exclusion, $t\in\{7,13,19\}$ on $y\equiv8\pmod{12}$; re-carve
      `h2_zone_carve.lean` around $t\le22$.

## Remaining finite landscape (after tail lands)

Branch A $y\equiv0\pmod{12}$: $t\in\{6,\dots,22\}$, $t=22$ only
$2000<y\lesssim3010$. Branch B $y\equiv8\pmod{12}$ (in fact
$y\equiv20\pmod{36}$): $t\in\{7,13,19\}$. Each curve
$C_t: x^2+x+1=R_{2t}(y)$, genus $t-1$; composite $t$ does not pull back.

Order of attack (cheapest first):

1. [ ] $t=22$: finite range, ~84 bases — sieve/certificate closure.
2. [ ] $t=6$: finish 2-Selmer + Exact-3 pipeline (`h2_n6_chabauty.lean`,
       `ct_*`); validates Chabauty machinery. Note $\dim$ Selmer $=g-2$
       may need Sha[2]/4-descent.
3. [ ] Prime curves $t\in\{7,13,19\}$ (both branches) and
       $\{11,17\}$ (branch A): rank/Selmer reconnaissance
       (Magma/Sage/PARI) before committing to Chabauty at $p=2$;
       rank < genus is the hope, odd-$p$ Chabauty + MW sieve fallback.
4. [ ] Composite $t\in\{8,9,10,12,14,15,16,18,20,21\}$: quotient
       curves + cyclotomic-factor divisibility + Eisenstein-norm Thue
       before Selmer.
5. [ ] Zone 3 $t\in\{3,4,5\}$: discharge labelled Selmer/Coleman
       hypotheses (Chabauty–Coleman gap).
6. [ ] BHV decision: formalize, circumvent per-curve, or keep labelled.
7. [ ] Final assembly: zone carve + tail + finite curves →
       `OMA.solution`; credits Gemini Neon High, OpenAI, Tariolle.
       Note single-file submission embedding of the spectral tail is
       infeasible as-is (798 modules, Lean 4.33.1 pin) — a reduction
       submission (R1.H2.R2-style, 4 leaves: tail / branch A /
       branch B / small-odd closure) is the realistic route; needs
       Jason's approval before any lease/submission/desk note.

## Explicitly not investing in

- Zone 4 effective-abc: moot once $t\le22$ lands.
- Bounded search alone: insufficient (desk dead end).

## Conventions

- Minimal imports; serialized Lean checks (one at a time; upstream
  closure 3-wide only).
- No `sorry`/`axiom`/`native_decide`; conditionality as labelled
  hypothesis structures.
- Nothing pushed/submitted without Jason's approval.

## Overnight 2026-12-19
hg discharged + t=22 eliminated (both kernel-checked, axiom-clean). Next: check_queue serialized; closed_small_52 v2 fix (decide OOM); BHV repair check after dep oleans; C6 Selmer local conditions (PARI, h_K=1 certified); C7 field h=1 certified, Selmer dim go/no-go.
