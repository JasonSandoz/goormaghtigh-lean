# swarm99 — W1 CheckA GHA 50875769011 error audit (light, read-only)

Date: 2026-12-21. Repo ls-verified at `~/workspace/goormaghtigh-lean`;
`drafts/w1_checka_snippet.lean` present, 326 lines. No git, no Lean, no
heavy job, no GHA dispatch run for this audit; `gh run view
50875769011 [--log-failed]` read-only only. Only this file written.

## Verdict

**All visible errors are one pre-existing dispatch-context defect, not a
proof defect, and not caused by the t8 corollary at lines 165–171.**
The run dispatched the insert-only snippet as a standalone file:

- GHA run `50875769011`, job `157034134429`, head
  `ba3e5893d842c192666f127669cf64ef3ba59c3f`, Lean 4.34.1,
  `lean -j1 -s65536 drafts/w1_checka_snippet.lean`, elapsed 1s
  (Lean wall 0.35s, max RSS 494668 KB), `EXIT:1`.
- The snippet header says so explicitly: lines 84–86 "snippet only,
  **not standalone**, not Lean-checked in the target context";
  lines 76–82 "IMPORTS: none in this snippet"; lines 3–14 give the
  insert point in `h2_spectral_bridge_full.lean` inside
  `namespace GoormaghtighH2Spectral` (reopened :2990), after
  `pronic19` ends :3028, where "`RawSol` (:3012) is then already in
  scope".
- Verified in the file as-is: **no `import` line, no `RawSol`
  definition** (only mentions in comments and uses at :161, :165,
  :213, :274, :324), and **zero occurrences of the token `sorry`**.
  Target `RawSol` verified at `h2_spectral_bridge_full.lean:3012-3020`
  (fields `x y t hx hy ht hy_even heq`), field-identical to glue
  `h2_bridge_glue.lean:50-58`.

Root cause chain: with no `RawSol` in scope, Lean auto-binds it as an
implicit `RawSol : Sort u_1` (exactly what the error contexts show).
`s : RawSol` is then not a structure, so every field projection
`s.x/s.y/s.t/s.hy/s.heq` is `lean.invalidField` and elaborates to a
recovery `sorry` placeholder. The `sorry`s in the log are Lean's
recovery terms, **not source `sorry`s**. Everything downstream
(`ring`, `omega`, the final `constructor <;> omega`) then operates on
`?m`-typed `sorry`s and fails as "unsolved goals". The same applies to
the missing imports (tactics/notation from Mathlib) — those errors are
in the part of the log the workflow's `tail -50` cut off (see
Friction); the full log is in the run's `heavy-slot-log` artifact,
not downloaded here (write restriction).

## Error-by-error (visible tail of `--log-failed`)

| # | Location | Error | Cause | Exact fix |
|---|---|---|---|---|
| 1 | :278:24, :278:30 | `lean.invalidField` on both `s.t` in `show 2 * s.t = s.t + s.t` (inside `ht6_and_y36_of_rawSol` :274–322) | `RawSol` auto-bound `Sort u_1`, no field `t` | None in the snippet. Check in target context (below), where `s.t : ℕ` from bridge_full:3015. Do **not** rewrite the `show`, add a local `RawSol`, or import `h2_bridge_glue` (duplicate-`RawSol` defeq trap, header :54–56). |
| 2 | :278:9 | unsolved goals `⊢ 2 * sorry = sorry + sorry`, ctx `h : sorry^2 + sorry + 1 = repunit sorry (2 * sorry)`, `h8 : sorry % 12 = 8` | Cascade of #1: `ring` cannot close an identity over recovery `sorry`s of unknown type | Same as #1; in context this is `2 * s.t = s.t + s.t` over `ℕ`, closed by the existing `ring`. No tactic change. |
| 3 | :275:35 | unsolved goals `⊢ sorry % 6 = 1 ∧ sorry % 36 = 20` (the `:= by` of `ht6_and_y36_of_rawSol`, statement :274–275) | Whole proof body collapsed: every `s.*` in :276–322 is a recovery `sorry`, so `heq/hfac1/hfac2/...` and final `constructor <;> omega` (:322) prove nothing | Same as #1. Body is verbatim from glue :253 (header :49; glue check on record EXIT:0 per header :19–20, not re-verified here). If this exact goal reappears **after** insertion (shifted by the insert offset), only then is it a real ht6 defect to debug. |
| 4 | :324:41 | `lean.invalidField` on `s.y` in `ht6_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8)` | Same auto-bound `RawSol` | Same as #1; statement is frozen (header :73–74), do not edit. |
| 5 | :325:4 | `lean.invalidField` on `s.t` in `s.t % 6 = 1` | Same | Same as #1/#4. |
| 6 | (contexts of #2/#3) | `RawSol : Sort u_1`, `sorry` placeholders throughout | Unknown identifier auto-bound + invalidField recovery; **no source `sorry`** (grep count 0) | No `sorry`-removal work exists. Fix is context, not proof text. |

## Pre-existing vs t8 corollary (lines 165–171)

- **Pre-existing / structural:** `ht6_and_y36_of_rawSol` (:274) and
  `ht6_of_rawSol` (:324) are declarations 15–16 of the original
  16-declaration closure (header :49–50), verbatim from glue
  :253/:303. Their errors need nothing but the missing `RawSol` +
  imports; they would fire identically on the pre-t8 snippet, and
  indeed the earlier `RawSol` uses at :161 (`eq_repunit_of_rawSol`)
  and :213 (`prime_factor_of_rawSol`) are subject to the same defect
  (their errors are above the `tail -50` cut, not absent).
- **Not the t8 corollary:** `repunit16_eq_of_rawSol_t8` (:165–170) is
  used nowhere else in the file (grep: single occurrence in the
  snippet); `ht6_*` does not depend on it, so it cannot cause
  errors at :275/:278/:324–325. No error at :165–171 appears in the
  visible log tail — but note the tail starts mid-log at :278, so
  that absence is **not** evidence the corollary elaborated; in
  standalone context its `s.t/s.x/s.y` (:166–167) hit the same
  invalidField defect in principle. Its in-context correctness is
  simply **unchecked by this run**. (By inspection only: after
  `rw [ht] at h`, `h : s.x^2+s.x+1 = repunit s.y (2*8)` and goal
  `repunit s.y 16`; `2*8` and `16` are defeq `ℕ` literals, so
  `exact h` should close it — a prediction, not a check.)
- **Header staleness (doc-only):** header still says "16-declaration"
  (:1, :34) and lists 16 declarations with exactly 3 public
  (:34–51); the t8 corollary makes 17 (still 3 public, corollary is
  `private`). Fix spec for whoever next edits the snippet: update
  :1/:34 count to 17 and insert the corollary in the list after
  #10 `eq_repunit_of_rawSol`, renumbering 11–16 → 12–17. Not done
  here (write-only-this-file scope).

## Exact fix spec (main agent)

1. **Do not re-dispatch `drafts/w1_checka_snippet.lean` standalone.**
   It can never pass as-is, by design.
2. Run Check A as the header prescribes (:3–14, :84–86): insert the
   whole snippet block into `h2_spectral_bridge_full.lean` inside
   `namespace GoormaghtighH2Spectral`, immediately after `pronic19`
   ends (:3028) and before the §1 comment (:3029) / `BridgeInputs`
   (:3037), blank line before/after; leave all 10 `BridgeInputs`
   fields untouched (field/ht6 deletion is Check B, never combined).
3. Dispatch/check **that target file** (serialized local or GHA
   per-target slot, main agent's call). Add imports only on an
   unknown-identifier failure, one per re-check, only from the six
   candidates at header :78–81; never wholesale Mathlib, never
   `h2_bridge_glue`.
4. Acceptance for this error class: no `invalidField`, no
   `RawSol : Sort u_1` context, no recovery `sorry` at the shifted
   ht6 lines. Any residual error at shifted :275/:278/:324 positions
   is then a genuine in-context defect and should be reported with
   the full (non-tail) log.
5. Rejected alternative: a standalone harness copying the `RawSol`
   structure + imports around the snippet. It would only test a copy,
   risks divergence from bridge_full:3012, and proves nothing about
   Check A integration; use only if a cheap smoke test is explicitly
   wanted, labelled as such, never merged into the snippet.

## Ceiling of this run/audit

- Run 50875769011 proves **only** that the standalone dispatch is
  invalid; it is **zero evidence** for or against the snippet's
  correctness in target context, the t8 corollary, or ht6. It closes
  no curve, no branch, not H2 (header :86–88 stands).
- This audit is static (file + log reading); no Lean was run, glue
  EXIT:0 and bridge_full state are taken from the header / spot
  grep, not re-verified. Full error enumeration would need the
  `heavy-slot-log` artifact (head of log cut by `tail -50`).

## Friction footer

- Friction: an insert-only, explicitly "not standalone" snippet was
  dispatched as a standalone GHA target, burning a slot to rediscover
  its header; and the workflow's `tail -50` hid the first/root errors
  (missing imports, :161/:213 `RawSol` uses), leaving only cascade
  errors visible — inviting a misread as an ht6/t8 proof failure.
- Smallest fixing rule: before dispatching a `drafts/*.lean` target,
  grep its header for `not standalone` / `INSERT POINT` and refuse
  standalone dispatch of such files (dispatch the named host file
  instead); and surface the **head** of Lean errors (e.g. first 50
  `error` lines) alongside the tail in the slot log summary.
- Also: snippet header declaration count went stale when the t8
  corollary was inserted (16 → 17) — update header counts in the
  same edit that adds a declaration.
