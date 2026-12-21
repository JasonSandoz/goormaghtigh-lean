# R1.H1-first — Coleman order (6/10)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.
Jason direction: solve one revision/reduction at a time, starting
with the first. First = **R1.H1** (`lab/tree/R1.lean:26`): three
digits vs odd n≥3, solutions only 31 / 8191. This is Yuan 2005
(known theorem), unlike open H2/H3.

## Verdict: Coleman is fallback, not the H1 route

- H1 has a published proof (Yuan, JNT 112 (2005) 20–25, cited
  `lab/tree/R1.lean:11-14`). Formalising / adapting that argument
  is the critical path; a Coleman/Chabauty campaign on odd-n
  curves `x²+x+1 = R_{2t+1}(y)` would be re-proving a known
  theorem with the heaviest machinery we have, on curves whose
  Selmer/cond2/Stage-1 data do **not** exist (all landed data —
  C7/C13/C19, t4–t18, cond2, 69-thm bridge — is even-n H2).
- Do not staff H1 Coleman exports, Sage D0 runs, or halving until
  a Yuan-formalisation audit names a specific gap that only
  Coleman can fill. Sheet-stacking over an unrun audit is the
  known friction; next H1 artefact = Yuan proof-structure audit,
  not a Coleman design.

## If Coleman is ever staffed for H1: binding order

1. **Parity re-derivation first.** Odd n changes model/genus/
   known points/disks vs H2 even-n. No H2 table, residue, gate
   row, or cond2 result transfers by template. Fresh: model,
   bad primes, #C(F_p) disk census with checksum, known points
   with substitution checks, rank/Selmer bound vs genus.
2. **Gate discipline carries unchanged** (from
   `drafts/finish_coleman.md`): α₀-unit or integral c_e Newton
   polygon, **never j0**; Branch-B-style A(2) only where the
   S-centred argument is re-proved for odd n; p=5-style
   multi-disk = one row gates all unknown disks, intersection
   dimension reported before naming a row; every brief/export
   carries `gate=` field or is returned unstaffed.
3. **Template curve first, one only.** Smallest odd-n curve with
   unconditional field data (bnfcertify=1) and cond1/cond2
   landed; promotion shape frozen on it before any second curve,
   exactly as t8 templates H2. Stage-1 ≠ true-Ann; no single
   half quotable as closure; labels (GRH/isoUsed/depUsed) travel
   whole in the same sentence as any claim.
4. **Serialized slots.** Lean checks main-only, one at a time
   (GitHub Actions heavy-slot now available; local VM balloon
   ~6.15 GiB makes local heavy checks unreliable). CAS one heavy
   job at a time, caps frozen, RESULT+export+verifier bundle =
   acceptance, missing RESULT = failure.
5. **Exit criteria.** H1 closed only when the Lean statement at
   `lab/tree/R1.lean:26` is proved with standard axioms
   (propext/Classical.choice/Quot.sound), no sorry/admit/axiom/
   native_decide, and docs (STATUS/plan/README/OBLIGATIONS/
   agents.md) folded same turn. Then, and only then, move to H2.

## What Coleman work continues meanwhile

H2 Coleman queue (`drafts/finish_coleman.md`: t8 promotion →
C7 calibration → t10/t5/t6/t12/t14 Stage-1 → C13/C19) is
**paused as critical path** under one-at-a-time, not deleted:
its gate discipline and t8 template are the reusable assets if
H1 ever needs Coleman, and they resume verbatim for H2 second.

## Friction footer

- Trouble: H2 Coleman sheets assume even-n data everywhere;
  applying them to H1 by analogy would silently import false
  parity/residue/gate claims. Rule: every H1 brief states
  parity-specific model/disks/gate from scratch, with H2 files
  cited only for discipline, never for data.
- Trouble: known-theorem (Yuan) vs machinery-first instinct.
  Rule: audit the published proof's formalisability before
  staffing any descent/Coleman slot on a known case.
