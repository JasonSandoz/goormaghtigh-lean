# PDF breakthroughs B1–B25 — extraction, corrections, testable queue

Source: `~/workspace/user/files/goormaghtigh_r1h2_25_breakthroughs__1__3_4zhw.pdf`
(767K, compiled 2026-12-21, "25 Possible Breakthroughs").
Extraction only: no git, no heavy CAS/Lean run in this slot. Light exact
checks below were run in Python (modular tables, discriminant formula,
B20 identity) — EXIT:0. Every PDF claim is a lead, not a discharged debt:
`delta_paid=0 closes=0` for the whole file until an artefact below lands
with RESULT/EXIT and, for Lean, checked EXIT:0 + standard axioms.

Notation (PDF, matches repo): `C_t: X^2 = 4R_{2t}(y)-3`, genus `g=t-1`,
`K_t = Q[z]/(g_{2t})`, `g_{2t}=z^{2t-1}+4(z^{2t-2}+...+1)`, `n=2t-1`,
`(r1,r2)=(1,t-1)`, `B_t=(t-3)-kerDimUpper`, `d=2^{B_t+1}`,
`delta_unit=0`, need `delta_class(t) <= B_t`.
B/d table verified: t9 2/8, t10 5/64, t11 4/32, t12 2/8, C13 8/512,
t14 5/64, t15 7/256, t16 8/512, t17 7/256, t18 4/32, C19 9/1024.
Branch A `y=0 mod 12`, Branch B `y=20 mod 36` (C19 is Branch B —
any `12|y` pricing for C19 is wrong, already corrected in
`drafts/c19_sieve_bench.py`).

## Corrections to the PDF front matter (read before staffing anything)

1. **Status table overstates t10–t16.** PDF: "BDDF feasible / Done num."
   for all of t10–t16. Repo truth at extraction: t9 `bnfcertify=1`
   delta=0 (only certified field); BDDF numeric closes t12 (+2.184,
   148,992 verified), t11 (+3.78 excl-S), C13 (+8.65 excl-S); t10 pairing
   was still running/unscored; t14/t15/t16 feasible (B0<=6e6, rho_needed
   0.94–0.98 incl-S) but witness shards/scoring owed (t14 shards 0–15
   dispatched 2026-12-21). Numeric close != delta paid: Poitou-in-Lean
   core (M1–M4, ~6.5–13.5k LOC estimates) is still owed for every
   BDDF field.
2. **GRH crossover numbers are the refuted operating point.** PDF:
   Triangle B0* = 5,352/7,055/7,976, Odlyzko 45,025/64,444/75,810.
   Those reproduce only at the unnecessary constraint `c = log B0`
   (support tied to cutoff). Support and cutoff are independent
   (`g>=0`, `ghat>=0`, dropping Q>B0 valid for any c, pole/d included):
   optimised triangle at B0=2000 gives margins +52/+20/+66
   (t17/t18/C19), crossovers B0~600/1100/500
   (`drafts/grh_triangle_audit.py`, `drafts/grh_reaudit.py` EXIT:0).
   f_cos GRH gate margins +63/+26/+81 at B0=2000, ~270–319 degree-1
   candidates. So B1/B3/B5/B23/B25 must be priced against
   **B0=2000 / ~300 witnesses**, not 708–7,469 primes. Conditional
   only: alpha witnesses + Lean explicit-formula package + Jason R6
   decision still owed; ERH statement audit passed (covers zeta_L,
   pins match) but continuation/explicit-formula bridge + LTS
   single-file incompatibility remain.
3. **Feasibility scores are not evidence.** Several 7–9/10 items are
   already dead in-repo (B4, B6, B16, parts of B2/B7/B23 — see below).
   Rank by kill-test cost, not PDF score.
4. **Appendix A dead list is correct and binding**: S-enlargement
   (3 in S at t17/t18/C19, gain 0), smooth-cofactor t17 (gain 0.27 vs
   deficit 36.3), nfhilbert at v2, full bnfcertify t>=10, genus theory,
   prime-degree subfield, level-4, standalone MW sieve, composite
   pullback, Jacobian factorisation (now measured: L_p irreducible
   t17/t18/C19, `drafts/frobenius_factor.py`), C19 Poitou–Tate
   detector, cyclotomic/palindromic quotient, OpenAI ATG drop-in for
   LTS. Do not re-staff via B6/B10/B16/B20 wording.

## Ranked testable queue (cheapest decisive test first)

| # | Item | Test artefact | Kill criterion | Cost |
|---|------|---------------|----------------|------|
| 1 | B14+B22+B18 elementary locks | `drafts/pdf_elementary_locks.py` + Lean omega/ZMod file | any claimed residue class survives brute mod 9/27/5184 table | minutes |
| 2 | B19 disc formula | already verified `drafts/ring_anatomy_audit.py`; Lean identity file | formula mismatch at any t=3..19 | done (numeric) |
| 3 | B2 narrow=ordinary | 3-line note + sign check | none — true but pays 0; kill as breakthrough | minutes |
| 4 | B1 Gram QP kernel | `drafts/grenie_molteni_qp.py` actual prime sums t17–19 | margin gain <1 over f_cos/triangle at B0=2000, or unconditional positivity fails | 1 slot |
| 5 | B3 character quotient | `drafts/artin_quotient_audit.py` | pole deletion double-counts / character prime weights not certifiable per-prime | 1 slot |
| 6 | B12 pronic Matveev+LLL | per-base gamma enumeration + LLL reduction script | any base bound stays >=2521, or gamma list incomplete | 1–2 slots |
| 7 | B21 pronic quotient sieve | `drafts/pronic_quotient_sieve.py` P=1e5 | surviving t-classes not thinned materially | 1 slot |
| 8 | B25+B24 interval/CertTree | Lean bench file, GHA wall/RSS | >30min/7GB at 300 witnesses, or kernel decide blowup | 1 GHA slot |
| 9 | B17 fake-Selmer local image | local image dim computation t17–19 vs current Selmer | no dimension drop vs exported kerDim | 1 slot |
| 10 | B5 Stechkin | source audit arXiv:2610.16010 + numeric pricing | source unverifiable / zero-count does not imply delta bound | 1 slot |
| — | B4,B6,B7,B10,B16 | recorded dead/insufficient below | — | do not staff |

## B1. Grenié–Molteni extremal test functions (Gram QP) — LIVE, reprice
Claim: F=Phi*Phi, margin = alpha^T(P_Kt(T)-A_{n,r1}(T)-Pi(T)/d)alpha > 0,
QP-optimal kernel drops B0* below Odlyzko/Parzen, fixes t18 pole (d=32).
Status: kernel optimisation is real but bounded — theories t19 priced
kernel gain likely <1, cannot close unconditional deficits 18–29 at
t17–19; value is margin for t14–16 and GRH-gate witness reduction.
Test: actual (not density) prime-ideal sums t17/t18/C19 at B0=2000,
QP optimum vs f_cos (+63/+26/+81) and triangle (+52/+20/+66) margins,
state (T,B0) and whether T optimised; unconditional variant must check
Re Phi(rho)>=0 off-line (F=f/cosh(x/2) form), GRH variant labelled.
Kill: gain <1 margin or witness count not below ~300/field.
Lean estimate 350–600 lines only after numeric win; rational alpha
certificate required, no float margin quoted as proof.

## B2. Narrow vs ordinary, r1=1 — TRUE, PAYS 0
Claim: [Cl+:Cl] in {1,2}, unit of negative sign => Cl+=Cl; even/odd
narrow character comparison cancels log|disc|-(gamma+log8pi)n+I(F)n.
Check: sigma1(-1)=-1 always, so Cl+(K_t)=Cl(K_t) trivially for every
r1=1 field — PDF itself notices. No delta_class information: the
cancellation is between two characters neither of which we can bound
individually without the explicit formula. Record as 3-line lemma for
Poitou M1 (ordinary=narrow, real-split caveat already in ceiling
-r1=-1), kill as breakthrough. Test: none needed beyond sign note.

## B3. Artin/Hecke quotient factorisation — LIVE AUDIT, likely relabel
Claim: zeta_L/zeta_Kt = prod_{chi!=1} L(s,chi) entire, zero pole;
zeta_Kt/zeta = L(s,rho_std), dim n-1, conductor |disc|.
Status: factorisation true; "deletes pole bottleneck" needs audit —
in the averaged BDDF/GRH formula pole/d is already exact and small
except t18; per-character tests replace one averaged prime sum with
d-1 character sums whose prime coefficients are roots-of-unity weights
that must be certified prime-by-prime (splitting type in L, i.e. the
witness data itself). Siegel-zero caveat unconditional.
Test: write character-sum margin for t18 at B0=2000 from actual
splitting data; check total witness/verification cost vs averaged
form. Kill: no net margin/cost win, or weights require uncertified
Frobenius in L. rho_std route: conductor = |disc| is the whole
difficulty, no gain expected; kill unless pricing shows otherwise.

## B4. Louboutin + Zimmert–Friedman — DEAD, measured
Claim: residue bound + regulator lower bound bounds h_Kt independent
of BDDF. Repo measurement (`drafts/kappa_interval.py` EXIT:0):
Louboutin/kappa_true ratio 2.7e12 (t9), 6.8e17 (t12) vs need <4/<8;
Garcia–Lee rigorous Mertens tail Upsilon~10^303/10^418. Dead by
12–17 orders. Do not staff. (Euler-product kappa heuristic is
accurate to 1e-4 at X=2e5 — evidence only, not an interval.)

## B5. Stechkin-shifted zero detection (Trudgian–Zuniga-Alterman 2026) — UNVERIFIED SOURCE
Claim: shifted kernel, prime sum nonnegative unconditionally, >=c*n_L
zeros in |gamma|<=0.58, polar error O(10^-4), n_L in {8448,1120,37888}.
Status: arXiv:2610.16010v2 is a Dec-2026 unrefereed lead; statement,
constants, and the implication "many low zeros => delta_class<=B"
are all unaudited. Zero-count alone is not a discriminant bound.
Test: fetch source, extract exact theorem + constants, price against
actual prime sums t17–19; state implication chain to delta bound.
Kill: source/statement not obtainable, constants depend on GRH, or
no contradiction with rd=149–171 at feasible B0. No Lean before that.

## B6. Quadratic Chabauty via NS(J_t) — DEAD as stated
Claim: rho(J_t)>=2 gives p-adic height equations, rank<g+rho-1.
Status: generic S_{2t-1} => rho=1 expected; L_p irreducible measured
t17/t18/C19 (no Q-split Jacobian); theories t08: gain = rho-1,
expected 0. Kill test already specified there (NS rank computation);
do not staff 20k–50k LOC. Only revival: computed rho>=2 at a named t.

## B7. Uniform Chabauty–Coleman (KZB/Stoll) — INSUFFICIENT, not a closure
Claim: #C(Q) <= #C_sm(F_p)+2r (p>2r); Stoll <=8rg+33(g-1)+1
(C7<=310, C8<=423, C13<=1228 at stated r).
Status: count caps do not determine points and do not bound delta;
r upper bound is exactly the Selmer/delta input. Coleman integral
expansion at P0+ (a0=c0, a1=c1-2c0, a2=c2-2c1+4c0,
a3=c3-2c2+4c1-10c0 from 1/X=1-2y+4y^2-10y^3+...) is the existing
Stage-1 machinery, already exported. Test: none as breakthrough;
keep as sanity cap in status docs. Kill: any proposal quoting #C(Q)
cap as closure.

## B8. Siksek symmetric-power Chabauty — LIVE only inside Coleman lane
Claim: d=2, rank of (omega_i/dt_m) matrix =2 mod p => Q unique in
polydisk; at Q0=2P0+ rows (c_i0, c_i1-2c_i0), rank2 iff c0,c1 indep.
Status: needs r<=g-2 and explicit annihilator basis V — same
true-annihilator debt as Coleman fusion (B1/C1/C2 theory fields).
Test: compute c0,c1 independence from existing Stage-1 exports
t7/t8/C13 at p=3; if dependent, kill for those disks. No new LOC
before formal-log discharge. Paired/quadratic points are not the
current blocker (known points + disks are).

## B9. Geometric linear Chabauty (Hashimoto–Spelier SNF) — LIVE, small
Claim: exact Z_p-lattice membership gamma(y)=Lu, u in Z_p^r, beats
Q_p annihilator test when p | SNF invariant factors of log matrix L.
Status: plausible sharpening at p=3,5,7; needs finite-index generators
(log matrix), which is the saturation debt. Test: compute SNF of
known-point log matrix t7/t8/C13 exports; if all invariant factors
units at p=3, kill (no gain). Cheap, do with B8 test.

## B10. Kim depth-2 non-abelian Chabauty — MOONSHOT, do not staff
Claim: double Coleman integrals, no rho>=2 needed, A10(y)=y^3/12+...
Status: theories t08 verdict stands: depth>=2 solves rank>=genus,
not our wall; global Bloch–Kato input reintroduces delta-type
unknown; pairs g choose 2 = 66 (C13) to 153 (C19). Kill unless
B6-style NS/height input computed. C7/C8 toy only if idle.

## B11. p-adic 2-log (Bugeaud–Laurent/Yu) in Q(sqrt(y-1)) — LIVE for pronic19
Claim: N(2y^t+X sqrt(y-1))=3y+1, 2y^t+X sqrt(y-1)=gamma eps_y^k,
v_p(eps_y^k-(-gamma/gammabar))=t v_p(y)+v_p(4), bound
t v_p(y) <= C_p h(eps_y)h(-gamma/gammabar)(log 2|k|)^2.
Status: pronic19 is a real open slice (19 bases, t>=2521 odd
non-Wieferich); this + B12 + B21 are the pronic queue. Constants
depend on regulator h(eps_y) per base — compute, do not assume small.
Test: per-base gamma representatives (N(gamma)=3y+1), eps_y, Yu
constant, resulting t bound vs 2521. Kill per base: bound >=2521.
Lean: Yu/BL as named hypothesis only (LTS axiom discipline), ~150
lines interface, not a proof of Yu.

## B12. Matveev 3-log + LLL reduction (pronic19) — LIVE, highest pronic ROI
Claim: Lambda=k log eps_y - t log y + log(gamma/2),
0<|Lambda|<3/(2y^{t})-ish, Matveev => t<=1e14, LLL => t<=150<<2521;
"lean-matveev-theorem already exists" — UNVERIFIED, audit source/pin/
axioms before quoting. Test: enumerate gamma per base (completeness
of ideal representatives is the soundness gate), Matveev bound with
exact A1A2A3, de Weger/Dujella–Petho reduction passes with certified
LLL (exact arithmetic, negative controls). Kill: any base incomplete
gamma list or reduced bound >=2521. This closes pronic19 only, not
t17–19; do not let it displace delta lane without Jason reorder.

## B13. BHV + Bugeaud–Shorey m=2,3 kill — LIVE, tiny, partly known
Claim: Delta_y=-(y-1)(3y+1)=1 mod4 for even y; m=2 => y=2,2t=2;
m=3 => Z1=1 excluded; prime-power y ideal-order conditions.
Status: BHV already an obligation in repo; m=2,3 kill <50 Lean lines
if algebra checks. Test: exact derivation audit (which m, which
sequence, hypotheses 2t>30) + brute small-case check. Kill: m
definition does not match our equation shape. Do not quote BHV as
closing tail t=17..21 — primitive divisors exist, that is not a bound.

## B14. Composite-exponent mod-9 / LTE locks t=18,21 — VERIFIED (light)
Claim: 3|t => y!=2 mod3; 9|t => y!=1 mod3; even y => y=0 mod6 at t18;
Phi36(y)=y^12-y^6+1 coprime to earlier factors, q=2 mod3 divides
Phi36(y) to even power.
Light check EXIT:0: x^2+x+1 mod9 in {1,3,4,7}; R_{36}(y) mod9 in
that set iff y=0 mod3 (y mod9 in {0,3,6}); same t=21. With y even,
y=0 mod6 at t=18,21. Consistent with Branch A. Phi36 even-power
claim: needs gcd(Phi36(y),R36/Phi36) and Eisenstein norm argument
written exactly (q=2 mod3 inert in Z[omega], q|x^2+x+1 impossible
at all — stronger, already known: p=2 mod3 never divides x^2+x+1).
Test: Lean elementary file (<120 lines) + exact gcd computation
symbolic in y. Kill: none expected; value is residue thinning only.

## B15. Laurent 2-log + CF filter + Zsigmondy t17/C19 — PARTLY LIVE
Claim: 2y^t/X convergent, p^2-(y-1)q^2=3y+1 shape; primitive prime
p|Phi_{2t}(y), p=1 mod6t (102 at t17, 114 at t19).
Check: order of y mod p =2t => 2t|p-1; p|x^2+x+1, p!=3 => p=1 mod3;
lcm(2t,3)=6t iff 3∤t (t17,t19 prime, ok). Zsigmondy exceptions
must be listed. CF/spectral sweep to y~e^35.45 is not feasible
compute; M17=inf, M19=35.45, QR expected survivors 0.0014 (C19)
but expectation != certificate, kernel timing unmeasured
(C19 bench Lean check failed, fix owed). Test: Zsigmondy congruence
as sieve prime generator only, priced in QR sieve exact surv(p)
table. Kill: any sweep claim without measured ms/block <=0.1.

## B16. Frey–Hellegouarch + Szpiro/abc — DEAD unconditional, conditional only
Claim: A=(y-1)X^2, B=3y+1, C=4y^{2t}, E:Y^2=U(U-A)(U+B),
disc=2^12(y-1)^2 X^4(3y+1)^2 y^{4t}, abc exponent 2t vs t+5/2+eps.
Status: theories t09 structural kill: discriminant is a square up to
small factors, v_q(disc) not divisible by fixed ell>=3, Ribet level
retains rad(A)rad(B), no finite newform list. PDF admits unbounded
Serre level. abc/Szpiro conditional kill is not LTS-usable.
Test: none. Acceptance test for any revival: exhibit ell>=5 with
ell|v_q(disc_min) at all bad q outside fixed set.

## B17. Bruin–Stoll fake 2-Selmer local image — LIVE, existing lane
Claim: mu(w,W)/delta0 = (w-theta)/(-theta) = 1-4y/theta = 1 mod
4 O_{Kt,2}; total ramification collapses local image at 2.
Status: this is the current Selmer exporter route (cond1/cond2,
kerDim under threshold all t); congruence must be checked against
exported local rows, not assumed to shrink kerDim further — kerDim
already under threshold, blocker is delta_class + true-annihilator
theory, not local image size. Test: compute dim local image at 2
with/without relative normalisation t17/t18/C19 from exports.
Kill: no dimension drop, or drop already counted in kerDimUpper
(double-count). Cover genus 2t-3: local solubility only.

## B18. Eisenstein Kummer descent Z[omega] — KNOWN, foundation only
Claim: x-omega=u pi^a alpha, a in {0,1}, alpha*alphabar=3^{-a}R_{2t}(y),
gcd(alpha,alphabar)=1; p|R, p!=3 => p=1 mod3; 2∤R => y even.
Status: already in repo (Phi-exclusion stronger: p=2 mod3 never
divides x^2+x+1 at all; Jacobi sieve; curve bypass densities
2.1e-2/1.0e-2/6.3e-3 thinning only). Lean Zsqrtd formalisation
120–200 lines is packaging, not progress. Test: none numeric;
schedule only as LTS leaf when assembling. Kill as breakthrough.

## B19. Exact disc(h_t) + DGH — disc VERIFIED, DGH insufficient
Claim: disc formula, odd part digits 63/67/72, v3=0/34/0,
log2|disc|=270.24/290.30/310.54 at t17/18/C19.
Light check EXIT:0 with repo formula
disc=(-1)^{t-1}2^{4t-4}(4(2t)^{2t}+3^{2t}(2t-1)^{2t-1})/(8t-3)^2:
log2 = 270.243/290.304/310.540, odd digits 63/67/72, v3 odd part
0/34/0 — PDF numbers exact. Already verified t=3..19 in
`drafts/ring_anatomy_audit.py` (Sylvester cross-check t<=8).
DGH #C(Q)<=c(g)^{1+rank}: ineffective count cap, same insufficiency
as B7. Test: Lean disc identity only when S set needed for assembly.

## B20. Composite-2t Prym/fiber curves t18 — IDENTITY TRUE, route blocked
Claim: R36(y)=R12(y)(W^2+W+1), W=y^12; H_s:sZ^2=u^4+u^2+1 (u=y^6),
G_s:sZ^2=v^6+v^3+1 (v=y^4); Phi9(v)=(v^3-omega)(v^3-omega^2),
E_omega: delta Z1^2=v^3-omega.
Light check: identity exact at y=2,6,12. Blocker admitted: squarefree
cofactor s from R12(y) unbounded; composite pullback/quotient curves
already dead in repo (gain 0), Jacobian L_p irreducible at t18.
Test: bound s via smoothness/B14 locks or kill. Kill: s unbounded
=> infinite twist family, no finite descent. Do not staff Prym LOC.

## B21. Non-Wieferich Fermat-quotient sieve pronic19 — LIVE
Claim: p∤y(y-1), r=ord_p(y), p|R_{2t}(y), v_p(y^r-1)=1 =>
v_p(R_{2t}(y))=1+v_p(t/r_odd); p|t forces v_p(x^2+x+1)>=2, Hensel
lift + QR obstruction on R/p^2 mod p; sieve p=1 mod3 to P=1e5.
Status: elementary, testable, pronic-only. Soundness gates: LTE
hypotheses (p odd, p|y^r-1, p∤y; p=?? ramified cases), r|2t
derivation, non-Wieferich verification per (base,p) not assumed.
Test: script per base, surviving t residue classes mod prod p,
density before/after, negative control with known solution shapes.
Kill: thinning negligible or LTE edge cases swallow the sieve.

## B22. Branch A/B 2,3-adic Hensel locks — LIVE, partly known
Claim: Branch A X^2=1+4y mod64; Branch B y=4 mod16 =>
X^2=1+4y+4y^2 mod256 t-independent; Branch B mod9:
R_{2t}(y)=3t mod9 (y=2 mod3) => 3|(4t-1) => t=1 mod3.
Check: t=1 mod3 is already the Branch B leaf definition
(t=7,13,19); mod9 table above: t=7,13,19 allow y mod9 in {0,2,3,6},
consistent. Lifting mod27/81 must respect y=20 mod36 lifts
(y mod27 not fixed) — brute over full CRT classes mod 5184, not
y=20 representative. Test: exact residue table mod 2^a3^b both
branches, surviving (y,t) classes, Lean omega/ZMod <100 lines.
Kill: surviving classes = already-known branch definitions (no new
thinning) — then packaging only.

## B23. Sparse F2 witness compression — MISPRICED, audit before staffing
Claim: certify rank_F2(M)>=k via kxk invertible M0 + inverse,
nnz<=1e4, 10–100x source/RAM cut; |F_t| in {708,906,1006}.
Corrections: witness counts now ~300/field GRH gate, 148,992 at t12
unconditional; BDDF weight is a sum over primes, not an F2 rank —
every prime in the sum needs its alpha witness verified
(alpha alpha' = +-p in Z[z]/(g), dedupe (p,r), p∤index/S), rank
certificate does not replace per-prime verification. Compression
value is in packed-Nat encoding (PoitouGateAndChecker, Kronecker
checker) + BKZ coefficient shrinking (theories t11), measured
kernel throughput first. Test: Lean bench 512-witness chunk wall/RSS
(gate check failed previously, fix owed). Kill: quoting nnz/RAM
without per-witness verification cost.

## B24. CertTree balanced binary reflection — LIVE engineering, unmeasured
Claim: depth<=10 tree, O(k) elaboration, 1006 primes 5–12 min <7GB.
Status: plausible, but kernel decide throughput is the unmeasured
constant everywhere (C19 sieve bench + Poitou gate + Strassmann
checks failed first GHA pass; M2 skeleton + PoitouBDDFCert passed).
Test: bench file k=300/1000/10000 leaves, GHA wall/RSS, mutations,
no native_decide/double-quotes/#-cmds. Kill: >0.1ms/leaf-equivalent
scaling or stack overflow at depth 10. Reusable if it passes.

## B25. Dual-track interval bridge — LIVE engineering, reprice to 300
Claim: rational enclosures [a_p,b_p] for log Np / sqrt(Np) F(log Np),
64-bit triples, C19 1006 primes <30KB, sum check <90s <1.5GB;
log bounds via dyadic + Pade/Taylor, N<=s_hi/2^64 via N*2^128<=s_hi^2.
Status: PoitouBDDFCert.lean already has dyadic atanh log bounds +
checkBDDFMargin, Lean PASS; archUpper slack ~8.6x loose is the real
issue, not log enclosures. Reprice at B0=2000/~300 witnesses.
Test: generator + Lean checker on t18 GRH gate (smallest margin
+26), exact rational margin >0, wall/RSS. Kill: margin eaten by
enclosure width or arch bound, not log width.

## What the PDF does not contain (still the critical path)
- Poitou core M1–M4 discharge (Hilbert reciprocity/Kummer, Hecke
  theta/FE, Hadamard, contour/Parseval): B1/B3/B5 assume it.
- Coleman true-annihilator fusion discharge (formal-log homomorphism,
  Abel trace, Cantor order, disk instances t7/t8/C13): B8/B9 assume V.
- Cond2 t15–t18 + t9 enlarged Gamma; assembly/pronic wiring; LTS
  packaging. B12/B21 pronic19 is a slice, not H2 closure.
- Jason decisions: R6 targeted GRH(zeta_L) for t17/t18 (C19 QR/R6),
  t15 N ceiling, cap raises. No PDF item removes these.

## Friction footer
PDF formulas stripped/garbled in extraction (disc exponent, B4/B5
tables, figure text) — every formula above reconstructed and either
light-checked or labelled unaudited; rule: PDF claims enter with
(t,B0,T) operating point, branch class, and repo-status cross-check,
never PDF feasibility score. Front-matter status/crossover tables
were stale vs repo (t10–t16 done, Triangle B0*) — rule: extraction
slots diff PDF tables against banked RESULTs before ranking.
