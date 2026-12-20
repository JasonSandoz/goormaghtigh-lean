# Wall 1: bnfinit / bnfcertify semantics (PARI 2.15.4)

Date 2026-12-19. Purpose: pin exactly what the PARI logs in
`drafts/pari_20261219_c*_bnfinit.log` prove, what they assume, and
what `bnfcertify` / `bnfcertify(bnf,1)` would add for C13/C19.
Primary source: PARI/GP reference, "General number fields"
(section *Class group, units, and the GRH*, entries `bnfinit`,
`bnfcertify`) [1]; local `??bnfinit` help of installed gp 2.15.4
agrees verbatim on the points quoted. FAQ [2] for history.

## 1. bnfinit default: GRH-conditional, not heuristic-cheating

- Docs: "`bnfinit` implements the sub-exponential algorithms for
  finding class and unit groups **under GRH**, due to
  Hafner-McCurley, Buchmann and Cohen-Diaz-Olivier. If GRH is
  false, then the *bnf* may be incorrect... Any of the class
  number, class group structure, class group generators, regulator
  and fundamental units may be wrong, independently of each other.
  ... The only guarantee is that the units given generate a
  subgroup of finite index in the full unit group. You must use
  `bnfcertify` to certify the computations unconditionally.
  Since this requires exponential time, we recommend to compute as
  far as possible with provisional data then come back to certify
  what is really needed." [1]
- Default parameters (`bnfinit(P)`, flag 0, tech []): the factor
  base is S(B1), B_i = c_i (log|d_K|)^2, prime ideals of norm
  < B_i; a tentative Cl(K) is computed from S(B1) relations, then
  elements of S(B2) are checked to lie in its span. "User-supplied
  c_i are only used to compute initial guesses for the bounds B_i,
  and the algorithm **increases them until one can prove under GRH
  that S(B2) generates Cl(K)**. A uniform result of Grenié and
  Molteni says that c2 = 4 is always suitable, but this bound is
  pessimistic and a direct algorithm due to Belabas-Diaz-Friedman,
  improved by Grenié and Molteni, is used to check the condition,
  assuming GRH." [1] So the default output is **rigorous modulo
  GRH alone**; there is no extra heuristic assumption to label.
- Historical trap, do not import: pre-2.4.0 PARI defaulted to
  c = c2 = 0.3 ("Bach constant cheating"), an assumption stronger
  than GRH, with c2 = 12 needed for GRH-rigour [2]. That regime
  is obsolete; quoting 0.3 for our 2.15.4 runs would be wrong.
  Bach's classical GRH bound is c = 12, improved to 4.01 and
  (4 - 1/(2n)) log^2|d_K| by Grenié-Molteni [3]; PARI computes a
  field-specific Bach constant algorithmically, typically << 4.
- Caveat that does apply: flag 0 (default, what our logs used)
  replaces exact algebraic numbers by floating embeddings; docs
  warn later `bnfisprincipal`-type calls may fail from precision,
  and recommend `bnfinit(P,1)` (exact compact units) by default
  for downstream use [1]. For importing units/S-units into the
  Selmer pipeline, re-run with flag 1; class group/regulator
  invariants from flag 0 are the same GRH-conditional values.

Labelling consequence: C13/C19 `clgp=[1,[],[]]` is
**GRH-conditional**, full stop — STATUS wording "GRH/heuristic-
conditional" can drop "/heuristic".

## 2. bnfcertify(bnf): unconditional, class group AND units

- Docs: "checks whether the result is correct, i.e. whether it is
  possible to remove the assumption of the Generalized Riemann
  Hypothesis. It is correct if and only if the answer is 1. If it
  is incorrect, the program may output some error message, or loop
  indefinitely." The bnf must contain fundamental units
  (`bnfinit(P,1)` if precision too low). [1]
- Answer 1 certifies the whole bnf: class group structure/order/
  generators, regulator, and that the listed fundamental units
  generate the full unit group (not a finite-index subgroup),
  plus torsion units. Later uses of that bnf are then
  unconditional [1]. It does **not** produce a Lean-checkable
  certificate object; it is a trusted-computation assertion whose
  evidence is the log + reproducible script (provenance rule).
- Cost is exponential in log|d_K| in general: certification must
  in effect verify generation up to an unconditional bound
  (Minkowski-type, ~sqrt|d_K| scale) and rule out prime divisors
  of the unit index via regulator bounds. See §4 sizes.

## 3. bnfcertify(bnf,1): quotient direction — read carefully

- Docs: "If *flag* is present, only certify that the class group
  is **a quotient of the one computed in bnf** (much simpler in
  general); likewise, the computed units may form a subgroup of
  the full unit group. In this variant, the units are no longer
  needed." [1]
- Direction: computed group ↠ true Cl(K), i.e. Cl(K) ≅
  computed / N for some subgroup N. Hence |Cl(K)| ≤ |computed|,
  every prime dividing |Cl(K)| divides |computed|, and
  dim_{F2} Cl(K)[2] ≤ dim_{F2} computed[2] (2-rank does not
  increase under quotient, by duality Hom(-,F2)). Computed group
  is an upper bound in order and in 2-rank.
- This is exactly the slack-compatible direction Wall 1 needs:
  if computed 2-rank ≤ 7 (C13) / ≤ 10 (C19), quotient-certify
  gives the unconditional bound without full certification,
  without unit saturation. **In our case computed group is
  trivial**, so quotient-certify = 1 would prove Cl(K) is a
  quotient of 1, i.e. **h_K = 1 unconditionally**, while saying
  nothing about units (computed units only a subgroup). That is
  strictly weaker than full bnfcertify only in the unit part.
- Conversely it can never prove a lower bound / nontriviality,
  and if computed group were larger than slack it would be
  useless for Wall 1 even if it returns 1.

## 4. Our fields: sizes, bounds, certify cost drivers

From logs (field discriminants, not polynomial discriminants):

| curve | deg | sign | log\|d_K\| | \|d_K\| | Bach 12·log² | GM 4·log² | Minkowski bound | root disc |
|---|---|---|---|---|---|---|---|---|
| C7 | 13 | (1,6) | 49.10 | 2.11e21 | 28,932 | 9,644 | 4.03e6 | 43.7 |
| C13 | 25 | (1,12) | 105.25 | 5.13e45 | 132,935 | 44,312 | 2.27e14 | 67.4 |
| C19 | 37 | (1,18) | 190.30 | 4.41e82 | 434,554 | 144,851 | 2.12e28 | 171.3 |

Minkowski = (4/pi)^{r2} n!/n^n sqrt|d_K|, computed from log
discriminants above (float, labelled). Note C13 Minkowski
2.27e14 uses field disc; earlier 2.5e20 figure used polynomial
disc upper bound and is superseded. C19 index 262144 = 2^18,
disc = 2^36·433·467·22259·393611657377·P51.

Observed: C7 bnfinit 66ms, bnfcertify = 1 in 3.8s,
bnfcertify(bnf,1) = 1 (drafts/pari_20261219_c7_*.log): h_K = 1
and 6 fundamental units generate, unconditional. C13 bnfinit
1.1s clgp trivial, 12 units, reg 1.98e13. C19 bnfinit 112.9s
clgp trivial, 18 units, reg 7.53e26
(drafts/pari_20261219_c13_bnfinit.log, _c19_bnfinit.log).

Cost drivers for certification, in expected order:
1. Unconditional generation check: prime ideals up to a bound
   far above Bach/GM (Minkowski scale 1e14 / 1e28 is the naive
   ceiling; PARI's actual certify bound is smarter —
   Pohst-Zassenhaus / regulator-based — which is why C7 with
   Minkowski 4e6 took only 3.8s). Extrapolation is unreliable:
   C13 could be minutes-to-days; C19 plausibly infeasible.
   Quotient variant skips the unit-index part and is "much
   simpler in general" [1] — try it first, with timeout + debug
   level to see progress, checkpointed, one heavy CAS at a time.
2. Unit index saturation (full certify only): ruling out prime
   divisors of [U : <computed units>] needs regulator lower
   bounds; regulators here are huge (1e13, 1e27), unit rank
   12/18 — this is the part quotient-certify avoids, and Wall 1
   does not need it if fake-Selmer ambient is recomputed from
   S-units with its own provenance.
3. Precision: flag-0 bnf may lack units at usable precision;
   re-run bnfinit(P,1) before certify attempts.

Recommendation: (a) quotient-certify C13 first (main agent,
serialised CAS); =1 ⇒ Cl_K[2] = 0 unconditional, Wall 1 C13
reduces to fake normalisation + local matrices. (b) Same for
C19 with a hard timeout; failure/timeout leaves GRH-labelled
h_K = 1, decision for Jason. (c) Full bnfcertify only if unit
generation itself becomes an obligation; not needed for the
2-rank bound. (d) Record tool/version/params/flag in every log
header per agents.md provenance rule; current logs omit flag
(default 0) — state it in STATUS when citing.

## Sources

[1] https://pari.math.u-bordeaux.fr/dochtml/ref-stable/General_number_fields.html
[2] http://pari.math.u-bordeaux.fr/faq.html (GRH section; pre-2.4.0 0.3 history)
[3] Grenié-Molteni, Breaking the 4 barrier... Math. Comp. 94 (2025):
    https://air.unimi.it/bitstream/2434/1197515/2/molteni-Breaking%20the%204%20barrier.pdf

## Friction footer

- Slowed: STATUS said C19 bnfinit "running" while log already
  complete (trivial clgp, 112.9s) — integrated docs lag logs;
  also STATUS "GRH/heuristic" wording needed the version check
  to resolve (0.3-cheating is pre-2.4.0 folklore).
- Guessed: certify cost extrapolation C13/C19 (labelled
  unreliable above); PARI internal certify bound not documented
  in [1], so Minkowski is a ceiling, not the algorithm's bound.
- Rule that would help: CAS logs self-describe (tool, version,
  exact command incl. flags, start/end time) in header, and
  STATUS cites log filename + flag, so semantics audits don't
  reconstruct invocation from prose.
