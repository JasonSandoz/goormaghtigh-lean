# Finish φ (t10 prototype) — 2026-12-21

## State (disk-verified this sheet)

- Split bridge emitted: `drafts/h2_phi_t10_bridge.lean` 644 lines /
  22781B, sha256 `e98d6cac…`, generator `--check` byte-identical PASS
  (`drafts/gen_phi_t10_split_20261220.log`). Per-row `row_ok_2,3,6,9,0,1,7,8,5,4`
  cheap-first, `ker_trivial`/`ker_trivial_rows` present.
- Lean check of split bytes: **not completed** — log
  `drafts/check_20261220_phi_t10_split.log` has only START + sha +
  MemAvailable 2087820 kB, no EXIT. Monolith predecessor OOM-killed
  EXIT:-9 (~5.7–6.0 GiB peak). Emitted ≠ checked; zero φ claim moves
  (no δ_unit/δ_class/GRH de-conditioning from φ until EXIT:0 + axioms).
- Generator `drafts/gen_phi_bridge.py` 1693 lines sha256 `5d2bbc60…`.

## Finish order (main agent only, serialized Lean)

1. Pre-flight: re-read MemAvailable at launch minute; quiesce swarm/CAS;
   confirm sha `e98d6cac…` unchanged; do not lower gate silently.
2. One serialized check of split file via `h2_check.sh`, log with
   START/sha/MemAvailable/EXIT/elapsed/peak RSS. Cap pre-registered;
   EXIT:-9/124 at `row_ok_4` = inconclusive (split localisation worked),
   not a math failure — then further split row 4 (symbolMask over ten
   unitCoeffs2) or Jason mem-gate decision; do not retry same shape.
3. On EXIT:0: axioms scratch check (standard only, no `#` in file),
   mutations M1–M6 per `drafts/phi_m1_m6_mutation_card.md` (binding
   failures expected; non-binding = flag, not claim).
4. Only then: fold into STATUS/plan/README/OBLIGATIONS/status sheet same
   turn, stating exactly what φ proves (t10 δ_unit finite layer) and
   what it does not (δ_class still unbounded; σ needs δ_class=0;
   any GS bound conditional on unproved 2-tower finiteness).
5. Rollout to other t only after t10 template passes end-to-end;
   per-t generator parameters + measured peak recorded before launch.

## Do not

- Quote φ/t10 as checked/closed from `--check` PASS or START log.
- Run Lean check from subagent / parallel with CAS.
- Hand-edit emitted bridge; regenerate via generator + `--check`.

## Friction footer

- Trouble: status sheets lag disk (split emitted after swarm66 title;
  check log START-only reads as in-flight forever). Rule: φ claims cite
  sha + EXIT line from log, never sheet title; START without EXIT =
  not checked, relaunch decision by main with fresh mem read.
- Trouble: monolith OOM burned slot. Rule: generated decide-heavy files
  ship per-row split + cheap-first order before first Lean slot.
