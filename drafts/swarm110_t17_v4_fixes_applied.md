# swarm110 — t17 v4 pre-dispatch fixes APPLIED

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA dispatch/CAS.
Applied exactly per `drafts/swarm110_t17_v4_predispatch_fixes.md`
(Fix 1 exporter provenance, Fix 2 driver `accept()`, repin,
preflight). Pre-edit pins matched the spec sheet
(exporter `9bc59063…e3c8a`, verifier `a4d4c2c7…84ddb`,
driver `2a6b31b9…d580`).

## Edits

- `drafts/t17_selmer_fast_v4.gp` (Fix 1): `witFlag` conditional
  on `isoUsed` inserted before `json = Str(`; provenance
  `script` v3→v4; flags segment replaced with `", witFlag, "`
  (THEORY-BRIDGE-B2a/B2b/B3 tokens kept, `certFlag`/schema/sha
  line untouched); header run command → v4 +
  `pari_<YYYYMMDD>_t17_selmer_v4.log`; DEBUG v3→v4 rowFast/
  rowDirect. History lines 2 and 7 kept.
- `drafts/t17_v4_dispatch.py` (Fix 2): `import copy`/`import
  json`; `EXPORTER_PIN` repinned (split 41/23) to new exporter
  hash; `VERIFIER_PIN` unchanged; pure `iget()`/`accept()`
  (RESULT + JSON + verifier gates exactly as spec, sigma_rank
  ungated, exactTests 1..120, exact rows ≥1); `run_slot` tail
  rewired RESULT → JSON load → verifier (`vout`) → single
  `accept()` verdict, success RESULT prints kerDim/isoUsed=0/
  exactCertAccepted/exactRows/exactTests/exactMs/depUsed/GRH=1;
  `self_test` keeps old parse/gate asserts + synthetic all-good
  triple + mutations; docstring Acceptance paragraph updated.
- `drafts/verify_t17_v4.py`: untouched.

## Sha256 after

| file | sha256 |
|---|---|
| `drafts/t17_selmer_fast_v4.gp` | `548ad0fdc1d074b05edc93e0753cbd0022f583752ed13aa2183fc69a3b4e8f14` |
| `drafts/verify_t17_v4.py` | `a4d4c2c73ddbb0ffa1f1f0f292646a2e759fc3df69248dfdbc8ec4dffee84ddb` (unchanged) |
| `drafts/t17_v4_dispatch.py` | `cd53b230d48b41864c885b9e1ac88aeb1cda8e39906db364ff02884cccf3e073` |

`EXPORTER_PIN = "548ad0fdc1d074b05edc93e0753cbd0022f583752" +
"ed13aa2183fc69a3b4e8f14"`.

## Preflight (all EXIT:0)

```sh
grep -n v3 drafts/t17_selmer_fast_v4.gp
# only lines 2 and 7 (history)                       EXIT:0
PYTHONDONTWRITEBYTECODE=1 python3 -c \
  "compile(open('drafts/t17_v4_dispatch.py').read(),'d','exec')"
#                                                    EXIT:0
python3 drafts/t17_v4_dispatch.py --check
# pin exporter sha256=548ad0fd…e8f14 (= EXPORTER_PIN)
# pin verifier sha256=a4d4c2c7…84ddb
# RESULT t17_v4_dispatch mode=check ok=1 fail=none   EXIT:0
python3 drafts/t17_v4_dispatch.py --self-test
# RESULT t17_v4_dispatch mode=self-test ok=1 fail=none
#   mutations=10 gate_checked=1                      EXIT:0
python3 drafts/verify_t17_v4.py --self-test
# self-test: PASS                                    EXIT:0
python3 drafts/t17_v4_dispatch.py --print
# dispatch text unchanged (below)
# RESULT t17_v4_dispatch mode=print ok=1 fail=none   EXIT:0
```

## Dispatch command for main (after commit+push of bundle)

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python -f target=drafts/t17_v4_dispatch.py \
  -f args="--run-slot" \
  -f inner_timeout_seconds=1500 -f timeout_minutes=60
```

Wrong-ref runs are vacuous. Caps frozen (toy 120 / exporter
900 / verifier 300 / inner 1500 / 60 min). Until the slot runs:
quote whole — t17 GRH-conditional (certifyMode=0/
certifyResult=0), kerDim=5, kerDimUpper=7, isoUsed=2,
threshold=14, slack=9, cond1=1, sigma_rank=35/35.
`delta_paid=0`, `closes=0`; H2 open.

RESULT swarm110_t17_v4_fixes_applied fix1=provenance_v4+witFlag fix2=accept()+run_slot_tail+selftest_mutations=10 repin=exporter_548ad0fd_verifier_pin_unchanged check_ok=1 selftest_ok=1 verifier_selftest=PASS print_ok=1 grep_v3=lines2,7_only isoUsed=2 kerDimUpper=7 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — the exact-edit sheet made this
  mechanical; only care needed was escape levels (GP `\"` in
  provenance/flags, Python regex/`\n` in the transplanted
  `accept()`/`self_test`), each guarded by count==1 replace
  asserts and the mutation self-test.
- Guessed: nothing. `import copy` placed at top (spec allowed
  either, one place only); docstring kept the
  missing-RESULT/isoUsed>0 finding sentences after the new
  accept() sentence.
- Rule that would help: keep the exact-edit-sheet pattern
  (old text → new text + repin order + grep acceptance) for
  any provenance/pin bundle applied by a different lane than
  the one that specified it — this application needed zero
  re-derivation.
