# H2 pronic general-k bridge — exact check card (2026-12-21)

Artefact: `drafts/pronic_general_k_bridge.lean.txt`, 555 lines, 36 theorems,
sha256 `5c124c4c94fe54c96e28f3e16ac6d6a5b4929e8f2a6bae6fa6aa52a8c276b2e5`.
Status: **UNCHECKED draft**. No `h2_pronic_bridge.lean` exists yet.
No Lean/git/CAS run for this card.

## What it proves (once checked)

General-k closed forms for pronic `y = k(k+1)`, `m = 1`:
`pronicPsi/pronicPhi/pronicEta0/pronicPsi0` (parity-case defs, no ediv),
their y-coords/norms/trace, `eta0·alpha`, `psi0·alpha²`, pos-side pinning
`phi (root0 y) eta0 = k²`, `phi (root0 y) psi0 = k²(k²−k−1)`
(conjugate side unit mod k: `k³+k²−1`), plus two consumers:

- `pronic_bridge_of_orientation (hk : 2 ≤ k) (inp : PronicCollapseInputs k ℓ x)`:
  `(Psi · Phi^ℓ).y = 1 ∨ = −1` at `t = 2ℓ+1`, via `h2_ruleB_collapse_core`.
- `pronic_no_sol_of_orientation`: + prime `p ∣ 2k+1`, non-Wieferich
  `¬ p² ∣ 2^(p−1) − 1`, `1 ≤ ℓ` ⇒ `False`. No BHV consumed.

Imports (minimal, as drafted): `Mathlib.Tactic.Ring`,
`Mathlib.Algebra.Ring.Parity`, `h2_pronic_universal`. Credit line in header:
Gemini (Google) Neon High — keep verbatim in the promoted file.

## What it does NOT prove

Orientation dispatch. `PronicCollapseInputs` fields stay labelled:
`hN`, `hR`, Hensel fields (`hCA0/hCB0/hC4m/hC8m` poly+congr),
`hEta0_A`, `hPsi0_A`, and the dispatch itself `hA_mem`/`hB_mem`
(k-split pattern certs; conjugate via `gamma ↦ conj gamma`).
Dischargers owed: `hensel_lift` (k∣y, k+1∣y), `norm_eq_phi_mul`
coprimality, 134-pattern dispatch (38 k-split + 88 u-order + 8 collapse).
Even-t pronic not covered. Nothing here closes `pronic_large_t` alone;
BHV as quantified is false (Q=0) and must not be cited for this route.

## Blocker before the check slot (verified 2026-12-21)

`hensel_split.lean` still does not exist; only `hensel_split_full.lean`.
Root files import `hensel_split` (`composite_certs.lean:4`,
`composite_helpers.lean:7`, `h2_trackB_closed.lean:7`), so any check
touching that chain fails at import, not in the draft. Rename/extension
(`drafts/pronic_hensel_exact.md`) is step 1; this card is step 2 in
`drafts/finish_pronic.md` order. Do not spend a serialized Lean slot
before the rename lands and its own check is EXIT:0.

## Exact slot (main agent only, serialized, mem gate B+D)

Pre-flight: MemAvailable ≥1024 MiB + SwapFree ≥512 MiB at launch minute,
logged; one Lean check at a time; swarm quiesced.

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/pronic_general_k_bridge.lean.txt   # must be 5c124c4c…
cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean
./h2_check.sh h2_pronic_bridge.lean drafts/check_20261221_pronic_bridge.log
```

Acceptance, conjunctive: log shows EXIT:0; axioms printed in scratch
only (never in file) = standard subset of
{propext, Classical.choice, Quot.sound}, no sorryAx; header
"DRAFT, UNCHECKED" replaced same turn with check log + sha;
STATUS/plan/OBLIGATIONS/README/status sheet folded same turn.
Anything less = still unchecked; do not quote theorem names as proved.

## Predicted first-check failures (from draft footer, in order)

1. simp closing `(2m)/2`, `((2m+1)−1)/2` in parity S2 lemmas.
2. `dsimp [phi]` unfolding (plain def in GoormaghtighHensel).
3. `linarith` on `hy_eq` after `dsimp [QuadElt.mul]` (powElt y-atom).
4. ext/dsimp goal shape for alphaElt lemmas.
Verified in Mathlib source by drafter: `Nat.even_or_odd'`
(Algebra/Ring/Parity.lean:275), `Nat.coprime_self_add_right` direction
(Data/Nat/GCD/Basic.lean:118) — re-verify only if those lines error.
Fixes stay inside `h2_pronic_bridge.lean`; if a fix needs a new import,
add the single module, never wholesale Mathlib. False-quantification
check on any hypothesis touched (`hk`, `hℓ`, `hnw` are load-bearing:
ℓ=0 / Wieferich p / k<2 must each break the kill).

## After EXIT:0

Next pronic steps unchanged: BHV Q≠0 repair (claim discipline only),
u-order ClassEq lemma, one-split format gate, bulk 44 certs,
4 collapse survivors, assembly wiring + even-t routing.
This bridge discharges no `BridgeInputs` field by itself.

Friction: draft sat unchecked behind a module rename while finish
sheets re-listed it as "553-line draft" (now 555) with no sha — stale
counts masquerade as state. Rule: every unchecked-draft card opens
with path + line count + sha256 + blocker existence re-verified at
write time; a check slot is never booked against an unrenamed import.
