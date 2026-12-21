# small-t t3 G1 probe — exact script spec (cap 300, 2026-12-21)

Scope: this file only. No Lean/git/heavy CAS/commit run by author.
Source: `drafts/smallt_t3_exact.md` §1–§2 step 1 (routing/acceptance),
exact command `drafts/t3_next_exact.md` §1 (verbatim below — one
source, do not fork the script). Design `t3_small_curve_pipeline.md`
G1. H2 open; this probe closes nothing by itself.

## 0. Artefact existence at writing (ls-verified 2026-12-21)

- PRESENT: t3 certify DONE, do not rerun —
  `drafts/pari_20261219_t3_certify_toy2.log`:
  `RESULT t3_certify mode=full cert=1 clgp=1 fu=2 total_ms=24`
  (gp [2,17,4]). Cite toy2, never toy1 (no RESULT).
- ABSENT: field-probe log (next artefact must be it, not a sheet),
  Selmer exporter/JSON/verifier, Coleman logs/script.
- Launch gate (Jason defaults 2026-12-21, B+D): main-held, one heavy
  CAS at a time, MemAvailable ≥1024 MiB + SwapFree ≥512 MiB logged at
  launch minute. Cap frozen 300s; expiry = record, never extend.

## 1. Exact command (main only, verbatim from t3_next_exact.md §1)

Top-level GP statements only (multi-line-def trap), `quit;` last,
RESULT required — missing RESULT = failure even on EXIT:0 (GP can
exit 0 on syntax error).

```bash
cd ~/workspace/goormaghtigh-lean
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 300 gp -q \
  > drafts/pari_20261219_t3_field_probe1.log 2>&1 <<'GP'; echo EXIT:$?
default(parisize,2000000000);
print("START t3_field_probe gp=",version());
g=x^5+4*sum(i=0,4,x^i);
nf=nfinit(g);
print("disc=",nf.disc," zk=",nf.zk);
for(i=1,3,my(p=[2,3,23][i],dec=idealprimedec(nf,p));print("dec p=",p," n=",#dec," ef=",vector(#dec,j,[dec[j].e,dec[j].f])));
bnf=bnfinit(g,1);
print("clgp=",bnf.clgp," fu=",bnf.fu);
print("RESULT t3_field_probe disc=",nf.disc);
quit;
GP
grep -E 'START|disc=|dec |clgp=|RESULT' \
  drafts/pari_20261219_t3_field_probe1.log
```

Notes: `g=x^5+4(x^4+x^3+x^2+x+1)` is the t=3 field polynomial
(degree 2t−1=5); `bnfinit(g,1)` re-run before importing units
(certify covers class/unit side, basis/unit identity is what this
probe owes). Record gp version from START line in any citation;
tool/version/GRH flag ride every number (bnfinit default is
GRH-rigorous until certify — certify=1 already in toy2 log, merged
in-export only at schema-v2 step, not here).

## 2. Acceptance (all required before G2 Selmer)

1. RESULT present + EXIT:0.
2. `disc=1430784` = 2⁸·3⁵·23 exactly.
3. `zk` matches {1,z,z²,z³/2,z⁴/2} up to basis change.
4. clgp order 1; fu count 2, units matching u1=−3−z,
   u2=(−2−4z−4z²−z³)/2 up to *recorded* unit equivalence
   (write the equivalence down; do not eyeball).
5. dec counts printed for p=2,3,23 with [e,f] lists; **n2=1**
   (one prime above 2) — G2 template amb=3+n2+n3+n23 equals
   4+n3+n23 iff n2=1. Record n3,n23 verbatim for G2
   targets=[2,n3−1,n23−1]; amb/targets come ONLY from this log.

## 3. Kill / expiry routing

- hK>1, disc or basis mismatch, or n2≠1 → stop; re-examine Selmer
  ambient + rank-1 claim; do NOT run make_exporter on guessed
  amb/targets.
- EXIT:124 at cap300 → record as finding (deg-5 expiry vs certify
  24ms / t4 41ms / t5 151ms); do not extend cap in-slot, do not
  rerun without a changed hypothesis.
- Missing RESULT with EXIT:0 → failure; check log for GP parse
  error, fix script spec here first, then rerun probe only.
- PASS → next artefact is G2 fast Selmer (cap900, smallt_t3_exact
  §2 step 2); expected `FAIL_ker_above_threshold`, kerDim=1,
  slack=−1 is pre-registered, not a bug. No Exact-3/Stoll at t3.

## 4. Docs on landing

Same turn as RESULT: fold probe outcome into live status sheet
(one live sheet, supersede in place), STATUS/plan/OBLIGATIONS if
material. Quote disc/clgp/fu/dec with log path + gp version.

## Friction footer

- Trouble: probe command lived in a 2026-12-19 queue sheet while
  routing moved to smallt_t3_exact.md — two places to check before
  a 300s job. Rule: exact-command sheets quote the command verbatim
  with its single source named, and open with dated artefact
  existence + launch gate; next artefact after this sheet must be
  the probe log. Expected effect: main launches from one file,
  no sheet-stacking. Measure: probe log exists before any further
  t3 sheet is written.
