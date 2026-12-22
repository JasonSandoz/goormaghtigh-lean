# Lane125_8 pronic/small-t wiring (label-shrinking, closes nothing)

2026-12-22, head `d2e1946` verified (branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`). No commit, no
local Lean. Owned: `drafts/lane125_8_pronic.{lean,py,log,md}`.
Verdict: H2 OPEN, closes=0, delta_paid=0 this lane (t9 only),
fields=6 unchanged, judgement ~86%/~60% unchanged. New shard is
Lean-UNCHECKED (no-commit lane; GHA guard refuses uncommitted
target) — dispatch below after commit. Fields impact: none
unless/until that slot EXIT:0 + standard axioms, and even then
no field is discharged (labels remain, see below).

## What changed vs lane124

- `h2_free_kills.lean:96` now `Nat.prime_three` at d2e1946 —
  lane124/assembly blocker fixed on ref; the topo chain below
  should now reach the target (quad+small_bases were EXIT:0,
  free_kills was the failure point).
- Pronic route switched to bridge-doc preferred route
  (bridge:3116-3122 "NOT BHV"): checked unconditional
  `h2_pronic_universal_non_wieferich` instead of BHV/Matveev.
  Both external labels eliminated; sole remaining pronic label
  is the owed m=1 `PronicSeqBridgeHyp`.

## Shard `drafts/lane125_8_pronic.lean`

Imports `h2_pronic_universal` + `h2_free_kills` only.
`PronicRawSol`/`pronic19` verbatim copies (gate-checked).
No sorry/native_decide/admit; `#print axioms` x5.

1. `pronic19_witness` (proved, finite): each of 19 bases
   `y=k(k+1)`, k=8..44, explicit non-Wieferich prime
   p∣2k+1, p∈{3,5,7,17,23,31,41,47,71,73,79,89}, by
   witness+`decide` (largest check ¬89²∣2^88−1).
2. `pronic_large_t_of_seq_bridge`: `PronicSeqBridgeHyp`
   (LABELLED, owed orientation bridge; quantified over given
   k — deviation from lane124 ∃k form, same content, avoids
   pronic-root uniqueness lemma) ⇒ exact `pronic_large_t`
   field shape, via (1) + universal kill; M-identity
   (4y+1)(y−1)=(2k+1)²(y−1) by `ring`.
3. `rawsol_repunit` (proved): RawSol heq ⇒
   `x^2+x+1 = GoormaghtighH2Free.repunit y (2t)` via
   `sub_one_mul_repunit_add_one` + cancellation + omega.
4. `closed_small_t_of_zone3`: `Zone3Hyp` (LABELLED, exact
   zones-master:120-122 shapes t3/t4/t5, all-y, OPEN) ⇒ exact
   `closed_small_t` field shape. Ceiling: labels stronger
   than the 2000<y, 4∣y slice (hypotheses unused); t3 open,
   t4/t5 finite layers slice-only — NOT a discharge.
5. `small_y_false_of_assembly`: `closed_small_assembly`
   shape + seq-bridge label ⇒ no solution y≤2000
   (t%2520=1, t≥3 ⇒ t≥2521 by omega, then (2)).

Gate `drafts/lane125_8_pronic.py` → `.log` EXIT:0: fields6=1
[hg, closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B], pronic19_match=1, rawsol_match=1,
witnesses19=1 (recomputed incl. pow(2,p−1,p²)≠1),
zone3_shapes=1, both field shapes verbatim, no_sorry=1,
axioms5=1. Import-graph topo for repo_deps verified from
`^import` lines this lane.

Risks on first GHA check (unchecked shard): `decide` for
`Nat.Prime p` instance + ¬p²∣2^(p−1)−1 kernel reduction at
p=89; `dsimp only` zeta-reducing the `let` in universal-kill
conclusion; omega atom abstraction in `rawsol_repunit`.
Each is local/one-line fixable; none affects label accounting.

## Next (coordinator, after commit)

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane125_8_pronic.lean -f repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean h2_free_kills.lean hensel_split.lean qadic_aligned_jay.lean h2_trackB_engine.lean h2_trackB_ruleB.lean h2_pronic_universal.lean" -f inner_timeout_seconds=1800 -f timeout_minutes=90
```
Acceptance: slot.log RESULT+EXIT:0, axioms standard-only x5.
Then pronic label = seq bridge only (staff m=1 orientation
bridge / collapse survivors, not another pronic audit);
small-t label = Zone3Hyp (t3 + t4/t5 theory wiring).
Lane124 BHV/Matveev shard superseded for pronic purposes.

RESULT lane125_8_pronic head=d2e1946 fields=6 pronic_route=universal_non_wieferich+seq_bridge_label_only bhv_label=0 matveev_label=0 witnesses19_proved_in_shard small_t_route=zone3_label_only rawsol_repunit_proved_in_shard small_y_composition=1 lean_checked=0 gate_EXIT=0 closes=0 delta_paid=0
EXIT:0 gate; Lean unchecked pending dispatch above

## Friction footer
- Trouble: lane124 wired BHV route that bridge doc explicitly
  warns against ("NOT BHV", repaired-Q form aside), while the
  preferred unconditional universal kill sat unused; also
  no-commit lanes still cannot GHA-check new shards, so
  decide/dsimp/omega risks ride to first slot.
- Rule: pronic wiring uses universal kill + seq-bridge label
  only; BHV/Matveev shards are fallback history, not the
  integration path. Coordinator dispatches exact command
  same cycle as commit.
- Measure: slot EXIT:0 + standard axioms x5 folded, else
  shard stays unchecked-labelled and fields stay 6.
