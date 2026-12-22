# Moonshot249 — mod-ell isogeny-character (1-dim quotient of J_t[ell]) descent screen: KILLED

Verdict: **KILLED** at every slice for both ell=3 and ell=5
(exact test `drafts/lane122_moonshot249.py`, log
`drafts/lane122_moonshot249.log`, EXIT:0, 248.8s). Not
progress: H2 OPEN 86/60, delta_paid t9 only, closes=0.

## Idea and distinctness

If J_t[ell] had a Galois-stable 1-dimensional quotient
(equivalently by Weil duality a rational ell-isogeny
character / 1-dim subspace), Frobenius at every good prime p
would have an eigenvalue in F_ell^*. With
L_p(T)=det(1-T*Frob_p) (PARI `hyperellcharpoly`), that is
equivalent to L_p mod ell having a root in F_ell^* (root a
<-> eigenvalue a^-1; a=0 impossible for p != ell, constant
term p^g). One good p with no root kills the route.
Distinct from 244 (ell-saturation of Gamma via reduction),
245 (rational v=a/b at C19), 246 (q-saturation/index),
247 (Richelot pair-partition 2-isogeny), 248 (audit): this
screens the Galois representation J_t[ell] itself for
ell=3,5, the Coleman primes, where a 1-dim quotient would
have given an isogeny-character descent bypassing
delta_class. Kill scope: 1-dim quotients of J_t[ell] only;
higher-dimensional subrepresentations and other isogenies
are not excluded.

## Exact test

Slices t in {12,13,15,17,18,19} (C19=t19), ell in {3,5},
good primes p<=31, p != ell. Pre-registered: LIVE iff some
(t,ell) has an F_ell root at every good p<=31; KILLED iff
every (t,ell) has a no-root witness. In-run cross-checks,
all asserted: own brute-force #C_t(F_p) = p+1+c1; constant
term p^g; functional equation c_{2g-i}=p^{g-i}c_i;
synthetic positive/negative root-scan controls (200 random
polys). First no-root witnesses:

| t | ell=3 witness p | ell=5 witness p |
|---:|---:|---:|
| 12 | 11 | 7 |
| 13 | 5 | 3 |
| 15 | 5 | 7 |
| 17 | 13 | 7 |
| 18 | 5 | 11 |
| 19 | 7 | 3 |

So J_t[3] and J_t[5] have no Galois-stable 1-dim quotient
at any main slice; no ell-isogeny-character descent exists
there. This buys nothing toward delta_class, saturation,
or Coleman promotion.

RESULT moonshot249 verdict=KILLED live=0/12 witnesses=t12:11,7 t13:5,3 t15:5,7 t17:13,7 t18:5,11 t19:7,3 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed: hyperellcharpoly at genus 11-18 costs ~4min for
  6 slices x p<=31 (t19 alone 53s for p<=47 in scouting);
  sign convention c1 pinned only after first assert failed
  (#C=p+1+c1, not p+1-c1).
- Guessed: nothing numeric; root<->eigenvalue equivalence
  is the standard reciprocal-polynomial argument, stated
  in the script header.
- Rule: pin charpoly sign/constant conventions with a
  brute-force point-count assert on the smallest slice
  before running the full slice set (would have saved the
  failed first run; measure: zero convention-assert
  failures after slice 1).
