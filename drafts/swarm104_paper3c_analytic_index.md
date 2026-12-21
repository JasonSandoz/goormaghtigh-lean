# swarm104 — paper check: analytic index bound (cited kill)

Date: 2026-12-21. Light paper check only: no git, Lean, CAS, GHA, or
heavy job. Sources read: `drafts/swarm103_delta_routes_audit.md` and
`drafts/design_delta_class_fix.md` (§0 table, §2 Route 3b). External
citations below were retrieved and checked this run; no citation is
quoted from memory.

Naming flag (friction, again): this lane was tasked as "3c (analytic
index)", but in `design_delta_class_fix.md` the analytic-index check is
**Route 3b** and 3c is the Odlyzko/Diaz-y-Diaz generation-quotient
check; swarm103 likewise lists analytic index as its item (b) and
Odlyzko as (a). This file discharges the **analytic-index** check only.
It says nothing about the Odlyzko generation check, which remains a
separate lane. Quote mechanism, never bare number.

## Verdict

**Cited kill, all 11 GRH-conditional fields.** The cited unconditional
analytic bounds resolve `h_K R_K` only within a window of ~73.5 bits
at the best field (t9) and up to ~194 bits at C19, against a needed
resolution of <1 bit (index < 2, saturation/STRONG reading) or at most
`B_t` bits (WEAK slack reading, `B_t` = 2..9). The direct class-number
bound extracted from the same inputs gives
`dim_{F2} Cl_K[2] <= ~73` at t9 versus slack `B=2` — an excess of ~71
bits, growing to ~185 bits at C19. No field is within two orders of
magnitude (in bits) of closing. `delta_paid=0`; GRH labels unchanged
everywhere; nothing here de-conditions any cond2/sigma row (that would
need `delta_class=0` regardless).

## Direction correction to design §3b (load-bearing)

Design §3b phrases the saturation test as comparing the computed
product against "an unconditional analytic upper bound for `h_K R_K`"
and reopening if "index < 2". That direction cannot work. In Buchmann's
algorithm the tentative `\hat h`, `\hat R` are integral multiples of the
true `h`, `R`, and the halting criterion is `\hat h \hat R < 2 h R`,
i.e. one needs a **lower bound** on (or factor-2 approximation to) the
true product `hR`, not an upper bound [BF, §1]. An upper bound `U >= hR`
bounds the index `I = \hat h\hat R / hR` only from below. The known
factor-2 residue approximation is GRH-conditional [BF, Thm 1, assuming
GRH for `zeta_K` and `zeta_Q`] and is therefore circular here, exactly
like the Bach generation bound. So the only unconditional analytic
inputs available to this lane are explicit two-sided residue bounds,
evaluated next; their window width is the resolution limit.

## Cited bounds used

1. Analytic class number formula:
   `kappa_K = 2^{r1} (2pi)^{r2} h_K R_K / (w_K sqrt|d_K|)`, `kappa_K`
   the residue of `zeta_K` at `s=1` [GL, eq. (1)].
2. Louboutin upper bound, unconditional, `n >= 2`:
   `kappa_K <= (e log|d_K| / (2(n-1)))^{n-1}` [GL, Remark 4, eq. (2),
   citing Louboutin, J. Number Theory 85 (2000), 263–282].
3. Friedman regulator lower bound: `R_K / w_K >= 0.09058`
   [GL, §3, citing Friedman, Invent. Math. 98 (1989), 599–622, Thm B];
   GL's derived form is `kappa_K >= 0.36232 / sqrt|d_K|` [GL, eq. (22)].
   (GL also discuss a Stark-type lower bound, but flag concerns about a
   constant in its proof [GL, Remark 4 and Remark 13]; it is not used
   here, so this kill does not rest on it. Even taken at face value its
   `g(n)=n!` case — the case for a non-normal-tower field — is weaker
   than (3) at these degrees, so it would not change the verdict.)
4. Buchmann halting criterion and GRH-conditionality of the residue
   approximation [BF, abstract, §1, Thm 1].

Field inputs are exactly the design §0 honest table: degree
`n = 2t-1`, signature `(r1, r2) = (1, t-1)`, `log10|d_K|`, honest slack
`B`. Roots of unity: `w_K = 2`, since `phi(m)` odd forces `m <= 2` and
`[Q(zeta_m):Q] = phi(m)` divides the odd degree `n`. Hence
`R_K >= 2 * 0.09058 = 0.18116` and the class number formula collapses to

```text
h_K R_K = kappa_K * sqrt|d_K| / (2pi)^{r2}  <=  U   (Louboutin)
h_K     <= U / 0.18116,     dim_{F2} Cl_K[2] <= log2 h_K.
```

`delta_class <= dim Cl_S(K)[2] <= dim Cl_K[2]` (S-quotient only helps;
no computed-contribution subtraction is taken, so the t9 `clgp=[2]`
accounting flag is moot — subtracting at most 1 bit changes nothing
against a 71-bit excess).

## Evaluation, all fields (inputs rounded as in design §0; last digit not load-bearing)

| field | n | B | log10\|d_K\| | log10 U (hR upper) | log2 h_K <= | excess over B (bits) |
|---|---|---|---|---|---|---|
| t9  | 17 | 2 | 30.64 | 21.38 | ~73.5  | ~71  |
| t12 | 23 | 2 | 45.46 | 31.79 | ~108.1 | ~106 |
| t11 | 21 | 4 | 40.43 | 28.26 | ~96.3  | ~92  |
| t18 | 35 | 4 | 77.16 | 53.96 | ~181.7 | ~177 |
| t10 | 19 | 5 | 35.48 | 24.78 | ~84.8  | ~79  |
| t14 | 27 | 5 | 55.76 | 39.00 | ~132.0 | ~127 |
| t15 | 29 | 7 | 60.06 | 42.01 | ~142.0 | ~135 |
| t17 | 33 | 7 | 71.72 | 50.16 | ~169.1 | ~162 |
| t16 | 31 | 8 | 66.34 | 46.40 | ~156.6 | ~148 |
| C13 | 25 | 8 | 45.71 | 31.88 | ~108.4 | ~100 |
| C19 | 37 | 9 | 82.64 | 57.78 | ~194.4 | ~185 |

Slack comparison: the tightest fields by slack (t9/t12, B=2) are also
where the bound is least bad in absolute terms only at t9, and it still
misses by ~71 bits — i.e. the analytic bound permits a 2-rank defect
roughly `2^71` times larger (as an index) than the slack allows. Larger
`B` at larger fields does not help: the bound degrades faster than `B`
grows (size binds, not B, as design §5 already warned). The two-sided
window for `hR` from bounds (2)+(3) has the same width in bits
(`log2(U/0.18116)`), versus the <1-bit window the index<2 saturation
test needs; and since the computed product `\hat h \hat R` is not in
either source file, no index value itself can even be formed from
these inputs — the window width alone already kills the route.

Scope of the kill, stated honestly: this kills the **cited**
Louboutin/Friedman analytic-index lane (design Route 3b as specified,
"Louboutin-type explicit bounds"), at every field, with ~71+ bits of
margin. It is not a theorem that no analytic method could ever work.
Reopening condition, unchanged in spirit from design §3b but with the
direction fixed: a cited **unconditional** lower bound for `kappa_K`
(or approximation to `log(hR)` with rigorous error `< (1/2) log 2` in
the sense of [BF, §1 n.1]) evaluated at a named field showing
`\hat h \hat R < 2 h R` — or, for the WEAK reading, a cited direct bound
`log2 h_K <= B_t + (computed contribution)` — plus, for the saturation
reading, the generation term (design 3b(iii)), which this lane does
not touch. GRH-conditional residue bounds do not count (circular).

## delta_paid accounting

- `delta_paid=0`. No part of `delta_class` is paid at any of
  t9–t12, t14–t18, C13, C19 by this check; it is a kill, not a bound
  that closes anything.
- `delta_unit=0` (prior sweep) and Slot V identification (`s=0`) remain
  as before and are not re-sold here.
- Live routes after this kill are unchanged from swarm103: t9 diag
  certify cap1800 (Jason D1), t10 quotient cap900 (Jason D2), the
  remaining paper lanes (Odlyzko generation at t9; Shafarevich
  correction / finiteness thresholds), and deferred R6. t12 still has
  no live route except R6 or a new method. Analytic index joins the
  killed list with a cited evaluation on file, so it should not be
  re-proposed without meeting the reopening condition above.

## References (as retrieved)

- [GL] S. R. Garcia and E. S. Lee, "Unconditional explicit Mertens'
  theorems for number fields and Dedekind zeta residue bounds",
  Ramanujan J. 57 (2022), 1169–1191; arXiv:2007.10313. Eq. (1),
  Remark 4 eq. (2), §3 eq. (22), Remark 13.
- Louboutin, "Explicit bounds for residues of Dedekind zeta functions,
  values of L-functions at s = 1, and relative class numbers",
  J. Number Theory 85 (2000), 263–282 — as cited in [GL, ref. 19].
- Friedman, "Analytic formulas for the regulator of a number field",
  Invent. Math. 98 (1989), 599–622 — as cited in [GL, ref. 8].
- [BF] K. Belabas and E. Friedman, "Computing the residue of the
  Dedekind zeta function", arXiv:1305.0035. Abstract, §1, Thm 1.

RESULT swarm104_paper_analytic_index verdict=cited_kill fields=11 best=t9_log2h_le_73.5_vs_B2 excess_bits_min=71 delta_paid=0
EXIT:0

## Friction footer

- Trouble: the task label "3c (analytic index)" collides with design
  Route 3c = Odlyzko generation and swarm103's (a)/(b) ordering — the
  same bare-number collision swarm103 flagged for R2/R4/R6, now inside
  the paper bundle itself. Rule: briefs quote mechanism + field
  ("analytic-index paper check", "Odlyzko-generation paper check at
  t9"), never "3b/3c" alone; this file's name keeps the tasked label
  but its first section records the mapping.
- Trouble: design §3b stated the analytic test with the bound in the
  wrong direction (upper bound on `hR` for an index<2 test), which
  would have let a future lane "evaluate Louboutin" and report a
  meaningless ratio. Rule: any index/saturation claim must state
  which side of `hR` is bounded and check it against the Buchmann
  criterion `\hat h \hat R < 2 h R` before numbers are quoted.
- Measure: analytic-index lane now has a cited kill on file (this
  file); remaining paper lanes return cited verdicts or expire as
  kills in one swarm; `delta_paid` stays 0 in every quote until a
  cert=1 RESULT lands.
