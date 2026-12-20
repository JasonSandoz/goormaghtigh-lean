# Idealstar cross-check patch — independent σ coordinates at 𝔓₂

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Patch **spec** only, companion to
`drafts/sigma_export_patch.md` (already applied to all four
exporters) and `drafts/user_sigma_snippet_audit.md` §2–§3 (source
design; toy t=3 verified there and re-verified here, §1).
Purpose: compute σ : Sel_fake → K₂*/K₂*² a second, unrelated way
(`idealstar`/`ideallog` coordinates instead of `nfhilbert`
pairings) in the same export, so `ker Σ` / cond1 at C13 — the
real Stoll gate — is checked by two PARI mechanisms before it is
trusted. **Cross-check, not replacement**: `nfhilbert` stays
primary (γ spanning certificate, γ exported for halving cond2);
the theory identification (coordinates really are K₂*/K₂*²)
stays labelled B2a/Stoll-S1a either way. Nothing committed.

## 0. Design decisions (read before applying)

1. **Gated by curve, C7 timing first.** `idealstar` structure
   cost at deg 13/25/37, modulus norm 2²⁷/2⁵¹/2⁷⁵, is
   unmeasured; marginal `ideallog` cost is ~70× below
   `nfhilbert` at deg 5. There is **no usable internal
   timeout**: GP `alarm` interrupts are not catchable by
   `iferr` (toy-verified 2026-12-19: `iferr(alarm(1,...),E,...)`
   returns the error object, handler never runs), so a hanging
   structure computation would take the whole export with it
   under the queue's external `timeout`. Hence enable flags:
   C7 **on** (deg 13 timing gate, s=1 so cond1 vacuous — this
   run prices the mechanism), C13/C19 **off** until the C7 log
   lands, general script on iff `t ≤ 8` unless env override.
   Queue order (C7 → C13 → C19) means flipping the C13/C19
   flags after C7 timing costs no rerun: neither has run yet.
   Decision rule at C7 log: structure_ms ≤ 60s ⇒ enable C13;
   ≤ 300s ⇒ enable C13 only, re-decide C19 after C13 timing;
   > 300s or failure ⇒ drop cross-check, `nfhilbert` only,
   cond1 does not depend on it. Record decision in STATUS
   same turn.
2. **Structure early, coordinates late.** The expensive,
   unmeasured part is `idealstar(nf, 𝔓₂^{2e+1}, 2, 2)`, which
   needs only `nf`. Compute it immediately after
   `nf = nfinit(g)` in each script (before `bnfinit`/ambient/
   beta stages), print timing at once. If it hangs, the run
   dies having spent ~nothing and the operator flips the flag;
   if it succeeds, coordinates later are `amb + 2` `ideallog`
   calls, negligible. Do **not** move it next to `sigStage`:
   that is after the expensive Selmer stages, exactly where a
   hang destroys the most work.
3. **Never abort the Selmer export.** Ordinary errors in
   either stage are caught (`iferr`) and exported as
   `status:"failed"` with the error string; disabled exports
   `status:"disabled"`. Disagreement with the Hilbert block
   (ker, G0, sigmaD0) is **recorded, not asserted** — it is
   the signal this block exists to produce, and aborting would
   lose the Selmer matrix needed to diagnose it. Hard-assert
   only shape facts that indicate code bugs in this block
   itself (unit-part valuation, §2), and even those go through
   the `iferr` path, not `error()` to top level.
4. **Sibling JSON block, not inside `stollSigma`.**
   `sigJson(sig)` returns a closed object in all four scripts;
   insert `"idealstarCrosscheck": idlJson(idl)` adjacent to
   the existing `stollSigma` insertion (§3). Verifier reads
   both blocks; neither trusts the other's derived fields.

## 1. Toy re-verification (t=3, light GP, 2026-12-19)

`g = x⁵+4(x⁴+…+1)`, `P2 = idealprimedec(nf,2)[1]`, e=5, f=1,
`bid = idealstar(nf, idealpow(nf,P2,11), 2, 2)`:
`bid.cyc = [16,4,2,2,2,2]` (all even, #cyc = 6 = 2t),
`bid.gen` = 5 integral-basis `t_COL` + final `t_INT` 5;
`nfbasistoalg(nf, bid.gen[i])` works for both shapes (power-
basis polmods, halves present). `coord2` as in audit §2:
`coord(-z) = coord(4-1/z) = [0,0,0,1,0,1,1]`, `coord(1) = 0`.
`gettime()` diffs are unreliable here (returned −5ms for the
structure call; known reset trap) — canonical block uses
`getwalltime()` diffs. `alarm`+`iferr` non-catchability as §0.1.

## 2. Canonical GP block (identical in all four scripts)

Insert with the other helper definitions, after the `sigStage`
block (reuses `sigJvec/sigJmat/sigBool/sigCoeffJson`; note the
applied scripts brace-wrapped the multi-line `sigJ*` helpers —
this block is brace-wrapped throughout, per sigma patch §5).
Uses globals `nf`, `g`. Avoids the name `theta`.

```gp
\\ ---- Idealstar sigma cross-check at P2 (idealstar_crosscheck_patch.md) ----
\\ idlBidStage(t, P2, enable): structure only; call right after nfinit.
\\ Returns [status, bid, cyc, modulusExp, structure_ms, errStr]
\\   status: 0 disabled / 1 ok / -1 failed (never aborts export)
idlBidStage(t, P2, enable) = {
  my(e = 2*t - 1, t0, bid, cyc);
  if(!enable, return([0, 0, [], 2*e+1, 0, ""]));
  if(P2.e != e || P2.f != 1,
     return([-1, 0, [], 2*e+1, 0, "P2 not totally ramified e=2t-1 f=1"]));
  t0 = getwalltime();
  bid = iferr(idealstar(nf, idealpow(nf, P2, 2*e+1), 2, 2),
              E, Str(E));
  if(type(bid) == "t_STR",
     return([-1, 0, [], 2*e+1, getwalltime()-t0, bid]));
  cyc = bid.cyc;
  if(#cyc != 2*t || sum(i=1,#cyc, cyc[i] % 2) != 0,
     return([-1, 0, cyc, 2*e+1, getwalltime()-t0,
             "cyc shape: need 2t components, all even"]));
  print("idealstar structure_ms=", getwalltime()-t0,
        " cyc=", cyc, " modulusExp=", 2*e+1);
  [1, bid, cyc, 2*e+1, getwalltime()-t0, ""];
};
\\ idlCoordStage(idlb, gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords):
\\   call immediately after sigStage. Returns bundle:
\\   1 status  2 coordAmb ((2t+1) x amb)  3 idlSigma ((2t+1) x s)
\\   4 coordD0 5 coordMinusZ 6 coord4MinusTheta 7 g0ok 0/1
\\   8 kerDim  9 kerBasis (s x kerDim)   10 cond1 (-1 null/0/1)
\\   11 rankCoordAmb 12 coords_ms 13 bidGenCoeffs (power basis)
\\   14 cyc 15 modulusExp 16 structure_ms 17 errStr
idlCoordStage(idlb, gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords) = {
  my(bid, pi2, s, coord, coordAmb, idlSigma, coordD0, cMZ, c4T,
     ker, kerDim, kerBasis, cond1, t0, genCoeffs, res);
  if(idlb[1] != 1,
     return([idlb[1], matrix(0,0), matrix(0,0), [], [], [], 0,
             -1, matrix(0,0), -1, -1, 0, [], idlb[3], idlb[4],
             idlb[5], idlb[6]]));
  bid = idlb[2]; s = matsize(Bmat)[2]; t0 = getwalltime();
  res = iferr({
    pi2 = Mod(gens[piIdx], g);
    if(idealval(nf, pi2, P2) != 1, error("pi2 not uniformizer"));
    coord = (alpha) -> {
      my(a = Mod(alpha, g), v, u, lg);
      v = idealval(nf, a, P2); u = a / pi2^v;
      if(idealval(nf, u, P2) != 0, error("unit part not a unit"));
      lg = ideallog(nf, u, bid) % 2;
      concat([v % 2], Vec(lg));
    };
    coordAmb = matrix(2*t+1, amb, i, j, coord(gens[j])[i]);
    idlSigma = matrix(2*t+1, s, i, j,
      sum(k=1,amb, coordAmb[i,k]*Bmat[k,j]) % 2);
    coordD0 = vector(2*t+1, i,
      sum(k=1,amb, coordAmb[i,k]*d0vec[k]) % 2);
    cMZ = coord(Mod(-x, g));
    c4T = coord(4 - 1/Mod(x, g));
    ker = matker(Mod(idlSigma, 2)); kerDim = matsize(ker)[2];
    kerBasis = matrix(s, kerDim, i, j, lift(ker[i,j]));
    cond1 = if(kerDim == 0, 1,
      if(kerDim == 1 &&
         vector(s, i, kerBasis[i,1]) == d0coords, 1, 0));
    genCoeffs = vector(#bid.gen, i, nfbasistoalg(nf, bid.gen[i]));
    [1, coordAmb, idlSigma, coordD0, cMZ, c4T,
     if(cMZ == c4T && cMZ == coordD0, 1, 0),
     kerDim, kerBasis, cond1,
     matrank(Mod(coordAmb, 2)), getwalltime()-t0,
     genCoeffs, idlb[3], idlb[4], idlb[5], ""];
  }, E, Str(E));
  if(type(res) == "t_STR",
     return([-1, matrix(0,0), matrix(0,0), [], [], [], 0,
             -1, matrix(0,0), -1, -1, 0, [], idlb[3], idlb[4],
             idlb[5], res]));
  print("idealstar coords_ms=", res[12], " kerDim=", res[8],
        " cond1=", res[10], " g0ok=", res[7],
        " rankCoordAmb=", res[11]);
  res;
};
idlJson(idl) = {
  if(idl[1] != 1, return(Str(
    "{\"status\":\"", if(idl[1] == 0, "disabled", "failed"),
    "\",\"modulusExp\":", idl[15],
    ",\"structure_ms\":", idl[16],
    ",\"error\":\"", idl[17], "\"}")));
  Str("{\"status\":\"ok\",\"prime\":2",
    ",\"modulusExp\":", idl[15],
    ",\"cyc\":", sigJvec(idl[14]),
    ",\"structure_ms\":", idl[16],
    ",\"coords_ms\":", idl[12],
    ",\"idealstarCoords\":", sigJmat(idl[2]),
    ",\"idealstarSigma\":", sigJmat(idl[3]),
    ",\"coordD0\":", sigJvec(idl[4]),
    ",\"coordMinusZ\":", sigJvec(idl[5]),
    ",\"coord4MinusTheta\":", sigJvec(idl[6]),
    ",\"g0CoordEqual\":", sigBool(idl[7]),
    ",\"kerIdealstarDim\":", idl[8],
    ",\"kerIdealstarBasis\":", sigJmat(idl[9]),
    ",\"cond1Idealstar\":", sigBool(idl[10]),
    ",\"rankCoordAmb\":", idl[11],
    ",\"bidGenCoeffs\":[", concat(vector(#idl[13], i,
      Str(if(i>1,",",""), sigCoeffJson(idl[13][i])))), "]",
    ",\"flags\":\"coords THEORY-BRIDGE-B2a/Stoll-S1a; ",
    "ker/cond1 verifier-recomputed; cross-check vs stollSigma\"}");
};
```

Notes. (a) `cycmod=2` does not quotient by squares (audit §2);
coordinates are `ideallog(unit part) % 2` plus valuation parity,
`2t+1` bits. Well-definedness rests on `#cyc = 2t`, all even —
asserted in `idlBidStage`, exported for the verifier.
(b) `ideallog` is only ever fed the stripped unit part
`alpha/pi2^v` with valuation re-asserted 0 (audit F9: raw
non-unit logs are representation-dependent garbage).
(c) `rankCoordAmb` is diagnosis only, **not** a gate: ambient
generators need not span K₂*/K₂*² locally (same column-side
issue as sigma patch §1). Spanning of the coordinate map itself
is certified by the cyc shape, not by ambient rank.
(d) `cond1Idealstar` is computed unconditionally (no
`complete` analogue): if the Hilbert γ pool ever fails to span
(`complete:false`, `cond1:null`), the idealstar block still
decides cond1 — rescue path, still labelled B2a.
(e) `bidGenCoeffs` are power-basis `[num,den]` pairs via
`nfbasistoalg`, same convention as `testCoeffs`; they enable an
optional verifier reconstruction check (§5.6), not a gate.
(f) Error strings are interpolated into JSON unescaped; PARI
error strings observed contain no double quotes, but the
applier must confirm on the C7 run — if one ever does, strip
quotes in `idlJson` rather than debugging JSON downstream.

## 3. Per-script instantiation (exact insertion points)

Line numbers are the applied-sigma state, 2026-12-19; re-grep
before applying, they drift. Two insertions per script: early
structure (right after `nf = nfinit(g);`) and late coordinates
(immediately after the `sig = sigStage(...)` line, reusing its
exact arguments). JSON sibling next to `stollSigma`; RESULT
tokens appended.

**C7** (`amb=18`, `t=7`, `π₂=gens[8]`, enable=1). After
`nf = nfinit(g);` (`c7_selmer_export.gp:187`):
```gp
idlb = idlBidStage(7, idealprimedec(nf,2)[1], 1);
```
After `sig = sigStage(gens, 18, 7, dec[1][1], 8, ...)` (`:359`):
```gp
idl = idlCoordStage(idlb, gens, 18, 7, dec[1][1], 8, matrix(18,1,i,j,d0[i]), d0, [1]);
stage("idealstar coords");
```
JSON chain after `",\"stollSigma\":", sigJson(sig),` (`:397`):
```gp
  ",\"idealstarCrosscheck\":", idlJson(idl),
```
RESULT (`:402`) append:
`" idealstar_ms=", idl[16], " idl_ker=", idl[8], " idl_cond1=", idl[10], " idl_g0ok=", idl[7],`

**C13** (enable=0 until C7 timing decision, §0.1). After
`nf = nfinit(g);` (`c13_selmer_export.gp:489`):
```gp
idlb = idlBidStage(13, idealprimedec(nf,2)[1], 0);
```
After `sig = sigStage(final[3], amb, 13, P2_13, 14, ...)`
(`:578`), reusing `Bmat13`/`d0coords13`:
```gp
idl = idlCoordStage(idlb, final[3], amb, 13, P2_13, 14, Bmat13, mask_to_list(final[9], amb), d0coords13);
stage("idealstar coords");
```
Note: `idlb` is computed on `nf` before the 269-variant
decision; `nf`/`P2` do not depend on the variant, only `gens`
do, and coordinates use `final[3]` — enlarged-269 path is
covered with no extra structure cost. JSON: `filewrite` at
`:642` becomes
```gp
filewrite(fd, Str("], \"stollSigma\": ", sigJson(sig), ", \"idealstarCrosscheck\": ", idlJson(idl), "}"));
```
RESULT (`:648`) append tokens as C7.

**C19** (`amb=52`, `t=19`, `π₂=gens[20]`, enable=0 until C13
timing). After `nf = nfinit(g);` (`c19_selmer_export.gp:233`,
before the ~113s `bnfinit` — structure timing is then visible
before committing to that stage too):
```gp
idlb = idlBidStage(19, idealprimedec(nf,2)[1], 0);
```
After `sig = sigStage(gens, 52, 19, SKbyP[1][1], 20, KB, d0, d0coords19)` (`:426`):
```gp
idl = idlCoordStage(idlb, gens, 52, 19, SKbyP[1][1], 20, KB, d0, d0coords19);
stage("idealstar coords");
```
JSON after `write(out, " \"stollSigma\": ", sigJson(sig), ",");`
(`:479`):
```gp
write(out, " \"idealstarCrosscheck\": ", idlJson(idl), ",");
```
RESULT (`:487`) append tokens as C7.

**General** (enable = env `SELMER_IDEALSTAR`, default `t ≤ 8`;
`envint` helper at `:112`, unset-getenv-is-`0` trap already
handled there). After `nf = nfinit(g);`
(`selmer_export_general.gp:312`):
```gp
idlb = idlBidStage(t, idealprimedec(nf,2)[1], envint("SELMER_IDEALSTAR", if(t<=8,1,0)));
```
After `sig = sigStage(gens, ambientDim, t, dec[1][1], t+1, B, d0, d0coords)` (`:554`):
```gp
idl = idlCoordStage(idlb, gens, ambientDim, t, dec[1][1], t+1, B, d0, d0coords);
stage("idealstar coords");
```
JSON after `",\"stollSigma\":", sigJson(sig),` (`:608`); RESULT
(`:616`) append tokens as C7. Branch A note: t=8 pilot gets the
cross-check by default (deg 15, modulus 𝔓₂²⁹ — second timing
point); t≥9 Branch A runs default off until t=8/C13 timings
justify enabling, env override per run, recorded in log header.

Provenance: append `; idealstarCrosscheck THEORY-BRIDGE-B2a/Stoll-S1a`
to each script's flags string/object next to the existing
sigmaPairing flag. Definitions-load syntax check each script
after applying (strip `main();`/`quit;`, load definitions) —
the anonymous-function `coord` closure inside `idlCoordStage`
is the one construct not toy-verified in situ; if GP rejects
it, hoist to a top-level `idlCoord(alpha, P2, pi2, bid)`
function (globals `nf`, `g`) with identical body.

## 4. JSON schema (`idealstarCrosscheck` block, all four scripts)

```json
"idealstarCrosscheck": {
  "status": "ok", "prime": 2, "modulusExp": 27,
  "cyc": [16,4,2,"... 14 even components at t=7 ..."],
  "structure_ms": 1234, "coords_ms": 56,
  "idealstarCoords": [[0,1,"..."]], "idealstarSigma": [[0,1]],
  "coordD0": [0], "coordMinusZ": [0], "coord4MinusTheta": [0],
  "g0CoordEqual": true, "kerIdealstarDim": 1,
  "kerIdealstarBasis": [[1],[0],[0]], "cond1Idealstar": true,
  "rankCoordAmb": 15,
  "bidGenCoeffs": [[["num","den"], "..."]],
  "flags": "coords THEORY-BRIDGE-B2a/Stoll-S1a; ..."
}
"idealstarCrosscheck": {"status":"disabled","modulusExp":51,
  "structure_ms":0,"error":""}
```
Shapes when `status:"ok"`: `idealstarCoords` `(2t+1) × amb`;
`idealstarSigma` `(2t+1) × kerDim`; `coord*` length `2t+1`;
`kerIdealstarBasis` `kerDim × kerIdealstarDim` (empty columns
as `kerDim` empty rows, same convention as `kerSigmaBasis`);
`cyc` length `2t`, all even; `bidGenCoeffs` length `2t`,
each `2t-1` `[num,den]` pairs. Entries `0/1` except
`cyc`/timings/`rankCoordAmb`. `status:"failed"` carries the
same reduced shape as `disabled` plus nonempty `error`.

## 5. Verifier additions

Neither verifier currently checks the `stollSigma` block at all
(grep 2026-12-19: no `stollSigma`/`cond1` in
`c7_selmer_export_verifier.py` or `generic_selmer_verifier.py`)
— sigma patch §6 is still owed. Add both blocks' checks
together; idealstar-specific, recompute not trust:
1. Status handling: `disabled` ⇒ warning, cross-check absent,
   Selmer verdict unaffected (error only under a
   `--require-idealstar` flag for runs where it was enabled);
   `failed` ⇒ warning with error string, same. `ok` ⇒ below.
2. Shapes per §4; entries `{0,1}`; `modulusExp = 4t-1`
   (`= 2e+1`, `e = 2t-1`); `cyc` length `2t`, all even.
3. `idealstarSigma = idealstarCoords · kernelBasis (mod 2)`;
   `coordD0 = idealstarCoords · d0 = idealstarSigma · d0Coords`.
4. `kerIdealstarDim`/`kerIdealstarBasis`: columns in
   `ker idealstarSigma`, independent, count
   `= kerDim - rank(idealstarSigma)`. `cond1Idealstar`
   recomputed: `ker ⊆ {0, d0Coords}`; mismatch is an error.
5. **Agreement gate** (the point of the block), when
   `stollSigma.complete` is true: `ker idealstarSigma =
   ker sigmaMatrix` as subspaces of F2^kerDim (compare
   canonical RREF bases, not exported bases);
   `cond1Idealstar = cond1`; `(coordD0 == 0) = (sigmaD0 == 0)`;
   `rank(idealstarSigma) = rank(sigmaMatrix)`. Any mismatch ⇒
   verifier error "sigma cross-check disagreement", Selmer
   part still reported valid, cond1 **not trusted** until
   diagnosed (implementation bug in one mechanism, or
   normalisation mismatch — G0 fields localise: compare
   `g0CoordEqual` vs `g0PairVecEqual` first).
   When `complete:false`: no agreement gate; report
   `cond1Idealstar` as the rescue value, labelled.
6. Optional reconstruction (deferred, not a gate):
   `unit part of a_i ≡ ∏ bidGen_j^{log_ij} (mod 𝔓₂^{2e+1})`
   needs modulus HNF / integral-basis data in Python;
   `bidGenCoeffs` are exported so this can be added without a
   CAS rerun if obligation pressure demands.
7. Mutation tests: flip one `idealstarSigma` entry (caught
   by 3), flip `cond1Idealstar` (caught by 4), flip one
   `idealstarCoords` entry in a kernel column direction
   (caught by 3 or 5), set `status:"ok"` with odd `cyc`
   component (caught by 2), truncate `bidGenCoeffs` (caught
   by 2).

## 6. Acceptance / run order

Apply block + §3 insertions, definitions-load syntax check,
then existing serialized CAS queue unchanged. C7 run is the
timing gate: expect `status:"ok"`, `kerIdealstarDim ≤ 1`,
`cond1Idealstar:true` (vacuous at s=1), `g0CoordEqual:true`,
agreement gate green; record `structure_ms`/`coords_ms` in
STATUS same turn and apply the §0.1 decision rule to the
C13/C19 enable flags **before** those scripts run. C13 is the
real cross-check: agreement on `ker Σ` (dim ≤ 1, basis
`d0Coords` for cond1) from two mechanisms. If C7 structure
fails or is slow, drop to `nfhilbert`-only and log it — no
other stage depends on this block. Nothing committed (Jason:
leave uncommitted until walls finished).

## Friction footer

- Slowed by: the `alarm`/`iferr` interaction — the obvious
  internal-timeout design is silently unavailable in GP, and
  only a toy run shows it; that forced the enable-flag +
  early-structure design (§0.1–0.2) instead of a budget
  parameter. Also `gettime()` returning negative diffs in the
  toy (reset trap) — `getwalltime()` specified throughout.
- Guessed: `idealstar` structure cost at deg 13/25/37
  (C7 timing gate + decision thresholds instead of
  extrapolation; 60s/300s cutoffs are judgement, revisit at
  C7 log); anonymous-function closure inside `idlCoordStage`
  parses in situ (hoist fallback specified in §3);
  `idealprimedec(nf,2)` early call is cheap at deg 37
  (totally ramified, but unmeasured — it rides along with
  the C7 timing log); error strings quote-free for JSON
  (§2 note f).
- Rule that would help: cross-check/alternative-mechanism
  patches state the failure semantics up front — what aborts,
  what exports as failed, what the agreement gate does to
  trust in the primary result — and any GP stage that can
  hang gets an enable flag + early placement, since GP has
  no catchable internal timeout.
