# swarm104 paper-check 3b — Odlyzko / analytic index at t9: CITED KILL, no bound

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS run.
Sources read: `drafts/swarm103_delta_routes_audit.md`,
`drafts/design_delta_class_fix.md`, plus repo grep for the cited
sources and the two repo sheets that already evaluated them
(`drafts/finiteness_thresholds_odlyzko.md`,
`drafts/pdf_breakthroughs.md` §B4 / `drafts/kappa_interval.py`),
and `drafts/delta_certify_verdict.md` for accounting.

## Naming correction (brief conflates two lanes)

Design §2 splits what the brief calls "3b (cited Odlyzko at t9)"
into two distinct paper checks, and swarm103 preserves the split:

- **3b** = analytic index bound: prove relation-lattice saturation
  index `[R_true : R]` odd via an unconditional analytic upper bound
  for `h_K * R_K` (Louboutin-type), reopening only if a cited bound
  evaluated at the field shows **index < 2** (design §2 Route 3b).
- **3c** = Odlyzko/Diaz-y-Diaz maximal unramified 2-extension degree
  at t9 root discriminant 63.48, dead if it cannot exclude
  `dim Q[2] >= 3` beyond computed (design §2 Route 3c;
  swarm103 route 3a).

Both are answered below; neither bounds `delta_class` at t9.
Quoting either as "the Odlyzko check" without 3b/3c + mechanism
repeats the numbering friction swarm103 flagged.

## t9 accounting frame

t9: deg 17, signature (1,8), root disc 63.48, computed `clgp=[2]`,
honest slack **B=2** (design §0 table, sole quotable source).
`delta_class = dim Cl_S(K)[2]_true - (computed contribution)`;
target was `delta_class <= 2`, i.e. excluding 3 independent extra
(S-)quadratic characters. A WEAK `delta_class<=2` would in any case
never de-condition a cond2 row (design §0 ceiling 1).

## 3b verdict: kill by ~12 orders, on repo-measured numbers

The only evaluation of the analytic bound at t9 on record in the
repo is `drafts/pdf_breakthroughs.md` §B4, from
`drafts/kappa_interval.py` (EXIT:0 there): **Louboutin bound /
kappa_true = 2.7e12 at t9, versus need < 4** (h=2 ground truth;
certificate needs bound/kappa_true < 8/h_true). The formula used is
recorded in `drafts/theories/t24.md` §1 and `kappa_interval.py`
header: `kappa_K <= (e log|D_K| / (2(n-1)))^{n-1}`.

Consequence for 3b: an analytic upper bound overshooting the true
residue by a factor 2.7e12 cannot force a saturation index < 2
(nor < 4 under the h-accounting variant); it is short by roughly
twelve orders of magnitude, not by a constant-factor refinement.
No cited evaluation in the repo shows index < 2 at t9 or anywhere
else; the design's own prior assessment ("too weak at these root
discriminants 63-171", design §2 Route 3b, §3 killed list) is
confirmed numerically at t9. **3b is a filed kill, not a bound:**
it gives no upper bound on `delta_class` versus slack 2.

Citation scope, honestly: the repo does **not** contain a primary
Louboutin citation (no paper, theorem number, or hypothesis check);
`t24.md` gives the formula plus secondary URLs only. So the kill
rests on a repo-measured ratio using the textbook-form bound, not
on a verified primary-source quote. That is enough to kill the
lane as staffed (a sharper cited variant would need to improve the
bound by >1e12 at t9, and none is cited in-repo), but the exact
primary statement is **unverified** — see fetch list below. No
citation is invented here to fill that gap.

## 3c verdict: kill — threshold is asymptotic, wrong shape, too small

Repo-cited source: `drafts/finiteness_thresholds_odlyzko.md`
(swarm66), §1: Odlyzko–Poitou asymptotic root-discriminant lower
bound `rd_K ≳ B^{r1/n} A^{2r2/n}` with unconditional
A = 4πe^γ ≈ 22.3816, B = 4πe^{1+γ} ≈ 60.8395; GRH
A ≈ 44.7632, B ≈ 215.3325 — as recorded there from Rouse–Thorne
2014 eq. (1.1) ("the sharpest known bounds, due to Poitou [1977]
(see also Odlyzko [1990])", error term O(n^{-2/3})). References as
listed in that sheet: Odlyzko, Acta Arith. 29 (1976) 275–297;
Poitou, Sém. Delange–Pisot–Poitou (1977). These are repo-recorded
citations, quoted at that scope; the primary texts were not
re-fetched in this light lane.

Evaluated at t9 (that sheet §2): unconditional threshold **23.74**
vs rd_K **63.48** (ratio 2.67); even GRH threshold **49.10**
(ratio 1.29) is below rd_K, and GRH-Odlyzko would be circular
anyway. Three independent reasons this does not bound
`delta_class <= 2`:

1. **Wrong shape.** The cited bound is an asymptotic liminf
   statement: it can only prove tower *finiteness* when rd_K is
   below threshold. At rd 63.48 it excludes nothing finite — in
   particular it does not bound the degree of an elementary
   unramified 2-extension, so it cannot exclude `dim Q[2] >= 3`.
   (Kill as a proof route; it is not evidence such classes exist.)
2. **Too small.** Threshold would need to exceed 63.48; it is
   23.74 unconditional, 49.10 even under GRH. Shortfall factor
   2.67 (discriminant-bound improvement ~10^7.3, sheet §2).
3. **S-ramification gap.** `Q = Cl_S(K)/H_X,S` characters are
   unramified only outside S; design §2 Route 3c flags that
   tracking S-ramification is exactly where the S-tower variant
   died. The cited Odlyzko bound is for genuinely unramified
   extensions and does not apply as stated.

**Diaz-y-Diaz finite-degree tables: unverified / absent.** Grep of
the repo finds "Diaz-y-Diaz" only in the design file and swarm103
themselves — no table, paper, or evaluated maximal degree is on
record. The swarm66 sheet notes explicit finite-degree Odlyzko
tables have error terms making them *weaker* than the asymptotic
constants, so no finite-degree table rescues 3c; but the specific
Diaz-y-Diaz source the design hoped for is not in the repo and no
number from it can be quoted.

## delta_paid accounting

- **This paper check pays 0.** Neither 3b nor 3c bounds
  `delta_class` at t9 (or any field); no GRH label moves because
  of anything in this file.
- **t9 itself is already paid by a different artefact, do not
  double-count:** `drafts/delta_certify_verdict.md` records
  `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`,
  EXIT:0 (run 50854840015), hence `delta_class(t9)=0 <= B=2`,
  monitor line `delta_paid=1` (one field). swarm103's
  `delta_paid=0` is superseded for t9 by that verdict; quote the
  verdict, not swarm103, for t9 status. This also makes 3b/3c at
  t9 moot as live work — their only remaining value is as filed
  kills preventing re-staffing at t12+ (where rd is larger and
  both bounds are strictly worse; cf. Louboutin ratio 6.8e17 at
  t12, pdf_breakthroughs §B4).
- All other GRH-conditional fields: unchanged by this file;
  `delta_class` still unbounded there, GRH labels retained.

## What to fetch if anyone wants the primary citations on record

Not needed to sustain the kill; needed only to upgrade repo-measured
/ repo-recorded citations to verified primary quotes:

1. Louboutin explicit residue bound: exact paper + theorem number,
   hypotheses (signature/degree range), confirming
   `kappa_K <= (e log|D_K|/(2(n-1)))^{n-1}` form used in
   `kappa_interval.py`.
2. Diaz-y-Diaz explicit discriminant tables: exact paper/table,
   unconditional vs GRH columns, signature ratio r1/n = 1/17 (and
   multiples for extension degrees 2,4,8), to confirm on paper
   that maximal unramified degree at rd 63.48 is not bounded
   below 2^3 beyond computed.
3. The saturation-index link for 3b: a cited statement connecting
   an `h_K R_K` upper bound to `[R_true : R]` for the specific
   relation lattice — design §2 asserts the mechanism; no cited
   formula is in the repo.

Until fetched, items 1–3 are unverified leads, and any future
reopening of 3b/3c must start from a cited bound beating the
numbers above (index < 2, resp. threshold > rd_K), not from
re-running this check.

RESULT swarm104_paper3b_odlyzko_t9 verdict=cited_kill_3b_and_3c louboutin_ratio_t9=2.7e12_need_lt4 odlyzko_thr_t9=23.74_rd=63.48 grh_thr=49.10 diaz_y_diaz=unverified_absent bounds_delta_class_t9=no slack_B=2 delta_paid_this_check=0 t9_paid_by=bnfcertify_cert1
EXIT:0

## Friction footer

- Trouble: brief said "3b (cited Odlyzko)" but design 3b is the
  Louboutin analytic index and Odlyzko degree is 3c — bare lane
  numbers keep colliding across briefs (same failure swarm103
  flagged for R-numbers). Rule: briefs quote lane + mechanism +
  field ("3b analytic-index t9" / "3c Odlyzko-degree t9"); this
  file answered both rather than guessing, at the cost of one
  wider sheet.
- Trouble: swarm103 (`delta_paid=0`, t9 live) and
  `delta_certify_verdict.md` (t9 cert=1, delta_paid=1) contradict
  on t9 status with no supersession marker in swarm103. Rule:
  when a cert RESULT lands, fold a one-line supersession into the
  latest audit sheet same turn; agents must grep for cert verdicts
  before quoting delta_paid from any audit.
- Trouble: design named "Odlyzko/Diaz-y-Diaz tables" as if a
  citable source existed; repo contains no Diaz-y-Diaz source at
  all, and no primary Louboutin citation. Rule: design sheets
  mark each named source as in-repo-cited or fetch-needed at
  writing time, so paper-check lanes don't spend their budget
  discovering the citation was never landed.
- Measure: 3b/3c not re-staffed at any field unless a cited bound
  beats index<2 / threshold>rd_K on paper first; delta quotes
  for t9 cite the certify verdict, never swarm103.
