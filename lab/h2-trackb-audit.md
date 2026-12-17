# H2 Track B audit (2026-12-17)

Jay notation: R_{2t}(a) = b^2+b+1, a small, b large, t >= 2.
Claims from Jay's Gemini lab round, checked against quad_ideal_bridge.lean
and hensel_split_full.lean exports (both kernel-checked in H1 assemblies).

## Verified on paper
- Quad equation: (a-1)(2b+1)^2 + (3a+1) = 4 a^{2t}. Same shape as H1
  with exponent 2t replacing 2k+1.
- N(gammaElt a b) = (a-1) a^{2t}, gammaElt.y = 1. Proof identical to
  norm_gammaElt (hensel L435) via four_mul_norm + trace_gammaElt + disc_eq.
- Parity kill, a = 1 mod 3 kill, a = 2 mod 3 => t odd, a = 8 mod 9 kill:
  all sound. Mod-3 kills need a prime factor p = 2 mod 3 of a^t+1
  (exists since a^t+1 = 2 mod 3) and p ∤ b^2+b+1 (order of b mod p is 3,
  so 3 | p-1). Formalized in h2_free_aligned.lean.
- Square (a-1) kill: sound, includes a = 2. Formalized.
- Survivors in [2,60] after parity + mod-3 + a+1 factor filter:
  a = 0 mod 6 plus {2,20,38,56}. Checked by hand: a = 2 mod 6 list
  2,8,14,20,26,32,38,44,50,56; a+1 = 3,9,15,21,27,33,39,45,51,57;
  9 | a+1 kills 8,26,44 (9 ∤ b^2+b+1); prime factor 5,11,13,17 = 2 mod 3
  in a+1 kills 14,32,38? (39=3*13, 13=1 mod 3, survives), 50.
  Survivors {2,20,38,56} correct. NOTE: 3 ∤ t claim (LTE) not formalized.
- Aligned collapse: SOUND and cleaner than H1. If a^{2t} | phi_C(gamma)
  then P = gamma * alphaElt^t has both phi_C, phi_conj divisible by a^{2t}
  (alphaElt side via dvd_phi_conj_alphaElt_of_sq + dvd_phi_pow_of_dvd),
  so P = a^{2t} eta, N(eta) = a-1, four_mul_norm + disc_eq force eta.y = 0
  (4(a-1) < (a-1)(3a+1) for a >= 3), so a-1 is a square: dead by square
  kill. No gamma1 factor needed. Formalized: aligned_sq_of_dvd_phi,
  aligned_impossible_pos/neg, prime_power_impossible_h2 (a = p^e >= 3
  dead; a = 2 dead by square kill). So ALL prime powers dead, no
  Ramanujan-Nagell, no qadic, no small_bases.
- Rule A/B logic GIVEN [A]^{4t} = [R_{a-1}] and ord(R) = 2:
  then ord(A) | 8t, ord(A) ∤ 4t, so 8 | ord(A) is necessary (Rule A),
  and ord(A) = 8m forces t = m(2l+1) (Rule B shape). Algebra verified.

## NOT verified / not in exports
- Class forcing [A]^{4t} = [R_{a-1}] itself: no such export. H1 machinery
  (exists_rho_of_split, order_dvd_of_nonprincipal, ruleA_kill_*) is stated
  for norm exponent 2k+1 with gamma1 factor; H2 analogue must be built.
  Eta norm count (a-1)A^{4t} checks arithmetically, but coordinatewise
  divisibility by B^{2t} and ideal membership in R * A^{4t} are unproved.
- R_{a-1} = modIdeal a (a-1) (a/2) exact order 2: polyA a (a/2) = a(a-1)
  for even a (checks), non-principality would follow from norm a-1 +
  square kill, but R^2 principal and the identification are unproved.
- Audit table a <= 60 (orders, Rule B gcd >= 72731, pronic survivors):
  no certificates in repo; orders not recomputed here. Pronic list
  6,12,20,30,42,56 = k(k+1), k=2..7, arithmetic checks; claim that these
  are ALL gcd=1 survivors is unverified.
- Psi.y = +-1, Phi.y = +-(2k+1) for pronic: unverified; t=1 trivial
  solution observation is correct (R_2(k(k+1)) = k^2+k+1).

## Track A obstruction
Branch point argument is correct as stated: H2 ratio ~ sqrt(a-1),
z^{-1/2} sqrt(1-z), no uniform Pade in 1/a; fixed even length degree
2t-1 odd, no Runge squeeze; t=2 elliptic (but killed elementarily by
coprime cubes, h2_r2_h1.lean). Large-a closure is the open wall.
