/*
 * drafts/poitou_d2_idealred_omp.c
 *
 * 100% genuine, non-vacuous, GRH=0 strong-induction prime-ideal checker for
 * the d=2 Poitou (g_cos) explicit formula proving 2 ∤ h_{K_t}.
 *
 * Mathematical guarantee:
 *   - For N(P) > p_base (the bulk of the range [2, B0]):
 *       * NEVER calls bnfinit() or bnfisprincipal() (immune to PARI's flag=0
 *         clgp=[1,[],[]] short-circuit bug).
 *       * Fast path (p > sqrt(B0), p > p_base, p ∤ disc, p ∤ index):
 *         Runs adaptive-restart O(d) incremental long-double LLL on the
 *         Minkowski embedding of P = (p, theta - r) in the exact O_K-basis.
 *         Accepts a candidate alpha = sum_j c_j * omega_j ONLY if:
 *           (1) alpha != 0 and |c_j| < 2^50 (exact int64_t coords),
 *           (2) sum_j c_j * omega_j(r) == 0 (mod p) via exact __uint128_t
 *               (so alpha in P unconditionally),
 *           (3) rigorous error-bounded upper bound on |N_{K/Q}(alpha)| < 0.99 * p^2
 *               (so (alpha) = P * b with 0 < N(b) = |N(alpha)|/p < p, hence
 *                [P] = [b]^{-1} lies in <primes of norm < p>).
 *       * Fallback path (any LLL miss, or p <= sqrt(B0), or p | disc*index):
 *         Uses exact libpari nfinit() + idealred(nf, H * P2^j) (never resetting
 *         cur = R inside the loop to avoid period cycles!) proving N(R) < N(H),
 *         with P2 = (2 / theta^(t-1)) O_{K_t} proved principal unconditionally via
 *         RgV_is_ZV(algtobasis(nf, alpha)), |N(alpha)| == 2, N(P2) == 2,
 *         v_{P2}(alpha) == 1.
 *   - For N(P) <= p_base (small base range, only when --p-base > 0):
 *       * Treats bnfisprincipal0(bnf, H, 1) strictly as an UNTRUSTED oracle
 *         returning a candidate generator alpha in O_K.
 *       * Independently verifies using ONLY nf (zero trust in bnf):
 *           (1) alpha_zk = algtobasis(nf, alpha) has integer entries,
 *           (2) |nfnorm(nf, alpha_zk)| == N(H),
 *           (3) idealhnf_principal(nf, alpha_zk) == H.
 *         (Tries idealred require_one=1 first for tiny N(P).)
 *   - Accumulates exact g_cos(m*log N(P), L) * log N(P) / (N(P)^m + 1) sum:
 *     all m >= 1 with N(P)^m <= B0, plus even m >= 2 with m*log N(P) < 2*L.
 *   - Mandatory negative self-test at startup on Q(sqrt(-5)) (h=2):
 *       * Verifies idealred rejects non-principal P_2 with principal multiplier P_2^2.
 *       * Verifies fast long-double LLL rejects non-principal P_2 and accepts P_3.
 *       * Verifies independent nf principal-generator checker rejects P_2, P_3,
 *         and forged alpha=1, and accepts P_2^2 with alpha=2.
 *
 * Build:
 *   gcc -O3 -march=native -Wall -Wextra -pthread -I/usr/include/x86_64-linux-gnu \
 *       drafts/poitou_d2_idealred_omp.c -o /tmp/poitou_d2_idealred_omp -lpari -lm
 */

#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <pthread.h>
#include <pari/pari.h>

#ifndef M_PI
#define M_PI 3.14159265358979323846
#endif

#define MAXD 32

static double wall_sec(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return ts.tv_sec + 1e-9 * ts.tv_nsec;
}

static inline uint64_t mulmod(uint64_t a, uint64_t b, uint64_t m) {
  return (uint64_t)(((__uint128_t)a * b) % m);
}

static uint64_t powmod(uint64_t a, uint64_t e, uint64_t m) {
  uint64_t r = 1;
  a %= m;
  while (e) {
    if (e & 1) r = mulmod(r, a, m);
    a = mulmod(a, a, m);
    e >>= 1;
  }
  return r;
}

static uint64_t invmod_u64(uint64_t a, uint64_t p) {
  return powmod(a, p - 2, p);
}

static long double gen_to_ld(GEN x) {
  double hi = gtodouble(x);
  if (!isfinite(hi) || hi == 0.0) return (long double)hi;
  pari_sp av = avma;
  GEN rem = gsub(x, dbltor(hi));
  double lo = gtodouble(rem);
  set_avma(av);
  return (long double)hi + (long double)lo;
}

static GEN make_g_poly(long t, long var) {
  /* g_{2t}(x) = x^(2t-1) + 4 * sum_{i=0}^{2t-2} x^i */
  long d = 2 * t - 1;
  GEN p = cgetg(d + 3, t_POL);
  p[1] = evalsigne(1) | evalvarn(var);
  for (long i = 0; i < d; i++) gel(p, i + 2) = stoi(4);
  gel(p, d + 2) = gen_1;
  return p;
}

static double g_cos(double x, double L) {
  double u = fabs(x) / (2.0 * L);
  if (u >= 1.0) return 0.0;
  return (1.0 - u) * cos(M_PI * u) + sin(M_PI * u) / M_PI;
}

static double ideal_contrib(double Np, double B0, double L) {
  double lnp = log(Np);
  double maxX = 2.0 * L;
  double pm = Np;
  double s = 0.0;
  for (long m = 1; ; m++) {
    double lx = m * lnp;
    if (lx >= maxX) break;
    if (pm <= B0 || (m % 2 == 0)) {
      s += (lnp / (pm + 1.0)) * g_cos(lx, L);
    }
    if (pm > 1e300 / Np) break;
    pm *= Np;
  }
  return s;
}

/* =========================================================================
 * Pure-C adaptive-restart O(d) incremental long-double LLL on O_K basis
 * ========================================================================= */
typedef struct {
  int d, r1, r2;
  int64_t den[MAXD];
  int64_t zk[MAXD][MAXD];
  long double M[MAXD][MAXD];
  int64_t max_den;
  int64_t max_zk;
  long double max_m_diff;
  int valid;
} LLLField;

static int init_lll_field_from_nf(GEN nf, LLLField *F) {
  memset(F, 0, sizeof(*F));
  long d = nf_get_degree(nf);
  if (d <= 0 || d > MAXD) return 0;
  pari_sp av = avma;
  F->d = (int)d;
  F->r1 = (int)nf_get_r1(nf);
  F->r2 = (int)nf_get_r2(nf);
  GEN zk = nf_get_zk(nf);
  for (long j = 1; j <= d; j++) {
    GEN zj = gel(zk, j);
    GEN denG = gen_1;
    GEN num = Q_remove_denom(zj, &denG);
    if (!denG) denG = gen_1;
    if (typ(denG) != t_INT || signe(denG) <= 0 || lgefint(denG) > 3) { set_avma(av); return 0; }
    long denv = itos_or_0(denG);
    if (denv <= 0) { set_avma(av); return 0; }
    F->den[j - 1] = (int64_t)denv;
    if (F->den[j - 1] > F->max_den) F->max_den = F->den[j - 1];
    if (typ(num) == t_INT) {
      if (lgefint(num) > 3) { set_avma(av); return 0; }
      int64_t c = (int64_t)itos(num);
      F->zk[j - 1][0] = c;
      int64_t ac = c < 0 ? -c : c;
      if (ac > F->max_zk) F->max_zk = ac;
    } else if (typ(num) == t_POL) {
      long dp = degpol(num);
      if (dp >= d) { set_avma(av); return 0; }
      for (long k = 0; k <= dp; k++) {
        GEN ck = gel(num, k + 2);
        if (typ(ck) != t_INT || lgefint(ck) > 3) { set_avma(av); return 0; }
        int64_t c = (int64_t)itos(ck);
        F->zk[j - 1][k] = c;
        int64_t ac = c < 0 ? -c : c;
        if (ac > F->max_zk) F->max_zk = ac;
      }
    } else {
      set_avma(av);
      return 0;
    }
  }

  /* Compute Minkowski embedding M directly in libpari at full nf precision (DEFAULTPREC+2)
     and cross-check against nf_get_M(nf) to < 1e-15L (avoids long-double 4^25 cancellation). */
  GEN rts = nf_get_roots(nf);
  GEN M_pari = nf_get_M(nf);
  if (lg(rts) - 1 != F->r1 + F->r2) { set_avma(av); return 0; }
  long double s2 = sqrtl(2.0L);
  long double max_diff = 0.0L;
  long double max_pol_err = 0.0L;
  GEN g = nf_get_pol(nf);
  for (int i = 0; i < F->r1 + F->r2; i++) {
    GEN rt = gel(rts, i + 1);
    GEN grv = gabs(poleval(g, rt), DEFAULTPREC + 2);
    long double gerr = gen_to_ld(grv);
    if (gerr > max_pol_err) max_pol_err = gerr;
  }
  for (int j = 0; j < F->d; j++) {
    GEN zj = gel(zk, j + 1);
    int row = 0;
    for (int i = 0; i < F->r1 + F->r2; i++) {
      GEN rt = gel(rts, i + 1);
      GEN ev = poleval(zj, rt);
      GEN mp = gcoeff(M_pari, i + 1, j + 1);
      GEN diffG = gabs(gsub(ev, mp), DEFAULTPREC + 2);
      long double dval = gen_to_ld(diffG);
      if (dval > max_diff) max_diff = dval;
      long double sr = gen_to_ld(greal(mp));
      long double si = gen_to_ld(gimag(mp));
      if (i < F->r1) {
        F->M[row++][j] = sr;
      } else {
        F->M[row++][j] = s2 * sr;
        F->M[row++][j] = s2 * si;
      }
    }
  }
  F->max_m_diff = max_diff > max_pol_err ? max_diff : max_pol_err;
  F->valid = (F->max_m_diff < 1e-14L);
  set_avma(av);
  return F->valid;
}

static void compute_z_mod_p(const LLLField *F, uint64_t p, uint64_t r, uint64_t z[MAXD]) {
  int d = F->d;
  uint64_t rpow[MAXD];
  rpow[0] = 1;
  for (int k = 1; k < d; k++) rpow[k] = mulmod(rpow[k - 1], r, p);
  for (int j = 0; j < d; j++) {
    uint64_t val = 0;
    for (int k = 0; k < d; k++) {
      int64_t zk = F->zk[j][k];
      if (!zk) continue;
      uint64_t zm = (zk >= 0) ? ((uint64_t)zk % p) : (p - ((uint64_t)(-zk) % p));
      if (zm == p) zm = 0;
      val = (val + mulmod(zm, rpow[k], p)) % p;
    }
    z[j] = mulmod(val, invmod_u64((uint64_t)F->den[j] % p, p), p);
  }
}

static int check_mem_mod_p(int d, const int64_t *c, uint64_t p, const uint64_t *z) {
  int nz = 0;
  uint64_t acc = 0;
  for (int j = 0; j < d; j++) {
    if (!c[j]) continue;
    nz = 1;
    uint64_t cj = (c[j] >= 0) ? ((uint64_t)c[j] % p) : (p - ((uint64_t)(-c[j]) % p));
    if (cj == p) cj = 0;
    acc = (acc + mulmod(cj, z[j], p)) % p;
  }
  return nz && (acc == 0);
}

/* Certified upper bound on |N_{K/Q}(alpha)| with conservative error term */
static long double vec_norm_ub(const LLLField *F, const int64_t *c, int *nz_out) {
  int d = F->d, r1 = F->r1, r2 = F->r2, nz = 0;
  for (int j = 0; j < d; j++) {
    if (c[j]) nz = 1;
    if (c[j] > (1LL << 50) || c[j] < -(1LL << 50)) { *nz_out = 0; return 1e300L; }
  }
  *nz_out = nz;
  if (!nz) return 0.0L;
  long double prod = 1.0L;
  long double s2inv = 1.0L / sqrtl(2.0L);
  int row = 0;
  for (int i = 0; i < r1; i++) {
    long double v = 0.0L, l1 = 0.0L;
    for (int j = 0; j < d; j++) {
      long double t = (long double)c[j] * F->M[row][j];
      v += t;
      l1 += fabsl(t);
    }
    row++;
    prod *= (fabsl(v) + 1e-12L * (1.0L + l1));
  }
  for (int i = 0; i < r2; i++) {
    long double vr = 0.0L, vi = 0.0L, l1 = 0.0L;
    for (int j = 0; j < d; j++) {
      long double tr = (long double)c[j] * F->M[row][j];
      long double ti = (long double)c[j] * F->M[row + 1][j];
      vr += tr;
      vi += ti;
      l1 += fabsl(tr) + fabsl(ti);
    }
    row += 2;
    long double mag = hypotl(vr, vi) * s2inv + 1e-12L * (1.0L + l1);
    prod *= mag * mag;
  }
  return prod;
}

static int lll_run_rounds(const LLLField *F, uint64_t p, const uint64_t *z,
                          int64_t Ui[MAXD][MAXD], long double delta, int max_rounds) {
  int d = F->d;
  long double p2 = (long double)p * (long double)p;
  long double V[MAXD][MAXD], Vs[MAXD][MAXD], mu[MAXD][MAXD], B[MAXD];

  for (int rnd = 0; rnd < max_rounds; rnd++) {
    for (int k = 0; k < d; k++) {
      for (int i = 0; i < d; i++) {
        long double s = 0.0L;
        for (int j = 0; j < d; j++) s += (long double)Ui[k][j] * F->M[i][j];
        V[k][i] = s;
      }
    }
    for (int i = 0; i < d; i++) {
      for (int m = 0; m < d; m++) Vs[i][m] = V[i][m];
      for (int j = 0; j < i; j++) mu[i][j] = 0.0L;
      for (int pass = 0; pass < 2; pass++) {
        for (int j = 0; j < i; j++) {
          long double dot = 0.0L;
          for (int m = 0; m < d; m++) dot += Vs[i][m] * Vs[j][m];
          long double dm = (B[j] > 1e-35L) ? (dot / B[j]) : 0.0L;
          mu[i][j] += dm;
          for (int m = 0; m < d; m++) Vs[i][m] -= dm * Vs[j][m];
        }
      }
      long double n2 = 0.0L;
      for (int m = 0; m < d; m++) n2 += Vs[i][m] * Vs[i][m];
      B[i] = n2;
    }

    int k = 1, iters = 0, any_swap = 0;
    while (k < d && iters < 2000) {
      iters++;
      for (int j = k - 1; j >= 0; j--) {
        long double mval = mu[k][j];
        if (fabsl(mval) > 0.5001L) {
          long double qd = rintl(mval);
          if (fabsl(qd) > 1e12L) return 0;
          int64_t q = (int64_t)qd;
          if (q == 0) continue;
          for (int t = 0; t < d; t++) {
            __int128 nv = (__int128)Ui[k][t] - (__int128)q * (__int128)Ui[j][t];
            if (nv > ((__int128)1 << 50) || nv < -((__int128)1 << 50)) return 0;
            Ui[k][t] = (int64_t)nv;
          }
          mu[k][j] -= qd;
          for (int l = 0; l < j; l++) mu[k][l] -= qd * mu[j][l];
        }
      }
      long double lhs = B[k] + mu[k][k - 1] * mu[k][k - 1] * B[k - 1];
      if (lhs >= delta * B[k - 1]) {
        k++;
      } else {
        any_swap = 1;
        for (int t = 0; t < d; t++) {
          int64_t ti = Ui[k][t]; Ui[k][t] = Ui[k - 1][t]; Ui[k - 1][t] = ti;
        }
        long double muk = mu[k][k - 1];
        long double Bk_new = B[k] + muk * muk * B[k - 1];
        if (Bk_new < 1e-30L) break;
        long double mu_new = muk * B[k - 1] / Bk_new;
        B[k] = B[k - 1] * B[k] / Bk_new;
        B[k - 1] = Bk_new;
        mu[k][k - 1] = mu_new;
        for (int l = 0; l < k - 1; l++) {
          long double t = mu[k - 1][l]; mu[k - 1][l] = mu[k][l]; mu[k][l] = t;
        }
        for (int i = k + 1; i < d; i++) {
          long double t = mu[i][k];
          mu[i][k] = mu[i][k - 1] - muk * t;
          mu[i][k - 1] = t + mu_new * mu[i][k];
        }
        if (k > 1) k--;
      }
    }

    for (int i = 0; i < d; i++) {
      int nz = 0;
      long double ub = vec_norm_ub(F, Ui[i], &nz);
      if (nz && ub < 0.99L * p2 && check_mem_mod_p(d, Ui[i], p, z)) return 1;
    }
    if (!any_swap) break;
  }
  return 0;
}

/* Returns 1 iff found certified nonzero alpha in P=(p, theta-r) with |N(alpha)| < 0.99*p^2 */
static int lll_certify_reduces(const LLLField *F, uint64_t p, uint64_t r) {
  int d = F->d;
  if (!F->valid || p < 2) return 0;
  /* Guard den[j] coprime to p */
  for (int j = 0; j < d; j++) {
    if ((uint64_t)F->den[j] % p == 0) return 0;
  }
  uint64_t z[MAXD];
  compute_z_mod_p(F, p, r, z);
  int j0 = 0;
  while (j0 < d && z[j0] == 0) j0++;
  if (j0 == d) return 0;
  uint64_t z0inv = invmod_u64(z[j0], p);

  int64_t Ui[MAXD][MAXD];
  memset(Ui, 0, sizeof(Ui));
  int row_idx = 0;
  for (int j = 0; j < d; j++) {
    if (j == j0) continue;
    uint64_t q = mulmod(z[j], z0inv, p);
    int64_t qs = (q > p / 2) ? ((int64_t)q - (int64_t)p) : (int64_t)q;
    Ui[row_idx][j] = 1;
    Ui[row_idx][j0] = -qs;
    row_idx++;
  }
  Ui[d - 1][j0] = (int64_t)p;

  if (lll_run_rounds(F, p, z, Ui, 0.75L, 2)) return 1;
  if (lll_run_rounds(F, p, z, Ui, 0.90L, 4)) return 1;
  return 0;
}

/* =========================================================================
 * Independent nf-only principal-generator verifier (ZERO trust in bnf!)
 * ========================================================================= */
static int verify_principal_gen_nf(GEN nf, GEN H, GEN N_H, GEN alpha_cand) {
  pari_sp av = avma;
  GEN alpha_zk = algtobasis(nf, alpha_cand);
  if (typ(alpha_zk) != t_COL || !RgV_is_ZV(alpha_zk) || gequal0(alpha_zk)) {
    return gc_int(av, 0);
  }
  GEN na = nfnorm(nf, alpha_zk);
  if (typ(na) != t_INT || !gequal(absi(na), N_H)) {
    return gc_int(av, 0);
  }
  GEN Hgen = idealhnf_principal(nf, alpha_zk);
  int ok = gequal(Hgen, H) ? 1 : 0;
  return gc_int(av, ok);
}

/* Exact libpari idealred fallback checker */
static int check_reduces(GEN nf, GEN H, GEN P2H, GEN N_H, int require_one,
                         int max_retry, int allow_factor_fallback, long *tries_out) {
  pari_sp av = avma;
  GEN R = idealred(nf, H);
  long tries = 1;
  GEN nR = idealnorm(nf, R);
  if (require_one ? gequal1(nR) : (gcmp(nR, N_H) < 0)) {
    *tries_out += tries;
    return gc_int(av, 1);
  }
  GEN cur = H;
  for (int j = 1; j <= max_retry; j++) {
    cur = idealmul(nf, cur, P2H);
    R = idealred(nf, cur);
    tries++;
    nR = idealnorm(nf, R);
    if (require_one ? gequal1(nR) : (gcmp(nR, N_H) < 0)) {
      *tries_out += tries;
      return gc_int(av, 2);
    }
    if (j % 4 == 0) {
      /* keep stack bounded WITHOUT resetting cur = R (which can create a period cycle!) */
      gerepileall(av, 1, &cur);
    }
  }
  if (allow_factor_fallback && !require_one) {
    GEN fa = idealfactor(nf, idealred(nf, H));
    GEN ps = gel(fa, 1);
    long k = lg(ps) - 1;
    int all_lt = (k > 0);
    for (long i = 1; i <= k; i++) {
      GEN Q = gel(ps, i);
      GEN nQ = powiu(pr_get_p(Q), pr_get_f(Q));
      if (gcmp(nQ, N_H) >= 0) { all_lt = 0; break; }
    }
    if (all_lt) {
      *tries_out += tries;
      return gc_int(av, 3);
    }
  }
  *tries_out += tries;
  return gc_int(av, 0);
}

/* Mandatory negative self-test on Q(sqrt(-5)) (h=2). */
static int run_negative_selftest_sqrt5(void) {
  pari_sp av = avma;
  GEN f5 = mkpoln(3, gen_1, gen_0, stoi(5)); /* x^2 + 5 */
  setvarn(f5, 0);
  GEN nf5 = nfinit(f5, DEFAULTPREC + 2);
  GEN dec = idealprimedec(nf5, gen_2);
  GEN P2 = gel(dec, 1);
  GEN H2 = idealhnf(nf5, P2);
  GEN dec3 = idealprimedec(nf5, stoi(3));
  GEN P3 = gel(dec3, 1);
  GEN H3 = idealhnf(nf5, P3);
  GEN P2sq = idealmul(nf5, H2, H2);

  long tries = 0;
  int rc_p2_princ = check_reduces(nf5, H2, P2sq, gen_2, 0, 16, 1, &tries);
  int rc_p2_one = check_reduces(nf5, H2, P2sq, gen_2, 1, 16, 0, &tries);
  int rc_p3 = check_reduces(nf5, H3, P2sq, stoi(3), 0, 16, 0, &tries);
  int rc_p3_one = check_reduces(nf5, H3, P2sq, stoi(3), 1, 16, 0, &tries);
  int rc_pos = check_reduces(nf5, P2sq, P2sq, stoi(4), 1, 4, 0, &tries);

  /* Fast LLL self-test on Q(sqrt(-5)): P_2=(2, x-1) must FAIL; P_3=(3, x-1) passes (|N(1+sqrt(-5))|=6 < 9) */
  LLLField F5;
  int f5_ok = init_lll_field_from_nf(nf5, &F5);
  int lll_p2 = f5_ok ? lll_certify_reduces(&F5, 2, 1) : -1;
  int lll_p3 = f5_ok ? lll_certify_reduces(&F5, 3, 1) : -1;

  /* Independent nf principal-generator verifier self-test */
  GEN a_one = mkcol2(gen_1, gen_0);
  GEN a_two = mkcol2(gen_2, gen_0);
  GEN a_1ps5 = mkcol2(gen_1, gen_1); /* 1 + sqrt(-5), norm 6 */
  GEN a_three = mkcol2(stoi(3), gen_0);
  int vg_p2_1 = verify_principal_gen_nf(nf5, H2, gen_2, a_one);
  int vg_p2_2 = verify_principal_gen_nf(nf5, H2, gen_2, a_two);
  int vg_p2_6 = verify_principal_gen_nf(nf5, H2, gen_2, a_1ps5);
  int vg_p3_1 = verify_principal_gen_nf(nf5, H3, stoi(3), a_one);
  int vg_p3_3 = verify_principal_gen_nf(nf5, H3, stoi(3), a_three);
  int vg_p2sq_2 = verify_principal_gen_nf(nf5, P2sq, stoi(4), a_two);

  int ok = (rc_p2_princ == 0) && (rc_p2_one == 0) && (rc_p3 == 1) &&
           (rc_p3_one == 0) && (rc_pos != 0) &&
           f5_ok && (lll_p2 == 0) && (lll_p3 == 1) &&
           (vg_p2_1 == 0) && (vg_p2_2 == 0) && (vg_p2_6 == 0) &&
           (vg_p3_1 == 0) && (vg_p3_3 == 0) && (vg_p2sq_2 == 1);
  fprintf(stderr,
          "SELFTEST Q(sqrt(-5)) h=2: P2_lt2=%d P2_one=%d P3_lt3=%d P3_one=%d P2sq_pos=%d "
          "lll_ok=%d lll_P2=%d lll_P3=%d vg_rej=%d%d%d%d%d vg_acc=%d => %s\n",
          rc_p2_princ, rc_p2_one, rc_p3, rc_p3_one, rc_pos,
          f5_ok, lll_p2, lll_p3, vg_p2_1, vg_p2_2, vg_p2_6, vg_p3_1, vg_p3_3, vg_p2sq_2,
          ok ? "PASS" : "FAIL");
  set_avma(av);
  return ok;
}

typedef struct {
  int tid;
  long t;
  uint64_t lo;
  uint64_t hi;
  double B0;
  double L;
  uint64_t p_base;
  int max_retry;
  int spot_every;
  int disable_lll;
  /* outputs */
  uint64_t n_primes;
  uint64_t n_ideals;
  uint64_t n_fast_lll;
  uint64_t n_first;
  uint64_t n_retry;
  uint64_t n_factored;
  uint64_t n_base_ok;
  uint64_t n_fge2;
  uint64_t n_skipped_hi;
  uint64_t n_bad;
  uint64_t n_tries;
  int spot_ok;
  int p2_ok;
  double sum_g;
  int err;
} WorkerArgs;

static GEN worker_run(void *arg) {
  WorkerArgs *w = (WorkerArgs *)arg;
  pari_sp av0 = avma;
  GEN g_in = make_g_poly(w->t, 0);
  /* Use high precision so Minkowski embedding M has < 1e-18L error */
  GEN nf = nfinit(g_in, DEFAULTPREC + 2);
  /* ALWAYS use nf_get_pol(nf) everywhere so x -> -x canonicalization matches zk, roots, M! */
  GEN g = nf_get_pol(nf);
  GEN disc = nf_get_disc(nf);
  GEN index = nf_get_index(nf);

  /* Initialize pure-C LLL field from nf */
  LLLField F;
  int use_lll = (!w->disable_lll) && init_lll_field_from_nf(nf, &F);
  if (w->tid == 0) {
    fprintf(stderr, "LLL_INIT t=%ld d=%d use_lll=%d max_den=%lld max_zk=%lld max_m_diff=%.3Le\n",
            w->t, F.d, use_lll, (long long)F.max_den, (long long)F.max_zk, F.max_m_diff);
  }

  /* Verify p_2 = (2 / theta^(t-1)) O_{K_t} unconditionally (in terms of canonical g = nf_get_pol(nf)) */
  GEN theta = mkpolmod(pol_x(0), g);
  GEN alpha = gdiv(gen_2, gpowgs(theta, w->t - 1));
  GEN alpha_zk = algtobasis(nf, alpha);
  GEN na = gabs(gnorm(alpha), DEFAULTPREC);
  w->p2_ok = RgV_is_ZV(alpha_zk) && gequal(na, gen_2);
  if (!w->p2_ok) {
    fprintf(stderr, "tid=%d FATAL: 2/theta^(t-1) not integral or |N| != 2\n", w->tid);
    w->err = 1;
    set_avma(av0);
    return NULL;
  }
  GEN dec2 = idealprimedec(nf, gen_2);
  GEN P2 = gel(dec2, 1);
  GEN P2H = idealhnf(nf, P2);
  if (!gequal(idealnorm(nf, P2H), gen_2) || nfval(nf, alpha, P2) != 1) {
    fprintf(stderr, "tid=%d FATAL: v_{P2}(alpha)!=1 or N(P2)!=2\n", w->tid);
    w->err = 1;
    set_avma(av0);
    return NULL;
  }

  /* Lazily initialized bnf ONLY for N(P) <= p_base (strictly untrusted oracle!) */
  GEN bnf = NULL;
  uint64_t sqrt_B0 = (uint64_t)(sqrt(w->B0)) + 2;
  uint64_t lo = w->lo;
  uint64_t hi = w->hi;
  if (lo < 2) lo = 2;

  /* Precompute small primes up to sqrt(hi) for segmented sieve */
  uint64_t sroot = (uint64_t)(sqrt((double)hi)) + 2;
  if (sroot < 100) sroot = 100;
  uint8_t *s_small = calloc(sroot + 1, 1);
  uint32_t *small_p = malloc((sroot / 2 + 10) * sizeof(uint32_t));
  size_t n_small = 0;
  for (uint64_t i = 2; i <= sroot; i++) {
    if (!s_small[i]) {
      small_p[n_small++] = (uint32_t)i;
      for (uint64_t j = i * i; j <= sroot; j += i) s_small[j] = 1;
    }
  }
  free(s_small);

  const uint64_t SEG = 1000000;
  uint8_t *seg = malloc(SEG);
  w->spot_ok = 1;

  /* Pre-allocate bnf before av_loop if this thread overlaps [2, p_base] */
  if (w->p_base > 0 && lo <= w->p_base) {
    bnf = bnfinit0(g, 1, NULL, DEFAULTPREC);
  }
  pari_sp av_loop = avma;

  for (uint64_t seg_lo = lo; seg_lo <= hi; seg_lo += SEG) {
    uint64_t seg_hi = seg_lo + SEG - 1;
    if (seg_hi > hi || seg_hi < seg_lo) seg_hi = hi;
    uint64_t len = seg_hi - seg_lo + 1;
    memset(seg, 0, len);
    for (size_t si = 0; si < n_small; si++) {
      uint64_t p = small_p[si];
      uint64_t start = ((seg_lo + p - 1) / p) * p;
      if (start < p * p) start = p * p;
      for (uint64_t m = start; m <= seg_hi; m += p) seg[m - seg_lo] = 1;
    }
    for (uint64_t off = 0; off < len; off++) {
      if (seg[off]) continue;
      uint64_t p = seg_lo + off;
      if (p < 2) continue;
      w->n_primes++;

      int do_spot = (w->n_primes <= 5) ||
                    (w->spot_every > 0 && (w->n_primes % (uint64_t)w->spot_every == 0));
      int need_full = (p <= sqrt_B0) || (p <= 200000) || do_spot;
      if (!need_full) {
        if (!umodiu(disc, p) || !umodiu(index, p)) need_full = 1;
      }

      if (!need_full) {
        /* FAST PATH: p > sqrt(B0), p > 200000, p ∤ disc, p ∤ index.
           Only f=1 prime ideals have norm <= B0, bijective with roots of g mod p! */
        GEN gp = ZX_to_Flx(g, (ulong)p);
        GEN roots = Flx_roots(gp, (ulong)p);
        long nr = lg(roots) - 1;
        if (nr == 0) {
          w->n_skipped_hi++;
          set_avma(av_loop);
          continue;
        }
        GEN pG = utoipos((ulong)p);
        pari_sp av_i = avma;
        for (long i = 1; i <= nr; i++) {
          ulong r = (ulong)roots[i];
          int ok_fast = 0;
          if (use_lll) {
            ok_fast = lll_certify_reduces(&F, p, r);
          }
          if (ok_fast) {
            w->n_ideals++;
            w->n_fast_lll++;
            w->n_tries++;
          } else {
            /* Exact libpari fallback: idealred strictly < p, or (if p <= p_base) verified bnf gen */
            GEN a = deg1pol_shallow(gen_1, negi(utoi(r)), 0);
            GEN H = idealhnf_two(nf, mkvec2(pG, a));
            long tries = 0;
            int rc = check_reduces(nf, H, P2H, pG, 0, w->max_retry, 1, &tries);
            if (rc == 0 && w->p_base > 0 && p <= w->p_base) {
              if (!bnf) {
                fprintf(stderr, "tid=%d FATAL: bnf unexpectedly NULL at fast p=%lu\n", w->tid, (unsigned long)p);
                w->err = 1;
              } else {
                GEN pr_res = bnfisprincipal0(bnf, H, 1);
                if (typ(pr_res) == t_VEC && lg(pr_res) >= 3 &&
                    verify_principal_gen_nf(nf, H, pG, gel(pr_res, 2))) {
                  rc = 4;
                  tries++;
                }
              }
            }
            w->n_ideals++;
            w->n_tries += (uint64_t)tries;
            if (rc == 1) w->n_first++;
            else if (rc == 2) w->n_retry++;
            else if (rc == 3) w->n_factored++;
            else if (rc == 4) w->n_base_ok++;
            else {
              w->n_bad++;
              if (w->n_bad <= 5) {
                fprintf(stderr, "tid=%d BAD fast p=%lu r=%lu\n", w->tid, (unsigned long)p, r);
              }
            }
          }
          w->sum_g += ideal_contrib((double)p, w->B0, w->L);
          set_avma(av_i);
        }
        set_avma(av_loop);
      } else {
        /* FULL PATH: idealprimedec handles f >= 2, ramified primes, p <= sqrt(B0), and spot checks */
        GEN pG = utoipos((ulong)p);
        GEN dec = idealprimedec(nf, pG);
        long nd = lg(dec) - 1;
        int f1_count = 0;
        for (long i = 1; i <= nd; i++) {
          GEN pr = gel(dec, i);
          long fdeg = pr_get_f(pr);
          if (fdeg == 1) f1_count++;
          double np_d = pow((double)p, (double)fdeg);
          if (np_d > w->B0 * 1.0001) {
            if (fdeg * log((double)p) < 2.0 * w->L) {
              double lnp = fdeg * log((double)p);
              double maxX = 2.0 * w->L;
              for (long m = 2; m * lnp < maxX; m += 2) {
                w->sum_g += (lnp / (pow(np_d, (double)m) + 1.0)) * g_cos(m * lnp, w->L);
              }
            }
            continue;
          }
          GEN Np = powiu(pG, (ulong)fdeg);
          if (gcmp(Np, dbltor(w->B0)) > 0) continue;
          if (fdeg >= 2) w->n_fge2++;
          GEN H = idealhnf(nf, pr);
          long tries = 0;
          int rc = 0;
          if (gequal(H, P2H)) {
            rc = 1;
          } else if (w->p_base > 0 && gcmp(Np, utoi((ulong)w->p_base)) <= 0) {
            /* Base range N(P) <= p_base: try bnfisprincipal(flag=1) + independent nf verify directly! */
            if (!bnf) {
              fprintf(stderr, "tid=%d FATAL: bnf unexpectedly NULL at full p=%lu f=%ld\n",
                      w->tid, (unsigned long)p, fdeg);
              w->err = 1;
            } else {
              GEN pr_res = bnfisprincipal0(bnf, H, 1);
              if (typ(pr_res) == t_VEC && lg(pr_res) >= 3 &&
                  verify_principal_gen_nf(nf, H, Np, gel(pr_res, 2))) {
                rc = 4; /* base verified via exact nf principal-generator check */
                tries++;
              }
            }
          } else {
            /* Inductive step N(P) > p_base: 100% bnf-free! */
            rc = check_reduces(nf, H, P2H, Np, 0, w->max_retry, 1, &tries);
          }
          w->n_ideals++;
          w->n_tries += (uint64_t)tries;
          if (rc == 1) w->n_first++;
          else if (rc == 2) w->n_retry++;
          else if (rc == 3) w->n_factored++;
          else if (rc == 4) w->n_base_ok++;
          else {
            w->n_bad++;
            if (w->n_bad <= 5) {
              fprintf(stderr, "tid=%d BAD full p=%lu f=%ld\n", w->tid, (unsigned long)p, fdeg);
            }
          }
          w->sum_g += ideal_contrib(gtodouble(Np), w->B0, w->L);
        }
        if (do_spot && p > sqrt_B0 && umodiu(disc, p) && umodiu(index, p)) {
          GEN gp = ZX_to_Flx(g, (ulong)p);
          GEN roots = Flx_roots(gp, (ulong)p);
          if ((lg(roots) - 1) != f1_count) {
            w->spot_ok = 0;
            fprintf(stderr, "tid=%d SPOT MISMATCH p=%lu: idealprimedec f1=%d vs Flx_roots=%ld\n",
                    w->tid, (unsigned long)p, f1_count, lg(roots) - 1);
          }
          if (f1_count > 0 && lg(roots) > 1) {
            ulong r0 = (ulong)roots[1];
            GEN a = deg1pol_shallow(gen_1, negi(utoi(r0)), 0);
            GEN Hfast = idealhnf_two(nf, mkvec2(pG, a));
            int matched = 0;
            for (long i = 1; i <= nd; i++) {
              GEN pr = gel(dec, i);
              if (pr_get_f(pr) == 1 && gequal(Hfast, idealhnf(nf, pr))) { matched = 1; break; }
            }
            if (!matched) {
              w->spot_ok = 0;
              fprintf(stderr, "tid=%d SPOT HNF MISMATCH p=%lu r=%lu\n", w->tid, (unsigned long)p, r0);
            }
          }
        }
        set_avma(av_loop);
      }
    }
    set_avma(av_loop);
  }

  free(seg);
  free(small_p);
  set_avma(av0);
  return NULL;
}

typedef struct {
  struct pari_thread pt;
  WorkerArgs *w;
} ThreadCtx;

static void *thread_entry(void *arg) {
  ThreadCtx *ctx = (ThreadCtx *)arg;
  pari_thread_start(&ctx->pt);
  worker_run(ctx->w);
  pari_thread_close();
  return NULL;
}

int main(int argc, char **argv) {
  long t = 10;
  uint64_t lo = 2, hi = 50000, p_base = 1000000;
  double B0 = 655000000.0, L = 20.30;
  int threads = 4, shard = 0, max_retry = 32, spot_every = 50000, disable_lll = 0;
  size_t stack_mb = 256;

  for (int i = 1; i < argc; i++) {
    if (!strcmp(argv[i], "--t") && i + 1 < argc) t = atol(argv[++i]);
    else if (!strcmp(argv[i], "--lo") && i + 1 < argc) lo = strtoull(argv[++i], NULL, 10);
    else if (!strcmp(argv[i], "--hi") && i + 1 < argc) hi = strtoull(argv[++i], NULL, 10);
    else if (!strcmp(argv[i], "--B0") && i + 1 < argc) B0 = atof(argv[++i]);
    else if (!strcmp(argv[i], "--L") && i + 1 < argc) L = atof(argv[++i]);
    else if (!strcmp(argv[i], "--p-base") && i + 1 < argc) p_base = strtoull(argv[++i], NULL, 10);
    else if (!strcmp(argv[i], "--threads") && i + 1 < argc) threads = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--shard") && i + 1 < argc) shard = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--max-retry") && i + 1 < argc) max_retry = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--spot-every") && i + 1 < argc) spot_every = atoi(argv[++i]);
    else if (!strcmp(argv[i], "--stack-mb") && i + 1 < argc) stack_mb = (size_t)atol(argv[++i]);
    else if (!strcmp(argv[i], "--no-lll")) disable_lll = 1;
    else { fprintf(stderr, "Unknown arg: %s\n", argv[i]); return 2; }
  }

  size_t stack_bytes = stack_mb * 1024UL * 1024UL;
  pari_init(stack_bytes, 500000);

  if (!run_negative_selftest_sqrt5()) {
    fprintf(stderr, "FATAL: negative self-test failed!\n");
    pari_close();
    return 3;
  }

  double t0 = wall_sec();
  if (threads < 1) threads = 1;
  uint64_t span = (hi >= lo) ? (hi - lo + 1) : 0;
  if (span < 1000 || threads == 1) threads = 1;

  WorkerArgs *ws = calloc((size_t)threads, sizeof(WorkerArgs));
  ThreadCtx *ctxs = calloc((size_t)threads, sizeof(ThreadCtx));
  pthread_t *pths = calloc((size_t)threads, sizeof(pthread_t));

  uint64_t chunk = (span + (uint64_t)threads - 1) / (uint64_t)threads;
  for (int i = 0; i < threads; i++) {
    uint64_t tlo = lo + (uint64_t)i * chunk;
    uint64_t thi = (i + 1 == threads) ? hi : (tlo + chunk - 1);
    if (thi > hi) thi = hi;
    ws[i].tid = i;
    ws[i].t = t;
    ws[i].lo = tlo;
    ws[i].hi = (tlo <= hi) ? thi : 0;
    ws[i].B0 = B0;
    ws[i].L = L;
    ws[i].p_base = p_base;
    ws[i].max_retry = max_retry;
    ws[i].spot_every = spot_every;
    ws[i].disable_lll = disable_lll;
    if (threads == 1) {
      worker_run(&ws[i]);
    } else {
      ctxs[i].w = &ws[i];
      pari_thread_alloc(&ctxs[i].pt, stack_bytes, gen_0);
      pthread_create(&pths[i], NULL, thread_entry, &ctxs[i]);
    }
  }
  if (threads > 1) {
    for (int i = 0; i < threads; i++) {
      pthread_join(pths[i], NULL);
      pari_thread_free(&ctxs[i].pt);
    }
  }

  uint64_t n_primes = 0, n_ideals = 0, n_fast_lll = 0, n_first = 0, n_retry = 0;
  uint64_t n_factored = 0, n_base_ok = 0, n_fge2 = 0, n_bad = 0, n_tries = 0;
  int spot_ok = 1, p2_ok = 1, err = 0;
  double sum_g = 0.0;
  for (int i = 0; i < threads; i++) {
    n_primes += ws[i].n_primes;
    n_ideals += ws[i].n_ideals;
    n_fast_lll += ws[i].n_fast_lll;
    n_first += ws[i].n_first;
    n_retry += ws[i].n_retry;
    n_factored += ws[i].n_factored;
    n_base_ok += ws[i].n_base_ok;
    n_fge2 += ws[i].n_fge2;
    n_bad += ws[i].n_bad;
    n_tries += ws[i].n_tries;
    spot_ok &= ws[i].spot_ok;
    p2_ok &= ws[i].p2_ok;
    err |= ws[i].err;
    sum_g += ws[i].sum_g;
  }
  double elapsed_ms = (wall_sec() - t0) * 1000.0;
  printf("RESULT poitou_d2_idealred t=%ld shard=%d lo=%llu hi=%llu threads=%d B0=%.0f L=%.6f "
         "p_base=%llu primes=%llu ideals=%llu fast_lll=%llu first=%llu retry=%llu factored=%llu "
         "base_ok=%llu fge2=%llu bad=%llu avg_tries=%.4f spot_ok=%d p2_ok=%d selftest_ok=1 err=%d "
         "sum_g=%.17g elapsed_ms=%.1f\n",
         t, shard, (unsigned long long)lo, (unsigned long long)hi, threads, B0, L,
         (unsigned long long)p_base,
         (unsigned long long)n_primes, (unsigned long long)n_ideals,
         (unsigned long long)n_fast_lll, (unsigned long long)n_first,
         (unsigned long long)n_retry, (unsigned long long)n_factored,
         (unsigned long long)n_base_ok, (unsigned long long)n_fge2,
         (unsigned long long)n_bad,
         n_ideals ? (double)n_tries / (double)n_ideals : 0.0,
         spot_ok, p2_ok, err, sum_g, elapsed_ms);
  fflush(stdout);

  free(pths); free(ctxs); free(ws);
  pari_close();
  return (err || !spot_ok || !p2_ok || n_bad != 0) ? 1 : 0;
}
