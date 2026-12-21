# swarm106 — Poitou c0/pole normalisation pin (signature (1,t-1))

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Gate: `drafts/swarm105_delta_supersession_fold.md`, Poitou debt 1
(constants) + debt 2 (zero-term labelling). This sheet pins the
normalisation **as transcribed in repo** and marks exactly what
still needs primary-source fetch. It pays nothing:
`delta_paid=0 poitou_owed=1` throughout.

## Sources actually in repo (no invented citations)

- `REFERENCES.md`: **no** Miller, Hughes, Belabas–Díaz y Díaz–
  Friedman, or Poitou entry (grep 2026-12-21: zero hits). No
  fetched primary text/PDF in repo. **Fetch-needed** (below).
- Repo-internal transcriptions, the only sources used here:
  - `drafts/bddf_hughes_constants.py` header: BDDF, Math. Comp.
    77 (2008), §5, Thm 5.1 eq.(16), eqs.(3),(18)–(20); Hughes
    2612.01388 Lemma = specialisation n=24, r1=2, d=11.
    Contains the full eq.(3)→eq.(20) derivation + numeric
    self-checks (RESULT template in file; not re-run here).
  - `drafts/bddf_exact.py` header: same, plus Miller, Acta
    Arith. 164 (2014), §§4–5 (no title/pages in repo — do not
    cite beyond this), BDDF pp.1185–1197, eqs.(18),(20),(21);
    Hughes D0 values 44.9621/51.2331 reproduced there.
  - `drafts/bddf_poitou_lemma.lean`: statement shape only,
    `PoitouCeiling` with `archTerm`, `poleTerm` as free
    parameters, c0 explicitly unpinned there. This sheet
    supplies the values a discharge must instantiate; it does
    not discharge the structure.
  - `drafts/bddf_certified_scorer.py` header: ceiling as scored.

Status label for everything below: **derived in-repo from the
transcribed BDDF eq.(3)/(20); primary-source verification
fetch-needed.** That is stronger than swarm105's "must be
proved to match, not assumed" (the derivation exists and is
checkable line-by-line) and weaker than "pinned from primary
source" (nobody in repo has quoted eq.(3) from the paper).

## Exact formula (general signature, then ours)

Repo transcription of BDDF eq.(3) (Weil/Poitou, F(0)=1, trivial
character), for a number field with n=r1+2r2, discriminant D:

```
sum_rho Phi(rho) = 4 int_0^inf F(x) cosh(x/2) dx
  + log|D| - n*gamma - n*log(8pi) - r1*pi/2
  - 2 sum_{p,m} log(Np)/Np^(m/2) * F(m log Np)
  + r1 int_0^inf (1-F(x))/(2 cosh(x/2)) dx
  + n  int_0^inf (1-F(x))/(2 sinh(x/2)) dx
```

Substitute `F(x) = f(x)/cosh(x/2)`, f even, f(0)=1, compact
support, f an autocorrelation (Fourier transform >= 0), and
additionally **f >= 0 on [0,inf)** (true for the tent/plateau f
actually scored; needed for the subset discard below — pin it
as a hypothesis, autocorrelation alone is the zero-side
condition, not the prime-side one). Term by term
(`bddf_hughes_constants.py`, each identity elementary):

- Prime: `2/(Q^(m/2) cosh(m log Q/2)) = 4/(Q^m+1)`, Q=Np, so
  prime sum is `W_all = sum_{p,m>=1} 4 log Q/(Q^m+1) f(m log Q)`.
- Pole: `4 int_0^inf F(x) cosh(x/2) dx = 4 int_0^inf f(x) dx`.
  Hence **pole := 4 int_0^inf f**, no other constant.
- r1-archimedean: `(1-F)/(2 cosh(x/2)) = (1-f)/(1+cosh x)
  + [1/(2 cosh(x/2)) - 1/(2 cosh^2(x/2))]`, and with u=x/2,
  `int_0^inf [sech u - sech^2 u] du = pi/2 - 1`. So the
  pre-substitution constant `-r1*pi/2` becomes
  `-r1*pi/2 + r1*(pi/2-1) = -r1`. Hence **c0 := r1 exactly**;
  `r1*pi/2` is the eq.(3)-normalisation constant and must
  never appear beside the eq.(20) kernel. Kernel coefficient:
  `r1/(1+cosh x)`.
- n-archimedean: `(1-F)/(2 sinh(x/2)) = (1-f)/sinh x + g(x)`
  with `int_0^inf g = log 2`, so `-n log(8pi) + n log 2
  = -n log(4pi)`. Kernel: `n/sinh x`. (Integrability at 0
  needs `1-f(x) = O(x)`, true for tent/plateau f; pin it.)

Result, BDDF eq.(20) form as transcribed:

```
sum_rho Re Phi(rho) = 4 int_0^inf f + log|D|
    - n (gamma + log 4pi) - r1 - W_all
    + int_0^inf (1-f(x)) H(x) dx,
  H(x) = n/sinh x + r1/(1+cosh x).
```

Applied to putative unramified L/K of degree d=2^(B+1) in
which every certified prime ideal splits completely, then
divided by d, using `log|D_L| = d log|D_K|` (unramified),
`n_L = d n`, `H_L = d H_K`, `W_L >= d W_P` (d split copies of
each certified p, all other prime terms >= 0 by f >= 0), and
`r1_L = d r1` (**real-split hypothesis, see caveat**):

```
W_P <= log|D_K| - n (gamma + log 4pi) - r1
       + int_0^inf (1-f) H dx + (4 int_0^inf f)/d.      (*)
```

Lean instantiation values for `PoitouCeiling (2t-1) 1 (2^(B+1))`:
`archTerm := n (gamma + log 4pi) + c0`, `c0 := r1`,
`hIntegral := int_0^inf (1-f) H dx`,
`poleTerm := (4 int_0^inf f)/d`, i.e. `pole := 4 int_0^inf f`.

## Signature (1,t-1) transfer

Ours: r1=1, r2=t-1, n=2t-1. (*) becomes

```
W_P <= log|D_K| - (2t-1)(gamma + log 4pi) - 1
       + int_0^inf (1-f(x)) [(2t-1)/sinh x + 1/(1+cosh x)] dx
       + (4 int_0^inf f)/d,   d = 2^(B+1).
```

Hughes check (the only external anchor in repo): n=24, r1=2
gives `-2` and `H = 24/sinh x + 2/(1+cosh x)`, verbatim the
Hughes 2612.01388 Lemma shape, and `bddf_exact.py` reproduces
his D0 = 44.9621/51.2331. This confirms c0=r1 against the
mutation c0=r1*pi/2 (which would give Hughes `-pi`, not `-2`)
**given** the eq.(20) kernel; it does not by itself verify
eq.(3)'s `-r1*pi/2`, `-n log(8pi)`, or the archimedean
integrals' signs — those are exactly the fetch-needed items.
Hughes' signature is (2,11) (n=24); nothing of his transfers
except through the general-(r1,r2) formula above. In
particular `-2` must never be used at r1=1: it would lower
the ceiling by 1 unjustified (anti-conservative direction).

## The two scorer identifications: status

Scorer ceiling (`bddf_certified_scorer.py`):
`log|D_K| - n(gamma+log4pi) - r1 + int(1-f)H + 4 int f/d`,
H = n/sinh x + 1/(1+cosh x) at r1=1.

1. **`-r1` vs `-c0`: IDENTIFIED, c0=r1=1**, by the sech
   integral above, conditional on the eq.(3) transcription.
   Direction check: c0=1 < pi/2, so if the true constant were
   the pi/2 form the scored ceiling is higher (safe side);
   the dangerous error would be c0<1, which no candidate
   normalisation in repo produces.
2. **`4 int f/d` vs `pole/d`: IDENTIFIED, pole=4 int_0^inf f**,
   by `F cosh(x/2)=f` pointwise, conditional only on eq.(3)'s
   pole coefficient `4 int F cosh(x/2)` and on the divide-by-d
   step (pole term does not scale with d; everything else in
   (*) does — this asymmetry is the whole point of the term).

Both identifications are therefore **closed modulo primary
fetch**, not open algebra. Remaining fetch-needed list, exact:
(i) BDDF eq.(3) verbatim — signs/coefficients of
`-n log(8pi)`, `-r1 pi/2`, both archimedean integrals, pole
coefficient 4; (ii) BDDF eqs.(18)–(20) hypotheses on f
(autocorrelation class, eq.(20) rewriting licence);
(iii) Miller Acta Arith. 164 (2014) §§4–5 statement as used
for the putative-L application (repo has no title/pages —
fetch before citing); (iv) Hughes 2612.01388 Lemma verbatim
(n=24, r1=2, d=11) as the specialisation anchor. Until (i)–(iv)
are read from source, quote (*) as "repo-derived, fetch-owed",
never "BDDF Thm 5.1" unqualified.

## Real-split caveat (load-bearing, priced)

(*) uses r1_L = d r1. If real places do not split completely,
write a := r1_L/d < r1; ceiling(a) = log|D_K|
- n(gamma+log4pi) - a + n I_n + a I_r + pole/d with
I_r = int_0^inf (1-f)/(1+cosh x) dx < int_0^inf dx/(1+cosh x)
= 1, so ceiling is decreasing in a and a=r1 is the smallest,
valid only under real splitting. Repo argument
(`bddf_exact.py`): r1=1 and alpha, -alpha generate the same
ideal with one positive at the sole real place, so
ordinary = narrow class group; `bddf_hughes_constants.py`
still flags this "to be pinned at discharge", and the
Cl_S-quotient version (S, H_known) needs its own pin — do not
treat as closed. Safe fallback a=0 (drop both `-r1` and the
r1 kernel) raises the ceiling by exactly `1 - I_r in (0,1)`.
Arithmetic consequence, from swarm105 margins: t10 +9.54,
t11 +3.78, t12 +2.18, C13 +8.65 all exceed 1, so **all four
numeric closes survive even the a=0 ceiling** — real-split
failure alone cannot kill them. (Margin arithmetic only;
delta_paid stays 0, other Poitou debts untouched.)

## Unconditional zero-term discard: labelling

- Discard: `sum_rho Re Phi(rho) >= 0` for autocorrelation f
  (transform >= 0 on the strip; BDDF eqs.(18)–(19) +
  maximum principle, per repo transcription), and
  `W_P <= W_all` by f >= 0 prime-side. Both discards are
  **unconditional: no GRH hypothesis anywhere in (*)** — the
  zeros are not located, only signed. This matches the Lean
  shape: `PoitouCeiling.ceiling` has no GRH field, correctly.
- Labelling error to avoid, verbatim from swarm105/lemma
  header: BDF08's small-generators theorem is GRH-conditional;
  BDDF §5 explicit formula as transcribed is not. Quote
  "BDDF §5 / Miller–Hughes explicit-formula ceiling,
  unconditional zero discard" — never "BDF08 unconditional",
  and never let the unconditional ceiling launder a field's
  GRH label: t10/t11/t12/C13 remain grh=1, delta_paid=0
  until the full Poitou gate (quotient/H_known, class-field
  step, certificate consumption) discharges.
- Fetch-needed within this debt: eqs.(18)–(19) exact
  hypotheses (which autocorrelation class, strip width,
  Re Phi vs Phi) — item (ii) above. The discard's
  unconditionality is only as good as that transcription.

## Net effect on the gate

Debt 1 (constants) and debt 2 (zero labelling) reduce to a
four-item primary fetch (i)–(iv) plus the real-split pin;
no further algebra is owed, and the a=0 pricing shows the
numeric margins are robust to the one structural caveat.
Debts 3–5 of swarm105 (quotient/H_known, class-field step,
Lean certificate consumption) are untouched by this sheet.

RESULT swarm106_poitou_c0_pole c0=r1_eq1_at_r1_1 pole=4int_f archTerm=n(gamma+log4pi)+1 H=n/sinh+1/(1+cosh) minus_r1_identified=1 pole_over_d_identified=1 conditional_on=repo_transcription_BDDF_eq3_eq20 primary_fetch_owed=BDDF_eq3_eq18-20,Miller164_s4-5,Hughes2612.01388_lemma realsplit_pin_owed=1 a0_ceiling_gap=1-Ir_in_(0,1)_margins_survive=1 zero_discard=unconditional_no_GRH_field delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: swarm105 listed c0/pole as unproved identifications
  while `bddf_hughes_constants.py` already contained the full
  eq.(3)→eq.(20) derivation; the audit quoted the Lean
  statement file (c0 free) and scorer header, not the
  constants script. Rule: before listing a constant as owed,
  grep drafts for its derivation script; quote status as
  (derived-in-repo / fetch-owed / open-algebra), three states.
- Trouble: `REFERENCES.md` has no entry for the three papers
  the delta lane's ceiling rests on, so "primary source" in
  briefs pointed at script headers. Rule: any paper a RESULT
  depends on gets a REFERENCES.md line (as-cited-in-repo,
  fetch status) in the same turn it is first relied on.
- Measure: fetch items (i)–(iv) read and this sheet's
  conditional label upgraded or corrected; REFERENCES.md
  gains BDDF/Miller/Hughes lines; 0 further c0/pole sheets
  until then.
