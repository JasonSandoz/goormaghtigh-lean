# Branch A t10 (s=2) then t9 (s=4) Selmer JSON export + verifier queue

Date: 2026-12-20 (H2 swarm14 10/10). Disjoint scope: this file
only. No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted. Executor: **main agent only**, one
heavy CAS job at a time. This sheet queues; it does not run.
Order and caps per `drafts/branchA_cond2_rollout.md` §1/§4 and
`drafts/branchA_cond2_queue.md` Slot E (t10 → t9 → t11);
constants from `drafts/branchA_t10_t11_export.md` §1 (t10) and
`drafts/branchA_t6_t9_export.md` §3 (t9), not re-derived.

## 0. State and labels (checked in drafts/, 2026-12-20)

No `drafts/t9_selmer_fast_v*.json` or `drafts/t10_selmer_fast_v*.json`
exists; the landed scripts have RESULT lines only, no JSON tail.
These are therefore **first** schema-v2/full-basis exports, named
`_v3` to match the full-basis generation of t4/t5/t6/t8 v3
(sigma on full kernel basis, s=kerDim) — do not create a `_v2`
(<d0>-only sigma shape, cond1 vacuous) for either curve.

Landed values the exports must reproduce:

    t10 RESULT rank=37 kerDim=2 sigma_rank=21/21 cond1=1 g0ok=1
        isoUsed=0 depUsed=0 GRH=1 clgp=[1, [], []]
        (drafts/pari_20261219_t10_selmer_fast1.log)
    t9  RESULT rank=28 kerDim=4 sigma_rank=19/19 cond1=1 g0ok=1
        isoUsed=0 depUsed=0 GRH=1 clgp=[2, [2], [...]]
        (drafts/pari_20261219_t9_selmer_fast2.log)

**Both curves are GRH-CONDITIONAL, in every claim, same sentence.**
t10 clgp trivial is GRH (`bnfinit` uncertified; certify log
`drafts/pari_20261219_t10_certify.log` has START + `clgp 1 fu 9`
only, no result — t9–t12 full certify EXIT:124 @900s per
status_2217). t9 clgp order 2 is GRH, and its full certify,
quotient (`drafts/pari_20261219_t9_quotient.log`, START +
`clgp 2` only) and diag certify all expired EXIT:124 — no rerun,
no cap extension in this queue (Jason machine-commitment
decision; GRH removal goes via δ≤slack, not bigger certify).
Consequences, non-negotiable:

- Generate with certify **mode 0** (default): no
  `--certify-mode 1|2`, no `--certify-result/--certify-log`
  (there is no certify result to merge; a result without a log
  pointer is refused by the generator, and inventing one is a
  hand-upgrade). Never in-script certify (a hang loses the export).
- Verify **without `--canonical`**: canonical requires
  certifyMode=2/certifyResult=1 and would fail both exports by
  construction. Use `--require-no-omitted` instead, which keeps
  `omittedModelBadPrimes=[]` an error (269 rule) without
  demanding certification. A PASS here is a GRH-conditional PASS;
  the verifier never upgrades it, and neither may any quote.
- Expected verifier warnings (record, do not suppress, not
  blockers): GRH-CONDITIONAL class/units warning, and the
  quadpair/divpoly square-in-extension exporter-asserted warning.

## 1. Light prep — generate both exporters (no CAS slot)

Refuse-to-overwrite first: if any of
`drafts/t10_selmer_fast_v3.{gp,json}`,
`drafts/t9_selmer_fast_v3.{gp,json}` already exists, stop and
reconcile — never regenerate over a landed export, and never
generate onto the landed `drafts/t{9,10}_selmer_fast.gp`
(provenance anchors). Generation is Python, may overlap another
curve's heavy slot; the runs in §2/§3 may not.

t10: amb=39, S=[2,3,3253,346501,17594986063,58665747109],
targets=[9,5,3,8,3,4] (check: 11+(6+4+9+4+5)=39 ✓),
threshold=7, slack expected 5, sigma localDim 21.

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 10 39 \
  '[2, 3, 3253, 346501, 17594986063, 58665747109]' \
  '[9, 5, 3, 8, 3, 4]' \
  '[[-1, 2, 5], [-1, 3], [2, 3253], [2, 346501], [3, 17594986063], [2, 58665747109]]' \
  drafts/t10_selmer_fast_v3.gp --schema2 --branch A --expected-ker 2
```

t9: amb=32, S=[2,3,71,131,9311,32939,548201],
targets=[8,1,3,5,3,1,3] (check: 10+(2+4+6+4+2+4)=32 ✓),
threshold=6, slack expected 2, sigma localDim 19. 3 is ramified
(dec (8,1),(9,1)), not an anchor: `minimalS` must export null.

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 9 32 \
  '[2, 3, 71, 131, 9311, 32939, 548201]' \
  '[8, 1, 3, 5, 3, 1, 3]' \
  '[[-1, 2, 5], [2, 3], [7, 71], [2, 131], [7, 9311], [2, 32939], [3, 548201]]' \
  drafts/t9_selmer_fast_v3.gp --schema2 --branch A --expected-ker 4
```

Generation failing on any schema-v2 precondition (square M,
`amb = t+1 + Σ_odd(targets+1)`, `targets[0]=t-1`) = stop and
diagnose; per rollout §1, port the JSON tail from
`c13_selmer_export.gp` by hand rather than forcing dimensions.
Never hand-patch a generated `.gp` (regeneration overwrites);
fix `make_exporter.py` instead.

Pre-run audits, both files, before either heavy slot:

```sh
# header regen command must match §1 verbatim; sigma line must read
# "Sigma wrt Bmat=full kernel basis (s=kerDim); cond1 canonical";
# JSON path must be the _v3 path; no certify flags anywhere
grep -nE 'make_exporter|full kernel basis|certifyMode|GRH-CONDITIONAL' \
  drafts/t10_selmer_fast_v3.gp drafts/t9_selmer_fast_v3.gp | head -n 30
# stale-constant audit: c7_selmer / CERTIFIED (not GRH-CONDITIONAL) /
# t8 primes 107,6357811,7446626992967 must not appear
grep -nE 'c7_selmer|107|6357811|7446626992967' \
  drafts/t10_selmer_fast_v3.gp drafts/t9_selmer_fast_v3.gp
sha256sum drafts/t10_selmer_fast_v3.gp drafts/t9_selmer_fast_v3.gp
```

Record both `.gp` sha256s. (The generated header's verify line
will suggest `--canonical`; ignore that line for these two
curves — §0 governs, `--require-no-omitted` is the command.
Do not edit the header to match; note the discrepancy in the
status fold-in instead.)

## 2. Slot 1 — t10 export (heavy, cap 1800s) + verifier (light)

Cap 1800s per rollout §1.4 — a hang-guard, not a prediction
(landed t10 stages were minutes-scale, v=2 local ~80s). Expiry
EXIT:124 = record stage reached + diagnose, never silently
extend, and do not start Slot 2 until the gp process is
confirmed gone. Log name is new; never overwrite
`pari_20261219_t10_selmer_fast1.log`.

```sh
cd ~/workspace/goormaghtigh-lean
{ echo "START t10 v3 GRH export cap1800 $(date -u +%FT%TZ)"; \
  sha256sum drafts/t10_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t10_selmer_v3.log
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t10_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t10_selmer_v3.log 2>&1; echo EXIT:$? \
  >> drafts/pari_20261220_t10_selmer_v3.log
grep -E 'RESULT|certifyMode|modelBadPrimes|minimalS|bnfsunit' \
  drafts/pari_20261220_t10_selmer_v3.log
{ sha256sum drafts/t10_selmer_fast_v3.gp drafts/t10_selmer_fast_v3.json; \
  python3 drafts/generic_selmer_verifier.py --require-no-omitted \
    --expect-t 10 \
    --expect-primes 2,3,3253,346501,17594986063,58665747109 \
    drafts/t10_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t10_v3_verify.log 2>&1
cat drafts/t10_v3_verify.log
```

Acceptance — all required before Slot 2 / any t10 halving:

1. `EXIT:0` **and** RESULT line present **and**
   `drafts/t10_selmer_fast_v3.json` present and nonempty
   (GP exits 0 on syntax error; EXIT:0 alone proves nothing).
2. RESULT exactly (token order as generated):
   `RESULT t10_selmer schemaVersion=2 rank=37 kerDim=2 threshold=7 slack=5 kerDimUpper=2 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0 sigma_rank=21/21 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t10_selmer_fast_v3.json`
   Any numeric mismatch vs the landed log = stop, diagnose,
   quote nothing new; never hand-edit JSON or generated `.gp`.
3. Log lines: `certifyMode=0 certifyResult=0 certFlag=GRH-CONDITIONAL …`,
   `modelBadPrimes=[2, 3253, 346501, 17594986063, 58665747109] omittedModelBadPrimes=[]`
   (3 is a pure anchor, not a disc prime; nonempty omitted =
   STOP, 269-style audit), `minimalS size=33 rank=31 kerDim=2`
   (drop-3 cross-check; differing ker = report both, never pick
   the smaller), spans 9/9, 5/5, 3/3, 8/8, 3/3, 4/4, and
   `bnfsunit res5 S-classgroup=[1, [], []]` — this printed line
   is the evidence behind the exported
   `fakeDim=selmerDim=kerDim=2, kerPsiDim=0` identity
   (Cl_S[2]=0, GRH-conditional, THEORY-BRIDGE-B2b); if it is
   absent or nontrivial, the identity is unbacked: STOP before
   quoting selmerDim/rankBound.
4. Verifier PASS (`VERIFY_EXIT:0`, 0 errors) with notes
   `certify flag: GRH-CONDITIONAL (mode=0, result=0)`,
   `t=10 ambientDim=39 rank(M)=37 kerDim=2 threshold=7`,
   `stollSigma sigmaCols=2 kerDim=2 s=2`. Warnings per §0 only;
   any other warning is named in the fold-in, not waved through.
5. JSON fields: `schemaVersion=2, t=10, branch="A", genus=9,
   degree=19, threshold=7, expectedKerDim=kerDim=fakeDim=2,
   kerPsiDim=0, selmerDim=2, rankBound=2, ambientDim=39,
   localRows=39, clgpOrder=1, clgpCyc=[], fuCount=9,
   isoUsed=depUsed=0, kerDimUpper=2, slack=5`,
   `provenance.certifyMode=0, certifyResult=0, certifyLog=null`,
   flags say GRH-CONDITIONAL, never CERTIFIED.
6. Record `.gp`+`.json` sha256s; from then on the JSON is the
   sole source of truth for t10 test elements/σ (halving echoes
   it verbatim, never re-selects).

Failure routing: if t10 acceptance fails, **halt before Slot 2**
and diagnose — a generator/template regression would hit t9
too. t9 may proceed past a t10 failure only if the cause is
proven t10-local and main records that finding.

## 3. Slot 2 — t9 export (heavy, cap 1800s) + verifier (light)

Same cap discipline as §2 (landed t9 v=2 local ~57s; 1800s is a
hang-guard). Never overwrite `pari_20261219_t9_selmer_fast2.log`.

```sh
cd ~/workspace/goormaghtigh-lean
{ echo "START t9 v3 GRH export cap1800 $(date -u +%FT%TZ)"; \
  sha256sum drafts/t9_selmer_fast_v3.gp; } \
  > drafts/pari_20261220_t9_selmer_v3.log
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t9_selmer_fast_v3.gp \
  >> drafts/pari_20261220_t9_selmer_v3.log 2>&1; echo EXIT:$? \
  >> drafts/pari_20261220_t9_selmer_v3.log
grep -E 'RESULT|certifyMode|modelBadPrimes|minimalS|bnfsunit' \
  drafts/pari_20261220_t9_selmer_v3.log
{ sha256sum drafts/t9_selmer_fast_v3.gp drafts/t9_selmer_fast_v3.json; \
  python3 drafts/generic_selmer_verifier.py --require-no-omitted \
    --expect-t 9 \
    --expect-primes 2,3,71,131,9311,32939,548201 \
    drafts/t9_selmer_fast_v3.json; echo VERIFY_EXIT:$?; } \
  > drafts/t9_v3_verify.log 2>&1
cat drafts/t9_v3_verify.log
```

Acceptance — all required before any t9 halving:

1. `EXIT:0` **and** RESULT line **and** JSON present/nonempty.
2. RESULT tokens: `RESULT t9_selmer schemaVersion=2 rank=28
   kerDim=4 threshold=6 slack=2 kerDimUpper=4
   gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
   certifyMode=0 certifyResult=0 sigma_rank=19/19 cond1=1
   g0ok=1 isoUsed=0 depUsed=0 clgp=[2, [2], […]]
   json=drafts/t9_selmer_fast_v3.json` — clgp generator matrix
   quoted from the log verbatim, not reconstructed here.
   Mismatch vs landed = stop/diagnose, quote nothing new.
3. Log lines: `certifyMode=0 … GRH-CONDITIONAL`,
   `omittedModelBadPrimes=[]` (modelBadPrimes ⊆ S, expected the
   disc primes within `[2,3,71,131,9311,32939,548201]`; 3 is
   ramified here so its presence in modelBadPrimes is correct,
   unlike t10 — nonempty omitted = STOP, 269 audit), **no**
   `minimalS size=` line and JSON `minimalS=null` (3 ramified,
   no anchor to drop; a minimalS object here is a bug),
   spans 8/8, 1/1, 3/3, 5/5, 3/3, 1/1, 3/3, and
   `bnfsunit res5 S-classgroup=[1, [], []]` as in the landed
   run. This line is load-bearing at t9: clgp order is 2, so
   `fakeDim=selmerDim=kerDim=4, kerPsiDim=0` rests entirely on
   Cl_S[2]=0 (S-primes kill the class) + B2b, GRH-conditional.
   If bnfsunit prints anything else, STOP: the exported
   identity is false as shaped, selmerDim/rankBound must not
   be quoted, and the fix is a hand-ported JSON tail with
   honest fake/kerPsi bookkeeping (rollout §1), never editing
   the JSON to fit the verifier.
4. Verifier PASS (`VERIFY_EXIT:0`, 0 errors), notes
   `certify flag: GRH-CONDITIONAL (mode=0, result=0)`,
   `t=9 ambientDim=32 rank(M)=28 kerDim=4 threshold=6`,
   `stollSigma sigmaCols=4 kerDim=4 s=4`; warnings per §0 only.
   Note the verifier checks the fake/selmer identity as
   exported, not Cl_S itself — gate 3 is the Cl_S check.
5. JSON fields: `schemaVersion=2, t=9, branch="A", genus=8,
   degree=17, threshold=6, expectedKerDim=kerDim=fakeDim=4,
   kerPsiDim=0, selmerDim=4, rankBound=4, ambientDim=32,
   localRows=32, clgpOrder=2, clgpCyc=[2], fuCount=8,
   isoUsed=depUsed=0, kerDimUpper=4, slack=2, minimalS=null`,
   provenance mode/result 0, certifyLog null, GRH-CONDITIONAL
   flags. `clgpOrder=2` must survive into the JSON — an export
   that hides it behind the fake=selmer identity is a FAIL of
   this queue even if the verifier passes.
6. Record sha256s; JSON becomes sole source of truth for t9
   test elements/σ.

## 4. Bookkeeping on completion (same turn, main agent)

- Update STATUS/OBLIGATIONS (plan/README/agents.md if materially
  affected) with both RESULT lines verbatim, sha256s (`.gp` +
  `.json`, both curves), verifier verdicts + warning counts,
  and the `--canonical`-header discrepancy note from §1.
- Labels, same sentence as any claim: "t10 Selmer
  GRH-conditional (certifyMode=0, certify expired/no result),
  kerDim=2 < threshold=7, slack 5, s=2 full-basis sigma,
  cond1=1, isoUsed=depUsed=0, verifier PASS
  (--require-no-omitted, not --canonical)" and "t9 Selmer
  GRH-conditional (certifyMode=0; full/quotient/diag certify
  EXIT:124), kerDim=4 < threshold=6, slack 2, s=4, cond1=1,
  clgp order 2 with Cl_S trivial (bnfsunit), isoUsed=depUsed=0,
  verifier PASS (--require-no-omitted)". Neither export closes
  its curve, Branch A, or H2: cond2 halving (rollout order,
  t10 N_start 140/150 then t9 130/140, disk y≡0 mod 4),
  Coleman true-annihilator, GRH removal, and Lean wiring remain.
- On any FAIL gate: quote nothing new; landed RESULT-line
  values stand unchanged with their GRH labels, record the
  failure mode in the status sheet, and do not rerun blind —
  a second attempt needs a named root cause. Cap extensions
  and certify reruns are Jason decisions, recorded, not defaults.
- Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: the generated exporter's own header will prescribe
  `--canonical` verification, which is exactly wrong for the
  two GRH curves at the head of the Branch A queue (canonical
  demands certifyMode=2/result=1); and at t9 the schema-v2
  identity fakeDim=selmerDim=kerDim is hardcoded by the
  generator while clgp order is 2, so a verifier PASS alone
  would silently bless an identity whose only evidence is one
  printed bnfsunit line in the CAS log.
- Guessed: nothing numeric — dims/targets/norm tests copied
  from the t10/t9 export sheets, expected RESULT/verify lines
  assembled from landed logs + t6/t8 v3 format and labelled
  expected, log dates assume a 2026-12-20 run (re-date the log
  filenames if run later, never reuse landed log names).
- Rule: queue sheets for GRH curves state the verifier command
  explicitly with `--require-no-omitted` and say why
  `--canonical` is forbidden, in the same breath as the GRH
  label; and wherever clgp is nontrivial, the bnfsunit
  S-classgroup line is promoted from log noise to a named
  acceptance gate, because fake=true is a claim about Cl_S,
  not about the matrix.
