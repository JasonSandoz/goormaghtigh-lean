# swarm119 moonshot134 (swarm117 series) — Communication complexity / fooling-set lower bounds for the prime-screen certificate

Status: **KILLED as a missing-generator producer / proof route** (cheap exact
test below). Communication complexity proves lower bounds — that no protocol
beats sending the candidate outright — which is the opposite direction from
producing the missing span vector. At most it restates a counting floor we
already have. No Lean/GHA/git used.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–133 (titles + keyword grep
2026-12-21; "communication complexity" occurs only as a searched keyword in
moonshot74, never as a mechanism; 132/133 are title stubs, checked too).
Nearest neighbours, all different mechanisms: moonshot55 sumcheck/SNARK
(interactive *proof* succinctness — a prover convincing a verifier, where
randomness/soundness error buys compression; here deterministic two-party
communication with zero error), moonshot54 Kolmogorov/MDL (single-party
description length, no input split), moonshot61 Delsarte LP (code distance
bound), moonshot67 polar codes / 39 Reed–Solomon (error correction),
moonshot75 streaming sketches / 29 compressed sensing / 122 matrix completion
(approximate or structured recovery), moonshot33 A* / 73 D-optimal placement
(search/sensor heuristics). None is Yao's two-party model: Alice holds x,
Bob holds y, both compute f(x,y) exchanging bits; fooling sets and the rank
bound lower-bound the deterministic communication D(f).

## The moonshot as posed

Split the H2 screen problem across two parties: Alice holds a Mumford-box
candidate / Selmer-kernel vector x ∈ F₂ⁿ, Bob holds a prime screen (a linear
functional φ_y, screens here really are F₂-linear — the Selmer matrices), and
they must compute the screen outcome φ_y(x) = ⟨x,y⟩, or test x against a
target survivor pattern (equality EQₙ). Hope: a clever interactive protocol
— adaptively chosen screens, compressed messages — identifies the survivor /
missing generator (span-gap-1 slices t12 6/7, t17 4/5, t18 10/11, C19 5/6)
with materially fewer screen evaluations than enumerating the box, i.e.
communication savings convert into search savings.

## Cheap test (run, ~seconds, pure Python, exact)

1. **Fooling set for EQₙ is maximal.** S = {(a,a) : a ∈ {0,1}ⁿ} is a fooling
   set (diagonal value 1, every cross pair (a,c), a≠c, has EQ=0), verified
   exhaustively n=1..8: |S| = 2ⁿ, so D(EQₙ) ≥ n. Upper bound is n (Alice
   sends x). Hence D(EQₙ) = n exactly: **zero** saving over sending the
   candidate in full, no interactive protocol does better.
2. **Rank bound for linear screens.** The sign matrix of IPₙ(x,y)=⟨x,y⟩ mod 2
   is the Hadamard matrix, rank exactly 2ⁿ over ℝ (Gaussian elimination,
   n=1..7: rank 2,4,…,128). So D(IPₙ) ≥ log₂(rank) = n, again matching the
   trivial send-x protocol up to the final output bit. F₂-linear prime
   screens are information-theoretically incompressible in this model: n
   candidate bits require n communicated bits, adaptivity included (the
   bounds cover all deterministic interactive protocols).
3. **Model mismatch (structural).** There are not two parties. The verifier
   holds both the candidate and every screen; nothing is communicated, so a
   communication lower bound constrains a cost nobody pays, and — being a
   lower bound — it cannot manufacture the missing primal vector. Worse,
   evaluating φ_y(x) presupposes a candidate x already in hand: the actual
   H2 difficulty is *finding* x in the box / in V∖W, which the protocol model
   assumes away by giving x to Alice for free.
4. **Gap-1 toy confirms the direction.** k=5 shape (t17: kerDim 5, span 4):
   W a hyperplane in F₂⁵, missing coset has 16 vectors, annihilator W^⊥ has
   exactly one nonzero functional, and it is the unique φ with φ(v)=1 on the
   whole missing coset (enumerated). So the dual certificate is already
   determined by the known span; what is missing is a primal representative,
   and pinning one of 16 coset vectors needs 4 further bits *about that
   vector* — bits only a produced candidate supplies. Communication
   complexity quantifies that floor; it does not cross it.

## Verdict

KILLED. D(EQₙ)=D(IPₙ)=n (up to one bit) means the two-party abstraction has
no slack to exploit, and its theorems point the wrong way: impossibility of
shortcut protocols, not construction of a generator, span vector, or δ_class
payment. The only salvage — a sanity floor that identifying one survivor
among N box cells needs ≥ log₂N binary screen outcomes — is plain counting /
rank, already implicit in the existing screen matrices, and needs no new
lane. Do not staff. closes=0, no change to % unconditional / % LTS.

## Friction footer

- Friction: first title claimed (auxiliary-prime Frobenius/Chebotarev sieve)
  collided with moonshot132, which is currently a title-only stub — retitled
  to this mechanism before filling. Also, the naive diagonal fooling set for
  IPₙ is *not* a fooling set (diagonal values non-uniform; exhaustive check
  failed for n≥3 on the odd-weight variant too) — caught only because the
  test verified the fooling condition instead of asserting it; EQₙ fooling
  set + IPₙ rank bound are the correct exact statements used above.
- Rule (smallest fix): novelty check must include title-only stubs (132/133)
  as claimed territory, and any named combinatorial certificate (fooling set,
  rectangle, rank) must be machine-verified on small n before it is quoted.
  Applied here; keep for future moonshots.
- No Lean/GHA/git touched, per brief. Test was local Python, seconds.
