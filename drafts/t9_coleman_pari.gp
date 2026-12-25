\\ =============================================================================
\\ GRH-conditional (certify=0, K_9 clgp=2) PARI/GP rank-4 Chabauty-Coleman
\\ proof of C_9(Q) = {oo, (0,65536), (0,-65536)} (curve_A slice!).
\\
\\ NOTE ON GRH: bnfcertify(K_9) hit the 60s timeout (cert_exit=124; K_9 has
\\ degree 17, clgp=[2,[2]], fu#=8), so this proof is HONESTLY labeled GRH=1
\\ (using rank(J_9(Q)) <= 4 from t9_selmer kerDim=4, GRH-conditional).
\\
\\ Curve C_9: v^2 = f_9(u) = 4^16 + sum_{j=1}^{17} 4^(17-j) * u^j  (genus g = 8)
\\ Cyclotomic rational divisors in J_9(Q):
\\   D0  = [u, V0]
\\   D3  = [u^2 + 4*u + 16, 4^7*(2*u + 4)]
\\   D6  = [u^2 - 4*u + 16, 4^7*(2*u - 4)]
\\   D9  = [4^6 * Phi_9(u/4), V0 * (2*(u/4)^3 + 1)]
\\   D18 = [4^6 * Phi_18(u/4), V0 * (2*(u/4)^6 + 1)]
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 160);

g = 8;
u; z; aa;
f = 4^16 + sum(j = 1, 17, 4^(17 - j) * u^j);
V0 = 4^g; \\ 65536
D0  = [u, V0];
D3  = [u^2 + 4*u + 16, 4^7 * (2*u + 4)];
D6  = [u^2 - 4*u + 16, 4^7 * (2*u - 4)];
D9  = [4^6 * subst(polcyclo(9, y), y, u/4),  V0 * (2*(u/4)^3 + 1)];
D18 = [4^6 * subst(polcyclo(18, y), y, u/4), V0 * (2*(u/4)^6 + 1)];
{
if (!polisirreducible(f), error("f9 is not irreducible over Q!"));
if ((f - D0[2]^2)  % D0[1]  != 0, error("D0 not on C_9!"));
if ((f - D3[2]^2)  % D3[1]  != 0, error("D3 not on C_9!"));
if ((f - D6[2]^2)  % D6[1]  != 0, error("D6 not on C_9!"));
if ((f - D9[2]^2)  % D9[1]  != 0, error("D9 not on C_9!"));
if ((f - D18[2]^2) % D18[1] != 0, error("D18 not on C_9!"));
}
print("=== STEP 1: Curve invariants (t = 9, genus 8, curve_A, GRH=1) ===");
print("polisirreducible(f9) = 1");
print("Exact cyclotomic divisors D0, D3, D6, D9, D18 verified on C_9");

\\ --- Valuation-safe polynomial arithmetic over any ring (Q_p, F_p, K_0) ---
qptrim(P) = {
  my(d);
  d = poldegree(P, u);
  while (d >= 0 && polcoeff(P, d, u) == 0, d--);
  if (d < 0, return(0));
  sum(i = 0, d, polcoeff(P, i, u) * u^i);
}

qpmonic(P) = {
  my(lc);
  P = qptrim(P);
  if (P == 0, return(0));
  lc = polcoeff(P, poldegree(P, u), u);
  P / lc;
}

qpdivrem(A, B) = {
  my(dB, lcB, Q, R, c, d, dR, lcR);
  A = qptrim(A); B = qptrim(B);
  dB = poldegree(B, u); lcB = polcoeff(B, dB, u);
  Q = 0; R = A;
  while (R != 0 && poldegree(R, u) >= dB,
    dR = poldegree(R, u); lcR = polcoeff(R, dR, u);
    d = dR - dB;
    c = lcR / lcB;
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
  lc = polcoeff(r0, poldegree(r0, u), u);
  [qptrim(r0 / lc), qptrim(s0 / lc), qptrim(t0 / lc)];
}

jreduce(a, b, fp) = {
  my(a1, b1, qr);
  a = qpmonic(a);
  b = qpdivrem(b, a)[2];
  while (poldegree(a, u) > g,
    qr = qpdivrem(fp - b^2, a);
    a1 = qpmonic(qr[1]);
    b1 = qpdivrem(-b, a1)[2];
    a = a1; b = b1;
  );
  [a, b];
}

jadd(D1, D2, fp) = {
  my(a1, b1, a2, b2, g1, d1, e1, e2, g2, d, c1, c2, a, b, s);
  a1 = D1[1]; b1 = D1[2]; a2 = D2[1]; b2 = D2[2];
  if (poldegree(a1, u) == 0, return(D2));
  if (poldegree(a2, u) == 0, return(D1));
  g1 = qpgcdext(a1, a2);
  d1 = g1[1]; e1 = g1[2]; e2 = g1[3];
  if (poldegree(d1, u) == 0,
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
min_polmod_val(x, p) = {
  my(lx);
  lx = if (type(x) == "t_POLMOD", lift(x), x);
  if (lx == 0, return(1000));
  vecmin(apply(c -> min_padic_val(c, p), Vec(lx)));
}

jorder(D, Jp, fp) = {
  my(ord, F, q);
  ord = Jp; F = factor(Jp);
  for (k = 1, matsize(F)[1],
    q = F[k, 1];
    while (ord % q == 0 && poldegree(jmul(ord / q, D, fp)[1], u) == 0, ord /= q);
  );
  ord;
}

\\ --- STEP 2: Torsion triviality ---
print("\n=== STEP 2: Torsion triviality ===");
{
J5 = subst(hyperellcharpoly(Mod(1, 5) * f), x, 1);
J7 = subst(hyperellcharpoly(Mod(1, 7) * f), x, 1);
print("  p=5 #J(F_5)=", J5, " factor=", factor(J5));
print("  p=7 #J(F_7)=", J7, " factor=", factor(J7));
print("  gcd = ", gcd(J5, J7));
if (gcd(J5, J7) != 1, error("torsion gcd != 1"));
}

\\ --- STEP 3: Precompute genus-8 oo-disk formal series ---
{
h_ser = s / (sum(j = 0, 2*g, 4^j * s^j) + 4^(2*g) * s^(2*g + 1) + O(s^80));
s_of_t = subst(serreverse(h_ser), s, t^2);
ds_dt = deriv(s_of_t, t);
I_oo_vecs = vector(g, ii,
  my(i, ser);
  i = ii - 1;
  ser = intformal(-(t / 2) * s_of_t^(g - 2 - i) * ds_dt);
  if (i == g - 1 && polcoeff(ser, 1) != -1, error("bad I_{g-1} leading term"));
  vector(76, j, polcoeff(ser, 2*j - 1));
);
}

make_aff_series(u0_int, v0_padic, p, prec, K0) = {
  my(fu0, ht, inv_s, G);
  fu0 = subst(f, u, u0_int);
  ht = subst(f, u, u0_int + z) / fu0 + O(z^(K0 + 1));
  inv_s = 1 / sqrt(ht);
  G = vector(g, ii,
    my(i, ser_i);
    i = ii - 1;
    ser_i = (u0_int + z)^i * inv_s;
    vector(K0 + 1, k1,
      my(k); k = k1 - 1;
      polcoeff(ser_i, k) / (2 * v0_padic * (k + 1));
    );
  );
  G;
}

\\ Exact affine P1 + iota(P2') tiny integral for quadratic factor [a2, b2] over Q_p
aff2_tiny_int(a2, b2, p, fp, prec) = {
  my(a1, a0, u0, Delta, beta, fu0, ht, sqrt_h, inv_sqrt_h, E_val, Dp, K, res, gi);
  a1 = polcoeff(a2, 1, u); a0 = polcoeff(a2, 0, u);
  u0 = -a1 / 2;
  Delta = (a1^2 - 4 * a0) / 4;
  beta = polcoeff(b2, 1, u);
  fu0 = subst(fp, u, u0);
  if (min_padic_val(fu0, p) != 0, return(0));
  if (min_padic_val(Delta, p) < 2, return(0));
  if (min_padic_val(beta, p) >= 0, return(0));
  K = 90;
  ht = subst(fp, u, u0 + z) / fu0 + O(z^(K + 1));
  sqrt_h = sqrt(ht);
  inv_sqrt_h = 1 / sqrt_h;
  E_val = 0 + O(p^prec); Dp = 1 + O(p^prec);
  forstep (k = 0, K, 2, E_val += polcoeff(sqrt_h, k) * Dp; Dp *= Delta);
  res = vector(g, i, 0 + O(p^prec));
  for (ii = 1, g,
    gi = (u0 + z)^(ii - 1) * inv_sqrt_h;
    Dp = 1 + O(p^prec);
    forstep (k = 0, K, 2,
      res[ii] += (polcoeff(gi, k) / (k + 1)) * Dp;
      Dp *= Delta;
    );
    res[ii] *= (E_val / beta);
  );
  res;
}

lift_k_pol(pol_f, p, prec, Q) = {
  sum(j = 0, max(0, poldegree(pol_f, u)),
    my(c, lc); c = polcoeff(pol_f, j, u);
    lc = if (type(c) == "t_POLMOD", lift(c), c);
    Mod(sum(m = 0, max(0, poldegree(lc, aa)), lift(polcoeff(lc, m, aa)) * aa^m) + O(p^prec), Q) * u^j
  );
}

\\ Exact affine P1 + iota(P2') tiny integral for P = q(u)^2 (mod p) over K_0 = Q_p[aa]/(Q(aa))
aff2_unram_int(P, bi, q_mod, p, fp, prec) = {
  my(d, Q, alpha, A, B, P_K, S, T, qr, E, dA, dB,
     a1, a0, u0, Delta, b2, beta, fu0, wpol, wp, bpos, bneg, sh_p, ish_p,
     E_val, Dp, res, gi_p, val_i, K_s,
     qm_a, al_f, A_f, P_f, B_f, g_f, S_f, T_f);
  d = poldegree(q_mod, u);
  Q = subst(lift(q_mod), u, aa) * (1 + O(p^prec));
  alpha = Mod(aa, Q);
  A = (u - alpha)^2;
  P_K = P * Mod(1 + O(p^prec), Q);
  qm_a = subst(q_mod, u, aa);
  al_f = Mod(aa, qm_a);
  A_f = (u - al_f)^2;
  P_f = sum(j = 0, poldegree(P, u), Mod(Mod(truncate(polcoeff(P, j, u)), p), qm_a) * u^j);
  qr = qpdivrem(P_f, A_f);
  if (qr[2] != 0, return(0));
  B_f = qr[1];
  g_f = qpgcdext(A_f, B_f);
  if (poldegree(g_f[1], u) != 0, return(0));
  S_f = g_f[2]; T_f = g_f[3];
  B = lift_k_pol(B_f, p, prec, Q);
  S = lift_k_pol(S_f, p, prec, Q);
  T = lift_k_pol(T_f, p, prec, Q);
  \\ Quadratic Hensel lift P = A*B in K_0[u]
  for (it = 1, 10,
    my(F2, qr2);
    E = P_K - A * B;
    if (E == 0, break);
    qr = qpdivrem(T * E, A);
    dA = qr[2];
    dB = qpdivrem(S * E + B * qr[1], B)[2];
    A = qpmonic(A + dA);
    B = qpmonic(B + dB);
    F2 = S * A + T * B - 1;
    qr2 = qpdivrem(T * F2, A);
    T = T - qr2[2];
    S = S - qpdivrem(S * F2 + B * qr2[1], B)[2];
  );
  if (vecmin(apply(c -> min_polmod_val(c, p), Vec(P_K - A * B))) < 40, return(0));
  a1 = polcoeff(A, 1, u); a0 = polcoeff(A, 0, u);
  u0 = -a1 / 2;
  Delta = (a1^2 - 4 * a0) / 4;
  b2 = qpdivrem(bi * Mod(1 + O(p^prec), Q), A)[2];
  beta = polcoeff(b2, 1, u);
  fu0 = subst(fp, u, u0);
  if (min_polmod_val(fu0, p) != 0, return(0));
  if (min_polmod_val(Delta, p) < 2, return(0));
  if (min_polmod_val(beta, p) >= 0, return(0));
  K_s = 90;
  wpol = (subst(fp, u, u0 + z) - fu0) / fu0;
  wpol = sum(j = 1, poldegree(wpol, z), polcoeff(wpol, j, z) * z^j);
  sh_p = Mod(1 + O(p^prec), Q);
  ish_p = Mod(1 + O(p^prec), Q);
  wp = Mod(1 + O(p^prec), Q);
  bpos = 1; bneg = 1;
  for (m = 1, K_s,
    bpos = bpos * (1/2 - (m - 1)) / m;
    bneg = bneg * (-1/2 - (m - 1)) / m;
    wp = wp * wpol;
    if (poldegree(wp, z) > K_s, wp = sum(j = 0, K_s, polcoeff(wp, j, z) * z^j));
    sh_p += bpos * wp;
    ish_p += bneg * wp;
  );
  E_val = Mod(0 + O(p^prec), Q); Dp = Mod(1 + O(p^prec), Q);
  forstep (k = 0, K_s, 2, E_val += polcoeff(sh_p, k, z) * Dp; Dp *= Delta);
  res = vector(g, i, 0 + O(p^prec));
  for (ii = 1, g,
    gi_p = (u0 + z)^(ii - 1) * ish_p;
    val_i = Mod(0 + O(p^prec), Q); Dp = Mod(1 + O(p^prec), Q);
    forstep (k = 0, K_s, 2,
      val_i += (polcoeff(gi_p, k, z) / (k + 1)) * Dp;
      Dp *= Delta;
    );
    res[ii] = trace(val_i * (E_val / beta));
  );
  res;
}

unram_pair_int(P1, b1, P2, b2, q_mod, p, fp, prec) = {
  my(Q, alpha, r1, r2, P1d, P2d, v1, v2, del, res,
     dk, val_i, K0_s, dv, sv, wpol, wp, bpos, bneg, sh_p, ish_p, gi_p, sgn_err);
  Q = subst(lift(q_mod), u, aa) * (1 + O(p^prec));
  alpha = Mod(aa, Q);
  P1d = deriv(P1, u); P2d = deriv(P2, u);
  r1 = alpha;
  for (it = 1, 14, r1 = r1 - subst(P1, u, r1) / subst(P1d, u, r1));
  r2 = alpha;
  for (it = 1, 14, r2 = r2 - subst(P2, u, r2) / subst(P2d, u, r2));
  v1 = subst(b1, u, r1);
  v2 = subst(b2, u, r2);
  del = r1 - r2;
  dv = min_polmod_val(del, p);
  if (dv < 1, return(0));
  K0_s = 100;
  wpol = (subst(fp, u, r2 + z) - subst(fp, u, r2)) / (v2^2);
  wpol = sum(j = 1, poldegree(wpol, z), polcoeff(wpol, j, z) * z^j);
  sh_p = Mod(1 + O(p^prec), Q);
  ish_p = Mod(1 + O(p^prec), Q);
  wp = Mod(1 + O(p^prec), Q);
  bpos = 1; bneg = 1;
  for (m = 1, K0_s,
    bpos = bpos * (1/2 - (m - 1)) / m;
    bneg = bneg * (-1/2 - (m - 1)) / m;
    wp = wp * wpol;
    if (poldegree(wp, z) > K0_s, wp = sum(j = 0, K0_s, polcoeff(wp, j, z) * z^j));
    sh_p += bpos * wp;
    ish_p += bneg * wp;
  );
  sgn_err = v1 + v2 * sum(k = 0, K0_s, polcoeff(sh_p, k, z) * del^k);
  sv = min_polmod_val(sgn_err, p);
  if (sv < 40, return(0));
  res = vector(g, i, 0 + O(p^prec));
  for (ii = 1, g,
    gi_p = (r2 + z)^(ii - 1) * ish_p;
    val_i = 0; dk = del;
    for (k = 0, K0_s,
      val_i += (polcoeff(gi_p, k, z) / (k + 1)) * dk;
      dk *= del;
    );
    res[ii] = trace(val_i * (-1 / (2 * v2)));
  );
  res;
}

j1_tiny_int(D, p, fp, prec) = {
  my(a, b, d, minva, a_int, F, n_fac, res, bal, K0,
     P, degP, bi, valsP, is_oo, T, T2, Tk, tr,
     ok_u0, P_mod, v0_pad, v0_bar, vb_bar, sgn, G, uk, af2,
     unram, used, fac_m, qm, b_mod, paired, upi, k1, k2, u1, u2);
  K0 = 150;
  a = D[1]; b = D[2]; d = poldegree(a, u);
  res = vector(g, i, 0 + O(p^prec));
  if (d == 0, return(res));
  if (padicprec(a, p) < 100 || padicprec(b, p) < 100, return(0));
  bal = vector(p, i, 0);
  unram = [];
  minva = vecmin(vector(d + 1, j, min_padic_val(polcoeff(a, j - 1, u), p)));
  if (minva < -100, return(0));
  a_int = if (minva < 0, a * p^(-minva), a);
  F = factorpadic(a_int, p, 200);
  n_fac = matsize(F)[1];
  for (fi = 1, n_fac,
    P = qpmonic(F[fi, 1]);
    degP = poldegree(P, u);
    if (F[fi, 2] != 1, return(0));
    bi = qpdivrem(b, P)[2];
    if (bi == 0, return(0));
    if (padicprec(P, p) < 80 || padicprec(bi, p) < 80, return(0));
    valsP = vector(degP + 1, j, min_padic_val(polcoeff(P, j - 1, u), p));
    is_oo = (vecmin(valsP) < 0);
    if (is_oo,
      if (poldegree(qpgcdext(P, bi)[1], u) > 0, return(0));
      T = Mod(u, P)^g / Mod(bi, P);
      if (min_padic_val(trace(T), p) < 1, return(0));
      T2 = T^2; Tk = T;
      for (j = 1, #I_oo_vecs[1],
        tr = trace(Tk);
        for (ii = 1, g, res[ii] += I_oo_vecs[ii][j] * tr);
        Tk *= T2;
      );
    ,
      if (degP == 2 && min_padic_val(polcoeff(bi, 1, u), p) < 0,
        af2 = aff2_tiny_int(P, bi, p, fp, prec);
        if (af2 == 0, return(0));
        for (ii = 1, g, res[ii] += af2[ii]);
      ,
        P_mod = sum(j = 0, degP, Mod(truncate(polcoeff(P, j, u)), p) * u^j);
        ok_u0 = -1;
        for (ui = 0, p - 1,
          if (P_mod == (u - Mod(ui, p))^degP, ok_u0 = ui; break);
        );
        if (ok_u0 >= 0,
          if (subst(f, u, Mod(ok_u0, p)) == 0, return(0));
          if (!issquare(subst(f, u, Mod(ok_u0, p))), return(0));
          v0_pad = sqrt(subst(f, u, ok_u0 + O(p^prec)));
          v0_bar = Mod(truncate(v0_pad), p);
          if (min_padic_val(polcoeff(bi, 0, u), p) < 0 || (poldegree(bi, u) >= 1 && min_padic_val(polcoeff(bi, 1, u), p) < 0), return(0));
          vb_bar = subst(sum(j = 0, poldegree(bi, u), Mod(truncate(polcoeff(bi, j, u)), p) * u^j), u, Mod(ok_u0, p));
          if (vb_bar == v0_bar, sgn = 1,
            if (vb_bar == -v0_bar, sgn = -1, return(0)));
          bal[ok_u0 + 1] += sgn * degP;
          G = make_aff_series(ok_u0, v0_pad, p, prec, K0);
          uk = Mod(u - ok_u0, P);
          for (k = 0, K0,
            tr = trace(uk);
            for (ii = 1, g, res[ii] += sgn * G[ii][k + 1] * tr);
            uk *= Mod(u - ok_u0, P);
          );
        ,
          fac_m = factor(P_mod);
          if (matsize(fac_m)[1] != 1, return(0));
          qm = fac_m[1, 1];
          if (fac_m[1, 2] == 2 && vecmin(vector(poldegree(bi, u) + 1, j, min_padic_val(polcoeff(bi, j - 1, u), p))) < 0,
            af2 = aff2_unram_int(P, bi, qm, p, fp, prec);
            if (af2 == 0, return(0));
            for (ii = 1, g, res[ii] += af2[ii]);
          ,
            if (fac_m[1, 2] != 1 || vecmin(vector(poldegree(bi, u) + 1, j, min_padic_val(polcoeff(bi, j - 1, u), p))) < 0,
              return(0));
            b_mod = sum(j = 0, poldegree(bi, u), Mod(truncate(polcoeff(bi, j, u)), p) * u^j) % qm;
            unram = concat(unram, [[P, bi, qm, b_mod]]);
          );
        );
      );
    );
  );
  for (ui = 0, p - 1, if (bal[ui + 1] != 0, return(0)));
  used = vector(#unram, i, 0);
  for (k1 = 1, #unram,
    if (used[k1], next);
    u1 = unram[k1]; paired = 0;
    for (k2 = k1 + 1, #unram,
      if (used[k2], next);
      u2 = unram[k2];
      if (u1[3] == u2[3] && (u1[4] + u2[4]) == 0,
        used[k1] = 1; used[k2] = 1; paired = 1;
        upi = unram_pair_int(u1[1], u1[2], u2[1], u2[2], u1[3], p, fp, prec);
        if (upi == 0, return(0));
        for (ii = 1, g, res[ii] += upi[ii]);
        break;
      );
    );
    if (!paired, return(0));
  );
  res;
}

coleman_div_try(label, D, m, p, fp, prec) = {
  my(ks, found, L1, L2, k1, k2, dk, Ik, Dv);
  ks = [1, 2, 3, 4, 6, 7, 8, 9, 11, 12, 13, 14, 16, 17, 18, 19, 21, 22, 23, 24];
  found = [];
  for (i = 1, #ks,
    my(k); k = ks[i];
    if (k % p == 0, next);
    Dv = jmul(k * m, D, fp);
    Ik = j1_tiny_int(Dv, p, fp, prec);
    if (Ik != 0,
      found = concat(found, [[k, vector(g, ii, Ik[ii] / (k * m))]]);
      if (#found >= 2, break);
    );
  );
  if (#found < 2, print("  ", label, ": <2 clean multiples (found ", #found, ")"); return(0));
  k1 = found[1][1]; L1 = found[1][2];
  k2 = found[2][1]; L2 = found[2][2];
  dk = vecmin(vector(g, ii, min_padic_val(L1[ii] - L2[ii], p)));
  print("  ", label, ": k=", [k1, k2], " self-check=", dk, " v_p(L)=", vector(g, ii, min_padic_val(L1[ii], p)));
  if (dk < 40, print("  ", label, ": self-check < 40!"); return(0));
  L1;
}

find_kernel_basis4(Lmat, g_dim, p, prec) = {
  my(best_v, best_piv, M, det, free_cols, basis, fi, fc, rhs, sol, w, mv, verr);
  best_v = 1000; best_piv = [];
  for (c1 = 1, g_dim, for (c2 = c1+1, g_dim, for (c3 = c2+1, g_dim, for (c4 = c3+1, g_dim,
    M = matrix(4, 4, i, j, Lmat[i, [c1, c2, c3, c4][j]]);
    det = matdet(M);
    if (min_padic_val(det, p) < best_v,
      best_v = min_padic_val(det, p); best_piv = [c1, c2, c3, c4];
    );
  ))));
  if (best_v >= 20, print("  rank < 4! best 4x4 minor v_p=", best_v); return(0));
  print("  best 4x4 minor (cols ", best_piv, ") v_p = ", best_v, " => rank(Lmat) = 4 PROVED!");
  M = matrix(4, 4, i, j, Lmat[i, best_piv[j]]);
  free_cols = [];
  for (c = 1, g_dim, if (!setsearch(Set(best_piv), c), free_cols = concat(free_cols, [c])));
  basis = [];
  for (fi = 1, #free_cols,
    fc = free_cols[fi];
    rhs = vector(4, i, -Lmat[i, fc])~;
    sol = matsolve(M, rhs);
    w = vector(g_dim, c, 0 + O(p^prec));
    w[fc] = 1 + O(p^prec);
    for (j = 1, 4, w[best_piv[j]] = sol[j]);
    mv = vecmin(vector(g_dim, c, min_padic_val(w[c], p)));
    w = vector(g_dim, c, w[c] * p^(-mv));
    verr = vecmin(vector(4, i, min_padic_val(sum(c = 1, g_dim, w[c] * Lmat[i, c]), p)));
    if (verr < 40, error(Str("kernel vector ", fi, " failed check: ", verr)));
    print("  w", fi, " min v_p(w.L)=", verr, "  v_p(w0,w7)=", [min_padic_val(w[1], p), min_padic_val(w[g_dim], p)]);
    basis = concat(basis, [w]);
  );
  basis;
}

\\ --- STEP 4 & 5: Coleman verification at p = 5, 7 ---
test_p(p) = {
  my(prec, fp, fmod, Jp, Dlist, names, Llist, L0, L0n, d_neg, up, vp, Dtiny, Itiny, G0, direct, d_dir,
     basis, wpts, apts, v_oo, v_0, ok_all, nL, Lmat, found_b);
  prec = 900;
  fp = f * (1 + O(p^prec));
  fmod = Mod(1, p) * f;
  Jp = subst(hyperellcharpoly(fmod), x, 1);
  print("\n============================================================");
  print("=== Genus-8 Coleman integration at p = ", p, " (#J=", Jp, ") ===");
  Dlist = [D0, D3, D6, D9, D18];
  names = ["D0", "D3", "D6", "D9", "D18"];
  Llist = [];
  for (i = 1, #Dlist,
    my(Di, Dip, mi, Li);
    Di = Dlist[i];
    Dip = [Di[1] * (1 + O(p^prec)), Di[2] * (1 + O(p^prec))];
    mi = jorder([Mod(1, p)*Di[1], Mod(1, p)*Di[2]], Jp, fmod);
    print("  ", names[i], " order mod ", p, " = ", mi);
    if (i == 1,
      L0 = coleman_div_try("D0", Dip, mi, p, fp, prec);
      if (L0 == 0, return(0));
      L0n = coleman_div_try("-D0", [Di[1]*(1+O(p^prec)), -Di[2]*(1+O(p^prec))], mi, p, fp, prec);
      if (L0n == 0, return(0));
      d_neg = vecmin(vector(g, ii, min_padic_val(L0[ii] + L0n[ii], p)));
      print("  self-check [-D0+D0] = ", d_neg);
      if (d_neg < 40, return(0));
      up = p + O(p^prec);
      vp = sqrt(subst(f, u, up));
      if (Mod(truncate(vp), p) != Mod(V0, p), vp = -vp);
      Dtiny = jadd([u - up, vp], [u + O(p^prec), -V0 + O(p^prec)], fp);
      Itiny = j1_tiny_int(Dtiny, p, fp, prec);
      G0 = make_aff_series(0, V0 + O(p^prec), p, prec, 150);
      direct = vector(g, ii, sum(k = 0, 150, G0[ii][k + 1] * up^(k + 1)));
      d_dir = vecmin(vector(g, ii, min_padic_val(Itiny[ii] - direct[ii], p)));
      print("  self-check [direct] = ", d_dir);
      if (d_dir < 40, return(0));
      Llist = concat(Llist, [[names[i], L0]]);
    ,
      Li = coleman_div_try(names[i], Dip, mi, p, fp, prec);
      if (Li != 0, Llist = concat(Llist, [[names[i], Li]]));
    );
  );
  nL = #Llist;
  print("  clean divisors integrated: ", nL, " -> ", vector(nL, i, Llist[i][1]));
  if (nL < 4, return(0));
  found_b = 0;
  for (i1 = 1, nL, for (i2 = i1+1, nL, for (i3 = i2+1, nL, for (i4 = i3+1, nL,
    my(sel);
    sel = [Llist[i1], Llist[i2], Llist[i3], Llist[i4]];
    print("  testing subset ", vector(4, k, sel[k][1]), "...");
    Lmat = matrix(4, g, i, j, sel[i][2][j]);
    basis = find_kernel_basis4(Lmat, g, p, prec);
    if (basis != 0, found_b = 1; break(4));
  ))));
  if (!found_b, return(0));

  print("\n=== Closing ALL residue disks of C_9(F_", p, ") ===");
  wpts = []; apts = [];
  for (ui = 0, p - 1,
    val = subst(f, u, Mod(ui, p));
    if (val == 0, wpts = concat(wpts, [ui]),
      if (issquare(val), apts = concat(apts, [ui])));
  );
  print("  C_9(F_", p, ") affine non-W u=", apts, "  W u=", wpts);

  v_oo = vecmin(vector(#basis, j, min_padic_val(basis[j][g], p)));
  v_0  = vecmin(vector(#basis, j, min_padic_val(basis[j][1], p)));
  print("  disk oo:        min v_p(c7) = ", v_oo, " => ", if(v_oo == 0, "PASS (ONLY oo)", "FAIL"));
  print("  disks (0,+-):   min v_p(c0) = ", v_0,  " => ", if(v_0  == 0, "PASS (ONLY (0,+-65536))", "FAIL"));
  ok_all = (v_oo == 0) && (v_0 == 0);
  if (#wpts > 0, print("  WARNING: W points present: ", wpts); return(0));

  for (ai = 1, #apts,
    my(ui, vb, ul, vl, mP, Iv, closed, reason, Ivec, dvec, vI, vd, vdet, rr, found_rep, ks_p, Ik_p, Dv_p);
    ui = apts[ai];
    if (ui == 0, next);
    vb = sqrt(subst(f, u, Mod(ui, p)));
    mP = jorder([Mod(1, p)*u - Mod(ui, p), vb], Jp, fmod);
    found_rep = 0;
    for (rr = 0, p - 1,
      ul = ui + rr * p + O(p^prec);
      vl = sqrt(subst(f, u, ul));
      if (Mod(truncate(vl), p) != vb, vl = -vl);
      ks_p = [1, 2, 3, 4, 6, 7, 8, 9, 11, 12];
      my(pts_ok); pts_ok = [];
      for (ki = 1, #ks_p,
        my(kk); kk = ks_p[ki];
        if (kk % p == 0, next);
        Dv_p = jmul(kk * mP, [u - ul, vl], fp);
        Ik_p = j1_tiny_int(Dv_p, p, fp, prec);
        if (Ik_p != 0,
          pts_ok = concat(pts_ok, [[kk, vector(g, ii, Ik_p[ii] / (kk * mP))]]);
          if (#pts_ok >= 2, break);
        );
      );
      if (#pts_ok >= 2,
        my(dk_p);
        dk_p = vecmin(vector(g, ii, min_padic_val(pts_ok[1][2][ii] - pts_ok[2][2][ii], p)));
        if (dk_p >= 40,
          Iv = pts_ok[1][2]; found_rep = 1;
          print("  P(", ui, " + ", rr, "*", p, "): k=", [pts_ok[1][1], pts_ok[2][1]], " self-check=", dk_p);
          break;
        );
      );
    );
    if (!found_rep, print("  no clean rep in disk u=", ui); return(0));
    Ivec = vector(#basis, j, sum(c = 1, g, basis[j][c] * Iv[c]));
    dvec = vector(#basis, j, sum(c = 1, g, basis[j][c] * ul^(c - 1)));
    closed = 0; reason = "";
    for (j = 1, #basis,
      vI = min_padic_val(Ivec[j], p); vd = min_padic_val(dvec[j], p);
      if (vI == 0 || (vI == 1 && vd >= 1),
        closed = 1; reason = Str("single w", j, " vI=", vI, " vd=", vd); break);
    );
    if (!closed,
      for (j1 = 1, #basis, for (j2 = j1 + 1, #basis,
        if (min_padic_val(Ivec[j1], p) >= 1 && min_padic_val(Ivec[j2], p) >= 1,
          vdet = min_padic_val(Ivec[j1]*dvec[j2] - Ivec[j2]*dvec[j1], p);
          if (vdet == 1,
            closed = 1; reason = Str("2-diff det (w", j1, ",w", j2, ") v_p(det)=1"); break(2));
        );
      ));
    );
    print("  disks (", ui, ",+-", lift(vb), "): vI=", vector(#basis, j, min_padic_val(Ivec[j], p)),
          " vd=", vector(#basis, j, min_padic_val(dvec[j], p)), " => ",
          if(closed, Str("NO-ZERO PASS! (", reason, ")"), "FAIL/POSSIBLE-ZERO"));
    if (!closed, ok_all = 0);
  );
  ok_all;
}

{
closed_primes = [];
for (pi = 1, 2,
  my(p); p = [5, 7][pi];
  if (test_p(p), closed_primes = concat(closed_primes, [p]));
  if (#closed_primes >= 1, break);
);
print("\n=================================================================");
if (#closed_primes >= 1,
  print("RESULT t9_coleman_rank4 PASS primes=", closed_primes, " GRH=1 (certify=0, K9 clgp=2) C9(Q)={oo,(0,65536),(0,-65536)}");
,
  print("RESULT t9_coleman_rank4 FAIL no closing prime in [5, 7]");
);
print("=================================================================");
}
quit;
