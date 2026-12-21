# Batch P P12 — Bilu–Hanrot/Tzanakis + Eisenstein two-log Baker (t10 audit half)

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Every external
claim is a **lead**, not a fact, until statement + pin + axioms +
licence audit passes in-tree. Sources: `drafts/swarm97_theories_batch_p.md`
P12 row (Wave P2); `drafts/theories/t10.md` (258 lines, sole theory
input); P00 template `drafts/batchP_P00_comparator.md`. No Baker/Thue
Lean artefact is in-tree (grep this run: hits are `.md` theory/queue
files only, no `.lean` Baker statement), so the import audit cannot
pass on in-tree evidence — see BLOCKED below. Execution of the
subfield / degree-growth / reduction tests is Batch Q, not done here.

## Verdict

Kill criterion, quoted verbatim from the P12 row:

> Kill import route if statement rational-only / constant unusable.
> Q-side kills pre-registered: no subfield structure ⇒ direct route
> dead permanently; degree explodes at small t ⇒ §4 variant dead;
> reduced bound >10^6 cases ⇒ dead.

**Verdict: BLOCKED overall, split three ways — direct Thue KILL on
paper, Baker import BLOCKED fetch-needed, Eisenstein variant survives
only as a Batch-Q spec (not a PASS).** Per P00 Field 9, a BLOCKED
clause caps the row at BLOCKED, never PASS; per P08 precedent the
split is stated explicitly rather than collapsed to one word.

1. **Direct Bilu–Hanrot/Tzanakis Thue on `C_t`: KILL (paper, already
   in t10 §2, three independent reasons).** (a) No tiny factor: Thue
   smallness needs fixed RHS `m` (`t10.md:35-44`); H2 has
   `prod_j (y - alpha_j) ~ y^{2t-1}`, every factor `~y`, linear form
   `O(log y)` not `exp(-c log y)` (`t10.md:70-76`). Forcing a Thue
   equation by pairing roots lives in the compositum
   `Q(alpha, alpha')`, degree `(2t-1)(2t-2)`: t17 → 1056,
   t18 → 1190, C19 → 1332 (`t10.md:79-86`), with no implementation
   doing units/class group/norm representatives at degree ~10^3.
   (b) GRH inheritance: solving needs fundamental units + norm
   representatives, GRH-conditional unless certified — for `K_t`
   that certification *is* delta_class (`t10.md:90-94`); Thue
   re-imports the wall, it does not bypass it. (c) Lean absence:
   Mathlib at pin v4.34.1 has no Baker bound / Thue solver / LLL
   certificate format; end-to-end formalisation is multi-thousand
   LOC for a route failing (a) anyway (`t10.md:96-99`). The Q-side
   subfield test below is therefore confirmatory bookkeeping for
   the composite-field escape hatch, not a resurrection path: even
   a subfield would not fix (a) or (b).
2. **Effective-Baker import: BLOCKED fetch-needed** (Field audit
   below). The kill clause (rational-only / constant unusable) is
   neither triggered nor cleared — no statement text is in-tree to
   trigger or clear it with. Two of the four t10 §5 candidates are
   killed on t10's own evidence without a fetch; one is not a Baker
   import at all; only ABC-RESEARCH remains, as a lead.
3. **Eisenstein two-log variant (t10 §4): not killed, not alive —
   Q-spec only.** The identity is real on paper (`Im(AB)` fixed
   while `|A| ~ y^{(t-1)/2}`, `|B| ~ y^{t/2}`, so
   `arg(AB) ~ y^{-(2t-1)/2}`, `t10.md:131-141`), but `A, B` are
   unknown, so the log form is "not yet Baker-ready" until `A, B`
   are pinned to finite families or eliminated to a binary Thue
   equation (`t10.md:141-148`). t10 itself calls it a repackaging
   of the audited `Z[ω]` splitting (thinning 50–160×, closes 0)
   unless that elimination exists (`t10.md:146-157`). No literature
   hit for the coupling (`t10.md:155-157`): original-design, high
   risk. Its fate is decided by the pre-registered Q kills, not here.

## Import-statement audit (per P00 Fields 1–8, candidates from t10 §5)

- **ABC-RESEARCH (only surviving candidate): BLOCKED fetch-needed:
  flagship effective-Baker statement file + commit hash, toolchain /
  Mathlib pin files, licence file, `#print axioms` output for the
  flagship theorem, import-closure module list.** Lead as recorded:
  effective Archimedean + p-adic Baker bounds, single-exponential,
  Thue/Thue–Mahler bounds, 0 sorry/custom axioms, toolchain
  v4.37.0-rc1 — *not our pin* v4.34.1 / Mathlib d13f23b7
  (`t10.md:161-168`, labelled **[claim]**). Fields 1–3 (identity vs
  Mathlib anchor, quantifier/hypothesis inventory, non-vacuity) are
  all BLOCKED: the decisive questions — are the `α_i` algebraic
  (not rational/integer bases only), are complex log branches
  handled, is the constant explicit with stated dependence on
  degree/height — are exactly t10 §6.4's audit list
  (`t10.md:209-213`) and cannot be answered from the claim.
  Fields 4–8 (axioms whitelist propext/Classical.choice/Quot.sound,
  pin diff v4.37-rc1 → v4.34.1, licence, closure LOC/RAM vs LTS
  single-file rules) likewise BLOCKED; t10 flags the LTS bar
  explicitly (`t10.md:181-188`). **Constant-usable test, stated for
  whoever fetches:** the constant is usable only if, plugged into
  the §4 two-log form at t17 (smallness exponent `(2t-1)/2 = 33/2`
  in `log y`, heights from `|A|, |B|` above), the initial Baker
  bound plus Baker–Davenport reduction leaves ≤10^6 cases — the
  third pre-registered Q kill (`t10.md:214-216`). A statement with
  explicit-but-astronomical constant fails this just as surely as
  an ineffective one; "explicit" in the claim is not "usable".
- **carlok/diaz-modulus-lean + baker-linear-forms-lean: KILL for
  this row** on t10 evidence — qualitative Baker (linear
  independence of logs), "no explicit constant, no bound on
  exponents", insufficient for Thue (`t10.md:169-172`). This is the
  "constant unusable" clause triggered in its strongest form.
- **Chudnovsky–Chudnovsky arXiv:2611.39117: KILL for this row** —
  ineffective measure, "insufficient for computation"
  (`t10.md:173-176`). Same clause.
- **TauCeti Thue/Thue–Mahler: not an import candidate** — reduction
  to unit equations formalised, Baker/Yu taken as hypotheses
  (`t10.md:177-179`); it evidences the reduction half is
  formalisable, the analytic half is the gap. (TauCeti's own audit
  is P07, dedup binding — not re-staffed here.)
- Naming trap screened (P00 Field 3): Bilu–Hanrot–**Voutier**
  primitive divisors (OBLIGATIONS row 24, pronic) is a different
  theorem; Thue solvers do not discharge it (`t10.md:11-20,107-109`).
  No joint "Bilu–Hanrot–Tzanakis" paper exists (`t10.md:11`).

## Paper statements for Batch Q (execution NOT done here)

**Q-test 1 — subfield structure (direct/composite route).** For
t = 17, 18, 19: `K_t = Q[z]/(g_{2t})`, `deg = 2t-1` = 33, 35, 37,
signature `(1, t-1)` (`t10.md:66-68`). Composite-field speedup needs
a small subfield of degree ≥ 3 (`t10.md:51-52,86-88`); expected
Galois group `S_{2t-1}` has none (`t10.md:87-88`, **[design]**
expectation, not evidence). Exact Q acceptance: exhibit a proper
subfield of degree `d`, `3 ≤ d < 2t-1`, with minimal polynomial +
embedding into `K_t`, or certify none exists (e.g. Galois group /
point-stabiliser maximality, with GRH-conditionality of the
computation labelled, never silently unconditional). Pre-registered
kill: **no subfield structure ⇒ direct route dead permanently**
(already paper-dead per §2(a)/(b) above; Q closes the composite
escape hatch formally). Degree table for the record, hand arithmetic
only: compositum / superelliptic field degree `(2t-1)(2t-2)` =
1056 / 1190 / 1332 vs largest general Thue field solved degree 33,
composite totally-real 2505 (`t10.md:50-52,199-203`) — our fields are
neither small nor totally real (signature `(1, t-1)`).

**Q-test 2 — Eisenstein degree growth (§4 variant).** At t = 3
(smallest): unknowns `(a1, a2, b1, b2, y)`, equations
`N(A) = R_3(y)`, `N(B) = y^3 + 1`, `Im(AB) = const` (bilinear,
`t10.md:133-141`); eliminate to a binary form equation and record
resultant degree + coefficient height, with the growth formula in t
stated, not just the t = 3 number. Pre-registered kills: **degree
explodes already at t = 3 ⇒ §4 variant dead**; survival bar from
t10 §6.3 is a Thue equation of degree ≤ 9 at t = 3, then price t17
(`t10.md:204-208`) — where the cyclotomic side has degree
`φ(34) = 16` (t18: `φ(36) = 12`, C19: `φ(38) = 18`, `t10.md:150-153`).
Coverage trap Q must answer, unnamed in the queue row: the §4
derivation as written is for **even y** (`gcd(R_t(y), y^t+1) = 1`
via both factors odd, `t10.md:120-123`); odd y is not covered by
this artefact, so even a Q pass closes at most the even-y half
unless an odd-y analogue is supplied. Representability
`R_t(y) = N(A)`, `y^t+1 = N(B)` holds only under a putative
solution, not in general (`t10.md:126-130`) — Q must not treat it
as an identity.

**Q-test 3 — reduced bound (only if import audit + Q-test 2 pass).**
Manufacture the two-log form at t17, explicit Baker bound from the
audited constant, Baker–Davenport reduction, count survivors
(`t10.md:214-216`). Pre-registered kill: **reduced bound > 10^6
cases ⇒ dead.** Reduction half alone is Lean-feasible
(~200–400 LOC **[design]**, `t10.md:110-115`) — that estimate covers
continued fractions, not the Baker import.

## Ceiling / venue

**BYPASS-shaped, in-repo only; LTS 0 direct; audit value INDIRECT.**
Ceilings as priced in the P12 row / t10 §7 **[design]**: direct Thue
<2% (now paper-KILL, so effectively 0 — the <2% was pre-audit
pricing), Eisenstein two-log variant 5–10%, most plausible t17
(smallest cyclotomic degree `φ(34)=16`, slack B=7, `t10.md:220-228`);
effective-Baker import being audit-clean ~30% **[design]**
(`t10.md:224-228`). If import + elimination + reduction all landed,
it would be an *independent* closure for individual t (like QR sieve
for C19), bypassing delta_class rather than paying it — it does not
unblock delta t17–19, Coleman true-annihilator, or cond2 t15–18
(`t10.md:218-220`), and `delta_paid` stays 0 until composed and
checked in-tree. LTS: external closure at a drifted pin
(v4.37-rc1 lead vs v4.34.1), no single-file extractability evidenced
— 0 direct, same caveat as other external imports. The durable
value is the audit itself: it "also serves every other
Baker-flavoured moonshot" (P12 row; `t10.md:226-228`), and two
candidates are now killed on paper without spending a fetch.
Do not staff a fetch for P12 alone ahead of higher-ceiling P1
verdicts; if ABC-RESEARCH artefacts arrive via P08/abc work (same
lead family), run the Field 1–8 audit then, constant-usable test
above. Credit chain if anything lands: Gemini-derived per its
aiXiv record — explicit credit required (`t10.md:229-231`).

RESULT batchP_P12=0 verdict=BLOCKED direct=KILL import=BLOCKED_fetch-needed variant=Q-spec delta_paid=0

Friction footer: the row bundles three unlike objects (a paper-dead
direct route, an unfetched import claim, an original-design variant)
under one kill criterion that only grammatically governs the import;
verdict had to be split P08-style (KILL / BLOCKED / Q-spec) or the
5–10% variant would be falsely killed / the import falsely passed.
Rule: rows bundling direct+import+variant pre-register a verdict per
part. Second friction: t10 §4's even-y restriction is invisible from
the queue row, same failure class as P08's even-y bridge — rule
(repeat, now twice): queue rows must carry parity/coverage
restrictions of the underlying artefact in the row scope. Third:
"constant unusable" needs the numeric usability test (≤10^6 reduced
cases at t17) stated in the row, else an explicit-but-astronomical
constant passes the audit wording while failing the mathematics.
Memory-tight respected: queue + t10 + P00 reads, two bounded greps,
one write; no git/Lean/heavy/GHA/download.
