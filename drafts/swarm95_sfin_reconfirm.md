# swarm95 — S_fin literal re-confirmation protocol (per curve)

Scope ONLY this file. Light only: no Lean/git/heavy/GHA/downloads
by author. Purpose: before any Poitou-lemma row instantiation
(`drafts/swarm95_delta_percurve_inputs.md`, owed item 1), prove
the tabulated rational-prime `S_fin` literal is byte-for-byte
the prime list of that curve's source Selmer export — not a
pipeline-draft transcription, not a Pxx alias, not another
row's list. Passing this protocol pays nothing:
`delta_paid=0`, `poitou_owed=1`, `grh=1` stand on every row;
it discharges only the "re-confirmed vs source export" clause.

## 1. Expected literal vs source export (the only pairs allowed)

| field | expected `S_fin` (ordered, aliases expanded) | source export |
|---|---|---|
| t10 | `[2, 3, 3253, 346501, 17594986063, 58665747109]` | `drafts/t10_selmer_fast_v3.json` |
| t11 | `[2, 3, 1933, 13128136722805800971319222468217]` | `drafts/t11_selmer_fast_v3.json` |
| t12 | `[2, 3, 131, 1093, 1677323, 30156950740058633]` | `drafts/t12_selmer_fast_v3.json` |
| t14 | `[2, 3, 487, 48779677, 172948729, 125247914016097, 1659235422904441]` | `drafts/t14_selmer_fast_v3.json` |
| t15 | `[2, 3, 3559559, 338336653, 43188611737, 3606249139079]` | `drafts/t15_selmer_fast_v3.json` |
| t16 | `[2, 3, 7, 101, 107, 8651143, 3093114177462977494686107993820441047204845537]` | `drafts/t16_selmer_fast_v3.json` |
| t17 | `[2, 3, 3405562174779838581949267, 35742965420537345919218091786679028107]` | `drafts/t17_selmer_fast_v3.json` |
| t18 | `[2, 3, 179, 891571, 246392311046971547, 12692574480911494768673177]` | `drafts/t18_selmer_fast_v3.json` |
| C13 | `[2, 3, 538073, 1167482317, 3456875449, 140841385373621]` | `drafts/c13_selmer_export.json` |
| C19 | `[2, 3, 433, 467, 22259, 393611657377, 362510470041896853815854444840444253302767198698173]` | `drafts/c19_selmer_export.json` |

No t13 row exists (per-curve inputs file); do not invent one.
t9 is out of scope (its cComp/S must be re-derived, not
re-confirmed by analogy). The t12 shard exclusion set
`{2, 3, 131, 1093}` is NOT `S_fin` and must never be compared
here. `S = S_fin + {inf}`: the infinite place is not a literal
entry and its absence from the export list is not a mismatch.

## 2. Checks (all conjunctive, per row, exact integers only)

Read the export with a big-integer-exact JSON parser (Python
`json`). NEVER `jq`, `grep`, or substring search on the prime
literals: P29/P46/P25/P38/P51 exceed float53, so a float
round-trip or a digit-prefix grep can pass a wrong literal.
`grep` is for the RESULT line only (§3).

For the row's export `d` and expected list `E` above:

1. `d["descentPrimes"] == E` as an ordered list (order pins
   the local-row / S-prime ordering downstream; a set-equal
   permutation is a mismatch, not a pass).
2. No duplicates in `E`; every entry is a JSON integer
   (not a string/float) in the export.
3. `set(d["modelBadPrimes"]) <= set(E)` — every model-bad
   prime is inside `S_fin`. (The converse is false and not
   required: 3 sits in `S_fin` on rows where it is not bad,
   e.g. t10/t11/t14/t16/t17; that is by design, not excess.)
4. `d["omittedModelBadPrimes"] == []`.
5. v3 exports only (t10–t18): `set(d["localRowPlaces"]) ==
   set(E)` — every S prime actually carries local rows and
   no local row sits at a prime outside `S_fin`. C13/C19
   exports have no `localRowPlaces` key; skip, do not fail,
   and do not substitute `minimalS` (a row-subset artefact,
   not a prime list).
6. Provenance sanity: `d["provenance"]["script"]` names that
   curve's exporter script; if the export was regenerated
   since the per-curve table was written, re-run 1–5 on the
   new file — a stale PASS never carries over.

Reference implementation (light, read-only, seconds):

```python
import json
E = {  # paste the row's expected list from §1, aliases expanded
  "t10": [2,3,3253,346501,17594986063,58665747109], ... }
F = {"t10":"drafts/t10_selmer_fast_v3.json", ...,
     "C13":"drafts/c13_selmer_export.json",
     "C19":"drafts/c19_selmer_export.json"}
for k, e in E.items():
    d = json.load(open(F[k]))
    ok = (d["descentPrimes"] == e
          and len(set(e)) == len(e)
          and set(d["modelBadPrimes"]) <= set(e)
          and d["omittedModelBadPrimes"] == []
          and ("localRowPlaces" not in d
               or set(d["localRowPlaces"]) == set(e)))
    print(f"RESULT sfin_reconfirm {k} {'PASS' if ok else 'STOP'}")
```

## 3. Acceptance

A row is re-confirmed iff its run prints exactly
`RESULT sfin_reconfirm <field> PASS` (grep: `grep -c
'^RESULT sfin_reconfirm .* PASS$'` counts PASS rows; any
`STOP` line, missing line, or traceback = not accepted).
Record the RESULT lines verbatim in the instantiation brief;
a prose "lists match" without the RESULT line is not
acceptance. PASS discharges only literal identity vs the
export — the ideal-by-ideal `H_known` generating list, exact
`d_K`, and quotient data remain owed (per-curve inputs §owed).

Author's light run of §2 against the current exports
(2026-12-21, read-only): `descentPrimes` matches the §1
literal on all 10 rows, ordered; checks 2/3/5 pass on all
10; check 4 passes on 9/10. Sole exception: **C13**
`omittedModelBadPrimes == [269]`, `modelBadPrimes` contains
269 ∉ `S_fin` — the known index prime (`index = 2^12*269`,
`drafts/wall1_c13_selmer_pipeline.md` 269 warning: local
condition at 269 must be proved redundant or 269 added,
before export/instantiation). So today: t10/t11/t12/t14/
t15/t16/t17/t18/C19 = PASS, C13 = STOP-HOLD on check 4
despite literal identity. This observation is a snapshot,
not a standing PASS: re-run §2 at instantiation time.

## 4. Mismatch STOP rule

Any check failure on a row ⇒ STOP that row immediately:
- Do NOT edit the §1 literal (or the per-curve table) to
  match the export, and do NOT edit/regenerate the export
  to match the literal. Which side is wrong is an audit
  question (pipeline draft vs exporter pin vs model bad
  primes), answered in a separate brief, not by the
  instantiation agent.
- Do NOT proceed to Lean literal data, `H_known` list, or
  certificate work for that row; other rows may proceed
  (STOP is per-row, never contagious by analogy either way).
- Report the exact diff (expected vs `descentPrimes` /
  `modelBadPrimes` / `omittedModelBadPrimes` /
  `localRowPlaces`, full integers, no aliases) with the
  STOP RESULT line; labels stay `delta_paid=0 poitou_owed=1
  grh=1`.
- C13/269 is the standing instance: resolution is either a
  redundancy proof for the 269 local condition or an
  enlarged-S re-export — a priced decision for the main
  agent/Jason, not a silent literal edit. Until then C13
  instantiation is held even though its literal matches.

FOLD: re-confirmation is ordered exact-integer equality of
the tabulated `S_fin` against the source export's
`descentPrimes`, plus model-bad containment, empty omitted
list, and (v3) local-row-place coverage — Python-`json` only,
RESULT-line acceptance, per-row STOP on any mismatch with
no literal editing. Current snapshot: 9/10 PASS, C13
STOP-HOLD on omitted 269.

Friction footer:
- Trouble: `S_fin` lived in pipeline drafts (several primes
  behind Pxx aliases) while exports name the same list
  `descentPrimes`, and the one real discrepancy (C13's
  omitted 269) is invisible if only the descent list is
  compared — literal identity alone would have passed C13.
- Smallest fixing rule: this protocol pins expected literal
  ↔ export path per row, forbids float/grep comparison of
  big primes, and makes `omittedModelBadPrimes == []` a
  conjunctive check with a no-edit STOP rule.
- Measure: next instantiation brief quotes its row's
  `RESULT sfin_reconfirm <field> PASS` line from a fresh
  §2 run; any row instantiated on prose matching, a stale
  PASS, or with a nonempty omitted list is a HOLD.
