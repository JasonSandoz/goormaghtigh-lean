# Round 6 — PI report (Dr. Mara Ellison): Le/Yuan bibliography, desk value, odds, queue

Date: 2026-12-15/16. No Lean checks run by PI. Sources read this round:
He 2009 full text (open access, Glasnik site), Bugeaud–Shorey Pacific 2002 full
text (MSP PDF), Bennett–Garbuz–Marten 2020 manuscript (UBC PDF, intro +
bibliography), Fujita–Le 2024 abstract + reference list (Cambridge), Ryan 2009
(abundancy, intro), Wikipedia Goormaghtigh page, Glasnik vol.44(1) contents.
**Unread (paywalled / not obtained): Le 1999, Le 2002 (both), Yuan 2005,
Bugeaud–Shorey 2001.** Everything below about those four is via citing papers,
marked as such. Notation: literature convention x = length-3 base,
(x³−1)/(x−1) = (yⁿ−1)/(y−1), x > y > 1 unless stated; "exceptional solution"
= a solution other than (x,y,n) = (5,2,5), (90,2,13) (He's definition, p.2).

---

## 1. The Le/Yuan citation chain, nailed down

### Exact references (verified against He 2009 bibliography + Fujita–Le 2024 reference list, which agree verbatim)

1. **Le 1999.** M. Le, "On the Diophantine equation
   (x³−1)/(x−1) = (yⁿ−1)/(y−1)", *Trans. Amer. Math. Soc.* **351** (1999),
   1063–1074. (12 pp.)
2. **Le 2002a (the gate).** M. Le, "Exceptional solutions of the exponential
   Diophantine equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)",
   *J. Reine Angew. Math.* **543** (2002), 187–192. (6 pp.)
3. **Le 2002b (Chinese companion, previously unrecorded in our record).**
   M. Le, "On Goormaghtigh's equation (x³−1)/(x−1) = (yⁿ−1)/(y−1)",
   *Acta Math. Sinica (Chin. Ser.)* **45** (2002), 505–508 (in Chinese).
   He cites it for relative upper bounds x < 2^((n²−4n+6)/2),
   y < 2^((n−3)/2) on exceptional solutions (He p.2, OCR of exponents
   partially garbled — treat exact exponents as unverified). 4 pp. in Chinese;
   possibly a summary/announcement of 2002a, possibly distinct. **Unread.**
4. **Yuan 2005.** P. Z. Yuan, "On the Diophantine equation
   (x³−1)/(x−1) = (yⁿ−1)/(y−1)", *J. Number Theory* **112** (2005), 20–25.
   DOI 10.1016/j.jnt.2004.12.002, MR2131139 (Wikipedia ref list). (6 pp.)
5. **He 2009.** Bo He, "A remark on the Diophantine equation
   (x³−1)/(x−1) = (yⁿ−1)/(y−1)", *Glas. Mat. Ser. III* **44**(64) (2009),
   1–6. DOI 10.3336/gm.44.1.01. Open access; full text read this round.

### What each actually proves (per citing sources; primary texts unread except He)

- **Le 1999** (via He p.2): no exceptional solution with ω(y) > 1, where ω =
  number of distinct prime divisors. I.e. any exceptional solution has y a
  prime power. **He states explicitly: "(the reference [12] contains an
  error, one can refer to [2] for a correct version)"**, where He's [2] is
  Bugeaud–Shorey, "On the number of solutions of the generalized
  Ramanujan–Nagell equation", *J. Reine Angew. Math.* **539** (2001), 55–74 —
  **not** the Pacific 2002 Goormaghtigh paper. Correction to our record:
  the "Bugeaud–Shorey correction" is the 2001 generalized Ramanujan–Nagell
  paper. That paper is about D₁x²+D₂ = 4pⁿ-type equations (at most one
  solution per tuple, with exceptions — via later citing papers; **unread**),
  so the correction is presumably at the level of an ingredient Le 1999 used
  (a generalized Ramanujan–Nagell uniqueness statement), not a restatement
  of Le's Goormaghtigh claim. Whether Le 1999's ω(y)>1 conclusion stands as
  published modulo swapping in Bugeaud–Shorey 2001 is He's assertion, not
  independently verified by us. This matters for audit: if Le 2002 builds on
  Le 1999 + Bugeaud–Shorey 2001, the dependency tree includes a 20-page
  Baker-type paper, and "6 pp., maybe elementary" optimism drops.
- **Le 2002a** (via He p.2 and Lemma 4, p.3, quoted verbatim): "If (x,y,n) is
  an exceptional solution of equation (3) [x>y>1, n>3], then gcd(x,y) > 1 and
  y ∤ x." Note He states it for equation (3) with **n > 3, no parity
  restriction** — the lemma as quoted is parity-free. (Yuan/He only need odd
  n because the Pell step needs (n−1)/2 integral.) Nobody we read quotes
  anything else from Le 2002a: no method, no auxiliary bounds, no case split.
  The title ("Exceptional solutions…") is consistent with the lemma being
  essentially the whole content. **Method unknown: elementary vs
  linear-forms-in-logs is genuinely open from citing literature.** Indirect
  signal, weak: Bennett–Garbuz–Marten (2020) cite Le 1999, Le 2002a,
  Le 2002b, Yuan 2005 in their bibliography ([17]–[19], [30]) but never use
  or quote the lemma in the text (grep: Yuan occurs only in the reference
  list) — their small-parameter machinery (Baker–Davenport, Runge, Chabauty)
  routes around H1 rather than through Le. Fujita–Le 2024 likewise lists all
  five references; abstract gives no indication the lemma is used (their
  case (x,y) = (p^r, p^s+1) is disjoint in shape). Ryan 2009 (abundancy)
  says a short proof of a coprime-bases consequence "relies heavily on a
  theorem established by M. Le [8]" — his [8] is Le 2002a per the earlier
  search snippet; he does not quote the statement in the portion read.
  **Conclusion: Le's lemma is used, with statement quoted, only by Yuan 2005
  and He 2009 (both for exactly our H1 purpose). No later simplification,
  reproof, or survey exposition found.** Bugeaud–Mignotte–Siksek 2006
  (Fibonacci/Lucas perfect powers) does not treat Goormaghtigh; no hit
  connecting it to Le's lemma. Shorey's survey (in *Current Trends in Number
  Theory*, 2002, 185–197; cited by Bennett et al. as the survey "up to 2001
  or so") predates Le 2002a/Yuan, so cannot simplify it. **Unread** regardless.
- **Yuan 2005** (via He p.2, Wikipedia, Gallardo 2022): equation (3) with n
  odd has only (5,2,5) and (90,2,13). Method per He: Le's lemma +
  "properties of Pellian equations". He reproves the same theorem; our
  pell1.lean already formalizes the Pell half (elementary descent variant)
  conditional on Le. Yuan's own Pell treatment is **unread** and now
  unnecessary if our descent is accepted.
- **He 2009** (read in full): reproves Yuan's theorem. Structure: Le Lemma 4
  (quoted, not proved) + Pell equation (y−1)(2x+1)² − 4y(y^((n−1)/2))² =
  −3y−1 + continued-fraction/Worley–Dujella machinery to force
  x ≡ 0 or −1 (mod y), contradicting Le (x≡−1 mod y gives gcd(x,y)=1,
  contradicting gcd>1; x≡0 mod y gives y|x, contradicting y∤x). Our Outside descent
  replaces He's continued fractions entirely and is already Lean-checked
  (pell1.lean, per record). He also records Nesterenko–Shorey 1998:
  exceptional solution with n odd ⇒ n ≥ 25 (so Runge n∈{9,11,13} is far
  inside known territory mathematically; see §2).

### Audit-relevant corrections to the existing record

(a) "Bugeaud–Shorey correction" = JRAM 539 (2001) generalized
Ramanujan–Nagell, not Pacific 207 (2002). The Pacific paper (read this
round) is a different result — at most two solutions for fixed bases,
finiteness under gcd(m−1,n−1)>1 with bounded ratio — proved via Baker–
Wüstholz + Laurent–Mignotte–Nesterenko + elementary gap principle, "based
on an idea of Le" where Le = Le 1992, *Indag. Math.* 3, 185–191
(ax^m − by^n = k). It does not cite Le 1999/2002 at all (received Jan 2001).
(b) Le 2002b (Acta Math. Sinica, Chinese, 4 pp.) exists and may be a cheaper
sourcing target or a summary of 2002a; add to sourcing list.
(c) Le's lemma as quoted by He is parity-free and needs only x>y>1, n>3,
exceptional. Our conditional hypothesis `hle` should be checked against
exactly this form (coordinator/Pure to confirm pell1.lean's hypothesis is
neither stronger than needed nor mis-stated).
(d) The ω(y)>1 result (Le 1999, error + Bugeaud–Shorey 2001 patch) plus
Le 2002a's gcd conclusion are logically adjacent: gcd(x,y)>1 is weaker than
ω(y)=1-style restrictions in some directions, stronger in others. A plausible
( **speculative, marked as such** ) architecture for Le 2002a: reduce to
y = p^a via 1999, then generalized Ramanujan–Nagell uniqueness
(Bugeaud–Shorey 2001) forces the gcd conclusion. If so, Le 2002a is short
because it outsources the hard step, and formalizing it means formalizing
the relevant special case of Bugeaud–Shorey 2001 — Baker territory, not
elementary. This is the single most important thing the audit must settle,
and it cannot be settled from citing literature. **Obtaining the text is
the gate; no amount of bibliography substitutes.**

---

## 2. Duplication / desk value: Runge m∈{9,11,13} and ABC conditional finiteness

Desk tree (agent.txt + record): root R1 splits H1 (length 3 vs odd length),
H2 (length 3 vs even), H3 (both lengths ≥4), all open; proved leaves
R1.H1.R1.H1 (wrapper), R1.H1.R2.H1 (y=2 Ramanujan–Nagell, done),
R1.H2.R2.H1 ((3,4) cube argument). Correct H1 target: R1.H1.R2.H2
(y≥3, y<x, y∣x(x+1), n≥5 odd → 31∨8191), currently conditional-on-Le in
scratch (pell1.lean).

### Runge completeness for m ∈ {9,11,13} (Jay notation m = desk n, length-3 vs odd length m)

- **Closes no open leaf.** R1.H1.R2.H2 quantifies over all odd n≥5; proving
  n∈{9,11,13} complete (9,11 empty; 13 only (90,2)) leaves n≥15 untouched.
  It also does not touch H2 (even length) or H3 (both ≥4, no length-3 side).
- **Splits H1, usefully but incrementally.** Combined with case35/case37
  (n=5,7), a reduction PR could restate the H1 residue as odd n≥15. That is
  a genuine, submittable split of exactly the kind the desk rewards
  (reduction steps are the desk's currency), and it is unconditional —
  unlike everything else in our portfolio except case35/37. But be honest
  about magnitude: the residue n≥15 odd is where all the difficulty lives
  (Nesterenko–Shorey already forces exceptional n≥25 mathematically), so
  the split removes the easy end. Desk value: **moderate-low**; it will not
  be mistaken for progress on the core, and should not be sold as such.
- **Mathematically not new.** Bennett–Garbuz–Marten Thm 4 (gcd(m−1,n−1)>1,
  m≤50) already covers (3,9), (3,11), (3,13) in the literature, as does
  Yuan wholesale. Novelty is Lean-only, same status as case35/37. No
  duplication with proved desk leaves (none has fixed-n content beyond y=2).
- **Lab value exceeds desk value.** The coefficient chunk + central-binomial
  convolution (already Lean-proved in runge1.lean) is reusable infrastructure:
  per-fixed-odd-m effective finiteness for any m, with explicit ceilings,
  and the m=13 `decide +kernel` benchmark (12 s) shows the finite check is
  checker-feasible. If Le turns out Baker-type, this is our only unconditional
  H1-adjacent machinery that scales (m=15,17,… at growing but explicit cost).

### ABC Cases 1–2 conditional finiteness assembly

- **Closes and splits no desk leaf.** Every leaf is unconditional; an
  implication with abc as hypothesis discharges nothing and splits nothing
  the desk can use. Desk value: **near zero**, as the record already says.
  Do not submit as a reduction; at most a DONE note with the statement.
- **Lab value: high, and it is Jay's argument.** It certifies end-to-end in
  Lean that finiteness for *every* length pair follows from abc — strictly
  stronger than Grantham's published abc result (neither length 3 or 4).
  Caution from this round's search: Grantham's corrigendum (Integers,
  posted 2026-10-28 per search index — date as indexed, treat cautiously)
  states a Lean formalization verifying his abc argument (n≥5) exists
  externally. So "conditional abc finiteness in Lean" as a genre may already
  exist; our differentiator is precisely the length-3 (m≥6) and length-4
  coverage. The statement we certify must foreground that, or it reads as
  duplication.
- It also de-risks any future abc vendoring/library route: the implication
  is the interface. But the K wall is unchanged (classification needs
  K_{1/40} ≲ 13); conditional finiteness is a finiteness certificate, not a
  path to 31/8191.

**Portfolio honesty:** of the three current chunks, only Le (if elementary)
closes a leaf. Runge splits H1's easy end; ABC certifies a conditional
theorem. Both are worth doing — Jay's priority order is defensible — but
neither should be reported upward as desk progress toward closing H1/H2/H3.

---

## 3. Updated odds + queue

Odds are PI judgment, dissent from Rounds 3–5 noted where it persists.

- **H1 closure (R1.H1.R2.H2 unconditional) in this sprint: 20–35%.**
  Decomposition: P(obtain Le 2002a text soon) ≈ 55–70% (paywalled JRAM;
  interlibrary/author copy/Chinese companion are live routes, none tried
  yet as far as record shows). P(elementary-or-formalizable | obtained)
  ≈ 40–55%, revised down from Rounds 3–5 optimism because of the
  Le 1999-error → Bugeaud–Shorey 2001 dependency signal (§1): a short paper
  outsourcing to generalized Ramanujan–Nagell uniqueness is now a concrete
  hypothesis, not a generic worry. P(formalize | elementary) ≈ 75–90%
  (Pell half already checked; only Le remains). Skeptic/Pure/Outside ≤25%
  pre-audit remains within range; PI's earlier 30–45% is superseded.
- **Runge m∈{9,11,13} completeness certified: 65–80%.** Convolution identity
  already Lean-proved (runge1.lean check 5 clean), m=13 decide benchmarked,
  ceilings exact. Remaining risk is coefficient-chunk formalization friction
  (antidiagonal reindexing), not mathematics.
- **ABC conditional finiteness certified: 60–75%** (unchanged). abc-nat1.lean
  was one trivial error from clean with fix applied unverified; triple
  constructions + exponent chains are the bulk. Risk is formalization
  volume within check budget, not correctness (verified three ways).

### Queue after this round, by Le outcome

- **Le obtained, elementary:** (1) formalize Le, close R1.H1.R2.H2, submit;
  (2) Runge split PR (H1 residue n≥15 becomes moot for H1 but chunk still
  lands as infrastructure — deprioritize below ABC); (3) ABC assembly;
  (4) H2 residue (even n≥10) scoping — the next real leaf.
- **Le obtained, Baker-type (outsources to Bugeaud–Shorey 2001 or linear
  forms):** (1) audit exactly which special case is invoked — a restricted
  generalized Ramanujan–Nagell instance might still be elementary (e.g.
  y prime power, specific D); timebox this audit to one round;
  (2) if truly Baker, park H1 closure, submit conditional-on-Le + Runge
  split as the H1 package; (3) ABC assembly; (4) H2/H3 elementary exclusions
  become the main line; (5) revisit abc vendoring only if checker rules change.
- **Le not obtained:** (1) escalate sourcing (author request, ILL, Le 2002b
  Chinese text, Yuan 2005 — Yuan may quote more of Le's proof than He does);
  (2) in parallel, Runge completeness + ABC assembly proceed (neither
  depends on Le); (3) attempt elementary bypass of the gcd lemma directly
  (Outside/Pure, one round, kill criteria stated in advance — Rounds 3–5
  found none, so this is a bounded lottery ticket, not a plan);
  (4) H2 scoping.

Under all outcomes: full solve <1% (Skeptic <0.1%) unchanged; H2/H3 remain
open with no known elementary closure.

---

## 4. Draft record skeleton: Rounds 6–8 (coordinator fills results)

```markdown
## Rounds 6–8 (third lab session, 2026-12-15/16) — Le sourcing+audit,
## Runge coefficient chunk + m∈{9,11,13}, ABC Cases 1–2 assembly

Cast as before. Agent reports lab/round6-*.md (line counts wc-verified).
Lease held by main agent; lab scratch only. Lean check budget this session:
8 whole-file checks, coordinator-sequenced (details below).

### A. Le 2002 sourcing + audit — [OBTAINED / NOT OBTAINED]
Established before sourcing (PI round 6, citing-literature audit):
- Exact chain: Le 1999 Trans. AMS 351, 1063–1074 (ω(y)>1 excluded;
  contains an error per He 2009 p.2, correct version = Bugeaud–Shorey
  JRAM 539 (2001), 55–74, generalized Ramanujan–Nagell — NOT Pacific 2002);
  Le 2002a JRAM 543, 187–192, "Exceptional solutions of the exponential
  Diophantine equation (x³−1)/(x−1)=(yⁿ−1)/(y−1)" (lemma via He Lemma 4:
  exceptional, x>y>1, n>3 ⇒ gcd(x,y)>1 and y∤x, parity-free);
  Le 2002b Acta Math. Sinica 45, 505–508 (Chinese; relative bounds via He);
  Yuan 2005 JNT 112, 20–25 (odd n classification, Le + Pell);
  He 2009 Glas. Mat. 44(1), 1–6 (reproof, Le + continued fractions;
  full text read, open access).
- Le's lemma quoted/used only by Yuan 2005 and He 2009; no later
  simplification found (Bugeaud–Mignotte–Siksek 2006 does not treat it;
  Shorey survey 2002 predates it; Bennett–Garbuz–Marten 2020 cite but
  never use it).
- Pell half already Lean-checked conditional on Le (pell1.lean).
[Coordinator: sourcing attempts + outcome; if obtained: method
classification (elementary / outsources to Bugeaud–Shorey 2001 /
linear forms), dependency list, formalization estimate, audit verdict.
If not obtained: routes tried, next routes, Yuan/Le-2002b fallback status.]

### B. Runge coefficient chunk + m∈{9,11,13} completeness
Established before this session: convolution identity Lean-proved
(runge1.lean, check 5 clean, axioms print pending); ceilings x≤13,128,512
for m=9,11,13 (k=4,5,6; exact θ needed at k=4); m=13 decide+kernel
benchmark ≈12 s, plain decide fails, mod-prefilter useless (0/510);
per-fixed-m scope only, does not close H1; literature-covered
(Bennett–Garbuz–Marten Thm 4 / Yuan), Lean-new; desk value = H1 split
(residue odd n≥15 with case35/37), closes no leaf.
[Coordinator: coefficient chunk status, m=9/11/13 theorem statements,
checks used, log grep counts, axioms, split-PR readiness.]

### C. ABC Cases 1–2 conditional finiteness assembly
Established before this session: Jay Cases 1–2 verified three ways
(ε=1/40, 1/22; q=20/q=12 pure-ℕ forms; rad bounds; K wall quantified);
abc-nat1.lean written, 0 sorry/quotes, last check 1 trivial error,
fix applied unverified; desk-leaf value ~zero, lab value = certifying
Jay's argument (stronger than Grantham abc: lengths 3 (m≥6) and 4
included; Grantham corrigendum reports external Lean abc verification
for n≥5 — differentiator must be foregrounded).
[Coordinator: abc-nat1 recheck result, triple constructions, Case 1/2
chains, final conditional theorem statement verbatim, checks used,
log grep counts, axioms.]

### Lean checks this session ([n]/8 budget, coordinator-sequenced, logs grepped)
[Coordinator: numbered list, exit codes, error-location counts, sorry
counts in log and source, axioms where printed.]

### Updated ranked plan + odds (dissent recorded)
PI round 6: H1 closure sprint 20–35% (obtain 55–70% × formalizable
40–55% × formalize 75–90%); Runge completeness 65–80%; ABC certified
60–75%; full solve <1% (Skeptic <0.1%).
[Coordinator: post-session odds, queue per Le outcome actually realized.]

### Top risks (updated)
1. Le 2002a outsources to Bugeaud–Shorey 2001 (Baker-type): H1 gate stays
   shut; conditional-on-Le + Runge split is the hedge package.
2. K wall unchanged. 3. Unverified-input creep (abc/Le hypotheses stay
   named). 4. Toolchain drift scratch vs submission; port-check owed.
5. Check-budget discipline; nothing quoted as proved before log grep.
```

---

## PI summary for coordinator

1. Bibliography nailed; two record corrections (Bugeaud–Shorey correction =
   2001 JRAM generalized Ramanujan–Nagell; Le 2002b Chinese companion
   exists). Le's lemma is quoted only by Yuan/He; no simplification exists
   in the citing literature we could reach. Method of Le 2002a is
   undeterminable without the text, and the Le-1999-error dependency makes
   "short because it outsources to Bugeaud–Shorey 2001" a live hypothesis —
   sourcing is the critical path, Yuan 2005 and Le 2002b are fallback
   sourcing targets.
2. Desk value honestly: Runge {9,11,13} splits H1 (residue n≥15), closes
   nothing; ABC closes/splits nothing. Both are lab-value plays. Only
   elementary-Le closes a leaf (R1.H1.R2.H2).
3. Odds: H1 closure 20–35%, Runge completeness 65–80%, ABC certified
   60–75%. Queues per Le outcome in §3; record skeleton in §4.
