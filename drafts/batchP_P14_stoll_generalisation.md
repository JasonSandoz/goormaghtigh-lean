# Batch P P14 — Stoll generalisation audit (t14, in-repo half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. External
claims are **leads** until audited per `drafts/batchP_P00_comparator.md`.
Sources: `drafts/swarm97_theories_batch_p.md:79` (P14 row);
`drafts/theories/t14.md` (M14.1–M14.4, cheap tests 2/4/5);
`drafts/batchP_P07_tauceti.md` (TauCeti/external half, BLOCKED
fetch-needed — not re-staffed here); in-tree
`drafts/theory_b1_selmer.lean` (93 lines),
`drafts/theory_b2_descent.lean` (233 lines),
`drafts/h2_stoll_cond2_bridge.lean` (t14 header rows),
`drafts/t14_selmer_fast_v3.json` (1-line export; header fields only
read, via bounded grep — see friction).

## Verdict

Row kill criterion, quoted verbatim from the P14 row:

> Kill M14.2 (Mumford-δ) on paper if genus-2 toy norm identity needs
> class-group input (toy execution Batch Q/R). LOC guard: M14.1
> 1.5–3k+500 glue, M14.2 2.5–4k.

**Verdict: PASS (in-repo half); M14.2 NOT paper-killed; M14.1
external half remains BLOCKED under P07.** The norm identity at the
heart of M14.2(i) is elementary resultant algebra and needs no
class-group input (argument below); class-group data enters B1's
exact sequence and the `delta_class`/`kerPsi` budget, which are
separate, already-labelled walls — not the identity. PASS means
"survives to Batch Q toy / Batch R prototype", never delta payment.
The genus-2 toy execution (Q/R) can still kill M14.2; this sheet
only finds no paper kill.

## Ceiling / venue

**INDIRECT, necessary-not-sufficient (B1/B2/B3), both venues.**
Quoted from the row: "touches neither delta nor Coleman
annihilator." In-repo: M14.1+M14.2+M14.4 is (per t14.md:182-189,
lead) the first credible route to B1/B2/B3 instances at a genus>1
curve; it does not remove GRH at t14 (ambient is GRH-conditional,
`clgp` trivial under GRH, certify owed) and does not pay
`delta_class` (t14 slack B=5 is the budget it must fit, not a
payment). LTS: vendored TauCeti/Stoll material would need
single-file minimisation + licence/pin audit (P07, BLOCKED); nothing
here is LTS-submittable as-is. Ceiling without venue = sheet defect
(P00 Field 10).

## Audit 1 — where deg f=3 / genus assumptions enter in-tree

Finding: **nowhere in-tree.** The generalisation gap is entirely
external (Stoll/TauCeti `selmerGroupA`, cubic) plus new Mumford
work; there is no in-tree cubic code to refactor.

- `selmerGroupA`: grep over `drafts/*.lean` — no hits. Stoll enters
  in-tree only as the cond1/cond2 finite layer
  (`drafts/h2_stoll_cond2_bridge.lean:2-9`, curves incl. t14) and as
  named theory fields.
- B1 (`drafts/theory_b1_selmer.lean:10-30`): stated for general
  genus `t-1`, `K = Q[z]/(g_{2t})`, `K(S,2)` with exact sequence
  `0 -> U_S/U_S^2 -> K(S,2) -> Cl_S(K)[2] -> 0`; statement-only,
  "does not discharge B1 for any curve" (:8). No deg/genus/disc
  hypothesis; GRH/class-group/unit generation explicitly properties
  of a future discharge, not the statement (:28-30). Structures
  `AmbientInjection`/`AmbientExhausts` (:43/:63) take abstract
  `computed`/`trueAmbient` types — degree-free by construction.
- B2/B3 (`drafts/theory_b2_descent.lean`): `LocalRowsExact` (:62),
  `FakeToTrueUpper/Exact` (:142/:151), `RankLeSelmer` (:162) are
  Nat-parameter structures; genus enters only as `g = t-1` in the
  downstream conversion comment (:186-188). Anti-vacuity guards
  already present: rank never defined from `selmerDim` (:38-39).
- Bridge t14 row is per-curve constants, not a general theorem:
  `s = kerDim = 6`, `d0Coords = [1, 0, 1, 0, 0, 0]`
  (`h2_stoll_cond2_bridge.lean:84`), GRH-labelled (:7).
- External side (lead, t14.md:54-65): Stoll/TauCeti `selmerGroupA`
  is cubic-f étale algebra with norm condition; ours is
  `Q[y]/(g_28) = K_14`, a field of degree 27, genus 13; "Nobody has
  done deg f > 3 / genus > 1." Where exactly deg=3 is used in their
  proofs is a source question — **BLOCKED fetch-needed: Stoll
  EllipticCurves / TauCeti SelmerGroup source at pinned rev (P07)**.
  P14 does not guess the usage sites (P00 Field 0).

## Audit 2 — `v_p(disc) ≤ 1` usage

- In-tree: no disc-valuation hypothesis anywhere in
  `theory_b1_selmer.lean`/`theory_b2_descent.lean` (grep `disc`
  hits only "discharge"). The hypothesis, if present, is in the
  external Stoll statement (lead, t14.md:168-169: "`v_p(disc f)
  <= 1` for S=∅").
- It **fails at t14**: export `index = 8192 = 2^13`
  (`t14_selmer_fast_v3.json` header; t14.md:169), i.e. the order
  `Z[θ]` is far from maximal at 2. Consequence, pre-registered for
  Q/R: only a nonempty-S version of `selmerGroupA` can apply, with
  `2 ∈ S`. The export already complies:
  `S_fin = [2, 3, 487, 48779677, 172948729, 125247914016097,
  1659235422904441]` (7 primes; `omittedModelBadPrimes = []`).
  Any M14.1 statement imported with S=∅ or `v_p(disc)≤1` as a
  hypothesis is a P00 Field-2 coverage FAIL at t14 — check this
  first when P07's fetch lands. Same trap for M14.2: `u(θ)` lives
  a priori in the non-maximal order; valuation parity at primes
  above 2 must be argued in `O_K`, not `Z[θ]` (see Audit 3 risks).

## Audit 3 — M14.2 paper kill test (norm identity)

Claim under test (t14.md:113-115): δ well-defined under principal
divisors via norm identity "`N(a - b·theta) = ±(resultant)`-shape,
elementary polynomial algebra".

Paper argument that no class-group input is needed for the
identity itself:

1. `A = Q[x]/(f)`, `f` separable of degree `2g+1` (t14: deg 27,
   g=13, `A = K_14` a field). For `a ∈ Q[x]`,
   `N_{A/Q}(a(θ)) = ∏_{f(α)=0} a(α) = ± Res(f,a)/lc`-shape —
   a resultant, i.e. a determinant of Sylvester type / product over
   roots. This is polynomial algebra over Q; no ideals, no class
   group, no S-units. Genus-2 toy (`deg f = 5`) is the same
   identity with smaller degrees; nothing in the identity changes
   character between g=1 (Stoll cubic), g=2 (toy), g=13 (t14).
2. Principal-divisor change: `φ = a - b·y` on `y² = f(x)` has
   conjugate product `a² - b²f ∈ Q[x]`; δ's change factor is built
   from evaluating such polynomials at θ, and step 1 shows its
   norm is a resultant — the norm-square condition defining the
   fake-Selmer ambient is then checked by factorising a rational
   number, again no `Cl_K`.
3. Where class-group input *does* enter, and must not be smuggled
   into the toy: (i) B1 exactness — cokernel `Cl_S(K)[2]`
   (`theory_b1_selmer.lean:17`); (ii) `kerPsiDim = delta_class`
   budget (t14 slack B=5); (iii) S-unit generator certification
   (export: `fuCount=13`, GRH-conditional). If the Q toy's
   well-definedness proof reaches for any of (i)–(iii), that is
   the kill triggering — pre-registered here so the toy cannot
   quietly absorb them.

Residual risks that are **not** paper kills but gate Q/R:
Cantor/Mumford equivalence swamp (t14.md:126-130; alternative
`Div^0/principal` with Mumford reps as certificates); sign /
leading-coefficient normalisation in the resultant identity
(exact form owed by the toy, P00 Field 3 trap screen); non-maximal
order at 2 (Audit 2); landing in fake Selmer at bad primes needs
the beta-witness rows (export `betaSpanDims` at the 7 S-primes:
13,5,3,4,5,2,7 — witnesses are the certificate, t14.md:140-143).
Prior unchanged from t14.md:183: M14.2 ~35%, equivalence relation
is the risk, not the identity.

## Audit 4 — what M14.4 reflection must reproduce (Batch R spec)

Frozen targets at t14 (t14.md:4-8; export header; bridge:84).
Prototype is Batch R; P14 freezes the acceptance list only.

- Matrix: 47×47 F2, `ambientDim=47`, `localRows=47`,
  `rank(M)=41`, `kerDim=s=6`, `kerDimUpper=6` (isoUsed=0 — quote
  upper; cf. C19 trap where upper=7 ≠ kerDim=6, bridge:149-150).
- Budget arithmetic: `threshold t-3 = 11`, honest slack
  `B = 11 - 6 = 5`. Reflection proves the arithmetic inputs
  (rank/kerDim), never B as a delta payment.
- `cond1=1`, isotropy of kernel basis (incl. D0,
  `d0Coords=[1,0,1,0,0,0]`), Gram matrix as exported.
- Labels carried verbatim, not discharged: GRH-conditional ambient,
  `clgp` trivial under GRH, `fu=13`, cond2 Stage-1 GRH-conditional.
  Reflection is pure linear algebra (t14.md:145-152): it removes
  matrix trust, discharges nothing theoretical.
- Form: packed F2 matrix + Bool checker + soundness lemma,
  `decide`-free, axioms whitelist exactly propext /
  Classical.choice / Quot.sound (P00 Field 4); kernel wall/RSS
  recorded (47×47 trivial; t18 scale is the real benchmark).
- Cross-check owed in R (P07 gate): TauCeti card formula at t14
  inputs (unit rank 13, |S_fin|=7, `Cl_S[2]` trivial under GRH)
  must reproduce `ambientDim=47` exactly; mismatch = B1
  bookkeeping bug, stop and find it before writing Lean
  (t14.md:170-174).

## LOC guards / next slots

M14.1 1.5–3k vendored/minimised + 500 glue; M14.2 2.5–4k, mostly
Cantor/Mumford equivalence (row + t14.md:103,126). Exceeding guard
= re-price, not silent growth. Next: Q genus-2 Mumford toy
(statement + norm identity, kill test Audit 3); R M14.4 reflection
prototype against Audit 4 list; M14.1 blocked behind P07 fetch
(licence/pin/deg-3-usage/`v_p(disc)` shape). Jason decisions
untouched: R6, R4/caps, LTS two-tier.

RESULT batchP_P14=1 verdict=PASS inrepo=PASS M14.2=not_paper_killed M14.1_external=BLOCKED_P07 delta_paid=0

Friction footer: the t14 export JSON is a single 1-line file, so a
naive grep for `ambientDim` dumps ~78k chars of generator coeffs —
rule: never grep 1-line JSON exports unbounded; use a bounded
header extraction (e.g. `head -c` / python json keys) and record
only the fields consumed. Second friction: P07 already covers the
external half of this row's questions (deg-3 usage, disc shape,
ambientDim=47) — P14's value is only the in-tree half + M14.2 kill
test + M14.4 freeze; rule: when a later row overlaps an earlier
BLOCKED row, state the split in the header (done above) instead of
re-auditing the blocked half. Memory-tight respected: ls-verify,
bounded greps, two small theory-file reads, one write; no
git/Lean/heavy/GHA/download.
