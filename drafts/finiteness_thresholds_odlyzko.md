# Finiteness thresholds (Odlyzko/Martinet) vs our root discriminants — KILL at all 11 fields, GS stays conditional

Date: 2026-12-20 (H2 swarm66 3/10). Scope: this file only.
No Lean, no git, no CAS; nothing committed/pushed/submitted.
Literature/arithmetic check only — it authorises no run and
lands no δ_class bound.

This consolidates and extends `drafts/finiteness_threshold_lit.md`
(swarm54, t9/C13/t10/C19 rows + a fortiori for the rest) to a
per-field table for all 11 GRH-conditional fields, and answers
the R1.2 item still listed as open in
`drafts/delta_class_alternatives_after_routeA.md` §2/§3:
that item is already discharged by the swarm54 sheet; this
sheet is the citable per-field version. Do not re-staff it.

Kill criterion (on record in `delta_class_gs_shaving.md` §3.1,
`delta_class_queue_v3.md` §3): an unconditional cited threshold
above rd_K would prove 2-tower finiteness and de-condition a
GS shave; threshold ≤ rd_K, or above rd_K only under GRH,
leaves finiteness an unproved hypothesis in every GS sentence.

## 0. Verdict

**Expected kill, confirmed at every field — and the GRH
version kills too.** Best known unconditional threshold at
our signatures is ≈ 23.0–23.7 against root discriminants
63.48–171.25 (factor 2.67–7.45 too small). Even the
GRH-conditional Odlyzko threshold, ≈ 46.7–49.1, is below
every rd_K (factor 1.29–3.67 too small), so GRH-Odlyzko is
not merely circular here (GRH already gives the computed
class group), it is numerically insufficient. No
root-discriminant argument in the literature de-conditions
GS at any field. Every GS δ_class number keeps
"conditional on 2-tower finiteness (unproved)" in the same
sentence (queue v3 §0 ceiling, unchanged).

Second, independent point: **finiteness alone would close
nothing anyway.** d_GS > B at all 11 fields (shave needed
1–7, §2), Route A is dead at every t
(`gs_sign_adjudication.md`, alternatives §0), so there is
currently no landed shave for finiteness to de-condition.
Finiteness would only de-condition a *future* shave —
realistically only a relation shave c ≥ 2 at C13
(δ_class ≤ 8) or a coord-0 surprise (alternatives R1.1/R2).

Certified fields (C7, t6, t8; bnfcertify = 1) are out of
scope: δ = 0 there needs no tower hypothesis.

## 1. The threshold theorem (Odlyzko–Poitou, asymptotic)

For K of degree n = r1 + 2r2, rd_K = |d_K|^{1/n}, the
sharpest known asymptotic lower bounds (Stark's method,
refined by Odlyzko, Serre, Poitou; constants unchanged
since the mid-1970s), as n → ∞:

  rd_K ≳ B^{r1/n} · A^{2r2/n},

- unconditional: A = 4πe^γ ≈ 22.3816, B = 4πe^{1+γ} ≈ 60.8395;
- under GRH: A = 8πe^γ ≈ 44.7632, B = 8πe^{γ+π/2} ≈ 215.3325

(γ = 0.5772…; Rouse–Thorne 2014, eq. (1.1), "the sharpest
known bounds, due to Poitou [1977] (see also Odlyzko
[1990])", error term O(n^{−2/3}); Hajir–Maire 2001/2002
state the same constants and that the resulting lower bound
on Martinet's α(τ) "is essentially all that is known").

Why this is the finiteness threshold: rd is constant in
unramified extensions, so an infinite unramified 2-tower
over K gives fields of arbitrarily large degree with
rd = rd_K. If rd_K were below the asymptotic bound for the
tower's signature ratio τ = r1/n, that is impossible for
large degree, so the tower is finite. Our fields have
signature (1, t−1), n = 2t−1. In the tower the real place
either splits and stays real in every layer (τ = 1/(2t−1)
preserved; narrow-type tower) or complexifies at some
layer (τ = 0 thereafter; ordinary class-group tower, the
one relevant to d = dim Cl_K[2]). §2 evaluates the bound at
τ = 1/n, the larger, more favourable value; τ = 0 gives
22.38 unconditional / 44.76 GRH, worse for us. Explicit
finite-degree Odlyzko tables have error terms making them
weaker, not stronger; tower degrees are unbounded, so the
asymptotic liminf statement is operative and no
finite-degree table rescues this.

## 2. Numbers per field

rd_K, B (honest slack), d_GS from `delta_class_queue_v3.md`
§0–§1 (d_GS conditional on finiteness; δ_unit^hi = 0 at all
11 fields, so rank-bound close is exactly δ_class^hi ≤ B).
"Threshold" = B^{1/n}A^{1−1/n} at τ = 1/n. Shortfall
log10 = n·log10(rd_K/threshold): the factor by which the
discriminant bound itself would have to improve.

| field | t | n | rd_K | uncond. thr. | rd/thr. | GRH thr. | rd/GRH-thr. | shortfall log10 | B | d_GS | shave |
|---|---|---|---|---|---|---|---|---|---|---|---|
| t9  | 9  | 17 | 63.48  | 23.74 | 2.67 | 49.10 | 1.29 | 7.3  | 2 | 8  | 6 |
| C13 | 13 | 25 | 67.36  | 23.30 | 2.89 | 47.67 | 1.41 | 11.5 | 8 | 9  | 1 |
| t10 | 10 | 19 | 73.72  | 23.59 | 3.12 | 48.62 | 1.52 | 9.4  | 5 | 8  | 3 |
| t11 | 11 | 21 | 84.14  | 23.47 | 3.58 | 48.24 | 1.74 | 11.6 | 4 | 8  | 4 |
| t12 | 12 | 23 | 94.70  | 23.38 | 4.05 | 47.93 | 1.98 | 14.0 | 2 | 9  | 7 |
| t14 | 14 | 27 | 116.18 | 23.23 | 5.00 | 47.44 | 2.45 | 18.9 | 5 | 9  | 4 |
| t15 | 15 | 29 | 117.78 | 23.17 | 5.08 | 47.25 | 2.49 | 20.5 | 7 | 9  | 2 |
| t16 | 16 | 31 | 138.01 | 23.12 | 5.97 | 47.09 | 2.93 | 24.1 | 8 | 10 | 2 |
| t17 | 17 | 33 | 149.03 | 23.07 | 6.46 | 46.95 | 3.17 | 26.7 | 7 | 10 | 3 |
| t18 | 18 | 35 | 160.12 | 23.03 | 6.95 | 46.82 | 3.42 | 29.5 | 4 | 10 | 6 |
| C19 | 19 | 37 | 171.25 | 22.99 | 7.45 | 46.70 | 3.67 | 32.3 | 9 | 10 | 1 |

Reading in the direction the queue sheets set up: we needed
a cited unconditional threshold **above** rd_K (e.g. > 67.36
at C13, the cheapest GS field); the cited threshold is
23.30. This is not a rounding or error-term issue — at C13
the discriminant bound would need to improve by ~10^11.5,
at C19 by ~10^32.3. The companion-sheet phrase "within
plausible range of known thresholds" for t9/C13/t10
(queue v3 §3) is folklore, superseded by this table: those
fields are the *smallest* root discs in our table, still
2.7–3.1× above the unconditional threshold and 1.3–1.5×
above the GRH threshold.

## 3. The other direction: Martinet/Hajir–Maire caps

Martinet/Hajir–Maire bound the threshold from above by
constructing infinite towers of small root discriminant.
These are upper bounds on Martinet's constant
α(0) = liminf of rd over totally complex fields, **not**
finiteness tools; quoting them as finiteness evidence
inverts the inequality.

- Martinet 1978: infinite **unramified** 2-tower, totally
  complex, rd ≈ 92.4 ⇒ α(0) < 92.4.
- Hajir–Maire 2001/2002: tamely ramified towers,
  α(0) < 83.9, then α(0) < 82.2.
- Hajir–Maire–Ramakrishna 2019 ("cutting towers"):
  current record α(0) ≤ 78.427.

Current knowledge: 22.38 ≤ α(0) ≤ 78.427 (44.76 ≤ α(0)
under GRH). Per-field consequences, stated carefully —
the three bands are different statements and must not be
merged:

- **rd_K > 92.4 — t12, t14, t15, t16, t17, t18, C19**
  (94.70–171.25): no criterion of the form "rd below X ⇒
  finite unramified tower" for totally complex layers can
  ever apply, for any X > 92.4 — Martinet's tower is a
  counterexample. Finiteness here, if ever proved, must
  use structure of K beyond rd_K. (This does not suggest
  these towers are infinite; it kills one proof method.)
- **78.427 < rd_K < 92.4 — t11 only** (84.14): an
  Odlyzko-type discriminant bound can never reach rd_K,
  since α(0) ≤ 78.427 < 84.14 — a lower bound α(0) > 84.14
  is outright false. But note the distinction the
  swarm54 sheet compressed: HMR's 78.427 comes from
  tamely ramified/cut towers, not an infinite unramified
  tower at rd 78.427, so a hypothetical rd-only
  *unramified* criterion with threshold in (84.14, 92.4]
  is not ruled out by the constructions alone. Proving
  one would require input beyond discriminant lower
  bounds for arbitrary fields (unramifiedness of the
  tower itself) — no such theorem is in the literature.
  Kill stands; only the reason is one notch weaker than
  the band above.
- **rd_K < 78.427 — t9, C13, t10** (63.48, 67.36, 73.72):
  not ruled out by the constructions — α(0) could in
  principle exceed 73.72 — but proving α(τ) > 63–74 at
  τ ∈ {0, 1/(2t−1)} would be a near-optimal determination
  of Martinet's constant, an open problem whose lower
  bound has not moved since Poitou/Odlyzko in the 1970s
  and where even GRH reaches only ~44.8–49.1. Not a
  literature lookup or a feasible project slot. Do not
  staff it.

## 4. Consequences for the δ_class queue

1. R1.2 (alternatives §2) and §3.1 of the C13/C19 GS sheets
   are discharged with the kill outcome, per field, by §2
   above. Finiteness stays unproved everywhere; GS claims
   keep the hypothesis in the same sentence. Nothing here
   moves any GRH label, shave number, or queue order.
2. De-conditioning GS via thresholds is dead, not merely
   expected-dead: unconditional threshold is ~3–7× too
   small, GRH threshold ~1.3–3.7× too small and circular
   besides. The only live GS de-conditioning scenario is
   a future shave (C13 c ≥ 2, or coord-0) quoted
   conditional on finiteness — finiteness itself will not
   be proved by this route.
3. Reopening criterion: a cited theorem giving
   α(τ) > rd_K for a specific field's τ ∈ {0, 1/(2t−1)}
   unconditionally — i.e. a post-1970s improvement of the
   Odlyzko–Poitou constants by a factor ≥ 2.67 (t9, the
   easiest field), or a finiteness proof using extra
   structure of these specific fields (Galois group,
   splitting, genus data) with hypotheses verified for K.
   For rd_K > 92.4 fields the first form is impossible
   (Martinet); only the structural form could reopen.
   Absent that, cite this sheet instead of re-running the
   literature check in future swarms.
4. Unrefereed recent claims to have proved GRH-type
   statements are not relied on and would not suffice
   anyway: §2 shows even the GRH threshold falls short at
   every field.

## References

- A. M. Odlyzko, Lower bounds for discriminants of number
  fields, Acta Arith. 29 (1976), 275–297; survey: Bounds
  for discriminants and related estimates for class
  numbers, regulators and zeros of zeta functions, Sém.
  Théorie des Nombres, Bordeaux (1989/1990).
- G. Poitou, Sur les petits discriminants, Sém. Delange–
  Pisot–Poitou (1977) — sharpest form of the constants.
- J. Martinet, Tours de corps de classes et estimations
  de discriminants, Invent. Math. 44 (1978), 65–73
  (α(0) < 92.4, infinite unramified 2-tower).
- F. Hajir, C. Maire, Tamely ramified towers and
  discriminant bounds for number fields, Compositio Math.
  128 (2001), 35–53; part II, J. Symbolic Comput. 33
  (2002), 415–423 (α(0) < 82.2; constants as in §1).
  https://members.femto-st.fr/christian-maire/sites/members.christian-maire/files/content/fichiers/hajir-maire-journal_symbolic_computation.pdf
- F. Hajir, C. Maire, R. Ramakrishna, Cutting towers of
  number fields, arXiv:1901.04354 (2019) (α(0) ≤ 78.427).
  https://arxiv.org/pdf/1901.04354
- J. Rouse, F. Thorne, On the existence of large degree
  Galois representations for fields of small discriminant,
  Pacific J. Math. 271 (2014) — eq. (1.1) statement of the
  Odlyzko–Poitou bound and GRH constants used in §1–§2.
  https://arxiv.org/pdf/1211.1353

## Friction footer

- Trouble: this check has now been staffed at least three
  times (C13/C19 GS sheets §3.1, queue v3 §3, alternatives
  R1.2 — the last still listing it as open one swarm after
  `finiteness_threshold_lit.md` discharged it), because
  "within plausible range of known thresholds" for
  t9/C13/t10 read as an invitation; in fact rd/threshold
  is 2.67–3.12 there. Two direction traps recur: quoting
  Hajir–Maire/HMR caps (α(0) ≤ 78.427) as finiteness
  evidence inverts the inequality, and merging the
  78.427 (α(0) cap, ramified constructions) and 92.4
  (Martinet unramified counterexample) bands overstates
  the kill reason at t11, the one field between them.
- Rule: any future finiteness-threshold claim states the
  threshold constant, the signature ratio τ, and
  rd_K/threshold as a number in the same sentence;
  "plausible range" without that ratio is not a claim.
  HM/HMR numbers are quoted only as caps on α(0)
  (method-killing direction), Martinet 92.4 only as the
  unramified-counterexample cap, and the t11 band
  distinction in §3 is preserved when either is cited.
  Before staffing a literature check, grep drafts/ for
  the discharged sheet — a kill on record is cited, not
  re-derived.
- Expected effect: §3.1/R1.2-style slots stop being
  re-staffed per field or per swarm; GS numbers keep the
  finiteness hypothesis with a per-field cited kill
  behind it; effort stays on the C13 c ≥ 2 literature
  check, Slot V coord-0 contingency, immunity scoping,
  and Jason-gated certify pricing — the only δ_class
  paths whose arithmetic can pay.
