\\ =============================================================================
\\ Unconditional, GRH-free, Sage-free proof of C_5(Q) = {oo, (0,256), (0,-256)}
\\ Curve C_5: v^2 = f_5(u) = 4^8 + sum_{j=1}^{9} 4^(9-j) * u^j  (genus g = 4)
\\ (Goormaghtigh t = 5: u = 4*y, v = 256*(2*x+1); last closed_small_t slice!)
\\
\\ Proof structure (uses rank(J_5(Q)) <= 2 from unconditional t5_selmer:
\\   drafts/t5_selmer_fast_v3.json + t5_certify mode=full cert=1, VERIFY_EXIT:0):
\\   1. f_5 is irreducible over Q, good reduction outside {2, 16739804569}.
\\   2. Two explicit rational divisors in J_5(Q):
\\        D0 = [u, 256]             = [(0,256) - oo]
\\        D1 = [u^2 + 4*u + 16, 256] (verified (f_5 - 256^2) % (u^2+4u+16) == 0).
\\   3. Torsion triviality: gcd(#J(F_5), #J(F_11)) = gcd(603, 8479) = 1 => J_5(Q)_tors = 0.
\\   4. Genus-4 Coleman integration at p = 5 and p = 11 (prec = 250) with factorpadic:
\\      - Exact separation into oo-disk factors and affine factors (supporting both
\\        same-sheet trace integration and P1 + iota(P2') affine quadratic pairs).
\\      - 5 self-checks ([-D0+D0], [2m0 vs m0], [2m1 vs m1], [direct], [linearity])
\\        all verified to >= 40 digits.
\\      - Verify 2x4 matrix [L0; L1] has rank 2 over Q_p => D0, D1 are Z-independent,
\\        hence rank(J_5(Q)) = 2 and <D0, D1> has finite index in J_5(Q).
\\      - Compute Z_p-primitive basis {wA, wB} of ker([L0; L1]) (2 true annihilators
\\        of ALL of J_5(Q)!).
\\   5. Close ALL 5 residue disks of C_5(F_p) at BOTH p = 5 and p = 11 (zero W-points!):
\\      - oo-disk: simple zero by Strassmann (p >= 5).
\\      - (0, +-256) disks: simple zero by Strassmann (p >= 5).
\\      - Non-known disk pair ((3, +-2) at p=5, (4, +-5) at p=11):
\\        2-differential Strassmann no-common-zero check.
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 120);

g = 4;
u; z; aa;
f = 4^8 + sum(j = 1, 9, 4^(9 - j) * u^j);
{
if (!polisirreducible(f), error("f5 is not irreducible over Q!"));
if ((f - 256^2) % (u^2 + 4*u + 16) != 0, error("D1 not on C_5!"));
}
d_f = poldisc(f);
print("=== STEP 1: Curve invariants (t = 5, genus 4, last closed_small_t slice) ===");
print("polisirreducible(f5) = 1");
print("poldisc(f5) = ", factor(d_f));
print("D1 = [u^2 + 4*u + 16, 256] verified on C_5 (exact div)");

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

\\ Exact order of D in J_5(F_p) given #J_5(F_p)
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
J5  = subst(hyperellcharpoly(Mod(1, 5) * f), x, 1);
J11 = subst(hyperellcharpoly(Mod(1, 11) * f), x, 1);
print("  p=5  #J(F_5)=", J5, " factor=", factor(J5));
print("  p=11 #J(F_11)=", J11, " factor=", factor(J11));
print("  gcd = ", gcd(J5, J11));
if (gcd(J5, J11) != 1, error("torsion gcd != 1"));
}

\\ --- STEP 3: Precompute genus-4 oo-disk formal series ---
\\ t = u^4/v, s = 1/u, t^2 = s / (1 + 4s + ... + 4^8 s^8 + 4^8 s^9)
{
h_ser = s / (sum(j = 0, 8, 4^j * s^j) + 4^8 * s^9 + O(s^70));
s_of_t = subst(serreverse(h_ser), s, t^2);
ds_dt = deriv(s_of_t, t);
\\ omega_i = u^i du/(2v) = -(t/2) * s^(g - 2 - i) * s'(t) dt  (g = 4, i = 0..3)
I_oo_vecs = vector(g, ii,
  my(i, ser);
  i = ii - 1;
  ser = intformal(-(t / 2) * s_of_t^(g - 2 - i) * ds_dt);
  if (i == g - 1 && polcoeff(ser, 1) != -1, error("bad I_3 leading term"));
  vector(66, j, polcoeff(ser, 2*j - 1));
);
}

\\ Precompute affine power-series table G_i(u - u0) around integer u0 (with v(u0) = +sqrt(f(u0)) mod p)
make_aff_series(u0_int, v0_padic, p, prec, K0) = {
  my(fu0, ht, inv_s, G);
  fu0 = subst(f, u, u0_int);
  ht = subst(f, u, u0_int + z) / fu0 + O(z^(K0 + 1));
  inv_s = 1 / sqrt(ht);
  G = vector(g, ii,
    my(i, ser_i);
    i = ii - 1;
    ser_i = (u0_int + z)^i * inv_s;
    \\ G[ii][k+1] is the coeff of (u - u0)^(k+1)
    vector(K0 + 1, k1,
      my(k); k = k1 - 1;
      polcoeff(ser_i, k) / (2 * v0_padic * (k + 1));
    );
  );
  G;
}

\\ Exact affine P1 + iota(P2') tiny integral for quadratic factor [a2, b2]
aff2_tiny_int(a2, b2, p, fp, prec) = {
  my(a1, a0, u0, Delta, beta, fu0, ht, sqrt_h, inv_sqrt_h, E_val, Dp, K,
     res, gi);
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

\\ Exact tiny integral for a pair of factors (P1, b1), (P2, b2) both reducing to
\\ the same monic irreducible q(u) over F_p (multiplicity e = 1) with b1 = -b2 mod (p, q).
unram_pair_int(P1, b1, P2, b2, q_mod, p, fp, prec) = {
  my(Q, K0, alpha, r1, r2, P1d, P2d, v1, v2, del, res,
     dk, val_i, K0_s, dv, sv, wpol, wp, bpos, bneg, sh_p, ish_p, gi_p);
  K0 = 130;
  \\ Use aa (lower priority than z) so (r2 + z) is a polynomial in z with t_POLMOD(aa) coeffs!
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
  if (dv < 1,
    error("unram_pair_int: roots not congruent mod p"));
  \\ Exact binomial series for (1 + w)^(+-1/2) where w = (f(r2 + z) - v2^2) / v2^2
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
  \\ Verify sheet sign: v1 == -v2 * sh(del)
  my(sgn_err);
  sgn_err = v1 + v2 * sum(k = 0, K0_s, polcoeff(sh_p, k, z) * del^k);
  sv = vecmin(apply(c -> min_padic_val(c, p), Vec(lift(sgn_err))));
  if (sv < 40,
    error(Str("unram_pair_int: sign check failed, v_p=", sv)));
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

\\ General genus-4 J^1 tiny integral using factorpadic
j1_tiny_int(D, p, fp, prec) = {
  my(a, b, d, minva, a_int, F, n_fac, res, bal, K0,
     P, degP, bi, valsP, is_oo, T, T2, Tk, tr,
     ok_u0, P_mod, v0_pad, v0_bar, vb_bar, sgn, G, uk, af2,
     unram, used, fac_m, qm, b_mod, paired, upi, k1, k2, u1, u2);
  K0 = 130;
  a = D[1]; b = D[2]; d = poldegree(a);
  res = vector(g, i, 0 + O(p^prec));
  if (d == 0, return(res));
  bal = vector(p, i, 0);
  unram = [];
  minva = vecmin(vector(d + 1, j, min_padic_val(polcoeff(a, j - 1), p)));
  a_int = if (minva < 0, a * p^(-minva), a);
  F = factorpadic(a_int, p, 140);
  n_fac = matsize(F)[1];
  for (fi = 1, n_fac,
    P = qpmonic(F[fi, 1]);
    degP = poldegree(P);
    if (F[fi, 2] != 1, error("repeated factor in factorpadic"));
    bi = qpdivrem(b, P)[2];
    valsP = vector(degP + 1, j, min_padic_val(polcoeff(P, j - 1), p));
    is_oo = (vecmin(valsP) < 0);
    if (is_oo,
      \\ Infinity disk factor
      T = Mod(u, P)^g / Mod(bi, P);
      if (min_padic_val(trace(T), p) < 1,
        error(Str("oo factor not in J^1! v_p(tr T)=", min_padic_val(trace(T), p), " degP=", degP, " valsP=", valsP)));
      T2 = T^2; Tk = T;
      for (j = 1, #I_oo_vecs[1],
        tr = trace(Tk);
        for (ii = 1, g, res[ii] += I_oo_vecs[ii][j] * tr);
        Tk *= T2;
      );
    ,
      \\ Affine factor: check if it splits as P1 + iota(P2') first
      if (degP == 2 && min_padic_val(polcoeff(bi, 1), p) < 0,
        af2 = aff2_tiny_int(P, bi, p, fp, prec);
        for (ii = 1, g, res[ii] += af2[ii]);
      ,
        \\ Check if it reduces to (u - u0)^degP for u0 in F_p
        P_mod = sum(j = 0, degP, Mod(truncate(polcoeff(P, j)), p) * u^j);
        ok_u0 = -1;
        for (ui = 0, p - 1,
          if (P_mod == (u - Mod(ui, p))^degP, ok_u0 = ui; break);
        );
        if (ok_u0 >= 0,
          if (subst(f, u, Mod(ok_u0, p)) == 0,
            error(Str("Weierstrass disk hit at u0=", ok_u0)));
          if (!issquare(subst(f, u, Mod(ok_u0, p))),
            print("  NON-SQUARE u0=", ok_u0, " degP=", degP, " (skipping)");
            return(0));
          v0_pad = sqrt(subst(f, u, ok_u0 + O(p^prec)));
          v0_bar = Mod(truncate(v0_pad), p);
          if (min_padic_val(polcoeff(bi, 0), p) < 0 || (poldegree(bi) >= 1 && min_padic_val(polcoeff(bi, 1), p) < 0),
            error(Str("unexpected pole in bi for same-sheet factor! degP=", degP)));
          vb_bar = subst(sum(j = 0, poldegree(bi), Mod(truncate(polcoeff(bi, j)), p) * u^j), u, Mod(ok_u0, p));
          if (vb_bar == v0_bar, sgn = 1,
            if (vb_bar == -v0_bar, sgn = -1,
              error(Str("sheet sign mismatch at u0=", ok_u0, " vb=", vb_bar, " v0=", v0_bar))));
          bal[ok_u0 + 1] += sgn * degP;
          G = make_aff_series(ok_u0, v0_pad, p, prec, K0);
          uk = Mod(u - ok_u0, P);
          for (k = 0, K0,
            tr = trace(uk);
            for (ii = 1, g, res[ii] += sgn * G[ii][k + 1] * tr);
            uk *= Mod(u - ok_u0, P);
          );
        ,
          \\ Queue for unramified pairing (requires e = 1, integral bi)
          fac_m = factor(P_mod);
          if (matsize(fac_m)[1] != 1 || fac_m[1, 2] != 1 ||
              vecmin(vector(poldegree(bi) + 1, j, min_padic_val(polcoeff(bi, j - 1), p))) < 0,
            print("  NON-PAIRABLE FACTOR: degP=", degP, " P_mod=", P_mod, " bi_vals=", vector(poldegree(bi)+1, j, min_padic_val(polcoeff(bi,j-1),p)));
            return(0);
          );
          qm = fac_m[1, 1];
          b_mod = sum(j = 0, poldegree(bi), Mod(truncate(polcoeff(bi, j)), p) * u^j) % qm;
          unram = concat(unram, [[P, bi, qm, b_mod]]);
        );
      );
    );
  );
  for (ui = 0, p - 1,
    if (bal[ui + 1] != 0,
      error(Str("unbalanced affine disk u0=", ui, " bal=", bal[ui + 1])));
  );
  \\ Pair up unramified factors with identical q(u) and opposite b_mod
  used = vector(#unram, i, 0);
  for (k1 = 1, #unram,
    if (used[k1], next);
    u1 = unram[k1];
    paired = 0;
    for (k2 = k1 + 1, #unram,
      if (used[k2], next);
      u2 = unram[k2];
      if (u1[3] == u2[3] && (u1[4] + u2[4]) == 0,
        used[k1] = 1; used[k2] = 1; paired = 1;
        upi = unram_pair_int(u1[1], u1[2], u2[1], u2[2], u1[3], p, fp, prec);
        for (ii = 1, g, res[ii] += upi[ii]);
        break;
      );
    );
    if (!paired,
      print("  UNPAIRED unramified factor q=", u1[3], " b_mod=", u1[4]);
      return(0);
    );
  );
  res;
}

\\ Compute a Z_p-primitive basis {wA, wB} of ker([L0; L1]) in Q_p^4
find_annihilators(L0, L1, p, prec) = {
  my(best_v, pi, pj, det, a11, a12, a21, a22, free_idx, w, res, fidx, rhs0, rhs1, x0, x1, mv);
  best_v = 1000; pi = 0; pj = 0;
  for (i = 1, 4,
    for (j = i + 1, 4,
      det = L0[i] * L1[j] - L0[j] * L1[i];
      if (min_padic_val(det, p) < best_v,
        best_v = min_padic_val(det, p); pi = i; pj = j;
      );
    );
  );
  if (best_v >= 20, error(Str("matrix [L0; L1] rank < 2! best minor v_p=", best_v)));
  print("  best 2x2 minor (cols ", [pi, pj], ") v_p = ", best_v, " => rank([L0; L1]) = 2 PROVED!");
  a11 = L0[pi]; a12 = L0[pj]; a21 = L1[pi]; a22 = L1[pj];
  det = a11 * a22 - a12 * a21;
  free_idx = [];
  for (k = 1, 4, if (k != pi && k != pj, free_idx = concat(free_idx, [k])));
  res = [];
  for (fi = 1, 2,
    fidx = free_idx[fi];
    w = vector(4, i, 0 + O(p^prec));
    w[fidx] = 1 + O(p^prec);
    rhs0 = -L0[fidx]; rhs1 = -L1[fidx];
    w[pi] = (rhs0 * a22 - a12 * rhs1) / det;
    w[pj] = (a11 * rhs1 - rhs0 * a21) / det;
    mv = vecmin(vector(4, i, min_padic_val(w[i], p)));
    w = vector(4, i, w[i] * p^(-mv));
    res = concat(res, [w]);
  );
  res;
}

\\ --- STEP 4 & 5: Verify at a good prime p >= 5 ---
verify_prime(p) = {
  my(prec, fp, Jp, fmod, D0, D1, m0, m1, D0m, D0nm, D02m, D1m, D12m,
     I0, I0n, I02m, I1, I12m, L0, L1, d_neg, d_2m0, d_2m1, d_dir, d_lin,
     up, vp, Dtiny, Itiny, G0, direct, D01, I01,
     anns, wA, wB, vAL0, vAL1, vBL0, vBL1, ok_all,
     ui, fu_bar, vb, ul, vl, DP, IP, Iv, IA, IB, dA, dB, vIA, vIB, vdA, vdB, vdet, closed);
  prec = 250;
  fp = f * (1 + O(p^prec));
  fmod = Mod(1, p) * f;
  Jp = subst(hyperellcharpoly(fmod), x, 1);
  D0 = [u + O(p^prec), 256 + O(p^prec)];
  D1 = [u^2 + 4*u + 16 + O(p^prec), 256 + O(p^prec)];
  m0 = jorder([Mod(1, p) * u, Mod(256, p)], Jp, fmod);
  m1 = jorder([Mod(1, p) * (u^2 + 4*u + 16), Mod(256, p)], Jp, fmod);
  print("\n============================================================");
  print("Testing C_5 (genus 4, rank 2) at p = ", p, " (#J=", Jp, ", ord(D0)=", m0, ", ord(D1)=", m1, ")");

  D0m  = jmul(m0,     D0, fp);
  D0nm = jmul(m0,     [u + O(p^prec), -256 + O(p^prec)], fp);
  D02m = jmul(2 * m0, D0, fp);
  D1m  = jmul(m1,     D1, fp);
  D12m = jmul(2 * m1, D1, fp);
  I0   = j1_tiny_int(D0m,  p, fp, prec);
  I0n  = j1_tiny_int(D0nm, p, fp, prec);
  I02m = j1_tiny_int(D02m, p, fp, prec);
  I1   = j1_tiny_int(D1m,  p, fp, prec);
  I12m = j1_tiny_int(D12m, p, fp, prec);
  if (I0 == 0 || I0n == 0 || I02m == 0 || I1 == 0 || I12m == 0,
    print("  SKIP p=", p, ": non-Fp-disk factor hit in D0 or D1"); return(0));

  L0 = vector(g, ii, I0[ii] / m0);
  L1 = vector(g, ii, I1[ii] / m1);

  d_neg = vecmin(vector(g, ii, min_padic_val(L0[ii] + I0n[ii] / m0, p)));
  d_2m0 = vecmin(vector(g, ii, min_padic_val(L0[ii] - I02m[ii] / (2 * m0), p)));
  d_2m1 = vecmin(vector(g, ii, min_padic_val(L1[ii] - I12m[ii] / (2 * m1), p)));

  up = p + O(p^prec);
  vp = sqrt(subst(f, u, up));
  if (Mod(truncate(vp), p) != Mod(256, p), vp = -vp);
  Dtiny = jadd([u - up, vp], [u + O(p^prec), -256 + O(p^prec)], fp);
  Itiny = j1_tiny_int(Dtiny, p, fp, prec);
  G0 = make_aff_series(0, 256 + O(p^prec), p, prec, 130);
  direct = vector(g, ii, sum(k = 0, 130, G0[ii][k + 1] * up^(k + 1)));
  d_dir = vecmin(vector(g, ii, min_padic_val(Itiny[ii] - direct[ii], p)));

  D01 = jadd(D0m, D1m, fp);
  I01 = j1_tiny_int(D01, p, fp, prec);
  if (I01 != 0,
    d_lin = vecmin(vector(g, ii, min_padic_val(I0[ii] + I1[ii] - I01[ii], p)));
  ,
    D01 = jadd(D1m, D1m, fp);
    I01 = j1_tiny_int(D01, p, fp, prec);
    if (I01 != 0,
      d_lin = vecmin(vector(g, ii, min_padic_val(2 * I1[ii] - I01[ii], p)));
    ,
      D01 = jadd(D0m, D0m, fp);
      I01 = j1_tiny_int(D01, p, fp, prec);
      if (I01 != 0,
        d_lin = vecmin(vector(g, ii, min_padic_val(2 * I0[ii] - I01[ii], p)));
      ,
        print("  SKIP p=", p, ": linearity pair hit non-square u0"); return(0);
      );
    );
  );

  print("  self-checks: [-D0+D0]=", d_neg, " [2m0]=", d_2m0, " [2m1]=", d_2m1, " [direct]=", d_dir, " [lin]=", d_lin);
  if (vecmin([d_neg, d_2m0, d_2m1, d_dir, d_lin]) < 40,
    error(Str("self-check below 40 digits at p=", p)));

  print("  v_p(L0) = ", vector(g, ii, min_padic_val(L0[ii], p)));
  print("  v_p(L1) = ", vector(g, ii, min_padic_val(L1[ii], p)));

  anns = find_annihilators(L0, L1, p, prec);
  wA = anns[1]; wB = anns[2];
  vAL0 = min_padic_val(sum(ii = 1, g, wA[ii] * L0[ii]), p);
  vAL1 = min_padic_val(sum(ii = 1, g, wA[ii] * L1[ii]), p);
  vBL0 = min_padic_val(sum(ii = 1, g, wB[ii] * L0[ii]), p);
  vBL1 = min_padic_val(sum(ii = 1, g, wB[ii] * L1[ii]), p);
  print("  wA = ", vector(g, ii, wA[ii] + O(p^4)), "  v_p(wA.L0,L1)=", [vAL0, vAL1]);
  print("  wB = ", vector(g, ii, wB[ii] + O(p^4)), "  v_p(wB.L0,L1)=", [vBL0, vBL1]);
  if (vecmin([vAL0, vAL1, vBL0, vBL1]) < 40, error("annihilator check failed"));

  ok_all = 1;
  \\ 1. oo disk: simple zero iff min(v_p(wA[4]), v_p(wB[4])) == 0
  if (min(min_padic_val(wA[4], p), min_padic_val(wB[4], p)) == 0,
    print("  disk oo: PASS (simple zero, p>=5) => ONLY oo");
  ,
    print("  disk oo: FAIL"); ok_all = 0;
  );

  \\ 2. Affine disks mod p
  for (ui = 0, p - 1,
    fu_bar = subst(f, u, Mod(ui, p));
    if (fu_bar == 0,
      print("  Weierstrass disk u=", ui, ": unexpected!"); ok_all = 0;
    ,
      if (issquare(fu_bar),
        if (ui == 0,
          if (min(min_padic_val(wA[1], p), min_padic_val(wB[1], p)) == 0,
            print("  disks (0,+-256) [known]: PASS (simple zero, p>=5) => ONLY (0,+-256)");
          ,
            print("  disks (0,+-256): FAIL"); ok_all = 0;
          );
        ,
          \\ Non-known conjugate disk pair (ui, +-vb): check once!
          vb = sqrt(fu_bar);
          ul = ui + O(p^prec);
          vl = sqrt(subst(f, u, ul));
          if (Mod(truncate(vl), p) != vb, vl = -vl);
          DP = jmul(Jp, [u - ul, vl], fp);
          IP = j1_tiny_int(DP, p, fp, prec);
          if (IP == 0,
            print("  disks (", ui, ",+-", lift(vb), "): SKIP (non-Fp-disk factor in Jp*P)"); ok_all = 0;
          ,
            Iv = vector(g, ii, IP[ii] / Jp);
            IA = sum(ii = 1, g, wA[ii] * Iv[ii]);
            IB = sum(ii = 1, g, wB[ii] * Iv[ii]);
            dA = sum(ii = 1, g, wA[ii] * ul^(ii - 1));
            dB = sum(ii = 1, g, wB[ii] * ul^(ii - 1));
            vIA = min_padic_val(IA, p); vIB = min_padic_val(IB, p);
            vdA = min_padic_val(dA, p); vdB = min_padic_val(dB, p);
            vdet = min_padic_val(IA * dB - IB * dA, p);
            closed = (vIA == 0) || (vIB == 0) || (vIA == 1 && vdA >= 1) || (vIB == 1 && vdB >= 1) || (vIA >= 1 && vIB >= 1 && vdet == 1);
            print("  disks (", ui, ",+-", lift(vb), "): v(IA,IB)=", [vIA, vIB],
                  " v(dA,dB)=", [vdA, vdB], " v(det)=", vdet, " => ", if(closed, "NO-ZERO PASS!", "FAIL/POSSIBLE-ZERO"));
            if (!closed, ok_all = 0);
          );
        );
      );
    );
  );
  print("  SUMMARY p=", p, ": ok_all=", ok_all);
  ok_all;
}

{
closed_primes = [];
for (i = 1, 2,
  my(p);
  p = [5, 11][i];
  if (verify_prime(p), closed_primes = concat(closed_primes, [p]));
);
print("\n=================================================================");
if (#closed_primes >= 1,
  print("RESULT t5_coleman_rank2 PASS primes=", closed_primes, " GRH=0 C5(Q)={oo,(0,256),(0,-256)}");
,
  print("RESULT t5_coleman_rank2 FAIL no closing prime in [5, 11]");
);
print("=================================================================");
}
quit;
