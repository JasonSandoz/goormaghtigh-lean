# swarm98 — t18 wrapper Fix-1 apply check (verify only, NOT applied)

Date: 2026-12-21. Scope ONLY this file. Verified
`drafts/swarm97_cond2_main_owed_fixes.md` Fix 1 diff
against current `drafts/t18_cond2_prod_wrapper.py`
(385 lines, 14,566 B) by light read/grep + an in-memory
hunk parser. **Nothing applied**: wrapper untouched, no
git/Lean/heavy/GHA/download. Main applies.

## Verdict

**Content: exact. Patch headers: one off-by-one.**
Every context/removal line in all 7 hunks matches the
current wrapper byte-for-byte at the stated old-side
line numbers — no drift since swarm97. But hunk 1's
header undercounts its new side, so every later hunk's
new-side start is 1 low. Apply by manual edits
(bottom-up, §Apply order) and this does not matter;
apply by extracting the ```diff block as a patch and
main must first fix the headers (table below) **and**
strip the three `†` markers, or the patch inserts them
literally into the docstring. Blank context lines in
the md diff are single-space lines — fragile under
copy/paste, another reason to edit manually.

## Line-by-line hunk verification

Old-side = current wrapper lines. All match exactly.

| Hunk (swarm97 header) | Old lines | Context/removals verified | Adds | Header ok? |
|---|---|---|---|---|
| `@@ -2,12 +2,15 @@` | 2–13 | blank, GATED…, from a landed…; −L5 `ceil10(64 + T18_DIAG_LMAX + 15) (t14 pricing rule).`, −L6 `No diag pricing…N=7500 first);`, −L7 `this wrapper must not…`; blank, Chain…; −L10 `…cap3600 frozen ->…`; Acceptance…, GRH=1…, Missing RESULT… | 8 (ceil10(80…) header, 3×† diag EXIT:4 lines, 3× prod-cap-required, `cap=T18_PROD_CAP` chain) | **NO: new side is 16, not 15** (12 −4 +8) |
| `@@ -18,7 +21,8 @@` | 18–24 | blank, GHA-ONLY…, `--ref …R1.H2, env via`; −L21 `heavy-slot env input: T18_PROD_N=<n> T18_DIAG_LMAX=<lmax>.`; `"""`, blank, `import hashlib` | 2 (env line split, adds `T18_PROD_CAP=<seconds> T18_PROD_CAP_DECISION=<jason-decision-ref>.`) | counts ok; start should be +22 |
| `@@ -50,7 +54,6 @@` | 50–56 | VERIFIER, TOY_CAP, CAL_CAP; −L53 `TREE_CAP = 3600`; FULL_REPS, TOY_N, blank | 0 | counts ok; start should be +55 |
| `@@ -172,13 +175,24 @@` | 172–184 | `if not n_raw…`, fail(2,…), `n, lmax = …`; −L175 `expect = -(-(64 + lmax + 15) // 10) * 10`, −L176 `…expect_ceil10_64_Lmax_15=…`; `if n != expect:`, fail, `return n`, blank, blank; then `def run_step…`, argv, stop_hb | 13 (80-form expect+print, blank×2, `def prod_cap():` 9 lines incl. fail-closed EXIT:2, blank×2 — net of the 2 removals: 13−2+13=24 ✓) | counts ok; start should be +176 |
| `@@ -286,6 +300,7 @@` | 286–291 | `return 2`, blank, `n_prod = prod_n()`; `common_start = (`, memGateB…, queue=… | 1 (`tree_cap, cap_decision = prod_cap()` after L288) | counts ok; start should be +301 |
| `@@ -331,7 +346,7 @@` | 331–337 | blank, `memgate()  # re-checked…`, `tree_rc = run_step(`; −L334 `"tree", TREE_CAP,`; selmer/disk-mod/disk-reps lines | 1 (`"tree", tree_cap,`) | counts ok; start should be +347 |
| `@@ -341,7 +356,7 @@` | 341–347 | `--output", OUT_JSON],`, TREE_LOG, START f-string; −L344 `f"cap3600-frozen gp-timeout600 {utc()} IN-RUN "`; common_start/export/kerDimUpper lines | 1 (`f"cap{tree_cap} cap_decision={cap_decision} gp-timeout600 …"`) | counts ok; start should be +357 |

Corrected headers if patching (old side unchanged):
`-2,12 +2,16`, `-18,7 +22,8`, `-50,7 +55,6`,
`-172,13 +176,24`, `-286,6 +301,7`, `-331,7 +347,7`,
`-341,7 +357,7`. Net +16 lines: 385 → **401**.

Completeness cross-checks (current wrapper):
- Defect grep `64 \+ lmax|ceil10\(64|cap3600|TREE_CAP`
  = exactly 6 hits: L5, L10, L53, L175, L334, L344 —
  every one is removed/replaced by a hunk above; no
  other `TREE_CAP` use, no other `3600` anywhere.
- Only other `64` hits: L39 sha256 pin (do not touch)
  and L176 `expect_ceil10_64_Lmax_15` (removed by
  hunk 4 — note swarm97's post-apply grep pattern
  would NOT catch L176 if it survived; §Post-apply
  grep 1 below adds `ceil10_64`).
- `prod_cap()` dependencies already present: `os`
  imported L26, `fail()` defined above `prod_n()`;
  call site L288 is in `main()`, `tree_cap`/
  `cap_decision` are main-locals in scope at both
  uses (tree run_step, START line). No new import.
- Semantics as spec'd: `cap_raw.isdigit()` + `> 0` +
  non-empty stripped decision, else EXIT:2; no
  default, no whitelist (3600 neither asserted nor
  banned). Decision string is interpolated unsanitised
  into the START line — cosmetic log-token risk only,
  main may leave as spec'd.
- Ordering caveat vs swarm97 post-apply check 3:
  `prod_cap()` runs after `prod_n()` and after
  `preflight()` (L283: pins, gp symlink, memgate,
  slot-out creation) but before toy — so "EXIT:2
  before toy" holds on GHA, but a local run never
  reaches the gate (preflight fails closed first);
  don't behaviour-test by running the wrapper locally.

## Exact apply order (main)

Pre-apply guard: `wc -l` = 385 and defect grep above
= the same 6 hits at L5/10/53/175/334/344. Any
difference ⇒ STOP, wrapper drifted since this check,
re-verify before editing.

Apply **bottom-up** so original line numbers stay
valid for every edit:

1. Hunk 7 (L344): `cap3600-frozen` f-string →
   `cap{tree_cap} cap_decision={cap_decision}` form.
2. Hunk 6 (L334): `"tree", TREE_CAP,` →
   `"tree", tree_cap,`.
3. Hunk 5 (after L288 `n_prod = prod_n()`): insert
   `    tree_cap, cap_decision = prod_cap()`.
4. Hunk 4 (L175–176 + insert before L182
   `def run_step`): 64→80 expect/print; insert
   blank, blank, `def prod_cap():` block (9 lines),
   blank, blank — i.e. two blank lines between
   `return n` and `def prod_cap`, two after it.
5. Hunk 3 (L53): delete `TREE_CAP = 3600`.
6. Hunk 2 (L21): split env line, add
   `T18_PROD_CAP=<seconds> T18_PROD_CAP_DECISION=<jason-decision-ref>.`
7. Hunk 1 (L5–7, L10): ceil10(80…) header; diag
   EXIT:4 lines **with `†` stripped**; prod-cap
   required lines; chain `cap=T18_PROD_CAP`.

## Post-apply greps (main, before any dispatch)

Expected post-apply line numbers assume exact apply
(401 lines total):

1. `grep -nE '64 \+ lmax|ceil10\(64|ceil10_64|cap3600|TREE_CAP|†' drafts/t18_cond2_prod_wrapper.py`
   → **zero hits** (exit 1). L39 pin `64` is not a hit.
2. `grep -nE '80 \+ lmax \+ 15|ceil10\(80|ceil10_80' …`
   → exactly L5 (header), L179 (expect), L180 (print).
3. `grep -n 'T18_PROD_CAP' …` → L9, L10, L14, L26,
   L187, L188, L190 (7 hits; L10/L188/L190 are the
   `_DECISION` forms). `grep -n 'prod_cap\|tree_cap'`
   → def L186, call L304, uses L350 + L360.
4. `wc -l` → 401. Syntax, no bytecode written:
   `python3 -c "compile(open('drafts/t18_cond2_prod_wrapper.py').read(),'w','exec')"`
   → silent exit 0.
5. Optional gate unit-check without running the
   wrapper: import the module (top-level is constants
   only, `__main__` guard) and call `prod_cap()` with
   env unset ⇒ SystemExit 2; with
   `T18_PROD_CAP=3600 T18_PROD_CAP_DECISION=test`
   ⇒ returns `(3600, 'test')` (proves no whitelist).
6. Dispatch still separately requires landed diag
   Lmax (absent — EXIT:4 at N=7500, run 50853836543),
   Np = `ceil10(80+Lmax+15)`, recorded Jason cap
   decision, Jason's N>7500-vs-structural-vs-defer
   call. This fix authorises no launch; labels stay
   GRH-conditional / cond1=1 / Stage-1-not-true-Ann.

FOLD: swarm97 Fix 1 (t18 wrapper ceil 64→80, cap3600
deleted for required `T18_PROD_CAP`+`_DECISION`
EXIT:2) verified line-by-line against current
385-line wrapper — all 7 hunks' context/removals
exact, no drift, defect hits exactly L5/10/53/175/
334/344 all covered; only flaw is hunk-1 header
`+2,15` should be `+2,16`, cascading all later
new-side starts −1 (corrected headers in sheet,
final 401 lines). Main applies bottom-up H7→H1,
strips 3×`†`, then post-greps: defect pattern
(incl. added `ceil10_64`/`†`) zero, 80-form at
L5/179/180, `T18_PROD_CAP` 7 hits, compile clean.
Not applied here; no dispatch authorised, diag Lmax
still absent, cap/N>7500 still Jason's.

Friction: the diff was content-exact but not
patch-exact — a hand-written hunk header miscount
(+15 vs +16) plus `†` markers inside added lines
mean "apply verbatim" would either fail or insert
markers, and only a mechanical hunk-body count
caught it. Smallest fixing rule: diff-ready sheets
state net line delta + final `wc -l`, and any
annotation markers live outside the diff block (or
the sheet says "manual edits, bottom-up" up front).
Measure: next diff-ready sheet's headers recount
clean under the same in-memory parser, zero
corrections needed at apply-check.
