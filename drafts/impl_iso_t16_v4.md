# Impl: t16 iso v4 exporter (exact square cert, Route A)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.
Parent: `drafts/build_iso_t16_routea.md` (build order/acceptance),
`drafts/iso_routeA_t16t17_plan.md` (plan). This sheet is the
paste-ready implementation against current v3 bytes. t17 excluded.

## 0. State quotable whole

t16 GRH-conditional (certifyMode=0/certifyResult=0), rank=53,
kerDim=3, threshold=13, slack=10, kerDimUpper=5,
gate=PASS_threshold_iso_upper, sigma_rank=33/33, cond1=1,
isoUsed=2, depUsed=0, clgp trivial. True v=2 span 13/15;
iso witnesses `localWitnesses[13]`,`[14]` (ALGEBRAIC-B2a, not
proved in Im δ₂). Uncertified-independent divpoly pool v=2:
m3 81, m4 39. Quote `kerDimUpper=5`, never bare kerDim=3 as
exact s, until isoUsed=0. Exactness work, not critical path
(slack ≥8 at upper bound); name the exact-s consumer before
spending the slot if queue pressure returns.

Pins recomputed at writing (drift = STOP):
- exporter `drafts/t16_selmer_fast_v3.gp`
  sha256 `ae95bb1532ae0281b3089e4f7d1125bcf5bf8a89e97569cb7c9635513e73ca7f`
- export `drafts/t16_selmer_fast_v3.json`
  sha256 `dc65c5c4fe9f9ca309f719a1c59afaf7f5806b2c76dac3cd864b2ff0e28bbe3a`
- verifier `drafts/generic_selmer_verifier.py`
  sha256 `b2be8b34945c2be5312ca9836e18b490169a10e21d40bdc60050c592f4618a69`

Anchors in v3 (grep-verified): `squareInQuad` :70,
`henselSquareCert` :95, divpoly gate :820, wit :825,
iso-completion :1039, kerDimUpper :1066/:1268, gate :1079,
witjson :1165, pairingPool emit :1284.

## 1. New file, baseline untouched

`drafts/t16_selmer_fast_v4.gp` = byte copy of v3 + the four
patches below. Never mutate v3 in place (baseline
comparability). START line must name the cert change
(`cert=exact-component-v4`) so RESULT is never silently
compared to v3. Generated GP discipline: per-row assignments
or function-wrapped `main()`, never multi-line top-level
literals; `quit;` at end; missing RESULT = failure (GP exits
0 on syntax error — paircheck lesson, 2026-12-21).

## 2. Patch A — `exactSquareCert(P,R,p)` after `henselSquareCert` (:95-106)

Exact test: R square in `A=Q_p[y]/(P)` iff square in every
component field of the `factorpadic` factorisation of P over
Q_p. Per component mirror `squareInQuad` (:70): even
valuation at the prime above p + `ideallog` even mod
pr^(2e+1). Cache component data per P (≤120 candidates share
few P shapes; cache key = coeff vector).

```gp
\\ exact square test R in Q_p[y]/(P), P monic integer separable.
\\ 1 = square in every Q_p-component, 0 = not square somewhere.
exactCacheKeys=[]; exactCacheData=[];
exactSquareCert(P,R,p) = {
  my(key=[Vec(P),p], idx=0);
  for(i=1,#exactCacheKeys,
    if(exactCacheKeys[i]==key, idx=i; break));
  if(idx==0,
    my(fac=factorpadic(P,p,40), comps=[]);
    for(j=1,#fac[,1],
      my(F=lift(fac[j,1]));
      \\ F may be a power of an irreducible; P separable =>
      \\ exponent 1, assert rather than assume
      if(fac[j,2]!=1,
        error(Str("exactSquareCert: repeated factor exp=",
                  fac[j,2]," P=",P)));
      my(nfL=nfinit(F), prs=idealprimedec(nfL,p));
      if(#prs!=1,
        error(Str("exactSquareCert: factor not Qp-irreducible",
                  " F=",F," npr=",#prs)));
      my(pr=prs[1], pi=nfbasistoalg(nfL,pr.gen[2]),
         bid=idealstar(nfL,idealpow(nfL,pr,2*(pr.e)+1),2,2));
      if(idealval(nfL,pi,pr)!=1,
        error("exactSquareCert: pi not uniformiser"));
      comps=concat(comps,[[F,nfL,pr,pi,bid]]));
    exactCacheKeys=concat(exactCacheKeys,[key]);
    exactCacheData=concat(exactCacheData,[comps]);
    idx=#exactCacheKeys);
  my(comps=exactCacheData[idx]);
  for(j=1,#comps,
    my(F=comps[j][1], nfL=comps[j][2], pr=comps[j][3],
       pi=comps[j][4], bid=comps[j][5],
       alpha=Mod(lift(Mod(R,F)),F));
    if(alpha==0, next);  \\ 0 is a square in this component
    my(v=idealval(nfL,alpha,pr));
    if(v%2!=0, return(0));
    my(lg=ideallog(nfL,alpha/pi^v,bid));
    if(vecmax(lg%2)!=0, return(0)));
  1;
};
```

Notes / traps:
- `factorpadic(P,p,40)`: precision 40 is a starting value,
  not measured. Toy (§5) must include a P whose factors are
  close 2-adically; if `lift` coefficients are not integral /
  factor degrees do not sum to deg P, raise precision in the
  toy, record the value, freeze it before dispatch. Never
  raise in-slot.
- Degree checksum assert in toy and first real call:
  sum of component degrees = poldegree(P).
- `alpha/pi^v`: pi is in nfL algebra form (`nfbasistoalg`),
  alpha is `Mod(.,F)`; if GP type-mismatch, convert alpha via
  `nfbasistoalg(nfL, Mod(lift(Mod(R,F)),F))` — decide in toy,
  not in the t16 slot. Same for `idealval` input form;
  `squareInQuad` passes `Mod(U+V*y,y^2-d)` directly, so Mod
  form is the expected-working one.
- R=0 overall: norm-square gate upstream (`issquareQp(NormA)`,
  :816) already excludes NormA=0 only if issquareQp(0)=0 —
  verify in toy; exactSquareCert(P,0,p)=1 by the alpha==0
  branch, which is mathematically right but must never be
  reached with a zero beta (rowCode rc[3]==0 filters first).

## 3. Patch B — call site :820, counter, wit tag

Hensel stays the cheap first pass; exact test only on Hensel
failure, only at v=2 (iso rows are v=2-only; odd places hit
span on certified rows — do not widen scope):

```gp
          my(certTag="Hensel");
          if(!henselSquareCert(P,R,p),
            if(p==2 && exactSquareCert(P,R,p),
              certTag="exact"; exactCertAccepted++,
              uncert++; next));
```

with `exactCertAccepted=0;` initialised beside the other
divpoly counters, printed in the per-(v,m) summary line
(:843) and in RESULT. Budget ≤120 exact tests (81+39 pool),
recount in-run — span state shifts as rows accept. Log
per-candidate exact-test timing (gettime delta); cap the
slot, report partial counts, never extend silently.

Wit carries the tag: `my(wit=[p,"divpoly",cv,certTag]);`
(:825). Reserve tuples carry wit unchanged, so reserve-fill
rows keep their cert provenance. No other wit family changes
shape.

Stop rule unchanged: span 15/15 certified ⇒ iso-completion
(:1039) never fires. 1 of 2 rows ⇒ isoUsed=1,
kerDimUpper=kerDim+1, stop; no Route B chaining in-slot.
Same pools/order/bounds: divpoly m=3 then m=4, same coeff
bounds/variants, classify cap 20000. No m=5/6, no quad
widening (quad saturates).

## 4. Patch C — witjson :1181-1184 cert text by tag

```gp
  if(w[2] == "divpoly",
    Str(if(i>1,",",""), "{\"v\":", w[1],
        ",\"family\":\"divpoly\",\"coeffs\":", jvec(w[3]),
        ",\"squareCertificate\":\"f mod P square in Q_v[y]/(P), ",
        if(#w>=4 && w[4]=="exact",
          "exact-component ideallog, exporter-asserted",
          "Hensel"),
        "\"}"),
```

Exact-row text keeps substring `Q_v[y]/(P)`, contains
`exact-component ideallog` + `exporter-asserted`, never
claims `Hensel`. No schema bump, no new JSON keys (verifier
errors on extra keys); divpoly key set stays
{v,family,coeffs,squareCertificate}.

Bookkeeping then automatic, verify not assume: isoUsed 2→0;
`pairingPool`/`isoPoolLabels` dropped (emit guarded
`if(isoUsed>0)`, :1284); kerDimUpper recomputed
(kerDimV+isoUsed, :1066/:1268 — replacement rows may be
globally dependent, kerDim may rise above 3, bounded by 5,
still ≪13; quote recomputed); gate
PASS_threshold_iso_upper→PASS_threshold (:1079);
provenance.flags drops ALGEBRAIC-B2a clause; GRH flag
unchanged.

## 5. Patch D — verifier branch, same push as exporter

`drafts/generic_selmer_verifier.py` divpoly branch
(:896-915, re-grep at build): if `"exact-component ideallog"`
in cert_text: require also `"Q_v[y]/(P)"` and
`"exporter-asserted"`; skip `hensel_square_cert` re-search;
count in existing exporter-asserted warning (extend wording
:956-957 to ideallog/Hensel/exact-component). Else unchanged.
Norm-square, separability, monic, m≤4-at-2 checks unchanged
for both. iso bookkeeping already handles isoUsed=0.
Mutations: exact-cert witness accepted; exact-cert text
missing `exporter-asserted` rejected; exact-cert text
claiming `Hensel` rejected. Mirror existing mutation style
(:1117-1227, re-grep).

Honesty unchanged in kind: exact-component ideallog is
exporter-asserted, like quadpair ideallog already is;
verifier recomputes shape + norm-square necessary condition
only. Exporter-only landing self-defeats: verifier Hensel
re-search rejects exactly the rows Route A rescues.

## 6. Toy gate (before any t16 dispatch, light)

Standalone GP toy, RESULT line required, covering:
1. known square R=S² mod P, S non-unit (the Hensel-missed
   edge: henselSquareCert searches s coeffs in [0,8),
   requires s unit and s²≡R mod (P,8)) ⇒ exact=1;
2. known non-square (odd valuation in one component) ⇒ 0;
3. P splitting over Q₂ into ≥2 components, R square in one,
   non-square in another ⇒ 0; square in both ⇒ 1;
4. alpha==0 in one component only ⇒ that component passes;
5. degree checksum + factorpadic precision recorded;
6. issquareQp(0) value recorded.
Toy failure = no dispatch. Definitions-load check of the
full v4 file (parse only) before dispatch too.

## 7. Dispatch + acceptance

One GHA heavy-slot dispatch, kind=gp,
target=`drafts/t16_selmer_fast_v4.gp`, inner timeout frozen
at build time from toy per-test timing × ≤120 + v3 baseline
wall; state it in the dispatch record. Parallel-safe
(per-target concurrency). Runner GP apt version ≠ Sage-env
2.17.4; version rides the log. Acceptance bundle same slot:
RESULT + JSON export + verifier PASS on new JSON. RESULT
alone is not done.

- Full: ≥2 exact-certified independent rows, span 15/15,
  isoUsed=0, verifier PASS, no ALGEBRAIC-B2a warning,
  kerDim exact (recomputed, ≤5), cond1/sigma/clgp unchanged
  vs v3. Bare kerDim then quotable as exact s — GRH label
  still applies; isoUsed=0 does not discharge certify.
- Partial (1 row): isoUsed=1, kerDimUpper=kerDim+1, stop.
- Failure (0 rows): candidates genuinely non-squares; true
  span 13/15 for these pools; keep isoUsed=2 +
  kerDimUpper quoting. A result, not a bug.
- Reject run if: toy fails; isotropy/norm asserts trip
  (`assertTrueBeta`, `norm(beta)==NormA/4^m`); exact cert
  accepts a row Hensel+norm already excluded (bug signal);
  sigma/cond1/clgp drift vs v3 unexplained; pins drift;
  exactCertAccepted + uncertifiedIndependent ≠ pool recount.

## 8. What this does not finish

δ_class≤B (t16 honest B=8 at kerDimUpper=5; recompute if
kerDim moves), Coleman true-Ann, cond2 for t16, Lean/LTS
wiring, t17 iso (separate baseline, do not copy supports).

## Friction

- Trouble: Route A planned since swarm31 as three coordinated
  changes, but quoted as "replace iso rows" — exporter-only
  staffing self-defeats at verifier Hensel re-search, in-place
  v3 mutation destroys baseline comparability, and GP parse
  failures exit 0 (paircheck 2026-12-21) so an ungated v4 can
  burn a GHA slot silently. The exact-test code also has two
  unmeasured choices (factorpadic precision, alpha/pi type
  form) that must not be discovered inside the t16 slot.
- Rule: iso/cert-strengthening builds ship as one named
  bundle — new exporter file, verifier branch, bookkeeping
  check — preceded by a toy RESULT that freezes every
  unmeasured parameter, pins recomputed at build, drift=STOP.
- Expected effect: v4 becomes one dispatchable slot with
  pre-registered acceptance and no silent-failure,
  self-defeating-verification, or in-slot parameter-discovery
  path remaining.
