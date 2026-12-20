# plan.md / README.md update sheet — 2026-12-19 11:30 PST

Exact text for main agent to apply to `plan.md` and `README.md`
only. Nothing here is applied yet. `STATUS.md` is the single
source of truth and already carries Swarm 4–8 (~11:07–11:26 PST);
this sheet only brings plan/README into agreement with it, plus
the 11:27–11:30 Coleman lead-gate result
(`drafts/coleman_ramified_disk_route.md`, light Sage probe,
HEURISTIC until exported with provenance/guard precision).
Claim discipline: CHECKED only with named EXIT:0 log; scripts
written ≠ run; toy run ≠ real-curve run; GRH-conditional stays
labelled; H2 OPEN; everything uncommitted until both walls
finished (Jason decision 2026-12-19). No Magma licence
(Jason, 2026-12-19) — delete Magma from every route below.

Apply §1 (plan.md) then §2 (README.md), then §3 verification.
If any Old block does not match verbatim, stop and re-anchor;
do not fuzzy-apply.

---

## 1. plan.md replacements (exact old → new)

### 1a. Pronic bullet is false as stated (lines 24–25)

Old:
```markdown
- [x] Pronic $y=k(k+1)$ all $k$ — **conditional on BHV** ($\ell\ge15$,
      labelled `BHVOddLehmerHyp`).
```
New:
```markdown
- [ ] Pronic $y=k(k+1)$: `BHVOddLehmerHyp` as quantified is
      **FALSE** ($Q=0$ counterexample; $Q\ne0$ repair designed,
      not applied). Pronic19 needs no BHV: non-Wieferich
      $p\mid 2k+1$ kill is formalized at sequence level; the
      orientation bridge to `pronic_large_t` is the missing
      piece (134 patterns classified, u-order kills need a new
      Lean lemma). See STATUS.md Swarm 4–8.
```

### 1b. Bridge wiring item (lines 40–42)

Old:
```markdown
- [ ] Wire checked pieces into bridge dispatch: discharge
      `closed_small`, remove $t=22$ from `curve_A`, close the 19
      `closed_small_52` pronic bases against $t\le22$.
```
New:
```markdown
- [ ] Wire checked pieces into bridge dispatch per
      `drafts/assembly_wiring_patch.md` (designed, not applied):
      delete undischargable `closed_small`, add
      `closed_small_assembly` + labelled `pronic_large_t`,
      `curve_A`/`curve_B_small` $t\le21$, $t=22$ $y\le4096$
      extension (checked EXIT:0, not yet folded in) + log split
      inline. Assembly coverage verified 970/970. Hensel rename
      + `h2_check.sh` extension patches designed, not applied;
      they block checking the pronic general-$k$ bridge.
```

### 1c. Remaining landscape intro (lines 52–55)

Old:
```markdown
Branch A $y\equiv0\pmod{12}$: $t\in\{6,\dots,21\}$ ($t=22$
eliminated in $2000<y\le3640$, `h2_t22_finite.lean`). Branch B $y\equiv8\pmod{12}$ (in fact
$y\equiv20\pmod{36}$): $t\in\{7,13,19\}$. Each curve
$C_t: x^2+x+1=R_{2t}(y)$, genus $t-1$; composite $t$ does not pull back.
```
New:
```markdown
Branch A $y\equiv0\pmod{12}$: $t\in\{6,\dots,21\}$ ($t=22$
eliminated standalone, finite range now checked to $y\le4096$,
not yet wired). Branch B $y\equiv20\pmod{36}$:
$t\in\{7,13,19\}$. Small-$t$ $t\in\{3,4,5\}$ separate. Each curve
$C_t: x^2+x+1=R_{2t}(y)$, genus $t-1$; composite $t$ does not
pull back. Hardest remaining (STATUS.md): Selmer
$\ker\le t-3$ at zero-slack Branch A curves (unit bound $t-2$)
+ Coleman lead gates. Estimate ~45% to complete unconditional
H2 in repo, ~28% to LTS-submittable (judgement, not measured).
```

### 1d. Order of attack (lines 59–85, whole block)

Old:
```markdown
1. [x] $t=22$ eliminated (`h2_t22_finite.lean`); wire into bridge `curve_A`.
1b. [ ] Import external Selmer/class data for C7/C13/C19 (not in repo
       at `1c3418e`): disc factorisation, integral basis, units,
       fake-Selmer matrices, ker psi bound. Exact-3 needs only
       dim ker psi at most 7 (C13) / 10 (C19) if brief fake dims hold.
       C13 first (no spectral height bound).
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
       submission (an R3 reduction, R1/R2 already exist, 4 leaves:
       tail / branch A / branch B / small closure) is the realistic
       route; needs
       Jason's approval before any lease/submission/desk note.
```
New:
```markdown
Serial CAS queue (`drafts/cas_queue_plan.md`), one heavy CAS job
at a time; Lean checks serialized, main agent only.

1. [ ] Wall 1 matrices: `bnfcertify` C13 running under
       `timeout 3600` (expires ~11:52 PST; expiry then forces an
       explicit quotient-vs-longer-rerun decision) → C7 Selmer
       export + verifier (exporters written, σ-patched,
       parse-fixed; **no matrix computed on a real curve yet**;
       general exporter validated on $t=3$ toy only) → C13
       export (269 audit in-script) → C19 quotient certify/export.
       C7 $h_K=1$ CERTIFIED unconditional; C13/C19 class group
       trivial GRH-CONDITIONAL until certified. Stoll σ cond1
       (ker $\sigma\subseteq\langle d_0\rangle$) is read off the
       same exports; parity cuts generator search (C13: one
       extra class forces rank 3). No Magma: Stoll + parity +
       Mumford sieve is the generator route.
2. [ ] Wall 2 Coleman data: bridges checked EXIT:0 at $p=2,3,5$
       + Branch A two-disk $p=3$ (labelled C1–C3, no data).
       Sage 10.10 working (scaled monic model, `change_ring(Qp)`).
       C7 $p=3$ lead gate $v_3(c_0)=0$ **FAILS at $P^*$**
       (primitive rows $v_3(c_0)\in\{1,2\}$; ramified-residue
       disk, integral via $Q_3$-rational Weierstrass point;
       light probe, HEURISTIC). Continuation is subdisk
       refinement: $x\equiv1,7\pmod9$ excluded, $x\equiv4\pmod9$
       survives; valuation table then forces $y\equiv2\pmod{81}$
       on that subdisk, i.e. $y\equiv164\pmod{324}$ against
       $y\equiv20\pmod{36}$ — mod 243/729 split + dominance
       gate next. Do not export a unit-$c_0$ claim for C7.
       (User-suggested $p=7$ alternative / dominance shift:
       audit before use, not yet in STATUS.md.)
3. [ ] Branch A $t=8$ pilot first (zero-slack ker gate), then
       $3\nmid t$ by size ($p=3$ two rational-centre disks),
       $3\mid t$ at $p=5$ multi-disk ($t=12$ Exact-3-shaped).
       Field data $t=6..21$ complete except $t=20$ disc cofactor
       C70 unsplit (ECM gate; $S$ not yet writable) and symbolic
       $c_3$ for $3\mid t\in\{6,15,18,21\}$. Marginal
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
```

### 1e. Not-investing list (lines 92–94)

Old:
```markdown
- Wall 1 vanishing ker psi = 0 as sole target: weaker ker bound
  with Exact-3 slack first (see order item 1b).
- Bounded search alone: insufficient (desk dead end).
```
New:
```markdown
- Wall 1 vanishing ker psi = 0 as sole target: weaker ker bound
  with Exact-3 slack first; Stoll consumes fake Selmer directly.
- BHV formalization / BHV-labelled pronic route: hypothesis
  false as quantified, pronic19 circumvented at sequence level.
- Magma-dependent routes: no licence (Jason, 2026-12-19).
- Bounded search alone: insufficient (desk dead end).
```

### 1f. Overnight history (lines 104–108)

Old:
```markdown
## Overnight 2026-12-19 (history)
hg discharged + t=22 eliminated + closed_small_52 checked + BHV
repair checked (logs in STATUS.md). C6/C7 Selmer and h_K=1 claims
from that night have no evidence path in-repo and must not stand
without one; live next steps are in the order of attack above.
```
New:
```markdown
## Overnight 2026-12-19 (history)
hg discharged + t=22 eliminated + closed_small_52 checked (logs
in STATUS.md). The overnight "BHV repair" did not repair the
$Q=0$ hole (see §1a); overnight C6/C7 Selmer claims had no
evidence path in-repo — superseded by the certified C7
$h_K=1$ and the written-not-run exporters in STATUS.md Swarm
4–8. Live next steps are in the order of attack above.
```

---

## 2. README.md replacements (exact old → new)

### 2a. Closed/checked list (lines 106–119)

Old:
```markdown
- **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean` +
  Track B/pronic/square files — not yet assembled into one dispatch
  theorem; still a labelled `closed_small` bridge field).
- Spectral tail $t\le22$, $t\le21$ once $\log y\ge8.2$, unconditional
  on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$
  (`h2_spectral_hg_full.lean`, `hg_proved`, `h2_spectral_hg_check.log`).
- Branch-A $t=22$ finite range (`h2_t22_finite.lean`).
- `closed_small_52`: 33 bases killed, 19 pronic bases reduced to
  $t\equiv1\pmod{2520}$, not yet closed against $t\le22$.
- Odd $y$, $y \equiv 4 \pmod 6$, prime powers, square $y$,
  Richaud–Degert and small-unit families, most of $3y+1 = m^2$.
- Pronic $y = k(k+1)$ all $k$, **conditional on BHV** for $\ell \ge 15$
  (labelled hypothesis, published but unformalized).
```
New:
```markdown
- **All $y \equiv 2 \pmod 4$, all $t$** (`h2_y_mod4_eq2_kill.lean`).
- $y \le 2000$ frontier pieces (`h2_frontier_62_to_2000_rq.lean` +
  Track B/pronic/square files; assembly coverage verified
  970/970, wiring patch designed not applied — the old
  `closed_small` bridge field cannot discharge as stated and is
  to be replaced by `closed_small_assembly` + labelled
  `pronic_large_t`).
- Spectral tail $t\le22$, $t\le21$ once $\log y\ge8.2$, unconditional
  on $4\mid y$, $y>2000$, $y\bmod12\in\{0,8\}$, $t\ge6$
  (`h2_spectral_hg_full.lean`, `hg_proved`, `h2_spectral_hg_check.log`).
- Branch-A $t=22$ finite range, now checked to $y\le4096$
  (`h2_t22_finite.lean`, `h2_t22_y4096_ext.lean`; not yet wired
  into bridge dispatch).
- `closed_small_52`: 33 bases killed, 19 pronic bases reduced to
  $t\equiv1\pmod{2520}$, not yet closed against $t\le22$.
- Odd $y$, $y \equiv 4 \pmod 6$, prime powers, square $y$,
  Richaud–Degert and small-unit families, most of $3y+1 = m^2$.
- Coleman/Selmer certificate bridges checked EXIT:0 ($p=2,3,5$
  + Branch A two-disk $p=3$; labelled C1–C3 fields, **no Coleman
  or Selmer data instantiated yet**). C7 $h_K=1$ certified
  unconditional (PARI `bnfcertify=1`); C13/C19 class groups
  trivial only GRH-conditionally. Selmer exporters are written
  and toy-validated ($t=3$ only); no matrix on a real curve yet.
- Pronic $y = k(k+1)$: the BHV hypothesis as quantified is
  **false** ($Q=0$ counterexample) and is not relied on;
  pronic19 has an unconditional non-Wieferich sequence-level
  kill, with the orientation bridge to the assembly still open.
```

### 2b. Open remainder (lines 121–124)

Old:
```markdown
Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,21\}$;
branch B $y\equiv8\pmod{12}$ (in fact $y\equiv20\pmod{36}$),
$t\in\{7,13,19\}$; Zone 3 $t\in\{3,4,5\}$ conditional; assembly
wiring of checked pieces. **R1.H2 is not closed.**
```
New:
```markdown
Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,21\}$
(zero-slack Selmer ker is the main risk); branch B
$y\equiv20\pmod{36}$, $t\in\{7,13,19\}$ (C7 $p=3$ Coleman lead
gate fails at the endgame centre; subdisk refinement in
progress); small-$t$ $t\in\{3,4,5\}$; pronic orientation bridge;
assembly wiring of checked pieces. Everything current is
uncommitted until both walls (Selmer data, Coleman bridge data)
are finished. **R1.H2 is not closed.**
```

### 2c. Remaining landscape (lines 144–147)

Old:
```markdown
Remaining finite landscape: branch A $t\in\{6,\dots,21\}$ ($t=22$
eliminated standalone, not yet wired into bridge dispatch); branch B
$t\in\{7,13,19\}$; Zone 3 $t\in\{3,4,5\}$ conditional. Composite
$t$ does not pull back to lower curves. See `plan.md`, `STATUS.md`.
```
New:
```markdown
Remaining finite landscape: branch A $t\in\{6,\dots,21\}$ ($t=22$
eliminated standalone to $y\le4096$, not yet wired into bridge
dispatch); branch B $t\in\{7,13,19\}$; small-$t$ $t\in\{3,4,5\}$.
Composite $t$ does not pull back to lower curves. See
`plan.md`, `STATUS.md`.
```

No other README sections need changes at 11:30: exact statement,
theory/formulas, layout and conventions are still accurate
(`hensel_split_full.lean` in Layout stays until the rename patch
is actually applied — do not pre-rename in docs).

---

## 3. Post-apply verification (main agent)

1. `grep -n "conditional on BHV\|Magma\|Zone 3" plan.md README.md`
   must return nothing (history wording in §1f contains neither
   phrase; if it does, the replacement was not applied cleanly).
2. `grep -n "FALSE\|GRH-CONDITIONAL\|no matrix\|not closed\|uncommitted" plan.md README.md`
   must hit in both files.
3. Cross-check every number against STATUS.md Swarm 4–8 +
   `drafts/coleman_ramified_disk_route.md` §0/§4: 970/970,
   $y\le4096$, 134 patterns, $v_3(c_0)\in\{1,2\}$,
   $x\equiv4\pmod9$, $y\equiv164\pmod{324}$, ~45%/~28%.
   The $y\equiv164\pmod{324}$ step is elementary CRT from the
   valuation table ($y\equiv2\pmod{81}$ surviving class against
   $y\equiv20\pmod{36}$); if STATUS.md has not recorded it by
   apply time, add it there first — plan/README never lead STATUS.
4. Update STATUS.md same turn: plan/README synced 11:30 sheet,
   lead-gate failure + subdisk state (STATUS Swarm 4–8 still
   says "neither passed nor failed" — stale since 11:27).
5. Nothing committed/pushed/submitted (Jason decision stands).

## 4. Do-not-write list

- No Selmer dimension, ker value or cond1 outcome for any real
  curve (exporters not run; $t=3$ toy only).
- No unconditional $h_K=1$ for C13/C19; no `bnfcertify` result
  before its log lands (timeout expiry ~11:52 PST is not a result).
- No Coleman lead-gate pass anywhere; C7 $v_3(c_0)=0$ explicitly
  failed at $P^*$; subdisk/dominance/$p=7$ continuations are
  designs or unaudited suggestions until probed and logged.
- No pronic/assembly/BHV closure: `pronic_large_t` labelled,
  BHV false as quantified, orientation u-order Lean lemma absent.
- No Branch A/small-$t$ class, Selmer or Coleman data (none computed).
- No Magma route, no commit/push/submission, no % estimate
  without the "judgement, not measured" label.

## Friction footer

- Slowed by: STATUS.md Swarm 4–8 already stale on the lead gate
  ("neither passed nor failed" vs 11:27 failure + subdisk), so
  this sheet had to source §1d item 2 from the ramified-disk
  draft + 11:30 valuation check instead of STATUS alone;
  plan/README still carried pre-audit BHV/Magma/Zone-3 wording
  in five places.
- Guessed: that main agent wants exact old→new blocks (matching
  `drafts/status_apply_1126.md` format) rather than direct edits —
  brief said edit only this file, so plan/README themselves are
  untouched; $y\equiv164\pmod{324}$ CRT step recorded here
  before STATUS, flagged in §3.3 for STATUS-first recording.
- Rule that would help: every gate result (pass/fail/blocked)
  updates STATUS.md same turn, and plan/README sync sheets name
  the last STATUS section they sync to — a sync sheet should
  never have to outrun its source of truth.
