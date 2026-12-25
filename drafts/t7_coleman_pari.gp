\\ =============================================================================
\\ Unconditional, GRH-free, Sage-free proof of C_7(Q) = {oo, (0,4096), (0,-4096)}
\\ Curve C_7: v^2 = f_7(u) = 4^12 + sum_{j=1}^{13} 4^(13-j) * u^j  (genus g = 6)
\\ (Goormaghtigh t = 7: u = 4*y, v = 4096*(2*x+1); curve_B slice!)
\\
\\ Proof structure (uses rank(J_7(Q)) <= 1 from unconditional c7_selmer:
\\   drafts/pari_20261219_c7_bnfcertify.log (bnfcertify=1) + c7_selmer kerDim=1):
\\   1. f_7 is irreducible over Q, good reduction outside {2, 17, 30337082355658157}.
\\   2. gcd(#J(F_3), #J(F_5)) = gcd(848, 14791) = 1 => J_7(Q)_tors = 0.
\\      D0 = [(0,4096) - oo] has infinite order => rank(J_7(Q)) = 1, J_7(Q) = Z * G, D0 = q * G.
\\   3. Saturation witnesses (v_r(#J(F_l)) = 1 and (#J(F_l)/r)*D0 != 0 in J(F_l)):
\\        r = 7    at l = 23 (#J = 192344684) => 7    nmid q
\\        r = 2113 at l = 5  (#J = 14791)     => 2113 nmid q
\\      Hence gcd(q, #J(F_5)) = gcd(q, 7 * 2113) = 1 => <G> = <D0> in J_7(F_5)!
\\   4. Full <D0> orbit enumeration in J_7(F_5) (ord(D0) = 2113):
\\      ONLY oo, (0,1)=(0,4096), (0,4)=(0,-4096) lie in <D0> (zero Weierstrass hits!).
\\   5. Genus-6 Coleman integration at p = 5 (prec = 300) using factorpadic:
\\      D = 2113 * D0 decomposes into 3 quadratic factors P_oo, P_-, P_+ where
\\      P_oo lies in the oo-disk and P_-, P_+ lie in the (0, -4096) and (0, +4096) disks.
\\      Exact trace formula (verified by 4 self-checks: [-P+P], [2m vs m], [direct], [linearity]):
\\        int_D omega_i = Tr_{P_oo}(I_i^oo(u^6/b)) + Tr_{P_-}(G_i^-(u)) + Tr_{P_+}(G_i^+(u)).
\\      With dim(ker(L)) = 5 annihilators, verify Strassmann unit checks at oo (v_5(c5)=0)
\\      and (0, +-4096) (v_5(c0)=0) for p = 5 >= 5.
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 120);

g = 6;
f = 4^12 + sum(j = 1, 13, 4^(13 - j) * u^j);
{ if (!polisirreducible(f), error("f7 is not irreducible over Q!")); }
d_f = poldisc(f);
print("=== STEP 1: Curve invariants (t = 7, genus 6, curve_B) ===");
print("polisirreducible(f7) = 1");
print("poldisc(f7) = ", factor(d_f));

\\ --- Valuation-safe polynomial arithmetic over Q_p or F_p ---
qptrim(P) = {
  my(d);
  d = poldegree(P);
  while (d >= 0 && polcoeff(P, d) == 0, d--);
  if (d < 0, return(0));
  sum(i = 0, d, polcoeff(P, i) * u^i);
}

qpmonic(P) = {
  my(lc);
  P = qptrim(P);
  if (P == 0, return(0));
  lc = pollead(P);
  if (lc == 0, error("qpmonic: zero leading coeff"));
  P / lc;
}

qpdivrem(A, B) = {
  my(dB, lcB, Q, R, c, d);
  A = qptrim(A); B = qptrim(B);
  if (B == 0, error("qpdivrem: division by zero"));
  dB = poldegree(B); lcB = pollead(B);
  Q = 0; R = A;
  while (R != 0 && poldegree(R) >= dB,
    d = poldegree(R) - dB;
    c = pollead(R) / lcB;
    Q = Q + c * u^d;
    R = qptrim(R - c * u^d * B);
  );
  [Q, R];
}

qpgcdext(A, B) = {
  my(r0, r1, s0, s1, t0, t1, qr, q, r2, s2, t2, lc);
  r0 = qptrim(A); r1 = qptrim(B);
  s0 = 1; s1 = 0; t0 = 0; t1 = 1;
  while (r1 != 0,
    qr = qpdivrem(r0, r1);
    q = qr[1]; r2 = qr[2];
    s2 = qptrim(s0 - q * s1);
    t2 = qptrim(t0 - q * t1);
    r0 = r1; r1 = r2;
    s0 = s1; s1 = s2;
    t0 = t1; t1 = t2;
  );
  if (r0 == 0, return([0, 0, 0]));
  lc = pollead(r0);
  [qptrim(r0 / lc), qptrim(s0 / lc), qptrim(t0 / lc)];
}

jreduce(a, b, fp) = {
  my(a1, b1, qr);
  a = qpmonic(a);
  b = qpdivrem(b, a)[2];
  while (poldegree(a) > g,
    qr = qpdivrem(fp - b^2, a);
    a1 = qpmonic(qr[1]);
    b1 = qpdivrem(-b, a1)[2];
    a = a1; b = b1;
  );
  [a, b];
}

jadd(D1, D2, fp) = {
  my(a1, b1, a2, b2, g1, d1, e1, e2, g2, d, c1, c2, a, b, s);
  a1 = D1[1]; b1 = D1[2];
  a2 = D2[1]; b2 = D2[2];
  if (poldegree(a1) == 0, return(D2));
  if (poldegree(a2) == 0, return(D1));
  g1 = qpgcdext(a1, a2);
  d1 = g1[1]; e1 = g1[2]; e2 = g1[3];
  if (poldegree(d1) == 0,
    a = a1 * a2;
    b = qpdivrem(e1 * a1 * b2 + e2 * a2 * b1, a)[2];
    return(jreduce(a, b, fp));
  );
  g2 = qpgcdext(d1, b1 + b2);
  d = g2[1]; c1 = g2[2]; c2 = g2[3];
  s = c1 * e1 * a1 * b2 + c1 * e2 * a2 * b1 + c2 * (b1 * b2 + fp);
  a = qpmonic(qpdivrem(a1 * a2, d^2)[1]);
  b = qpdivrem(qpdivrem(s, d)[1], a)[2];
  jreduce(a, b, fp);
}

jmul(m, D, fp) = {
  my(R, B);
  R = [1, 0]; B = D;
  while (m > 0,
    if (m % 2 == 1, R = jadd(R, B, fp));
    B = jadd(B, B, fp);
    m = m >> 1;
  );
  R;
}

min_padic_val(x, p) = if (x == 0, if (type(x) == "t_PADIC", valuation(x, p), 1000), valuation(x, p));

\\ --- STEP 2: Torsion triviality ---
print("\n=== STEP 2: Torsion triviality ===");
{
J3 = subst(hyperellcharpoly(Mod(1, 3) * f), x, 1);
J5 = subst(hyperellcharpoly(Mod(1, 5) * f), x, 1);
print("  p=3 #J(F_3)=", J3, " factor=", factor(J3));
print("  p=5 #J(F_5)=", J5, " factor=", factor(J5));
print("  gcd = ", gcd(J3, J5));
if (gcd(J3, J5) != 1, error("torsion gcd != 1"));
}

\\ --- STEP 3: Saturation witnesses for p = 5 (#J = 7 * 2113) ---
print("\n=== STEP 3: Saturation witnesses (q nmid r for r in {7, 2113}) ===");
{
w_list = [[7, 23], [2113, 5]];
for (i = 1, #w_list,
  my(r, l, fl, Jl, D0l, R);
  r = w_list[i][1]; l = w_list[i][2];
  if (d_f % l == 0, error("bad prime"));
  fl = Mod(1, l) * f;
  Jl = subst(hyperellcharpoly(fl), x, 1);
  if (valuation(Jl, r) != 1, error("expected v_r(#J) == 1"));
  D0l = [Mod(1, l) * u, Mod(4096, l)];
  R = jmul(Jl / r, D0l, fl);
  if (poldegree(R[1]) == 0, error("saturation witness failed!"));
  print("  r=", r, " witness l=", l, " #J=", Jl, " v_r(#J)=1  (#J/r)*D0 != 0  PASS");
);
}

\\ --- STEP 4: Full <D0> orbit enumeration in J_7(F_5) ---
print("\n=== STEP 4: Full <D0> orbit enumeration in J_7(F_5) ===");
{
fp5 = Mod(1, 5) * f;
D05 = [Mod(1, 5) * u, Mod(4096, 5)];
ord5 = 0; R = [Mod(1, 5), 0]; hits = [];
for (k = 1, J5,
  R = jadd(R, D05, fp5);
  if (poldegree(R[1]) == 0, ord5 = k; break);
  if (poldegree(R[1]) == 1,
    hits = concat(hits, [[k, lift(-polcoeff(R[1], 0)), lift(polcoeff(R[2], 0))]]);
  );
);
print("  p=5 #J=", J5, " ord(D0)=", ord5, " deg1-hits=", hits);
if (ord5 != 2113 || hits != [[1, 0, 1], [2112, 0, 4]], error("unexpected orbit at p=5"));
print("  PASS: ONLY oo, (0,4096), (0,-4096) lie in <D0> = <G> mod 5!");
}

\\ --- STEP 5: Genus-6 formal series at oo and at u = 0 ---
\\ At oo: t = u^6/v, s = 1/u, t^2 = s / (1 + 4s + ... + 4^12 s^12 + 4^12 s^13)
{
h_ser = s / (sum(j = 0, 12, 4^j * s^j) + 4^12 * s^13 + O(s^70));
s_of_t = subst(serreverse(h_ser), s, t^2);
ds_dt = deriv(s_of_t, t);
\\ omega_i = u^i du/(2v) = -(t/2) * s^(g - 2 - i) * s'(t) dt  (g = 6, i = 0..5)
I_oo_vecs = vector(g, ii,
  my(i, ser);
  i = ii - 1;
  ser = intformal(-(t / 2) * s_of_t^(g - 2 - i) * ds_dt);
  if (i == g - 1 && polcoeff(ser, 1) != -1, error("bad I_5 leading term"));
  vector(66, j, polcoeff(ser, 2*j - 1));
);

\\ At u = 0 (positive branch v(0) = +4096): G_i^+(u) = int_0^u t^i dt / (2*4096*sqrt(f7(t)/4^12))
K0 = 150;
inv_s0 = 1 / sqrt(1 + sum(j = 1, 13, 4^(1 - j) * z^j) + O(z^(K0 + 1)));
G0_vecs = vector(g, ii,
  my(i); i = ii - 1;
  vector(K0 + 1, k1,
    my(k); k = k1 - 1;
    if (k < i, 0, polcoeff(inv_s0, k - i) / (8192 * (k + 1)));
  );
);
if (subst(f, u, z) / 4^12 != 1 + sum(j = 1, 13, 4^(1 - j) * z^j), error("G0 series mismatch!"));
}

\\ Evaluate trace of oo-series or u=0 series modulo a factor P(u) in Q_p[u]
j1_tiny_int(D, p, fp, prec) = {
  my(a, b, d, minva, a_int, F, res, P, bi, degP, valsP, is_oo, is_zero,
     T, T2, Tk, tr, v_b0, sgn, uk, val, n_fac);
  a = D[1]; b = D[2]; d = poldegree(a);
  res = vector(g, i, 0 + O(p^prec));
  if (d == 0, return(res));
  minva = vecmin(vector(d + 1, j, min_padic_val(polcoeff(a, j - 1), p)));
  a_int = if (minva < 0, a * p^(-minva), a);
  \\ Use factorpadic at precision 120 to separate oo-disk factor from (0, +-4096) factors
  F = factorpadic(a_int, p, 120);
  n_fac = matsize(F)[1];
  for (fi = 1, n_fac,
    P = qpmonic(F[fi, 1]);
    degP = poldegree(P);
    if (F[fi, 2] != 1, error("repeated factor in factorpadic"));
    bi = qpdivrem(b, P)[2];
    valsP = vector(degP + 1, j, min_padic_val(polcoeff(P, j - 1), p));
    is_oo = (vecmin(valsP) < 0);
    if (is_oo,
      \\ Infinity disk factor: integrate I_i^oo(T) where T = u^6 / b mod P
      T = Mod(u, P)^g / Mod(bi, P);
      if (min_padic_val(trace(T), p) < 1, error("oo factor trace(T) not in p Z_p"));
      T2 = T^2; Tk = T;
      for (j = 1, #I_oo_vecs[1],
        tr = trace(Tk);
        for (ii = 1, g, res[ii] += I_oo_vecs[ii][j] * tr);
        Tk *= T2;
      );
    ,
      \\ Affine (0, +-4096) disk factor: verify all coeffs except lead are in p Z_p
      for (j = 1, degP,
        if (min_padic_val(polcoeff(P, j - 1), p) < 1,
          error(Str("affine factor not in u=0 disk! vals=", valsP)));
      );
      v_b0 = Mod(truncate(polcoeff(bi, 0)), p);
      if (v_b0 == Mod(4096, p), sgn = 1,
        if (v_b0 == Mod(-4096, p), sgn = -1,
          error(Str("affine factor b(0) mod p = ", v_b0))));
      uk = Mod(u, P);
      for (k = 0, K0,
        tr = trace(uk);
        for (ii = 1, g, res[ii] += sgn * G0_vecs[ii][k + 1] * tr);
        uk *= Mod(u, P);
      );
    );
  );
  res;
}

\\ --- STEP 6: Coleman verification at p = 5 ---
print("\n=== STEP 6: Coleman-Chabauty + Strassmann at p = 5 ===");
{
p = 5; prec = 300; fp = f * (1 + O(p^prec));
u0 = 0 + O(p^prec); v0 = 4096 + O(p^prec);
ord = 2113;

D1   = jmul(ord,     [u - u0, v0],  fp);
D1n  = jmul(ord,     [u - u0, -v0], fp);
D12m = jmul(2 * ord, [u - u0, v0],  fp);
I1   = j1_tiny_int(D1,   p, fp, prec);
I1n  = j1_tiny_int(D1n,  p, fp, prec);
I12m = j1_tiny_int(D12m, p, fp, prec);
L = vector(g, ii, I1[ii] / ord);

d_neg = vecmin(vector(g, ii, min_padic_val(L[ii] + I1n[ii] / ord, p)));
d_2m  = vecmin(vector(g, ii, min_padic_val(L[ii] - I12m[ii] / (2 * ord), p)));

\\ Direct tiny integral check on (p, +sqrt(f(p))) - (0, 4096)
up = p + O(p^prec);
vp = sqrt(subst(f, u, up));
if (Mod(truncate(vp), p) != Mod(4096, p), vp = -vp);
Dtiny = jadd([u - up, vp], [u + O(p^prec), -4096 + O(p^prec)], fp);
Itiny = j1_tiny_int(Dtiny, p, fp, prec);
direct = vector(g, ii, sum(k = 0, K0, G0_vecs[ii][k + 1] * up^(k + 1)));
d_dir = vecmin(vector(g, ii, min_padic_val(Itiny[ii] - direct[ii], p)));

\\ Linearity check: I(D1 + Dtiny) == I(D1) + I(Dtiny)
D1t = jadd(D1, Dtiny, fp);
I1t = j1_tiny_int(D1t, p, fp, prec);
d_lin = vecmin(vector(g, ii, min_padic_val(I1[ii] + Itiny[ii] - I1t[ii], p)));

print("  v_5(L) = ", vector(g, ii, min_padic_val(L[ii], p)));
print("  self-checks: [-P+P]=", d_neg, " [2m vs m]=", d_2m, " [direct]=", d_dir, " [linearity]=", d_lin);
if (d_neg < 40 || d_2m < 40 || d_dir < 40 || d_lin < 40,
  error(Str("self-check below 40 digits: ", [d_neg, d_2m, d_dir, d_lin])));

\\ Construct annihilator wA = (-L_5, 0, 0, 0, 0, L_0) normalized (simultaneously checks oo AND (0,+-4096)!)
mA = min(min_padic_val(L[6], p), min_padic_val(L[1], p));
wA = vector(g, ii, 0 + O(p^prec));
wA[1] = -L[6] * p^(-mA);
wA[6] =  L[1] * p^(-mA);
vA_L = min_padic_val(sum(ii = 1, g, wA[ii] * L[ii]), p);
print("  wA[0] = ", wA[1] + O(p^6), " (v_5=", min_padic_val(wA[1], p), ")");
print("  wA[5] = ", wA[6] + O(p^6), " (v_5=", min_padic_val(wA[6], p), ")");
print("  v_5(wA . L) = ", vA_L);
if (min_padic_val(wA[1], p) != 0 || min_padic_val(wA[6], p) != 0,
  error("Strassmann unit check failed!"));
print("  disk oo:        simple zero via wA (v_5(c5)=0, p=5>=5) => ONLY oo");
print("  disk (0,+4096): simple zero via wA (v_5(c0)=0, p=5>=5) => ONLY (0,4096)");
print("  disk (0,-4096): simple zero via wA (v_5(c0)=0, p=5>=5) => ONLY (0,-4096)");
print("\n=================================================================");
print("RESULT t7_coleman_mwsieve PASS primes=[5] GRH=0 C7(Q)={oo,(0,4096),(0,-4096)}");
print("=================================================================");
}
quit;
