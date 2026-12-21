# Pronic + small-t — execution checklist (2026-12-20, swarm58 8/10)

Scope: this file only. No Lean/git/CAS run by author; nothing
committed/pushed/submitted. Derived solely from
`drafts/pronic_smallt_next.md` (swarm56 4/10), which remains the
single routing surface; design detail stays in the files named
per step. H2 open; no box below closes a curve, a branch, or H2
until its gate passes and a labelled field is deleted by a
checked theorem in the same edit.

Targets in `h2_spectral_bridge_full.lean` (all still labelled):

```lean
closed_small_assembly : ∀ s : RawSol, s.y ≤ 2000 →
  s.t % 2520 = 1 ∧ s.y ∈ pronic19
pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False
closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False
```

`pronic19 = [72,132,156,240,272,380,420,552,600,756,812,992,
1056,1260,1332,1560,1640,1892,1980]` (19 bases, not exponent).
Assembly W1 (fields 10→8, `drafts/assembly_w1_exec.md`) does NOT
touch these three fields; never quote W1 as small-t progress.
`BHVOddLehmerHyp` is false as quantified (Q=0): never cite,
never "closed modulo BHV". Sequence kill
`h2_pronic_universal_non_wieferich` is unconditional.

## Universal gate (every step, main only)

- [ ] Lean checks serialized, one at a time, main agent only;
      one heavy CAS at a time; minimal Mathlib imports only,
      never wholesale.
- [ ] Log self-describes: tool, exact command, START/RESULT/EXIT,
      sha pins. For Lean: exact `~/.elan/bin/lean`, log header
      with lean_path + sha + MemAvailable, reqFree=300Mi verdict.
- [ ] Axiom scratch: standard three only, no sorryAx, where the
      step requires it.
- [ ] Caps pre-registered before the run; never extended
      silently. Missing RESULT = failure even on EXIT:0.
- [ ] Mutations (where required) pre-registered with
      binding=<theorem> labels, quoted per-mutation, never bare
      "mutations EXIT:1".
- [ ] STATUS/plan/README/OBLIGATIONS updated same turn on a
      material change; estimate moves only per rejudge
      pre-registration.
- [ ] Nothing committed/pushed/submitted without Jason approval.
- [ ] Quotable whole until a field is deleted by a checked
      theorem: "pronic/small-t fields labelled, P1–P5/S1–S3
      owed". Script coverage, verifier PASS, and certify=1 each
      close nothing alone.

## Exact exec order

P1 → P2 → P3 → P4 → P5, then S1 → S2 → S3, as listed in
`pronic_smallt_next.md` §2, with its two slot exceptions:
P3 slots between checks; S1/S2 run in CAS gaps without competing
with cond2/GS heavy slots. Do not reorder within either chain:
P1 unblocks P2; S1 screen precedes any t4 halving; S2 probe
precedes Selmer/Coleman; S3 is last and gated on S1/S2 + t5 shape.

### P1. Hensel rename + extension (unblocks P2)

Files: `drafts/hensel_apply_checklist.md` (exact hunks/order).

- [ ] Extension first, then `hensel_split_full → hensel_split`,
      quad import, 3 qadic edits, per the checklist.
- [ ] Check owed (main, serialized Lean): EXIT:0 + axiom scratch
      standard three only.
- [ ] Stop rule: red base = stop, log error, no P2.
- Field touched: none of the three directly; unblocks P2 only.

### P2. General-k bridge check (38 k-split patterns)

Files: `drafts/pronic_general_k_bridge.lean.txt` (553 lines,
unchecked) → copy to `.lean` for the check.

- [ ] Copy `.lean.txt` → `.lean`; pre-register check cap and
      mutations (binding=<theorem> labels) before running.
- [ ] Check owed (main, serialized Lean): EXIT:0 with
      `PronicCollapseInputs` orientation fields still labelled.
- [ ] Quote mutation results per-mutation, never bare
      "mutations EXIT:1".
- Field touched: none deleted; feeds `pronic_large_t` (134
  patterns = 38 k-split + 88 u-order + 4 collapse survivors
  (380,5),(552,8),(600,8),(1892,11)).

### P3. BHV Q≠0 repair (discipline; slots between checks)

Files: `drafts/bhv_q_repair_patch.md` (exact hunks; repair ready,
not applied).

- [ ] Apply exact hunks; regenerate `_check` copy identically.
- [ ] Check owed (main, serialized Lean): EXIT:0, no sorryAx.
- [ ] Ceiling: pronic route still does not consume BHV after
      repair; never cite `BHVOddLehmerHyp` (false as quantified,
      Q=0).
- Field touched: none.

### P4. U-order abstract lemma → one split format gate → bulk

Files: `drafts/pronic_u_order_lean_design.md` §2.

- [ ] `u_order_abstract` per §2 (pure group theory; never
      formalise Cl(O_y)).
- [ ] Consumer template first, schema with consumer, symmetric
      ClassEq/IdealCert chain.
- [ ] Check owed (main, serialized Lean): ONE split end-to-end
      EXIT:0 before bulk 44 certs (88 u-order patterns).
- [ ] Measure decide/kernel cost vs LTS budget; chunk; no
      native_decide, no double-quote in LTS-bound files.
- Field touched: none deleted; feeds `pronic_large_t`.

### P5. Collapse survivors + assembly wiring

Files: `h2_spectral_bridge_full.lean` (BridgeInputs use site);
`h2_closed_small_assembly.lean` (absent — separate slot).

- [ ] 4 collapse survivors individually: (380,5),(552,8),
      (600,8),(1892,11); even-t routing check.
- [ ] Check owed (main, serialized Lean): supply
      `pronic_large_t` theorem at BridgeInputs use site and
      delete the field only in the same checked edit + axiom gate.
- [ ] `closed_small_assembly` discharge is a separate slot:
      needs `h2_closed_small_assembly.lean` (absent; 970/970
      script-verified only). Coverage script is not Lean evidence.
- Fields touched: `pronic_large_t` (delete only as above);
  `closed_small_assembly` only in its separate slot.

### S1. t4 cond2 vacuity screen (light, before any halving)

Files/state: v3 export, `pari_20261220_t4_selmer_v3.log` EXIT:0,
kerDim=1=threshold, certifyResult=1, cond1=1. Cond2 not run.
t4 deliberately NOT in cond2 bridge (q-refuse gate); never
hand-add t4 to bridge.

- [ ] Screen rank σ=1 + σ(D0)≠0 on the v3 export (s=1 vacuity
      screen first).
- [ ] If vacuous: record with verifier PASS + mutations
      binding-labelled (C7 template).
- [ ] If not vacuous: halving slot priced separately, cap
      pre-registered, one heavy CAS at a time.
- Field touched: none deleted; feeds `closed_small_t` t4 slice.

### S2. t3 probe → Selmer → Coleman

Files: `drafts/t3_next_exact.md` (exact steps);
`pari_20261219_t3_certify_toy2.log` — cite toy2, never toy1:
`RESULT t3_certify mode=full cert=1 clgp=1 fu=2`. Certify done;
field probe / Selmer / Coleman still owed. Route is rank-1 +
p=13 Coleman/MW-sieve, NOT Exact-3 (threshold 0, expected
kerDim=1, slack=-1 pre-registered as expected).

- [ ] Probe: cap300s, exact gp path + `</dev/null` (GP
      string-assert lesson: cut-and-compare only, no
      strsearch/strleft).
- [ ] Pin S/amb from probe output; never guess amb.
- [ ] Schema-v2 export + verifier (`--allow-over-threshold`
      expected).
- [ ] Rank + p=13 Coleman calibration (α₀-unit/c_e gate, never
      j0); sieve alone does not close.
- [ ] Missing RESULT = failure even on EXIT:0; caps never
      extended silently; one heavy CAS at a time.
- Field touched: none deleted; feeds `closed_small_t` t3 slice.

### S3. closed_small_t assembly (last)

Files/state: `h2_spectral_bridge_full.lean`; t5 kerDim=2,
certify-backed, cond2=1 prod N=900/910 verified, in bridge68+,
ceiling zone3/`closed_small_t` slice only (y>2000, 4∣y), second
kernel vector UNIDENTIFIED (never d3).

- [ ] Gate: only when t3/t4/t5 each have labelled-field
      discharge shape.
- [ ] State slice (y>2000, 4∣y) in theorem name/statement;
      t=2 leaf explicit (scope it before any discharge claim;
      do not absorb silently).
- [ ] S1a/S1b/S1c + Coleman labels per curve; t5 second-vector
      unidentified ceiling carried.
- [ ] Check owed (main, serialized Lean): delete BridgeInputs
      `closed_small_t` field only with checked theorem in same
      edit + axiom gate.
- Field touched: `closed_small_t` (delete only as above).

## Checks owed summary (main, serialized)

| Step | Check owed | Deletes a field? |
|---|---|---|
| P1 | Lean EXIT:0 + axiom scratch (standard three) | No |
| P2 | Lean EXIT:0, orientation fields labelled; per-mutation quotes | No |
| P3 | Lean EXIT:0, no sorryAx | No |
| P4 | One split end-to-end EXIT:0 before bulk 44 certs; cost vs LTS budget | No |
| P5 | Lean EXIT:0 at BridgeInputs use site + axiom gate; `closed_small_assembly` separate slot | `pronic_large_t` only, same edit |
| S1 | Vacuity screen; verifier PASS + binding-labelled mutations if vacuous, else priced halving slot | No |
| S2 | Probe cap300s → schema-v2 export + verifier → rank/p=13 Coleman (α₀-unit/c_e) | No |
| S3 | Lean EXIT:0 + axiom gate, t=2 leaf explicit | `closed_small_t` only, same edit |

## Friction footer

- Trouble: three live sheets (pronic_queue/small_t/pronic_small)
  at different states invite staffing t4 halving before its
  vacuity screen and quoting W1 as small-t progress; t3
  slack=-1 and toy1/toy2 miscites are pre-registered traps that
  recur when briefs paraphrase state. A checklist copy can
  itself go stale against `pronic_smallt_next.md`.
- Rule: `pronic_smallt_next.md` is the single routing surface
  for pronic+small-t; this checklist only expands its P1–P5/
  S1–S3 into boxes and is superseded in place when a gate
  passes. Briefs copy RESULT lines/shas verbatim and name the
  field (`closed_small_assembly`/`pronic_large_t`/
  `closed_small_t`) each slot does or does not touch.
- Expected effect: P1→P2 unblocks 38 patterns without BHV
  contamination; S1/S2 run in CAS gaps without competing with
  cond2/GS heavy slots; no field deleted on script evidence.
