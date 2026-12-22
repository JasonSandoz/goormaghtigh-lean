# swarm117 lane82 moonshot21 — Finite-state digit DP / transfer-matrix automaton for X² = f_t(y)

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script in `/tmp/m21_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
t01's N01–N25 list), `drafts/batchP*.md`, `drafts/b26_*.py`
(B26–B50 headers), and `drafts/swarm117_moonshot{1..10,12..17,19,20}.md`
for: `automaton`, `transfer-matrix`, `dynamic programming`,
`digit DP`, `carry state`, `state compression`, `profile DP` —
**zero hits**. Distinct from the neighbours it superficially
resembles: CDCL/SMT bit-blasting (moonshot7) hands bits to a
solver and makes no state-compression claim; the QR/wheel sieve
(theories t06) is congruences mod primes, not a digit automaton
with carry; tensor-network contraction (moonshot17) compresses a
box indicator by rank, not by Myhill–Nerode state. The claim
tested here is specifically: *the solution set of `X² = f_t(y)`
in base-B digits is (nearly) regular, so a small-state
transfer-matrix DP enumerates/prunes integral points (or, with
coefficients in place of digits, Mumford generators) in time
polynomial in the digit count.*

## The moonshot

Digit DP is why addition and multiplication are cheap: the
carry is bounded, so processing digits low-to-high needs only
O(1) states. If anything like that held for `X² = f(y)`,
`f = 4R₃₈(y) − 3` (C19, deg 37), one could DP over the digits
of `y` and `X` with a small state, either finding integral
points or certifying none below a height bound with a
Lean-checkable transition table — and the same profile-DP shape
would apply coefficient-by-coefficient to `u | v² − f` for the
missing C19 generator. The hope dies on the degree: `f` is not
a bounded-carry operation.

## Cheap test (run, `/tmp/m21_test.py`, EXIT:0)

Split `y = a + 2^s·Y`, `X = b + 2^s·Z` with `a, b < 2^s`.
Mod `2^s` a prefix is live iff `b² ≡ f(a) (mod 2^s)`; dividing
the equation by `2^s`, every continuation `(Y, Z)` sees the
prefix only through the signature
`((f(a) − b²)/2^s mod 2^s, f′(a) mod 2^s, b)`. A small-state
automaton exists only if live prefixes collide heavily on this
signature. They do not collide at all:

```
s=6   a_total=64    live_a=32    distinct_sig=32
s=8   a_total=256   live_a=128   distinct_sig=128
s=10  a_total=1024  live_a=512   distinct_sig=512
s=12  a_total=4096  live_a=2048  distinct_sig=2048
base3 s=8  total=6561  live=2461  distinct_sig=2460
```

Signature is **injective on live prefixes** (base 2 exactly,
base 3 up to one collision in 2461): state count = live-prefix
count, i.e. the DP *is* enumeration, zero compression. The
carry quotient `(f(a) − b²)/2^s` at `s=10` already needs
362 bits (≈ `37s`, the degree at work) versus O(1) bits for
addition/multiplication. This matches the theory: the graph of
squaring is not B-automatic for any base B (the set of squares
is not regular), and a degree-37 polynomial only amplifies the
carry. No exact finite-state automaton exists; state must grow
linearly in the number of prefixes.

The truncated version — keep only the mod-`2^s` congruence, i.e.
an ordinary sieve — is no better, and measurably so: the live
set is **exactly the even residues, density 1/2, for every
s = 4, 6, 8, 10 tested**, with no deepening as s grows. Reason:
`a` odd ⇒ `R₃₈(a)` even ⇒ `f(a) ≡ 5 (mod 8)`, not a square;
`a` even ⇒ `R₃₈(a)` odd ⇒ `f(a) ≡ 1 (mod 8)`, and Hensel lifts
to a 2-adic square root, so every even prefix survives at every
depth. The entire 2-adic automaton buys the single parity bit
already known, nothing more. (Base 3 prunes to density
2461/6561 ≈ 0.375 at s=8, but that is just the existing
congruence sieve in another base, with injective signatures —
no transfer-matrix gain over enumerating residues.)

Same obstruction coefficient-wise for the missing generator:
in `v² − f = u·q` the level-k convolution couples all lower
coefficients into every higher equation, so the profile after
s coefficients must remember them essentially exactly — the
digit test above is the one-variable shadow of that.

```
RESULT moonshot21 sig_injective_base2=1 live_density_2adic=1/2_all_s
  carry_bits_s10=362 state_compression=0 verdict=KILLED EXIT:0
```

**Verdict: KILLED.** Do not staff finite-state / digit-DP /
transfer-matrix automata for integral points on `C_t` or for
the Mumford box: exact version is non-regular with measured
zero state compression, truncated version collapses to the
existing congruence sieve (2-adically, to parity alone). It
also says nothing about `delta_class`, saturation, or Coleman,
so the payoff ceiling was enumeration speed only.

## Friction footer

- First signature draft included `f(a) mod 2^{2s}` unconditioned
  and reported injectivity over *all* prefixes, live or dead —
  that overstates the kill (dead prefixes need no state).
  Re-ran conditioned on live prefixes with one root `b` each;
  injectivity survived exactly, which is the honest form.
- `live_a = total/2` at every s initially looked like a bug
  (expected deepening sieve); it is the Hensel fact above.
  Smallest fixing rule: when a sieve density is suspiciously
  s-independent, check the mod-8/Hensel explanation before
  re-running larger s.
- Moonshots 17 and 20 landed in `drafts/` mid-lane; novelty
  grep was re-run against them before writing (still zero hits
  for the automaton terms).
