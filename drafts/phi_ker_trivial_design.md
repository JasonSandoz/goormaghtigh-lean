# φ ker_trivial — parity/popcount lemma route from inv_ok

Date: 2026-12-20 (H2 swarm59 7/10). Scope: this file only.
Design sheet only — no Lean, git, CAS, or commit by this
agent; nothing here is run or checked. This closes gap G5
of `drafts/gen_phi_bridge_design_check.md` (the unsketched
"short human proof" in `phi_transcription_prototype_design.md`
§3.3, priced as an unknown in `phi_gen_prototype_exec.md` §5):
the exact import-free Lean statement shapes and lemma route
from the inverse-witness check to `ker_trivial`, with no
Mathlib, no core bitwise API, and no 1024-case decide.

Ceiling unchanged: this is the finite layer at t10 only.
`ker_trivial` says the 10 transcribed masks have trivial
F₂-kernel. It says nothing about δ_unit, δ_class (open,
honest slack B = 5), unit identification, or GRH; those
stay labelled fields per the prototype design §4 / exec §6.

## 0. One correction to the prototype design first: wrong side

Prototype §3.3 emits `inv_ok : mulF2 certMasks invMasks =
identityMasks`, i.e. M·N = I (right inverse). Kernel
triviality is a **left**-inverse fact: e is recovered from
M·e by applying N on the left, which needs N·M = I.
M·N = I alone gives surjectivity of M; extracting
ker M = 0 from it for a square matrix needs a dimension /
pigeonhole argument that is exactly the proof work this
route exists to avoid. The generator already asserts both
products in Python (prototype §1.5), so no CAS change is
owed — only the emitted `inv_ok` must be the N·M side, in
the combo form of §2 below, which is simultaneously the
decide-checkable statement and the proof-ready one.
Orientation pinned once, here: **`invMasks[i]` is row i of
N = M⁻¹, bit r of `invMasks[i]` is N[i][r], and it selects
cert rows**: the XOR (over F₂, i.e. symmetric difference of
bit sets) of the cert masks `certMasks[r]` for r with bit r
of `invMasks[i]` set equals the unit mask 2^i. That XOR
equality, row by row, *is* N·M = I written as masks:
bit j of the XOR is Σ_r N[i][r]·M[r][j] mod 2. If the
generator internally holds N in the transposed orientation
(columns, for an M·N check), it transposes at emission;
the header states the orientation above verbatim.

## 1. Definitions: fuel-recursive, no bitwise API at all

The trap G5 names is real if the proof is phrased with
`Nat.land`/`Nat.xor`/`Nat.testBit`/popcount: core bitwise
lemma names are thin and drift between the repo pin
(v4.34.1) and the submission pin (v4.33.1), and linearity
of parity over XOR is not a core lemma under any name.
So the emitted file defines its own bit operations by
structural recursion on an explicit fuel (= dimension n),
using only `% 2`, `/ 2`, `Bool.xor`, and lists. `omega`
and `decide +kernel` are core tactics, available
import-free; `obtain`/`rcases`/`interval_cases`/`norm_num`
are not — the route below uses only
intro/cases/apply/rw/simp/omega/decide.

```lean
def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

-- F₂ dot product of the low n bits: parity of (a AND b),
-- i.e. popcount (a &&& b) mod 2, without naming either.
def dotF : Nat → Nat → Nat → Bool
  | 0, _, _ => false
  | n + 1, a, b =>
      Bool.xor ((a % 2 == 1) && (b % 2 == 1))
        (dotF n (a / 2) (b / 2))

-- XOR of the low n bits, as a Nat < pow2 n.
def xorF : Nat → Nat → Nat → Nat
  | 0, _, _ => 0
  | n + 1, a, b =>
      (if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
        then 1 else 0) + 2 * xorF n (a / 2) (b / 2)

-- XOR of the cert masks selected by the bits of s:
-- comboF n s ms is the mask whose bit j is
-- Σ_r (bit r of s) · (bit j of ms[r]) over F₂.
def comboF (n : Nat) : Nat → List Nat → Nat
  | _, [] => 0
  | s, m :: ms =>
      if s % 2 = 1
        then xorF n m (comboF n (s / 2) ms)
        else comboF n (s / 2) ms

-- [1, 2, 4, ..., 2^(n-1)], built to match the induction
-- in eq_zero_of_dotF_units, not List.range.
def unitMasks : Nat → List Nat
  | 0 => []
  | n + 1 => 1 :: (unitMasks n).map (fun u => 2 * u)
```

Notes on shape choices, each load-bearing:

- Fuel is the dimension, threaded explicitly, so every
  definition is structural (on fuel or on the list) and
  kernel `decide +kernel` unfolds it; no well-founded
  recursion anywhere (prototype §5.1 shape rule).
- `pow2` replaces `2 ^ n` so no `Nat.pow` lemma names are
  needed; `pow2 10 = 1024` holds by `rfl`, and
  `pow2 (n+1) = 2 * pow2 n` is the defining equation.
- `unitMasks` is recursive (head 1, tail doubled) rather
  than `(List.range n).map (2 ^ ·)` so the final
  e = 0 induction (§3, L6) aligns with it and no
  `List.getElem`/`List.range` lemma names are needed.
  `unitMasks 10 = [1, 2, 4, 8, 16, 32, 64, 128, 256, 512]`
  by `rfl`/`decide +kernel` if a shape pin wants it.
- `dotF n a b` reads only the low n bits of a and b.
  That is a feature: the proof needs no bound on cert or
  inverse masks (shape pins assert `< 1024` separately,
  for provenance and for the symbol meaning, not for
  this proof). The one essential bound is `e < 1024`:
  without it e = 1024 is a counterexample, since
  `dotF 10 m 1024 = dotF 10 m 0 = false` for every m.
- Full popcount is never defined. Parity is popcount
  mod 2 and parity is all the linear algebra uses; a
  `popcountF` plus `parity = popcount % 2` lemma would
  be pure extra surface. §4 gives the optional parity
  spelling if downstream wants the word.

Data the generator emits (unchanged from prototype §2,
plus the §0 orientation): `certRows`, `invMasks`, and

```lean
def certMasks : List Nat := certRows.map (fun r => r.2.2)
```

so `certMasks` cannot drift from `certRows` by
construction. Shape pins by `decide +kernel`:
`certMasks.length = 10`, `invMasks.length = 10`,
`certMasks.all (fun m => m < 1024) = true`,
`invMasks.all (fun s => s < 1024) = true`.

## 2. The two statements, exact shape

```lean
theorem inv_ok :
    invMasks.map (fun s => comboF 10 s certMasks)
      = unitMasks 10 := by
  decide +kernel

theorem ker_trivial (e : Nat) (he : e < 1024)
    (h : ∀ m ∈ certMasks, dotF 10 m e = false) :
    e = 0
```

`inv_ok` replaces prototype §3.4's `mulF2 certMasks
invMasks = identityMasks` wholesale — `mulF2` and
`identityMasks` are not defined; there is one product
notion in the file and it is the combo. Decide cost is
10 combos × 10 rows × fuel-10 `xorF`: trivial beside
`rows_ok`, no timing risk of its own. Row form, for the
labelled layer that talks about rows, is a 5-line
corollary via L1 below (exists_of_mem_map on `certMasks`'s
definition):

```lean
theorem ker_trivial_rows (e : Nat) (he : e < 1024)
    (h : ∀ r ∈ certRows, dotF 10 r.2.2 e = false) :
    e = 0
```

Everything is stated for general n in the lemmas and
instantiated at n = 10 only in `inv_ok`/`ker_trivial`,
so generalisation to another curve (C19: n = 19) is
data + `inv_ok` + the same instantiation, routine
emitted once per leaf (design-check G2 pricing: this
routine is ~40 lines of definitions, §3 is ~100–140
lines of lemmas, per-curve marginal cost ~15 lines).

## 3. Lemma route (statements exact; proof route per lemma)

L1. Own list-map lemmas, so no core lemma names are
relied on (each ~6 lines, induction on the list,
`simp [List.map]` + cases on membership):

```lean
theorem exists_of_mem_map {α β : Type} {f : α → β}
    {l : List α} {y : β} (h : y ∈ l.map f) :
    ∃ x ∈ l, f x = y

theorem mem_map_of_mem {α β : Type} {f : α → β}
    {x : α} {l : List α} (h : x ∈ l) : f x ∈ l.map f
```

L2. Zero dot (induction on n, generalising b;
`simp [dotF, ih]` — equation lemmas from the pattern
matching; the slot verifies `simp [dotF]` unfolding on
both pins, §5):

```lean
theorem dotF_zero_left :
    ∀ (n : Nat) (b : Nat), dotF n 0 b = false
```

L3. **The parity-linearity lemma** — the only real proof
work in the file. No bounds needed:

```lean
theorem dotF_xorF :
    ∀ (n a b e : Nat),
      dotF n (xorF n a b) e
        = Bool.xor (dotF n a e) (dotF n b e)
```

Route: induction on n generalising a b e. n = 0 is
`rfl`. Step: two arithmetic facts about the constructed
XOR, by `unfold xorF` / `simp only [xorF]` then case
split on `Bool.xor (a % 2 == 1) (b % 2 == 1) = true`
and `omega` (omega treats `xorF n (a/2) (b/2)` as an
atom; `(1 + 2*x) % 2 = 1`, `(1 + 2*x) / 2 = x`, etc.):

```lean
have hmod : (xorF (n+1) a b) % 2
    = if Bool.xor (a % 2 == 1) (b % 2 == 1) = true
        then 1 else 0
have hdiv : (xorF (n+1) a b) / 2 = xorF n (a / 2) (b / 2)
```

Then unfold `dotF` on all three occurrences, rewrite
hmod/hdiv and the IH. The goal is a pure Bool identity
in five atoms A = (a % 2 == 1), B = (b % 2 == 1),
E = (e % 2 == 1), X = dotF n (a/2) (e/2),
Y = dotF n (b/2) (e/2), after noting
`((if Bool.xor A B = true then 1 else 0) == 1)
= Bool.xor A B` (cases on A, B). Finish by
`generalize`ing X and Y (or `cases hX : dotF n (a/2)
(e/2)` style) and `cases` on all five Bools, 32 goals,
each `rfl`. Do not reach for `Bool.xor_assoc` simp sets:
the case bash is name-proof across pins and terminates
by construction. Estimated 30–45 lines; this lemma is
the priced unknown G5 asked for, and it is bounded.

L4. Combo against a kernel vector (induction on ms
generalising s; case on `s % 2 = 1`; cons-true branch
rewrites L3, head hypothesis, IH, `Bool.xor false false`
by rfl):

```lean
theorem dotF_comboF {n : Nat} {e : Nat} :
    ∀ (ms : List Nat) (s : Nat),
      (∀ m ∈ ms, dotF n m e = false) →
      dotF n (comboF n s ms) e = false
```

No bound on s or on `ms.length`: bits of s beyond the
list are ignored by `comboF`, and if such a bit were set
in emitted data, `inv_ok` plus the `< 1024` shape pin
is what catches the malformation — the proof itself
does not need to. (Symmetrically, a cert row never
selected by any inverse row would still be caught by
`inv_ok` failing to produce some unit mask, unless the
row mask is 0; see mutation note §5.)

L5. Unit-mask steps for the final induction. Both by
unfolding `dotF` once, L2, and `omega` for
`(2*u) % 2 = 0`, `(2*u) / 2 = u`:

```lean
theorem dotF_succ_one (n e : Nat) :
    dotF (n + 1) 1 e = (e % 2 == 1)

theorem dotF_succ_double (n u e : Nat) :
    dotF (n + 1) (2 * u) e = dotF n u (e / 2)
```

L6. Vanishing against all unit masks (induction on n
generalising e; n = 0: `e < pow2 0 = 1`, omega.
Step: head unit 1 with L5 gives `(e % 2 == 1) = false`,
hence `e % 2 = 0` by omega after case split on
`e % 2 = 1`; tail units are `2*u` for u ∈ unitMasks n,
membership lifted by L1 mem_map_of_mem, L5 turns the
hypothesis into the IH's hypothesis at `e / 2`, bound
`e / 2 < pow2 n` from `e < pow2 (n+1) = 2 * pow2 n` by
omega with `pow2 n` as atom; IH gives `e / 2 = 0`;
omega closes `e = 0` from `e % 2 = 0`, `e / 2 = 0`):

```lean
theorem eq_zero_of_dotF_units :
    ∀ {n e : Nat}, e < pow2 n →
      (∀ u ∈ unitMasks n, dotF n u e = false) → e = 0
```

Assembly of `ker_trivial` (~12 lines, no `obtain` —
`cases` on the existential twice):

```lean
theorem ker_trivial (e : Nat) (he : e < 1024)
    (h : ∀ m ∈ certMasks, dotF 10 m e = false) :
    e = 0 := by
  apply eq_zero_of_dotF_units (n := 10) he
  intro u hu
  have hu' : u ∈ invMasks.map
      (fun s => comboF 10 s certMasks) := by
    rw [inv_ok]; exact hu
  cases exists_of_mem_map hu' with
  | intro s hs =>
    cases hs with
    | intro _ hs_eq =>
      rw [← hs_eq]
      exact dotF_comboF certMasks s h
```

(`he : e < 1024` is accepted where `e < pow2 10` is
expected because `pow2 10` reduces to 1024 definitionally;
if a pin's elaborator balks, `show e < pow2 10; exact he`
is the one-line fallback, still import-free.)

That is the whole route: L3 is the mathematical content
(parity is F₂-linear in each argument, proved once by
fuel induction), L4 lifts it to row combinations, L6
reads off bits. Total new proof surface ~100–140 lines,
all structural induction + omega + Bool cases; expected
axiom profile none (no Classical: the only case splits
are on decidable Nat equalities and Bool values;
`decide +kernel` contributes none), propext at most if
simp introduces it — either passes the exec §7 gate,
anything else is a defect to explain.

## 4. Optional parity spelling (only if downstream wants it)

If the labelled layer prefers to quote the hypothesis
as parity of an AND, define both by the same fuel shape
and prove the one-line-per-fuel equivalence; do not
connect either to `Nat.land`/`Nat.xor` (that connection
is a `Nat.testBit` extensionality argument, name-drift
exposed, and buys nothing):

```lean
def andF : Nat → Nat → Nat → Nat
  | 0, _, _ => 0
  | n + 1, a, b =>
      (if (a % 2 == 1) && (b % 2 == 1) = true
        then 1 else 0) + 2 * andF n (a / 2) (b / 2)

def parityF : Nat → Nat → Bool
  | 0, _ => false
  | n + 1, a => Bool.xor (a % 2 == 1) (parityF n (a / 2))

theorem parityF_andF :
    ∀ (n a b : Nat), parityF n (andF n a b) = dotF n a b
```

Route: induction on n generalising a b; step needs
`(andF (n+1) a b) % 2` and `/ 2` facts exactly as L3's
hmod/hdiv, then Bool cases on the two low bits.
`parityF n a` is popcount of the low n bits mod 2.
Recommendation: emit §1–§3 only; add §4 in the same
slot only if a named consumer asks for the parity
spelling, since every emitted definition is leaf bytes
and mutation surface.

## 5. Rejected routes, mutation, acceptance

Rejected, with reasons recorded so they are not
re-derived at the slot:

- **Decide over all e < 1024.** Tempting at t10
  (1024 × 10 dotF evaluations is small), rejected:
  it makes the inverse witness pointless, and it does
  not generalise — n = 19 is 524288 cases in kernel
  reduction, inside a leaf already sharing the CI
  budget (design-check G7). The witness route's cost
  is independent of 2^n.
- **Mathlib linear algebra** (`Matrix`, `ZMod 2`,
  `Fintype`): imports into a single-self-contained-file
  leaf, and the mask↔vector identification would cost
  more than L1–L6. Rejected by LTS shape, not taste.
- **Core bitwise API** (`Nat.testBit` extensionality,
  `Nat.land`/`Nat.xor` simp lemmas): lemma names are
  the both-pin drift risk (G8), and parity linearity
  still has to be proved by hand on top. Fallback only
  if `simp [dotF]` equation-lemma unfolding misbehaves
  on a pin — and even then the fix is explicit equation
  lemmas for dotF/xorF stated and proved by `rfl`,
  not a switch of representation.
- **List Bool vectors** for masks: changes the emitted
  data shape (prototype §2 masks are already pinned to
  the φ script's `Row.mask`), zip/pointwise lemmas
  replace L3 with equal work. Rejected.

Mutation binding (exec §8, M4): flipping one bit r of
one `invMasks[i]` changes `comboF 10 invMasks[i]
certMasks` by XOR with `certMasks[r]` (within 10 bits),
so `inv_ok`'s decide fails **provided
`certMasks[r] ≠ 0`**. A zero cert mask would make that
flip non-binding; invertibility already excludes it,
but the generator asserts it explicitly
(`certMasks.all (fun m => m ≠ 0)` in Python, before
emission) so M4's binding label is earned, not assumed.
Symmetrically flipping a bit of a cert mask breaks
`inv_ok` provided some inverse row selects that row;
generator asserts every column of N is nonzero
(every cert row selected by ≥ 1 inverse row) for the
same reason. Both asserts are one line each in the
refuse-to-emit list (exec §3.6 gains them).

Acceptance additions for the prototype slot (exec §7/§9
otherwise unchanged): `ker_trivial` and
`ker_trivial_rows` in the axiom gate with the §3
profile; both-pin check covers this routine specifically
(equation-lemma unfolding and `omega` are the drift
surface, both exercised here); line/byte record splits
routine (§1+§3, emitted once per leaf) from per-curve
data + `inv_ok` + instantiation, per G2. A stall in L3
is reported as proof-work cost with the lemma named,
never as a decide shape defect (exec §5 G5 clause) —
and per §3 the stall surface is one Bool-identity
lemma with a case-bash finish, so the expected cost is
an hour-scale slot item, not an open unknown.

## Friction footer

- Trouble: the prototype design's one-sentence "short
  human proof by applying the inverse rows" hid two
  distinct hazards — the emitted `inv_ok` was the
  right-inverse product M·N = I, from which kernel
  triviality is *not* elementary, and parity linearity
  over mask XOR has no core lemma, so the obvious
  `Nat.land`/popcount phrasing walks into thin,
  pin-drifting bitwise API. Either hazard, discovered
  mid-slot, reads as "φ transcription is expensive"
  when the actual content is one fuel induction.
- Rule: inverse-witness checks are emitted in the
  orientation the consumer proof needs (combo form,
  N·M = I as mask equalities), never in whichever
  orientation the CAS happened to compute; and finite
  F₂ routines in import-free leaves define their own
  fuel-recursive bit operations (`dotF`/`xorF`/`comboF`)
  with linearity proved by fuel induction + omega +
  Bool cases, naming no core bitwise operation.
- Expected effect: `ker_trivial` becomes ~100–140
  lines of bounded, pin-stable proof work shared by
  every curve (per-curve cost ~15 lines), G5's unknown
  is retired before the prototype slot, and M4's
  binding label is backed by two explicit generator
  asserts instead of an invertibility hand-wave.
- Guessed: line estimates (routine ~40, lemmas
  100–140, L3 30–45), `simp [dotF]` equation-lemma
  behaviour and `pow2 10` definitional unfolding on
  both pins (fallbacks named in §3/§5), hour-scale
  slot cost. Not guessed: the wrong-side analysis
  (§0), statement shapes, lemma statements, and the
  e < 1024 sharpness counterexample — those are
  checkable from the definitions as written.
