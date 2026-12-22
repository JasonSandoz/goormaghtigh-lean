# Lane129_8 pronic — orientation dispatch PROVED at r=2 bases 72/272/992

2026-12-22. Brief head `b456dad`; head at write `dd21cc1` (parallel
lanes). Lane128_8 on-ref, still Lean-unchecked (coordinator
dispatching). No commit/push/dispatch/local Lean, caps frozen.
Owned: `drafts/lane129_8_pronic.{lean,py,log,md}` only.
Verdict: H2 OPEN, closes=0, delta_paid=0, fields=6 unchanged,
judgement ~86%/~60% unchanged. `pronic_large_t` remains
LABELLED/undischarged overall, supplier_wired=0. BUT the dispatch
label is now discharged at 3/19 bases in-shard (Lean-UNCHECKED,
mirror EXIT:0), and narrowed to a 16-base label. No BHV/Matveev
label claims.

## Advance (shard imports lane128_8 only, 453 lines)

Key observation: r=2 bases are exactly the pronic19 bases with
BOTH sides prime powers — 72=8·9=2³·3², 272=16·17=2⁴·17,
992=31·32=31·2⁵ (mirror: no other base qualifies). So per-side
dichotomy already lives at full side precision; only 4 sign
patterns, no mixed patterns to kill.

1. `crt_combine_two_int`: CRT-combination lemma (lane128 next-step
   item 1), adapted from `composite_helpers.crt_combine_two` with
   ℤ-coprimality taken directly (k,k+1 Bézout pair (−1,1)), via
   checked `crt_lift` + `isCoprime_pow_polyDerivA`.
2. `aligned_combine_false`: aligned (+,+) / (−,−) side patterns
   CRT-combine to y-level `y^(2t) ∣ phi C γ` (resp. conjRoot C),
   killed by lane128 `aligned_false`. This closes the
   "CRT-combining prime-power orientations to y-level" gap
   lane128 left for the aligned case — for ANY k, not just r=2.
3. `side_split_prime_power`: D=p^e ∣ k(k+1) ⇒ dichotomy at
   D^(2t) for any Hensel root, checked `h2_gamma_split_at_prime`
   verbatim (D^(2t)=p^(e·2t)).
4. `dispatch_prime_power_sides` (general k=p^e, k+1=q^f):
   4 patterns — aligned die by (2), split (+,−)/(−,+) are the
   dispatch disjuncts, transferred Hensel-root→arbitrary-root by
   checked `hensel_unique` + `dvd_phi_iff_of_congr`/conj transfer.
   Conclusion verbatim `PronicOrientationDispatchHyp.dispatch`.
   Proof uses neither ℓ≥1 nor oddness beyond exponent shape.
5. `dispatch_r2` (72/272/992, via `pronic_inj` k-uniqueness) +
   `PronicOrientationDispatch16Hyp`: dispatch labelled only at
   the other 16 bases; `dispatch_of_dispatch16` ⇒ full dispatch
   label, `pronic_restated_of_dispatch16` ⇒ restated field.
   Remaining dispatch content = 48 mixed patterns (up to conj)
   at 16 bases, unchanged.
6. Unlabelled kills: `pronic_r2_odd_false` (no RawSol y∈{72,272,
   992}, t odd; witnesses p=17/3/3) and `pronic_272_992_false`
   (no RawSol y∈{272,992} ANY t — y%3=2 forces t odd). Two bases
   closed outright modulo slot check. y=72 even t NOT touched
   (72%3=0; even-t label content there remains).

Mirror `drafts/lane129_8_pronic.py` → `.log` EXIT:0: both-sides-
prime-power census exact, 4 patterns, Hensel roots + CRT combine
at M=6 (C≡cA/cB, y^6∣polyA C, C≡root0 mod y), phi transfer +
synthetic aligned/conj-aligned γ ⇒ y^6∣phi, t=1 model signs (+,−),
CONTROL: arbitrary x violates side dichotomy 485–499/500 per base
(norm/RawSol hypothesis load-bearing, dichotomy not formal),
witnesses, mod-3 split, shape tokens vs lane128 hyp, names_exist
(21 names), deps complete+topological+tracked, fields=6, no
sorry/native_decide, `#print axioms` x9.

First-check risks (unchecked; lane125/127/128 risks ride along):
`push_cast; rw [mul_pow]` normal forms in crt/heq; `IsCoprime`
anonymous-constructor Bézout; `hcop.pow_left.pow_right` exponent
inference (copied from composite_helpers); omega with negated
disjunction in `dispatch_of_dispatch16` and pronic-atom goals in
`pronic_inj` applications; `decide` Nat.Prime 17/31 + ¬17²∣2¹⁶−1.
Each local/fixable; none affects label accounting.

## Dispatch card (main: commit lane129_8 first, then dispatch)

Transitive repo_deps audited by mirror (import-graph parse):
complete, topological order (every import edge dep-before-importer
gate=1), all 11 tracked on-ref. Order matters — do not reorder:
quad < small < hensel < qadic < free < engine < ruleB <
pronic_universal < lane125 < lane127 < lane128 < target.
```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane129_8_pronic.lean -f repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean hensel_split.lean qadic_aligned_jay.lean h2_free_kills.lean h2_trackB_engine.lean h2_trackB_ruleB.lean h2_pronic_universal.lean drafts/lane125_8_pronic.lean drafts/lane127_8_pronic.lean drafts/lane128_8_pronic.lean" -f inner_timeout_seconds=1800 -f timeout_minutes=90
```
Acceptance: slot.log RESULT+EXIT:0, axioms standard-only x9
(+ lane125 x5 / lane127 x6 / lane128 x10 in same log if not yet
checked separately). On EXIT:0: dispatch label 19→16 bases,
272/992 closed outright, 72 odd-t closed; next staff = mixed-
pattern certificates at 16 bases (start smallest r: r=3 bases)
reusing `aligned_combine_false` + `side_split_prime_power` —
generalisation needed: side D composite with ≥2 primes requires
per-prime dichotomy + CRT sign bookkeeping inside a side.

RESULT lane129_8_pronic head=dd21cc1 mirror_EXIT=0 lean_checked=0 dispatch_r2=proved_in_shard_72_272_992 dispatch_label_bases=19->16 aligned_crt_combine=proved_in_shard_any_k bases_closed_outright=272_992_in_shard y72_even_t=untouched pronic_large_t=LABELLED_UNDISCHARGED supplier_wired=0 fields=6 delta_paid=0 closes=0
EXIT:0 mirror; Lean unchecked pending dispatch above

## Friction footer
- Trouble: brief head b456dad stale at write (dd21cc1); lane128
  framed r=2 as "CRT lemma + r=2 first" without noting both
  sides are prime powers there, which makes dispatch fully
  provable rather than a first instalment — found by factoring
  k,k+1 for all 19 bases before writing.
- Rule: pronic briefs pin current head; before staffing a
  pattern-kill lane, factor both sides k,k+1 (prime-power side =
  free full-precision dichotomy); dispatch card deps machine-
  audited for completeness+topological order in mirror, not
  hand-copied.
- Measure: slot EXIT:0 + standard axioms folded, label recorded
  as 16-base; else dispatch stays 19-base in docs while r=2
  proof sits unchecked.
