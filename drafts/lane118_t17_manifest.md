# lane118-3 t17 bridge split manifest

Source monolith: `drafts/lane116_t17_bridge.lean`, 6146 lines,
sha256 `fb450f3f85335032b9454c3311e66069b3552373a3907f585b7cb73f45b820a9` (on ref, head 40163f3). GHA 51148214964 +
51148230432 SIGTERM 143, no slot.log, no verdict; monolith shape
not retried. Split: t17-only, one theorem per target, each
self-contained (Init only, no imports) with its own
`#print axioms` (expect "does not depend on any axioms").
Generated + verified by `drafts/lane118_t17_split.py`
(`drafts/lane118_t17_verify.log`, EXIT:0).

| order | target | lines | sha256 | decls (verbatim from monolith) | deps |
|---|---|---|---|---|---|
| 1 | `drafts/lane118_t17_01_shape.lean` | 141 | `a97fb274bbcbb37e5575ec646d6e3cf910c64b9ed56526d0a4927e3b54111e2e` | `sigmaCols17`, `sigmaD0_17`, `gammaCoords17Enlarged`, `pi2Gamma17Enlarged`, `imSigma17`, `shape_t17_enlarged` | none (self-contained; sigmaD0_17 carried verbatim for union completeness, unused by the theorem) |
| 2 | `drafts/lane118_t17_02_span.lean` | 70 | `1f0229a893de0dcefd9490d81e2d5c81f2607327b167af8b01fcd2095dc44af9` | `xorVec`, `combo`, `allCoeffs`, `gammaCoords17Enlarged`, `span_gamma_t17_enlarged_eq_univ` | none (self-contained) |
| 3 | `drafts/lane118_t17_03_cond1.lean` | 82 | `57291b35ca2d08f879fe62a6f250268c00951eda1ca0005a8d1660a3e97848f0` | `xorVec`, `combo`, `allCoeffs`, `zero35`, `sigmaCols17`, `gammaCoords17Enlarged`, `cond1_t17_enlarged` | none (self-contained) |
| 4 | `drafts/lane118_t17_04_cond2.lean` | 112 | `9246519591e350cfc8db99fff264ea7cada7348f3c105e027d4c0a11ed38091d` | `pi2Gamma17Enlarged`, `imSigma17`, `cond2_t17_im_eq_pi2Gamma_enlarged` | none (self-contained) |

Order: chunks are mutually independent; dispatch in order 1-4 or
in parallel (heavy-slot concurrency is per kind+target). No chunk
depends on another chunk or on any file besides itself.

Union accounting: t17 defs {sigmaCols17, sigmaD0_17, gammaCoords17Enlarged, pi2Gamma17Enlarged, imSigma17} and theorems
{shape_t17_enlarged, span_gamma_t17_enlarged_eq_univ, cond1_t17_enlarged, cond2_t17_im_eq_pi2Gamma_enlarged} -- every theorem exactly once across the
four chunks, every def at least once (replicated only where a
theorem needs it, hash-identical), helpers
{xorVec, combo, allCoeffs, zero35} replicated where needed, no
extra decls, no other slice. Verified by the split script.

## Dispatch: NOT-RUN, pending coordinator commit+push

None of the four targets is on the ref yet (`git ls-tree HEAD`
empty for `drafts/lane118_t17_*` at head 40163f3), so dispatching
now would hit the heavy-slot guard / be vacuous. After commit+push
of exactly these files, run:

```sh
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane118_t17_01_shape.lean \
  -f timeout_minutes=60
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane118_t17_02_span.lean \
  -f timeout_minutes=60
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane118_t17_03_cond1.lean \
  -f timeout_minutes=60
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane118_t17_04_cond2.lean \
  -f timeout_minutes=60
```

Acceptance per chunk (Lean slots carry no RESULT token): slot.log
must show the exact `target:` above, `head:` = the committed head,
`EXIT:0`, and the axioms line "does not depend on any axioms" for
that chunk's theorem. A SIGTERM/no-slot.log outcome is no verdict,
not a failure of the row; do not fall back to the monolith shape.
Only with all four chunks EXIT:0 is the t17 row quotable, and
then only with the whole ceiling in each chunk header (never bare
"t17 cond2=1"); closes=0, delta_paid unchanged.
