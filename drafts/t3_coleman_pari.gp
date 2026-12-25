\\ =============================================================================
\\ Unconditional, GRH-free, Sage-free proof of C_3(Q) = {oo, (0,16), (0,-16)}
\\ Curve C_3: v^2 = f(u) = u^5 + 4*u^4 + 16*u^3 + 64*u^2 + 256*u + 256
\\ (Goormaghtigh t = 3: u = 4*y, v = 16*(2*x+1); hence no solutions with y > 0.)
\\
\\ Proof structure (uses rank(J(Q)) <= 1 from unconditional t3_selmer:
\\   drafts/pari_20261219_t3_certify_toy2.log + drafts/banked_20261221_t3selmer_50853898897.log):
\\   1. f is irreducible over Q, good reduction outside {2, 3, 23}.
\\   2. gcd(#J(F_5), #J(F_7), #J(F_11), #J(F_13)) = 1 => J(Q)_tors = 0.
\\      D0 = [(0,16) - oo] has infinite order => rank(J(Q)) = 1, J(Q) = Z * G, D0 = q * G.
\\   3. Saturation witnesses (v_r(#J(F_l)) = 1 and (#J(F_l)/r)*D0 != 0 in J(F_l)):
\\        r = 2  at l = 37 (#J = 1530)  => 2  nmid q
\\        r = 3  at l = 7  (#J = 120)   => 3  nmid q
\\        r = 5  at l = 5  (#J = 35)    => 5  nmid q
\\        r = 13 at l = 13 (#J = 208)   => 13 nmid q
\\      Hence gcd(q, #J(F_13)) = 1 AND gcd(q, #J(F_7)) = 1,
\\      so <G> = <D0> in BOTH J(F_13) AND J(F_7)!
\\   4. Full orbit enumeration of <D0> in J(F_p) (checking deg(a) == 1):
\\        - At p = 13 (ord = 26): ONLY oo, (0,3)=(0,16), (0,10)=(0,-16) lie in <D0>.
\\        - At p = 7  (ord = 24): ONLY oo, (0,2)=(0,16), (0,5)=(0,-16), W=(4,0) lie in <D0>.
\\   5. Coleman integration of (omega_0, omega_1) = (du/2v, u du/2v) to O(p^80)
\\      with 4 self-checks ([-P+P], [2m vs m], [direct tiny int], [linearity]):
\\        - At p = 13: primitive annihilator has v_13(c0) = v_13(c1) = 0, so by
\\          Strassmann's theorem (p >= 5) the 3 surviving disks have ONLY {oo, (0,16), (0,-16)}.
\\        - At p = 7 (independent non-anomalous cross-check): v_7(c0) = v_7(c1) = 0
\\          AND v_7(c0 + c1*u_W) = 0 at W=(4,0); since f is irreducible over Q,
\\          W is not rational, so the 4 surviving disks again give ONLY {oo, (0,16), (0,-16)}.
\\ =============================================================================

default(parisize, "256M");
default(seriesprecision, 42);

f = u^5 + 4*u^4 + 16*u^3 + 64*u^2 + 256*u + 256;
{ if (!polisirreducible(f), error("f is not irreducible over Q!")); }
d_f = poldisc(f);
print("=== STEP 1: Curve invariants ===");
print("f(u) = ", f);
print("polisirreducible(f) = 1");
print("poldisc(f) = ", factor(d_f));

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
  while (poldegree(a) > 2,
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

\\ Verify precision-aware p-adic valuation (never treats O(p^k) as 1000!)
min_padic_val(x, p) = if (x == 0, if (type(x) == "t_PADIC", valuation(x, p), 1000), valuation(x, p));

\\ --- STEP 2: Torsion triviality ---
print("\n=== STEP 2: Torsion triviality (gcd of #J(F_p) at good odd primes >= 5) ===");
{
g = 0;
for (i = 1, 4,
  my(p, Jp);
  p = [5, 7, 11, 13][i];
  if (d_f % p == 0, error("bad prime"));
  Jp = subst(hyperellcharpoly(Mod(1, p) * f), x, 1);
  g = gcd(g, Jp);
  print("  p=", p, "  #J(F_p)=", Jp, "  factor=", factor(Jp));
);
print("gcd = ", g);
if (g != 1, error("torsion gcd != 1"));
}

\\ --- STEP 3: Saturation witnesses for D0 = [(0,16) - oo] ---
print("\n=== STEP 3: Saturation witnesses (q nmid r for r in {2,3,5,13}) ===");
{
w_list = [[2, 37], [3, 7], [5, 5], [13, 13]];
for (i = 1, #w_list,
  my(r, l, fl, Jl, D0l, R);
  r = w_list[i][1]; l = w_list[i][2];
  if (d_f % l == 0, error("witness prime is bad"));
  fl = Mod(1, l) * f;
  Jl = subst(hyperellcharpoly(fl), x, 1);
  if (valuation(Jl, r) != 1, error("expected v_r(#J) == 1"));
  D0l = [Mod(1, l) * u, Mod(16, l)];
  R = jmul(Jl / r, D0l, fl);
  if (poldegree(R[1]) == 0, error("saturation witness failed!"));
  print("  r=", r, " witness l=", l, " #J=", Jl, " v_r(#J)=1  (#J/r)*D0 != 0  PASS");
);
}

\\ --- STEP 4: Full <D0> orbit enumeration in J(F_13) and J(F_7) ---
print("\n=== STEP 4: Full <D0> orbit enumeration in J(F_13) and J(F_7) ===");
orbit_check(p, expected_hits) = {
  my(fp, Jp, D0, R, ord, hits, ok);
  fp = Mod(1, p) * f;
  Jp = subst(hyperellcharpoly(fp), x, 1);
  D0 = [Mod(1, p) * u, Mod(16, p)];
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
  print("  p=", p, " #J=", Jp, " ord(D0)=", ord, " deg1-hits=", hits, "  PASS");
  \\ Verify every affine point in hits is genuinely on C_3(F_p)
  for (j = 1, #hits,
    my(hu, hv);
    hu = Mod(hits[j][2], p); hv = Mod(hits[j][3], p);
    if (hv^2 != subst(fp, u, hu), error("hit not on curve!"));
  );
  1;
}
orbit_check(13, [[1, 0, 3], [25, 0, 10]]);
orbit_check(7,  [[1, 0, 2], [12, 4, 0], [23, 0, 5]]);

\\ Verify W=(4,0) is the unique Weierstrass point mod 7
{
roots7 = polrootsmod(f, 7);
print("  Weierstrass u-roots mod 7: ", lift(roots7));
if (lift(roots7) != [4]~, error("unexpected W-roots mod 7"));
}

\\ --- STEP 5: Exact affine J^1 tiny integral & Coleman verification at p=13 and p=7 ---
j1_tiny_int(D, p, fp, prec) = {
  my(a, b, a1, a0, u0, Delta, beta, fu0, ht, sqrt_h, inv_sqrt_h,
     E_val, Dp, int0, int1, K, g0, g1);
  a = D[1]; b = D[2];
  if (poldegree(a) == 0, return([O(p^prec), O(p^prec)]));
  if (poldegree(a) != 2, error(Str("unexpected deg(a)=", poldegree(a))));
  a1 = polcoeff(a, 1); a0 = polcoeff(a, 0);
  if (min_padic_val(a1, p) < 0 || min_padic_val(a0, p) < 0,
    error("divisor not in affine J^1 shape"));
  u0 = -a1 / 2;
  Delta = (a1^2 - 4*a0) / 4;
  beta = polcoeff(b, 1);
  fu0 = subst(fp, u, u0);
  if (min_padic_val(fu0, p) != 0, return(0));
  if (min_padic_val(Delta, p) < 2, error("v_p(Delta) < 2"));
  if (min_padic_val(beta, p) >= 0, error("v_p(beta) >= 0"));
  K = 60;
  ht = subst(fp, u, u0 + z) / fu0 + O(z^(K+1));
  sqrt_h = sqrt(ht);
  inv_sqrt_h = 1 / sqrt_h;
  E_val = 0 + O(p^prec); Dp = 1 + O(p^prec);
  forstep (k = 0, K, 2, E_val += polcoeff(sqrt_h, k) * Dp; Dp *= Delta);
  g0 = inv_sqrt_h; g1 = (u0 + z) * inv_sqrt_h;
  int0 = 0 + O(p^prec); int1 = 0 + O(p^prec); Dp = 1 + O(p^prec);
  forstep (k = 0, K, 2,
    int0 += (polcoeff(g0, k) / (k + 1)) * Dp;
    int1 += (polcoeff(g1, k) / (k + 1)) * Dp;
    Dp *= Delta;
  );
  [ (E_val / beta) * int0, (E_val / beta) * int1 ];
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
  ur = lift(ubar);
  k = 1;
  while (k < prec,
    nxt = min(2 * k, prec);
    ur = lift(Mod(ur, p^nxt) - subst(f, u, Mod(ur, p^nxt)) / subst(fp_u, u, Mod(ur, p^nxt)));
    k = nxt;
  );
  ur + O(p^prec);
}

coleman_verify(p, w_u_modp) = {
  my(prec, fp, Jp, u0, v0, D1, D1n, D12m, I1, I1n, I12m, L0, L1,
     up, vp, Dtiny, Itiny, ht0, is0, direct0, direct1,
     d_neg, d_2m, d_dir, c0, c1, mc, v_ann,
     u2, v2, D2, I2, D12, I12, d_lin, uW, v_w);
  prec = 80;
  Jp = subst(hyperellcharpoly(Mod(1, p) * f), x, 1);
  fp = f * (1 + O(p^prec));
  u0 = 0 + O(p^prec); v0 = 16 + O(p^prec);

  D1   = jmul(Jp,     [u - u0, v0],  fp);
  D1n  = jmul(Jp,     [u - u0, -v0], fp);
  D12m = jmul(2 * Jp, [u - u0, v0],  fp);
  I1   = j1_tiny_int(D1,   p, fp, prec);
  I1n  = j1_tiny_int(D1n,  p, fp, prec);
  I12m = j1_tiny_int(D12m, p, fp, prec);
  if (I1 == 0 || I1n == 0 || I12m == 0, error("W-disk hit on D0"));
  L0 = I1[1] / Jp; L1 = I1[2] / Jp;

  d_neg = min(min_padic_val(L0 + I1n[1] / Jp, p), min_padic_val(L1 + I1n[2] / Jp, p));
  d_2m  = min(min_padic_val(L0 - I12m[1] / (2 * Jp), p), min_padic_val(L1 - I12m[2] / (2 * Jp), p));

  \\ Direct tiny integral check on (p, sqrt(f(p))) - (0, 16)
  up = p + O(p^prec);
  vp = lift_v(up, Mod(16, p), p, prec);
  Dtiny = jadd([u - up, vp], [u + O(p^prec), -16 + O(p^prec)], fp);
  Itiny = j1_tiny_int(Dtiny, p, fp, prec);
  ht0 = subst(fp, u, z) / 256 + O(z^64);
  is0 = 1 / sqrt(ht0);
  direct0 = sum(k = 0, 62, polcoeff(is0, k) / (k + 1) * up^(k + 1)) / 32;
  direct1 = sum(k = 0, 62, polcoeff(z * is0, k) / (k + 1) * up^(k + 1)) / 32;
  d_dir = min(min_padic_val(Itiny[1] - direct0, p), min_padic_val(Itiny[2] - direct1, p));

  \\ Linearity check with an independent disk (u=1 at p=13, u=1 at p=7)
  u2 = 1 + O(p^prec);
  if (!issquare(subst(f, u, Mod(1, p))), u2 = 3 + O(p^prec));
  v2 = lift_v(u2, sqrt(subst(f, u, Mod(lift(truncate(u2)), p))), p, prec);
  D2 = jmul(Jp, [u - u2, v2], fp);
  I2 = j1_tiny_int(D2, p, fp, prec);
  D12 = jadd(D1, D2, fp);
  I12 = j1_tiny_int(D12, p, fp, prec);
  d_lin = min(min_padic_val(I1[1] + I2[1] - I12[1], p), min_padic_val(I1[2] + I2[2] - I12[2], p));

  if (d_neg < 50 || d_2m < 50 || d_dir < 50 || d_lin < 50,
    error(Str("self-check below 50 digits at p=", p)));

  \\ Primitive annihilator c0*omega_0 + c1*omega_1
  if (min_padic_val(L0, p) <= min_padic_val(L1, p),
    c1 = 1 + O(p^prec); c0 = -L1 / L0;
  ,
    c0 = 1 + O(p^prec); c1 = -L0 / L1;
  );
  mc = min(min_padic_val(c0, p), min_padic_val(c1, p));
  c0 *= p^(-mc); c1 *= p^(-mc);
  v_ann = min_padic_val(c0 * L0 + c1 * L1, p);

  print("\n--- Coleman verification at p = ", p, " (#J=", Jp, ", anomalous=", (Jp%p==0), ") ---");
  print("  L0 = ", L0 + O(p^8), "  (v_p=", min_padic_val(L0, p), ")");
  print("  L1 = ", L1 + O(p^8), "  (v_p=", min_padic_val(L1, p), ")");
  print("  self-checks: [-P+P]=", d_neg, " [2m vs m]=", d_2m, " [direct]=", d_dir, " [linearity]=", d_lin);
  print("  annihilator: c0=", c0 + O(p^8), " (v_p=", min_padic_val(c0, p), "), c1=", c1 + O(p^8), " (v_p=", min_padic_val(c1, p), ")");
  print("  v_p(c0*L0 + c1*L1) = ", v_ann);
  if (min_padic_val(c0, p) != 0 || min_padic_val(c1, p) != 0,
    error("non-unit c0 or c1!"));
  print("  disk oo:      simple zero (v_p(c1)=0, p>=5) => ONLY oo");
  print("  disk (0,+16): simple zero (v_p(c0)=0, p>=5) => ONLY (0,16)");
  print("  disk (0,-16): simple zero (v_p(c0)=0, p>=5) => ONLY (0,-16)");
  if (w_u_modp >= 0,
    uW = lift_u_root(Mod(w_u_modp, p), p, prec);
    v_w = min_padic_val(c0 + c1 * uW, p);
    if (v_w != 0, error("Weierstrass disk not simple zero!"));
    print("  disk W=(", w_u_modp, ",0): simple zero (v_p(c0+c1*uW)=0, p>=5) => NO rational pt (f irred)");
  );
  1;
}

print("\n=== STEP 5: Coleman-Chabauty + Strassmann on surviving MW-sieve disks ===");
coleman_verify(13, -1);
coleman_verify(7,  4);

print("\n=================================================================");
print("RESULT t3_coleman_mwsieve PASS primes=[13,7] GRH=0 C3(Q)={oo,(0,16),(0,-16)}");
print("=================================================================");
quit;
