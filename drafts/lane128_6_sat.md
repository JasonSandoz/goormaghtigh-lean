# Lane128-6 — saturation: t5 Lean HARVESTED EXIT:0; next slice t8 witness cert emitted (UNCHECKED)

Verdict: **t5 finite cert is now Lean-banked; t8 cert emitted in a
memory-bounded shared form.** H2 OPEN, `closes=0`, `delta_paid` t9
only (0 from this lane). Scope only `drafts/lane128_6_sat.{py,md,log,lean}`
(note: sibling `lane128_6_t18.*` is a different lane reusing the
number — untouched). No commit/dispatch, no local Lean, no Magma.

```
RESULT lane128_6_sat t5_lean_harvest=51192351753_EXIT0_73s_axioms_propext_maxRSS12.5GB t8:s3,Gamma_D0_D3_D5,sat3_witness_13of13_lines(p11,19,37,shared_b,9_big_smuls),lean_cert_emitted_unchecked=1,sage_crosscheck=1,mutations=4/4_detected delta_paid=0 closes=0
EXIT:0
```

## Harvest: t5 lane127_6_sat.lean — PASS, quotable whole

GHA run **51192351753** @`4f2a21e`, kind=lean,
target `drafts/lane127_6_sat.lean`, inner timeout 900:
`elapsed_seconds: 73`, `EXIT:0`, Lean 4.34.1,
`'Lane1276Sat.certCheck_true' depends on axioms: [propext]`,
sorryAx=0, **maxRSS 12,527,132 kB** (~12.5 GB of the 15 GiB runner).
File byte-unchanged since (`git diff 4f2a21e HEAD` on it = 0 lines;
sha256 `b52294b4…a2`). So the t5 finite layer — 10 maximal-order
witness rows, ℓ=3 (p=5,23) + ℓ=5 (p=17,23), line coverage both ℓ —
is Lean-checked. Ceiling whole, unchanged: Cantor=group law,
reduction hom + generator identification, and `N·J(F_p)=0` remain
the labelled `Saturation244T5` fields; quote "t5 sat3=sat5=1,
finite cert Lean-checked (51192351753), transfer labelled", never
bare "saturation proved in Lean". No redispatch of lane127_6.
(lane128_1 harvest noted this run as sibling success but did not
harvest it; lane128_9 still calls it UNCHECKED — both stale now.)

Design consequence: one monolithic `certCheck` (30 big smuls:
witness ×2 + ℓW per row) nearly OOMs the runner at genus 4.
Scaling that shape to genus 7 / larger W is not viable; hence the
shared-`b_i` + split-theorem form below. This is the harvest's
real payload for every later saturation Lean row.

## Next slice: t8 (s=3, Γ=⟨D0,D3,D5⟩, Coleman ℓ=3, genus 7)

CAS sat3=1 was already lane126_6 (coord form, primes 11/19/37
essential, 13 zero row). New here: Lean-consumable maximal-order
witness cert, **shared per prime**: `b_i = W·D̄_i`,
`W=3^(k−1)m`, `N=#J(F_p)=3^k·m`; line `e` covered iff
`Σe_i b_i ≠ 0` (since `W·Σe_iD̄_i = Σe_i b_i`, and `3b_i=N·D̄_i=0`
is the N-consistency check). 3 big smuls/prime instead of 13
line smuls; Lean split into 9 per-generator `decide +kernel`
theorems + 3 per-prime line theorems + coverage (13 theorems),
so kernel memory is bounded by one genus-7 smul (bitlen W =
23/29/35) at a time and a failure isolates its (p,gen).

| p | N | k | m | W | lines covered | assigned |
|---:|---:|---:|---:|---:|---:|---:|
| 11 | 21,561,804 | 2 | 2,395,756 | 7,187,268 | 9/13 | 9 |
| 19 | 1,041,527,808 | 4 | 12,858,368 | 347,175,936 | 9/13 | 3: (0,0,1),(1,2,1),(1,2,2) |
| 37 | 100,755,096,240 | 1 | 33,585,032,080 | 33,585,032,080 | 9/13 | 1: (1,2,0) |

Union 13/13 lines of F₃³ ⇒ Γ∩3J(Q)=3Γ basis-only, modulo the
labelled transfer (same three fields as t5, `SaturationT8`).
Pattern check: `b0=b1` at p=11,19; `b1=b2` at p=37; `b2=0` at
p=11, `b0=0` at p=37 — each prime's kernel is exactly one line,
matching lane126 coord functionals. Scan context (this lane,
p≤61): hits p=11,13(all-zero),19,37,43,61; 11+19 miss only
(1,2,0), so p=37 is forced as third prime in this form (next
covering prime is larger-W). Fuel: smul 48 (bitlen 35 at p=37;
t5's fuel 32 exhausts — caught in scan), div/xgcd 64, red 16,
all asserted non-exhausted in the Python mirror.

Verification (script EXIT:0, log banked): own Cantor mirroring
Lean function-for-function; `check_gen`/`check_lines` mirror the
Lean checks exactly; Sage Jacobian `b_i` verbatim + N agree at
all 3 primes; gp `hyperellcharpoly` N (labelled engine) + direct
`#X(F_p)` vs L coefficient + `N·R=0` (3 random divisors/prime) +
orbit relations `D0+D3+D5+D15=0`, `3D0+D13=0` mod p + exact
`u|v²−f₈` over Z for D0/D3/D5/D13/D15. Mutations 4/4 detected:
M1 W+1 breaks binding; M2 (1,2,0) zero at p=11,19, nonzero p=37;
M3 v=1→2 breaks exact division + validity; M4 banked-`b` coeff
flip and wrong-k both break `check_gen`.

## Next dispatch (coordinator; file untracked, needs commit first)

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane128_6_sat.lean -f inner_timeout_seconds=900 -f timeout_minutes=30
```

Accept: target/head + `EXIT:0` + printed axioms ⊆ {propext}
(4 `#print axioms` lines: checkGen11_0, checkGen37_2,
checkLines37, coverage_true), sorryAx=fail. Cost is judgement
only: 9 genus-7 smuls vs t5's 30 genus-4 in 73s — same order
expected, per-theorem RSS is the unknown the slot measures.
If a (p,gen) theorem OOMs, split that prime's file per generator
(do not merge back to one certCheck). After t8: same shared form
at C13 (s=2, ℓ=3, p=7/19, W≈4.4e9/8.1e14 bitlen 33/50 — fuel 64,
genus 12, only 6 big smuls) is the natural next slice; t6
(s=3, ℓ=5, 31 lines) after that.

Parent fold candidates: saturation ledger t5 row → "finite cert
Lean-checked 51192351753 EXIT:0 [propext], transfer labelled";
t8 row → "witness cert emitted lane128_6_sat, Lean UNCHECKED,
slot owed"; rule: saturation Lean rows use shared-b + split
theorems, never monolithic certCheck (12.5 GB RSS at genus 4).

## Friction footer
- Trouble: brief said "t5 Lean harvest" with lane127_6 md still
  UNCHECKED and lane128_9 repeating it, but slot 51192351753 had
  already passed — same stale-census failure as lane128_6_t18.
  Rule: saturation briefs name latest run id checked per target.
- Trouble: lane number 128_6 already used by sibling t18 files;
  disambiguated by `_sat` suffix only. Rule: lane ids unique per
  wave, or briefs name the exact filename stem.
- Trouble: t5 smul fuel 32 silently caps bitlen W ≤32; p=37 t8
  needs 35. Rule: fuel = max bitlen W + margin, stated in header.
- Guessed: t8 slot time/RSS (judgement from t5 harvest + smul
  count); everything mathematical is exact-checked in-script.
