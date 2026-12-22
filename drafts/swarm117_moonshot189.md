# swarm119 moonshot189 (swarm117 series) — Maynard–Tao multidimensional sieve weights for delta_class prime generation

Date: 2026-12-21. Scope: paper + one cheap arithmetic check (python3, inline
below). No Lean, no GHA, no git, no CAS, no cap change.

## Verdict: KILLED (cheap, structural + quantitative). Closes nothing.

## Distinctness

First candidate (Pila–Wilkie / o-minimal counting) was already B47
(theories2 t01 N08; flagged as such in moonshots 1, 26, 32, 105, 147) —
discarded before filling this file; the title-first placeholder was
replaced. This candidate: `grep -rilE 'maynard|bounded gaps|GPY|multidimensional sieve'`
over `drafts/*.md theories-h2.md master-theory.md dead_end.md` = 0 hits
before this file. Adjacent but distinct mechanisms already in the corpus:
square sieve / delta-method square detection (moonshot1), affine sieve /
expander orbit sieve (moonshot6), Bombieri–Pila determinant method
(moonshot3), Turán–Kubilius / Erdős–Kac tilting (moonshot82). None of
those is the Maynard–Tao multidimensional weight optimisation
(F(t_1,…,t_k) on an admissible k-tuple, M_k criterion, level of
distribution θ from Bombieri–Vinogradov) used to force ≥2 primes in a
tuple (bounded prime gaps, liminf ≤ 246, Polymath8b).

## Target it would have to move

delta_class at the still-open fields t14, t15, t16, t17, t18, C19
(t9 paid STRONG; t10/t11/t12/C13 BDDF-numeric, Poitou gate owed).
Setup per `drafts/design_delta_class_fix.md`: x²+x+1 = R_{2t}(y),
C_t : X² = f_t(y), genus t−1, K_t = Q[z]/(g_{2t}(z)), deg K_t = 2t−1,
signature (1, t−1). GRH enters only through PARI bnf: prime ideals of
norm ≤ Bach bound 12(log|d_K|)² are only known to generate Cl(K_t)
under GRH. Need delta_class = 0 (STRONG, feeds cond2) or ≤ B_t
(WEAK, rank-bound only), B_t = honest slack.

Moonshot hope: a sieve with level of distribution θ = 1/2
(Bombieri–Vinogradov) plus Maynard weights might *produce* enough small
prime ideals unconditionally to certify generation below the Minkowski
bound, i.e. shrink the unconditional generation bound toward Bach
without GRH/Poitou.

## Cheap test (run, inline python3)

Bach bound vs Minkowski bound (n!/n^n)(4/π)^s √|d_K|, s = t−1, using
deg / B / log10|d_K| from the table in `design_delta_class_fix.md`:

```text
t14: deg=27 B=5 Bach12log^2=1.98e+05 log10Minkowski=18.63 Mink/Bach=10^13.34 pi(Bach)~1.62e+04
t15: deg=29 B=7 Bach12log^2=2.3e+05  log10Minkowski=20.04 Mink/Bach=10^14.67 pi(Bach)~1.86e+04
t16: deg=31 B=8 Bach12log^2=2.8e+05  log10Minkowski=22.43 Mink/Bach=10^16.98 pi(Bach)~2.23e+04
t17: deg=33 B=7 Bach12log^2=3.27e+05 log10Minkowski=24.37 Mink/Bach=10^18.85 pi(Bach)~2.58e+04
t18: deg=35 B=4 Bach12log^2=3.79e+05 log10Minkowski=26.34 Mink/Bach=10^20.76 pi(Bach)~2.95e+04
C19: deg=37 B=9 Bach12log^2=4.35e+05 log10Minkowski=28.32 Mink/Bach=10^22.69 pi(Bach)~3.35e+04
t9(paid,ref): deg=17 B=2 Bach=5.97e+04 log10Minkowski=9.79 Mink/Bach=10^5.02
```

Sanity: t9 Minkowski 10^9.79 and Bach ≈6·10⁴ reproduce STATUS.md's
"t9: Minkowski ≈10^9.8 vs Bach ≈6·10⁴" — formula/table transcription OK.

## Why it dies (three independent reasons, any one sufficient)

1. **Wrong output type: existence vs completeness.** delta_class is a
   defect of *unseen* classes: dim Cl_S(K)[2]_true minus computed
   contribution. Certifying delta_class ≤ B_t is a completeness
   statement (no class outside the computed span, up to B_t dims).
   Maynard–Tao is a pure existence statement (≥2 primes among
   {n+h_i} for infinitely many n). Producing more primes cannot bound
   what has not been seen: a produced prime ideal whose class lies in
   the computed span proves nothing about completeness; one outside it
   would *raise* delta_class, not lower it. The bnf factor base already
   contains every prime ideal of norm ≤ Bach; the open question is
   whether they generate, and generation is exactly what a prime-
   existence theorem does not address.

2. **No control of factorisation type or ideal class.** The sieve runs
   over rational primes in an admissible tuple. What delta_class needs
   is prime *ideals* of K_t (deg 27–37 on open fields) with prescribed
   residue degree (norm p^f) and classes spanning Cl(K_t)[2]-relevant
   quotient. Prescribing Frobenius in the Galois closure of K_t is a
   nonabelian Chebotarev condition; a Bombieri–Vinogradov-type level of
   distribution for Chebotarev conditions at these degrees/discriminants
   is not available at any usable θ, and Maynard weights do not create
   one — they optimise within a given level of distribution, they do
   not extend it to new Frobenius conditions.

3. **Scale: prime production is not the bottleneck.** On open fields
   Bach ≈ 2·10⁵–4.4·10⁵, π(Bach) ≈ 1.6·10⁴–3.4·10⁴: every rational
   prime in range is enumerable by a trivial sieve in milliseconds.
   The unconditional generation bound that must be beaten is Minkowski,
   10^13–10^23 times larger than Bach on these fields. Bounded-gap
   output (primes within an interval of length ~246 at large scale x)
   is orthogonal: it finds primes near x, it does not prove that prime
   ideals below any bound generate a class group. Even a hypothetical
   effective Maynard threshold at x ≈ Bach would add zero information
   beyond enumeration.

## What would revive it

Nothing short of an effective Chebotarev–Bombieri–Vinogradov theorem
for the Galois closures of K_t with level of distribution large enough
to force class-spanning prime ideals below Minkowski — at which point
the work is being done by the analytic class-number / Poitou machinery
already in flight (BDDF numeric closes t10/t11/t12/C13, Poitou gate
owed), and Maynard weights are decoration. Do not re-staff.

## Friction footer

- Friction: title-first placeholder picked Pila–Wilkie, which is B47 —
  caught only by the distinctness grep (moonshots 1/26/105/147 all flag
  it). Rule that would have saved a cycle: grep the candidate surname
  pair *before* writing the placeholder title, or write placeholder as
  "(title TBD pending distinctness scan)" as moonshot185 did.
- Friction: STATUS.md headline (12:15) vs design_delta_class_fix.md
  table disagree in age on t9 (paid vs certify-pending); used STATUS /
  memory for paid status, design file only for deg/B/log10|d_K| inputs,
  and cross-checked Minkowski/Bach at t9 against STATUS before quoting.
- No Lean/GHA/git/CAS run; one inline python3 arithmetic check only.
