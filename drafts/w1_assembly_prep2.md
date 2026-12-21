# W1 assembly prep2 — next concrete steps, mem-fit, blockers

H2 swarm68 7/10, 2026-12-20. Scope: ONLY this file. No Lean, no
git, no CAS, no commit/push/submit run by this agent. Authorities:
`drafts/assembly_w1_exec.md` (swarm53, amended swarm59),
`drafts/w1_preflight_audit.md` (swarm58), `drafts/lean_mem_gate_audit.md`
(swarm62), `drafts/status_2217.md` (swarm67 fold). This sheet does
not re-derive the edit plan; it states what main does next, in
order, and what currently blocks it. Nothing here authorises a run.

## 0. State re-verified this draft (sha/grep/meminfo, not memory)

- **W1 not landed.** No `drafts/check_20261220_assembly_w1*.log`
  exists (absence-checked by glob this draft).
- Target `h2_spectral_bridge_full.lean`: 3379 lines, sha256
  `72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`
  — identical to exec §0 / preflight §1 pins. No drift.
- Source `h2_bridge_glue.lean`: 311 lines, sha256
  `0ca38491d0ad1481631fd8d4a7b1cb4eaca54be6d6cb996274d1d67234f3e47b`
  — identical pin. Glue check on record EXIT:0 6s; bridge wiring
  baseline EXIT:0 84s (preflight §1).
- Anchors unchanged: `BridgeInputs` :3037 (10 fields),
  `not_mod12_four` :3151, `branchB_t_mem` :3279, `no_rawSol`
  :3309, `conclusion_of_no_rawSol` :3368. Signature changes remain
  file-local (preflight §1 grep).
- MemAvailable at this draft's read: 320,552 kB ≈ **313 MiB**;
  SwapFree 878,956 kB ≈ 858 MiB; Balloon 6,443,824 kB (79% of
  8.19 GB, effective RAM ≈1.75 GB). Swarm running.

## 1. What W1 is (one paragraph, ceilings included)

Copy the 16-declaration dependency closure of
`prime_factor_of_rawSol` / `exists_prime_two_mod_three` /
`ht6_of_rawSol` from `h2_bridge_glue.lean` into the target after
`pronic19`, before `BridgeInputs` (preflight §2 table; 5 excluded:
glue `RawSol`, `repunit_three`, `mul_of_eq_repunit`,
`repunit_eq_of_rawSol`, `y36_of_rawSol` — do not copy), then delete
the `prime_factor` and `exists_prime_two_mod_three` fields
(10 → 8) and the `ht6` arguments of `no_rawSol` /
`conclusion_of_no_rawSol` / `branchB_t_mem`. **W1 closes no curve,
no branch, not H2**; the remaining 8 fields (`hg`,
`closed_small_assembly`, `pronic_large_t`, `closed_mod4`,
`closed_small_t`, `curve_A`, `curve_B`, `curve_B_small`) stay
labelled obligations. No estimate bump from wiring alone
(exec §3 ceilings stand verbatim).

## 2. Mem-fit: nominal PASS, no launch licence

- Pinned gate: `reqFree=300Mi`, PASS iff launch-minute
  MemAvailable ≥ 307,200 KiB, computed verdict in the START
  header, defer below gate, never lower to fit. At 313 MiB this
  draft's snapshot **nominally clears** it — by 13 MiB, with the
  swarm running. That is exactly the "bare PASS under residual
  load = defer" case exec §2 / preflight §4 / status_2217 all
  name. Avail has moved 470 → ~200 MiB in ~9 minutes before;
  a snapshot is not a launch reading.
- Adequacy is unproven for this file class (lean_mem_gate_audit
  §3): W1 checks A–D are Class M (Mathlib/OAI-importing). Every
  successful Class-M check on record launched at avail
  1.9–3.8 GiB; the only written Class-M judgement calls
  ~1.3 GiB too low (agents.md, 2026-12-19); no Lean log anywhere
  records peak RSS, so 300 Mi is convention, not measurement.
  The 313–875 MiB EXIT:0 precedents are Class I (import-free
  generated bridges) and do not transfer.
- The audit's recommended split (Class I keep 300 Mi; Class M
  `reqFree=1024Mi` + SwapFree ≥512 MiB, swarm quiesced) is
  **not approved/taken** — gate unchanged until main/Jason amend
  it. Note 1024 MiB is above today's normal band (300–480 MiB)
  and would make W1 a wait-for-deflation-window slot (windows
  observed: 1843 / 1957 MiB, frequency unquotable); anything
  above ~1.9 GiB is a permanent deferral on this VM.
- Queue competition: the φ bridge slot is also pending
  serialized-Lean (split in generator, not yet emitted, zero
  checked bytes, 5.7 GiB peak on record, row_ok_4 may OOM
  alone). W1 and φ cannot share a slot; whichever main prices
  first, the other waits. W1's expected wall is ~84s-class
  (wiring baseline) vs φ's unknown — W1 is the cheap slot to
  clear first if main wants assembly motion, but that ordering
  is main's call, not this sheet's.

## 3. Next concrete steps (main only, serialized, in order)

1. **Gate decision (main/Jason, before any edit).** Either
   (a) launch W1 under the pinned 300 Mi gate with the
   bare-PASS-defer rider applied honestly — i.e. quiesce swarm
   + heavy CAS, re-read avail/balloon/swapFree at launch
   minute, launch only on a comfortable margin, not 301 MiB; or
   (b) approve the Class-M 1024 MiB + SwapFree ≥512 MiB split
   and wait for a deflation window. Do not silently reinterpret
   the gate either way; record the choice in the Check A log
   header.
2. **Preflight (logged, before Check A).** Re-pin sha256 of
   target + glue vs §0 (drift = STOP, re-grep anchors, never
   absorb); field-count grep = 10; `test -x ~/.elan/bin/lean`
   (bare `lean` not on PATH, EXIT:127 trap) and
   `~/.elan/bin/lean --version` = 4.34.1 `5045d0056…`; olean
   pins `h2_t20_t21_finite.olean` `1a689fd4…`,
   `h2_t22_y4096_ext.olean` `caec2c0b…` (preflight §2; missing/
   stale = separate pre-slot, W1 does not rebuild); `test ! -e`
   guard on all four log names. Invocation per preflight §4
   reconciliation: `timeout 900 ~/.elan/bin/lean -j1 -s65536`,
   verbatim LEAN_PATH from the wiring log, **not** `h2_check.sh`
   as-is (3600s cap, overwriting tee, git calls). Cap expiry =
   record + reprice, never silent raise, never a pass. Record
   peak RSS via a python `resource.getrusage(RUSAGE_CHILDREN)`
   wrapper if main wants the first Class-M RSS datum
   (`/usr/bin/time` does not exist on this host) — optional,
   but this slot is where the gate gets its first measurement.
3. **Check A** (`drafts/check_20261220_assembly_w1_glue.log`):
   copy the 16-decl closure + provenance comment (glue sha, R3
   origin; no "DRAFT, UNCHECKED" carried over), fields
   untouched. Imports: add only on unknown-identifier failure,
   one per re-check, from the six candidates (exec A.2 five +
   `Mathlib.Algebra.BigOperators.Group.Finset.Basic`, preflight
   §5.3), never wholesale Mathlib, never import `h2_bridge_glue`
   (duplicate-`RawSol` defeq trap). EXIT:0 gates B. Body breaks
   on the real `RawSol` → fix in place, one lemma per check;
   never keep/re-add a field, never weaken the three frozen
   public statements. Never combine A+B to save a check.
4. **Check B** (`..._assembly_w1_fields.log`): one edit + one
   check — delete the two fields and the three `ht6` args,
   with the preflight §5.1 fix: `branchB_t_mem` has **no call
   site**, so insert `have ht6' := ht6_of_rawSol s (by omega)`
   inside its body before the final `exact` (the omega must
   prove `s.y % 12 = 8` from `h4` + `h18`; sound arithmetic,
   unmeasured until this check). Log carries
   `mutations_pre_registered` + acceptance greps: field count
   8 with names; `H.prime_factor`, `H.exists_prime_two_mod_three`,
   `(ht6 :` each zero hits; `sorry`/`axiom `/`native_decide`
   zero outside comments. EXIT:0 = landing.
5. **Check C** (`..._assembly_w1_axioms.log`): scratch = Check-B
   bytes + `#print axioms` for the six
   `GoormaghtighH2Spectral.{prime_factor_of_rawSol,
   exists_prime_two_mod_three, ht6_of_rawSol, not_mod12_four,
   no_rawSol, conclusion_of_no_rawSol}` appended after final
   `end`. Expect each ⊆ {propext, Classical.choice, Quot.sound};
   `sorryAx`/`Lean.ofReduceBool` anywhere = FAIL, stop. Scratch
   never lands in the repo file.
6. **Check D** (`..._assembly_w1_mutations.log`): scratch
   copies, one mutation at a time, quoted per-mutation with
   binding label: (1) `prime_factor_of_rawSol` concl `p % 3 = 1`
   → `= 2`, expect MUT_EXIT:1; (2) `exists_prime_two_mod_three`
   concl `= 2` → `= 1`, expect MUT_EXIT:1; (3) `ht6_of_rawSol`
   concl `s.t % 6 = 1` → `= 2`, expect MUT_EXIT:1; (4) re-add
   `prime_factor` field, expected MUT_EXIT:0,
   `binding=field-count-grep (non-Lean)` — never quote as a Lean
   mutation failure. Any of 1–3 at MUT_EXIT:0 = lemma not
   load-bearing as wired; stop, do not land docs.
7. **Docs fold same turn as Check B EXIT:0, never before**
   (STATUS/plan/README/OBLIGATIONS/agents.md: fields 10 → 8,
   ht6 discharged, glue marked superseded — file not deleted
   without Jason approval; stale repunit instructions in
   `assembly_wiring_next.md` W1.1 / glue header marked
   superseded, exec wins). Quotable form is exec §3's, with log
   names. Nothing committed/pushed/submitted without Jason
   approval.
8. **After W1:** W2 (`closed_mod4`, fields 8 → 7) per
   `drafts/assembly_wiring_next.md` §2 — not staffed by this
   sheet; needs its own exec sheet + preflight before a slot.

## 4. Blockers, ranked

1. **Memory / gate decision (binding now).** 313 MiB snapshot
   under swarm load is a defer under the pinned gate's own
   rider, and Class-M adequacy at 300 Mi is unevidenced against
   a 1.3 GiB-too-low judgement. Unblocks by: quiesce + launch-
   minute re-read with real margin (option a), or main/Jason
   approving the 1024 MiB Class-M split + a deflation window
   (option b). No repo-side action moves the balloon.
2. **Serialized-slot contention.** Main-only Lean, one at a
   time; φ bridge slot pending with a 5.7 GiB peak and unemitted
   split. W1 waits its turn or jumps the queue by main's
   explicit pricing — not by drift.
3. **Unmeasured edit risks (priced, not blockers to starting):**
   which of the six import candidates are actually missing
   transitively (Check A protocol makes each addition
   evidence-driven); the `branchB_t_mem` in-body omega
   (unrun until Check B); bodies elaborating against the real
   `RawSol` vs glue's copy (Check A). Each failure attributes
   cleanly because A and B are separate checks.
4. **Stale-text traps:** glue header "DRAFT, UNCHECKED" (log
   wins), `assembly_wiring_next.md` W1.1 delete-`repunit` and
   glue-header replace-with-`Goormaghtigh.repunit` (both
   superseded; keep `private def repunit`), `h2_check.sh`
   invocation shape (cap/overwrite/git). All pre-registered in
   preflight §5; following any of them verbatim is the failure
   mode, not a surprise.
5. **Not blockers:** pins/anchors/field count/closure use-sites/
   olean freshness/log-name absence all re-verified exact
   (§0, preflight §5.7). No CAS, no theory, no Jason cap
   decision stands in front of W1 itself — only the gate call
   in §3.1, which is main/Jason's to make explicitly.

## Friction footer

- Slowed by: W1's launch state was split across four files
  (exec plan, preflight audit, mem-gate audit, status sheet)
  and the headline number (313 MiB ≥ 300 Mi gate) reads as
  "go" until the Class-M adequacy audit and the bare-PASS
  rider are joined to it. This sheet is that join; the exec
  sheet alone would have launched on a 13 MiB margin.
- Guessed: nothing new load-bearing. Inherited unmeasured
  items are labelled as such above (import transitivity,
  in-body omega, Class-M peak RSS, deflation-window
  frequency). W1 wall ~84s-class is the wiring baseline, not
  a measurement of the post-copy file.
- Rule that would help: every exec sheet for a serialized
  Lean slot carries a one-line mem-fit verdict at its head —
  file class (I/M), pinned gate, last launch-minute-class
  reading, and whether a bare PASS is a launch or a defer —
  refreshed at each swarm fold that touches it, so "gate
  cleared" in a status title can never be read as a launch
  licence for the wrong class.
