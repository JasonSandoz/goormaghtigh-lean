# STATUS append sheet 2026-12-19 12:13 PST

Append verbatim to STATUS.md after the 11:52 PST update. STATUS.md
itself untouched by this sheet.

## Append block

```markdown
## Update 2026-12-19 12:13 PST
- Q1 C7 Selmer export RAN and FAILED at beta-span stage
  (drafts/pari_20261219_c7_selmer.log): field+certify reproduced
  (bnfcertify=1, index 64, signature [1,6], S-classgroup trivial),
  ambient basis and d0 computed (d0 = [1,1,0,0,0,1,1,0,...],
  norm matrix rank 5), then `RESULT c7_selmer FAIL beta span
  short at a place: extend candidate search (N6)` — at v=2 the
  beta candidates span only 2/6 of the target local dimension.
  No Selmer matrix, no kerDim, no sigma rank, no cond1 from this
  run; s=1 for C7 is NOT yet computed. This is the pre-registered
  beta-span failure point (v=2 span), not a math result against
  s=1: local image dimension target or candidate pool must be
  fixed/extended (N6) and the export rerun before any C7 Selmer
  claim. Do not quote d0/norm-rank fragments as a Selmer result.
- C13 full bnfcertify EXIT:124 at timeout 3600s (recorded 11:52);
  C13/C19 remain GRH-CONDITIONAL, quotient certify after C13
  export per pre-registration; no extension, no flag upgrade.
- Branch A constA=202/100 landed in h2_spectral_bridge_full.lean,
  checked EXIT:0 (89s, drafts/check_20261219_bridge_full_const202_v3.log):
  t=20 Branch A y<1800000, t=21 Branch A y<12800. Sweep
  certificate design (drafts/t20_t21_sweep_certificate.md,
  sweep_cert_generator_spec.md): q=41 forcing prime at t=20
  (2460|y), 19 survivors t=20 / 24 survivors t=21 after sieve
  primes, Bool range-decide + witness-prime kills. Certificate
  NOT yet generated/checked; t=20/21 Branch A not yet closed,
  but C70 ECM and degree-41 bnfinit are off the critical path
  (parked, revive only if certificate check fails). Direct
  Python sweep no hits (exploratory, not discharge).
- C7 Coleman p=3 conflict RESOLVED (drafts/coleman_probe_reconcile.md):
  S-centred exact valuation v3(F_alpha(P))=m on whole endgame
  disk; subdisk survivor centres x0=(3^k-1)/2 converge 3-adically
  to S=-1/2, the known zero. Gate: one named primitive
  annihilator row with A(2) mod 3 != 0, conditional on Selmer
  s=1 (still pending beta-span fix above). No second prime / MW
  sieve needed for C7 rank-1. Valuation-kill Lean EXIT:0.
- Jason-supplied generalisation (2026-12-19 11:42 PST, verified
  by him in Python/SymPy, NOT yet audited/run locally): S-centred
  Newton dominance verbatim for C13 (g=12) and C19 (g=18);
  f_t(2)=0 mod 3 unique root, f_t'(2)=-2t=t=1 mod 3 for
  t in {7,13,19}, Hensel root y(S) with unit derivative, leading
  coefficient c_{alpha,0} = 2A(2) mod 3, same finite gate
  A(2)!=0 mod 3; tail margin 2km-v3(2k+1)>=1 for k,m>=1;
  dim Ann >=9 (C13, r<=3), >=12 (C19, r<=6), so one row outside
  codim-1 kernel suffices. Root lifts claimed: C7 y(S)=2 mod27,
  C13 11 mod27, C19 20 mod27. Local audit + Sage log D0 at
  g=12,18 + exported alpha row still owed on this machine
  (drafts/coleman_gate_general_t.md, sage_logD0_t13_t19_plan.md);
  do not cite as locally verified until then.
- H2 still OPEN. Everything uncommitted; nothing pushed/submitted
  (Jason: leave uncommitted until both walls finished).
```

## In-place corrections owed in STATUS body (pointers, not rewrites)

- "NO Selmer matrix computed on any real curve yet" — still true,
  but add pointer: first real run attempted 12:13, failed beta
  span v=2 (2/6), see 12:13 update. Without pointer the sentence
  reads as "not attempted".
- "bnfcertify C13 running since ~10:52 ... expires ~11:52" —
  superseded by 11:52/12:13 updates; add "(expired EXIT:124, see
  below)" or delete running clause on next STATUS consolidation.
- "v3(c0)=0 neither passed nor failed" / "Lead gate BLOCKED" —
  superseded: lead gate failed at P*, S-centred exact valuation
  replaces it; pointer to 12:13 update.
- Branch A t=20 "ECM gate, S not yet writable" — add pointer:
  parked behind sweep certificate, off critical path.

## Do-not-write list

- No "C7 Selmer s=1" / kerDim / cond1 claim — export failed
  before matrix assembly.
- No "t=20/21 closed" — height bounds checked, sweep certificate
  not yet generated or checked.
- No "C13/C19 Coleman gate verified" — Jason's general-t argument
  is supplied/audit-pending locally; alpha rows not exported.
- No unconditional C13/C19 h_K — certify timed out, GRH label stands.

## Friction footer

- Trouble: STATUS body sentences ("running", "neither passed nor
  failed", "no matrix yet") went stale within the hour while
  appends accumulated below them; a reader skimming the body gets
  the pre-11:52 state. First real Selmer run failed at a
  pre-registered point but the failure mode (beta span 2/6 at
  v=2) was only in the GP log, not in any plan doc headline.
- Rule: every STATUS append that supersedes a body sentence adds
  a one-line pointer at that sentence in the same edit; CAS
  RESULT FAIL lines are quoted verbatim in STATUS same turn with
  stage reached and what was NOT computed. Exporter briefs state
  beta-span target dimension per place and candidate-pool size
  before run, so span-short is diagnosable without log archaeology.
- Expected effect: STATUS body never contradicts its own appends;
  failed runs route to fix (N6 pool/target) immediately instead
  of being mistaken for math obstructions.
