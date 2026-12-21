# Batch P P18 — Grep-only wild cards (t25 M7/M9, t17 M17.7)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim below is a **lead**, not a fact. Sources: `drafts/swarm97_theories_batch_p.md`
P18 row; `drafts/batchP_P00_comparator.md` template; `drafts/theories/t25.md`
Moonshots 7 and 9; `drafts/theories/t17.md` §1.5 and M17.7. No external
artefact was fetched (fetch gate, P00 Field 0/8): where an exact external
statement would be needed, that sub-item is recorded BLOCKED below rather
than filled by reputation.

## Verdict

Kill criterion, quoted verbatim from the P18 row:

> Kill on pin mismatch, ineffective constants, or no exact statement
> match (expected for all).

**Verdict: KILL (all four, as curve-killers / direct routes).** Each
sub-item triggers at least one clause on in-tree paper evidence alone,
so no fetch is needed to kill; a fetch would be needed only to revive,
and P18 authorises no staffing beyond this row (`swarm97_theories_batch_p.md`
P18 scope: "Background mining, no staffing beyond this row"; also
"Do not staff at all: t17 M17.7 beyond P18 grep, t25 M9 beyond P18").

| Sub-item | Clause triggered | Evidence pointer |
|----------|------------------|------------------|
| FLT import as curve-killer (t25 M7) | No exact statement match | t25 M7: "FLT is about x^n+y^n=z^n, our curves are hyperelliptic genus t-1" (`drafts/theories/t25.md:212-215`). No FLT statement, however exact, is a statement about `C_t(Q)`; match fails by shape, before pin/axioms. |
| Faltings / Mordell import (t25 M7, t17 M17.7) | Ineffective constants (+ no exact match to needed conclusion) | t17 M17.7: "gives finiteness of C_t(Q), t>=4, but ineffective and statement closure huge. Does not determine points, does not bound height" (`drafts/theories/t17.md:220-226`); t17 §1.5: "Faltings = finiteness of rational points, ineffective: does not determine C_t(Q)" (`drafts/theories/t17.md:95-97`). Needed conclusion is determination/bound, not finiteness. |
| Stacks-as-curve-killer (t25 M7, t17 §1.5) | Pin mismatch (+ closure) | t17 §1.5: "Toolchain reported v4.34.0-rc2 at release, README now v4.37.0 — pin mismatch with us" vs our Lean v4.34.1 / Mathlib d13f23b7 (`drafts/theories/t17.md:89-94`); reported ~16M lines / ~64k modules, same lines. t25 M7 kill test itself: "Kill on pin mismatch" (`drafts/theories/t25.md:218-222`). |
| Schanuel / transcendence (t25 M9) | No exact statement match shown; exact-statement check itself BLOCKED fetch-needed | t25 M9: "constants and statement match both dubious, import closure enormous… Kill fast if no clean corollary" (`drafts/theories/t25.md:239-249`); t17: Schanuel "independent replay status weaker than ERH at last report; treat as unaudited" (`drafts/theories/t17.md:42-45`). No Schanuel statement/corollary text is in-tree (bounded grep: no `.lean` file in-tree mentions Faltings/Schanuel), so per P00 Fields 1–2 the exact-match field is `BLOCKED fetch-needed: OpenAI Schanuel challenge statement file + corollary statement` — and with no clean corollary exhibited in-tree, the row's kill clause stands as a staffing verdict. |

## P00 sheet, condensed (Fields 1–10)

1. **Statement identity vs Mathlib anchor:** FAIL/BLOCKED per sub-item
   above. FLT/Faltings statements (as characterised in t17/t25) do not
   anchor to a `C_t`-determination statement; Stacks is a library, not a
   curve-killing statement; Schanuel statement text not in-tree
   (BLOCKED fetch-needed, named above). No verbatim external statement
   is quoted here because none is in-tree — quoting one from memory
   would violate P00 Field 0.
2. **Quantifier/hypothesis inventory:** not completable without the
   external statements (BLOCKED as above); not needed, since Field 9
   clauses already trigger. Faltings' conclusion strength is the
   disqualifier regardless of hypotheses: finiteness only
   (`drafts/theories/t17.md:222-224`).
3. **Non-vacuity / anti-trap:** trap named and hit — headline-theorem
   substitution (a famous theorem name standing in for the needed
   conclusion). FLT≠hyperelliptic determination; Faltings finiteness≠
   point determination; Schanuel independence≠effective repunit bound
   (t25 M9 concedes only a "qualitative t bound" hope,
   `drafts/theories/t25.md:243-246`).
4. **Axioms whitelist:** BLOCKED fetch-needed for all four (no in-tree
   `#print axioms` / comparator certificate); no axioms claim made.
   Reported "no sorry/native_decide, standard axioms" for Stacks
   (`drafts/theories/t17.md:90-92`) is a lead, not evidence.
5. **Pin diff:** Stacks FAIL (v4.37.0 README / v4.34.0-rc2 release vs
   v4.34.1, pointer above). FLT/Faltings/Schanuel pins: not in-tree,
   BLOCKED fetch-needed — moot under kill.
6. **Licence/credit:** BLOCKED fetch-needed (no licence file in-tree);
   moot under kill. No vendoring proposed.
7. **Import-closure size:** reported leads only — FLT 13M lines
   (`drafts/theories/t25.md:212`), Stacks ~16M lines / ~64k modules
   (`drafts/theories/t17.md:89-91`), Schanuel 1.4M lines
   (`drafts/theories/t25.md:241`), Faltings "statement closure huge"
   (`drafts/theories/t17.md:222-223`). All exceed any LTS single-file
   budget by orders of magnitude even if the leads are off by 10×;
   recount is BLOCKED and unnecessary under kill.
8. **Comparator mechanics:** BLOCKED fetch-needed/run-needed (Batch R
   territory); a comparator pass would in any case certify only
   statement-as-challenged + axioms, not statement fidelity (P00
   Field 8) — and fidelity is exactly what fails here.
9. **Row kill criterion applied:** quoted verbatim above; pin-mismatch
   clause triggered (Stacks), ineffective-constants clause triggered
   (Faltings; Schanuel constants "dubious" per t25 M9), no-exact-match
   clause triggered (FLT, Faltings-as-determination, Schanuel
   unexhibited). Verdict KILL, not merely BLOCKED: three clauses
   trigger on in-tree evidence; the Schanuel BLOCKED sub-field blocks
   revival, not the kill.
10. **Ceiling + venue:** see below.

## Ceiling / venue

**None direct, either venue** (P18 row ceiling, quoted): "None direct;
Faltings ineffective + LTS-impossible." In-repo: no delta payment, no
bypass, no `t` eliminated — finiteness/qualitative bounds do not close
`t17/t18/C19`, and FLT's statement is about a different equation. LTS:
0, and negative if imported (closure sizes above vs single-file rule;
t17 §3: "Do not import 16M-line Stacks… into the LTS file",
`drafts/theories/t17.md:231-232`). The only residual value is the
narrow background-mining note already in t25 M7 — FLT infrastructure
(cyclotomic class-group/unit machinery) and Stacks Jacobian/formal-group
material as *specification reference* (`drafts/theories/t25.md:215-218`) —
which is explicitly not staffed by this row and overlaps t17 M17.3
(Stacks mining for Coleman fields), a separate item this verdict does
not kill. Revival condition, pre-registered from t17 M17.7: only an
*effective* Faltings/Vojta/Bombieri–Lang formalisation with explicit
height bound, statement-audited per P00 at our pins, reopens any of
this; absent that, do not re-propose.

RESULT batchP_P18=1 verdict=KILL delta_paid=0

Friction footer: the four wild cards fail for three different reasons
(shape mismatch, ineffectiveness, pin) yet arrive with identical
headline confidence — the P00 sheet's value here was forcing the
failure mode to be named per sub-item instead of a blanket "too big";
rule: kill verdicts record the triggered clause, not just KILL, so a
future revival knows which gate to re-clear. Schanuel could not be
exact-statement-checked without a fetch P18 does not authorise; handled
as KILL-as-staffing + BLOCKED-for-revival rather than a reputation
fill — rule: BLOCKED sub-fields block PASS/revival, they do not soften
a kill already triggered on other clauses. Memory-tight respected:
two bounded greps, two bounded seds, one write; no
git/Lean/heavy/GHA/download.
