# Lane128_8 pronic — seq-bridge decomposed, dispatch+even-t isolated

2026-12-22. Brief head `6084dae`; actual head at write `1f052bc`
(6084dae → af24cea → 1f052bc, parallel lanes; branch verified
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`). lane125_8 +
lane127_8 are now ON-REF (mirror gate `lane125_127_on_ref=1`),
still Lean-unchecked. No commit, no dispatch, no local Lean, caps
frozen. Owned: `drafts/lane128_8_pronic.{lean,py,log,md}` only.
Verdict: H2 OPEN, closes=0, delta_paid=0 this lane, fields=6
unchanged, judgement ~86%/~60% unchanged. `pronic_large_t` remains
LABELLED/undischarged, supplier_wired=0. New shard Lean-UNCHECKED
(mirror EXIT:0 only) until main commits+dispatches.

## Advance (shard imports lane125_8 + lane127_8, 530 lines)

1. `rawsol_quad` / `rawsol_quad_pronic`: RawSol ⇒ quad form
   (design §1 owed conversion), nat-cast form matching
   `norm_gammaElt_h2`/collapse core exactly (avoids lane127's
   `(k:ℤ)*((k:ℤ)+1)` vs `↑(k*(k+1))` unification risk).
2. `collapse_pm_of_orientation`: collapse core ⇒ `(Ψ·Φ^ℓ).y=±1`
   for ANY γ, γ.y=±1 — the seq-bridge content proper, separated
   from the kill. `seq_of_pm`: ⇒ `pronicSeq=±1` in exact
   `PronicSeqBridgeHyp` M-form via checked
   `quadElt_pow_eq_pronicSeq` + M=(4y+1)(y−1)=(2k+1)²(y−1).
3. BOTH k-split orientations: pos-k/neg-(k+1) (lane127) and
   conjugate neg-k/pos-(k+1) (new, γ↦conj γ, `phi_conj`,
   `dvd_phi_half_conj_gamma`). Lane127 covered only one sign;
   dispatch conclusion is now the full disjunction.
4. `aligned_false`: both aligned orientations impossible
   (checked `h2_aligned_impossible_core`, γ and conj γ).
   Remaining aligned work = CRT-combining prime-power
   orientations to y-level, not the impossibility core.
5. Zone decomposition: `Zone3SliceHyp` (t=3/4/5, 2000<y, 4∣y)
   is EQUIVALENT to `closed_small_t` shape (`zone3_slice_equiv`)
   — circular as a supplier, audit only. Real label stays
   all-y `Zone3Hyp` (exact zones-master:120-122 shapes,
   mirror-gated), ⇒ slice via lane125. Pronic19 ≤1980 disjoint
   from Zone-3 slice (`pronic19_le_1980`).

## Irreducible remainder (minimal named hypotheses)

Labels before: 1 — `PronicSeqBridgeHyp` (all t≥2521 ⇒ seq=±1).
Labels after: 2 components, strictly narrower; or 1 for the
restated field:

- `PronicOrientationDispatchHyp` (odd t=2ℓ+1, ℓ≥1): orientation
  is k-split ∨ conjugate k-split. Conclusion = pure
  divisibility at Hensel roots, NOT False, NOT seq=±1 — not the
  field restated. Intended proof: `h2_gamma_split_at_prime`
  (checked) + CRT combination + mixed-pattern kills. Census
  (mirror): Σ2^r=172, mixed excl. aligned+k-split = 96 patterns
  = 48 up to conjugation (design §2 ~48 ✓); r=2 bases
  72/272/992 have NO mixed patterns (aligned CRT only).
- `PronicEvenTHyp`: even t≥2521 pronic19 impossible. Genuine
  gap found by quantifier audit: field quantifies ALL t≥2521,
  collapse needs t odd, only 6 bases y≡2 mod3
  (272,380,812,992,1640,1892) force Odd t
  (`odd_t_of_pronic19_mod3`, checked free kill); 13 bases
  y≡0 mod3 do not. Lane125 seq label silently absorbed even t.
  Restating field to use-site shape t%2520=1 deletes this label:
  `pronic_restated_of_dispatch` needs dispatch ONLY.
  `pronic_large_t_of_dispatch_even` = original field shape;
  `seq_bridge_of_dispatch_even` = lane125 label (odd case genuine
  collapse⇒seq, even case False-elim, as labelled).

Non-circularity / non-vacuity audit:
- Dispatch conclusion inhabited at boundary t=1 model x=k
  (`orientation_t1_example` k=8 in shard; mirror: all 19 bases
  k²∣phi(root0,γ), (k+1)²∣phi(conjRoot root0,γ), polyA(root0)=y²).
  RawSol needs t≥3, so NOT a model of the antecedent — shows
  conclusion not mis-signed/vacuously false. `seq_zero`: ℓ=0
  seq=1 inhabited, ℓ≥1 load-bearing.
- Any hyp over RawSol s,t≥2521 is implied BY the field
  (False-elim) — that direction is trivial and not claimed as
  progress; dispatch's intended proof (pattern kills) does not
  assume the field. Even-t hyp IS the field restricted to even
  t: decomposition, not progress alone; its value is exposing
  the hidden even-t content + the restatement deleting it.
- Zone3SliceHyp equivalence proves that naming would be
  circular; not counted.

Mirror `drafts/lane128_8_pronic.py` → `.log` EXIT:0: witnesses19,
collapse identities (norms/trace/phi C4=k⁴/C8=−k⁹/polyA/
phi(y/2,eta0)=y−1/eta0·alpha/psi0·alpha²) exact at all 19 k,
seq ℓ=0,1,2 vs QuadElt, RawSol→quad identity, t=1 model,
pattern census, even-t 6/13 split, fields=6, Zone3 shapes,
names_exist (41 names grep-verified), no sorry/native_decide
(code, comments stripped), `#print axioms` x10.

First-check risks (unchecked shard): `dsimp only [phi,QuadElt.conj]`
projection forms in `dvd_phi_half_conj_gamma` + push_cast/
linear_combination normal forms; `phi_conj` defeq conjRoot
exacts; `norm_num [phi,conjRoot,polyA,sOf,rOf]` in t=1 example;
omega disjunction goals in collapse_pm; lane125/127 shards
themselves still unchecked (their risks ride along — this slot
checks all three at once). Each local/fixable; none affects
label accounting.

## Next (main)

Commit lane128_8, dispatch same cycle (checks lane125+127+128):
```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane128_8_pronic.lean -f repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean hensel_split.lean qadic_aligned_jay.lean h2_free_kills.lean h2_trackB_engine.lean h2_trackB_ruleB.lean h2_pronic_universal.lean drafts/lane125_8_pronic.lean drafts/lane127_8_pronic.lean" -f inner_timeout_seconds=1800 -f timeout_minutes=90
```
Acceptance: slot.log RESULT+EXIT:0, axioms standard-only x10
(+ lane125 x5 / lane127 x6 in same log). Then: (a) decide field
restatement t%2520=1 (deletes even-t label; bridge comment
patch lane127_8 still owed), (b) staff orientation dispatch
CRT-combination lemma + r=2 bases 72/272/992 first, then 48
mixed-pattern certificates. Not another pronic audit.

RESULT lane128_8_pronic head=1f052bc mirror_EXIT=0 lean_checked=0 labels_before=1_seq labels_after=dispatch_odd+even_t restated_labels=dispatch_only conj_ksplit=proved_in_shard aligned_both=proved_in_shard zone3_slice=circular_equiv zone3_label=all_y_unchanged pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 fields=6 delta_paid=0 closes=0
EXIT:0 mirror; Lean unchecked pending dispatch above

## Dispatch-prep verify (independent, head 412cff3)

- Mirror rerun EXIT:0, log refreshed (only diff vs 1f052bc log:
  head line). All gates 1, fails=[].
- Dispatch `repo_deps` audited against transitive imports of
  lane125_8/lane127_8 + all 8 root deps: complete and in
  topological order (quad < small < hensel < qadic < free <
  engine < ruleB < pronic_universal < lane125/lane127); every
  dep tracked on-ref; branch correct. No dep additions needed.
- Static shard audit: 530 lines, imports exactly lane125_8 +
  lane127_8, no sorry/admit/native_decide/axiom decl (only the
  word in header comment), `#print axioms` x10.
  `PronicOrientationDispatchHyp` components match
  `pm_of_ksplit`/`pm_of_conj_ksplit` hA/hB syntactically;
  `seq_of_pm` output matches lane125 `PronicSeqBridgeHyp.to_seq`
  conclusion shape exactly; `pronic_restated_of_dispatch`
  ℓ≥1 follows from `s.ht : 3 ≤ t` + t%2520=1 (t=1 excluded).
- Sole blocker to dispatch: lane128_8 files still UNTRACKED —
  main must commit first, then run the command above unchanged.
  Lean still UNCHECKED; closes=0, labels unchanged.

## Friction footer
- Trouble: brief head 6084dae stale twice over (head 1f052bc);
  lane125 seq label silently absorbed even-t content that
  collapse route cannot supply for 13/19 bases — found only by
  quantifier audit against field shape; lane127 covered one
  k-split sign only.
- Rule: pronic briefs pin current head + on-ref/unchecked shard
  list; every labelled hyp gets quantifier audit vs field shape
  (parity/range/conclusion-type) before counting labels;
  dispatch staffed next (CRT lemma, r=2 first), field
  restatement decision to main/Jason.
- Measure: slot EXIT:0 + standard axioms folded and dispatch
  lemma lane launched; else labels stay seq-shaped in docs
  while decomposition sits unchecked.
