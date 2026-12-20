# C7 Patch B — maximal-isotropic completion, paste-ready GP

Date: 2026-12-19. Scope: this file only; no exporter edit, no
Lean/git/heavy CAS. Design source: `drafts/c7_export_v2_patch.md`
§3, adapted to the now-current fast exporter
(`drafts/c7_selmer_export.gp`, 689 lines, coord/Gram path:
`coord2`, `pairCoord(1,·,·)`, `fastG[1]`, local loop
`targets=[6,2,2,3]` ~line 538, `betacoords` cached in FAST mode).
Patch B is the guaranteed fallback if point candidates at v=2
span < 6: complete the existing isotropic beta set inside
`ker N` by F2 linear algebra on the sigma pool. No new
`nfhilbert` calls (Pair by Gram dot products).

## 1. Anchors / call sites

| anchor | action |
|---|---|
| before `main() = {` (~line 418) | insert Block P (helpers) |
| local loop, replace `assert(#rows == targets[vi], …)` (~line 584) | Block Q call site (v=2 only, FAST only) |
| JSON flags string | append provenance downgrade when `isoUsed>0` (Block R) |

Preconditions asserted in code, not assumed: FAST=1 (coords
exist), pool Pair rank = 15 (pool spans `K_P2^*/squares`,
dim 15), existing betas isotropic + norm-orthogonal (re-asserted
via constraints being satisfiable by construction — see §3
honesty note). If Pair rank < 15: error, extend
`1+pi2^k` to k≤40 and re-gate; do not silently proceed.

## 2. Block P — helpers (insert before `main()`)

```gp
\\ ---- Patch B: maximal-isotropic completion at v=2 ----
\\ Pool = 18 ambient gens + [-1,z,2,5] + 1+pi2^k (k=1..28)
\\        + 1+z^k (k=1..14)  = 64 elements.
\\ Beta class = exponent vector e in F2^64; all conditions
\\ F2-linear in e via Pair[i,j] = (cand[i],cand[j])_P2 additive.
isoUsed = 0;
isoPair = 0; isoPoolLabels = [];

pairC2(G, a, b) =
  sum(i=1, #a, sum(j=1, #b, a[i]*G[i,j]*b[j])) % 2;

\\ Core: pure F2. Pair npool x npool, candCoord[i] in F2^d,
\\ G Gram on coord space, normIdx = pool indices of {-1,2,5},
\\ rows0/betaCoords0 = existing point rows/coords.
\\ Ambient gens must be pool[1..18] (row_j = sum_i e_i Pair[j,i]).
\\ Returns [rows, betaCoords, expList] with #rows = target,
\\ or errors. Greedy is complete: image of nullspace under the
\\ row map is spanned by basis images, so if some combination
\\ increases row span, some basis vector does.
isoCompleteCore(Pair, candCoord, G, normIdx, rows0, betaCoords0,
                target) = {
  my(npool = #candCoord, rows = rows0, bcoords = betaCoords0,
     exps = []);
  while(#rows < target,
    my(cons = []);
    for(t=1, #normIdx,
      cons = concat(cons, [vector(npool, i, Pair[i, normIdx[t]])]));
    for(t=1, #bcoords,
      cons = concat(cons, [vector(npool, i,
        pairC2(G, bcoords[t], candCoord[i]))]));
    my(C = matrix(#cons, npool, i, j, cons[i][j]),
       ker = matker(Mod(C, 2)), found = 0);
    if(matsize(ker)[2] == 0,
       error("iso: constraint nullspace empty"));
    for(col=1, matsize(ker)[2],
      my(e = vector(npool, i, lift(ker[i,col])),
         row = vector(18, j,
           sum(i=1, npool, e[i]*Pair[j,i]) % 2));
      if(rankrows(concat(rows, [row])) > rankrows(rows),
        my(c = vector(#candCoord[1], k,
              sum(i=1, npool, e[i]*candCoord[i][k]) % 2));
        if(pairC2(G, c, c) != 0,
           error("iso: self-pairing != 0 (norm row bug)"));
        for(t=1, #bcoords,
          if(pairC2(G, c, bcoords[t]) != 0,
             error("iso: isotropy vs existing beta fails")));
        for(t=1, #normIdx,
          if(pairC2(G, c, candCoord[normIdx[t]]) != 0,
             error("iso: norm-orthogonality fails")));
        rows = concat(rows, [row]);
        bcoords = concat(bcoords, [c]);
        exps = concat(exps, [e]);
        found = 1; break));
    if(!found,
       error(Str("iso: no row-increasing null vector, span=",
                 #rows, "/", target))));
  [rows, bcoords, exps];
};

\\ Wrapper: build pool/Pair from exporter state (gens, coord2,
\\ fastG[1]); gens[8] = pi_P2. Returns core result; sets
\\ isoPair/isoPoolLabels globals for JSON export.
isoComplete2(rows0, betaCoords0, target) = {
  my(extra = [Mod(-1,g), Mod(x,g), Mod(2,g), Mod(5,g)],
     extraLab = ["minus1", "z", "two", "five"]);
  for(k=1, 28,
    extra = concat(extra, [1 + gens[8]^k]);
    extraLab = concat(extraLab, [Str("one_plus_pi2_pow_", k)]));
  for(k=1, 14,
    extra = concat(extra, [1 + Mod(x,g)^k]);
    extraLab = concat(extraLab, [Str("one_plus_z_pow_", k)]));
  my(cand = vector(18 + #extra, i,
       Mod(if(i <= 18, gens[i], extra[i-18]), g)),
     candCoord = vector(#cand, i, coord2(cand[i])),
     G = fastG[1]);
  isoPoolLabels = concat(
    vector(18, i, Str("ambient_a", i-1)), extraLab);
  isoPair = matrix(#cand, #cand, i, j,
    pairC2(G, candCoord[i], candCoord[j]));
  my(prk = matrank(Mod(isoPair, 2)));
  print("iso pool rank=", prk, "/15 npool=", #cand);
  if(prk != 15,
     error("iso: pool does not span K_P2^*/squares; extend 1+pi2^k"));
  \\ normIdx: -1, 2, 5 are extra[1], extra[3], extra[4]
  isoCompleteCore(isoPair, candCoord, G, [19, 21, 22],
                  rows0, betaCoords0, target);
};
```

Notes: `rankrows` is the exporter's existing helper (18-wide
rows). Self-pairing `(beta,beta)=(beta,-1)` is implied by the
norm row for -1 and asserted anyway. Norm-square condition:
`N(beta)` square in Q2 iff beta orthogonal to all of
`Q2^*/sq = ⟨-1,2,5⟩` pulled back to K, i.e. the three norm
rows. Dimension guarantee: maximal isotropic in `ker N`
(dim 12 inside dim-15 `K_P2^*/sq`) has dim 6 = target; existing
point betas are isotropic + norm-square by construction
(asserted in the point loop), so completion exists iff pool
spans (rank gate) — greedy failure therefore indicts pool/Gram,
not mathematics, and errors loudly.

## 3. Block Q — call site (replace the span assert in local loop)

```gp
  if(vi == 1 && FAST && #rows < targets[vi],
    print("beta span point-families=", #rows, "/", targets[vi],
          ", iso-completing");
    my(iso = isoComplete2(rows, betacoords, targets[vi]));
    for(t=#rows+1, targets[vi],
      wits = concat(wits, [[p, "iso", iso[3][t-#rows]]]));
    isoUsed = targets[vi] - #rows;
    rows = iso[1]; betacoords = iso[2];
    print("iso-completed to ", #rows, ", isoUsed=", isoUsed));
  assert(#rows == targets[vi],
    "beta span short at a place: extend candidate search (N6)");
```

Witness shape changes for iso rows: `wits` entry
`[2, "iso", e]` with `e` the 64-bit exponent vector. The JSON
witness writer must branch on `w[2]=="iso"` and emit
`{"v":2,"family":"iso","poolExponents":[…],"poolLabels":[…]}`
instead of the `(y0,fy)` form; verifier recomputes norm rows,
isotropy vs all betas, and the ambient row from exponents via
exported `pairingPool` (Block R). Do not let the writer coerce
`"iso"` through `numerator(w[2])` — that is the one place this
patch can crash late; branch explicitly.

## 4. Block R — JSON provenance

In the flags string, when `isoUsed > 0` replace
`beta witnesses EXACT` with
`beta witnesses EXACT (point rows) / ALGEBRAIC-B2a (iso rows:
maximal-isotropic completion, pool rank 15 asserted)`, and add
siblings `"isoUsed":<n>,"pairingPool":<64x64 F2 via jmat(isoPair)>,
"isoPoolLabels":<sigJstrvec(isoPoolLabels)>` (omit when
`isoUsed==0`). Lean consumer unchanged: iso row is still just
an F2 row in M; only provenance differs. RESULT line append
` isoUsed=<n>`.

## 5. Toy validation (light GP, run 2026-12-19)

Core extracted verbatim (only `rankrows`→local `rankRows`,
`pairC2`→`pairC`), synthetic coord space F2^15, Gram =
7 symplectic pairs + 1 radical direction, 64 random pool coords
(seed 42), normIdx coords placed in radical, target 6 from
empty existing set:

```
pair rank=14
RESULT patchB_toy rows=6 rank=6 exps=6
EXIT:0
```

(pair rank 14 = dim of nondegenerate quotient, as constructed;
real gate is 15 because real Gram/pool differ — do not copy 14.)
Not toy-validated: real `coord2` pool rank, Gram correctness
(covered by fast-exporter spot-checks), JSON writer branch.
Acceptance on real run: `iso pool rank=15/15`, spans 6/2/2/3,
M rank 17, ker 1, sigma 15/15, cond1=1, g0ok=1; `isoUsed`
recorded either way (0 = Patch A sufficed, also a result).

## Friction footer

- Trouble: Patch B design predated the fast exporter; original
  form recomputed Pair by ~4096 `nfhilbert` calls — the exact
  bottleneck that killed three C7 runs. Coord/Gram path makes
  Pair free, but only if the design is re-anchored to current
  exporter state (`betacoords`, `fastG[1]`, `gens[8]`).
- Rule: fallback designs name the exporter generation they
  anchor to; when the exporter changes generation, re-anchor
  fallback code before queueing it. Witness-shape changes
  (iso rows) must name every downstream writer/verifier branch
  in the same sheet.
- Expected effect: Patch B becomes a zero-CAS-cost insurance
  policy inside the next C7 run instead of a second expensive
  run; span shortfall at v=2 stops being a queue-blocking event.
