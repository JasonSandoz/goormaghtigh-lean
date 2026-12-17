# Batch 6 — Dual-Number Sign Lock: 5 quotient-prune / search demos

**Credit: Gemini (Google) Neon High — theorem guidance.**

Five runnable CS/AI demos of the sign lock's transferable pattern —
**quotient → cheap necessary condition → prune before exact work** —
each benchmarked against a brute/concrete baseline with identical
output asserted. Pure Python 3, no dependencies.

**Honesty labels.** All instances are synthetic/toy. Demo 1 uses
synthetic Pell classes (norm condition `N(alpha_0)=3y+1` not imposed),
not the actual H2 classes; nothing here proves anything about
Goormaghtigh H2 / Zone 5, which remains open. Node/candidate counts are
deterministic and are the primary metric; wall times are median-of-3
(demo 2: single run) on a throttled, shared VM — across three full runs
of this suite the same demo's wall time varied by up to ~3x under
parallel-agent contention, so read times as rough ratios only.

## Run

```bash
cd batch6
python3 run_all.py            # all 5 demos, writes results.json
python3 -m unittest -v test_batch6   # 6 tests
```

Verified: `results.log` (all 5 demos passed brute-force equality
asserts), `results.json`, `test_output.log` (6 tests OK).

## Results (final run; counts exact, times median)

### 1. Sign-lock Pell-orbit prune — `demo1_signlock_pell_orbit.py`
60 synthetic classes (`D=t²−1`, `T=t`, `W=1`, `u₀∈{2,D−2,3,5,7,11}`),
K=800 exponents each, target `U_k ≡ 2 (mod D)`. Quotient condition
`u₀·T^k ≡ 2 (mod D)` checked by one modular pow before exact big-int
pair powers.

| method | exact checks | time |
|---|---:|---:|
| A exact per candidate | 48,000 | 1619.0 ms |
| B quotient + exact survivors | 4,000 (**91.67% pruned**) | 277.0 ms (5.84x vs A) |
| C modular recurrence (baseline) | — | **10.9 ms (fastest)** |

Survivors 4,000, identical across A/B/C. **50/60 classes killed by the
quotient at k=0,1 alone** (`T²≡1 mod D`, so parity decides the class).
Honest caveat: for a purely modular target, stepping the pair mod D
(C) beats the quotient; the quotient's value is class-level kill /
parity lock without stepping, and pruning when the exact check is
non-modular (e.g. `U_k = 2y^t` exactly).

### 2. Abstract interpretation — `demo2_abstract_interpretation.py`
Exhaustive depth-9 path counting, 4 moves, quotient domain `(Z/m)²`
with reverse-reachability DP. Reachable targets (5): concrete
1,747,625 nodes / 11,340 paths.

| m | abstract nodes | reduction | time (concrete 1.00 s) |
|---:|---:|---:|---:|
| 3 | 1,299,961 | 1.34x | 1.28 s (**slower** — per-node mod overhead) |
| 5 | 415,345 | 4.21x | 0.30 s |
| 7 | 167,425 | 10.44x | 0.11 s |
| 11 | 98,633 | 17.72x | 0.09 s |

Unreachable-residue targets (2, reported separately so root-kills
don't inflate the average): concrete 699,050 nodes; m=3 kills at the
root (2 nodes — the `x+y mod 3` invariant), m=11 gives 10,298 nodes
(67.88x). Small moduli saturate and prune little; choosing a quotient
that stays informative within the horizon is the design step. No
concrete memoisation on either side — this measures tree-search
pruning, not a claim against a DP solver.

### 3. XOR/parity propagation in SAT search — `demo3_xor_parity_sat.py`
8 seeded instances, n=22 vars, 80 random 3-clauses + 6 XOR-5
constraints (parity = GF(2) quotient condition, the `στ^k=1` shape).
Identical clause checking/order both sides; only parity forcing differs.

- Nodes **128,426 → 46,638 (2.75x fewer)**, solutions 22 = 22 asserted
  per instance; time 5416.9 ms → 1915.9 ms.
- Toy DPLL (no unit propagation, learning, or Gaussian elimination) —
  measures the parity constraint alone, not a real XOR solver.

### 4. Modular sieve, repunit squares — `demo4_modular_sieve_repunit.py`
`R_M(a)=1+a+…+a^(M−1)` a perfect square, a≤20,000, M=3..12
(199,990 candidates). Quotient: `R_M(a) mod q` must be a quadratic
residue for q∈{7,11,13,17,19,23}; precomputed pass-tables keyed by
`a mod q`.

| method | exact checks | time |
|---|---:|---:|
| brute pow+isqrt | 199,990 | 281.1 ms |
| table sieve + exact survivors | 12,461 (**93.77% pruned**) | 81.1 ms (3.46x) |
| naive sieve (recompute mod q per candidate) | 12,461 | 602.2 ms (**slower than brute**) |

Solutions identical: `(a,M,r) = (3,5,11), (7,4,20)` — a finite search,
not a classification. Negative control included on purpose: an earlier
`all()`/generator version of the table sieve also measured ~1.0x
despite pruning 93.8% of exact checks. **The quotient only pays when
the quotient check is genuinely cheaper than the exact check in the
same implementation tier.**

### 5. State-abstraction planning — `demo5_state_abstraction_planning.py`
6 seeded 40×40 grid maps (S-shaped double wall, optimal length 140 vs
Manhattan bound 78), concrete state `(x, y, counter mod 16, heading)`,
quotient `(x, y)`.

- Expanded **239,135 → 8,628 (27.72x fewer)**, optimal lengths identical
  per map; time 814.4 ms → 16.7 ms.
- Honest caveat: counter/heading are irrelevant **by construction**, so
  the quotient is exact here. If heading affected turn costs this
  quotient would be unsound for optimality — soundness of the chosen
  quotient is the whole design problem, in planning as in the proof.

## Bottom line

Quotient-prune reliably cuts *exact work / search nodes* by large
factors when the quotient condition is strong (91.7% and 93.8% of exact
checks pruned; 2.75x–27.7x node reductions). It does **not**
automatically cut wall time: a modular recurrence beat the sign-lock
quotient (demo 1), a saturating modulus was slower despite fewer nodes
(demo 2, m=3), and a naively implemented sieve was slower than brute
force (demo 4). The pattern's value is sound pruning with a checkable
necessary condition — and knowing exactly when it doesn't pay.
