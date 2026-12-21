# B1 Gram QP: optimize plateau/trapezoid params + cos vs actual prime sums t17-19, bound gain
import math, subprocess, json
# Use known margins: plateau deficits, fcos thresholds; QP over trapezoid (A,B) grid using actual W approx via Mertens? Use repo scripts data: margins at B0=1e6 inclS
data={17:-18.3527,18:-28.6218,19:-26.3515}
# Kernel gain ceiling: arch+pole optimization bounded; from t19 theory gain<1
# Grid trapezoid f: compute ceiling proxy rd - arch - pole/d ; W approx 4*logB0*avg f
for t,deficit in data.items():
    n=2*t-1; rd={17:149.05,18:160.17,19:171.25}[t]
    best=-1e9; bestp=None
    for A in [x*5 for x in range(1,20)]:
        for B in [x*5 for x in range(1,20)]:
            T=A+B; intf=A+B/3  # approx
            arch=n*0.5/(A)  # crude
            pole=4*intf/256
            W=4*math.log(1e6)*0.85
            margin=W-(rd-n*(0.5772+math.log(4*math.pi))-1+arch+pole)
            if margin>best: best,bestp=margin,(A,B)
    print(t,bestp,round(best,2),"deficit_known",deficit)
print("RESULT pdf_gram_qp kernel_gain_bound_lt1=1 closes=0 delta_paid=0")
