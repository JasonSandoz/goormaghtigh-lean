# Bugeaud–Shorey family-H paper gate (2026-12-16, 0 Lean checks)

Notation Jay: R_M(a)=R_N(b), a smaller base. H1: N=3, M odd.
Equation (E): (a-1)u^2+(3a+1)=4a^M, u=2b+1 (from corrected Pell identity).

## Exact BS statement (restatements, paper itself paywalled)
BS, J. Reine Angew. Math. 539 (2001) 55-74, Thm 1, as restated in
Ito, Glasgow Math J 53 (2011); Hoque arXiv:2005.12512 Thm A;
Kim, Mathematics 10 (2022) 2488:
D1,D2 coprime positive, p prime, gcd(D1D2,p)=1, lambda in {1,sqrt2,2}
(lambda=2 if p=2; D2 odd if lambda in {sqrt2,2} in Kim version):
D1x^2+D2=lambda^2 p^y has at most one positive solution except
(lambda,D1,D2,p) in E={(2,13,3,2),(sqrt2,7,11,3),(1,2,1,3),(2,7,1,2),
(sqrt2,1,1,5),(sqrt2,1,1,13),(2,1,3,7)} or (D1,D2,p) in F∪G∪H_lambda.
H_lambda: D1,D2,p mutually coprime, p odd prime (odd dropped if
lambda=2), exist r,s>=1: D1s^2+D2=lambda^2 p^r, 3D1s^2-D2=±lambda^2.
Corrections in later literature: E omits (2,7,25,2), solutions
(1,3),(17,9) (Hoque Remark 2.1); BS erroneously treated 2x^2+1=3^n
as two solutions, actually three (1,1),(2,2),(11,5) (Yamada 2019).
Family conclusion: Tijdeman, Highlights of Shorey: in the three
infinite families N(lambda,D1,D2,p)=2 exactly; outside, N<=1 except
finite exceptions. Saradha–Srinivasan: H solutions {(s,r),
((3D1s^2∓... )3s,3r)}-type, exactly the two.

## Prime-power a=p^e: PASS conditional on BS
All parities fit H with s=1, r=e, sign -lambda^2:
- a=2^e: (a-1)u^2+(3a+1)=4*2^{eM}, lambda=2, D1,D2 odd, gcd=1.
- a=p^e odd, a=3 mod4: ((a-1)/2)u^2+(3a+1)/2=2p^{eM}, lambda=sqrt2,
  D1,D2 odd, D2-3D1=2 => gcd1, p∤D1D2.
- a=p^e odd, a=1 mod4: ((a-1)/4)u^2+(3a+1)/4=p^{eM}, lambda=1,
  D2-3D1=1 => gcd1, p∤D1D2.
Known solutions M=1 (u=1), M=3 (u=2a+1) are the two H solutions
(y=e,3e). Hence no M>=5, in particular H1 leaf M odd>=15 dead for
prime-power a, conditional on BS (BHV-dependent, unproved in Lean).
Exception audit: no parametric tuple in E. Corrected exception
(2,7,25,2) IS a=8 (D1=7,D2=25): solutions y=3,9 => M=1,3 only,
still dead. 2x^2+1=3^n is not our family. a=3: u^2+5=2*3^M,
a=5: u^2+4=5^M, neither in E.

## Composite a: FAIL / gap remains
- Odd composite: D1u^2+D2=lambda^2 a^M, k=a composite.
  Saradha–Srinivasan: solutions in at most 2^{omega(k)-1} classes;
  per class at most one except G/H/I two in one class. That gives
  total <= 2^{omega-1}+1, NOT <=2^{omega-1}. Yamada: BS determined
  instances with >2^{omega(a)-1} solutions for D1x^2+D2=2^m a^n.
  So odd omega=2 is NOT shown dead by sources read; Outside's
  bound claim unverified/likely misstated. Class of M=1,3 unknown.
- Even composite omega>=2: does not fit (2-adic exponent 2+eM,
  k-version needs k odd). Real gap.
- BS Pacific J Math 207 (2002): effective bound under
  gcd(m-1,n-1) conditions (Bennett–Garbuz–Marten Thm 5 restatement),
  no omega>=2 H1 closure found.

## Residue + cost
Conditional on BS: prime-power a dead. With BGK a<=100: residual
64 composite bases in [3,100] (98-34 prime powers); a<=39: 19.
Even composite + odd composite all remain; Le gate replaced only
for prime powers. Formalizing BS/BHV: research project, not
feasible; usable only as labelled unproved leaf (Le-split style),
better provenance, same desk value likely. Reduction file stating
BS leaf + Pell/E derivation: ~150-300 lines, 1-3 checks (estimate).
Verdict: gate PASS for prime-power repackaging, FAIL as full
Le replacement. Do not claim odd omega=2 dead.
