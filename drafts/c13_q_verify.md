# C13 q-verifier assessment — `stoll_q_verifier.py` vs `c13_selmer_export.json`

Date: 2026-12-19 (PST). Scope: this file only. No Lean, no git, no heavy CAS,
nothing committed. Light python only (verifier self-test + JSON/F2 checks +
driver `validate_selmer` import; no GP/PARI run).

## Verdict up front

- **Sigma side is pinned and verifier-ready.** `drafts/c13_selmer_export.json`
  (80,645 bytes, plain JSON, no legacy `json\n` header) carries everything the
  verifier reads from the Selmer side: `t=13`, `stollSigma.localDim=27`,
  `rankAug=27`, `complete=true`, `cond1=true`, `testLabels`/`testCoeffs`
  (length 27 = 2t+1), `sigmaMatrix` (27×2), `sigmaD0` (length 27),
  `kerSigmaDim=0`. Recomputed: s=2, rank σ=2, ker=0, σ(d0)=col0⊕col1 ≠ 0,
  im σ = {0, col0, col1, σ(d0)} (4 elements). C13 is therefore a genuine
  cond2 gate, not vacuous: cond2 holds iff the halving set Y contains
  neither col0 nor col1 (the two excluded candidates, spelled out below).
- **testCoeffs are pinned in the Selmer export, but NOT echoed by the
  halving driver.** Top-level and `stollSigma` copies are identical;
  shape 27 rows × 25 `[num,den]` integer-string pairs, denominators
  {1,2,269,538}; row i equals `ambientGeneratorCoeffs[idx]` for the label
  index idx (labels are `ambient_a0..a24, a26, a27` — a25 is absent by
  selection, length is still exactly 27; this is not truncation).
  However `stoll_halving.build_export` echoes only `testLabels` in the
  header (line ~1619), while the verifier requires a verbatim `testCoeffs`
  echo in header/export/sigma. **As-is, a driver-produced C13 export will
  FAIL the verifier on this alone** (see mismatch list).
- **cond2 itself cannot be verified yet: there is no halving Q export.**
  Neither `drafts/stoll_q_c13_export.json` nor `drafts/stoll_q_c7_export.json`
  exists. The verifier's first argument is that export
  (`stoll_q_verifier.py EXPORT.json SELMER.json`); feeding the Selmer file
  as EXPORT fails immediately on missing `header`/`sigma` (output below).
  Everything Y/tree/calibration/Newton/constancy awaits the halving run.
- **Verifier self-test is green** (15/15, incl. flip-Y-to-extra-im-σ and
  truncate-node mutations, and the s=1 C7-shaped case).
- **Driver↔verifier key mismatches will cause plumbing FAILs on the first
  real export** even if the mathematics is perfect. Six concrete ones are
  listed in §4; fix before/with the first C13 halving run, do not debug
  them as if they were cond2 failures.

## 1. What can be verified now (Selmer side, done here)

All recomputed independently in light python from the file bytes:

| Check | Result |
|---|---|
| File | 80,645 bytes, sha256 `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`, plain JSON |
| t / branch / genus | 13 / B / 12; pairing length 2t+1 = 27; e = 2t−1 = 25; verifier N floor 2e+10 = 60 (design runs N=70→80) |
| `localDim`, `rankAug` | 27, 27 (= 2t+1, verifier gate) |
| `complete`, `cond1` | true, true |
| `testLabels` | 27 labels `ambient_a0..a24, ambient_a26, ambient_a27`; top-level == `stollSigma` copy |
| `testCoeffs` | 27×25 `[num,den]` string pairs; dens {1,2,269,538}; top-level == `stollSigma` copy; row i == `ambientGeneratorCoeffs[label index]` for all 27 |
| `sigmaMatrix` | 27×2, entries 0/1; first 15 rows `[0,0]`, then `[0,1],[0,1],[1,0],[1,0],[1,1]×4,[0,1],[1,0],[1,0],[1,1]` |
| rank σ / ker | recomputed rank 2, s−rank = 0 = exported `kerSigmaDim`; driver `rank_sigma = s−ker = 2` agrees |
| `sigmaD0` | `[0]*15 + [1,1,1,1,0,0,0,0,1,1,1,0]`, nonzero, = col0⊕col1, consistent with `d0Coords=[1,1]`; also equals `pairVecMinusZ` and `pairVec4MinusTheta`, `g0PairVecEqual=true` |
| im σ | {0, col0, col1, σ(d0)}, 4 distinct elements |
| Excluded candidates (cond2 must keep these out of Y) | col0 = `[0]*17+[1,1,1,1,1,1,0,1,1,1]`; col1 = `[0]*15+[1,1,0,0,1,1,1,1,1,0,0,1]` |
| Provenance inheritance | `provenance.flags` contains GRH (bnfcertify full+quotient EXIT:124 @3600s) ⇒ halving export must carry GRH flag; driver inherits both flag strings verbatim (`inherited_flags=2`, GRH present). `isoUsed=0`; no `\biso\b` word in flags, so verifier's iso-carry check is (consistently) not triggered |
| Driver gate | `stoll_halving.validate_selmer(...)` accepts the export as-is (t=13, s=2, ker=0) — no Selmer-side blocker for the halving run |
| Caveats travelling | GRH-conditional ambient; `omittedModelBadPrimes=[269]` audit owed; pairing rows THEORY-BRIDGE-B2a. Verifier copies labels, never upgrades them |

Note on `stoll_cond2_c13_design.md` §3: it says "imSigmaBasis (4 vectors
from sigmaMatrix colspace)". That is the size of im σ, not a basis. The
verifier requires exactly rank=2 basis vectors spanning the colspace, and
the driver's `cond2_evaluate` returns exactly those 2 (col0, col1). The
design line should be corrected to 2; a 4-vector export would FAIL
("not a basis").

## 2. What awaits the halving Q export (cannot verify now)

The verifier will check, once `drafts/stoll_q_c13_export.json` exists:
header pinning (branch/model/disk congruence/representatives
y=4,12,20,28, Selmer filename + sha256 of the file bytes above,
testLabels **and testCoeffs** verbatim echoes, N pair ≥60 with second
=N+10, depth cap, tool/code versions, runtime, Hilbert choice);
sigma echo equality with the Selmer values + s/rankSigma/kerSigmaDim/
imSigmaBasis (2 vectors)/pi2Gamma={0,σ(d0)}; newtonCert e=25, f=1, one
prime; calibration green (vec(i(P))=vec(D0)=σ(d0), vec(i(P)+D0)=0);
tree node shape (parents/depths, Mumford string rows length ≤ g+1=13,
residues mod 2^N, pairing vectors length 27, divisible ⇔ vec=0,
non-root doubling-verified, leaves non-divisible, node vectors ⊆ Y,
depth ≤ cap); Y sorted/deduped and = union of Y_per_representative;
depth/nu terminal evidence; provenanceFlags
(HALVING-PRECISION-N, J_Q2_2TORSION-ZERO, Q-CONSTANCY-COR3.2 or exported
partition, plus inherited GRH); and the cond2 recomputation
Y ∩ im σ ⊆ {0, σ(d0)} with claimed bool/tag (`q_computed`)/excluded list
agreeing. Exit 0 iff consistent **and** cond2 true; a consistent
cond2=false export exits nonzero with `consistent=1, cond2=0` (genuine
inclusion failure — col0 or col1 in Y — routed per plan §7, not a bug
by default).

Even a verifier PASS does not check (S1b, per verifier docstring):
halving arithmetic mod 2^N beyond doubling flags, tree completeness,
disk constancy of Y (Cor 3.2/partition), correctness of sigmaMatrix
itself (GRH/B2a provenance), or the Newton certificate behind
J(Q₂)[2]=0. Acceptance bundle = verifier PASS + calibration green +
N→N+10 Y-stability; no single leg suffices.

## 3. Exact commands and outputs

Self-test (synthetic fixtures + mutations; no curve data):

```
$ python3 drafts/stoll_q_verifier.py --self-test
SELF-TEST clean synthetic                    ok=True expected_ok=True PASS
SELF-TEST flip Y to extra im-sigma element   ok=False expected_ok=False PASS
SELF-TEST honest cond2=false export          consistent=True cond2=False PASS
SELF-TEST truncate node pairing vector       ok=False expected_ok=False PASS
SELF-TEST truncate node (drop flag)          ok=False expected_ok=False PASS
SELF-TEST truncate node Mumford row          ok=False expected_ok=False PASS
SELF-TEST alter testLabels echo              ok=False expected_ok=False PASS
SELF-TEST flip sigmaMatrix entry             ok=False expected_ok=False PASS
SELF-TEST wrong selmer sha256                ok=False expected_ok=False PASS
SELF-TEST unsorted Y                         ok=False expected_ok=False PASS
SELF-TEST imSigmaBasis does not span         ok=False expected_ok=False PASS
SELF-TEST cond2 claim flipped                ok=False expected_ok=False PASS
SELF-TEST clean s=1 (C7-shaped)              ok=True expected_ok=True PASS
SELF-TEST s=1 flip sigmaMatrix entry         ok=False expected_ok=False PASS
SELF-TEST file round-trip                    ok=True PASS
RESULT stoll_q_verifier self_test=PASS failures=0
EXIT:0
```

No Q export exists; Selmer file in the EXPORT slot (expected failure,
proves the missing piece is the halving export, not the Selmer side):

```
$ ls drafts/stoll_q_c13_export.json drafts/stoll_q_c7_export.json
ls: cannot access 'drafts/stoll_q_c13_export.json': No such file or directory
ls: cannot access 'drafts/stoll_q_c7_export.json': No such file or directory
$ python3 drafts/stoll_q_verifier.py drafts/c13_selmer_export.json drafts/c13_selmer_export.json
FAIL header: missing or not an object
FAIL sigma: missing or not an object
FAIL header.t: missing or not an integer >= 2
RESULT stoll_q_verifier t=None s=None rankSigma=None cond2=? claimed=? excluded=0 consistent=0 ok=0
EXIT:1
$ python3 drafts/stoll_q_verifier.py        # usage, stderr
stoll_q_verifier.py EXPORT.json SELMER.json
    stoll_q_verifier.py --self-test
EXIT:2
```

Selmer-side pinning check (light python heredoc: load JSON, sha256 of
bytes, label/coeff shape and top-vs-`stollSigma` equality, label-index
→ `ambientGeneratorCoeffs` equality, F2 rank/colspace of sigmaMatrix,
σ(d0)=col0⊕col1, GRH/iso flag scan). Output:

```
bytes 80645 sha256 b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e prefix b'{"schemaVersion":2,"'
plain json ok
t branch genus 13 B 12 2t+1 27 e=2t-1 25 Nfloor 2e+10 60
localDim rankAug complete cond1 kerSigmaDim 27 27 True True 0
testLabels len 27 ['ambient_a0', ..., 'ambient_a24', 'ambient_a26', 'ambient_a27']
top==stoll testLabels True top==stoll testCoeffs True
testCoeffs shape 27 ... {25} pair lens {2} all str True
denominators ['1', '2', '269', '538']
label indices [0..24, 26, 27] missing in 0..27 [25]
testCoeffs[i]==ambientGeneratorCoeffs[idx[i]] all True
sigmaMatrix 27 x 2 (rows as in §1)
col0 [0]*17+[1, 1, 1, 1, 1, 1, 0, 1, 1, 1]
col1 [0]*15+[1, 1, 0, 0, 1, 1, 1, 1, 1, 0, 0, 1]
sigmaD0 == col0^col1 True; d0Coords [1, 1]
pairVecMinusZ==sigmaD0 True; pairVec4MinusTheta==sigmaD0 True; g0PairVecEqual True
rankSigma recomputed 2 s 2 ker s-rank 0
colspace elems 0,col0,col1,sigmaD0 distinct 4
provenance flags GRH? True iso word? False isoUsed 0
selmerDim kerDim kerDimUpper 2 2 2; omittedModelBadPrimes [269]
```

Driver gate + cond2 evaluator sanity (import only, no CAS):

```
$ python3 - <<'PY'   # importlib load drafts/stoll_halving.py;
                     # validate_selmer(d, sha256, path, 13); cond2_evaluate(...)
validate_selmer OK t=13 s=2 ker=0 rank_sigma=2 test_labels=27 test_coeffs=27 inherited_flags=2 GRH_inherited=True
cond2_evaluate(Y=[]) -> (True, [], [col0, col1])          # basis = 2 vectors
cond2_evaluate(Y=[col0]) -> (False, [col0])               # excluded candidate caught
EXIT:0
```

## 4. Driver↔verifier mismatches to fix before the first real export

Found by reading `stoll_halving.build_export`/`_node_to_json`/
`write_export` against the verifier's accepted keys. Each would make a
mathematically correct C13 export FAIL verification:

1. **testCoeffs echo missing (driver).** Header echoes `testLabels` only;
   verifier requires verbatim `testCoeffs` echo too. Fix: add
   `"testCoeffs": selmer.test_coeffs` to the driver header (this is the
   branchB export discipline; coordinate drift is the silent cond2 break).
2. **Selmer sha256 lookup picks the wrong hash (verifier).** Driver header
   has both `code_sha256` and `selmer_json_sha256`, and `write_export`
   uses `sort_keys=True`, so `code_sha256` comes first; the verifier's
   `_find_key(... "sha256" ...)` returns the code hash and compares it to
   the Selmer file sha256 ⇒ guaranteed FAIL. Fix verifier to prefer a key
   containing both `selmer` and `sha256` (keep the strict byte comparison).
3. **Excluded-list key (either side).** Driver emits
   `cond2_excluded_in_Y`; verifier accepts `excluded`/`excludedElements`/
   `excluded_elements` (top-level or inside a cond2 object) ⇒ "excluded-
   element list: missing". Add the driver spelling as a verifier alias
   (or rename in driver). `cond2_tag` is already accepted.
4. **Terminal-evidence key (either side).** Driver emits
   `nu_terminal_node_indices`; verifier accepts `nu`/`nuEvidence`/
   `terminalNodeIndices`/`terminalNodes`/`terminal_node_indices` ⇒
   "nu/terminal-node evidence: missing". Add alias or rename.
5. **Newton cert count key (either side).** Driver emits
   `{"nprimes":1,"e":25,"f":1}`; verifier count aliases are
   `count`/`primeCount`/`numPrimes`/`primesAbove2`/`nPrimes` (case-
   sensitive; `nprimes` not among them) ⇒ count FAIL. Add alias or rename.
6. **Node row keys (either side).** Driver emits `pairing_vec`,
   `a_coeffs_mod_2N`, `b_coeffs_mod_2N`; verifier accepts
   `pairingVector`/`pairing_vector`/`pairing`/`vector`/`pairVec` and
   `mumfordA`/`a`/`A`/`coeffsA` (resp. B) ⇒ every node FAILs as
   truncated. Also `a_coeffs_mod_2N` is `None` when the Mumford point is
   non-integral, which the verifier rejects outright — decide the
   non-integral node encoding explicitly rather than discovering it
   mid-run. (`parent`, `coset` "0"/"D0", `depth`, `divisible`,
   `doubling_verified`, `guard_bits_consumed` are all accepted.)
7. **Partition spelling (conditional).** If constancy fails and the
   partition route is used, driver sets header `partition_used` and flag
   `Q-PARTITION-UNION...`; verifier looks for header/export
   `partition`/`partitionUsed` or flag `Q-CONSTANCY-COR3.2` ⇒ FAIL.
   Add `partition_used` alias.
8. **Verifier weakness (flags are substring checks).** Driver's
   unverified spellings `HALVING-PRECISION-N-UNVERIFIED` and
   `J_Q2_2TORSION-ZERO-UNVERIFIED` contain the required substrings, so
   the verifier would pass them as if verified. Tighten: reject flag
   tokens containing `UNVERIFIED` for these two requirements (driver
   acceptance.overall already refuses to upgrade; verifier should too).

Suggested smallest fix set: driver adds testCoeffs echo (1); verifier
adds aliases (3,4,5,6,7), selmer-sha preference (2), UNVERIFIED rejection
(8); rerun `--self-test` plus one synthetic driver-shaped export through
the verifier before any CAS slot is spent on C13. None of these touch
the cond2/colspace mathematics.

## 5. Bottom line for scheduling

C13 Selmer side is done and pinned (sha256 above); the only missing
input to a cond2 verdict is the halving Q export
(`drafts/stoll_q_c13_export.json`, N=70→80 per design), preceded by the
§4 plumbing fixes and the C7 validation run. Until Y exists, the
strongest true statement is: cond2 ⇔ Y ∩ {col0, col1} = ∅, with col0/col1
as spelled out in §1, GRH-conditional, B2a-labelled.

## Friction footer

- Slowed by: no halving export exists yet, so "run the verifier against
  C13" can only be run in self-test/misuse modes; the real assessment
  required reading the driver's export assembly against the verifier's
  alias tables key-by-key, which is where all eight §4 mismatches hid.
  The C13 design doc also predates the landed JSON (it says testCoeffs
  "cannot be pinned yet" and imSigmaBasis has 4 vectors; both now stale).
- Guessed: that a25's absence from testLabels is rankAug selection, not
  an omission bug — length/rankAug/complete all check out and rows match
  ambient coeffs, but the selection reason is not recorded in the JSON;
  worth one provenance line in the next export. Also guessed the §4 fix
  ownership (driver vs verifier) — either side works, but pin one
  canonical spelling in the plan so aliases stop accreting.
- Rule that would help: driver and verifier briefs ship one shared
  synthetic export fixture and require `verifier(driver_synthetic_export)`
  green in both self-tests; every §4 mismatch would have failed that
  check in seconds instead of waiting for the first CAS-produced export.
