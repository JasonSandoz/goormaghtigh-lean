# Pronic + small-t wiring — exact next steps (2026-12-20, swarm56 4/10)

Scope: this file only. No Lean/git/CAS run by author; nothing
committed/pushed/submitted. Supersedes routing in
`pronic_small_next.md` / `pronic_queue_next.md` / `small_t_next.md`
only where state moved; design detail stays there and in
`t3_next_exact.md`, `assembly_w1_exec.md`. H2 open; nothing here
closes a curve, a branch, or H2.

## 0. Targets (labelled fields, `h2_spectral_bridge_full.lean`)

```lean
closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
  s.t % 2520 = 1 ∧ s.y ∈ pronic19
pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False
closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False
```

- `pronic19 = [72,132,156,240,272,380,420,552,600,756,812,992,
  1056,1260,1332,1560,1640,1892,1980]` (19 bases, not exponent).
- Assembly W1 (fields 10→8) does NOT touch these three fields;
  they stay labelled after W1. Do not quote W1 as small-t progress.
- `BHVOddLehmerHyp` is false as quantified (Q=0); never cite,
  never "closed modulo BHV". Sequence kill
  `h2_pronic_universal_non_wieferich` is unconditional.

## 1. State (verified from logs/exports, 2026-12-20)

Pronic: `pronic_large_t` NOT discharged. 134 patterns =
38 k-split + 88 u-order + 4 collapse survivors
(380,5),(552,8),(600,8),(1892,11). General-k bridge
(`pronic_general_k_bridge.lean.txt`, 553 lines) unchecked;
hensel rename/extension not applied; BHV Q≠0 repair ready,
not applied (discipline only, route does not consume BHV).

Small-t:
- t3: certify done — `RESULT t3_certify mode=full cert=1 clgp=1
  fu=2` (`pari_20261219_t3_certify_toy2.log`; cite toy2, never
  toy1). Field probe / Selmer / Coleman still owed. Route is
  rank-1 + p=13 Coleman/MW-sieve, NOT Exact-3 (threshold 0,
  expected kerDim=1, slack=-1 pre-registered as expected).
- t4: v3 export kerDim=1=threshold, certifyResult=1, cond1=1
  (`pari_20261220_t4_selmer_v3.log` EXIT:0). Cond2 not run;
  s=1 vacuity screen first, halving only if screen fails.
  t4 deliberately NOT in cond2 bridge (q-refuse gate).
- t5: kerDim=2, certify-backed, cond2=1 prod N=900/910 verified,
  in bridge68+. Ceiling: zone3/closed_small_t slice only
  (y>2000, 4∣y), second kernel vector UNIDENTIFIED (never d3).
- t=2 leaf: scope explicitly before any `closed_small_t`
  discharge claim; do not absorb silently.

## 2. Serial queue (main only; Lean serialized, one heavy CAS)

### P1. Hensel rename + extension (unblocks P2)
Per `hensel_apply_checklist.md`: extension first,
`hensel_split_full → hensel_split`, quad import, 3 qadic edits.
Minimal Mathlib imports only. Gate: serialized Lean EXIT:0
(exact `~/.elan/bin/lean`, log header with lean_path + sha +
MemAvailable, reqFree=300Mi verdict) + axiom scratch standard
three only. Red base = stop, log error, no P2.

### P2. General-k bridge check (38 k-split patterns)
Copy `.lean.txt` → `.lean`, serialized check cap pre-registered.
Gate: EXIT:0 with `PronicCollapseInputs` orientation fields
still labelled; mutations pre-registered with binding=<theorem>
labels, quoted per-mutation, never bare "mutations EXIT:1".

### P3. BHV Q≠0 repair (discipline, slots between checks)
Exact hunks `bhv_q_repair_patch.md`; regenerate `_check` copy
identically. Gate EXIT:0, no sorryAx. Pronic route still does
not consume BHV after repair.

### P4. U-order abstract lemma → one split format gate → bulk
`u_order_abstract` per `pronic_u_order_lean_design.md` §2
(pure group theory; never formalise Cl(O_y)). Then ONE split
end-to-end (consumer template first, schema with consumer,
symmetric ClassEq/IdealCert chain) EXIT:0 before bulk 44 certs.
Measure decide/kernel cost vs LTS budget; chunk; no
native_decide, no double-quote in LTS-bound files.

### P5. Collapse survivors + assembly wiring
4 survivors individually; even-t routing check; then supply
`pronic_large_t` theorem at BridgeInputs use site and delete
field only in the same checked edit. `closed_small_assembly`
discharge needs `h2_closed_small_assembly.lean` (absent;
970/970 script-verified only) — separate slot, coverage script
is not Lean evidence.

### S1. t4 cond2 vacuity screen (light, before any halving)
Screen rank σ=1 + σ(D0)≠0 on v3 export; if vacuous, record
with verifier PASS + mutations binding-labelled (C7 template);
if not, halving slot priced separately, cap pre-registered,
one heavy CAS at a time. Never hand-add t4 to bridge.

### S2. t3 probe → Selmer → Coleman (per t3_next_exact.md)
Probe cap300s exact gp path + `</dev/null` (GP string-assert
lesson: cut-and-compare only, no strsearch/strleft); pin S/amb
from probe output, never guess amb. Schema-v2 export +
verifier (`--allow-over-threshold` expected). Rank + p=13
Coleman calibration (α₀-unit/c_e gate, never j0); sieve alone
does not close. Missing RESULT = failure even on EXIT:0;
caps never extended silently.

### S3. closed_small_t assembly
Only when t3/t4/t5 each have labelled-field discharge shape:
state slice (y>2000, 4∣y) in theorem name/statement, t=2 leaf
explicit, S1a/S1b/S1c + Coleman labels per curve, t5 second
vector unidentified ceiling carried. Delete BridgeInputs field
only with checked theorem in same edit + axiom gate.

## 3. Acceptance / ceilings

- Every gate: log self-describes (tool, command, START/RESULT/
  EXIT, sha pins), docs STATUS/plan/README/OBLIGATIONS updated
  same turn, estimate moves only per rejudge pre-registration.
- Quotable whole: "pronic/small-t fields labelled, P1–P5/S1–S3
  owed" until a field is deleted by a checked theorem.
  Script coverage, verifier PASS, and certify=1 each close
  nothing alone.
- Nothing committed/pushed without Jason approval.

## Friction footer

- Trouble: three live sheets (pronic_queue/small_t/pronic_small)
  at different states invite staffing t4 halving before its
  vacuity screen and quoting W1 as small-t progress; t3
  slack=-1 and toy1/toy2 miscites are pre-registered traps that
  recur when briefs paraphrase state.
- Rule: this sheet is the single routing surface for
  pronic+small-t; supersede in place when a gate passes;
  briefs copy RESULT lines/shas verbatim and name the field
  (`closed_small_assembly`/`pronic_large_t`/`closed_small_t`)
  each slot does or does not touch.
- Expected effect: P1→P2 unblocks 38 patterns without BHV
  contamination; S1/S2 run in CAS gaps without competing with
  cond2/GS heavy slots; no field deleted on script evidence.
