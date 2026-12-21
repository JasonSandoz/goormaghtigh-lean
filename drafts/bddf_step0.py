#!/usr/bin/env python3
"""BDDF Step0 calibration (heuristic constants, exact discs from design table).
Model: contradiction if coeff * I(T) > log(rd)-A(T), T=log B0,
I(T)=int_0^T exp(x/2)(1-x/T)dx  [prime-ideal density e^x/x, weight x e^-x/2]
A(T)=weighted Ainf -1.5/T, A1inf=log60.8395 A2inf=log22.3816 (Jason brief)
coeff variants 1/n (conservative) and 2/n. Exact BDDF constants owed before use.
Honest B from kerDimUpper (task): t16 B=8,t17 B=7 (not kerDim-based 10/9).
"""
import math
# t, log10|dK| (design_delta_class_fix.md table), B honest
ROWS=[(9,30.64,2),(10,35.48,5),(11,40.43,4),(12,45.46,2),(13,45.71,8),
(14,55.76,5),(15,60.06,7),(16,66.34,8),(17,71.72,7),(18,77.16,4),(19,82.64,9)]
def I(T):
    # numeric Simpson
    N=2000; h=T/N; s=0.0
    for i in range(N+1):
        x=i*h; f=math.exp(x/2)*(1-x/T); s+=f*(4 if i%2 else 2) if 0<i<N else f
    return s*h/3
def solve(n,logrd,coeff):
    Ainf=(math.log(60.8395)+2*((n-1)//2)*math.log(22.3816))/n if False else None
    t=(n+1)//2; Ainf=(math.log(60.8395)+2*(t-1)*math.log(22.3816))/n
    for Ti in range(20,400):
        T=Ti/10
        if coeff*I(T) > logrd-(Ainf-1.5/T): return math.exp(T),Ainf
    return float('inf'),Ainf
def main():
    print("t n B d log10dK rd B0_coeff1n B0_coeff2n")
    feas=0
    for t,l10,B in ROWS:
        n=2*t-1; rd=10**(l10/n); logrd=math.log(rd); d=2**(B+1)
        b1,A=solve(n,logrd,1/n); b2,_=solve(n,logrd,2/n)
        feas+= b1<=2e9
        print(f"RESULT bddf_step0 t={t} n={n} B={B} d={d} log10dK={l10} rd={rd:.2f} Ainf={A:.3f} B0_1n={b1:.3g} B0_2n={b2:.3g} model=heuristic")
    print(f"RESULT bddf_step0_summary rows={len(ROWS)} feasible_1n_le2e9={feas} exact_constants_owed=1 delta_paid=0")
if __name__=="__main__": main()
