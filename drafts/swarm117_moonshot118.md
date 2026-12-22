# swarm119 moonshot118 (swarm117 series) — Fully homomorphic encryption (BFV/BGV SIMD packing) / secure multiparty computation for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `drafts/swarm117_moonshot{1..117}.md`, `drafts/theories/`
and `drafts/theories2/` (B1–B50 lineage) for
`homomorphic encryption|fully homomorphic|garbled circuit|secure
multiparty|BFV|BGV|CKKS|oblivious transfer`: **no hits**
(grep exit 1). Nearest neighbours are different machinery:
moonshot55 (sumcheck/SNARK — succinct *proof* that a computation
was done, plaintext prover), moonshot7 (CDCL/SMT bit-blasting —
plaintext circuit solving), moonshot13/14 (quantum search/class
group), moonshot94 (QEC decoding). Cryptographic *oblivious
evaluation* of the Mumford predicate — computing on encrypted
candidates — is untouched. Caveat: 115 and 117 were still
title-less WIP placeholders at check time (see friction footer),
so distinctness against those two rests on the grep above, not
their (absent) titles.

## The idea

The live obstruction is the last orbit-span gap of 1 on hard
slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7): one more
independent generator/divisor is owed, searched for in a
Mumford-coefficient box (C19: `N = 2,110,524,416 ≈ 2^31`
candidates, per moonshot45), with saturation/Coleman fusion
still owed. Moonshot: evaluate the Mumford predicate
(`u` monic, `deg v < deg u`, `u | f_t − v²`, plus span/screen
conditions) under **BFV/BGV fully homomorphic encryption with
SIMD batching**: pack `S = 2^14` candidates into the slots of
one ciphertext, run the predicate as an arithmetic circuit
homomorphically, decrypt only the survivor mask. Hope: packing
amortises `S` candidates into one ring operation, rotations
(Galois automorphisms) give free cross-candidate reductions,
and the encrypted evaluation somehow sidesteps the plaintext
sieve's per-candidate cost. MPC variant: split the box across
parties with garbled circuits / secret sharing and reconstruct
only survivors.

## Cheap test (arithmetic, run this lane, python3)

Grant the moonshot every advantage: `S = 2^14 = 16384` slots,
predicate circuit only `D = 100` ciphertext multiplications
(the real divisibility/resultant circuit over degree-`w`
polynomials, with coefficient growth, is far deeper and needs
modulus switching / bootstrapping), and 1 ms per ciphertext
multiplication (optimistic for ring dimension `n = 2S = 32768`).

```
N=2110524416 (C19 box)
S=16384 batches=128817 D=100 ct-mults=1.288e+07 @1ms=3.58h @10ms=35.8h
S=32768 batches=64409  D=100 ct-mults=6.441e+06 @1ms=1.79h @10ms=17.9h
S=16384 batches=128817 D=500 ct-mults=6.441e+07 @1ms=17.89h @10ms=178.9h
n=32768 NTT coeff-ops per ct-mult ~1.475e+06 vs slots 16384: ratio 90x
  RNS limbs L=5:  overhead ~450x  vs SIMD plaintext same circuit
  RNS limbs L=10: overhead ~900x  vs SIMD plaintext same circuit
  RNS limbs L=20: overhead ~1800x vs SIMD plaintext same circuit
survival 1e-06: wasted fraction under oblivious evaluation 0.999999
```

Three independent kills, in increasing strength:

1. **Packing gain cancels.** A ciphertext multiplication is
   NTTs on polynomials of degree `n = 2S`: `~3·n·log2 n ≈
   1.475e6` coefficient ops to advance `S = 16384` slots —
   a `~90×` overhead per packed multiplication versus SIMD
   plaintext evaluation of the *same circuit*, before RNS
   limbs (`L = 5–20` for the modulus chain a depth-`D` circuit
   needs: `450–1800×`), key-switching for rotations, and
   bootstrapping. FHE does not amortise the box; it re-encodes
   it at a 2–3 order-of-magnitude surcharge. The hours above
   are therefore strictly worse than running the identical
   circuit unencrypted, which itself is worse than the staged
   sieve.
2. **Obliviousness forbids the sieve's whole advantage.** The
   plaintext search is staged with early exit: cheap prime
   screens kill almost every candidate (survival `α ~ 10⁻⁶`
   and falling, per sibling lanes), so expensive checks run
   only on survivors, and screen choice adapts to outcomes.
   Encrypted evaluation is data-oblivious by design: no
   branching on encrypted intermediates, no early exit, no
   adaptive prime choice. Every one of the `2.11e9` candidates
   pays the full worst-case circuit depth `D` — a wasted
   fraction `1 − α ≈ 0.999999` of the work relative to staged
   plaintext. MPC/garbled circuits have the same defect plus
   per-gate communication. The property FHE sells (hiding
   intermediates) is exactly the property the search cannot
   afford, and there is no adversary here to hide from: the
   box, curve, and screens are all public.
3. **No certificate gain.** Decryption returns predicate bits
   for candidates we already own in plaintext. A survivor
   still needs the same plaintext witness extraction, exact
   verification, span/saturation discharge, and Lean
   formalisation as today — plus, if the encrypted run itself
   were to be trusted, a formalised FHE correctness/noise-bound
   proof, which is a research project dwarfing the leaf.
   Nothing pays δ_class or discharges saturation.

## Verdict: KILLED

FHE/MPC is a computation-preserving encoding with a
`450–1800×` per-operation surcharge and a ban on the early-exit
staging that makes the plaintext sieve viable; it produces no
new generator, no span vector, and no Lean-consumable
certificate. Do not revisit: there is no privacy requirement
in H2, and even if there were, the cost comparison above is
against the *same circuit in plaintext*, so no parameter
improvement short of breaking the NTT lower bound revives it.

## Friction footer

- Friction: moonshots 115 and 117 were title-less WIP
  placeholders during the distinctness check (116's title also
  changed mid-check, tropical Jacobian → Szemerédi regularity),
  so parallel lanes cannot verify distinctness from titles
  alone; had to grep bodies of 1–117 + theories/theories2.
- Smallest fixing rule: placeholder-first lanes must put their
  working title in the placeholder immediately (same rule
  moonshot114 proposed; still not followed by 115/117 — worth
  putting in the swarm brief template itself, not just footers).
- No Lean/GHA/git run, per brief; test was pure python3
  arithmetic, box size `N` reused from moonshot45.
