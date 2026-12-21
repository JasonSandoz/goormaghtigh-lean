# C13 Selmer export verification report

Date: 2026-12-19 (America/Los_Angeles)  
Scope: light Python verification only. No Lean, git, or heavy CAS was run; the verifier was not edited.

## Inputs

- Export: `drafts/c13_selmer_export.json`
- Verifier: `drafts/generic_selmer_verifier.py`
- Exporter log: `drafts/pari_20261219_c13_selmer_fast4.log`

The exporter log ends with:

```text
RESULT c13_selmer rank=43 kerDim=2 sigma_rank=27/27 cond1=1 g0ok=1 isoUsed=0 depUsed=0 GRH=1
EXIT:0
```

Thus the exporter itself completed successfully and reported `kerDim=2`, full sigma rank `27/27`, `cond1=1`, and `GRH=1`. That exporter success is **not** the same as independent verifier acceptance; see the verdict below.

## Command and exact verdict

Command:

```sh
python3 drafts/generic_selmer_verifier.py drafts/c13_selmer_export.json
```

Exact verifier output:

```text
note: certify flag: GRH-CONDITIONAL (mode=0, result=0)
note: t=13 ambientDim=45 rank(M)=43 kerDim=2 threshold=10
note: witness families: point=23, quadpair=3, divpoly=12
warning: class/units GRH-CONDITIONAL: dim Sel conclusion stays conditional
warning: omitted model-bad primes [269]: omission must be justified (269 rule) before import
warning: fieldDisc has a large cofactor not resolved against S by trial division; check ramified support in the CAS log
warning: 3 quadpair + 12 divpoly witness(es): square-in-extension certificate exporter-asserted (ideallog/Hensel); verifier recomputed shape + norm-square necessary condition (+ bounded Hensel re-search) only, beta in Im delta_v not independently rechecked
ERROR: localWitnesses[15] (v=3, coeffs=[-1, 0, 0, -1, 1]): norm of f mod P is not a Q_3 square; Hensel certificate cannot hold
ERROR: localWitnesses[15] (v=3, coeffs=[-1, 0, 0, -1, 1]): bounded Hensel re-search found no sqrt of f mod P (exporter cert fails)
ERROR: localWitnesses[17] (v=3, coeffs=[11, 23, 19, 7, 1]): norm of f mod P is not a Q_3 square; Hensel certificate cannot hold
ERROR: localWitnesses[17] (v=3, coeffs=[11, 23, 19, 7, 1]): bounded Hensel re-search found no sqrt of f mod P (exporter cert fails)
ERROR: localWitnesses[18] (v=3, coeffs=[-43, 104, -99, 47, -11, 1]): norm of f mod P is not a Q_3 square; Hensel certificate cannot hold
ERROR: localWitnesses[18] (v=3, coeffs=[-43, 104, -99, 47, -11, 1]): bounded Hensel re-search found no sqrt of f mod P (exporter cert fails)
drafts/c13_selmer_export.json: FAIL (6 errors, 4 warnings)
```

Process exit code: `1`.

**Verdict: FAIL — 6 errors, 4 warnings.** The six errors are two errors for each of three `v=3` divpoly witnesses: indices 15, 17, and 18, with coefficient lists `[-1, 0, 0, -1, 1]`, `[11, 23, 19, 7, 1]`, and `[-43, 104, -99, 47, -11, 1]`. For each, the verifier says both that the norm of `f mod P` is not a `Q_3` square (so, in its formulation, the Hensel certificate cannot hold) and that its bounded Hensel re-search found no square root of `f mod P`.

No other verifier errors were reported. In particular, its notes recompute/report `t=13`, `ambientDim=45`, `rank(M)=43`, `kerDim=2`, and `threshold=10`. Nevertheless, because the overall verdict is FAIL, this run does **not** independently certify the exported local-witness package, and the `kerDim=2` conclusion should not be treated as verifier-passed until the three failing witnesses (or a possible exporter/verifier convention mismatch for them) are resolved. This light run alone does not adjudicate whether the exporter witnesses are wrong or the verifier's norm-square/Hensel criterion is mismatched to the exporter's certificate convention.

## Witness family counts

The verifier reports 38 local witnesses in total:

| Family | Count |
|---|---:|
| point | 23 |
| quadpair | 3 |
| divpoly | 12 |
| **Total** | **38** |

By place, from the export's `localWitnesses`:

| Place `v` | point | quadpair | divpoly | Total |
|---:|---:|---:|---:|---:|
| 2 | 3 | 2 | 7 | 12 |
| 3 | 2 | 1 | 5 | 8 |
| 538073 | 5 | 0 | 0 | 5 |
| 1167482317 | 5 | 0 | 0 | 5 |
| 3456875449 | 3 | 0 | 0 | 3 |
| 140841385373621 | 5 | 0 | 0 | 5 |
| **Total** | **23** | **3** | **12** | **38** |

The 15 non-point witnesses (3 quadpair + 12 divpoly) carry the aggregate warning that their square-in-extension certificates are exporter-asserted (`ideallog`/Hensel): the verifier recomputed shape and the norm-square necessary condition, plus bounded Hensel re-search where applicable, only; `beta in Im delta_v` was not independently rechecked. For three of the divpoly witnesses, even that necessary-condition/re-search check failed, producing the errors above.

## GRH warning: verbatim text and meaning

Verifier note and warning, verbatim:

```text
note: certify flag: GRH-CONDITIONAL (mode=0, result=0)
warning: class/units GRH-CONDITIONAL: dim Sel conclusion stays conditional
```

Meaning: the export is explicitly GRH-conditional, not certified unconditional. Its provenance records `certifyMode=0` and `certifyResult=0`, and its flags state, in relevant part:

```text
class/units GRH-CONDITIONAL (bnfinit; full and quotient bnfcertify both EXIT:124 at 3600s, no rerun); ambient by construction + valuation/norm checks, GRH-CONDITIONAL
```

and

```text
fake=true/kerPsiDim=0 GRH-CONDITIONAL via Cl_S[2]=0 (bnfsunit S-classgroup [1,[],[]]), THEORY-BRIDGE-B2b
```

So the class-group/unit input, the ambient-basis completeness as exported, and the `fake=true`/`kerPsiDim=0` step all remain conditional on GRH (with the stated theory-bridge labels), because `bnfcertify` was not successfully completed for either the full field or the quotient: both timed out with `EXIT:124` at 3600s and were not rerun. Consequently the Selmer-dimension conclusion stays conditional. A verifier PASS would not have upgraded this to unconditional; in this run there is in any case a FAIL for the three witnesses above.

## Omitted-prime warning: verbatim text and meaning

Verifier warning, verbatim:

```text
warning: omitted model-bad primes [269]: omission must be justified (269 rule) before import
```

Meaning: `269` is listed among the model-bad primes,

```text
modelBadPrimes = [2, 3, 269, 538073, 1167482317, 3456875449, 140841385373621]
```

but is not among the descent primes actually used,

```text
descentPrimes = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]
```

so `omittedModelBadPrimes = [269]`. The export's own provenance flags say:

```text
omittedModelBadPrimes [269] audit owed/deferred, omission not yet justified
```

Therefore the omission of 269 is currently an open audit obligation, not an established justified omission. Before this export is imported as a completed C13 certificate, the 269 omission must be justified under the project's 269 rule (or 269 must be included / otherwise accounted for). This is a warning in the default verifier run, separate from the six errors that caused the FAIL.

## Other warning

The remaining warning, verbatim, is:

```text
warning: fieldDisc has a large cofactor not resolved against S by trial division; check ramified support in the CAS log
```

This means the light verifier did not resolve the full prime support of `fieldDisc` against the descent set `S` by its bounded trial division; ramified support must be checked against the CAS log rather than assumed from this run. It is a warning, not one of the six FAIL-causing errors.

## Bottom line

- Exporter: `EXIT:0`, `kerDim=2`, `sigma_rank=27/27`, `cond1=1`, `GRH=1`.
- Independent generic verifier: **FAIL (6 errors, 4 warnings)**, exit code `1`.
- Blocking issue: three `v=3` divpoly witnesses (indices 15, 17, 18) fail the verifier's norm-square necessary condition and bounded Hensel re-search.
- Even after that is fixed, the result remains GRH-conditional and the omitted prime `269` still needs its audit/justification before import.

## Friction footer

- Slowed: the exporter log's clean `EXIT:0` / `RESULT ... kerDim=2 ... GRH=1` does not predict verifier acceptance; the failure is localized to three `v=3` divpoly witnesses that the exporter accepted, so the next step needs exporter-vs-verifier convention adjudication rather than a rerun of the same light check.
- Guessed: nothing about the verdict; the counts, warnings, and errors above are copied from the verifier output and the export JSON. Whether the three witnesses or the verifier criterion is at fault was not guessed.
- Rule that would help: exporter runs should end with the generic verifier verdict (or a preflight of its norm-square/Hensel necessary condition on every divpoly witness) in the same log, so an exporter `EXIT:0` is never mistaken for an independently verified export.
