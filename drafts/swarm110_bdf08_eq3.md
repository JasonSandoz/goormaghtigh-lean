# swarm110 — BDF08 primary fetch: eq.(3)/(16)/(18)–(21) vs repo Poitou constants

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Gate: `drafts/swarm106_poitou_c0_pole.md` fetch items (i)–(ii),
`drafts/swarm108_poitou_primary_fetch.md` checklist.
Pays nothing: `delta_paid=0 poitou_owed=1` throughout.

## Source actually fetched (and its limits)

- Author copy (Belabas, Bordeaux):
  https://www.math.u-bordeaux.fr/~kbelabas/research/OnBach.pdf
  — “Small generators of the ideal class group”, dated
  5 Dec 2005, 14 pp. + refs; §2 eq.(3)–(4), §5
  “Unconditional results” (preprint p.10) Thm 5.1 eq.(16),
  proof eqs.(17)–(21). Read via web text extraction
  2026-12-21; equation OCR is scrambled (fractions/signs
  reordered) and below is a reconstruction, cross-checked
  for internal consistency ((3)→(20), (17)→(19),
  (19)+(20)→(16)).
- **UNVERIFIED:** journal version (Math. Comp. 77 (2008),
  no.262, 1185–1197, DOI per swarm108) was NOT read;
  identity of numbering/constants between 2005 author
  preprint and journal text is assumed, not checked.
  Exact regularity hypotheses on F in eq.(3) (exponent
  placement in the weighted bounded-variation condition)
  and the precise printed form of eq.(21) are
  OCR-unverified; reconstructions flagged below.
- Short verbatim anchor (6 words): “In this section we
  drop GRH” (§5 opening, before Thm 5.1). Everything else
  below is paraphrase/own notation, not quotation.

## Equations as reconstructed from the author copy

Notation: K degree n, r1 real embeddings, Δ_K = |disc K|,
χ unramified class-group character, δ_χ = 1 iff χ trivial,
ρ_χ zeros of L(s,χ) in 0<Re s<1 with multiplicity,
zero sum as limit over |Im ρ|<R, R→∞. Φ from eq.(4):
Φ(s) = 2∫_0^∞ F(x) cosh(x(s−1/2)) dx, so Φ(s)=Φ(1−s).
F:[0,∞)→ℂ continuous, extended evenly; weighted
bounded-variation/integrability conditions on F and on
(F(0)−F(x))/x (exact form UNVERIFIED, see above).

### Eq.(3) — Weil/Poitou explicit formula (general χ)

```
Σ_ρ Φ(ρ_χ) = 4δ_χ ∫_0^∞ F(x) cosh(x/2) dx
  + F(0)[ log Δ_K − nγ − n log(8π) − r1π/2 ]
  − Σ_{p,m≥1} (log Np)/Np^(m/2) · (χ(p)^m + χ(p)^(−m)) F(m log Np)
  + r1 ∫_0^∞ (F(0)−F(x))/(2 cosh(x/2)) dx
  + n  ∫_0^∞ (F(0)−F(x))/(2 sinh(x/2)) dx.
```

Poitou's simplification (per text): archimedean line as
printed, F on [0,∞) even-extended, χ unramified (so
archimedean/ramified contributions match trivial χ).

### Eq.(16) — Thm 5.1, §5, UNCONDITIONAL

Hypotheses: f:[0,∞)→ℝ supported in [0,log T],
Fourier cosine transform f̂ ≥ 0, f(0)=1, and
F(x):=f(x)/cosh(x/2) satisfies eq.(3)'s assumptions.
Conclusion: primes of norm <T generate Cl_K if

```
4 Σ_{p,m≥1} (log Np)/(1+Np^m) · f(m log Np)
  > log Δ_K − nγ − n log(4π) − r1
    + r1 ∫_0^∞ (1−f(x))/(2 cosh²(x/2)) dx
    + n  ∫_0^∞ (1−f(x))/sinh(x) dx.            (16)
```

Note: **no pole term in (16)** — it cancels against
(19) in the proof (below). No degree-d extension, no
split-prime subset, no division by d anywhere in BDF08.

### Eqs.(18)–(21) — proof of Thm 5.1

Context: proof by contradiction. If primes <T do not
generate, some nontrivial κ is trivial on them; with
support in [0,log T] the prime sums for κ and χ0 in
(3) coincide, and subtracting (real parts) gives
eq.(17): Σ Re Φ(ρ_χ0) − Σ Re Φ(ρ_κ) = 4∫_0^∞ f dx.

- (18) Boundary nonnegativity:
  Re Φ(1+it) = 2∫_0^∞ F(x)cosh(x/2)cos(xt) dx
  = 2∫_0^∞ f(x)cos(xt) dx = f̂(t) ≥ 0
  (cosine-transform normalisation as printed;
  factor-2 convention UNVERIFIED from OCR).
  Maximum principle for harmonic functions + Φ(s)=Φ(1−s)
  ⇒ Re Φ(s) ≥ 0 throughout the critical strip. This is
  Odlyzko's observation via Poitou, per text.
- (19) Dropping the κ-sum termwise by (18):
  Σ_ρ Re Φ(ρ) ≥ 4∫_0^∞ f(x) dx, ρ over zeros of ζ_K.
  **Conditional context:** derived under the
  non-generation assumption (existence of κ trivial on
  primes <T, support hypothesis). It is NOT printed as
  an unconditional inequality for arbitrary K/f.
- (20) Eq.(3) for χ0 rewritten via f=F·cosh(x/2),
  real parts:
  ```
  Σ_ρ Re Φ(ρ) = 4∫_0^∞ f dx + log Δ_K − nγ − n log(4π) − r1
    − 4 Σ_{p,m≥1} (log Np)/(1+Np^m) f(m log Np)
    + r1 ∫_0^∞ (1−f)/(2 cosh²(x/2)) dx
    + n  ∫_0^∞ (1−f)/sinh(x) dx.
  ```
  (19)+(20) contradict (16); hence generation.
- (21) Φ(ρ) in f-terms; reconstruction from eq.(4):
  Φ(ρ) = 2∫_0^∞ f(x) cosh(x(ρ−1/2))/cosh(x/2) dx.
  **UNVERIFIED** as printed (OCR places the cosh factors
  ambiguously); the form above is forced by (4)+(18).

## Term-by-term diff vs repo constants (c0=r1, pole=4∫f)

Repo reference: `drafts/bddf_hughes_constants.py` header,
`drafts/swarm106_poitou_c0_pole.md` eq.(20) form and
ceiling (*); signature (1,t−1), n=2t−1, r1=1.

| Term | BDF08 (author copy) | Repo | Verdict |
|---|---|---|---|
| Pole, eq.(3) | 4δ_χ∫F cosh(x/2) | 4∫F cosh(x/2), χ trivial | match at χ0; repo drops δ_χ (stated) |
| Pole, eq.(20) | 4∫_0^∞ f dx | pole := 4∫_0^∞ f | **match, primary-pinned** (modulo journal check) |
| Constant, eq.(3) | F(0)[logΔ−nγ−n log(8π)−r1π/2] | same at F(0)=1 | match; repo's F(0)=1 specialisation explicit |
| Constant, eq.(16)/(20) | −nγ−n log(4π)−r1 | −n(γ+log4π)−c0, c0=r1 | **match, primary-pinned**: printed −r1, not −r1π/2; sech-integral derivation in swarm106 now corroborated, not load-bearing |
| Prime, eq.(3) | −Σ logNp/Np^(m/2)(χ^m+χ^(−m))F(m logNp) | −2Σ logNp/Np^(m/2)F(m logNp) | match at χ0 (factor 2 = 1+1) |
| Prime, eq.(16)/(20) | ∓4Σ logNp/(1+Np^m) f(m logNp) | W_all same, sign − in (20) | match |
| r1-arch, eq.(3) | +r1∫(F(0)−F)/(2cosh(x/2)) | +r1∫(1−F)/(2cosh(x/2)) | match at F(0)=1 |
| r1-arch, eq.(20) | +r1∫(1−f)/(2cosh²(x/2)) | +∫(1−f)·r1/(1+cosh x) | match: 2cosh²(x/2)=1+cosh x |
| n-arch, eq.(3) | +n∫(F(0)−F)/(2sinh(x/2)) | same at F(0)=1 | match |
| n-arch, eq.(20) | +n∫(1−f)/sinh x | +∫(1−f)·n/sinh x | match; H=n/sinh+r1/(1+cosh) confirmed |
| Zero side | (18) ReΦ≥0 in strip; (19) ΣReΦ≥4∫f under non-generation | ΣReΦ≥0 discarded | repo discard valid but **weaker than (19)** and differently justified: termwise from (18)+max principle, NOT eq.(19) as printed. swarm106/script headers citing “eqs.(18)–(19)” for Σ≥0 should cite (18) |
| Pole in final bound | absent from (16) (cancels via (19)) | pole/d in ceiling (*) | **repo adaptation, not BDF08**: applying (20) to putative unramified L/K degree d, discarding Σ_L ReΦ≥0 and non-split primes (needs f≥0, below), dividing by d. Quoting (19) for L to delete pole/d would need a κ_L trivial on the relevant primes — not available; pole/d is the price, correctly retained |
| f hypotheses | support [0,log T], f̂≥0, f(0)=1, F=f/cosh(x/2) meets eq.(3) regularity | autocorrelation f (⇒f̂≥0), f(0)=1, compact support, **plus f≥0 on [0,∞)** | repo f≥0 is extra (prime-subset discard W_P≤W_all), not a BDF08 hypothesis; tent/step-autocorrelation f satisfies it. Support endpoint log T in BDF08 is the generation threshold; repo support S is a free parameter in the L-adaptation — T=e^S identification is repo-side, must be pinned at discharge |
| GRH label | Thm 1.1/2.1 (§§1–2) GRH-conditional; **Thm 5.1 (§5) unconditional** | script header already says this; swarm106/108 prose (“small-generators theorem is GRH-conditional”, “never BDF08 unconditional”) | **correction**: BDF08 contains both. Quote “BDF08 Thm 5.1/eq.(20), unconditional” freely (modulo journal check); the GRH-conditional results are Thm 1.1/2.1. Labelling split is theorem-level, not paper-level |

## Net effect

- swarm108 items (i) eq.(3) and (ii) eqs.(16),(18)–(21):
  **closed against author preprint**; c0=r1 and
  pole=4∫_0^∞ f upgrade from repo-derived to
  primary-printed (eq.(20) has both verbatim in form).
  Remaining for full pin: journal-version spot check
  (numbering/constants unchanged 2005→2008) — UNVERIFIED.
- Still owed, untouched here: Miller §§4–5 (iii),
  Hughes Lemma verbatim (iv), real-split pin
  (r1_L=d·r1), Cl_S/H_known quotient + class-field step,
  Lean consumption, f-regularity check for the scored
  step-autocorrelation f against eq.(3) hypotheses
  (continuity ok; (F(0)−F)/x bounded variation at the
  tent kinks / support endpoint to pin).
- No constant in the scored ceiling changes; no margin
  moves. delta_paid=0, poitou_owed=1.

RESULT swarm110_bdf08_eq3 source=author_preprint_2005-12-05_bordeaux_OnBach.pdf journal_version_read=0 eq3_match=1 eq16_match=1 eq18_match=1 eq19_context=non_generation_assumption eq20_match=1 eq21_reconstructed_unverified=1 c0=r1_primary_printed=1 pole=4int_f_primary_printed=1 H=n/sinh+r1/(1+cosh)_confirmed=1 pole_over_d_in_BDF08=0 pole_over_d=repo_L_adaptation zero_discard_cite=eq18_not_eq19 thm5.1_unconditional=1 thm1.1_2.1_GRH=1 f_nonneg_extra_repo_hypothesis=1 delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: swarm106/108 treated eq.(19) as the
  zero-discard licence and Thm 5.1's GRH status as
  paper-level; primary text shows (19) is
  contradiction-context (κ exists) and §5 is explicitly
  unconditional while §§1–2 are GRH. Rule: cite
  zero-discard as “(18)+maximum principle, termwise”,
  and GRH labels per-theorem (1.1/2.1 vs 5.1), never
  per-paper.
- Trouble: web text extraction scrambles displayed
  equations (fractions detached from numerators), so
  eq.(21) and F-regularity could not be verified from
  extraction alone. Rule: for OCR-fetched formulas,
  record reconstruction basis ((4)+(18) here) and mark
  UNVERIFIED; a journal PDF visual check closes it.
- Measure: journal spot-check done or explicitly waived;
  script/swarm106 headers updated for (18)-citation and
  Thm 5.1 label on integration; 0 further c0/pole
  sheets until Miller/Hughes items (iii)–(iv) move.
