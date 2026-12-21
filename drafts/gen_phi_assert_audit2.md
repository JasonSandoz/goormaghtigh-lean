# gen_phi_bridge.py refuse-assert audit 2 (swarm61 7/10)

Static audit only: generator not run, no Lean/CAS/git. Every
`refuse_assert` callsite in `drafts/gen_phi_bridge.py` checked for
(1) inverted logic, (2) unreachable-fail (condition implied by
upstream asserts/construction), (3) pass-always (condition true
regardless of the input it purports to check).

Snapshot audited: `gen_phi_bridge.py` sha256
`79f12dbd4fe8cfc8c03efeb3d7c3093a143c14f96c7f36a77c95ec8655721244`,
1476 lines, 2026-12-20 ~07:58 PST. The file was being edited
concurrently during this audit (see F1); line numbers are that
snapshot's. Method: AST enumeration of callsites (72) and direct
`raise Refusal` sites (8, plus the one inside `refuse_assert`
itself), then per-condition reasoning against upstream asserts and
construction. Input files were read only to ground two claims
(denominator set, ambient row count).

## Verdict

- `refuse_assert` itself (L153-155) is not inverted:
  `if not condition: raise Refusal(reason)`. All 72 conditions are
  genuine `bool`s (comparisons, `isinstance`, `all`, `in`,
  `is None`/`is not None`, `not startswith`, `endswith`, subset);
  none passes a truthy non-bool.
- **No inverted condition remains in the snapshot.** One was present
  when the audit started and was fixed concurrently (F1) — it is
  the single most important finding, because it made the generator
  refuse its own pinned inputs.
- 15 of 72 callsites are unreachable-fail given upstream
  asserts/construction (redundant, mostly deliberate
  mutation-binding/code cross-checks — labelled as such below, not
  defects per se). Several more are pass-always w.r.t. the current
  registry/template literals, or alias-pass on `bool`/`float` JSON
  values (F2). All input-facing asserts are pin-shadowed (F3).

## F1 (was fatal, fixed concurrently): inverted divisibility at the denominator assert

At audit start the row check read (old L552)

```python
all(p % den != 0 for den in denominators)
```

with message "p divides a coefficient denominator". That tests
whether `den` divides `p`, not whether `p` divides `den`. The
pinned export's first-10-rows denominator set is `{1, 2}` (151
pairs with den 1, 39 with den 2; a0 is `["-1", "1"]`), and
`p % 1 == 0` for every `p`, so this refused **every** row of the
correct pinned input — exactly the recorded
`drafts/gen_phi_t10_20261220.log` line:
`REFUSE row 0: p=5 divides a coefficient denominator`.

Current snapshot L564 reads `all(den % p != 0 ...)`, which is the
correct direction (`p | den` iff `den % p == 0`). Note that as
fixed it is pass-always in the t10 configuration: denominators
`<= {1, 2}` (L515) and `p` an odd prime, so `p >= 3 > den >= 1`,
hence `den % p == den != 0`. It becomes live only if the
denominator set or scale generalises (e.g. t15 denominators
`{1,2,3,6}` with `p = 3`). Keep it; do not count it as a t10 check
that can fire.

Direction check of every other negated/inequality condition — all
correct: `index % p != 0` (L560, but see pass-always list),
`p not in s_fin` (L562), `denominators <= {1, 2}` (L515, subset
direction right), `key not in result_fields` (L397),
`re.search(...) is None` (L1315, refuse if found),
`not line.startswith("#")` (L1320), `chr(34) not in text` (L1310),
`den > 0` (L503), `p <= pmax` (L558), both length ranges
(L568/L570), `fp_mod(g, h, p) == []` (L596, `h | g`, operands not
swapped), symbol `[1] -> bit 0`, `[p-1] -> bit 1` (L260-266,
Legendre sign right), inverse products `N*M` then `M*N` (L641/
L643, orientation right), combo `== 1 << i` (L655),
`(scale * num) % den == 0` (L507; `den > 0` already asserted, so
Python's sign-of-divisor modulo is safe for negative `num`),
honest-slack chain (L464), `is_prime` trial division (L288-296:
2, then odd divisors; `n < 2` false; correct).

## F2 (live weakness): numeric equality alias-passes bool/float; pair coercion truncates

Row fields are type-strict (`isinstance(p, int) and not
isinstance(p, bool)`, L542/L544/L550), but CERT_JSON/export numeric
fields are checked by bare `==`: L412 `t`, L414 `rank`, L416
`dunit_hi`, L418 `Pmax`, L434 loop (`t/degree/index/threshold/
kerDimUpper`), L438 `descentPrimes` (elementwise), L452/L458
`certifyMode`, L468 `slack`. In Python `10.0 == 10` and, sharpest,
`False == 0`, so a JSON `certifyMode: false` or `slack: 5.0`
passes. Pin-shadowing (F3) means this cannot bite on the current
pinned inputs; it bites exactly when a pin is legitimately updated
and the new export is trusted through these asserts. Same class:
coefficient pairs go through `int(pair[0]), int(pair[1])`
(L496-499) — string pairs are the actual export format, so
coercion is intended, but it also silently truncates `5.9 -> 5`,
maps `True -> 1`, and accepts `" 5 "`. And `int(float("inf"))`
raises `OverflowError`, which the `except (TypeError, ValueError)`
does not catch: a crash, not a named refusal (again pin-shadowed).
Minimal fix if wanted: a strict-int helper (accept `int` non-bool
or decimal string, refuse the rest) applied to pair elements and
the L412-L468 numeric fields.

## F3 (structural): pin-shadowing — downstream asserts cannot fire on current inputs

L363/L367 sha256 pins run before every other input assert, so on
the current registry any mutated log/export dies at the pin and no
downstream assert is ever exercised. That is the intended
refuse-to-emit design, but it means: (a) the downstream asserts
are only as tested as the last deliberate re-pin; (b) mutation
testing any of them requires updating the pin in the same edit or
calling `load_inputs` with a doctored registry dict (it takes
`reg` as a parameter, so this is easy); (c) F2-class weaknesses
activate precisely at re-pin time. The two pin asserts themselves
are live and correctly directed.

## F4: unreachable-fail / redundant callsites (15)

Each is implied by upstream asserts or by construction; none can
be the first to fire. Most are deliberate (mutation-binding M4,
emitted-form restatement, code cross-check) — keep, but do not
count them as independent checks:

| Line | Condition | Implied by |
|---|---|---|
| 191 | `bool(b)` in `fp_divmod` | every caller passes `h` (len>=2, L568) or a `while b`-guarded gcd divisor. Also insufficient alone: `b = [0]` passes, then `pow(0, -1, p)` raises uncaught `ValueError`; unreachable via current callers (h monic, gcd inputs trimmed) |
| 327 | pivot exists in `f2_inverse_rows` | L623 rank == 10 on a square 10x10 mask matrix = invertible |
| 388 (part) | `tokens[0] == "RESULT"` | `result_lines` filtered by `startswith("RESULT ")`; `tokens[1]/[2]` and the length guard are live, short-circuit order correct |
| 523 | scaled a0 == `[-2, 0, ...]` | L519 fractions a0 == `[-1, 0, ...]` plus exact scale-clearing L507 (`scaled = 2 * fraction` entrywise) |
| 527 | scaled is 10x19 | L478 slice `ambient[:10]` + L485 each row len 19 |
| 560 | `index % p != 0` | index 512 = 2^9, `p` odd (L556): an odd divisor of 512 is 1, and `p` prime. Pass-always at t10; live only for a registry row with odd index factor (e.g. C13) |
| 564 | `den % p != 0` | see F1: dens in {1,2}, `p >= 3` |
| 570 | `1 <= deg h <= 18` | exact restatement of L568 `2 <= len(h) <= 19` |
| 613 | scaled bits == fraction bits | `scaled = 2*fraction` exactly and symbol divides by scale mod p; identical polynomials mod p. A code cross-check, not an input check |
| 641/643 | `N*M == I`, `M*N == I` | Gauss-Jordan construction, barring a bug in `f2_inverse_rows`/`f2_mat_mul` — code cross-check |
| 655 | combo row i == `1 << i` | entrywise restatement of L641 row i (emitted form; deliberate) |
| 667 | cert masks nonzero | rank 10 (L623); a zero row caps rank at 9 |
| 671 | inverse masks nonzero | L655 combo is a unit mask, so the selecting row is nonzero |
| 675 | every cert row selected | L643 `M*N == I`: `N` has no zero column |
| 680 | masks, inv masks < 2^10 | built from 10 bits / 10 selector bits; lower bound 0 by construction, unasserted and unneeded |

Direct raises L266/L285 (symbol value not +-1) are likewise
unreachable-fail given L557 prime + L600 irreducible + L257/L276
nonzero residue: in `F_{p^d}` a nonzero element to the
`(p^d - 1)/2` is +-1. Good defence if `fp_is_irreducible` ever
regresses. Conversely L257/L276 (zero residue) are live and
correctly directed. `fp_is_irreducible` returning `True` with an
empty loop for `deg h = 1` is pass-always but mathematically
right (linear is irreducible); loop bound `d // 2` is the correct
`i <= deg/2` test.

## F5: pass-always w.r.t. data outside the checked slice

- L478 `len(ambient) >= t` + slice: rows past the first 10 are
  never inspected. The pinned export has 39 ambient rows; 29 are
  unchecked by design (only 10 generators enter the bridge), but
  a malformed 11th row passes silently. Intended; record, don't
  "fix" to `==` without checking consumers.
- Extra JSON keys in CERT_JSON/export/provenance are ignored
  everywhere (only RESULT fields get exact dict equality, L400 —
  which also backstops L395/L397: an empty key `=x` or empty value
  passes those two and dies at L400). Extra-key drift in the
  export is pin-caught today, uncaught after a re-pin.
- L458 top-level `certifyMode` is checked only `if present`
  (absent in the pinned export; provenance L452 carries it).
  Pass-always when absent — deliberate optionality, but it means
  the top-level field can appear/disappear across re-pins with
  only the provenance copy binding.

## F6: assert ordering / cost

- L557 `is_prime(p)` runs before L558 `p <= pmax` and L580 exact
  p-sequence: a (pin-shadowed) huge `p` gets trial-divided up to
  `sqrt(p)` before the cheap bound refuses it. Swap L558 above
  L557 to make the bound protective. Similarly per-row asserts
  L556-L577 run before the exact-sequence asserts L580/L585, so
  on any input that eventually passes, L556/L557/L558/L562/L568/
  L575/L577 were already implied by the sequences — they are
  live as named diagnostics on mutated input, redundant as
  acceptance criteria. That ordering is fine; just don't read
  them as independent gates.
- Reason strings are built eagerly: L623's message calls
  `f2_rank(masks)` a second time even on success. Harmless here
  (pure, tiny); no reason expression in the file can crash or
  mutate (checked: `sorted(denominators)`, registry lookups,
  f-string interpolations all safe on the paths that reach them —
  e.g. L414/L416 `int(result_fields[...])` is safe because L400
  already pinned those fields to `"10"`/`"0"`).

## F7: non-Refusal escape paths (crash instead of named refusal)

All pin-shadowed or template-fixed today; listed so a re-pin
doesn't inherit them silently:

- `main` L1369 `out_before` read and L1380-ish `out_after` read in
  the `except Refusal` handler are outside any `try`: an
  unreadable/directory `--out` raises `OSError` uncaught, and a
  failure in `out_after` would mask the original refusal.
- JSON parse handlers catch `JSONDecodeError` (and
  `UnicodeDecodeError` for the export, L428) but not
  `RecursionError` (deeply nested JSON) or the `ValueError` from
  Python's int-string digit limit on a huge JSON integer literal.
- `int(pair)` `OverflowError` on `Infinity` (F2).
- `pow(denominator, -1, p)` in `symbol_bit_fraction` and
  `pow(scale, -1, p)` in `symbol_bit_scaled`: safe given dens in
  {1,2} reduced, scale 2, `p` odd; would raise uncaught
  `ValueError` if a future registry row broke those invariants
  before L564 could refuse (L564 checks raw dens, the `Fraction`
  path uses reduced dens, which divide raw dens, so the guard
  does cover it once F1's fix is in).

## F8: emitted-text scan (L1310-L1324) — backstop gaps, template-fixed

- L1315 forbidden-word regex `\bword\b` is case-sensitive and
  word-boundary anchored: `Sorry`, `sorryAx`, `nativeDecide`-style
  variants pass. Lean keywords are case-sensitive, so this is
  mostly theoretical; `sorryAx` is the one real token in that
  family not caught. Words not in the list at all (`unsafe`,
  `extern`, plain `decide`) are out of item-7 scope / intended.
- L1320 catches only line-initial `#`; an indented `#check` would
  pass the scan. The template contains no `#` at all, so this is
  scanner-generality only.
- L1324 final-newline is pass-always for the current template
  (body literal ends `end {namespace}\n`); L1310 no-double-quote
  is live as a template check (RESULT line quotes are stripped in
  `emit_lean`, registry strings quote-free). All four run after
  emission, before any write — ordering correct. Main's other
  refusals (unknown curve L1359, `--check` missing/differing
  L1397/L1404, write `OSError` L1418) are live, correctly
  directed, return 2; note `--check` still runs `load_inputs`
  first, so a refusal there pre-empts the byte comparison.

## F9: registry-vs-literal mixing (fail-closed, note for generalisation)

Asserts mix registry-driven values with t10 literals: field
`"t10"` (L410), RESULT head `"t10"` (L388), slack `== 5` (L464 —
pass-always for the current registry row `7 - 2 = 5 = honest_slack`,
a registry self-check, not an input check), rows/bits/rank `== 10`
(L533/L575/L623), scaled `10x19` (L527). Adding a second registry
row without touching these refuses (safe direction) rather than
mis-emitting. L464 is the one to watch: a future row with honest
slack != 5 would refuse even if internally consistent.

## Full callsite index (72)

Live input/template checks (pin-shadowed per F3 unless noted):
L257 zero residue (scaled), L276 zero residue
(fraction), L363/L367 pins, L378/L382 exactly-one lines,
L388 head tokens 1-2, L395 `=` in token, L397 no duplicate field,
L400 RESULT dict equality, L409 cert is dict, L410 field,
L412 t, L414 rank, L416 dunit_hi, L418 Pmax, L421 rows is list,
L429 export is dict, L434 export scalar loop (5 keys), L438
descentPrimes, L443 omittedModelBadPrimes, L450 provenance dict,
L452 provenance certifyMode, L458 top certifyMode (if present),
L468 export slack, L478 ambient present/>=t, L485 row length,
L492 pair shape, L503 den>0, L507 scale clears, L515 denominator
subset, L519 a0 exact, L533 row count, L537 row triple, L542/
L544/L550 element types (bool excluded), L556 p odd, L557 prime,
L558 p<=pmax, L562 p not in S_fin (only p=3 can fire given
p<=2000), L568 h length, L572 monic, L573 coeffs in [0,p),
L575 bits length, L577 bits in {0,1}, L580 p sequence, L585 h
degrees, L596 h|g, L600 irreducible, L618 recomputed==log bits
(the core check), L623 rank, L1310/L1315/L1320 emitted-text scan.
(55 callsites, L388 counted here for its live part.)

Unreachable-fail/redundant: F4 table (L191, L327, L523, L527,
L560, L564, L570, L613, L641, L643, L655, L667, L671, L675, L680;
15 callsites, plus the L388 `tokens[0]` part) plus direct raises
L266/L285.
Pass-always/alias-pass: L464 (registry literal), L1324 (template
literal), F2 alias cases, F5 unchecked-slice cases.

## Recommended minimal follow-ups (not applied; scope was audit-only)

1. Strict-int helper for pair elements + L412-L468 numerics (F2).
2. Move `p <= pmax` above `is_prime(p)` (F6).
3. Mutation-test recipe in the generator header: downstream
   asserts need a re-pin or doctored-registry `load_inputs` call
   to exercise (F3); add `sorryAx` to FORBIDDEN_WORDS if item 7
   intends it (F8).

## Friction footer

- Trouble: the audited file changed twice mid-audit (denominator
  assert fixed, `expected_h_degrees` row-6 corrected, +24 lines),
  invalidating line numbers and one headline finding between
  enumeration and write-up. Cost: full re-enumeration; benefit:
  caught F1 in both states with the refusal log as evidence.
- Rule: pin the audited file by sha256 + timestamp in the audit
  header (done above), and re-run the AST callsite enumeration
  immediately before writing; if the sha moved, diff conditions,
  not just line numbers.
- Expected effect: audit findings stay attributable to a definite
  generator version despite concurrent swarm edits.
- Guessed: nothing about Lean-side behaviour (out of scope, not
  run). Not guessed: callsite count/conditions (AST), denominator
  set and ambient row count (read from pinned export), F1 refusal
  (recorded log line).
