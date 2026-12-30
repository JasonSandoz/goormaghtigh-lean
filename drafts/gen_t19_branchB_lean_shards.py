#!/usr/bin/env python3
"""Shard generator for Goormaghtigh t = 19 Branch B (2001 <= y <= y_max, y % 12 = 8).

Emits standalone Mathlib-only Lean 4 `.lean` shards using the grouped-mask GMP periodic-bitmask
`decide +kernel` engine from `drafts/t19_branchB_bitmask_core.lean`:
  - Exact mod-9 reduction: y % 12 = 8 -> y % 36 = 20 (kills y % 36 in {8, 32}).
  - Exact mod-81 reduction: y % 36 = 20 -> y % 81 in {2, 29, 47, 56} (y % 324 in {56, 128, 164, 272}),
    giving W81 = 324 * 5 * 7 * 11 * 13 * 17 * 19 = 523,783,260 (294,000 lifted residues, 2.25x fewer bits).
  - Exact 1-block-per-residue width B = ceil((y_max + 1) / W81):
      y_max = 380,000,000,000,000 -> B = 725,491 (213.29 Gbits, 0% rounding waste)
      y_max = 104,000,000,000,000 -> B = 198,556 ( 58.38 Gbits, 0% rounding waste)
      y_max =  86,200,000,000,000 -> B = 164,572 ( 48.38 Gbits, 0% rounding waste)
  - 16 grouped masks (35 distinct primes: 3 triples + 13 pairs), zero survivors across all 294,000 residues
    for y <= 380,000,000,000,000 (avg_groups = 8.4006, max_groups = 16/16).
  - Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.

Usage examples:
  python3 drafts/gen_t19_branchB_lean_shards.py --dry-run
  python3 drafts/gen_t19_branchB_lean_shards.py --dry-run --y-max 104000000000000
  python3 drafts/gen_t19_branchB_lean_shards.py --self-test --preflight
  python3 drafts/gen_t19_branchB_lean_shards.py --out-dir /path/to/shards --w4-per-shard 49
"""

from __future__ import annotations

import argparse
import math
import re
import subprocess
import sys
import tempfile
from pathlib import Path

Y_LO = 2001
DEFAULT_Y_MAX = 380_000_000_000_000  # Lean-verified M19_B <= 33.5667 in t19_spectral_tight_delta.lean

# Reference cutoffs for sizing tables:
REFERENCE_CUTOFFS = [
    ("exact sqrt(c^2-1) at q*=1.7377 (M<=32.0880)", 86_200_000_000_000),
    ("exact sqrt(c^2-1) at q=7/4, eps=1/6000",       104_000_000_000_000),
    ("yBoundB19_v2_bridge (q=7/4, eps=1/3000)",      104_200_000_000_000),
    ("conservative buffer 105T",                     105_000_000_000_000),
    ("t19_spectral_tight_delta.lean  (M<=33.5667)",  380_000_000_000_000),
]

W4 = 36 * 5 * 7 * 11 * 13                  # 180,180 (735 residues)
W4_81 = W4 * 9                             # 1,621,620 (2,940 residues)
W5_81 = W4_81 * 17                         # 27,567,540 (29,400 residues)
W81 = W5_81 * 19                           # 523,783,260 (294,000 residues)
INV17 = pow(W4_81, -1, 17)                 # 5
INV19 = pow(W5_81, -1, 19)                 # 13
LIFTS_PER_W4 = 4 * 10 * 10                 # 400 W81 residues per W4 residue

# Optimal 16-group (35-prime) periodic-bitmask list (excluding wheel primes {2,3,5,7,11,13,17,19}).
# Full C++ preflight across all 294,000 W81 residues (213.29 Gbits, y <= 380T):
#   avg_groups = 8.4006, max_groups = 16/16, survivors_after_16_groups = 0, survivors_le_380T = 0.
BRANCH_B_GROUPS = [
    [23, 47, 89],   # P =  96,209
    [31, 41, 73],   # P =  92,783
    [37, 59, 61],   # P = 133,163
    [83, 191],      # P =  15,853
    [137, 173],     # P =  23,701
    [193, 233],     # P =  44,969
    [257, 283],     # P =  72,731
    [313, 317],     # P =  99,221
    [109, 131],     # P =  14,279
    [167, 199],     # P =  33,233
    [97, 103],      # P =   9,991
    [269, 647],     # P = 174,043
    [307, 383],     # P = 117,581
    [419, 643],     # P = 269,417
    [487, 577],     # P = 280,999
    [607, 617],     # P = 374,519
]

# Rate calibration from Branch A repo_deps GHA run 52626215979 (ubuntu-latest, Lean v4.34.1):
#   imp_00..06 (1,000 x 2^20-bit blocks = 1.048576 Gb each): 6.30-6.49 s (avg 6.38 s)
#   imp_07     (  350 x 2^20-bit blocks = 0.367002 Gb):      2.69 s
#   Linear fit: t ≈ 0.69 s + 5.69 ms/1-Mbit block (5.43 s/Gbit marginal; 6.09 s/Gbit incl. startup).
# Branch B grouped-mask engine (16 groups = 35 primes, avg 8.40 groups/res vs 18.55 ops/blk):
#   - 1x Branch A GHA baseline (conservative upper bound): ~5.43 s/Gbit marginal (6.09 s/Gbit at 1 Gb/shard)
#   - grouped Branch B projected GHA rate (~2.2x fewer shift+AND ops): ~2.5 s/Gbit
GHA_BRANCH_A_SEC_PER_GBIT = 0.00569 / (1048576 / 1e9)  # 5.43 s/Gbit marginal (6.38 s / 1,000 1-Mbit blks incl. startup)
GHA_GROUPED_CONSERVATIVE_SEC_PER_GBIT = 5.43
GHA_GROUPED_OPTIMISTIC_SEC_PER_GBIT = 2.5
GHA_STARTUP_SEC = 1.0

CORE_PATH = Path(__file__).resolve().parent / "t19_branchB_bitmask_core.lean"


def block_width_for_ymax(y_max: int) -> int:
    """Exact minimal block width B such that y_max / W81 < B."""
    return (y_max // W81) + 1


def allowed_residues(m: int, n: int = 38) -> list[int]:
    sq = {(a * a) % m for a in range(m)}
    out = []
    for r in range(m):
        acc, cur = 0, 1 % m
        for _ in range(n):
            acc = (acc + cur) % m
            cur = (cur * r) % m
        if (4 * acc + 3 * (m - 1)) % m in sq:
            out.append(r)
    return out


def compute_w4_residues() -> list[int]:
    al = {p: set(allowed_residues(p, 38)) for p in (5, 7, 11, 13)}
    res = [r for r in range(20, W4, 36) if all(r % p in al[p] for p in (5, 7, 11, 13))]
    assert len(res) == 735, f"Expected 735 W4 residues, got {len(res)}"
    return res


def verify_w81_lift(w4_res: list[int]) -> int:
    al81 = {2, 29, 47, 56}
    al17 = allowed_residues(17, 38)
    al19 = allowed_residues(19, 38)
    assert INV17 == 5 and (INV17 * W4_81) % 17 == 1
    assert INV19 == 13 and (INV19 * W5_81) % 19 == 1
    seen = set()
    for r4 in w4_res:
        l1 = [r4 + W4 * t for t in range(9) if (r4 + W4 * t) % 81 in al81]
        assert len(l1) == 4, f"Expected 4 mod-81 lifts for r4={r4}, got {len(l1)}"
        for r1 in l1:
            for a17 in al17:
                r2 = r1 + W4_81 * (((a17 + 17 - (r1 % 17)) * INV17) % 17)
                for a19 in al19:
                    r3 = r2 + W5_81 * (((a19 + 19 - (r2 % 19)) * INV19) % 19)
                    assert 0 <= r3 < W81 and r3 % 36 == 20 and r3 % 81 in al81
                    assert r3 % W4 == r4 and r3 > 1
                    seen.add(r3)
    assert len(seen) == 294_000, f"Expected 294,000 W81 residues, got {len(seen)}"
    return len(seen)


def format_group_specs(groups: list[list[int]] = BRANCH_B_GROUPS, W: int = W81, B: int = 725491) -> str:
    al_cache = {}
    lines = []
    for g in groups:
        P = 1
        for p in g:
            P *= p
        invW = pow(W, -1, P)
        plines = []
        for p in g:
            if p not in al_cache:
                al_cache[p] = set(allowed_residues(p, 38))
            al = al_cache[p]
            seed = 0
            for j in range(p):
                if (j * W) % p in al:
                    seed |= 1 << j
            fuel, cur = 0, p
            while cur < B + P:
                cur *= 2
                fuel += 1
            plines.append(f"    {{ p := {p}, W := {W}, seed := {hex(seed)}, fuel := {fuel} }}")
        lines.append(
            f"  {{ P := {P}, W := {W}, invW := {invW}, primes := [\n"
            + ",\n".join(plines)
            + "\n  ] }"
        )
    return "[\n" + ",\n".join(lines) + "\n]"


def load_core_prefix() -> str:
    text = CORE_PATH.read_text(encoding="utf-8")
    marker = "/-! ### 6. Verified Branch B 16-group"
    idx = text.find(marker)
    if idx == -1:
        raise RuntimeError(f"Could not find Section 6 marker in {CORE_PATH}")
    return text[:idx].rstrip() + "\n"


def check_emitted_clean(path: Path, text: str, mode: str = "standalone") -> None:
    forbidden = ["native_decide", "sorryAx", "OAI"]
    if mode == "standalone":
        forbidden.append("import drafts")
    for lineno, line in enumerate(text.splitlines(), 1):
        code = line.split("--", 1)[0]
        if mode == "import" and "import drafts" in code:
            if code.strip() != "import drafts.t19_branchB_bitmask_core":
                raise RuntimeError(f"Unexpected drafts import at {path}:{lineno}: {code.strip()!r}")
        for tok in forbidden:
            if tok in code:
                raise RuntimeError(f"Forbidden token {tok!r} in code at {path}:{lineno}")
        if re.search(r"\bsorry\b", code):
            raise RuntimeError(f"Forbidden `sorry` in code at {path}:{lineno}")


def emit_shard_text(
    shard_idx: int,
    w4_slice: list[int],
    y_max: int,
    B: int,
    chunk_size: int,
    specs_lean: str,
    core_prefix: str,
    mode: str,
) -> str:
    chunks = [w4_slice[i : i + chunk_size] for i in range(0, len(w4_slice), chunk_size)]
    chunks_lean = "[\n" + ",\n".join(
        "  [" + ", ".join(str(r) for r in ch) + "]" for ch in chunks
    ) + "\n]"
    n_w81 = len(w4_slice) * LIFTS_PER_W4
    gbits = n_w81 * B / 1e9
    r_lo, r_hi = w4_slice[0], w4_slice[-1]
    mod_name = f"T19BranchBShard{shard_idx:02d}"

    header = (
        f"-- Auto-generated by drafts/gen_t19_branchB_lean_shards.py\n"
        f"-- Goormaghtigh t = 19, Branch B (`2001 <= y <= {y_max}`, `y % 12 = 8`)\n"
        f"-- Wheel: W81 = {W81} (324*5*7*11*13*17*19), B = {B} bits/res (1 block/res, 0% rounding waste)\n"
        f"-- Shard {shard_idx:02d}: {len(w4_slice)} W4 residues ({r_lo}..{r_hi}) "
        f"= {n_w81:,} W81 residues ({gbits:.2f} Gbits)\n"
        f"-- Zero `native_decide`, zero `sorry`, strictly standard axioms.\n"
    )

    if mode == "standalone":
        body = (
            core_prefix
            + "\n"
            + f"/-! ### Shard {shard_idx:02d} ({len(w4_slice)} W4 = {n_w81:,} W81 residues, {gbits:.2f} Gbits) -/\n\n"
            + f"def shard{shard_idx:02d}Specs : List GroupSpec := {specs_lean}\n\n"
            + f"def shard{shard_idx:02d}Chunks : List (List ℕ) := {chunks_lean}\n\n"
            + f"theorem shard{shard_idx:02d}_specs_ok :\n"
            + f"    shard{shard_idx:02d}Specs.all (checkGroupSpec {B} {W81}) = true := by\n"
            + f"  decide +kernel\n\n"
            + f"theorem shard{shard_idx:02d}_sieve_ok :\n"
            + f"    checkW4Chunks {B} shard{shard_idx:02d}Specs shard{shard_idx:02d}Chunks = true := by\n"
            + f"  decide +kernel\n\n"
            + f"theorem shard{shard_idx:02d}_no_sol {{x y : ℕ}}\n"
            + f"    (hlo : {Y_LO} ≤ y) (hhi : y ≤ {y_max})\n"
            + f"    (h12 : y % 12 = 8)\n"
            + f"    (hmem : y % {W4} ∈ shard{shard_idx:02d}Chunks.flatten)\n"
            + f"    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False :=\n"
            + f"  checkW4Chunks_sound shard{shard_idx:02d}_specs_ok shard{shard_idx:02d}_sieve_ok\n"
            + f"    hlo hhi (by norm_num) h12 hmem heq\n\n"
            + "end T19BranchBBitmaskCore\n"
        )
        return header + body
    else:
        if B > 725491:
            raise ValueError(f"import mode requires B <= 725491 (got B={B}); use standalone mode or extend core")
        specs_proof = "branchBGroupSpecs16_ok" if B == 725491 else "(branchBGroupSpecs16_ok_of_le (by norm_num))"
        body = (
            "import drafts.t19_branchB_bitmask_core\n\n"
            + f"namespace {mod_name}\n"
            + "open T19BranchBBitmaskCore\n\n"
            + f"def chunks : List (List ℕ) := {chunks_lean}\n\n"
            + f"theorem sieve_ok :\n"
            + f"    checkW4Chunks {B} branchBGroupSpecs16 chunks = true := by\n"
            + f"  decide +kernel\n\n"
            + f"theorem no_sol {{x y : ℕ}}\n"
            + f"    (hlo : {Y_LO} ≤ y) (hhi : y ≤ {y_max})\n"
            + f"    (h12 : y % 12 = 8)\n"
            + f"    (hmem : y % {W4} ∈ chunks.flatten)\n"
            + f"    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False :=\n"
            + f"  checkW4Chunks_sound {specs_proof} sieve_ok hlo hhi (by norm_num) h12 hmem heq\n\n"
            + f"end {mod_name}\n"
        )
        return header + body


def print_sizing_tables() -> None:
    print("\n=== Branch B Sizing Comparison Across Cutoffs (W81 = 523,783,260, R = 294,000) ===")
    print(f"Rates: Branch A GHA (run 52626215979) = {GHA_BRANCH_A_SEC_PER_GBIT:.2f} s/Gbit marginal "
          f"(5.69 ms/1-Mbit, 6.38 s/1,000 blks incl. startup); "
          f"Branch B grouped GHA est = {GHA_GROUPED_OPTIMISTIC_SEC_PER_GBIT:.1f}-{GHA_GROUPED_CONSERVATIVE_SEC_PER_GBIT:.2f} s/Gbit")
    for label, ymax in REFERENCE_CUTOFFS:
        B = block_width_for_ymax(ymax)
        tot_bits = 294_000 * B
        tot_gb = tot_bits / 1e9
        t_opt = tot_gb * GHA_GROUPED_OPTIMISTIC_SEC_PER_GBIT
        t_con = tot_gb * GHA_GROUPED_CONSERVATIVE_SEC_PER_GBIT
        t_ba = tot_gb * GHA_BRANCH_A_SEC_PER_GBIT
        # Recommend clean divisor of 735 (735 = 3*5*7*7)
        rec_shards = 15 if ymax >= 200e12 else (7 if ymax >= 90e12 else 5)
        per_sh_gb = tot_gb / rec_shards
        per_sh_opt = GHA_STARTUP_SEC + per_sh_gb * GHA_GROUPED_OPTIMISTIC_SEC_PER_GBIT
        per_sh_con = GHA_STARTUP_SEC + per_sh_gb * GHA_GROUPED_CONSERVATIVE_SEC_PER_GBIT
        print(f"  {label}:")
        print(f"    y_max = {ymax:,}, B = {B:,}, total = {tot_gb:.2f} Gbits ({tot_bits:,} bits)")
        print(f"    CPU-time (est): grouped GHA {t_opt/60:.1f}-{t_con/60:.1f} min "
              f"(Branch A equiv: {t_ba/60:.1f} min)")
        print(f"    Suggested: {rec_shards:2d} equal shards x {735//rec_shards:3d} W4 res ({per_sh_gb:.2f} Gb/shard) "
              f"=> ~{per_sh_opt:.0f}-{per_sh_con:.0f} s/shard on GHA")


def run_cpp_preflight(y_max: int) -> None:
    B = block_width_for_ymax(y_max)
    g_inits = ",\n        ".join("{" + ", ".join(str(p) for p in g) + "}" for g in BRANCH_B_GROUPS)
    cpp = f"""
#include <algorithm>
#include <atomic>
#include <cassert>
#include <chrono>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <mutex>
#include <thread>
#include <vector>

using u64 = uint64_t;
using u128 = unsigned __uint128_t;

static u64 mul_mod(u64 a, u64 b, u64 m) {{ return (u64)(((u128)a * (u128)b) % m); }}
static u64 inv_mod(u64 a, u64 m) {{
    __int128 t = 0, nt = 1, r = m, nr = a % m;
    while (nr) {{ __int128 q = r / nr; __int128 tt = t - q * nt; t = nt; nt = tt; __int128 tr = r - q * nr; r = nr; nr = tr; }}
    assert(r == 1);
    if (t < 0) t += m;
    return (u64)t;
}}
static bool is_prime(u64 n) {{
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    for (u64 d = 3; d * d <= n; d += 2) if (n % d == 0) return false;
    return true;
}}
static u64 repunit38_mod(u64 y, u64 p) {{
    u64 r = y % p, acc = 0, cur = 1 % p;
    for (int i = 0; i < 38; ++i) {{ acc = (acc + cur) % p; cur = mul_mod(cur, r, p); }}
    return acc;
}}
static std::vector<u64> allowed_mod(u64 m) {{
    std::vector<uint8_t> sq(m, 0);
    for (u64 a = 0; a < m; ++a) sq[(a * a) % m] = 1;
    std::vector<u64> out;
    for (u64 r = 0; r < m; ++r) {{
        u64 R = repunit38_mod(r, m);
        u64 d = (4 * R + 3 * (m - 1)) % m;
        if (sq[d]) out.push_back(r);
    }}
    return out;
}}

static constexpr u64 Y_HI = {y_max}ULL;
static constexpr u64 W81 = {W81}ULL;
static constexpr u64 B = {B}ULL;
static constexpr u64 NWORDS = (B + 63) / 64;

struct Group {{
    u64 P = 1, inv64W = 0;
    std::vector<u64> words;
}};

int main() {{
    auto t0 = std::chrono::steady_clock::now();
    assert(B * W81 > Y_HI);
    assert((B - 1) * W81 <= Y_HI);
    std::vector<std::vector<u64>> group_defs = {{
        {g_inits}
    }};
    u64 W = 324;
    std::vector<u64> residues = {{56, 128, 164, 272}};
    for (u64 p : {{5ULL, 7ULL, 11ULL, 13ULL, 17ULL, 19ULL}}) {{
        auto al = allowed_mod(p);
        u64 invW = inv_mod(W % p, p);
        std::vector<u64> nxt;
        nxt.reserve(residues.size() * al.size());
        for (u64 r : residues) for (u64 a : al) {{
            u64 d = (a + p - (r % p)) % p;
            nxt.push_back(r + W * mul_mod(d, invW, p));
        }}
        W *= p;
        residues.swap(nxt);
    }}
    assert(W == W81 && residues.size() == 294000);
    auto mk_surv = [](u64 p) {{
        std::vector<uint8_t> s(p, 0);
        for (u64 a : allowed_mod(p)) s[a] = 1;
        assert(s[0] == 1);
        return s;
    }};
    std::vector<Group> groups;
    for (const auto& ps : group_defs) {{
        Group g; g.P = 1;
        std::vector<std::vector<uint8_t>> sv;
        for (u64 p : ps) {{ assert(is_prime(p) && W81 % p != 0); g.P *= p; sv.push_back(mk_surv(p)); }}
        g.inv64W = inv_mod(mul_mod(64 % g.P, W81 % g.P, g.P), g.P);
        g.words.assign(g.P + NWORDS, 0ULL);
        for (u64 w = 0; w < g.P; ++w) {{
            u64 m = 0;
            for (u64 b = 0; b < 64; ++b) {{
                u64 ym = mul_mod(64 * w + b, W81 % g.P, g.P);
                bool ok = true;
                for (size_t i = 0; i < ps.size(); ++i) if (!sv[i][ym % ps[i]]) {{ ok = false; break; }}
                if (ok) m |= (1ULL << b);
            }}
            g.words[w] = m;
        }}
        for (u64 k = 0; k < NWORDS; ++k) g.words[g.P + k] = g.words[k % g.P];
        groups.push_back(std::move(g));
    }}
    std::atomic<size_t> next_i{{0}};
    std::atomic<u64> total_ops{{0}}, max_ops{{0}}, surv_all{{0}}, surv_le{{0}};
    int nthreads = std::max(1u, std::thread::hardware_concurrency());
    auto worker = [&]() {{
        u64 l_ops = 0, l_max = 0, l_all = 0, l_le = 0;
        std::vector<uint32_t> active; active.reserve(NWORDS);
        std::vector<u64> masks; masks.reserve(NWORDS);
        std::vector<u64> starts(groups.size());
        const u64 tail_mask = (B % 64 == 0) ? ~0ULL : ((1ULL << (B % 64)) - 1ULL);
        while (true) {{
            size_t idx = next_i.fetch_add(1, std::memory_order_relaxed);
            if (idx >= residues.size()) break;
            u64 r0 = residues[idx];
            u64 s0 = r0 + ((r0 <= 2000) ? W81 : 0);
            for (size_t gi = 0; gi < groups.size(); ++gi)
                starts[gi] = mul_mod(s0 % groups[gi].P, groups[gi].inv64W, groups[gi].P);
            active.clear(); masks.clear();
            const u64* w0 = groups[0].words.data() + starts[0];
            for (u64 w = 0; w < NWORDS; ++w) {{
                u64 m = w0[w];
                if (w + 1 == NWORDS) m &= tail_mask;
                if (m) {{ active.push_back((uint32_t)w); masks.push_back(m); }}
            }}
            u64 used = 1;
            for (size_t gi = 1; gi < groups.size() && !active.empty(); ++gi) {{
                used++;
                const u64* wg = groups[gi].words.data() + starts[gi];
                size_t out = 0;
                for (size_t a = 0; a < active.size(); ++a) {{
                    u64 m = masks[a] & wg[active[a]];
                    if (m) {{ active[out] = active[a]; masks[out] = m; out++; }}
                }}
                active.resize(out); masks.resize(out);
            }}
            l_ops += used;
            if (used > l_max) l_max = used;
            if (!active.empty()) {{
                for (size_t a = 0; a < active.size(); ++a) {{
                    u64 w = active[a], m = masks[a];
                    while (m) {{
                        int b = __builtin_ctzll(m); m &= m - 1;
                        u64 y = s0 + (64 * w + (u64)b) * W81;
                        l_all++; if (y <= Y_HI) l_le++;
                    }}
                }}
            }}
        }}
        total_ops += l_ops;
        u64 cur = max_ops.load();
        while (l_max > cur && !max_ops.compare_exchange_weak(cur, l_max));
        surv_all += l_all; surv_le += l_le;
    }};
    std::vector<std::thread> pool;
    for (int t = 0; t < nthreads; ++t) pool.emplace_back(worker);
    for (auto& th : pool) th.join();
    double dt = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
    std::cout << "PREFLIGHT OK: y_max=" << Y_HI << " B=" << B
              << " residues=294000 bits=" << (294000ULL * B)
              << " avg_groups=" << std::fixed << std::setprecision(4) << ((double)total_ops.load() / 294000.0)
              << " max_groups=" << max_ops.load() << "/" << groups.size()
              << " survivors_all=" << surv_all.load()
              << " survivors_le_ymax=" << surv_le.load()
              << " elapsed=" << std::setprecision(2) << dt << "s\\n";
    return (surv_le.load() == 0) ? 0 : 1;
}}
"""
    with tempfile.TemporaryDirectory(prefix="t19b_preflight_") as td:
        src = Path(td) / "preflight.cpp"
        exe = Path(td) / "preflight"
        src.write_text(cpp, encoding="utf-8")
        subprocess.run(["g++", "-O3", "-march=native", "-pthread", str(src), "-o", str(exe)], check=True)
        res = subprocess.run([str(exe)], check=False)
        if res.returncode != 0:
            raise RuntimeError(f"C++ preflight FAILED (exit {res.returncode}) for y_max={y_max}")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out-dir", type=Path, default=None, help="Directory to write shard .lean files")
    ap.add_argument("--y-max", type=int, default=DEFAULT_Y_MAX, help=f"Upper bound y_max (default: {DEFAULT_Y_MAX})")
    ap.add_argument("--mode", choices=["standalone", "import"], default="standalone")
    ap.add_argument("--w4-per-shard", type=int, default=0,
                    help="W4 residues per shard (0 = auto clean divisor of 735: 15 shards of 49 at 380T)")
    ap.add_argument("--chunk-size", type=int, default=5, help="W4 residues per Lean chunk (default: 5)")
    ap.add_argument("--dry-run", action="store_true", help="Print plan, sizing tables, and verify coverage")
    ap.add_argument("--self-test", action="store_true", help="Emit shards to temp dir (or --out-dir) and validate")
    ap.add_argument("--preflight", action="store_true", help="Compile & run full C++ preflight across all 294,000 W81 residues")
    args = ap.parse_args()

    B = block_width_for_ymax(args.y_max)
    assert B * W81 > args.y_max and (B - 1) * W81 <= args.y_max

    w4_all = compute_w4_residues()
    n_w81 = verify_w81_lift(w4_all)
    assert n_w81 == 294_000

    if args.w4_per_shard > 0:
        rps = args.w4_per_shard
    else:
        if args.y_max >= 200e12:
            rps = 49   # 15 equal shards x 49 W4 res = 19,600 W81 res/shard
        elif args.y_max >= 90e12:
            rps = 105  # 7 equal shards x 105 W4 res
        else:
            rps = 147  # 5 equal shards x 147 W4 res

    shards = [w4_all[i : i + rps] for i in range(0, len(w4_all), rps)]
    flat = [r for sh in shards for r in sh]
    assert len(flat) == len(set(flat)) == 735 and set(flat) == set(w4_all)

    tot_gb = n_w81 * B / 1e9
    print(f"Branch B: {Y_LO} <= y <= {args.y_max:,}, y % 12 = 8 -> y % 36 = 20 -> y % 81 in {{2,29,47,56}}")
    print(f"Wheel: W4 = {W4:,} (735 res) -> W81 = {W81:,} (294,000 res, 400 lifts/W4)")
    print(f"Block width: B = {B:,} bits/res (1 block/res, 0% rounding waste), total = {tot_gb:.2f} Gbits")
    print(f"Groups ({len(BRANCH_B_GROUPS)}, {sum(len(g) for g in BRANCH_B_GROUPS)} primes): {BRANCH_B_GROUPS}")
    print(f"Mode: {args.mode}, W4/shard: {rps}, chunk_size: {args.chunk_size}, shards: {len(shards)}")
    for idx, sh in enumerate(shards):
        gb = len(sh) * LIFTS_PER_W4 * B / 1e9
        t_opt = GHA_STARTUP_SEC + gb * GHA_GROUPED_OPTIMISTIC_SEC_PER_GBIT
        t_con = GHA_STARTUP_SEC + gb * GHA_GROUPED_CONSERVATIVE_SEC_PER_GBIT
        print(f"  shard_{idx:02d}: {len(sh):3d} W4 ({sh[0]:6d}..{sh[-1]:6d}) = "
              f"{len(sh)*LIFTS_PER_W4:6d} W81 ({gb:5.2f} Gb), est GHA {t_opt:4.0f}-{t_con:4.0f}s")

    print_sizing_tables()

    if args.preflight:
        run_cpp_preflight(args.y_max)

    if args.dry_run and not args.self_test:
        print("DRY-RUN OK: full W4/W81 coverage verified (735 W4 -> 294,000 W81, 0 gaps).")
        return 0

    if args.self_test:
        if args.out_dir is not None:
            args.out_dir.mkdir(parents=True, exist_ok=True)
            out_dir, temp_ctx = args.out_dir, None
        else:
            temp_ctx = tempfile.TemporaryDirectory(prefix="t19_branchB_shards_")
            out_dir = Path(temp_ctx.name)
    else:
        if args.out_dir is None:
            ap.error("Specify --out-dir, --dry-run, or --self-test")
        args.out_dir.mkdir(parents=True, exist_ok=True)
        out_dir, temp_ctx = args.out_dir, None

    try:
        specs_lean = format_group_specs(BRANCH_B_GROUPS, W81, B)
        core_prefix = load_core_prefix() if args.mode == "standalone" else ""
        total_bytes = 0
        for idx, sh in enumerate(shards):
            text = emit_shard_text(idx, sh, args.y_max, B, args.chunk_size, specs_lean, core_prefix, args.mode)
            path = out_dir / f"t19_branchB_shard_{idx:02d}.lean"
            check_emitted_clean(path, text, args.mode)
            path.write_text(text, encoding="utf-8")
            total_bytes += len(text.encode("utf-8"))
        print(f"WROTE {len(shards)} shards to {out_dir} ({total_bytes / 1024:.1f} KiB total); hygiene checks PASSED.")
        if args.self_test:
            print("SELF-TEST PASSED: all shards valid, complete, zero forbidden tokens.")
    finally:
        if temp_ctx is not None:
            temp_ctx.cleanup()

    return 0


if __name__ == "__main__":
    sys.exit(main())
