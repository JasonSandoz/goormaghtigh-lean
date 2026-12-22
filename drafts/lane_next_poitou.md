# lane_next Poitou (Lane9) — core next module: PoitouLogSound slot

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — does NOT move.
Next Poitou core module identified and dispatched once:
`drafts/PoitouLogSound.lean` (L3 log soundness, swarm130,
373 lines, on ref, header UNCHECKED, theorems absent from the
passed lane114/116/122 monoliths — grep 0 hits for
`logNatLower_le_log`/`atanhLower_le_log`/`witness_log_interval`
there). Slot 51179471642 EXIT:1 in 2s Lean time, exactly 3
local tactic errors (:92, :131, :278), no other errors, sorry/
admit/native_decide grep 0, repo dep PoitouBDDFCert built OK.
L3.0–L3.5 + witness_log_interval therefore still UNPROVED —
do not quote. Exact 3-line patch priced below; not applied
(disjoint scope: this file only, no commit), so no redispatch
by this lane — a fixed target must be committed by parent
before the guard (`test -f` on ref) lets a slot see it.**

## Why this module is next
- t10 hC + r4 decomposition discharged (51171411826 EXIT:0,
  lane123_2); x/sinh moment 1/4 discharged (solve121,
  51170253391 EXIT:0). Remaining core: gamma/arch/m1/linkage
  fields, other 3 moments, and L3 log soundness, which gates
  fDom/R1 consumption (swarm128 step 9) and has never been
  slot-run despite being on ref since swarm130.
- It is the only owed Poitou core piece that is already a
  complete on-ref Lean file needing no new emission and no
  commit to dispatch: kind=lean,
  repo_deps=drafts/PoitouBDDFCert.lean (its line-1 import).

## Dispatch executed (once, deduped)
Dedupe: no banked RESULT/slot.log for target
drafts/PoitouLogSound.lean anywhere in STATUS/OBLIGATIONS/
drafts/*.md (only emit/checklist mentions); recent heavy-slot
runs listed, none this target. Then:
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/PoitouLogSound.lean \
  -f repo_deps=drafts/PoitouBDDFCert.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Run 51179471642, head 61206ff (= local = remote head at
dispatch), created 2026-12-22T21:53:08Z, completed failure
21:55:11Z. slot.log harvested from artifact heavy-slot-log
(TMPDIR under ~/workspace, scratch deleted after harvest;
49M artifact for a ~2K slot.log).

## slot.log key lines (verbatim)
```
kind: lean
target: drafts/PoitouLogSound.lean
head: 61206ff3135dec017dd20040c18746dacc823d5b
drafts/PoitouLogSound.lean:92:10: error: typeclass instance problem is stuck
  AddCommMagma ?m.373
drafts/PoitouLogSound.lean:131:2: error: `dsimp` made no progress
drafts/PoitouLogSound.lean:278:4: error: `simp` made no progress
Maximum resident set size (kbytes): 3181596
elapsed_seconds: 2
EXIT:1
```
Only other diagnostic: push_neg deprecated warning :274.
No #print axioms in file, so no axiom lines to quote even on
a future PASS — parent may want 3 added (logNatLower_le_log,
log_le_logNatUpper, witness_log_interval) in the same patch.

## Exact patch priced (parent applies + commits, then redispatch)
1. :92 `congr 1 <;> push_cast <;> ring` — congr leaves a
   type-metavariable AddCommMagma goal. Replace with an
   explicit denominator rewrite:
   `have hden : (2:ℝ) * (((k+1:ℕ):ℝ) + (j:ℝ)) + 1
       = 2 * ((k:ℝ) + ((j+1:ℕ):ℝ)) + 1 := by push_cast; ring`
   then `rw [hden]` (after the existing exponent rw at :91).
   Unverified — if the syntactic denominator differs, the
   fallback is `field_simp` + `ring` on the whole term goal,
   NOT another bare `congr 1`.
2. :131 `dsimp only at hdecomp` — made no progress; delete
   the line (hdecomp already in usable form).
3. :278 `simp only [← ha, ← hpow2] at hpow_eq hle hlt` —
   made no progress (`set` already folded a/pow2 into the
   obtained hyps); delete the line.
Redispatch after commit: same command as above, once,
deduped. Acceptance: slot.log EXIT:0, error grep 0; then
L3.0–L3.5 + witness_log_interval are proved and fDom/R1
consumption unblocks at the log-interval level only —
delta_paid still t9 only (gamma/arch/m1/linkage/moments
owed), closes=0 either way.

RESULT lane_next_poitou run=51179471642 headSha=61206ff target=drafts/PoitouLogSound.lean repo_deps=drafts/PoitouBDDFCert.lean EXIT:1 errors=3_lines_92,131,278 lean_elapsed_seconds=2 maxRSS_kB=3181596 sorry=0 axioms_printed=0 L3_proved=0 patch_priced=3_lines patch_applied=0 committed=0 redispatched=0 delta_paid=t9_only poitou_owed=1 grh=1 closes=0
EXIT:1

## Friction footer
- Trouble: an on-ref, complete, owed core module sat
  UNCHECKED from swarm130 through lane123 because every
  Poitou lane regenerated monolith supersets that silently
  omitted it — grep for its theorem names in the passed
  monoliths returns 0, so "Poitou Lean PASS" never covered
  L3. Rule: Poitou status carries `logsound_checked=0/1`
  beside delta_paid (extends lane120 subset/canonical
  rule); when a monolith superset is emitted, grep which
  canonical modules' theorems it does NOT contain.
- Trouble: all 3 errors are no-progress/stuck-tactic
  artefacts of never-checked emission (dsimp/simp only
  deleting themselves, bare congr 1). Rule: emitted-unchecked
  files avoid `dsimp only`/`simp only … at` lines whose
  failure mode is "made no progress" and bare `congr 1 <;>`
  chains; prefer explicit have/rw so first slot prices math,
  not tactic plumbing. Measure: redispatch EXIT:0 with the
  3-line patch, Lean time still ~seconds.
- What worked: dispatching the existing on-ref file with
  repo_deps needed no commit and priced the whole module
  in one 2s slot; artifact harvest via TMPDIR=~/workspace
  avoided the full-/tmp failure.
