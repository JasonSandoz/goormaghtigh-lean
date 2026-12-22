# lane123-4 — t18 ell=5 saturation: COMPLETE 11/11 (sat5=1, Coleman sat 5/5 slices)

Verdict: **LIVE, t18 ell=5 saturation proved.** Rank 5/11 → **11/11**
scanning primes 131..283 inside the frozen cap p≤400 (early stop at
rank 11; p=283 was in the same final batch and is a redundant
confirming hit). H2 still OPEN, `closes=0`, `delta_paid` t9 only.
Write scope `drafts/lane123_4_t18sat.{py,md,log}` only; no local
Lean, no commit/push, no Magma/R3, caps frozen, exact arithmetic.

## Frozen cap (confirmed from artefacts, not exceeded)

- Primes 131≤p≤400, ell=5, t18 only (moonshot244.md priced route
  "scanning p=131..~400"; lane122 verify repeats it). No p>400,
  no F_{p^5} arm. Scan stopped at p=283 on completion —
  `scan_complete_to_cap=0` in the log means early stop, not a
  shortfall: injectivity needs no further primes.
- `KCAP[5]=5` (moonshot244.py:65), PARI parisize 256MB, GP timeout
  300s/prime, H-generation trials ≤600 (lane122 verifier), failure
  would be a recorded skip. No k>5 hit, no Hgen failure occurred.
- Basis: t18 11 gens of moonshot244.SLICES
  (D0,D3,D5,D6,D7,D9,D11,D12,D18,crack21,crack24), basis-only Γ.
- Baseline rank 5/11 at p=[17,47,53,61,79], rows verbatim from
  lane122_moonshot244_verify_t18.log, re-derived in-script.

## Hits verbatim (coords in H/5H, gen order as above)

Baseline rows: p17 [1,2,1,0,1,2,4,1,0,1,0], p47 [1,3,4,4,0,1,1,1,1,1,3],
p53 [0,0,1,1,3,0,3,4,1,0,2], p61 [1,3,3,4,1,4,2,0,1,2,0],
p79 [3,0,0,1,0,3,0,1,1,4,0] — rank 5/11, kernel dim 6.

New hits in scan, rank before→after per hit:

| p | k=v5(N) | r | rank | coords |
|---:|---:|---:|---|---|
| 157 | 2 | 1 | 5→6 | [3,0,1,0,0,1,1,3,1,1,4] |
| 181 | 1 | 1 | 6→7 | [1,0,0,4,2,1,4,4,0,3,2] |
| 197 | 2 | 1 | 7→8 | [1,0,0,3,4,0,2,1,2,1,1] |
| 199 | 1 | 1 | 8→9 | [0,2,1,2,3,0,3,0,4,2,2] |
| 263 | 1 | 1 | 9→10 | [3,3,0,2,4,2,3,3,0,2,4] |
| 281 | 3 | 1 | 10→11 | [0,2,2,4,0,2,0,4,1,1,0] |
| 283 | 1 | 1 | 11→11 | [3,1,4,1,0,1,4,0,2,2,0] |

Misses (5∤N, N mod 5 and charpoly coeff c in log): 131,137,139,149,
151,163,167,173,191,193,211,223,227,229,233,239,241,251,257,269,
271,277. Skipped: p=179 bad reduction (f inseparable mod 179,
exact preflight; no u-nonseparable primes in range). GP-scanned
29 primes total in [131,283]; full N printed for p=281,283 in log
(281: N=437551112470963078710710691059032184369000, c=8;
283: N=460509555307323122955140504503466760878960, c=-12).

Kernel check: at rank 10/11 the exact kernel was spanned by
(4,0,2,0,2,4,1,4,3,1,0); p=281 row dots it to 2 mod 5 (p=283: 1),
killing the last kernel direction. Independent recheck of all
12 rows: rank 11, kernel [], and the 11×11 submatrix on rows
[17,47,53,61,79,157,181,197,199,263,281] has determinant
**2 mod 5** (nonzero, exact).

## Exact verification (per hit, lane122 strength)

Point-count cross-check #X_aff(F_p)=p+c against PARI
hyperellcharpoly coeff; N·R=0 for 3 random R∈J(F_p);
associativity/inverse spot checks; H=A_5 generated from random
F_p/F_{p²} divisors projected by m=N/5^k and certified |H|=5^k;
controls coords(5a_i)=0, coords(2a_i)=2·coords(a_i),
coords(a_i+a_j)=coords(a_i)+coords(a_j) for all i,j; exact
u|v²−f over Z and u squarefree for all 11 gens; rank by exact
elimination twice (fell_rank vs RREF kernel dimension, span
closure only at baseline rank 5). Cantor arithmetic/gp_N imported
from moonshot244 (audited lane122). Torsion pin: p=131 good,
5∤N (N mod 5=3), p≠5 ⇒ J(Q)[5]=0 by injectivity of reduction on
prime-to-p torsion.

## Proof / what it buys

Rows give the coordinate map Γ/5Γ → Π_p J(F_p)/5J(F_p) over
p∈{17,47,53,61,79,157,181,197,199,263,281} (283 redundant);
rank 11 = dim Γ/5Γ, so the map is injective. If
γ=Σn_iγ_i=5D with D∈J(Q), reduction mod each such p gives
γ̄=5D̄, so n mod 5 lies in the kernel, hence n≡0 mod 5:
**Γ ∩ 5J(Q) = 5Γ**, unconditional (no Selmer/GRH input), and with
J(Q)[5]=0 saturation holds in J(Q)/tors; given rank equality
(claim A, still GRH-labelled Selmer identification) the index
[J(Q):Γ] is prime to 5.

Buys: the missing 1/5 of moonshot244 — t18 Coleman-prime (ell=5)
saturation UNKNOWN → discharged; saturation at the Coleman prime
is now **5/5 slices** (C13 ell3, t12/t15/t18 ell5, t17 ell3).
t18 Coleman fusion/true-annihilator primitivity no longer carries
the 5-saturation (R5) conditional; a row primitive mod 5 against
Γ-logs need not be divided by 5^{v5(index)}.

Does not buy: any slice close (`closes=0`), delta_paid (t9 only),
GRH removal / claim A rank-finite-index, cond2 rows, Coleman
logs/true-annihilator assembly itself, C19 anything, q-purity
beyond ell=5, or Lean formalisation — exact CAS/Python
certificate, LTS consumption still needs transcription as a
theory field/certificate. Basis-only Γ scope as before.

```
RESULT lane123_4_t18sat t18:s11,ell5_rank_before=5/11,ell5_rank_after=11/11,sat5=1,coleman_sat=1,hits=[157, 181, 197, 199, 263, 281, 283],kernel_dim=0,torsion5_pinned=1,cap_pmax=400,scan_complete=0 elapsed=106.5s delta_paid=0 closes=0
EXIT:0
```
(Log also contains run1 SHELL_EXIT:137 OOM and run2 sigterm before
the completing run3 SHELL_EXIT:0; elapsed above is run3 only.
Total GP work: 29 primes, batches 3-way then 2-way parallel.)

## Friction footer

- Trouble: run1 OOM-killed (SHELL_EXIT:137, python RSS 4GB) in
  batch 281/283/293. Cause found and reproduced: span-closure rank
  (copied from lane122 verifier) enumerates 5^rank column-span
  tuples — fine at rank ≤6, fatal at rank 10–11. Fixed: exact
  elimination rank (fell_rank vs RREF kernel dim), span closure
  only at rank ≤6; also bounded the H-closure walk (≤5^k steps,
  reseed) and print full N before coords so progress survives a
  kill. Rule: rank routines state complexity in rank; never
  enumerate ℓ^rank for ℓ=5, s=11.
- Trouble: run2 killed by service/VM restart (sigterm) 16s in;
  resume-from-verified-progress (prior hits/misses embedded
  verbatim in script, rank re-derived 10/11) made run3 a 106s
  completion instead of a full rescan. Rule: long scans embed
  resumable verified state in the artefact, not just the log.
- Trouble: lane122 verify logs on disk are truncated (no
  RESULT/EXIT in either .log) though its .md reports EXIT:0;
  baseline rows used here are present verbatim and rank was
  re-derived, not trusted. Rule: logs carry their own RESULT+EXIT.
- Trouble: GP charpoly dominates (genus 17; 42–110s/prime under
  swarm contention, ~linear in p); parallel batches within caps
  plus exact preflight (p=179 bad) kept it bounded. Rule:
  saturation scans quote per-prime GP cost and parallelism/memory
  bound up front.
- Guessed: nothing in the verdict; H2 % unchanged judgement.
