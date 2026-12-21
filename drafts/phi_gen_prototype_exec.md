# φ generator prototype — exact exec checklist (t10)

Date: 2026-12-20 (H2 swarm57 9/10). Scope: this file only.
Checklist only — no Lean, git, CAS, commit, or code by this
agent; nothing here is run or checked. Sources:
`drafts/phi_transcription_prototype_design.md` (swarm55 10/10)
and `drafts/gen_phi_bridge_design_check.md` (swarm56 8/10,
gaps G1–G8 folded in below; each step cites its gap where
one applies). Executor: whoever takes the prototype slot —
generator author first, then main for the serialized Lean
check. Work top to bottom; a failed box stops the slot at
that stage (see §9 exit), it is never skipped or reordered.

## 0. Ceiling, carried in every artefact of this slot

t10 φ finite layer only. δ_unit^hi = 0 conditional on the
labelled inputs (§6); δ_class open at t10, honest slack
B = 5, shave 3 owed conditional on unproved 2-tower
finiteness if GS-routed; rank-bound use provisional on the
unit-identification and true-generator fields (spelled out,
never bare shorthand, in any emitted text — G4); σ/cond2 at
t10 not de-conditioned by this file; GRH label unmoved.
No name, header, doc line, or report from this slot may say
or imply δ = 0, GRH removed, or t10 closed. φ contributes
zero submittable bytes until §8 acceptance passes whole.

## 1. Pre-slot decisions (record before writing anything)

- [ ] G1 decision paragraph written into the generator
  header template and the slot report: which
  `lts_packaging_v4` §2.3 option is taken — coefficients
  enter the emitted file as unidentified transcribed data,
  identification carried as an explicit labelled field,
  no corollary quotable without that field discharged or
  carried. No silent settlement of the packaging decision.
- [ ] G3 ruling recorded: emitted file carries the finite
  layer only. No stub labelled structure, no angle-bracket
  prose fields, no corollary against a δ vocabulary that
  does not exist yet. Structure/corollary wait for written
  field types reviewed against the vacuity trap (never
  placeholder-Prop-shaped, never mod-only congruences).
- [ ] G8 script-pin ruling recorded: either the φ script
  sha256 `ce08edd1…7478b` is pinned in the generator header
  alongside log/export, or the pin is dropped everywhere.
  No half-pin. Note the owed PINNED-table refactor will
  move the script sha when it lands; pin moves with it,
  log RESULTs unchanged.
- [ ] Pins re-hashed at slot start and compared, not
  assumed: φ log `drafts/delta_unit_legendre_t10_20261220.log`
  sha256 `6f83fec2…547918c`; export
  `drafts/t10_selmer_fast_v3.json` sha256 `339fa5af…cdaf`.
  Drift = stop, report, do not re-pin silently.

## 2. Generator write (`drafts/gen_phi_bridge.py`, sole writer)

- [ ] CLI exactly: curve selector t10, log path, selmer
  export path, out path `drafts/h2_phi_t10_bridge.lean`,
  plus a check mode that regenerates and byte-compares.
- [ ] t10 registry row hard-coded in the generator: t=10,
  degree 19, index 512, threshold 7, kerDimUpper 2,
  S_fin = [2, 3, 3253, 346501, 17594986063, 58665747109],
  omittedModelBadPrimes=[], certifyMode=0, honest slack
  B=5, scale factor 2, expected RESULT fields, pinned
  sha256 of log and export (and script per §1 ruling).
  No curve branches; later curves are registry rows only.
- [ ] Deterministic emission: CERT_JSON row order preserved
  (greedy rank-increasing provenance order, never sorted),
  fixed formatting, header per §4. Check mode byte-identical
  or refusal.
- [ ] Nothing hand-copied: every emitted number derives
  from the pinned log/export through the generator.

## 3. Refuse-to-emit asserts (all before any byte is written)

On any refusal: exit nonzero, named reason, out file and
any sentinel byte-untouched. Verify untouched-ness, do not
assume it (record out-file sha256 before/after in the log).

1. [ ] sha256 of log and export equal pins; exactly one
   CERT_JSON line and one RESULT line in the log; RESULT
   fields equal registry (rank=10, t=10, dunit_hi=0,
   rows=10, pmax_used=19, GRH_class=open, slack=5);
   CERT_JSON field/t/rank/dunit_hi agree with RESULT.
2. [ ] Export facts equal registry (t, degree, index,
   threshold, kerDimUpper, S_fin, omitted=[], certifyMode=0);
   honest slack recomputed as threshold − kerDimUpper = 5,
   never read from the export slack field alone.
3. [ ] Row shape: exactly 10 rows; each p odd prime
   ≤ Pmax=2000, p ∤ 512, p ∉ S_fin; h monic, coefficients
   in [0,p), 1 ≤ deg h ≤ 18; bits length 10, entries 0/1.
   Expected p multiset {5,5,7,7,7,11,13,13,17,19} and h
   degrees 2,2,1,1,17,3,2,2,2,1 — mismatch is a refusal,
   not a new fact to absorb.
4. [ ] Denominator set of `ambientGeneratorCoeffs[0..9]`
   asserted ⊆ {1,2} (scale factor 2 exact); shape 10×19;
   a₀ = −1 row exact. Any other denominator = refusal
   (other curves carry their own registry scale factor).
5. [ ] Independent recomputation in the generator, pure
   Python, log bits never trusted: h ∣ g mod p where
   g = z¹⁹ + 4(z¹⁸+…+1); h irreducible by the
   gcd(x^(p^i) − x, h) = 1 test for 1 ≤ i ≤ deg(h)/2
   (G6: the −x is in the spec, not just the script);
   every symbol bit recomputed from the coefficients
   including the 2⁻¹ scaling mod p; F₂-rank of the 10
   masks = 10. Any mismatch = refusal.
6. [ ] Inverse witness computed in the generator and both
   F₂ products asserted identity in Python before emission;
   orientation documented in the emitted header.
7. [ ] Forbidden-token assert on the full emitted text
   including comments (G4): zero double-quote characters;
   word-boundary regex scan (pinned matching rule, not
   substring, not token-only) for sorry / admit / axiom /
   native_decide / macro / syntax / elab / attribute;
   no line-initial #. Assert is the backstop — header
   template is token-clean by construction (§4), so a
   trip here is a template defect to fix, not a refusal
   to route around.

## 4. Emitted header (token-clean by construction, G4)

- [ ] Block comment only; no string literals anywhere.
- [ ] Carries: pins, RESULT fields quoted with quote
  characters removed (never described as verbatim),
  G1 decision paragraph, §0 ceiling sentence whole.
- [ ] Header prose itself avoids every forbidden word
  (including describing the axiom gate) and spells the
  identification / true-generator fields in words — no
  bare B1/B2/C1/C2-style shorthand in emitted text.
- [ ] States plainly: finite layer only, labelled inputs
  absent (G3), coefficients unidentified data (G1),
  inverse-witness orientation, row order = log order.

## 5. Emitted Lean finite layer (shape, per design §2–§3)

- [ ] Import-free plain Lean; namespace
  `GoormaghtighH2PhiT10`; data as Nat/Int literals in
  Lists only — no Fin, no Vector, no Mathlib types.
- [ ] Data: scaled unit coefficients (10×19, ascending),
  certRows as (p, h, mask) triples with mask = Σ bits[i]·2ⁱ,
  10 inverse-witness masks, plain-def constants for
  t / degree / index / S_fin / B=5.
- [ ] Routines structural recursion + explicit fuel only;
  no well-founded recursion anywhere (kernel decide cannot
  unfold it — main shape risk, design §5.1). Polynomial
  arithmetic mod p: trim / add / sub / mul (reduced each
  step) / mod-by-monic-h / binary-exponentiation powMod
  recursing on exponent bits by halving, never unary.
- [ ] rowOk per row, all conjuncts present: p odd,
  p ∤ 512, p ∉ S_fin, h monic, coefficients < p,
  g mod p divisible by h, irreducible via
  gcd(x^(p^i) − x, h) = 1 for 1 ≤ i ≤ deg(h)/2 with
  fuel-bounded gcd (fuel = deg h + 2; exhaustion returns
  a sentinel that fails the check, never passes),
  recomputed symbol mask equals emitted mask, and any
  symbol residue other than exactly [1] or [p−1] makes
  rowOk false (zero or non-±1 is a defect, never a
  dropped column).
- [ ] G6 honesty: rowOk does not check p prime or
  p ∤ coefficient denominators (generator-side at t10,
  where dens ⊆ {1,2} and p odd covers denominators).
  No emitted text may claim rowOk's conditions are
  exactly Dedekind's hypotheses; the unchecked items are
  named in the header as generator-asserted, owed to the
  future labelled field type. (Registry warning for
  later curves: t15 dens {1,2,3,6} breaks the p-odd
  shortcut; C13 index 2¹²·269 breaks hard-coded 512.)
- [ ] Theorems, exact spelling `by decide +kernel` for
  every finite theorem (G5 — spelling pinned in text,
  not left for the axiom gate to catch): rows_ok
  (all rows rowOk; split per-row only if §7 timing
  forces it), inv_ok (mask product = identity over F₂
  by parity-of-AND), shape pins (10 rows, 10×19
  coefficients, a₀ row = [−2,0,…,0]).
- [ ] ker_trivial from inv_ok by applying inverse rows —
  no 1024-case decide. G5: parity/popcount lemma route
  sketched before the slot (induction on bits with fuel,
  matching the §3 shape) or explicitly priced as an
  unknown in the slot plan; a stall here is reported as
  proof-work cost, not misread as a decide shape defect.

## 6. Labelled layer — explicitly not in this slot

- [ ] No structure, no corollary, no δ statement emitted
  (G3). The four owed fields are recorded in the slot
  report only, as future work with types to be written
  and vacuity-reviewed first: unit identification,
  Dedekind rows (including G6's primality/denominator
  items), symbol-is-Legendre (including 2⁻¹ scaling),
  δ_unit bound (Dirichlet rank/torsion accounting;
  registry note: t9 clgp=[2] accounting belongs here).
- [ ] Nothing from this slot is quotable at δ strength
  until those fields exist typed, discharged or carried.

## 7. Serialized check (main only, one Lean job at a time)

- [ ] Pre-registered before running: exact
  `~/.elan/bin/lean` path in log header, MemAvailable
  ≥ 300 Mi gate logged, timeout 600 s. A timeout is a
  shape defect to diagnose, never a cap raised silently.
- [ ] Record wall time and peak RSS (G7) in the log.
  Expected seconds (worst row p=7, deg h=17, ~10⁴
  small-Nat ops per symbol); t10 timing is never
  extrapolated to C19 or to an eleven-curve leaf.
- [ ] G2 size record: emitted lines/bytes total, routine
  vs data split, against the ~1,300-line / ~130 KB
  per-curve soft ceiling. Merge shape (routine once per
  leaf vs per curve, name collisions with cond2 helpers)
  is priced from this number before any generalisation.
- [ ] Axiom gate on all theorems: none/propext only; no
  sorryAx / ofReduceBool / Classical / Quot surprises —
  anything else is a defect to explain, not absorb.
  The print-axioms scratch lives in a separate scratch
  file, never appended to the emitted file (G4).
- [ ] G8 both-pin: check on repo Lean v4.34.1 and on
  submission v4.33.1, or record in the slot report why
  prototype stage defers the submission pin. Import-free
  List/bitwise API drift is exactly the risk.
- [ ] Generalisation gates recorded, not run here: C19
  scratch timing (split per-row/per-symbol if rows_ok
  decide exceeds ~120 s), Σ decide across curves in one
  leaf budgeted against LTS CI 30 min / ~7 GB per file
  with the cond2 ~34 s datum as co-tenant (G7), registry
  checklist G8 (per-curve scale factor, C13 [269]
  handling, C13/C19 missing fu/clgp keys, iso-curve
  honest-vs-nominal slack recomputed per row).

## 8. Mutations (pre-registered, binding labels, /tmp copies)

Quote per-mutation with its label, never bare EXIT codes.
Each Lean mutation runs serialized under §7 discipline.

- [ ] M1 binding=rows_ok/symbolMask: flip one bit of one
  mask → rows_ok decide must fail.
- [ ] M2 binding=rows_ok/irreducible: replace deg-17 h
  with a reducible degree-17 list (generator constructs
  it) → rows_ok must fail; record whether irreducibility
  or divisibility caught it.
- [ ] M3 binding=rows_ok/gcd-fuel: gcd fuel set to 1 →
  rows_ok must fail via the sentinel path.
- [ ] M4 binding=inv_ok: flip one bit of one inverse
  mask → inv_ok decide must fail.
- [ ] M5 binding=unitCoeffs2: change one nonzero a₁
  coefficient → rows_ok must fail; if it does not, record
  symbol-invisible-at-these-primes as non-binding with
  reason, do not count it.
- [ ] M6 binding=generator-refusal: one flipped CERT_JSON
  bit in a log copy → generator refuses on recomputation,
  out file sha256 unchanged; one changed unit coefficient
  in an export copy → sha refusal, out file unchanged.
  Add the G4 case: a header-template word tripping the
  token scan → refusal naming the token, out untouched.

## 9. Acceptance and exit (exactly one of two)

Acceptance, all required:
1. [ ] Generator emits; check mode byte-identical; M6
   refusal matrix green; zero forbidden tokens including
   double-quote, scan rule as pinned in §3.7.
2. [ ] Serialized Lean EXIT:0 inside the 600 s cap; wall
   time + peak RSS + size split logged; axiom gate clean
   per §7; both-pin result or deferral recorded.
3. [ ] M1–M5 each fail with pre-registered binding label
   (M5 non-binding outcome recorded honestly if it occurs).
4. [ ] Docs fold same turn: STATUS / plan / OBLIGATIONS /
   status sheets record t10 transcription state change
   (log-resident → generator-emitted → Lean-checked) with
   §0 ceiling whole; estimate moves only as pre-registered
   in rejudge24/25, never invented at landing. Nothing
   committed/pushed/submitted without Jason approval.

Exit is exactly one of: (a) prototype landed — shape,
timing, and size measured; generalisation to other curves
is a new scoped decision gated on §7's C19/CI/registry
items; or (b) logged shape/timing/proof-work defect with
the failing stage and box named. Anything less leaves φ
at zero submittable bytes and says so in the report.

## Friction footer

- Trouble: the design's gaps were packaging-shaped, not
  mathematical — header prose that would trip its own
  token scan, banned shorthand in the ceiling sentence,
  coefficients entering under a stay-out rule without a
  recorded decision, untyped labelled fields one stub
  away from vacuity, and an "exactly Dedekind" claim its
  own rowOk did not support. An executor working from
  the design alone would reproduce all five faithfully.
- Rule: exec checklists for transcription slots fold the
  design-check gaps in as pre-slot decision boxes and
  per-stage asserts (decision recorded before writing,
  token-clean by construction with scan as backstop,
  finite-layer-only until field types exist, size and
  peak RSS recorded beside wall time), so the slot
  cannot silently settle what the design left open.
- Expected effect: prototype runs once, lands at
  quotable strength or fails at a named box; generalisation
  inherits priced size/timing/decision checklists instead
  of eleven copies of the same five surprises.
- Guessed: nothing numerical — pins, rows, slack, and
  ceilings copied from the two source drafts. Judgement:
  box ordering, M6 token-scan case addition, and treating
  §1 decisions as slot-blocking rather than report-only.
