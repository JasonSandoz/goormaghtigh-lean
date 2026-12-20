# Plan — R1.H2 (even length)

Status: **open, main effort.** Head `1c3418e` (2026-12-19) plus
uncommitted swarm work in STATUS.md. Current state: `STATUS.md`;
rules: `agents.md`; obligations: `OBLIGATIONS.md`. Desk notation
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
- [x] $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean`,
      Track B certificates, pronic/square remainder) — assembly into
      one dispatch theorem still owed (bridge `closed_small`).
- [x] Richaud–Degert, small-unit ladders, conductor descent,
      Eisenstein inert locks, half-period Nagell, Track B closed
      families (`h2_trackB_*`, `h2_eisenstein_*`, `h2_*nagell*`, …).
- [ ] Pronic $y=k(k+1)$: `BHVOddLehmerHyp` as quantified is
      **FALSE** ($Q=0$ counterexample; $Q\ne0$ repair designed,
      not applied). Pronic19 needs no BHV: non-Wieferich
      $p\mid 2k+1$ kill is formalized at sequence level; the
      orientation bridge to `pronic_large_t` is the missing
      piece (134 patterns classified, u-order kills need a new
      Lean lemma). See STATUS.md Swarm 4–8.

## Spectral tail / bridge (landed at 523a568 + 1c3418e)

- [x] Adapter + all 10 `AdapterInputs` discharged; `hg` proved
      (`h2_spectral_hg_full.lean`), unconditional $t\le22/21$,
      log `h2_spectral_hg_check.log`. Four spectral copies exist;
      de-duplicate or name one canonical.
- [x] Import minimization committed (`523a568`).
- [x] Bridge dispatch written, checked modulo labelled
      `BridgeInputs` (`h2_spectral_bridge_full.lean`).
- [x] Branch-A $t=22$ eliminated standalone (`h2_t22_finite.lean`).
- [x] C19 height corollary $\log y<36$ at $t=19$: checked EXIT:0 in
      adapter/v2/bridge_full 2026-12-19 (hg_full copy unchecked,
      798-module closure).
- [ ] Wire checked pieces into bridge dispatch per
      `drafts/assembly_wiring_patch.md` (designed, not applied):
      delete undischargable `closed_small`, add
      `closed_small_assembly` + labelled `pronic_large_t`,
      `curve_A`/`curve_B_small` $t\le21$, $t=22$ $y\le4096$
      extension (checked EXIT:0, not yet folded in) + log split
      inline. Assembly coverage verified 970/970. Hensel rename
      + `h2_check.sh` extension patches designed, not applied;
      they block checking the pronic general-$k$ bridge.
- [x] Check script `h2_check.sh` + pin record in STATUS.md.
- [ ] Fix stale adapter/hg_full headers at next hg_full check.
- [x] R3 reduction glue checked EXIT:0 (stubbed parent; not at
      submission pin, not submitted):
      H1 tail / H2 branch A / H3 branch B / H4 small. R3 is the last
      reduction slot; Jason approval before any submission.

## Remaining finite landscape (tail landed at 1c3418e)

Branch A $y\equiv0\pmod{12}$: $t\in\{6,\dots,19\}$ plus
$t=20,21$ closed modulo assembly wiring (Branch-A constant
202/100 checked in bridge_full: $t=20\Rightarrow y<1800000$,
$t=21\Rightarrow y<12800$; finite certificate
`h2_t20_t21_finite.lean` EXIT:0, 19/24 survivors, q=41 forcing
2460∣y at t=20 — C70 ECM and degree-41 bnfinit off critical
path, parked not deleted). $t=22$ eliminated standalone.
Branch B $y\equiv20\pmod{36}$: $t\in\{7,13,19\}$.
Small-$t$ $t\in\{3,4,5\}$ separate. $F(t)<0$ for $t\le18$:
no spectral height bound, Selmer/Coleman only route.
Hardest remaining: zero-slack Branch A Selmer ker + fast
local-row computation (nfhilbert bottleneck, see below).
Estimate ~45% unconditional / ~28% LTS (judgement, stale —
re-estimate after C7 Selmer lands).

Order of attack (cheapest first):

Serial CAS queue (`drafts/cas_queue_plan.md`), one heavy CAS job
at a time; Lean checks serialized, main agent only.

1. [ ] Wall 1 matrices: C13 full `bnfcertify` EXIT:124
       (3600s, >1h deg 25; GRH-conditional, quotient certify
       after C13 export, no extension). C7 Selmer export ran
       and FAILED twice: beta span v=2 only 2/6 (valuation
       filter killed infinity-disk family; Patch A candidates),
       then nfhilbert timeout 1800s — per-candidate Hilbert
       symbols rebuild wild-ramified local structure.
       Fast design ready (`drafts/selmer_local_rows_fast.md`,
       `drafts/nfhilbert_speed.md`): idealstar coordinates +
       Gram matrix once per prime, rows by F2 dot product.
       Implement → C7 rerun + verifier → C13 export (269
       audit) → C19 quotient/export. No matrix on a real
       curve yet; s=1 not computed.
       C7 $h_K=1$ CERTIFIED unconditional; C13/C19 class group
       trivial GRH-CONDITIONAL until certified. Stoll σ cond1
       (ker $\sigma\subseteq\langle d_0\rangle$) is read off the
       same exports; parity cuts generator search (C13: one
       extra class forces rank 3). No Magma: Stoll + parity +
       Mumford sieve is the generator route.
2. [ ] Wall 2 Coleman data: bridges checked EXIT:0 at $p=2,3,5$
       + Branch A two-disk $p=3$ (labelled C1–C3, no data).
       Sage 10.10 working (scaled monic model, `change_ring(Qp)`).
       C7 $p=3$ lead gate $v_3(c_0)=0$ fails at $P^*$, but
       S-centred exact valuation resolves it: survivor centres
       $x_0=(3^k-1)/2$ converge 3-adically to $S$, and one
       named primitive row with $A(2)\not\equiv0\pmod3$ forces
       $v_3(F_\alpha(P))=m$ on whole endgame disk — no second
       prime / MW sieve. Gate conditional on Selmer s=1.
       Generalises to C13/C19 in form (Hensel roots verified);
       per-t unit-row existence empirical, D0 log + row export
       owed. Valuation-kill Lean EXIT:0. p=7 audited: fallback
       only (multi-disk, slice evaporates).
3. [ ] Branch A $t=8$ pilot first (zero-slack ker gate), then
       $3\nmid t$ by size ($p=3$ two rational-centre disks),
       $3\mid t$ at $p=5$ multi-disk ($t=12$ Exact-3-shaped).
       Field data $t=6..19$; $t=20/21$ bypassed by height+sweep
       (C70/deg-41 parked). Symbolic $c_3$ for
       $3\mid t\in\{6,15,18\}$. $t=18$ now worst Branch A curve
       ($F(18)<0$, no height bound). Marginal
       $\ker=t-2$ fallback: `drafts/branchA_marginal_ker_fallback.md`.
4. [ ] Small-$t$: $t=3$ genus-2 rank-1 $p=13$ sieve+Coleman;
       $t=4/5$ zero-slack exports ($\ker\le1/\le2$).
5. [ ] Pronic orientation bridge + assembly wiring (§1a/1b
       above); BHV $Q\ne0$ repair only if the labelled route is
       kept at all — pronic19 does not need it.
6. [ ] Final assembly: zone carve + tail + finite curves →
       `OMA.solution`; credits Gemini Neon High, OpenAI, Tariolle.
       Single-file embedding of the spectral tail is infeasible
       as-is (798 modules, Lean 4.33.1 submission pin vs v4.34.1
       here); R3 reduction (last slot, glue checked with stubbed
       parent) is the realistic route. Nothing committed, pushed
       or submitted until both walls are finished or Jason
       instructs otherwise.

## Explicitly not investing in

- Zone 4 effective-abc: moot, $t\le22$ landed at `1c3418e`.
- Full OpenAI Theorem 3.3 formalization for the Pham bypass:
  not feasible single-file; specialized Map-R leaf only (STATUS.md).
- Wall 1 vanishing ker psi = 0 as sole target: weaker ker bound
  with Exact-3 slack first; Stoll consumes fake Selmer directly.
- BHV formalization / BHV-labelled pronic route: hypothesis
  false as quantified, pronic19 circumvented at sequence level.
- Magma-dependent routes: no licence (Jason, 2026-12-19).
- Bounded search alone: insufficient (desk dead end).

## Conventions

- Minimal imports; Lean checks strictly serialized, one at a time,
  main agent only; swarm of 10 for everything else. See `agents.md`.
- No `sorry`/`axiom`/`native_decide`; conditionality as labelled
  hypothesis structures.
- Nothing pushed/submitted without Jason's approval.

## Overnight 2026-12-19 (history)
hg discharged + t=22 eliminated + closed_small_52 checked (logs
in STATUS.md). The overnight "BHV repair" did not repair the
$Q=0$ hole (see §1a); overnight C6/C7 Selmer claims had no
evidence path in-repo — superseded by the certified C7
$h_K=1$ and the written-not-run exporters in STATUS.md Swarm
4–8. Live next steps are in the order of attack above.
