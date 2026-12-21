# swarm98 — t8 corollary insert (final adapted text)

**UNCHECKED.** Light execute only: no Lean check, git,
heavy job, GitHub Actions, or download was run, and the
host file was **not edited**. Source:
`drafts/swarm97_t8_repunit_host_audit.md` §3 (adaptations
1–6) and §4 (insertion point), verified against the
current host text. H2 OPEN; nothing here is checked and
no percentage moves.

## 1. Host and insertion point

Host: `drafts/w1_checka_snippet.lean` (319 lines as read).
Insert **immediately after line 163**, i.e. after the end
of `eq_repunit_of_rawSol` (`:161-163`):

```lean
private theorem eq_repunit_of_rawSol (s : RawSol) :
    s.x ^ 2 + s.x + 1 = repunit s.y (2 * s.t) :=
  eq_repunit_of_mul s.hy s.heq
```

and before the blank line `:164` / section header
`/-! ## Prime divisors of x^2+x+1 (R3:150-208, verbatim) -/`
at `:165`, inside the existing
`/-! ## Multiplied equation to repunit equation` section
(`:146`). In-scope at that point (verified in host):
`RawSol` (from the snippet's insertion target),
`private def repunit (a n : ℕ) : ℕ :=
∑ i ∈ Finset.range n, a ^ i` (`:92`), and
`private theorem eq_repunit_of_rawSol` (`:161`).
The name `repunit16_eq_of_rawSol_t8` occurs in `drafts/`
only in the swarm96/swarm97 markdown sheets — in no
`.lean` host — so it is free to land.

## 2. Final text to insert (verbatim, whole diff)

```lean
private theorem repunit16_eq_of_rawSol_t8 (s : RawSol)
    (ht : s.t = 8) :
    s.x ^ 2 + s.x + 1 = repunit s.y 16 := by
  have h := eq_repunit_of_rawSol s
  rw [ht] at h
  exact h
```

That is the entire insert: one blank line before it
(separating it from `eq_repunit_of_rawSol` at `:163`)
and the existing blank line `:164` after it. No other
line of the host changes.

## 3. Why this form (swarm97 §3, applied)

- **`private`-matched:** `eq_repunit_of_rawSol` and
  `repunit` are both `private` in this host, so the
  corollary is `private` too. Do not silently widen;
  dropping `private` is main's call at landing only if
  the consumer lives in a different file than the
  snippet's insertion target (swarm97 §3.6).
- **No `hy` argument:** `RawSol.hy : 2 ≤ s.y` already
  carries it; the general lemma takes no `hy` either.
- **Bare `repunit`, no qualification:** the local
  `private def repunit :92` is the in-scope def;
  `GoormaghtighH2Free.repunit` is defined nowhere in
  `drafts/` and no import is added to reach it.
- **No general theorem re-landed:** `eq_repunit_of_rawSol`
  already is swarm96's general statement modulo name;
  only the t8 specialisation is new.
- **No identity cited:** proof references only
  `eq_repunit_of_rawSol` and `ht`; no
  `sub_one_mul_repunit_add_one`, no `geom_identity`,
  no `f_t`/`g_t`. Conclusion is the repunit equation
  `s.x ^ 2 + s.x + 1 = repunit s.y 16`, not `hW`/desk/
  slice form.

## 4. Unchecked caveat and pre-authorised fix

After `rw [ht] at h`, `h : s.x ^ 2 + s.x + 1 =
repunit s.y (2 * 8)`; `exact h` relies on `2 * 8`
reducing to `16` definitionally. This is expected to
hold for `Nat` literals but is **UNCHECKED**. If main's
serialized check rejects `exact h`, the fix — statement
unchanged — is either of:

```lean
  simpa using h
```

or restating the goal as `show s.x ^ 2 + s.x + 1 =
repunit s.y (2 * 8)` before `exact h`. No other proof
change is authorised by this sheet; anything beyond
that goes back to audit.

Target-file variant (only if the snippet is integrated
into the bridge target in the
`assembly_wiring_patch.md:118` qualified form instead):
swap `eq_repunit_of_rawSol` → `repunit_eq_of_rawSol`,
`repunit` → `GoormaghtighH2Free.repunit`, and drop
`private` per §3 above; no other change. Do not land
both variants, and do not also land in
`bridge_glue_draft.lean.txt` (swarm97 §4 fallback) —
that would duplicate the corollary.

## 5. Acceptance (main, serialized Lean check)

This sheet claims no check result. Acceptance is all of:

1. Diff is exactly §2 at the §1 point: corollary only,
   no second general theorem, no `hy` argument, no
   `GoormaghtighH2Free.` qualification, no new import,
   no other host line touched.
2. Host compiles with the insert (or with the §4
   `simpa`/`show` fix, statement identical).
3. No `sorry`/`admit`/new axiom introduced;
   `#print axioms repunit16_eq_of_rawSol_t8` shows only
   the standard axioms.
4. Proof body references only `eq_repunit_of_rawSol`
   and `ht` (plus `simpa`/`show` if §4 is invoked).

### Acceptance mutations (each must break compilation)

Run each mutation separately on the landed insert,
confirm failure, then revert:

- **M1 (exponent):** `repunit s.y 16` → `repunit s.y 15`
  in the conclusion. Must fail: `h` gives exponent
  `2 * 8 = 16`, not `15`.
- **M2 (hypothesis):** `(ht : s.t = 8)` → `(ht : s.t = 9)`,
  conclusion unchanged. Must fail: `h` then gives
  exponent `2 * 9 = 18 ≠ 16`.
- **M3 (base):** `repunit s.y 16` → `repunit s.x 16`.
  Must fail: `h` is about `s.y`, and nothing rewrites
  `s.x` to `s.y`.
- **M4 (LHS):** `s.x ^ 2 + s.x + 1` → `s.x ^ 2 + s.x`
  (drop the `+ 1`). Must fail: `h`'s LHS retains `+ 1`.

If any mutation still compiles, the insert is not
binding as intended (e.g. `simpa` closing a mutated
goal by simp-normalising both sides — recheck with the
`show` fix instead) and acceptance fails until
explained. M1/M2 are the swarm97 §5 mutations; M3/M4
are added here to bind base and LHS, which M1/M2 alone
do not test.

## 6. Ceiling

This lands exactly the t8 exponent-16 specialisation of
an already-present general lemma. It proves no `hW`,
desk equation, slice membership, bound, or congruence,
and discharges no C2/C3, Selmer, Coleman, or GRH item.
UNCHECKED until main's serialized check and the §5
mutations pass.

Friction footer:
Trouble: none new in execution — swarm97 §3 already
contained the final text; the residual friction is that
a correct-by-construction 6-line corollary still needs
a full sheet because the host is `private`-scoped, the
qualified def is out of scope in `drafts/`, and the
`2 * 8 ≡ 16` definitional step is unverified, so the
insert cannot be declared landed from the audit alone.
Rule: when an audit sheet already fixes the final text
and insertion line, the execute sheet should re-verify
only name-freedom, scope at the insertion point, and
host line numbers, then ship the verbatim insert with
its mutations — no re-derivation, no host edit, no
check claimed. Measure: §5 acceptance — corollary-only
diff after `w1_checka_snippet.lean:163`, mutations
M1–M4 each break compilation, axioms standard, Lean
check by main only (UNCHECKED until then).
