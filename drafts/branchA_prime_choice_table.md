# Branch A Coleman prime-choice table (t = 6..21, distinct curves)

Status: design table only. No Coleman data computed, no lead gate
passed at any Branch A t. Counts below recomputed 2026-12-19 by
direct enumeration mod p (light Python, model `W^2 = f_t(y)`,
`f_t(y) = 4 R_{2t}(y) - 3`, desk points `(y,x)`, `W = 2x+1`);
singular = `f_t(y) = f_t'(y) = 0 mod p` for some y (bad reduction
at p for this model). Shared curves t = 7, 13, 19 are Branch B
curves; closing them closes the Branch A slice too, so they are
not rows here (see Branch B p=3 design; note their endgame disk
is ramified-residue, unlike every Branch A primary below).

## Why the primary prime is forced, not chosen

Branch A slice is `y % 12 = 0`, hence `y % 3 = 0`. At p = 3 the
slice meets only the two known-point disks `(0,0)`, `(0,-1)`
(desk), both rational centres, `c0 = 0`, lead gate `3 ∤ a0`
(a0-unit). `f_t(0) = 1`, so `y = 0` is never a Weierstrass
residue at any odd prime: no ramified-disk endpoint problem of
the Branch B P* type, and no `v_p(1/p)` penalty in the series.
This holds iff p = 3 has good reduction, i.e. iff `3 ∤ t`
(bad reduction at 3 for all `3 | t`: singular residues y = 1, 2
mod 3, recomputed below; those residues are outside the slice,
but BBK hypotheses fail regardless).

For `3 | t`, p = 5 is good reduction for all six curves, but
`y % 12 = 0` imposes no restriction mod 5 (CRT: every residue
mod 5 occurs), so it is genuine multi-disk Chabauty: every
affine F_5 disk needs a gate — a0-unit on known disks
`(0,0)/(0,-1)`, `v_5(c0) = 0` on the rest. Checked Lean bridges:
Branch A two-disk p=3 bridge EXIT:0 and p=5 multi-disk bridge
EXIT:0 (logs in STATUS.md). No p=7/11/13 bridge exists; using a
backup prime costs a bridge adaptation, not just data.

## Table

`#C(F_p)` includes infinity. "Affine disks" = residue disks that
need gates (for p=3, slice-restricted to y=0: 2 disks always;
the full count is shown for reduction sanity only).

| t | genus | 3\|t? | primary | #C(F_p) primary | affine disks to gate | backup | #C(F_p) backup | notes |
|---|-------|-------|---------|-----------------|----------------------|--------|----------------|-------|
| 6  | 5  | yes | 5 | 4 | 3: (0,0),(0,4) known + ramified (1,2), u=x-2 | none good/small; p=2 Exact-3 fallback | — | no backup prime at t=6 (alt-prime draft) |
| 8  | 7  | no  | 3 | 6 | 2 known only | 5 | 5 | pilot curve; p=5 disks y∈{0,1} |
| 9  | 8  | yes | 5 | 7 | 6: 2 known + 4 c0-unit | 11 | 16 | most gates of any 3\|t curve; backup poor |
| 10 | 9  | no  | 3 | 4 | 2 known only | 5 | 3 | backup is Exact-3-shaped at p=5 (only known disks + ∞) |
| 11 | 10 | no  | 3 | 6 | 2 known only | 5 | 6 | fewest odd disc primes; Selmer cheapest of large t |
| 12 | 11 | yes | 5 | 3 | 2 known only | none (#C(F_11)=11) | — | Exact-3-shaped at p=5; cheapest gate structure in Branch A |
| 14 | 13 | no  | 3 | 6 | 2 known only | 5 | 5 | gate-0 subfield check before Selmer spend (deg 27) |
| 15 | 14 | yes | 5 | 5 | 4: 2 known + (2,1),(2,3) c0-unit | 11 | 3 | backup Exact-3-shaped at p=11; needs p=11 bridge if used |
| 16 | 15 | no  | 3 | 4 | 2 known only | 5 | 4 | p=7 is BAD here (singular y=5 mod 7, recomputed) — do not use |
| 17 | 16 | no  | 3 | 6 | 2 known only | 5 | 5 | smallest S, hardest bnfinit; Stoll primary |
| 18 | 17 | yes | 5 | 5 | 4: 2 known + (1,0),(1,4) c0-unit | none | — | deg-35 field, wild at 3; fake-dim + Stoll primary |
| 20 | 19 | no  | 3 | 6 | 2 known only | 5 | 3 | backup Exact-3-shaped at p=5; disc cofactor C70 unsplit blocks Selmer, not Coleman choice |
| 21 | 20 | yes | 5 | 6 | 5: 2 known + ramified (1,2) + (2,1),(2,3) | 11 | 11 | hardest curve; genus-20 BBK unbenchmarked |

## Recomputed counts (audit trail, 2026-12-19)

`#C(F_p)` for p = 3, 5, 7, 11, 13; singular residues listed.
p=7/11/13 counts are uniformly ≥ 8 except t=15 p=11 (=3) and
t=10/20 p=11 (=4/5): no other backup beats the primary, and
p=13 is never competitive (13–25 points). This confirms the
alt-prime draft's rejection of p=7/13 as primaries.

- t=6:  3:5 sing{1,2} · 5:4 · 7:13 · 11:12 · 13:25
- t=8:  3:6 · 5:5 · 7:9 · 11:13 · 13:19
- t=9:  3:5 sing{1,2} · 5:7 · 7:13 · 11:16 · 13:18
- t=10: 3:4 · 5:3 · 7:9 · 11:4 · 13:18
- t=11: 3:6 · 5:6 · 7:11 · 11:10 · 13:13
- t=12: 3:5 sing{1,2} · 5:3 · 7:15 · 11:11 · 13:25
- t=14: 3:6 · 5:5 · 7:11 · 11:14 · 13:17
- t=15: 3:5 sing{1,2} · 5:5 · 7:13 · 11:3 · 13:17
- t=16: 3:4 · 5:4 · 7:8 sing{5} · 11:12 · 13:16
- t=17: 3:6 · 5:5 · 7:10 · 11:11 · 13:15
- t=18: 3:5 sing{1,2} · 5:5 · 7:15 · 11:15 · 13:25
- t=20: 3:6 · 5:3 · 7:9 · 11:5 · 13:19
- t=21: 3:5 sing{1,2} · 5:6 · 7:15 · 11:11 · 13:18

Cross-checks against per-t pipeline drafts: t=8/11/14/17
#C(F_3)=6, t=10/16 #C(F_3)=4, t=12 #C(F_5)=3, t=15 #C(F_5)=5
and #C(F_11)=3, t=9 #C(F_5)=7, t=18 #C(F_5)=5 — all agree.
New here: t=20 #C(F_5)=3 (Exact-3 backup, not in t20 pipeline
draft), t=16 p=7 bad reduction (singular y=5).

## On the p=7 / y=-1 suggestion (2026-12-19)

`f_t(-1) = -3` for all t and `(-3/7) = +1`, so the y≡-1 disk
mod 7 is non-Weierstrass. But on Branch A that disk is not
special: the slice restriction only bites at p=3, and at p=7
every residue disk (4–7 affine disks, 8–15 points) needs a
gate, strictly worse than primary p=3/p=5 at every t, and
p=7 is outright bad reduction at t=16. The y=-1 observation
matters for Branch B-style endgame disks, not Branch A prime
choice. Not adopted; recorded so it is not re-proposed.

## Gate-failure continuation (pre-registered, all t)

Primary lead-gate failure does not silently switch primes:
(1) more annihilator rows (rank < s via Stoll/parity gives
more rows), (2) subdisk refinement at the primary prime
(slice congruence mod 12 gives mod-9/mod-27-style splits at
p=3; mod-25 at p=5), (3) backup prime from the table where
one exists (t=10/15/20 Exact-3 backups first), (4) MW sieve.
Selmer ker outcome gates all Coleman spend: ker > t-3 parks
the curve before any of this (marginal ker = t-2 fallback in
drafts/branchA_marginal_ker_fallback.md).

## Friction footer

- Slowed by: counts scattered across 13 pipeline drafts +
  alt-prime draft, several quoting only the primary prime;
  recomputing all five primes for all t took one script and
  found two facts no draft had (t=20 p=5 Exact-3 backup,
  t=16 p=7 bad). Guessed: nothing in the counts (exact
  enumeration); gate counts for p=5 disks transcribed from
  pipeline drafts, not re-derived per disk.
- Rule that would help: per-t pipeline briefs include the
  full small-prime count row (p=3,5,7,11) at writing time —
  one enumeration script, and backup-prime existence is then
  a table lookup instead of a rediscovery. Prime-choice
  briefs state slice restriction per prime (only p | 12
  restricts Branch A) before comparing disk counts.
