# Branch A t=6 schema-v2 exporter spec (exact make_exporter inputs)

Date: 2026-12-19 (H2 swarm8 4/10). Disjoint scope: this file only.
No Lean, no git, no heavy CAS by author; nothing
committed/pushed/submitted. Generator: `drafts/make_exporter.py`
(landed, schema-v2 mode + external certify merge + GP delimiter
audit + `factor(abs(poldisc(g)))` modelBad fix). Inputs extracted
verbatim from the landed `drafts/t6_selmer_fast.gp` constants and
its run log `drafts/pari_20261219_t6_selmer_fast2.log`, not
re-derived. This is the t6 instance of the rollout in
`drafts/branchA_cond2_rollout.md` §1 (JSON export slot → verifier
PASS → halving); t6 is a pilot curve (zero slack, unconditional).

## 1. Exact generation command

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/make_exporter.py 6 16 '[2, 3, 47, 8995391]' \
  '[5, 2, 2, 2]' '[[-1, 2, 5], [-1, 3], [5, 47], [11, 8995391]]' \
  drafts/t6_selmer_fast_v2.gp --schema2 --certify-mode 2 \
  --certify-result 1 \
  --certify-log drafts/pari_20261219_t6_certify.log \
  --branch A --expected-ker 3
```

Positional inputs, each pinned to its landed source:

| input | value | source in landed script/log |
|---|---|---|
| `t` | `6` | `g = x^11 + 4*sum(i=0,10,x^i)`, deg `2t-1=11`, genus 5 |
| `amb` | `16` | `gens = vector(16)`, `M = matrix(16,16)`; log `rest=9`, `\|SK\|=10` |
| `S` | `[2, 3, 47, 8995391]` | `Sfin = [2,3,47,8995391];` (also `P = 8995391`) |
| `targets` | `[5, 2, 2, 2]` | `targets = [5,2,2,2];` (log spans 5/5, 2/2, 2/2, 2/2) |
| norm tests | `[[-1,2,5],[-1,3],[5,47],[11,8995391]]` | `normTest = [[-1,2,5],[-1,3],[5,47],[11,8995391]][vi]` |
| `out` | `drafts/t6_selmer_fast_v2.gp` | new file; JSON lands at `drafts/t6_selmer_fast_v2.json` (`.gp`→`.json`). Do **not** overwrite the landed `t6_selmer_fast.gp` (no JSON tail, but it is the provenance record for the RESULT below) |

Schema-v2 preconditions the generator asserts in Python before
writing (all hold for t6, checked by hand here; generation
failing on any of them = stop and diagnose, never force dims):

- `S` sorted, `S[0]=2` ✓; `targets[0]=5=t-1` ✓
  (`betaSpanDims[2]`).
- Square `M`: rows = norm rows `1+4=5` + local rows
  `sum(targets)=11` = `16 = amb` ✓.
- Ambient formula `amb = t+1 + Σ_{odd v}(targets[v]+1)`
  `= 7 + 3+3+3 = 16` ✓.
- `--branch A` matches the rollout label (charset
  `[A-Za-z0-9_-]+`); `--expected-ker 3` is the landed
  `kerDim=3` (exported as `expectedKerDim`, never asserted in
  GP; verifier `--canonical` requires it to equal the recomputed
  `kerDim`).

Derived constants the generator bakes in (for the stale-constant
grep audit, §4): deg 11, `fu=t-1=5`, `pi2=x^6/2` at `gens[7]`
(1-based; ambient `a0..a15`), idealstar exponent `2*11+1=23`,
bid2 cyc length 12, threshold `t-3=3`, sigma dim `deg+2=13`,
`uD0 = 1/sum(i=0,10,x^i)`. These all match the landed script
(`gens[7] = Mod(x^6/2, g)`, `idealpow(nf, P2fast, 23)`,
`sigStageFast(gens, 16, 6, dec[1][1], 7, …)`), so the generated
file should differ from the landed one only in header, JSON tail,
certify fields, and removal of stale C7/t8 strings the landed
file still carries (its header says `c7_selmer_export.gp`,
`S_fin=[2,3,17,P]`, `a0..a17`, `x^13/2 not uniformiser`,
`norm rank expected 7` — all cosmetic, all parametrised away by
the generator; do not hand-patch either file).

## 2. Certify merge (external, mode 2)

t6 is unconditional: `drafts/pari_20261219_t6_certify.log` records
`clgp 1 fu 5`, `certify 1`, `RESULT t6 certify done` (full
`bnfcertify(bnf)=1`, class group + units; cf. `status_2150.md`).
Merge it, do not rerun it:

- `--certify-mode 2 --certify-result 1 --certify-log
  drafts/pari_20261219_t6_certify.log` embeds
  `provenance.certifyMode=2`, `certifyResult=1`,
  `certifyLog="drafts/pari_20261219_t6_certify.log"`, and GP
  builds the flag string from those values:
  `CERTIFIED (full bnfcertify external log
  drafts/pari_20261219_t6_certify.log; class+units)`.
- No `bnfcertify` call is emitted in the tail (external-result
  branch sets `cert_run=""`), so the export slot cannot hang on
  certify and cannot lose the JSON to a certify timeout. Never
  use in-script `--certify-mode 2` without `--certify-result` at
  t6 even though certify was <1s: the merged log is the
  provenance, and a rerun would silently replace it.
- Result-without-log is refused by the generator (no
  hand-upgrade); mode 2 + result 1 is the only combination that
  yields `CERTIFIED` (mode 0/1 + result 1 would read
  `CERTIFIED-QUOTIENT`, units uncertified — wrong for t6).
- Verifier `--canonical` requires exactly `certifyMode=2`,
  `certifyResult=1`, `expectedKerDim=kerDim`,
  `omittedModelBadPrimes=[]`. Expected `modelBadPrimes` from
  `factor(abs(poldisc(g)))`: disc(g) primes are `{2,3,47,8995391}`
  (= `S`, since `d_K=-2^10·3^9·47·8995391`, index 96), so
  `omittedModelBadPrimes=[]` is expected; if the export says
  otherwise, stop — that is a 269-style audit item, not a
  rounding difference. `minimalS` will be `null` (3 ramified,
  `disc % 3 == 0`, no unramified anchor) and the verifier
  accepts null exactly in that case.

## 3. depUsed=1 handling (flag, not blocker; not iso)

Landed RESULT (`pari_20261219_t6_selmer_fast2.log`):

```
RESULT t6_selmer rank=13 kerDim=3 sigma_rank=13/13 cond1=1 g0ok=1 isoUsed=0 depUsed=1 GRH=1 clgp=[1, [], []]
```

The `depUsed=1` is one reserve-fill row at v=3: after the point
family reached span 1/2 and quad/divpoly searches accepted 0,
`trueRowSearch` filled span 2/2 with witness
`[3, "quadpair", 2, 1, 1]` (d=2, a=b=1), logged as
`reserve fill (global dependent) … depUsed=1`. Handling rules:

- It is a **true local row** (exact quadpair square certificate,
  isotropy asserted in-script), merely dependent on the global
  row set (norm rows + rows already accepted at earlier places)
  rather than independent of it. It is **not** an iso-completion
  row: `isoUsed=0`, so no `ALGEBRAIC-B2a` downgrade, no
  `pairingPool`/`isoPoolLabels` fields, and
  `kerDimUpper = kerDim + isoUsed = 3`. Quote bare `kerDim=3`
  (= threshold `t-3=3`, slack 0, gate `PASS_threshold`); the
  depUsed row does not shrink the kernel below the true Selmer
  dim the way an iso row could, because the row is a genuine
  local condition — global dependence only means it adds no rank
  beyond rows already present.
- The exporter needs no special casing: `depUsed` is accumulated
  by the template (`depUsed += tr[5]`) and exported in JSON +
  RESULT. The verifier only checks `depUsed` is a nonneg int
  (no canonical gate on it), and cross-checks `isoUsed` against
  the iso-witness count (0 = 0 here). The quadpair witness
  exports with family `"quadpair"`, `d=2`, `a=[1,1]`, `b=[1,1]`
  if the search reproduces the same fill.
- Acceptance on rerun: `depUsed=1` expected. If the regenerated
  search instead reaches span 2/2 at v=3 with `depUsed=0` (or
  fills differently) while `kerDim=3, isoUsed=0, cond1=1` still
  hold, that is a search-order difference to **report**, not to
  hand-edit back: the new JSON becomes the sole source of truth
  for test elements/σ (rollout §1.3), and the halving slot must
  echo the JSON actually produced. If `isoUsed>0` appears, stop:
  that changes the trust level (quote `kerDimUpper`, B2a
  justification owed) and contradicts the landed run.
- Do not "fix" depUsed by enlarging candidate ranges in the
  generated file. Any search change goes through
  `make_exporter.py`/template with its own brief; at zero slack
  the priority is a faithful, verifier-passing export of the
  computation already on record.

## 4. Run + acceptance commands (main agent, serialized CAS)

Generation and audits are light (no CAS); the GP run is one
heavy CAS job, main agent only, one at a time. Cap 1800s per
`branchA_cond2_rollout.md` §1.4 (hang-guard; landed v=2+v=3
stages were ~21s — note the generated header prints
`timeout 900`, the rollout cap supersedes it; expiry = record +
diagnose, never silently extend).

```sh
cd ~/workspace/goormaghtigh-lean
# generate (§1 command), then stale-constant audit before queueing:
grep -nE 'c7_selmer|17|a0\.\.a17|x\^13|expected 7|8995391' \
  drafts/t6_selmer_fast_v2.gp | head
# (8995391 hits are correct; 17/a17/x^13/c7 hits are not)
PATH=$HOME/miniforge3/envs/sage/bin:$PATH timeout 1800 \
  gp -q drafts/t6_selmer_fast_v2.gp \
  > drafts/pari_20261219_t6_selmer_v2.log 2>&1; echo EXIT:$?
grep -E 'RESULT|certifyMode|modelBadPrimes|minimalS' \
  drafts/pari_20261219_t6_selmer_v2.log
python3 drafts/generic_selmer_verifier.py --canonical \
  --expect-t 6 --expect-primes 2,3,47,8995391 \
  drafts/t6_selmer_fast_v2.json; echo EXIT:$?
sha256sum drafts/t6_selmer_fast_v2.gp drafts/t6_selmer_fast_v2.json
```

Acceptance (all required before the t6 halving slot is staffed):

1. `EXIT:0` **and** a `RESULT t6_selmer schemaVersion=2 …` line
   (GP exits 0 on syntax error; missing RESULT = failure) **and**
   `drafts/t6_selmer_fast_v2.json` present and nonempty.
2. RESULT tokens match the landed run: `rank=13 kerDim=3
   threshold=3 slack=0 kerDimUpper=3 gate=PASS_threshold
   Md0ok=1 certOk=1 certifyMode=2 certifyResult=1
   sigma_rank=13/13 cond1=1 g0ok=1 isoUsed=0 depUsed=1
   clgp=[1, [], []]` (`kerEqD0` will be 0 — kerDim 3 ≠ ⟨d0⟩;
   cond1 is still verifier-recomputed, sigma wrt ⟨d0⟩).
   Any token mismatch = report + diagnose; do not hand-edit the
   JSON or the generated `.gp`.
3. Verifier `--canonical` PASS (EXIT:0), including
   `omittedModelBadPrimes=[]`, `expectedKerDim=kerDim=3`,
   `minimalS=null` accepted (3 ramified), kernelCert identity
   flags all 1.
4. Record both sha256s in the halving log; from then on the JSON
   is the sole source of truth for t6 test elements/σ.
5. Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Trouble: t6's landed script has no JSON tail and still carries
  stale C7 header/constants, so "just rerun it" produces no
  export and "just patch it" would fork provenance from the
  generator that t4/t5 already paid to fix (schemaVersion gate,
  GP delimiter, modelBad `-1`). Also `depUsed=1` reads like a
  defect next to `isoUsed=0` curves and invites an unnecessary
  search "fix" at zero slack.
- Rule: Branch A exports are generated, never patched — brief
  states the five positional inputs + branch/expected-ker/
  certify triple literally, extracted from the landed script;
  certify merges by log pointer only; `depUsed>0` with
  `isoUsed=0` is a reported flag on a true row (quote bare
  kerDim), while `isoUsed>0` is the trust-changing event
  (quote kerDimUpper). Acceptance compares RESULT tokens to the
  landed log before verifier PASS is even read.
