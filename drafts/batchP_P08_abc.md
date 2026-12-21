# Batch P P08 — Explicit abc / Vojta / Bombieri–Lang: one-page bound audit

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0. All external claims are **leads**.
Sources: `drafts/swarm97_theories_batch_p.md:68` (P08 row);
`drafts/theories/t17.md:154-167` (M17.2), `t18.md:184-195` (MS18.6),
`t25.md:89-110` (M2); P00 template `drafts/batchP_P00_comparator.md`;
in-tree bridge `h2_abc_reduction.lean` + `h2_abc_reduction_check1.log`.

## Verdict

Kill criterion, verbatim (P08 row): "Kill direct route if derived
log y bound >10^6 (expected); kill entirely if constants ineffective
or statement audit fails."

**Verdict: KILL direct route** (bound exceeds 10^6 by five tower
levels, below). **Import as a whole: BLOCKED, library-mining only** —
statement audit cannot pass on in-tree evidence (Field audit below),
so no PASS is claimable; constants in the lead statement are explicit
in form but unusable in size, and proof effectivity is unverified.

## Bound derivation (lead statement, t = 17, 18, 19)

Lead (t25 M2; transcribed in-tree as a *hypothesis*, not an import):
for ε>0, N = 1+⌈1/ε⌉, coprime a+b=c,
`c ≤ max(tow_6(10^15·N), rad(abc)^(1+ε))`, tow_0(A)=A,
tow_{j+1}(A)=2^{tow_j(A)} (`h2_abc_reduction.lean:41-54`).

The reduction is already in-tree and checked *conditionally*: Pell
triple a=(y−1)(2x+1)², b=3y+1, c=4y^{2t} from x²+x+1=R_{2t}(y)
(`:111-139`), rad(abc) ≤ (y−1)(2x+1)(3y+1)y (`:141-171`), and at
ε=1/4 (N=5) the rad branch contradicts itself for even y≥8, t≥5,
leaving (`:178-241`, axioms std-only per check log):

  4·y^{2t} ≤ tow_6(5·10^15),   i.e.   ln y ≤ (ln2 · tow_5(5·10^15) − ln4)/(2t).

| t | derived ln y bound (ε=1/4) | vs kill line 10^6 |
|---|---|---|
| 17 | ≈ tow_5(5·10^15)·ln2/34 | exceeds by ~5 tower levels |
| 18 | ≈ tow_5(5·10^15)·ln2/36 | same |
| 19 | ≈ tow_5(5·10^15)·ln2/38 | same |

No ε tuning rescues it. Rad quality: c≍y^{2t}, rad≲y^{t+5/2}, so the
rad branch self-contradicts for ε<(t−5/2)/(t+5/2) ≈ 0.74/0.76/0.77
at t=17/18/19; best admissible N is 3 (ε∈(1/2,0.74)), giving
tow_6(3·10^15) — same tower. Smaller ε only enlarges N. Inverting
the kill line: ln y≤10^6 needs max-term ≤4e^{2t·10^6} (≈e^{3.4·10^7}
at t=17); even tow_1(5·10^15) alone gives ln y ≲ 10^14, and a
height-1 tower would need argument ≤4.9·10^7 vs lead 5·10^15.
The route is ~5 tower levels and ~8 orders of magnitude from a
sweepable bound; the finite check it leaves is not a check.
Coverage gap on top: in-tree bridge needs **even** y (`:179`);
odd y is not covered by this artefact.

## Effectiveness + statement audit (per P00)

- Fields 1–3 (identity/quantifiers/non-vacuity): the only statement
  text in-tree is our own transcription `EffectiveABCReal`
  (`h2_abc_reduction.lean:49-54`) — a hypothesis we defined, with
  local `rad`/`tow` (`:36-45`). No external challenge file, so
  identity vs the claimed theorem is **BLOCKED fetch-needed:
  family-383 abc challenge statement file + commit hash**.
  Vojta / Bombieri–Lang: no statement text in-tree at all —
  **BLOCKED fetch-needed: exact Vojta and Bombieri–Lang challenge
  statements**; no effective bound shape is evidenced, so MS18.6's
  "bound t or y directly" is untestable here, not alive.
- Field 2 constants: explicit in form (10^15·N, height 6) — effective
  as a *statement*, worthless as a *bound* (above). Whether the
  claimed proof's constants are computable/primitive-recursive
  (t17 M17.2) is a lead; t17:42-45 records abc replay status weaker
  than ERH, unaudited, manuscripts `unchecked`.
- Fields 4–8 (axioms/pin/licence/closure/comparator): all
  **BLOCKED fetch-needed: family-383 solution closure, comparator
  run record, licence file, toolchain/Mathlib pin files**.
  In-tree conditional bridge axioms are std-only (check log) — that
  evidences our reduction, not the import.
- Field 9: clause 1 (log y > 10^6) **triggered**; clause 2
  (ineffective/audit-fail) audit **BLOCKED**, hence no PASS.

## Ceiling / venue

**BYPASS-shaped, ceiling unreachable; realistic value library-mining
only** (P08 row). In-repo: even a perfect import leaves a tow_6
finite box — closes nothing, pays no delta; residual value is
t25 M2(b) (shared ATG/adelic machinery with ERH) and the already-landed
conditional bridge as a hypothesis-isolated leaf. LTS: 0 direct —
external closure, no single-file extractability evidenced.
Do not staff a fetch for P08's own sake; if family-383 artefacts
arrive via P01/ERH work, re-audit mining value then.

RESULT batchP_P08=0 verdict=KILL delta_paid=0

Friction footer: the one-page derivation was mostly already done
in-tree (`h2_abc_reduction.lean`, conditional, checked) but no
theory file or queue row pointed at it — t17/t18/t25 all price abc
as if no bridge existed, and its even-y restriction is invisible
from the queue. Rule: queue rows naming an external theorem must
grep the tree for an existing hypothesis-bridge (`Effective*` defs)
and cite it in the row scope before dispatch. Second friction:
"kill entirely if statement audit fails" vs P00's BLOCKED-is-not-FAIL
— resolved here as KILL-direct + BLOCKED-import; rule: rows should
pre-register which verdict a BLOCKED audit maps to.
