# Iso-row replacement plan: C19 / t16 / t17

Date: 2026-12-19. Scope: this file only; no Lean/git/heavy CAS.
Uncommitted until both walls finished (Jason).

## 0. State (from RESULT logs, all GRH=1, cond1=1, depUsed=0)

| curve | log | rank | kerDim | isoUsed | true span at v=2 | threshold t-3 |
|---|---|---|---|---|---|---|
| C19 | pari_20261219_c19_selmer_fast3.log | 46 | 6 | 1 | 17/18 | 16 |
| t16 | pari_20261219_t16_selmer_fast1.log | 53 | 3 | 2 | 13/15 | 13 |
| t17 | pari_20261219_t17_selmer_fast1.log | 26 | 5 | 2 | 14/16 | 14 |

All iso rows are at **v=2 only** (norm test set {-1,2,5},
constraint rank 3/3 — the correct spanning set for Q_2^*/sq per
`drafts/c7_iso_constraints_audit.md`; no odd-place iso anywhere
in these three runs). Every other place reached span target on
certified point/quadpair/divpoly rows. Iso rows are
ALGEBRAIC-B2a: in some maximal isotropic of ker N_2 containing
the true rows, not proved in Im delta_2, never witnesses
(`drafts/c7_true_local_rows.md` sec.0).

## 1. Headline: replacement is not on the critical path

The assembly consumes an **upper bound** dim Sel <= t-3 (and
rank r <= that bound for Coleman/Ann dimension), not exact
dim Sel. Dropping the iso rows from M:

- True Selmer classes still lie in ker M_true: every remaining
  row is norm or certified-true, hence vanishes on Selmer.
  Iso rows are the only rows whose vanishing is unproved;
  removing them can only enlarge the kernel, never exclude a
  true class. This is the safe direction.
- rank M_true >= rank M - isoUsed, so
  kerDim_true <= kerDim + isoUsed:
  C19 <= 7 (thr 16), t16 <= 5 (thr 13), t17 <= 7 (thr 14).
  Slack >= 7 everywhere. Zero-slack curves (t6) had isoUsed=0,
  so no curve is in the regime where iso rows carry the bound.
- sigma/cond1 is unaffected: sigStageFast pairs ambient
  candidates at P2 and never reads M's local rows
  (t17_selmer_fast.gp:455ff). d0 in ker M_true is automatic
  (d0 was in ker M; fewer rows). GRH label unchanged.

**Decision: quote kerDimUpper = kerDim + isoUsed with
isoUsed>0 flagged, and do not spend a CAS slot on replacement
unless a consumer needs exact dim Sel** (e.g. parity/CT read
r = s - rho - dim Sha[2]_div, or generator search targeting
exactly s classes). Exactness consumers must state so in their
brief; threshold consumers take the upper bound.

Exporter change owed (next time any of the three reruns for
another reason; not a standalone slot): print both
`kerDim` (with iso, ALGEBRAIC-B2a) and `kerDimUpper`
(= amb - rank of M with iso rows deleted, computed, not
kerDim+isoUsed by arithmetic — the iso rows might be globally
dependent, in which case kerDimUpper = kerDim and the bound is
exact for free). Check first whether that is already the case:
recompute rank from exported JSON/log rows if available;
C19/t16/t17 JSON+verifier are still owed, so fold this field
into that export rather than rerunning for it.

## 2. If exact dim is needed: replacement routes, in order

Diagnosis from the logs — the search **exhausted its bounds**,
it did not hit the classify cap (20000; no cap line) and
reserve=0 everywhere (no certified row was globally dependent;
every certified independent row was accepted):

- Quad family: certpass abundant (C19: 410+355 over d=5,-1;
  t17: 610+355) but accepted only 2/2/5 total — certified quad
  betas saturate a proper subspace at v=2, same phenomenon as
  point families at C7. Widening Amax=40 / q=4 is **not**
  expected to help; do not staff it without a dimension
  argument for where the missing directions live
  (c7_true_local_rows.md sec.5 stop rule).
- Divpoly family: `uncertifiedIndependent` is the signal —
  norm-passing, within-place independent candidates whose
  Hensel square cert failed: C19 m3:81, m4:11; t16 m3:81,
  m4:39; t17 m3:27, m4:36. These are plausibly true rows
  rejected by a sufficient-not-necessary cert (s must be a
  unit mod 2 and s^2 = R mod (P,8); R square in A_2 with
  non-unit or deeper sqrt is invisible). Only 1-2 more
  independent rows are needed per curve.

Route A (cheapest, cert strengthening, same candidate pools):
exact square test for R in A_2 = Q_2[y]/(P) replacing/augmenting
henselSquareCert for the uncertifiedIndependent candidates:
factor P over Q_2 (polfactorpadic / factorpadic), R square iff
square in each component field; test per component via
idealstar/ideallog in the component number field at the prime
above 2, exactly as squareInQuad does at degree 2 (valuation
even + ideallog even mod pr^(2e+1)). Toy-validate on known
square/non-square R including the non-unit-s edge case before
the slot (standing rule). Acceptance unchanged: named cert,
(-1)^m norm identity asserted, global-rank increase reported.
Budget: cert test only on independent norm-pass candidates
(<= ~120/curve from log counts); coordFast already paid.
Pre-register: if Route A certifies >= isoUsed new independent
rows, isoUsed=0 and kerDim is exact; if it certifies some but
< isoUsed, quote the improved kerDimUpper and stop — do not
chain into Route B in the same slot.

Route B (pool widening, only if A fails): divpoly m=5,6 at
v=2 — currently skipped ("Hensel cert cap 8^m") — becomes
viable **only with Route A's exact cert** (no 8^m search);
coeff bounds Bnd m3: 2->3, m4: 1->2 with call-count budget
stated in the brief (tried grows as (2*Bnd+1)^m x 4 variants;
norm filter first, cert only on independent norm-pass).
Half-integer-root divpoly variants stay excluded unless the
cert handles non-integral P (Route A component test does;
Hensel form does not — state which cert each variant uses).

Route C (B2a justification instead of replacement): prove the
chosen iso beta lies in Im delta_2. Not expected to work by
dimension alone: Im delta_2 is *a* maximal isotropic of
ker N_2 containing the true span; at codimension 1 (C19) the
quotient (true span)^perp/(true span) is 2-dim symplectic and
has 3 isotropic lines, only one of which is Im delta_2 — the
norm constraints already imposed do not distinguish them.
Any Route C attempt must name the extra local condition that
does (e.g. Cassels pairing against a known Sha/divisibility
class, or explicit divisor realisation = Route A/B in
disguise). Do not staff Route C without that named condition.

## 3. Bookkeeping until replaced

- STATUS/plan quotes: "kerDim 6 (isoUsed=1, ALGEBRAIC-B2a;
  kerDimUpper 7)" etc. Never quote bare kerDim for these
  three as exact dim Sel / fake dim.
- JSON export (owed for all three): iso witnesses keep
  family:"iso" with pool exponents/labels; verifier recomputes
  norm orthogonality vs {-1,2,5} from JSON (audit sec. fix)
  and rank with iso rows deleted = kerDimUpper field.
- Lean F2KernelCert instantiation for these curves: either
  omit iso rows (cert proves kerDimUpper bound; slack field
  absorbs it) or include them only under a labelled B2a field.
  Omitting is preferred: fewer decide rows, no theory field.
- Parity/CT/generator-search briefs for C19/t16/t17 must use
  s <= kerDimUpper, not s = kerDim, until isoUsed=0.

## Friction footer

- Trouble: isoUsed>0 was carried as an open "replace true row"
  obligation on the critical path (MEMORY/STATUS caveats)
  without checking whether any consumer needs exactness; all
  three curves have >=7 slack against threshold, so the
  obligation was blocking nothing. Separately, the divpoly
  cert is sufficient-not-necessary and its false negatives
  (uncertifiedIndependent 11-81/curve) were logged but never
  read as the replacement signal; the natural reflex —
  widen quad Amax — targets the family that demonstrably
  saturates.
- Rule: every ALGEBRAIC-B2a / isoUsed>0 result ships with
  kerDimUpper (rank recomputed with iso rows deleted) and the
  threshold slack in the same RESULT/STATUS line; replacement
  work is staffed only by a named exactness consumer.
  True-row search logs must report uncertifiedIndependent as a
  first-class count, and a shortfall with
  uncertifiedIndependent >= shortfall routes to cert
  strengthening before any pool widening.
- Expected effect: iso rows stop masquerading as blockers;
  if exactness is ever needed, one cert-strengthening slot
  (Route A) is pre-scoped with measured candidate counts
  instead of an open-ended search widening.
