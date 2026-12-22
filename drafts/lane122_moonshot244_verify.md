# lane122-7 — moonshot244 saturation: LIVE 4/5 VERIFIED (KILLED label was a mislabel)

Verdict: **LIVE 4/5 confirmed.** H2 OPEN ~86% uncond / ~60% LTS
(judgement, unchanged), `closes=0`, `delta_paid` t9 only. The
af96c94 claim survives independent recomputation at every sub-claim;
the 972a2b3 "KILLED" label never had evidence behind it. No new
moonshot; verification only. Write scope `drafts/lane122_moonshot244*`.

## Provenance adjudication (LIVE vs KILLED)

- 972a2b3 "moonshot243/244 KILLED artefacts" bundled moonshot243
  (genuinely KILLED, with .md) with `drafts/moonshot244.py` only —
  no moonshot244 .md/.log, no kill criterion, and the .py docstring
  already stated the saturation route and its proof. A second,
  unrelated "moonshot244" (lane119-9 Bilu–Tichy, KILLED, files
  `lane119_moonshot*`, caec247) collided in numbering. The KILLED
  label on the saturation artefact was a bundling/numbering
  mislabel, not a verdict.
- af96c94 added `moonshot244.{md,log}` and changed the .py only in
  parisize 64MB→256MB, a dead helper removal, and an `NA` guard —
  no mathematical change. So the correction is consistent with the
  artefact history.

## Independent recomputation

`drafts/lane122_moonshot244_verify.py`, logs
`lane122_moonshot244_verify.log` (C13/t12/t15/t17 complete, EXIT
timeout 124 during t18 under machine contention) and
`lane122_moonshot244_verify_t18.log` (t18 rerun alone). Targeted:
only the primes listed in `moonshot244.log`, fresh process,
different random seed, checks stronger than the original —
exact `u | v²−f_t` over Z, `u` monic/squarefree over Q, deg ≤ g;
`#X(F_p)` point-count vs charpoly coefficient; `N·R=0` for 3 random
`R` at **every** counted prime (original: once per ℓ) plus
associativity/inverse spot checks; ℓ-Sylow `H` regenerated and
certified `|H|=ℓ^k`; controls `coords(ℓa_i)=0`,
`coords(2a_i)=2·coords(a_i)`, `coords(a_i+a_j)=coords(a_i)+coords(a_j)`
at every prime; rank by span-closure of columns (independent of
`fell_rank`, cross-checked equal). Cantor arithmetic and PARI
`gp_N` are imported from moonshot244 and audited below; all rows,
ranks and certificates were recomputed.

| slice | s | Coleman ℓ | rank at Coleman ℓ | sat3 | sat5 | match |
|---|---:|---:|---|---|---|---|
| C13 | 2 | 3 | 2/2 | 1 | 1 | yes |
| t12 | 7 | 5 | 7/7 | 1 | 1 | yes |
| t15 | 5 | 5 | 5/5 | 1 | 1 | yes |
| t17 | 5 | 3 | 5/5 | 1 | 1 (incl. p=139,167 supplement) | yes |
| t18 | 11 | 5 | **5/11** | 1 (11/11) | 0 | yes |

Every claimed rank reproduced exactly, including t18 ℓ=5 rank
exactly 5 (not merely <11) and the t17 ℓ=5 supplement.

## Proof audit (per sub-claim)

1. **Reduction argument sound.** Good `p` (script skips `f` inseparable
   mod `p` and any `u` inseparable mod `p`; `u` monic so degree is
   preserved, `(u mod p, v mod p)` is the reduced Mumford pair),
   `p=ℓ` allowed: `γ=ℓD ⇒ γ̄=ℓD̄`. Injectivity of
   `Γ/ℓΓ → Π_p J(F_p)/ℓJ(F_p)` on the named basis forces
   `Γ ∩ ℓJ(Q) = ℓΓ`. No Selmer/GRH input — saturation itself is
   unconditional, as claimed.
2. **ℓ-Sylow test sound.** `N=ℓ^k m`, `a(γ)=mγ̄`: `γ̄∈ℓJ(F_p)` iff
   `a(γ)∈ℓA_ℓ` (prime-to-ℓ part is ℓ-divisible, `×m` is an iso on
   `A_ℓ`). `H⊆A_ℓ` by construction and `|H|=ℓ^k` certifies
   `H=A_ℓ`; generation failure is a skip, never rank evidence.
   Coordinates in `H/ℓH` are a homomorphism with kernel `ℓH`
   (verified by the per-prime controls above, stronger than the
   original once-per-ℓ control).
3. **Basis/Coleman-ℓ provenance checks out.** Bases match the
   ledger records (C13/t15/t17/t18 swarm112 saturation ledger;
   t12 = lane116 basis D0,D3,D6,D7,D12,Φ₁₄,Du, span 7/7 via
   moonshot239 — the older 5/7 figure is superseded). Coleman ℓ:
   t12/t15/t18 primary `p=5`, t17 primary `p=3`
   (`branchA_prime_choice_table.md`, branchA t12/t15/t18 pipelines),
   C13 Branch-B `p=3`. swarm110's generic "3-saturation" would
   indeed have tested the wrong prime at t12/t15/t18.
4. **Torsion caveat in the original, now closed.** moonshot244
   states `Γ∩ℓJ(Q)=ℓΓ` and says torsion need not be pinned — true
   for that equation, but the consumer claim (index prime to ℓ /
   log primitivity in `J(Q)/tors`) needs `J(Q)[ℓ]=0`, which
   swarm112 left UNPINNED. Verifier pins it at every slice and
   ℓ∈{3,5}: a good `p≠ℓ` with `ℓ∤#J(F_p)` (C13 p=5/7, t12 p=11/7,
   t15 p=5/7, t17 p=7/7, t18 see t18 log), and reduction mod `p`
   is injective on prime-to-`p` torsion. Hence saturation also
   holds in `J(Q)/tors`, and given rank equality (claim A) the
   index is prime to ℓ. The 4/5 consumer claim is fully supported,
   not just the bare equation.
5. **Scope limits in the original are honest.** Basis-only Γ
   (swarm110 S1c convention; transfer to all-orbit-divisor Γ not
   claimed, extra generators differ by `ker δ=2J(Q)` elements);
   `q`-purity beyond ℓ=5 untouched; t18 ℓ=5 kernel of the tested
   map has dimension exactly 6, so no conclusion either way there.
   Minor: some orbit `v` are unreduced (`deg v = deg u`, e.g. t12
   D6); the class is `(u, v mod u)` and the script reduces — no
   effect. One counted prime (t17 p=31, ℓ=3) contributes all-zero
   coords; rank comes from the other primes — harmless.

## What the surviving 4/5 buys, and what the missing 1/5 blocks

Buys: swarm110 claim C / swarm112 R5-UNKNOWN discharged at the
Coleman prime for **C13 (ℓ=3), t12 (ℓ=5), t15 (ℓ=5), t17 (ℓ=3)** —
Coleman fusion / true-annihilator primitivity at those four slices
no longer carries a saturation conditional; the R3 log-lattice
route is moot there. Extra, beyond Coleman need: sat3 at all five
slices and sat5 at C13/t12/t15/t17, hence basis Z-independence
everywhere. (If t15 Coleman ever switches to its p=11 backup,
11-saturation is untested.)

Does not buy: any slice close (`closes=0`), `delta_paid` (t9 only),
GRH removal, claim A rank/finite-index (still GRH-labelled Selmer
identification), claim B 2-saturation (already free given that
identification), cond2 rows (never needed saturation), Coleman
logs/true-annihilator assembly, C19 anything (span 5/6, iso owed,
not staffed here), or Lean formalisation — this is an exact
CAS/Python certificate, LTS consumption still needs it transcribed
as a theory field/certificate.

Missing 1/5 = **t18 ℓ=5** (its Coleman prime): saturation UNKNOWN,
rank 5/11 at p≤127. Blocks only t18 Coleman primitivity: t18
fusion rows stay conditional on 5-saturation (R5), i.e. a row
primitive mod 5 against Γ-logs may annihilate `log J(Q)` only
after dividing by `5^{v5(index)}`. It does not block t18 cond2
(enlarged-Γ vacuity needs no saturation), delta_class, or the
other four slices. Completion routes remain as priced in
moonshot244 (scan p=131..~400, or F_{p⁵} arm) — fresh slot, caps
frozen, not run here.

```
RESULT lane122_moonshot244_verify verdict=LIVE_4of5_confirmed killed_label=mislabel_972a2b3 C13:coleman_sat=1 t12:coleman_sat=1 t15:coleman_sat=1 t17:coleman_sat=1 t18:coleman_sat=0_rank5of11_sat3=1 tors_ell_pinned=1 delta_paid=0 closes=0
EXIT:0
```

## Friction footer

- Trouble: moonshot numbering collided (two different 244s, both
  "KILLED" in commit messages) and a bundling commit mislabelled a
  live artefact; adjudication needed commit-level archaeology.
  Rule: commit messages name verdict per artefact, never bundle
  verdicts; moonshot numbers are claimed in the .md header.
- Trouble: targeted rerun of 48 (slice,p) charpolys + stronger
  controls exceeded a 1200s timeout under swarm contention (t18
  genus 17 dominates); split t18 into its own run/log. Rule:
  verification reruns budget per-slice, t18/C19 alone.
- Trouble: verifier's first deg-`v` assert was wrong for unreduced
  orbit `v`; fixed to `(u, v mod u)` convention. Rule: Mumford
  records state reduced-or-not.
- Guessed: nothing in the verdict; H2 % unchanged judgement.
