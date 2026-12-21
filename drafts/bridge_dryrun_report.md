# Bridge wiring patch — textual dry-run report

Date: 2026-12-19 ~23:07 PST. H2 swarm5 6/10. No Lean check, no
git, no heavy CAS, no repo `.lean` edited, nothing committed.
Sheet under test: `drafts/bridge_wiring_patch_ready.md` (608
lines, as corrected ~22:53 PST). Target copied to
`/tmp/bridge_dryrun_target.lean` (patched) and
`/tmp/bridge_dryrun_orig.lean` (pristine); repo target
`h2_spectral_bridge_full.lean` sha256
`f915afe02fcccd316998b75c02e1b6b390a135a09324dc2436089872e7e0d1cd`
before and after (unchanged). Patched copy sha256
`72dc569a7139579f49ae680e91c65031b5f784d68bdd371c9fb312310150c39c`.
Method: the 11 fenced ```lean blocks were extracted mechanically
from the sheet (no retyping) and spliced by the sheet's stated
line ranges, asserting every quoted first/last line before each
splice. This proves textual applicability only — nothing about
elaboration, defeq, or axioms; the sheet §3 check is still owed.

## Verdict: all 11 splices apply cleanly; acceptance greps pass

Every anchor matched verbatim at the stated pre-patch line:
:11 `import Mathlib.Tactic.IntervalCases`; :2959/:2977 header
first/last; :3009 `heq …`, :3010 blank, :3011 `/-! ## 1`;
:3024/:3027 (4a), :3047/:3052 (4b), :3058/:3064 (4c, :3065 blank
kept); :3134 `solOfRaw` last line, :3135 blank, :3136 `/-! ## 4`;
:3163 `/-! ## 5`, :3165/:3175 (5d(i)); :3179/:3180 (5a);
:3196 `rcases hmod with h0 | h8` kept, :3197 only replaced (5b);
:3206 only replaced (5c). No anchor drift since the ~22:53
correction pass.

Applied in strict bottom-up line order (see ordering note
below): 5c (+1), 5b (+14), 5a (+3), 5d(i) (+4), Hunk 3 (+95 =
94-line block + the one blank after glue the prose requires;
:3135 blank before glue kept), 4c (0), 4b (+3), 4a (+12),
Hunk 2 (+7), 5d(ii) (+9), Hunk 1 (+2). Net +150 lines:
3229 → 3379 by splitlines (target has no trailing newline, so
`wc -l` says 3228 pre-patch; patched copy written with trailing
newline — main agent should expect that one-byte-class diff if
applying via editor, it is not a hunk).

## Acceptance greps (§3), pre → post on the /tmp copy

- Double-apply guard pre: `grep -c "def pronic19\|no_t20_of_rawSol"`
  = 0 ✓ (sheet §1). Post = 3, not 2: `def pronic19` ×1 +
  `no_t20_of_rawSol` def + dispatch use. Sheet only gates on
  pre = 0, but anyone re-running it post-patch should expect 3.
- Field list pre: exactly the 9 sheet fields in order
  (`hg, closed_small, closed_mod4, closed_small_t, prime_factor,
  exists_prime_two_mod_three, curve_A, curve_B, curve_B_small`) ✓.
  Post: exactly the 10 expected, in order (`hg,
  closed_small_assembly, pronic_large_t, closed_mod4,
  closed_small_t, prime_factor, exists_prime_two_mod_three,
  curve_A` ≤19, `curve_B, curve_B_small`) ✓.
- `H\.closed_small( |[^_])`: pre 1 hit (:3180) ✓, post 0 ✓.
- `H\.closed_small_assembly\|H\.pronic_large_t`: pre 0 ✓, post
  one use each, both in 5a (patched :3312/:3314) ✓.
- `H.curve_A\|no_t2._of_rawSol` post: `curve_A` use once with
  `ht19` (:3333); `no_t20/21/22_of_rawSol` defs (:3233/:3245/
  :3258) + one dispatch use each (:3335/:3337/:3340) ✓.
- `s.t ≤ 21\|s.t ≤ 22` post: inside `BridgeInputs` only
  `curve_B_small … s.t ≤ 21` remains (patched :3096), no ≤22
  field ✓; ≤22 survives only in tail/dispatch text (:2850,
  :3273, :3329) as the sheet predicts. `curve_A … s.t ≤ 19`
  present; no ≤21 `curve_A` anywhere (double-apply trap absent).
- Forbidden fields: no `tail21_of_large` (0 hits); a naive
  `t22_branchA` grep hits once — the theorem name
  `GoormaghtighH2T22Ext.no_t22_branchA_y4096` in Hunk 3, not a
  field. Acceptance should grep the field list (done above),
  not the bare substring.
- `sorry`: 2 hits pre and post, both in comments (:20, patched
  :2962) — patch introduces none. `native_decide`: 0 pre/post.
- Imports post: both `import h2_t20_t21_finite` and
  `import h2_t22_y4096_ext` present once each, at :12-13.

## Two textual nits for the main agent (neither blocks landing)

1. **Order label vs line order.** Sheet §2 says apply
   "BOTTOM-UP 5→4→3→2→1" with 5d first inside Hunk 5. That is
   not strictly bottom-up by line: Hunk 3 inserts at :3136
   (below Hunk 4's :3024-3064) and 5d(ii) replaces :2959-2977
   (above Hunks 2/4). Applying in sheet order with raw line
   numbers would shift Hunk 3's and 5d(ii)'s anchors; applying
   by the grep-unique text anchors (which the sheet also
   sanctions) is safe either way. This dry-run used strict
   line order 5c, 5b, 5a, 5d(i), H3, 4c, 4b, 4a, H2, 5d(ii), H1
   and every stated range was exact. Recommend main agent use
   that order, or text anchors, and re-grep between hunks as
   the sheet says.
2. **Hunk 2 trailing blank.** The `pronic19` block has no
   trailing blank and the sheet doesn't ask for one (unlike
   Hunk 3, where it does), so as written the list's last line
   sits directly against `/-! ## 1. Labelled inputs…` with no
   blank line (patched :3028-3029). Cosmetic only; add one
   blank at landing if house style wants it (net then +151).

## Not tested here (still owed at landing, sheet §1/§3)

Olean pre-builds for the two finite files, the bridge Lean
check, the 5-theorem axioms scratch, finite-file sha256
re-diff, and all docs updates. Textual applicability does not
raise the probability of first-check EXIT:0 on the elaboration
risks the sheet §4 pre-registers (`geom_sum_mul` form, repunit
defeq, `(solOfRaw …).y` defeq, cast shapes) — it only removes
range/anchor/wording decisions from landing time, which is
what it was for.

## Friction footer

- Friction: the sheet's own apply order (5→4→3→2→1, 5d first)
  contradicts its line anchors for Hunk 3 and 5d(ii); a
  mechanical line-number applier following the label literally
  would splice Hunk 3 ~15 lines off (after 4a/4b shifts) and
  5d(ii) after Hunk 2 had already moved its range — exactly
  the silent-misplacement class the correction pass was
  eliminating, surviving in the order label rather than a range.
- Rule (smallest fix): a multi-hunk sheet states ONE apply
  order that is strictly decreasing by anchor line (here:
  5c, 5b, 5a, 5d(i), H3, 4c, 4b, 4a, H2, 5d(ii), H1), or drops
  line numbers and mandates text anchors only; and every
  inserted block states its surrounding blank lines explicitly
  (Hunk 3 did, Hunk 2 didn't).
- Expected effect: next wiring sheet dry-runs with zero order
  interpretation; measure by the dry-run needing no deviation
  note from the sheet's stated order; keep/revise/prune at the
  next bridge RESULT-line change.
