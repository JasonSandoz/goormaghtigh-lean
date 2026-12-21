# t10 export prep audit — branchA_t9t10_export_queue.md §0–§2 vs code

Date: 2026-12-20 (H2 swarm15 9/10). Scope: t10 only, this file
only. No Lean, no git, no heavy CAS, no exporter/verifier run on
t10, no files generated; nothing committed/pushed/submitted.
Sources read: `drafts/branchA_t9t10_export_queue.md`,
`drafts/make_exporter.py`, `drafts/generic_selmer_verifier.py`,
`drafts/branchA_t10_t11_export.md` §1,
`drafts/pari_20261219_t10_selmer_fast1.log`,
`drafts/pari_20261219_t10_certify.log`, landed
`drafts/t10_selmer_fast.gp`, t8 v3 header/verify log as format
witness.

## Verdict: GO, exactly as queued, with 3 pre-registered notes

No flag, constant, command, or acceptance-token change is needed.
The three notes in §4 below (expected warning count, generated
header run-line, stale-grep false positives) must be recorded by
the executor so they are not misread as failures or followed
instead of the queue. They do not block generation or the slot.

## 1. make_exporter command (§1 of queue) — correct

    python3 drafts/make_exporter.py 10 39 \
      '[2, 3, 3253, 346501, 17594986063, 58665747109]' \
      '[9, 5, 3, 8, 3, 4]' \
      '[[-1, 2, 5], [-1, 3], [2, 3253], [2, 346501], [3, 17594986063], [2, 58665747109]]' \
      drafts/t10_selmer_fast_v3.gp --schema2 --branch A --expected-ker 2

- Positional order `t amb Sjson targetsjson normtestjson out`
  and option names `--schema2/--branch/--expected-ker` match
  `make_exporter.py` header + parser exactly; unknown/incomplete
  options exit 2 there, so a typo would fail in Python, not CAS.
- Schema-v2 preconditions in code all hold: S sorted, S[0]=2;
  targets[0]=9=t−1; rows = normrows 7 + local Σtargets 32 = 39
  = amb (square M); amb = t+1+Σ_{v≠2}(targets+1)
  = 11+(6+4+9+4+5) = 39. (Queue's shorthand
  `Σ_odd(targets+1)` means odd places v≠2, i.e. targets[1:];
  the numeric check printed in the queue is the right one.)
- Constants match `branchA_t10_t11_export.md` §1 and the landed
  script/log: S, targets 9/5/3/8/3/4, norm tests verbatim
  (landed `t10_selmer_fast.gp` normTest line, incl. v=17594986063
  test {3,p} because 2 is a square there), threshold 7=t−3,
  genus 9, degree 19, fu 9, sigma localDim 21=deg+2.
- No certify flags = certify mode 0 / result 0 / certifyLog null
  by parser default; `--certify-result` without `--certify-log`
  is refused in code, and neither is present. Correct for t10:
  certify log has START + `clgp 1 fu 9` only, no result to merge.
- `--expected-ker 2` is exported, never asserted in GP; the
  verifier checks kerDim=expectedKerDim always-on (not only
  under `--canonical`), so a ker≠2 export fails verification
  loudly while still existing for diagnosis. Intended.
- Output path `drafts/t10_selmer_fast_v3.gp` ⇒ JSON path derived
  by `.gp`→`.json` substitution = `drafts/t10_selmer_fast_v3.json`,
  as queued. Both absent at audit time, as are the queued log
  names `pari_20261220_t10_selmer_v3.log` / `t10_v3_verify.log`;
  refuse-to-overwrite precondition currently satisfied (executor
  re-checks at run time; dates in log names assume 2026-12-20).
- Generated header regen line will match this command modulo
  its two-line `\\`-continuation split (t8 v3 header is the
  witness); "verbatim" in the queue means token-for-token, not
  one physical line. Sigma header line
  `Sigma wrt Bmat=full kernel basis (s=kerDim); cond1 canonical.`
  is emitted verbatim by the generator.

## 2. Verifier command (§2 of queue) — correct

    python3 drafts/generic_selmer_verifier.py --require-no-omitted \
      --expect-t 10 \
      --expect-primes 2,3,3253,346501,17594986063,58665747109 \
      drafts/t10_selmer_fast_v3.json

- All three flags exist in the verifier's `main()` parser
  (`--require-no-omitted` is implemented but missing from its
  usage docstring — queue is right, docstring is stale; do not
  "fix" the command to match the docstring).
- `--canonical` correctly absent: it errors unless
  certifyMode=2 and certifyResult=1, impossible for this
  GRH export by construction. `--require-no-omitted` makes
  nonempty omittedModelBadPrimes an error (else warning),
  preserving the 269 rule without demanding certification.
  `--allow-over-threshold` correctly absent (ker 2 ≤ 7).
- `--expect-primes` list = S in order, comma-joined, no spaces:
  parser splits on commas and compares list equality. Correct.
- Expected notes match verifier format strings:
  `certify flag: GRH-CONDITIONAL (mode=0, result=0)`,
  `t=10 ambientDim=39 rank(M)=37 kerDim=2 threshold=7`,
  `stollSigma sigmaCols=2 kerDim=2 s=2` (sigma note is emitted
  before the s=kerDim check; stale t6/t8 v3 verify logs predate
  the note, its absence there is not a counter-witness).
  A fourth note, `witness families: ...`, will also appear
  (landed spans suggest point=22, quadpair=4, divpoly=6);
  queue does not pin it — record, don't gate on the split.

## 3. Acceptance tokens, JSON fields, GRH labels — correct

- Expected RESULT line token order/values match the generator's
  schema-v2 tail print exactly (schemaVersion, rank, kerDim,
  threshold, slack, kerDimUpper, gate, Md0ok, kerEqD0, certOk,
  certifyMode/Result, sigma_rank `/21`, cond1, g0ok, iso/dep,
  clgp, json path), with landed values rank=37 kerDim=2
  sigma 21/21 cond1=1 g0ok=1 isoUsed=depUsed=0
  clgp=[1, [], []] from `pari_20261219_t10_selmer_fast1.log`.
  New-but-deterministic tokens: threshold=7 slack=5
  kerDimUpper=2 gate=PASS_threshold (ker≤thr, iso=0 branch),
  Md0ok=1, kerEqD0=0 (kerDim=2≠1), certOk=1 (kernelCert
  identities), certifyMode=0 certifyResult=0. Note the landed
  `GRH=1` token is replaced by certifyMode/Result in v2 —
  queue already reflects this; do not expect `GRH=1`.
- `modelBadPrimes=[2, 3253, 346501, 17594986063, 58665747109]
  omittedModelBadPrimes=[]`: generator takes prime divisors of
  |poldisc(g)|; index 512 is a 2-power, so these are exactly the
  field-disc primes −2^18·3253·346501·17594986063·58665747109,
  3 absent (pure anchor, unramified). Correct.
- `minimalS size=33 rank=31 kerDim=2`: generator drops the six
  3-prime columns and norm_3 + five v=3 local rows (39−6=33)
  iff 3∈S and valuation(disc,3)=0 — both true at t10.
  kerDim=2 is the cross-check value, correctly gated as
  report-both-never-pick-smaller in the queue.
- `bnfsunit res5 S-classgroup=[1, [], []]` is printed by the
  template and present in the landed log; queue correctly
  promotes it to a gate for fakeDim=selmerDim=kerDim=2 /
  kerPsiDim=0 (hardcoded identity in the JSON tail, resting on
  Cl_S[2]=0 + B2b, GRH-conditional). Verifier only checks the
  identity as exported. Gate stands as written.
- JSON field list in queue §2.5 matches the schema-v2 tail
  field-for-field (incl. provenance.certifyLog=null, flags
  containing GRH-CONDITIONAL and no CERTIFIED outside it —
  verifier strips `GRH-CONDITIONAL` then rejects any residual
  `CERTIFIED`). GRH labelling in queue §0/§4 is exact:
  GRH-conditional in the same sentence as every claim,
  verifier PASS never upgrades, no certify rerun/cap extension.
- Slot discipline (1800s cap, new log name, EXIT:0 + RESULT +
  nonempty JSON, sha256s, halt-before-t9 on failure) is
  consistent with the generator/verifier behaviour audited
  here; nothing in code contradicts it.

## 4. Pre-registered notes (record, do not block, do not "fix" by editing generated files)

1. **Expected verifier warnings = 3, not 2.** Queue §0 lists
   GRH-CONDITIONAL and quadpair/divpoly exporter-asserted.
   A third will fire: `fieldDisc has a large cofactor not
   resolved against S by trial division...`. Verifier trial-
   divides fieldDisc only to 1e6, removing 2, 3253, 346501 and
   leaving 17594986063·58665747109, a composite cofactor not
   in S, which is exactly its warning condition (same warning
   in landed `t8_v3_verify.log`). It is benign here — ramified
   support is pinned by modelBadPrimes/omitted=[] and the CAS
   log — but under queue §2.4 ("warnings per §0 only") it must
   be named in the fold-in as pre-registered by this audit,
   not treated as a surprise or a failure. No other warning
   source applies (threshold=t−3, 3∈S, isoUsed=0,
   provenance.sha256 is a real sha256sum line).
2. **Generated header run-line is wrong for t10, twice.**
   Beyond the `--canonical` verify line the queue already
   flags, the header's Run line prescribes `timeout 900` and
   redirect to `drafts/pari_20261219_t10_selmer_fast1.log` —
   the landed provenance log. Queue §2 (1800s, new
   `pari_20261220_t10_selmer_v3.log`, append) governs; the
   header line must not be followed or edited, only noted.
3. **Stale-constant grep can false-positive.** `grep -E
   'c7_selmer|107|6357811|7446626992967'`: bare `107` matches
   any digit string containing it, and the word CERTIFIED
   legitimately appears in generated code (certFlag if-branch
   strings, template comments) even at mode 0. Judge hits by
   context: fail only on t8 primes as S/norm/gram constants,
   `c7_selmer` as script identity, or CERTIFIED in the printed
   `certFlag=` line / JSON provenance.flags. Also run the §1
   header grep per-file; `head -n 30` across both .gp files
   can truncate the second file's hits.

## Go / no-go

GO: main agent may generate `drafts/t10_selmer_fast_v3.gp`
with the §1 command verbatim (after the refuse-to-overwrite
re-check), run the §1 pre-run audits with note 3 applied, then
the §2 slot (1800s cap, new log) and verifier command verbatim,
accepting only on all §2 gates with warnings = the three in
note 1. NO-GO triggers remain exactly the queue's: any
precondition failure at generation, RESULT/JSON mismatch vs
landed values, nonempty omittedModelBadPrimes, missing/
nontrivial bnfsunit line, verifier errors, or any CERTIFIED
label in output flags. This audit authorizes nothing beyond
the queue: no t9 slot, no certify, no commit/push/submit
without Jason approval.

## Friction footer

- Trouble: queue §0's expected-warning list was assembled from
  the GRH + witness warnings and missed the fieldDisc-cofactor
  warning, which is deterministic given t10's disc and the
  verifier's 1e6 trial-division bound (visible in the t8 v3
  verify log all along); likewise the generated header's
  stale run-line (900s + landed log name) was only half-flagged
  in the queue (canonical line yes, run line no).
- Guessed: nothing numeric; witness-family split (22/4/6) is
  inferred from landed span lines and explicitly not gated.
  No t10 file was generated to test these readings — all
  conclusions are from code + landed logs, per scope.
- Rule: queue sheets pin the *full* expected warning set by
  checking each `rep.warn` site in the verifier against the
  curve's constants (disc size vs trial bound, witness
  families, certify mode), and flag every generated-header
  line that contradicts the queue (verify command, timeout,
  log name), not just the first one found.
