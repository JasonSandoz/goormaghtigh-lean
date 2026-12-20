# Branch A t=17/t=18 export — fast-exporter launch plan

Date: 2026-12-19. FOCUS H2, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Supersedes the launch specs in
`branchA_t17_pipeline.md` §6 / `branchA_t18_pipeline.md` §6
(general exporter, legacy `nfhilbert` beta rows, queue gates
behind C13 certify/C7/t8 — all now resolved). Math specs in
those pipelines (normalisation, S, targets, Coleman gates)
remain authoritative. Nothing committed (Jason: uncommitted
until both walls finished).

## 0. Why now, measured template

    C7  kerDim=1 sigma 15/15 cond1=1 isoUsed=0 unconditional
    C13 kerDim=2 sigma 27/27 cond1=1 isoUsed=0 GRH=1
    C19 kerDim=6 sigma 39/39 cond1=1 isoUsed=1 GRH=1
    t8  kerDim=3 sigma 17/17 cond1=1 isoUsed=0 GRH=1, ~70s wall

t=17/t=18 are the two hardest remaining Branch A curves:
t=17 smallest S (4 primes, 31x31) but root disc ~149,
deg 33; t=18 no height bound at any constant level
(F(18)<0, spectral audit), deg 35, 3 wild-ramified, c3
unknown. Neither is bounded by the t8 template in field
difficulty — bnfinit is the whole risk at both. Everything
downstream of units is now cheap and proven: norm-image
Gram at v=2 (0 nfhilbert), true quad/divisor rows with
global-rank acceptance, sigma cond1 in the same run.

Order: probe both fields first (§3), export whichever
bnfinit returns first; do not serialise t=18 behind a
t=17 bnfinit hang or vice versa.

## 1. Pinned numbers

### t=17 (pipeline §§2-4)

    K=Q[z]/(g34), g34=z^33+4(z^32+...+1), sign (1,16), fu=16
    d_K=2^32*P25*P38, index 2^16, root disc ~149
    S_fin={2,3,P25,P38}
      P25=3405562174779838581949267
      P38=35742965420537345919218091786679028107
    splitting: 2:(33,1) 3:(1,1),(1,16)x2
      P25:(2,1),(1,1)x2,(1,9)x2,(1,11)
      P38:(2,1),(1,6),(1,8),(1,17)
    |S_K|=14, ambient 31, norm rows 5, targets [16,2,5,3]=26
    M 31x31; ker reported never asserted:
      ker<=14 PASS / =15 MARGINAL / >=16 STOP-diagnose
    fast dims [35,6,12,8], sigma localDim 35 (=2t+1)
    pi2=z^17/2 at gens[18]; a19=-1-z pins (1,1) prime /3
    minimal-S (drop 3): 28x28, same ker

### t=18 (pipeline §§2-4, symbolic in c3)

    K=Q[z]/(g36), g36=z^35+4(z^34+...+1), sign (1,17), fu=17
    disc(g36)=-2^68*3^34*179*891571*246392311046971547
              *12692574480911494768673177; index unknown
    S_fin={2,3,179,891571,246392311046971547,
           12692574480911494768673177}  (no anchor, no minimal-S)
    splitting: 2:(35,1) 3:c3 primes UNKNOWN (wild)
      179:6 primes, 891571:10, 246...547:4, 126...177:6
    |S_K|=27+c3, ambient 45+c3, norm rows 7
    targets [17,c3-1,5,9,3,5]=38+c3, M (45+c3)^2
    ker<=15 PASS / =16 MARGINAL / >=17 STOP-diagnose
    fast dims [37,2*c3,12,20,8,12], sigma localDim 37
    pi2=z^18/2 at gens[19]; -1-z NOT pinned until c3 lands

## 2. Base file and literal port

Base: parametrise `drafts/t8_selmer_fast.gp` (newest, cubic
nonsquare family already in via c19 lineage — verify, do
not assume) -> `t17_selmer_fast.gp` / `t18_selmer_fast.gp`.
Do not resurrect `selmer_export_general.gp`.

    t17: deg33 amb31 NV4 fu16 piIdx18 idealstar exp67 cyc34
         fcurve sum i=1..33, uD0=1/sum(i=0,32,x^i), exps len17
         rest=12 bnfisprincipal slots (gens[20..31])
    t18: deg35 amb45+c3 NV6 fu17 piIdx19 idealstar exp75 cyc36
         fcurve sum i=1..35, uD0=1/sum(i=0,34,x^i), exps len18
         rest=26+c3 slots; amb/targets/normList written from
         c3 at runtime, never hardcoded before nfinit probe
    sigma: sigStageFast(gens,amb,t,dec[1][1],piIdx,...,d0,[1])
           rankAug (2t+1)/(2t+1) + cond1/g0ok reported
    norm test sets (iso fallback only; Legendre computed
    2026-12-19 light Python, re-assert in-script):
      t17: v2{-1,2,5} v3{-1,3} vP25{2,P25} vP38{2,P38}
      t18: v2{-1,2,5} v3{2,3} v179{2,179} v891571{2,891571}
           v246..{2,p} v126..{3,p}  (2 is square mod 126...177)
      constraint-rank assert 3 at v2, 2 at odd v, per place

Mandatory template rules (each cost a run somewhere):
- gram2NormImage(e) at v=2; nfhilbert at P2 banned
  (C13 fast1 EXIT:124, single call >2min at e=25).
- Cubic nonsquare family 1+ax+bx^2+cx^3 from the start
  (C19 f=18 burned two runs; t17 has f=16,17 above 3/P38).
- True rows primary (point -> quad/divisor, global-rank
  acceptance, classify cap 20000); iso completion flagged
  ALGEBRAIC-B2a fallback only, isoUsed in RESULT.
- Empty-vector JSON guards; verifier same slot; RESULT
  tokens incl. clgp/GRH/isoUsed/depUsed; d0!=0, M*d0=0
  asserted before rank report; ker never asserted.
- Heartbeat + per-place checkpoint prints; timeout 1800
  for export runs (overrun = silent gate failure).

## 3. Probe job first (both curves, one slot each)

Before any exporter run, a light probe script per curve:
nfinit (disc/index/sign/basis), idealprimedec at S_fin
(t18: settles c3 and -1-z pinning; t17: confirms §1 types),
nfsubfields gate 0 (t17 expected none/S33 deduction;
t18 deg35=5x7 genuinely open), then bnfinit with
pre-registered timebox 1800s and bnf checkpointed to file.
Record clgp/fu/regulator, GRH-labelled.

Routing: bnfinit timeout or Cl[2]!=0 -> fake-dim + Stoll
route only (sigma already in exporter), no certify spend,
no silent GRH upgrade. C13 precedent: full and quotient
bnfcertify both EXIT:124 at deg25 — certify at deg33/35
is not a plan at either curve; quotient attempt only on
fast trivial clgp with its own capped slot, never blocking
the export queue.

## 4. Export run protocol

Defs-load pre-flight (main stripped, DEFS_OK) -> serialized
run timeout 1800, PATH=$HOME/miniforge3/envs/sage/bin:$PATH,
tee log drafts/pari_20261219_t{17,18}_selmer_fast1.log ->
verifier recomputation same slot -> STATUS same turn.
Budgets from measured runs: v2 Gram ideallog coords
t17 ~35 basis (C19 deg37 took 103s; t17/t18 similar),
odd places nfhilbert only in Gram/spot-checks, true-row
search dominant unknown at v=2 target 16/17 (largest yet;
C19 span 17/18 needed 1 iso row — pre-register isoUsed<=2
as acceptable-with-flag, >2 = widen divpoly m before
rerun, not accept). t18 v=3 rows c3-1 at wild primes: no
precedent; if span stalls there, report span/rank split
per place before any family widening.

Outcomes pre-registered §1. PASS/MARGINAL both feed
Coleman (t17 p=3 two-disk lead gate 3∤a0; t18 p=5
four-disk, pipeline §5) via Stoll cond1/cond2 first —
generator search at s~14/15 is not staffed unless Stoll
fails. Enlarged-S cross-check t18 / minimal-S t17 on
PASS/MARGINAL only.

## Friction footer

- Trouble: t17/t18 pipeline launch specs predate the fast
  exporter and queue behind gates (C13 certify, C7, t8)
  that have all resolved; read literally they would launch
  the legacy general exporter with per-candidate nfhilbert
  at e=33/35 — the exact EXIT:124 shape C13 paid for.
- Rule: when a template PASS lands, same-turn supersede
  queued curves' launch specs with base file + literal
  table + measured budgets/traps (t8 rule, applied here);
  outlier fields (root disc, wild prime, unknown c3) get
  a probe job with timebox + checkpoint before the export
  slot is booked, so a bnfinit hang returns data, not a
  burned queue slot.
