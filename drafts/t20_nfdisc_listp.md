# t=20 `nfdisc([g,listP])` / partial maximal order — what it buys, what it does not

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light checks this
session: local PARI/GP help text (`?nfdisc`, `?nfbasis`,
`?nfcertify`, `??nfinit`, PARI 2.15.4 per STATUS) and two
toy GP runs at toy scale only. The t=20 job itself is NOT run
here; §5 is the exact serialized script for the main agent.
Templates/inputs: `drafts/branchA_t20_pipeline.md` (§§0–2,6),
`drafts/branchA_t20_t21_field_data.md` (§§2–3).

## 0. Verdict on the suggestion

Suggestion under audit: "PARI's `nfdisc([f, listP])` certifies
a listP-maximal order without factoring C70 (index primes need
p² ∣ disc), though exact 2-Selmer Hilbert symbols still need
its odd prime factors."

**Half right, and the half that is right does not unblock
Selmer.** Precisely:

- `nfbasis([T,listP])` / `nfinit([T,listP])` / `nfdisc([T,listP])`
  compute an order **maximal at the primes in `listP`** (plus
  PARI's private prime table, per `??nfinit`), without needing
  the full discriminant factored. That part is correct and is
  exactly the documented use case ("huge discriminant which is
  difficult to factor").
- It does **not** certify global maximality, does **not**
  return `d_K`, and does **not** determine the index. The
  returned `nf.disc` / `nfdisc` value is the discriminant of
  the **returned partial order**, not of `Z_K` (help text for
  `nfbasis`: "dK is set to the discriminant of the returned
  order"). Global certification is the separate step
  `nfcertify(nf)`, which returns a vector of composite
  integers; empty output ⇔ `nf.zk`/`nf.disc` correct. At t=20
  that step is precisely where C70 re-enters (§3).
- Exact Selmer still needs every prime divisor of C70, for
  reasons stronger than Hilbert symbols alone (§4): S itself,
  `|S_K|`, matrix size, ambient S-unit slots and beta-span
  targets at those primes are all unwritable until C70
  factors. **ECM gate (pipeline §1) remains the blocker;
  listP is a parallel/consolation job, not a bypass.**

## 1. t=20 arithmetic: where maximality is already known for free

Known (field draft §2, pipeline §0; product re-multiplied
exact there):

    g40 = z^39 + 4(z^38+...+1),  deg 39, signature (1,19)
    disc(g40) = -2^76 * 11135027 * C70
    C70 = 4987458368620855930264968946860906647446105228817981743262763923459333
          (70 digits, composite, no prime factor <= 1e7,
           not a perfect power, C70 mod 3 = 2)

Write `index = [Z_K : Z[z]] = 2^a * m`, `m` odd. From
`disc(g40) = index^2 * d_K`:

- `a <= 38`; `m^2 | 11135027*C70`; `11135027 ∤ m` (exponent 1
  in disc), so **`m^2 | C70`**.
- Index primes satisfy `p^2 | disc(g40)`. Hence maximality
  of the equation order `Z[z]` is already automatic at:
  every odd `p <= 1e7` (no such `p` divides C70, and
  `p = 11135027` has exponent 1), at `p = 11135027`, and at
  `p = 3` (3 ∤ disc). The **only** primes where maximality
  is unknown are `p | C70` with `p > 1e7` and `p^2 | C70`,
  plus `p = 2`.
- Dichotomy worth recording: either `m = 1` (order maximal
  at every odd prime; every `p | C70` ramifies, exponent 1)
  or `m > 1e7` (some squared prime factor `> 1e7` in C70),
  in which case `|d_K|` drops by `m^2 > 1e14` and root disc
  by a factor `> (1e7)^(2/39) ≈ 2.29` versus the `m = 1`
  value at the same `a`. No middle case exists. This does
  not decide which branch holds — deciding it is equivalent
  to detecting a squared factor of C70, i.e. factoring-grade
  information; there is no `gcd(C70, C70')` trick for a bare
  integer.

## 2. What `listP = [2]` buys (the only list worth running)

`nfinit([g40, [2]])` (or `nfdisc([g40,[2]])` if only the
number is wanted) computes an order `O'` maximal at 2
(and at private-table primes, all already automatic by §1).
Writing `disc(O')` for the returned value:

    disc(O') = disc(g40) / 4^a = -2^(76-2a) * 11135027 * C70
    disc(O') = m^2 * d_K,   m odd, m^2 | C70, m = 1 or m > 1e7

So the job returns exactly:

1. **`a = v_2(index)`** and hence **`v_2(d_K) = 76 - 2a`**
   (even, `>= 0`). Half-power prior from t8–t11 pattern is
   `a = 19`, `v_2(d_K) = 38` — prior only, this job is how
   it becomes data. Root-disc scenarios (pipeline §0):
   `a=0 → ~358`, `a=19 → ~182`, `a=38 → ~93`, each still
   divided by `m^(2/39)` if `m > 1`.
2. **A basis of an order maximal at 2** (`nf.zk`), i.e. the
   2-part of the integral basis: denominators are 2-powers
   only in the returned basis if `m` is absorbed nowhere
   else — assert this in-script (§5) rather than assuming
   the basis shape `1..z^19, z^20/2..z^38/2` (that shape is
   the `a = 19` guess, not data).
3. **Trustworthy `idealprimedec` at 2** (and at any prime
   not dividing an entry of `nfcertify` output, per
   `??nfinit`): decomposition at 2 is already known
   (total ramification, e=39), so this is a consistency
   check, not new data. Same at 3 and 11135027, whose
   decomposition types are already computed (pipeline §2).

What it does **not** buy, explicitly:

- Not `d_K`, not `index`, not `m`, not squarefree-ness of
  C70, not ramification status of any `p | C70`.
- Not a trustworthy `nf` for global routines. `??nfinit`
  warns a non-certified partial `nf` "could not have been
  trusted and may have caused routines using it to fail
  randomly", with `idealprimedec` at listed primes the
  named exception. So: **no `bnfinit`, `bnfsunit`,
  `bnfisprincipal`, class group, fundamental units, or
  exported `nfhilbert` rows from the partial `nf`.** Local
  Hilbert symbols at `P_2` depend mathematically only on
  maximality at 2, but PARI's implementation may use the
  global basis/different; treat any such value as a
  cross-check to be re-derived after C70 factors, never as
  export data. (This is stricter than the suggestion's
  "Hilbert symbols still need odd factors" — even the
  2-adic symbols are not export-grade from a partial `nf`.)
- Not gate 0: `nfsubfields`/`polgalois(g40)` are polynomial
  jobs and neither need nor are helped by the partial order.

List choice: **`listP = [2]` only.** Adding `11135027` is
harmless but information-free (maximality there is automatic,
§1) and may trigger needless round-4 work at that prime.
The bound form `nfinit([g40, 10^7])` is actively wasteful:
maximality at all odd `p <= 1e7` is already proved in §1;
do not ask PARI to redo it prime by prime.

## 3. `nfcertify` on the partial order: C70 returns

`nfcertify(nf_partial)` returns composite integers that must
be factored to certify maximality; empty ⇔ certified. At
t=20 the uncertified part is exactly the C70 part of
`disc(O')` (up to the known factors `2^(76-2a)` and
`11135027`): expect a non-empty return containing a composite
divisor of C70 (possibly C70 itself), **unless** PARI's
internal factorisation splits it — which is the ECM gate
again, with worse logging than the dedicated ECM script
(`drafts/t20_ecm_script.py`). Rules:

- Do not run `nfcertify` hoping it quietly factors C70; if
  it is run at all, it is inside the same serialized,
  timeboxed, logged slot as §5, and a non-empty return is
  recorded verbatim as the certificate obstruction.
- A non-empty `nfcertify` return is **not** a failure of
  the partial job: `a`, `v_2(d_K)` and the 2-maximal basis
  stand regardless. An empty return would be a major
  surprise (it would imply C70's squared part is trivial
  *and* PARI proved it) — if it happens, stop and
  re-derive: it would give `m = 1` and `d_K = disc(O')`,
  but S would *still* need the individual primes `p | C70`
  (§4), so ECM would still be owed for Selmer.

Toy calibration (light, this session, PARI 2.15.4): for
`x^3-12` (index 2) `nfinit([T,[3]])` already returns the
globally maximal order (private prime table covers 2) and
`nfcertify = []` — i.e. small-index toys cannot exhibit the
partial-order failure mode, because the private table
silently maximalises at small primes. Do not calibrate
expectations for t=20 on such toys; the semantics above are
from the `??nfinit` text, not from the toy.

## 4. Why Selmer is still blocked (stronger than Hilbert symbols)

Even granting `a` and the 2-maximal basis for free, the
exporter needs, per pipeline §§2–4:

- **S itself**: `S = {2,3} ∪ disc primes`; the C70 primes
  are unknown, and the 269 lesson says omitting a disc
  prime invalidates the matrix. `r = #distinct p|C70` and
  `R = Σ c_p` are unknown, so `|S_K| = 17+R`,
  `dim U_S = 37+R`, matrix size, norm-row count `4+r` and
  local-row total `33+R-r` are all symbolic.
- **Ambient slots at C70 primes**: S-unit generators carried
  by primes above each `p | C70` via `bnfisprincipal`
  (global maximal order + class data — partial `nf`
  untrusted, §2), with `e=0` assertions.
- **Beta spans at C70 primes**: targets `c_p - 1` per prime,
  witnesses, isotropy — all need the primes named.
- **Hilbert pairing rows** at every `v ∈ S`, including
  `p | C70` (the suggestion's point) and, for export
  purposes, at 2 as well (§2 trust caveat).

None of these is supplied by listP maximality. The ECM
1800s gate (pipeline §1, script `drafts/t20_ecm_script.py`)
therefore keeps its queue position: ahead of any t=20
Selmer spend, and ahead of this partial job too, since ECM
success makes the partial job moot (full `nfinit` then
subsumes it) while ECM timeout is exactly when the partial
job becomes the consolation that still extracts `a`.

## 5. Exact serialized job (main agent only, after ECM timeout or in a CAS gap)

One heavy CAS at a time; deg-39 round-4 at 2 has unknown
cost (full `nfinit` at C19 deg 37 was 112.9s for `bnfinit`;
partial-at-2 should be cheaper, but that is a guess — hence
the timebox). Pre-flight `free -h`, log header with tool/
version/params, RESULT/EXIT line, STATUS same turn.

```gp
\\ t20 partial maximal order at 2 only. PARI/GP 2.15.4.
\\ Does NOT factor C70, does NOT give d_K/index/m.
default(parisize, 4000000000);
g = x^39 + 4*sum(i=0,38,x^i);
C70 = 4987458368620855930264968946860906647446105228817981743262763923459333;
discg = -2^76 * 11135027 * C70;
t0 = getwalltime();
nf = nfinit([g, [2]]);
print("ms_nfinit_partial=", getwalltime()-t0);
print("sign=", nf.sign);
print("disc_partial=", nf.disc);
ratio = discg / nf.disc;
print("ratio_discg_over_partial=", ratio);
a = valuation(ratio, 2) / 2;
print("a_v2_index=", a, " v2_dK=", 76 - 2*a);
if(ratio != 4^a, error("ratio not a 4th power of 2: a not integral or disc mismatch"));
if(nf.disc != -2^(76-2*a) * 11135027 * C70, error("disc_partial shape mismatch"));
print("index_reported=", nf.index);
print("zk_denoms=", apply(z -> denominator(content(lift(z))), nf.zk));
dec2 = idealprimedec(nf, 2);
print("dec2=", apply(P -> [P.e, P.f], dec2));
cert = nfcertify(nf);
print("nfcertify=", cert);
print("RESULT t=20 listP=[2] a=", a, " v2_dK=", 76-2*a,
      " certify_empty=", cert == [], " exit=0");
quit;
```

Assertions that must hold / be recorded, in order:
`ratio` is exactly `4^a` with `0 <= a <= 38`;
`disc_partial` has the displayed shape (this is the check
that no odd maximalisation snuck in beyond §1's automatic
primes — if `disc_partial` differs by an odd factor, PARI
maximalised at some `p | C70` via the private table or
internal factoring, which would be new information about
`m` and must be flagged, not silently absorbed);
`dec2 = [[39,1]]`; `nfcertify` output verbatim.
`nf.index` from a partial `nf` is reported for the log
only — it is the index of the returned order's equation
order relation as PARI computes it, **not** certified
`[Z_K : Z[z]]` unless `nfcertify = []`; do not quote it as
the index in STATUS.

Run form (main agent, serialized):

    timeout 1800 gp -q drafts/t20_nfdisc_listp.gp \
      > drafts/pari_20261219_t20_listp.log 2>&1; echo EXIT:$?

(script file to be created from the block above at run time;
this draft deliberately does not create it, disjoint scope).
Timeout outcome: record as "2-part index unknown, cost >
1800s at deg 39", park with t=20; do not retry with a
larger `listP` (strictly more work, §2).

## 6. Queue position and decision rules

1. ECM on C70 first (pipeline §1): success ⇒ full `nfinit`
   subsumes everything here; this file becomes a footnote.
2. ECM timeout ⇒ this partial job is the next t=20 slot
   (extracts `a`, `v_2(d_K)`, 2-maximal basis; t=20 Selmer
   still parked). It may also slot into any CAS gap before
   ECM only if the gap is genuinely idle — it must not
   displace C13 certify / C7 export / t=8 pilot.
3. `a` outcome updates pipeline §0 root-disc scenarios from
   three branches to one (modulo `m`), and the integral
   basis guess; it does not change threshold, S, or any
   Selmer dimension. STATUS wording must say "2-part index
   only; odd index `m^2 | C70` unknown; S still unwritable".
4. Never upgrade: partial `nf.disc` is not `d_K`, partial
   basis is not an integral basis, `nfcertify` non-empty is
   the expected outcome, and no export row may cite the
   partial `nf`.

## Friction footer

- Slowed by: the suggestion's word "certifies" conflates
  three distinct PARI notions — maximal-at-listP
  (`nfbasis/nfinit/nfdisc [T,listP]`), global certification
  (`nfcertify`, empty ⇔ correct), and discriminant of the
  returned order vs `d_K`. Untangling them required the
  `??nfinit` long help, not the one-line `?nfdisc`. Toy
  calibration actively misleads here: private prime table
  maximalises small-index toys globally, so `nfcertify=[]`
  at toy scale says nothing about t=20.
- Guessed: deg-39 round-4-at-2 cost (timeboxed, not
  estimated); exact shape of `nfcertify` return at t=20
  (composite divisor of C70 expected, verbatim recording
  pre-registered either way); whether PARI internally
  attempts ECM factorisation inside `nfcertify` at this
  size. Computed/verified this session: help-text
  semantics, §1 maximality-for-free argument from
  `m^2 | C70` + no factor `<= 1e7`, `m=1` vs `m>1e7`
  dichotomy and root-disc factor `≈2.29`, toy runs.
- Rule that would help: external CAS suggestions naming a
  function + flag/list argument must be audited against the
  long help (`??fn`) for what is certified vs merely
  computed, and briefs must state which quantity the
  returned structure's fields denote under partial input
  (here: `nf.disc` = partial-order disc, `nf.index`
  uncertified) before any script is queued — "certifies a
  listP-maximal order" is true only with "at listP, and
  nothing global" attached, and that qualifier is the
  whole content at t=20.
