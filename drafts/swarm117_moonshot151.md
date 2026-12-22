# swarm119 moonshot151 (swarm117 series) — Seeded randomness extractors / leftover-hash lemma (universal hashing, Trevisan) for the missing generator

Status: **KILLED (cheap, structural + exact finite toy).** No Lean/GHA/git.

## Target recap (self-contained)

Hard slices (t17, t18, C19) have orbit-divisor span gap 1: known
divisors span a codimension-1 subspace of the relevant
$\mathbf{F}_2$-Selmer/kernel space (dims 5, 11, 6 resp.), and one
further generator — a discrete $\mathbf{F}_2$ vector, equivalently a
Mumford pair $(u,v)$, $u\mid v^2-f_t$, surviving all finite prime
screens — is missing. A moonshot must *produce* that vector (or prove
it need not exist), not re-encode known data.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–150: all
`drafts/swarm117_moonshot*.md` titles grepped, and
`extractor|leftover.hash|universal hash|Trevisan|min-entropy` grepped
over `drafts/**/*.md` — only unrelated hits ("extractors read
slot.log"). Nearest neighbours, different mechanisms: 28 Boolean
Fourier/Goldreich–Levin heavy characters, 29 compressed sensing /
$\ell_1$ recovery, 54 Kolmogorov/MDL prior, 75 streaming sketches /
Johnson–Lindenstrauss, 114 e-values/test martingales, 127 property
testing/BLR linearity, 142 learning parity with noise. None invokes
seeded extraction, the leftover-hash lemma (LHL), or min-entropy
$H_\infty$. Caveat: 145/146/148 were title-only DRAFTs, 149 a TODO
title, and 147/150 absent at check time, so distinctness vs those is
title-level only.

## The moonshot (steelman)

The prime screens and known orbit divisors are a weak randomness
source: plenty of bits, biased and correlated, with the known span
as side information. The missing complement is (in the quotient) a
single unknown bit, and a Mumford representative is a short string.
So apply a seeded extractor — universal hashing (LHL), or a
Trevisan/Nisan–Wigderson extractor with short seed — to the screen
data: $\mathrm{Ext}(X,\text{seed})$ distils near-uniform bits, which
decode to the missing generator, bypassing the coefficient box.
Seed search is cheap, and extraction is exactly the tool that turns
"weak, structured" into "clean, usable" bits.

## Cheap test (run, python3, seconds, EXIT:0)

1. **Uniformity is anti-concentration — the guarantee points the
   wrong way.** An extractor promises output $\varepsilon$-close to
   uniform over the output space, averaged over the weak source $X$
   and seed. Producing the missing generator requires the opposite:
   concentration on one distinguished survivor. Exact toy
   ($\mathbf{F}_2^6$, C19-sized; known span $S=\{x_0=0\}$, missing
   coset $\{x_0=1\}$, 32 of 64 vectors; fixed known input
   $x_0\in S$, uniform seed $a$, $\mathrm{Ext}=x_0\oplus a$):
   outputs are all 64 vectors, hit the missing coset exactly
   $32/64=1/2$, and hit a specified Mumford-valid survivor exactly
   $1/64$ — blind guessing. $\mathrm{TV}(\text{uniform},
   \delta_{\text{answer}})=63/64$. So *if* extraction works as
   advertised it provably does not find the generator; if some
   seed/decoder pair does concentrate on it, the answer was smuggled
   into the seed or the decoding map, i.e. seed search = candidate
   search (moonshots 2/35 territory) with screens still to run on
   every decoded candidate. No free producer.
2. **No ensemble, no guarantee.** LHL/Trevisan bounds are statements
   about a *distribution* of sources with $H_\infty(X)\ge k$. H2 has
   one fixed deterministic instance per slice; the screen data $X$
   is a single fixed string, whose min-entropy as a point mass is
   $0$. Budget check: extracting $m$ bits $\varepsilon$-close to
   uniform needs $H_\infty \ge m+2\log_2(1/\varepsilon)$ — $m=6$,
   $\varepsilon=2^{-10}$ needs 26 bits of genuine min-entropy.
   Inventing an ensemble (random $t$? random screens?) changes the
   problem: uniformity over the ensemble says nothing about
   t17/t18/C19, and the "entropy" in deterministic screen bits is
   exactly the unknown structure we are trying to compute.
3. **Information check.** With $X$ uniform on the known span $S$
   ($H_\infty=5$) and independent uniform seed, $\mathrm{Ext}(X,a)$
   is exactly uniform on $\mathbf{F}_2^6$ and
   $I(\mathrm{Ext};L)=0$ for any label $L$ independent of
   $(X,a)$ (enumerated exactly, MI $=0.0$). Honest caveat: if $X$
   is enlarged to the full curve data, $X$ does determine the answer
   in principle — but then extraction adds nothing: any deterministic
   $\mathrm{Ext}(\cdot,\text{seed})$ is just a hash of data we
   already have, the LHL guarantee still does not apply to the fixed
   instance, and identifying the right seed/output still requires
   the screens (point 1). Either way there is no step where
   extractor theory certifies "this output is outside the known span
   and passes all screens" — that certificate is the whole problem.

## Verdict

**KILLED.** Extractors convert weak randomness into uniform bits;
the missing generator is a single distinguished, screen-surviving
vector in a fixed deterministic instance. Uniformity is
anti-concentration (TV $63/64$ in the toy, hit rate = blind
guessing), the min-entropy hypothesis has no ensemble to attach to,
and every repair (seed search, clever decoder, full-data input)
collapses to candidate enumeration plus screens, already covered.
Salvage: none as a producer. Do not revisit via two-source
extractors, condensers, or PRG derandomisation of the screen search
— same guarantee mismatch (and PRG/derandomisation neighbours are
already in 48/55/119/127).

## Friction footer

- Friction: moonshots 145/146/148 title-only, 149 TODO, 147/150
  absent at check time, so distinctness vs the newest lanes is
  title-level only; a one-line title registry would make this O(1).
  Rule applied: grep all `swarm117_moonshot*.md` titles plus the
  mechanism keywords over `drafts/` before choosing, write this
  file's title first, then fill.
- No Lean/GHA/git run, per brief; cheap test is pure python3 exact
  enumeration over $\mathbf{F}_2^6$, seconds, EXIT:0.
