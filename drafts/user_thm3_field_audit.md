# Audit: user theorem 3 — field invariants of K_t

Date: 2026-12-19. Scope: this file only. No Lean/git/heavy CAS;
light Python (sympy discriminant t=3..12) + existing PARI logs.
Notation pin: user `h_t` = repo `g_{2t} = z^{2t-1}+4(z^{2t-2}+…+1)`,
deg `2t-1`, `(z-1)h_t = z^{2t}+3z^{2t-1}-4`, `h_t(1)=8t-3` ✓.

## Verdict: CORRECT in all load-bearing parts, two precision notes

### Discriminant formula ✓ verified
`|disc(h_t)| = 2^{4t-4}(4(2t)^{2t}+3^{2t}(2t-1)^{2t-1})/(8t-3)^2`
checked exact vs sympy `discriminant` for t=3..12 (all True).
Spot factorisations match repo: t=6 `2^20·3^11·47·8995391`,
t=7 `2^24·17·30337082355658157` (index 64, field disc `2^12·17·P`).
Use: S_fin = disc prime divisors is now closed-form, no CAS
factorisation needed to *list* S (factoring the bracket still is).
Precision: this is `disc(h_t)`, not `d_K`; index primes (269 at
t=13) still need the audit — formula does not remove that gate.

### Signature / ambient ✓
`(r1,r2)=(1,t-1)`: one real root in (-4,-1), rest complex pairs;
logs confirm t=8 sign `[1,7]`, C13 `[1,12]`, C19 `[1,18]`.
Units rank `t-1`, torsion `{±1}`, ambient `= t+|S_K|` ✓
(t=8: 8+20=28 ✓, C13: 13+32=45 ✓, C19: 19+33=52 ✓).

### 2-adic ✓
Newton polygon: points `(0,2),(i,2) i<2t-1,(2t-1,0)`; intermediate
points lie strictly above segment `(0,2)→(2t-1,0)`, slope
`-2/(2t-1)` in lowest terms (denominator odd) ⇒ irreducible over
Q2, 2 totally ramified, e=2t-1, f=1. Logs: t=8 `[[15,1]]`,
t=9 `[[17,1]]`, C13 `[[25,1]]` ✓.
`dim_{F2} K_{𝔭2}^*/□ = [K:Q2]+2 = 2t+1` ✓ (t=8: 17, σ=17/17 ✓;
C13: 27 ✓; C19: 39 ✓). This is the σ gate dimension, now proved
a priori rather than measured.

### 3-adic ✓ with precision note
3 unramified iff 3∤t: disc formula gives `3∤disc(h_t)` when 3∤t
(checked gcd=1 for t=8,10,11,14,16,17,19), hence unramified in K.
When 3∣t, ramified: t=9 log `dec 3 = [[8,1],[9,1]]` ✓.
Precision: "iff" for the *field* when 3∣t needs index care in
general (disc(h) divisible by 3 does not alone prove ramification
if 3∣index); t=9 is log-verified, t=6/12/15/18 c3 probes still
owed — do not cite field-ramification for those from disc alone.
Prime counts above 3 (3∤t) verified: t=8: 6 `1,2,2,2,4,4`;
t=10: 6 `1,2,4,4,4,4`; t=14: 6 `1,2,6,6,6,6` (pipeline);
t=16: 8 `1,2,2,2,4,4,8,8` (pipeline); t=17: 3 `1,16,16`;
t=19: 3 `1,18,18` (log) ✓. User's "6–8 primes t=8,10,14,16,
only 3 at t=17,19" exact. Note t=11 also 3∤t (5 primes, amb26).

## Consequences for queue
- S listing closed-form; remaining CAS unknowns are bracket
  factorisation, index primes, c3 (3∣t), clgp, bnfinit time.
- σ gate `2t+1` and ambient `t+|S_K|` are theorems, not asserts
  to re-derive per curve; exporter asserts should cite this.
- t=17/19 thin 3-adic structure (3 primes) is real: fewer local
  rows at v=3 (target 2), consistent with ker margins there
  being decided at v=2/large primes, not v=3.

## Friction footer
- Trouble: none in statement; risk was notation (`h_t` vs repo
  `g_{2t}`/`f_t`) and disc(h) vs d_K conflation.
- Rule: user theorems enter with notation pin + disc/index
  distinction stated before any exporter assert cites them;
  "iff ramified" claims split disc-level vs field-level.
