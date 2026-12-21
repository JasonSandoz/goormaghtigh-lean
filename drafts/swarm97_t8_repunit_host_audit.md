# swarm97 — t8 repunit host audit (where swarm96 text lands)

**UNCHECKED, light audit only.** No Lean check, git, heavy
job, GitHub Actions, or download was run. Scope: this file
only; signatures grepped in `drafts/`, no proof bodies
audited. Input: `drafts/swarm96_t8_repunit_lean_stmt.md`
§1 text (`repunit_eq_of_rawSol` + `repunit16_eq_of_rawSol_t8`).
H2 OPEN; nothing here is checked and no percentage moves.

## 1. Verdict

No file in `drafts/` defines all three of `RawSol`,
`GoormaghtighH2Free.repunit`, and
`sub_one_mul_repunit_add_one`, and swarm96 §1 cannot be
pasted verbatim into any drafts host. Worse, its general
theorem already exists in both candidate hosts under the
name `eq_repunit_of_rawSol`, with the `hy` hypothesis
already absorbed by a `RawSol` field. The only genuinely
new content to land is the t8 corollary
`repunit16_eq_of_rawSol_t8` (name occurs nowhere else in
`drafts/`), adapted as in §3, inserted as in §4. Landing
swarm96's general theorem as well would duplicate
`eq_repunit_of_rawSol` and, in one host, collide by name
with a different statement (§2).

## 2. Host files found in `drafts/` (signatures only)

| Symbol | Drafts definition(s) |
|---|---|
| `structure RawSol` | `bridge_glue_draft.lean.txt:49` (ns `BridgeGlueDraft:43`); copy at `assembly_restatement_draft.lean.txt:19` (ns `GoormaghtighH2AssemblyRestatement:15`, no `repunit`, no equation lemma — **not a host**) |
| `def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i` | `bridge_glue_draft.lean.txt:46` (local, unqualified); `private def repunit` at `w1_checka_snippet.lean:92`; ~10 further scratch copies in other drafts, none defining `RawSol` |
| `sub_one_mul_repunit_add_one` | **No definition in `drafts/`** (grep: mentions only). Quoted landed form: `GoormaghtighH2Free.sub_one_mul_repunit_add_one`, `h2_free_kills.lean:33`, `(y-1)*R_{2t}(y)+1 = y^(2t)` (`assembly_wiring_patch.md:113-118`, `closed_small_assembly_audit.md:42-44`) — outside `drafts/`, imported by neither candidate host |
| `namespace GoormaghtighH2Free` | **Absent from `drafts/`**; the qualified `GoormaghtighH2Free.repunit` in swarm96 §1 is out of scope in every drafts host |

Candidate hosts, both already containing the general lemma:

- **`drafts/w1_checka_snippet.lean`** (preferred, §4): no
  imports/namespace of its own — a snippet for insertion
  into the bridge target where `RawSol` (`:3012` there) is
  already in scope (header `:12`, `:54-55`); local
  `private def repunit :92`; `private lemma geom_identity
  (c n : ℕ) : c * repunit (c + 1) n + 1 = (c + 1) ^ n`
  `:131`; `private theorem eq_repunit_of_mul {x y t : ℕ}
  (hy : 2 ≤ y) (hmul : (y - 1) * (x ^ 2 + x + 1) =
  y ^ (2 * t) - 1) : x ^ 2 + x + 1 = repunit y (2 * t)`
  `:151`; `private theorem eq_repunit_of_rawSol (s : RawSol)
  : s.x ^ 2 + s.x + 1 = repunit s.y (2 * s.t)` `:161-163`.
- **`drafts/bridge_glue_draft.lean.txt`**: standalone
  (`namespace BridgeGlueDraft:43`, imports `:35-41`, none
  of them `h2_free_kills`); `def repunit :46`;
  `structure RawSol :49-57`; same `geom_identity :102`,
  `eq_repunit_of_mul :122`, `eq_repunit_of_rawSol :141-143`
  (non-`private`). **Name collision:** `theorem
  repunit_eq_of_rawSol (s : RawSol) : repunit s.x 3 =
  repunit s.y (2 * s.t)` already at `:145-148` — swarm96's
  general theorem cannot land here under its §1 name at all.

`RawSol` shape (identical in both copies, fields `:50-57`
of bridge_glue): unparameterised, fields `x y t : ℕ`,
`hx : 2 ≤ x`, **`hy : 2 ≤ y`**, `ht : 3 ≤ t`,
`hy_even : Even y`, `heq : (y - 1) * (x ^ 2 + x + 1) =
y ^ (2 * t) - 1` (multiplied form, not repunit form).

## 3. Adaptations swarm96 §1 needs (exhaustive)

Against swarm96 §4's two permitted adaptations, both
resolve concretely, plus two it did not foresee:

1. **`RawSol` shape (§4.1): no parameterisation, exponent
   verbatim.** `s.t` field, `2 * s.t` as written; `s.heq`
   is the multiplied form, so the lemma is not vacuous —
   but see (3).
2. **`hy` argument: delete it.** `RawSol.hy : 2 ≤ s.y`
   already carries exactly `1 < s.y`; swarm96 §1's own
   rule ("drop the explicit `hy`, use that field") applies.
   This is also why `eq_repunit_of_rawSol` in both hosts
   takes no `hy`. The `y ≤ 1` exclusion (§3 there) is
   already discharged by the structure, not owed upstream.
3. **General theorem: do not land.** `eq_repunit_of_rawSol`
   (`w1_checka_snippet.lean:161`, `bridge_glue_draft.lean.txt:141`)
   is swarm96's `repunit_eq_of_rawSol` modulo name, the
   deleted `hy`, and the local-vs-qualified `repunit`.
   Landing both duplicates one link under two names; in
   bridge_glue the swarm96 name is taken by the
   `repunit s.x 3 = …` statement. If a downstream header
   must cite the swarm96 name, cite `eq_repunit_of_rawSol`
   as its landed form instead of adding an alias wrapper.
   (Exception: the bridge *target* file, outside `drafts/`,
   where `assembly_wiring_patch.md:113-118` already specs
   `theorem repunit_eq_of_rawSol (s : RawSol) : s.x ^ 2 +
   s.x + 1 = GoormaghtighH2Free.repunit s.y (2 * s.t)` —
   no `hy`, qualified `repunit` — via the landed
   `sub_one_mul_repunit_add_one`. That spec, not swarm96
   §1 verbatim, is the target-file form.)
4. **Repunit identity (§4.2): landed form matches, but is
   not in scope here.** Quoted `h2_free_kills.lean:33` form
   `(y-1) * repunit y n + 1 = y ^ n` is exactly swarm96's
   assumed form, over `ℕ` — no `+1`-deletion or `ℤ`
   adaptation. But neither drafts host imports it, and
   both use a local `repunit`; the in-scope substitute is
   `geom_identity (y - 1) (2 * t)` with `y - 1 + 1 = y`
   rewritten — which is precisely how the existing
   `eq_repunit_of_mul` already proves the general lemma.
   So no proof-body adaptation is needed at all once (3)
   is accepted: the corollary below uses no identity.
5. **`repunit` qualification: drop `GoormaghtighH2Free.`.**
   In either drafts host the conclusion must read bare
   `repunit s.y 16` (local def, same Finset-sum body).
   Do not add an import to reach the qualified def; that
   is target-file wiring (see (3) exception), and
   `w1_checka_snippet.lean:54-55` forbids importing the
   glue draft (duplicate `RawSol`).
6. **`private` marker (w1 host only): match the host.**
   `eq_repunit_of_rawSol` is `private` in w1; land the
   corollary `private` too unless its consumer
   (`t8_w_eq_of_upstream_model` chain) lives in a
   different file than the snippet's insertion target —
   main decides at landing; do not silently widen.

Adapted text to land (the whole of it):

```lean
private theorem repunit16_eq_of_rawSol_t8 (s : RawSol)
    (ht : s.t = 8) :
    s.x ^ 2 + s.x + 1 = repunit s.y 16 := by
  have h := eq_repunit_of_rawSol s
  rw [ht] at h
  exact h
```

Unchecked caveat for main's serialized check: after
`rw [ht]`, `h : s.x ^ 2 + s.x + 1 = repunit s.y (2 * 8)`;
`exact h` relies on `2 * 8` reducing to `16` definitionally.
If that fails, `simpa using h` (or `show … = repunit s.y
(2 * 8)`) is the fix — statement unchanged either way.
`f_t`/`g_t` appear nowhere, per swarm96 §5; conclusion is
the repunit equation, not `hW`/desk/slice form.

## 4. Exact insertion point

**Primary: `drafts/w1_checka_snippet.lean`, immediately
after line 163** (end of `eq_repunit_of_rawSol`, `:161-163`),
i.e. between the blank line `:164` and the section header
`/-! ## Prime divisors of x^2+x+1 (R3:150-208, verbatim) -/`
at `:165`, inside the existing
`/-! ## Multiplied equation to repunit equation` section
(`:146`). Rationale: it is the snippet actually destined
for the bridge target, `RawSol`/`repunit`/`eq_repunit_of_rawSol`
are all in scope there, the corollary name is free, and
the t8 statement then sits with the general lemma it
specialises. On snippet integration into the target, the
corollary travels with the section; if the target instead
takes the `assembly_wiring_patch.md:118` qualified form,
swap `eq_repunit_of_rawSol`→`repunit_eq_of_rawSol` and
`repunit`→`GoormaghtighH2Free.repunit` in the corollary
and drop `private` per §3.6 — no other change.

**Fallback: `drafts/bridge_glue_draft.lean.txt`, after
line 148** (end of the existing `repunit_eq_of_rawSol`,
`:145-148`), before the `/-! ## Prime divisors …` header
at `:150`, same section (`:117`), corollary non-`private`
to match that host. Use only if w1 is superseded; landing
in both hosts duplicates the corollary.

Not hosts: `assembly_restatement_draft.lean.txt` (RawSol
copy, no `repunit`/lemma — would need both imported in);
the ~10 other scratch `def repunit` drafts (no `RawSol`).

## 5. Acceptance and ceilings

Acceptance (main, serialized check; this sheet claims no
check result): corollary landed verbatim as §3 at the §4
point; no second general theorem, no `hy` argument, no
`GoormaghtighH2Free.` qualification, no new import;
proof body references only `eq_repunit_of_rawSol` and
`ht`; no `sorry`/`admit`/new axiom, `#print axioms`
standard; mutation `16 → 15` (or `ht : s.t = 9`) breaks
compilation. Ceilings: this lands exactly the t8
exponent-16 specialisation of an already-present general
lemma. It proves no `hW`, desk equation, slice membership,
bound, or congruence, and discharges no C2/C3, Selmer,
Coleman, or GRH item; swarm96's general-theorem proof
skeleton (§2 there) is already realised as
`eq_repunit_of_mul`/`eq_repunit_of_rawSol` and needs no
re-landing.

Friction footer:
Trouble: swarm96 §1 was drafted against assumed landed
signatures, but in `drafts/` the general lemma already
exists as `eq_repunit_of_rawSol` (both hosts), `RawSol.hy
: 2 ≤ y` already absorbs its `hy`, `GoormaghtighH2Free.repunit`
and `sub_one_mul_repunit_add_one` are defined nowhere in
`drafts/` (landed only at `h2_free_kills.lean:33`, imported
by neither host), and its name `repunit_eq_of_rawSol` is
already taken in bridge_glue by a different statement —
verbatim paste would duplicate, collide, and fail to
resolve names. Rule: before drafting a "paste-ready"
lemma, grep `drafts/` for the conclusion shape and the
proposed name, not just the inputs; land only the delta
(here: the t8 corollary, `hy` deleted, bare local
`repunit`, `private` matched to host) at a named line.
Measure: §5 acceptance — corollary-only diff at
`w1_checka_snippet.lean:163/165` boundary, no duplicate
general theorem, no new import, axioms standard,
exponent mutation breaks compilation, Lean check by main
only (UNCHECKED until then).
