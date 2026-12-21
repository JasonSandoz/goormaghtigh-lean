# Finiteness threshold (literature) — Odlyzko/Hajir–Maire vs our root discs: KILL everywhere

Date: 2026-12-20 (H2 swarm54 6/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Literature check only — it
authorises no run and lands no δ_class bound.

This discharges the §3.1 literature check of
`gs_delta_class_c13_exec.md` (and its C19 mirror), and the
"finiteness thresholds" bullet of `delta_class_queue_v3.md` §3.
Kill criterion on record there: threshold ≤ root disc, or
threshold above root disc only under GRH ⇒ 2-tower finiteness
stays an unproved hypothesis in every GS sentence.

## 0. Verdict

**Kill, at every field, by a factor of ~3 — and the GRH
version kills too.** The best known unconditional
root-discriminant threshold for infinite unramified towers at
our signatures is ≈ 23–24, against root discriminants
63.48 (t9), 67.36 (C13), 73.72 (t10), 171.25 (C19). Even the
GRH-conditional Odlyzko threshold is ≈ 47–49, still below
every one of those root discs — so GRH-Odlyzko is not merely
circular here (queue v3 §3), it is also numerically
insufficient. The companion-sheet phrase "within plausible
range of known thresholds" for t9/C13/t10 is folklore and is
superseded by the table in §2: those fields sit ~2.7–3.1×
above the unconditional threshold and ~1.3–1.5× above the
GRH threshold. No root-discriminant argument in the
literature proves, or comes close to proving, finiteness of
any of our 2-towers. Finiteness remains a named unproved
hypothesis in every GS δ_class sentence, exactly as the
ceilings in queue v3 §0 already require.

## 1. The threshold theorem (Odlyzko–Poitou, asymptotic)

For a number field K of degree n = r1 + 2r2, root
discriminant rd_K = |d_K|^{1/n}, the sharpest known
asymptotic lower bounds (Stark's method, refined by
Odlyzko, Serre, Poitou; constants unchanged since the
mid-1970s) are, as n → ∞,

  rd_K ≳ B^{r1/n} · A^{2r2/n},

- unconditional: A = 4πe^γ ≈ 22.3816,
  B = 4πe^{1+γ} ≈ 60.8395;
- under GRH: A = 8πe^γ ≈ 44.7632,
  B = 8πe^{γ+π/2} ≈ 215.3325

(γ = 0.5772…; Rouse–Thorne 2014, eq. (1.1), "the sharpest
known bounds, due to Poitou [1977] (see also Odlyzko
[1990])", with error term O(n^{−2/3}); Hajir–Maire 2001/2002
state the same constants and that the resulting lower bound
on Martinet's α(t) "is essentially all that is known").

Why this is the finiteness threshold: rd is constant in
unramified extensions, so an infinite unramified 2-tower
over K produces fields of arbitrarily large degree with
rd = rd_K. If rd_K were below the asymptotic bound for the
tower's signature ratio, that is impossible for large
degree, so the tower is finite. Our base fields have
signature (1, t−1), degree n = 2t−1. In the tower the unique
real place either stays real in every layer (infinity type
τ = r1/n = 1/(2t−1) preserved, the narrow-tower case) or
complexifies at some layer (τ = 0 thereafter, the ordinary
class-group tower relevant to d = dim Cl_K[2]). Both cases
are covered by evaluating the bound at τ = 1/n (the larger,
more favourable value) and at τ = 0 (value A). Explicit
non-asymptotic Odlyzko tables (finite-degree versions) have
error terms making them weaker, not stronger; since tower
degrees are unbounded, the asymptotic liminf statement is
the operative one and no finite-degree table rescues this.

## 2. Numbers vs our fields

Root discs from `delta_class_queue_v3.md` §0. "Threshold"
= B^{1/n}A^{1−1/n} at τ = 1/n (favourable case; τ = 0 gives
22.38 unconditional / 44.76 GRH, worse for us).

| field | n | rd_K | uncond. threshold | rd/threshold | GRH threshold | rd/GRH-threshold |
|---|---|---|---|---|---|---|
| t9  | 17 | 63.48  | 23.74 | 2.67 | 49.10 | 1.29 |
| C13 | 25 | 67.36  | 23.30 | 2.89 | 47.67 | 1.41 |
| t10 | 19 | 73.72  | 23.59 | 3.12 | 48.62 | 1.52 |
| C19 | 37 | 171.25 | 22.99 | 7.45 | 46.70 | 3.67 |

Every other GRH-conditional field in queue v3 §0 has
rd ≥ 84.14 (t11) up to 160.12 (t18), so the kill there is
a fortiori and needs no separate row. Reading the table in
the direction the companion sheets set up: we needed a cited
unconditional threshold **above** rd_K (e.g. > 67.36 at
C13); the cited threshold is 23.30. Shortfall is not a
rounding or error-term issue — it is a factor ~2.9 in rd,
i.e. the discriminant bound would need to improve by
~2.9^25 ≈ 10^11.6 at C13's degree. Under GRH the shortfall
is still a factor 1.41 at C13 (and GRH is circular here in
any case: it already gives the computed class group).

## 3. The other direction: Hajir–Maire caps how far this could ever go

Hajir–Maire (and Martinet before them) bound the threshold
from above by constructing infinite towers of small root
discriminant; these are upper bounds on Martinet's constant
α(0) (totally complex liminf), not finiteness tools:

- Martinet 1978: infinite **unramified** 2-tower, totally
  complex, rd ≈ 92.4 ⇒ α(0) < 92.4.
- Hajir–Maire 2001/2002: tamely ramified towers,
  α(0) < 83.9, then α(0) < 82.2.
- Hajir–Maire–Ramakrishna 2019 ("cutting towers"): current
  record α(0) ≤ 78.427.

So current knowledge is 22.38 ≤ α(0) ≤ 78.427
(44.76 ≤ α(0) under GRH). Consequences, stated carefully:

- **C19 (rd 171.25) and every field with rd > 92.4**
  (t12, t14, t15, t16, t17, t18, C19): no criterion of the
  form "rd below X ⇒ finite unramified tower", applied to
  totally complex layers, can ever apply — Martinet's
  example is a counterexample for any X > 92.4, and an
  Odlyzko-type α(0) lower bound above 78.427 is outright
  false. Finiteness at these fields, if ever proved, must
  use structure of K beyond its root discriminant. (This
  does not suggest their towers are infinite; it kills one
  proof method.)
- **t9, C13, t10 (rd 63–74 < 78.427):** not ruled out by
  the constructions — α(0) could in principle exceed
  73.72 — but proving α(τ) > 63–74 would be a near-optimal
  determination of Martinet's constant, an open problem
  where the lower bound has not moved since Poitou/Odlyzko
  in the 1970s and even GRH only reaches ~48. This is not
  a literature lookup or a feasible project slot; it is
  comparable in difficulty to the constants problem itself.
  Do not staff it.

## 4. Consequences for the δ_class queue

1. §3.1 of the C13/C19 GS sheets is discharged with the
   kill outcome: finiteness stays unproved; every GS
   δ_class number keeps "conditional on 2-tower finiteness
   (unproved)" in the same sentence (queue v3 §0/§5
   ceilings unchanged, now with a cited reason rather than
   folklore).
2. Nothing here moves any GRH label, shave number, or queue
   order. Finiteness alone would close nothing anyway
   (d_GS > B at every field; it only de-conditions a shave
   already landed).
3. Reopening criterion: a cited theorem giving
   α(τ) > rd_K for a specific field's τ ∈ {0, 1/(2t−1)}
   unconditionally — i.e. a post-1970s improvement of the
   Odlyzko–Poitou constants by a factor ≥ 2.7, or a
   finiteness proof using extra structure of these specific
   fields (Galois group, splitting, genus data) with
   hypotheses verified for K. Absent that, this route stays
   killed and should not be re-staffed as a literature check
   in future swarms; cite this sheet instead.
4. Unrefereed recent claims to have proved GRH-type
   statements (seen in passing during this search) are not
   relied on and would not suffice anyway: §2 shows even
   the GRH threshold falls short at every field.

## References

- A. M. Odlyzko, Lower bounds for discriminants of number
  fields, Acta Arith. 29 (1976), 275–297; survey: Bounds for
  discriminants and related estimates for class numbers,
  regulators and zeros of zeta functions, Sém. Théorie des
  Nombres, Bordeaux (1989/1990).
- G. Poitou, Sur les petits discriminants, Sém. Delange–
  Pisot–Poitou (1977) — sharpest form of the constants.
- J. Martinet, Tours de corps de classes et estimations de
  discriminants, Invent. Math. 44 (1978), 65–73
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
  https://msp.org/pjm/2014/271-1/pjm-v271-n1-p11-p.pdf

## Friction footer

- Trouble: the queue sheets framed t9/C13/t10 root discs
  (63–74) as "within plausible range of known thresholds",
  which invites repeated literature-check slots; in fact
  the unconditional threshold at our signatures is ~23 and
  even the GRH threshold is ~48, so the gap is a factor
  ~3 / ~1.4 respectively — the folklore phrasing confused
  "smallest root discs in our table" with "close to the
  Odlyzko bound". A second trap is direction: Hajir–Maire
  is an upper-bound construction (α(0) ≤ 78.427), and
  quoting it as a finiteness threshold would invert the
  inequality.
- Rule: any future finiteness-threshold claim must state
  the threshold constant, the signature ratio τ it applies
  at, and rd_K/threshold as a number, in the same sentence;
  "plausible range" without that ratio is not a claim.
  Hajir–Maire/HMR numbers may only be quoted as caps on
  α(0) (method-killing direction), never as evidence for
  finiteness.
- Expected effect: §3.1-style literature checks stop being
  re-staffed per field; GS claims keep the finiteness
  hypothesis with a cited kill behind it; effort stays on
  the shave (Route A/B), quotient certify (Jason-gated),
  and immunity routes, which are the only δ_class paths
  whose arithmetic can pay.
