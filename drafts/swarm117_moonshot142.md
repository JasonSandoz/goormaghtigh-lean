# swarm119 moonshot142 (swarm117 series) — Learning parity with noise (LPN / BKW) for the missing generator

Status: **KILLED (cheap, exact indistinguishability + simulation).**
No Lean/GHA/git.

## Target recap (self-contained)

Hard slices t17, t18, C19 have orbit-divisor span gap 1: known
divisors span a codimension-1 subspace $W$ of the relevant
$\mathbf{F}_2$ kernel/Selmer space $V$ ($\dim V = 5, 11, 6$
respectively; spans $4/5$, $10/11$, $5/6$), and one further
generator $s \in V \setminus W$ — equivalently a Mumford pair
$(u,v)$, $u \mid v^2 - f_t$, surviving all prime screens — is
missing. Any moonshot must *produce* $s$ (or a separating
certificate), not merely re-encode data already invariant under
the missing direction.

## Distinctness

Titles of `drafts/swarm117_moonshot*.md` (moonshots 1–141 as
present) checked; grep for `learning parity|LPN|parity with noise`
over those files plus `drafts/theories/*.md` and
`drafts/theories2/*.md` (the B1–B50 range as represented there):
**no hits**. Nearest neighbours, all different mechanisms:
27/30 information-set decoding (finds a low-weight error/codeword
for a *given* syndrome — assumes the separating equations already
exist), 28 Boolean Fourier/Walsh–Hadamard heavy-character recovery
(recovers a heavy Fourier coefficient of a *given* oracle; no noise
model, no secret-recovery from samples), 8 Coppersmith small roots,
43 lattice sieving/CVP, 94 QEC decoding, 118 FHE/MPC. None is
secret recovery from noisy parity samples $(a_i, \langle a_i, s
\rangle \oplus e_i)$, $e_i \sim \mathrm{Ber}(\eta)$, via
BKW / FWHT / LPN solvers. This lane is that specifically.

## The moonshot (steelman)

Encode the missing generator as a secret $s \in \mathbf{F}_2^n$
($n = 5, 11,$ or $6$). Each prime screen $p$ supplies a parity
sample $(a_p, b_p)$ with $b_p = \langle a_p, s\rangle \oplus e_p$,
where the "error" $e_p$ absorbs bad/ramified primes where the
local condition is mis-modelled, enlarged-$\Gamma$ index-2
ambiguities, and Stage-1-vs-true-annihilator slop. Then run an
LPN solver — BKW with FWHT finish, or plain maximum likelihood over
$2^n \le 2048$ candidates — to recover $s$ from hundreds of noisy
screens, tolerating a constant error rate $\eta$ instead of
requiring every screen exact and a saturated basis. If it worked,
saturation and the last orbit gap would both be bypassed: noise
tolerance substitutes for the missing exact certificate.

## Cheap test (run, python3, seconds)

The obstruction is information-theoretic and exact. Let
$v \ne 0$ span the missing direction (the ambiguity
$s \leftrightarrow s \oplus v$ left by gap 1). Every screen row we
can currently compute is a functional already determined by the
known data, i.e. $\langle a_p, v\rangle = 0$; a row with
$\langle a_p, v\rangle = 1$ *is* a separating certificate, which
is exactly what gap 1 says we do not have. For any such row set
$A$ and any noise rate $\eta$ and any number of samples $m$:

$$b = As \oplus e = A(s \oplus v) \oplus e,$$

so the LPN sample distribution under secret $s$ is *identical* to
that under $s \oplus v$. No estimator — BKW, FWHT, ML, Bayesian —
can beat prior odds; posterior odds equal prior odds exactly.
Noise tolerance buys robustness to errors in equations one has;
it cannot manufacture the one equation one lacks.

Simulation confirming the algebra ($n=6$, the C19 dimension,
$m=200$ samples, $\eta = 0.1$, 200 trials; deficient case rows
constrained $\langle a, v\rangle = 0$, control rows unconstrained):

| case | max $\lvert\Delta\log\text{lik}(s \text{ vs } s\oplus v)\rvert$ | outcome |
|---|---|---|
| gap-1 (rows $\perp v$) | $0.0$ | exact tie, 200/200 trials |
| full-rank control | $221.9$ | true secret favoured, 200/200 |

Two further mismatches, either alone fatal to the steelman as
stated: (1) actual prime screens are noiseless and deterministic
($\eta = 0$, $a_p$ structured, not uniform random), so LPN's
hardness/sample model does not apply — with $\eta = 0$ and
separating rows present, plain linear algebra already recovers
$s$, and LPN adds nothing; (2) at $n \le 11$ the ML search space
is $\le 2048$, so the computational machinery (BKW etc.) is
irrelevant — the bottleneck was never computation over candidates,
it is the absence of a separating row / actual divisor.

## Verdict

**KILLED.** LPN/BKW cannot close a codimension-1 span gap: under
gap 1 the noisy-parity distributions for the two candidate secrets
coincide exactly ($\Delta\log$-likelihood $= 0$ in theory and in
simulation), and the only fix — a screen row with
$\langle a, v\rangle = 1$ — is precisely the missing separating
certificate the orbit-divisor programme is already seeking, at
which point noiseless linear algebra, not LPN, is the right tool.
No live residue: do not queue LPN solvers, BKW variants, or
noisy-screen re-encodings for t17/t18/C19.

## Friction footer

- First candidate title (Frobenius-twisted orbit divisor via
  norm-residue/Hilbert pairing at an inert prime) was written to
  the file first per brief, then killed on distinctness check:
  Hilbert-symbol/reciprocity mechanisms already occupy
  theories t01/t02/t07 and moonshot56's class-field lane. Pivoted
  to LPN after grep showed zero hits; title above is the final one.
- Friction: at moonshot 142 the exotic-mechanism space is heavily
  mined; the distinctness grep (titles + keyword over theories/
  theories2) is now the expensive step, not the test. Rule kept:
  grep the mechanism keyword *before* committing to a title when
  the brief allows; here the write-first brief forced one pivot.
