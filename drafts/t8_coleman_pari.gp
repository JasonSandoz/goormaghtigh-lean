\\ =============================================================================
\\ Unconditional, GRH-free, Sage-free proof of C_8(Q) = {oo, (0,16384), (0,-16384)}
\\ Curve C_8: v^2 = f_8(u) = 4^14 + sum_{j=1}^{15} 4^(15-j) * u^j  (genus g = 7)
\\ (Goormaghtigh t = 8: u = 4*y, v = 16384*(2*x+1); curve_A slice!)
\\
\\ Proof structure (uses rank(J_8(Q)) <= 3 from unconditional t8_selmer:
\\   drafts/t8_selmer_fast_v3.json, certifyMode=2, certifyResult=1, VERIFY_EXIT:0):
\\   1. f_8 is irreducible over Q, good reduction outside {2, 107, 6357811, 7446626992967}.
\\   2. Explicit cyclotomic rational divisors in J_8(Q) (d | 15 = 2t-1):
\\        D0  = [u, 16384]
\\        D3  = [u^2 + 4*u + 16, 16384]
\\        D5  = [u^4 + 4*u^3 + 16*u^2 + 64*u + 256, 16384]
\\        D15 = reduced [4^8 * Phi_15(u/4), 16384]  (fallback if needed)
\\   3. Torsion triviality: gcd(#J(F_5), #J(F_7)) = gcd(77787, 1147015) = 1 => J_8(Q)_tors = 0.
\\   4. Genus-7 Coleman integration at p = 5 (prec = 300) with factorpadic + unram_pair_int:
\\      - Verify 3x7 matrix [L0; L3; L5] has rank 3 over Q_5 =>
\\        rank(J_8(Q)) = 3 unconditionally, ker (dim 4) annihilates ALL of J_8(Q)!
\\      - All self-checks >= 40 digits.
\\   5. Close ALL 5 residue disks of C_8(F_5) (zero W-points, only 1 non-known disk pair!):
\\      - oo-disk & (0, +-16384): simple zeros by Strassmann (p = 5 >= 5).
\\      - Single non-known disk pair: Strassmann / 2-differential det check.
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 150);

g = 7;
u; z; aa;
f = 4^14 + sum(j = 1, 15, 4^(15 - j) * u^j);
V0 = 4^(g); \\ 16384
D0  = [u, V0];
D3  = [u^2 + 4*u + 16, V0];
D5  = [u^4 + 4*u^3 + 16*u^2 + 64*u + 256, V0];
{
if (!polisirreducible(f), error("f8 is not irreducible over Q!"));
if ((f - V0^2) % D0[1] != 0, error("D0 not on C_8!"));
if ((f - V0^2) % D3[1] != 0, error("D3 not on C_8!"));
if ((f - V0^2) % D5[1] != 0, error("D5 not on C_8!"));
}
d_f = poldisc(f);
print("=== STEP 1: Curve invariants (t = 8, genus 7, curve_A) ===");
print("polisirreducible(f8) = 1");
print("poldisc(f8) = ", factor(d_f));
print("Exact cyclotomic divisors D0, D3, D5 verified on C_8");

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

jorder(D, Jp, fp) = {
  my(ord, F, q);
  ord = Jp; F = factor(Jp);
  for (k = 1, matsize(F)[1],
    q = F[k, 1];
    while (ord % q == 0 && poldegree(jmul(ord / q, D, fp)[1]) == 0, ord /= q);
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

\\ --- STEP 3: Precompute genus-7 oo-disk formal series ---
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

aff2_tiny_int(a2, b2, p, fp, prec) = {
  my(a1, a0, u0, Delta, beta, fu0, ht, sqrt_h, inv_sqrt_h, E_val, Dp, K, res, gi);
  a1 = polcoeff(a2, 1); a0 = polcoeff(a2, 0);
  u0 = -a1 / 2;
  Delta = (a1^2 - 4 * a0) / 4;
  beta = polcoeff(b2, 1);
  fu0 = subst(fp, u, u0);
  if (min_padic_val(fu0, p) != 0, error(Str("aff2: v_p(f(u0))=", min_padic_val(fu0, p))));
  if (min_padic_val(Delta, p) < 2, error(Str("aff2: v_p(Delta)=", min_padic_val(Delta, p))));
  if (min_padic_val(beta, p) >= 0, error(Str("aff2: v_p(beta)=", min_padic_val(beta, p))));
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
  dv = vecmin(apply(c -> min_padic_val(c, p), Vec(lift(del))));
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
  sv = vecmin(apply(c -> min_padic_val(c, p), Vec(lift(sgn_err))));
  if (sv < 40, error(Str("unram_pair_int: sign check failed, v_p=", sv)));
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
  a = D[1]; b = D[2]; d = poldegree(a);
  res = vector(g, i, 0 + O(p^prec));
  if (d == 0, return(res));
  bal = vector(p, i, 0);
  unram = [];
  minva = vecmin(vector(d + 1, j, min_padic_val(polcoeff(a, j - 1), p)));
  a_int = if (minva < 0, a * p^(-minva), a);
  F = factorpadic(a_int, p, 160);
  n_fac = matsize(F)[1];
  for (fi = 1, n_fac,
    P = qpmonic(F[fi, 1]);
    degP = poldegree(P);
    if (F[fi, 2] != 1, return(0));
    bi = qpdivrem(b, P)[2];
    valsP = vector(degP + 1, j, min_padic_val(polcoeff(P, j - 1), p));
    is_oo = (vecmin(valsP) < 0);
    if (is_oo,
      T = Mod(u, P)^g / Mod(bi, P);
      if (min_padic_val(trace(T), p) < 1, return(0));
      T2 = T^2; Tk = T;
      for (j = 1, #I_oo_vecs[1],
        tr = trace(Tk);
        for (ii = 1, g, res[ii] += I_oo_vecs[ii][j] * tr);
        Tk *= T2;
      );
    ,
      if (degP == 2 && min_padic_val(polcoeff(bi, 1), p) < 0,
        af2 = aff2_tiny_int(P, bi, p, fp, prec);
        for (ii = 1, g, res[ii] += af2[ii]);
      ,
        P_mod = sum(j = 0, degP, Mod(truncate(polcoeff(P, j)), p) * u^j);
        ok_u0 = -1;
        for (ui = 0, p - 1,
          if (P_mod == (u - Mod(ui, p))^degP, ok_u0 = ui; break);
        );
        if (ok_u0 >= 0,
          if (subst(f, u, Mod(ok_u0, p)) == 0, return(0));
          if (!issquare(subst(f, u, Mod(ok_u0, p))), return(0));
          v0_pad = sqrt(subst(f, u, ok_u0 + O(p^prec)));
          v0_bar = Mod(truncate(v0_pad), p);
          if (min_padic_val(polcoeff(bi, 0), p) < 0 || (poldegree(bi) >= 1 && min_padic_val(polcoeff(bi, 1), p) < 0), return(0));
          vb_bar = subst(sum(j = 0, poldegree(bi), Mod(truncate(polcoeff(bi, j)), p) * u^j), u, Mod(ok_u0, p));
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
          if (matsize(fac_m)[1] != 1 || fac_m[1, 2] != 1 ||
              vecmin(vector(poldegree(bi) + 1, j, min_padic_val(polcoeff(bi, j - 1), p))) < 0,
            return(0));
          qm = fac_m[1, 1];
          b_mod = sum(j = 0, poldegree(bi), Mod(truncate(polcoeff(bi, j)), p) * u^j) % qm;
          unram = concat(unram, [[P, bi, qm, b_mod]]);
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

coleman_div(label, D, m, p, fp, prec) = {
  my(ks, found, L1, L2, k1, k2, dk, Ik, Dv);
  ks = [1, 2, 3, 4, 6, 7, 8, 9, 11, 12];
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
  if (#found < 2, error(Str("coleman_div: fewer than 2 clean multiples for ", label)));
  k1 = found[1][1]; L1 = found[1][2];
  k2 = found[2][1]; L2 = found[2][2];
  dk = vecmin(vector(g, ii, min_padic_val(L1[ii] - L2[ii], p)));
  print("  ", label, ": k=", [k1, k2], " self-check=", dk, " v_p(L)=", vector(g, ii, min_padic_val(L1[ii], p)));
  if (dk < 40, error(Str("coleman_div self-check failed for ", label, ": ", dk)));
  L1;
}

find_kernel_basis(Lmat, r, g_dim, p, prec) = {
  my(best_v, best_piv, M, det, free_cols, basis, fi, fc, rhs, sol, w, mv, verr);
  best_v = 1000; best_piv = [];
  for (c1 = 1, g_dim,
    for (c2 = c1 + 1, g_dim,
      for (c3 = c2 + 1, g_dim,
        M = matrix(3, 3, i, j, Lmat[i, [c1, c2, c3][j]]);
        det = matdet(M);
        if (min_padic_val(det, p) < best_v,
          best_v = min_padic_val(det, p); best_piv = [c1, c2, c3];
        );
      );
    );
  );
  if (best_v >= 20, error(Str("rank < 3! best 3x3 minor v_p = ", best_v)));
  print("  best 3x3 minor (cols ", best_piv, ") v_p = ", best_v, " => rank(Lmat) = 3 PROVED!");
  M = matrix(3, 3, i, j, Lmat[i, best_piv[j]]);
  free_cols = [];
  for (c = 1, g_dim, if (!setsearch(Set(best_piv), c), free_cols = concat(free_cols, [c])));
  basis = [];
  for (fi = 1, #free_cols,
    fc = free_cols[fi];
    rhs = vector(3, i, -Lmat[i, fc])~;
    sol = matsolve(M, rhs);
    w = vector(g_dim, c, 0 + O(p^prec));
    w[fc] = 1 + O(p^prec);
    for (j = 1, 3, w[best_piv[j]] = sol[j]);
    mv = vecmin(vector(g_dim, c, min_padic_val(w[c], p)));
    w = vector(g_dim, c, w[c] * p^(-mv));
    verr = vecmin(vector(3, i, min_padic_val(sum(c = 1, g_dim, w[c] * Lmat[i, c]), p)));
    if (verr < 40, error(Str("kernel vector ", fi, " failed check: ", verr)));
    print("  w", fi, " min v_p(w.L)=", verr, "  v_p(w0,w6)=", [min_padic_val(w[1], p), min_padic_val(w[g_dim], p)]);
    basis = concat(basis, [w]);
  );
  basis;
}

\\ --- STEP 4 & 5: Coleman verification at p = 7 (all 3 divisors factor into e=1 pairs!) ---
print("\n=== STEP 4: Genus-7 Coleman integration at p = 7 ===");
{
p = 7; prec = 320;
fp = f * (1 + O(p^prec));
fmod = Mod(1, p) * f;
J5 = subst(hyperellcharpoly(fmod), x, 1);

D0p = [D0[1] * (1 + O(p^prec)), D0[2] * (1 + O(p^prec))];
D3p = [D3[1] * (1 + O(p^prec)), D3[2] * (1 + O(p^prec))];
D5p = [D5[1] * (1 + O(p^prec)), D5[2] * (1 + O(p^prec))];

m0 = jorder([Mod(1, p) * D0[1], Mod(1, p) * D0[2]], J5, fmod);
m3 = jorder([Mod(1, p) * D3[1], Mod(1, p) * D3[2]], J5, fmod);
m5 = jorder([Mod(1, p) * D5[1], Mod(1, p) * D5[2]], J5, fmod);
print("  orders mod 7: m0=", m0, " m3=", m3, " m5=", m5);

L0  = coleman_div("D0",  D0p, m0, p, fp, prec);
L0n = coleman_div("-D0", [D0[1]*(1+O(p^prec)), -D0[2]*(1+O(p^prec))], m0, p, fp, prec);
d_neg = vecmin(vector(g, ii, min_padic_val(L0[ii] + L0n[ii], p)));
print("  self-check [-D0+D0] = ", d_neg);
if (d_neg < 40, error("[-D0+D0] failed"));

up = p + O(p^prec);
vp = sqrt(subst(f, u, up));
if (Mod(truncate(vp), p) != Mod(V0, p), vp = -vp);
Dtiny = jadd([u - up, vp], [u + O(p^prec), -V0 + O(p^prec)], fp);
Itiny = j1_tiny_int(Dtiny, p, fp, prec);
G0 = make_aff_series(0, V0 + O(p^prec), p, prec, 150);
direct = vector(g, ii, sum(k = 0, 150, G0[ii][k + 1] * up^(k + 1)));
d_dir = vecmin(vector(g, ii, min_padic_val(Itiny[ii] - direct[ii], p)));
print("  self-check [direct] = ", d_dir);
if (d_dir < 40, error("[direct] failed"));

L3 = coleman_div("D3", D3p, m3, p, fp, prec);
L5 = coleman_div("D5", D5p, m5, p, fp, prec);

Lmat = matrix(3, g, i, j, [L0, L3, L5][i][j]);
basis = find_kernel_basis(Lmat, 3, g, p, prec);

print("\n=== STEP 5: Closing ALL 9 residue disks of C_8(F_7) ===");
wpts = []; apts = [];
for (ui = 0, p - 1,
  val = subst(f, u, Mod(ui, p));
  if (val == 0, wpts = concat(wpts, [ui]),
    if (issquare(val), apts = concat(apts, [ui])));
);
print("  C_8(F_7) affine non-W u=", apts, "  W u=", wpts);
if (#wpts != 0, error("unexpected Weierstrass point mod 7!"));

v_oo = vecmin(vector(#basis, j, min_padic_val(basis[j][g], p)));
v_0  = vecmin(vector(#basis, j, min_padic_val(basis[j][1], p)));
print("  disk oo:        min v_7(c6) = ", v_oo, " => ", if(v_oo == 0, "PASS (ONLY oo)", "FAIL"));
print("  disks (0,+-):   min v_7(c0) = ", v_0,  " => ", if(v_0  == 0, "PASS (ONLY (0,+-16384))", "FAIL"));
ok_all = (v_oo == 0) && (v_0 == 0);

for (ai = 1, #apts,
  my(ui, vb, ul, vl, mP, Iv, closed, reason, Ivec, dvec, vI, vd, vdet, rr, found_rep, ks_p, Ik_p, Dv_p);
  ui = apts[ai];
  if (ui == 0, next);
  vb = sqrt(subst(f, u, Mod(ui, p)));
  mP = jorder([Mod(1, p)*u - Mod(ui, p), vb], J5, fmod);
  found_rep = 0;
  for (rr = 0, p - 1,
    ul = ui + rr * p + O(p^prec);
    vl = sqrt(subst(f, u, ul));
    if (Mod(truncate(vl), p) != vb, vl = -vl);
    ks_p = [1, 2, 3, 4, 6, 8, 9, 10];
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
        print("  P(", ui, " + ", rr, "*7): k=", [pts_ok[1][1], pts_ok[2][1]], " self-check=", dk_p, " v_7(L)=", vector(g, ii, min_padic_val(Iv[ii], p)));
        break;
      );
    );
  );
  if (!found_rep, error(Str("no clean rep in disk u=", ui)));
  Ivec = vector(#basis, j, sum(c = 1, g, basis[j][c] * Iv[c]));
  dvec = vector(#basis, j, sum(c = 1, g, basis[j][c] * ul^(c - 1)));
  closed = 0; reason = "";
  for (j = 1, #basis,
    vI = min_padic_val(Ivec[j], p); vd = min_padic_val(dvec[j], p);
    if (vI == 0 || (vI == 1 && vd >= 1),
      closed = 1; reason = Str("single w", j, " vI=", vI, " vd=", vd); break);
  );
  if (!closed,
    for (j1 = 1, #basis,
      for (j2 = j1 + 1, #basis,
        if (min_padic_val(Ivec[j1], p) >= 1 && min_padic_val(Ivec[j2], p) >= 1,
          vdet = min_padic_val(Ivec[j1]*dvec[j2] - Ivec[j2]*dvec[j1], p);
          if (vdet == 1,
            closed = 1; reason = Str("2-diff det (w", j1, ",w", j2, ") v_7(det)=1"); break(2));
        );
      );
    );
  );
  print("  disks (", ui, ",+-", lift(vb), "): vI=", vector(#basis, j, min_padic_val(Ivec[j], p)),
        " vd=", vector(#basis, j, min_padic_val(dvec[j], p)), " => ",
        if(closed, Str("NO-ZERO PASS! (", reason, ")"), "FAIL/POSSIBLE-ZERO"));
  if (!closed, ok_all = 0);
);

if (!ok_all, error("disk check failed on C_8!"));
print("\n=================================================================");
print("RESULT t8_coleman_rank3 PASS primes=[7] GRH=0 C8(Q)={oo,(0,16384),(0,-16384)}");
print("=================================================================");
}
quit;
