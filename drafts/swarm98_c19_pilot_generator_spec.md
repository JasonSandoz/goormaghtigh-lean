# swarm98 — C19 pilot generator script spec (exact design, not run)

Design only. No generator written, no Lean file generated, nothing run in
swarm98. Implements `drafts/swarm97_c19_lean_pilot_spec.md` exactly; where
swarm97 left a choice open, this spec fixes it so the implementer makes no
decisions. Proposed generator: `drafts/gen_c19_sieve_pilot.py` (standalone
Python 3, stdlib only). It emits the pilot Lean files; it never invokes Lean.

**Do not import `drafts/c19_sieve_bench.py`.** Its scalar derivation
(`p != 149` only) is the 191 double-count defect. Copy constants, not code
paths, from the bench; scalar list below is a literal, asserted.

## CLI and outputs

```
python3 drafts/gen_c19_sieve_pilot.py [--check]
```

- No other flags. Seed/blocks are constants, not options (a flag is a way to
  silently change the experiment).
- Writes `drafts/c19_pilot/` containing 7 Lean files + `manifest.json`:
  `PilotA256.lean PilotA512.lean PilotA1024.lean` (mask-only),
  `PilotB256.lean PilotB512.lean PilotB1024.lean` (mask+scalar),
  `PilotBaseline.lean` (identical literals/sample, trivial theorem).
  One theorem per file so each ladder point is timed by its own Lean
  invocation; intercept = baseline, slope = ladder (swarm97).
- `--check`: regenerate in memory (streaming hash only), compare sha256 of
  every file against `manifest.json`, write nothing, exit 0 iff all match.
- Atomicity: all correctness asserts (below) run **before** any file is
  touched. Each file written to `<name>.tmp` in the same directory, then
  `os.replace`. Assert failure ⇒ no file created or overwritten, exit 2.
- Determinism: no timestamps/hostnames inside emitted files; header comment
  carries seed + constants + generator name only. Same input ⇒ same sha256.
- Streaming emission, one variant at a time (masters are ~2.4M hex chars;
  per-file ~2.7MB, 7 files ~19MB on disk). Do not hold all 7 texts in RAM;
  hash incrementally while writing. Generate only when the pilot run is
  scheduled, not speculatively (memory/disk tight).

## Constants (module level, verbatim from swarm97)

```python
SEED = 20261221
T = 19
BRANCH_R, BRANCH_MOD = 20, 36
WHEEL_PRIMES = [5, 7, 11, 13, 17]
W = 3063060                      # 36*5*7*11*13*17, asserted
MASK_GROUPS = [[149,191],[19,23,29,31],[37,41,43],[47,53,59],
               [61,67,71],[73,79,83],[89,97,101]]
PERIODS = [28459,392863,65231,146969,290177,478661,871933]  # asserted = prod
L = 1 << 20
N_BLOCKS = 1024
BLK_MAX = 775                    # blk uniform in [0,775)
SCALAR_PRIMES = [103,107,109,113,127,131,137,139,151,157,163,167,173,179,
                 181,193,197,199,211,223,227,229,233,239,241,251,257,263,269,
                 271,277,281,283,293]
```

Mandatory asserts, in this order, before anything else:

```python
assert W == 36*5*7*11*13*17
assert PERIODS == [math.prod(g) for g in MASK_GROUPS]
assert math.gcd(W, math.prod(p for g in MASK_GROUPS for p in g)) == 1
assert len(SCALAR_PRIMES) == 34
assert 149 not in SCALAR_PRIMES and 191 not in SCALAR_PRIMES   # bug191 fix
assert SCALAR_PRIMES == sorted(SCALAR_PRIMES)
assert all(is_prime(p) and 103 <= p <= 293 for p in SCALAR_PRIMES)
# and the complement check: primes in 103..293 minus {149,191} == SCALAR_PRIMES
assert [p for p in range(103,294) if is_prime(p) and p not in (149,191)] \
       == SCALAR_PRIMES
```

(`is_prime`: deterministic trial division to `isqrt`, defined in-generator.)

## Generator functions (exact list, no others needed)

- `legendre(a,p)`: `a%=p; 0 if a==0 else 1 if pow(a,(p-1)//2,p)==1 else -1`.
- `jacobi(a,n)`: standard iterative Jacobi symbol, `n` odd positive —
  written independently of `legendre`, used only by the Jacobi gate.
- `repunit_mod(y,m,mod)`: 38-step Horner `acc=(acc*y+1)%mod` (bench form).
- `qr_surv_set(p)`: `{y in range(p) : legendre(y-1,149)!=-1}` if `p==149`
  else `{y : legendre(4*repunit_mod(y,38,p)-3,p)!=-1}`. Cached in a dict.
- `tile(pattern,period,size)`: doubling OR-shift, masked to `size` bits
  (bench form).
- `master_mask(group) -> (P, master, tiled)`: per-prime pattern over
  `k mod p` with `(W*k)%p in qr_surv_set(p)`, tiled to `P`, ANDed;
  `tiled = tile(master,P,P+L)`.
- `build_residues()`: all `r in [0,W)` with `r%36==20` and
  `r%p in qr_surv_set(p)` for every wheel prime, ascending.
  Assert `len == 7350`. (Scan `range(20,W,36)`, 85,085 candidates.)
- `sample_blocks(residues)`: fresh `rng = random.Random(SEED)`, no prior
  draws consumed; exactly, in order:
  `[(rng.choice(residues), rng.randrange(BLK_MAX)) for _ in range(N_BLOCKS)]`.
  Draw order (residue then blk, per block) is part of the spec — changing it
  changes the sample. Ladder prefixes are `sample[:256]`, `[:512]`, `[:1024]`.
- `offsets_for(r,blk) -> list[int]`: per group `g` with period `P`:
  `(r * pow(W,-1,P) + blk*L) % P`. **Correction to swarm97 §3**, which
  wrote `offset=(r*W⁻¹) mod P` and dropped the `blk*L` term (bench timing
  code has it): without it every `blk` re-reads block 0's window — density
  gate would still pass, spot-check would not. Assert `0 <= o < P` each.
- `block_acc(tileds, offsets)`: `MASK_L` ANDed with
  `(tiled >> o) & MASK_L` for the 7 groups (Python mirror of Lean fold).
- `scalar_survives(y)`: all 34 primes in listed order, early exit on
  `legendre(4*repunit_mod(y,38,p)-3,p)==-1`. (149/191 never tested here.)
- `expected_fold(phase,n) -> (count,bits,scalar,checksum)`: Python mirror
  of the Lean fold below, over `sample[:n]`, bit enumeration via
  `low = acc & -acc; m = low.bit_length()-1; acc &= acc-1`.
  Checksum update identical to Lean (below), mod `2**64`.
- `emit_lean(variant, fh, hasher)`: streaming writer, one variant per call.
- `main()`: asserts → gates → expected folds → emit 7 files + manifest →
  RESULT line. `--check` path hashes instead of writing.

## Correctness gates (generator-side, all pre-emission; swarm97 gates 1–5)

1. **Density**: `expected_fold("A",1024).bits/1024 ∈ [1.7,2.5]`
   (expected 2.086). Outside ⇒ abort, exit 2, emit nothing.
2. **Naive spot-check**: 16 pairs from the sample: indices `0..13`, plus
   first index with `blk>=700`, plus first index with `r` in the top decile
   of residues (`r >= residues[int(0.9*7350)]`); assert both exist in the
   1024 (near-certain; absence is a sampling bug, abort). For each pair,
   low 4096 bits of `block_acc` must equal the naive bitmask built per-`y`
   (`y=r+W*(blk*L+m)`, `m<4096`) by surv-set membership over all 20 mask
   primes. Membership (not tiling) is the independent path.
3. **Jacobi**: for all `y ≡ 20 (mod 36)`, `y<5000` (139 values):
   `legendre(y-1,149) == jacobi(149,y-1)`. Assert the `149 ∣ y-1` case is
   present: `y=1640` (`149*11+1`, `1640%36==20`), both sides 0.
4. **Master popcount**: per group, `Fraction(master.bit_count(),P)` equals
   exact product of `Fraction(len(qr_surv_set(p)),p)` over the group.
5. **191/scalar asserts** above; scalar survivors over the 1024 sample
   reported raw in manifest/RESULT (expected ≈0; nonzero is a finding to
   inspect, not an abort).

## Emitted Lean file (identical skeleton, all 7 variants)

No imports at all (core `Nat` only; no Mathlib, wholesale or otherwise).
Namespace `C19SievePilot`. In order:

1. Header comment: generated-by, seed, W, L, groups/periods table,
   scalar-prime count, `delta_paid=0 closes=0`, "do not hand-edit".
2. `def W : Nat := 3063060`, `def L : Nat := 1048576`.
3. `def maskL : Nat := 0xfff…f` — hex literal, 262,144 `f` digits
   (literal, not `2^L-1`, so the kernel never recomputes it per block).
4. `def tiled0 … tiled6 : Nat := 0x…` — hex literals (`f"{n:#x}"`, lowercase,
   no underscores, one line each), `P+L` bits each. Periods emitted as
   `def period0 … period6` small literals for audit (unused by the fold).
5. `def scalarPrimes : List Nat := [103, 107, …, 293]` (34, listed order).
6. `structure Sample where r blk o0 o1 o2 o3 o4 o5 o6 : Nat` and
   `def samples : List Sample := [⟨r, blk, o0, …, o6⟩, …]` — all 1024
   entries, one per line, in every variant (prefix via `samples.take n`,
   so parse/intercept is constant across the ladder and baseline).
7. Fold machinery (fixed definitions, generator emits verbatim):

```lean
def window (tiled offset : Nat) : Nat := (tiled >>> offset) &&& maskL

def blockAcc (s : Sample) : Nat :=
  window tiled0 s.o0 &&& window tiled1 s.o1 &&& window tiled2 s.o2 &&&
  window tiled3 s.o3 &&& window tiled4 s.o4 &&& window tiled5 s.o5 &&&
  window tiled6 s.o6
-- (each window already masked to L bits; no separate MASK_L seed needed)

def countBits : Nat → Nat → Nat          -- fuel, acc; structural on fuel
  | 0, _ => 0
  | _+1, 0 => 0
  | fuel+1, acc => 1 + countBits fuel (acc &&& (acc - 1))

def repunit38 (y p : Nat) : Nat :=
  go 38 0
where go : Nat → Nat → Nat
  | 0, acc => acc
  | k+1, acc => go k ((acc * (y % p) + 1) % p)

def scalarSurvivesPrime (y p : Nat) : Bool :=
  let a := (4 * repunit38 y p + p - 3) % p   -- (4R-3) mod p, no Nat truncation
  let e := a ^ ((p - 1) / 2) % p
  e == 0 || e == 1

def scalarSurvives (y : Nat) : Bool :=
  scalarPrimes.all (scalarSurvivesPrime y)   -- early exit on first false

def enumScalar : Nat → Nat → Nat → Nat → Nat  -- fuel, acc, r, blk
  | 0, _, _, _ => 0
  | _+1, 0, _, _ => 0
  | fuel+1, acc, r, blk =>
      let cleared := acc &&& (acc - 1)
      let m := Nat.log2 (acc - cleared)      -- position of lowest set bit
      (if scalarSurvives (r + W * (blk * L + m)) then 1 else 0)
        + enumScalar fuel cleared r blk
```

   Fuel is `L` at every call site (bits per block ≤ L; recursion stops at
   `acc=0` after ~2 steps typically). Structural recursion on fuel only —
   no well-founded recursion anywhere, or `decide` will not reduce it.
   Bit enumeration method is thereby named for the report: lowest-set-bit
   extraction via `acc &&& (acc-1)` + `Nat.log2` (swarm97 §5 requirement).

8. Folds — single `List.foldl`, accumulator `(count, bits, scalar, checksum)`
   as a 4-tuple of `Nat`, nothing per-block retained:

```lean
def stepA (st : Nat × Nat × Nat × Nat) (s : Sample) : Nat × Nat × Nat × Nat :=
  let acc := blockAcc s
  let bits := countBits L acc
  (st.1 + 1, st.2.1 + bits, 0,
   (st.2.2.2 * 1000003 + acc % 18446744073709551616 + bits)
     % 18446744073709551616)

def stepB (st : Nat × Nat × Nat × Nat) (s : Sample) : Nat × Nat × Nat × Nat :=
  let acc := blockAcc s
  let bits := countBits L acc
  let surv := enumScalar L acc s.r s.blk
  (st.1 + 1, st.2.1 + bits, st.2.2.1 + surv,
   (st.2.2.2 * 1000003 + acc % 18446744073709551616 + bits + surv)
     % 18446744073709551616)

def foldA (ss : List Sample) : Nat × Nat × Nat × Nat :=
  ss.foldl stepA (0, 0, 0, 0)
def foldB (ss : List Sample) : Nat × Nat × Nat × Nat :=
  ss.foldl stepB (0, 0, 0, 0)
```

   `expected_fold` in the generator mirrors these two updates character for
   character (same multiplier, same mod, same field order).
9. Exactly one theorem, variant-specific, expected tuple from
   `expected_fold` as decimal literals:

```lean
theorem pilotA1024 : foldA (samples.take 1024) = (1024, <bits>, 0, <chk>) := by decide
theorem pilotB256  : foldB (samples.take 256)  = (256, <bits>, <surv>, <chk>) := by decide
theorem pilotBaseline : (0 : Nat) = 0 := by decide   -- baseline variant only
```

   `by decide` only — no `#eval` anywhere in emitted files (kernel timing,
   swarm97 §1). If `decide` cannot reduce this shape, that is the
   shape-failure result; the generator does not offer alternate shapes.

## manifest.json (emitted alongside, consumed by the later runner)

Keys: `seed`, `W`, `L`, `periods`, `scalar_primes` (34-list),
`residues` (7350), `blocks` (1024), `blk_max` (775),
`bits_per_block` (float, gate 1), `scalar_survivors_sample`,
`spotcheck_indices` (16), `jacobi_cases` (139),
`expected` per variant `{count,bits,scalar,checksum}`,
`sha256` per emitted file, `gates` `{density:1, spotcheck:1, jacobi:1,
popcount:1, bug191_fixed:1}`. No timestamps (determinism).

## RESULT log

Generator prints exactly one RESULT line + EXIT line to stdout; caller tees
to `drafts/c19_pilot_gen_<YYYYMMDD>.log` beside the output dir:

```
RESULT c19_pilot_gen seed=20261221 blocks=1024 residues=7350 scalar_primes=34 bug191_fixed=1 jacobi_test=1 jacobi_cases=139 spotcheck_pairs=16 bits_per_block=<f> scalar_survivors_sample=<n> files=7 manifest=drafts/c19_pilot/manifest.json delta_paid=0 closes=0
EXIT:0
```

On any gate/assert failure: `RESULT c19_pilot_gen verdict=GEN_FAIL
gate=<density|spotcheck|jacobi|popcount|scalar|sample> delta_paid=0
closes=0` and process exit 2, nothing written. `--check` prints
`RESULT c19_pilot_gen check=1 files=7 sha256_match=<0|1> closes=0`,
exit 0 iff match else 1.

The pilot **run** (separate runner, not this generator; serialized local
Lean, cap 600s/variant, wall + max RSS + Lean version per variant) must end
with the swarm97 line, tee'd to `drafts/c19_pilot_run_<YYYYMMDD>.log`:

```
RESULT c19_lean_pilot blocks=1024 bits_per_block=<f> mask_us_per_block=<f> scalar_us_per_bit=<f> scalar_survivors=<n> mask_hours_M35p45=<f> scalar_hours=<f> verdict=<PASS|REDESIGN|KILL> bug191_fixed=1 jacobi_test=1 delta_paid=0 closes=0
EXIT:<0 PASS, 1 REDESIGN/KILL/cap-hit, 2 correctness failure>
```

Runner arithmetic fixed here to avoid post-hoc choices:
`mask_us_per_block = (tA1024 - tA256)/768 * 1e6` (slope; intercept
`tA256 - 256*slope` and baseline reported alongside);
`scalar_us_per_bit = ((tB1024-tA1024)) / bits1024 * 1e6` primary, with the
slope version `((tB1024-tA1024)-(tB256-tA256))/(bits1024-bits256)*1e6`
reported too and used for the verdict iff
`|interceptB - interceptA| > 0.25*(tB1024-tA1024)`;
`mask_hours_M35p45 = 5696250 * mask_us_per_block / 3.6e9`;
`scalar_hours = 1.188e7 * scalar_us_per_bit / 3.6e9`.
Gates frozen from swarm97: mask ≤632µs/block (KILL >5.06ms), scalar
≤300µs/bit (REDESIGN above, price extra masks `{103,107}`/`{109,113}`).

## Out of scope

Writing/running the generator, generating any `.lean`, Lean/CAS/GHA runs,
production sieve, height bound, delta payment. This spec closes nothing:
`delta_paid=0`, `M19=35.45` assumed.

RESULT swarm98_c19_pilot_generator_spec generator=drafts/gen_c19_sieve_pilot.py variants=7 seed=20261221 blocks=1024 scalar_primes=34 bug191_fixed=1 jacobi_test=1 offset_blk_term=1 kernel_decide=1 generated=0 closes=0 delta_paid=0
EXIT:0

## Friction
- swarm97 §3 offset formula dropped the `blk*L` term present in the bench;
  fixed here and flagged, since the density gate alone would not catch it
  (only the spot-check would, after a wasted Lean run).
- Bench scalar derivation is the 191 defect itself, so the spec forbids
  importing the bench and makes the 34-prime list a literal with a
  complement assert — derivation-from-range is exactly how 191 crept back.
- One-theorem-per-file (7 variants) instead of one file with 7 theorems:
  per-ladder-point timing needs separate Lean invocations anyway, and a
  shared file would force re-parsing/re-deciding earlier theorems per run.
- Spec-only, memory-tight: constants copied from swarm97/bench headers,
  no generation, no Lean/CAS/GHA/git touched; ~19MB of emitted files are
  deferred until the pilot run is actually scheduled.
