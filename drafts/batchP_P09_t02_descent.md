# Batch P P09 — t02 Hilbert reciprocity specialised to K_t: descent locality + Mathlib grep audit

Light/paper only, 2026-12-21. No git/Lean/heavy/GHA/download run.
`delta_paid=0`, closes=0, GRH/certify labels unchanged. Leads stay leads.
Sources: `drafts/swarm97_theories_batch_p.md` P09 row (T3+T4 paper half);
`drafts/theories/t02.md` §§0–3, 5–7; `drafts/batchP_P00_comparator.md`
template (evidence rule: pointer / verbatim / BLOCKED / FAIL, nothing by
reputation). Explicit 2-adic computation and counterexample hunt (t02
T1/T2) are Batch Q and were not run here.

## Verdict

Kill criterion, quoted verbatim from the P09 row:

> Kill if any sketch step invokes Artin reciprocity / Poitou–Tate /
> general CFT (that is the thing being avoided), or descent is not local
> on paper. Literature route C: max one timeboxed agent, not a build —
> not in Batch P.

**Verdict: KILL** — of the descent-locality claim as stated in t02
§3.3/§7-T3 ("descent needs no global reciprocity at all" /
"Pass = descent removed from global reciprocity scope"). The local
factor identity itself is true and elementary (sub-verdict PASS, §1
below, survives to Batch Q as a lemma), but descent is not that
identity: the bridge from the odd-prime Frobenius product to the
$v_2,\infty$ factors is exactly an instance of global Hilbert
reciprocity for the pair $(u,\alpha)$, and no step in the sketch
proves it without smuggling that bridge (§2). Same for isotropy on
$V_{K_t}$ (§3): it is a reciprocity instance, not a local fact.
This kills neither t02 whole nor Moonshot A (norm formula, T1/T2,
Batch Q untouched); it kills staffing descent as "local, done".

## 1. What is local: the $v_2,\infty$ factor (T3, PASS as a lemma)

Claim (t02 §7 T3): $u\in U_{v_2}^{\mathrm{unr}}$, $v_2(\alpha)=0$,
$u>0$ at the real place $\Rightarrow$
$(u,\alpha)_{v_2}(u,\alpha)_\infty=1$, using only local unramified
norm computation. Paper proof, each step audited for smuggled CFT:

0. **Definition discipline (gap, not smuggle).** Take
   $(u,\alpha)_{v_2}=1 \iff \alpha\in N_{E/K_{v_2}}(E^\times)$,
   $E=K_{v_2}(\sqrt u)$, as the *definition*. If the eventual Lean
   symbol is defined otherwise (quaternion invariant, explicit
   formula, Weil index), equivalence with the norm condition is a
   local quadratic theorem that must be proved, not cited as "local
   CFT" — citing a general local norm-residue/Artin map here would
   trigger the kill criterion. Mathlib has no such symbol to inherit
   (§4), so the definition choice is ours and must be frozen in the
   T5 skeleton.
1. **$\infty$ factor.** $u>0 \Rightarrow \sqrt u\in\mathbb R
   \Rightarrow (u,\alpha)_\infty=1$. Elementary; $r_1=1$ (t02 §0.2).
   Dropping $u>0$ breaks this factor in general (mutation control,
   cf. t02 T6); note however step 5 below.
2. **$E/K_{v_2}$ is split or unramified quadratic.** This is where
   the definition of $U_{v_2}^{\mathrm{unr}}$ must do work, and the
   two candidate definitions differ:
   - If $U_{v_2}^{\mathrm{unr}}=(\mathcal O_{v_2}^\times)^2\cup
     5(\mathcal O_{v_2}^\times)^2$ (t02 §3.1 design note, T1 owed):
     $5\notin (K_{v_2}^\times)^2$ because
     $\mathbb Q_2(\sqrt5)\subset K_{v_2}$ would force
     $2\mid[K_{v_2}:\mathbb Q_2]=2t-1$ odd (t02 §0.1) — elementary
     degree argument. $E=K_{v_2}(\sqrt5)$ is the base change of
     $\mathbb Q_2(\sqrt5)/\mathbb Q_2$, unramified since
     $(1+\sqrt5)/2$ satisfies $x^2-x-1$ with unit discriminant $5$
     and residue extension $\mathbb F_4/\mathbb F_2$. No CFT.
   - If $U_{v_2}^{\mathrm{unr}}$ is defined abstractly (norms from
     the unramified quadratic, kernel of some map), step 2 is
     definitional and the content moves to proving the
     $\langle5\rangle$ characterisation — that proof is T1 (Batch
     Q), not available on paper here. **BLOCKED (paper): exact
     definition of $U_{v_2}^{\mathrm{unr}}$ in the M1 design** —
     t02 uses both shapes (§1 quotient $\mathcal H$, §3.1
     $\langle5\rangle$) without fixing one. Freeze before T5.
3. **Units are norms from $E$ (the local computation).** Residue
   field $\mathbb F_2$ ($f=1$, t02 §0.1), so every unit
   $\alpha\equiv1\pmod{\mathfrak m}$, i.e.
   $\alpha\in1+\mathfrak m$. Claim $1+\mathfrak m\subset
   N_{E/K_{v_2}}(1+\mathfrak m_E)$: trace
   $\mathrm{Tr}_{E/K_{v_2}}:\mathcal O_E\to\mathcal O_{v_2}$ is
   surjective (residue trace $\mathbb F_4\to\mathbb F_2$ is
   surjective; lift $\theta$ with $\mathrm{Tr}(\theta)\equiv1$,
   then $\mathrm{Tr}(y\theta)=y\,\mathrm{Tr}(\theta)$,
   $\mathrm{Tr}(\theta)$ a unit), hence
   $\mathrm{Tr}:\mathfrak m_E^j=\pi_2^j\mathcal O_E\to
   \mathfrak m^j$ is surjective for all $j\ge1$ (same uniformiser,
   unramified). For $w\in\mathfrak m_E^j$,
   $N(1+w)=1+\mathrm{Tr}(w)+N(w)$ with $N(w)\in\mathfrak m^{2j}
   \subset\mathfrak m^{j+1}$; successive approximation kills the
   error order by order and completeness of $K_{v_2},E$ converges.
   This is elementary local algebra — no Artin map, no norm-index
   theorem, no Poitou–Tate. Formalisation cost is real, though:
   completeness, $\mathcal O_E$, trace surjectivity and the
   iteration have no Mathlib counterpart found (§4); this is the
   600–1,200 LOC local-symbol block in t02 §3, not a grep hit.
   Note the wild point: naive Hensel on $a^2-ub^2=\alpha$ fails
   (derivative $\equiv0$ in residue char 2); the trace iteration
   is the honest replacement and must not be elided as "Hensel".
4. **Conclusion.** $v_2(\alpha)=0\Rightarrow\alpha$ a unit
   $\Rightarrow\alpha\in N(E^\times)\Rightarrow
   (u,\alpha)_{v_2}=1$; with step 1 the product is 1. Hypothesis
   $v_2(\alpha)=0$ is essential under definition 2-abstract:
   $\alpha=\pi_2$ has odd valuation, is not a norm from the
   unramified quadratic (norms have even valuation), symbol $-1$.
   This is why $\mathfrak p_2=(\pi_2)$ principal / odd
   representative (t02 §0.3) is load-bearing.
5. **Sharpening (conditional, still elementary).** If moreover
   $u\in V_{K_t}$ (even valuation everywhere, $(u)=\mathfrak a^2$)
   and the $\langle5\rangle$ characterisation holds, then
   $u\equiv5^\varepsilon$ mod squares in $K_{v_2}$ gives
   $N_{K_t/\mathbb Q}(u)\equiv5^\varepsilon$ mod squares in
   $\mathbb Q_2^\times$ (norm of $5$ is $5^{2t-1}$), while
   $(u)=\mathfrak a^2$ and $r_1=1$ give
   $N(u)=\mathrm{sgn}(u)\cdot\square$. In
   $\mathbb Q_2^\times/(\mathbb Q_2^\times)^2$,
   $\{\pm1\}\cap\{1,5\}=\{1\}$, so $\varepsilon=0$ and $u>0$:
   $u$ is already a local square at $v_2$, both factors are 1 for
   *any* $\alpha$, and $u>0$/$v_2(\alpha)=0$ are redundant.
   Caveat: this uses the T1-owed $\langle5\rangle$ characterisation
   and ideal-norm sign bookkeeping (narrow vs ordinary, t02 §6);
   it does not remove the §2 bridge.

## 2. What is not local: descent itself (the kill)

Descent as consumed (t02 §1) is
$\prod_{\mathfrak q\mid(\alpha)}(u/\mathfrak q)^{v_{\mathfrak q}
(\alpha)}=(u,\alpha)_{v_2}(u,\alpha)_\infty=1$ for
$u\in V_{K_t}^{\mathrm{unr}}$, $(\alpha)$ odd. §1 proves the right
equality. The left equality — odd-prime Frobenius product equals
the $v_2,\infty$ symbol product — is, via the tame-symbol formula
at odd $\mathfrak q$ (where $v_{\mathfrak q}(u)$ even makes the
tame symbol the Legendre factor shown), exactly
$\prod_{\text{all }v}(u,\alpha)_v=1$: Hilbert reciprocity for the
pair $(u,\alpha)$. Local data at $v_2,\infty$ do not constrain the
odd product; asserting the bridge "by unramified CFT / Frobenius
depends only on the ideal class" is Artin reciprocity for
$K_t(\sqrt u)/K_t$, i.e. precisely the smuggled general CFT the
kill criterion names (t02 §5 already flags this circularity for
route C; §3.3's "descent needs no global reciprocity at all"
overclaims against its own §1 equation). A norm-to-$\mathbb Q$
proof of the bridge for this special pair would be Moonshot A
proper — unproved on paper, T1/T2 territory (Batch Q), and the
naive finite-ring norm identity fails by a residue-degree parity
factor ($e^2f$ vs $e$ exponent), so it cannot be waved through.
**Descent is therefore not local on paper; kill clause 2 triggers,
and clause 1 triggers for any sketch that closes the gap by
citation.** Route C remains: max one timeboxed literature agent,
not staffed here.

## 3. Isotropy on $V_{K_t}$: also a reciprocity instance

For $a,b\in V_{K_t}$, tame symbols at odd $\mathfrak p$ are 1
(both valuations even, t02 §0.4), so
$(a,b)_{v_2}(a,b)_\infty=1$ is equivalent to
$\prod_v(a,b)_v=1$ for that pair. It is a global constraint on the
pairing on $\mathcal H$ ($\dim2t$), not a local identity; no local
computation at $v_2$ alone proves it for abstract $a,b$. The
surviving routes are exactly t02's: (a) norm formula reducing to
$\mathbb Q_2$/Mathlib quadratic reciprocity (T2, Batch Q; main
risk t02 §3.2 — no naive $(Na,Nb)$ formula, $N(a)=\mathrm{sgn}\cdot
\square$ is too coarse), or (b) finite-check isotropy on explicit
generators (§3.2c), which trades reciprocity for generator
completeness = $\delta_{\mathrm{class}}$ territory, GRH-labelled
unless certify-backed (t02 §6). Neither is decided by this row.

## 4. Mathlib grep audit (T4 paper half)

Tree audited: `~/workspace/mathlib4`, `lean-toolchain` =
`leanprover/lean4:v4.34.1` (read directly). Mathlib rev `d13f23b7`
is quoted from the Batch P queue, not re-verified (no git this
run) — P00 Field 5 discipline. Bounded `rg` over `Mathlib/**/*.lean`:

| Pattern | Result |
|---|---|
| `Hilbert symbol\|hilbertSymbol` | 0 files |
| `Poitou`, `Weil index\|weilIndex`, `norm residue\|normResidue`, `Artin reciprocity`, `local reciprocity` | 0 files each |
| `class field theory\|ClassFieldTheory` | 2 hits, both pointers out: `Mathlib/RingTheory/Valuation/Discrete/Basic.lean:57` (TODO referencing external LocalClassFieldTheory project) and `Mathlib/RepresentationTheory/Homological/TateCohomology/Basic.lean:49-50` (2025 ClassFieldTheory workshop credit). No CFT declarations. |
| `\bArtin\b` (NumberTheory/FieldTheory/RingTheory) | 8 files, all Artin–Schreier / Wedderburn–Artin / Artinian sense, e.g. `Mathlib/FieldTheory/KummerExtension.lean:53` "Artin-Schreier theory". No Artin reciprocity/map. |
| `quadratic_reciprocity` | Present over $\mathbb Q$: `Mathlib/NumberTheory/LegendreSymbol/QuadraticReciprocity.lean:107` `legendreSym.quadratic_reciprocity`, `:60` `at_two`, `:65` `at_neg_two`; Jacobi form `Mathlib/NumberTheory/LegendreSymbol/JacobiSymbol.lean:425`. The one global law available — usable only via a proved norm reduction (T2), not directly on $K_t$. |
| `IsNonarchimedeanLocalField` | Class exists `Mathlib/NumberTheory/LocalField/Basic.lean:45`; only instance found is $\mathbb Q_p$: `Mathlib/NumberTheory/Padics/LocalField.lean:24`. No $K_{t,v_2}$ local-field instance, no unramified-norm-group lemma (`norm.*unramified` grep: only ideal-norm doc text, `Mathlib/NumberTheory/NumberField/Ideal/Basic.lean:129,186`). |
| `unramified` | Ramification API exists (`Mathlib/NumberTheory/RamificationInertia/Unramified.lean`, `IsUnramifiedAt`/`IsUnramifiedIn`, e.g. `:97` $e=1$ characterisation) — ideal-theoretic, not norm-group. `HilbertTheory.lean` in that folder is decomposition/inertia fields, not Hilbert symbol. |
| `Kummer`, `Hensel\|henselian`, `Algebra.norm` | Present as ingredients (`Mathlib/FieldTheory/KummerExtension.lean`; `Mathlib/NumberTheory/Padics/Hensel.lean`, `Mathlib/RingTheory/Henselian.lean`; `Algebra.norm` in 55 files). None gives the symbol, its norm characterisation, or reciprocity on $K_t$. |

Conclusion: t02 §2.1's filename-level claim upgrades to grep-level
for the symbol/CFT/Weil/norm-residue terms above (scoped as
stated): **Mathlib at this pin has no Hilbert symbol, no local or
global reciprocity beyond $\mathbb Q$, no CFT** — the local lemma
of §1 and any symbol definition are new formalisation, priced in
t02 §3 (1.2–2.3k LOC if A works), not imports. External leads
(t02 §2.2: Stoll $\mathbb Q$-symbol code, TauCeti) are not in-tree:
`BLOCKED fetch-needed: Stoll quadratic Hilbert symbol over Q repo+commit+licence; TauCeti CFT/Hilbert files repo+commit+pin+axioms` — not needed for this verdict, and TauCeti is P07's row regardless (dedup).

## 5. Ceiling / venue

Queue ceiling was INDIRECT→PAY-enabling (only route beating the
10–13.5k LOC Poitou estimate materially via M1; partial win =
descent local + finite-check isotropy, GRH-labelled). After this
audit: **INDIRECT only, both venues, pays nothing alone.**
In-repo: the §1 local-factor lemma (plus §1.5 sharpening if T1
confirms $\langle5\rangle$) is a genuine, CFT-free component of M1
assembly, but descent and isotropy still need a global input —
norm formula (T2), finite-check generators (GRH-labelled), theta
route B, or a vendored CFT (P04; if P04 kills both candidates, t02
specialised route is the M1 plan per queue, with this row's
correction that "descent local" must not be booked as closing the
bridge). LTS: same lemma is single-file-shaped in principle, but
with no symbol/reciprocity in Mathlib the closure is the full
local-symbol formalisation; LTS ceiling 0 direct until that file
checks with standard axioms. `delta_paid=0` either way; no
$\delta_{\mathrm{class}}$ movement, R6 untouched.

## 6. Hand-off to Batch Q/R (surviving items only)

- Q: T1 ($\langle5\rangle$ characterisation, norm-detects-squares,
  $t=3,4,5$) and T2 (isotropy values + norm-formula hunt,
  $t=3..8$) unchanged; add negative controls from §1.4/§2
  ($\alpha=\pi_2$ symbol $-1$ under abstract definition; odd
  product must not be asserted from local data).
- Before any R staffing: freeze $U_{v_2}^{\mathrm{unr}}$ definition
  and symbol definition (§1 steps 0, 2); restate t02 §3.3/T3
  "descent removed from global scope" as "local factor removed;
  bridge = reciprocity instance, owed to A/B/finite-check".
- Do not staff route C beyond one timeboxed literature agent.

RESULT batchP_P09=0 verdict=KILL delta_paid=0

Friction footer: t02 contains both the correct descent equation
(§1, bridge visible) and the overclaim that descent is local
(§3.3/T3), and two unfixed definitions of $U_{v_2}^{\mathrm{unr}}$;
the audit only bites once definitions are frozen — rule: every
"local/free" claim in a theory file must name the exact equation
it discharges and the definition it uses, or it is booked as a
lead. Grep scope had to be stated per pattern (whole-tree vs
three folders) because `\bArtin\b`/`Hilbert` drown in
Artinian/Hilbert-space hits — rule: audit greps ship with scope +
false-positive class, counts alone are not evidence. Memory-tight
respected: queue + P00 + t02 reads, bounded `rg` greps, one write;
no git/Lean/heavy/GHA/download.
