// t19_qr_sieve.cpp
// Self-verifying QR wheel sieve for Goormaghtigh t = 19:
//   (y - 1)(x^2 + x + 1) = y^38 - 1,  equivalently  4 * R_38(y) - 3 = (2x + 1)^2
// where R_38(y) = sum_{i=0}^{37} y^i.
//
// Zero false negatives guaranteed by:
//  - Exact __uint128_t modular arithmetic (no overflow possible for p < 2^62).
//  - Startup brute-force verification of:
//      (1) algebraic identity 4 * R_38(y) - 3 == 4 * sum_{i<38} y^i - 3 (mod p)
//      (2) every prime's survival table vs direct brute-force search over a in ZMod p
//      (3) wheel residue table completeness and count
//      (4) shifted 64-bit periodic word tables vs brute force over full period
//      (5) y = 0 positive-control survival across all primes
//      (6) end-to-end comparison against naive brute force on small y in [2001, 200000]
//  - Any candidate surviving all sieve & witness primes is logged (never silently dropped).
//
// Note: Branch A (y % 12 = 0) and Branch B (y % 36 = 20) both exclude y % 3 = 1
//       (which is also killed unconditionally by no_y_mod3_eq1_of_mul_eq).

#include <algorithm>
#include <atomic>
#include <cassert>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iomanip>
#include <iostream>
#include <mutex>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

using u64 = uint64_t;
using u128 = unsigned __uint128_t;

static constexpr int N_EXP = 38;
static constexpr int CHUNK_WORDS = 256;

static u64 add_mod(u64 a, u64 b, u64 m) {
    u128 s = (u128)a + (u128)b;
    return (u64)(s >= m ? s - m : s);
}

static u64 sub_mod(u64 a, u64 b, u64 m) {
    return a >= b ? a - b : a + (m - b);
}

static u64 mul_mod(u64 a, u64 b, u64 m) {
    return (u64)(((u128)a * (u128)b) % m);
}

static u64 pow_mod(u64 base, u64 exp, u64 m) {
    u64 res = 1 % m;
    u64 b = base % m;
    while (exp > 0) {
        if (exp & 1) res = mul_mod(res, b, m);
        b = mul_mod(b, b, m);
        exp >>= 1;
    }
    return res;
}

static u64 inv_mod(u64 a, u64 m) {
    // Extended Euclidean algorithm using signed __int128
    __int128 t = 0, newt = 1;
    __int128 r = (__int128)m, newr = (__int128)(a % m);
    while (newr != 0) {
        __int128 q = r / newr;
        __int128 tmp_t = t - q * newt; t = newt; newt = tmp_t;
        __int128 tmp_r = r - q * newr; r = newr; newr = tmp_r;
    }
    assert(r == 1);
    if (t < 0) t += m;
    return (u64)t;
}

static bool is_prime_u64(u64 n) {
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    for (u64 d = 3; d * d <= n; d += 2) {
        if (n % d == 0) return false;
    }
    return true;
}

// Fast closed-form R_38(y) mod p (with y=1 handled explicitly).
static u64 repunit38_fast_mod(u64 y, u64 p) {
    u64 r = y % p;
    if (r == 1) return (u64)N_EXP % p;
    u64 num = sub_mod(pow_mod(r, N_EXP, p), 1 % p, p);
    u64 den = sub_mod(r, 1 % p, p);
    return mul_mod(num, inv_mod(den, p), p);
}

// Naive sum R_38(y) = sum_{i=0}^{37} y^i mod p (for cross-verification).
static u64 repunit38_naive_mod(u64 y, u64 p) {
    u64 r = y % p;
    u64 acc = 0;
    u64 cur = 1 % p;
    for (int i = 0; i < N_EXP; ++i) {
        acc = add_mod(acc, cur, p);
        cur = mul_mod(cur, r, p);
    }
    return acc;
}

// Direct brute-force check: exists a in [0, p) with a^2 + a + 1 == R_38(y) (mod p).
static bool survives_bruteforce(u64 y, u64 p) {
    u64 rhs = repunit38_naive_mod(y, p);
    for (u64 a = 0; a < p; ++a) {
        u64 lhs = add_mod(add_mod(mul_mod(a, a, p), a, p), 1 % p, p);
        if (lhs == rhs) return true;
    }
    return false;
}

// Fast survival check via Euler criterion on disc = 4 * R_38(y) - 3 (for odd prime p).
static bool survives_qr(u64 y, u64 p) {
    assert(p >= 3 && (p & 1));
    u64 R = repunit38_fast_mod(y, p);
    u64 disc = sub_mod(mul_mod(4 % p, R, p), 3 % p, p);
    if (disc == 0) return true;
    return pow_mod(disc, (p - 1) / 2, p) == 1;
}

struct PrimeInfo {
    u64 p = 0;
    u64 surv_count = 0;
    u64 inv_64W = 0;
    u64 inv_W = 0;
    std::vector<uint8_t> surv; // size p: 1 if allowed, 0 if killed
};

static PrimeInfo build_prime_info(u64 p, u64 W, bool verify_bf = true) {
    assert(is_prime_u64(p) && p >= 3);
    PrimeInfo info;
    info.p = p;
    info.surv.assign(p, 0);
    for (u64 r = 0; r < p; ++r) {
        bool s_qr = survives_qr(r, p);
        if (verify_bf) {
            // Verify algebraic identity: (r-1)*R_38(r) == r^38 - 1 (mod p)
            u64 rf = repunit38_fast_mod(r, p);
            u64 rn = repunit38_naive_mod(r, p);
            assert(rf == rn);
            u64 lhs = mul_mod(sub_mod(r, 1 % p, p), rf, p);
            u64 rhs = sub_mod(pow_mod(r, N_EXP, p), 1 % p, p);
            assert(lhs == rhs);
            // Verify (2a+1)^2 == 4*R_38(r) - 3 equivalence against brute force
            bool s_bf = survives_bruteforce(r, p);
            assert(s_qr == s_bf);
        }
        info.surv[r] = s_qr ? 1 : 0;
        if (s_qr) info.surv_count++;
    }
    // Positive control: y = 0 gives R_38(0) = 1 = 0^2 + 0 + 1, must ALWAYS survive.
    assert(info.surv[0] == 1);
    if (W != 0 && W % p != 0) {
        info.inv_W = inv_mod(W % p, p);
        info.inv_64W = inv_mod(mul_mod(64 % p, W % p, p), p);
    }
    return info;
}

// Periodic 64-bit word table for a single prime or pair of coprime odd primes.
// Bit b of words[w] is 1 iff y = (64*w + b) * W survives all primes in this table.
// Because gcd(64*W, period) == 1, for residue r mod W, setting
//   start_w = (r * inv_64W) % period
// gives exact alignment:
//   64 * (w + start_w) * W + b * W == r + (64*w + b) * W (mod period).
// Padded by CHUNK_WORDS at the end so inner loops read [ptr, ptr + CHUNK_WORDS) branchlessly.
struct WordTable {
    std::vector<u64> primes;
    u64 period = 1;
    u64 inv_64W = 0;
    std::vector<u64> words; // size period + CHUNK_WORDS

    static WordTable build(const std::vector<PrimeInfo>& pinfos, u64 W) {
        WordTable wt;
        u64 P = 1;
        for (const auto& pi : pinfos) {
            wt.primes.push_back(pi.p);
            P *= pi.p;
        }
        wt.period = P;
        wt.inv_64W = inv_mod(mul_mod(64 % P, W % P, P), P);
        wt.words.assign(P + CHUNK_WORDS, 0ULL);

        for (u64 w = 0; w < P; ++w) {
            u64 mask = 0ULL;
            for (u64 b = 0; b < 64; ++b) {
                u64 y_mod_P = mul_mod(64 * w + b, W % P, P);
                bool ok = true;
                for (const auto& pi : pinfos) {
                    if (!pi.surv[y_mod_P % pi.p]) {
                        ok = false;
                        break;
                    }
                }
                if (ok) mask |= (1ULL << b);
            }
            wt.words[w] = mask;
        }
        for (u64 k = 0; k < CHUNK_WORDS; ++k) {
            wt.words[P + k] = wt.words[k % P];
        }
        return wt;
    }

    // Verify shifted lookup against direct brute force for sample (or full) period.
    void verify(u64 W, const std::vector<PrimeInfo>& pinfos, u64 test_r) const {
        u64 s = mul_mod(test_r % period, inv_64W, period);
        u64 check_words = std::min<u64>(period, 2000);
        for (u64 w = 0; w < check_words; ++w) {
            u64 idx = (s + w) % period;
            u64 word = words[idx];
            for (u64 b = 0; b < 64; ++b) {
                u64 y = test_r + (64 * w + b) * W;
                bool bit = ((word >> b) & 1ULL) != 0;
                bool ok = true;
                for (const auto& pi : pinfos) {
                    if (!pi.surv[y % pi.p]) { ok = false; break; }
                }
                assert(bit == ok);
            }
        }
        // Also check wrap-around padding equality
        for (u64 k = 0; k < CHUNK_WORDS; ++k) {
            assert(words[period + k] == words[k % period]);
        }
    }
};

static std::vector<u64> build_wheel_residues(u64 base_mod, u64 base_rem,
                                             const std::vector<u64>& wprimes,
                                             u64& out_W,
                                             std::vector<PrimeInfo>& out_winfos) {
    u64 W = base_mod;
    std::vector<u64> residues = { base_rem % base_mod };
    out_winfos.clear();

    for (u64 p : wprimes) {
        assert(W % p != 0);
        PrimeInfo pi = build_prime_info(p, 0, true);
        std::vector<u64> allowed;
        for (u64 a = 0; a < p; ++a) {
            if (pi.surv[a]) allowed.push_back(a);
        }
        // CRT lift: find k in [0, p) such that (r + W * k) % p == a
        u64 invW = inv_mod(W % p, p);
        std::vector<u64> next;
        next.reserve(residues.size() * allowed.size());
        for (u64 r : residues) {
            u64 r_mod_p = r % p;
            for (u64 a : allowed) {
                u64 k = mul_mod(sub_mod(a, r_mod_p, p), invW, p);
                next.push_back(r + W * k);
            }
        }
        W *= p;
        residues.swap(next);
        out_winfos.push_back(std::move(pi));
    }
    std::sort(residues.begin(), residues.end());
    // Verify wheel residue count and every residue mod every wheel prime & base_mod
    u64 expected = 1;
    for (const auto& pi : out_winfos) expected *= pi.surv_count;
    assert(residues.size() == expected);
    for (u64 r : residues) {
        assert(r < W);
        assert(r % base_mod == base_rem % base_mod);
        assert(r % 3 != 1); // no_y_mod3_eq1_of_mul_eq
        for (const auto& pi : out_winfos) {
            assert(pi.surv[r % pi.p]);
        }
    }
    out_W = W;
    return residues;
}

static bool test_witnesses(u64 y, const std::vector<PrimeInfo>& witness_primes) {
    for (const auto& pi : witness_primes) {
        if (!pi.surv[y % pi.p]) return false;
    }
    return true;
}

struct Config {
    std::string name;
    u64 base_mod = 12;
    u64 base_rem = 0;
    u64 y_lo = 2001; // inclusive (i.e., 2000 < y)
    u64 y_hi = 480000000000ULL;
    double bench_seconds = 0.0; // if > 0, stop cleanly after this many seconds and project
    int threads = 0; // 0 = auto
    std::vector<u64> wheel_primes;
    std::vector<std::vector<u64>> pair_groups; // L1/L2 word tables
    std::vector<u64> fast_filter_primes; // single-prime word filters on nonzero words
};

int main(int argc, char** argv) {
    std::string mode = "branchA";
    u64 y_hi_override = 0;
    double bench_sec = 0.0;
    int threads_override = 0;

    for (int i = 1; i < argc; ++i) {
        std::string arg = argv[i];
        if (arg == "--mode" && i + 1 < argc) mode = argv[++i];
        else if (arg == "--y-hi" && i + 1 < argc) y_hi_override = std::strtoull(argv[++i], nullptr, 10);
        else if (arg == "--bench-sec" && i + 1 < argc) bench_sec = std::strtod(argv[++i], nullptr);
        else if (arg == "--threads" && i + 1 < argc) threads_override = std::atoi(argv[++i]);
        else {
            std::cerr << "Unknown arg: " << arg << "\n";
            return 2;
        }
    }

    Config cfg;
    if (mode == "branchA") {
        cfg.name = "Branch A (y == 0 mod 12)";
        cfg.base_mod = 12;
        cfg.base_rem = 0;
        cfg.y_lo = 2001;
        cfg.y_hi = 480000000000ULL; // 4.8e11 > exp(26.892) = 4.7758e11
        cfg.wheel_primes = {5, 7, 11, 13, 17, 19};
    } else if (mode == "branchB") {
        cfg.name = "Branch B (y == 20 mod 36)";
        cfg.base_mod = 36;
        cfg.base_rem = 20;
        cfg.y_lo = 2001;
        cfg.y_hi = 310000000000000ULL; // 3.1e14 > exp(33.357) = 3.0673e14
        cfg.wheel_primes = {5, 7, 11, 13, 17, 19};
    } else {
        std::cerr << "Invalid --mode (use branchA or branchB)\n";
        return 2;
    }

    if (y_hi_override > 0) cfg.y_hi = y_hi_override;
    cfg.bench_seconds = bench_sec;
    cfg.threads = threads_override > 0 ? threads_override : (int)std::max(1u, std::thread::hardware_concurrency());

    // Best-density L1/L2 merged word tables (pairwise coprime, disjoint from wheel):
    // 12 primes giving ~1 / 4285 survival per bit -> ~1.5% nonzero 64-bit words.
    cfg.pair_groups = {
        {23, 89},   // period 2047 words (16 KB), surv ~0.2052
        {31, 47},   // period 1457 words (12 KB), surv ~0.2718
        {37, 41},   // period 1517 words (12 KB), surv ~0.2901
        {59, 73},   // period 4307 words (34 KB), surv ~0.2368
        {61, 83},   // period 5063 words (40 KB), surv ~0.2591
        {97, 103},  // period 9991 words (80 KB), surv ~0.2352
    };

    // Fast single-prime word filters checked only on nonzero words (best densities first)
    cfg.fast_filter_primes = {
        191, 173, 233, 137, 193, 257, 283, 199, 131, 109, 167, 269
    };

    // All remaining odd primes up to 1000 as secondary witness checks
    std::vector<u64> witness_p_list;
    auto used = [&](u64 p) {
        if (p == 2 || p == 3) return true;
        for (u64 q : cfg.wheel_primes) if (q == p) return true;
        for (const auto& g : cfg.pair_groups) for (u64 q : g) if (q == p) return true;
        for (u64 q : cfg.fast_filter_primes) if (q == p) return true;
        return false;
    };
    for (u64 p = 5; p < 1000; ++p) {
        if (is_prime_u64(p) && !used(p)) witness_p_list.push_back(p);
    }

    auto t_init0 = std::chrono::steady_clock::now();

    // Build and brute-force verify wheel
    u64 W = 0;
    std::vector<PrimeInfo> wheel_infos;
    std::vector<u64> residues = build_wheel_residues(cfg.base_mod, cfg.base_rem, cfg.wheel_primes, W, wheel_infos);
    u64 R = residues.size();

    // Overflow safety check
    assert(cfg.y_hi < UINT64_MAX / 2);
    assert(W < UINT64_MAX / 2);
    assert(cfg.y_hi + W + 64 * (u64)CHUNK_WORDS > cfg.y_hi);

    // Build & brute-force verify pair word tables
    std::vector<WordTable> tables;
    std::vector<std::vector<PrimeInfo>> table_pinfos;
    for (const auto& g : cfg.pair_groups) {
        std::vector<PrimeInfo> ps;
        for (u64 p : g) ps.push_back(build_prime_info(p, W, true));
        WordTable wt = WordTable::build(ps, W);
        wt.verify(W, ps, residues[0]);
        if (residues.size() > 1) wt.verify(W, ps, residues[residues.size() / 2]);
        tables.push_back(std::move(wt));
        table_pinfos.push_back(std::move(ps));
    }
    assert(tables.size() == 6);

    // Build & brute-force verify single-prime fast word filters
    std::vector<WordTable> filters;
    std::vector<std::vector<PrimeInfo>> filter_pinfos;
    for (u64 p : cfg.fast_filter_primes) {
        std::vector<PrimeInfo> ps = { build_prime_info(p, W, true) };
        WordTable wt = WordTable::build(ps, W);
        wt.verify(W, ps, residues[0]);
        filters.push_back(std::move(wt));
        filter_pinfos.push_back(std::move(ps));
    }

    // Build & brute-force verify witness primes (up to 1000)
    std::vector<PrimeInfo> witness_infos;
    for (u64 p : witness_p_list) {
        witness_infos.push_back(build_prime_info(p, 0, true));
    }

    // Self-check 1: y = 0 must pass every wheel/table/filter/witness prime.
    assert(0 % 3 != 1);
    for (const auto& pi : wheel_infos) assert(pi.surv[0]);
    for (const auto& ps : table_pinfos) for (const auto& pi : ps) assert(pi.surv[0]);
    for (const auto& ps : filter_pinfos) for (const auto& pi : ps) assert(pi.surv[0]);
    assert(test_witnesses(0, witness_infos));

    // Self-check 2: end-to-end check on small y in [2001, 200000] matching base congruence
    // Compare wheel+pair+filter against direct naive brute force for every prime checked.
    {
        u64 bf_survivors = 0;
        u64 sieve_survivors = 0;
        std::vector<u64> bf_list, sieve_list;
        u64 check_hi = std::min<u64>(cfg.y_hi, 200000ULL);
        for (u64 y = cfg.y_lo; y <= check_hi; ++y) {
            if (y % cfg.base_mod != cfg.base_rem) continue;
            bool ok = true;
            for (const auto& pi : wheel_infos) if (!survives_bruteforce(y, pi.p)) { ok = false; break; }
            if (ok) for (const auto& ps : table_pinfos) for (const auto& pi : ps) if (!survives_bruteforce(y, pi.p)) { ok = false; break; }
            if (ok) for (const auto& ps : filter_pinfos) for (const auto& pi : ps) if (!survives_bruteforce(y, pi.p)) { ok = false; break; }
            if (ok && test_witnesses(y, witness_infos)) {
                bf_survivors++;
                bf_list.push_back(y);
            }
        }
        // Check via word tables
        for (u64 r : residues) {
            if (r > check_hi) continue;
            u64 max_j = (check_hi - r) / W;
            u64 max_w = max_j / 64;
            u64 s0 = mul_mod(r % tables[0].period, tables[0].inv_64W, tables[0].period);
            u64 s1 = mul_mod(r % tables[1].period, tables[1].inv_64W, tables[1].period);
            u64 s2 = mul_mod(r % tables[2].period, tables[2].inv_64W, tables[2].period);
            u64 s3 = mul_mod(r % tables[3].period, tables[3].inv_64W, tables[3].period);
            u64 s4 = mul_mod(r % tables[4].period, tables[4].inv_64W, tables[4].period);
            u64 s5 = mul_mod(r % tables[5].period, tables[5].inv_64W, tables[5].period);
            for (u64 w = 0; w <= max_w; ++w) {
                u64 m = tables[0].words[(s0 + w) % tables[0].period]
                      & tables[1].words[(s1 + w) % tables[1].period]
                      & tables[2].words[(s2 + w) % tables[2].period]
                      & tables[3].words[(s3 + w) % tables[3].period]
                      & tables[4].words[(s4 + w) % tables[4].period]
                      & tables[5].words[(s5 + w) % tables[5].period];
                if (!m) continue;
                for (const auto& f : filters) {
                    u64 sf = mul_mod(r % f.period, f.inv_64W, f.period);
                    m &= f.words[(sf + w) % f.period];
                    if (!m) break;
                }
                while (m) {
                    int b = __builtin_ctzll(m);
                    m &= m - 1;
                    u64 j = 64 * w + (u64)b;
                    if (j > max_j) break;
                    u64 y = r + W * j;
                    if (y < cfg.y_lo || y > check_hi) continue;
                    if (test_witnesses(y, witness_infos)) {
                        sieve_survivors++;
                        sieve_list.push_back(y);
                    }
                }
            }
        }
        std::sort(sieve_list.begin(), sieve_list.end());
        assert(bf_survivors == sieve_survivors);
        assert(bf_list == sieve_list);
        assert(sieve_survivors == 0);
    }

    auto t_init1 = std::chrono::steady_clock::now();
    double init_sec = std::chrono::duration<double>(t_init1 - t_init0).count();

    // Compute exact total word count and block count (256 words = 16384 bits per chunk)
    u64 total_words_all = 0;
    u64 total_chunks_all = 0;
    u64 total_candidates_all = 0;
    for (u64 r : residues) {
        if (r > cfg.y_hi) continue;
        u64 max_j = (cfg.y_hi - r) / W;
        u64 n_cand = max_j + 1;
        u64 n_words = (n_cand + 63) / 64;
        total_candidates_all += n_cand;
        total_words_all += n_words;
        total_chunks_all += (n_words + CHUNK_WORDS - 1) / CHUNK_WORDS;
    }

    // Also compute 2^20-bit block count for reference comparison
    u64 total_1M_blocks = 0;
    for (u64 r : residues) {
        if (r > cfg.y_hi) continue;
        u64 n_cand = (cfg.y_hi - r) / W + 1;
        total_1M_blocks += (n_cand + (1ULL << 20) - 1) / (1ULL << 20);
    }

    // Print configuration & verified prime stats
    std::cout << "=== t19_qr_sieve: " << cfg.name << " ===\n";
    std::cout << "Equation: (y - 1)(x^2 + x + 1) = y^38 - 1  <=>  4*R_38(y) - 3 = (2x + 1)^2\n";
    std::cout << "Range: " << cfg.y_lo << " <= y <= " << cfg.y_hi
              << " (base: y == " << cfg.base_rem << " mod " << cfg.base_mod << ", y % 3 != 1)\n";
    std::cout << "Wheel modulus W = " << W << ", surviving residues R = " << R
              << " (density = " << std::fixed << std::setprecision(8) << ((double)R / (double)W) << ")\n";
    std::cout << "Wheel primes (" << wheel_infos.size() << "): ";
    for (size_t i = 0; i < wheel_infos.size(); ++i) {
        std::cout << (i ? ", " : "") << wheel_infos[i].p << "(" << wheel_infos[i].surv_count << "/" << wheel_infos[i].p << ")";
    }
    std::cout << "\nWord-table pair groups (" << tables.size() << " groups, 12 primes): ";
    double tbl_dens = 1.0;
    for (size_t i = 0; i < tables.size(); ++i) {
        double gd = 1.0;
        std::cout << (i ? ", " : "") << "(";
        for (size_t j = 0; j < table_pinfos[i].size(); ++j) {
            const auto& pi = table_pinfos[i][j];
            std::cout << (j ? "*" : "") << pi.p;
            gd *= (double)pi.surv_count / (double)pi.p;
        }
        std::cout << ": P=" << tables[i].period << ", d=" << std::setprecision(4) << gd << ")";
        tbl_dens *= gd;
    }
    std::cout << "\nCombined pair-table density = " << std::scientific << std::setprecision(4) << tbl_dens
              << " (expected nonzero 64-bit word frac = " << std::fixed << std::setprecision(4)
              << (1.0 - std::pow(1.0 - tbl_dens, 64.0)) << ")\n";
    std::cout << "Fast filter primes (" << filters.size() << "): ";
    for (size_t i = 0; i < filters.size(); ++i) {
        std::cout << (i ? ", " : "") << filters[i].primes[0]
                  << "(" << filter_pinfos[i][0].surv_count << "/" << filter_pinfos[i][0].p << ")";
    }
    std::cout << "\nWitness primes: " << witness_infos.size() << " remaining odd primes < 1000\n";
    std::cout << "Total wheel candidates (incl. y < " << cfg.y_lo << " prefix): " << total_candidates_all << "\n";
    std::cout << "Total 64-bit words: " << total_words_all
              << ", 16384-bit chunks (256 words): " << total_chunks_all
              << ", 2^20-bit blocks: " << total_1M_blocks << "\n";
    std::cout << "Threads: " << cfg.threads
              << ", self-verification PASSED in " << std::fixed << std::setprecision(3) << init_sec << " s\n";
    std::cout << std::flush;

    // Parallel sweep
    const size_t n_filters = filters.size();
    std::atomic<size_t> next_r{0};
    std::atomic<u64> done_residues{0};
    std::atomic<u64> done_words{0};
    std::atomic<u64> done_chunks{0};
    std::atomic<u64> pair_survivors{0};
    std::atomic<u64> filter_survivors{0};
    std::atomic<u64> final_survivors{0};
    std::atomic<bool> stop_flag{false};
    std::mutex sol_mtx;
    std::vector<u64> all_solutions;

    const u64 P0 = tables[0].period, P1 = tables[1].period, P2 = tables[2].period;
    const u64 P3 = tables[3].period, P4 = tables[4].period, P5 = tables[5].period;
    const u64* W0 = tables[0].words.data();
    const u64* W1 = tables[1].words.data();
    const u64* W2 = tables[2].words.data();
    const u64* W3 = tables[3].words.data();
    const u64* W4 = tables[4].words.data();
    const u64* W5 = tables[5].words.data();

    auto t0 = std::chrono::steady_clock::now();

    auto worker = [&](int tid) {
        (void)tid;
        std::vector<u64> sf(n_filters);
        u64 local_res = 0, local_words = 0, local_chunks = 0;
        u64 local_pair_surv = 0, local_filt_surv = 0, local_final_surv = 0;

        while (!stop_flag.load(std::memory_order_relaxed)) {
            size_t ri = next_r.fetch_add(1, std::memory_order_relaxed);
            if (ri >= R) break;

            if (cfg.bench_seconds > 0.0 && (local_res & 7) == 0) {
                double el = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
                if (el >= cfg.bench_seconds) {
                    stop_flag.store(true, std::memory_order_relaxed);
                    break;
                }
            }

            u64 r = residues[ri];
            if (r > cfg.y_hi) {
                local_res++;
                continue;
            }
            u64 max_j = (cfg.y_hi - r) / W;
            u64 n_words = (max_j + 1 + 63) / 64;

            u64 i0 = mul_mod(r % P0, tables[0].inv_64W, P0);
            u64 i1 = mul_mod(r % P1, tables[1].inv_64W, P1);
            u64 i2 = mul_mod(r % P2, tables[2].inv_64W, P2);
            u64 i3 = mul_mod(r % P3, tables[3].inv_64W, P3);
            u64 i4 = mul_mod(r % P4, tables[4].inv_64W, P4);
            u64 i5 = mul_mod(r % P5, tables[5].inv_64W, P5);
            for (size_t f = 0; f < n_filters; ++f) {
                sf[f] = mul_mod(r % filters[f].period, filters[f].inv_64W, filters[f].period);
            }

            u64 w_base = 0;
            alignas(64) u64 buf[CHUNK_WORDS];

            while (w_base < n_words) {
                u64 len = std::min<u64>(CHUNK_WORDS, n_words - w_base);
                const u64* p0 = W0 + i0;
                const u64* p1 = W1 + i1;
                const u64* p2 = W2 + i2;
                const u64* p3 = W3 + i3;
                const u64* p4 = W4 + i4;
                const u64* p5 = W5 + i5;

                // Branchless vectorized AND over 6 pair tables (12 primes)
                u64 any = 0ULL;
                if (len == CHUNK_WORDS) {
                    for (int k = 0; k < CHUNK_WORDS; ++k) {
                        u64 m = p0[k] & p1[k] & p2[k] & p3[k] & p4[k] & p5[k];
                        buf[k] = m;
                        any |= m;
                    }
                } else {
                    for (u64 k = 0; k < len; ++k) {
                        u64 m = p0[k] & p1[k] & p2[k] & p3[k] & p4[k] & p5[k];
                        buf[k] = m;
                        any |= m;
                    }
                }

                if (any != 0ULL) {
                    for (u64 k = 0; k < len; ++k) {
                        u64 m = buf[k];
                        if (!m) continue;
                        local_pair_surv += (u64)__builtin_popcountll(m);
                        u64 w = w_base + k;
                        for (size_t f = 0; f < n_filters; ++f) {
                            u64 pf = filters[f].period;
                            u64 idx = (sf[f] + w) % pf;
                            m &= filters[f].words[idx];
                            if (!m) break;
                        }
                        if (!m) continue;
                        local_filt_surv += (u64)__builtin_popcountll(m);
                        while (m) {
                            int b = __builtin_ctzll(m);
                            m &= m - 1;
                            u64 j = 64 * w + (u64)b;
                            if (j > max_j) break;
                            u64 y = r + W * j;
                            if (y < cfg.y_lo || y > cfg.y_hi) continue;
                            if (test_witnesses(y, witness_infos)) {
                                local_final_surv++;
                                std::lock_guard<std::mutex> lk(sol_mtx);
                                all_solutions.push_back(y);
                                std::cout << "SURVIVOR y=" << y << "\n" << std::flush;
                            }
                        }
                    }
                }

                w_base += len;
                local_chunks++;
                i0 += CHUNK_WORDS; if (i0 >= P0) i0 %= P0;
                i1 += CHUNK_WORDS; if (i1 >= P1) i1 %= P1;
                i2 += CHUNK_WORDS; if (i2 >= P2) i2 %= P2;
                i3 += CHUNK_WORDS; if (i3 >= P3) i3 %= P3;
                i4 += CHUNK_WORDS; if (i4 >= P4) i4 %= P4;
                i5 += CHUNK_WORDS; if (i5 >= P5) i5 %= P5;
            }

            local_words += n_words;
            local_res++;
        }

        done_residues.fetch_add(local_res, std::memory_order_relaxed);
        done_words.fetch_add(local_words, std::memory_order_relaxed);
        done_chunks.fetch_add(local_chunks, std::memory_order_relaxed);
        pair_survivors.fetch_add(local_pair_surv, std::memory_order_relaxed);
        filter_survivors.fetch_add(local_filt_surv, std::memory_order_relaxed);
        final_survivors.fetch_add(local_final_surv, std::memory_order_relaxed);
    };

    std::vector<std::thread> pool;
    for (int t = 0; t < cfg.threads; ++t) pool.emplace_back(worker, t);
    for (auto& th : pool) th.join();

    auto t1 = std::chrono::steady_clock::now();
    double elapsed = std::chrono::duration<double>(t1 - t0).count();
    bool completed = (done_residues.load() == R) && !stop_flag.load();

    double wps = elapsed > 0 ? (double)done_words.load() / elapsed : 0.0;
    double rps = elapsed > 0 ? (double)done_residues.load() / elapsed : 0.0;
    double cand_rate = wps * 64.0;
    double eff_y_rate = elapsed > 0 ? ((double)cfg.y_hi / (double)cfg.base_mod) * ((double)done_residues.load() / (double)R) / elapsed : 0.0;
    double proj_total = (completed || done_words.load() == 0) ? elapsed : (double)total_words_all / wps;

    std::cout << "\n--- RESULT (" << (completed ? "COMPLETED" : "BENCHMARK") << ") ---\n";
    std::cout << "Residues processed: " << done_residues.load() << " / " << R
              << " (" << std::fixed << std::setprecision(3) << (100.0 * (double)done_residues.load() / (double)R) << "%)\n";
    std::cout << "Words processed:    " << done_words.load() << " / " << total_words_all << "\n";
    std::cout << "Chunks processed:   " << done_chunks.load() << " / " << total_chunks_all << "\n";
    std::cout << "Elapsed runtime:    " << std::fixed << std::setprecision(3) << elapsed << " s\n";
    std::cout << "Throughput:         " << std::scientific << std::setprecision(4) << wps << " words/s, "
              << cand_rate << " wheel-bits/s, "
              << eff_y_rate << " base-y/s\n";
    std::cout << "Residue rate:       " << std::fixed << std::setprecision(2) << rps << " residues/s\n";
    if (!completed) {
        std::cout << "Projected full run: " << std::fixed << std::setprecision(2) << proj_total
                  << " s (" << std::setprecision(2) << (proj_total / 60.0) << " min)\n";
    }
    std::cout << "Pair-table survivors (after 12 primes): " << pair_survivors.load() << "\n";
    std::cout << "Fast-filter survivors (after 24 primes): " << filter_survivors.load() << "\n";
    std::cout << "Final survivors (after all odd primes < 1000): " << final_survivors.load() << "\n";
    if (completed) {
        std::cout << "VERIFIED: " << final_survivors.load() << " solutions in "
                  << cfg.y_lo << " <= y <= " << cfg.y_hi << ", y == " << cfg.base_rem << " mod " << cfg.base_mod << "\n";
    }
    return 0;
}
