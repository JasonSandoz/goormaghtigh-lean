# swarm117 lane118 moonshot55 — Sumcheck / interactive-proof (SNARK-style) succinct certificate for exhaustive Mumford-box kills

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
(for H2 closure / Lean / LTS; live only as external audit confidence,
which is not quotable). No Lean/GHA/git; this note is the only write.

## Distinctness

Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117
moonshots 1–51,57 present in `drafts/` (square sieve, GA, Bombieri–Pila,
Vieta, Wagner, affine sieve, CDCL, Coppersmith, NFS, Mason–Stothers,
percolation, Gröbner/XL, quantum ×2, homotopy, model theory, tensor
network, ML, SOS/Lasserre, Belyi, digit DP, BDD, dynamics, belief
propagation, TMF, Khovanskii, ISD ×2, Boolean Fourier, compressed
sensing, LLL, CAD, A*, MCTS, TDA, e-graphs, theta/Kummer, RS list
decoding ×2, optimal transport, QUBO, lattice sieving, slice rank,
parallel tempering, Okounkov/SAGBI, branch-and-cut, decoupling/
Vinogradov, graph cuts, Freiman–Ruzsa). Grep
`sumcheck|snark|interactive proof|fiat.shamir|roots.of.unity filter`
over `drafts/` + top-level `*.md` = 0 hits. This is not a search
method at all: it attacks the *certification* cost of exhaustive
box kills (billions of candidates Lean cannot replay), which none
of the above addresses.

## Idea

Target statement, e.g. the priced-but-unexecuted C19 deg17 w7
`|3|`-present box (2,110,524,416 candidates, span 5/6, raising iff
c5+c6=1; `drafts/swarm116_moonshot_ledger.md`): no monic Mumford
`u` in the box is raising with `E(u)=0`, where `E` is the
simple-bad-root screen over primes 5..101 (moonshot45's energy;
exact hits have `E=0`, so this kill is sound). Arithmetize the
indicator `P(c)=[raising]·∏_{bad (p,r)}(1-[p|u(r)]·[p∤u'(r)])`
over a prime field `F_Q`, `Q ≡ 1 mod lcm(1..101)`, using the
roots-of-unity filter `[p|S] = (1/p)Σ_{j<p} ζ_p^{jS}` with
`S=Σ c_i r^i` linear in the coefficients, interpolating
`c ↦ a^c` on `c∈{-3..3}` by a degree-≤6 univariate. Then
`Σ_{c∈box} P(c)=0 ⟺` box kill, and a sumcheck protocol certifies
the sum with a transcript of `n=17` univariate polynomials, a
verifier doing `O(nd)` field ops plus one evaluation of `P` at a
random point — succinct where Lean replay of 2.1e9 candidates
is not. Hope: import the transcript as a Lean-checkable
certificate, unlocking arbitrarily large exhaustive boxes for
LTS at poly verifier cost.

## Cheap test (run this lane, exact counts)

Bad pairs `(p,r)`, `p∈[5,101]`, `f_t(r)` a nonzero non-residue
mod `p`, `f_t = 1+4(y+…+y^{2t−1})`, counted exactly:

```
t17: 531 bad pairs   t18: 479   t19/C19: 527
lcm(1..101): 143 bits, log10 = 42.85   (so Q ≳ 10^43, ~146+ bits)
C19 deg17: n=17 vars, domain size 7, box 2,110,524,416 (log2=30.97)
deg P per variable ≤ 527 pairs × 2 indicators × 6 = 6,324
transcript: 17 × 6,325 ≈ 107,525 field elts ≈ 2.7 MB @25 B
verifier final evaluation ≈ 527×101×17×6×2 ≈ 1.09e7 field ops
soundness error ≤ nd/Q ≈ 10^-38.1   (excellent — as probability)
```

So the arithmetization is real and the numbers are genuinely
succinct: ~2.7 MB transcript, ~1e7 verifier ops, vs 2.1e9
candidates. That is exactly why the kill below is structural,
not numerical.

## Why killed

1. **Interactive soundness is not a Lean proof.** Sumcheck's
   guarantee is: *if* the sum is nonzero, a random-challenge
   transcript accepts with probability ≤ `nd/Q ≈ 10^-38`. A
   single accepting transcript, checked in Lean, therefore does
   not logically imply the sum is 0 — it is consistent with the
   prover having guessed the challenges. Lean/LTS needs a
   kernel-checked implication under standard axioms; a
   probabilistic meta-theorem about transcripts is not one.
   Fiat–Shamir (hash-derived challenges) only moves the gap:
   formalizing it needs a random-oracle axiom. SNARK/STARK
   variants add pairing/hash cryptographic assumptions (and
   Groth16 a trusted setup) — all outside standard-axiom LTS
   rules, same category as GRH labelling but worse (not even a
   named mathematical hypothesis).
2. **Derandomizing destroys succinctness.** Making challenges
   formal variables turns the transcript into multivariate
   polynomials of degree ≤6,324 in each of up to 17 variables;
   enumerating a challenge set `H` with `|H| > nd ≈ 107,525`
   (needed for Schwartz–Zippel to force a rejecting tuple)
   means checking `|H|^17 ≈ 10^85` transcripts. There is no
   known deterministic poly-size certificate here — that is
   precisely the content of interactive proofs being stronger
   than NP-style certificates for this statement.
3. **Prover cost exceeds the search it certifies.** Honest
   transcript generation sums `P` (527 factors) over all
   2.1e9 box points, strictly more work than the original
   bad-root screen over the same box. Sumcheck saves only the
   verifier, and (1) shows Lean cannot spend that saving. It
   also finds no generator: it certifies kills, it does not
   produce the missing span vector, saturation, Coleman, or
   delta_class.

Residual value: an external, non-Lean audit artefact ("box kill
verified with soundness 10^-38") — confidence, not evidence;
must never be quoted as a closure, span raise, or LTS input.
Do not staff further; if certification cost ever becomes the
binding constraint, the live direction is deterministic
certificates (cell decomposition / proof-producing screens),
not interactive proofs.

## Friction footer

- Friction: moonshots 46–54/57 were landing concurrently; had to
  re-list `drafts/swarm117_moonshot*.md` twice to avoid colliding
  with in-flight lanes (47/48/52–54 absent at write time — a
  same-topic collision there cannot be ruled out from disk).
- Friction: STATUS.md span figures lag the ledger (C19 4/6→5/6
  in different sections); used `swarm116_moonshot_ledger.md`
  (5/6, c5+c6=1) as authoritative, per memory guidance.
- No Lean/GHA/git touched; one small exact python count only.
