# swarm95 replacement — theory B1/B2/C1/C2 statement preflight checklist

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run here.
Scope: this file only. H2 OPEN. Purpose: main runs §4 verbatim
before ANY lean-slot dispatch of a theory statement file, so no
slot is spent rediscovering a defect a grep would have caught.
Companion: `drafts/swarm95_c1_fix_spec.md` (C1 fix + banking);
this sheet generalises its preflight to all four files and does
not supersede its §3 acceptance/banking rules.

## 1. Current state (observed this slot, light greps only)

| file | lines | imports | sorry/admit/axiom | `"` lines | namespace |
|---|---|---|---|---|---|
| `drafts/theory_b1_selmer.lean` | 93 | 3 (lines 1–3) | none | 0 | `GoormaghtighTheoryB1` (34–93) |
| `drafts/theory_b2_descent.lean` | 233 | 3 (lines 1–3) | none | 0 | `GoormaghtighTheoryB2` (49–210) |
| `drafts/theory_c1_coleman.lean` | 153 | **0 — FAILED/UNCHECKED** | none | 2 (28, 145) | `GoormaghtighH2TheoryC1` (37–142) |
| `drafts/theory_c2_disk.lean` | 265 | 1 (line 52) | none | 3 (30, 41, 251) | `GoormaghtighH2TheoryC2Disk` (54–248) |

Banked status is NOT read off the files: B1 (run 50854335906),
B2 (50855103096), C2 (50855108386) banked EXIT:0 per
`swarm95_c1_fix_spec.md`, yet B2/C1/C2 in-file footers still say
UNCHECKED and B1 carries no friction footer grep hit. In-file
status lines are stale bookkeeping, never evidence; only a banked
slot.log EXIT at a named head is. C1 EXIT:1 (run 50854345325,
head a8ca981) is the motivating failure: 0 imports, instance
synthesis died at line 67 (`LE ℕ`, `OfNat ℕ 3`), cascade after.

## 2. Sibling-import rule (authoring + any fix)

1. A new/edited theory statement file copies the import block of
   its closest CHECKED sibling at authoring time — never authors
   with 0 imports, never guesses a leaf module. Closest = shares
   the failing/needed constructs, not just the topic letter.
2. Exact blocks on record (do not improvise variants):
   - B1: `Mathlib.Algebra.Module.LinearMap.Defs`,
     `Mathlib.Data.ZMod.Basic`,
     `Mathlib.LinearAlgebra.FiniteDimensional.Defs`
   - B2: `Mathlib.Algebra.Module.LinearMap.Defs`,
     `Mathlib.Algebra.Module.Pi`, `Mathlib.Data.ZMod.Basic`
   - C2: `Mathlib.Tactic.Ring` (sole import, EXIT:0 proven)
   - C1 fix: exactly `import Mathlib.Tactic.Ring`, +1 line after
     the header comment, before the namespace (C2 placement,
     `theory_c2_disk.lean:52`); C2 is a construct superset of C1
     (same `3 ≤ t`, `2 * (t - 1)`, `List ℤ`, `value s = 0`, `rw`).
3. **Never wholesale `import Mathlib`** (standing rule: import
   only what is needed). No duplicate import lines. Imports sit
   before the namespace, one per line, `^import ` anchored.
4. 0 imports is dispatchable only with an explicit no-import
   waiver written in the file header naming why core Lean
   suffices — absent that, 0 imports = STOP (this is the C1 bug).
5. Any EXIT:1 fix spec names the exact literal import line(s)
   plus sibling EXIT evidence; "add a minimal import" unnamed is
   not diff-ready and must not be dispatched. Do not iterate
   import guesses across dispatches: one proven line beats one
   guessed line, and a second failure means read its first
   error, not add imports blind.

## 3. Checklist (all must pass; any STOP = no dispatch)

### A. Imports
- [ ] Import count ≥1 (or §2.4 waiver in header) and equals the
      expected count for that file (B1 3, B2 3, C1 1 post-fix,
      C2 1); each line byte-identical to §2.2.
- [ ] No `import Mathlib` bare/wholesale line, no duplicates,
      all imports above the namespace line.
- [ ] Diff vs last banked head for this file is only the intended
      lines (C1: +1 import line; statement text/fields untouched;
      footer status bookkeeping by main in same commit is allowed
      but is not part of the fix).

### B. Sorry / axiom hygiene
- [ ] Zero word-boundary hits for `sorry`, `admit`, `axiom` —
      including in comments: current files grep empty, so any
      hit is new text main must inspect; a hit in code = STOP,
      a hit in a comment must be reworded before dispatch so the
      grep stays a clean zero-signal.
- [ ] Zero `native_decide`, `#print`, `set_option` (no
      axiom-printing or option smuggling in a statement file;
      `#print axioms` belongs to a separate audit target if ever
      wanted, never folded into the statement dispatch).
- [ ] No new `theorem`/`lemma` with a proof body beyond the
      file's existing projection/`rw` shape unless the dispatch
      brief names it — statement files state types; a proof
      sneaking in changes what EXIT:0 would mean.

### C. Double quotes
- [ ] Every `"` is inside a comment/docstring, balanced on its
      line, and matches the known inventory (B1/B2: none;
      C1: lines 28, 145; C2: lines 30, 41, 251 — line numbers
      shift by the import diff, text must not). A `"` in code
      (string literal, stray quote) = STOP: no theory statement
      needs a string, and a stray quote is exactly the kind of
      paste corruption that wastes a slot.
- [ ] No curly/smart quotes (`“ ” ‘ ’`) anywhere — paste
      artefacts Lean will reject; retype as ASCII in comments.
- [ ] Dispatch passes the target by path only
      (`target: drafts/theory_<x>.lean`, empty args); file
      content is never embedded in shell/workflow quoting.

### D. Shape / labelling
- [ ] Exactly one namespace, opened and closed with the same
      name (§1 table); header still says STATEMENT ONLY and
      names what it does not discharge.
- [ ] Friction footer present (Trouble/Rule/Status); B1's
      missing footer is added by main before its next dispatch,
      not silently carried. Footer status updated to point at
      the dispatch being made — but CHECKED is written only
      after banking EXIT:0, never at dispatch time.
- [ ] Head being dispatched is named in the brief, and the
      expected sanity envelope is stated (C1/C2-like: wall ~1 s,
      RSS ~1.7 GB; a 0.24 s / 492 MB EXIT means nothing loaded —
      wrong target/head, do not bank as checked).

## 4. Acceptance greps — main runs verbatim before dispatch

From repo root, for the target file `F` (run for all four when
more than one is queued). Every expected output must match;
any mismatch = STOP, fix light, re-grep, only then dispatch.

```sh
F=drafts/theory_c1_coleman.lean   # set per target

grep -c '^import' "$F"            # B1=3 B2=3 C1=1 C2=1; 0 = STOP
grep -n '^import' "$F"            # byte-identical to §2.2 block
grep -n '^import Mathlib$' "$F"   # empty (no wholesale Mathlib)
grep -n '^import' "$F" | sort -t' ' -k2 | uniq -d -f1
                                  # empty (no duplicate imports)
grep -nwE 'sorry|admit|axiom' "$F"        # empty
grep -nE 'native_decide|#print|set_option' "$F"  # empty
grep -n '"' "$F"                  # only §3C inventory lines, in comments
LC_ALL=C.UTF-8 grep -nP '“|”|‘|’' "$F"  # empty (no smart quotes;
                                  # alternation, not a [..] class —
                                  # the class false-positives on
                                  # multibyte math symbols ℤ/≤/∣)
grep -n '^namespace\|^end ' "$F"  # one matched pair, §1 names
grep -ni 'statement only' "$F"    # ≥1 hit in header (B1/B2 title-case)
grep -n 'Friction footer' "$F"    # 1 hit (B1: add before dispatch)
wc -l "$F"                        # B1=93 B2=233 C1=154 post-fix C2=265
                                  # (± only the intended diff)
```

Plus, by eye in the same pass: the diff vs the last banked head
for `F` contains only intended lines (§3A), and the brief names
head, target, empty args, and the §3D sanity envelope. Scoring
and banking after the run follow `swarm95_c1_fix_spec.md` §3
(slot.log EXIT, never workflow conclusion; bank log + size +
sha256 even on failure; no RESULT line expected for lean kind).

## 5. Ceilings

Preflight PASS + EXIT:0 = statement elaborates, nothing more:
zero instances discharged at any curve/prime/disk/row, no
percentage moves, slice ≠ global, B1-weak/delta slack never
de-conditions a sigma row, cond2/verifier PASS ≠ vanishing.
C1 stays FAILED/UNCHECKED and uncitable until its redispatch
banks EXIT:0; B1/B2/C2 checked-statement status likewise never
quotes as B1/B2/C2 discharged.

Friction footer:
Trouble: C1 was authored and dispatched with 0 imports while
every sibling carried ≥1, burning a heavy slot on a grep-able
defect; in-file UNCHECKED footers also stayed stale after
B1/B2/C2 banked EXIT:0, inviting status to be read off the file
instead of the banked log; B1 lacks a friction footer entirely.
Rule: no theory statement dispatch without §4 greps matching
expected output verbatim, imports copied from the closest
checked sibling (§2), quotes comment-only against the §3C
inventory, and CHECKED written only from a banked slot.log EXIT
at a named head. Measure: zero theory dispatches failing on
imports/quotes/sorry that §4 would have caught, zero CHECKED
claims without run id + head + sha.
