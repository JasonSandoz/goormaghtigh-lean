# Batch P P02 — Odlyzko explicit-formula import audit (t01-A + F paper half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim below is a **lead**, not a fact. Sources read: 
`drafts/swarm97_theories_batch_p.md` P02 row;
`drafts/batchP_P00_comparator.md` (template);
`drafts/theories/t01.md` (Moonshots A/F, §2.2, §4);
`drafts/swarm97_t01_poitou_import_audit_spec.md` (§0, §3, §5, §6);
`drafts/PoitouBDDFCert.lean:566-574,607-611,644-649` (in-tree target);
`drafts/theories/t12.md:9-24` (t12 calibration). No external source is
in-tree: grep for `archTermDerived|odlyzko_bound|lean-pool` over
`*.lean` in-tree returns nothing (this run).

## Verdict

Kill criterion, quoted verbatim from the P02 row:

> Kill A if (r1,r2) or F-hypotheses reject r1=1 / our f. Kill F on paper
> if margin formula cannot reach 0.5 under any admissible swap (numeric
> confirm in Q). t01-E reverse Odlyzko already dead (rd_K 63–171 >>
> 22.38) — do not re-propose.

**Verdict: BLOCKED fetch-needed** (both A and F-paper; neither PASS nor
KILL is evidence-fillable today):

- `BLOCKED fetch-needed: lean-pool Odlyzko statement file(s) from
  Vilin97/lean-pool#317 (the odlyzko_bound declaration + any intermediate
  explicit-formula lemma retaining the prime sum), at a named commit,
  with lean-toolchain / lake manifest + LICENSE`
- `BLOCKED fetch-needed: Prove2Me source file containing
  NumberField.archTermDerived_le_log_abs_discr, at a named commit, with
  pin + licence files` (lead pin Lean v4.33.1 / Mathlib `0df444a`,
  t01.md:61-65 — lead only)
- F numeric half is Batch Q by row definition; paper half below states
  the formula + threshold, which is all P02 owes for F.

Why not KILL A now: the leads *report* totally-complex-only statements
(lean-pool `odlyzko_bound` for totally complex K, finrank≥18;
Prove2Me totally complex, strip-positivity on F — t01.md:56-65), which
if true triggers the kill clause, since our fields are `r1=1`, neither
totally real nor totally complex (t01.md:74-76,190; K_12 signature
(1,11), t12.md:9). But per P00 Field 0/9, a lead report is not a
file:line pointer; killing (or passing) on it would be filling by
reputation. The clause is therefore **BLOCKED, not triggered and not
cleared**, until the statement files above are fetched in a separate
parent-authorised slot. Same for F: no paper argument in-tree bounds
the Gaussian-swap margin away from 0.5 for *every* admissible swap, so
the F paper-kill clause is not triggered; only the Q recomputation
decides it.

t01-E reverse Odlyzko: not re-proposed (dead, t01.md:169-174).

## Ceiling / venue

**PAY (A), in-repo; LTS conditional.** Verbatim row ceiling: "PAY
t10–t16 unconditional via BDDF/Poitou if analytic Prop discharges; LTS
only if closure fits single file." The analytic Prop is
`PoitouBDDFHyp` (`drafts/PoitouBDDFCert.lean:607-611`): `B <
deltaClass → checkBDDFMargin cert = true → certWeightLower cert ≤
poitouCeilingUpper cert`, with `poitouCeilingUpper = logDKUpper +
poleTerm + archUpper` (ibid.:571-574). A surviving A collapses
M2+M3+M4 to import+specialise, leaving M1 only (t01.md:131-140) —
and would force re-pricing of P06/P09 consumers before Batch R
(Batch P wave note). Lead closure ~27,000 LOC (t01.md:58) makes
single-file LTS fit implausible but unproven either way: LTS ceiling
stays 0 until Field 7 single-file evidence exists. F alone pays
nothing: it only makes an existing Gaussian Weil formalisation
(lead: QuantQJ/weil-gaussian-lean, t01.md:114-118) applicable *if*
the margin survives; venue inherits A's.

## Statement-audit sheet (P00 template, filled to evidence limit)

0. EVIDENCE RULE: every entry below is a file:line pointer, verbatim
   text, or `BLOCKED fetch-needed: <exact artefact>`. Inventory above.
1. STATEMENT IDENTITY: external statement text — BLOCKED fetch-needed
   (artefacts above). Mathlib anchor it must match: `dedekindZeta`
   (spec §3 zeta-identity gate); bespoke zeta with no bridge = kill.
   Our target shape, verbatim (t01.md:14-16; spec §0):
   `W_cert <= log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 4 int(f)/d`,
   `H = n/sinh x + 1/(1+cosh x)`, `f = autocorr(trapezoid G) or f_cos`,
   for K_t (`n=2t-1, r1=1`) and unramified elementary 2-extension L/K,
   `d=2^(B+1)` (t01.md:11-13). Note the shape mismatch risk already
   visible on paper: a discriminant *lower* bound (arch term alone)
   is the wrong inequality; we need the prime sum `W_cert` retained
   on the LHS (t01.md:76-85). Final-bound-only, no retained-sum
   intermediate lemma = kill A (spec §3/§6) — decidable only from
   the fetched source: BLOCKED.
2. QUANTIFIER / HYPOTHESIS INVENTORY: external binders/hypotheses —
   BLOCKED fetch-needed. Required coverage, enumerated: signature
   `(r1,r2)=(1,t-1)` for t10–t16 (binding t12: n=23, r1=1, d=8,
   PoitouBDDFCert.lean:644-649); Gamma factors must be
   `Gamma_R(s)^r1 Gamma_R(2s)^r2` at r1=1, not r1=0/r2=0 hard-coded —
   a factor-of-2 arch-term error silently eats the t12 margin
   (spec §3). Hidden-hypothesis screen (GRH/class-number/signature):
   BLOCKED, cannot be cleared from leads.
3. NON-VACUITY / ANTI-TRAP: named traps, each BLOCKED pending source
   except our-side facts, which are in-tree:
   - r1=1 edge: our fields neither totally real nor complex
     (t01.md:74,190) — lead statements are totally-complex-only
     (t01.md:56-65, lead). Trigger status: BLOCKED.
   - Regularity: plateau f is C1 piecewise-quadratic, `f''` has jumps;
     `f_cos` extended by 0 is C1 at endpoints, second-derivative jump
     (t01.md:191-194; spec §0). A C2 / compact-support / exponential-
     decay hypothesis on F rejects our f unless a smoothing fix is
     priced (spec §3). Which class the lead requires: BLOCKED.
   - Positivity: we own `min fhat>=0` (proved, t01.md:82-84); strip
     positivity `Re Phi(rho)>=0` for rho off the critical line is
     strictly stronger, needs the `k_a` Parseval statement
     (t01.md:83-84,196-197). Lead Prove2Me reportedly assumes strip
     positivity (t01.md:61-63, lead). If confirmed and no `k_a`
     discharge is priced: kill A. Status: BLOCKED.
   - Prime-sum discarding trap (Field 1): BLOCKED.
4. AXIOMS WHITELIST: BLOCKED fetch-needed/run-needed (Batch R).
   Whitelist exactly propext / Classical.choice / Quot.sound; no
   axioms claim is made here. "Standard axioms" in leads
   (t01.md:57) is a lead, not evidence.
5. PIN DIFF: ours Lean v4.34.1 / Mathlib d13f23b7 (P00 header, quoted
   from Batch P queue). Theirs: lean-pool BLOCKED fetch-needed
   (toolchain + manifest); Prove2Me lead v4.33.1 / `0df444a`
   (t01.md:65) = one-minor drift if confirmed, port delta unpriced.
   Build-at-our-pin evidence: none; BLOCKED (Batch R).
6. LICENCE / CREDIT: BLOCKED fetch-needed (LICENSE files above).
   No licence = kill for copying/inlining per spec §2; reading for
   signature audit remains fine. Not decidable today.
7. IMPORT-CLOSURE SIZE: lead ~27,000 LOC for lean-pool Odlyzko
   (t01.md:58) — headline count, recount-or-BLOCKED per P00 Field 7:
   BLOCKED. Single-file extractability: BLOCKED. LTS budget verdict:
   BLOCKED (default LTS ceiling 0 stands).
8. COMPARATOR MECHANICS: no challenge/solution split known for these
   leads; BLOCKED fetch-needed (artefacts above). Comparator pass,
   if any exists, would not substitute for Fields 1–3 (P00).
9. ROW KILL CRITERION, APPLIED: quoted verbatim above. Clause A
   ((r1,r2)/F-hypotheses reject r1=1 / our f): BLOCKED — lead
   evidence points toward triggering, P00 forbids deciding on leads.
   Clause F (margin cannot reach 0.5 under any admissible swap):
   not triggered on paper (formula below; no in-tree impossibility
   argument), numeric decision deferred to Batch Q by the row.
   Any clause BLOCKED ⇒ verdict at best BLOCKED (P00 Field 9). ✔
10. CEILING + VENUE: PAY t10–t16 in-repo if `PoitouBDDFHyp`
    discharges; LTS 0 direct, nonzero only with single-file closure
    evidence. Verdict BLOCKED fetch-needed (artefacts above).
    `delta_paid=0` regardless until composed + checked in our tree.
11. SIGN-OFF: no field above was filled by reputation; every entry is
    a pointer, verbatim text, or BLOCKED. Auditor: Batch P P02 agent,
    2026-12-21.

## F paper half: exact t12 margin formula + 0.5 threshold

Current (plateau-f) t12 margin, in-tree: `+2.183851`, 148,992 verified
witnesses (t12.md:22-23; `margin = +2.184`, PoitouBDDFCert.lean:644).
Margin is defined as certified weight minus ceiling,
`margin = W_cert - ceiling` with ceiling as in Field 1; equivalently
in cert form `certWeightLower cert - poitouCeilingUpper cert > 0`
(PoitouBDDFCert.lean:566-574,588-598).

Gaussian swap (Moonshot F, t01.md:176-181): replace plateau f by an
admissible Gaussian kernel f_G (not compactly supported; pole term
and tail change). The quantity Batch Q must recompute, at t12
(n=23, r1=1, d=2^(B+1)=8 with B_12=2, t12.md:11-13), with **every**
f-dependent term re-derived under f_G — witness weights, pole term,
arch integral, tail:

```
margin_G(t12) = W_cert(f_G)
  - [ log|D_K12| - 23*(gamma + log 4pi) - 1
      + int(1 - f_G)*H_23 + 4*int(f_G)/8 ],
  H_23 = 23/sinh x + 1/(1+cosh x)
```

**Threshold (verbatim kill rule): margin_G(t12) < 0.5 ⇒ kill F, no
Lean** (t01.md:181; spec §5/§6). I.e. the swap may lose at most
2.183851 - 0.5 = 1.683851 of margin at t12 and still survive to a
Lean attempt; t12 is binding because its plateau margin is the
thinnest among the t10–t16 PAY range named in the row (t9 +8.15,
t01.md:19, is not binding). Paper verdict for F: **not killed on
paper** — no admissible-swap impossibility bound is in-tree, and
deriving one is exactly the Q recomputation; equally not passed.
Admissibility conditions Q must enforce: f_G positivity in whichever
form the fetched Weil statement requires (Field 3), non-compact tail
accounted in both `W_cert(f_G)` truncation and the arch integral,
and no reuse of plateau-f witness weights.

## Next step (parent-authorised, not Batch P)

Fetch slot for the two named artefacts (statement files + pin +
licence only, spec §2 metadata gate first), then re-run Fields 1–3/9:
the r1=1 and strip-positivity clauses are decidable from the
signature alone and are the cheapest decisive test in Wave P1.
Batch Q: margin_G(t12) recomputation vs 0.5, independent of fetch.

RESULT batchP_P02=1 verdict=BLOCKED delta_paid=0

Friction footer: the row asks for a signature audit of a source that
is not in-tree, so under the fetch gate + P00 evidence rule the only
honest verdict is BLOCKED even though leads strongly suggest the
r1=1 kill will trigger — rule: when a P row's decisive artefact is
external, the queue should pre-name the fetch slot as a sibling row
so BLOCKED sheets convert to PASS/KILL without a re-dispatch round;
until then, "lead points to kill" must be recorded as BLOCKED, never
upgraded. Secondary friction: `PoitouBDDFCert.lean` lives in
`drafts/`, while t01.md/spec cite it as if at repo root — rule: cite
drafts-resident Lean artefacts with full path in theory files.
Memory-tight respected: queue + template + t01 + spec reads, bounded
greps/seds, one write; no git/Lean/heavy/GHA/download.
