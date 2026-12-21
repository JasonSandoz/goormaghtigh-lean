# t=20/21 assembly audit — wiring state and exact remainder

Date: 2026-12-20 (H2 swarm56 3/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Audit by grep/read of logs and
sheets against current file bytes; line numbers are current
at writing and drift — re-grep before quoting.

## 0. Verdict

**The t=20/21 dispatch wiring is already landed and checked.**
The "close modulo assembly wiring" phrasing in older sheets
(`drafts/t20_t21_wiring.md`, written 2026-12-19 pre-landing)
is superseded: do not re-apply that patch, and never restate
`curve_A` back to ≤21 (proved slices must not re-enter the
hypothesis). What remains for t=20/21 is not dispatch wiring
but the shared assembly debts in §3 — principally the `hg`
construction site, the `y ≤ 2000` route, an axiom print for
the glue/dispatch theorems, and LTS single-file packaging.
Ceiling: t=20/21 are discharged **inside `no_rawSol`
dispatch, conditional on `BridgeInputs`** (in particular
`hg`); neither slice is an unconditional standalone theorem,
and H2 remains open.

## 1. Landed pieces, verified against bytes/logs

| piece | artifact | status |
|---|---|---|
| Height t=20 | `y_lt_1800000_of_t_eq_20_branchA` (`h2_spectral_bridge_full.lean:2884`), `y < 1800000` from `hg : Global Shape.Local` | CHECKED; axioms `[propext, Classical.choice, Quot.sound]` in wiring log |
| Height t=21 | `y_lt_12800_of_t_eq_21_branchA` (`:2910`), `y < 12800` | same |
| Finite t=20 | `GoormaghtighH2T20T21Finite.no_t20_branchA` (`h2_t20_t21_finite.lean:291`): `12 ≤ y → y < 1800000 → y % 12 = 0 → x^2+x+1 = repunit y 40 → False` | CHECKED EXIT:0, 101s (`drafts/check_20261219_t20_t21_finite_v5.log`) |
| Finite t=21 | `no_t21_branchA` (`:694`), bound 12800, `repunit y 42` | same check |
| Glue | `repunit_sum_eq_of_rawSol` (`h2_spectral_bridge_full.lean:3183`), `no_t20_of_rawSol` (`:3233`), `no_t21_of_rawSol` (`:3245`) | in-file, checked as part of bridge |
| Dispatch | `no_rawSol` (`:3309`): Branch A `t ≤ 19 → curve_A`; `t=20/21 → no_t20/21_of_rawSol`; `t=22 →` finite y≤4096 + log split | CHECKED EXIT:0, 84s (`drafts/check_20261219_bridge_wiring.log`, 2026-12-20T07:23:55Z) |
| Field | `BridgeInputs.curve_A` (`:3084`) already shrunk to `6 ≤ s.t → s.t ≤ 19` | landed; doc comment records 20/21/22 discharge |
| Imports/oleans | `import h2_t20_t21_finite` (`:12`), `import h2_t22_y4096_ext` (`:13`); oleans present at repo root; finite sha256 `15395e74…dd17` pinned in `drafts/check_20261219_bridge_wiring_oleans.log` | landed; bridge sha256 `72dc569a…c39c` at writing |
| Hygiene | no `native_decide` in either file; `sorry` occurs only in comments; finite cert is kernel `decide` (`check20_filter`/`check21_filter`) | grep-verified this audit |

Interface notes (the three forms the wiring sheet flagged,
all resolved in-file): height consumes adapter `Sol` via
`solOfRaw s hsmall h4 (Or.inl h0) (by omega)` with
`(solOfRaw …).y` definitionally `s.y`; finite consumes
repunit-sum form, supplied by `repunit_sum_eq_of_rawSol`
(conclusion defeq to both finite files' `repunit` defs);
`12 ≤ s.y` by omega from `h0` + `s.hy`. The Python sweep
(`drafts/sweep_20261219_t20_t21.log`: t=20 candidates
150000, t=21 candidates 1083, hits `[]`) is corroboration
only — the Lean finite certificate is the evidence.

## 2. What the landed wiring does NOT cover

1. **`y ≤ 2000` at t=20/21.** `no_t20/21_of_rawSol` require
   `2000 < s.y` (height consumes `Sol` with that bound).
   In dispatch, `y ≤ 2000` routes through
   `closed_small_assembly` + `pronic_large_t` fields —
   both still labelled `BridgeInputs` fields
   (`:3047`/`:3056`); `h2_closed_small_assembly.lean` is
   absent (script coverage 970/970 only). So "t=20/21
   closed for all y" is false today; correct form is
   §0's ceiling.
2. **`hg` construction.** Height and tail (`t_le_22`) take
   `H.hg : Global Shape.Local`. The discharge
   `global_of_spectral @Spectral.inequality localBridge`
   (openai/math `d8a83e95f278`) is referenced only in
   comments (`:3039`); no construction site exists in-repo
   (grep: comment-only). This is assembly W8, last, shared
   by every slice — not t=20/21-specific, but it gates any
   unconditional quote.
3. **Axiom print for glue/dispatch.** The wiring log prints
   axioms for height/tail theorems (standard three only)
   but there is no `#print axioms no_t20_of_rawSol /
   no_t21_of_rawSol / no_rawSol` in file or log. The finite
   `decide` certificates must be confirmed free of
   `Lean.ofReduceBool` at the dispatch level (no
   `native_decide` anywhere, so expected clean — but
   unprinted is unmeasured).
4. **LTS packaging.** Bridge imports two repo-local modules
   (`h2_t20_t21_finite`, `h2_t22_y4096_ext`) plus OAI
   modules; LTS wants a single self-contained file, no
   external imports, no `#`-commands (the `#print axioms`
   block at `:2931–2956` must be stripped), no double-quote
   character. Concatenation is a packaging step with its
   own check; finite-file `decide` cost (~101s standalone)
   must fit CI 30 min / ~7 GB inside the assembled file —
   unmeasured in concatenated form.

## 3. Exact remaining wiring (ordered, main-serialized)

Nothing here is t=20/21 dispatch work; each item names its
owning queue so it is not staffed twice.

1. **Axiom scratch (cheap, do first):** main appends
   `#print axioms` for `no_t20_of_rawSol`,
   `no_t21_of_rawSol`, `no_rawSol` in a scratch copy (not
   the bridge file), one serialized check, accept subset
   of `{propext, Classical.choice, Quot.sound}`, any
   `sorryAx`/`ofReduceBool` = defect stop. Record log name
   here/in status sheet; this closes audit item §2.3.
2. **Assembly W1** (`drafts/assembly_w1_exec.md`): glue
   integration deleting `prime_factor`,
   `exists_prime_two_mod_three`, `ht6` arg (fields 10→8).
   Touches the same dispatch; re-check must re-confirm the
   t=20/21 branch lines survive verbatim (acceptance grep
   `no_t20_of_rawSol`/`no_t21_of_rawSol` call sites).
3. **`y ≤ 2000` route (W3/W4):** land
   `h2_closed_small_assembly.lean` + pronic discharge,
   delete `closed_small_assembly`/`pronic_large_t` fields.
   Only then does dispatch cover t=20/21 at all y without
   those two labels.
4. **`hg` construction (W8, last):** build
   `global_of_spectral @Spectral.inequality localBridge`
   at the leaf construction site; until then every
   t=20/21 quote carries "conditional on `hg`".
5. **LTS concatenation:** inline finite + t22-ext bodies
   (generator-emitted, never hand-edited), strip
   `#print axioms`, forbidden-token scan, full-file check
   with timing/memory recorded against CI caps. Stale-olean
   rule until then: rebuild finite olean whenever its
   generator reruns; sha pin above is the freshness check.

Explicitly **not** owed: re-running height/finite checks
(EXIT:0 on record), re-applying `t20_t21_wiring.md` patch
(superseded), ECM/bnfinit field-data routes for t=20/21
(parked off critical path by the height+finite close),
any `curve_A` restatement.

## 4. Quotable form

"t=20/21 Branch A slices are discharged in `no_rawSol`
dispatch (height `y<1800000`/`y<12800` + finite certificate,
bridge wiring CHECKED EXIT:0 84s, `curve_A` shrunk to
t≤19), conditional on `BridgeInputs` — notably `hg`
construction and the `y≤2000` closed-small/pronic fields;
not unconditional, not all-y standalone, H2 open."

## Friction footer

- Trouble: the pre-landing wiring sheet and the landed
  bridge coexist with opposite `curve_A` bounds (≤22/≤21
  in sheet vs ≤19 in file), and "close modulo wiring"
  survives in summary memory after the wiring landed —
  an agent staffing from the sheet would re-apply a
  superseded patch or re-label proved slices.
- Rule: assembly audits re-grep the dispatch call sites
  and field bound in current bytes before quoting any
  sheet's state; a landed wiring check retires its patch
  sheet in the same docs fold (mark superseded at top).
- Expected effect: t=20/21 stops consuming wiring slots;
  remaining effort goes to the shared debts (`hg`,
  closed-small, axiom print, LTS concatenation) under
  their existing queue names, quoted with ceilings.
