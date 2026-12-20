# plan.md / README.md sync sheet — 2026-12-19 13:05 PST

Apply after STATUS 11:52 update + subsequent results. Old blocks
verbatim from current plan.md/README.md (post-11:30 sync).
Do-not-write: "t=20/21 closed" without "modulo assembly wiring";
"C7 Selmer s=1"; "C13/C19 Coleman done" (per-t row empirical).

## plan.md replacements

### P1 landscape
Old:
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
New:
```markdown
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
```

### P2 Wall 1
Old:
```markdown
1. [ ] Wall 1 matrices: `bnfcertify` C13 running under
       `timeout 3600` (expires ~11:52 PST; expiry then forces an
       explicit quotient-vs-longer-rerun decision) → C7 Selmer
       export + verifier (exporters written, σ-patched,
       parse-fixed; **no matrix computed on a real curve yet**;
       general exporter validated on $t=3$ toy only) → C13
       export (269 audit in-script) → C19 quotient certify/export.
```
New:
```markdown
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
```

### P3 Coleman
Old:
```markdown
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
```
New:
```markdown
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
```

### P4 Branch A field data
Old:
```markdown
       Field data $t=6..21$ complete except $t=20$ disc cofactor
       C70 unsplit (ECM gate; $S$ not yet writable) and symbolic
       $c_3$ for $3\mid t\in\{6,15,18,21\}$. Marginal
```
New:
```markdown
       Field data $t=6..19$; $t=20/21$ bypassed by height+sweep
       (C70/deg-41 parked). Symbolic $c_3$ for
       $3\mid t\in\{6,15,18\}$. $t=18$ now worst Branch A curve
       ($F(18)<0$, no height bound). Marginal
```

## README.md replacements

### R1 checked list
Old:
```markdown
- Coleman/Selmer certificate bridges checked EXIT:0 ($p=2,3,5$
  + Branch A two-disk $p=3$; labelled C1–C3 fields, **no Coleman
  or Selmer data instantiated yet**). C7 $h_K=1$ certified
  unconditional (PARI `bnfcertify=1`); C13/C19 class groups
  trivial only GRH-conditionally. Selmer exporters are written
  and toy-validated ($t=3$ only); no matrix on a real curve yet.
```
New:
```markdown
- Coleman/Selmer certificate bridges checked EXIT:0 ($p=2,3,5$
  + Branch A two-disk $p=3$; labelled C1–C3 fields, **no Coleman
  or Selmer data instantiated yet**). C7 $h_K=1$ certified
  unconditional; C13 full certify timed out (3600s,
  GRH-conditional), C19 GRH-conditional. C7 Selmer export
  attempted, failed on beta span / nfhilbert cost; fast
  idealstar-coordinate design ready. No matrix yet.
- Branch A $t=20,21$: height bounds checked (constant 202/100,
  $y<1800000$ / $y<12800$) + finite sweep certificate EXIT:0
  (`h2_t20_t21_finite.lean`); closed modulo assembly wiring.
  Valuation-kill ($x\equiv4\pmod9$ filter) EXIT:0.
```

### R2 open remainder
Old:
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
New:
```markdown
Open remainder: branch A $y\equiv0\pmod{12}$, $t\in\{6,\dots,19\}$
($t=20,21$ height+sweep checked, wiring owed; zero-slack
Selmer ker main risk, $t=18$ worst); branch B
$y\equiv20\pmod{36}$, $t\in\{7,13,19\}$ (C7 Coleman S-centred
gate $A(2)\not\equiv0\pmod3$ conditional on Selmer s=1;
C13/C19 per-t row empirical); small-$t$ $t\in\{3,4,5\}$;
pronic orientation bridge; assembly wiring. Uncommitted until
both walls finished. **R1.H2 is not closed.**
```

## Post-apply verification
grep C70 plan.md README.md → only parked mentions;
grep "subdisk refinement in" → 0; grep 1800000 → plan+README.

## Friction footer
- Trouble: plan/README stale within ~90 min of 11:30 sync
  (certify expiry, Coleman resolution, t20/21 closure, Selmer
  failure all landed same morning); STATUS appends stacking
  unapplied sheets.
- Rule: result-bearing turns update STATUS same turn and queue
  plan/README sync sheet naming sync point; sheets state
  do-not-write list; estimates marked stale when inputs change.
- Expected effect: docs never contradict checked logs.
