# Delta t12 BDDF certified W — shards 50859032362..50859153137

DELTA ONLY. No git/Lean. Labels whole: t=12, K=Q[z]/(g24), n=23,
r1=1, honest slack B=2, d=8, rd=94.70, clgp=1 GRH ambient.
**Numeric gate closes; delta_paid=0, GRH label retained** — Poitou
explicit formula in Lean + quotient/H_known accounting still owed
(drafts/bddf_certified_scorer.py header). delta_class<=2 not yet
proved in Lean-consumable form.

## Shards (artefact slot.log only, head 5d54867, all EXIT:0)

16 shards partition p in (0,2000000], GP [2,17,3], clgp=1 fu=11.
Run order is not shard order (10-15 dispatched before 2-9).

| shard | run | lo | hi | primes | cand=reduced | skipped | slot.log sha256[:12] |
|---|---|---|---|---|---|---|---|
| 0 | 50859032362 | 0 | 125000 | 11730 | 11635 | 0 | 846414d28259 |
| 1 | 50859041304 | 125000 | 250000 | 10310 | 10198 | 0 | 258192da581a |
| 2 | 50859100746 | 250000 | 375000 | 9860 | 9942 | 0 | aa025034b7de |
| 3 | 50859109588 | 375000 | 500000 | 9634 | 9628 | 0 | 6f5cb7548f89 |
| 4 | 50859116416 | 500000 | 625000 | 9448 | 9562 | 0 | 4732141230e2 |
| 5 | 50859123149 | 625000 | 750000 | 9252 | 9364 | 0 | 9489a23cf403 |
| 6 | 50859131135 | 750000 | 875000 | 9210 | 9082 | 0 | d34e7d5b6812 |
| 7 | 50859137698 | 875000 | 1000000 | 9050 | 9077 | 0 | f3aacda70b82 |
| 8 | 50859145843 | 1000000 | 1125000 | 9021 | 8863 | 0 | ca5112e9c321 |
| 9 | 50859153137 | 1125000 | 1250000 | 8950 | 8826 | 0 | d29713e65348 |
| 10 | 50859050440 | 1250000 | 1375000 | 8844 | 8853 | 0 | 8d5c2c0a54ca |
| 11 | 50859057753 | 1375000 | 1500000 | 8842 | 8902 | 0 | 6ed0e489d5d3 |
| 12 | 50859065622 | 1500000 | 1625000 | 8730 | 8860 | 0 | 701e2d32f1b8 |
| 13 | 50859074393 | 1625000 | 1750000 | 8723 | 8665 | 0 | 7c18b6316fb2 |
| 14 | 50859083047 | 1750000 | 1875000 | 8683 | 8784 | 0 | 9327bace573f |
| 15 | 50859092293 | 1875000 | 2000000 | 8642 | 8751 | 0 | c1bdd75bf0ae |

Totals: primes=148929 candidates=148992 reduced=148992 skipped=0.
Every degree-1 candidate reduced (principal, clgp=1 ambient);
rho=1 on degree-1 candidates, no SKIP loss.

## Independent alpha verification (all records, exact)

Producer RESULT not trusted. Every REDUCED record rechecked in
PARI/GP 2.17.4 (exact arithmetic, no bnfisprincipal): isprime(p),
g(r)=0 mod p, alpha(r)=0 mod p, |norm(Mod(alpha,g))|=p,
denominator(charpoly(Mod(alpha,g)))=1 (integrality). Mutation
controls: z+1 at p=3,r=2 passes; scaled 2z+2 and wrong-r fail.
4 parallel batches:

```
RESULT gp_verify records=39588 bad=0
RESULT gp_verify records=35060 bad=0
RESULT gp_verify records=38496 bad=0
RESULT gp_verify records=35848 bad=0
```
Total verified=148992 bad=0. Cross-check: pure-Python verifier
(drafts/bddf_prime_witness.py via bddf_certified_scorer.py) on
first 192 records: verified=192 rejected=0 unverified=0
(~0.57s/record — full pure-Python pass infeasible, hence GP batch;
same five exact conditions).

One record p=1677323 is in S_fin: dropped from W_reduced
(already free in W_S, no double count), leaving 148991 scored.

## Certified W (bddf_certified_scorer.py arithmetic, density_opt)

Plateau f A=10.000 B_taper=21.125 support=52.250, exact ceiling
log|D_K|-n(gamma+log4pi)-r1+int(1-f)H+4int f/d, d=8.
W_S lower bound: 20 S ideals enumerated, huge S prime
30156950740058633 omitted (terms >=0).

```
RESULT delta_t12_certified t=12 n=23 B=2 d=8 mode=density_opt A=10.0 B_taper=21.125 W_S_lb=8.923943 W_reduced=35.681524 W_cert_lb=44.605468 ceil=42.421617 margin=+2.183851 frac_needed=1.065194 records=148992 verified=148992 bad=0 s_dropped=1 closes_numeric=1 poitou_owed=1 delta_paid=0 grh=1
```

Margin +2.184 > 0: certified weight exceeds ceiling by 6.5% of
the required non-S weight. Cumulative check: margin crosses 0
near B0=1e6 (+0.258 at 1e6, -1.744 at 5e5, density params), so
the full 2e6 range is load-bearing, not slack to trim.

## Ceiling / next

closes_numeric=1 only. Still owed before delta_class<=2 pays:
Poitou/BDDF explicit formula formalised (absent from Mathlib),
quotient/H_known accounting pinning G_S and the putative-L
splitting argument, Lean consumption of the certificate
(148991 alpha witnesses — compression/aggregation owed, not
transcription). GRH label whole until then.

Friction footer: artefact bundles (~6.5MB stale sibling logs each)
filled /tmp (512M) after 7 downloads — remaining downloads
silently truncated, slot.log missing. Fix: download to home disk,
extract slot.log only, delete bundle per run, assert slot.log
existence before scoring. Rule: never batch-download heavy-slot
artefacts into /tmp; one bundle at a time outside tmpfs.
