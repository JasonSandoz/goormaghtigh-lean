# t3 G2 Selmer dispatch card (2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author.
H2 open; t3 not closed. Route: genus 2, rank 1 expected, NOT
Exact-3 (threshold 0, expected kerDim=1, slack=-1, no cond2/halving).

## Probe result adjudicated (GHA run 50848709075)

`RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1 fu_count=2
n2=1 n3=2 n23=2 gp=[2,17,3]`, EXIT:0.

- disc=89424=2^4*3^5*23, exactly 16x below the card's expected
  1430784=2^8*3^5*23. S-prime set unchanged {2,3,23}; clgp=1,
  fu=2, n2=1 all as gated. Reading: expected value was polynomial
  discriminant, probe prints nf.disc (field discriminant), index 4
  (16=4^2). Record this correction in the G2 log header; do not
  rerun probe, do not quote disc_ok=0 as a field surprise.
- Dec counts fix G2 dimensions with no guessing:
  amb = 3+n2+n3+n23 = 8; targets=[2,n3-1,n23-1]=[2,1,1];
  norm rows 4 + local rows (2+1+1)=4 => M is 8x8 square.

## Build + dispatch (main only)

1. Generate exporter (light python, local):
   `python3 drafts/make_exporter.py 3 8 '[2,3,23]' '[2,1,1]' '[[-1,2,5],[-1,3],[5,23]]' drafts/t3_selmer_fast.gp`
   Definitions-load toy check before dispatch (GP exits 0 on syntax
   error; missing RESULT = failure). Do not hand-patch generated .gp;
   expected kerDim is a report, never an assert.
2. Commit exporter (Jason approval covers GHA dispatch chain), push
   R1.H2 branch only.
3. Dispatch parallel-safe heavy-slot:
   kind=gp, target=drafts/t3_selmer_fast.gp,
   inner_timeout_seconds=900, timeout_minutes=30.
   Runner GP is apt version, not Sage-env 2.17.4; version in log,
   provenance rides every quoted number.

## Acceptance (pre-registered)

- PASS: RESULT present, kerDim=1, kerEqD0=1, Md0ok=1, isoUsed=0
  (else quote kerDimUpper=kerDim+isoUsed), gate
  FAIL_ker_above_threshold EXPECTED (threshold 0). Proceed to
  schema-v2 re-export + verifier `--allow-over-threshold
  --require-no-omitted --expect-t 3 --expect-primes 2,3,23`
  (no --canonical; non-canonical by design), certify in-export
  certifyMode=2/certifyResult=1 from toy2 log before any
  unconditional wording.
- kerDim=0: bug (d0 nonzero in ker), stop, diagnose exporter.
- kerDim>=2: rank could be 2=genus, Chabauty dies; stop, re-scope,
  do not staff Coleman p13.
- Missing RESULT / syntax error / EXIT:124 at cap900: record,
  never extend cap in-slot; fix script, redispatch as new slot.
- Acceptance bundle = RESULT + JSON export + verifier, same slot
  where applicable; RESULT alone is not done.

## After G2

G3 rank=1 (jac-order table reconciliation first, D0 nontorsion,
labelled B3), then G4 Sage p13 Coleman probe caps 300/900, gate=
alpha0-unit or c_e Newton polygon (never j0), then 16-disk
production cap1800. Closure needs rank + Coleman together.

## Friction footer

- Trouble: probe disc_ok=0 looked like a gate failure but was a
  poly-vs-field discriminant naming slip (factor 16=index^2), while
  every load-bearing count (S, clgp, fu, n2) matched. Rule: probe
  cards name disc kind (nf.disc vs poldisc) and expected index
  before dispatch; adjudicate factor discrepancies arithmetically
  in the same sheet that quotes them.
- Trouble: t3 sat unrun two days behind a local memory gate that
  GHA dispatch removed. Rule: slot cards name venue+gate; local
  MemAvailable never blocks a GHA-dispatchable slot.
