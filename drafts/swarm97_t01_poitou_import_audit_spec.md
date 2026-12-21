# Swarm97 — t01 Poitou import: cheapest audit protocol (spec only)

Scope: light spec from `drafts/swarm96_theories_rank_a.md` (t01 rank 1) and
`drafts/theories/t01.md`. **No download, clone, build, Lean, git, GHA, or
heavy run was done for this file.** Every December-2026 external claim below
is a **lead, not a fact**: `delta_paid=0`, GRH/certify labels unchanged, and
no lead discharges anything until source + pin + signature + licence +
axioms audit passes in our tree with EXIT:0. Venue label is mandatory:
in-repo unconditional ≠ LTS-submittable (LTS = single file, no external
imports, 30 min / 7 GB).

## 0. Freeze the target before touching any source (paper, ~0 cost)

The audit is against exactly one need, not "Poitou in general": discharge
the analytic Prop isolated in `PoitouBDDFCert.lean` (`PoitouBDDFHyp`) for
`K_t` (`n=2t-1`, `r1=1`, unique dyadic place) and its putative unramified
elementary 2-extension `L/K`, `d=2^(B+1)`, i.e. an explicit-formula
inequality with the certified prime sum **retained** on the LHS:

```
W_cert <= log|D_K| - n(gamma+log 4pi) - 1 + int(1-f)H + 4 int(f)/d,
H = n/sinh x + 1/(1+cosh x),  f = autocorr(trapezoid G) or f_cos.
```

Record verbatim, from our tree, before any fetch: (i) the exact statement
of `PoitouBDDFHyp` and the `F`/`f` it quantifies over; (ii) regularity of
our `f` (plateau autocorr is C1 piecewise-quadratic, `f''` has jumps;
`f_cos` extended by 0 is C1 at endpoints, second-derivative jump);
(iii) which positivity we own (`min fhat >= 0` proved; strip positivity
`Re Phi(rho) >= 0` off the critical line is the stronger `k_a` Parseval
statement, not yet the same thing); (iv) numeric margins that must survive
(t9 +8.15, t12 +2.18 are the binding ones). Any candidate whose statement
cannot be specialised to this shape on paper is dead without a fetch.

## 1. Audit order (cheapest decisive test first; stop at first kill)

| Step | Lead (t01 moonshot) | Cheapest test | Cost class |
|------|--------------------|---------------|------------|
| A | lean-pool Odlyzko (`Vilin97/lean-pool#317`, FLT #458) + Prove2Me `NumberField.archTermDerived_le_log_abs_discr` | §2 metadata gate, then single-file signature read (§3) | fetch/paper |
| B | OpenAI ERH (`openai/math`, claimed Lean v4.34.1 / Mathlib `d13f23b7`, 1083 modules) | ERH quantifier audit on the statement file only | fetch/paper |
| C | TauCeti (`mellinKernelFEPair`, Hadamard order-1, zero-sum bounds) | signature read first; build probe at pin only if A/B dead and signatures match | fetch, then parent/GHA build |
| F | `QuantQJ/weil-gaussian-lean` Gaussian swap | numeric margin recompute under Gaussian kernel before any Lean | light CAS (parent) |
| E | Reverse Odlyzko | **already dead, do not audit**: `rd_K` 63–171 >> 22.38, no contradiction; discriminant bound alone pays nothing | — |
| D | TauCeti rational-radicand Hilbert reciprocity for M1 | paper isotropy audit marking every Hilbert symbol invoked | paper |

A before B before C: A is the only lead that could pay `delta_class`
directly for t10–t16 unconditional; B only removes the R6/GRH(`zeta_L`)
hypothesis for t17/t18/C19 **in-repo** (1083-module closure cannot inline
for LTS); C is a transplant (M2+M3) leaving M1+M4 glue, so it is priced
only after A/B verdicts. If A passes, re-price t02 (M1) and t03 (M2)
before staffing either — the import may already contain their content.

## 2. Source / pin / licence gate (metadata only, before any clone)

For each lead, record in the audit note — from the landing page / repo
metadata, not from search snippets or third-party check pages:

1. **Source identity**: canonical repo URL, owner, default branch, and the
   exact commit SHA being audited. A blog/check-page claim (e.g. the
   mrubinst ERH check page, Jupiter group note, scivora article) is a lead
   pointer, never the source. If the canonical source cannot be located,
   kill that lead (`source_unavailable`).
2. **Pin**: Lean version and Mathlib commit declared in the source's
   `lean-toolchain` / lake manifest, copied verbatim. Our pin is Lean
   v4.34.1 / Mathlib `d13f23b7`. Exact match = proceed; mismatch (e.g.
   Prove2Me lead claims v4.33.1 / `0df444a`) = record the porting delta
   (Mathlib API drift surface: `dedekindZeta`, Gamma factors, completed
   zeta normalisation) and require a parent decision before any port —
   do not silently absorb a version bump. No declared pin = kill for
   import purposes.
3. **Licence**: `LICENSE`/`COPYING` file present, SPDX identifier, copyright
   holder, and whether terms permit (a) in-repo import, (b) copying /
   inlining into a single LTS file with attribution. No licence file =
   all-rights-reserved by default = **kill for copying/inlining** (reading
   for signature audit is still fine). Copyleft or non-commercial terms
   that conflict with LTS submission = kill for LTS venue, record whether
   in-repo-only use survives. Record licence verbatim; do not paraphrase
   from memory.
4. **Size/closure**: module count and LOC of the import closure of the one
   theorem we need (not the whole repo), if stated. Closure that cannot
   inline within LTS 30 min / 7 GB single-file (OpenAI 1083 modules is the
   known example) caps the lead at in-repo venue — label it, do not kill
   the mathematics, but never quote it as LTS `delta_paid`.

Fail any of 1–3 ⇒ stop; do not clone "to look anyway". That is the whole
point of ordering metadata before download.

## 3. Signature gate (single-file read, still no build)

Fetch only the named statement file(s) (raw file / sparse path), never a
full clone, and record the theorem signature **verbatim** plus:

- **(r1, r2) generality**: does it quantify over general signature, or is
  `r1=0` (totally complex: lean-pool / Prove2Me leads) or `r2=0` (totally
  real) hard-coded in the archimedean term? Our fields are `r1=1`,
  neither. Hard-coded `r1=0`/`r2=0` with no general intermediate lemma =
  kill A. Check the Gamma factors explicitly (`Gamma_R(s)^r1
  Gamma_R(2s)^r2` vs our `Gamma_C` normalisation) — a factor-of-2 in the
  arch term silently eats the t12 +2.18 margin.
- **Prime sum retained?** Is there an intermediate explicit-formula lemma
  with the prime sum (and zero sum) present before positivity discards
  them, or only the final discriminant lower bound
  (`archTermDerived... <= log|D|`)? Final-bound-only with no retained-sum
  lemma = kill A (that is moonshot E's dead inequality shape).
- **F hypotheses vs our f**: differentiability class required (C1? C2?
  compact support? exponential decay?), and which positivity is assumed
  (`fhat >= 0` on the line vs strip positivity `Re Phi(rho) >= 0`).
  Plateau `f` has `f''` jumps and `f_cos` is only C1 at endpoints; a C2
  or strip-positivity hypothesis our `f` does not provably meet = kill A
  unless the `k_a` Parseval / smoothing fix is priced first on paper.
- **Zeta identity**: is the zeta in the statement Mathlib's
  `dedekindZeta` (or definitionally our completed zeta), with discr /
  conductor normalisation matching §0? A bespoke zeta definition with no
  proved bridge to Mathlib's = kill (bridge cost is M2/M3 again).
- **ERH quantifiers (B only)**: does ERH quantify over all number fields
  and specifically the Dedekind zeta of `L` (unramified elementary
  2-extension), or only `K_t` itself / Dirichlet / Hecke over Q? Only-`K_t`
  or only-over-Q = kill B. Also confirm it is the unconditional claim, not
  the Axiom conditional ERH (Brumer–Stark / averaged Colmez / heights
  axioms) — conflating the two is a named failure mode in t01 §2.1.
- **TauCeti instance (C only)**: is the Dedekind/Hecke genus-one
  factorisation actually landed at the audited commit, or still a stated
  milestone? Milestone-not-landed, or `Gamma_R(2s)^r2` signature mismatch
  vs our contract = kill C without a build probe.

## 4. Axioms / sorry gate (only if §2–§3 pass; parent-serialised)

No light agent runs this. Parent dispatches one serialised local or
per-target GHA check at our pin: import the single theorem, `#print axioms`
must show only `propext` / `Classical.choice` / `Quot.sound`; grep the
closure for `sorry`/`admit`/extra `axiom` declarations. Any extra axiom,
`sorryAx`, or failure to build at `d13f23b7` = kill that lead at that pin
(record EXIT code; do not raise caps or retry the same shape). Comparator /
kernel-replay / lean4lean claims by third parties are leads until this
step reproduces them in our tree.

## 5. Specialisation gate (paper + numeric, before any glue code)

Instantiate the surviving statement at `K_12` (binding margin +2.18) and
`F = f/cosh(x/2)` on paper: derive §0's inequality with `W_cert` retained
and check the margin survives every normalisation constant. For F
(Gaussian swap): recompute t12 margin under the Gaussian kernel first;
margin < 0.5 = kill F, no Lean. For D: if any isotropy step needs a
Hilbert symbol with arbitrary radicand `b` (not rational / not in
`{-1,2,5,u2}`), kill D — TauCeti's rational-radicand product formula does
not suffice for `V_K` isotropy as stated.

## 6. Kill criteria (summary, pre-registered)

- **A**: source unavailable; no licence for copy/inline; pin mismatch with
  unpriced port; `r1`/`r2` hard-coded excluding `r1=1`; prime sum already
  discarded with no intermediate lemma; `F` hypotheses (C2 / strip
  positivity) reject plateau `f`/`f_cos`; zeta ≠ Mathlib `dedekindZeta`
  with no bridge; extra axioms / `sorry` / no build at pin.
- **B**: ERH quantifies only over `K_t`, Dirichlet, or Hecke-over-Q, not
  `zeta_L`; statement ≠ Mathlib `dedekindZeta`; conditional (Axiom-style)
  axioms present. Even if B passes: in-repo venue only, LTS debt stands.
- **C**: Dedekind instance is a milestone, not landed; Gamma/signature
  mismatch; does not build at `d13f23b7`.
- **D**: any arbitrary-radicand Hilbert symbol required.
- **E**: dead already (`rd_K` 63–171 >> 22.38); do not re-propose.
- **F**: recomputed t12 Gaussian margin < 0.5.
- **Global**: any lead quoted without venue label, or `delta_paid > 0`
  claimed before §4 EXIT:0 in our tree, is an audit failure regardless of
  the mathematics.

## 7. Audit record format (one note per lead, parent-owned)

```
lead=A|B|C|D|F  source=<canonical URL>  commit=<SHA>
pin: lean=<verbatim> mathlib=<verbatim>  match_ours=yes|no
licence: <SPDX or none>  inline_LTS=yes|no  inrepo=yes|no
signature: <verbatim statement + file:line>
r1r2=<general|hardcoded>  prime_sum=<retained|discarded|intermediate lemma name>
F_hypotheses=<verbatim>  positivity=<fhat>=0|strip>
zeta=<Mathlib dedekindZeta|bespoke+bridge|bespoke no bridge>
axioms=<not run|whitelist only|extra:...>  EXIT=<code or not run>
verdict=PASS|KILL:<criterion from §6>  venue=in-repo|LTS|none
delta_paid=0   (until §4+§5 pass and parent integrates)
```

RESULT swarm97 t01_poitou_import_audit_spec=1 leads=A,B,C,D,F
E=dead_already delta_paid=0 downloads=0 external_claims=leads_only

Friction footer: brief named `theories/t01.md`; actual path is
`drafts/theories/t01.md` — rule: swarm briefs should give repo-relative
paths verified by `ls` at dispatch, since a wrong path costs a round-trip
under memory pressure. No other friction: two bounded reads, one write,
no git/Lean/heavy/GHA/download; all external claims inherited from
t01/swarm96 and labelled leads throughout.
