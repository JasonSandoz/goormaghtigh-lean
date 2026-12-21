# Batch P P04 — Vendor CFT library for M1: Axiom vs NYLL head-to-head

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim below is a **lead**, not a fact, until a P00 sheet passes with
in-tree evidence (`drafts/batchP_P00_comparator.md`). Sources:
`drafts/swarm97_theories_batch_p.md` P04 row; `drafts/theories/t18.md`
MS18.3/MS18.4 + §2–3; `drafts/theories/t25.md` Moonshot 4;
`drafts/theories/t02.md` §0–1 (specialised identity, read-only
cross-check). Neither candidate is in-tree (no `vendor/` at repo root,
checked this run), so per the Batch P fetch gate both statement sheets
stop at `BLOCKED fetch-needed` — no download was attempted.

## Verdict

Kill criterion, quoted verbatim from the P04 row:

> Kill a candidate if: no existence direction, no S-prime splitting,
> ideles-only with no ray-class interface, port >1k LOC, or pin drift
> >1 minor. Kill both ⇒ t02 specialised route (P09) is the M1 plan.

**Verdict: BLOCKED (both candidates), neither PASS nor KILL.**
Per P00 Field 9, any kill clause marked BLOCKED caps the row at
BLOCKED, never PASS; symmetrically, a clause cannot be marked
triggered (KILL) on a lead alone. Every deciding field for both
candidates is BLOCKED fetch-needed (table below), so no candidate is
killed, none survives to Batch Q/R, and the both-kill promotion of
t02/P09 is **not** triggered by this sheet. One presumptive kill is
flagged for the fetch slot: NYLL's lead pin (below) would trigger the
pin-drift clause if verified verbatim.

## Ceiling / venue

**INDIRECT, largest LOC cut in Batch P, pays nothing alone.**
In-repo: deletes most of M1 — 4.2–5.5k of Poitou's 10–13.5k LOC
(P04 row; t18 MS18.3, t25 M4) — leaving dyadic-place specialisation
(unique v2, π2=z^t/2, U^unr = squares ∪ 5·squares, already audited
in-repo per t18 MS18.3). `delta_paid` stays 0 until composed and
checked in our tree; M1 is PAY-enabling, not PAY. LTS: **0 direct**
for either vendor closure as-is; nonzero only if P00 Field 7 later
shows single-file extractability within LTS budget, which is
currently BLOCKED, not optimistic. Smaller candidate wins, other is
cross-check (P04 row) — "smaller" is presently unmeasured for both.

## Interface need (what either candidate must deliver, from t02)

Cross-checked against t02's specialised identity (read-only). t02 §0
boxed identity: for a,b ∈ V_{K_t} (even valuation at every prime),
(a,b)_{v2}(a,b)_∞ = 1, unique dyadic v2, unique real place (r1=1).
t02 §1 consumption has **two** uses any shortcut must cover: (i)
isotropy ⇒ dim im ψ ≤ t ⇒ dim V_K^unr ≥ r; (ii) descent for
u ∈ V_K^unr with α ∉ V_K in general — or descent proved separately
via unramified-quadratic CFT. Required output: B+1 independent
u_i ∈ V_{K,S,H}^unr, L = K(√u_1,…,√u_{B+1}), d = 2^{B+1}, S/H_known/
certified witnesses split completely, |D_L| = |D_K|^d.

A vendored CFT library therefore has two admissible shapes:
(A) **existence shape** (t18 MS18.3 target): from Cl_S(K) ↠ (Z/2)^{B+1}
produce unramified Galois L/K, Gal = (Z/2)^{B+1}, S-primes split —
this bypasses t02's isotropy/descent entirely but must still yield
|D_L| = |D_K|^d (t18 §3 warns conductor–discriminant may be open in
the source, so this may need our own short proof from
unramifiedness); or (B) **reciprocity shape**: a Hilbert/Artin product
formula strong enough to discharge both t02 uses for K_t. A library
offering only reciprocity for a *given* L, with no existence
direction and no path to (B), fails the interface — that is exactly
kill clause 1. Ray-class interface matters because our input is a
class-group quotient Cl_S(K) ↠ (Z/2)^{B+1}, not an idele subgroup;
ideles-only forces an unpriced translation layer (kill clause 3).

## Head-to-head (P00 fields; leads labelled, evidence or BLOCKED)

| Field (P00) | Axiom `vendor/class-field-theory` (MS18.3 / t25 M4) | NYLL global CFT (MS18.4) |
|---|---|---|
| 1. Statement identity / verbatim text | BLOCKED fetch-needed: `vendor/class-field-theory` tree of AxiomMath/DedekindZetaZeroFree (lead: vendored `FiniteAbelianGlobalReciprocityv2`, t18 §2 / t25 M4) — existence/reciprocity declaration signatures verbatim | BLOCKED fetch-needed: NYLL `Nyll.ClassFieldTheory.Theorems.GlobalClassFieldTheory.All` minimal closure (lead entry point, t18 §3) — `finiteAbelianGlobalReciprocity` + existence signatures verbatim (t18 MS18.4) |
| 2a. Existence direction vs reciprocity-for-given-L | Lead only: "existence of L/K with prescribed splitting is exactly finite abelian reciprocity" is t18 §2's gloss, and MS18.3 states existence as *claim to test*, not observed. BLOCKED (fetch above). | Lead only: claims "class-field existence (every ray-class subgroup is an Artin kernel)" (t18 §3). Stronger lead than Axiom's, still unverified. BLOCKED (fetch above). |
| 2b. S-prime splitting conclusion | Lead only: MS18.3 target includes "S-primes split"; no statement seen. BLOCKED. | Lead only: "Frobenius at unramified primes" (t18 §3) suggests splitting is expressible; no S-splitting conclusion seen. BLOCKED. |
| 2c. Ray-class interface vs ideles-only | Unknown — no lead either way in t18/t25. BLOCKED. | Lead favourable: "ray-class Artin map" (t18 §3); whether existence is stated via ray class or only ideles is MS18.4's exact open test. BLOCKED. |
| 3. Non-vacuity / traps | BLOCKED: needs statement text; traps to screen at fetch: elementary-2 quotient (not just cyclic), unramified = incl. dyadic + real place (r1=1, narrow vs ordinary one bit, t02 §0), S containing dyadic/witness primes, \|D_L\|=\|D_K\|^d derivable. | BLOCKED: same trap screen; plus MS18.4 trap — closure dragging function-field/local libraries wholesale. |
| 4. Axioms whitelist | BLOCKED fetch-needed: `#print axioms` / comparator record for the existence theorem; no axioms claim made. (Parent repo's "standard axioms only" lead, t18 §2, is about the zeta theorem, not the vendor tree.) | BLOCKED fetch-needed: same, for `finiteAbelianGlobalReciprocity` + existence. |
| 5. Pin diff vs Lean v4.34.1 / Mathlib d13f23b7 | BLOCKED fetch-needed: vendor `lean-toolchain` + Mathlib rev. Lead: "builds at or near our pin" is MS18.3's claim to test; t25 M4 kill if drift >1 minor or declarations statement-only. | Lead adverse: "Lean v4.36.0 vs our v4.34.1 pin — port cost unknown" (t18 §3); MS18.4 frames it as v4.36→v4.34.1 port. If verified, drift = 2 minors > 1 ⇒ **kill clause 5 triggered** unless the minimal closure's actual toolchain differs. Verification BLOCKED fetch-needed: NYLL `lean-toolchain` + Mathlib rev at the audited commit. |
| 6. Licence / credit | Lead: Apache-2.0 *reported for parent repo*, "verify vendor licence separately; credits required" (t25 M4). BLOCKED fetch-needed: vendor-tree licence file. | No lead in t18/t25. BLOCKED fetch-needed: NYLL licence file + credit terms. |
| 7. Closure LOC / port LOC | BLOCKED: no count possible without tree; port estimate vs 1k-LOC kill clause unmeasured. Mining fallback (local Hilbert symbol, product formula, unramified quadratics, Artin map for elementary 2-extensions) could still cut M1 by half (t25 M4) even if full vendor import dies. | BLOCKED: minimal-closure (not `All`) LOC unmeasured; port >1k LOC clause untested. |
| 8. Comparator mechanics | BLOCKED fetch-needed/run-needed (Batch R); no challenge/solution split known. | BLOCKED, same. |
| 9. Kill clauses | All five BLOCKED, none triggered, none cleared. | Clauses 1–4 BLOCKED; clause 5 (pin drift >1 minor) presumptively triggered on lead, BLOCKED pending toolchain file. |
| 10. Ceiling + venue | INDIRECT; in-repo −4.2–5.5k LOC of M1 if shape (A) or (B) lands; LTS 0 direct. | INDIRECT; same ceiling; LTS 0 direct. Cross-check role if Axiom wins, and vice versa (t18 MS18.4). |

## What the fetch slot must return (exact artefacts, parent-authorised)

1. Axiom: `vendor/class-field-theory` at a named commit — declaration
   inventory (names only first, per t25 M4), verbatim existence/
   reciprocity signatures, `lean-toolchain`, Mathlib rev, vendor
   licence file, closure LOC count method + number.
2. NYLL: minimal import closure of the global-CFT entry point (not
   `All`) at a named commit — same six items; toolchain file decides
   the presumptive pin kill before any statement reading is staffed.
3. Either: ray-class vs ideles statement shape, S-splitting
   conclusion verbatim, elementary-2 (non-cyclic) coverage,
   |D_L| = |D_K|^d derivability note.
Then re-run this sheet's table with pointers; only then can a
candidate PASS to Batch R (build-at-pin) or be KILLed, and only a
double KILL promotes t02/P09 to the M1 plan. Until then P09 remains
the parallel hedge, not the plan, and no M1 LOC is deleted on paper.

RESULT batchP_P04=0 verdict=BLOCKED delta_paid=0

Friction footer: the two candidates arrive with asymmetric leads —
NYLL's lead is statement-rich but pin-adverse, Axiom's is pin-hopeful
but statement-silent — and a head-to-head table tempts scoring leads
against each other; P00 Field 0 forbids it, so both columns are
BLOCKED and the only asymmetry recorded is NYLL's presumptive pin
kill, explicitly pending the toolchain file. Rule: in head-to-head
sheets, leads may order the fetch queue (NYLL toolchain first,
cheapest decisive artefact) but never the verdict. Interface need
had to be reconstructed from t02 §0–1 because neither MS18.3 nor
MS18.4 states the two-use (isotropy + descent) requirement — rule:
vendor rows quote the consumer's acceptance statement, not only the
vendor's headline theorem. Memory-tight respected: queue + P00 read,
three bounded greps/seds over t02/t18/t25, one write; no
git/Lean/heavy/GHA/download.
