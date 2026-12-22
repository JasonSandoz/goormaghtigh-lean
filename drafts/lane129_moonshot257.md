# Moonshot257 — Serre–Tate canonical-lift endomorphism transport at C19: KILLED

Scope: only `drafts/lane129_moonshot257.{py,md}`. No Lean, no commit.
Head `8d69180`. H2 OPEN, closes=0. A killed moonshot is not progress.

## Gate

C19 span **5/6, gap `c5+c6=1`** missing; Coleman annihilator dimension
`g − rank = 18 − 6 = 12`. Any producer must either exhibit a 6th independent
rational divisor or enlarge/separate via the annihilator without one.

## Novelty check (run in script)

Grep over 310 unique `drafts/theories{,2}/*.md` + `drafts/*moonshot*.md`
(excluding lane129): `canonical lift` **0 files**, `anticyclotomic` 0,
`symmetric power` 0, `isogeny volcano` 0, `vanishing cycle` 0;
`Serre.Tate` 1 file (`swarm117_moonshot47.md`, supersingular/Brandt graph —
one passing parenthetical at line 100, different mechanism);
`Picard.Lefschetz` 1 file (`swarm117_moonshot78.md`, Picard–Fuchs Galois —
noted, and the reason an earlier PL-transport draft of this lane was dropped).

## Mechanism proposed

At an ordinary prime `p`, `J19 mod p` carries Frobenius `π` (and possibly
extra endomorphisms). The Serre–Tate **canonical lift** `J_can/Z_p` is the
lift whose endomorphisms lift those of the special fibre. If `J19` itself
were the canonical lift at `p` (all Serre–Tate coordinates `q_ij = 1`), `π`
would lift to `Φ ∈ End_{Z_p}(J19)`, and `Φ(known MW points)` /
`Φ^*(annihilator W)` might separate the missing coset or enlarge `W`
with no new rational generator.

## Cheap kill test (run, EXIT:0)

Script `drafts/lane129_moonshot257.py`. Model `X² = f(y)`,
`f = 4·R38(y) − 3 = 1 + 4y + … + 4y³⁷`, genus `g = 18`.
Hasse–Witt matrix `A_ij = [y^{pi−j}] f^{(p−1)/2}`, `i,j = 1..18`:

```text
p=5:  p-rank=12/18 non-ordinary     p=19: p-rank=9/18  non-ordinary
p=7:  p-rank=12/18 non-ordinary     p=23: p-rank=17/18 non-ordinary
p=11: p-rank=14/18 non-ordinary     p=29: p-rank=17/18 non-ordinary
p=13: p-rank=15/18 non-ordinary     p=31: p-rank=18/18 ORDINARY
p=17: p-rank=16/18 non-ordinary     p=37: p-rank=18/18 ORDINARY
                                    p=101: p-rank=18/18 ORDINARY
Serre-Tate coordinates: g(g+1)/2 = 171
```

So the mechanism is not vacuous: ordinary primes exist (`31, 37, 101`
among tested; all `p ≤ 29` tested are non-ordinary, `p=19` worst at 9/18).

## Verdict: KILLED (structural, two independent reasons)

1. **Wrong lift.** Canonical-lift endomorphisms live on `J_can`, not on
   `J19`. Transfer requires `J19 ≅ J_can` over `Z_p`, i.e. `q_ij = 1` for
   all **171** Serre–Tate coordinates — a codimension-171 condition with
   no evidence and no cheap test (needs `p`-adic periods mod `p²`).
2. **No payoff even if `q = 1`.** `Φ^*` on `H⁰(J, Ω¹)` (dim 18) satisfies
   `Φ^*ω = p·(unit)`: `rank(Φ^* mod 31) = 0`,
   `rank(Φ^*/31 mod 31) = p-rank = 18`. Hence `Φ^*W ⊂ 31·H⁰` — no new
   mod-31 Coleman annihilator. And
   `log_{Φ^*ω}(P) = log_ω(Φ(P))` with `Φ(P) ∈ J(Q_p)`, not `J(Q)`, so
   `ω ∈ W` gives no vanishing; if instead `Φ` were `Q`-rational then
   `Φ(P) ∈ J(Q)` and `Φ^*W ⊂ W`. Either way annihilator dimension stays
   **12** and rational span stays **5/6**, gap `c5+c6=1` untouched.

```text
RESULT moonshot257 verdict=KILLED gate=C19_span5/6 gap=c5+c6=1 mechanism=SerreTate_canonical_lift_endomorphism g=18 ST_dim=171 ordinary_p=31,37,101 prank31=18 PhiStar_mod31_rank=0 annihilator_dim=12 span=5/6 closes=0 EXIT:0
```

## Friction footer

- Novelty grep trap: shell `grep 'Serre.Tate'` missed the en-dash hit in
  moonshot47 (locale/byte matching) and overlapping globs double-counted
  swarm117 files; fixed by deduped file list + Python `re` in-script.
  Smallest rule: novelty greps in Python over a deduped glob, never shell
  grep with `.` for a dash.
- First draft of this lane (Picard–Lefschetz transport) was dropped after
  the grep found moonshot78 already used PL transvections in the same
  `f − s` family; pivoted before writing the `.md`.
- No Lean run, no commit, disjoint files only.
