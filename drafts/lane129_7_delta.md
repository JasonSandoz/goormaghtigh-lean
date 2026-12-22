# lane129-7 delta t14 hAgg count-fold (2026-12-22)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — unmoved.
Chose hAgg over m1 (m1 is BDF08-journal-gated, quantification
already done lane128_5; nothing there closes a hypothesis).
hAgg count-fold identity DISCHARGED as a generic Lean theorem +
exact finite recompute: assignment into binsT14 + per-bin count
identities ⇒ hAgg, with nodup/count-sum/binAgg finite-checked
in-shard and per-bin counts recomputed 925/925 from banked
records. Ceiling: this does NOT discharge hAgg against the
eventual Lean witness list — identification of principal/binOf/
multOf with the banked records (assignment + per-bin counts
against that list) remains, plus hIdent and linkage l5/m1/r4eps.
Lean UNCHECKED (no local Lean/commit/dispatch per brief);
python mirror EXIT:0.** Head b456dad verified on branch
Goormaghtigh.goormaghtigh_conjecture.R1.H2. Only
drafts/lane129_7_delta.* written. No BDF08 decision.

## Exact recompute (drafts/lane129_7_delta.py/.log EXIT:0, ~5s)
- Parsed 32 banked_t14_shard*/slot.log (EXIT:0 each): 348145
  PAIRED records, 220153 aggregated entries, mult_max=8,
  pmax=4999961, no duplicate (p,r), no S-finite p.
- lane128_7_t14.lean binsChunk literals extracted and verified
  identical to lane124_7 cache bins (925), so binsT14 here is
  literally lane128's, not a shape copy.
- Per-bin counts from records (bisect assignment, lo≤p≤hi
  asserted per entry) match bin.count for 925/925 bins;
  count sum 348145; entry fold Σ coeff·mult = record fold
  Σ coeff(bin p) = binAgg = 46647789 exactly.
- Chunk aggregates match lane128: [15896879, 5395188, 5045342,
  4868374, 4932562, 4808483, 4699131, 1001830]; chunk counts
  [218, 579, 1727, 5334, 17568, 56638, 185963, 80118].
- Bins pairwise interval-disjoint (adjacent hi<next lo),
  counts >0, 2≤lo≤hi.
- Mutations 7/7 rejected: count+1, drop-record, coeff+1,
  swap-counts, dup-record, wrong-bin, count-sum-off.

## Artefact drafts/lane129_7_delta.lean (1238 lines, sha256 3b835ac1…)
Imports Mathlib.Tactic.Ring + Mathlib.Tactic.Linarith only;
sorry/native_decide/admit grep 0; 6 #print axioms.
- Generic: foldl_add_shift, foldl_filter_split,
  foldl_eq_const_mul, filter_filter_ne, binAgg_cons.
- `hAgg_of_counts`: ∀ bins principal, bins.Nodup →
  (∀w∈principal, binOf w ∈ bins) →
  (∀b∈bins, summed multOf over {w | binOf w = b} = b.count) →
  principal.foldl (coeff(binOf w)·multOf w) 0 = binAgg bins.
  Induction on bins, filter split at head bin. This is exactly
  lane128_7_t14's hAgg shape with the opaque fold equality
  replaced by finite per-bin count checks.
- Finite decide+kernel: binsT14_length=925, binsT14_nodup,
  binsT14_count_sum=348145, binAgg chunk sums + binAgg_binsT14
  =46647789, chunk count sums, binsT14_props,
  binsT14_adjDisjoint (zip/all form).
- `hAgg_t14_of_counts` / `hAgg_t14_eq_of_counts` (=46647789):
  hAgg modulo assignment + per-bin counts only.

## Remaining (minimal named list, ceiling)
1. Identification: eventual Lean principal list + binOf/multOf
   vs banked records — assignment (binOf w ∈ binsT14, p in bin)
   and per-bin count identities against that list. Numerical
   content is now fully recomputed; what is owed is the
   witnessData-side link, same debt lane128 named, but hAgg
   itself no longer needs a separate fold argument.
2. hIdent (term23/ceilingT14/sSum23 vs cert defs), linkage
   l5/m1/r4eps (m1 = BDF08 journal gate, undecided), arch
   hHughes/integrability/moments (lane128_7_arch).
No other finite hypothesis on the t14 margin path.

## Dispatch (parent, after commit; not run here)
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane129_7_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance: slot.log RESULT lane129_7_delta + EXIT:0,
target/head match, 6 axiom lines each standard
[propext, Classical.choice, Quot.sound] or subset, sorryAx=0.
Cost risk: binsT14_nodup decide+kernel is O(925²) struct
comparisons — expected seconds, but if it stalls, replace by
chunk nodup + lo-range disjointness (mirror has chunk counts);
generic identity and binAgg/count theorems are independent of
it except hAgg_t14_of_counts. Other risks isolated per lemma:
filter simp normal forms in filter_filter_ne/foldl_filter_split.

RESULT lane129_7_delta piece=hAgg_count_fold_identity bins=925 per_bin_counts=925/925 records=348145 entries=220153 count_sum=348145 binAgg=46647789 mutations_rejected=7 lean_lines=1238 sha256=3b835ac1 lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: first mirror run failed its own banned-token check
  ("sorry" in a header comment); reworded, reran EXIT:0.
  Rule: banned-token greps must scan proof text, so keep the
  tokens out of comments too.
- Trouble: none from data — banked shards + cache + lane128
  literals all agree exactly; hAgg's numerical content was
  already banked, only the fold identity was missing.
- What worked: extracting lane128's bin literals verbatim and
  asserting equality with the cache makes the identification
  of binsT14 literal, leaving only principal-list identification
  as the named debt.
