# Sigma export patch — `sigmaPairingMatrix` for Stoll condition (1)

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Patch **spec** only: apply to the
four Selmer exporters **before they run** (retrofit = rerun CAS
stage). Source design: `drafts/stoll_bypass_design.md` §3, §6 G0.
One correction to that design (§1 below, toy-verified) and one
GP-syntax trap that affects the exporters as a whole (§5).

## 0. What is added, per exporter

A `stollSigma` JSON block (§4) containing: test elements
`γ_1..γ_m ∈ K*` (labels + coefficient rows), pairing matrices
against ambient generators and against an augmented column set,
`Σ = sigmaPairingMatrix · kernelBasis`, `sigmaD0`, `d0Coords`,
`ker Σ` basis/dimension, `cond1` (Stoll condition (1):
`ker σ ⊆ ⟨d0⟩`), and the G0 cross-check pairing vectors of
`-z` and `4 - 1/z`. Verifier recomputes `Σ`, `ker Σ`, `cond1`
from exported matrices; GP values are convenience + RESULT
tokens, never trusted (§6).

## 1. Correction to stoll §3: rank gate needs augmented columns

Stoll §3 says: rows `γ_j`, columns ambient `a_i`, gate
`rank = 2t+1`. That gate is **unattainable in general**: rank of
the `γ × ambient` matrix is at most the dimension of the local
span of the ambient generators in `K_2*/K_2*2`, which need not
be the whole space (dim `2t+1`; C7: 15, C13: 27, C19: 39).
Fallback `γ` rows cannot fix a column-side span shortfall.
Toy-verified 2026-12-19 (t=3, light GP, <1s): ambient
`[-1, fu1, fu2, z^3/2]`, all fallback rows appended, rank stuck
at 4/7; with augmented columns (below) rank 7/7, G0 equality
held. The mathematics only needs: **`γ_j` span `K_2*/K_2*2`**
(then `α` in the ambient span is a local square iff it pairs
trivially with every `γ_j`, by nondegeneracy). Certify that by
computing pairings against augmented columns
`cols = ambient gens ++ extra test elements` and gating
`rank(γ × cols) = 2t+1`. Export both matrices:
`sigmaPairingMatrix` (selected rows × ambient columns, feeds
`Σ`) and `sigmaPairingMatrixAug` (selected rows × all columns,
the rank certificate the verifier checks). Report
`ambientCandidateRank` (rank using ambient `γ` candidates only,
augmented columns) as diagnosis of how far ambient alone gets;
it is **not** a gate.

Candidate pool, in order (greedy rank-increase selection,
deterministic): ambient generators `a_0..a_{amb-1}` first, then
`-1`, `z`, `2`, `1+π_2^k` for `k=1..4t`, `1+z^k` for `k=1..2t`,
where `π_2` is the ambient S-generator for `𝔓_2` (valuation 1
asserted; pinned `z^t/2` in C7/C13/C19, possibly a
`bnfisprincipal` uniformizer in the general script — any
uniformizer works). Stop selecting once rank `2t+1` is reached
(after the ambient block, so `ambientCandidateRank` is exact).
Expected selected count `m = 2t+1`; if the pool is exhausted
below rank `2t+1`, export anyway with `complete:false`,
`cond1:null` — do **not** abort and lose an expensive Selmer
matrix; the RESULT line and verifier flag it (§6). Same for G0:
record `g0PairVecEqual` as a bool, do not abort. Hard-assert
only internal-consistency identities (Hilbert symbol `±1`,
`B·d0Coords = d0`, `sigmaD0 = pairvec(-z)`), which indicate
code bugs, not mathematics.

Cost: at most `(amb + 3 + 6t) · (amb + 3 + 6t)` `nfhilbert`
calls at `𝔓_2` worst case (C19: ~169² ≈ 28k; expected far
less, selection stops at rank 39 and ambient candidates come
first). Same order as existing local-row computation; stage
timing will show it. Symmetry of the ambient block could halve
the ambient part; not worth the code risk pre-run.

## 2. Canonical GP block (identical in all four scripts)

Insert verbatim. It is function-wrapped on purpose (§5): all
multi-line code lives inside `{ }` function bodies; every
top-level insertion in §3 is a single line. Uses globals `nf`,
`g` (set before the call in all four scripts; C13 sets them as
globals inside `main()`). Avoids the name `theta` (reserved /
already used in C19). Toy-validated logic: selection, augmented
rank, G0 pairvec (t=3 run above); `Mod(elt,g)` normalisation
toy-checked on `-1`, a fundamental unit, and a polmod.

```gp
\\ ---- Stoll sigma pairing at P2 (drafts/sigma_export_patch.md) ----
\\ sigStage(gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords):
\\   gens[piIdx] = uniformizer at P2; Bmat = kernelBasis (amb x s);
\\   d0vec ambient coords, d0coords coords in Bmat basis.
\\ Returns bundle, indices:
\\   1 localDim 2t+1        2 complete 0/1     3 rankAug
\\   4 ambientCandidateRank 5 testLabels       6 testElts
\\   7 pairMatAmb (sel x amb)                  8 pairMatAug (sel x ncols)
\\   9 candLabels           10 sigmaMatrix (sel x s)
\\   11 sigmaD0             12 pairVecMinusZ   13 pairVec4MinusTheta
\\   14 g0ok 0/1            15 kerSigmaDim     16 kerSigmaBasis (s x k)
\\   17 cond1 (-1 null/0/1) 18 d0coords        19 nCandCols
sigStage(gens, amb, t, P2, piIdx, Bmat, d0vec, d0coords) = {
  local(sigDim, s, extra, extraLab, cand, candLab, rows, sel,
        rnk, ambRank, ci, j, k, row, sym, newrank, pairAmb, pairAug,
        sigMat, sigmaD0, pvMinusZ, pvG0, g0ok, ker, kerDim,
        kerBasis, cond1, complete);
  sigDim = 2*t + 1;
  s = matsize(Bmat)[2];
  if(idealval(nf, gens[piIdx], P2) != 1,
     error("sigma: gens[piIdx] is not a uniformizer at P2"));
  for(j=1,amb,
    if(sum(k=1,s, Bmat[j,k]*d0coords[k]) % 2 != d0vec[j],
       error("sigma: Bmat*d0coords != d0vec")));
  extra = [Mod(-1,g), Mod(x,g), Mod(2,g)];
  extraLab = ["minus1", "z", "two"];
  for(k=1,4*t,
    extra = concat(extra, [1 + gens[piIdx]^k]);
    extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
  for(k=1,2*t,
    extra = concat(extra, [1 + Mod(x,g)^k]);
    extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
  cand = vector(amb + #extra, i,
    Mod(if(i <= amb, gens[i], extra[i-amb]), g));
  candLab = concat(vector(amb, i, Str("ambient_a", i-1)), extraLab);
  rows = []; sel = []; rnk = 0; ambRank = 0;
  for(ci=1,#cand,
    if(rnk >= sigDim && ci > amb, break);
    row = vector(#cand);
    for(j=1,#cand,
      sym = nfhilbert(nf, cand[ci], cand[j], P2);
      if(sym != 1 && sym != -1, error("sigma: hilbert symbol not +-1"));
      row[j] = (1 - sym)/2);
    newrank = matrank(Mod(matrix(#rows+1, #cand, i, j,
      if(i <= #rows, rows[i][j], row[j])), 2));
    if(newrank > rnk,
      rows = concat(rows, [row]);
      sel = concat(sel, [ci]);
      rnk = newrank);
    if(ci == amb, ambRank = rnk));
  if(ambRank == 0, ambRank = rnk);
  complete = if(rnk == sigDim, 1, 0);
  pairAmb = matrix(#sel, amb, i, j, rows[i][j]);
  pairAug = matrix(#sel, #cand, i, j, rows[i][j]);
  sigMat = matrix(#sel, s, i, j,
    sum(k=1,amb, pairAmb[i,k]*Bmat[k,j]) % 2);
  sigmaD0 = vector(#sel, i,
    sum(k=1,amb, pairAmb[i,k]*d0vec[k]) % 2);
  pvMinusZ = vector(#sel, i,
    (1 - nfhilbert(nf, cand[sel[i]], Mod(-x,g), P2))/2);
  if(pvMinusZ != sigmaD0,
     error("sigma: sigmaD0 != pairvec(-z): d0 construction bug"));
  pvG0 = vector(#sel, i,
    (1 - nfhilbert(nf, cand[sel[i]], 4 - 1/Mod(x,g), P2))/2);
  g0ok = if(pvG0 == pvMinusZ, 1, 0);
  ker = matker(Mod(sigMat, 2));
  kerDim = matsize(ker)[2];
  kerBasis = matrix(s, kerDim, i, j, lift(ker[i,j]));
  cond1 = -1;
  if(complete,
    cond1 = if(kerDim == 0, 1,
      if(kerDim == 1 &&
         vector(s, i, kerBasis[i,1]) == d0coords, 1, 0)));
  print("sigma rankAug=", rnk, "/", sigDim, " ambientCandRank=",
        ambRank, " sel=", #sel, " kerSigmaDim=", kerDim,
        " cond1=", cond1, " g0ok=", g0ok);
  [sigDim, complete, rnk, ambRank,
   vector(#sel, i, candLab[sel[i]]),
   vector(#sel, i, cand[sel[i]]),
   pairAmb, pairAug, candLab, sigMat, sigmaD0, pvMinusZ, pvG0,
   g0ok, kerDim, kerBasis, cond1, d0coords, #cand];
};
sigJvec(v) = Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), v[i]))), "]");
sigJmat(Mm) = Str("[", concat(vector(matsize(Mm)[1], i,
  Str(if(i>1,",",""), sigJvec(vector(matsize(Mm)[2], j, Mm[i,j]))))), "]");
sigJstrvec(v) = Str("[", concat(vector(#v, i,
  Str(if(i>1,",",""), "\"", v[i], "\""))), "]");
sigBool(b) = if(b, "true", "false");
sigCoeffJson(elt) = {
  local(p, deg);
  p = lift(elt); deg = poldegree(g);
  Str("[", concat(vector(deg, i,
    Str(if(i>1,",",""), "[\"", numerator(polcoeff(p,i-1)),
        "\",\"", denominator(polcoeff(p,i-1)), "\"]"))), "]");
};
sigJson(sig) = Str(
  "{\"prime\":2,\"localDim\":", sig[1],
  ",\"complete\":", sigBool(sig[2]),
  ",\"rankAug\":", sig[3],
  ",\"ambientCandidateRank\":", sig[4],
  ",\"testLabels\":", sigJstrvec(sig[5]),
  ",\"testCoeffs\":[", concat(vector(#sig[6], i,
    Str(if(i>1,",",""), sigCoeffJson(sig[6][i])))), "]",
  ",\"sigmaPairingMatrix\":", sigJmat(sig[7]),
  ",\"sigmaPairingMatrixAug\":", sigJmat(sig[8]),
  ",\"candLabels\":", sigJstrvec(sig[9]),
  ",\"sigmaMatrix\":", sigJmat(sig[10]),
  ",\"sigmaD0\":", sigJvec(sig[11]),
  ",\"pairVecMinusZ\":", sigJvec(sig[12]),
  ",\"pairVec4MinusTheta\":", sigJvec(sig[13]),
  ",\"g0PairVecEqual\":", sigBool(sig[14]),
  ",\"kerSigmaDim\":", sig[15],
  ",\"kerSigmaBasis\":", sigJmat(sig[16]),
  ",\"cond1\":", if(sig[17] < 0, "null", sigBool(sig[17])),
  ",\"d0Coords\":", sigJvec(sig[18]),
  ",\"nCandCols\":", sig[19],
  ",\"flags\":\"pairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 finite F2, verifier-recomputed; fake-Selmer robust (stoll sec.3)\"}");
```

Notes: `kerSigmaBasis` is `s × kerSigmaDim`, columns a basis of
`ker Σ` in Selmer-basis coordinates (empty columns exported as
`s` empty rows). `testCoeffs` are power-basis `[num,den]` string
pairs, length `2t-1`, same convention as
`ambientGeneratorCoeffs` — the halving code (§4 of stoll design)
needs the actual `γ_j`, and ambient coefficients alone do not
cover fallback `γ`. Extra-column elements are reproducible from
`candLabels` + `π_2` = ambient generator at the pinned index
(§3 table) + `z`; no separate coefficient export. `cond1`
semantics: `true` iff complete and `ker Σ ⊆ {0, d0Coords}`;
note if `sigmaD0 ≠ 0` then `d0 ∉ ker Σ` and `cond1` requires
`kerSigmaDim = 0` — the code handles both cases, do not
"simplify" to a rank check.

## 3. Per-script instantiation (exact insertion points)

Function block (§2) goes with the other helper definitions:
C7 after `f2solve` (`c7_selmer_export.gp:205` area, before the
`C` matrix loop); C13 after `pairing_at` (`:156`); C19 after
the F2 helpers (~`:75`, before field stage — `nf`/`g` are only
needed at call time); general after `f2solve` (`:338`).
Call + JSON insertion, each top-level line single-line (§5):

**C7** (`amb=18`, `t=7`, `π_2=gens[8]`, `𝔓_2=dec[1][1]`,
kernel basis is the `d0` column). After `stage("projComplement");`
(`:237`), before `\\ ---- JSON export ----`:
```gp
sig = sigStage(gens, 18, 7, dec[1][1], 8, matrix(18,1,i,j,d0[i]), d0, [1]);
stage("sigma pairing");
```
In the `json = Str(...)` chain, insert before
`",\"minimalS\":...`:
```gp
  ",\"stollSigma\":", sigJson(sig),
```
Append to provenance flags string:
`; sigmaPairing THEORY-BRIDGE-B2a/Stoll-S1a; cond1 verifier-recomputed`.
RESULT line (`:284`) append:
`" sigma_rank=", sig[3], "/15 cond1=", sig[17], " g0ok=", sig[14],`

**C13** (`t=13`; final variant may be enlarged-269, so compute
once, on `final`, in `main()` — not inside `run_variant`, which
would pay twice and export the wrong ambient if enlarged).
After the `d0col` assert (`:437`), before `sha = ...`:
```gp
Bmat13 = matrix(amb, kerDim, i, j, bittest(final[10][j], i-1));
d0coords13 = vector(kerDim, i, if(i == d0col, 1, 0));
P2_13 = idealprimedec(nf, 2)[1];
assert(P2_13.e == 25 && P2_13.f == 1, "P2 not totally ramified");
sig = sigStage(final[3], amb, 13, P2_13, 14, Bmat13, mask_to_list(final[9], amb), d0coords13);
stage("sigma_pairing");
```
(`π_2 = final[3][14]`: gens are `[-1, 12 fu, slot gens...]`,
slot 1 is `P2_pinned_z13_over_2` in both variants.) JSON: after
the `localWitnesses` filewrite loop, replace
`filewrite(fd, "]}");` with:
```gp
filewrite(fd, Str("], \"stollSigma\": ", sigJson(sig), "}"));
```
Provenance flags: add
`"sigma_pairing": "THEORY-BRIDGE-B2a/Stoll-S1a"` to the flags
object. RESULT line append
`" sigma_rank=", sig[3], "/27 cond1=", sig[17], " g0ok=", sig[14]`.

**C19** (`amb=52`, `t=19`, `π_2=gens[20]`, `𝔓_2=SKbyP[1][1]`,
basis `KB`, `d0` first column but compute coords via `L`).
After the projection-identity asserts (`:283` area), before
minimal-S:
```gp
d0coords19 = vector(kdim, i, sum(j=1,52, L[i,j]*d0[j]) % 2);
sig = sigStage(gens, 52, 19, SKbyP[1][1], 20, KB, d0, d0coords19);
stage("sigma pairing", t0);
```
JSON: after the `leftKernel` write (`:343`), before `witnesses`:
```gp
write(out, " \"stollSigma\": ", sigJson(sig), ",");
```
Provenance: add `"sigmaPairing": "THEORY-BRIDGE-B2a/Stoll-S1a",`
to the provenance write. RESULT line append
`" sigma_rank=", sig[3], "/39 cond1=", sig[17], " g0ok=", sig[14]`.

**General** (`amb=ambientDim`, `π_2=gens[t+1]` — S-generator
for `dec[1][1]`, valuation asserted in `sigStage` whether
pinned or `bnfisprincipal` fallback; basis `B`, `d0coords`
already computed). After `stage("projComplement");` (`:393`), before JSON export:
```gp
sig = sigStage(gens, ambientDim, t, dec[1][1], t+1, B, d0, d0coords);
stage("sigma pairing");
```
In the `json = Str(...)` chain, insert before
`",\"minimalS\":", minJson,`:
```gp
  ",\"stollSigma\":", sigJson(sig),
```
Append to flags string as C7. RESULT line append
`" sigma_rank=", sig[3], "/", sig[1], " cond1=", sig[17], " g0ok=", sig[14],`.
Branch A note: this exports σ at `p=2` for every `t`, including
`3∣t` curves whose Coleman prime is 5 — Stoll condition (1) is
a 2-adic statement regardless of Coleman prime, and the
endgame disk is 2-adic (`y≡0 mod 4`, stoll §2), so the block
is wanted there too. Curves with `kerDim=1` get it anyway
(plumbing/G0 evidence, negligible marginal cost).

## 4. JSON schema (`stollSigma` block, all four scripts)

```json
"stollSigma": {
  "prime": 2, "localDim": 27, "complete": true,
  "rankAug": 27, "ambientCandidateRank": 27,
  "testLabels": ["ambient_a0", "..."],
  "testCoeffs": [[["num","den"], "..."]],
  "sigmaPairingMatrix":    [[0,1,"..."]],
  "sigmaPairingMatrixAug": [[0,1,"..."]],
  "candLabels": ["ambient_a0", "...", "one_plus_pi2_pow_1"],
  "sigmaMatrix": [[0,1]], "sigmaD0": [0],
  "pairVecMinusZ": [0], "pairVec4MinusTheta": [0],
  "g0PairVecEqual": true,
  "kerSigmaDim": 1, "kerSigmaBasis": [[1],[0],[0]],
  "cond1": true, "d0Coords": [1,0,0], "nCandCols": 66,
  "flags": "pairing THEORY-BRIDGE-B2a/Stoll-S1a; ..."
}
```
Shapes: `testLabels`/`testCoeffs` length `m=#sel`
(`=localDim` iff complete); `sigmaPairingMatrix` `m × amb`;
`sigmaPairingMatrixAug` `m × nCandCols`; `sigmaMatrix`
`m × kerDim`; `sigmaD0`/`pairVec*` length `m`;
`kerSigmaBasis` `kerDim × kerSigmaDim`; `d0Coords` length
`kerDim`. All matrix entries `0/1` integers. `cond1` is
`true/false/null` (null iff `complete:false`).

## 5. GP trap: top-level multi-line statements do not parse

Toy-verified 2026-12-19: a top-level `print("a=",1,\n "b=",2);`
and a top-level multi-line `for(...)` with `;`-separated body
both syntax-error in `gp -q file` (newline terminates the
statement; embedded `{ }` at top level is also rejected).
Multi-line code parses only inside function bodies. Consequences
beyond this patch: **C7, C19, and general exporters as currently
written contain top-level multi-line statements** (e.g. C7
local-rows loop and `json = Str(...)` chain, C19 ambient loop
and RESULT print, general local-rows loop) and will likely
syntax-error before doing any CAS work; C13 is mostly safe
(`main()`-wrapped). Before the serialized CAS queue runs any
of them: syntax-check each file first (e.g. strip the final
run/`quit;` and load definitions only, as was done for C13),
and wrap top-level bodies in a `main()` function where needed.
This patch is written to that discipline (function block +
single-line insertions) so it adds no new breakage; the
pre-existing breakage is the main agent's to fix at integration,
flagged here because it gates the same CAS runs.

## 6. Verifier additions

Extend `c7_selmer_export_verifier.py` and the generic verifier
(when written) to recompute, not trust:
1. Shapes per §4; entries in `{0,1}`; `m = localDim` iff
   `complete`; `rank(sigmaPairingMatrixAug) = rankAug`, and
   `complete ⇒ rankAug = localDim = 2t+1`.
2. `sigmaMatrix = sigmaPairingMatrix · kernelBasis (mod 2)`;
   `sigmaD0 = sigmaPairingMatrix · d0 = sigmaMatrix · d0Coords`;
   `pairVecMinusZ = sigmaD0` (exported equality, rechecked).
3. `kerSigmaDim`/`kerSigmaBasis`: basis columns in `ker Σ`,
   independent, count `= kerDim - rank(Σ)`.
4. `cond1` recomputed: `complete ∧ ker Σ ⊆ {0, d0Coords}`;
   mismatch with exported value is an error.
5. `g0PairVecEqual` consistency with the two exported vectors
   (the vectors themselves are GP-computed `nfhilbert` values —
   labelled B2a, not independently recomputable in Python;
   `false` is a Stoll-route error, not a Selmer-export error).
6. `complete:false` ⇒ verifier error **for Stoll use** with
   diagnosis "γ pool did not span K_2*/K_2*2: extend pool
   (1+π_2^k range / 1+u·π_2^k units) and rerun sigma stage";
   Selmer part of the export remains valid.
7. Mutation tests: flip one `sigmaMatrix` entry (caught by 2),
   flip `cond1` (caught by 4), truncate `testCoeffs` (caught
   by 1), set `complete:true` with `rankAug<localDim` (caught
   by 1).

## 7. Acceptance / run order

Apply patch + §5 syntax fix per script, syntax-check, then the
existing serialized CAS queue unchanged (C7 first: expect
`sigma_rank=15/15`, `cond1` automatic at `s=1`, record
`sigmaD0` zero/nonzero and `g0ok=1`; C13 is the real gate:
`sigma_rank=27/27`, need `kerSigmaDim ≤ 1` with basis
`d0Coords` for `cond1=true`; C19: `39/39`, `s=6`). Update
STATUS/OBLIGATIONS same turn each log lands, including
`ambientCandidateRank` (if `< localDim`, note that ambient
alone does not span locally — relevant to any future
ambient-only pairing argument). Nothing committed (Jason:
leave uncommitted until walls finished).

## Friction footer

- Slowed by: stoll §3's rank gate as stated is unattainable
  (column-side span), only visible by running the toy; and the
  GP top-level multi-line trap (§5), which invalidates the
  assumption that the unrun exporters are syntactically ready.
- Guessed: candidate pool spans `K_2*/K_2*2` at C13/C19
  (toy t=3 spans with `1+π_2^k`, k≤5 selected; pool goes to
  `4t`); `nfhilbert` cost at `𝔓_2` for deg 25/37 (stage timing
  will show); `matker` on `m × s` with `s=1` (C7) shape.
- Rule that would help: pairing-matrix designs state which
  side (rows/columns) must span and how spanning is certified
  in the export; GP exporter briefs require a syntax-check
  (definitions-load) pass before a script is called ready to
  run, since top-level multi-line statements parse-fail only
  at run time.
