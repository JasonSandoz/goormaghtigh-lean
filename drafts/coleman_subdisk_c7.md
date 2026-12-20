# Coleman subdisk refinement — C7 endgame disk at p=3

Date: 2026-12-19. Swarm agent 1 of 10, disjoint scope: this file
only. No Lean, no git, no heavy CAS. Light Python congruence
checks and light Sage 10.10 probes (prec 15, ~20s each) run this
session; numbers are probe output, HEURISTIC until exported with
provenance/guard precision. Builds on
`drafts/coleman_ramified_disk_route.md` (W-split route, scaled
monic model, basis conversion `2^{2i-11}`, lead gate FAILS at
P*, first refinement: `x ≡ 1,7 mod 9` excluded, `x ≡ 4 mod 9`
survives). Uncommitted until both walls finished (Jason).

## 0. Headline

1. **Congruence jump (user quick win, verified):** surviving
   `x ≡ 4 mod 9` forces `y ≡ 2 mod 81`, hence with Branch B
   `y ≡ 20 mod 36` exactly **`y ≡ 164 mod 324`**. No need to
   walk mod 27/81 classes: they are already dead.
2. **Dominance refinement then kills all but one class per
   level:** `x ≡ 4,22 mod 27` dead, `x ≡ 13 mod 27` survives;
   `x ≡ 13,67 mod 81` dead, `x ≡ 40 mod 81` survives;
   `x ≡ 40,202 mod 243` dead, `x ≡ 121 mod 243` survives;
   `x ≡ 121,607 mod 729` dead, **`x ≡ 364 mod 729` survives**,
   with `y ≡ 83 mod 729` (CRT with `y ≡ 164 mod 324`:
   `y ≡ 812 mod 2916`).
3. **This does not close C7.** The surviving classes are nested
   around a genuine 3-adic Coleman zero; refinement at p=3
   alone will keep producing exactly one survivor per level.
   The mod-4 part of `y ≡ 20 mod 36` is prime to 3 and imposes
   no 3-adic restriction (CRT always solvable), so it cannot
   kill the nested class. Closure needs an extra input against
   the surviving class `(x,y) ≡ (364,812) mod 729` — MW sieve
   at an auxiliary prime, a second Coleman prime, or a height
   bound + finite check. Do not export a C7 lead-gate pass.

## 1. Congruence jump to y ≡ 164 mod 324

Desk model `x^2 + x = f_7(y)`, `f_7 = y+...+y^13`;
`X = 2x+1`, `X^2 = g_7(y) := 4 f_7(y) + 1`.
`x ≡ 4 mod 9` gives `X ≡ 0 mod 9`, so `81 ∣ g_7(y)`,
`v3(g_7(y)) ≥ 4` and even. Verified by direct enumeration
(Python, exact):

| y mod 27 (y≡2 mod 9) | v3(g_7(y)) | verdict |
|---|---|---|
| 5, 8, 14, 17, 23, 26 (i.e. y≢2 mod 9) | 1 | odd, impossible |
| 11, 20 | 2 | `< 4`, incompatible with `81 ∣ g_7` |
| 2 | ≥4 | survives |

Refining `y ≡ 2 mod 27` to mod 81: classes 29, 56 have
`v3(g_7) = 3` (odd, impossible); only **`y ≡ 2 mod 81`**
survives. Combined with `y ≡ 20 mod 36` (so `y ≡ 0 mod 4`,
`y ≡ 2 mod 9`): CRT mod `lcm(324,81)=324` gives the single
class **`y ≡ 164 mod 324`** (164 mod 81 = 2, 164 mod 36 = 20).
In particular the earlier "joint (y mod 27, x mod 27) table"
step is moot — jump straight to mod 243/729.

## 2. Mod 243 / 729 split (congruence level)

Lifts of `y ≡ 2 mod 81`:

mod 243: `y ∈ {2, 83, 164}`, `v3(g_7) = 4, 6, 4`.
Equation `x^2+x ≡ f_7(y) mod 243` has solutions only for
`y ≡ 83` (then `x ≡ 13 mod 27`) and `y ≡ 164`
(then `x ≡ 4 or 22 mod 27`); `y ≡ 2 mod 243` has **no**
x-solution mod 243 at all (unit part of `g_7/81` non-square),
despite `v3 = 4`. So congruence alone already forces
`x ≡ 4 mod 9 ⇒ (y,x) ≡ (164, 4|22) or (83, 13)` mod (243,27).

mod 729: `y ∈ {2,83,164,245,326,407,488,569,650}`,
`v3(g_7) = 4,6,4,4,5,4,4,5,4`. Classes 326, 569 dead
(odd valuation); 2, 245, 488 dead (no x-solution mod 729);
surviving y-classes 83 (`x ≡ 13 mod 27`), 164, 407, 650
(`x ≡ 4 or 22 mod 27` families). Note `y ≡ 164 mod 324`
does not restrict `y mod 729` beyond `y ≡ 2 mod 81`
(729 odd, CRT with mod 4 always solvable) — all nine lifts
must be considered, then killed by dominance (§3), not by
the mod-324 class.

## 3. Dominance gate rows (recentred centres)

Method (ramified-disk route §5): annihilator = kernel of
`logD` row (rank-1 input, D0 only), dim 5, primitive rows
(min entry valuation 0; row entry valuations
`[0,10,11,11,10,0]`, `[9,0,11,11,10,0]`, `[10,10,1,11,10,0]`,
`[11,11,12,1,10,0]`, `[10,10,11,11,0,0]` — basis-dependent,
export must pin the exact row used). For centre `x0`, centre
point `Q0 = (y_c, x0)`, `f_7(y_c) = x0^2+x0`, `y_c ≡ 2 mod 81`
Hensel; `c0 = F_α(Q0)`, `c1 = A(y_c)/f_7'(y_c)`
(`v3(f_7'(y_c)) = 0` at every centre below). Rows 2–4
(1-indexed) have `v3(c1) = 0` at every centre: the gate row.
Gate form: point with `x ≡ x0 mod 3^k` has
`F_α = c0 + c1·v + O(v^2)`, `v3(v) ≥ k`; strict dominance
`v3(c0) < k` (with `v3(c1)=0`) excludes the class, **provided
tail coefficients `c_j ∈ Z_3` for `j ≥ 1`** — plausible
(`F' = A(y)/f_7'(y)`, `A` integral coefficients, `f_7'` unit
on the disk) but not yet pinned against the Lean bridge
series shape; this is the exact consumed form to certify
before exporting any exclusion.

Probe results, `v3(c0)` per row (prec 15):

| centre x0 | class killed/survives | v3(c0) rows | min |
|---|---|---|---|
| 4 | x≡4 mod 27: min 2 < 3 **dead** | [4,2,2,2,5] | 2 |
| 22 | x≡22 mod 27: min 2 < 3 **dead** | [4,2,2,2,5] | 2 |
| 13 | x≡13 mod 27: min 3 = 3 survives | [5,3,3,3,7] | 3 |
| 13, 67 | x≡13,67 mod 81: min 3 < 4 **dead** | [5,3,3,3,7] | 3 |
| 40 | x≡40 mod 81: min 4 = 4 survives | [6,4,4,4,8] | 4 |
| 40, 202 | x≡40,202 mod 243: min 4 < 5 **dead** | [6,4,4,4,8] | 4 |
| 121 | x≡121 mod 243: min 5 = 5 survives | [7,5,5,5,9] | 5 |
| 121, 607 | x≡121,607 mod 729: min 5 < 6 **dead** | [7,5,5,5,9] | 5 |
| 364 | x≡364 mod 729: min 6 = 6 survives | [8,6,6,6,10] | 6 |

Centre y-classes match §2: x0 ∈ {4,22} centres have
`y_c ≡ 164 mod 243`; x0 = 13 centre `y_c ≡ 83 mod 243`;
x0 = 40 centre `y_c ≡ 83 mod 729` (`y_c = 2 + 3^4 + ...`);
x0 = 364 centre `y_c ≡ 812 mod 2187`. Pattern is exact:
at each level the surviving centre has `min v3(c0) = k`
(class mod `3^k`), siblings have `min v3(c0) = k-1`.
This is the signature of a simple Coleman zero at
`x* ≡ 364 mod 729`, `y* ≡ 83 mod 729` — refinement
isolates it, never excludes it.

## 4. What would actually close the surviving class

Survivor: `(x,y) ≡ (364, 83) mod 729`, `y ≡ 812 mod 2916`
with the mod-324 class. Options, in order of expected cost:

1. **MW sieve:** the class is a single residue class mod 729;
   sieve primes ℓ where the image of `J(Q)` (rank 1, generated
   by D0 up to finite index — index/saturation status is the
   labelled input) misses the class. One successful ℓ kills
   C7 Branch B endgame outright.
2. **Second Coleman prime:** p=5 or p=7 disk containing the
   endgame congruence, lead gate there; independent of the
   3-adic zero.
3. **Height bound:** if a `y ≤ Y0` bound for t=7 is available
   from the spectral side, finite check of
   `y ≡ 812 mod 2916`, `y ≤ Y0` — cost depends entirely on Y0.
4. Further p=3 refinement (mod 2187 centres 364/1093/1822,
   expect min v3(c0) = 6,7,6) only shrinks the sieve class;
   useful as sieve input, not as a closer. Precision: prec 15
   already exact for valuations ≤ 10 claimed here; escalate
   only if exporting values.

Same structure expected t=13,19 (verify `g_t` Q3-root and
centre valuations per t before assuming; do not transfer
the numbers).

## 5. Reproduction (light)

Congruence tables: exact Python enumeration of
`v3(4·f_7(y)+1)` and `x^2+x ≡ f_7(y)` over `y ≡ 2 mod 81`
mod 27/81/243/729/2187 (seconds). Coleman centres: Sage env
`PATH=$HOME/miniforge3/envs/sage/bin:$PATH
~/miniforge3/envs/sage/bin/python`, scaled monic model and
W-split per ramified-disk route §§1,5, prec 15, centres
`x0 ∈ {4,13,22,40,67,121,202,364,607}` (Newton `y_c` from
`y=2`), kernel of `logD`, primitive rows, `c0`, `c1` as §3.
Probe script ephemeral (`/tmp/subdisk.py`); fold into the
general Sage script as the subdisk path before any export.

## Friction footer

- Slowed by: kernel-basis rows from Sage are an arbitrary
  basis of the annihilator lattice (entry valuations up to
  12); "min v3(c0) over rows" is only meaningful once a
  specific primitive integral row is pinned — the gate row
  (v3(c1)=0) must be named in the export, not "some row".
  Also `2**(negative)` silently floats in Sage-Python;
  basis conversion factor needs `QQ(2)**(2i-11)`.
- Guessed: tail-coefficient integrality `c_j ∈ Z_3` (gate
  consumption form, §3) from `F' = A(y)/f'(y)` shape, not
  yet checked against Lean bridge series; nested-survivor
  pattern extrapolated one level beyond computed centres.
- Rule that would help: subdisk briefs state the exact gate
  inequality consumed (`v3(c0) < k` given `v3(c1)=0`, tail
  bound named) and the surviving-class endgame (sieve /
  second prime / height) up front — refinement without a
  named closer converges to the Coleman zero and stalls.
