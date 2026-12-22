# swarm119 moonshot172 (swarm117 series) — VC-dimension / Sauer–Shelah shattering + ε-nets (Haussler–Welzl) for the missing generator

Status: **KILLED (cheap, exact toy + three obstructions).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair /
divisor class outside the known span, or a certificate none exists
(saturation). Pitch: view the prime screens / Coleman disks / parity checks
as a set family ℱ over the Mumford box (bad set of each screen, or dually
each candidate as the set of screens it fails). If ℱ has small
VC-dimension d — as semialgebraic families do, by Warren / Goldberg–Jerrum
bounds O(k log deg) — then Sauer–Shelah caps the number of distinct screen
patterns on n screens at Σ_{i≤d} C(n,i) ≪ 2ⁿ, ε-nets of size
O((d/ε) log(1/ε)) hit every large bad set, and uniform convergence says a
small sample of screens/candidates certifies the whole box. Hope: a tiny
hitting set / sample either exhibits the missing coset or certifies
saturation, replacing enumeration.

Distinct from prior lanes: hypergraph containers (89 — counting independent
sets, not shattering), property testing (127 — query access with ε-far
promise, no VC/ε-net), Shearer/Loomis–Whitney (152 — entropy projections),
communication complexity (134), circuit complexity (161), Delsarte LP (61),
compressed sensing (91), conformal prediction (164), and B1–B50 (none is
statistical learning theory). VC/Sauer/ε-nets themselves are new here
(grepped `vapnik|shattering|sauer|epsilon-net|rademacher|haussler`: no hits).

## Cheap test (exact, run this lane, <1s Python)

1. **The arithmetic family has infinite VC-dimension (the clean kill).**
   Take the dual family exactly as divisibility screens present it:
   universe X = {p₁,…,pₙ} (primes), ℱ = { {pᵢ : pᵢ | a} : a ∈ ℤ }.
   Every subset S ⊆ X is realised, by a = ∏_{pᵢ∈S} pᵢ (a = 1 for S = ∅).
   So ℱ shatters X for every n: VC(ℱ) = ∞. Mod-p divisibility is periodic
   with p unbounded, not a fixed-degree semialgebraic family in the Mumford
   coefficients, so Warren-type bounds do not apply. Any finite VC bound
   would have to come from restricting a to actual Mumford norms — i.e.
   from the unknown arithmetic of the box itself, which is what we wanted
   the bound to replace. Circular.
2. **Identical pattern where separation is needed.** The screens defining
   the Selmer kernel vanish on the whole kernel by definition: known-span
   elements and the missing generator (if it exists) both have the all-zero
   pattern on every defining screen. So {known, missing} is *not* shattered
   by ℱ — the separating pattern is absent exactly where we need it.
   Sauer–Shelah is an upper bound on pattern count; it never asserts a
   pattern is realised or an element exists. Saturation is an existence
   statement in the kernel quotient, not a pattern-count statement. A
   screen that does separate (Coleman/parity) is new mathematics supplied
   from outside; VC theory neither constructs it nor certifies it.
3. **ε scale is wrong by the whole box.** One missing coset has measure
   1/N in a box of size N. An ε-approximation / ε-net with ε ≫ 1/N is
   compatible with both 0 and 1 survivors, so it cannot certify saturation;
   ε < 1/N makes the net bound explode: even with unit constant,
   (d/ε) ln(1/ε) at N = 10⁶, d = 5 (t17 kerDim) is ≈ 6.9×10⁷, ~69× the
   box. Exact sampling version: distinguishing 0 vs exactly 1 survivor in
   N = 10⁶ needs m ≥ 990,000 draws without replacement for miss
   probability ≤ 0.01 (1 − m/N ≤ 0.01), or m ≥ 4,605,168 with replacement
   ((1−1/N)ᵐ ≤ 0.01) — enumeration or worse, regardless of d. Dilemma
   form: an ε-net only guarantees hitting family sets of measure > ε; to
   guarantee hitting {missing} some screen set must already isolate it at
   measure < 1/N scale, which is the sieve having already solved the
   problem. If no screen isolates it, the net need not contain it.
4. **Even granting small d, the bound is not a certificate.** Sauer numbers
   (exact): n = 20, d = 3 → ΣC(20,i) = 1,351 vs 2²⁰ = 1,048,576 (looks
   great, proves nothing about existence); n = 100, d = 5 → 79,375,496
   patterns; n = 1000, d = 11 (t18 kerDim) → ≈ 2.40×10²⁵ patterns. At
   realistic screen counts the cap is astronomically larger than the
   gap-1 quotient (dimension 1) it would need to resolve.

## Verdict

**KILLED.** Three independent obstructions, any one fatal: (i) the
divisibility family shatters arbitrarily large prime sets, so VC = ∞ and
no semialgebraic bound applies — a finite bound presupposes the box
arithmetic we lack; (ii) known and missing share the all-zero pattern on
defining screens, and Sauer only upper-bounds pattern counts, never
producing an element or a saturation certificate; (iii) ε-net / uniform
convergence resolution is ε ≫ 1/N, blind to a single missing coset, and
forcing ε < 1/N costs ≥ enumeration (exact numbers above). No live
sub-variant: Rademacher complexity, PAC-learning sample bounds, margin /
fat-shattering bounds, and Haussler packing/covering duals all inherit
(i)–(iii) verbatim — same ε scale, same identical pattern, same infinite
VC for the unrestricted divisibility family. Do not re-run under
"statistical learning theory / PAC / Rademacher / ε-approximation" names.

## Friction footer

- Friction: distinctness check is a title+keyword grep over 168 moonshot
  files (170 Knuth–Bendix and 171 VCG landed mid-lane and were re-checked);
  cheap (~1 min) but a VC-adjacent idea under a non-obvious title could be
  missed. Mitigation: grepped the synonyms listed above, no hits.
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
