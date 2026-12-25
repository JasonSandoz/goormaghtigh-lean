\\ =============================================================================
\\ Unconditional, GRH-free, Sage-free proof of C_4(Q) = {oo, (0,64), (0,-64)}
\\ Curve C_4: v^2 = f_4(u) = u^7 + 4*u^6 + 16*u^5 + 64*u^4 + 256*u^3 + 1024*u^2 + 4096*u + 4096
\\ (Goormaghtigh t = 4: u = 4*y, v = 64*(2*x+1); hence no solutions with y > 0.)
\\
\\ Proof structure (uses rank(J_4(Q)) <= 1 from unconditional t4_selmer:
\\   drafts/t4_selmer_fast_v3.json + t4_certify mode=full cert=1, VERIFY_EXIT:0):
\\   1. f_4 is irreducible over Q, good reduction outside {2, 23, 282809}.
\\   2. gcd(#J(F_5), #J(F_17)) = gcd(106, 3387) = 1 => J_4(Q)_tors = 0.
\\      D0 = [(0,64) - oo] has infinite order => rank(J_4(Q)) = 1, J_4(Q) = Z * G, D0 = q * G.
\\   3. Saturation witnesses (v_r(#J(F_l)) = 1 and (#J(F_l)/r)*D0 != 0 in J(F_l)):
\\        r = 2  at l = 31 (#J = 33898) => 2  nmid q
\\        r = 3  at l = 11 (#J = 1680)  => 3  nmid q
\\        r = 5  at l = 7  (#J = 490)   => 5  nmid q
\\        r = 7  at l = 11 (#J = 1680)  => 7  nmid q
\\        r = 53 at l = 5  (#J = 106)   => 53 nmid q
\\      Hence gcd(q, #J(F_5)) = 1 AND gcd(q, #J(F_11)) = 1,
\\      so <G> = <D0> in BOTH J(F_5) AND J(F_11)!
\\   4. Full <D0> orbit enumeration in J(F_p) (genus-3 Cantor, deg a <= 3):
\\        - At p = 5  (ord = 53):  ONLY oo, (0,4)=(0,64), (0,1)=(0,-64).
\\        - At p = 11 (ord = 420): ONLY oo, (0,9)=(0,64), (0,2)=(0,-64), W=(9,0).
\\   5. Genus-3 Coleman integration of (omega_0, omega_1, omega_2) to O(p^80)
\\      with 4 self-checks ([-P+P], [2m vs m], [direct tiny int], [linearity]):
\\        - At p = 5:  primitive annihilator has v_5(c0) = 0 and v_5(c2) = 0, so by
\\          Strassmann (p >= 5) the 3 surviving disks give ONLY {oo, (0,64), (0,-64)}.
\\        - At p = 11: primitive annihilator has v_11(c0) = 0, v_11(c2) = 0, AND
\\          v_11(c0 + c1*u_W + c2*u_W^2) = 0 at W=(9,0) (excluded since f_4 is irred),
\\          again giving ONLY {oo, (0,64), (0,-64)}.
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 80);

f = 4^6 + sum(j = 1, 7, 4^(7 - j) * u^j);
{ if (!polisirreducible(f), error("f4 is not irreducible over Q!")); }
d_f = poldisc(f);
print("=== STEP 1: Curve invariants (t = 4, genus 3) ===");
print("f4(u) = ", f);
print("polisirreducible(f4) = 1");
print("poldisc(f4) = ", factor(d_f));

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
  while (poldegree(a) > 3,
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
g = 0;
for (i = 1, 2,
  my(p, Jp);
  p = [5, 17][i];
  if (d_f % p == 0, error("bad prime"));
  Jp = subst(hyperellcharpoly(Mod(1, p) * f), x, 1);
  g = gcd(g, Jp);
  print("  p=", p, "  #J(F_p)=", Jp, "  factor=", factor(Jp));
);
print("gcd = ", g);
if (g != 1, error("torsion gcd != 1"));
}

\\ --- STEP 3: Saturation witnesses for D0 = [(0,64) - oo] ---
print("\n=== STEP 3: Saturation witnesses (q nmid r for r in {2,3,5,7,53}) ===");
{
w_list = [[2, 31], [3, 11], [5, 7], [7, 11], [53, 5]];
for (i = 1, #w_list,
  my(r, l, fl, Jl, D0l, R);
  r = w_list[i][1]; l = w_list[i][2];
  if (d_f % l == 0, error("witness prime is bad"));
  fl = Mod(1, l) * f;
  Jl = subst(hyperellcharpoly(fl), x, 1);
  if (valuation(Jl, r) != 1, error("expected v_r(#J) == 1"));
  D0l = [Mod(1, l) * u, Mod(64, l)];
  R = jmul(Jl / r, D0l, fl);
  if (poldegree(R[1]) == 0, error("saturation witness failed!"));
  print("  r=", r, " witness l=", l, " #J=", Jl, " v_r(#J)=1  (#J/r)*D0 != 0  PASS");
);
}

\\ --- STEP 4: Full <D0> orbit enumeration in J(F_5) and J(F_11) ---
print("\n=== STEP 4: Full <D0> orbit enumeration in J(F_5) and J(F_11) ===");
orbit_check(p, expected_hits) = {
  my(fp, Jp, D0, R, ord, hits);
  fp = Mod(1, p) * f;
  Jp = subst(hyperellcharpoly(fp), x, 1);
  D0 = [Mod(1, p) * u, Mod(64, p)];
  ord = 0; R = [Mod(1, p), 0]; hits = [];
  for (k = 1, Jp,
    R = jadd(R, D0, fp);
    if (poldegree(R[1]) == 0, ord = k; break);
    if (poldegree(R[1]) == 1,
      hits = concat(hits, [[k, lift(-polcoeff(R[1], 0)), lift(polcoeff(R[2], 0))]]);
    );
  );
  if (ord == 0, error("order not found"));
  if (hits != expected_hits, error(Str("unexpected hits at p=", p, ": ", hits)));
  for (j = 1, #hits,
    my(hu, hv);
    hu = Mod(hits[j][2], p); hv = Mod(hits[j][3], p);
    if (hv^2 != subst(fp, u, hu), error("hit not on curve!"));
  );
  print("  p=", p, " #J=", Jp, " ord(D0)=", ord, " deg1-hits=", hits, "  PASS");
  ord;
}
ord5  = orbit_check(5,  [[1, 0, 4], [52, 0, 1]]);
ord11 = orbit_check(11, [[1, 0, 9], [210, 9, 0], [419, 0, 2]]);
{
roots11 = polrootsmod(f, 11);
print("  Weierstrass u-roots mod 11: ", lift(roots11));
if (subst(f, u, Mod(9, 11)) != 0, error("9 is not a root mod 11"));
}

\\ --- STEP 5: Formal power series at oo for genus 3 (t = u^3/v, s = 1/u) ---
\\ t^2 = s / (1 + 4s + 16s^2 + ... + 4^6 s^7)
h_ser = s / (sum(j = 0, 6, 4^j * s^j) + 4^6 * s^7 + O(s^42));
s_of_t = subst(serreverse(h_ser), s, t^2);
ds_dt = deriv(s_of_t, t);
\\ omega_i = u^i du/(2v) = -(t/2) * s^(g-2-i) * s'(t) dt  (g = 3)
I0_ser = intformal(-(t / 2) * s_of_t       * ds_dt);
I1_ser = intformal(-(t / 2)                * ds_dt);
I2_ser = intformal(-(t / 2) * (1 / s_of_t) * ds_dt);
{
if (polcoeff(I2_ser, 1) != -1, error("bad I2 leading term"));
if (polcoeff(I1_ser, 3) != -1/3, error("bad I1 leading term"));
if (polcoeff(I0_ser, 5) != -1/5, error("bad I0 leading term"));
}
Kmax = 75;
c0_vec = vector((Kmax + 1) \ 2, j, polcoeff(I0_ser, 2*j - 1));
c1_vec = vector((Kmax + 1) \ 2, j, polcoeff(I1_ser, 2*j - 1));
c2_vec = vector((Kmax + 1) \ 2, j, polcoeff(I2_ser, 2*j - 1));

\\ Integrate a single point (u3, v3) in the oo-disk (v_p(u3) < 0, t3 = u3^3/v3)
oo_pt_int(u3, v3, p, prec) = {
  my(t3, tk, s0, s1, s2);
  t3 = (u3^3) / v3;
  if (min_padic_val(t3, p) < 1, error(Str("oo_pt_int: v_p(t3)=", min_padic_val(t3, p))));
  s0 = O(p^prec); s1 = O(p^prec); s2 = O(p^prec);
  tk = t3;
  for (j = 1, #c0_vec,
    s0 += c0_vec[j] * tk;
    s1 += c1_vec[j] * tk;
    s2 += c2_vec[j] * tk;
    tk *= t3^2;
  );
  [s0, s1, s2];
}

\\ Integrate affine quadratic factor [a2, b2] with P1 + iota(P2') in one non-Weierstrass disk
aff2_tiny_int(a2, b2, p, fp, prec) = {
  my(a1, a0, u0, Delta, beta, fu0, ht, sqrt_h, inv_sqrt_h, E_val, Dp,
     int0, int1, int2, K, g0, g1, g2);
  a1 = polcoeff(a2, 1); a0 = polcoeff(a2, 0);
  if (min_padic_val(a1, p) < 0 || min_padic_val(a0, p) < 0,
    error("aff2_tiny_int: non-integral a2"));
  u0 = -a1 / 2;
  Delta = (a1^2 - 4*a0) / 4;
  beta = polcoeff(b2, 1);
  fu0 = subst(fp, u, u0);
  if (min_padic_val(fu0, p) != 0, error(Str("aff2: v_p(f(u0))=", min_padic_val(fu0, p))));
  if (min_padic_val(Delta, p) < 2, error(Str("aff2: v_p(Delta)=", min_padic_val(Delta, p))));
  if (min_padic_val(beta, p) >= 0, error(Str("aff2: v_p(beta)=", min_padic_val(beta, p))));
  K = 64;
  ht = subst(fp, u, u0 + z) / fu0 + O(z^(K+1));
  sqrt_h = sqrt(ht);
  inv_sqrt_h = 1 / sqrt_h;
  E_val = 0 + O(p^prec); Dp = 1 + O(p^prec);
  forstep (k = 0, K, 2, E_val += polcoeff(sqrt_h, k) * Dp; Dp *= Delta);
  g0 = inv_sqrt_h; g1 = (u0 + z) * inv_sqrt_h; g2 = (u0 + z)^2 * inv_sqrt_h;
  int0 = 0 + O(p^prec); int1 = 0 + O(p^prec); int2 = 0 + O(p^prec); Dp = 1 + O(p^prec);
  forstep (k = 0, K, 2,
    int0 += (polcoeff(g0, k) / (k + 1)) * Dp;
    int1 += (polcoeff(g1, k) / (k + 1)) * Dp;
    int2 += (polcoeff(g2, k) / (k + 1)) * Dp;
    Dp *= Delta;
  );
  [ (E_val / beta) * int0, (E_val / beta) * int1, (E_val / beta) * int2 ];
}

\\ Genus-3 J^1 tiny integral supporting deg 0, deg 1 (oo), deg 2 (affine), deg 3 (1 oo + 2 affine)
j1_tiny_int(D, p, fp, prec) = {
  my(a, b, d, a2c, a1c, a0c, s3, s_step, ds, u3, v3, I_oo, a2, b2, I_af);
  a = D[1]; b = D[2]; d = poldegree(a);
  if (d == 0, return([O(p^prec), O(p^prec), O(p^prec)]));
  if (d == 1,
    u3 = -polcoeff(a, 0); v3 = subst(b, u, u3);
    return(oo_pt_int(u3, v3, p, prec));
  );
  if (d == 2,
    return(aff2_tiny_int(a, b, p, fp, prec));
  );
  \\ d == 3 with va = [0, -2, -2, -2]: Newton lift root s3 = 1/u3 of 1 + a2*s + a1*s^2 + a0*s^3 = 0
  a2c = polcoeff(a, 2); a1c = polcoeff(a, 1); a0c = polcoeff(a, 0);
  if (min_padic_val(a2c, p) >= 0, error("deg 3: expected v_p(a2) < 0"));
  s3 = -1 / a2c;
  for (it = 1, 12,
    ds = (1 + a2c * s3 + a1c * s3^2 + a0c * s3^3) / (a2c + 2 * a1c * s3 + 3 * a0c * s3^2);
    s3 -= ds;
    if (ds == 0, break);
  );
  u3 = 1 / s3;
  v3 = subst(b, u, u3);
  if (min_padic_val(subst(a, u, u3), p) < 40, error("Newton root check failed"));
  I_oo = oo_pt_int(u3, v3, p, prec);
  a2 = qpmonic(qpdivrem(a, u - u3)[1]);
  b2 = qpdivrem(b, a2)[2];
  I_af = aff2_tiny_int(a2, b2, p, fp, prec);
  [I_oo[1] + I_af[1], I_oo[2] + I_af[2], I_oo[3] + I_af[3]];
}

lift_v(u0, vbar, p, prec) = {
  my(val, v);
  val = subst(f, u, u0);
  v = sqrt(val);
  if (Mod(truncate(v), p) != vbar, v = -v);
  if (Mod(truncate(v), p) != vbar, error("lift_v sign mismatch"));
  v;
}

lift_u_root(ubar, p, prec) = {
  my(fp_u, ur, k, nxt);
  fp_u = deriv(f, u);
  ur = lift(ubar); k = 1;
  while (k < prec,
    nxt = min(2 * k, prec);
    ur = lift(Mod(ur, p^nxt) - subst(f, u, Mod(ur, p^nxt)) / subst(fp_u, u, Mod(ur, p^nxt)));
    k = nxt;
  );
  ur + O(p^prec);
}

coleman_verify(p, ord_D0, w_u_modp) = {
  my(prec, fp, u0, v0, D1, D1n, D12m, I1, I1n, I12m, L0, L1, L2,
     up, vp, Dtiny, Itiny, ht0, is0, direct0, direct1, direct2,
     d_neg, d_2m, d_dir, d_lin,
     u2, v2, D2, I2, D12, I12, m2,
     wA, wB, vA_L, vB_L, uW, vW_A, vW_B);
  prec = 140;
  fp = f * (1 + O(p^prec));
  u0 = 0 + O(p^prec); v0 = 64 + O(p^prec);

  D1   = jmul(ord_D0,     [u - u0, v0],  fp);
  D1n  = jmul(ord_D0,     [u - u0, -v0], fp);
  D12m = jmul(2 * ord_D0, [u - u0, v0],  fp);
  I1   = j1_tiny_int(D1,   p, fp, prec);
  I1n  = j1_tiny_int(D1n,  p, fp, prec);
  I12m = j1_tiny_int(D12m, p, fp, prec);
  L0 = I1[1] / ord_D0; L1 = I1[2] / ord_D0; L2 = I1[3] / ord_D0;

  d_neg = vecmin([min_padic_val(L0 + I1n[1] / ord_D0, p),
                  min_padic_val(L1 + I1n[2] / ord_D0, p),
                  min_padic_val(L2 + I1n[3] / ord_D0, p)]);
  d_2m  = vecmin([min_padic_val(L0 - I12m[1] / (2 * ord_D0), p),
                  min_padic_val(L1 - I12m[2] / (2 * ord_D0), p),
                  min_padic_val(L2 - I12m[3] / (2 * ord_D0), p)]);

  \\ Direct tiny integral check on (p, sqrt(f(p))) - (0, 64)
  up = p + O(p^prec);
  vp = lift_v(up, Mod(64, p), p, prec);
  Dtiny = jadd([u - up, vp], [u + O(p^prec), -64 + O(p^prec)], fp);
  Itiny = j1_tiny_int(Dtiny, p, fp, prec);
  ht0 = subst(fp, u, z) / (64^2) + O(z^68);
  is0 = 1 / sqrt(ht0);
  direct0 = sum(k = 0, 66, polcoeff(is0, k) / (k + 1) * up^(k + 1)) / 128;
  direct1 = sum(k = 0, 66, polcoeff(z * is0, k) / (k + 1) * up^(k + 1)) / 128;
  direct2 = sum(k = 0, 66, polcoeff(z^2 * is0, k) / (k + 1) * up^(k + 1)) / 128;
  d_dir = vecmin([min_padic_val(Itiny[1] - direct0, p),
                  min_padic_val(Itiny[2] - direct1, p),
                  min_padic_val(Itiny[3] - direct2, p)]);

  \\ Linearity check with an independent point P2 on C_4(Z_p)
  my(Jp, ui2);
  Jp = subst(hyperellcharpoly(Mod(1, p) * f), x, 1);
  ui2 = 1; while (!issquare(subst(f, u, Mod(ui2, p))), ui2++);
  u2 = ui2 + O(p^prec);
  v2 = lift_v(u2, sqrt(subst(f, u, Mod(ui2, p))), p, prec);
  D2 = jmul(Jp, [u - u2, v2], fp);
  I2 = j1_tiny_int(D2, p, fp, prec);
  D12 = jadd(D1, D2, fp);
  I12 = j1_tiny_int(D12, p, fp, prec);
  d_lin = vecmin([min_padic_val(I1[1] + I2[1] - I12[1], p),
                  min_padic_val(I1[2] + I2[2] - I12[2], p),
                  min_padic_val(I1[3] + I2[3] - I12[3], p)]);

  if (d_neg < 50 || d_2m < 50 || d_dir < 50 || d_lin < 50,
    error(Str("self-check below 50 digits at p=", p, ": ", [d_neg, d_2m, d_dir, d_lin])));

  \\ Construct 2 independent primitive annihilators in ker(L0, L1, L2):
  \\   wA = (-L2, 0, L0) normalized  (kills oo and (0,+-64) whenever v_p(L0)=v_p(L2))
  \\   wB = (-L1, L0, 0) normalized
  my(mA, mB);
  mA = min(min_padic_val(L2, p), min_padic_val(L0, p));
  wA = [-L2 * p^(-mA), 0 + O(p^prec), L0 * p^(-mA)];
  mB = min(min_padic_val(L1, p), min_padic_val(L0, p));
  wB = [-L1 * p^(-mB), L0 * p^(-mB), 0 + O(p^prec)];
  vA_L = min_padic_val(wA[1]*L0 + wA[2]*L1 + wA[3]*L2, p);
  vB_L = min_padic_val(wB[1]*L0 + wB[2]*L1 + wB[3]*L2, p);

  print("\n--- Coleman verification at p = ", p, " (ord(D0)=", ord_D0, ") ---");
  print("  v_p(L) = ", [min_padic_val(L0, p), min_padic_val(L1, p), min_padic_val(L2, p)]);
  print("  L0 = ", L0 + O(p^6));
  print("  L1 = ", L1 + O(p^6));
  print("  L2 = ", L2 + O(p^6));
  print("  self-checks: [-P+P]=", d_neg, " [2m vs m]=", d_2m, " [direct]=", d_dir, " [linearity]=", d_lin);
  print("  wA = ", [wA[1] + O(p^6), wA[2] + O(p^6), wA[3] + O(p^6)], "  v_p(wA.L)=", vA_L);
  print("  wB = ", [wB[1] + O(p^6), wB[2] + O(p^6), wB[3] + O(p^6)], "  v_p(wB.L)=", vB_L);
  if (min_padic_val(wA[3], p) != 0, error("oo disk not simple zero for wA!"));
  if (min_padic_val(wA[1], p) != 0, error("(0,+-64) disk not simple zero for wA!"));
  print("  disk oo:      simple zero via wA (v_p(c2)=0, p>=5) => ONLY oo");
  print("  disk (0,+64): simple zero via wA (v_p(c0)=0, p>=5) => ONLY (0,64)");
  print("  disk (0,-64): simple zero via wA (v_p(c0)=0, p>=5) => ONLY (0,-64)");
  if (w_u_modp >= 0,
    uW = lift_u_root(Mod(w_u_modp, p), p, prec);
    vW_A = min_padic_val(wA[1] + wA[2]*uW + wA[3]*uW^2, p);
    vW_B = min_padic_val(wB[1] + wB[2]*uW + wB[3]*uW^2, p);
    if (min(vW_A, vW_B) != 0, error("Weierstrass disk not simple zero for either annihilator!"));
    print("  disk W=(", w_u_modp, ",0): simple zero (v_p(wA(uW))=", vW_A, ", v_p(wB(uW))=", vW_B, ", p>=5) => NO rational pt (f4 irred)");
  );
  1;
}

print("\n=== STEP 5: Coleman-Chabauty + Strassmann on surviving MW-sieve disks ===");
coleman_verify(5,  ord5,  -1);
coleman_verify(11, ord11, 9);

print("\n=================================================================");
print("RESULT t4_coleman_mwsieve PASS primes=[5,11] GRH=0 C4(Q)={oo,(0,64),(0,-64)}");
print("=================================================================");
quit;
