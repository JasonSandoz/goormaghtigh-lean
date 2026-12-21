# Phi t10 Lean split spec — per-row files / GHA per-target (swarm108, 2026-12-21)

Light spec only: no Lean/git/heavy/GHA run by author. Executor: main
agent (dispatch/commit within Jason's standing H2 scope). Caps frozen:
inner 600 s/file, no raise on timeout/OOM without Jason.

## 0. Artefact located, current state

- `drafts/h2_phi_t10_bridge.lean`: 644 lines / 22781 B, sha256
  `e98d6cacc17c4861dc8fc97a39ac1d8c35e1a4db3c210a21dfa0d8224bfda053`,
  generator `--check` byte-identical PASS
  (`drafts/gen_phi_t10_split_20261220.log`). Import-free, namespace
  `GoormaghtighH2PhiT10`.
- Shape: common prefix ll.1–578 (defs, `inv_ok` :368, ker lemmas
  :375–577), then ten per-row `row_ok_i := by decide +kernel`
  cheap-first 2,3,6,9,0,1,7,8,5,4 (:579–607; `row_ok_4` deg-17 last
  :606), `rows_ok` by `show`+`simp only […, Bool.true_and]`
  (:609–620, no decide on `certRows.all`), then
  `shape_ok`/`a0_row_ok`/`constants_ok` decide+kernel (:622–642).
- **Lean-unchecked.** Only attempt
  `drafts/check_20261220_phi_t10_split.log` is START + sha +
  `MemAvailable: 2087820 kB`, no EXIT line = interrupted, not passed,
  and 9332 kB under the ≥2 GiB (2097152 kB) gate. Local avail at
  spec time: 287880 kB — local check is not viable now; do not retry
  the single-file shape locally hoping for a window.
- Monolith predecessor (sha `9d857cb2…`, superseded): OOM
  `EXIT:-9`, wall 73.04 s, `peak_rss_kb 6014260` (≈5.7 GiB) from
  avail 349824 kB (`drafts/check_20261220_phi_t10_bridge.log`).
  **Never re-run that shape.**
- Ceiling unchanged by any outcome here: t10 φ finite layer only;
  δ_class/GRH unmoved; emitted ≠ checked ≠ accepted. Axioms +
  mutations M1–M6 still owed after green
  (`drafts/phi_split_resume_card.md` §3, `phi_m1_m6_mutation_card.md`).

## 1. Why per-row *files* (what the current split does not buy)

Current split bounds kernel work per theorem but all ten rows +
assembly still share one Lean process: peak = max over everything
retained in that process, one OOM loses all localisation, and the
local box (~0.27 GiB avail now, balloon-capped) cannot host it.
Per-row files in separate processes buy: (a) peak isolation — a
row-4 OOM cannot kill/bank-block the other eleven checks;
(b) parallelism — GHA `heavy-slot.yml` concurrency group is
`heavy-slot-${kind}-${target}`, so distinct targets run in
parallel on separate runners; (c) per-file peak RSS from the
workflow's `/usr/bin/time -v`, which is the measurement that
reprices every future gate. It does **not** reduce row 4's own
peak (§4) — that is the honest limit of this spec.

## 2. File layout to emit (generator change, main-held)

Extend `drafts/gen_phi_bridge.py` with `--split-dir DIR` (default
off; existing `--out/--check` behaviour byte-unchanged). Emit into
`drafts/phi_t10_split/` twelve **standalone import-free** files.
Standalone (duplicated prefix) is deliberate: `heavy-slot.yml`
checks one target with `lean -j1 -s65536 <target>`, no `-o`, so
cross-file `import` would need committed oleans or a workflow
amendment. Duplication is generator-emitted and sha-pinned, never
hand-edited; the module-form file for LTS is reassembled later
from the same generator once peaks are known (§5).

| File | Contents |
|---|---|
| `common.lean` | ll.1–578 verbatim (defs, `inv_ok`, ker lemmas) + `shape_ok`/`a0_row_ok`/`constants_ok` + `end` |
| `row{i}.lean` i=0..9 | ll.1–578 verbatim + exactly one `row_ok_i` (same literal/proof as :579–607) + `end` |
| `assembly.lean` | ll.1–578 verbatim + `rows_ok_of` (below) + `end` |

`assembly.lean` must not re-decide rows (that is the monolith).
Instead check the assembly step conditionally, which is exactly
the untested risk (`show`-chain defeq / eager whnf,
`drafts/phi_split_static_audit.md` §2):

```lean
theorem rows_ok_of
    (h0 : rowOk (5, [3, 3, 1], 620) = true) -- … h1..h9, literals
    : certRows.all rowOk = true := by  --   copied from certRows
  show (rowOk (5, [3, 3, 1], 620) && … && true) = true
  simp only [h0, h1, h2, h3, h4, h5, h6, h7, h8, h9, Bool.true_and]
```

Generator requirements: (1) row literals single-sourced from the
same `rows`/`masks` zip as `certRows` (existing mechanism);
(2) `--check` extended to byte-compare all twelve files + a
`MANIFEST.sha256` in the split dir; (3) emit log records per-file
bytes/lines/sha256, `RESULT`/`EXIT` lines; (4) no `native_decide`,
no imports, namespace unchanged. Prefix duplication means
`inv_ok`/ker lemmas are rechecked 12× — cheap (no heavy decide;
verify from `common.lean` peak, §4) and buys independence.

Soundness bookkeeping: twelve greens prove every piece
(common, each row, assembly implication) but are **not** yet one
checked integrated file. Claim wording until §5: "φ t10 finite
layer checked piecewise (12/12 files, shas …)", never "bridge
checked".

## 3. Exact commands main/GHA would run

Emit + verify (light, local, main):

```bash
cd ~/workspace/goormaghtigh-lean
python3 drafts/gen_phi_bridge.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out drafts/h2_phi_t10_bridge.lean \
  --split-dir drafts/phi_t10_split \
  > drafts/gen_phi_t10_splitdir_20261221.log 2>&1; echo "EXIT:$?"
python3 drafts/gen_phi_bridge.py --curve t10 \
  --log drafts/delta_unit_legendre_t10_20261220.log \
  --selmer drafts/t10_selmer_fast_v3.json \
  --out drafts/h2_phi_t10_bridge.lean \
  --split-dir drafts/phi_t10_split --check \
  >> drafts/gen_phi_t10_splitdir_20261221.log 2>&1; echo "EXIT:$?"
sha256sum -c drafts/phi_t10_split/MANIFEST.sha256
```

(Guard the log name with `test ! -e` first; increment suffix if it
exists. `--check` must refuse on any drift — that refusal is a
stop, not a re-pin.)

Commit/push the split dir + generator (GHA checks out the ref;
uncommitted files are invisible to it), then dispatch all twelve
in parallel — one command per target, cheap rows and common/
assembly first in dispatch order so their greens bank even if
row 4 dies; row 4 dispatched last but runs concurrently:

```bash
for t in common assembly row2 row3 row6 row9 row0 row1 row7 row8 row5 row4; do
  gh workflow run heavy-slot.yml \
    -f kind=lean \
    -f target=drafts/phi_t10_split/$t.lean \
    -f inner_timeout_seconds=600 \
    -f timeout_minutes=30 \
    -f oai=false
done
gh run list --workflow heavy-slot.yml --limit 20
```

Notes: `oai=false` (import-free; Mathlib cache step still runs in
the workflow but is unused — accept the overhead, do not amend
the workflow for this). Inner cap 600 frozen; `timeout_minutes=30`
covers checkout+install+600 s with margin and is not a cap raise.
Banking criterion per file: run conclusion success **and**
`slot.log` contains `EXIT:0` and `/usr/bin/time -v` "Maximum
resident set size" — record both per file in the status fold;
a green run with no RSS line is unmeasured, not banked for gate
repricing. Local fallback (only if GHA unavailable and
MemAvailable ≥ 2097152 kB re-read at launch minute, serialized,
one at a time, new no-overwrite logs, python
`resource.getrusage(RUSAGE_CHILDREN).ru_maxrss` wrapper — never
`/usr/bin/time`, absent locally): `~/.elan/bin/lean -j1 -s65536
drafts/phi_t10_split/<t>.lean` under `timeout 600`, per
`drafts/phi_split_resume_card.md` §2 header/footer discipline.

After 12/12 green: axioms scratch (serialized; `#print axioms`
on `row_ok_4`, `rows_ok_of`, `ker_trivial_rows` in a scratch copy,
never in emitted files; expect only `propext`,
`Classical.choice`, `Quot.sound`), then mutations M1–M6 mapped to
the file each now lands in (row-literal mutations → that row file
+ assembly; M6 per its card), then docs fold same turn.

## 4. Memory estimate basis (labelled: 1 measurement, rest inference)

- **Measured:** monolith all-rows-in-one decide: peak 6014260 kB,
  73.04 s, EXIT:-9. Nothing else about φ peak is measured; the
  split single-file peak is unknown (interrupted, no EXIT/RSS).
- **Work structure** (`phi_lean_oom_redesign.md` §1): nine rows
  deg h ≤ 3, p ≤ 19 — negligible. Row 4 alone: p=7, deg h=17,
  `irreducible` (8 Frobenius `powMod`+`gcdPoly` steps) +
  `symbolMask` (10 unit rows × `powMod` exponent
  (7^17−1)/2 ≈ 2^46.7, ~47 squarings of deg-<17 polys each).
  Intrinsic size ~10^4 small-Nat ops; the 5.7 GiB is a
  kernel-reduction shape defect (expression-tree doubling in
  `powModFuel`, no sharing), not intrinsic size.
- **Inference, to be replaced by §3 measurements:** `common`,
  `assembly`, and the nine cheap rows each peak well under 1 GiB
  (prefix is defs + `inv_ok`/shape decides on small literals;
  assembly is simp-rewriting over hypotheses, unless eager-whnf
  defeq evaluates row literals — the §2 risk, which assembly.lean
  exists to expose cheaply). Row 4 peak is **unbounded by this
  spec**: per-file isolation does not shrink it, and it may still
  exceed a GHA runner (workflow logs `free -h`; read actual runner
  RAM from the run, do not assume a figure) or the 600 s cap.
- **If row4 OOMs/times out on GHA:** that is localisation success,
  not failure of the split; bank the other eleven, do not retry
  row4 same-shape, do not raise caps. Next pre-registered step is
  the deg-17 redesign (`phi_lean_oom_redesign.md` §3: 3A
  certificate/checker or 3C per-symbol split — ten standalone
  `symbolBit` files + one `irreducible` file, same dispatch
  shape), priced as its own slot; cap/gate changes are Jason's.
- Gate repricing rule: local ≥2 GiB gate stands until measured
  per-file peaks exist; thereafter gate = max measured peak +
  margin, recorded with the numbers, never lowered on inference.

## 5. Integration after piecewise green

Once peaks are measured: if max peak + margin fits a real local
window or one GHA runner, main runs the existing single file
(`e98d6cac…`, unchanged bytes) once on GHA
(`-f target=drafts/h2_phi_t10_bridge.lean`, same caps) as the
integrated check; piecewise greens make that run a confirmation,
not a discovery. If row 4 needed §3-redesign, the generator emits
the redesigned integrated file instead and the piecewise cycle
repeats for the changed row only. Only an integrated EXIT:0 +
axioms + mutations moves the claim to "bridge checked"; LTS
module-form packaging is a separate later step.

## Friction footer

- Trouble: "per-row split emitted, --check PASS" reads as nearly
  checked, but the split is one process and its only Lean attempt
  died START-only under the memory gate; three different states
  (emitted / piecewise-checked / integrated-checked) keep getting
  compressed into one. Rule: every φ status line names which of
  the three, with sha + EXIT per file. Measure: φ claims citing
  per-file EXIT/RSS = 100%.
- Trouble: standalone-file duplication looks like backsliding vs
  a module split, inviting a workflow amendment mid-slot. Rule:
  duplication is the price of using heavy-slot unchanged; module
  form is §5/LTS work, not a precondition for measurement.
- Guessed: `--split-dir` flag name and twelve-file layout (main
  may rename, keep semantics); sub-1 GiB peaks for common/cheap/
  assembly (inference from work structure, §4); runner RAM
  (deliberately not asserted — read `free -h` in run log).
  Not guessed: artefact sha/bytes/lines, log contents, monolith
  wall/peak, workflow inputs/concurrency/time behaviour (all read
  directly this spec).
