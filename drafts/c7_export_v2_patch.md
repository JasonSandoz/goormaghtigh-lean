# C7 exporter v2 patch — exact candidates/rows/timing (2026-12-19)

Target: `drafts/c7_selmer_export.gp` (406 lines). No Lean/git/heavy CAS
run for this sheet; light Python square-class checks only. Main agent
applies + runs serialized. Companion failure evidence:
`drafts/pari_20261219_c7_selmer.log` (first real run).

## 0. What the first run proved / where it died

- Field stage green: disc/index/sign asserted, `clgp=[1,[],[]]`,
  6 fundamental units, **`bnfcertify=1`**, stage 4121 ms total
  (certify ≈3.8 s of it). Decomposition types, `bnfsunit` S-class
  trivial, 9 principal generators, valuation triangularity,
  `d0=[1,1,0,0,0,1,1,0,0,0,0,0,0,0,0,0,0]`, norm matrix rank 5 —
  all asserted/passed before the failure. Do not touch these stages.
- Death: `v=2 beta y0=0 span=1/6`, `y0=2 span=2/6`, then
  `RESULT c7_selmer FAIL beta span short at a place` after exhausting
  `candidates(2)` (401 even integers `0,±2,…,±400` + 240 fractions
  `±k/2,±k/4`, k≤60). No JSON written; sigma stage never reached.
- Timing in log is garbage after stage 1 (`ms=-4112`, negative
  totals): GP `gettime()` returns elapsed **since previous
  `gettime()` call** and resets. `stage()` at line 33 computes
  `t-TSTAGE` on already-reset values. Fix in §4 (pattern already
  correct in `selmer_export_general.gp:108-109`).

## 1. Diagnosis: three stacked bugs, only one is search range

1. **Infinity disk excluded by construction (line 291).**
   `if(valuation(fy,p)!=0, next)` rejects every `y0` with
   `v2(f(y0))≠0`, i.e. the whole infinity disk `v2(y0)<0`, which
   pipeline §5.2 explicitly lists as the v=2 fallback family.
   Verified in Python (exact fractions): `y0=a/4`, `a≡5 (mod 8)`
   gives `v2(f)=-24`, unit part `≡1 (mod 8)` — Q2-square, valid
   beta; `y0=a/16`, `a≡1 (mod 8)` gives `v2(f)=-50`, unit `≡1`.
   Existing candidate list already contains `5/4,13/4,…,53/4`
   (k≤60) — all silently skipped by line 291.
2. **`issquareQp` unit test wrong for rational unit part (line 41).**
   `u%8==1` with `u∈Q`, denominator odd ≠1, is not the mod-8 unit
   class. Correct: `((numerator(u)%8) * invmod(denominator(u)%8,8))%8==1`.
   Same latent bug at odd p: `legendre(u,p)` (line 42) on rational
   `u`; square class of `num/den` is `kronecker(num*den,p)`.
   (General exporter `selmer_export_general.gp:122-129,449-450`
   has both bugs verbatim — patch there too before any Branch A run;
   C19 exporter line 363 has the `u%8` form as well.)
3. **Even-integer family is genuinely thin, not just short.**
   401 even `y0` produced exactly 2 independent rows (`y0=0,2`).
   Reason: `beta=-theta(1-y0*z)`, `v_P2(z)=2`, `y0∈2Z2` ⇒
   `v_P2(y0*z)≥15`; the factor `1+m^15` varies in a thin slice of
   `K_P2^*/squares` (dim 15). Widening `k≤200` to `k≤2000` is
   predicted useless — do not spend a run on it. New variation must
   come from (a) infinity disk, (b) odd-denominator units
   `y0=2u`, `u∈Z2^*` approximated by `2/3,2/5,2/7,…` (varies the
   `1+m^15` coefficient at deeper levels), or (c) the algebraic
   maximal-isotropic construction in §3, which is guaranteed.

## 2. Patch A (point candidates, try first — witnesses stay EXACT)

Replace `issquareQp` (lines 37-43) and the square filter
(lines 290-292); replace `candidates(2)` branch (lines 47-50).

```gp
issquareQp(r,p) = {
  if(r==0, return(0));
  my(v=valuation(r,p));
  if(v%2!=0, return(0));
  my(u=r/p^v);
  if(p==2,
    return(((numerator(u)%8)*lift(Mod(denominator(u),8)^-1))%8==1),
    return(kronecker(numerator(u)*denominator(u),p)==1));
};
```

Filter: delete line 291 (`valuation(fy,p)!=0` skip) entirely;
keep `issquareQp(fy,p)` as sole gate, all v. (Odd v: this now also
admits `v_p(f(y0))` even nonzero — point still smooth unless
`y0` hits the double root mod v; isotropy assert catches abuse.)

`candidates(2)` exact ordered list (order matters: cheap/thin first,
span printed per family so a short family is visible in the log):

```gp
candidates(p) = {
  my(c=[]);
  if(p==2,
    \\ family E: even integers (known span 2, keep for d0 anchor)
    c = [0,2,4,6,8,10,-2,-4];
    \\ family U: y0=2u, u odd-denominator unit approximations
    for(k=1,40, c=concat(c,[2/(2*k+1), -2/(2*k+1), 2*(2*k+1), -2*(2*k+1)]));
    \\ family I4: infinity disk a/4, a=5 mod 8 (v2(f)=-24)
    for(k=0,40, c=concat(c,[(8*k+5)/4, -(8*k+5)/4]));
    \\ family I16: infinity disk a/16, a=1 mod 8 (v2(f)=-50),
    \\   odd-denominator twists vary the unit class in K_P2
    for(k=0,20, c=concat(c,[(8*k+1)/16, (8*k+1)/(16*3), (8*k+1)/(16*5), (8*k+1)/(16*7)]));
    return(c));
  for(k=0,2000, c=concat(c,[k]); if(k>0, c=concat(c,[-k])));
  for(k=1,60, c=concat(c,[k/p,-k/p,k/p^2,-k/p^2]));
  c;
};
```

Counts: E=8, U=160, I4=82, I16=84; total 334 candidates,
≤334×18 = 6012 `nfhilbert` at P2 worst case (row computed only
after square filter passes; E/U/I families pass by construction
except sign variants — filter still asserted, not assumed).
Acceptance unchanged: row accepted iff span increases; isotropy
asserts (lines 298-299) unchanged and mandatory per accepted beta.
Print family tag in span line: `v=2 fam=I4 beta y0=… span=n/6`
(requires returning `[y0,fam]` pairs or index→family map; simplest:
four separate loops sharing `rows/betas/wits`, stage-print after each).

**Pre-registered outcome:** if span reaches 6 under Patch A, done —
witnesses remain `(v,y0,f(y0),square cert)` EXACT, JSON unchanged
except `localWitnesses` entries gain `"family"` tag. If span <6
after all 334, do **not** widen ranges; go to Patch B in same run
(below), log `beta span point-families=n/6` before switching.

## 3. Patch B (guaranteed rows: maximal-isotropic completion)

Use only the already-designed sigma pool; no new theory beyond
bridge B2a maximal isotropy (pipeline §5: `dim Im=6`, maximal
isotropic in `ker N`, `dim ker N=12`, `dim K_P2^*/sq=15`).

Construction, exact:

1. Move `sigStage` pool construction before local-rows stage and
   expose its candidate pool `cand` (63 elements: 18 ambient +
   `[-1,z,2]` + `1+pi2^k` k=1..28 + `1+z^k` k=1..14) and full
   pairing matrix `Pair[i,j]=(1-nfhilbert(cand[i],cand[j],P2))/2`.
   Gate: `rank(Pair)=15` (pool spans `K_P2^*/squares`); if <15,
   extend `1+pi2^k` to k≤40 and re-gate — print rank either way.
   This is the same matrix sigma stage needs; compute once, reuse
   (sigma `rankAug` gate 15/15 is then already known pre-Selmer).
2. Beta class = exponent vector `e∈F2^63`, `beta=prod cand[i]^e[i]`.
   Conditions, all F2-linear in `e` via Pair:
   - norm square: orthogonal to `c∈{-1,2,5}` pulled from Q2
     (`(beta,c)_K=(N beta,c)_Q2`; `{-1,2,5}` spans `Q2^*/sq`):
     rows `Pair[·, idx(-1)]`, `Pair[·, idx(2)]`, and `5=(-1)·…`
     — 5 not in pool; add `Mod(5,g)` to pool (64 cols) or use
     `(beta,5)=(beta,-1)(beta,-5)`… simplest: add 5, pool=64.
   - isotropy vs existing point betas `b_1..b_n` (n=span from
     Patch A, includes d0 beta at y0=0): `(beta,b_i)=1`, i.e.
     pairing vector of `b_i` against pool dotted with `e` = 0.
     Self-pairing `(beta,beta)=(beta,-1)=1` is implied by norm row.
   - row independence: pairing row of beta against 18 ambient gens
     not in span of existing local rows.
   Solve by F2 nullspace of the constraint matrix (≤3+n rows × 64),
   then greedily pick nullspace vectors whose ambient row increases
   span until span=6. Dimension count guarantees success if
   `rank(Pair)=15`: solution space maps onto a maximal isotropic
   containing existing betas (existing betas are isotropic + norm
   square by point construction, asserted).
3. Witness export for Patch-B rows: `{"v":2,"family":"iso",
   "poolExponents":[…64 bits…],"poolLabels":[…]}` plus flags
   downgrade for those rows: `beta witnesses EXACT` →
   `beta witnesses EXACT (point rows) / ALGEBRAIC-B2a (iso rows:
   maximal-isotropic completion, pool rank 15 asserted)`.
   Verifier must recompute: norm rows, isotropy vs all betas,
   ambient row from exponents via exported Pair submatrix
   (export `pairingPool` 64×64 F2 in JSON when Patch B used;
   ~4 KB, fine). Lean consumer: row is still just an F2 row in M;
   only provenance flag differs — no bridge shape change.
4. Same construction is the template for any v where point span
   falls short (odd v: pool = ambient + `1+pi_P^k` per P|v,
   norm rows from `Qv^*/sq` basis `{-1}` or `{g_v,v}`); do not
   pre-build for v=3,17,P — targets 2/2/3 from integer search are
   untested, not failed. Run Patch A at those v first as-is
   (with §2 filter fixes).

## 4. Timing patch (exact)

Replace lines 33, 181 (`T0=gettime(); TSTAGE=T0;`), 402 total:

```gp
TTOTAL = 0; gettime();
stage(name) = { my(ms=gettime()); TTOTAL += ms;
  print("stage ", name, " ms=", ms, " total_ms=", TTOTAL); };
```

RESULT line: `total_ms=", TTOTAL` after final `stage("export")`.
Add per-family stage prints in v=2 loop (`stage("local v=2 fam=U")`
etc.) and candidate/symbol counters: print
`v=2 candidates tried=n square-pass=m rows-accepted=6` before assert.
Budget expectations for rerun (serialized, parisize 4 GB):
field+certify ≈4.2 s (measured), S-primes/ambient/D0/norm <1 s
(all completed inside first run before failure; exact split unknown
due to timing bug — this rerun measures it), v=2 Patch A ≤334 rows
×18 symbols, v=3/17/P integer search ≤4001 candidates each but
breaks at span 2/2/3 (expected early; P-place `nfhilbert` at
p≈3×10^16 is the cost risk — cap print every 500 candidates),
sigma pool 64×64=4096 symbols (reused by Patch B, not doubled),
JSON write trivial. Whole run expected ≪60 s; keep
`timeout 1800` wrapper, RESULT/EXIT recorded, verifier same slot:
`python3 drafts/c7_selmer_export_verifier.py` (update verifier for
`family` tag + optional `pairingPool` before run, not after).

## 5. Acceptance gates for v2 run (pre-registered)

- `RESULT c7_selmer PASS rank=17 kerDim=1 sigma_rank=15/15
  cond1=1 g0ok=1` (cond1 automatic at s=1 if sigma complete).
- Beta spans printed `6/2/2/3`; isotropy asserts silent-pass;
  `d0 in ker M`, left-kernel dim 1, minimal-S rank 14.
- If Patch B used: log line `beta span point-families=n/6,
  iso-completed to 6, pool rank=15/15` + flags downgrade in JSON.
  n<6 is a result, not a failure — record which families contributed.
- Any assert failure: stop, log verbatim, no range-widening rerun
  without a stated hypothesis (per CAS queue rule).

## Friction footer

- Trouble: first real run died on a candidate family that was
  thin by valuation (`1+m^15` slice), while the designed fallback
  family (infinity disk) was excluded by an unrelated filter line;
  timing bug hid stage costs. Three defects, one assert message.
- Rule: exporter briefs state, per place, the valuation slice each
  beta family explores and the predicted span contribution;
  square-filter code is toy-tested on rational (non-integer) unit
  parts before first run; `gettime()` accumulation pattern copied
  verbatim from general exporter, never re-derived.
- Expected effect: beta-span failures become family-level data
  (which slice is thin) instead of a single opaque assert; Patch B
  caps worst case at one extra F2 solve on an already-computed
  pairing matrix.
