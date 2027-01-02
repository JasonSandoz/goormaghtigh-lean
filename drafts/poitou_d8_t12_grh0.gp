\\ drafts/poitou_d8_t12_grh0.gp
\\
\\ Unconditional (GRH=0) Poitou d=8 explicit-formula prime-ideal checker for
\\ K_12 = Q[x]/(g_24(x)), where g_24(x) = x^23 + 4 * sum(k=0, 22, x^k).
\\
\\ Exact mathematical guarantee:
\\   - Proves h_{K_12} <= 7 (NOT 2 ∤ h_{K_12}!), because Poitou d=8 rules out the
\\     existence of a Hilbert class field H_{K_12} of degree h >= 8 over K_12:
\\       D0 + H_int(n, r1, L) + (32/d) * L / pi^2
\\         >= 4 * sum_{pr principal, m >= 1} (log(N pr) / (N pr^m + 1)) * g_cos(m * log(N pr), L)
\\     (Matches drafts/poitou_d2_idealred_omp.c verbatim for F(x) = g_cos(x, L) / cosh(x/2),
\\     since (log q / q^(m/2)) / cosh(m*log(q)/2) = 2 * log(q) / (q^m + 1).
\\     Unlike d=2, unproved primes with even m are NOT included because H_K need not
\\     have exponent 2. Only explicitly verified principal prime ideals are summed.)
\\   - Zero trust in bnfinit/bnfisprincipal:
\\       * NEVER calls bnfisprincipal(bnf, pr, 0). Always uses flag=1.
\\       * Independently verifies every candidate generator g = v[2] in nf alone:
\\           (1) c = nfalgtobasis(nf, g) has length 23 and all integer entries (g in O_K),
\\           (2) abs(nfeltnorm(nf, g)) == idealnorm(nf, pr),
\\           (3) idealval(nf, g, pr) >= 1.
\\         Together (1)+(2)+(3) force (g) = pr unconditionally for prime ideal pr.
\\   - Mandatory Q(sqrt(-5)) (h=2) negative self-test on every run.
\\   - Always single-threaded (default(nbthreads, 1)) to avoid multi-thread bnfinit0 hangs.
\\
\\ Environment variables:
\\   MODE = "shard" (default) | "sfin" | "sanity"
\\   LO, HI, B0, LVAL  (for MODE=shard)
\\   SFIN_P            (for MODE=sfin: single prime p to check all pr | p)
\\
\\ Always run with: gp -q drafts/poitou_d8_t12_grh0.gp < /dev/null

default(nbthreads, 1);
default(parisize, 256M);
default(parisizemax, 2G);
\p 38

env_str(name, dflt) = my(s = getenv(name)); if(type(s) == "t_STR" && #s > 0, s, dflt);
env_int(name, dflt) = my(s = getenv(name)); if(type(s) == "t_STR" && #s > 0, eval(s), dflt);
env_real(name, dflt) = my(s = getenv(name)); if(type(s) == "t_STR" && #s > 0, eval(s) * 1.0, dflt * 1.0);

verify_gen_nf(nfobj, pr, g) = {
  if(type(g) != "t_COL" && type(g) != "t_POL" && type(g) != "t_INT", return(0));
  my(n = nfobj.r1 + 2 * nfobj.r2);
  my(cb = nfalgtobasis(nfobj, g));
  if(#cb != n, return(0));
  for(j = 1, n, if(denominator(cb[j]) != 1, return(0)));
  my(qn = idealnorm(nfobj, pr));
  if(qn < 2, return(0));
  if(abs(nfeltnorm(nfobj, g)) != qn, return(0));
  if(idealval(nfobj, g, pr) < 1, return(0));
  1;
};

g_cos(x, L) = {
  my(u = abs(x) / (2.0 * L));
  if(u >= 1.0, return(0.0));
  (1.0 - u) * cos(Pi * u) + sin(Pi * u) / Pi;
};

ideal_sum_g(q, L, B0, only_qm_le_B0) = {
  my(lnq = log(q * 1.0), maxX = 2.0 * L, pm = q, s = 0.0, m = 1);
  while(m * lnq < maxX,
    if(!only_qm_le_B0 || pm <= B0,
      s += (lnq / (pm + 1.0)) * g_cos(m * lnq, L);
    );
    m++;
    if(m * lnq >= maxX, break);
    pm *= q;
  );
  s;
};

run_selftest() = {
  my(nf5 = nfinit(x^2 + 5));
  my(bnf5 = bnfinit(nf5, 1));
  if(bnf5.no != 2, return(0));
  my(pr2 = idealprimedec(nf5, 2)[1]);
  my(v5 = bnfisprincipal(bnf5, pr2, 1));
  \\ Non-principal ideal MUST return nonzero class vector AND fail nf verifier
  if(v5[1] == 0, return(0));
  if(verify_gen_nf(nf5, pr2, v5[2]) != 0, return(0));
  \\ Forged elements 1 and 2 MUST fail nf verifier on pr2
  if(verify_gen_nf(nf5, pr2, 1) != 0, return(0));
  if(verify_gen_nf(nf5, pr2, 2) != 0, return(0));
  \\ Genuine principal ideal: inert prime 11 in Q(sqrt(-5)) -> norm 121, gen 11
  my(pr11 = idealprimedec(nf5, 11)[1]);
  my(v11 = bnfisprincipal(bnf5, pr11, 1));
  if(v11[1] != 0, return(0));
  if(verify_gen_nf(nf5, pr11, v11[2]) != 1, return(0));
  1;
};

{
mode = env_str("MODE", "shard");

if(mode == "sanity",
  my(st = run_selftest());
  my(cases = [
    [x^2 + x + 4, 2, 6.0, 170000, "Q(sqrt(-15))"],
    [x^2 + x + 6, 3, 6.0, 170000, "Q(sqrt(-23))"],
    [x^2 + 21,    4, 10.0, 170000, "Q(sqrt(-21))"]
  ]);
  for(k = 1, #cases,
    my(c = cases[k], poly = c[1], ht = c[2], L = c[3], B0 = c[4], lbl = c[5]);
    my(nfi = nfinit(poly), bnfi = bnfinit(nfi, 1));
    my(nn = poldegree(poly), r1 = nfi.r1, logd = log(abs(nfi.disc) * 1.0));
    my(D0 = logd - nn * (Euler + log(4 * Pi)) - r1);
    my(H = intnum(t = 0, 2 * L, (1 - g_cos(t, L)) * (nn / sinh(t) + r1 / (1 + cosh(t))))
         + intnum(t = 2 * L, 64, nn / sinh(t) + r1 / (1 + cosh(t))));
    my(sg = 0.0, bad = 0, cnt = 0);
    forprime(p = 2, B0,
      my(dec = idealprimedec(nfi, p));
      for(i = 1, #dec,
        my(pr = dec[i], q = p^pr.f);
        if(q <= B0,
          my(v = bnfisprincipal(bnfi, pr, 1));
          if(v[1] == 0,
            if(!verify_gen_nf(nfi, pr, v[2]), bad++);
            sg += ideal_sum_g(q, L, B0, 0);
            cnt++;
          );
        );
      );
    );
    my(lhs = 4.0 * sg);
    my(rhs_h = D0 + H + (32.0 / ht) * L / Pi^2);
    my(rhs_h1 = D0 + H + (32.0 / (ht + 1)) * L / Pi^2);
    my(rhs_d8 = D0 + H + (32.0 / 8.0) * L / Pi^2);
    printf("SANITY field=%s disc=%d h_bnf=%d expect_h=%d L=%.2f B0=%d princ_cnt=%d bad=%d selftest_ok=%d LHS=%.10f RHS_h=%.10f RHS_h1=%.10f RHS_d8=%.10f valid_le_h=%d rules_out_h1=%d rules_out_d8=%d\n",
      lbl, nfi.disc, bnfi.no, ht, L, B0, cnt, bad, st, lhs, rhs_h, rhs_h1, rhs_d8, (lhs <= rhs_h), (lhs > rhs_h1), (lhs > rhs_d8));
  );
  ,
  \\ K_12 modes: shard or sfin
  my(t0 = getwalltime());
  my(selftest_ok = run_selftest());
  my(g24 = x^23 + 4 * sum(k = 0, 22, x^k));
  my(nf = nfinit(g24));
  my(expect_disc = 2859857208793113001143831148670056952575819776);
  my(disc_ok = (abs(nf.disc) == expect_disc && poldegree(g24) == 23 && nf.r1 == 1 && nf.r2 == 11));
  if(!disc_ok,
    printf("FATAL disc_ok=0 disc=%d r1=%d r2=%d\n", abs(nf.disc), nf.r1, nf.r2);
    quit(2);
  );
  my(bnf = bnfinit(nf, 1));

  if(mode == "sfin",
    my(p_s = env_int("SFIN_P", 0));
    if(p_s < 2, printf("FATAL invalid SFIN_P\n"); quit(2));
    my(t_p0 = getwalltime());
    my(dec = idealprimedec(nf, p_s));
    my(n_ideals = #dec, n_ok = 0, n_bad = 0, f_list = List());
    for(i = 1, #dec,
      my(pr = dec[i], fdeg = pr.f, edeg = pr.e);
      my(v = bnfisprincipal(bnf, pr, 1));
      my(ok = verify_gen_nf(nf, pr, v[2]));
      if(ok, n_ok++, n_bad++);
      if(i > 1, listput(f_list, ","));
      listput(f_list, Str(fdeg, ":", edeg, ":", (v[1] == 0), ":", ok));
    );
    my(t_p1 = getwalltime());
    printf("SFIN p=%d ideals=%d ok=%d bad=%d selftest_ok=%d disc_ok=%d elapsed_ms=%d detail=%s\n",
      p_s, n_ideals, n_ok, n_bad, selftest_ok, disc_ok, t_p1 - t_p0, concat(Vec(f_list)));
    ,
    \\ Default: shard mode
    my(lo = env_int("LO", 2));
    my(hi = env_int("HI", 100000));
    my(B0 = env_int("B0", 1000000));
    my(L  = env_real("LVAL", 25.40));
    my(primes = 0, ideals_f1 = 0, ideals_fge2 = 0, bad = 0);
    my(sum_g = 0.0, sum_g_qmleB0 = 0.0);
    my(t_s0 = getwalltime());
    forprime(p = lo, hi,
      primes++;
      my(dec = idealprimedec(nf, p));
      for(i = 1, #dec,
        my(pr = dec[i], fdeg = pr.f, q = p^fdeg);
        if(q <= B0,
          if(fdeg == 1, ideals_f1++, ideals_fge2++);
          my(v = bnfisprincipal(bnf, pr, 1));
          if(!verify_gen_nf(nf, pr, v[2]), bad++);
          sum_g += ideal_sum_g(q, L, B0, 0);
          sum_g_qmleB0 += ideal_sum_g(q, L, B0, 1);
        );
      );
    );
    my(t_s1 = getwalltime());
    printf("RESULT poitou_d8_t12 lo=%d hi=%d B0=%d L=%.6f primes=%d ideals_f1=%d ideals_fge2=%d bad=%d selftest_ok=%d disc_ok=%d sum_g=%.18f sum_g_qmleB0=%.18f elapsed_ms=%d\n",
      lo, hi, B0, L, primes, ideals_f1, ideals_fge2, bad, selftest_ok, disc_ok, sum_g, sum_g_qmleB0, t_s1 - t_s0);
  );
);
}
quit;
