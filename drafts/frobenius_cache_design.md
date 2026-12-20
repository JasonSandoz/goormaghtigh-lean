# Frobenius cache design — Coleman at genus 15–20 (H2)

Status: DESIGN, nothing implemented/run. No Lean/git/heavy CAS
in this draft. Sage source read 2026-12-19 (Sage 10.10,
`hyperelliptic_padic_field.py`, `monsky_washnitzer.py`).
User suggestion being designed: cache the Frobenius matrix
once per (t,p); keep precision N minimal for Newton-polygon
root separation at genus 15–20 (t=16..21, g=t−1).

## 0. Headline: Sage already caches — per HK object only

`coleman_integrals_on_basis` (hyperelliptic_padic_field.py
~line 750) does:

```python
try:
    M_frob, forms = self._frob_calc
except AttributeError:
    M_frob, forms = self._frob_calc = (
        monsky_washnitzer.matrix_of_frobenius_hyperelliptic(self))
```

So repeated integrals on the **same** `HK` object reuse
(M_frob, forms) for free. The cache is lost when:

1. a new process starts (every script invocation today);
2. a new `HK` is built (benchmark builds one per case;
   `change_ring(Qp(p,prec))` per precision);
3. precision changes (new base ring ⇒ new HK);
4. Sage's own infinity-offset branch rebuilds `self` at
   higher precision mid-call (same source, ~line 720) —
   cache silently discarded there too.

Cheapest win first, before any disk cache: **one long-lived
Sage process per (t,p,prec) doing all disks/endpoints for
that curve**, reusing one HK. That is a script-structure
change, not new machinery, and it is exact (no serialisation
risk). Disk cache only pays if production is split across
processes/days — which, given the serial CAS queue and
timeboxes, it will be at t≥16. Design both layers.

## 1. What exactly is cached

`matrix_of_frobenius_hyperelliptic(Q,p,prec)` returns
`(M, forms)`:

- `M`: (d−1)×(d−1) = 2g×2g matrix over Qp(p,prec),
  Frobenius on MW cohomology, basis x^i dx/(2y),
  i=0..2g−1. Entries capped `add_bigoh(prec)`.
- `forms`: list of 2g exact differentials f_i with
  φ*(x^i dx/2y) = df_i + M[i]·basis. These are
  MonskyWashnitzer elements over QQ (rationalised in the
  computation), evaluated at endpoints each call
  (`ff(R(PP[0]),R(PP[1]))`).

**Caching M alone is insufficient**: the endpoint evaluation
needs `forms`. Any cache design that stores only the matrix
(the literal user suggestion) cannot reproduce
`coleman_integrals_on_basis` without recomputing forms —
which is most of the work (frob_basis_elements + reduce).
Cache the pair, or don't cache.

Serialisation options for forms, in order of preference:

1. **Pickle the pair** (`sage.misc.persist.save` / pickle of
   (M, forms)) keyed as §2. Risk: pickle ties cache to Sage
   version + class layout; acceptable if key includes Sage
   version and load failure = recompute, never error-out.
   Must toy-test at t=7: save, fresh process, load, inject
   `HK._frob_calc = (M, forms)`, integral P→Q identical to
   uncached (valuations + values mod 3^prec).
2. **Coefficient export**: forms are elements of a quotient
   ring; export numerator polys in x,y over QQ as
   [num,den] string pairs (same discipline as Selmer JSON),
   rebuild MW elements on load. More work, version-stable,
   auditable, and the only form that could ever feed a
   certificate. Defer until a lead gate actually passes and
   data becomes export-grade; pickle for exploration.
3. Rejected: caching only M + recomputing forms;
   caching integrals per endpoint pair (endpoints change
   with subdisk refinement; M/forms are the invariant part).

Injection point: set `HK._frob_calc` before first integral.
Private attribute — pin Sage version in key, assert shape
(2g×2g, len(forms)=2g) on load, fall back to recompute on
any mismatch. Never monkey-patch Sage source.

## 2. Cache key — (t,p) is not enough

Key must determine M/forms uniquely:

```
(t, p, prec, model_id, sage_version, basis_id)
```

- `model_id`: scaled monic model coefficients hash
  (V²=Σ X^i/4^(d−i)+1/4^(d+1), d=2t−1; benchmark header).
  A different scaling ⇒ different M. Hash the exact
  Fraction coefficient list, sha256, in filename + sidecar.
- `prec`: M entries are capped at prec; a prec=10 cache
  cannot serve prec=20. Conversely prec=20 cache truncated
  to 10 is *probably* valid but unproved — do not truncate
  silently; treat prec as exact key component. (If
  truncation is ever wanted, prove by t=7 comparison first
  and record as its own gate.)
- `basis_id`: "x^i dx/2y i=0..2g-1" — guards against basis
  convention drift across Sage versions.
- Adjusted internal precision M=adjusted_prec(p,prec) is
  derived, not keyed, but record it in sidecar provenance.

Filename: `drafts/frob_cache/t{t}_p{p}_prec{prec}_{modelhash8}.sobj`
plus `.json` sidecar: key fields, Sage version, wall time,
peak RSS, M valuations fingerprint, forms coefficient
height, RESULT line. CAS-log discipline: sidecar
self-describes; a cache file without sidecar is not trusted.

Invalidation: model change, Sage upgrade, or failed
verification (§4) ⇒ delete/ignore, recompute. No TTL —
mathematics doesn't expire; provenance does.

## 3. Minimal precision N — root separation is not the binding constraint

User suggestion: keep N minimal for Newton-polygon root
separation. Audit: three separate precision needs, take max:

1. **Root/disk separation**: endpoints must land in correct
   residue disks and Hensel centres must be separated from
   other roots. For our disks this is cheap: centres are
   rational/Hensel with explicit congruences (y≡2 mod 81
   etc.); separation is proved by the congruence, not by
   working precision. N_sep ≈ digits in the congruence
   modulus (≤4 at mod 81, p=3) + margin.
2. **Lead-gate valuation decision**: need v_p(c0) exactly,
   i.e. prec > v_p(c0) + (annihilator row height loss).
   Observed C7: v3(c0)∈{1,2} at P*, up to 5 on subdisk;
   rows are kernel basis over Qp — primitive normalisation
   must be fixed before valuations mean anything (row
   scaling shifts v_p(c0); export primitive rows only).
   N_gate ≈ max v_p(c0) seen + 3 guard digits. Unknown
   a priori at t≥16; start prec=10, escalate only if a
   valuation hits prec−2 (censored), record censoring.
3. **Frobenius matrix correctness**: Sage internally uses
   adjusted_prec(p,prec) > prec; output capped at prec.
   No extra user-side margin needed, but precision is
   HEURISTIC until proved-precision recorded (standing
   label in sage_coleman_fix_general.py) — cache does not
   change that label.

So minimal N is set by (2), not root separation. Prec=10
default stands; prec sweep in benchmark (5,10,20 at t=7)
prices the exponent before committing t=16..21. Do not run
genus 15–20 at prec=20 "for safety": MW reduction cost
grows with both g and prec, and an unneeded digit is the
most expensive kind. Escalation rule: prec += 5 only on
censored valuation or failed verification, logged.

Note p=3 vs p=5: prec is in p-adic digits; prec=10 at p=5
is more absolute precision than at p=3. Compare gates in
valuation units, not digits, when transferring t=7 (p=3)
experience to 3|t curves (p=5).

## 4. Verification gate (cache must not become a trust hole)

On first load per (t,p,prec), and after any Sage upgrade:

- Recompute one known integral both ways (cached injection
  vs fresh HK): log D0 P=(0,4^-t)→Q=(0,-4^-t), compare
  2g values exactly mod p^prec. Mismatch ⇒ cache deleted,
  incident logged, no data exported from it.
- Check M shape, forms length, sidecar hash = model hash.
- Record verification in sidecar (`verified_against_fresh:
  true, date, integral fingerprint valuations`).

This is the same discipline as Selmer verifier mutation
tests: cached object is guilty until one fresh comparison.

## 5. Expected payoff — measure before building

Unknown until benchmark runs: fraction of per-integral cost
that is matrix_of_frobenius vs tiny integrals + endpoint
evaluation + linear algebra (2g×2g solve each call, not
cached by Sage — M_sys inverse recomputed per call; could
cache (M^T−I)^{-1} alongside, same key, cheap to add).

Order of operations:

1. Benchmark sweep t=6..14 prec=10 (already scripted) —
   get per-case seconds; but benchmark does ONE integral
   per HK, so it prices cold cost only.
2. Add warm measurement: second integral, same HK, diff
   endpoints. Warm/cold ratio = cache payoff ceiling.
   If warm ≈ cold, disk cache is pointless; stop here.
3. Only if warm << cold: implement pickle cache + §4 gate,
   toy at t=7, then t=13, then production t≥16.
4. Long-lived-process restructure (§0) regardless — free.

Genus 15–20 warning: even warm, tiny integrals and the
2g solve scale with g; cache does not fix Sage BBK scaling
risk (risk register). Benchmark extrapolation gate still
applies before promising t=18/21 Coleman data.

## 6. Interaction with existing scripts

- `coleman_scaling_benchmark.py`: add `--warm` second
  integral + record `seconds_integral_warm`; cold/warm in
  JSONL. No cache code in benchmark (it measures, not
  produces).
- `sage_coleman_fix_general.py`: production path; add
  `--frob-cache DIR` (default off), load/inject/verify per
  §§2–4, export provenance fields `frob_cache: hit/miss/
  verified`, key hash in RESULT line.
- Ramified-disk route (W-split tiny+coleman): W→P0 leg
  reuses same HK/cache; tiny leg uncached (cheap, local).
  Subdisk refinement changes endpoints only — cache hit
  across refinement levels is the main production win.
- One heavy CAS job at a time still applies to cache
  *creation*; cache *load* + warm integrals still count
  as the CAS slot (memory), just shorter.

## Friction footer

- Slowed by: user suggestion said "cache Frobenius matrix"
  but Sage's unit of reuse is (M, forms) pair on HK object;
  matrix-only cache would have been built wrong. Rule:
  cache briefs name the exact object Sage reuses
  (`_frob_calc`) and what else the call consumes.
- Guessed: warm/cold cost split (benchmark not yet run),
  pickle stability of MW forms across processes (toy test
  specified, not run — no heavy CAS in this brief),
  prec=10 sufficiency at t≥16 (censoring rule instead of
  promise).
- Rule candidate for agents.md: before designing a cache,
  read the library source for existing per-object caching;
  key = everything the cached object mathematically
  depends on (model hash + prec + version), never just
  the headline parameters (t,p).
