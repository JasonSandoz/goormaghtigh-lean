# t8 exporter spec — schema-v2 JSON, unconditional (certify merge)

Date: 2026-12-19. H2 swarm8 5/10, disjoint scope: this file
only. No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted. Inputs: landed
`drafts/t8_selmer_fast.gp` + `drafts/pari_20261219_t8_selmer_fast1.log`
+ `drafts/pari_20261219_t8_certify.log`,
`drafts/make_exporter.py` header, `drafts/branchA_cond2_rollout.md`
§1, t4/t5 v2 precedent (`drafts/t{4,5}_selmer_fast_v2.json`,
verifier PASS, CERTIFIED mode=2).

## 0. Gap this closes

t8 is computed but not exported: `t8_selmer_fast.gp` is the
template `make_exporter.py` parametrises, yet it has no JSON
tail (no `writefile`); it prints M/ker/RESULT only, with
`GRH=1` hardcoded ("certify skipped") even though certify
passed separately. No `drafts/t8_selmer*.json` exists. Halving /
cond2 / Lean instantiation must consume a verifier-PASS JSON,
never the log (rollout §1: test elements/σ echoed verbatim,
never re-selected). This spec is the one CAS slot that produces
that JSON with the unconditional label carried truthfully.

Landed facts the export must reproduce (not re-derive):

    RESULT t8_selmer rank=25 kerDim=3 sigma_rank=17/17 cond1=1
      g0ok=1 isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]
    certify log: clgp 1, fu 7, certify 1, RESULT t8 certify done
    threshold t-3 = 5, slack = 5-3 = 2, kerDimUpper = 3+0 = 3

`GRH=1` in the landed RESULT is the in-script label only; the
export supersedes it via the certify merge (§2), it does not
contradict it. t8 is the clean Branch A pilot: isoUsed=0 and
depUsed=0 (no reserve/iso rows — unlike t6 depUsed=1, t16/t17
isoUsed=2), so no kerDimUpper caveat beyond the formula.

## 1. Pinned inputs (extracted from landed script/log)

    t=8, branch=A, genus=7, degree=15
    g = x^15 + 4*sum(i=0,14,x^i)
    Sfin = [2, 3, 107, 6357811, 7446626992967]
    targets = [7, 5, 3, 3, 4]        (local rows 22)
    norm tests = [[-1,2,5], [-1,3], [2,107], [2,6357811],
                  [5,7446626992967]]
    amb = 28  (= t+1 + sum_odd(targets+1) = 9+6+4+4+5)
    M 28x28 = 6 norm rows (sign + 5 places) + 22 local rows
    disc = -82998631300132522071801856, index = 128, sign [1,7]
    dec types: 2:[[15,1]]  3:[[1,1],[1,2]x3,[1,4]x2]
               107:[[2,1],[1,1],[1,1],[1,11]]
               6357811:[[2,1],[1,1],[1,4],[1,8]]
               7446626992967:[[1,1],[2,1],[1,1],[1,2],[1,9]]
    |S_K| = 20, fu = 7, clgp = [1, [], []], bnfsunit S-class [1,[],[]]
    beta spans 7/5/3/3/4, fast coord dims [17,12,8,8,10]
    d0 = [0,1,1,0,1,0,...,0] (28 entries), Md0 = 0

Norm-test audit (light, this draft): odd entries are
{nonsquare, p} pairs — kronecker(-1,3)=-1, (2/107)=(2/6357811)=-1
(both ≡3 mod 8), (5/7446626992967)=-1 with 5 the least
nonsquare there. No t15-style wrong-nonsquare debt at t8; the
sets are copied verbatim from template line 696 regardless —
do not "normalise" [-1,3] to [2,3] (regeneration anchor).

modelBadPrimes expectation: factor(|poldisc(g)|) primes =
{2,107,6357811,7446626992967} (disc primes; index 128 adds no
new prime), all in Sfin, so omittedModelBadPrimes = [] and
3 is a pure anchor prime (unramified, minimal-S drop). Any
nonempty omitted list in the export = STOP, audit before
quoting (C13 [269] lesson); do not patch the JSON by hand.

## 2. Generation (light; main agent, before CAS slot)

Refuse to overwrite: if `drafts/t8_selmer_fast_v2.gp` or
`drafts/t8_selmer_fast_v2.json` already exists, stop and
reconcile — never regenerate over a landed export. Never
generate onto `drafts/t8_selmer_fast.gp` itself: it is the
template and the landed-run script; overwriting it destroys
both provenance anchors.

    cd ~/workspace/goormaghtigh-lean
    python3 drafts/make_exporter.py 8 28 \
      '[2,3,107,6357811,7446626992967]' '[7,5,3,3,4]' \
      '[[-1,2,5],[-1,3],[2,107],[2,6357811],[5,7446626992967]]' \
      drafts/t8_selmer_fast_v2.gp \
      --schema2 --branch A --expected-ker 3 \
      --certify-mode 2 --certify-result 1 \
      --certify-log drafts/pari_20261219_t8_certify.log

Certify semantics: mode 2 + result 1 + log pointer =
CERTIFIED (full bnfcertify, class+units), flags built in GP
from that result; result without log pointer is refused by
the generator (no hand-upgrade). Do NOT use in-script certify
(mode 2 without --certify-result): certify already passed,
and a hang in the tail would lose the export. Provenance
caveat, stated once: the certify log is old-format (no
mode/full token; "certify 1" only) — the full-mode reading
rests on status_2150/rollout record, not the log alone. If an
auditor rejects that, the fix is a fresh capped
`certify_one.gp` MODE=full rerun (seconds at t8) and
regeneration pointing at the new log — never editing flags.

Pre-CAS checks on the generated file (all light):
- sha256 recorded; header regen command matches §2 verbatim.
- Stale-constant grep: no `c7_selmer`, no `GRH=1` RESULT token,
  Sfin/targets/norm-tests as §1, coeffrow degree 15,
  pi2 = x^8/2 at gens[9], idealstar exponent 31, cyc length 16.
  (28/17/22 are correct t8 values here, not stale C7/t8
  leftovers — the audit is for wrong-curve constants.)
- Definitions-load parse check (strip main();/quit;, load,
  expect clean) if the slot allows; GP exits 0 on syntax
  error, so missing RESULT is the failure signal either way.

## 3. CAS run (main agent only, serialized, one heavy job)

    PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 900 \
      gp -q drafts/t8_selmer_fast_v2.gp \
      > drafts/pari_20261219_t8_selmer_v2.log 2>&1; echo EXIT:$?
    sha256sum drafts/t8_selmer_fast_v2.gp \
              drafts/t8_selmer_fast_v2.json
    python3 drafts/generic_selmer_verifier.py --canonical \
      --expect-t 8 \
      --expect-primes 2,3,107,6357811,7446626992967 \
      drafts/t8_selmer_fast_v2.json \
      > drafts/t8_v2_verify.log 2>&1; echo VERIFY_EXIT:$?

Cap 900s is a hang-guard, not a prediction (landed run stages
totalled well under a minute; fast places ~2.8s, v=2 local
~26.5s). Expiry = record stage reached + diagnose, never
silently extend; longer caps are a Jason decision. Log name
is `_v2`, distinct from landed `_fast1` — never overwrite the
landed log. `--canonical` is required, not optional: it
enforces threshold=t-3, expectedKerDim=kerDim,
certifyMode=2/certifyResult=1, omittedModelBadPrimes=[] —
exactly the unconditional claim. A PASS only without
--canonical is a FAIL of this spec, labelled as such.

## 4. Acceptance (all required; any miss = stop, no halving)

1. EXIT:0 AND RESULT line present AND JSON present.
2. RESULT reproduces landed values: rank=25, kerDim=3,
   sigma_rank=17/17, cond1=1, g0ok=1, isoUsed=0, depUsed=0,
   clgp=[1,[],[]]; certify tokens show mode=2 result=1
   (exact token spelling as generated — quote verbatim).
   Basis/witness drift vs landed run is acceptable ONLY if
   every value above matches; the JSON then becomes sole
   source of truth for testCoeffs/testLabels/σ (rollout §1.3).
3. Verifier --canonical PASS (VERIFY_EXIT:0). Quadpair-witness
   warnings are expected (v=2/v=3 quad pairs in landed log)
   and do not block: square-in-extension cert is
   exporter-asserted, shape+norm-square verifier-recomputed —
   quote the warning count, never suppress it.
4. JSON fields: schemaVersion=2, t=8, branch="A", genus=7,
   degree=15, threshold=5, expectedKerDim=kerDim=fakeDim=3,
   kerPsiDim=0, selmerDim=3, rankBound=3, ambientDim=28,
   localRows=22, descentPrimes as §1, omittedModelBadPrimes=[],
   betaSpanDims {2:7,3:5,107:3,6357811:3,7446626992967:4},
   isoUsed=depUsed=0, kerDimUpper=3, slack=2, Md0ok true,
   provenance.certifyMode=2, certifyResult=1,
   certifyLog=drafts/pari_20261219_t8_certify.log, flags say
   CERTIFIED (full, external log) and never GRH-CONDITIONAL.
5. minimalS block present with computed ker exported
   (drop-3 cross-check; expected ker 3 — if it differs,
   report both, do not average or pick the smaller).
6. Bookkeeping same turn: STATUS/OBLIGATIONS updated with
   RESULT verbatim + sha256s + verifier verdict; label
   everywhere "t8 Selmer unconditional (bnfcertify=1),
   kerDim=3 < threshold=5" — rankBound=3 still carries
   THEORY-BRIDGE-B3 and pairing rows B2a; "unconditional"
   means no GRH, not no theory bridges. Nothing committed
   without Jason approval.

Failure routing: kerDim != 3 or cond1 != 1 on rerun = exporter
regression (template changed since landed run) — diff
generated vs landed script stages, do not re-quote landed
values as if exported. Verifier FAIL on omitted primes =
§1 STOP. Certify-flag mismatch = §2 provenance caveat path.

## 5. What this unlocks / does not

Unlocks: t8 cond2 halving slot (rollout order: JSON → verifier
→ calibration → halving; t8 s=kerDim=3, disk X_A y≡0 mod 4,
never inherit Branch B y≡4 mod 8) and Coleman t8 p=3 Stage-1
export provenance (`coleman_t8_export_fix.py` already assumes
kerDim=3/threshold=5/unconditional — this JSON is its missing
pointer target). Does not close t8, Branch A, or H2: cond2
halving / true-annihilator promotion and Lean wiring remain.

## Friction footer

- Slowed by: t8's three labels for one fact (landed GRH=1,
  certify log "certify 1", rollout CERTIFIED merge) had to be
  reconciled before the spec could state the claim once;
  certify log lacks a mode token.
- Guessed: nothing numeric — every constant extracted from
  landed script/log or recomputed light (amb accounting,
  least nonsquares); rerun basis identity explicitly not
  assumed, only value identity required.
- Rule that would help: certify logs must carry mode=full/
  quotient in the RESULT line (certify_one.gp already does);
  old-format logs get a same-day capped rerun when first
  merged into an export, so provenance never rests on a
  status sheet.
