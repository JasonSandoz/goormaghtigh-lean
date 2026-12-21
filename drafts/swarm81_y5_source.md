# swarm81 8/10 — Y5 Le/He source acquisition plan + shape-risk checklist

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/dispatch
run for this sheet. Parent: `drafts/swarm80_yuan_y5y6.md` §2 (Y5 =
`le_lemma_audit`, 🔍 M) + §3 step 1 (Y5 source acquisition, parallel
read-only). This sheet discharges nothing and verifies no shape; it
pins the bibliography (one level better than swarm80, which had only
in-repo citations), names the cheapest acquisition routes in order,
and turns swarm80 §2.2 into an answer sheet with cite slots. Y5 stays
open until §3 below is filled from a text in hand.

## 0. Target shape (verbatim, to be verified — not assumed)

From `pell1.lean:163-166` (`no_solution_of_le`, hypothesis `hle`;
doc comment `:156-162`, header `:14-17`):

```lean
∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
  repunit x 3 = repunit y (2 * k + 1) → 1 < Nat.gcd x y ∧ ¬ y ∣ x
```

with `repunit base digits := ∑ i ∈ Finset.range digits, base ^ i`
(`pell1.lean:21`, local def). Consumption: Pell branch gives
`y ∣ x ∨ y ∣ x+1`; first contradicts `¬ y ∣ x`, second forces
`gcd x y = 1`, contradicting `1 < gcd x y`. Both conjuncts are
load-bearing; a source giving only one does not close Y4's glue.
Obligation row 73 (`OBLIGATIONS.md:2297`): OPEN-PUBLISHED.

## 1. Bibliographic pins

In-repo (pre-existing): "He 2009, Lemma 4, after Le, J. Reine Angew.
Math. 543 (2002), 187–192" (`pell1.lean:156-157`); Yuan 2005, JNT 112,
20–25 (swarm80 §2.1). No text of any of the three is in this repo
(swarm80 grep; re-grep this run: only citations).

Externally verified this run (web search, secondary reference lists —
titles/journals/pages, **not** lemma statements):

| # | Pin | Source of pin |
|---|-----|----------------|
| L1 | Le, M.-H., "Exceptional solutions of the exponential Diophantine equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)", J. reine angew. Math. 543 (2002), 187–192 | Bull. Aust. Math. Soc. reference list (Cambridge Core) |
| L2 | Le, M.-H., "On the Diophantine equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)", Trans. Amer. Math. Soc. 351 (1999), 1063–1074 | same reference list — **new**: the gcd/y∤x result may originate here, not L1; check which paper He Lemma 4 actually cites |
| L3 | Le, M.-H., "On Goormaghtigh's equation …", Acta Math. Sinica (Chinese Ser.) 45 (2002), 505–508 (in Chinese) | same; last resort only |
| H1 | He, B., "A remark on the Diophantine equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)", Glas. Mat. Ser. III 44 (2009), 1–6 | same reference list. **This is the "He 2009" of `pell1.lean`** — 6 pages, Lemma 4 inside |
| Y1 | Yuan, Pingzhi, "On the Diophantine equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)", J. Number Theory 112 (2005), 20–25, doi:10.1016/j.jnt.2004.12.002, MR 2131139 | Wikipedia/hellenicaworld reference list |

One secondary transcription of the Le statement surfaced (treat as a
lead to verify, **not** evidence): a paper citing "[7, Theorem]"
states: if `(x,y,3,n) ∉ {(5,2,3,5), (90,2,3,13)}` solves the
Goormaghtigh equation (context: `x>y>1`, `n>m>2`), then
`gcd(x,y) > 1` and `y ∤ x` (the ∤ glyph was dropped in text
extraction; direction unreadable from the snippet alone). If that
transcription is faithful, `hle` follows by restriction
(y≥3 excludes both known solutions; n=2k+1, k≥2 gives n≥5 odd) and
several §3 risks collapse. Which of L1/L2 is "[7]" there is unknown —
do not cite this sheet for the statement.

## 2. Acquisition routes, in order, with stop rules

Cheapest first; stop as soon as a route yields a citable text
(statement + proof ingredients). Record for each attempt: date,
route, exact identifier used, outcome (got / paywalled / absent) —
in the Y5 follow-up sheet, not from memory.

1. **H1 via Glasnik Matematicki archive (try first).** Glasnik is
   published by Univ. of Zagreb; back volumes are posted as PDFs on
   the journal site (search surfaced e.g. vol. 46(66)(2011) PDFs
   under `web.math.pmf.unizg.hr/glasnik/…`). Navigate the archive
   index to vol. 44 (2009), pp. 1–6 — do not construct/guess the
   PDF URL; follow index links. 6 pages: Lemma 4's statement and
   its cited source for Le are both likely on pp. 1–3. This single
   fetch may answer §3 rows 1–5.
2. **L1/L2 via publisher / library.** J. reine angew. Math. (de
   Gruyter) and Trans. AMS (AMS) are normally paywalled; check
   open-access status via DOI lookup / Crossref / Semantic Scholar
   / zbMATH Open (zbMATH indexes both, often with review text that
   restates main theorems — a review restatement counts as a
   faithful secondary transcription for shape purposes if it states
   hypotheses explicitly). MathSciNet review (MR) likewise.
3. **Secondary transcriptions in citing papers.** Search exact
   phrases: `"gcd(x, y) > 1" Goormaghtigh Le`, `"exceptional
   solution" "(x^3-1)/(x-1)"`. Citing papers that restate Le's
   theorem with full hypotheses (like the §1 lead) are acceptable
   for the *shape* audit; proof-ingredient inventory (§3 row 6)
   still needs H1 or L1/L2 itself. Prefer ≥2 independent
   transcriptions agreeing before marking any §3 row answered
   from secondary sources alone.
4. **Y1 via DOI** `10.1016/j.jnt.2004.12.002` (Elsevier, paywalled
   expected). Yuan is the headline odd-n theorem, not the lemma;
   needed only if Y7 route choice wants Yuan's proof structure or
   if H1 turns out to cite Yuan for Lemma 4. Lower priority than
   H1/L1/L2.
5. **Jason / library request.** If 1–3 fail: this is a Jason
   decision point (institutional access, ILL, or author copy).
   Present the exact pins from §1; do not substitute reconstructed
   statements. First Y5 deliverable may legitimately be "pins +
   routes exhausted" (swarm80 §2.1).

Stop rules: no Sci-Hub-type sources; no reconstructing statements
from memory or from `pell1.lean`'s comment (that is the thing being
audited); a paywall abstract that omits hypotheses does not answer
§3. Downloaded PDFs are not committed to the repo without Jason
approval (copyright + nothing-pushed rule); cite page/line in the
audit sheet and keep the file outside the tree or in drafts only
as Jason directs.

## 3. Shape-risk checklist — answer sheet

Copy of swarm80 §2.2, one row per risk, with the answer format the
auditor must produce. Every row: `ANSWER: … / CITE: <paper> p.<n>
<lemma/line> / EFFECT ON hle: none | weaken | split | Y7a-case`.
No row may be answered from this sheet or from `pell1.lean`.

- [ ] **R1 Exceptional-solution side conditions.** Definition of
      "exceptional" in L1/H1 verbatim. Extra hypotheses? (n
      composite? x,y coprime a priori? exclusion of a parametric
      family beyond the two known solutions?) Note the §1 lead
      suggests exceptional = "not (5,2,3,5)/(90,2,3,13)" — verify.
- [ ] **R2 k/n range.** Does the source need n≥7, n odd, n prime/
      composite split, or cover all n>3? `hle` needs n=2k+1, k≥2
      (n≥5 odd). If n=5 excluded/separate ⇒ name the finite case
      Y7a (R₃(x)=R₅(y), y≥3), do not silently absorb (swarm80).
      If source covers even n too, record it — may matter for
      R2.H2 cross-check (swarm80 §2.3).
- [ ] **R3 Letter direction (highest risk).** In source notation,
      which base is length-3 and which is length-n? Confirm
      conclusion is `¬ y ∣ x` (length-n base ∤ length-3 base),
      not `¬ x ∣ y` or `¬ y ∣ x+1`. A flipped `¬ y ∣ x+1` breaks
      Y4's glue outright. Desk leaves flip letters (cf. swarm80
      §2.2, `bgk2.lean:24` warning) — transcribe the source's
      equation with its own letters first, then map.
- [ ] **R4 gcd strength.** Exact form: `gcd(x,y)>1`, or prime
      p∣x∧p∣y with p conditions, or gcd sharing a factor with
      something else? Weaker-but-sufficient is fine; record exact.
      Also: gcd of the bases, or of (x, y) vs (x−1, y−1) etc.?
- [ ] **R5 Both conjuncts, one lemma?** gcd>1 and y∤x from the same
      Le/He lemma, or y∤x from a separate (possibly elementary)
      argument? Swarm80's mod-y² sanity check says y∤x is
      probably not elementary (m≡1 mod y is restrictive, not
      impossible) — audit confirms or refutes. If split: Y7-hard
      (gcd) + Y7-easy (∤), route (a) owes only the hard half.
- [ ] **R6 Proof-ingredient inventory (decides Y7 route).** Every
      external theorem the H1/L1/L2 proof cites: continued
      fractions (He, per `r1h1_lean_assembly.md:45` route b),
      Baker/log forms, Ljunggren-type, Catalan/Mihăilescu,
      primitive divisors (Bilu–Hanrot–Voutier), LTE, size bounds?
      Any heavy input kills route (a) descent optimism and pushes
      to route (c) Jason decision. Also locate
      `lab/round3-outside.md` §2 (descent design; swarm80 grep
      found no Le/He hits there — confirm present/absent).
- [ ] **R7 Which Le paper.** He Lemma 4 cites L1 (2002) or L2
      (1999)? `pell1.lean` says "after Le, JRAM 543 (2002)" —
      verify against H1's reference list; correct the in-repo
      citation if wrong (via the usual md/lean comment patch
      route, not this sheet).
- [ ] **R8 Y0 interaction.** Fix repunit def (swarm79 option A,
      upstream) before pinning `hle` transcription, or the audit
      transcribes against the wrong def (swarm80 §2.2 last row).
      `pell1.lean:21` local def is sum-form; source equation is
      quotient-form (x³−1)/(x−1) — the bridge is Y1
      (`repunit_three`), already in swarm78's table; confirm no
      extra side condition (x=1 excluded by y<x, y≥3 ✓).

## 4. Fallbacks if texts unobtainable

- Two independent secondary transcriptions agreeing on R1–R5
  (route 3) suffice to *staff* Y7 route (a)/(b) design work, but
  the final `hle` discharge still needs a primary text or a
  completed formalisation — quote status as
  "shape-secondary-verified, primary-unseen".
- If even transcriptions disagree on R3 (direction), Y5 blocks:
  escalate to Jason with §1 pins (route 5). Do not pick the
  convenient direction.
- R2.H2 alternative target (swarm80 §2.3): proving R1.H1.R2.H2
  directly avoids Le's exact shape but is the same mathematical
  content; not a fallback for missing texts, a staffing choice.

## 5. Deliverable / done criteria

Y5 closes when a follow-up sheet (next swarm number) contains:
(i) which text was obtained, by which §2 route, with identifier;
(ii) §3 rows R1–R8 each answered with page cites or explicitly
marked unanswerable-from-obtained-text; (iii) verdict on `hle`:
exact / weaker-sufficient / stronger-than-literature (with the
corrected statement if so); (iv) Y7 route recommendation (a)/(b)/(c)
with R6 inventory as evidence. Until then quote R1.H1 debt as
{Y7 Le, Y6b-unported} (swarm80 §3) and `hle` as unverified-shape.

## Friction footer
- Friction: swarm80 (correctly) said "no text in repo, do not
  reconstruct", but left the next agent to re-derive even the
  bibliography; in-repo citations name only journal/year/pages,
  and "He 2009" without journal/title is not directly fetchable.
  Worse, the in-repo pin may point at the wrong Le paper (L2 1999
  Trans. AMS exists and is a plausible origin; R7).
- Rule: every literature-debt row carries full pins (author,
  title, journal, vol, year, pages, DOI/MR if any) at first
  mention, plus which paper the citing source actually references
  once seen; "after X" citations are unverified until the citing
  reference list is read.
- Measure: Y5 follow-up either fills §3 with page cites or reports
  routes 1–3 exhausted with attempt log; if it re-searches the
  bibliography from scratch, this sheet failed.
- This sheet: skeleton written first, then filled; web search used
  for bibliographic pins and one flagged secondary transcription
  only — no lemma statement asserted from search snippets; no
  Lean/git/heavy CAS/dispatch; no PDFs downloaded.
FOLD: Y5 pins now fetchable — He 2009 = Glas. Mat. 44(2009) 1–6 (try Zagreb archive first, 6pp, Lemma 4); Le = JRAM 543(2002) 187–192 but Trans. AMS 351(1999) 1063–1074 may be the true origin (R7); Yuan JNT 112(2005) 20–25 doi:10.1016/j.jnt.2004.12.002. Secondary lead suggests Le shape = exceptional⇒gcd>1∧y∤x, which would imply hle by restriction — unverified, R3 direction still highest risk. §3 R1–R8 answer sheet ready; Y5 open until filled from text in hand.
