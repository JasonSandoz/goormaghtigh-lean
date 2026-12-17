# BS-leaf reduction spec audit (2026-12-16, unchecked, 0 checks spent)

File: submission/Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R3.lean
394 lines, 0 double-quotes, 0 sorry/native_decide. Desk number R3 assumed
(R1=Le-split, R2=Runge); desk assigns on reduce. NOT checked: File 2
submit had full CPU per Jay order.

## Spec compliance (Jay)
- H1 leaf = BS 2001 Thm 1 family-H conclusion, c=lambda^2 in {1,2,4}
  for lambda in {1,sqrt2,2}; c=4 if p=2; D2 odd if c in {2,4};
  coprime D1 D2; p not dividing D1, D2; H params s,r>=1,
  D1 s^2+D2=c p^r, 3D1 s^2-D2=-c (our sign in all cases).
- Conclusion Y=r or Y=3r (Tijdeman family N=2), exception tuple
  (c,D1,D2,p)=(4,7,25,2) separated explicitly, Y=3 or 9.
- H2 leaf = composite residue (y not prime power), no solutions.
- Main: equation (E) proved; prime-power y=p^e normalized by y mod 4:
  even: D1=y-1,D2=3y+1,c=4,gcd|4 both odd => coprime (gcd(y-1,3y+1)
  in {1,2,4} generally, =1 here since both odd);
  y=4t+1: D1=t,D2=3t+1,c=1,gcd=1;
  y=4t+3: D1=2t+1,D2=6t+5,c=2,gcd|2 both odd => coprime.
  s=1,r=e; exponent e*n; e*n=e/3e => n=1/3 contra n>=5;
  exception y=8 handled: e=1 => y=2 contra, else e*n>=10>9.
  M in {1,3} solutions are exactly Y=r,3r. No hidden gap claimed:
  leaf is labelled unproved, BHV-dependent.

## Known unchecked risks (first check)
- coprime_of_odd_dvd_four interval_cases/simp_all/omega tail.
- Nat.Coprime.eq_one_of_dvd name; dvd_pow_self signature;
  hp.odd_of_ne_two; Odd.pow.
- omega on dvd witnesses with products (gcd/p-divisibility steps),
  omega proving hH/hsol-adjacent arithmetic with p^e terms.
- nlinarith deriving normalized equations from (E) in odd cases
  (linear in fact; linarith may suffice).
- heq cast to BSLeaf.repunit (defeq assumed, File 2 precedent rfl).
- Duplicated even case (mod 4 = 0 and 2): merge if check budget
  allows refactor; 394 lines vs 150-300 estimate for this reason.
