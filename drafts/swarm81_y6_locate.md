# swarm81 7/10 — Y6 locate-on-main plan + port checklist

Date: 2026-12-21. Scope: this file only. No Lean/git/fetch/push/heavy/
dispatch run for this sheet. Parent: `drafts/swarm80_yuan_y5y6.md` §0–1
(Y6 = Y6a micro-lemma + Y6b port of 484-line R1.H1.R2.H1 proof, absent
from this tree), `drafts/swarm79_yuan_y0.md` (Y0 defeq, expected-not-
checked), `drafts/swarm78_yuan_r1h1_outline.md` §3 row Y6.
R1.H1 unproved-hypothesis list unchanged: {Y7 Le lemma, Y6b-unported}.
This sheet discharges nothing; it is the executable locate plan so the
agent with fetch/main access (main/Jason-approved only) does not
re-search or reconstruct. All repo claims below are from files
read/grepped this run; nothing re-checked in Lean, nothing fetched.

## 0. Skeleton / verdict up front

- [ ] §1 Exact artefact to locate (name, statement, author, size)
- [ ] §2 In-tree citations + absence re-verified this run
- [ ] §3 Locate sequence (read-only, approval-gated fetch)
- [ ] §4 Port checklist (statement/imports/lint/axioms/credit)
- [ ] §5 Consumption wiring Y6a+Y6b → Y11 (no-gap check)
- [ ] §6 Failure branches + quote discipline
- Friction footer + FOLD: line at end.

FOLD: (filled §7 — one line for STATUS fold; do not quote Y6 as
landed until §4 all ticked + serialized check log exists.)

## 1. Exact artefact

- Filename as cited: `lab/tree/proofs-R1.H1.R2.H1.lean`, 484 lines,
  author @mjkang-estrella, namespace/name `OMA.solution` proving an
  `OMA.R_..._R1_H1_R2.H1` def (swarm80 §1.2; exact def name to pin
  verbatim on locate — do not guess the middle segments).
- Leaf: R1.H1.R2.H1, y=2 case. Proved statement (tree map, via
  swarm80 §0.1 — copy, do not paraphrase into (x=5∨x=90) form):
  `∀ x n, 3≤x → 5≤n → Odd n → n≠5 → n≠13 → x²+x+1 = 2^n-1 → False`.
- Provenance label in-tree: "a=2 Ramanujan–Nagell" (trackC).
  Banwait 2026 port (jay-roadmap) is a duplicate route — value is
  H2 a=2 + template only; do NOT staff Banwait for Y6 (swarm80 §1.2).

## 2. Evidence in this tree (re-verify, don't trust this sheet)

TODO fill from greps this run: lab/tree listing, trackC + jay-roadmap
citation lines, reduction_tree_map line, acceptance lint list,
check_env importability note.

## 3. Locate sequence

TODO: approval gate, ref/sha recording, def+proof both, fallback
search keys if filename moved.

## 4. Port checklist

TODO: statement byte-shape, Nat-vs-Int subtraction, imports,
sorry/lint scan, dependency class (Mathlib-only vs
FormalConjectures/OMAReductions), axioms slot, credit.

## 5. Consumption

TODO: Y6a `repunit 2 n = 2^n-1`, n=5→31 / n=13→8191, else Y6b False.

## 6. Failure branches

TODO.

## 7. FOLD + friction

TODO.
