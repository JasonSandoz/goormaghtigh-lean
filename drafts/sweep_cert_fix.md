# Sweep certificate fix sheet (t = 20 / t = 21)

Date: 2026-12-19. Target check:
`drafts/check_20261219_t20_t21_finite.log` EXIT:1 (143s).
No Lean/git/heavy CAS run by author; main agent applies to
`drafts/gen_t20_t21_finite.py`, regenerates, rechecks serially.
Never hand-edit `h2_t20_t21_finite.lean`.

## Errors (all of them, grouped)

1. `h2_t20_t21_finite.lean:287:108` and `:689:135`:
   `maximum recursion depth has been reached` — the two
   filter theorems
   `(List.range 732).filter check20 = […] := by decide +kernel`
   and `(List.range 1067).filter check21 = […] := by decide +kernel`.
   Kernel/elaborator reduction of `List.range`/`List.filter`
   recurses once per element; default `maxRecDepth` (512) is
   below both ranges (732, 1067). This is a depth limit, not a
   false statement and not a timeout: the same `decide` shape
   at range ≤ ~500 would pass. `decide +kernel` does not raise
   the limit.
2. `:306:51 unknown tactic` + unsolved
   `12 * (5 * (41 * k)) = 2460 * k`: `by ring` with no ring
   tactic in the checked file's import closure. Root cause in
   the generator: `HEADER` (gen line 222) contains the literal
   two characters `\n` between the IntervalCases and Ring
   imports
   (`import Mathlib.Tactic.IntervalCases\nimport Mathlib.Tactic.Ring`
   inside the triple-quoted string), so the Ring import was
   not emitted as its own line in the checked generation.
   (Current generated file on disk does show the import —
   regenerated after the check; do not rely on that, fix the
   generator source so every regeneration is correct.)
3. Consequential, no separate fix: `:290` unsolved `False`
   (interface proof blocked on `hyk`), `:715` rcases failure
   (`check21_filter` failed, so `hmem` never reduced to the
   survivor disjunction). Both vanish when 1–2 are fixed;
   if `:715` persists after a green filter theorem, apply the
   pre-registered `simp only [List.mem_cons,
   List.mem_singleton] at hmem` template edit from
   `drafts/sweep_cert_gen_apply.md` risk (iv).

## Exact generator edits

### Edit A — recursion depth (emit_curve, gen lines ~150–153)

Replace

```python
    out.append(f"theorem check{t}_filter :")
    out.append(f"    (List.range {c['k_max'] + 1}).filter check{t}")
    out.append(f"      = {lst(c['ks'])} := by decide +kernel")
```

with

```python
    out.append("set_option maxRecDepth 8192 in")
    out.append(f"theorem check{t}_filter :")
    out.append(f"    (List.range {c['k_max'] + 1}).filter check{t}")
    out.append(f"      = {lst(c['ks'])} := by decide +kernel")
```

8192 > 1067 with headroom for the per-element `check`
reduction (membership in ≤27-element lists); scoped with
`in`, so no other theorem's elaboration changes.
`set_option … in` is not a `#`-command and contains no
double quote, so the generator lint scan (`native_decide`,
`sorry`, `#`, `"`) and the LTS forbidden list are unaffected.
Do not use a file-global `set_option` (would mask future
recursion blowups elsewhere in the file).

Fallback if 8192 still trips (pre-registered, in order):
raise to 16384 in the same template line; if that fails,
chunk the filter into `List.range'` blocks of 128 with one
`decide` per block — do not switch to `native_decide`
(forbidden) or shrink the bound (would break the height
corollary interface).

### Edit B — ring (two places, belt and braces)

B1. Fix `HEADER` gen line 222: replace the literal `\n`
with a real newline so the emitted imports read

```lean
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
```

(`Mathlib.Tactic.Ring` re-exports `Ring.RingNF`, which
defines the `ring` macro; verified in
`~/workspace/mathlib4/Mathlib/Tactic/Ring.lean`.)

B2. Remove the dependency anyway — gen line 176, replace

```python
            "  have hyk : 12 * (5 * (41 * k)) = 2460 * k := by ring",
```

with

```python
            "  have hyk : 12 * (5 * (41 * k)) = 2460 * k := by omega",
```

`omega` normalises nested constant coefficients
(12·5·41 = 2460) over the single variable `k`; no ring
normal form needed, and `omega` is already used elsewhere
in the generated file (disjunction cases, `hklt`), so this
adds no import. Keep B1 regardless: other generated shapes
may use `ring` later, and a literal `\n` in `HEADER` is a
latent corruption of whatever follows it.

### Edit C — generator self-check (prevent recurrence)

In `main()`, extend the lint scan so a literal backslash-n
in the emitted Lean fails before writing:

```python
    for bad in ["native_decide", "sorry", "#", chr(34), "\\n"]:
```

No legitimate emitted line contains `\n` (all strings are
plain identifiers/numbers), so this is free.

## Apply + recheck (main agent, serialized)

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/gen_t20_t21_finite.py --dry-run   # counts unchanged:
# RESULT … t20 survivors=19 k_max=731 decides=78 max_p=41
# RESULT … t21 survivors=24 k_max=1066 decides=90 max_p=59
python3 drafts/gen_t20_t21_finite.py
grep -n "maxRecDepth\|by omega\|Tactic.Ring" h2_t20_t21_finite.lean
./h2_check.sh h2_t20_t21_finite.lean \
  drafts/check_20261219_t20_t21_finite_v2.log
```

Accept EXIT:0. Expected cost: previous run reached both
filter theorems and the t21 interface in 143s despite
failing; green run should be same order (decide certificates
unchanged, only depth limit raised). Axioms via scratch
concatenation, standard three only, same turn as STATUS/
OBLIGATIONS update; t20/t21 closure then conditional only
on wiring the landed height corollaries
(`y_lt_1800000_of_t_eq_20_branchA`,
`y_lt_12800_of_t_eq_21_branchA`).

## Friction footer

- Trouble: filter-`decide` over `List.range 732/1067` hit
  default `maxRecDepth` 512 — the apply sheet estimated
  decide cost by certificate count/modulus but never compared
  range length against the recursion limit; and a literal
  `\n` in the generator `HEADER` silently ate an import,
  surfacing only as `unknown tactic ring` 300 lines later.
- Rule: generator briefs state, for every emitted `decide`,
  the recursion depth it needs (range length + per-element
  reduction) vs the 512 default, and emit
  `set_option maxRecDepth <n> in` whenever it exceeds it;
  emitted-file lint scans include literal `\n`/`\t` so
  template-string escapes fail at generation, not at check.
  Prefer `omega` over `ring` for constant-coefficient
  linear identities in generated code (one fewer import
  dependency per identity).
- Expected effect: first-check EXIT:0 for sweep-style
  certificates; template corruption caught in dry-run.
