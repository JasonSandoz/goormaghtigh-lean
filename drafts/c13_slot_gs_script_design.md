# C13 Slot GS script design — `c13_gs_shaving.gp` (Route A test)

Date: 2026-12-20 (H2 swarm54 1/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Design only — it authorises no
run. Writing the script is a separate scope from running it;
the run is main-held, serialised, cap 600s pre-registered.

Authority: `drafts/gs_delta_class_c13_exec.md` §1–§2 Slot GS
(G0–G5) and §4 (success/claim assembly);
`drafts/delta_class_queue_v3.md` §4 (Slot V gates Slot GS).
This sheet turns G0–G5 into an exact script structure. Where
it adds a mechanism the exec sheet left open (u0 construction,
§3 below), the mechanism is verified in-script or the script
stops — nothing here is assumed into a claim.

## 0. Precondition and target (assumed, asserted, never trusted)

Slot GS runs **only if Slot V landed as expected**:
`RESULT c13_valuations rankV=32 kerVdim=13 permBlock=1
unitValsZero=1 decPinned=1`, EXIT:0, in
`drafts/pari_20261220_c13_sgen_valuations.log`. The GS script
re-asserts this at runtime (§2); any deviation and the script
refuses before G0 — the expected-space script must not run on
a deviating candidate space (exec §2, queue §4).

Target, binary: unique candidate α ∈ span{a0..a12} (dyadic
rank 13) with coord_P2(α) = u0 (unramified line), sign(α) > 0,
some odd 𝔭 ∈ S_K with Legendre(α/𝔭) = −1. Success certifies
(★), hence δ_class ≤ 8 **conditional on 2-tower finiteness
(unproved)** — that hypothesis travels in the same sentence
as any δ_class ≤ 8 quote, with δ_unit = 0, slack 8, route
(rank-bound only, σ untouched, B1/B2a provisional). Failure at
any gate is a decided `shave=0` or a defect stop (§7), never
near-closure.

## 1. File layout and embedded data

One file, `drafts/c13_gs_shaving.gp`, mirroring Slot V script
conventions (`c13_sgen_valuations.gp`): header comment with
spec pointers, run commands, expected values, deviation rule,
friction footer; `default(parisize, 2000000000)`;
`stage()/fail()/assert()` helpers identical in shape; START
self-description (gp `version()`, date, command, mode);
stage prints before each stage's work; exactly one RESULT
line on every decided path; **missing RESULT = failure even
on EXIT:0**; logs never overwritten (`test ! -e` guards are
main's, in the run commands §8).

GP has no JSON parser, so all export/Slot-V data is embedded
verbatim, transcribed by a throwaway Python generator (writer
scope) with a round-trip check against sources, exactly as
Slot V embedded `ambientGeneratorCoeffs`. Embedded blocks:

| block | shape | source |
|---|---|---|
| `coeffs[1..14]` a0..a13 | 14 × 25 rationals, ascending | export `ambientGeneratorCoeffs[0..13]` |
| `decList[1..32]` | (p, e, f, norm) per prime, Slot-V dec order | Slot V log V1 emission |
| `Vbits[1..32]` | 32 bit-strings length 45 | Slot V log V2 emission |
| `coordUnits` A | 27 × 13 F2 (cols coord(a0..a12)) | export `localRowsFast.places["2"].coordGens` |
| `coordA13` | 27 bits | same, column a13 |
| `coordAll` | 27 × 45 F2 (for φ_v consistency, §3) | same, all columns |
| `gram` G | 27 × 27 F2 | export `localRowsFast.places["2"].gram` |
| control spec (§6) | same blocks for control field | control export + its Slot V log |

Runtime provenance asserts (before G0, drift = stop):
`externstr("sha256sum …")` pins for
`drafts/c13_selmer_export.json`
(`b7140d91…5967e`, as pinned in the Slot V script), the
Slot V log (sha pinned by writer after Slot V lands — the
script cannot be finalised before that log exists), and, in
C13 mode, the negative-control log (§6). Also grep-assert via
`externstr` that the Slot V log contains the expected RESULT
line verbatim. Run from repo root or the sha asserts fail —
by design.

**Why no rep basis:** the export's P2 coord basis is abstract.
`testCoeffs`/`testLabels` (ambient_a0..a24, a26, a27) are
*not* rep elements — their coordGens columns are not unit
vectors (checked 2026-12-20, read-only). No rep elements for
the 27-dim basis are exported, so "discrete-log α0 into the
rep basis" (exec G1 wording) is not directly implementable.
§3 gives the equivalent pairing-functional construction that
needs only exported data, with direct `nfhilbert`
verification. Writer must not invent reps; if exporter source
later surfaces rep elements, that is a redesign, not a patch.

## 2. Stage G−1: consume Slot V verbatim (no second dec order)

1. Assert embedded `decList` has 32 entries, exactly one
   p = 2 (assert it is index 1; if Slot V dec order puts P2
   elsewhere, writer pins that index as `iP2` — script never
   assumes), 31 odd, no p = 269, p-values in S_fin order
   `[2, 3, 538073, 1167482317, 3456875449, 140841385373621]`
   grouped by rational prime.
2. Re-derive dec with `idealprimedec` over S_fin in S_fin
   order and assert equality with embedded `decList`
   (p, e, f, norm per entry). This is a *check* that the
   embedded order is the order GP produces now — the sweep
   in G4 iterates the embedded list, so a GP-version dec
   reordering stops the script instead of silently
   re-pointing `star_prime_index`.
3. Pure-F2 checks on embedded `Vbits`: rank 32, ker dim 13,
   a13..a44 block a permutation matrix, a0..a12 columns zero.
   (Re-deriving V by `idealval` is Slot V's job; duplicating
   it here would create a second, divergent artefact. α's
   own valuations are checked directly in G4.)
4. Assert a0 = −1, a13 = x^13/2, all embedded gens nonzero,
   coeff lengths 25 — same shape asserts as Slot V.

Deviation anywhere: `stage FAIL …` + `error`, no RESULT.

## 3. Stages G0–G1: provenance, gram calibration, u0

### G0 provenance (exec G0 verbatim)

`bnf = bnfinit(g, 1)`, g = x^25 + 4·Σ_{i=0}^{24} x^i.
Assert deg 25, signature (1,12), disc/index as Slot V V0,
`bnf.clgp` trivial (order 1), `#bnf.fu == 12`. GRH-conditional
provenance only — the test itself is explicit-element
arithmetic; mismatch = stop. No `bnfcertify`, no
`bnfisprincipal` on a non-S ideal, anywhere in the script
(writer greps the finished script for `bnfcertify` = 0 hits;
main re-greps before running).

### G1a gram calibration (new, required by §1)

The whole coord-space argument rests on G being the Hilbert
pairing gram in the coord basis: for all j, k,
G(coord(a_j), coord(a_k)) = (1 − nfhilbert(nf, a_j, a_k, P2))/2.
Export flags say the v=2 gram is "norm-image (0 nfhilbert at
P2)", so this identity is a claim to test, not a definition.
Pre-registered calibration subset (writer may expand only if
the control run, §6, shows `nfhilbert` at P2 is cheap):
j ∈ 0..13 against k = 0 and k = 13, plus diagonal j = k for
j ∈ 0..13 — ≤ 42 `nfhilbert` calls, each timed in the stage
print. Any mismatch: stop, no membership test (basis/gram
convention defect; Route A undecided, not dead).
Also assert G nonsingular over F2 (rank 27) and
rank(A) = 13 (dyadic injection, re-derived from embedded A).

### G1b u0 by pairing functional

u0 is characterised by hilbert(u0, x) = (−1)^{v_P2(x)} for
all x: = +1 on units, −1 on a uniformizer (exec §1(iii)).
In coord space, with φ_v the valuation-parity functional
(φ_v(coord(a_j)) = V[iP2][j], j = 0..44, from embedded V):

1. Solve φ_v (27 bits) from `coordAll` and the P2 row of V;
   assert consistency on all 45 columns (residual zero) and
   φ_v ≠ 0. Inconsistency = stop (coord/V misalignment).
2. `w0 = G⁻¹ φ_vᵀ` over F2. Assert w0 ≠ 0 and φ_v(w0) = 0
   (v_P2(u0) even; equivalently G(w0,w0) = 0). Either
   failure = stop.
3. Emit `u0_coords` as a 27-bit string (exec G1 RESULT
   requirement, as a stage line — the single RESULT line is
   reserved for the verdict, §7).
4. Independent representative check: α0 = −3 ∈ K (Q2(√−3)
   is the unramified quadratic; −3 ≡ 5 mod 8). Assert by
   direct `nfhilbert`: hilbert(−3, a_j) = +1 for j = 0..12,
   hilbert(−3, a13) = −1 (a13 asserted `idealval` = 1 at P2
   first), and `idealval(nf, −3, P2)` even. This verifies
   the three §1(iii) properties on an explicit element and
   pins the sign conventions of `nfhilbert` in-run. Failure
   = stop — do not search over other α0 shapes; a failure
   here means convention/mechanism defect, and shopping for
   a passing α0 would void the verification.

Note what G1 does *not* do: it does not discrete-log −3.
w0 is defined by the pairing identity; G2 asks whether the
global-unit span hits it; G3/G4 verify the resulting α
directly. The chain coord-space → α → direct Hilbert/Legendre
checks is closed in G3 (§5), so no step rests on unexported
reps.

## 4. Stage G2: membership (binary gate 1)

Solve A·c = w0 over F2 (`matsolve` on `Mod(A,2)` or kernel
of augmented matrix; writer's choice, residual asserted).

- No solution: emit c-space evidence (rank(A) = 13,
  rank([A|w0]) = 14) and finish decided:
  `RESULT c13_gs_shaving shave=0 reason=u0-not-in-span …`
  (§7 shape), EXIT:0. Route A dead with computed units.
  Do not widen to true units, odd-valuation α, or ker V
  extras (none exist under the §0 precondition).
- Solution: unique by rank(A) = 13 — assert uniqueness
  (ker A = 0, already from rank). Emit `c` as 13-bit string.
  c ≠ 0 automatically (w0 ≠ 0); assert anyway.

## 5. Stage G3: α, sign, direct Hilbert closure (binary gate 2)

1. α = ∏_{j=0}^{12} a_j^{c_j} as explicit element: polynomial
   product mod g from embedded coeffs, exact rationals.
   Emit α coeffs (25 rationals, ascending) verbatim — the
   certificate element, recomputable from the log alone.
2. Direct closure checks (all asserted, failure = defect
   stop, no RESULT): `idealval(nf, α, P2)` even;
   hilbert(α, a_j) = +1, j = 0..12; hilbert(α, a13) = −1.
   Together with G1b.4 this says α/(−3) pairs trivially with
   units and uniformizer, i.e. α is on the unramified line —
   verified on the element, not just in coord space.
3. Sign at the unique real place: assert `polrootsreal(g)`
   returns exactly one root r; evaluate α(r) at precision
   100, 200, 400 digits (`default(realprecision, …)`),
   assert sign stable across all three and |α(r)| bounded
   away from 0 relative to precision (emit the three values'
   signs and the 400-digit value). If GP's exact sign
   routine for nf elements is available in the pinned gp
   version, writer prefers it and cross-checks against the
   numeric sign; disagreement = stop. (Writer verifies API
   availability offline from GP docs/source, not by trial
   runs in the production slot.)
   - sign < 0: finish decided,
     `RESULT … shave=0 reason=sign …`, EXIT:0, α coeffs and
     c already emitted. Narrow-class shave only; no sign
     fix via a0 (leaves the dyadic line, exec §1(ii)).

## 6. Stage G4: Legendre sweep (binary gate 3) + G5 control

### G4 sweep

For the 31 odd primes in embedded dec order (skip iP2):
assert `idealval(nf, α, 𝔭) == 0` first (α a unit at 𝔭 by
ker V; nonzero valuation = bug alarm, stop, no RESULT).
Symbol s_𝔭 = α^((N𝔭−1)/2) mod 𝔭 via `nfmodpr(nf, α, 𝔭)`
raised in the residue field; assert result is ±1 exactly
(0 or anything else = alarm, stop). If `idealkronecker`
exists in the pinned GP, writer cross-checks it against the
powmod symbol on the first odd prime; disagreement = stop.
Emit the full 31-symbol vector as a `+`/`-` string in dec
order, plus per-prime (dec index, p, f, norm, symbol) lines
so `star_prime_index` is unambiguous: **1-based index into
the full 32-entry dec list**, with p emitted beside it.

G4a Legendre calibration (exec G5 positive control, folded
here): for the first three odd primes, for y ∈ {α, x, x+1,
a14} (x = Mod(x,g) generator element), assert powmod symbol
equals `kronecker(norm of nfmodpr image, p)` — independent
norm-to-F_p computation. Require at least one −1 among
calibration symbols; if none, extend y = x^i, i = 1..10, at
the first prime until a −1 appears (must exist for q > 2);
failure to find one = stop (Legendre code suspect).

- Some s_𝔭 = −1: (★) certified. Finish with success RESULT
  (§7), `star_prime_index` = first such dec index.
- All +1: finish decided,
  `RESULT … shave=0 reason=all-symbols-plus …`, EXIT:0.
  Symbol vector retained in log as φ_α-on-S-classes datum.

### G5 negative control (runs first, own log)

Same script, `MODE` switch: script reads mode from
environment (`getenv("GS_MODE")`; writer verifies `getenv`
in pinned GP, fallback a /tmp driver file that sets `MODE`
then `\r`s the script — either way mode is printed in START
and asserted ∈ {`c13`, `control`}). Control field: C7
(certified δ = 0, clgp trivial; t8 acceptable alternative —
writer picks one, pins it, records why). Control spec block
embedded like §1 from that field's export, **numbers redone
for that field, never transplanted from C13**: own g, S_fin,
dec list, V, coordUnits (rank = t_control), gram
(dim = deg + 2), own Slot V log as precondition (control is
not runnable until its Slot V analogue has landed as
expected; that slot is cap 300s nf-only, separate scope).
Pipeline G−1..G4 identical, parameterised by the spec block;
RESULT line `RESULT c7_gs_shaving_control shave=<0|1> …`
(field name per chosen control).

- Control `shave=1`: contradicts certify (d ≥ 1 at a δ = 0
  field) ⇒ pipeline bug. C13 run must not start; any C13
  claim is aborted regardless of G1–G4. This is a defect
  stop for the whole experiment, reported as such.
- Control `shave=0` (any reason): negative control passes;
  reason recorded verbatim. C13 mode asserts the control
  log's sha and greps its RESULT `shave=0` before G0, and
  emits `control=negative` in its RESULT. No control log,
  no C13 run — `control=partial` is not a success shape
  (exec §4 requires control negative).

## 7. RESULT shapes and deviation branches

Exactly one RESULT line per decided run; defect stops print
`stage FAIL <msg>` and error with **no** RESULT (missing
RESULT = failure, per log contract). EXIT:0 iff a RESULT
line was emitted. Timeout (600s cap) = undecided, reported
as such; cap never extended, certify caps untouched.

Success (exec §4 shape, verbatim field order):
```
RESULT c13_gs_shaving shave=1 star_prime_index=<i> sign=+1 control=negative dclass_hi=8 finiteness=open dunit=0 slack=8
```
Decided failures (same trailing fields, `dclass_hi=na` —
no δ_class claim of any strength):
```
RESULT c13_gs_shaving shave=0 reason=u0-not-in-span control=negative dclass_hi=na finiteness=open dunit=0 slack=8
RESULT c13_gs_shaving shave=0 reason=sign control=negative dclass_hi=na finiteness=open dunit=0 slack=8
RESULT c13_gs_shaving shave=0 reason=all-symbols-plus control=negative dclass_hi=na finiteness=open dunit=0 slack=8
```

| deviation | branch |
|---|---|
| Slot V log sha/RESULT mismatch | refuse pre-G0, no RESULT |
| dec re-derivation ≠ embedded | defect stop, no RESULT |
| G0 clgp/#fu/disc mismatch | defect stop, no RESULT |
| G1a gram calibration mismatch | defect stop, Route A undecided |
| φ_v inconsistent / w0 = 0 / φ_v(w0) = 1 | defect stop, no RESULT |
| −3 three-property check fails | defect stop, no α0 shopping |
| G2 no solution | RESULT shave=0 u0-not-in-span |
| G3 Hilbert closure fails | defect stop (coord↔element break) |
| G3 sign < 0 / sign unstable | RESULT shave=0 sign / defect stop |
| G4 valuation ≠ 0 or symbol ∉ {±1} | bug alarm, defect stop |
| G4a calibration mismatch / no −1 found | defect stop |
| G4 all +1 | RESULT shave=0 all-symbols-plus |
| control shave=1 | abort experiment, C13 not run |
| timeout 600s | undecided, no claim, no cap extension |

Claim assembly on success is exec §4's conditional sentence
verbatim in spirit: δ_class ≤ 8 by S-quotient shave of GS
d ≤ 9, **conditional on 2-tower finiteness (unproved)**,
δ_unit = 0, rank-bound modulo finiteness and B1/B2a, GRH
label not removed, σ untouched. STATUS/OBLIGATIONS and
`delta_class_queue_v3.md` C13 row updated same turn by main;
supersede in place.

## 8. Run protocol (main-held, for the writer to embed in header)

```sh
# control first (after its Slot V analogue lands as expected)
test ! -e drafts/pari_20261220_c7_gs_control.log && \
GS_MODE=control timeout 600 gp -q drafts/c13_gs_shaving.gp \
    > drafts/pari_20261220_c7_gs_control.log 2>&1; echo EXIT:$?
# C13 only if control RESULT shave=0
test ! -e drafts/pari_20261220_c13_gs_shaving.log && \
GS_MODE=c13 timeout 600 gp -q drafts/c13_gs_shaving.gp \
    > drafts/pari_20261220_c13_gs_shaving.log 2>&1; echo EXIT:$?
```

gp by exact path (`~/miniforge3/envs/sage/bin/gp`, not bare
`gp` — PATH failure already bitten once this run); resolved
path echoed in log header by main. One heavy CAS at a time;
memory gate per standing rule logged before launch. Stage
timings in-log identify which stage owns any timeout; a
timeout inside G1a calibration means nfhilbert-at-P2 cost
was misjudged — redesign calibration, do not raise the cap.

## Friction footer

- Trouble: exec G1 says "discrete-log into the exporter's
  rep basis", but no rep elements are exported and
  `testCoeffs` only look like reps (their coord columns are
  not unit vectors) — a writer following the wording
  literally would either stall or invent a basis, and an
  invented basis silently redefines u0, so G2 could
  "succeed" on the wrong line and G4 certify (★) for an α
  that is not unramified. Second trap: the v=2 gram is
  norm-image-derived with 0 nfhilbert calls behind it, so
  treating G as the Hilbert gram by definition begs the
  exact convention the membership test depends on.
- Rule: u0 is constructed by its pairing functional
  (w0 = G⁻¹φ_v) from exported data only; every convention
  the construction relies on — gram = Hilbert gram (G1a
  calibration), φ_v consistency, −3 three-property check,
  α Hilbert closure in G3 — is asserted in-script against
  direct `nfhilbert`/`idealval` before any RESULT; control
  field numbers are redone, never transplanted; decided
  `shave=0` (RESULT, EXIT:0) is kept distinct from defect
  stops (no RESULT) so no outcome reads as near-closure.
- Expected effect: script is writable the moment Slot V and
  control Slot V logs exist to pin shas against; the binary
  Route A test decides in one gated 600s slot with the
  certificate (c, α coeffs, symbol vector, star prime)
  recomputable from the log alone; and any convention defect
  stops the script before it can emit a shave claim.
