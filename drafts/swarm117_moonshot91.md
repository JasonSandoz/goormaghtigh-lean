# Moonshot 91 (retry) — Gross–Zagier/Zhang Heegner points on a Shimura curve

Verdict: **KILLED** (structural, no computation needed). Not progress:
H2 OPEN, span gaps stand (t17 4/5, t18 10/11, C19 5/6, t12 6/7),
delta_paid=0, closes=0. No Lean/GHA/git run; this file is the only write.
Prior attempt timed out unwritten; this retry wrote the file first.

## Candidate, stated precisely

Context: `C_t : X^2 = 4R_{2t}(y)-3`, genus `g=t-1` (so `g=16,17,18` on
the hard slices), `J_t = Jac(C_t)`. Known orbit divisors span all but
one dimension of the Selmer kernel bound (`kerDim`) on t12/t17/t18/C19.
Moonshot: manufacture the missing Mordell–Weil generator as a Heegner
point. I.e. find an indefinite quaternion algebra / Shimura curve
`X^{D,N}`, an imaginary quadratic field `K` satisfying the Heegner
hypothesis for `(D,N)`, take the trace of CM (Heegner) points over
`Pic(O_K)` to get a divisor class in `J_t(K)` (via a modular
parametrization `Jac(X^{D,N}) -> J_t`), and use Gross–Zagier (elliptic
case) / Zhang / Yuan–Zhang–Zhang (GL2-type case),
`height(y_K) = c * L'(f/K,1)` with `c != 0`, to certify `y_K` is
nontorsion and independent of the known orbit span — closing gap 1.

Distinctness: grepped drafts for `Gross-Zagier|Heegner|Shimura curve`.
Hits are only asides (theories2/t06 Euler systems, t07 automorphy) and
the Darmon signature-`(2,3,t)` Shimura programme in theories/t09
(Frey-type, different mechanism, already research-grade/killed).
No B1–B50 / swarm117 moonshot proposes a GZ/Zhang generator. Distinct,
but dead on arrival for three independent reasons.

## Kill 1 — rank arithmetic: a whole-`J_t` Heegner point must be torsion

Zhang's theorem + Kolyvagin-type conclusion: if the Heegner point on a
GL2-type abelian variety `A_f` is nontorsion (equivalently
`L'(f/K,1) != 0`), then `rank A_f(K) = 1`. But on every gap slice the
known orbit span already gives `rank J_t(Q) >= 4` (t17; 6 at t12, 10 at
t18, 5 at C19), and `rank J_t(K) >= rank J_t(Q)`. So if `J_t` itself
were the GL2-type variety `A_f`, its Heegner point is forced torsion —
it cannot supply the missing independent generator, exactly in the
situation where a gap exists. GZ is a rank-exactly-1 machine; our
problem is rank-`kerDim` with `kerDim = 5..11`. Wrong tool by
dimension count alone, no computation required.

## Kill 2 — type mismatch: `J_t` is not known/expected GL2-type

The only escape from Kill 1 is that the missing generator lives in a
rank-1 GL2-type factor `A_f` of `J_t`, with the known span in a
complementary factor. That requires `J_t` to split (up to isogeny) with
a factor whose endomorphism algebra contains a degree-`dim A_f`
coefficient field, modular of some level `N` = conductor, parametrized
by `Jac(X^{D,N})`. There is no evidence for any Jacobian splitting or
extra endomorphisms of `J_t` (generic hyperelliptic Jacobian,
`End = Z` expected; cf. theories2/t07 killing RM/Hilbert routes), the
conductor of `J_t` at genus 16–18 is not computed and not computable
within caps, and searching weight-2 newform orbits at that level is
infeasible (and Magma is unavailable). Without a named factor, level,
and `K`, there is nothing to instantiate — the moonshot has no input.

## Kill 3 — even granting a factor, output is unusable downstream

Heegner points live on the Shimura curve, not on `C_t`. The output is
an abstract divisor class defined via CM points, optimal embeddings,
trace over `Pic(O_K)`, and a modular parametrization — extracting
explicit Mumford coordinates `(u,v)` to feed the Mumford sieve /
Coleman fusion / saturation checks is a research-scale explicit-GZ
computation (periods, height pairings for independence), with no
existing software path here. It also pays nothing toward the other
blockers: `delta_class`/GRH (class group of `K_t`, a different field
from the Heegner `K`), cond2, or Coleman true-annihilator. And
formalizing Gross–Zagier/Zhang in Lean (absent from Mathlib) to make it
LTS-submittable is out of scope by orders of magnitude.

## Escape hatch (trigger only, no work now)

Revisit only if a Jacobian factorisation / real-multiplication structure
for some `J_t` is actually discovered by another lane, exhibiting a
rank-1 GL2-type factor containing the gap. Absent that trigger, do not
re-propose Heegner/GZ/Zhang for gap-1; the rank-1-vs-`kerDim>=5`
mismatch (Kill 1) is the one-line refutation to cite.

## Friction footer

- Prior moonshot91 timed out unwritten; fix applied: skeleton file
  written before any analysis, verdict filled in after. Worked.
- Cheap structural kill (rank count) needed no CAS/Lean/GHA; distinctness
  grep over drafts took one command and surfaced the t06/t07/t09
  near-neighbours to distinguish from.
- No friction beyond the original timeout; suggest keeping
  "write-file-first" as the standing rule for retry lanes.
