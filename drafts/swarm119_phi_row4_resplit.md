# swarm119 — phi t10 row4 re-split spec (no same-shape retry, no cap raise)

Status: SPEC ONLY. No Lean/GHA/git run for this note. Original
`drafts/phi_t10_split/row4.lean` stays byte-untouched
(sha256 `6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d`,
584 lines, 20822 B); the other 11 split files' PASSes banked at `5d87a5b`
are not disturbed, and `assembly.lean`'s `h4` hypothesis type is unchanged.

## 1. What actually failed (evidence, not inference)

- Run `50969121413`: `RESULT phi_t10_row4 FAIL ... EXIT:143`, started
  2026-12-22T04:08:58Z, ended 04:12:05Z (~187 s), SIGTERM, no artifact,
  no `EXIT` line in slot.log, `rss_kb=unknown`
  (`drafts/banked_20261221_phi_t10_row4_50969121413.log`).
- 187 s < the 600 s slot timeout and there is no RSS figure, so this log
  does **not** prove OOM or intrinsic >600 s cost; infra cancellation is
  not excluded. Per instruction there is still no same-shape retry and no
  cap raise: the fix is a strictly smaller shape per slot.
- Sibling rows all PASS in 1.67–3.32 s, RSS 675–891 MB, same
  `timeout 600 lean -j1 -s65536`, head `acb792ab…`. `common` 1.17 s,
  `assembly` 1.22 s. So the shared prefix (lines 1–580 are byte-identical
  across row0–row9, sha256 of lines 1–580 =
  `4d842d2e70d16b55b1a71c7783fe6e980301e96fe89c25676fefd93ef84df9e2`)
  costs ~1–2 s; essentially all row4 risk is its single final theorem.

## 2. Row4 anatomy — one decide carrying three unequal loads

Lines 581–582 are the only row-specific content:

```lean
theorem row_ok_4 : rowOk (7, [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1], 637) = true := by
  decide +kernel
```

`h` has length 18 (degree 17); every other row has `h.length ≤ 4`
(degree ≤ 3). `rowOk` (lines 303–321) is a 12-conjunct `&&` chain.
`decide +kernel` must kernel-reduce all of it in one slot:

| Conjuncts (lines) | Content | Cost driver |
|---|---|---|
| 1–9 (307–317) | shape checks + `modPoly 7 (trim (replicate 19 (4%7) ++ [1%7])) h == []` | cheap: one degree-19÷17 remainder |
| 10 (318) | `irreducible 7 h` = `irredFuel 8 7 (modPoly 7 [0,1] h) h` (261–262, 253–259) | 8 iterations, each `powMod 7 cur 7 h` + `gcdPoly` (fuel 19) on degree-≤17 polys |
| 11 (319–320) | `decide (powNat 7 17 ≤ 2^64)` | trivial |
| 12 (321) | `symbolMask 7 h == some 637` (295–296, 286–293, 274–284) | **dominant**: 10 `symbolBit`s, each `powMod 7 r ((7^17-1)/2) h`, exponent `116315256993603` (47 bits), schoolbook `mulMod` on degree-≤17 polys. Next-hardest row (row5) has exponent 665 at degree 3. |

There is no partial-progress log, so which conjunct was running at
SIGTERM is unknown. The re-split therefore isolates **every** expensive
unit as a singleton, not just the guessed-dominant one.

## 3. Proposed split: 20 standalone import-free files

New directory `drafts/phi_t10_split/row4split/`. Same convention as the
existing split: each file standalone, no imports, namespace
`GoormaghtighH2PhiT10`, verbatim prefix copied from `row4.lean`, then
its theorem(s), then `end GoormaghtighH2PhiT10`. Prefixes are trimmed
to what the piece needs (drops `inv_ok`/`ker_trivial`, lines 327–580,
already banked via `common`/rows):

| Prefix | Lines of row4.lean | Bytes | sha256 of prefix |
|---|---|---|---|
| P262 | 1–262 (through `irreducible`) | 10373 | `299f8b27fd31ac8ec1f40203fe4123b8e7afbd3361ae81d11560dfa417c9a679` |
| P284 | 1–284 (through `symbolBit`) | 11152 | `094b29eaa328bf946f183abd156f12b548d14ecc0c372d11290f3fbedba1d30a` |
| P321 | 1–321 (through `rowOk`) | 12351 | `5fe3e009eb25aa3a44252a72449d281b596b41fe07cba9aea5fe438c18dae8b6` |

Let `h := [6, 0, 4, 2, 5, 5, 4, 5, 2, 0, 3, 3, 2, 3, 0, 5, 1, 1]` below;
in emitted files `h` is always the literal list, never a new def.

### 3a. `shape_div.lean` (P321, 2 decides, cheap)

- `row4_shape_div : <conjuncts 1–9 exactly as lines 307–317, with
  p:=7, h:=literal, left-nested && parenthesization preserved> = true
  := by decide +kernel`
- `row4_pow_bound : decide (powNat 7 (h.length - 1) ≤
  18446744073709551616) = true := by decide +kernel`

Exact left-nested form matters: §3d rewrites this whole subterm.

### 3b. `irred1.lean` … `irred8.lean` (P262, 2 decides each; irred1 has 3)

Intermediate literals `cur_i = x^(7^i) mod h`, computed by a Python
mirror of the Lean defs for this spec (all 8 gcds `= [1]`, `g mod h =
[]`, mask recomputed 637 — sanity only, **not** evidence; soundness
comes from the decide theorems themselves: a wrong literal makes its
own decide fail, so no literal needs trusting):

```
cur0 = [0, 1]
cur1 = [0, 0, 0, 0, 0, 0, 0, 1]
cur2 = [2, 2, 6, 1, 3, 0, 3, 5, 6, 2, 6, 1, 1, 6, 3, 6, 5]
cur3 = [0, 6, 3, 0, 3, 4, 3, 2, 2, 5, 4, 0, 1, 0, 1, 3, 1]
cur4 = [5, 6, 4, 0, 6, 4, 0, 2, 6, 4, 3, 6, 2, 1, 5, 4, 5]
cur5 = [1, 2, 4, 5, 0, 3, 0, 1, 2, 2, 1, 6, 1, 6, 1, 4, 1]
cur6 = [0, 6, 3, 4, 1, 5, 6, 6, 0, 2, 0, 4, 2, 5, 1, 0, 2]
cur7 = [3, 6, 5, 4, 6, 1, 6, 1, 3, 2, 4, 1, 1, 2, 5, 4, 4]
cur8 = [6, 5, 2, 3, 2, 0, 0, 1, 1, 2, 0, 5, 6, 5, 5, 3]
```

`irred_i.lean` (i = 1..8) contains exactly:

```lean
theorem row4_irred_step_i : powMod 7 cur_{i-1} 7 h = cur_i := by decide +kernel
theorem row4_irred_gcd_i :
    (gcdPoly 7 (subMod 7 cur_i [0, 1]) h == [1]) = true := by decide +kernel
```

plus in `irred1.lean` only:
`row4_cur0 : modPoly 7 [0, 1] h = [0, 1] := by decide +kernel`
(bindings `irreducible`'s starting `cur` to `cur0`).

Per-slot load: one exponent-7 `powMod` + one `gcdPoly`, vs 8+8 before.
The `== [1]) = true` form is deliberate: §3d rewrites it syntactically.

### 3c. `symbol0.lean` … `symbol9.lean` (P284, 1 decide each)

```lean
theorem row4_symbol_bit_i : symbolBit 7 h coeffs_i = some b_i := by decide +kernel
```

`coeffs_i` = `unitCoeffs2` row i, copied verbatim from `row4.lean`
line `86+i`. Bits `b = [1,0,1,1,1,1,1,0,0,1]` (bit i = bit i of 637;
again, a wrong bit fails its own decide). Per-slot load: exactly one
47-bit-exponent `powMod` at degree 17, vs ten before. (`symbol0` is
near-trivial: residue is the constant `[6]`.)

### 3d. `assembly4.lean` (P321, **zero decides** — implication only)

Generic lemmas first, all with abstract `p/h/rows` so unfolding can
never kernel-evaluate a literal row (the defeq trap documented in
`assembly.lean` lines 593–601):

```lean
def bitsValue : List Nat -> Nat -> Nat
  | [], _ => 0
  | b :: bs, bit => b * bit + bitsValue bs (bit * 2)

theorem symbolMaskAux_of_forall₂ {p : Nat} {h : List Nat}
    {rows : List (List Int)} {bits : List Nat}
    (H : List.Forall₂ (fun c b => symbolBit p h c = some b) rows bits)
    (bit : Nat) :
    symbolMaskAux p h rows bit = some (bitsValue bits bit) := by
  induction H generalizing bit with
  | nil => rfl
  | cons hc _ ih => simp [symbolMaskAux, bitsValue, hc, ih]

theorem irredFuel_succ_eq (n p : Nat) (cur h : List Nat) :
    irredFuel (n + 1) p cur h =
      ((gcdPoly p (subMod p (powMod p cur p h) [0, 1]) h == [1])
        && irredFuel n p (powMod p cur p h) h) := rfl

theorem rowOk_of_parts {p : Nat} {h : List Nat} {mask : Nat}
    (hA : <conjuncts 1–9 chain in abstract p, h> = true)
    (hI : irreducible p h = true)
    (hP : decide (powNat p (h.length - 1) ≤ 18446744073709551616) = true)
    (hS : (symbolMask p h == some mask) = true) :
    rowOk (p, h, mask) = true := by
  unfold rowOk
  simp only [hA, hI, hP, hS, Bool.true_and]
```

Then three hypothesis-taking theorems (types only; no computation):

- `row4_irreducible_of` — hyps `row4_cur0`, `row4_irred_step_1..8`,
  `row4_irred_gcd_1..8` (exact types from §3b) ⊢ `irreducible 7 h = true`.
  Proof pattern, repeated 8×: `unfold irreducible; rw [show
  (h.length - 1) / 2 = 8 from rfl, hcur0, irredFuel_succ_eq, hstep1,
  hgcd1]; simp only [Bool.true_and]` … ending at `irredFuel 0 7 cur8 h
  = true` by `rfl`. Each `rw [hstep_i]` rewrites both occurrences of
  `powMod 7 cur_{i-1} 7 h` (gcd term and fuel tail) to the literal
  `cur_i`, so nothing is ever evaluated.
- `row4_symbolMask_of` — hyps `row4_symbol_bit_0..9` ⊢
  `symbolMask 7 h = some 637`. Proof: `unfold symbolMask; exact
  symbolMaskAux_of_forall₂ (rows := unitCoeffs2) (bits :=
  [1,0,1,1,1,1,1,0,0,1]) (by exact List.Forall₂.cons hbit0 (… .nil)) 1`
  modulo `bitsValue [1,0,1,1,1,1,1,0,0,1] 1 = 637` by `rfl` (small-nat
  reduction only). If the `Forall₂` goal does not see through the
  `unitCoeffs2` def, insert `show List.Forall₂ _ [coeffs_0, …, coeffs_9]
  [1,0,1,1,1,1,1,0,0,1]` — defeq there unfolds only the data def.
- `row_ok_4_of` — hyps `row4_shape_div`, `row4_pow_bound`,
  `irreducible 7 h = true`, `symbolMask 7 h = some 637` (the last
  converted to `(symbolMask 7 h == some 637) = true` by `rw [hS]`
  inside, or stated in `==` form directly) ⊢
  `rowOk (7, h, 637) = true`, by `exact rowOk_of_parts …`. This is
  exactly `assembly.lean`'s `h4` type.

Known assembly-slot risks (proof-script, not compute): `irredFuel_succ_eq`
by `rfl` vs equation-lemma `rw [irredFuel]` (the `let cur' :=` may need
`by unfold irredFuel`); `simp [symbolMaskAux, …]` reducing the
`match some _, some _`; `unfold rowOk` leaving `let`s that need
`dsimp only` before `simp only`. All fixable within the assembly file
without touching any decide piece or its sha.

## 4. Emission + sha method

1. Generator is sole writer (extend `drafts/gen_phi_bridge.py` split
   mode; do not hand-edit emitted files — same rule as the 12-file
   split). It recomputes `cur_i`/`b_i` from the pinned inputs, it does
   not transcribe this note's literals; `--check` re-derives every file
   byte-identically and fails on drift.
2. `drafts/phi_t10_split/row4split/MANIFEST.sha256`: one line per file,
   repo-root-relative paths (`drafts/phi_t10_split/row4split/<name>`),
   verified by `sha256sum -c` **from repo root** (same convention as
   the existing manifest).
3. Checker assertions beyond the manifest:
   - prefix pin: `head -n {262|284|321}` of each piece hashes to the
     §3 table value for its class;
   - decide census: shape_div 2, irred1 3, irred2–8 2 each, symbol*
     1 each, assembly4 **0** (`grep -c 'decide +kernel'`);
   - `h` literal byte-identical in every piece; theorem names unique
     across the 20 files; no `import` lines;
   - original `row4.lean` + existing `MANIFEST.sha256` unchanged.
4. Mutation spot-checks (generator `--check` level, no Lean): flipping
   any `cur_i` coefficient or any `b_i` must change that file's sha
   and be caught against recomputation — i.e. literals are bound to
   the pinned inputs, not merely self-consistent.

## 5. Dispatch + banking rule

- 20 GHA heavy slots, parallel per target (approved rule), correct
  `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `timeout 600`
  unchanged — no cap raise, no same-shape retry of `row4.lean`.
  `assembly4.lean` can dispatch in parallel with the decide pieces:
  it proves an implication from abstract hyps, so its PASS does not
  depend on theirs.
- Each slot must return `RESULT … PASS` + `EXIT:0` with `file_sha`
  matching the row4split manifest. Row4 counts as proved only when
  **all 20** PASS and the banking note cites the chain
  (19 decide pieces → `row4_irreducible_of`/`row4_symbolMask_of` →
  `row_ok_4_of` → `assembly.lean` `h4`). No single new file proves
  `row_ok_4` unconditionally; epistemic status is identical to the
  existing `rows_ok_of` + per-row files arrangement.
- Level-3 fallback, only if a singleton still SIGTERMs (do not
  pre-emptively build): a `symbol_i` splits by squaring-chain literals
  `r^(2^k) mod h` with a generic `powMod` step lemma; an `irred_i`
  splits by `gcdFuel` remainder literals. Either is a new spec, not a
  retry.

## Friction footer

- Friction: the SIGTERM log carries no partial progress, RSS, or
  artifact, so cost attribution (§2) is structural inference from the
  sibling rows, not measurement; the spec pays for that uncertainty
  with singleton granularity (20 slots instead of a guessed 3-way
  conjunct split).
- Friction: prefix duplication grows (20 × ~10–12 KB) and every piece
  re-elaborates the data defs (~1 s floor each, per `common`), but
  that floor is exactly what the banked siblings already pay.
- Rule applied: no same-shape retry / no cap raise — every proposed
  slot is strictly smaller than the failed shape (≤1 symbol powMod,
  or ≤1 irred step+gcd, or 0 decides), and the assembly implication
  is separated from all kernel computation.
