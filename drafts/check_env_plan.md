# Reproducible serialized check environment — plan

Date: 2026-12-19. Repo head audited: `1c3418e`
(`Goormaghtigh.goormaghtigh_conjecture.R1.H2`). Author: swarm research
agent, disjoint scope (this file only). **No Lean was run for this
plan** (agents.md: swarm agents never run Lean; the main agent runs
checks serially, one at a time, and records command / exit code /
log path). Every command below is for the main agent to run in a
single serial slot. Nothing here is a check result; claim discipline
applies — a file is green only when its log from this branch says so.

## 0. Pins and machine state at audit time

- Lean **v4.34.1** installed: `~/.elan/toolchains/leanprover--lean4---v4.34.1`
  (elan default toolchain set to `leanprover/lean4:v4.34.1`).
- Mathlib **`d13f23b7`** cache downloading into `~/workspace/mathlib4`
  (49 MB on disk at audit time, i.e. clone/cache still in flight;
  `.lake/` not yet present). Do not start any check until
  `lake exe cache get` in that checkout has finished with exit 0
  and the oleans in §3 exist.
- OpenAI modules: openai/math **`d8a83e95f2784780115951f4e26343f0de305676`**,
  sources under `lean/OAI/...` upstream.
- RAM: 7.8 GiB total, only ~1.4 GiB available at audit time (swarm
  agents resident). A Lean check must not start until the swarm is
  quiesced enough that `free -h` shows several GiB available; see §5.
- This repo has no `lakefile.*`, no `lean-toolchain`, no
  `lake-manifest.json` (see `drafts/repo_scan_C.md` §2). Checks are
  standalone `lean <file>` invocations with a hand-assembled
  `LEAN_PATH`. There is no `lake build` for this repo.

## 1. Exact OAI closure for `h2_spectral_adapter.lean` (7 modules)

Adapter imports (`h2_spectral_adapter.lean:1-10`): three OAI roots
`OAI.NumberTheory.Beal.Cyclic.Global`, `.Cyclic.Local`,
`.Jets.Cast`, plus seven Mathlib modules
(`Data.Nat.Factorization.Basic`, `FieldTheory.IsAlgClosed.Basic`,
`Tactic.GCongr`, `Tactic.Linarith`, `Tactic.LinearCombination`,
`Tactic.NormNum`, `Analysis.Complex.ExponentialBounds`).

Transitive OAI closure, computed by BFS over import lines fetched
via `gh api` at the pinned rev (2026-12-19): **exactly 7 modules**,
all `module`-header files. This matches the 7 modules
`drafts/hg_discharge_plan.md` §2 records as previously built in
`~/workspace/oai-lean`. No other OAI module is needed for the
adapter; in particular **not** `Cyclic.PrimeSum`,
`Cyclic.LocalEstimate`, `Cyclic.Bridge`, or
`SpectralBound.Inequality` (those belong to the 798-module `hg`
closure, §6).

| # (build order) | Module | Upstream path (at `d8a83e95f278`) | OAI imports | Mathlib imports | Bytes |
|---|---|---|---|---|---|
| 1 | `OAI.NumberTheory.Beal.Cyclic.Cover` | `lean/OAI/NumberTheory/Beal/Cyclic/Cover.lean` | — | `Data.Fin.VecNotation`, `Analysis.SpecialFunctions.Pow.Real` | 1062 |
| 2 | `OAI.NumberTheory.Beal.Cyclic.Global` | `lean/OAI/NumberTheory/Beal/Cyclic/Global.lean` | `Cyclic.Cover` | `NumberTheory.Padics.Complex`, `Algebra.FiniteSupport.Basic` | 1853 |
| 3 | `OAI.NumberTheory.Beal.Jets` | `lean/OAI/NumberTheory/Beal/Jets.lean` | — | `NumberTheory.Padics.Complex`, `Analysis.SpecialFunctions.Pow.Real` | 1137 |
| 4 | `OAI.NumberTheory.Beal.Cyclic.Local` | `lean/OAI/NumberTheory/Beal/Cyclic/Local.lean` | `Cyclic.Cover`, `Jets` | — | 2332 |
| 5 | `OAI.NumberTheory.Beal.Jets.Valuation` | `lean/OAI/NumberTheory/Beal/Jets/Valuation.lean` | `Jets` | — | 7400 |
| 6 | `OAI.NumberTheory.Beal.Jets.Algebra` | `lean/OAI/NumberTheory/Beal/Jets/Algebra.lean` | `Jets.Valuation` | — | 9451 |
| 7 | `OAI.NumberTheory.Beal.Jets.Cast` | `lean/OAI/NumberTheory/Beal/Jets/Cast.lean` | `Jets.Algebra` | — | 1795 |

Build order above is dependencies-first (a valid topological order;
`Global`/`Local`/`Cast` are the three roots the adapter imports).
All upstream imports in these 7 files are `public import`; there are
no private OAI imports to worry about in this closure. The only
Mathlib modules the OAI closure itself needs are the four listed
(`Algebra.FiniteSupport.Basic`, `Analysis.SpecialFunctions.Pow.Real`,
`Data.Fin.VecNotation`, `NumberTheory.Padics.Complex`) — all covered
by the Mathlib cache oleans; no Mathlib source build is needed.

Same 7-module closure checks `h2_spectral_adapter_v2.lean` (identical
import block) and `h2_spectral_bridge_full.lean` (same block plus
`Mathlib.Tactic.IntervalCases`). Only `h2_spectral_hg_full.lean`
needs more (§6).

## 2. Fetch the 7 OAI sources (exact bytes, pinned rev)

Layout: sources and oleans side by side under `~/workspace/oai-lean/`
(module name = path), so one `LEAN_PATH` entry serves both. Preserve
bytes exactly (upstream line endings matter for blob-SHA checks;
`drafts/hg_discharge_plan.md` §3). Fetch is network I/O, not a Lean
check, but keep it out of any check slot anyway.

```bash
REV=d8a83e95f2784780115951f4e26343f0de305676
mkdir -p ~/workspace/oai-lean/OAI/NumberTheory/Beal/Cyclic \
         ~/workspace/oai-lean/OAI/NumberTheory/Beal/Jets
cd ~/workspace/oai-lean
for p in Cyclic/Cover Cyclic/Global Cyclic/Local Jets Jets/Valuation Jets/Algebra Jets/Cast; do
  gh api "repos/openai/math/contents/lean/OAI/NumberTheory/Beal/$p.lean?ref=$REV" \
    -H 'Accept: application/vnd.github.raw+json' \
    > "OAI/NumberTheory/Beal/$p.lean"
done
# Record provenance: upstream blob SHAs + local hashes, for the check log header.
for p in Cyclic/Cover Cyclic/Global Cyclic/Local Jets Jets/Valuation Jets/Algebra Jets/Cast; do
  echo "$p $(gh api "repos/openai/math/contents/lean/OAI/NumberTheory/Beal/$p.lean?ref=$REV" --jq .sha)"
done | tee oai-blob-shas.txt
sha256sum OAI/NumberTheory/Beal/Cyclic/*.lean OAI/NumberTheory/Beal/Jets.lean \
          OAI/NumberTheory/Beal/Jets/*.lean | tee oai-sha256.txt
wc -c OAI/NumberTheory/Beal/Cyclic/Cover.lean OAI/NumberTheory/Beal/Cyclic/Global.lean \
      OAI/NumberTheory/Beal/Jets.lean OAI/NumberTheory/Beal/Cyclic/Local.lean \
      OAI/NumberTheory/Beal/Jets/Valuation.lean OAI/NumberTheory/Beal/Jets/Algebra.lean \
      OAI/NumberTheory/Beal/Jets/Cast.lean
# Expected byte counts, in that order: 1062 1853 1137 2332 7400 9451 1795.
# Any mismatch = wrong rev or mangled bytes; stop and refetch.
```

Do not clone openai/math for this: 7 files via `gh api` is the whole
closure, and a clone invites accidentally building the 798-module
tree. (A sparse clone is the right tool only if/when the `hg`
closure build in §6 is approved.)

## 3. Mathlib cache readiness gate

Wait for the in-flight download, then verify — all before any check:

```bash
cd ~/workspace/mathlib4
git rev-parse HEAD            # must start d13f23b7; if not, checkout that rev first
cat lean-toolchain            # must name leanprover/lean4:v4.34.1
export PATH="$HOME/.elan/bin:$PATH"
lake exe cache get            # serial slot; downloads oleans, compiles nothing
echo "cache-get EXIT:$?"      # must be 0
ls .lake/build/lib/lean/Mathlib.olean \
   .lake/build/lib/lean/Mathlib/NumberTheory/Padics/Complex.olean \
   .lake/build/lib/lean/Mathlib/Analysis/Complex/ExponentialBounds.olean
ls -d .lake/packages/*/.lake/build/lib/lean   # dependency oleans (Batteries etc.)
```

If `.lake/build/lib/lean/` does not exist but `.lake/build/lib/`
does (layout drift), use whichever directory actually contains
`Mathlib.olean` in §4 and record the substitution in the log header.
Never run `lake build` in mathlib4 as a substitute for the cache:
building Mathlib from source blows the memory/time budget and is
not the pinned-artifact route the repo logs used.

## 4. LEAN_PATH assembly

One environment block, reused by every check command below. Order:
repo root first (local module imports, §6), then oai-lean, then
Mathlib, then Mathlib's dependency packages. Lean's own core library
is found via the toolchain sysroot and needs no entry.

```bash
export PATH="$HOME/.elan/bin:$PATH"
REPO="$HOME/workspace/goormaghtigh-lean"
MATHLIB_LEAN="$HOME/workspace/mathlib4/.lake/build/lib/lean"
DEPS=$(ls -d "$HOME"/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
export LEAN_PATH="$REPO:$HOME/workspace/oai-lean:$MATHLIB_LEAN${DEPS:+:$DEPS}"
lean --version   # serial slot; expect: Lean (version 4.34.1, ...)
echo "$LEAN_PATH"
```

Sanity: every entry must be an existing directory; an empty `DEPS`
is acceptable only if `ls` in §3 showed no packages directory
(cache-only layouts vary), in which case the first check that
imports a Batteries-backed tactic will fail loudly with unknown
module — treat that as an environment bug, not a proof failure,
and fix `LEAN_PATH` before re-running.

## 5. Memory and serialization discipline (~7 GB)

- One Lean process at a time, ever (agents.md). That includes the
  7 OAI module builds in §6: upstream/Tariolle build 3-wide, we do
  not. Each module build below is its own serial step; do not
  background one and start another, and do not run a check while
  `lake exe cache get` or another agent's build is running.
- `-j1` on every `lean` invocation (single-threaded elaboration).
  The adapter header records ~8 s at the old environment; with
  `-j1` expect slower, still small. Memory, not wall time, is the
  binding constraint on this VM.
- `-s65536` stack, matching the upstream replay flags recorded in
  `drafts/hg_discharge_plan.md` §3
  (`lean -j2 -s65536 -DautoImplicit=false`; we keep `-s65536` and
  `-DautoImplicit=false` for OAI module builds, drop `-j2` to `-j1`).
- Wrap every check in `timeout` + `/usr/bin/time -v` and record
  exit code and Maximum resident set size in the log. Suggested
  timeouts: 600 s per OAI module, 1800 s for the adapter (LTS CI
  budget is 30 min; a check that cannot finish in 30 min here is
  not submission-viable either).
- Pre-flight each slot: `free -h`. If available RAM is under
  ~4 GiB, wait for swarm agents to finish rather than risking
  exit 137 (OOM kill — already seen in this repo's history,
  e.g. the `decide` OOM in `h2_closed_small_52.lean` header and
  parallel-check OOM in `drafts/repo_scan_C.md` §1). An OOM-killed
  check is evidence of nothing; rerun it alone before recording
  any conclusion.
- Do not use `ulimit -v` as the memory guard: Lean's mmap-heavy
  olean loading fails spuriously under virtual-memory caps. The
  guard is serialization + `-j1` + observed RSS via `time -v`.
  If a hard cap is wanted, `systemd-run --user --scope -p
  MemoryMax=6G` around the same command is the safe form; verify
  it works on this VM with a trivial file before trusting it.

## 6. Build the 7 OAI modules, then check the adapter (serial)

Run exactly in this order, one command at a time, stopping on the
first nonzero exit. `-R` sets the module root so olean paths match
module names; oleans land beside sources under `~/workspace/oai-lean`.

```bash
# (environment from §4 already exported; free -h checked)
cd ~/workspace/oai-lean
for p in Cyclic/Cover Cyclic/Global Jets Cyclic/Local \
         Jets/Valuation Jets/Algebra Jets/Cast; do
  echo "=== build $p $(date -Is)"
  timeout 600 /usr/bin/time -v lean -j1 -s65536 -DautoImplicit=false \
    -R . -o "OAI/NumberTheory/Beal/$p.olean" \
    "OAI/NumberTheory/Beal/$p.lean" \
    > "build-$(echo "$p" | tr / _).log" 2>&1
  echo "$p EXIT:$?"
  grep -E 'error|Maximum resident' "build-$(echo "$p" | tr / _).log" || true
done
ls -l OAI/NumberTheory/Beal/Cyclic/*.olean OAI/NumberTheory/Beal/Jets.olean \
      OAI/NumberTheory/Beal/Jets/*.olean
```

Note: the `for` loop is still serial — each `lean` finishes before
the next starts. If any module fails, do not continue the loop;
the failure is either pin drift (Mathlib rev / Lean version) or
mangled source bytes (§2 byte counts), and downstream modules
would only cascade.

Then the adapter check itself, in its own slot:

```bash
cd "$REPO"
git rev-parse HEAD   # record the exact commit being checked
timeout 1800 /usr/bin/time -v lean -j1 -s65536 \
  h2_spectral_adapter.lean > h2_spectral_adapter_check2.log 2>&1
echo "adapter EXIT:$?"
grep -nE 'error|sorry|admit|native_decide' h2_spectral_adapter_check2.log || true
grep -E 'depends on axioms|Maximum resident|Elapsed' h2_spectral_adapter_check2.log
```

Expected on success: exit 0; the file's own `#print axioms` block
(end of file) prints only `[propext, Classical.choice, Quot.sound]`
for `adapter_inputs_of_sol`, `spectral_ineq`, `t_le_22`, `t_le_21`
and the section theorems, matching `h2_spectral_adapter_check.log`
from the previous environment. Any `sorryAx` in the axioms output
means not green, regardless of exit code. Record command, exit
code, log path, RSS, and commit in `STATUS.md` (main agent owns
that file; this plan does not edit it).

Identical command shape checks the other two small-closure files,
each in its own slot, after the adapter:

```bash
timeout 1800 /usr/bin/time -v lean -j1 -s65536 \
  h2_spectral_adapter_v2.lean > h2_spectral_adapter_v2_check.log 2>&1; echo "EXIT:$?"
timeout 1800 /usr/bin/time -v lean -j1 -s65536 \
  h2_spectral_bridge_full.lean > h2_spectral_bridge_full_check.log 2>&1; echo "EXIT:$?"
```

## 7. Which repo files need what (103 `.lean` files at `1c3418e`)

Classification by import lines (audited 2026-12-19):

| Class | Count | Environment needed |
|---|---|---|
| Mathlib only | 68 | Mathlib cache oleans (§3–4); no OAI, no local modules |
| Mathlib + local module imports | 25 | Mathlib cache + repo root on `LEAN_PATH` + local deps built first (below) |
| OAI small closure | 3 | §2+§6 seven modules: `h2_spectral_adapter.lean`, `h2_spectral_adapter_v2.lean`, `h2_spectral_bridge_full.lean` |
| 798-module `hg` closure | 1 | `h2_spectral_hg_full.lean` only — see below |
| FormalConjectures / OMAReductions | 4 | `lab/tree/R1.lean`, `R1.H2.R1.lean`, `R1.H2.R2.lean`, `proofs-R1.H2.R2.H1.lean` — need a formal-conjectures / open-math-agents checkout; **not** checkable in this environment |
| No imports | 2 | `lab/lean_decide_bench.lean` (core only, checkable); `trackC_wiring.lean` (draft referencing names from a file not in this branch — expect failure standalone, it is labelled UNCHECKED) |

Mathlib-only examples (68): `ct_padic2_chabauty_exact3.lean`,
`ct_phi2_formal_group.lean`, `ct_uniform_unit_selmer.lean`,
`h2_n6_chabauty.lean`, `h2_n8_chabauty.lean`,
`h2_closed_small_52.lean`, `h2_t22_finite.lean`, the `*_check.lean`
assembled files, and most `bgk*.lean` / sieve files. Imports are
already minimal (no root file uses wholesale `import Mathlib` at
this head). Check command, one file per slot:

```bash
cd "$REPO"
timeout 1800 /usr/bin/time -v lean -j1 -s65536 <file>.lean > <stem>_checkN.log 2>&1
echo "EXIT:$?"; grep -nE 'error|sorryAx' <stem>_checkN.log || true
```

Mathlib + local imports (25, e.g. `h2_trackB_closed.lean`,
`composite_certs.lean`, `h2_frontier_62_to_2000_rq.lean`): local
imports are bare module names resolved from the repo root, so each
dependency must be compiled to `<dep>.olean` in the repo root
first, in dependency order, each its own serial slot:

```bash
cd "$REPO"
timeout 1800 /usr/bin/time -v lean -j1 -s65536 -R . -o <dep>.olean <dep>.lean \
  > <dep>_build.log 2>&1; echo "EXIT:$?"
```

Two traps in this class: (a) `hensel_split` is imported by 7 files
(`composite_certs`, `composite_helpers`, `h2_trackB_closed`,
`h2_trackB_engine`, `h2_trackB_helpers`, `h2_trackB_ruleB`,
`qadic_aligned_jay`) but no `hensel_split.lean` exists in the repo
(only `hensel_split_full.lean`) — those files cannot check as-is;
use their `*_check.lean` assembled counterparts instead.
(b) `bgk4_jay.lean` imports `bgk3`, which likewise does not exist
as a file. The assembled route avoids both: `assemble_check.py`
concatenates deps + target under a single `import Mathlib`,
producing the `*_check.lean` files, which are Mathlib-only class.
Note assembled files check the concatenation, not the import
graph; record which route a log came from.

The 798-module file: `h2_spectral_hg_full.lean` additionally
imports `OAI.NumberTheory.Beal.SpectralBound.Inequality`,
`.Cyclic.LocalEstimate`, `.Cyclic.Bridge`, whose transitive closure
is 798 OAI modules / 5.9M chars (`drafts/hg_discharge_plan.md` §2;
774 of them are `Spectral.inequality` alone). Checking it here
means fetching and serially building all 798 modules — at `-j1`
under ~7 GB that is a multi-hour, disk-heavy campaign, not a
single check slot, and it must never run concurrently with
anything else. Recommendation: do **not** attempt it in this
environment without an explicit decision from Jason; the adapter
check (§6) plus the existing `h2_spectral_hg_check.log` from the
previous environment carry the claim until then, labelled as
such in STATUS.md. If it is approved later, the fetch/build order
is the BFS topological order over the three roots above (depth 56
levels per the hg plan), same per-module command as §6, one at a
time, with blob-SHA verification per file.

## 8. Failure triage (record, do not absorb)

- `unknown module` / `unknown package`: environment bug
  (`LEAN_PATH`, cache incomplete, missing local olean, or the
  `hensel_split`/`bgk3` traps). Fix environment; the run says
  nothing about the proof.
- Exit 137 / `Killed`: OOM. Rerun alone with more free RAM;
  never record as a proof failure.
- Exit 124: timeout. Record wall time and RSS; a file that times
  out at 1800 s is not green and not submission-viable.
- `error:` lines with exit 1: real check failure at this commit;
  log is the evidence, STATUS.md gets the exact statement.
- Exit 0 but `sorryAx` in axioms output: not green. The
  `#print axioms` lines already in adapter-family files make
  this visible in-log; for files without them, axiom verification
  goes in a separate scratch file per agents.md, never by adding
  `#`-commands to submission-bound files.

## 9. Reproducibility record (per check, main agent)

Each check log header / STATUS.md entry should carry: repo commit
(`git rev-parse HEAD`), Lean version, Mathlib rev `d13f23b7`,
OAI rev `d8a83e95f278` + `oai-blob-shas.txt` when OAI modules are
involved, exact command, exit code, elapsed + max RSS, log path.
That is what makes a green claim from this environment auditable
against the previous environment's logs.
