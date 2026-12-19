# Repo scan C — integrating the spectral adapter into goormaghtigh-lean

Date: 2026-12-18. Read-only scan; no Lean check run. Companion skeleton:
`drafts/h2_spectral_bridge.lean.txt`.

## 1. Git / working tree state

- Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, tracking origin,
  HEAD `792abeb` ("Add LEAN-GREEN complete pronic BHV closure and 4|y
  half-period norm-±R descent (40 H2 files)"). No divergence shown.
- Uncommitted (all untracked, nothing modified):
  - `h2_spectral_adapter.lean` (1675 lines at scan time; §§10–11
    inactive_N/light_D integrated, primeSum_lower + assembly still in
    drafts — file is mid-integration, header status text is stale:
    still says "~8s" and "Remaining: inactive_N, light_D, primeSum_lower")
  - `h2_spectral_adapter_check.log`, `h2_spectral_tail_audit.md`,
    `h2_cyclic_signatures.md`, `drafts/` (assembly, inactive_N,
    light_D, primeSum_lower, prime_sum_sums, score_bound drafts)
- Repo convention (README §12): commit before check and after green,
  detailed message + README update, fetch-first (another agent shares
  the GitHub; no force-push, no clobber). Checks serial, one at a time
  (parallel checks OOM, exit 137).

## 2. Build infrastructure: there is no Lake project in this repo

- No `lakefile.*`, no `lean-toolchain`, no `lake-manifest.json`
  anywhere in the tree (searched to depth 3). The repo is a flat pile
  of standalone `.lean` files at root (~150, `h2_*.lean` naming) plus
  `lab/` (notes + `lab/tree/` reduction files), `submission/`
  (Left-to-Solve reduction package), `openai/` (a .tex).
- Files are checked standalone from an *external* formal-conjectures
  checkout: `lake env lean ~/workspace/goormaghtigh/<file>.lean > log`,
  then grep log for `error`/`sorryAx`/axioms (README §12).
- Cross-file imports are by bare module name matching filename
  (e.g. `import h2_pronic_universal` in `h2_pronic_complete_bhv.lean`),
  resolved via LEAN_PATH root = repo root. `assemble_check.py`
  concatenates deps+target under a single `import Mathlib`, stripping
  import/#print lines — the `_check.lean` files are such concatenations.
- Import style: overwhelmingly `import Mathlib` (full). The adapter's
  minimal-import style (Jason's preference) is *not* repo convention;
  it is compatible though — nothing forces `import Mathlib`, and
  minimal imports check faster. Keep adapter as-is; do not "fix" it to
  match repo style.
- No module system (`module`/`public import`) in repo files. The OAI
  modules *do* use it. That is fine for importing them as oleans, but
  they cannot be concatenated by `assemble_check.py` (it strips only
  lines starting `import `, not `module`/`public import`, and module
  files must be compiled as modules with `-R` root). So the adapter
  check path is necessarily the oai-lean LEAN_PATH route
  (`~/workspace/build_adapter.sh`), not the repo's assemble route.

## 3. Pins: adapter vs repo vs submission

| | Lean | Mathlib | extra |
|---|---|---|---|
| Adapter check | 4.34.1 | `d13f23b7` cache oleans in `~/workspace/mathlib4` | OAI modules @ openai/math `d8a83e95f278`, vendored+built in `~/workspace/oai-lean` |
| Repo H2 files (README) | v4.34.1 | formal-conjectures checkout (rev not recorded in repo) | — |
| Submission package (MANIFEST) | v4.33.1 | formal-conjectures checkout | parent OMAReductions modules only exist post-merge |

- Lean version agrees (4.34.1) between adapter and repo checks. Good.
- Mathlib rev for repo checks is *not pinned anywhere in the repo* —
  it is whatever the external formal-conjectures checkout has. The
  adapter was checked against `d13f23b7`. Risk: if the
  formal-conjectures Mathlib differs, adapter may not check there
  (lemma renames). Mitigation: record the adapter's exact pins in its
  header (done) + README index entry; treat `~/workspace/mathlib4` +
  oai-lean as the adapter's canonical check environment, documented in
  a check script committed to the repo (see §5).
- Submission pin 4.33.1 is *older* than everything else; MANIFEST
  already records a rename breakage at 4.33.1. The adapter (and OAI
  modules, which need 4.34.1-era Mathlib) almost certainly does not
  check at 4.33.1. Do not target the submission pin for the adapter;
  if a Left-to-Solve reduction ever embeds the spectral tail, that is
  a separate porting problem (see §7).

## 4. LEAN-GREEN criteria and where the adapter stands

README status labels: LEAN-GREEN = kernel-checked, log independently
grepped for `error`/`sorry`, standard axioms only
(propext/Classical.choice/Quot.sound). Headline also claims
"0 `nlinarith` in new modules" for the 40 H2 files.

Adapter status vs criteria:
- Axioms: clean on all theorems checked so far (per main agent logs).
- `sorry`: none in code (only the word in header).
- **`nlinarith`: used 5 times** in the adapter. This breaks the
  README's "0 nlinarith in new modules" headline claim if the adapter
  is counted among H2 files. Options: (a) replace the 5 uses
  (likely mechanical: `linarith`/`positivity`/explicit hints), or
  (b) scope the README claim. (a) is preferable and probably cheap;
  flag for main agent before claiming LEAN-GREEN.
- Conditionality: even fully assembled, conclusion is conditional on
  `hg : Global Shape.Local` until §7 below lands. Repo label for that
  is CONDITIONAL (labelled hypothesis field/argument, not axiom) —
  same status as Zone 3/4 files. Honest label: "LEAN-GREEN modulo
  labelled hypothesis `hg`" once primeSum_lower+assembly check clean.

Credit conventions: README header: "**Credit: Gemini (Google) Neon
High — theorem guidance.** Include this credit in every submission
derived from this document. Lean formalisation, audits, and check
verification by Muse (Muse Spark) and Antigravity for Jay."
Adapter header already carries the Gemini credit plus OpenAI/Tariolle
credits. Keep all three in any derived file/commit message.

Naming: root files `h2_<topic>.lean`, checks `h2_<topic>_check<N>.lean`
+ `.log`, queue in `h2_check_queue.md`, index in README §12.
`h2_spectral_adapter.lean` at root already fits perfectly. Suggested
companions: `h2_spectral_bridge.lean` (leaf bridge, §6),
`h2_spectral_hg.lean` (hg discharge, §7), check logs
`h2_spectral_adapter_check<N>.log` (current single log should be
renumbered/kept as latest), queue entry appended to `h2_check_queue.md`.

## 5. Integration plan (adapter into repo)

1. Finish in-flight integration (primeSum_lower draft + assembly
   draft), serialized checks by main agent only.
2. Replace 5 `nlinarith` uses or explicitly scope README claim.
3. Update adapter header status (lines, check time ~30s not ~8s,
   remaining = hg only, pins, credit lines intact).
4. Commit adapter + audit + signatures + check log (fetch-first;
   detailed message; Gemini/OpenAI/Tariolle credits). Add README §12
   index entry + `h2_check_queue.md` entry. Do not commit `drafts/`
   scratch once integrated (or commit under `lab/` if history wanted —
   repo precedent: lab/ holds audits/notes; drafts are working paper,
   recommend deleting after integration, keeping audit+signatures).
5. Commit a check script, e.g. `h2_spectral_check.sh`, capturing the
   exact environment: elan Lean 4.34.1, Mathlib `d13f23b7` oleans,
   OAI module build order (Cover, Jets, Jets/Valuation, Algebra,
   Cast, Cyclic/Global, Cyclic/Local, + Cyclic/PrimeSum if
   primeSum_lower draft's import is adopted), LEAN_PATH assembly,
   serial single check, log grep. Currently this lives only in
   `~/workspace/build_adapter.sh` (outside repo, and stale: it does
   not build Jets/* submodules or PrimeSum). Without this, the
   adapter is not reproducible from the repo alone — biggest
   integration gap.
6. Vendor OAI sources? See §7.

## 6. Bridge: repo leaves → Sol slice → t ≤ 22

Desk letters everywhere below: y small base, x large base,
x²+x+1 = R_{2t}(y). Adapter `Sol`: 2000<y, 4∣y, y%12∈{0,8}, 6≤t,
(y-1)(x²+x+1) = y^{2t}-1.

Repo state (README/audit): y≡2 (mod 4) all t closed; y≤2000 closed;
open remainder 4∣y, y>2000, t≥6. Note y%12=4 is impossible on a
solution (y≡1 mod 3), so y%12∈{0,8} is exactly the surviving 4∣y
slice — but this implication must be proved in the bridge, not assumed:
from heq mod 3, or from leaf hypotheses.

Leaf connection (`lab/tree/R1.H2.R1.lean`, namespace
OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1):
- Leaf H1: y%6=0, t≥3, preloaded constraints. Intersection with
  4∣y, y>2000, t≥6 gives y%12=0 part of Sol slice.
- Leaf H2: y%18=2, t≥7, t%6=1, every divisor of t ≡1 mod 6, y≥20,
  ¬IsSquare(y-1), etc. Intersection with 4∣y gives y%12=8
  (indeed y≡20 mod 36), t∈{7,13,19} once t≤21.
- Parent target `lab/tree/R1.lean` H2: ∀ x y n, 2≤x→2≤y→x≠y→3≤n→
  Even n → repunit x 3 = repunit y n → repunit x 3 = 31 ∨ = 8191.

Bridge lemmas needed (skeleton in drafts/h2_spectral_bridge.lean.txt):
1. `sol_of_repunit`: repunit x 3 = repunit y (2t), y>1 ⇒
   (y-1)(x²+x+1) = y^{2t}-1. (repunit def is Finset.sum; geometric
   sum identity. Note lab/tree files use Goormaghtigh.repunit from
   FormalConjectures; submission/check stubs it locally. Bridge file
   in repo root should avoid FormalConjectures import if possible —
   state bridge over the equation directly, and a thin repunit
   corollary where the import exists.)
2. `sol_of_leaf_H1` / `sol_of_leaf_H2`: leaf hyps + 4∣y + 2000<y +
   6≤t + equation ⇒ Sol (mod-12 arithmetic by omega; heq from (1)).
3. `t_le_22_of_leaf` corollaries: hg + leaf hyps + slice ⇒ t≤22;
   H2 leaf + log y ≥ 8.2 ⇒ t≤21 ⇒ t∈{7,13,19} (divisor condition).
4. Honesty boundary in doc comment: this bounds t, does not close
   H1/H2 leaves; fixed-t curves t=6..22 (H1 side) and t∈{7,13,19}
   (H2 side) remain; composite t does not pull back to lower curves.

The bridge does not need the leaves' Jacobi/cube hypotheses at all —
only y%6=0 (H1) resp. y%18=2, t≥7 (H2) plus equation. Keep bridge
hypotheses minimal so it also applies to any future leaf refinement.

## 7. hg discharge integration

`hg : Global Shape.Local` via
`global_of_spectral @Spectral.inequality localBridge`
(openai/math d8a83e95f278). Currently oai-lean vendors only 7 modules
(Cyclic/Cover, Global, Local; Jets + Valuation/Algebra/Cast) — the
adapter's closure. hg's closure (Spectral.inequality + localBridge)
is being mapped by the hg-plan swarm agent; expect it to be much
larger (the spectral inequality proof itself).

Options:
- (a) Vendor OAI sources into repo, e.g. `oai/OAI/NumberTheory/Beal/…`
  at pinned rev with blob SHAs recorded, build with `lean -R oai`
  in check script. Self-contained, reproducible, but potentially
  thousands of lines of third-party code in repo; check upstream
  license/attribution requirements before vendoring (openai/math —
  verify LICENSE; credit in header regardless).
- (b) Lake dependency on openai/math at pinned rev. Repo has no
  lakefile; adding one changes repo build story for all files and
  risks breaking the formal-conjectures-based check flow. Not
  recommended as first step.
- (c) Keep hg as labelled hypothesis (CONDITIONAL status, repo
  precedent Zones 3–4) and document discharge path. Zero integration
  cost; conclusion honestly conditional.
Recommendation: (c) now; (a) when hg closure size is known and if
license permits; never (b) without Jason deciding to Lake-ify repo.
For Left-to-Solve submission: reduction files must prove
H1→…→Hk→parent with 2–4 leaves (lint-enforced, per MANIFEST);
embedding the spectral tail would mean vendoring OAI closure into a
single submission file at Lean 4.33.1 pin — likely infeasible/heavy.
Realistic submission vehicle: a reduction whose leaves are the
fixed-t curves t≤22 (spectral bound proved in main, hg as... no —
submission main must be unconditional modulo leaves only; hg would
have to be proved in-file or become a leaf, and a leaf "Global
Shape.Local" is not a Goormaghtigh-shaped statement the desk would
accept as progress?). Flag for Jason; do not promise submission route.

## 8. Risks / open items

1. Reproducibility: check env (Mathlib d13f23b7 + oai-lean) lives
   outside repo; commit check script + pin record (§5.5).
2. `nlinarith` ×5 vs README headline (§4).
3. Adapter header stale mid-integration; update before commit.
4. Mathlib rev drift vs formal-conjectures checkout (§3).
5. OAI vendoring license + closure size unknown until hg plan lands.
6. Submission pin 4.33.1 incompatibility (§3, §7).
7. Concurrent agent on GitHub: fetch-first, no clobber (README §12).
8. primeSum_lower draft needs Cyclic/PrimeSum module built in
   oai-lean (not yet vendored there) — build script must grow.
9. Bridge repunit/FormalConjectures import boundary (§6.1).
