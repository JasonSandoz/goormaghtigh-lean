# Certify ladder scripts — ready to run (main CAS slot only)

Date 2026-12-19 ~20:41 PST. Scope: this file only. No Lean, no git,
no CAS run by this agent. Scripts below are for the main agent's
serialised CAS slot, one heavy job at a time, everything uncommitted.

Source plan: `drafts/grh_removal_plan.md` §3/§7 (ladder, caps,
full-then-quotient, C13 diagnostic, δ ≤ slack accounting);
semantics: `drafts/wall1_bnfcertify_semantics.md` (full = class
group + units, δ = 0; quotient `bnfcertify(bnf,1)` = class half
only, never report as "field certified"). C7 already full-certified
=1 in 3.8s; C13 full and quotient both EXIT:124 @3600s — no blind
rerun, diagnostic first (§3 below). Ladder fields t6/t8/t9/t10/t11/t12
have never been attempted.

## 1. Generic script `drafts/certify_one.gp` (write verbatim)

GP traps honoured: function-wrapped in `main()`, every top-level
definition on ONE line (multi-line top-level defs parse-fail in
this setup), ends `quit;`, missing `RESULT` line = failure even on
EXIT:0 (GP can exit 0 on syntax error). Parameters via environment
so one file serves the whole ladder — no per-field copies to drift.

```gp
\\ certify_one.gp -- env: T (int), MODE (full|quotient|diag)
main()={my(t=eval(getenv("T")),mode=getenv("MODE"),t0=getwalltime());default(parisize,2000000000);if(mode=="diag",default(debug,1));print("START certify t=",t," mode=",mode," gp=",version());my(g=x^(2*t-1)+4*sum(i=0,2*t-2,x^i));my(bnf=bnfinit(g,1));print("stage bnfinit_ms=",getwalltime()-t0," clgp=",bnf.clgp[1]," fu=",#bnf.fu," reg=",bnf.reg);my(exp=if(t==9,2,if(t>=6,1,0)));if(exp>0&&bnf.clgp[1]!=exp,print("RESULT t",t,"_certify ABORT clgp_mismatch got=",bnf.clgp[1]," exp=",exp);return);if(exp>0&&#bnf.fu!=t-1,print("RESULT t",t,"_certify ABORT fu_mismatch got=",#bnf.fu," exp=",t-1);return);my(c=if(mode=="quotient",bnfcertify(bnf,1),bnfcertify(bnf)));print("RESULT t",t,"_certify mode=",mode," cert=",c," clgp=",bnf.clgp[1]," fu=",#bnf.fu," total_ms=",getwalltime()-t0)};
main();
quit;
```

Notes / pre-registered readings:

- `bnfinit(g,1)` flag 1 (exact compact units) per semantics §1;
  the Selmer exporters' flag-0 values are the cross-check, hence
  the clgp/`#fu` asserts BEFORE certifying: mismatch = abort,
  diagnose, never certify a different `bnf` than the exporter used.
  Expected clgp order: 1 everywhere on the ladder except t9 = 2
  (already inside computed ambient; quotient =1 there proves
  `dim Cl[2] ≤ 1`, slack accounting unchanged). `#fu = t-1`
  (signature (1,t−1)). These are provenance asserts, not outcome
  asserts: `cert` itself is reported, never asserted.
- `cert=1` full ⇒ δ = 0, field unconditional (class + units).
  `cert=1` quotient ⇒ class half of δ = 0 only; unit half still
  owed (`grh_removal_plan.md` §4); label must say so.
  `cert≠1` or missing RESULT ⇒ no upgrade, GRH label stands.
- Stage line prints before certify starts, so an expiry log still
  contains bnfinit time + clgp/fu/reg — the C13 logs' failure mode
  (clgp/start only, no stage evidence) is not repeated for the
  bnfinit stage. Certify-internal stage evidence needs `diag` mode.
- `version()` in the START line records the binary that actually
  ran (2.15.4 vs Sage-env 2.17.4 discrepancy on record).

## 2. Ladder invocation (serialised, caps pre-registered)

Toy/syntax calibration FIRST (definitions-load + end-to-end RESULT
path, exp=0 so no clgp assert): `T=3 MODE=full`, cap 60s. Only
then the ladder, ascending log10|d_K| so each result calibrates
the next cap. Full first; quotient only in a separate capped slot
after a full expiry. Expiry = record and move up, never extend
silently; a field expiring at cap stays GRH-labelled pending a
Jason-level machine commitment (C13 precedent).

| order | field | log10\|d_K\| | slack | full cap | quotient cap (if full expires) |
|---|---|---|---|---|---|
| 0 (toy) | t3 | — | — | 60s | — |
| 1 | t6 | 15.9 | **0** | 600s | 600s |
| 2 | t8 | 25.9 | 2 | 600s | 600s |
| 3 | t9 | 30.7 | 2 | 1800s | 1800s |
| 4 | t10 | 35.5 | 5 | 1800s | 1800s |
| 5 | t11 | 40.4 | 4 | 3600s | 3600s |
| 6 | t12 | 45.5 | 2 | 3600s | 3600s |

t6 first is load-bearing, not just cheapest: slack 0 needs δ = 0
exactly, and t6 is smaller than certified C7 (15.9 < 21.3).

Shell shape per rung (main agent, pre-flight free memory +
`PATH=$HOME/miniforge3/envs/sage/bin:$PATH` first):

```sh
cd ~/workspace/goormaghtigh-lean
T=6 MODE=full timeout 600 gp -q drafts/certify_one.gp \
  > drafts/pari_20261219_t6_certify_full1.log 2>&1; echo EXIT:$?
grep -E "START|stage|RESULT" drafts/pari_20261219_t6_certify_full1.log
```

Log naming: `pari_<date>_t<T>_certify_<mode><attempt>.log`;
attempt counter increments, never overwrite an expiry log.
Same-turn STATUS/OBLIGATIONS update per RESULT; GRH labels
shrink field-by-field, never wholesale.

## 3. C13 diagnostic (before any C13/C19 rerun)

Purpose: which stage eats the hour — generation check or
unit-index saturation? Quotient expiring too suggests generation
check, but that is inference, not evidence. Run:
`T=13 MODE=diag`, cap 600s, log
`pari_<date>_c13_certify_diag1.log`. `diag` = full certify with
`default(debug,1)`; if that produces no stage output in 600s,
record that fact (it is itself the evidence that a longer blind
run buys nothing observable) and stop — do not escalate debug
levels or caps without reporting. Same shape for C19
(`T=19 MODE=diag`, cap 600s) only after C13 diagnostic is read;
C19 quotient attempt only if diagnostic says what the hour buys.
Any run beyond these caps is a Jason decision with diagnostic
in hand. Note: script's clgp assert expects order 1 at t13/t19,
matching Selmer logs — an ABORT there is a finding, not a bug
to patch around silently.

## 4. Acceptance checklist per rung

1. Log has START (t, mode, gp version), stage line, RESULT line;
   EXIT recorded. Missing RESULT = failure regardless of EXIT.
2. clgp/`#fu` matched exporter values (no ABORT).
3. Reading applied exactly as §1 notes: full=1 ⇒ unconditional;
   quotient=1 ⇒ class-half only, §4 unit debt named; else
   GRH label unchanged.
4. δ-vs-slack stated for the field (t6 needs δ=0; others per
   table) and route named (rank-bound slack absorption does not
   automatically give σ-route cond1 safety).
5. STATUS/OBLIGATIONS updated same turn; iso-row debts
   (C19 1, t16 2, t17 2) untouched by certify outcomes.

## Friction footer

- Trouble: ladder existed as prose in `grh_removal_plan.md` §3
  with no runnable script, so each rung risked a fresh hand-copy
  (the per-t exporter drift pattern); C13 expiry logs carry no
  stage/version evidence, making rerun decisions blind; GP
  multi-line-def parse failure and exit-0-on-syntax-error have
  both bitten this session.
- Rule: certify briefs ship one env-parametrised script (never
  per-field copies), one-line top-level defs, START/stage/RESULT
  lines with gp version, provenance asserts before the expensive
  call, outcome reported never asserted, caps + log names
  pre-registered in the same file as the script; toy rung first
  to prove the RESULT path before any capped slot is spent.
- Expected effect: ladder runs are copy-paste for the main slot,
  every expiry log is self-describing, and no second blind
  3600s expiry gets scheduled.
