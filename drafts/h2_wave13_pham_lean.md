# Wave 13 audit — Pham Lean claim (Hexagon 2612.03209)

Date: 2026-12-19. Method: browser search/open only; no Lean run, no clone,
no commit. **The Lean file text itself was not directly inspected** (not
indexed by search; repo landing page exposes only README/root listing), so
every statement below about its contents is the author's claim in the
paper/README, not a verified reading. Exact theorem names/types in the file
remain UNVERIFIED.

## Identification

- Minh Khoa Pham, *Spectral Height Bounds for Goormaghtigh's Conjecture and
  Powerful Repunits*, Hexagon **2612.03209v1** (14 pp., current Dec 17, 2026):
  https://hexagonmath.org/2612.03209
  (Note: arXiv:2612.03209 is an unrelated cs.RO paper; 2612.03209 here is a
  Hexagon id.)
- Repo: https://github.com/robertkohahimn/goormaghtigh-powerful-repunits
  - Public, default branch `main`, **1 commit**:
    `80d9611cc6b2c78e6be63f628c9c5d0f7900e861`, created 2026-12-16.
  - Root: `lean/`, `paper/`, `.gitignore`, `README.md`. **No `LICENSE` file,
    no `lakefile`/`lean-toolchain` in root listing.**
  - README: **License: CC BY 4.0**; author Minh Khoa Pham.
- Hexagon ancillary (`anc/`): companion Python verification scripts + JSON
  certificate tables only. The Lean file and the C QR sieve
  (`sieve_goormaghtigh_m3.c`) are **only in the GitHub repo**, not in anc/.
  Paper source: `paper/main.tex` (also Hexagon source API, `main.tex`).

## The claim, precisely

Abstract + §"Lean 4 Formalization" (main.tex lines 1164–1186) + README:

- `lean/GoormaghtighPowerfulRepunits.lean` — single file, Lean 4 / Mathlib
  **v4.33.1**, claimed zero `sorry`, zero warnings, zero `native_decide`,
  no custom axioms; Hexagon version note says **34 theorems**.
- Formalized (author's list):
  1. Goormaghtigh identities: `B - A = C`,
     `gcd(A,B) = gcd(x^m, y^n) ∣ C`, unique-root bounds
     `x^{m-1} < N_m(x) < (x+1)^{m-1}`, classical solutions
     `(5,2,3,5)`, `(90,2,3,13)`.
  2. `m = 3` lemmas: `(y-1)(2x+1)^2 + (3y+1) = 4y^n`; `2 ∣ y` for even `n`;
     `6 ∣ y` when `4 ∣ n` or `6 ∣ n`;
     `gcd(4y^n, (y-1)(2x+1)^2) = 1`; Riemann–Hurwitz optimality
     inequalities `d ≥ 12`, `D_{E_1}(1) + D_{E_∞}(1) ≥ 17` (as inequalities,
     presumably arithmetic assembly, not RH itself).
  3. Repunit factorization `N_n(x) = N_q(x)·N_{n/q}(x^q)`,
     `gcd(N_q(x), N_{n/q}(x^q)) ∣ n/q`; oddness for odd `n`; `IsPowerful`
     predicate; `not_powerful_of_simple_prime`; powerful witnesses
     `n = 3,4,5`; Pell recurrence step preserving `x^2+x+1 = 7^3 u^2`.
  4. **"End-to-end conditional theorem assemblies"** for Thm 1(a)
     (high-exponent, `m ≥ 13`), Thm 2 (`m = 3`, even `n ≥ 16`), Thm 3(a)
     (powerful repunits `n ≥ 12`) — see hypothesis shape below.

## Hypothesis shape for Thm 3.3 — the key point

The paper's theorems are conditional on OpenAI [SH] Thm 3.3 (Thms 1–2) and
Thm 10.2 + EMW Lemmas 15.11–15.12 (Thm 3). **But the Lean assemblies do not
take Thm 3.3 as a hypothesis.** Verbatim (main.tex §Lean):

> "End-to-end conditional theorem assemblies for Theorems
> [goorm-high](a), [goorm-m3], and [powerful-repunits](a) **parameterized
> explicitly by the spectral height cutoffs and finite verification
> predicates**."

So the Lean hypothesis shape is downstream/abstracted: (spectral cutoff
bound, e.g. an explicit `y ≤ bound` / exclusion range) + (finite-verification
predicate over the remaining range) ⟹ conclusion. There is no formalized
Thm 3.3 statement, no frequency profile / flag / height machinery, and no
`Global Shape.Local`-style input to discharge with our proved `hg`.
Discharging Pham's hypotheses would require re-deriving his numeric cutoffs
from the spectral inequality (55-digit Python, outside Lean) and supplying
the finite checks (Python/C sieve + Pocklington certs, outside Lean) as
Lean proofs — i.e. exactly the hard content, in a shape that does not match
our adapter output (`t ≤ 22`, resp. `t ≤ 21`).

Exact binder names/types of the cutoff/finite predicates: **not verified**
(file text not inspected under the browser-only constraint). Before any
reliance, fetch the file at the pinned commit and read the three assembly
statements + `#print axioms`.

## Relevance to R1.H2.R1.H2

- Paper Thm 2 (conditional on [SH] Thm 3.3): `x^2+x+1 = R_n(y)`, `x > y ≥ 2`,
  no solutions for **even `n ≥ 16`**; with Yuan/He (odd `n`) + `n=4`, `m=3`
  reduces to `n ∈ {6,8,10,12,14}`. In H2 notation `n = 2t`: kills `t ≥ 8`,
  leaving our open `t = 6, 7` untouched — consistent with, and weaker than,
  what the branch already needs. It does not close any remaining H2 case.
- The `m=3` structural lemmas (`2∣y`, `6∣y` for `4∣n`, coprimality, the
  `(2x+1)^2` identity) are elementary and almost certainly already in / trivial
  for the branch; no Selmer/Coleman content.
- Nothing here supplies the finite elimination at `n=16`
  (`y ≤ 37,812,042`, `6∣y`, C QR sieve) inside Lean; that lives in
  `paper/anc/sieve_goormaghtigh_m3.c` + Python certs.

## Import / vendor assessment

- **License:** CC BY 4.0 per README (no LICENSE file in root). Vendoring the
  single `.lean` file is permissible with attribution to Minh Khoa Pham,
  link to repo/commit, and indication of changes. Keep the attribution header
  in-file. (CC BY is a content license; fine for code reuse with credit, but
  note it is not a software license — no patent/warranty terms.)
- **Pin:** commit `80d9611cc6b2c78e6be63f628c9c5d0f7900e861` (only commit;
  no tags/releases). Pin to that SHA if vendored; `main` is a moving target
  with a single-commit history.
- **Toolchain mismatch:** claimed Lean/Mathlib **v4.33.1** vs branch
  Lean 4.34.1 / Mathlib `d13f23b7`. No `lean-toolchain`, `lakefile`, or
  Mathlib revision in the repo root listing, so the exact Mathlib pin is
  unspecified; imports of the file unknown (could be `import Mathlib`
  wholesale — against branch rule). Expect a port + import-minimization pass
  and a serialized check before any use; name collisions (e.g. `IsPowerful`)
  unknown until read.
- **Value:** low for H2. Structural lemmas are elementary; conditional
  assemblies abstract away precisely the spectral + finite content and do
  not interface with `hg`/adapter. At most a source of ready-made `m=3`
  arithmetic lemmas and a sanity cross-check of the `n ≥ 16` cutoff
  numerics — not a dependency to import.

## Verdict

Claim is internally consistent across abstract, §Lean, README, and Hexagon
version note (34 theorems, zero sorry/custom axioms, v4.33.1), but
**UNVERIFIED** by us: file text, statement shapes, and axioms not inspected,
no Lean run (per task). Even if exactly as claimed, it formalizes structural
identities + cutoff-parameterized assemblies, **not** Thm 3.3, and does not
advance the remaining H2 cases (`t = 6, 7`). Do not vendor unless a specific
`m=3` lemma is needed; if so, vendor at pinned SHA with CC BY attribution,
port to 4.34.1, minimize imports, serialized check + `#print axioms` first.

## Sources

- https://hexagonmath.org/2612.03209 (abstract, version history/anc note)
- https://hexagonmath.org/api/v1/works/2612.03209v1/source?path=main.tex
  (Thms 1–3 statements, conditional dependencies, §Lean lines 1164–1186)
- https://github.com/robertkohahimn/goormaghtigh-powerful-repunits
  (commit, root listing, README license/contents)
