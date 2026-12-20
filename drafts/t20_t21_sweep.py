import math
for t,bound in [(20,1800000),(21,13000)]:
    hits=[]
    for y in range(12,bound+1,12):
        R=(y**(2*t)-1)//(y-1); D=4*R-3; s=math.isqrt(D)
        if s*s==D: hits.append(y)
    print(f"RESULT t={t} bound={bound} candidates={bound//12} hits={hits}")
